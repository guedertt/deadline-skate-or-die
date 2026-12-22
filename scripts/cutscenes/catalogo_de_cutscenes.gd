class_name CatalogoDeCutscenes
extends RefCounted
## As cutscenes da história, na ordem. Cada fase nova tem a sua, que toca na primeira vez em que
## se entra nela; a "intro" toca no primeiro JOGAR e a "final" depois do chefe do Marco Zero.
## A história: a turma segue a trilha de um refrigerante verde (Glub Cola) da pista até a usina,
## que explode; a última fase é a cidade destruída.

const LISTA := [
	{"id": "intro", "titulo": "A LATINHA", "fase": "pista_velha", "resumo": "Fim de tarde na Pista Velha. Uma latinha no chão."},
	{"id": "pizzaria", "titulo": "ENTREGA ATRASADA", "fase": "pizzaria", "resumo": "A turma se esconde na pizzaria onde o Corre faz entrega."},
	{"id": "metro", "titulo": "ÚLTIMA COMPOSIÇÃO", "fase": "metro", "resumo": "O caminhão do refri desce para o metrô."},
	{"id": "glub_park", "titulo": "GLUB DE GRAÇA", "fase": "glub_park", "resumo": "A nota de entrega leva para uma festa."},
	{"id": "usina", "titulo": "INGREDIENTE SECRETO", "fase": "usina", "resumo": "Os vagões levam direto para a usina."},
	{"id": "marco_zero", "titulo": "O DIA SEGUINTE", "fase": "marco_zero", "resumo": "A usina não aguentou."},
	{"id": "final", "titulo": "AMANHECEU", "fase": "marco_zero", "resumo": "Depois do último chefe."},
]


static func dados(id: String) -> Dictionary:
	for c: Dictionary in LISTA:
		if c["id"] == id:
			return c
	return {}


## Cutscene que abre uma fase (ou "" se a fase não tem). A da Pista Velha é a intro, que toca no
## primeiro JOGAR (não ao entrar na fase).
static func da_fase(id_fase: String) -> String:
	for c: Dictionary in LISTA:
		if c["fase"] == id_fase and c["id"] != "intro" and c["id"] != "final":
			return c["id"]
	return ""
