class_name AtributosDoJogador
extends RefCounted
## Bloco central de atributos do jogador. É recalculado sempre que algo muda e combina:
##   base (balanceamento) + personagem + peças do skate + Oficina (permanente) + melhorias da corrida.
## Todos os sistemas (skate, combate, coleta, HUD) leem os valores daqui — por isso cada
## melhoria ou peça altera a jogabilidade de verdade.

# Sobrevivência
var vida_maxima: float = 100.0
var regeneracao: float = 0.0
var reducao_dano: float = 0.0
# Movimento (multiplicadores; 1.0 = 100%)
var velocidade_caminhada: float = 1.0
var velocidade_maxima: float = 1.0
var aceleracao: float = 1.0
var curva: float = 1.0
var aderencia: float = 1.0
var frenagem: float = 1.0
var controle_aereo: float = 1.0
var impulso_pulo: float = 1.0
var eficiencia: float = 1.0
## Tolerância (s) para aterrissar uma manobra incompleta sem cair.
var estabilidade: float = 0.06
## Redução (0–1) da deriva de equilíbrio em grinds e manuais.
var equilibrio: float = 0.0
## Velocidade de execução das manobras.
var manuseio: float = 1.0
# Combate
var mult_dano: float = 1.0
var chance_critico: float = 0.05
var mult_critico: float = 1.75
var crescimento_combo: float = 0.0
var janela_combo: float = 0.0
var mult_dano_especial: float = 1.0
var raio_impacto_mult: float = 1.0
# Utilidade
var raio_coleta: float = 1.0
var mult_xp: float = 1.0
var mult_latinhas: float = 1.0
var chance_drop_extra: float = 0.0
## Multiplicador do dano dos golpes a pé (socos, chutes, golpes com o shape).
var dano_a_pe: float = 1.0
# Especiais
var segunda_chance: float = 0.0
var rerrolagens: float = 0.0
## Habilidades especiais ativas: {nome: nível}.
var habilidades: Dictionary = {}
## Marcos ligados: {chave: true}.
var marcos: Dictionary = {}
## Quão forte a corrida está, de 0 a 1 (dano, área e níveis das cartas). Só alimenta o que se vê e ouve.
var forca: float = 0.0

const CHAVES := ["vida_maxima", "regeneracao", "reducao_dano", "velocidade_caminhada", "velocidade_maxima",
	"aceleracao", "curva", "aderencia", "frenagem", "controle_aereo", "impulso_pulo", "eficiencia", "estabilidade",
	"equilibrio", "manuseio", "mult_dano", "chance_critico", "mult_critico", "crescimento_combo", "janela_combo",
	"mult_dano_especial", "raio_impacto_mult", "raio_coleta", "mult_xp", "mult_latinhas", "chance_drop_extra",
	"segunda_chance", "rerrolagens", "dano_a_pe"]


## Soma um dicionário de efeitos {atributo: valor} multiplicado por `vezes`.
func somar(efeitos: Dictionary, vezes: float = 1.0) -> void:
	for chave in efeitos:
		if chave in CHAVES:
			set(chave, float(get(chave)) + float(efeitos[chave]) * vezes)
		else:
			push_warning("Atributo desconhecido: %s" % chave)


func nivel_habilidade(nome: String) -> int:
	return int(habilidades.get(nome, 0))


func tem_marco(chave: String) -> bool:
	return marcos.has(chave)


## 0 no começo da corrida, perto de 1 com a montagem pronta. Metade vem do dano, um quinto da área
## e o resto dos níveis de carta.
static func indice_de_forca(a: AtributosDoJogador, melhorias: Dictionary) -> float:
	var niveis := 0
	for id in melhorias:
		niveis += int(melhorias[id])
	var critico := 1.0 + a.chance_critico * (a.mult_critico - 1.0)
	var dano := clampf(log(maxf(a.mult_dano * critico, 1.0)) / log(9.0), 0.0, 1.0)
	var area := clampf((a.raio_impacto_mult - 1.0) / 0.75, 0.0, 1.0)
	return clampf(dano * 0.5 + area * 0.2 + clampf(niveis / 45.0, 0.0, 1.0) * 0.3, 0.0, 1.0)


func como_dicionario() -> Dictionary:
	var d := {}
	for chave in CHAVES:
		d[chave] = get(chave)
	return d


func _limitar() -> void:
	reducao_dano = clampf(reducao_dano, 0.0, 0.75)
	chance_critico = clampf(chance_critico, 0.0, 0.9)
	equilibrio = clampf(equilibrio, 0.0, 0.85)
	estabilidade = clampf(estabilidade, 0.0, 0.5)
	vida_maxima = max(vida_maxima, 10.0)
	for chave in ["velocidade_caminhada", "velocidade_maxima", "aceleracao", "curva", "aderencia", "frenagem",
			"controle_aereo", "impulso_pulo", "eficiencia", "manuseio", "mult_dano", "mult_dano_especial",
			"raio_impacto_mult", "raio_coleta", "mult_xp", "mult_latinhas", "dano_a_pe"]:
		set(chave, max(float(get(chave)), 0.25))
	mult_critico = max(mult_critico, 1.0)


## Calcula os atributos finais.
## `pecas`: {tipo: id} do skate. `melhorias`: {id: nível} da corrida atual. `nivel_do_jogador` dá
## um fator de dano à parte (balanceamento.dano_por_nivel).
static func calcular(personagem: DadosDoPersonagem, pecas: Dictionary, melhorias: Dictionary,
		incluir_permanentes: bool = true, bonus: Dictionary = {}, nivel_do_jogador: int = 1) -> AtributosDoJogador:
	var a := AtributosDoJogador.new()
	var bal := BancoDeDados.balanceamento()
	a.vida_maxima = bal.vida_base
	a.chance_critico = bal.chance_critico_base
	a.mult_critico = bal.multiplicador_critico_base
	a.estabilidade = bal.tolerancia_aterrissagem_base
	if personagem:
		a.somar(personagem.atributos)
	a.somar(AtributosDoSkate.somar_pecas(pecas))
	if incluir_permanentes:
		for p in BancoDeDados.melhorias_permanentes():
			if p.tipo == DadosDaMelhoriaPermanente.Tipo.ATRIBUTO:
				var nivel := Salvamento.nivel_permanente(p.id)
				if nivel > 0:
					a.somar(p.efeitos, nivel)
	for id in melhorias:
		var melhoria: DadosDaMelhoria = BancoDeDados.melhoria(StringName(id))
		if melhoria == null:
			continue
		var nivel := int(melhorias[id])
		a.somar(melhoria.efeitos, nivel)
		if melhoria.habilidade != "":
			a.habilidades[melhoria.habilidade] = nivel
		for m in melhoria.marcos:
			if nivel >= int(m["nivel"]):
				a.marcos[String(m["chave"])] = true
	if not bonus.is_empty():
		a.somar(bonus)
	a.mult_dano *= 1.0 + bal.dano_por_nivel * maxi(nivel_do_jogador - 1, 0)
	a._limitar()
	a.forca = indice_de_forca(a, melhorias)
	return a
