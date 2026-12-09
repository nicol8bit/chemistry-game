class_name SeletorDescarte
extends Control

# Janela para escolher cartas de qualquer posição da pilha de descarte
# (usada pela Simples Troca e pela Dupla Troca).
# Uso:
#   var seletor = SeletorDescarte.new()
#   add_child(seletor)
#   seletor.abrir(pilha_descarte, 2, cena_carta, "Dupla Troca")
#   seletor.confirmado.connect(...)   # recebe os índices escolhidos na pilha
#   seletor.cancelado.connect(...)

signal confirmado(indices: Array)
signal cancelado

const COR_SELECIONADA = Color(1.0, 0.85, 0.2)
const COLUNAS = 8

var quantidade := 1
var selecionados: Array = [] # índices na pilha de descarte
var cartas_visuais := {}     # carta visual -> índice na pilha

var label_titulo: Label
var label_contador: Label
var grade: GridContainer
var btn_confirmar: Button


func _init():
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP # bloqueia cliques na mesa por baixo

	var fundo = ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.8)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(fundo)

	var centro = CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var painel = PanelContainer.new()
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.2, 0.08, 0.3) # roxo escuro, combinando com a mesa
	estilo.border_color = Color(1.0, 0.85, 0.2)
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(12)
	painel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(painel)

	var margem = MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 16)
	painel.add_child(margem)

	var coluna = VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 12)
	margem.add_child(coluna)

	label_titulo = Label.new()
	label_titulo.add_theme_font_size_override("font_size", 22)
	label_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(label_titulo)

	var dica = Label.new()
	dica.text = "Clique nas cartas para selecionar. A primeira carta é o topo da pilha."
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(dica)

	var rolagem = ScrollContainer.new()
	rolagem.custom_minimum_size = Vector2(COLUNAS * 108, 330)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(rolagem)

	grade = GridContainer.new()
	grade.columns = COLUNAS
	grade.add_theme_constant_override("h_separation", 8)
	grade.add_theme_constant_override("v_separation", 8)
	rolagem.add_child(grade)

	label_contador = Label.new()
	label_contador.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(label_contador)

	var botoes = HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 20)
	coluna.add_child(botoes)

	var btn_cancelar = Button.new()
	btn_cancelar.text = "Cancelar"
	btn_cancelar.custom_minimum_size = Vector2(140, 40)
	btn_cancelar.pressed.connect(_on_cancelar)
	botoes.add_child(btn_cancelar)

	btn_confirmar = Button.new()
	btn_confirmar.text = "Confirmar"
	btn_confirmar.custom_minimum_size = Vector2(140, 40)
	btn_confirmar.pressed.connect(_on_confirmar)
	botoes.add_child(btn_confirmar)


func abrir(pilha: Array, qtd: int, cena_carta: PackedScene, titulo: String):
	quantidade = qtd
	selecionados.clear()
	cartas_visuais.clear()
	label_titulo.text = "%s: escolha %d carta%s do descarte" % [titulo, qtd, "s" if qtd > 1 else ""]

	# Mostra do topo (última carta descartada) para o fundo
	for i in range(pilha.size() - 1, -1, -1):
		var carta = cena_carta.instantiate()
		grade.add_child(carta)
		carta.inicializar(pilha[i])
		carta.carta_clicada.connect(_on_carta_clicada)
		cartas_visuais[carta] = i

	atualizar()


func _on_carta_clicada(carta):
	var indice = cartas_visuais[carta]
	if indice in selecionados:
		selecionados.erase(indice)
	elif selecionados.size() < quantidade:
		selecionados.append(indice)
	elif quantidade == 1:
		selecionados = [indice] # troca a seleção direto
	atualizar()


func atualizar():
	for carta in cartas_visuais:
		carta.destacar(cartas_visuais[carta] in selecionados, COR_SELECIONADA)
	label_contador.text = "Selecionadas: %d de %d" % [selecionados.size(), quantidade]
	btn_confirmar.disabled = selecionados.size() != quantidade


func _on_confirmar():
	if selecionados.size() == quantidade:
		confirmado.emit(selecionados.duplicate())
		queue_free()


func _on_cancelar():
	cancelado.emit()
	queue_free()
