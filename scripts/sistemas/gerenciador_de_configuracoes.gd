extends Node
## Autoload "Configuracoes": opções de vídeo, áudio, jogabilidade e mapeamento de teclas.
## Os padrões de controles vêm de configuracoes/controles/controles_padrao.cfg e as escolhas do
## jogador são gravadas em user://configuracoes.cfg.

signal alterado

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
var _qualidade_cfg := ConfigFile.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_carregar_padroes()
	carregar()
	aplicar_controles()
	aplicar_video()


## Percebe se a pessoa trocou de teclado para controle (ou o contrário) e avisa a interface.
func _input(evento: InputEvent) -> void:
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
	for acao in _acoes_padrao:
		if not InputMap.has_action(acao):
			InputMap.add_action(acao, ZONA_MORTA_EIXO)
		InputMap.action_erase_events(acao)
		for descricao in _mapeamento_atual(acao):
			var evento := _criar_evento(descricao)
			if evento:
				InputMap.action_add_event(acao, evento)


## Substitui a tecla principal (teclado/mouse) de uma ação, mantendo os comandos do controle.
func redefinir_acao(acao: String, evento: InputEvent) -> void:
	var descricao := _descrever_evento(evento)
	if descricao == "":
		return
	var atual := _mapeamento_atual(acao)
	var novo: PackedStringArray = [descricao]
	for d in atual:
		if d.begins_with("joy_"):
			novo.append(d)
	_acoes_usuario[acao] = novo
	aplicar_controles()
	salvar()
	alterado.emit()


func restaurar_controles_padrao() -> void:
	_acoes_usuario.clear()
	aplicar_controles()
	salvar()
	alterado.emit()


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
			return "Botão %s" % partes[1]
		"joy_eixo":
			return "Eixo %s" % partes[1]
	return descricao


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
const VERSAO_OPCOES := 4


func salvar() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("opcoes", "versao", VERSAO_OPCOES)
	for opcao in OPCOES:
		cfg.set_value("opcoes", opcao, get(opcao))
	for acao in _acoes_usuario:
		cfg.set_value("controles", acao, _acoes_usuario[acao])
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
