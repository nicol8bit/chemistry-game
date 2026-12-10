extends SceneTree

# Testes automáticos da IA (Fase 5).
# Rodar (na pasta do projeto):
#   godot --headless --path . -s res://tests/teste_ia.gd

const CENA_MAIN = "res://scenes/Main.tscn"
const PARTIDAS_SIMULADAS = 20

var falhas = 0
var total = 0
var cartas = {} # id -> dados


func _initialize():
	for c in Baralho.new().BARALHO_COMPLETO:
		cartas[c.id] = c
	rodar.call_deferred()


func rodar():
	testar_descarte()
	testar_compra()
	await testar_turno_ia()
	await testar_partidas_simuladas()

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


func lista(ids: Array) -> Array:
	var r = []
	for id in ids:
		r.append(carta(id))
	return r


func gasta(id: int) -> Dictionary:
	var c = carta(id)
	c["efeito_usado"] = true
	return c


# ---------------------------------------------------------------- decisões

func testar_descarte():
	print("Descarte:")
	# trinca da reação 1 + par da reação 5 + 3 soltas + troca gasta
	var mao = lista([1, 2, 3, 17, 18, 33, 70, 90]) + [gasta(99)]
	var d = IA.melhor_descarte(mao)
	checar(d.carta.id == 99, "descarta a troca gasta primeiro (descartou %d)" % d.carta.id)

	mao = lista([1, 2, 3, 17, 18, 33, 70, 90, 97])
	d = IA.melhor_descarte(mao)
	checar(not (d.carta.id in [1, 2, 3]), "não quebra uma trinca")
	checar(d.carta.id != 97, "não descarta o coringa")
	checar(not (d.carta.id in [17, 18]), "prefere descartar carta solta a quebrar um par")

	d = IA.melhor_descarte(lista([33, 70, 90]), [33, 70])
	checar(d.carta.id == 90, "respeita cartas que não podem ser descartadas")


func testar_compra():
	print("Compra:")
	var mao = lista([1, 2, 3, 17, 18, 33, 70, 90, 46])
	var e = IA.escolher_compra(mao, lista([60, 19]))
	checar(e.tipo == "descarte", "pega o topo do descarte quando completa uma trinca")

	e = IA.escolher_compra(mao, lista([19, 60]))
	checar(e.tipo == "monte", "compra do monte quando o topo não ajuda")

	e = IA.escolher_compra(mao, [])
	checar(e.tipo == "monte", "compra do monte com descarte vazio")

	# Simples Troca: a carta que completa a trinca está no FUNDO da pilha
	mao = lista([1, 2, 3, 17, 18, 33, 70, 90, 99])
	e = IA.escolher_compra(mao, lista([19, 60, 61, 62]))
	checar(e.tipo == "simples_troca" and e.indices == [0], "usa Simples Troca para pegar carta do meio/fundo da pilha")

	# troca gasta não pode ser usada
	mao = lista([1, 2, 3, 17, 18, 33, 70, 90]) + [gasta(99)]
	e = IA.escolher_compra(mao, lista([19, 60, 61, 62]))
	checar(e.tipo == "monte", "não usa troca que já perdeu a habilidade")

	# Dupla Troca: duas cartas na pilha completam duas trincas
	mao = lista([1, 2, 3, 17, 18, 45, 46, 90, 102])
	e = IA.escolher_compra(mao, lista([19, 60, 47, 61]))
	var idx = e.get("indices", [])
	idx.sort()
	checar(e.tipo == "dupla_troca" and idx == [0, 2], "usa Dupla Troca para completar duas trincas")

	# não gasta troca por pouco ganho
	mao = lista([1, 2, 3, 17, 33, 45, 70, 90, 99])
	e = IA.escolher_compra(mao, lista([18, 60]))
	checar(e.tipo != "simples_troca", "não gasta troca só para formar um par")


# ---------------------------------------------------------------- turno no tabuleiro

