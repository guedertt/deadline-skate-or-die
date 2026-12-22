class_name MapaDaCorrida
extends RefCounted
## Regras do mapa-múndi da corrida (a parte visual é o MapaMundi).
##
## O mapa é um grafo de NÓS (as 5 fases e as pistas bônus) ligados por CAMINHOS pichados.
## Cada caminho abre de um jeito:
##   "normal"  — ao concluir o nó de origem;
##   "secreta" — ao concluir a fase de origem cumprindo a saída secreta dela (SEGREDOS);
##   "bonus"   — a volta de uma pista bônus para a estrada principal (aberta junto com a pista).
## Os caminhos abertos valem nos dois sentidos: dá para voltar e rejogar uma fase concluída.
## Concluir a última fase fecha o ciclo: o mapa recomeça no ciclo seguinte (mais difícil).
## O estado (onde o skatista está, o que já foi concluído, as saídas achadas) fica na Corrida.

const INICIO := "pista_velha"

## Nós. "pos" é a posição (x, z) na maquete do mapa, em metros.
## Pistas bônus: "regra" (grind, manobras ou revanche), "duracao" em segundos e "meta"
## (latinhas no grind, pontos no show de manobras; na revanche, derrotar o chefe).
const NOS := {
	"pista_velha": {"tipo": "fase", "fase": 0, "pos": Vector2(-27.0, 9.0)},
	"corrimao_sem_fim": {"tipo": "bonus", "regra": "grind", "fase": 0, "pos": Vector2(-24.0, -7.5),
		"nome": "Corrimão Sem Fim", "duracao": 75.0, "meta": 40,
		"descricao": "Só grind. Corrimãos e fios de ponta a ponta com latinhas em cima. Pegue %s antes do tempo acabar."},
	"cidade_morta": {"tipo": "fase", "fase": 1, "pos": Vector2(-12.0, 4.0)},
	"show_de_manobras": {"tipo": "bonus", "regra": "manobras", "fase": 1, "pos": Vector2(-7.0, -10.0),
		"nome": "Show de Manobras", "duracao": 90.0, "meta": 25000,
		"descricao": "Só manobras. A plateia é morta-viva e chega sem parar. Faça %s pontos antes do tempo acabar."},
	"zona_industrial": {"tipo": "fase", "fase": 2, "pos": Vector2(3.0, 9.0)},
	"revanche_do_rei": {"tipo": "bonus", "regra": "revanche", "fase": 2, "chefe": "rei_do_transito", "pos": Vector2(9.0, -4.0),
		"nome": "Revanche: Rei do Trânsito", "duracao": 150.0, "meta": 1,
		"descricao": "Ele voltou, e mais bravo. A arena fecha na hora: derrube o Rei do Trânsito antes do tempo acabar."},
	"subterraneo": {"tipo": "fase", "fase": 3, "pos": Vector2(16.0, 6.0)},
	"trilho_energizado": {"tipo": "bonus", "regra": "grind", "fase": 3, "pos": Vector2(20.0, -9.0),
		"nome": "Trilho Energizado", "duracao": 70.0, "meta": 50,
		"descricao": "Só grind, nos trilhos do metrô. Corrimãos tortos e enferrujados com latinhas em cima. Pegue %s."},
	"ultimo_parque": {"tipo": "fase", "fase": 4, "pos": Vector2(29.0, -1.0)},
}

## [de, para, como abre, curva do traçado (desvio lateral em metros)].
const CAMINHOS := [
	["pista_velha", "cidade_morta", "normal", 2.5],
	["pista_velha", "corrimao_sem_fim", "secreta", -3.0],
	["corrimao_sem_fim", "cidade_morta", "bonus", 3.0],
	["cidade_morta", "zona_industrial", "normal", -2.5],
	["cidade_morta", "show_de_manobras", "secreta", 2.5],
	["show_de_manobras", "zona_industrial", "bonus", -3.0],
	["zona_industrial", "subterraneo", "normal", 2.0],
	["zona_industrial", "revanche_do_rei", "normal", -2.0],
	["revanche_do_rei", "subterraneo", "bonus", 2.0],
	["subterraneo", "ultimo_parque", "normal", -2.5],
	["subterraneo", "trilho_energizado", "secreta", 2.0],
	["trilho_energizado", "ultimo_parque", "bonus", -2.5],
]

## Saídas secretas: a condição (lida no resultado da fase) e a dica mostrada no mapa.
const SEGREDOS := {
	"pista_velha": {"condicao": "amanheceu", "dica": "Quem vê o sol nascer na pista acha um caminho escondido."},
	"cidade_morta": {"condicao": "estrelas_3", "dica": "Três estrelas nesta fase abrem um palco escondido."},
	"subterraneo": {"condicao": "combo_20", "dica": "Um combo de 20 no escuro acende um trilho escondido."},
}


static func no(id: String) -> Dictionary:
	return NOS.get(id, {})


static func eh_bonus(id: String) -> bool:
	return String(no(id).get("tipo", "")) == "bonus"


static func no_da_fase(indice: int) -> String:
	for id in NOS:
		if String(NOS[id]["tipo"]) == "fase" and int(NOS[id]["fase"]) == indice:
			return id
	return INICIO


static func ultimo_no() -> String:
	return no_da_fase(BancoDeDados.total_de_fases() - 1)


