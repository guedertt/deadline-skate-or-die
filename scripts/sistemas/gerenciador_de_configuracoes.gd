extends Node
## Autoload "Configuracoes": opções de vídeo, áudio, jogabilidade e mapeamento de teclas.
## Os padrões de controles vêm de configuracoes/controles/controles_padrao.cfg e as escolhas do
## jogador são gravadas em user://configuracoes.cfg.

signal alterado
## Combinação do controle (joy_combo) apertada ou solta.
signal combo_do_controle(acao: String, apertado: bool)

const ZONA_MORTA_EIXO := 0.35

# Valores padrão das opções.
var volume_geral: float = 0.85
var volume_musica: float = 0.7
var volume_efeitos: float = 0.85
var sensibilidade_mouse: float = 1.0
var inverter_y: bool = false
var camera_automatica: bool = true
var tela_cheia: bool = false
var vsync: bool = true
## Visual lo-fi (pixels grandes, vértices tremidos, pontilhado) e sua intensidade.
var filtro_retro: bool = false
var intensidade_retro: float = 0.35
## Som lo-fi: abafado e granulado, como fita velha.
var som_lofi: bool = true
var tremor_tela: float = 1.0
var mostrar_numeros_dano: bool = true
var mostrar_tutorial: bool = true
## Caindo em cima de um corrimão, o grind encaixa sozinho (sem apertar o botão de grind).
var grind_automatico: bool = true
var qualidade: int = 1
## Menos tremor, clarão, partícula, balanço e câmera lenta.
var reduzir_efeitos: bool = false
## Avisos durante a fase: 0 = todos, 1 = só importantes (perigo, prêmio e erro).
var avisos_na_tela: int = 0

## A última entrada veio do controle? (muda as teclas mostradas na tela)
var usando_controle := false

var _acoes_padrao: Dictionary = {}
var _nomes_acoes: Dictionary = {}
var _acoes_redefiniveis: PackedStringArray = []
var _acoes_usuario: Dictionary = {}
## Recados da troca de teclas (tecla do jogador que colidiu com uma nova). Aparecem na tela de Controles.
var recados_de_controles: PackedStringArray = []
## Combinações do controle: {"acao", "botoes": [segurar..., apertar], "ativo"}.
var _combos: Array[Dictionary] = []
var _botoes_seguros: Dictionary = {}
var _qualidade_cfg := ConfigFile.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_carregar_padroes()
	carregar()
	aplicar_controles()
	aplicar_video()


## Percebe se a pessoa trocou de teclado para controle (ou o contrário) e avisa a interface.
func _input(evento: InputEvent) -> void:
	if evento is InputEventJoypadButton:
		_ler_combos(evento as InputEventJoypadButton)
	var controle := usando_controle
	if evento is InputEventJoypadButton or (evento is InputEventJoypadMotion and absf((evento as InputEventJoypadMotion).axis_value) > 0.5):
		controle = true
	elif evento is InputEventKey or evento is InputEventMouseButton or (evento is InputEventMouseMotion and (evento as InputEventMouseMotion).relative.length() > 4.0):
		controle = false
	if controle != usando_controle:
		usando_controle = controle
		Eventos.dispositivo_alterado.emit(controle)


## Quanto do tremor de tela vale agora (opção de tremor e "reduzir efeitos").
func forca_do_tremor() -> float:
	return tremor_tela * (0.25 if reduzir_efeitos else 1.0)


# --- Combinações do controle -----------------------------------------------------------
func _ler_combos(evento: InputEventJoypadButton) -> void:
	var botao := int(evento.button_index)
	if evento.pressed:
		_botoes_seguros[botao] = true
	else:
		_botoes_seguros.erase(botao)
	for combo in _combos:
		var botoes: Array = combo["botoes"]
		if combo["ativo"] and not evento.pressed and botoes.has(botao):
			combo["ativo"] = false
			Input.action_release(combo["acao"])
			combo_do_controle.emit(combo["acao"], false)
		elif evento.pressed and not combo["ativo"] and botoes[-1] == botao and botoes.all(func(b: int) -> bool: return _botoes_seguros.has(b)):
			combo["ativo"] = true
			Input.action_press(combo["acao"])
			combo_do_controle.emit(combo["acao"], true)


