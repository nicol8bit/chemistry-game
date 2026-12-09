extends Control

# Tela inicial: Jogar, Regras e Sair.

const CENA_JOGO = "res://scenes/Main.tscn"
const COR_FUNDO = Color(0.35, 0.15, 0.5)

var btn_jogar: Button
var btn_regras: Button
var btn_sair: Button


func _ready():
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var fundo = ColorRect.new()
	fundo.color = COR_FUNDO
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	# Cartas decorativas (uma de cada tipo de reação) atrás do título
	var enfeite = HBoxContainer.new()
	enfeite.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	enfeite.alignment = BoxContainer.ALIGNMENT_CENTER
	enfeite.add_theme_constant_override("separation", 14)
	enfeite.position = Vector2(-330, -190)
	enfeite.size = Vector2(660, 170)
	enfeite.modulate = Color(1, 1, 1, 0.9)
	for arte in [
		"res://artes_cartas/sintese/r1/row-1-column-3.png",
		"res://artes_cartas/simples_troca/r13/row-1-column-3.png",
		"res://artes_cartas/especiais/esp_joker/Joker1.png",
		"res://artes_cartas/dupla_troca/r7/row-1-column-3.png",
		"res://artes_cartas/decomposicao/r10/row-1-column-3.png",
	]:
		var img = TextureRect.new()
		img.texture = load(arte)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.custom_minimum_size = Vector2(110, 160)
		enfeite.add_child(img)
	add_child(enfeite)

	var centro = CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	centro.offset_bottom = -170
	add_child(centro)

	var coluna = VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 14)
	centro.add_child(coluna)

	var titulo = Label.new()
	titulo.text = "Pife das Combinações Químicas"
	titulo.add_theme_font_size_override("font_size", 46)
	titulo.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	titulo.add_theme_color_override("font_shadow_color", Color(0, 0, 0))
	titulo.add_theme_constant_override("shadow_offset_x", 3)
	titulo.add_theme_constant_override("shadow_offset_y", 3)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(titulo)

	var subtitulo = Label.new()
	subtitulo.text = "Forme 3 trincas de reações químicas antes do Computador!"
	subtitulo.add_theme_font_size_override("font_size", 20)
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(subtitulo)

	var espaco = Control.new()
	espaco.custom_minimum_size = Vector2(0, 10)
	coluna.add_child(espaco)

	btn_jogar = criar_botao("Jogar", coluna)
	btn_jogar.pressed.connect(func(): get_tree().change_scene_to_file(CENA_JOGO))
	btn_regras = criar_botao("Regras", coluna)
	btn_regras.pressed.connect(func(): add_child(PainelRegras.new()))
	btn_sair = criar_botao("Sair", coluna)
	btn_sair.pressed.connect(func(): get_tree().quit())
	btn_jogar.grab_focus.call_deferred()


func criar_botao(texto: String, pai: Control) -> Button:
	var b = Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(260, 52)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 22)
	pai.add_child(b)
	return b
