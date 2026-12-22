class_name SistemaDeCriticos
## Rolagem de acertos críticos. Isolado para facilitar testes (semente controlável).

static var _rng := RandomNumberGenerator.new()


static func definir_semente(semente: int) -> void:
	_rng.seed = semente


static func rolar(chance: float) -> bool:
	return _rng.randf() < clampf(chance, 0.0, 1.0)


## Probabilidade de pelo menos um crítico em N acertos (exibida na interface de melhorias).
static func chance_em_varios(chance: float, acertos: int) -> float:
	return 1.0 - pow(1.0 - clampf(chance, 0.0, 1.0), acertos)