## Como Input.is_action_just_pressed, mas o último botão de uma combinação não aciona a ação simples dele
## (segurar LB e apertar RB é Maldita, não derrapada).
func apertou_agora(acao: String) -> bool:
	if not Input.is_action_just_pressed(acao):
		return false
	for combo in _combos:
		if combo["ativo"] and combo["acao"] != acao and Input.is_action_just_pressed(combo["acao"]) \
				and _mapeamento_atual(acao).has("joy_botao:%d" % combo["botoes"][-1]):
			return false
	return true


## Botões da combinação do controle desta ação, ou vazio.
func combo_da_acao(acao: String) -> Array:
	for combo in _combos:
		if combo["acao"] == acao:
			return combo["botoes"]
	return []


# --- Controles ---------------------------------------------------------------------
func _carregar_padroes() -> void:
	var cfg := ConfigFile.new()
	var erro := cfg.load(Constantes.ARQUIVO_CONTROLES_PADRAO)
	if erro != OK:
		push_error("Não foi possível ler os controles padrão (%s)." % error_string(erro))
		return
	for acao in cfg.get_section_keys("acoes"):
		_acoes_padrao[acao] = PackedStringArray(cfg.get_value("acoes", acao, []))
	if cfg.has_section("nomes"):
		for acao in cfg.get_section_keys("nomes"):
			_nomes_acoes[acao] = cfg.get_value("nomes", acao, acao)
	_acoes_redefiniveis = PackedStringArray(cfg.get_value("redefiniveis", "lista", []))
	_qualidade_cfg.load(Constantes.ARQUIVO_QUALIDADE)


func acoes_redefiniveis() -> PackedStringArray:
	return _acoes_redefiniveis


func nome_da_acao(acao: String) -> String:
	return _nomes_acoes.get(acao, acao)


func _mapeamento_atual(acao: String) -> PackedStringArray:
	if _acoes_usuario.has(acao):
		return _acoes_usuario[acao]
	return _acoes_padrao.get(acao, PackedStringArray())


func aplicar_controles() -> void:
	for combo in _combos:
		if combo["ativo"]:
			Input.action_release(combo["acao"])
	_combos.clear()
	for acao in _acoes_padrao:
		if not InputMap.has_action(acao):
			InputMap.add_action(acao, ZONA_MORTA_EIXO)
		InputMap.action_erase_events(acao)
		for descricao in _mapeamento_atual(acao):
			if descricao.begins_with("joy_combo:"):
				var botoes: Array = Array(descricao.get_slice(":", 1).split("+")).map(func(b: String) -> int: return int(b))
				_combos.append({"acao": acao, "botoes": botoes, "ativo": false})
				continue
			var evento := _criar_evento(descricao)
			if evento:
				InputMap.action_add_event(acao, evento)


## Substitui a tecla principal (teclado/mouse) de uma ação, mantendo os comandos do controle. Se a entrada
## veio do controle, é o contrário: troca o botão e mantém a tecla.
func redefinir_acao(acao: String, evento: InputEvent) -> void:
	_redefinir(acao, _descrever_evento(evento))


## Botões do controle na ordem em que foram apertados: um só, ou uma combinação.
func redefinir_com_botoes(acao: String, botoes: Array) -> void:
	if botoes.size() == 1:
		_redefinir(acao, "joy_botao:%d" % botoes[0])
	elif botoes.size() > 1:
		_redefinir(acao, "joy_combo:" + "+".join(botoes.map(func(b: int) -> String: return str(b))))


