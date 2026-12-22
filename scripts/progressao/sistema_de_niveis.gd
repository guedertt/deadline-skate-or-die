class_name SistemaDeNiveis
## Curva de experiência: quanto XP é necessário para passar de cada nível.
## xp(n) = (base + linear·(n−1)) · exponencial^(n−1)   — valores em configuracoes/balanceamento.


static func xp_necessaria(nivel: int) -> float:
	var bal := BancoDeDados.balanceamento()
	var n := maxi(nivel, 1) - 1
	return floorf((bal.xp_nivel_base + bal.xp_crescimento_linear * n) * pow(bal.xp_crescimento_exponencial, n))


## XP total acumulado para chegar a um nível (usado em testes e estatísticas).
static func xp_total_ate(nivel: int) -> float:
	var total := 0.0
	for n in range(1, nivel):
		total += xp_necessaria(n)
	return total
