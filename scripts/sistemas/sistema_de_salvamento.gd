extends Node
## Autoload "Salvamento": progresso permanente do jogador gravado em user://salvamento.json.
## Guarda latinhas (moeda), peças compradas/equipadas, desbloqueios da Oficina, estatísticas,
## recordes, estrelas por fase e a corrida salva (para o botão "Continuar").

## Versão do arquivo. As migrações que não podem rodar duas vezes olham a versão lida (ver migrar()).
const VERSAO := 10
const MAXIMO_RECORDES := 10
## Latinhas douradas escondidas no mapa da cidade (duas por ilha).
const TOTAL_DE_DOURADAS := 12

var dados: Dictionary = {}
## Desligado pelos testes automatizados para não tocar no salvamento real do jogador.
var gravacao_ativa := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	gravacao_ativa = not FuncoesAuxiliares.aberto_por_ferramenta()
	carregar()


## Estatísticas contadas também por personagem ("<chave>_<id do personagem>").
const ESTATISTICAS_POR_PERSONAGEM := ["fases_concluidas", "chefes", "latinhas", "abates_a_pe", "melhor_combo", "teimosias",
	"abates", "manobras_fortes", "variedade", "chefes_a_pe", "combos_15", "ritmo"]


func _dados_padrao() -> Dictionary:
	var montagem := load("res://dados/skates/montagem_padrao.tres") as MontagemDeSkate
	var equipados := montagem.como_dicionario() if montagem else {
		"deck": "deck_basico", "trucks": "trucks_basico", "rodas": "rodas_basicas", "rolamentos": "rol_basico", "lixa": "lixa_preta"}
	var pecas: Array = []
	for c in BancoDeDados.componentes():
		if c.inicial:
			pecas.append(String(c.id))
	var personagens: Array = []
	var estatisticas := {
		"corridas": 0, "mortes": 0, "vitorias": 0, "abates": 0, "chefes": 0, "minichefes": 0,
		"manobras": 0, "melhor_combo": 0, "maior_pontuacao": 0, "latinhas_totais": 0,
		"tempo_jogado": 0.0, "fases_concluidas": 0, "maior_fase": 0, "combos_especiais": 0,
		"golpes_a_pe": 0, "abates_a_pe": 0, "grinds": 0, "elites": 0, "melhor_sequencia_a_pe": 0,
		"bonus_concluidos": 0, "combos_15": 0, "latinhas_douradas": 0, "fases_numa_corrida": 0,
		"fases_amanhecidas": 0, "marco_zero_no_deadline": 0,
		"grind_numa_corrida": 0, "chefe_sem_cair_no_deadline": 0, "ar_num_combo": 0, "bonus_diferentes": 0, "desvios_numa_fase": 0,
	}
	for p in BancoDeDados.personagens():
		if p.inicial:
			personagens.append(String(p.id))
		# Estatísticas por personagem (conquistas próprias de cada um).
		for chave in ESTATISTICAS_POR_PERSONAGEM:
			estatisticas["%s_%s" % [chave, p.id]] = 0
	return {
		"versao": VERSAO,
		"latinhas": 0,
		"pecas": pecas,
		"equipados": equipados,
		"melhorias_permanentes": {},
		"personagens": personagens,
		"personagem_selecionado": "bode",
		"estrelas": {},
		## As mesmas tampinhas, separadas: {fase: {dificuldade: quantas}} (6.2).
		"estrelas_por_dificuldade": {},
		"recordes": [],
		"dificuldade": Constantes.DIFICULDADE_PADRAO,
		"tutorial_concluido": false,
		## Primeira corrida feita (morreu ou passou de fase): antes disso, JOGAR toca a intro e
		## leva direto à Pista Velha com o Bode, sem seleção de skatista nem mapa.
		"primeira_corrida_feita": false,
		"cutscenes_vistas": [],
		"cutscenes_refeitas_vistas": [],
		## Trocas de forma já vistas inteiras ("zelador:1"): da segunda vez em diante a cena dura 1 s (6.3).
		"formas_vistas": [],
		## Cutscene que toca antes do próximo mapa (a ligação da fase que acabou de ser vencida), ou "".
		"cutscene_pendente": "",
		## Ids das fases vencidas alguma vez (nunca some, nem quando o ciclo recomeça).
		"fases_vencidas": [],
		## Último estado da loja que o jogador já viu (a turma se espanta com o novo uma vez só).
		"loja_vista": 0,
		## Melhor pontuação de uma fase concluída, por id (riscada no tapume do mapa).
		"recordes_por_fase": {},
		## Latinhas douradas achadas no mapa ("ilha:número"): permanentes, não voltam no ciclo novo.
		"latinhas_douradas": [],
		"corrida_salva": {},
		"conquistas": [],
		## Peças de achado: vitórias contra cada chefe sem a peça dele cair ({chefe: vezes}), o que foi ganho e ainda não
		## apareceu na tela ([{"id", "agora"}]) e as fases em que já amanheceu.
		"quedas_de_chefe": {},
		"pecas_a_mostrar": [],
		## Fitas (6.2): as que são do jogador ("manobra:kickflip", "golpe:gancho"), as que ainda não passaram na filmadora,
		## quanto já foi feito em cada desafio e quantas vezes cada uma foi usada (domínio).
		"fitas": [],
		"fitas_a_mostrar": [],
		# Conquistas feitas que ainda não foram pregadas na cortiça da loja.
		"conquistas_a_pregar": [],
		"desafios": {},
		"usos": {},
		"fases_amanhecidas": [],
		## Pistas bônus já vencidas (6.3).
		"bonus_vencidos": [],
		"estatisticas": estatisticas,
	}


