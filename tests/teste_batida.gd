extends SceneTree

# Testes automáticos da Batida, perda de turno e fim por falta de cartas (Fase 4).
# Rodar (na pasta do projeto):
#   godot --headless --path . -s res://tests/teste_batida.gd

const CENA_MAIN = "res://scenes/Main.tscn"

var falhas = 0
var total = 0
var cartas = {} # id -> dados

# 3 trincas: reações 1, 13 e 24
const MAO_VENCEDORA = [1, 2, 3, 49, 50, 52, 94, 95, 96]
# 1 trinca só (reação 1) + cartas soltas de reações diferentes
const MAO_FRACA = [1, 2, 3, 9, 14, 19, 33, 46, 59]
# Mão da IA sem nenhuma trinca (para ela não vencer por acaso)
const MAO_IA = [5, 10, 15, 20, 25, 30, 35, 40, 45]


func _initialize():
	for c in Baralho.new().BARALHO_COMPLETO:
		cartas[c.id] = c
	rodar.call_deferred()


func rodar():
	await testar_batida_verdadeira()
	await testar_batida_falsa()
	await testar_ia_perde_turno()
	await testar_cartas_acabando()

	print("")
	if falhas == 0:
		print("OK: %d testes passaram" % total)
	else:
		print("FALHOU: %d de %d testes" % [falhas, total])
	quit(1 if falhas > 0 else 0)


func checar(condicao: bool, descricao: String):
	total += 1
	if condicao:
		print("  [ok]    ", descricao)
	else:
		falhas += 1
		print("  [FALHA] ", descricao)


func carta(id: int) -> Dictionary:
	return cartas[id].duplicate(true)


func trocar_mao(gm, mao: Array, node, ids: Array, oculta: bool):
	for c in mao:
		c.queue_free()
	mao.clear()
	for id in ids:
		gm.adicionar_na_mao(carta(id), mao, node, oculta)


func nova_partida(ids_humano: Array):
	var gm = load(CENA_MAIN).instantiate()
	root.add_child(gm)
	await process_frame
	gm.velocidade_ia = 0.01
	trocar_mao(gm, gm.mao_humano, gm.node_mao_humano, ids_humano, false)
	trocar_mao(gm, gm.mao_ia, gm.node_mao_ia, MAO_IA, true)
	gm.pilha_descarte.clear()
	gm.atualizar_visual_descarte()
	gm.mudar_estado(gm.State.TURNO_HUMANO_COMPRA)
	return gm


func fechar(gm):
	gm.estado_atual = gm.State.FIM_JOGO
	gm.queue_free()
	await process_frame


# Espera a IA terminar um turno
func esperar_ia(gm):
	await gm.turno_ia_terminou


func descartar_qualquer(gm):
	gm.realizar_descarte(gm.mao_humano[gm.mao_humano.size() - 1])


func testar_batida_verdadeira():
	print("Batida verdadeira:")
	var gm = await nova_partida(MAO_VENCEDORA)
	checar(not gm.btn_bater.disabled, "pode bater ANTES de comprar")
	gm._on_btn_bater()
	checar(gm.estado_atual == gm.State.FIM_JOGO, "vence na hora com 9 cartas e 3 trincas")
	checar(gm.btn_bater.disabled and gm.btn_simples_troca.disabled, "botões desligados no fim do jogo")
	await fechar(gm)

	gm = await nova_partida(MAO_VENCEDORA)
	gm._comprar_do_monte()
	checar(gm.mao_humano.size() == 10 and not gm.btn_bater.disabled, "pode bater DEPOIS de comprar")
	gm._on_btn_bater()
	checar(gm.estado_atual == gm.State.FIM_JOGO, "vence com 10 cartas contendo 3 trincas")
	await fechar(gm)


func testar_batida_falsa():
	print("Batida falsa:")
	var gm = await nova_partida(MAO_FRACA)
	gm._on_btn_bater()
	checar(gm.estado_atual == gm.State.TURNO_HUMANO_COMPRA, "não vence e continua o turno atual")
	checar(gm.pular_turno_humano, "marca a perda do próximo turno")
	checar(gm.btn_bater.disabled, "não pode bater de novo no mesmo turno")

	gm._comprar_do_monte()
	descartar_qualquer(gm)
	checar(gm.mao_humano.size() == 9, "termina o turno normalmente (mão com 9 cartas)")
	checar(gm.estado_atual == gm.State.TURNO_IA, "vez da IA")

	var mao_ia_antes = gm.mao_ia.size()
	await esperar_ia(gm)
	# A IA jogou; o turno do humano deve ter sido pulado, então a IA joga de novo
	checar(not gm.pular_turno_humano, "a perda de turno foi consumida")
	checar(gm.estado_atual == gm.State.TURNO_IA, "turno do humano pulado: IA joga de novo")
	checar(gm.mao_humano.size() == 9, "mão do humano não mudou no turno perdido")
	await esperar_ia(gm)
	checar(gm.estado_atual == gm.State.TURNO_HUMANO_COMPRA, "depois disso volta a ser a vez do humano")
	checar(not gm.btn_bater.disabled, "Bater liberado de novo no turno seguinte")
	checar(gm.mao_ia.size() == mao_ia_antes, "IA mantém 9 cartas depois dos turnos")
	await fechar(gm)


func testar_ia_perde_turno():
	print("IA perde turno:")
	var gm = await nova_partida(MAO_FRACA)
	gm.pular_turno_ia = true
	var monte_antes = gm.monte_compra.size()
	gm._comprar_do_monte()
	descartar_qualquer(gm)
	monte_antes -= 1
	await esperar_ia(gm)
	checar(gm.estado_atual == gm.State.TURNO_HUMANO_COMPRA, "volta para o humano")
	checar(gm.monte_compra.size() == monte_antes, "IA não comprou no turno perdido")
	checar(not gm.pular_turno_ia, "a perda de turno da IA foi consumida")
	await fechar(gm)


func testar_cartas_acabando():
	print("Monte acabando:")
	var gm = await nova_partida(MAO_FRACA)
	gm.monte_compra.clear()
	for id in [60, 61, 62, 63, 64]:
		gm.pilha_descarte.append(carta(id))
	gm._comprar_do_monte()
	checar(gm.mao_humano.size() == 10, "refaz o monte com o descarte e compra")
	checar(gm.pilha_descarte.size() == 1 and gm.pilha_descarte[0].id == 64, "a carta do topo fica no descarte")
	checar(gm.monte_compra.size() == 3, "monte refeito com as outras cartas (tem %d)" % gm.monte_compra.size())
	await fechar(gm)

	gm = await nova_partida(MAO_FRACA)
	gm.monte_compra.clear()
	gm.pilha_descarte.append(carta(60))
	gm._comprar_do_monte()
	checar(gm.estado_atual == gm.State.FIM_JOGO, "sem cartas no monte nem no descarte: fim de jogo (empate)")
	checar(gm.mao_humano.size() == 9, "não trava e não compra carta nula")
	await fechar(gm)
