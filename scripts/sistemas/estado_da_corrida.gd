extends Node
## Autoload "Corrida": dados da corrida (run) em andamento, que precisam sobreviver à troca de
## cena entre uma fase e outra. Os sistemas locais de cada fase (XP, pontuação, melhorias)
## leem e escrevem aqui; ao terminar a corrida os ganhos vão para o Salvamento permanente.

var ativa: bool = false
var personagem_id: String = "bode"
## A da fase em jogo: escolhida na porta, vale até a próxima entrada.
var dificuldade_id: String = Constantes.DIFICULDADE_PADRAO
## A mais baixa usada na corrida ("" = nenhuma fase começou): é a que o ranking mostra.
var dificuldade_mais_baixa := ""
var indice_fase: int = 0
var ciclo: int = 0
var nivel: int = 1
var xp: float = 0.0
## Vida atual. Valor negativo = começar com vida cheia.
var vida: float = -1.0
var pontuacao: int = 0
var abates: int = 0
var latinhas_coletadas: int = 0
var latinhas_transferidas: int = 0
var chefes_derrotados: int = 0
var minichefes_derrotados: int = 0
var melhor_combo: int = 0
## Maior multiplicador de combo alcançado na corrida (tela de fim de jogo).
var maior_multiplicador: float = 1.0
var manobras_executadas: int = 0
var fases_concluidas: int = 0
var estrelas_total: int = 0
var segundos_de_grind := 0.0
var tempo_total: float = 0.0
var melhorias: Dictionary = {}
var segunda_chance_usada: int = 0
var historico_fases: Array = []
## Bônus de atributos comprados do sucateiro: {atributo: valor somado}. Valem só na fase da compra.
var bonus_da_corrida: Dictionary = {}
## Níveis que subiram sozinhos nesta fase: {id: quantos}.
var automaticas: Dictionary = {}
## Fase vencida: falta escolher o que vai na mochila (TelaDaMochila). Fica no salvamento até a pessoa escolher.
var escolha_pendente := false
## A escolha é de uma corrida salva antes da 6.3 (a tela explica a regra nova).
var escolha_de_corrida_antiga := false
# --- Mapa-múndi (ver MapaDaCorrida) ---
## Nó onde o skatista está no mapa.
var no_do_mapa: String = MapaDaCorrida.INICIO
## Nó em jogo agora (fase ou pista bônus); "" fora de uma fase.
var no_em_jogo: String = ""
## Pista bônus em jogo ("" numa fase normal).
var bonus_atual: String = ""
## Nós concluídos neste ciclo e saídas secretas achadas.
var nos_concluidos: Array = []
var saidas_secretas: Array = []
## Caminhos que o mapa já desenhou (os novos aparecem sendo pichados).
var caminhos_vistos: Array = []
## Onde o skatista estava andando no mapa ([x, y, z, rumo]; vazio = na entrada do nó) e as latinhas do
## mapa já pegas neste ciclo ("ilha:número").
var lugar_no_mapa: Array = []
var latinhas_do_mapa: Array = []
## A última fase foi vencida, mas o ciclo só fecha depois do Sufoco (os números dela não mudam no meio).
## Se o jogo fechar entre os dois, CONTINUAR fecha o ciclo.
var ciclo_a_fechar := false

## Quantas coisas passam de fase, e até que nível.
const CABEM_NA_MOCHILA := 3
const NIVEL_NA_MOCHILA := 3
## Melhorias que saíram do jogo → a que ficou com o efeito delas (corridas salvas antigas).
const MELHORIAS_ABSORVIDAS := {"freio_de_mao": "trucks_soltos", "asa_delta": "mola_no_shape"}

