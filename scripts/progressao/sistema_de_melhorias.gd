class_name SistemaDeMelhorias
extends Node
## Sorteio e aplicação das melhorias da corrida (roguelite).
## - Oferece N opções (3 por padrão) sorteadas com peso × raridade, sem repetir e sem
##   oferecer melhorias que já estão no nível máximo.
## - Baús de minichefe sorteiam com raridade melhor.
## - "Rerrolar" usa as rerrolagens compradas na Oficina (Sorte Grande).
## - Níveis abrem no máximo duas telas seguidas; do terceiro em diante, algo que a pessoa já tem sobe sozinho.
## - Se tudo estiver no máximo, nível dá cura ou latinhas direto; baú e fita ainda abrem a tela.

signal escolha_solicitada(opcoes: Array, origem: String)
signal escolha_concluida

const PESO_RARIDADE := {1: 1.0, 2: 0.45, 3: 0.18}
const PESO_RARIDADE_BAU := {1: 0.35, 2: 0.8, 3: 0.6}

## Baús do Sufoco (origem "sufoco_1" a "sufoco_6"), cada um melhor: cartas na mesa, menor raridade
## garantida em pelo menos uma delas e quantas escolhas ele dá. O 6 é o do amanhecer.
const BAUS_DO_SUFOCO := [
	{"cartas": 3, "garantida": 1, "escolhas": 1},
	{"cartas": 4, "garantida": 1, "escolhas": 1},
	{"cartas": 4, "garantida": 2, "escolhas": 1},
	{"cartas": 4, "garantida": 2, "escolhas": 2},
	{"cartas": 4, "garantida": 3, "escolhas": 1},
	{"cartas": 4, "garantida": 3, "escolhas": 1},
]

## Telas de nível seguidas (com menos de FOLGA_ENTRE_TELAS segundos de jogo entre elas).
const TELAS_SEGUIDAS := 2
const FOLGA_ENTRE_TELAS := 15.0

var jogador: Jogador
var pendentes: Array[String] = []
var opcoes_atuais: Array = []
var origem_atual := ""
var rerrolagens_usadas := 0
var aberta := false
var _rng := RandomNumberGenerator.new()
var _tempo := 0.0
var _telas_de_nivel := 0
var _fim_da_tela_de_nivel := -INF


func _ready() -> void:
	add_to_group(Constantes.GRUPO_MELHORIAS)
	_rng.randomize()


func configurar(novo_jogador: Jogador) -> void:
	jogador = novo_jogador


func _process(delta: float) -> void:
	_tempo += delta


## Gera opções (DadosDaMelhoria) disponíveis.
func gerar_opcoes(quantidade: int, origem: String = "nivel") -> Array:
	var numero := numero_do_bau(origem)
	var garantida := int(BAUS_DO_SUFOCO[numero - 1]["garantida"]) if numero > 0 else 1
	var pesos_raridade := PESO_RARIDADE_BAU if origem == "bau" or numero >= 3 else PESO_RARIDADE
	var candidatas := {}
	for m in BancoDeDados.melhorias():
		var melhoria := m as DadosDaMelhoria
		if Corrida.nivel_da_melhoria(melhoria.id) >= melhoria.nivel_maximo:
			continue
		if not melhoria.disponivel_na_corrida():
			continue
		var peso := melhoria.peso * float(pesos_raridade.get(melhoria.raridade, 0.3))
		# Tema da fase: os poderes da casa aparecem mais.
		if Corrida.indice_fase in melhoria.fases_destaque:
			peso *= 2.5
		# Poder exclusivo do personagem e fusões prontas são raros, mas valem a pena ver.
		if melhoria.personagem != &"" and Corrida.nivel_da_melhoria(melhoria.id) == 0:
			peso *= 1.6
		if melhoria.eh_evolucao():
			peso = 6.0
		# Habilidades já obtidas aparecem mais (para evoluírem); novas aparecem menos depois de 3.
		if melhoria.habilidade != "" and not melhoria.eh_evolucao():
			if Corrida.nivel_da_melhoria(melhoria.id) > 0:
				peso *= 1.4
			elif _quantidade_de_habilidades() >= 3:
				peso *= 0.35
		candidatas[melhoria] = peso
	var opcoes: Array = []
	# Baú com raridade garantida: a primeira carta sai só das que servem (ou das melhores que sobraram).
	while garantida > 1 and opcoes.is_empty():
		var boas := {}
		for m: DadosDaMelhoria in candidatas:
			if m.raridade >= garantida:
				boas[m] = candidatas[m]
		if boas.is_empty():
			garantida -= 1
			continue
		opcoes.append(FuncoesAuxiliares.escolher_ponderado(boas, _rng))
		candidatas.erase(opcoes[0])
	while opcoes.size() < quantidade and not candidatas.is_empty():
		var escolhida = FuncoesAuxiliares.escolher_ponderado(candidatas, _rng)
		opcoes.append(escolhida)
		candidatas.erase(escolhida)
	if opcoes.is_empty():
		opcoes = _alternativas()
	return opcoes


