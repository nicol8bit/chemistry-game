class_name Regras
extends RefCounted

# Validação de trincas do Pife das Combinações Químicas.
# Uma trinca válida:
#   1. tem exatamente 3 cartas;
#   2. as cartas comuns pertencem à mesma reação química (campo "reacao");
#   3. as categorias são todas diferentes;
#   4. o Coringa substitui uma categoria ausente (até 2 coringas por trinca, conforme o PDF);
#   5. uma carta não pode estar em duas trincas.
# Cartas de Simples/Dupla Troca não entram em trincas.

const TRINCAS_PARA_VENCER = 3


static func eh_coringa(carta: Dictionary) -> bool:
	return carta.get("tipo_carta") == "especial" and carta.get("subtipo_especial") == "coringa"


static func eh_carta_de_reacao(carta: Dictionary) -> bool:
	return carta.get("tipo_carta") != "especial" and carta.has("reacao")


# Verifica se 3 cartas formam uma trinca válida.
static func eh_trinca_valida(cartas: Array) -> bool:
	if cartas.size() != 3:
		return false
	var reacao = null
	var categorias = []
	var comuns = 0
	for carta in cartas:
		if eh_coringa(carta):
			continue
		if not eh_carta_de_reacao(carta):
			return false # carta de troca não forma trinca
		if reacao == null:
			reacao = carta.reacao
		elif carta.reacao != reacao:
			return false
		if carta.tipo_carta in categorias:
			return false
		categorias.append(carta.tipo_carta)
		comuns += 1
	return comuns >= 1 # precisa de pelo menos uma carta da reação


# Encontra o maior número possível de trincas na mão, sem repetir cartas.
# Retorna um Array de trincas; cada trinca é um Array com 3 dicionários de carta.
static func encontrar_trincas(mao: Array) -> Array:
	var coringas = []
	var por_reacao = {} # reacao -> { categoria -> carta }
	var sobras = []      # cartas de categoria repetida dentro da mesma reação

	for carta in mao:
		if eh_coringa(carta):
			coringas.append(carta)
		elif eh_carta_de_reacao(carta):
			var r = carta.reacao
			if not por_reacao.has(r):
				por_reacao[r] = {}
			if por_reacao[r].has(carta.tipo_carta):
				sobras.append(carta)
			else:
				por_reacao[r][carta.tipo_carta] = carta

	var trincas = []
	var parciais = [] # grupos de 1 ou 2 cartas da mesma reação que podem receber coringa

	for r in por_reacao.keys():
		var cartas = por_reacao[r].values()
		if cartas.size() >= 3:
			trincas.append(cartas.slice(0, 3))
			if cartas.size() == 4:
				parciais.append([cartas[3]])
		else:
			parciais.append(cartas)

	for carta in sobras:
		parciais.append([carta])

	# Usa os coringas primeiro nos grupos que precisam de menos (2 cartas = 1 coringa).
	# Como cada trinca vale 1 e os coringas são o único recurso dividido, isso dá o máximo.
	parciais.sort_custom(func(a, b): return a.size() > b.size())
	for grupo in parciais:
		var faltam = 3 - grupo.size()
		if coringas.size() >= faltam:
			var trinca = grupo.duplicate()
			for i in range(faltam):
				trinca.append(coringas.pop_back())
			trincas.append(trinca)

	return trincas


static func contar_trincas(mao: Array) -> int:
	return encontrar_trincas(mao).size()


static func tem_batida(mao: Array) -> bool:
	return contar_trincas(mao) >= TRINCAS_PARA_VENCER