func trocar_mao(gm, mao: Array, node, ids: Array, oculta: bool):
	for c in mao:
		c.queue_free()
	mao.clear()
	for id in ids:
		gm.adicionar_na_mao(carta(id), mao, node, oculta)


func nova_partida(ids_humano: Array, ids_ia: Array, ids_descarte: Array):
	var gm = load(CENA_MAIN).instantiate()
	root.add_child(gm)
	await process_frame
	gm.velocidade_ia = 0.01
	trocar_mao(gm, gm.mao_humano, gm.node_mao_humano, ids_humano, false)
	trocar_mao(gm, gm.mao_ia, gm.node_mao_ia, ids_ia, true)
	# tira do monte as cartas que estão nas mãos/descarte para não duplicar
	var usados = ids_humano + ids_ia + ids_descarte
	var novo_monte = []
	for c in gm.monte_compra:
		if not (c.id in usados):
			novo_monte.append(c)
	gm.monte_compra = novo_monte
	gm.pilha_descarte.clear()
	for id in ids_descarte:
		gm.pilha_descarte.append(carta(id))
	gm.atualizar_visual_descarte()
	return gm


func fechar(gm):
	gm.estado_atual = gm.State.FIM_JOGO
	gm.queue_free()
	await process_frame


func ids_mao(mao) -> Array:
	var r = []
	for c in mao:
		r.append(c.dados_carta.id)
	return r


const HUMANO_FRACO = [5, 10, 15, 20, 25, 30, 35, 40, 45]

func testar_turno_ia():
	print("Turno da IA:")
	# IA precisa só da carta 96 (reação 24) e ela está no topo do descarte
	var gm = await nova_partida(HUMANO_FRACO, [1, 2, 3, 49, 50, 52, 94, 95, 33], [60, 96])
	gm.mudar_estado(gm.State.TURNO_IA)
	await esperar_fim(gm)
	checar(gm.estado_atual == gm.State.FIM_JOGO and "Computador" in gm.label_status.text, "IA pega a carta que falta do descarte e bate")
	checar(not gm.mao_ia[0].oculta, "mão da IA é revelada quando ela vence")
	await fechar(gm)

	# IA usa Simples Troca: a carta 96 está no fundo da pilha
	gm = await nova_partida(HUMANO_FRACO, [1, 2, 3, 49, 50, 52, 94, 95, 99], [96, 60, 61])
	gm.mudar_estado(gm.State.TURNO_IA)
	await esperar_fim(gm)
	checar(96 in ids_mao(gm.mao_ia), "IA usou Simples Troca para pegar carta do fundo da pilha")
	checar(gm.pilha_descarte.back().id == 99 and gm.pilha_descarte.back().get("efeito_usado", false), "a Simples Troca da IA foi para o descarte gasta")
	checar(gm.estado_atual == gm.State.FIM_JOGO, "e bateu com a mão completa")
	await fechar(gm)

	# Turno normal: IA mantém 9 cartas e não descarta o que pegou do descarte
	gm = await nova_partida(HUMANO_FRACO, [1, 2, 17, 18, 33, 46, 70, 82, 90], [60, 3])
	gm.mudar_estado(gm.State.TURNO_IA)
	await gm.turno_ia_terminou
	checar(gm.mao_ia.size() == 9, "IA termina o turno com 9 cartas")
	checar(3 in ids_mao(gm.mao_ia), "IA pegou a carta útil do descarte e ficou com ela")
	checar(gm.pilha_descarte.back().id != 3, "não descartou a carta que acabou de pegar")
	checar(gm.estado_atual == gm.State.TURNO_HUMANO_COMPRA and "Computador pegou" in gm.label_status.text, "mostra para o humano o que a IA fez")
	await fechar(gm)


func esperar_fim(gm):
	var limite = 400
	while gm.estado_atual == gm.State.TURNO_IA and limite > 0:
		await process_frame
		limite -= 1


