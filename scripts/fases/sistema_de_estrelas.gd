class_name SistemaDeEstrelas
## Avaliação da fase em estrelas (0 a 3) pelos pontos feitos nela: manobras, combos e abates
## (e o que vier do sufoco). As metas ficam nos dados de cada fase (dados/fases/*.tres).


static func calcular(fase: DadosDaFase, pontos: int) -> int:
	if fase == null:
		return 0
	var estrelas := 0
	for meta in fase.metas_de_pontos:
		if pontos >= meta:
			estrelas += 1
	return estrelas


## Próxima meta ainda não batida: {"estrelas": n, "meta": pontos, "faltam": pontos}.
## estrelas 0 = todas batidas.
static func proxima_meta(fase: DadosDaFase, pontos: int) -> Dictionary:
	if fase == null:
		return {"estrelas": 0, "meta": 0, "faltam": 0}
	for i in fase.metas_de_pontos.size():
		var meta := fase.metas_de_pontos[i]
		if pontos < meta:
			return {"estrelas": i + 1, "meta": meta, "faltam": meta - pontos}
	return {"estrelas": 0, "meta": 0, "faltam": 0}


## Texto das metas para cartões e telas de resultado.
static func texto_das_metas(fase: DadosDaFase) -> String:
	if fase == null or fase.metas_de_pontos.size() < 3:
		return ""
	return "★ %s   ★★ %s   ★★★ %s PONTOS" % [
		FuncoesAuxiliares.formatar_numero(fase.metas_de_pontos[0]),
		FuncoesAuxiliares.formatar_numero(fase.metas_de_pontos[1]),
		FuncoesAuxiliares.formatar_numero(fase.metas_de_pontos[2])]
