class_name TrilhaSonora
extends Node
## A música do jogo (filha do Audio) e o relógio de batida.
## Cada faixa é um punhado de camadas do mesmo tamanho tocadas juntas (AudioStreamSynchronized). Trocas dentro da partida
## esperam o começo do compasso, com virada de bateria; acelerar é trocar de etapa, nunca mexer no tom.
## O relógio segue a posição real da música, já descontado o atraso da placa de som, e continua contando sem música.

## Andamentos por família: as quatro etapas da fase (ferramentas/gerar_audio.py usa os mesmos).
const ANDAMENTOS := {"exploracao": [144, 152, 162, 174], "tensao": [100, 110, 122, 136]}
const FAMILIA := {"pista_velha": "exploracao", "pizzaria": "exploracao", "metro": "tensao", "glub_park": "exploracao",
	"usina": "tensao", "marco_zero": "exploracao"}
const CHEFES := {"zelador": 126.0, "rei_do_transito": 156.0, "mae_do_metro": 132.0, "glubao": 160.0, "a_prensa": 138.0, "pro_morto": 152.0}
const FORMAS := [1.0, 1.08, 1.16]
const SOLTAS := {"menu": 118.0, "exploracao": 152.0, "tensao": 100.0, "horda": 178.0, "chefe": 140.0, "perseguicao": 188.0,
	"show_da_marrom": 166.0, "amanhecer": 104.0, "minichefe": 164.0, "sufoco_1": 180.0, "sufoco_2": 192.0, "sufoco_3": 204.0}
## Quando cada etapa começa, em fração do relógio da fase.
const COMECO_DA_ETAPA := [0.0, 0.25, 0.55, 0.8]
const TAXA := 22050.0
const MUDO := -80.0
## Volume de cada camada (dB) conforme a situação.
const SITUACOES := {
	"cheia": {"base": 0.0, "bateria": 0.0, "riff": 0.0, "horda": MUDO},
	"horda": {"base": 0.0, "bateria": MUDO, "riff": -2.0, "horda": 2.0},
	"respiro": {"base": 1.0, "bateria": MUDO, "riff": MUDO, "horda": MUDO},
}
const CRUZAMENTO := 0.06


## Uma faixa tocando.
class Faixa:
	var nome := ""
	var camadas: PackedStringArray = []
	var mistura: AudioStreamSynchronized
	var tocador: AudioStreamPlayer
	## Segundos por batida.
	var passo := 0.5
	var duracao := 0.0
	var em_loop := true
	var voltas := 0
	var ultima_posicao := 0.0
	var ganho := 0.0
	var alvo := 1.0
	var rampa := 1.0
	var volumes: Array[float] = []

	func posicao_bruta() -> float:
		var p := tocador.get_playback_position()
		if p < ultima_posicao - duracao * 0.5:
			voltas += 1
		ultima_posicao = p
		return voltas * duracao + p


var batida_atual := 0
var fracao_da_batida := 0.0
## Segundos até a batida mais perto (para trás ou para a frente).
var distancia_da_batida := 1.0
var nome := ""
var situacao := "cheia"
var _faixas: Array[Faixa] = []
var _atual: Faixa
## Faixa que entra no próximo compasso ("" = nenhuma).
var _proxima := ""
var _virada_tocada := false
var _alvo_da_troca := 0.0
var _situacao_pedida := "cheia"
var _pedindo := false
var _tocador_da_virada: AudioStreamPlayer
var _baixar := 0.0
var _baixar_alvo := 0.0
var _baixar_rampa := 1.0
## Batida do relógio em que a faixa atual começou.
var _comeco := 0.0
var _relogio := 0.0
var _passo := 0.5
var _atraso := 0.0
var _confere_atraso := 0.0
var _antes := 0
var _guardadas: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -100
	_antes = Time.get_ticks_usec()
	_tocador_da_virada = _novo_tocador()


