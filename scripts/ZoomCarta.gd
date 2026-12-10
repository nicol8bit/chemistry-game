class_name ZoomCarta
extends CanvasLayer

# Mostra a carta ampliada quando o mouse passa por cima dela, para dar para ler.
# Fica numa camada acima de tudo (inclusive da janela de escolha do descarte).
# Basta adicionar um ZoomCarta na cena; as cartas o encontram por ZoomCarta.instancia.

const TAMANHO = Vector2(250, 350) # a arte original das cartas tem 248x346
const MARGEM = 10.0

static var instancia: ZoomCarta = null

var imagem: TextureRect
var moldura: Panel
var carta_atual = null


func _init():
	layer = 100

	moldura = Panel.new()
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	moldura.size = TAMANHO + Vector2(8, 8)
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.1, 0.05, 0.15, 0.95)
	estilo.border_color = Color(1.0, 0.85, 0.2)
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(10)
	estilo.shadow_color = Color(0, 0, 0, 0.5)
	estilo.shadow_size = 12
	moldura.add_theme_stylebox_override("panel", estilo)
	add_child(moldura)

	imagem = TextureRect.new()
	imagem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagem.position = Vector2(4, 4)
	imagem.size = TAMANHO
	moldura.add_child(imagem)

	moldura.visible = false


func _enter_tree():
	instancia = self


func _exit_tree():
	if instancia == self:
		instancia = null


static func mostrar_global(carta):
	if instancia != null:
		instancia.mostrar(carta)


# Sem argumento esconde sempre; com uma carta, só esconde se for ela que está ampliada
static func esconder_global(carta = null):
	if instancia != null and (carta == null or instancia.carta_atual == carta):
		instancia.esconder()


func mostrar(carta):
	if carta.texture == null:
		return
	carta_atual = carta
	imagem.texture = carta.texture
	imagem.modulate = Color(carta.modulate, 1.0)
	moldura.position = calcular_posicao(carta.get_global_rect())
	moldura.visible = true


func esconder():
	carta_atual = null
	moldura.visible = false


func esta_visivel() -> bool:
	return moldura.visible


# Procura um lugar que não cubra a carta: em cima, embaixo, à direita ou à esquerda.
# Se nenhum couber inteiro, usa o primeiro e encosta na borda da tela.
func calcular_posicao(rect: Rect2) -> Vector2:
	var tela = moldura.get_viewport_rect().size
	var tam = moldura.size
	var cx = rect.get_center().x - tam.x / 2.0
	var cy = rect.get_center().y - tam.y / 2.0
	var opcoes = [
		Vector2(cx, rect.position.y - tam.y - MARGEM), # em cima
		Vector2(cx, rect.end.y + MARGEM),              # embaixo
		Vector2(rect.end.x + MARGEM, cy),              # direita
		Vector2(rect.position.x - tam.x - MARGEM, cy), # esquerda
	]
	if rect.get_center().y < tela.y / 2.0:
		opcoes = [opcoes[1], opcoes[0], opcoes[2], opcoes[3]] # metade de cima: prefere embaixo

	var limite_max = tela - tam - Vector2(MARGEM, MARGEM)
	for p in opcoes:
		var dentro = Vector2(clamp(p.x, MARGEM, limite_max.x), clamp(p.y, MARGEM, limite_max.y))
		# serve se, depois de encostar na borda, não cobre a carta
		if not Rect2(dentro, tam).intersects(rect):
			return dentro
	return Vector2(clamp(opcoes[0].x, MARGEM, limite_max.x), clamp(opcoes[0].y, MARGEM, limite_max.y))