# --- Persistência -------------------------------------------------------------------
func carregar() -> void:
	dados = _dados_padrao()
	if not FileAccess.file_exists(Constantes.ARQUIVO_SALVAMENTO):
		return
	var arquivo := FileAccess.open(Constantes.ARQUIVO_SALVAMENTO, FileAccess.READ)
	if arquivo == null:
		push_error("Não foi possível abrir o salvamento.")
		return
	var conteudo = JSON.parse_string(arquivo.get_as_text())
	# Fechado já: verificar_conquistas() pode salvar aqui dentro, e o Windows não troca arquivo aberto.
	arquivo.close()
	if typeof(conteudo) != TYPE_DICTIONARY:
		push_error("Arquivo de salvamento corrompido; usando progresso novo.")
		return
	migrar(conteudo)
	_mesclar(dados, conteudo)
	_normalizar()
	# Progresso antigo pode já cumprir conquistas novas: concede em silêncio.
	verificar_conquistas("", true)


## Migra salvamentos antigos. v3: a moeda "parafusos" virou "latinhas" (mesmo valor), inclusive
## na estatística acumulada e na corrida salva (checkpoint). v5: ids das fases 2–5 renomeados.
static func migrar(conteudo: Dictionary) -> void:
	if conteudo.has("parafusos"):
		conteudo["latinhas"] = int(conteudo.get("latinhas", 0)) + int(conteudo["parafusos"])
		conteudo.erase("parafusos")
	var estatisticas = conteudo.get("estatisticas")
	if estatisticas is Dictionary and estatisticas.has("parafusos_totais"):
		estatisticas["latinhas_totais"] = int(estatisticas.get("latinhas_totais", 0)) + int(estatisticas["parafusos_totais"])
		estatisticas.erase("parafusos_totais")
	var corrida = conteudo.get("corrida_salva")
	if corrida is Dictionary:
		for antiga in ["parafusos_coletados", "parafusos_transferidos"]:
			if corrida.has(antiga):
				corrida[antiga.replace("parafusos_coletados", "latinhas_coletadas").replace("parafusos_transferidos", "latinhas_transferidas")] = corrida[antiga]
				corrida.erase(antiga)
	# v5: as fases 2–5 viraram lugares novos (ids novos): estrelas e corrida salva acompanham.
	if conteudo.get("estrelas") is Dictionary:
		conteudo["estrelas"] = _renomear_fases(conteudo["estrelas"])
	if corrida is Dictionary:
		conteudo["corrida_salva"] = _renomear_fases(corrida)
	if int(conteudo.get("versao", 0)) < 6:
		_migrar_para_v6(conteudo)
	if int(conteudo.get("versao", 0)) < 7:
		_recuperar_ponte_perdida(conteudo)
	if int(conteudo.get("versao", 0)) < 8:
		_por_dificuldade_nos_recordes(conteudo)
	if int(conteudo.get("versao", 0)) < 9:
		_guardar_as_fitas(conteudo)
	# Versão 10 (6.3): a corrida guarda o que falta escolher para a mochila; Corrida.restaurar() converte a antiga.
	_separar_estrelas(conteudo)
	# _mesclar() copia o que está aqui por cima do padrão: a versão nova precisa ir junto.
	conteudo["versao"] = VERSAO