func _redefinir(acao: String, descricao: String) -> void:
	if descricao == "":
		return
	var do_controle := descricao.begins_with("joy_")
	var novo: PackedStringArray = [descricao]
	for d in _mapeamento_atual(acao):
		if d.begins_with("joy_") != do_controle:
			novo.append(d)
	_acoes_usuario[acao] = novo
	recados_de_controles.clear()
	aplicar_controles()
	salvar()
	alterado.emit()


func restaurar_controles_padrao() -> void:
	_acoes_usuario.clear()
	recados_de_controles.clear()
	aplicar_controles()
	salvar()
	alterado.emit()


## Ações que valem ao mesmo tempo com a mesma tecla ou botão: [[ação, ação, texto da tecla], ...].
func conflitos() -> Array:
	var achados := []
	for i in JUNTAS_NA_FASE.size():
		for k in range(i + 1, JUNTAS_NA_FASE.size()):
			for d in _mapeamento_atual(JUNTAS_NA_FASE[i]):
				if _mapeamento_atual(JUNTAS_NA_FASE[k]).has(d):
					achados.append([JUNTAS_NA_FASE[i], JUNTAS_NA_FASE[k], _texto_da_descricao(d)])
	return achados


## O botão (ou combinação) do controle de uma ação: "RB", "LB + RB". Vazio se não tiver.
func texto_do_controle(acao: String) -> String:
	for d in _mapeamento_atual(acao):
		if d.begins_with("joy_"):
			return _texto_da_descricao(d)
	return ""


## Texto da tecla principal de uma ação, para exibir na interface ("W", "Espaço", "Mouse Esq.").
func texto_da_acao(acao: String) -> String:
	for d in _mapeamento_atual(acao):
		if not d.begins_with("joy_"):
			return _texto_da_descricao(d)
	var mapa := _mapeamento_atual(acao)
	return _texto_da_descricao(mapa[0]) if mapa.size() > 0 else "—"


func _texto_da_descricao(descricao: String) -> String:
	var partes := descricao.split(":")
	match partes[0]:
		"tecla":
			var traducoes := {"Space": "Espaço", "Shift": "Shift", "Ctrl": "Ctrl", "Escape": "Esc",
				"Up": "↑", "Down": "↓", "Left": "←", "Right": "→", "Enter": "Enter", "Tab": "Tab"}
			return traducoes.get(partes[1], partes[1])
		"mouse":
			return {"1": "Mouse Esq.", "2": "Mouse Dir.", "3": "Mouse Meio"}.get(partes[1], "Mouse " + partes[1])
		"joy_botao":
			return nome_do_botao(int(partes[1]))
		"joy_combo":
			return " + ".join(Array(partes[1].split("+")).map(func(b: String) -> String: return nome_do_botao(int(b))))
		"joy_eixo":
			return {"4": "LT", "5": "RT"}.get(partes[1], "Analógico")
	return descricao


static func nome_do_botao(indice: int) -> String:
	return {0: "A", 1: "B", 2: "X", 3: "Y", 4: "SELECT", 6: "START", 7: "L3", 8: "R3", 9: "LB", 10: "RB",
		11: "↑", 12: "↓", 13: "←", 14: "→"}.get(indice, "Botão %d" % indice)


func _criar_evento(descricao: String) -> InputEvent:
	var partes := descricao.split(":")
	match partes[0]:
		"tecla":
			var codigo := OS.find_keycode_from_string(partes[1])
			if codigo == KEY_NONE:
				push_warning("Tecla desconhecida no mapeamento: %s" % partes[1])
				return null
			var tecla := InputEventKey.new()
			tecla.physical_keycode = codigo
			return tecla
		"mouse":
			var botao := InputEventMouseButton.new()
			botao.button_index = int(partes[1]) as MouseButton
			return botao
		"joy_botao":
			var jb := InputEventJoypadButton.new()
			jb.button_index = int(partes[1]) as JoyButton
			return jb
		"joy_eixo":
			var je := InputEventJoypadMotion.new()
			je.axis = int(partes[1]) as JoyAxis
			je.axis_value = float(partes[2])
			return je
	return null


