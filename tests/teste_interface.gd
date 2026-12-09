extends SceneTree

# Testes automáticos da interface (Fase 6), simulando o mouse de verdade:
# arrastar cartas, clicar para descartar, zoom, destaque de trincas, fim de jogo e menu.
# Rodar (na pasta do projeto):
#   godot --headless --path . -s res://tests/teste_interface.gd

const CENA_MAIN = "res://scenes/Main.tscn"
const CENA_MENU = "res://scenes/Menu.tscn"

var falhas = 0
var total = 0
var cartas = {}


func _initialize():
	for c in Baralho.new().BARALHO_COMPLETO:
		cartas[c.id] = c
	rodar.call_deferred()


func rodar():
	# No modo sem tela a janela tem 64x64: usa o tamanho real do jogo e avisa
	# que o mouse está dentro dela (senão a passagem do mouse é ignorada).
	root.size = Vector2i(1152, 648)
	root.notification(Window.NOTIFICATION_WM_MOUSE_ENTER)
	await testar_arrastar()
	await testar_clique()
	await testar_zoom()
	await testar_destaque_trincas()
	await testar_fim_de_jogo()
	await testar_menu()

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


func nova_partida(ids: Array):
	var gm = load(CENA_MAIN).instantiate()
	root.add_child(gm)
	await process_frame
	gm.velocidade_ia = 0.01
	for c in gm.mao_humano:
		c.queue_free()
	gm.mao_humano.clear()
	for id in ids:
		gm.adicionar_na_mao(carta(id), gm.mao_humano, gm.node_mao_humano)
	await esperar(3)
	return gm


func fechar(node):
	if "estado_atual" in node:
		node.estado_atual = node.State.FIM_JOGO
	node.queue_free()
	await esperar(2)


func esperar(frames: int):
	for i in frames:
		await process_frame


# ---- mouse simulado
var ultima_pos := Vector2.ZERO

func mover(pos: Vector2, segurando := false):
	var ev = InputEventMouseMotion.new()
	ev.position = pos
	ev.global_position = pos
	ev.relative = pos - ultima_pos # o Godot usa o deslocamento para detectar o arraste
	ultima_pos = pos
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if segurando else 0
	root.push_input(ev)
	await process_frame


func botao(pos: Vector2, apertado: bool):
	var ev = InputEventMouseButton.new()
	ev.position = pos
	ev.global_position = pos
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = apertado
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if apertado else 0
	root.push_input(ev)
	await process_frame


func clicar(pos: Vector2):
	await mover(pos)
	await botao(pos, true)
	await botao(pos, false)


func arrastar(de: Vector2, ate: Vector2):
	await mover(de)
	await botao(de, true)
	for i in range(1, 11):
		await mover(de.lerp(ate, i / 10.0), true)
	await botao(ate, false)
	await esperar(2)


func ordem_ids(gm) -> Array:
	var r = []
	for c in gm.node_mao_humano.get_children():
		if not c.is_queued_for_deletion():
			r.append(c.dados_carta.id)
	return r


# Recoloca as cartas da mão na ordem dos ids pedidos
func trocar_ordem(gm, ids: Array):
	for i in range(ids.size()):
		for c in gm.node_mao_humano.get_children():
			if c.dados_carta.id == ids[i]:
				gm.node_mao_humano.move_child(c, i)


func centro(c) -> Vector2:
	return c.get_global_rect().get_center()


# ---------------------------------------------------------------- testes