## O que cada conquista liberava até a 6.1. Quem já tinha continua tendo.
const FITAS_ATE_A_V8 := {
	"primeiro_sangue": ["manobra:kickflip", "manobra:shove_it"], "mao_pesada": ["golpe:direto"], "na_manha": ["manobra:boneless", "manobra:manual"],
	"trilheiro": ["manobra:boardslide", "manobra:nose_manual"], "abatedor": ["manobra:heelflip", "manobra:pop_shove_it"], "chute_de_rua": ["golpe:chute"],
	"combo_5": ["manobra:ollie_180", "manobra:frontside_shove_it"], "brigao": ["golpe:gancho"], "manobreira": ["manobra:impossible"],
	"acougue": ["manobra:varial_kickflip", "manobra:varial_heelflip"], "voadora": ["golpe:voadora", "golpe:investida"],
	"combo_10": ["manobra:kickflip_duplo", "manobra:heelflip_duplo"], "rei_do_corrimao": ["manobra:nosegrind", "manobra:smith_grind"],
	"rasteira": ["golpe:rasteira", "golpe:shape_na_cara"], "girador": ["manobra:ollie_360", "manobra:shove_it_360", "manobra:hardflip"],
	"brigona": ["golpe:giratorio"], "cacador_de_minis": ["manobra:tre_flip", "manobra:laser_flip"], "cacador_de_chefes": ["manobra:bigspin_flip"],
	"combo_a_pe": ["golpe:sequencia_da_quebrada"], "combo_20": ["manobra:inward_heelflip", "manobra:ghetto_bird"], "especialista": ["manobra:darkslide"],
	"terremoto": ["golpe:pisao"], "sobrevivente": ["manobra:bode_flip"], "exterminador": ["manobra:kickflip_triplo"], "lenda": ["manobra:apocalipse_900"],
}


## v9 (jogo 6.2): as fitas saíram das conquistas. Tudo o que uma conquista já feita liberava vira fita do jogador, e ele
## recebe também a peça ou a manobra que ela passou a dar.
static func _guardar_as_fitas(conteudo: Dictionary) -> void:
	var fitas: Array = conteudo.get("fitas", [])
	for id in conteudo.get("conquistas", []):
		var recompensas: Array = (FITAS_ATE_A_V8.get(String(id), []) as Array).duplicate()
		var c := BancoDeDados.conquista(StringName(id))
		if c:
			recompensas.append_array(Array(c.recompensas))
		for r: String in recompensas:
			if r.begins_with("manobra:") or r.begins_with("golpe:"):
				if not r in fitas:
					fitas.append(r)
			elif r.begins_with("peca:") and conteudo.get("pecas") is Array and not r.trim_prefix("peca:") in (conteudo["pecas"] as Array):
				conteudo["pecas"].append(r.trim_prefix("peca:"))
	conteudo["fitas"] = fitas


## v8 (jogo 6.1): o recorde de cada fase guarda também a dificuldade. Os antigos entram como Quebrada.
static func _por_dificuldade_nos_recordes(conteudo: Dictionary) -> void:
	var por_fase = conteudo.get("recordes_por_fase")
	if por_fase is Dictionary:
		for id in por_fase:
			if not por_fase[id] is Dictionary:
				por_fase[id] = {"pontos": int(por_fase[id]), "dificuldade": Constantes.DIFICULDADE_PADRAO}
	if conteudo.get("recordes") is Array:
		for r in conteudo["recordes"]:
			if r is Dictionary and not r.has("dificuldade"):
				r["dificuldade"] = Constantes.DIFICULDADE_PADRAO


## 6.2: as estrelas passaram a ser guardadas também por dificuldade. As de antes vão para a do recorde da fase.
static func _separar_estrelas(conteudo: Dictionary) -> void:
	if conteudo.has("estrelas_por_dificuldade") or not conteudo.get("estrelas") is Dictionary:
		return
	var separadas := {}
	for id in conteudo["estrelas"]:
		var recorde = (conteudo.get("recordes_por_fase", {}) as Dictionary).get(id, {})
		var onde := String(recorde.get("dificuldade", Constantes.DIFICULDADE_PADRAO)) if recorde is Dictionary else Constantes.DIFICULDADE_PADRAO
		if int(conteudo["estrelas"][id]) > 0:
			separadas[id] = {onde: int(conteudo["estrelas"][id])}
	conteudo["estrelas_por_dificuldade"] = separadas


