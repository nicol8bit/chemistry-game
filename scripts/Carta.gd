class_name Carta
extends TextureRect

# Clique simples na carta (botão solto sem ter arrastado)
signal carta_clicada(carta_visual)

const COR_TROCA_GASTA = Color(0.5, 0.5, 0.5)

var dados_carta: Dictionary = {}

@onready var nome_carta: Label = $NomeCarta

var arte_frente: Texture2D = null
var arte_verso: Texture2D = preload("res://artes_cartas/back/row-1-column-1.png")
var oculta: bool = false

var selecionavel: bool = true

# Pode ser arrastada para reorganizar a mão (só cartas da mão do humano)
var arrastavel: bool = false
var _arrastou: bool = false
var _sendo_arrastada: bool = false

var destacada: bool = false
var cor_destaque: Color = Color.WHITE
var borda: Panel = null

func _ready():
	pivot_offset = custom_minimum_size / 2.0
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func inicializar(dados: Dictionary):
	dados_carta = dados

	if dados_carta.has("caminho_arte"):
		arte_frente = load(dados_carta.caminho_arte)
		if not arte_frente:
			print("arquivo de arte não encontrado: ", dados_carta.caminho_arte)

	if dados_carta.has("nome") and nome_carta:
		nome_carta.text = dados_carta.nome

	atualizar_visual()

func set_oculta(valor: bool):
	oculta = valor
	atualizar_visual()

func atualizar_visual():
	if oculta:
		self.texture = arte_verso
	else:
		self.texture = arte_frente

	if nome_carta:
		nome_carta.visible = false

	# Troca gasta fica acinzentada; a carta que está sendo arrastada fica transparente
	if not oculta and troca_gasta():
		modulate = COR_TROCA_GASTA
	else:
		modulate = Color.WHITE
	if _sendo_arrastada:
		modulate.a = 0.35

	# Destaque (seleção ou trinca): borda colorida em volta da carta
	if destacada:
		if borda == null:
			borda = Panel.new()
			borda.set_anchors_preset(Control.PRESET_FULL_RECT)
			borda.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(borda)
		var estilo = StyleBoxFlat.new()
		estilo.draw_center = false
		estilo.border_color = cor_destaque
		estilo.set_border_width_all(5)
		estilo.set_corner_radius_all(6)
		estilo.set_expand_margin_all(3)
		borda.add_theme_stylebox_override("panel", estilo)
		borda.visible = true
	elif borda != null:
		borda.visible = false

	if not oculta and dados_carta.get("tipo_carta") == "especial":
		tooltip_text = dados_carta.get("habilidade", "")
		if troca_gasta():
			tooltip_text = "Habilidade já usada: esta carta não pode mais ser ativada."
	else:
		tooltip_text = ""

func troca_gasta() -> bool:
	return dados_carta.get("efeito_usado", false)

func destacar(valor: bool, cor: Color = Color(1.0, 0.85, 0.2)):
	destacada = valor
	cor_destaque = cor
	atualizar_visual()

# O clique vale quando o botão é SOLTO, para não confundir com o início de um arraste
func _gui_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_arrastou = false
		elif not _arrastou:
			carta_clicada.emit(self)

# ARRASTAR E SOLTAR (reorganizar a mão)
func _get_drag_data(_posicao):
	if not arrastavel or oculta:
		return null
	_arrastou = true
	_sendo_arrastada = true
	ZoomCarta.esconder_global()

	var imagem = TextureRect.new()
	imagem.texture = texture
	imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagem.size = size * 1.1
	imagem.position = -imagem.size / 2.0
	imagem.rotation_degrees = 4
	var previa = Control.new()
	previa.add_child(imagem)
	set_drag_preview(previa)

	atualizar_visual()
	return self

func _can_drop_data(_posicao, dados) -> bool:
	return arrastavel and dados is Carta and dados != self and dados.get_parent() == get_parent()

# Solta a carta arrastada antes ou depois desta, conforme o lado em que o mouse está
# (posicao vem em coordenadas locais da carta)
func _drop_data(posicao, dados):
	var destino = get_index()
	if posicao.x > size.x / 2.0:
		destino += 1
	if dados.get_index() < destino:
		destino -= 1
	get_parent().move_child(dados, destino)

func _notification(what):
	if what == NOTIFICATION_DRAG_END and _sendo_arrastada:
		_sendo_arrastada = false
		atualizar_visual()

# ZOOM ao passar o mouse
func _on_mouse_entered():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.08, 1.08), 0.12).set_trans(Tween.TRANS_SINE)
	if not oculta and not get_viewport().gui_is_dragging():
		ZoomCarta.mostrar_global(self)

func _on_mouse_exited():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_SINE)
	ZoomCarta.esconder_global(self)

func _exit_tree():
	ZoomCarta.esconder_global(self)

func desabilitar_clique():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func habilitar_clique():
	mouse_filter = Control.MOUSE_FILTER_STOP
