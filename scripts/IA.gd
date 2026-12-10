class_name IA
extends RefCounted

# Decisões do jogador controlado pelo computador.
# Trabalha só com os dicionários das cartas (sem visual), então dá para testar sozinho.
# A IA segue as mesmas regras do humano:
#   - no início do turno: compra do monte, OU pega o topo do descarte, OU usa uma troca
#     (a troca é usada no lugar da compra);
#   - não descarta carta que pegou do descarte no mesmo turno;
#   - só bate quando tem 3 trincas válidas (nunca faz Batida falsa);
#   - nunca usa troca que já perdeu a habilidade.

# Pontuação usada para comparar mãos
const PONTOS_TRINCA := 100
const PONTOS_CORINGA_LIVRE := 30 # coringa fora de trinca (ainda pode completar uma)
const PONTOS_PAR := 15           # 2 cartas da mesma reação, categorias diferentes
const PONTOS_SOLTA := 2          # carta sozinha da sua reação
const PONTOS_TROCA_LIVRE := 8    # troca ainda não usada

# Ganho mínimo para cada ação valer a pena
const LIMIAR_DESCARTE := 10 # pegar o topo do descarte (ex.: forma um par ou uma trinca)
const LIMIAR_TROCA := 60    # gastar uma troca (≈ completar uma trinca)


# Quanto a mão vale: trincas formadas + potencial das cartas que sobram.
static func potencial(mao: Array) -> int:
	var trincas = Regras.encontrar_trincas(mao)
	var usadas = {}
	for t in trincas:
		for c in t:
			usadas[c.id] = true

	var pontos = trincas.size() * PONTOS_TRINCA
	var por_reacao = {}
	for c in mao:
		if usadas.has(c.id):
			continue
		if Regras.eh_coringa(c):
			pontos += PONTOS_CORINGA_LIVRE
		elif Regras.eh_carta_de_reacao(c):
			if not por_reacao.has(c.reacao):
				por_reacao[c.reacao] = {}
			por_reacao[c.reacao][c.tipo_carta] = true
		elif not c.get("efeito_usado", false):
			pontos += PONTOS_TROCA_LIVRE
		# troca gasta não vale nada

	for r in por_reacao:
		pontos += PONTOS_PAR if por_reacao[r].size() >= 2 else PONTOS_SOLTA
	return pontos


static func sem_carta(mao: Array, carta: Dictionary) -> Array:
	var r = []
	for c in mao:
		if c.id != carta.id:
			r.append(c)
	return r


# Melhor carta para descartar: a que deixa a mão com o maior potencial.
# proibidos: ids que não podem ser descartados (pegos do descarte neste turno).
# Retorna {"carta": Dictionary, "valor": int}
static func melhor_descarte(mao: Array, proibidos: Array = []) -> Dictionary:
	var melhor = {"carta": null, "valor": -1}
	for c in mao:
		if c.id in proibidos:
			continue
		var v = potencial(sem_carta(mao, c))
		if v > melhor.valor:
			melhor = {"carta": c, "valor": v}
	return melhor


static func troca_disponivel(mao: Array, tipo: String):
	for c in mao:
		if c.get("tipo_carta") == "especial" and c.get("subtipo_especial") == tipo and not c.get("efeito_usado", false):
			return c
	return null


# Cartas do descarte que podem ajudar: coringas e cartas de reações que já estão na mão.
static func indices_uteis(mao: Array, pilha: Array) -> Array:
	var reacoes = {}
	for c in mao:
		if Regras.eh_carta_de_reacao(c):
			reacoes[c.reacao] = true
	var r = []
	for i in range(pilha.size()):
		var c = pilha[i]
		if Regras.eh_coringa(c) or (Regras.eh_carta_de_reacao(c) and reacoes.has(c.reacao)):
			r.append(i)
	return r


# Decide como começar o turno. Retorna um Dictionary:
#   {"tipo": "monte"}
#   {"tipo": "descarte"}                                   -> pega o topo
#   {"tipo": "simples_troca"|"dupla_troca", "indices": [...], "troca": Dictionary}
static func escolher_compra(mao: Array, pilha: Array) -> Dictionary:
	# Comprar do monte nunca piora a mão (dá para descartar a carta comprada)
	var base = potencial(mao)
	var escolha = {"tipo": "monte", "ganho": 0}

	if not pilha.is_empty():
		var topo = pilha.back()
		var v = melhor_descarte(mao + [topo], [topo.id]).valor
		var ganho = v - base
		if ganho >= LIMIAR_DESCARTE and ganho > escolha.ganho:
			escolha = {"tipo": "descarte", "ganho": ganho}

	# Simples Troca: troca sai da mão, entra 1 carta, turno acaba
	var simples = troca_disponivel(mao, "simples_troca")
	if simples != null and pilha.size() >= 1:
		var mao_sem = sem_carta(mao, simples)
		for i in indices_uteis(mao_sem, pilha):
			var ganho = potencial(mao_sem + [pilha[i]]) - base
			if ganho >= LIMIAR_TROCA and ganho > escolha.ganho:
				escolha = {"tipo": "simples_troca", "indices": [i], "troca": simples, "ganho": ganho}

	# Dupla Troca: troca sai da mão, entram 2 cartas, descarta mais 1
	var dupla = troca_disponivel(mao, "dupla_troca")
	if dupla != null and pilha.size() >= 2:
		var mao_sem = sem_carta(mao, dupla)
		var uteis = indices_uteis(mao_sem, pilha)
		# pelo menos uma das duas cartas tem que ser útil; a outra pode ser qualquer uma
		for i in uteis:
			for j in range(pilha.size()):
				if j == i or (j in uteis and j < i):
					continue # mesmo par já avaliado
				var v = melhor_descarte(mao_sem + [pilha[i], pilha[j]], [pilha[i].id, pilha[j].id]).valor
				var ganho = v - base
				if ganho >= LIMIAR_TROCA and ganho > escolha.ganho:
					escolha = {"tipo": "dupla_troca", "indices": [i, j], "troca": dupla, "ganho": ganho}

	return escolha