func testar_arrastar():
	print("Arrastar cartas:")
	var gm = await nova_partida([1, 2, 3, 4, 5, 6, 7, 8, 9])
	var filhos = gm.node_mao_humano.get_children()
	var primeira = filhos[0]
	var quinta = filhos[4]
	var ultima = filhos[8]

	# arrasta a 1ª carta até a 5ª (com o mouse simulado)
	# Obs.: no modo sem tela o Godot lê o mouse do sistema como (0,0) na hora de soltar,
	# então aqui só dá para conferir que a carta foi parar junto da 5ª; o lado
	# (antes/depois) é testado logo abaixo chamando a função direto.
	await arrastar(centro(primeira), centro(quinta) + Vector2(30, 0))
	var ordem = ordem_ids(gm)
	checar(ordem[0] == 2 and abs(ordem.find(1) - ordem.find(5)) == 1, "arrastar a 1ª carta até a 5ª muda a ordem (ordem: %s)" % [ordem])

	# lado em que a carta é solta: metade direita = depois, metade esquerda = antes
	trocar_ordem(gm, [1, 2, 3, 4, 5, 6, 7, 8, 9])
	filhos = gm.node_mao_humano.get_children()
	filhos[4]._drop_data(Vector2(80, 50), filhos[0])
	checar(ordem_ids(gm) == [2, 3, 4, 5, 1, 6, 7, 8, 9], "soltar na metade direita da 5ª: fica depois dela")
	filhos[4]._drop_data(Vector2(20, 50), filhos[8])
	checar(ordem_ids(gm) == [2, 3, 4, 9, 5, 1, 6, 7, 8], "soltar na metade esquerda da 5ª: fica antes dela")
	trocar_ordem(gm, [1, 2, 3, 4, 5, 6, 7, 8, 9])
	await esperar(2) # deixa o Godot refazer o layout da mão
	ultima = gm.node_mao_humano.get_child(8)
	checar(gm.mao_humano.size() == 9 and gm.estado_atual == gm.State.TURNO_HUMANO_COMPRA, "arrastar não compra nem descarta nada")

	# arrasta a última carta para o lado esquerdo da 1ª
	filhos = gm.node_mao_humano.get_children()
	await arrastar(centro(ultima), centro(filhos[0]) - Vector2(30, 0))
	checar(ordem_ids(gm)[0] == 9, "arrastar a última carta para o começo da mão (ordem: %s)" % [ordem_ids(gm)])

	# durante o descarte, arrastar também não descarta
	gm._comprar_do_monte()
	await esperar(2)
	filhos = gm.node_mao_humano.get_children()
	await arrastar(centro(filhos[2]), centro(filhos[6]) + Vector2(30, 0))
	checar(gm.mao_humano.size() == 10 and gm.estado_atual == gm.State.TURNO_HUMANO_ACAOPRINCIPAL, "arrastar na hora do descarte não descarta a carta")

	# cartas da IA não podem ser arrastadas
	var carta_ia = gm.mao_ia[0]
	checar(not carta_ia.arrastavel and carta_ia._get_drag_data(Vector2.ZERO) == null, "cartas da IA não podem ser arrastadas")
	await fechar(gm)


func testar_clique():
	print("Clique para descartar:")
	var gm = await nova_partida([1, 2, 3, 4, 5, 6, 7, 8, 9])
	var alvo = gm.node_mao_humano.get_child(3)
	await clicar(centro(alvo))
	checar(gm.mao_humano.size() == 9, "clicar antes de comprar não descarta")
	gm._comprar_do_monte()
	await esperar(2)
	var id_alvo = alvo.dados_carta.id
	await clicar(centro(alvo))
	checar(gm.mao_humano.size() == 9 and gm.pilha_descarte.back().id == id_alvo, "clique (apertar e soltar) descarta a carta")
	await fechar(gm)


