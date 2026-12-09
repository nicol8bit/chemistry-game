class_name Carta
extends TextureRect

signal carta_clicada(carta_visual)

var dados_carta: Dictionary = {}

@onready var nome_carta: Label = $NomeCarta

var arte_frente: Texture2D = null
var arte_verso: Texture2D = preload("res://artes_cartas/back/row-1-column-1.png")
var oculta: bool = false

var selecionavel: bool = true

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

const COR_TROCA_GASTA = Color(0.5, 0.5, 0.5)

var destacada: bool = false
var cor_destaque: Color = Color.WHITE
var borda: Panel = null

func atualizar_visual():
	if oculta:
		self.texture = arte_verso
	else:
		self.texture = arte_frente
		
	if nome_carta:
		nome_carta.visible = false

	# Troca gasta fica acinzentada
	if not oculta and troca_gasta():
		modulate = COR_TROCA_GASTA
	else:
		modulate = Color.WHITE

	# Destaque (seleção): borda colorida em volta da carta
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

func _gui_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		emit_signal("carta_clicada", self)

func _on_mouse_entered():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.15, 1.15), 0.15).set_trans(Tween.TRANS_SINE)

func _on_mouse_exited():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.15).set_trans(Tween.TRANS_SINE)

func desabilitar_clique():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func habilitar_clique():
	mouse_filter = Control.MOUSE_FILTER_STOP
