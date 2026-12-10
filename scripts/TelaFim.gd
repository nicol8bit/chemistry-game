class_name TelaFim
extends Control

# Janela de fim de partida: resultado + "Jogar novamente" / "Menu inicial".
# A mesa continua visível por trás (a mão do Computador fica revelada se ele vencer).

const CENA_MENU = "res://scenes/Menu.tscn"

const TITULOS = {
	"vitoria": ["Você venceu!", Color(0.45, 1.0, 0.45)],
	"derrota": ["O Computador venceu", Color(1.0, 0.5, 0.45)],
	"empate": ["Empate", Color(1.0, 0.85, 0.2)],
}

var btn_jogar_novamente: Button
var btn_menu: Button


func _init():
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var fundo = ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.55)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)


func abrir(resultado: String, mensagem: String):
	var centro = CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var painel = PanelContainer.new()
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.2, 0.08, 0.3)
	estilo.border_color = TITULOS[resultado][1]
	estilo.set_border_width_all(4)
	estilo.set_corner_radius_all(14)
	estilo.set_content_margin_all(28)
	painel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(painel)

	var coluna = VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 16)
	painel.add_child(coluna)

	var titulo = Label.new()
	titulo.text = TITULOS[resultado][0]
	titulo.add_theme_font_size_override("font_size", 40)
	titulo.add_theme_color_override("font_color", TITULOS[resultado][1])
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(titulo)

	var texto = Label.new()
	texto.text = mensagem
	texto.add_theme_font_size_override("font_size", 20)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.custom_minimum_size = Vector2(420, 0)
	coluna.add_child(texto)

	var botoes = HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 20)
	coluna.add_child(botoes)

	btn_jogar_novamente = Button.new()
	btn_jogar_novamente.text = "Jogar novamente"
	btn_jogar_novamente.custom_minimum_size = Vector2(190, 48)
	btn_jogar_novamente.add_theme_font_size_override("font_size", 20)
	btn_jogar_novamente.pressed.connect(func(): get_tree().reload_current_scene())
	botoes.add_child(btn_jogar_novamente)

	btn_menu = Button.new()
	btn_menu.text = "Menu inicial"
	btn_menu.custom_minimum_size = Vector2(160, 48)
	btn_menu.add_theme_font_size_override("font_size", 20)
	btn_menu.pressed.connect(func(): get_tree().change_scene_to_file(CENA_MENU))
	botoes.add_child(btn_menu)
