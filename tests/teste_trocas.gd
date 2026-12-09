extends SceneTree

# Testes automáticos das cartas de troca (Fase 3).
# Regra digital: a troca é usada no lugar da compra.
# Rodar (na pasta do projeto):
#   godot --headless --path . -s res://tests/teste_trocas.gd

const CENA_MAIN = "res://scenes/Main.tscn"

var falhas = 0
var total = 0
var cartas = {} # id -> dados (cópias)


func _initialize():
	for c in Baralho.new().BARALHO_COMPLETO:
		cartas[c.id] = c
	rodar.call_deferred()


func rodar():
	await testar_simples_troca()
	await testar_dupla_troca()
	await testar_cancelar()
	await testar_disponibilidade()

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


# Cria uma partida com a mão do humano e o descarte controlados
func nova_partida(ids_mao: Array, ids_descarte: Array):
	var gm = load(CENA_MAIN).instantiate()
	root.add_child(gm)
	await process_frame
	for c in gm.mao_humano:
		c.queue_free()
	gm.mao_humano.clear()
	for id in ids_mao:
		gm.adicionar_na_mao(carta(id), gm.mao_humano, gm.node_mao_humano)
	gm.pilha_descarte.clear()
	for id in ids_descarte:
		gm.pilha_descarte.append(carta(id))
	gm.atualizar_visual_descarte()
	gm.mudar_estado(gm.State.TURNO_HUMANO_COMPRA)
	return gm


func fechar(gm):
	gm.set_process(false)
	gm.estado_atual = gm.State.FIM_JOGO
	gm.queue_free()
	await process_frame


func seletor_de(gm) -> SeletorDescarte:
	for filho in gm.get_children():
		if filho is SeletorDescarte:
			return filho
	return null


# Seleciona no seletor as cartas que estão nestes índices da pilha
func selecionar(seletor: SeletorDescarte, indices: Array):
	for visual in seletor.cartas_visuais:
		if seletor.cartas_visuais[visual] in indices:
			seletor._on_carta_clicada(visual)


func ids(lista: Array) -> Array:
	var r = []
	for d in lista:
		r.append(d.id)
	return r


func ids_mao(gm) -> Array:
	var r = []
	for c in gm.mao_humano:
		r.append(c.dados_carta.id)
	return r


const MAO_BASE = [1, 2, 3, 5, 6, 7, 9, 10] # 8 cartas comuns


func testar_simples_troca():
	print("Simples Troca:")
	var gm = await nova_partida(MAO_BASE + [99], [40, 50, 60])
	checar(not gm.btn_simples_troca.disabled, "botão ativo no início do turno (no lugar da compra)")

	gm.iniciar_troca("simples_troca")
	checar(gm.estado_atual == gm.State.TURNO_HUMANO_ESCOLHA_TROCA, "abre a escolha no descarte")
	var seletor = seletor_de(gm)
	checar(seletor != null and seletor.cartas_visuais.size() == 3, "seletor mostra as 3 cartas do descarte")

	selecionar(seletor, [0]) # carta do FUNDO da pilha (id 40)
	checar(not seletor.btn_confirmar.disabled, "confirmar liberado com 1 carta selecionada")
	seletor._on_confirmar()

	checar(40 in ids_mao(gm), "pegou a carta do fundo da pilha (qualquer posição)")
	checar(not (99 in ids_mao(gm)), "a Simples Troca saiu da mão")
	checar(gm.mao_humano.size() == 9, "mão continua com 9 cartas (tem %d)" % gm.mao_humano.size())
	checar(ids(gm.pilha_descarte) == [50, 60, 99], "descarte: restantes + troca no topo")
	checar(gm.pilha_descarte.back().get("efeito_usado", false), "troca no descarte está gasta")
	checar(gm.estado_atual == gm.State.TURNO_IA, "Simples Troca encerra o turno")
	await fechar(gm)


func testar_dupla_troca():
	print("Dupla Troca:")
	var gm = await nova_partida(MAO_BASE + [102], [40, 50, 60])
	gm.iniciar_troca("dupla_troca")
	var seletor = seletor_de(gm)
	selecionar(seletor, [0])
	checar(seletor.btn_confirmar.disabled, "confirmar bloqueado com só 1 de 2 cartas")
	selecionar(seletor, [2])
	seletor._on_confirmar()

	checar(40 in ids_mao(gm) and 60 in ids_mao(gm), "pegou 2 cartas de posições diferentes")
	checar(gm.mao_humano.size() == 10, "mão com 10 cartas antes do descarte extra")
	checar(ids(gm.pilha_descarte) == [50, 102], "descarte: restante + Dupla Troca gasta no topo")
	checar(gm.estado_atual == gm.State.TURNO_HUMANO_ACAOPRINCIPAL, "pede o descarte de mais 1 carta")
	checar(gm.btn_simples_troca.disabled and gm.btn_dupla_troca.disabled, "não dá para usar outra troca no mesmo turno")

	var pega = null
	var outra = null
	for c in gm.mao_humano:
		if c.dados_carta.id == 40:
			pega = c
		elif c.dados_carta.id == 1:
			outra = c
	gm.realizar_descarte(pega)
	checar(gm.mao_humano.size() == 10, "não pode descartar carta que acabou de pegar")
	gm.realizar_descarte(outra)
	checar(gm.mao_humano.size() == 9, "depois do descarte extra a mão volta a 9 cartas")
	checar(gm.estado_atual == gm.State.TURNO_IA, "turno passa para a IA")
	await fechar(gm)


func testar_cancelar():
	print("Cancelar:")
	var gm = await nova_partida(MAO_BASE + [99], [40, 50])
	gm.iniciar_troca("simples_troca")
	seletor_de(gm)._on_cancelar()
	checar(gm.estado_atual == gm.State.TURNO_HUMANO_COMPRA, "volta para a compra")
	checar(gm.mao_humano.size() == 9 and 99 in ids_mao(gm), "mão não muda")
	checar(ids(gm.pilha_descarte) == [40, 50], "descarte não muda")
	checar(not gm.mao_humano.back().dados_carta.get("efeito_usado", false), "troca continua disponível")
	await fechar(gm)


func testar_disponibilidade():
	print("Disponibilidade:")
	var gm = await nova_partida(MAO_BASE + [102], [40])
	checar(gm.btn_dupla_troca.disabled, "Dupla Troca bloqueada com só 1 carta no descarte")
	await fechar(gm)

	gm = await nova_partida(MAO_BASE + [99], [])
	checar(gm.btn_simples_troca.disabled, "Simples Troca bloqueada com descarte vazio")
	await fechar(gm)

	gm = await nova_partida(MAO_BASE + [99], [40])
	gm.mao_humano.back().dados_carta["efeito_usado"] = true
	gm.atualizar_botoes()
	checar(gm.btn_simples_troca.disabled, "troca gasta não pode ser usada")
	gm.adicionar_na_mao(carta(100), gm.mao_humano, gm.node_mao_humano)
	gm.atualizar_botoes()
	checar(not gm.btn_simples_troca.disabled, "outra Simples Troca nova ainda pode ser usada")
	checar(gm.buscar_carta_troca(gm.mao_humano, "simples_troca").dados_carta.id == 100, "usa a troca nova, não a gasta")
	await fechar(gm)

	gm = await nova_partida(MAO_BASE + [99], [40])
	gm._comprar_do_monte()
	checar(gm.btn_simples_troca.disabled, "depois de comprar, a troca fica bloqueada")
	await fechar(gm)
