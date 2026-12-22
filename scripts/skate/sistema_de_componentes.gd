class_name SistemaDeComponentes
## Regras de compra e equipamento das peças do skate (inventário de peças).

enum Resultado { OK, JA_POSSUI, SEM_LATINHAS, SEM_ESTRELAS, INEXISTENTE, SO_POR_CONQUISTA }


## Conquista que libera a peça (shapes de personagem). Nulo = peça de loja.
static func conquista_da_peca(id: String) -> DadosDaConquista:
	return Salvamento.conquista_da_recompensa("peca", id)


static func pode_comprar(id: String) -> Resultado:
	var componente: DadosDoComponente = BancoDeDados.componente(StringName(id))
	if componente == null:
		return Resultado.INEXISTENTE
	if Salvamento.possui_peca(id):
		return Resultado.JA_POSSUI
	if conquista_da_peca(id) != null:
		return Resultado.SO_POR_CONQUISTA
	if Salvamento.total_de_estrelas() < componente.estrelas_necessarias:
		return Resultado.SEM_ESTRELAS
	if Salvamento.latinhas() < componente.preco:
		return Resultado.SEM_LATINHAS
	return Resultado.OK


static func comprar(id: String) -> Resultado:
	var resultado := pode_comprar(id)
	if resultado != Resultado.OK:
		return resultado
	var componente: DadosDoComponente = BancoDeDados.componente(StringName(id))
	if not Salvamento.gastar_latinhas(componente.preco):
		return Resultado.SEM_LATINHAS
	Salvamento.adicionar_peca(id)
	return Resultado.OK


static func equipar(id: String) -> bool:
	var componente: DadosDoComponente = BancoDeDados.componente(StringName(id))
	if componente == null or not Salvamento.possui_peca(id):
		return false
	Salvamento.equipar_peca(componente.tipo, id)
	return true


static func mensagem(resultado: Resultado) -> String:
	match resultado:
		Resultado.OK:
			return "Peça comprada!"
		Resultado.JA_POSSUI:
			return "Você já tem esta peça."
		Resultado.SEM_LATINHAS:
			return "Latinhas insuficientes."
		Resultado.SEM_ESTRELAS:
			return "Estrelas insuficientes."
		Resultado.SO_POR_CONQUISTA:
			return "Esta só sai por conquista."
	return "Peça inexistente."


## Lista de todas as peças do inventário do jogador.
static func inventario() -> Array:
	var lista: Array = []
	for c in BancoDeDados.componentes():
		if Salvamento.possui_peca(c.id):
			lista.append(c)
	return lista
