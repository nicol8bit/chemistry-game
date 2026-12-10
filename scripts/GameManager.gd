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

# Emitido sempre que a IA termina um turno (inclusive um turno perdido)
signal turno_ia_terminou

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

# Batida falsa: o jogador perde o PRÓXIMO turno
var pular_turno_humano = false
var pular_turno_ia = false
var batida_falsa_neste_turno = false # impede bater de novo no mesmo turno

# Multiplica as pausas da IA (os testes usam um valor pequeno)
var velocidade_ia := 1.0

# Resumo do que a IA fez no último turno (mostrado na vez do humano)
var resumo_ia := ""

# Cores das bordas quando "Mostrar trincas" está ligado (uma cor por trinca)
const CORES_TRINCAS = [Color(0.3, 1.0, 0.4), Color(0.3, 0.85, 1.0), Color(1.0, 0.45, 0.85), Color(1.0, 0.6, 0.2)]
var mostrar_trincas := false
var check_trincas: CheckButton
var tela_fim: TelaFim = null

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

	add_child(ZoomCarta.new())
	criar_controles_extras()
	# Soltar uma carta no espaço vazio da mão: vai para a ponta mais próxima
	node_mao_humano.set_drag_forwarding(Callable(), _pode_soltar_na_mao, _soltar_na_mao)

	iniciar_jogo()

func criar_controles_extras():
	# "Mostrar trincas": destaca as trincas já formadas na mão (desligado por padrão)
	check_trincas = CheckButton.new()
	check_trincas.text = "Mostrar trincas"
	check_trincas.add_theme_font_size_override("font_size", 15)
	check_trincas.tooltip_text = "Destaca com cores as trincas que você já formou."
	check_trincas.toggled.connect(func(ligado):
		mostrar_trincas = ligado
		atualizar_destaque_trincas())
	node_monte_compra.get_parent().add_child(check_trincas)

	# Botão de regras no canto
	var btn_regras = Button.new()
	btn_regras.text = "?"
	btn_regras.tooltip_text = "Regras do jogo"
	btn_regras.add_theme_font_size_override("font_size", 22)
	btn_regras.position = Vector2(12, 12)
	btn_regras.custom_minimum_size = Vector2(44, 44)
	btn_regras.pressed.connect(func(): add_child(PainelRegras.new()))
	add_child(btn_regras)

func _pode_soltar_na_mao(_posicao, dados) -> bool:
	return dados is Carta and dados.arrastavel and dados.get_parent() == node_mao_humano

func _soltar_na_mao(posicao, dados):
	var primeira = node_mao_humano.get_child(0)
	if posicao.x < primeira.position.x:
		node_mao_humano.move_child(dados, 0)
	else:
		node_mao_humano.move_child(dados, node_mao_humano.get_child_count() - 1)

# Pinta uma borda colorida em cada trinca formada (se "Mostrar trincas" estiver ligado)
func atualizar_destaque_trincas():
	var cor_por_id = {}
	if mostrar_trincas:
		var trincas = Regras.encontrar_trincas(dados_da_mao(mao_humano))
		for i in range(trincas.size()):
			for d in trincas[i]:
				cor_por_id[d.id] = CORES_TRINCAS[i % CORES_TRINCAS.size()]
	for c in mao_humano:
		var id = c.dados_carta.id
		c.destacar(cor_por_id.has(id), cor_por_id.get(id, Color.WHITE))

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
			batida_falsa_neste_turno = false
			if pular_turno_humano:
				pular_turno_humano = false
				mudar_estado(State.TURNO_IA)
				label_status.text = "Você perdeu este turno por causa da Batida falsa. Vez do Computador..."
				return
			atualizar_botoes()
			label_status.text = "Sua vez! Compre do Monte ou do Descarte, ou use uma carta de Troca."
			if resumo_ia != "":
				label_status.text = "Computador %s\nSua vez!" % resumo_ia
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
	# A Batida pode ser declarada em qualquer momento do turno (antes ou depois de comprar)
	var turno_humano = estado_atual in [State.TURNO_HUMANO_COMPRA, State.TURNO_HUMANO_ACAOPRINCIPAL]
	btn_bater.disabled = not turno_humano or batida_falsa_neste_turno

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