## `dificuldade` vazia = a última escolhida (Quebrada na primeira vez). Ela é trocada na porta de cada fase.
func nova_corrida(personagem: String, dificuldade := "") -> void:
	ativa = true
	personagem_id = personagem
	dificuldade_id = String(BancoDeDados.dificuldade(dificuldade if dificuldade != "" else Salvamento.dificuldade_selecionada()).id)
	dificuldade_mais_baixa = ""
	indice_fase = 0
	ciclo = 0
	nivel = 1
	xp = 0.0
	vida = -1.0
	pontuacao = 0
	abates = 0
	latinhas_coletadas = 0
	latinhas_transferidas = 0
	chefes_derrotados = 0
	minichefes_derrotados = 0
	melhor_combo = 0
	maior_multiplicador = 1.0
	manobras_executadas = 0
	fases_concluidas = 0
	estrelas_total = 0
	tempo_total = 0.0
	segundos_de_grind = 0.0
	melhorias = {}
	segunda_chance_usada = 0
	historico_fases = []
	bonus_da_corrida = {}
	automaticas = {}
	escolha_pendente = false
	escolha_de_corrida_antiga = false
	_reiniciar_mapa()
	Salvamento.incrementar("corridas")
	Salvamento.apagar_corrida_salva()


func _reiniciar_mapa() -> void:
	no_do_mapa = MapaDaCorrida.INICIO
	no_em_jogo = ""
	bonus_atual = ""
	nos_concluidos = []
	saidas_secretas = []
	caminhos_vistos = []
	lugar_no_mapa = []
	latinhas_do_mapa = []
	ciclo_a_fechar = false


## Entra num nó do mapa: a fase (ou a pista bônus, que usa a fase de base para clima e música).
## A escolha feita na porta: vale para a fase inteira, e o reinício usa a mesma.
func escolher_dificuldade(id: String) -> void:
	dificuldade_id = String(BancoDeDados.dificuldade(id).id)
	Salvamento.selecionar_dificuldade(dificuldade_id)


func _anotar_dificuldade() -> void:
	if dificuldade_mais_baixa == "" or dificuldade().indice < BancoDeDados.dificuldade(dificuldade_mais_baixa).indice:
		dificuldade_mais_baixa = dificuldade_id


func entrar_no(id: String) -> void:
	var dados := MapaDaCorrida.no(id)
	if dados.is_empty():
		return
	no_do_mapa = id
	no_em_jogo = id
	_anotar_dificuldade()
	lugar_no_mapa = []  # volta pela porta da fase
	indice_fase = MapaDaCorrida.indice_da_fase(id)
	bonus_atual = id if MapaDaCorrida.eh_bonus(id) else ""


func em_bonus() -> bool:
	return bonus_atual != ""


## Nó que está sendo jogado (ou o da fase atual, se ela foi aberta sem passar pelo mapa).
func no_da_vez() -> String:
	return no_em_jogo if no_em_jogo != "" else MapaDaCorrida.no_da_fase(indice_fase)


## O nó em jogo foi vencido: vale na hora, mesmo com a fase ainda correndo (Sufoco). Pode ser chamado de novo
## com um resultado melhor. Devolve true se achou agora a saída secreta.
func vencer_no(resultado: Dictionary) -> bool:
	var id := no_da_vez()
	no_do_mapa = id
	if not nos_concluidos.has(id):
		nos_concluidos.append(id)
	if id == MapaDaCorrida.ultimo_no():
		ciclo_a_fechar = true
	if MapaDaCorrida.SEGREDOS.has(id) and not saidas_secretas.has(id) and MapaDaCorrida.condicao_cumprida(id, resultado):
		saidas_secretas.append(id)
		return true
	return false


## Depois da última fase: ciclo novo e mapa recomeçado. Devolve false se não havia ciclo para fechar.
func fechar_ciclo() -> bool:
	if not ciclo_a_fechar:
		return false
	ciclo += 1
	Salvamento.incrementar("vitorias")
	_reiniciar_mapa()
	indice_fase = 0
	return true


## Fim do nó em jogo: marca no mapa, confere a saída secreta e, na última fase, fecha o ciclo.
## Devolve {"secreta": achou agora, "novo_ciclo": bool}.
func concluir_no(resultado: Dictionary, sucesso := true) -> Dictionary:
	no_do_mapa = no_da_vez()
	var secreta := vencer_no(resultado) if sucesso else false
	no_em_jogo = ""
	bonus_atual = ""
	return {"secreta": secreta, "novo_ciclo": sucesso and fechar_ciclo()}


func dados_da_fase() -> DadosDaFase:
	return BancoDeDados.fase(indice_fase)


func dificuldade() -> DadosDaDificuldade:
	return BancoDeDados.dificuldade(dificuldade_id)