## v6: o Glub Park entrou entre o Metrô e a Usina, então a Usina foi do índice 3 para o 4 e o Marco Zero
## do 4 para o 5. Só pode rodar uma vez por arquivo.
static func _migrar_para_v6(conteudo: Dictionary) -> void:
	# A história foi refeita: as cutscenes da v5 já vistas ficam registradas com "_v5" e as novas tocam.
	if conteudo.get("cutscenes_vistas") is Array:
		var antigas := []
		for id in conteudo["cutscenes_vistas"]:
			antigas.append(String(id) if String(id).ends_with("_v5") else String(id) + "_v5")
		conteudo["cutscenes_vistas"] = antigas
	var estatisticas = conteudo.get("estatisticas")
	if estatisticas is Dictionary and int(estatisticas.get("maior_fase", 0)) > 0:
		# "maior_fase" é índice + 1 + ciclo × total de fases (eram 5, agora são 6).
		var total := int(estatisticas["maior_fase"]) - 1
		estatisticas["maior_fase"] = _indice_v6(total % 5) + 1 + (total / 5) * 6
	var vencidas: Array = []
	if conteudo.get("estrelas") is Dictionary:
		for id in conteudo["estrelas"]:
			if int(conteudo["estrelas"][id]) > 0:
				vencidas.append(String(id))
	var corrida = conteudo.get("corrida_salva")
	if corrida is Dictionary and not corrida.is_empty():
		corrida["indice_fase"] = _indice_v6(int(corrida.get("indice_fase", 0)))
		for item in corrida.get("historico_fases", []):
			if item is Dictionary:
				if item.has("indice"):
					item["indice"] = _indice_v6(int(item["indice"]))
				if item.has("indice_fase"):
					item["indice_fase"] = _indice_v6(int(item["indice_fase"]))
				vencidas.append(String(_renomear_fases(String(item.get("id_fase", "")))))
		# Quem já estava da Usina para a frente não volta: o parque conta como concluído.
		if corrida.has("nos_concluidos"):
			var vistos: Array = (corrida["nos_concluidos"] as Array).duplicate()
			vistos.append(String(corrida.get("no_do_mapa", "")))
			for caminho in corrida.get("caminhos_vistos", []):
				vistos.append_array(Array(String(caminho).split(">")))
			var passou := vistos.has("usina") or vistos.has("revanche_do_rei") or vistos.has("marco_zero")
			if passou and not (corrida["nos_concluidos"] as Array).has("glub_park"):
				corrida["nos_concluidos"].append("glub_park")
			vencidas.append_array(corrida["nos_concluidos"])
	var lista: Array = []
	for id: String in ["pista_velha", "pizzaria", "metro", "usina", "marco_zero"]:
		if vencidas.has(id):
			lista.append(id)
	conteudo["fases_vencidas"] = lista


## v7: na 6.0, JOGAR na loja apagava sem aviso a corrida em que a fase tinha acabado de ser vencida. O rastro é a
## cutscene de ligação que ficou esperando o mapa: a corrida salva recebe de volta as fases até aquela.
static func _recuperar_ponte_perdida(conteudo: Dictionary) -> void:
	var pendente := String(conteudo.get("cutscene_pendente", ""))
	var corrida: Variant = conteudo.get("corrida_salva")
	if not pendente.begins_with("ligacao_") or not corrida is Dictionary or corrida.is_empty() or not corrida.has("nos_concluidos"):
		return
	var vencida := pendente.trim_prefix("ligacao_")
	if not vencida in (conteudo.get("fases_vencidas", []) as Array) or vencida in (corrida["nos_concluidos"] as Array):
		return
	for i in BancoDeDados.total_de_fases():
		var id := MapaDaCorrida.no_da_fase(i)
		if not id in (corrida["nos_concluidos"] as Array):
			corrida["nos_concluidos"].append(id)
		if id == vencida:
			break


static func _indice_v6(indice: int) -> int:
	return indice + 1 if indice >= 3 else indice


const FASES_RENOMEADAS := {"cidade_morta": "pizzaria", "zona_industrial": "metro", "subterraneo": "usina",
	"ultimo_parque": "marco_zero"}


## Troca os ids antigos de fase em chaves, textos e listas (inclusive caminhos "a>b").
static func _renomear_fases(valor: Variant) -> Variant:
	if valor is String:
		var partes := (valor as String).split(">")
		for i in partes.size():
			partes[i] = FASES_RENOMEADAS.get(partes[i], partes[i])
		return ">".join(partes)
	if valor is Array:
		var lista: Array = []
		for item in valor:
			lista.append(_renomear_fases(item))
		return lista
	if valor is Dictionary:
		var novo := {}
		for chave in valor:
			novo[_renomear_fases(chave) if chave is String else chave] = _renomear_fases(valor[chave])
		return novo
	return valor


## Mescla recursivamente os valores lidos sobre os padrões (mantém chaves novas de versões futuras).
func _mesclar(destino: Dictionary, origem: Dictionary) -> void:
	for chave in origem:
		if destino.has(chave) and typeof(destino[chave]) == TYPE_DICTIONARY and typeof(origem[chave]) == TYPE_DICTIONARY \
				and chave not in ["quedas_de_chefe", "melhorias_permanentes", "estrelas", "estrelas_por_dificuldade", "corrida_salva", "equipados", "recordes_por_fase"]:
			_mesclar(destino[chave], origem[chave])
		else:
			destino[chave] = origem[chave]


