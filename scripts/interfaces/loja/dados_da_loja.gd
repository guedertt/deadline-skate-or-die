class_name DadosDaLoja
extends Resource
## Um estado da loja (dados/loja, gerados por ferramentas/gerar_dados_da_loja.py). A loja fica no estado da
## fase mais avançada já vencida e nunca volta atrás. O que muda de objeto está em MudancasDaLoja.

@export var id: StringName
@export var indice := 0
## Fase que precisa ter sido vencida alguma vez ("" = o começo).
@export var fase: StringName
## Hora do céu (ver SistemaDeClima).
@export var hora := 0.6
@export var zumbis := 2
@export var estrago_do_cartaz := 0
## O que o Seu Zé faz: cochila, varre, segura, mascara ou cafe.
@export var dono := "cochila"
## Quanto o letreiro de neon falha (0 = firme).
@export var falha_do_letreiro := 0.0
## Cor do céu; o alfa é a força.
@export var tinta_do_ceu := Color(0, 0, 0, 0)
## Segundos entre um trem e outro, e entre as sirenes (0 = não tem).
@export var espera_do_trem := 0.0
@export var espera_da_sirene := 0.0
## O que a turma olha espantada na primeira vez que vê a loja assim.
@export var novidade := Vector3.ZERO


## O estado certo para uma lista de fases vencidas, em qualquer ordem.
static func das_fases(vencidas: Array) -> DadosDaLoja:
	var escolhido: DadosDaLoja
	for estado: DadosDaLoja in BancoDeDados.estados_da_loja():
		if escolhido == null or estado.fase == &"" or vencidas.has(String(estado.fase)):
			escolhido = estado
	return escolhido
