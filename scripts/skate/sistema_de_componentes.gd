class_name SistemaDeComponentes
## Regras de compra e equipamento das peças do skate (inventário de peças).

enum Resultado { OK, JA_POSSUI, SEM_LATINHAS, SEM_ESTRELAS, INEXISTENTE, SO_POR_CONQUISTA, SO_ACHANDO }

## Peça de chefe: chance por vitória e em qual vitória ela cai de qualquer jeito.
const CHANCE_DO_CHEFE := 0.25
const VITORIA_GARANTIDA := 4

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
	if componente.eh_achado():
		return Resultado.SO_ACHANDO
	if Salvamento.total_de_estrelas() < componente.estrelas_necessarias:
		return Resultado.SEM_ESTRELAS
	if Salvamento.latinhas() < componente.preco:
		return Resultado.SEM_LATINHAS
	return Resultado.OK


## Peça que se acha em `onde` ("chefe:glubao", "segredo:pizzaria"), ou nulo.
static func peca_do_achado(onde: String) -> DadosDoComponente:
	for c: DadosDoComponente in BancoDeDados.componentes():
		if c.obtencao == onde:
			return c
	return null


## Chefe derrubado: sorteia a peça dele. Nunca repete e a quarta vitória sem ela garante. Devolve o id ganho ou "".
static func sortear_do_chefe(chefe: String, sorte := randf()) -> String:
	var peca := peca_do_achado("chefe:" + chefe)
	if peca == null or Salvamento.possui_peca(peca.id):
		return ""
	var quedas: Dictionary = Salvamento.dados["quedas_de_chefe"]
	var vezes := int(quedas.get(chefe, 0)) + 1
	quedas[chefe] = vezes
	if sorte >= CHANCE_DO_CHEFE and vezes < VITORIA_GARANTIDA:
		Salvamento.salvar()
		return ""
	quedas.erase(chefe)
	Salvamento.ganhar_peca(String(peca.id), true)
	return String(peca.id)


## Uma frase sobre como conseguir a peça que ainda não é tua.
static func como_conseguir(peca: DadosDoComponente) -> String:
	if peca.dica != "":
		return peca.dica
	var conquista := conquista_da_peca(String(peca.id))
	if conquista != null:
		return conquista.descricao
	if Salvamento.total_de_estrelas() < peca.estrelas_necessarias:
		return "faltam %d estrelas." % (peca.estrelas_necessarias - Salvamento.total_de_estrelas())
	return ""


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
		Resultado.SO_ACHANDO:
			return "Essa não tá à venda."
	return "Peça inexistente."