func _quantidade_de_habilidades() -> int:
	var total := 0
	for id in Corrida.melhorias:
		var m := BancoDeDados.melhoria(StringName(id))
		if m and m.habilidade != "":
			total += 1
	return total


func _alternativas() -> Array:
	var cura := DadosDaMelhoria.new()
	cura.id = &"_cura"
	cura.nome = "Kit de Primeiros Socorros"
	cura.descricao = "Recupera 40% da vida máxima."
	cura.frase = "Esparadrapo, mertiolate e fé."
	cura.categoria = DadosDaMelhoria.Categoria.SOBREVIVENCIA
	cura.icone = "✚"
	var latinhas := DadosDaMelhoria.new()
	latinhas.id = &"_latinhas"
	latinhas.nome = "Saco de Latinhas"
	latinhas.descricao = "+40 latinhas para gastar na garagem."
	latinhas.frase = "Pra gastar na garagem. Reciclar também é punk."
	latinhas.categoria = DadosDaMelhoria.Categoria.UTILIDADE
	latinhas.icone = ""
	return [cura, latinhas]


## Ainda existe carta de verdade para oferecer?
func ha_o_que_melhorar() -> bool:
	return BancoDeDados.melhorias().any(func(m: DadosDaMelhoria) -> bool:
		return Corrida.nivel_da_melhoria(m.id) < m.nivel_maximo and m.disponivel_na_corrida())


## Níveis ganhos de uma vez: até duas telas, o resto sobe sozinho.
func solicitar_niveis(quantidade: int, atraso := 0.0) -> void:
	for i in quantidade:
		if not ha_o_que_melhorar():
			_premio_direto()
			continue
		if not (aberta and origem_atual == "nivel") and not "nivel" in pendentes and _tempo - _fim_da_tela_de_nivel >= FOLGA_ENTRE_TELAS:
			_telas_de_nivel = 0
		if _telas_de_nivel < TELAS_SEGUIDAS:
			_telas_de_nivel += 1
			solicitar_escolha("nivel", atraso)
		elif not melhorar_sozinho():
			_premio_direto()


## Sobe um nível de algo que a pessoa já tem (nunca poder novo nem fusão). Devolve false se tudo está no máximo.
func melhorar_sozinho() -> bool:
	var pesos := {}
	for id: String in Corrida.melhorias:
		var m := BancoDeDados.melhoria(StringName(id))
		if m and not m.eh_evolucao() and Corrida.nivel_da_melhoria(id) < m.nivel_maximo:
			pesos[m] = maxf(m.peso, 0.05)
	if pesos.is_empty():
		return false
	var escolhida := FuncoesAuxiliares.escolher_ponderado(pesos, _rng) as DadosDaMelhoria
	var nivel := Corrida.adicionar_melhoria(escolhida.id)
	Corrida.automaticas[String(escolhida.id)] = int(Corrida.automaticas.get(String(escolhida.id), 0)) + 1
	if jogador:
		jogador.recalcular_atributos()
	Eventos.melhoria_automatica.emit(escolhida, nivel)
	return true


