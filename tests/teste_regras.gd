extends SceneTree

# Testes automáticos do baralho e da validação de trincas.
# Rodar (na pasta do projeto):
#   godot --headless --path . -s res://tests/teste_regras.gd

var falhas = 0
var total = 0
var cartas = {} # id -> dados

func _init():
	var baralho = Baralho.new()
	for c in baralho.BARALHO_COMPLETO:
		cartas[c.id] = c

	testar_baralho(baralho)
	testar_trincas()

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


# Carta da reação r (1-24) na categoria indicada
func c(r: int, categoria: String) -> Dictionary:
	var col = Baralho.CATEGORIAS.find(categoria)
	return cartas[(r - 1) * 4 + col + 1]


func coringa(n := 0) -> Dictionary:
	return cartas[97 + n]


func testar_baralho(baralho):
	print("Baralho:")
	var lista = baralho.BARALHO_COMPLETO
	checar(lista.size() == 104, "104 cartas (tem %d)" % lista.size())

	var ids = {}
	var artes = {}
	var por_reacao = {}
	var especiais = {"coringa": 0, "simples_troca": 0, "dupla_troca": 0}
	var artes_ok = true
	for carta in lista:
		ids[carta.id] = true
		artes[carta.caminho_arte] = true
		if not ResourceLoader.exists(carta.caminho_arte):
			artes_ok = false
			print("    arte não encontrada: ", carta.caminho_arte)
		if carta.tipo_carta == "especial":
			especiais[carta.subtipo_especial] += 1
		else:
			if not por_reacao.has(carta.reacao):
				por_reacao[carta.reacao] = []
			por_reacao[carta.reacao].append(carta.tipo_carta)

	checar(ids.size() == 104, "ids únicos")
	checar(artes.size() == 104, "cada carta tem arte própria")
	checar(artes_ok, "todas as artes existem")
	checar(por_reacao.size() == 24, "24 reações (tem %d)" % por_reacao.size())

	var categorias_ok = true
	for r in por_reacao:
		var cats = por_reacao[r].duplicate()
		cats.sort()
		var esperado = Baralho.CATEGORIAS.duplicate()
		esperado.sort()
		if cats != esperado:
			categorias_ok = false
			print("    reação %d com categorias erradas: %s" % [r, cats])
	checar(categorias_ok, "cada reação tem as 4 categorias, sem repetir")
	checar(especiais == {"coringa": 2, "simples_troca": 3, "dupla_troca": 3}, "2 coringas, 3 simples troca, 3 dupla troca")

	# embaralhar não pode compartilhar dicionários com o baralho original
	var copia = baralho.embaralhar()
	copia[0]["efeito_usado"] = true
	var vazou = false
	for carta in baralho.BARALHO_COMPLETO:
		if carta.has("efeito_usado"):
			vazou = true
	checar(not vazou, "embaralhar() faz cópia profunda")


func testar_trincas():
	print("Trincas:")
	var simples = cartas[99]
	var dupla = cartas[102]

	checar(Regras.eh_trinca_valida([c(1, "reagente"), c(1, "produto"), c(1, "representacao")]), "reagente + produto + representação da mesma reação")
	checar(Regras.eh_trinca_valida([c(14, "reagente"), c(14, "produto"), c(14, "fique_sabendo")]), "reação 14 (antes quebrada pelo id 55)")
	checar(Regras.eh_trinca_valida([c(21, "reagente"), c(21, "representacao"), c(21, "fique_sabendo")]), "reação 21 (Jóia de prata, antes faltando)")
	checar(not Regras.eh_trinca_valida([c(1, "reagente"), c(2, "produto"), c(1, "representacao")]), "reações diferentes é inválida")
	checar(Regras.eh_trinca_valida([c(5, "reagente"), c(5, "produto"), coringa()]), "2 cartas + coringa")
	checar(Regras.eh_trinca_valida([c(5, "reagente"), coringa(0), coringa(1)]), "1 carta + 2 coringas")
	checar(not Regras.eh_trinca_valida([coringa(0), coringa(1), simples]), "carta de troca não forma trinca")
	checar(not Regras.eh_trinca_valida([c(5, "reagente"), c(5, "produto")]), "trinca precisa de 3 cartas")

	var mao_vitoria = [
		c(1, "reagente"), c(1, "produto"), c(1, "representacao"),
		c(13, "reagente"), c(13, "produto"), c(13, "fique_sabendo"),
		c(24, "produto"), c(24, "representacao"), c(24, "fique_sabendo"),
	]
	checar(Regras.contar_trincas(mao_vitoria) == 3 and Regras.tem_batida(mao_vitoria), "3 trincas puras = batida")

	var mao_coringa = [
		c(1, "reagente"), c(1, "produto"), coringa(0),
		c(13, "reagente"), c(13, "produto"), c(13, "fique_sabendo"),
		c(20, "produto"), coringa(1), c(20, "fique_sabendo"),
		dupla,
	]
	checar(Regras.tem_batida(mao_coringa), "batida com 2 coringas em trincas diferentes + 1 carta sobrando")

	var mao_quase = [
		c(1, "reagente"), c(1, "produto"), c(1, "representacao"),
		c(13, "reagente"), c(13, "produto"), c(13, "fique_sabendo"),
		c(24, "produto"), c(23, "representacao"), simples,
	]
	checar(Regras.contar_trincas(mao_quase) == 2 and not Regras.tem_batida(mao_quase), "2 trincas não é batida")

	var mao_quatro = [
		c(3, "reagente"), c(3, "produto"), c(3, "representacao"), c(3, "fique_sabendo"),
		c(7, "reagente"), c(7, "produto"),
		c(9, "reagente"), c(10, "produto"), c(11, "produto"),
	]
	checar(Regras.contar_trincas(mao_quatro) == 1, "4 cartas da mesma reação contam 1 trinca (carta não repete)")

	var mao_um_coringa = [
		c(2, "reagente"), c(2, "produto"),
		c(4, "reagente"), c(4, "produto"),
		coringa(),
	]
	checar(Regras.contar_trincas(mao_um_coringa) == 1, "um coringa só completa uma trinca")

	var mao_prioridade = [
		c(2, "reagente"),
		c(4, "reagente"), c(4, "produto"),
		coringa(0), coringa(1),
		c(6, "reagente"), c(6, "produto"),
	]
	checar(Regras.contar_trincas(mao_prioridade) == 2, "coringas vão primeiro para quem precisa de só 1")

	# verifica que as trincas retornadas não repetem cartas e são válidas
	var trincas = Regras.encontrar_trincas(mao_coringa)
	var usadas = {}
	var repetiu = false
	var todas_validas = true
	for t in trincas:
		if not Regras.eh_trinca_valida(t):
			todas_validas = false
		for carta in t:
			if usadas.has(carta.id):
				repetiu = true
			usadas[carta.id] = true
	checar(todas_validas and not repetiu, "encontrar_trincas devolve trincas válidas sem repetir cartas")