func _normalizar() -> void:
	# JSON converte inteiros em float; normaliza o que precisa ser inteiro.
	dados["latinhas"] = int(dados.get("latinhas", 0))
	for chave in dados["melhorias_permanentes"]:
		dados["melhorias_permanentes"][chave] = int(dados["melhorias_permanentes"][chave])
	for chave in dados["estrelas"]:
		dados["estrelas"][chave] = int(dados["estrelas"][chave])
	for chave in dados["estatisticas"]:
		if chave != "tempo_jogado":
			dados["estatisticas"][chave] = int(dados["estatisticas"][chave])
	# Peça inicial é de todo mundo, também de quem salvou antes de ela existir (a lixa preta, na 6.1).
	for c in BancoDeDados.componentes():
		if c.inicial and not possui_peca(c.id):
			dados["pecas"].append(String(c.id))
	# Pista bônus vencida antes da 6.3: a fita que ela dá prova a vitória.
	for m: DadosDeMovimento in CaminhoDasFitas.todas():
		if m.forma.begins_with("bonus:") and tem_fita(CaminhoDasFitas.alvo(m)):
			var pista := m.forma.get_slice(":", 1)
			if not pista in (dados["bonus_vencidos"] as Array):
				dados["bonus_vencidos"].append(pista)
	dados["estatisticas"]["bonus_diferentes"] = maxi(int(dados["estatisticas"].get("bonus_diferentes", 0)), (dados["bonus_vencidos"] as Array).size())
	# Garante que peças equipadas existam e estejam compradas.
	var padrao := _dados_padrao()["equipados"] as Dictionary
	for tipo in padrao:
		var id = dados["equipados"].get(tipo, padrao[tipo])
		var vale: bool = BancoDeDados.componente(StringName(id)) != null and possui_peca(id)
		dados["equipados"][tipo] = id if vale else padrao[tipo]


func salvar() -> void:
	if not gravacao_ativa:
		return
	var temporario := Constantes.ARQUIVO_SALVAMENTO + ".tmp"
	var arquivo := FileAccess.open(temporario, FileAccess.WRITE)
	if arquivo == null:
		push_error("Não foi possível gravar o salvamento (%s)." % error_string(FileAccess.get_open_error()))
		return
	arquivo.store_string(JSON.stringify(dados, "\t"))
	arquivo.close()
	var dir := DirAccess.open("user://")
	if dir:
		if dir.file_exists(Constantes.ARQUIVO_SALVAMENTO.get_file()):
			dir.remove(Constantes.ARQUIVO_SALVAMENTO.get_file())
		dir.rename(temporario.get_file(), Constantes.ARQUIVO_SALVAMENTO.get_file())


## Marca a fase como vencida alguma vez (a loja muda com isso; ver etapa 14 da v6).
func registrar_fase_vencida(id: String) -> void:
	if id != "" and not fase_vencida(id):
		dados["fases_vencidas"].append(id)


## A loja aparece neste estado pela primeira vez? (Já guarda como visto.)
func loja_mudou(indice: int) -> bool:
	if indice <= int(dados.get("loja_vista", 0)):
		return false
	dados["loja_vista"] = indice
	salvar()
	return true


func fase_vencida(id: String) -> bool:
	return id in dados.get("fases_vencidas", [])


func registrar_recorde_da_fase(id: String, pontos: int, dificuldade := Constantes.DIFICULDADE_PADRAO) -> void:
	if id != "" and pontos > recorde_da_fase(id):
		dados["recordes_por_fase"][id] = {"pontos": pontos, "dificuldade": dificuldade}


func recorde_da_fase(id: String) -> int:
	return int(_recorde_guardado(id).get("pontos", 0))


## Em que dificuldade o recorde da fase foi feito ("" = sem recorde).
func dificuldade_do_recorde(id: String) -> String:
	return String(_recorde_guardado(id).get("dificuldade", ""))


func _recorde_guardado(id: String) -> Dictionary:
	return (dados.get("recordes_por_fase", {}) as Dictionary).get(id, {})


func achou_dourada(id: String) -> bool:
	return id in (dados["latinhas_douradas"] as Array)


func guardar_dourada(id: String) -> void:
	if achou_dourada(id):
		return
	(dados["latinhas_douradas"] as Array).append(id)
	registrar_maximo("latinhas_douradas", latinhas_douradas())
	salvar()


func latinhas_douradas() -> int:
	return (dados["latinhas_douradas"] as Array).size()


# --- Moeda ---------------------------------------------------------------------------
func latinhas() -> int:
	return int(dados["latinhas"])


func adicionar_latinhas(quantidade: int) -> void:
	if quantidade <= 0:
		return
	dados["latinhas"] = latinhas() + quantidade
	dados["estatisticas"]["latinhas_totais"] = int(dados["estatisticas"]["latinhas_totais"]) + quantidade
	salvar()


func gastar_latinhas(quantidade: int) -> bool:
	if quantidade > latinhas():
		return false
	dados["latinhas"] = latinhas() - quantidade
	salvar()
	return true


# --- Peças do skate --------------------------------------------------------------------
func possui_peca(id) -> bool:
	return String(id) in dados["pecas"]


func adicionar_peca(id) -> void:
	if not possui_peca(id):
		dados["pecas"].append(String(id))
		salvar()