func nome_da_fase_atual() -> String:
	var fase := dados_da_fase()
	var nome := fase.nome if fase else "?"
	if em_bonus():
		nome = MapaDaCorrida.nome(bonus_atual)
	return nome if ciclo == 0 else "%s (Ciclo %d)" % [nome, ciclo + 1]


## Multiplicador de dificuldade do "ciclo" (Novo Jogo+ após vencer a última fase).
func multiplicador_do_ciclo() -> float:
	return 1.0 + 0.75 * ciclo


func nivel_da_melhoria(id) -> int:
	return int(melhorias.get(String(id), 0))


func adicionar_melhoria(id) -> int:
	var chave := String(id)
	melhorias[chave] = nivel_da_melhoria(chave) + 1
	return melhorias[chave]


# --- O que vai na mochila -------------------------------------------------------------
## O que ocupa lugar na escolha: as metades de uma fusão já feita vão junto dela.
func itens_da_mochila() -> Array[String]:
	var dentro := {}
	for id: String in melhorias:
		var m := BancoDeDados.melhoria(StringName(id))
		if m and m.eh_evolucao() and nivel_da_melhoria(id) > 0:
			for parte in m.evolucao_de:
				dentro[parte] = true
	var lista: Array[String] = []
	for id: String in melhorias:
		if nivel_da_melhoria(id) > 0 and BancoDeDados.melhoria(StringName(id)) and not dentro.has(id):
			lista.append(id)
	return lista


## Nível com que uma melhoria chega na próxima fase. Fusão vai inteira.
func nivel_na_mochila(id: String) -> int:
	var m := BancoDeDados.melhoria(StringName(id))
	return nivel_da_melhoria(id) if m and m.eh_evolucao() else mini(nivel_da_melhoria(id), NIVEL_NA_MOCHILA)


## O que sobra levando só estes itens (com as metades das fusões, inteiras).
func melhorias_levando(escolhidos: Array) -> Dictionary:
	var ficam := {}
	for id: String in escolhidos:
		var m := BancoDeDados.melhoria(StringName(id))
		if m.eh_evolucao():
			for parte in m.evolucao_de:
				ficam[parte] = nivel_da_melhoria(parte)
	for id: String in escolhidos:
		ficam[id] = nivel_na_mochila(id)
	return ficam


## Fecha a mochila: o resto fica na calçada e a próxima fase começa no nível 1, com vida cheia.
func fechar_mochila(escolhidos: Array) -> void:
	melhorias = melhorias_levando(escolhidos.slice(0, CABEM_NA_MOCHILA))
	nivel = 1
	xp = 0.0
	vida = -1.0
	bonus_da_corrida = {}
	automaticas = {}
	escolha_pendente = false
	escolha_de_corrida_antiga = false
	salvar_checkpoint()


# --- Checkpoint (botão Continuar) -----------------------------------------------------
func serializar() -> Dictionary:
	return {
		"personagem_id": personagem_id, "dificuldade_id": dificuldade_id, "dificuldade_mais_baixa": dificuldade_mais_baixa, "indice_fase": indice_fase, "ciclo": ciclo, "nivel": nivel, "xp": xp,
		"vida": vida, "pontuacao": pontuacao, "abates": abates, "latinhas_coletadas": latinhas_coletadas,
		"latinhas_transferidas": latinhas_transferidas, "chefes_derrotados": chefes_derrotados,
		"minichefes_derrotados": minichefes_derrotados, "melhor_combo": melhor_combo, "maior_multiplicador": maior_multiplicador,
		"manobras_executadas": manobras_executadas, "fases_concluidas": fases_concluidas,
		"estrelas_total": estrelas_total, "tempo_total": tempo_total, "segundos_de_grind": segundos_de_grind, "melhorias": melhorias.duplicate(),
		"segunda_chance_usada": segunda_chance_usada, "historico_fases": historico_fases.duplicate(true),
		"bonus_da_corrida": bonus_da_corrida.duplicate(),
		"no_do_mapa": no_do_mapa, "nos_concluidos": nos_concluidos.duplicate(), "saidas_secretas": saidas_secretas.duplicate(),
		"caminhos_vistos": caminhos_vistos.duplicate(), "lugar_no_mapa": lugar_no_mapa.duplicate(),
		"latinhas_do_mapa": latinhas_do_mapa.duplicate(), "ciclo_a_fechar": ciclo_a_fechar,
		"automaticas": automaticas.duplicate(), "escolha_pendente": escolha_pendente, "escolha_de_corrida_antiga": escolha_de_corrida_antiga,
	}