func _descrever_evento(evento: InputEvent) -> String:
	if evento is InputEventKey:
		var codigo: Key = evento.physical_keycode if evento.physical_keycode != KEY_NONE else evento.keycode
		return "tecla:" + OS.get_keycode_string(codigo)
	if evento is InputEventMouseButton:
		return "mouse:%d" % evento.button_index
	if evento is InputEventJoypadButton:
		return "joy_botao:%d" % evento.button_index
	return ""


# --- Vídeo e áudio ----------------------------------------------------------------
func aplicar_video() -> void:
	# Tremedeira de vértices e textura entortada (shaders ps1/humanoide). Valem para o mundo
	# todo, inclusive menu e garagem.
	var lofi := clampf(intensidade_retro, 0.0, 1.0) if filtro_retro else 0.0
	RenderingServer.global_shader_parameter_set("grade_vertices", 0.0 if lofi < 0.05 else lerpf(320.0, 130.0, lofi))
	RenderingServer.global_shader_parameter_set("textura_afim", lofi * 0.75)
	if DisplayServer.get_name() == "headless":
		return
	var modo := DisplayServer.WINDOW_MODE_FULLSCREEN if tela_cheia else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != modo:
		DisplayServer.window_set_mode(modo)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)


func aplicar_audio() -> void:
	_definir_volume("Master", volume_geral)
	_definir_volume("Musica", volume_musica)
	_definir_volume("Efeitos", volume_efeitos)
	# Filtros lo-fi do master (criados pelo Audio): liga/desliga todos menos o limitador.
	var master := AudioServer.get_bus_index("Master")
	for i in AudioServer.get_bus_effect_count(master):
		if not AudioServer.get_bus_effect(master, i) is AudioEffectHardLimiter:
			AudioServer.set_bus_effect_enabled(master, i, som_lofi)


func _definir_volume(barramento: String, valor: float) -> void:
	var indice := AudioServer.get_bus_index(barramento)
	if indice >= 0:
		AudioServer.set_bus_volume_db(indice, linear_to_db(max(valor, 0.0001)))
		AudioServer.set_bus_mute(indice, valor <= 0.001)


## Valor de uma predefinição de qualidade (configuracoes/renderizacao/qualidade.cfg).
func valor_de_qualidade(chave: String, padrao = null):
	var secao: String = ["baixa", "media", "alta"][clampi(qualidade, 0, 2)]
	return _qualidade_cfg.get_value(secao, chave, padrao)


func definir(opcao: String, valor) -> void:
	set(opcao, valor)
	aplicar_video()
	aplicar_audio()
	salvar()
	alterado.emit()


# --- Persistência --------------------------------------------------------------------
const OPCOES := ["volume_geral", "volume_musica", "volume_efeitos", "sensibilidade_mouse", "inverter_y",
	"camera_automatica", "tela_cheia", "vsync", "filtro_retro", "intensidade_retro", "som_lofi", "tremor_tela",
	"mostrar_numeros_dano", "mostrar_tutorial", "grind_automatico", "qualidade",
	"reduzir_efeitos", "avisos_na_tela"]
## Versão do arquivo de opções. Na v3 o visual lo-fi ficou mais forte: arquivos antigos
## recebem a nova intensidade padrão.
const VERSAO_OPCOES := 5
## Ações que o jogador usa ao mesmo tempo na fase: duas com a mesma tecla é conflito.
const JUNTAS_NA_FASE := ["mover_frente", "mover_tras", "mover_esquerda", "mover_direita", "pular", "acelerar", "frear", "derrapar", "interagir",
	"alternar_skate", "manobra_flip", "manobra_giro", "manobra_grind", "manobra_maldita", "pausar", "lista_de_golpes", "mochila"]
