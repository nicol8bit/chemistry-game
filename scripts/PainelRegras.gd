class_name PainelRegras
extends Control

# Janela com as regras do jogo (usada no menu inicial e durante a partida).

const TEXTO_REGRAS = """[center][font_size=26][b]Como jogar[/b][/font_size][/center]

[b][color=#ffd633]Objetivo[/color][/b]
Ser o primeiro a formar [b]3 trincas[/b] e declarar a [b]Batida[/b].

[b][color=#ffd633]Trinca[/color][/b]
3 cartas da [b]mesma reação química[/b], de [b]categorias diferentes[/b].
Cada reação tem 4 cartas: [b]Reagente[/b], [b]Produto[/b], [b]Representação[/b] e [b]Fique Sabendo[/b].
Exemplo: Reagente + Produto + Representação da mesma reação. Uma carta não pode estar em duas trincas.

[b][color=#ffd633]Seu turno[/color][/b]
1. [b]Comprar:[/b] clique no [b]Monte[/b] ou no [b]Descarte[/b] (carta do topo), [b]ou[/b] use uma carta de Troca.
2. [b]Organizar:[/b] arraste as cartas da sua mão para juntar as trincas.
3. [b]Descartar:[/b] clique numa carta da mão. Você não pode descartar uma carta que pegou do descarte no mesmo turno.

[b][color=#ffd633]Cartas especiais[/color][/b]
[b]Coringa:[/b] substitui qualquer carta que falta numa trinca (pode usar até 2 na mesma trinca).
[b]Simples Troca:[/b] usada no lugar da compra. Pegue [b]1 carta de qualquer posição[/b] do descarte. Seu turno acaba.
[b]Dupla Troca:[/b] usada no lugar da compra. Pegue [b]2 cartas de qualquer posição[/b] do descarte e depois descarte 1.
Cada carta de troca funciona [b]uma vez só[/b]. Usada ou descartada, ela perde a habilidade e fica cinza.

[b][color=#ffd633]Batida[/color][/b]
Clique em [b]Bater![/b] a qualquer momento do seu turno.
Com 3 trincas válidas você vence. Se for uma [b]Batida falsa[/b], você termina o turno e [b]perde o próximo[/b].

[b][color=#ffd633]Dicas[/color][/b]
Passe o mouse sobre uma carta para ver ela ampliada.
Marque [b]Mostrar trincas[/b] para destacar as trincas que você já formou.
"""

signal fechado


func _init():
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var fundo = ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.8)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	var centro = CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var painel = PanelContainer.new()
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.2, 0.08, 0.3)
	estilo.border_color = Color(1.0, 0.85, 0.2)
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(12)
	estilo.set_content_margin_all(18)
	painel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(painel)

	var coluna = VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 12)
	painel.add_child(coluna)

	var texto = RichTextLabel.new()
	texto.bbcode_enabled = true
	texto.text = TEXTO_REGRAS
	texto.custom_minimum_size = Vector2(820, 480)
	texto.add_theme_font_size_override("normal_font_size", 17)
	texto.add_theme_font_size_override("bold_font_size", 17)
	coluna.add_child(texto)

	var btn = Button.new()
	btn.text = "Fechar"
	btn.custom_minimum_size = Vector2(160, 40)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(fechar)
	coluna.add_child(btn)


func fechar():
	fechado.emit()
	queue_free()