# --- Pedidos -----------------------------------------------------------------------------------
static func nome_da_etapa(fase: String, etapa: int) -> String:
	return "%s_%d" % [fase, clampi(etapa, 1, 4)]


static func etapa_do_progresso(progresso: float) -> int:
	var etapa := 1
	for i in COMECO_DA_ETAPA.size():
		if progresso >= float(COMECO_DA_ETAPA[i]):
			etapa = i + 1
	return etapa


static func nome_do_chefe(id: String, forma: int) -> String:
	return "chefe_%s_%d" % [id if CHEFES.has(id) else "zelador", clampi(forma, 1, 3)]


## Camadas e andamento de uma faixa pelo nome: {"camadas", "papeis", "bpm"}; vazio se não existe.
static func receita(qual: String) -> Dictionary:
	if SOLTAS.has(qual):
		return {"camadas": [qual], "papeis": [""], "bpm": SOLTAS[qual]}
	var fim := qual.rfind("_")
	var antes := qual.left(fim)
	var numero := qual.substr(fim + 1).to_int()
	if qual.begins_with("chefe_") and CHEFES.has(antes.trim_prefix("chefe_")):
		return {"camadas": [qual], "papeis": [""], "bpm": float(CHEFES[antes.trim_prefix("chefe_")]) * float(FORMAS[numero - 1])}
	if FAMILIA.has(antes) and numero in [1, 2, 3, 4]:
		var familia: String = FAMILIA[antes]
		var camadas := ["%s_%d_base" % [antes, numero], "%s_%d_bateria" % [familia, numero], "%s_%d_horda" % [familia, numero]]
		var papeis := ["base", "bateria", "horda"]
		if numero > 1:
			camadas.append("%s_%d_riff" % [antes, numero])
			papeis.append("riff")
		return {"camadas": camadas, "papeis": papeis, "bpm": float(ANDAMENTOS[familia][numero - 1]), "virada": "%s_%d_virada" % [familia, numero]}
	return {}


## Segundos por batida: nas faixas da trilha a batida é um número inteiro de amostras.
static func passo_de(qual: String) -> float:
	var r := receita(qual)
	if r.is_empty():
		return 0.5
	var bpm := float(r["bpm"])
	return 60.0 / bpm if SOLTAS.has(qual) and not (qual == "minichefe" or qual.begins_with("sufoco")) else roundf(TAXA * 60.0 / bpm) / TAXA


## Troca com cruzamento de volumes (menus, cutscenes, começo e fim de fase). Nome de fase toca a etapa 1 dela.
func tocar(qual: String, transicao: float) -> void:
	if FAMILIA.has(qual):
		qual = nome_da_etapa(qual, 1)
	if qual == nome and _proxima == "":
		return
	_proxima = ""
	nome = qual
	situacao = _situacao_pedida if _pedindo else "cheia"
	_situacao_pedida = situacao
	_baixar = 0.0
	_baixar_alvo = 0.0
	for f in _faixas:
		_sumir(f, transicao)
	_atual = null
	var nova := _criar(qual)
	if nova == null:
		return
	nova.rampa = 1.0 / maxf(transicao, 0.01)
	_comeco = ceilf(_relogio / 4.0) * 4.0
	nova.tocador.play()
	_atual = nova


## Troca no começo do próximo compasso, com virada. `qual_situacao`: "cheia", "horda" ou "respiro".
func pedir(qual: String, qual_situacao := "cheia") -> void:
	if FAMILIA.has(qual):
		qual = nome_da_etapa(qual, 1)
	if _atual == null or not _atual.tocador.playing:
		_situacao_pedida = qual_situacao
		if qual != nome or _atual == null:
			_pedindo = true
			tocar(qual, 0.3)
			_pedindo = false
		return
	if qual == nome:
		_proxima = ""
	elif qual != _proxima:
		_proxima = qual
		_virada_tocada = false
		_guardar(qual)
	_situacao_pedida = qual_situacao


func parar(transicao: float) -> void:
	nome = ""
	_proxima = ""
	for f in _faixas:
		_sumir(f, transicao)
	_atual = null