## Padrões até a 6.0 das ações que mudaram na 6.1.
const PADROES_DA_V6 := {"alternar_skate": ["tecla:Q", "joy_botao:8"], "manobra_maldita": ["tecla:H", "joy_botao:10"]}
const TECLAS_DE_RESERVA := ["C", "V", "X", "Z", "G", "B"]


func salvar() -> void:
	if FuncoesAuxiliares.aberto_por_ferramenta():
		return
	var cfg := ConfigFile.new()
	cfg.set_value("opcoes", "versao", VERSAO_OPCOES)
	for opcao in OPCOES:
		cfg.set_value("opcoes", opcao, get(opcao))
	for acao in _acoes_usuario:
		cfg.set_value("controles", acao, _acoes_usuario[acao])
	if not recados_de_controles.is_empty():
		cfg.set_value("opcoes", "recados_de_controles", recados_de_controles)
	var erro := cfg.save(Constantes.ARQUIVO_CONFIGURACOES)
	if erro != OK:
		push_error("Não foi possível salvar as configurações (%s)." % error_string(erro))


func carregar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(Constantes.ARQUIVO_CONFIGURACOES) != OK:
		return
	for opcao in OPCOES:
		if cfg.has_section_key("opcoes", opcao):
			set(opcao, cfg.get_value("opcoes", opcao))
	var versao := int(cfg.get_value("opcoes", "versao", 1))
	if versao < 3:
		intensidade_retro = 0.75
	if versao < 4:
		# v4: o lo-fi passa a vir desligado (e mais leve ao ligar); quem quiser liga nas configurações.
		filtro_retro = false
		intensidade_retro = 0.35
	if cfg.has_section("controles"):
		for acao in cfg.get_section_keys("controles"):
			_acoes_usuario[acao] = PackedStringArray(cfg.get_value("controles", acao, []))
	recados_de_controles = PackedStringArray(cfg.get_value("opcoes", "recados_de_controles", []))
	if versao < 5:
		_migrar_teclas_da_v6()


## v6.1: a derrapada saiu do Ctrl para o Q e o skate foi para o R. Quem nunca mexeu recebe o novo; quem escolheu
## a própria tecla fica com ela, e a ação nova que colidir vai para uma tecla livre, com recado em Controles.
func _migrar_teclas_da_v6() -> void:
	recados_de_controles.clear()
	for acao: String in PADROES_DA_V6:
		if _acoes_usuario.has(acao) and Array(_acoes_usuario[acao]) == PADROES_DA_V6[acao]:
			_acoes_usuario.erase(acao)
	# O RB agora é a derrapada; a Maldita no controle virou combinação.
	if _acoes_usuario.has("manobra_maldita"):
		var maldita: Array = Array(_acoes_usuario["manobra_maldita"]).map(func(d: String) -> String: return "joy_combo:9+10" if d == "joy_botao:10" else d)
		_acoes_usuario["manobra_maldita"] = PackedStringArray(maldita)
	for acao: String in ["derrapar", "alternar_skate"]:
		if _acoes_usuario.has(acao):
			continue
		var dono := _dono_da_tecla(_acoes_padrao[acao][0], acao)
		if dono == "":
			continue
		for letra: String in TECLAS_DE_RESERVA:
			if _dono_da_tecla("tecla:" + letra, acao) == "":
				var novo := PackedStringArray(_acoes_padrao[acao])
				var antes := _texto_da_descricao(novo[0])
				novo[0] = "tecla:" + letra
				_acoes_usuario[acao] = novo
				recados_de_controles.append("%s já era sua em \"%s\": \"%s\" ficou na tecla %s." % [antes, nome_da_acao(dono), nome_da_acao(acao), letra])
				break


func _dono_da_tecla(descricao: String, menos: String) -> String:
	for acao in JUNTAS_NA_FASE:
		if acao != menos and _mapeamento_atual(acao).has(descricao):
			return acao
	return ""