## Nada mais para subir: cura se está machucado, latinhas se não.
func _premio_direto() -> void:
	var machucado := jogador != null and jogador.vida < jogador.atributos.vida_maxima * 0.7
	_aplicar(_alternativas()[0 if machucado else 1])


## 1 a 6 para um baú do Sufoco; 0 para as outras origens.
static func numero_do_bau(origem: String) -> int:
	return clampi(origem.trim_prefix("sufoco_").to_int(), 0, BAUS_DO_SUFOCO.size()) if origem.begins_with("sufoco_") else 0


## Agenda uma escolha de melhoria (nível ou baú). Abre a tela se nenhuma estiver aberta, depois
## de `atraso` segundos de jogo.
func solicitar_escolha(origem: String, atraso := 0.0) -> void:
	var numero := numero_do_bau(origem)
	for i in (int(BAUS_DO_SUFOCO[numero - 1]["escolhas"]) if numero > 0 else 1):
		pendentes.append(origem)
	if aberta:
		return
	if atraso > 0.0:
		get_tree().create_timer(atraso, false).timeout.connect(_abrir_proxima)
	else:
		_abrir_proxima.call_deferred()


func _abrir_proxima() -> void:
	if aberta or pendentes.is_empty():
		return
	if jogador and not jogador.pode_agir():
		pendentes.clear()
		return
	origem_atual = pendentes.pop_front()
	if origem_atual == "nivel" and not ha_o_que_melhorar():
		_premio_direto()
		if pendentes.is_empty():
			escolha_concluida.emit()
		_abrir_proxima()
		return
	var quantidade := quantidade_de_cartas(origem_atual)
	opcoes_atuais = gerar_opcoes(quantidade, origem_atual)
	aberta = true
	escolha_solicitada.emit(opcoes_atuais, origem_atual)


func quantidade_de_cartas(origem: String) -> int:
	var numero := numero_do_bau(origem)
	if numero > 0:
		return int(BAUS_DO_SUFOCO[numero - 1]["cartas"])
	var quantidade := BancoDeDados.balanceamento().opcoes_de_melhoria + (1 if origem == "bau" else 0)
	if origem == "nivel" and jogador and jogador.marcos.tem("quarta_folha"):
		jogador.marcos.usou("quarta_folha")
		quantidade += 1
	return quantidade


func rerrolagens_disponiveis() -> int:
	var total := int(jogador.atributos.rerrolagens) if jogador else 0
	return max(total - rerrolagens_usadas, 0)


func rerrolar() -> Array:
	if rerrolagens_disponiveis() <= 0:
		return opcoes_atuais
	rerrolagens_usadas += 1
	var quantidade := opcoes_atuais.size()
	opcoes_atuais = gerar_opcoes(quantidade, origem_atual)
	return opcoes_atuais


## Aplica a melhoria escolhida e abre a próxima escolha pendente (se houver).
func escolher(melhoria: DadosDaMelhoria) -> void:
	if melhoria == null:
		return
	_aplicar(melhoria)
	if origem_atual == "nivel":
		_fim_da_tela_de_nivel = _tempo
	aberta = false
	opcoes_atuais = []
	escolha_concluida.emit()
	if not pendentes.is_empty():
		_abrir_proxima.call_deferred()


func _aplicar(melhoria: DadosDaMelhoria) -> void:
	match String(melhoria.id):
		"_cura":
			if jogador:
				jogador.curar(jogador.atributos.vida_maxima * 0.4)
		"_latinhas":
			Corrida.latinhas_coletadas += 40
			Eventos.latinhas_alterados.emit(Corrida.latinhas_coletadas)
		_:
			var nivel := Corrida.adicionar_melhoria(melhoria.id)
			if jogador:
				jogador.recalcular_atributos()
			Eventos.melhoria_escolhida.emit(melhoria, nivel)