func baixar(volume_db: float, duracao: float) -> void:
	_baixar_alvo = volume_db
	_baixar_rampa = absf(volume_db - _baixar) / maxf(duracao, 0.01)


## Solta tudo (fechar o jogo).
func liberar() -> void:
	parar(0.01)
	for f in _faixas:
		f.tocador.stop()
		f.tocador.stream = null
	_faixas.clear()
	_guardadas.clear()
	if _tocador_da_virada:
		_tocador_da_virada.stop()
		_tocador_da_virada.stream = null


func faixa_atual() -> Faixa:
	return _atual


# --- Montagem ----------------------------------------------------------------------------------
func _novo_tocador() -> AudioStreamPlayer:
	var t := AudioStreamPlayer.new()
	t.bus = "Musica"
	add_child(t)
	return t


func _som(arquivo: String) -> AudioStream:
	var caminho := "res://audio/musicas/%s.wav" % arquivo
	return load(caminho) as AudioStream if ResourceLoader.exists(caminho) else null


## Carrega antes da hora: a troca no compasso não pode esperar o disco.
func _guardar(qual: String) -> void:
	if _guardadas.has(qual):
		return
	var r := receita(qual)
	var sons: Array = []
	for arquivo: String in r.get("camadas", [qual]):
		sons.append(_som(arquivo))
	if r.has("virada"):
		sons.append(_som(r["virada"]))
	if _guardadas.size() > 14:
		_guardadas.clear()
	_guardadas[qual] = sons


## Carrega as quatro etapas da fase de uma vez (na entrada, com a tela de carregamento).
func preparar_fase(fase: String) -> void:
	for etapa in [1, 2, 3, 4]:
		_guardar(nome_da_etapa(fase, etapa))


func _criar(qual: String) -> Faixa:
	_guardar(qual)
	var r := receita(qual)
	var arquivos: Array = r.get("camadas", [qual])
	var primeiro := _guardadas[qual][0] as AudioStreamWAV
	if primeiro == null:
		return null
	var f := Faixa.new()
	f.nome = qual
	f.em_loop = not r.is_empty()
	f.passo = passo_de(qual)
	f.mistura = AudioStreamSynchronized.new()
	f.mistura.stream_count = arquivos.size()
	for i in arquivos.size():
		var som := _guardadas[qual][i] as AudioStreamWAV
		var amostras := int(roundf(som.get_length() * som.mix_rate))
		if f.em_loop:
			if not SOLTAS.has(qual) or qual == "minichefe" or qual.begins_with("sufoco"):
				var batida := int(roundf(f.passo * TAXA))
				amostras = int(roundf(float(amostras) / batida)) * batida
			som.loop_mode = AudioStreamWAV.LOOP_FORWARD
			som.loop_begin = 0
			som.loop_end = amostras
		f.duracao = maxf(f.duracao, amostras / float(som.mix_rate))
		f.mistura.set_sync_stream(i, som)
		f.camadas.append(String(r["papeis"][i]) if f.em_loop else "")
		f.volumes.append(1.0)
	f.tocador = _novo_tocador()
	f.tocador.stream = f.mistura
	f.tocador.volume_db = MUDO
	_vestir_situacao(f, 1000.0)
	_faixas.append(f)
	return f


func _sumir(f: Faixa, transicao: float) -> void:
	f.alvo = 0.0
	f.rampa = 1.0 / maxf(transicao, 0.01)


func _vestir_situacao(f: Faixa, passo_de_volume: float) -> void:
	for i in f.camadas.size():
		var pedido: float = SITUACOES[situacao].get(f.camadas[i], 0.0)
		f.volumes[i] = move_toward(f.volumes[i], 0.0 if pedido <= MUDO else db_to_linear(pedido), passo_de_volume)
		f.mistura.set_sync_stream_volume(i, linear_to_db(maxf(f.volumes[i], 0.0001)))