func restaurar(estado: Dictionary) -> bool:
	if estado.is_empty():
		return false
	ativa = true
	personagem_id = String(estado.get("personagem_id", "bode"))
	dificuldade_id = String(BancoDeDados.dificuldade(String(estado.get("dificuldade_id", ""))).id)
	# Corrida salva antes da 6.1: tinha uma dificuldade só.
	dificuldade_mais_baixa = String(estado.get("dificuldade_mais_baixa", dificuldade_id))
	indice_fase = int(estado.get("indice_fase", 0))
	ciclo = int(estado.get("ciclo", 0))
	nivel = int(estado.get("nivel", 1))
	xp = float(estado.get("xp", 0.0))
	vida = float(estado.get("vida", -1.0))
	pontuacao = int(estado.get("pontuacao", 0))
	abates = int(estado.get("abates", 0))
	latinhas_coletadas = int(estado.get("latinhas_coletadas", 0))
	latinhas_transferidas = int(estado.get("latinhas_transferidas", 0))
	chefes_derrotados = int(estado.get("chefes_derrotados", 0))
	minichefes_derrotados = int(estado.get("minichefes_derrotados", 0))
	melhor_combo = int(estado.get("melhor_combo", 0))
	maior_multiplicador = float(estado.get("maior_multiplicador", 1.0))
	manobras_executadas = int(estado.get("manobras_executadas", 0))
	fases_concluidas = int(estado.get("fases_concluidas", 0))
	estrelas_total = int(estado.get("estrelas_total", 0))
	tempo_total = float(estado.get("tempo_total", 0.0))
	segundos_de_grind = float(estado.get("segundos_de_grind", 0.0))
	melhorias = {}
	var lidas: Dictionary = estado.get("melhorias", {})
	for chave in lidas:
		var id := String(MELHORIAS_ABSORVIDAS.get(String(chave), String(chave)))
		var dados := BancoDeDados.melhoria(StringName(id))
		var soma := int(melhorias.get(id, 0)) + int(lidas[chave])
		melhorias[id] = mini(soma, dados.nivel_maximo) if dados else soma
	segunda_chance_usada = int(estado.get("segunda_chance_usada", 0))
	historico_fases = estado.get("historico_fases", [])
	bonus_da_corrida = (estado.get("bonus_da_corrida", {}) as Dictionary).duplicate()
	# Corridas salvas antes do mapa: o skatista fica no nó da fase em que parou.
	no_do_mapa = String(estado.get("no_do_mapa", MapaDaCorrida.no_da_fase(indice_fase)))
	if MapaDaCorrida.no(no_do_mapa).is_empty():
		no_do_mapa = MapaDaCorrida.INICIO
	nos_concluidos = (estado.get("nos_concluidos", []) as Array).duplicate()
	if not estado.has("nos_concluidos"):
		for i in indice_fase:
			nos_concluidos.append(MapaDaCorrida.no_da_fase(i))
	saidas_secretas = (estado.get("saidas_secretas", []) as Array).duplicate()
	caminhos_vistos = (estado.get("caminhos_vistos", []) as Array).duplicate()
	lugar_no_mapa = (estado.get("lugar_no_mapa", []) as Array).duplicate()
	latinhas_do_mapa = (estado.get("latinhas_do_mapa", []) as Array).duplicate()
	ciclo_a_fechar = bool(estado.get("ciclo_a_fechar", false))
	automaticas = (estado.get("automaticas", {}) as Dictionary).duplicate()
	# Corrida salva antes da 6.3: nível e melhorias acumulados pedem a escolha uma vez.
	escolha_de_corrida_antiga = bool(estado.get("escolha_de_corrida_antiga", not estado.has("escolha_pendente") and (nivel > 1 or not melhorias.is_empty())))
	escolha_pendente = bool(estado.get("escolha_pendente", escolha_de_corrida_antiga))
	no_em_jogo = ""
	bonus_atual = ""
	return true