## Peça ganha (chefe, segredo ou desafio): entra na Garagem e na fila da tela PecaNova. `agora` = pode aparecer
## no meio da fase. Devolve false se já tinha.
func ganhar_peca(id: String, agora: bool) -> bool:
	if possui_peca(id):
		return false
	dados["pecas"].append(id)
	(dados["pecas_a_mostrar"] as Array).append({"id": id, "agora": agora})
	salvar()
	return true


## Primeira peça da fila que pode aparecer ("" = nenhuma). `so_agora`: só o que não espera a fase acabar.
func proxima_peca_a_mostrar(so_agora := false) -> String:
	for item in dados.get("pecas_a_mostrar", []):
		if not so_agora or bool(item["agora"]):
			return String(item["id"])
	return ""


func peca_mostrada(id: String) -> void:
	dados["pecas_a_mostrar"] = (dados["pecas_a_mostrar"] as Array).filter(func(item) -> bool: return String(item["id"]) != id)
	salvar()


## Amanheceu na fase: conta cada fase uma vez, somando corridas.
func registrar_amanhecer(id_fase: String) -> void:
	var lista: Array = dados["fases_amanhecidas"]
	if not id_fase in lista:
		lista.append(id_fase)
		registrar_maximo("fases_amanhecidas", lista.size())


func registrar_bonus_vencido(id: String) -> void:
	var lista: Array = dados["bonus_vencidos"]
	if not id in lista:
		lista.append(id)
	registrar_maximo("bonus_diferentes", lista.size())


func peca_equipada(tipo: String) -> String:
	return String(dados["equipados"].get(tipo, ""))


func equipar_peca(tipo: String, id) -> void:
	if possui_peca(id):
		dados["equipados"][tipo] = String(id)
		salvar()


# --- Oficina (melhorias permanentes) --------------------------------------------------
func nivel_permanente(id) -> int:
	return int(dados["melhorias_permanentes"].get(String(id), 0))


func definir_nivel_permanente(id, nivel: int) -> void:
	dados["melhorias_permanentes"][String(id)] = nivel
	salvar()


func manobra_desbloqueada(manobra: DadosDaManobra) -> bool:
	# Maldita: exige a conquista e, se tiver dono, jogar com ele.
	if manobra.eh_maldita():
		return (manobra.personagem == &"" or String(manobra.personagem) == _personagem_em_jogo()) \
			and tem_fita("manobra:%s" % manobra.id)
	if manobra.personagem != &"":
		return String(manobra.personagem) == _personagem_em_jogo()
	if manobra.desbloqueada_inicialmente:
		return true
	# Compras antigas da Oficina (v1) continuam valendo.
	if int(dados["melhorias_permanentes"].get("manobra_" + String(manobra.id), 0)) > 0:
		return true
	return tem_fita("manobra:%s" % manobra.id)


func golpe_desbloqueado(golpe: DadosDoGolpe) -> bool:
	if golpe.personagem != &"":
		return String(golpe.personagem) == _personagem_em_jogo()
	return golpe.inicial or tem_fita("golpe:%s" % golpe.id)


## Personagem da corrida em andamento (ou o selecionado, fora dela).
func _personagem_em_jogo() -> String:
	return Corrida.personagem_id if Corrida.ativa else personagem_selecionado()


## Estatística por personagem (conquistas próprias): soma em "<chave>_<personagem>".
func incrementar_do_personagem(chave: String, valor = 1) -> void:
	incrementar("%s_%s" % [chave, _personagem_em_jogo()], valor)


func registrar_maximo_do_personagem(chave: String, valor) -> void:
	registrar_maximo("%s_%s" % [chave, _personagem_em_jogo()], valor)


## O skatista da vez tem alguma Maldita (classe 6) para usar?
func tem_maldita_liberada() -> bool:
	return BancoDeDados.manobras().any(func(m: DadosDaManobra) -> bool: return m.eh_maldita() and manobra_desbloqueada(m))


# --- Fitas (manobras e golpes) -----------------------------------------------------------
func tem_fita(alvo: String) -> bool:
	return alvo in (dados["fitas"] as Array)


## A fita passa a ser do jogador e entra na fila da filmadora. Devolve false se já era.
func ganhar_fita(alvo: String, silencioso := false) -> bool:
	if tem_fita(alvo):
		return false
	dados["fitas"].append(alvo)
	(dados["desafios"] as Dictionary).erase(alvo)
	if not silencioso:
		dados["fitas_a_mostrar"].append(alvo)
	salvar()
	Eventos.fita_nova.emit(alvo)
	return true


## Primeira da fila da filmadora ("" = nenhuma).
func proxima_fita_a_mostrar() -> String:
	var fila: Array = dados["fitas_a_mostrar"]
	return String(fila[0]) if not fila.is_empty() else ""