# --- A cada quadro -----------------------------------------------------------------------------
func _process(_delta: float) -> void:
	# Tempo de verdade: a câmera lenta não muda o andamento da música.
	var agora := Time.get_ticks_usec()
	var real := minf((agora - _antes) / 1000000.0, 0.5)
	_antes = agora
	_baixar = move_toward(_baixar, _baixar_alvo, _baixar_rampa * real)
	for f: Faixa in _faixas.duplicate():
		f.ganho = move_toward(f.ganho, f.alvo, f.rampa * real)
		f.tocador.volume_db = linear_to_db(maxf(f.ganho, 0.0001)) + _baixar
		_vestir_situacao(f, real / 0.12)
		if f.alvo <= 0.0 and f.ganho <= 0.0:
			f.tocador.stop()
			f.tocador.queue_free()
			_faixas.erase(f)
	_trocar_no_compasso()
	_andar_o_relogio(real, agora)


func _trocar_no_compasso() -> void:
	if _atual == null or not _atual.tocador.playing:
		return
	var batidas := _atual.posicao_bruta() / _atual.passo
	if _proxima != "" and not _virada_tocada:
		# A virada ocupa os dois últimos tempos do compasso.
		var falta := 4.0 - fposmod(batidas, 4.0)
		if falta <= 2.0 and falta > 1.6:
			_virada_tocada = true
			_alvo_da_troca = (floorf(batidas / 4.0) + 1.0) * 4.0
			var r := receita(_atual.nome)
			if r.has("virada") and _guardadas.has(_atual.nome):
				_tocador_da_virada.stream = _guardadas[_atual.nome][-1]
			else:
				_tocador_da_virada.stream = _som("exploracao_3_virada")
			_tocador_da_virada.volume_db = _baixar
			_tocador_da_virada.play((2.0 - falta) * _atual.passo)
	if _proxima != "" and _virada_tocada and batidas >= _alvo_da_troca:
		_virar(batidas)
	elif _proxima == "" and _situacao_pedida != situacao and fposmod(batidas, 4.0) < 0.5:
		situacao = _situacao_pedida


## O compasso virou: a faixa nova começa já no ponto em que estaria, então a batida não escorrega um quadro.
func _virar(batidas: float) -> void:
	var antiga := _atual
	situacao = _situacao_pedida
	var nova := _criar(_proxima)
	_proxima = ""
	_virada_tocada = false
	if nova == null:
		return
	nome = nova.nome
	_comeco += _alvo_da_troca
	nova.ganho = 0.0
	nova.rampa = 1.0 / CRUZAMENTO
	nova.tocador.volume_db = MUDO
	nova.tocador.play(fposmod((batidas - _alvo_da_troca) * antiga.passo, nova.duracao))
	_sumir(antiga, CRUZAMENTO)
	_atual = nova


func _andar_o_relogio(real: float, agora: int) -> void:
	if agora > _confere_atraso:
		_confere_atraso = agora + 5000000.0
		_atraso = clampf(AudioServer.get_output_latency(), 0.0, 0.25)
	if _atual:
		_passo = _atual.passo
	var esperado := _relogio + real / _passo
	if _atual and _atual.tocador.playing:
		var medido := _comeco + (_atual.posicao_bruta() + AudioServer.get_time_since_last_mix() - _atraso) / _passo
		var erro := medido - esperado
		# A posição vem aos pedaços: segue a música devagar e só salta quando a faixa mudou de lugar.
		esperado = medido if absf(erro) > 0.35 else esperado + erro * minf(real * 6.0, 1.0)
	_relogio = maxf(_relogio, esperado)
	if get_tree().paused:
		return
	var cheia := floori(_relogio)
	fracao_da_batida = _relogio - cheia
	distancia_da_batida = minf(fracao_da_batida, 1.0 - fracao_da_batida) * _passo
	if cheia != batida_atual:
		batida_atual = cheia
		Eventos.batida.emit(cheia)


## Segundos por batida agora.
func duracao_da_batida() -> float:
	return _passo
