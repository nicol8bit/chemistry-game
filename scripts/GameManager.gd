class_name GameManager
extends Node

enum State {
	INICIO_JOGO,
	TURNO_HUMANO_COMPRA,        # comprar do monte/descarte OU usar uma carta de troca
	TURNO_HUMANO_ESCOLHA_TROCA, # janela de escolha no descarte aberta
	TURNO_HUMANO_ACAOPRINCIPAL, # descartar uma carta
	TURNO_IA,
	FIM_JOGO
}

# Quantas cartas cada troca pega do descarte
const CARTAS_POR_TROCA = {"simples_troca": 1, "dupla_troca": 2}
const NOME_TROCA = {"simples_troca": "Simples Troca", "dupla_troca": "Dupla Troca"}

@export var cena_carta: PackedScene

var baralho = Baralho.new()
var estado_atual = State.INICIO_JOGO

var monte_compra = []
var pilha_descarte = []

var mao_humano = []
var mao_ia = []

# Troca em andamento (carta visual da mão do humano)
var carta_troca_atual = null
var tipo_troca_atual = ""

# Cartas pegas do descarte neste turno: não podem ser descartadas no mesmo turno (regra do PDF)
var cartas_bloqueadas = []

@onready var node_mao_humano = $VBoxContainer/MaoHumano
@onready var node_mao_ia = $VBoxContainer/MaoIA
@onready var node_monte_compra = $VBoxContainer/Mesa/MonteCompra/MonteHolder
@onready var node_pilha_descarte = $VBoxContainer/Mesa/PilhaDescarte/DescarteHolder
@onready var label_status = $VBoxContainer/Mesa/StatusInfo/StatusLabel

@onready var btn_simples_troca = $VBoxContainer/Mesa/StatusInfo/BtnSimplesTroca
@onready var btn_dupla_troca = $VBoxContainer/Mesa/StatusInfo/BtnDuplaTroca
@onready var btn_bater = $VBoxContainer/Mesa/StatusInfo/BtnBater

func _ready():
	btn_simples_troca.pressed.connect(_on_btn_simples_troca)
	btn_dupla_troca.pressed.connect(_on_btn_dupla_troca)
	btn_bater.pressed.connect(_on_btn_bater)

	iniciar_jogo()

func iniciar_jogo():
	monte_compra = baralho.embaralhar()
	pilha_descarte.clear()

	for i in range(9):
		comprar_carta(mao_humano, node_mao_humano)
		comprar_carta(mao_ia, node_mao_ia, true) # true para ocultar a carta

	atualizar_visual_monte()

	mudar_estado(State.TURNO_HUMANO_COMPRA)

func mudar_estado(novo_estado: State):
	estado_atual = novo_estado
	atualizar_botoes()

	match estado_atual:
		State.TURNO_HUMANO_COMPRA:
			cartas_bloqueadas.clear()
			label_status.text = "Sua vez! Compre do Monte ou do Descarte, ou use uma carta de Troca."
		State.TURNO_HUMANO_ESCOLHA_TROCA:
			label_status.text = "Escolha as cartas no descarte."
		State.TURNO_HUMANO_ACAOPRINCIPAL:
			label_status.text = "Descarte uma carta."
		State.TURNO_IA:
			label_status.text = "Vez do Computador jogando..."
			jogada_da_ia()
		State.FIM_JOGO:
			pass

func atualizar_botoes():
	var na_compra = estado_atual == State.TURNO_HUMANO_COMPRA
	btn_simples_troca.disabled = not (na_compra and pode_usar_troca("simples_troca"))
	btn_dupla_troca.disabled = not (na_compra and pode_usar_troca("dupla_troca"))
	btn_bater.disabled = (estado_atual != State.TURNO_HUMANO_ACAOPRINCIPAL)

# A troca substitui a compra: só pode ser usada no início do turno,
# se houver uma troca ainda não gasta na mão e cartas suficientes no descarte.
func pode_usar_troca(tipo: String) -> bool:
	return buscar_carta_troca(mao_humano, tipo) != null and pilha_descarte.size() >= CARTAS_POR_TROCA[tipo]

# Retorna a primeira carta de troca do tipo pedido que ainda não foi gasta (ou null)
func buscar_carta_troca(mao: Array, tipo: String):
	for c in mao:
		var d = c.dados_carta
		if d.get("tipo_carta") == "especial" and d.get("subtipo_especial") == tipo and not d.get("efeito_usado", false):
			return c
	return null

