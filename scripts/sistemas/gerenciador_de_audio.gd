extends Node
## Autoload "Audio": efeitos sonoros (com pool de players), loops contínuos (rodas, grind, chuva)
## e trilha sonora com transição suave (crossfade) entre estados do jogo.
## Todos os sons são arquivos .wav originais gerados por ferramentas/gerar_audio.py.

const PASTAS := ["res://audio/efeitos_sonoros", "res://audio/interface", "res://audio/musicas", "res://audio/ambiente"]
const TAMANHO_DO_POOL := 28
const SONS_EM_LOOP := ["rodas_loop", "grind_loop", "chuva", "vento", "ambiente_horror", "fogo_loop",
	"ambiente_pizzaria", "ambiente_metro", "ambiente_parque", "ambiente_usina", "ambiente_destrocos",
	"menu", "exploracao", "horda", "chefe", "tensao", "perseguicao", "show_da_marrom", "amanhecer"]

var _sons: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _ultimo_toque: Dictionary = {}
var _loops: Dictionary = {}
var _musica_a: AudioStreamPlayer
var _musica_b: AudioStreamPlayer
var _musica_ativa: AudioStreamPlayer
var _nome_musica := ""
var _ambiente: AudioStreamPlayer
var _nome_ambiente := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_criar_barramentos()
	_carregar_sons()
	for i in TAMANHO_DO_POOL:
		var player := AudioStreamPlayer.new()
		player.bus = "Efeitos"
		add_child(player)
		_pool.append(player)
	_musica_a = _novo_player("Musica")
	_musica_b = _novo_player("Musica")
	_ambiente = _novo_player("Efeitos")
	_musica_ativa = _musica_a
	Configuracoes.aplicar_audio()
	Configuracoes.alterado.connect(Configuracoes.aplicar_audio)


## Ao fechar o jogo, para e solta todos os sons (evita recursos de áudio presos na saída).
func _exit_tree() -> void:
	liberar_tudo()


func liberar_tudo() -> void:
	_nome_musica = ""
	_nome_ambiente = ""
	for player in find_children("*", "AudioStreamPlayer", true, false):
		var p := player as AudioStreamPlayer
		p.stop()
		p.stream = null
	_sons.clear()
	_loops.clear()


