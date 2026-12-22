class_name SistemaDeMelhorias
extends Node
## Sorteio e aplicação das melhorias da corrida (roguelite).
## - Oferece N opções (3 por padrão) sorteadas com peso × raridade, sem repetir e sem
##   oferecer melhorias que já estão no nível máximo.
## - Baús de minichefe sorteiam com raridade melhor.
## - "Rerrolar" usa as rerrolagens compradas na Oficina (Sorte Grande).
## - Se tudo estiver no máximo, oferece recompensas alternativas (cura e latinhas).

signal escolha_solicitada(opcoes: Array, origem: String)
signal escolha_concluida

const PESO_RARIDADE := {1: 1.0, 2: 0.45, 3: 0.18}
const PESO_RARIDADE_BAU := {1: 0.35, 2: 0.8, 3: 0.6}

var jogador: Jogador
var pendentes: Array[String] = []
var opcoes_atuais: Array = []
var origem_atual := ""
var rerrolagens_usadas := 0
var aberta := false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group(Constantes.GRUPO_MELHORIAS)
	_rng.randomize()


func configurar(novo_jogador: Jogador) -> void:
	jogador = novo_jogador


## Gera opções (DadosDaMelhoria) disponíveis.
func gerar_opcoes(quantidade: int, origem: String = "nivel") -> Array:
	var pesos_raridade := PESO_RARIDADE_BAU if origem == "bau" else PESO_RARIDADE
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
	cura.categoria = DadosDaMelhoria.Categoria.SOBREVIVENCIA
	cura.icone = "✚"
	var latinhas := DadosDaMelhoria.new()
	latinhas.id = &"_latinhas"
	latinhas.nome = "Saco de Latinhas"
	latinhas.descricao = "+40 latinhas para gastar na garagem."
	latinhas.categoria = DadosDaMelhoria.Categoria.UTILIDADE
	latinhas.icone = ""
	return [cura, latinhas]


## Agenda uma escolha de melhoria (nível ou baú). Abre a tela se nenhuma estiver aberta.
func solicitar_escolha(origem: String) -> void:
	pendentes.append(origem)
	if not aberta:
		_abrir_proxima.call_deferred()


func _abrir_proxima() -> void:
	if aberta or pendentes.is_empty():
		return
	if jogador and not jogador.pode_agir():
		pendentes.clear()
		return
	origem_atual = pendentes.pop_front()
	var quantidade := BancoDeDados.balanceamento().opcoes_de_melhoria + (1 if origem_atual == "bau" else 0)
	opcoes_atuais = gerar_opcoes(quantidade, origem_atual)
	aberta = true
	escolha_solicitada.emit(opcoes_atuais, origem_atual)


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
	aberta = false
	opcoes_atuais = []
	escolha_concluida.emit()
	if not pendentes.is_empty():
		_abrir_proxima.call_deferred()


## Texto completo de uma opção para a interface (efeitos reais do próximo nível).
static func descrever(melhoria: DadosDaMelhoria) -> String:
	var nivel_atual := Corrida.nivel_da_melhoria(melhoria.id)
	var texto := melhoria.descricao
	var efeitos := melhoria.texto_dos_efeitos()
	if efeitos != "":
		texto += "\n" + efeitos
	if melhoria.habilidade != "":
		texto += "\n" + HabilidadesEspeciais.descrever(melhoria.habilidade, nivel_atual + 1)
	return texto