func fita_mostrada(alvo: String) -> void:
	(dados["fitas_a_mostrar"] as Array).erase(alvo)
	salvar()


func progresso_do_desafio(alvo: String) -> int:
	return int((dados["desafios"] as Dictionary).get(alvo, 0))


func somar_no_desafio(alvo: String, quanto := 1) -> int:
	dados["desafios"][alvo] = progresso_do_desafio(alvo) + quanto
	return progresso_do_desafio(alvo)


func usos_da_fita(alvo: String) -> int:
	return int((dados["usos"] as Dictionary).get(alvo, 0))


func contar_uso(alvo: String) -> int:
	dados["usos"][alvo] = usos_da_fita(alvo) + 1
	return usos_da_fita(alvo)


## Conquista que entrega uma recompensa ("manobra", "golpe" ou "personagem").
func conquista_da_recompensa(tipo: String, id) -> DadosDaConquista:
	var alvo := "%s:%s" % [tipo, id]
	for c in BancoDeDados.conquistas():
		if alvo in (c as DadosDaConquista).recompensas:
			return c
	return null


# --- Conquistas ---------------------------------------------------------------------------
func conquista_obtida(id) -> bool:
	return String(id) in dados["conquistas"]


func valor_da_conquista(c: DadosDaConquista) -> float:
	return float(estatistica(c.estatistica))


func progresso_da_conquista(c: DadosDaConquista) -> float:
	if conquista_obtida(c.id):
		return 1.0
	return clampf(valor_da_conquista(c) / maxf(c.meta, 0.001), 0.0, 1.0)


## Confere as conquistas ligadas à estatística `chave` ("" = todas) e concede as cumpridas.
func verificar_conquistas(chave: String = "", silencioso := false) -> void:
	var novas := 0
	for c in BancoDeDados.conquistas():
		var conquista := c as DadosDaConquista
		if chave != "" and conquista.estatistica != chave:
			continue
		if conquista_obtida(conquista.id) or valor_da_conquista(conquista) < conquista.meta:
			continue
		dados["conquistas"].append(String(conquista.id))
		for r in conquista.recompensas:
			var tipo := r.get_slice(":", 0)
			var valor := r.get_slice(":", 1)
			if tipo == "personagem" and not personagem_liberado(valor):
				dados["personagens"].append(valor)
			elif tipo == "latinhas":
				dados["latinhas"] = int(dados["latinhas"]) + int(valor)
			elif tipo == "peca":
				ganhar_peca(valor, false)
			elif tipo in ["manobra", "golpe"]:
				ganhar_fita(r, silencioso)
		novas += 1
		if not silencioso:
			dados["conquistas_a_pregar"].append(String(conquista.id))
			Eventos.conquista_obtida.emit(conquista)
	if novas > 0:
		salvar()


## Devolve as conquistas que esperam a martelada e esvazia a fila.
func pregar_conquistas() -> Array:
	var novas: Array = (dados["conquistas_a_pregar"] as Array).duplicate()
	if not novas.is_empty():
		dados["conquistas_a_pregar"].clear()
		salvar()
	return novas


func total_de_conquistas() -> int:
	return dados["conquistas"].size()


## Compra um personagem bloqueado com latinhas (alternativa à conquista).
func comprar_personagem(personagem: DadosDoPersonagem) -> bool:
	if personagem_liberado(personagem.id) or personagem.preco <= 0:
		return false
	if not gastar_latinhas(personagem.preco):
		return false
	liberar_personagem(personagem.id)
	return true


func personagem_liberado(id) -> bool:
	return String(id) in dados["personagens"]


func liberar_personagem(id) -> void:
	if not personagem_liberado(id):
		dados["personagens"].append(String(id))
		salvar()


func personagem_selecionado() -> String:
	return String(dados.get("personagem_selecionado", "bode"))


func selecionar_personagem(id) -> void:
	if personagem_liberado(id):
		dados["personagem_selecionado"] = String(id)
		salvar()


# --- Estrelas ----------------------------------------------------------------------------
func estrelas_da_fase(id_fase) -> int:
	return int(dados["estrelas"].get(String(id_fase), 0))


func estrelas_na_dificuldade(id_fase: String, dificuldade: String) -> int:
	return int((dados["estrelas_por_dificuldade"] as Dictionary).get(id_fase, {}).get(dificuldade, 0))


func registrar_estrelas(id_fase, quantidade: int, dificuldade := Constantes.DIFICULDADE_PADRAO) -> bool:
	if quantidade > estrelas_na_dificuldade(String(id_fase), dificuldade):
		(dados["estrelas_por_dificuldade"] as Dictionary).get_or_add(String(id_fase), {})[dificuldade] = quantidade
	if quantidade > estrelas_da_fase(id_fase):
		dados["estrelas"][String(id_fase)] = quantidade
		salvar()
		return true
	return false