func tem_carta_especial(tipo: String) -> bool:
	return buscar_carta_troca(mao_humano, tipo) != null

func comprar_carta(lista_mao, node_pai, oculta: bool = false):
	if monte_compra.is_empty():
		# Refazer o monte com o descarte, exceto a carta do topo
		var topo = pilha_descarte.pop_back()
		monte_compra = pilha_descarte.duplicate()
		monte_compra.shuffle()
		pilha_descarte.clear()
		pilha_descarte.append(topo)
		atualizar_visual_descarte()
		if monte_compra.is_empty():
			return # Fim de jogo por falta de cartas

	var dados_carta = monte_compra.pop_back()
	adicionar_na_mao(dados_carta, lista_mao, node_pai, oculta)
	atualizar_visual_monte()

func adicionar_na_mao(dados_carta, lista_mao, node_pai, oculta: bool = false):
	var carta_v = instanciar_carta_visual(dados_carta, node_pai)
	carta_v.set_oculta(oculta)
	if oculta:
		carta_v.desabilitar_clique()
	carta_v.carta_clicada.connect(_on_carta_clicada)
	lista_mao.append(carta_v)
	return carta_v

func atualizar_visual_monte():
	limpar_node(node_monte_compra)
	if not monte_compra.is_empty():
		var carta_verso = instanciar_carta_visual(monte_compra.back(), node_monte_compra)
		carta_verso.set_oculta(true)

func atualizar_visual_descarte():
	limpar_node(node_pilha_descarte)
	if not pilha_descarte.is_empty():
		var topo = instanciar_carta_visual(pilha_descarte.back(), node_pilha_descarte)
		topo.tooltip_text = "%d carta(s) no descarte" % pilha_descarte.size()

func instanciar_carta_visual(dados, node_pai):
	var carta = cena_carta.instantiate()
	node_pai.add_child(carta)
	carta.inicializar(dados)
	return carta

func limpar_node(node):
	for child in node.get_children():
		child.queue_free()

func adicionar_ao_descarte(dados_carta):
	pilha_descarte.append(dados_carta)
	atualizar_visual_descarte()

# INTERAÇÕES
func _on_carta_clicada(carta_visual):
	if estado_atual == State.TURNO_HUMANO_ACAOPRINCIPAL:
		if carta_visual in mao_humano:
			realizar_descarte(carta_visual)

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if estado_atual == State.TURNO_HUMANO_COMPRA:
			var mouse_pos = node_monte_compra.get_global_mouse_position()
			if node_monte_compra.get_global_rect().has_point(mouse_pos):
				_comprar_do_monte()
			elif node_pilha_descarte.get_global_rect().has_point(mouse_pos):
				_comprar_do_descarte()

func _comprar_do_monte():
	comprar_carta(mao_humano, node_mao_humano)
	mudar_estado(State.TURNO_HUMANO_ACAOPRINCIPAL)

func _comprar_do_descarte():
	if not pilha_descarte.is_empty():
		var dados = pilha_descarte.pop_back()
		atualizar_visual_descarte()
		var carta_v = adicionar_na_mao(dados, mao_humano, node_mao_humano)
		cartas_bloqueadas.append(carta_v)
		mudar_estado(State.TURNO_HUMANO_ACAOPRINCIPAL)

# TROCAS
# Regra digital: a troca é usada NO LUGAR da compra.
#   Simples Troca: a troca vai para o descarte (gasta), o jogador pega 1 carta
#                  de qualquer posição do descarte e o turno acaba. Mão: 9 -> 9.
#   Dupla Troca:   a troca vai para o descarte (gasta, conta como 1º descarte),
#                  o jogador pega 2 cartas e descarta mais 1. Mão: 9 -> 9.
func _on_btn_simples_troca():
	iniciar_troca("simples_troca")

func _on_btn_dupla_troca():
	iniciar_troca("dupla_troca")

func iniciar_troca(tipo: String):
	if estado_atual != State.TURNO_HUMANO_COMPRA or not pode_usar_troca(tipo):
		return
	carta_troca_atual = buscar_carta_troca(mao_humano, tipo)
	tipo_troca_atual = tipo
	mudar_estado(State.TURNO_HUMANO_ESCOLHA_TROCA)

	var seletor = SeletorDescarte.new()
	add_child(seletor)
	seletor.abrir(pilha_descarte, CARTAS_POR_TROCA[tipo], cena_carta, NOME_TROCA[tipo])
	seletor.confirmado.connect(confirmar_troca)
	seletor.cancelado.connect(cancelar_troca)