func testar_zoom():
	print("Zoom:")
	var gm = await nova_partida([1, 2, 3, 4, 5, 6, 7, 8, 9])
	var zoom = ZoomCarta.instancia
	checar(zoom != null and not zoom.esta_visivel(), "zoom existe e começa escondido")

	var alvo = gm.node_mao_humano.get_child(2)
	await mover(centro(alvo))
	checar(zoom.esta_visivel() and zoom.imagem.texture == alvo.texture, "passar o mouse mostra a carta ampliada")
	var r_zoom = Rect2(zoom.moldura.position, zoom.moldura.size)
	checar(not r_zoom.intersects(alvo.get_global_rect()), "o zoom não cobre a própria carta")
	checar(zoom.moldura.size.x >= 2 * alvo.size.x, "o zoom é pelo menos 2x maior que a carta")
	var tela = zoom.moldura.get_viewport_rect()
	checar(tela.encloses(r_zoom), "o zoom fica dentro da tela")

	await mover(Vector2(5, 300))
	checar(not zoom.esta_visivel(), "tirar o mouse esconde o zoom")

	await mover(centro(gm.mao_ia[0]))
	checar(not zoom.esta_visivel(), "cartas viradas (da IA) não mostram zoom")

	# carta no meio da mesa (topo do descarte)
	gm.pilha_descarte.append(carta(50))
	gm.atualizar_visual_descarte()
	await esperar(3)
	var topo = gm.node_pilha_descarte.get_child(gm.node_pilha_descarte.get_child_count() - 1)
	await mover(centro(topo))
	r_zoom = Rect2(zoom.moldura.position, zoom.moldura.size)
	checar(zoom.esta_visivel() and not r_zoom.intersects(topo.get_global_rect()), "zoom do descarte aparece ao lado, sem cobrir a carta")
	await mover(Vector2(5, 300))
	await fechar(gm)


func testar_destaque_trincas():
	print("Mostrar trincas:")
	# trincas: reação 1 (1,2,3) e reação 13 com coringa (49,50,97)
	var gm = await nova_partida([1, 2, 3, 49, 50, 97, 17, 33, 70])
	var destacadas = func():
		var n = 0
		for c in gm.mao_humano:
			if c.destacada:
				n += 1
		return n
	checar(destacadas.call() == 0, "desligado por padrão")
	gm.check_trincas.button_pressed = true
	await esperar(1)
	checar(destacadas.call() == 6, "ligado: destaca as 6 cartas das 2 trincas")
	var cor_r1 = gm.mao_humano[0].cor_destaque
	var cor_r13 = gm.mao_humano[3].cor_destaque
	checar(cor_r1 != cor_r13, "cada trinca tem uma cor diferente")

	gm._comprar_do_monte()
	gm.realizar_descarte(gm.mao_humano[1]) # quebra a trinca da reação 1
	await esperar(2)
	checar(destacadas.call() == 3, "atualiza quando a mão muda (sobrou 1 trinca)")
	gm.check_trincas.button_pressed = false
	await esperar(1)
	checar(destacadas.call() == 0, "desligar tira os destaques")
	await fechar(gm)


func testar_fim_de_jogo():
	print("Fim de jogo:")
	var gm = await nova_partida([1, 2, 3, 49, 50, 52, 94, 95, 96])
	gm._on_btn_bater()
	await esperar(10)
	var tela = gm.tela_fim
	checar(tela != null and tela.is_inside_tree(), "aparece a tela de fim de jogo")
	checar(tela != null and tela.btn_jogar_novamente != null and tela.btn_menu != null, "com botões Jogar novamente e Menu inicial")
	var tem_titulo = false
	if tela != null:
		for l in tela.find_children("*", "Label", true, false):
			if l.text == "Você venceu!":
				tem_titulo = true
	checar(tem_titulo, "título de vitória")
	await fechar(gm)


func testar_menu():
	print("Menu inicial:")
	checar(ProjectSettings.get_setting("application/run/main_scene") == CENA_MENU, "o jogo começa pelo menu")
	var menu = load(CENA_MENU).instantiate()
	root.add_child(menu)
	await esperar(2)
	checar(menu.btn_jogar != null and menu.btn_regras != null and menu.btn_sair != null, "botões Jogar, Regras e Sair")
	menu.btn_regras.pressed.emit()
	await esperar(1)
	var painel = null
	for f in menu.get_children():
		if f is PainelRegras:
			painel = f
	checar(painel != null, "Regras abre o painel de regras")
	if painel:
		painel.fechar()
	await esperar(2)
	var ainda = false
	for f in menu.get_children():
		if f is PainelRegras and not f.is_queued_for_deletion():
			ainda = true
	checar(not ainda, "Fechar fecha o painel")
	await fechar(menu)