# Compra uma carta do monte. Retorna false se não houver mais cartas para comprar.
func comprar_carta(lista_mao, node_pai, oculta: bool = false) -> bool:
	if monte_compra.is_empty():
		refazer_monte()
		if monte_compra.is_empty():
			return false # nem o descarte tem cartas para refazer o monte

	var dados_carta = monte_compra.pop_back()
	adicionar_na_mao(dados_carta, lista_mao, node_pai, oculta)
	atualizar_visual_monte()
	return true

# Refaz o monte com o descarte embaralhado, deixando só a carta do topo no descarte
func refazer_monte():
	if pilha_descarte.size() <= 1:
		return
	var topo = pilha_descarte.pop_back()
	monte_compra = pilha_descarte.duplicate()
	monte_compra.shuffle()
	pilha_descarte.clear()
	pilha_descarte.append(topo)
	atualizar_visual_descarte()
	atualizar_visual_monte()

# resultado: "vitoria" (humano), "derrota" (IA venceu) ou "empate"
func encerrar_partida(mensagem: String, resultado: String = "empate"):
	estado_atual = State.FIM_JOGO
	atualizar_botoes()
	label_status.text = mensagem
	# Mostra a janela de fim depois de um instante, para dar tempo de ver a mesa
	get_tree().create_timer(1.2 * velocidade_ia).timeout.connect(_mostrar_tela_fim.bind(resultado, mensagem))

func _mostrar_tela_fim(resultado: String, mensagem: String):
	if tela_fim != null:
		return
	ZoomCarta.esconder_global()
	tela_fim = TelaFim.new()
	add_child(tela_fim)
	tela_fim.abrir(resultado, mensagem)

func adicionar_na_mao(dados_carta, lista_mao, node_pai, oculta: bool = false):
	var carta_v = instanciar_carta_visual(dados_carta, node_pai)
	carta_v.set_oculta(oculta)
	if oculta:
		carta_v.desabilitar_clique()
	carta_v.carta_clicada.connect(_on_carta_clicada)
	lista_mao.append(carta_v)
	if lista_mao == mao_humano:
		carta_v.arrastavel = true
		atualizar_destaque_trincas()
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
	if not comprar_carta(mao_humano, node_mao_humano):
		encerrar_partida("Empate! Acabaram as cartas do monte e do descarte.")
		return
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

	var pegas = executar_troca(mao_humano, node_mao_humano, carta_troca_atual, indices, false)
	cartas_bloqueadas.append_array(pegas)
	var nomes = []
	for c in pegas:
		nomes.append(c.dados_carta.get("nome", "?"))

	var tipo = tipo_troca_atual
	carta_troca_atual = null
	tipo_troca_atual = ""

	if tipo == "simples_troca":
		# A Simples Troca encerra o turno imediatamente
		mudar_estado(State.TURNO_IA)
	else:
		mudar_estado(State.TURNO_HUMANO_ACAOPRINCIPAL)
		label_status.text = "Dupla Troca: você pegou %s. Agora descarte 1 carta." % " e ".join(nomes)

# Executa uma troca para qualquer jogador. Retorna as cartas visuais que entraram na mão.
# indices: posições escolhidas na pilha_descarte (antes de a troca entrar nela)
func executar_troca(mao: Array, node_mao, carta_troca, indices: Array, oculta: bool) -> Array:
	# 1. Tira as cartas escolhidas da pilha (do maior índice para o menor, para não deslocar)
	var ordenados = indices.duplicate()
	ordenados.sort()
	ordenados.reverse()
	var escolhidas = []
	for i in ordenados:
		escolhidas.append(pilha_descarte[i])
		pilha_descarte.remove_at(i)

	# 2. A carta de troca sai da mão, perde a habilidade e vai para o descarte
	mao.erase(carta_troca)
	var dados_troca = carta_troca.dados_carta
	marcar_troca_como_gasta(dados_troca)
	carta_troca.queue_free()
	if mao == mao_humano:
		atualizar_destaque_trincas()
	adicionar_ao_descarte(dados_troca)

	# 3. As cartas escolhidas entram na mão
	var pegas = []
	for dados in escolhidas:
		pegas.append(adicionar_na_mao(dados, mao, node_mao, oculta))
	return pegas

func realizar_descarte(carta_visual):
	if carta_visual in cartas_bloqueadas:
		label_status.text = "Você não pode descartar uma carta que pegou do descarte neste turno."
		return

	mao_humano.erase(carta_visual)
	var dados = carta_visual.dados_carta
	marcar_troca_como_gasta(dados)
	carta_visual.queue_free()
	atualizar_destaque_trincas()

	adicionar_ao_descarte(dados)
	mudar_estado(State.TURNO_IA)

