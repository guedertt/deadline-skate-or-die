class_name CalculadoraDeDano
## Fórmula de dano das manobras. Todos os parâmetros vêm do balanceamento (configuracoes/).
##
## dano = base_da_classe × mult_da_manobra
##        × multiplicador_do_combo            (cresce a cada manobra encadeada)
##        × fator_de_transição                (1 + k·(classe_anterior + classe − 2))
##        × fator_de_repetição                (0,6^repetições da mesma manobra)
##        × mult_dano do jogador              (melhorias, Oficina, peças)
##        × mult_dano_especial se classe ≥ 3  (Estilo Lendário)
##        × mult_crítico se acertar crítico
##
## Exemplos com valores padrão (sem melhorias, sem crítico):
##   Fácil sozinha ............... 10
##   Fácil → Média ............... 10 + 28 = 38 (total do combo)
##   Média → Média ............... 18 + 34 = 52
##   Difícil → Especialista ...... 32·1.25·… → golpe final ≈ 124
##   Especialista → Lendária ..... golpe final ≈ 246


static func calcular_manobra(manobra: DadosDaManobra, info: Dictionary, atributos: AtributosDoJogador,
		rolar_critico: bool = true) -> Dictionary:
	var bal := BancoDeDados.balanceamento()
	var classe := clampi(manobra.classe, 1, 6)
	var base := bal.dano_por_classe[classe - 1] * manobra.multiplicador_dano
	var multiplicador: float = info.get("multiplicador", 1.0)
	var classe_anterior: int = info.get("classe_anterior", 0)
	var transicao := 1.0
	if classe_anterior > 0:
		transicao = 1.0 + bal.fator_transicao * max(0, classe_anterior + classe - 2)
	var repeticao: float = info.get("fator_repeticao", 1.0)
	var dano := base * multiplicador * transicao * repeticao * atributos.mult_dano
	if classe >= 3:
		dano *= atributos.mult_dano_especial
	var critico := false
	if rolar_critico and SistemaDeCriticos.rolar(atributos.chance_critico):
		critico = true
		dano *= atributos.mult_critico
	var raio := bal.raio_por_classe[classe - 1] * atributos.raio_impacto_mult
	return {
		"dano": dano,
		"critico": critico,
		"raio": raio,
		"classe": classe,
		"transicao": transicao,
		"multiplicador": multiplicador,
	}


## Dano de cada "pulso" durante um grind ou manual (ataque contínuo).
static func dano_continuo(manobra: DadosDaManobra, multiplicador_combo: float, atributos: AtributosDoJogador,
		manual: bool) -> float:
	var bal := BancoDeDados.balanceamento()
	var classe := clampi(manobra.classe if manobra else 1, 1, 6)
	var fator := bal.fator_dano_grind * (0.5 if manual else 1.0)
	var dano := bal.dano_por_classe[classe - 1] * fator * multiplicador_combo * atributos.mult_dano
	if classe >= 3:
		dano *= atributos.mult_dano_especial
	return dano