static func nome(id: String) -> String:
	var dados := no(id)
	if dados.is_empty():
		return "?"
	if dados["tipo"] == "fase":
		var fase := BancoDeDados.fase(int(dados["fase"]))
		return fase.nome if fase else "?"
	return String(dados["nome"])


static func descricao(id: String) -> String:
	var dados := no(id)
	if dados.is_empty():
		return ""
	if dados["tipo"] == "fase":
		var fase := BancoDeDados.fase(int(dados["fase"]))
		return fase.descricao if fase else ""
	var texto := String(dados["descricao"])
	if "%" in texto:
		var meta := meta_do_bonus(id)
		texto = texto % (FuncoesAuxiliares.formatar_numero(meta) if String(dados["regra"]) == "manobras" else str(meta))
	return texto


## Meta da pista bônus, que sobe com o ciclo.
static func meta_do_bonus(id: String) -> int:
	var dados := no(id)
	var base := int(dados.get("meta", 1))
	if String(dados.get("regra", "")) == "revanche":
		return base
	return int(round(base * (1.0 + 0.25 * Corrida.ciclo)))


static func posicao(id: String) -> Vector2:
	return no(id).get("pos", Vector2.ZERO)


# --- Estado (lido da Corrida) ------------------------------------------------------------------
static func concluido(id: String) -> bool:
	return Corrida.nos_concluidos.has(id)


static func secreta_achada(id: String) -> bool:
	return Corrida.saidas_secretas.has(id)


## Modo de teste: com "mapa_liberado": true no salvamento, todos os caminhos ficam abertos em
## toda corrida (e as pistas bônus podem ser jogadas de novo). Um jogo normal nunca grava isso.
static func liberado() -> bool:
	return bool(Salvamento.dados.get("mapa_liberado", false))


## Caminho aberto (anda-se por ele nos dois sentidos)?
static func caminho_aberto(caminho: Array) -> bool:
	if liberado():
		return true
	match String(caminho[2]):
		"normal":
			return concluido(caminho[0])
		"secreta":
			return secreta_achada(caminho[0])
		"bonus":
			return alcancaveis().has(caminho[0])
	return false


## Nós aonde o skatista consegue chegar andando pelos caminhos abertos.
static func alcancaveis() -> Array:
	var vistos := [INICIO]
	var fila := [INICIO]
	while not fila.is_empty():
		var atual: String = fila.pop_front()
		for c in CAMINHOS:
			var tipo := String(c[2])
			var aberto := liberado() or (tipo == "normal" and concluido(c[0])) or (tipo == "secreta" and secreta_achada(c[0])) or tipo == "bonus"
			if not aberto:
				continue
			var outro := ""
			if c[0] == atual:
				outro = c[1]
			elif c[1] == atual and (tipo != "bonus" or liberado()):
				outro = c[0]
			elif c[1] == atual and tipo == "bonus" and vistos.has(c[0]):
				outro = c[0]
			if outro != "" and not vistos.has(outro):
				vistos.append(outro)
				fila.append(outro)
	return vistos


## Vizinhos de um nó pelos caminhos abertos: [[id, caminho], ...].
static func vizinhos(id: String) -> Array:
	var lista := []
	for c in CAMINHOS:
		if not caminho_aberto(c):
			continue
		if c[0] == id:
			lista.append([c[1], c])
		elif c[1] == id:
			lista.append([c[0], c])
	return lista


## Vizinho na direção pedida (x, z do mapa), ou "" se não houver nenhum para aquele lado.
static func vizinho_na_direcao(id: String, direcao: Vector2) -> String:
	if direcao == Vector2.ZERO:
		return ""
	var melhor := ""
	var melhor_nota := 0.35
	var origem := posicao(id)
	for v in vizinhos(id):
		var rumo := (posicao(v[0]) - origem).normalized()
		var nota := rumo.dot(direcao.normalized())
		if nota > melhor_nota:
			melhor_nota = nota
			melhor = v[0]
	return melhor


## Pode entrar no nó? Fases sempre (dá para rejogar); bônus só até conseguir.
static func pode_entrar(id: String) -> bool:
	if liberado():
		return NOS.has(id)
	if not alcancaveis().has(id):
		return false
	return not (eh_bonus(id) and concluido(id))


static func condicao_cumprida(id: String, resultado: Dictionary) -> bool:
	var segredo: Dictionary = SEGREDOS.get(id, {})
	match String(segredo.get("condicao", "")):
		"amanheceu":
			return bool(resultado.get("amanheceu", false))
		"estrelas_3":
			return int(resultado.get("estrelas", 0)) >= 3
		"combo_20":
			return int(resultado.get("melhor_combo_da_fase", 0)) >= 20
	return false


## Pontos de um caminho no mapa (curva de Bézier com o desvio lateral do traçado).
static func tracado(caminho: Array, pontos := 24) -> PackedVector2Array:
	var a := posicao(caminho[0])
	var b := posicao(caminho[1])
	var lado := (b - a).orthogonal().normalized()
	var controle := (a + b) * 0.5 + lado * float(caminho[3])
	var lista := PackedVector2Array()
	for i in pontos + 1:
		var t := float(i) / pontos
		lista.append(a.lerp(controle, t).lerp(controle.lerp(b, t), t))
	return lista


static func caminho_entre(a: String, b: String) -> Array:
	for c in CAMINHOS:
		if (c[0] == a and c[1] == b) or (c[0] == b and c[1] == a):
			return c
	return []


static func chave_do_caminho(caminho: Array) -> String:
	return "%s>%s" % [caminho[0], caminho[1]]
