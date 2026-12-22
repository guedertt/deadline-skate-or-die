class_name BancoDeDados
## Carregador central (com cache) de todos os Resources de dados do jogo.
## Os dados ficam em dados/<categoria>/*.tres e são lidos sob demanda.

static var _cache: Dictionary = {}


static func _carregar_pasta(pasta: String) -> Array:
	if _cache.has(pasta):
		return _cache[pasta]
	var lista: Array = []
	for caminho in FuncoesAuxiliares.listar_recursos(pasta):
		var recurso := load(caminho)
		if recurso == null:
			push_error("Falha ao carregar dado: %s" % caminho)
			continue
		lista.append(recurso)
	_cache[pasta] = lista
	return lista


static func _indice_por_id(pasta: String) -> Dictionary:
	var chave := pasta + "#indice"
	if _cache.has(chave):
		return _cache[chave]
	var indice := {}
	for recurso in _carregar_pasta(pasta):
		indice[StringName(recurso.id)] = recurso
	_cache[chave] = indice
	return indice


static func limpar_cache() -> void:
	_cache.clear()


static func balanceamento() -> ConfiguracaoDeBalanceamento:
	if not _cache.has("balanceamento"):
		var recurso := load(Constantes.ARQUIVO_BALANCEAMENTO) as ConfiguracaoDeBalanceamento
		if recurso == null:
			push_error("Balanceamento não encontrado; usando valores padrão.")
			recurso = ConfiguracaoDeBalanceamento.new()
		_cache["balanceamento"] = recurso
	return _cache["balanceamento"]


# --- Manobras ---------------------------------------------------------------------
static func manobras() -> Array:
	return _carregar_pasta(Constantes.PASTA_MANOBRAS)


static func manobra(id: StringName) -> DadosDaManobra:
	return _indice_por_id(Constantes.PASTA_MANOBRAS).get(StringName(id))


static func combos_especiais() -> Array:
	return _carregar_pasta(Constantes.PASTA_COMBOS)


# --- Inimigos e chefes ------------------------------------------------------------
static func inimigos() -> Array:
	return _carregar_pasta(Constantes.PASTA_INIMIGOS)


static func inimigo(id: StringName) -> DadosDoInimigo:
	return _indice_por_id(Constantes.PASTA_INIMIGOS).get(StringName(id))


static func chefes() -> Array:
	return _carregar_pasta(Constantes.PASTA_CHEFES)


static func chefe(id: StringName) -> DadosDoChefe:
	return _indice_por_id(Constantes.PASTA_CHEFES).get(StringName(id))


# --- Progressão ---------------------------------------------------------------------
static func melhorias() -> Array:
	return _carregar_pasta(Constantes.PASTA_MELHORIAS)


static func melhoria(id: StringName) -> DadosDaMelhoria:
	return _indice_por_id(Constantes.PASTA_MELHORIAS).get(StringName(id))


static func melhorias_permanentes() -> Array:
	return _carregar_pasta(Constantes.PASTA_MELHORIAS_PERMANENTES)


static func melhoria_permanente(id: StringName) -> DadosDaMelhoriaPermanente:
	return _indice_por_id(Constantes.PASTA_MELHORIAS_PERMANENTES).get(StringName(id))


## As três dificuldades, da mais fácil para a mais difícil.
static func estados_da_loja() -> Array:
	var lista := _carregar_pasta(Constantes.PASTA_LOJA).duplicate()
	lista.sort_custom(func(a, b): return a.indice < b.indice)
	return lista


static func dificuldades() -> Array:
	var lista := _carregar_pasta(Constantes.PASTA_DIFICULDADES).duplicate()
	lista.sort_custom(func(a, b): return a.indice < b.indice)
	return lista


## Id desconhecido (salvamento antigo) = Quebrada.
static func dificuldade(id: String) -> DadosDaDificuldade:
	var todas := _indice_por_id(Constantes.PASTA_DIFICULDADES)
	return todas.get(StringName(id), todas.get(StringName(Constantes.DIFICULDADE_PADRAO)))


# --- Skate ------------------------------------------------------------------------
static func componentes() -> Array:
	return _carregar_pasta(Constantes.PASTA_COMPONENTES)


static func componente(id: StringName) -> DadosDoComponente:
	return _indice_por_id(Constantes.PASTA_COMPONENTES).get(StringName(id))


static func componentes_do_tipo(tipo: String) -> Array:
	var lista: Array = []
	for c in componentes():
		if c.tipo == tipo:
			lista.append(c)
	lista.sort_custom(func(a, b): return a.preco < b.preco)
	return lista


# --- Fases e personagens -------------------------------------------------------------
static func fases() -> Array:
	var lista := _carregar_pasta(Constantes.PASTA_FASES).duplicate()
	lista.sort_custom(func(a, b): return a.indice < b.indice)
	return lista


static func fase(indice: int) -> DadosDaFase:
	var lista := fases()
	if lista.is_empty():
		return null
	return lista[clampi(indice, 0, lista.size() - 1)]


## Índice da fase pelo id (0 se não existir). Prefira o id a números fixos: a ordem pode mudar.
static func indice_da_fase(id: String) -> int:
	for f: DadosDaFase in fases():
		if String(f.id) == id:
			return f.indice
	return 0


static func total_de_fases() -> int:
	return fases().size()


static func personagens() -> Array:
	return _carregar_pasta(Constantes.PASTA_PERSONAGENS)


static func personagem(id: StringName) -> DadosDoPersonagem:
	var p = _indice_por_id(Constantes.PASTA_PERSONAGENS).get(StringName(id))
	if p == null and not personagens().is_empty():
		return personagens()[0]
	return p


# --- Luta a pé e conquistas ---------------------------------------------------------
static func golpes() -> Array:
	return _carregar_pasta("res://dados/golpes")


static func golpe(id: StringName) -> DadosDoGolpe:
	return _indice_por_id("res://dados/golpes").get(StringName(id))


## Conquistas na ordem da trilha (do fácil ao difícil).
static func conquistas() -> Array:
	var chave := "conquistas#ordenadas"
	if not _cache.has(chave):
		var lista := _carregar_pasta("res://dados/conquistas").duplicate()
		lista.sort_custom(func(a, b): return a.ordem < b.ordem)
		_cache[chave] = lista
	return _cache[chave]


static func conquista(id: StringName) -> DadosDaConquista:
	return _indice_por_id("res://dados/conquistas").get(StringName(id))