## Soma um bônus de atributo que vale até o fim da fase.
func somar_bonus(atributo: String, valor: float) -> void:
	bonus_da_corrida[atributo] = float(bonus_da_corrida.get(atributo, 0.0)) + valor


func salvar_checkpoint() -> void:
	if ativa:
		Salvamento.gravar_corrida(serializar())


# --- Fim de fase e fim de corrida ---------------------------------------------------------
## Envia ao saldo permanente as latinhas ainda não transferidas.
func transferir_latinhas() -> int:
	var pendentes := latinhas_coletadas - latinhas_transferidas
	if pendentes > 0:
		Salvamento.adicionar_latinhas(pendentes)
		latinhas_transferidas = latinhas_coletadas
	return max(pendentes, 0)


## A fase foi vencida (o chefe caiu): conta uma vez só. O Sufoco corrige os números depois, com
## atualizar_fase_concluida().
func registrar_fase_concluida(resultado: Dictionary) -> void:
	fases_concluidas += 1
	estrelas_total += int(resultado.get("estrelas", 0))
	historico_fases.append(resultado)
	Salvamento.incrementar("fases_concluidas")
	Salvamento.incrementar_do_personagem("fases_concluidas")
	Salvamento.registrar_maximo("maior_fase", indice_fase + 1 + ciclo * BancoDeDados.total_de_fases())
	Salvamento.registrar_fase_vencida(String(resultado.get("id_fase", "")))
	var diferentes := {}
	for item in historico_fases:
		diferentes[String(item.get("id_fase", ""))] = true
	Salvamento.registrar_maximo("fases_numa_corrida", diferentes.size())
	if String(resultado.get("id_fase", "")) == "marco_zero" and dificuldade_id == "deadline":
		Salvamento.registrar_maximo("marco_zero_no_deadline", 1)
	_guardar_melhores(resultado)


## O resultado final da mesma fase: troca o da queda do chefe, somando só a diferença.
func atualizar_fase_concluida(resultado: Dictionary) -> void:
	estrelas_total += int(resultado.get("estrelas", 0)) - int(historico_fases[-1].get("estrelas", 0))
	historico_fases[-1] = resultado
	_guardar_melhores(resultado)


func _guardar_melhores(resultado: Dictionary) -> void:
	var id := String(resultado.get("id_fase", ""))
	Salvamento.registrar_recorde_da_fase(id, int(resultado.get("pontos_da_fase", 0)), dificuldade_id)
	Salvamento.registrar_estrelas(id, int(resultado.get("estrelas", 0)), dificuldade_id)
	transferir_latinhas()


## Começar outra corrida com uma ainda salva: a antiga termina de verdade (ranking e latinhas), não some.
func encerrar_salva() -> void:
	if Salvamento.tem_corrida_salva() and restaurar(Salvamento.corrida_salva()):
		encerrar("abandono")


## Encerra a corrida (morte ou abandono) e devolve o resumo exibido na tela de fim de jogo.
func encerrar(motivo: String) -> Dictionary:
	var ganhos := transferir_latinhas()
	if motivo == "morte":
		Salvamento.incrementar("mortes")
	Salvamento.incrementar("tempo_jogado", 0.0)
	Salvamento.registrar_maximo("melhor_combo", melhor_combo)
	var posicao := Salvamento.registrar_recorde(pontuacao, nome_da_fase_atual(), abates, personagem_id,
		dificuldade_mais_baixa if dificuldade_mais_baixa != "" else dificuldade_id)
	Salvamento.apagar_corrida_salva()
	if ciclo_a_fechar:
		Salvamento.incrementar("vitorias")
		ciclo_a_fechar = false
	var resumo := {
		"motivo": motivo, "pontuacao": pontuacao, "fases_concluidas": fases_concluidas, "abates": abates,
		"melhor_combo": melhor_combo, "chefes": chefes_derrotados, "minichefes": minichefes_derrotados,
		"latinhas": latinhas_coletadas, "latinhas_ganhas_agora": ganhos, "estrelas": estrelas_total,
		"posicao_recorde": posicao, "tempo_total": tempo_total, "nivel": nivel, "fase": nome_da_fase_atual(),
		"maior_multiplicador": maior_multiplicador,
	}
	ativa = false
	return resumo
