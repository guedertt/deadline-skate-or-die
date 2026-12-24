class_name CatalogoDeCutscenes
extends RefCounted
## As doze cutscenes da história, na ordem em que acontecem: sete principais (uma antes de cada fase, mais o
## fim) e cinco ligações curtas, que tocam depois da primeira vitória em cada fase, antes do mapa. A "intro"
## toca no primeiro JOGAR e a "final" depois do chefe do Marco Zero. Os roteiros estão em
## scripts/cutscenes/roteiros/<id>.gd.
##
## O fio: a turma segue a trilha de um refrigerante verde (Glub Cola) da pista até a usina, que explode; a
## última fase é a cidade destruída, e quem espera na cratera é o garoto-propaganda dos cartazes.

const LISTA := [
	{"id": "intro", "tipo": "principal", "titulo": "A LATINHA", "fase": "pista_velha", "resumo": "Fim de tarde na Pista Velha. Uma latinha fechada no chão."},
	{"id": "ligacao_pista_velha", "tipo": "ligacao", "titulo": "TREZENTAS CAIXAS", "fase": "pista_velha", "resumo": "O Zelador deixa cair uma pista."},
	{"id": "pizzaria", "tipo": "principal", "titulo": "ENTREGA ATRASADA", "fase": "pizzaria", "resumo": "Atrás do caminhão, até a pizzaria do Corre."},
	{"id": "ligacao_pizzaria", "tipo": "ligacao", "titulo": "CARONA", "fase": "pizzaria", "resumo": "O caminhão arranca. A Rata vai junto."},
	{"id": "metro", "tipo": "principal", "titulo": "ÚLTIMA COMPOSIÇÃO", "fase": "metro", "resumo": "A rua acaba na estação."},
	{"id": "ligacao_metro", "tipo": "ligacao", "titulo": "NOTA DE ENTREGA", "fase": "metro", "resumo": "Tudo de graça. Hoje."},
	{"id": "glub_park", "tipo": "principal", "titulo": "GLUB DE GRAÇA", "fase": "glub_park", "resumo": "A Marrom toca, a plateia brinda."},
	{"id": "ligacao_glub_park", "tipo": "ligacao", "titulo": "O RALO", "fase": "glub_park", "resumo": "O que o Glubão estava tampando."},
	{"id": "usina", "tipo": "principal", "titulo": "INGREDIENTE SECRETO", "fase": "usina", "resumo": "O bico do Tijolo era aqui."},
	{"id": "ligacao_usina", "tipo": "ligacao", "titulo": "DEZ, NOVE", "fase": "usina", "resumo": "A Prensa cai em cima do painel."},
	{"id": "marco_zero", "tipo": "principal", "titulo": "O DIA SEGUINTE", "fase": "marco_zero", "resumo": "A usina não aguentou."},
	{"id": "final", "tipo": "principal", "titulo": "AMANHECEU", "fase": "marco_zero", "resumo": "Depois do último chefe."},
]


## Tempo-alvo em segundos e máximo de falas de cada principal (6.3); ligação tem 12 s e duas falas. A final conta sem os créditos.
const RITMO := {"intro": [45, 7], "pizzaria": [45, 6], "metro": [40, 5], "glub_park": [40, 5], "usina": [42, 6], "marco_zero": [40, 5], "final": [45, 7]}


static func ritmo(id: String) -> Array:
	return RITMO.get(id, [12, 2])


## O jogador viu a versão antiga desta e ainda não viu a refeita na 6.3.
static func versao_nova(id: String) -> bool:
	return Salvamento.cutscene_vista(id) and not id in (Salvamento.dados.get("cutscenes_refeitas_vistas", []) as Array)


static func dados(id: String) -> Dictionary:
	for c: Dictionary in LISTA:
		if c["id"] == id:
			return c
	return {}


## Cutscene que abre uma fase (ou "" se a fase não tem). A da Pista Velha é a intro, que toca no
## primeiro JOGAR (não ao entrar na fase).
static func da_fase(id_fase: String) -> String:
	for c: Dictionary in LISTA:
		if c["fase"] == id_fase and c["tipo"] == "principal" and c["id"] != "intro" and c["id"] != "final":
			return c["id"]
	return ""


## Cutscene de depois da vitória: a ligação para a próxima fase ou, no Marco Zero, a final ("" nas pistas bônus).
static func depois_da_fase(id_fase: String) -> String:
	if id_fase == "marco_zero":
		return "final"
	for c: Dictionary in LISTA:
		if c["fase"] == id_fase and c["tipo"] == "ligacao":
			return c["id"]
	return ""


## As que o jogador já viu, na ordem da história.
static func vistas() -> Array[String]:
	var lista: Array[String] = []
	for c: Dictionary in LISTA:
		if Salvamento.cutscene_vista(c["id"]):
			lista.append(String(c["id"]))
	return lista