func _novo_player(barramento: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = barramento
	add_child(player)
	return player


func _criar_barramentos() -> void:
	for nome in ["Musica", "Efeitos"]:
		if AudioServer.get_bus_index(nome) == -1:
			AudioServer.add_bus()
			var indice := AudioServer.bus_count - 1
			AudioServer.set_bus_name(indice, nome)
			AudioServer.set_bus_send(indice, "Master")
	var master := AudioServer.get_bus_index("Master")
	if AudioServer.get_bus_effect_count(master) == 0:
		# Som lo-fi (opção "som_lofi"): corta graves e agudos como caixinha de som velha e
		# reduz a resolução das amostras (grão de fita). Os mesmos sons, só mais sujos.
		var graves := AudioEffectHighPassFilter.new()
		graves.cutoff_hz = 110.0
		AudioServer.add_bus_effect(master, graves)
		var agudos := AudioEffectLowPassFilter.new()
		agudos.cutoff_hz = 5200.0
		agudos.resonance = 0.62
		AudioServer.add_bus_effect(master, agudos)
		var grao := AudioEffectDistortion.new()
		grao.mode = AudioEffectDistortion.MODE_LOFI
		grao.drive = 0.32
		grao.pre_gain = 0.0
		grao.post_gain = 0.0
		AudioServer.add_bus_effect(master, grao)
		# Limitador no master evita distorção quando dezenas de zumbis morrem ao mesmo tempo.
		AudioServer.add_bus_effect(master, AudioEffectHardLimiter.new())
		for i in 3:
			AudioServer.set_bus_effect_enabled(master, i, Configuracoes.som_lofi)
	# Efeitos: passa-baixa e ganho usados para abafar o mundo (cena de morte). Normalmente neutros.
	var efeitos := AudioServer.get_bus_index("Efeitos")
	if AudioServer.get_bus_effect_count(efeitos) == 0:
		var abafador := AudioEffectLowPassFilter.new()
		abafador.cutoff_hz = 20000.0
		AudioServer.add_bus_effect(efeitos, abafador)
		AudioServer.add_bus_effect(efeitos, AudioEffectAmplify.new())


## Abafa efeitos e ambiente (cena de morte): o mundo some num passa-baixa e fica mais baixo.
## `ativo` false devolve tudo ao normal.
func abafar(ativo: bool, duracao := 0.6) -> void:
	var efeitos := AudioServer.get_bus_index("Efeitos")
	if efeitos < 0 or AudioServer.get_bus_effect_count(efeitos) < 2:
		return
	var abafador := AudioServer.get_bus_effect(efeitos, 0) as AudioEffectLowPassFilter
	var ganho := AudioServer.get_bus_effect(efeitos, 1) as AudioEffectAmplify
	if ativo:
		parar_todos_os_loops()
	if duracao <= 0.0:
		abafador.cutoff_hz = 650.0 if ativo else 20000.0
		ganho.volume_db = -12.0 if ativo else 0.0
		return
	var tween := create_tween().set_parallel()
	tween.tween_property(abafador, "cutoff_hz", 650.0 if ativo else 20000.0, duracao).set_trans(Tween.TRANS_EXPO)
	tween.tween_property(ganho, "volume_db", -12.0 if ativo else 0.0, duracao)


func _carregar_sons() -> void:
	for pasta: String in PASTAS:
		var dir := DirAccess.open(pasta)
		if dir == null:
			continue
		for arquivo in dir.get_files():
			var limpo := arquivo.trim_suffix(".import").trim_suffix(".remap")
			if not limpo.ends_with(".wav"):
				continue
			var nome := limpo.get_basename()
			if _sons.has(nome):
				continue
			var caminho := pasta.path_join(limpo)
			if not ResourceLoader.exists(caminho):
				continue
			var stream := load(caminho) as AudioStreamWAV
			if stream == null:
				continue
			if nome in SONS_EM_LOOP and stream.loop_mode == AudioStreamWAV.LOOP_DISABLED:
				stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
				stream.loop_begin = 0
				stream.loop_end = int(stream.get_length() * stream.mix_rate)
			_sons[nome] = stream


func tem_som(nome: String) -> bool:
	return _sons.has(nome)


# --- Efeitos sonoros ------------------------------------------------------------------
func tocar(nome: String, volume_db: float = 0.0, variacao_tom: float = 0.08, tom: float = 1.0) -> void:
	var stream: AudioStream = _sons.get(nome)
	if stream == null:
		return
	var agora := Time.get_ticks_msec() / 1000.0
	var registro: Array = _ultimo_toque.get(nome, [0.0, 0])
	if agora - float(registro[0]) < 0.12:
		if int(registro[1]) >= 3:
			return
		registro[1] = int(registro[1]) + 1
	else:
		registro = [agora, 1]
	_ultimo_toque[nome] = registro
	var player := _player_livre()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = max(0.05, tom * (1.0 + randf_range(-variacao_tom, variacao_tom)))
	player.play()


## Toca um som com volume atenuado pela distância até a câmera.
func tocar_em(nome: String, posicao: Vector3, volume_db: float = 0.0, variacao_tom: float = 0.1) -> void:
	var camera := get_viewport().get_camera_3d() if get_viewport() else null
	if camera:
		var distancia := camera.global_position.distance_to(posicao)
		if distancia > 70.0:
			return
		volume_db -= clampf(distancia / 45.0, 0.0, 1.0) * 22.0
	tocar(nome, volume_db, variacao_tom)


func _player_livre() -> AudioStreamPlayer:
	for player in _pool:
		if not player.playing:
			return player
	# Todos ocupados: reaproveita o que está tocando há mais tempo.
	var mais_antigo := _pool[0]
	for player in _pool:
		if player.get_playback_position() > mais_antigo.get_playback_position():
			mais_antigo = player
	return mais_antigo


# --- Loops contínuos (rodas, grind...) -----------------------------------------------
func iniciar_loop(chave: String, nome: String, volume_db: float = -80.0) -> void:
	if _loops.has(chave) or not _sons.has(nome):
		return
	var player := _novo_player("Efeitos")
	# Loops de jogabilidade pausam junto com o jogo (o autoload em si roda sempre).
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.stream = _sons[nome]
	player.volume_db = volume_db
	player.play()
	_loops[chave] = player


func ajustar_loop(chave: String, volume_db: float, tom: float = 1.0) -> void:
	var player: AudioStreamPlayer = _loops.get(chave)
	if player:
		player.volume_db = FuncoesAuxiliares.suavizar(player.volume_db, volume_db, 12.0, get_process_delta_time())
		player.pitch_scale = clampf(tom, 0.3, 3.0)


func parar_loop(chave: String) -> void:
	var player: AudioStreamPlayer = _loops.get(chave)
	if player:
		player.queue_free()
		_loops.erase(chave)


func parar_todos_os_loops() -> void:
	for chave in _loops.keys():
		parar_loop(chave)


# --- Música ------------------------------------------------------------------------------
func tocar_musica(nome: String, transicao: float = 1.5) -> void:
	if nome == _nome_musica:
		return
	_nome_musica = nome
	var anterior := _musica_ativa
	var nova := _musica_b if _musica_ativa == _musica_a else _musica_a
	_musica_ativa = nova
	if anterior.playing:
		var saida := create_tween()
		saida.tween_property(anterior, "volume_db", -60.0, transicao)
		saida.tween_callback(anterior.stop)
	if _sons.has(nome):
		nova.stream = _sons[nome]
		nova.volume_db = -50.0
		nova.play()
		var entrada := create_tween()
		entrada.tween_property(nova, "volume_db", 0.0, transicao)


## Baixa a trilha que está tocando (respiro entre ondas) ou devolve o volume (0 dB).
func baixar_musica(volume_db: float, duracao := 1.5) -> void:
	if _musica_ativa and _musica_ativa.playing:
		create_tween().tween_property(_musica_ativa, "volume_db", volume_db, duracao)


func parar_musica(transicao: float = 1.0) -> void:
	_nome_musica = ""
	for player in [_musica_a, _musica_b]:
		if player.playing:
			var tween := create_tween()
			tween.tween_property(player, "volume_db", -60.0, transicao)
			tween.tween_callback(player.stop)


func musica_atual() -> String:
	return _nome_musica


func tocar_ambiente(nome: String, volume_db: float = -8.0) -> void:
	if nome == _nome_ambiente:
		return
	_nome_ambiente = nome
	_ambiente.stop()
	if _sons.has(nome):
		_ambiente.stream = _sons[nome]
		_ambiente.volume_db = volume_db
		_ambiente.play()


func parar_ambiente() -> void:
	_nome_ambiente = ""
	_ambiente.stop()