func cancelar_troca():
	carta_troca_atual = null
	tipo_troca_atual = ""
	mudar_estado(State.TURNO_HUMANO_COMPRA)

# indices: posições escolhidas na pilha_descarte (antes de a troca entrar nela)
func confirmar_troca(indices: Array):
	if carta_troca_atual == null or indices.size() != CARTAS_POR_TROCA[tipo_troca_atual]:
		return

	# 1. Tira as cartas escolhidas da pilha (do maior índice para o menor, para não deslocar)
	var ordenados = indices.duplicate()
	ordenados.sort()
	ordenados.reverse()
	var escolhidas = []
	for i in ordenados:
		escolhidas.append(pilha_descarte[i])
		pilha_descarte.remove_at(i)

	# 2. A carta de troca sai da mão, perde a habilidade e vai para o descarte
	mao_humano.erase(carta_troca_atual)
	var dados_troca = carta_troca_atual.dados_carta
	marcar_troca_como_gasta(dados_troca)
	carta_troca_atual.queue_free()
	adicionar_ao_descarte(dados_troca)

	# 3. As cartas escolhidas entram na mão
	var nomes = []
	for dados in escolhidas:
		cartas_bloqueadas.append(adicionar_na_mao(dados, mao_humano, node_mao_humano))
		nomes.append(dados.get("nome", "?"))

	var tipo = tipo_troca_atual
	carta_troca_atual = null
	tipo_troca_atual = ""

	if tipo == "simples_troca":
		# A Simples Troca encerra o turno imediatamente
		mudar_estado(State.TURNO_IA)
	else:
		mudar_estado(State.TURNO_HUMANO_ACAOPRINCIPAL)
		label_status.text = "Dupla Troca: você pegou %s. Agora descarte 1 carta." % " e ".join(nomes)

func realizar_descarte(carta_visual):
	if carta_visual in cartas_bloqueadas:
		label_status.text = "Você não pode descartar uma carta que pegou do descarte neste turno."
		return

	mao_humano.erase(carta_visual)
	var dados = carta_visual.dados_carta
	marcar_troca_como_gasta(dados)
	carta_visual.queue_free()

	adicionar_ao_descarte(dados)
	mudar_estado(State.TURNO_IA)

# IA
func jogada_da_ia():
	await get_tree().create_timer(1.5).timeout

	# Verifica se a IA pode bater
	if verificar_vitoria(mao_ia):
		label_status.text = "IA Venceu!"
		mudar_estado(State.FIM_JOGO)
		return

	# IA compra do monte
	comprar_carta(mao_ia, node_mao_ia, true)
	await get_tree().create_timer(1.0).timeout

	# IA descarta a primeira carta que não ajuda nas trincas
	var carta_descarte = mao_ia.pick_random()
	mao_ia.erase(carta_descarte)
	var dados = carta_descarte.dados_carta
	marcar_troca_como_gasta(dados)
	carta_descarte.queue_free()

	adicionar_ao_descarte(dados)

	mudar_estado(State.TURNO_HUMANO_COMPRA)

# VITÓRIA
func _on_btn_bater():
	if verificar_vitoria(mao_humano):
		label_status.text = "Você venceu!"
		mudar_estado(State.FIM_JOGO)
	else:
		label_status.text = "Batida Falsa! Você perde um turno."
		mudar_estado(State.TURNO_IA) # Pula o turno atual ou a próxima rodada

func verificar_vitoria(mao) -> bool:
	return Regras.tem_batida(dados_da_mao(mao))

func dados_da_mao(mao) -> Array:
	var dados_mao = []
	for c in mao:
		dados_mao.append(c.dados_carta)
	return dados_mao

func contar_trincas(dados_mao: Array) -> int:
	return Regras.contar_trincas(dados_mao)

#Marcar cartas de troca como utilizadas
func marcar_troca_como_gasta(dados_carta: Dictionary):
	var subtipo = dados_carta.get("subtipo_especial", "")
	if subtipo == "simples_troca" or subtipo == "dupla_troca":
		dados_carta["efeito_usado"] = true
