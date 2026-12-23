class_name DadosDeMovimento
extends Resource
## O que manobra e golpe a pé têm em comum: como a fita se consegue, o efeito próprio e o desenho que o deixa
## reconhecível de longe. Tabela em ferramentas/fitas_e_efeitos.py.

@export_group("Como se consegue")
## "inicial", "skatista", "desafio", "fita:<fase>", "bonus:<pista>", "chefe:<chefe>" ou "conquista:<id>".
@export var forma: String = ""
## Uma frase ("Kickflip e Pop Shove-it no mesmo combo."). Vazia nas de conquista: vale a descrição dela.
@export var como: String = ""
## Só em "desafio": tipo (acertar, mesmo_combo, seguidas, zumbis), com, combo, zumbis e meta. Ver DesafiosDasFitas.
@export var desafio: Dictionary = {}

@export_group("Efeito próprio")
@export var efeito_texto: String = ""
## Ações de EfeitosProprios: [{"acao": nome, ...números}].
@export var efeitos: Array[Dictionary] = []
## Desenho da onda no chão (DesenhosDeImpacto.FORMAS).
@export var desenho: String = "anel"
@export var cor_propria: Color = Color.WHITE
## Jeito do rastro do shape (FitaDeRastro.JEITOS).
@export var rastro: String = "fio"