func total_de_estrelas() -> int:
	var total := 0
	for chave in dados["estrelas"]:
		total += int(dados["estrelas"][chave])
	return total


# --- Estatísticas e recordes ---------------------------------------------------------------
func estatistica(chave: String):
	return dados["estatisticas"].get(chave, 0)


func incrementar(chave: String, valor = 1) -> void:
	dados["estatisticas"][chave] = dados["estatisticas"].get(chave, 0) + valor
	verificar_conquistas(chave)


func registrar_maximo(chave: String, valor) -> void:
	if valor > dados["estatisticas"].get(chave, 0):
		dados["estatisticas"][chave] = valor
		verificar_conquistas(chave)


func melhor_pontuacao() -> int:
	var recordes: Array = dados["recordes"]
	return int(recordes[0]["pontos"]) if recordes.size() > 0 else 0


## Registra um recorde; retorna a posição (1 = primeiro) ou 0 se não entrou na lista.
## Registra a pontuação no ranking e devolve a posição (1 = melhor) ou 0 se não entrou.
func registrar_recorde(pontos: int, fase_alcancada: String, abates: int, personagem: String,
		dificuldade := Constantes.DIFICULDADE_PADRAO) -> int:
	if pontos <= 0:
		return 0
	var recordes: Array = dados["recordes"]
	var entrada := {"pontos": pontos, "fase": fase_alcancada, "abates": abates, "personagem": personagem, "dificuldade": dificuldade,
		"data": Time.get_date_string_from_system()}
	recordes.append(entrada)
	recordes.sort_custom(func(a, b): return int(a["pontos"]) > int(b["pontos"]))
	while recordes.size() > MAXIMO_RECORDES:
		recordes.pop_back()
	registrar_maximo("maior_pontuacao", pontos)
	salvar()
	var posicao := recordes.find(entrada)
	return posicao + 1 if posicao >= 0 else 0


## Última dificuldade escolhida na porta de uma fase (Quebrada até a pessoa mudar).
func dificuldade_selecionada() -> String:
	return String(dados.get("dificuldade", Constantes.DIFICULDADE_PADRAO))


func selecionar_dificuldade(id: String) -> void:
	dados["dificuldade"] = id
	salvar()


func recordes() -> Array:
	return dados["recordes"]


# --- Corrida salva ------------------------------------------------------------------------
func tem_corrida_salva() -> bool:
	return not (dados.get("corrida_salva", {}) as Dictionary).is_empty()


func gravar_corrida(estado: Dictionary) -> void:
	dados["corrida_salva"] = estado
	salvar()


func corrida_salva() -> Dictionary:
	return dados.get("corrida_salva", {})


func apagar_corrida_salva() -> void:
	dados["corrida_salva"] = {}
	salvar()


## Primeira vez: a corrida de estreia ainda não terminou (nem morte nem fase passada).
func primeira_vez() -> bool:
	return not bool(dados.get("primeira_corrida_feita", false))


func marcar_primeira_corrida_feita() -> void:
	if primeira_vez():
		dados["primeira_corrida_feita"] = true
		salvar()


func cutscene_vista(id: String) -> bool:
	return id in (dados.get("cutscenes_vistas", []) as Array)


## A que está guardada para antes do próximo mapa ("" se não há, já foi vista ou não existe mais).
func cutscene_pendente() -> String:
	var id := String(dados.get("cutscene_pendente", ""))
	return id if id != "" and not cutscene_vista(id) and not CatalogoDeCutscenes.dados(id).is_empty() else ""


func guardar_cutscene_pendente(id: String) -> void:
	dados["cutscene_pendente"] = id


func marcar_cutscene_vista(id: String) -> void:
	if String(dados.get("cutscene_pendente", "")) == id:
		dados["cutscene_pendente"] = ""
	var refeitas: Array = dados.get_or_add("cutscenes_refeitas_vistas", [])
	if cutscene_vista(id) and not id in refeitas:
		refeitas.append(id)
		salvar()
	if not cutscene_vista(id):
		if not id in refeitas:
			refeitas.append(id)
		if not dados.has("cutscenes_vistas"):
			dados["cutscenes_vistas"] = []
		dados["cutscenes_vistas"].append(id)
		salvar()


func tutorial_concluido() -> bool:
	return bool(dados.get("tutorial_concluido", false))


func marcar_tutorial_concluido() -> void:
	dados["tutorial_concluido"] = true
	salvar()


## Dicas que aparecem só nas primeiras vezes: soma uma e diz quantas já foram.
func contar_dica(id: String) -> int:
	if not dados.has("dicas_contadas"):
		dados["dicas_contadas"] = {}
	var contagem: Dictionary = dados["dicas_contadas"]
	contagem[id] = int(contagem.get(id, 0)) + 1
	salvar()
	return contagem[id]