# ---------------------------------------------------------------- partidas inteiras

# O humano é jogado pelas mesmas decisões da IA, usando os comandos do jogo.
func jogar_turno_humano(gm):
	var mao = gm.dados_da_mao(gm.mao_humano)
	if Regras.tem_batida(mao):
		gm._on_btn_bater()
		return
	var e = IA.escolher_compra(mao, gm.pilha_descarte)
	match e.tipo:
		"descarte":
			gm._comprar_do_descarte()
		"simples_troca", "dupla_troca":
			gm.iniciar_troca(e.tipo)
			for f in gm.get_children():
				if f is SeletorDescarte:
					f.queue_free()
			gm.confirmar_troca(e.indices)
		_:
			gm._comprar_do_monte()
	if gm.estado_atual != gm.State.TURNO_HUMANO_ACAOPRINCIPAL:
		return
	if Regras.tem_batida(gm.dados_da_mao(gm.mao_humano)):
		gm._on_btn_bater()
		return
	var proibidos = []
	for c in gm.cartas_bloqueadas:
		proibidos.append(c.dados_carta.id)
	var d = IA.melhor_descarte(gm.dados_da_mao(gm.mao_humano), proibidos)
	for c in gm.mao_humano:
		if c.dados_carta.id == d.carta.id:
			gm.realizar_descarte(c)
			return


func cartas_conservadas(gm) -> bool:
	var ids = {}
	var n = 0
	for c in gm.mao_humano + gm.mao_ia:
		ids[c.dados_carta.id] = true
		n += 1
	for c in gm.monte_compra + gm.pilha_descarte:
		ids[c.id] = true
		n += 1
	return n == 104 and ids.size() == 104


func testar_partidas_simuladas():
	print("Partidas simuladas (%d):" % PARTIDAS_SIMULADAS)
	var vitorias = {"humano": 0, "ia": 0, "empate": 0, "sem_fim": 0}
	var trocas_usadas_ia = 0
	var conservou = true
	var maos_ok = true
	var turnos_total = 0

	for p in range(PARTIDAS_SIMULADAS):
		var gm = load(CENA_MAIN).instantiate()
		root.add_child(gm)
		await process_frame
		gm.velocidade_ia = 0.001
		var turnos = 0
		while gm.estado_atual != gm.State.FIM_JOGO and turnos < 150:
			if gm.estado_atual == gm.State.TURNO_HUMANO_COMPRA:
				jogar_turno_humano(gm)
			if gm.estado_atual == gm.State.TURNO_IA:
				await gm.turno_ia_terminou
				if "Troca" in gm.resumo_ia:
					trocas_usadas_ia += 1
			if gm.estado_atual != gm.State.FIM_JOGO:
				if not cartas_conservadas(gm):
					conservou = false
				if gm.mao_humano.size() != 9 or gm.mao_ia.size() != 9:
					maos_ok = false
			turnos += 1
			await process_frame
		turnos_total += turnos
		var texto = gm.label_status.text
		if gm.estado_atual != gm.State.FIM_JOGO:
			vitorias.sem_fim += 1
		elif "Empate" in texto:
			vitorias.empate += 1
		elif "Computador" in texto:
			vitorias.ia += 1
		else:
			vitorias.humano += 1
		await fechar(gm)

	print("    resultado: %s, média de %.1f rodadas, IA usou troca %d vez(es)" % [vitorias, float(turnos_total) / PARTIDAS_SIMULADAS, trocas_usadas_ia])
	checar(conservou, "nenhuma carta some ou duplica durante as partidas (104 sempre)")
	checar(maos_ok, "as duas mãos ficam com 9 cartas ao fim de cada rodada")
	checar(vitorias.ia + vitorias.humano > 0, "as partidas terminam com alguém batendo")
	checar(vitorias.ia > 0, "a IA consegue vencer")