# IA
# Joga o turno da IA e avisa quando termina (por qualquer motivo: fim normal,
# turno perdido, vitória ou empate)
func jogada_da_ia():
	await _executar_turno_ia()
	turno_ia_terminou.emit()

func _executar_turno_ia():
	await get_tree().create_timer(1.5 * velocidade_ia).timeout
	if estado_atual != State.TURNO_IA:
		return

	if pular_turno_ia:
		pular_turno_ia = false
		label_status.text = "O Computador perdeu este turno (Batida falsa)."
		await get_tree().create_timer(1.0 * velocidade_ia).timeout
		if estado_atual == State.TURNO_IA:
			mudar_estado(State.TURNO_HUMANO_COMPRA)
		return

	# A IA bate assim que tiver 3 trincas (a Batida pode ser em qualquer momento do turno)
	if ia_tenta_bater():
		return

	# 1. Início do turno: monte, topo do descarte ou carta de troca
	var escolha = IA.escolher_compra(dados_da_mao(mao_ia), pilha_descarte)
	var bloqueadas_ia = [] # ids que a IA pegou do descarte e não pode descartar
	var resumo = []

	match escolha.tipo:
		"descarte":
			var dados_topo = pilha_descarte.pop_back()
			atualizar_visual_descarte()
			adicionar_na_mao(dados_topo, mao_ia, node_mao_ia, true)
			bloqueadas_ia.append(dados_topo.id)
			resumo.append("pegou %s do descarte" % dados_topo.get("nome", "?"))
		"simples_troca", "dupla_troca":
			var carta_troca = null
			for c in mao_ia:
				if c.dados_carta.id == escolha.troca.id:
					carta_troca = c
			var pegas = executar_troca(mao_ia, node_mao_ia, carta_troca, escolha.indices, true)
			for c in pegas:
				bloqueadas_ia.append(c.dados_carta.id)
			var qtd = pegas.size()
			resumo.append("usou %s e pegou %d carta%s do descarte" % [NOME_TROCA[escolha.tipo], qtd, "s" if qtd > 1 else ""])
		_:
			if not comprar_carta(mao_ia, node_mao_ia, true):
				encerrar_partida("Empate! Acabaram as cartas do monte e do descarte.")
				return
			resumo.append("comprou do monte")

	label_status.text = "Computador %s..." % resumo[0]
	await get_tree().create_timer(1.0 * velocidade_ia).timeout
	if estado_atual != State.TURNO_IA:
		return

	if ia_tenta_bater():
		return

	# 2. Descarte (a Simples Troca encerra o turno sem descartar)
	if escolha.tipo != "simples_troca":
		var melhor = IA.melhor_descarte(dados_da_mao(mao_ia), bloqueadas_ia)
		var carta_descarte = null
		for c in mao_ia:
			if c.dados_carta.id == melhor.carta.id:
				carta_descarte = c
		mao_ia.erase(carta_descarte)
		var dados = carta_descarte.dados_carta
		marcar_troca_como_gasta(dados)
		carta_descarte.queue_free()
		adicionar_ao_descarte(dados) # a carta descartada fica visível no topo do descarte

	resumo_ia = resumo[0] + "."
	mudar_estado(State.TURNO_HUMANO_COMPRA)

func ia_tenta_bater() -> bool:
	if verificar_vitoria(mao_ia):
		for c in mao_ia:
			c.set_oculta(false) # mostra a mão vencedora
		encerrar_partida("O Computador bateu com 3 trincas e venceu!", "derrota")
		return true
	return false

# VITÓRIA
func _on_btn_bater():
	if btn_bater.disabled:
		return
	if verificar_vitoria(mao_humano):
		encerrar_partida("Você bateu com 3 trincas e venceu!", "vitoria")
	else:
		# Batida falsa: o jogador termina o turno atual normalmente e perde o próximo
		pular_turno_humano = true
		batida_falsa_neste_turno = true
		atualizar_botoes()
		var trincas = contar_trincas(dados_da_mao(mao_humano))
		label_status.text = "Batida falsa! Você tem %d trinca(s). Termine este turno: você vai perder o próximo." % trincas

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
