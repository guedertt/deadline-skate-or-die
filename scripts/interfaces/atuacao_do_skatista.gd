class_name AtuacaoDoSkatista
extends Node
## Toca as AnimacoesDeSkatista num boneco: pose procedural por cima do clipe parado, com o shape solto.
## Começar outra cancela a que estava tocando (nada se acumula).
##
## `palco` segura o corpo e o shape (é ele que anda e gira); o dono do palco cuida do lugar na fila.

signal aconteceu(evento: String)
signal terminou(qual: String)

const ENTRADA := 0.09
const SAIDA := 0.16
const SONS := {"bufada": "bufada", "berro": "berro", "shape": "aterrissagem", "ollie": "ollie", "vento": "manobra", "tranco": "folha",
	"giro": "derrapada_vazia", "pega": "madeira_aperta", "estalo": "estalo_dedos", "pancada": "impacto_forte", "soco": "impacto_grave", "toque": "toque_celular",
	"remada": "derrapada_vazia", "acorde": "acorde", "chute": "impacto", "cuspe": "cuspe"}

var dados: DadosDoPersonagem
var palco: Node3D
var rig: ModeloHumanoide
var shape: Node3D
var rosto: RostoExpressivo
## Bloqueados não mostram adereço nem cara.
var silhueta := false
var tocando := ""

var _t := 0.0
var _anim: Dictionary = {}
var _proximo_evento := 0
var _adereco: Node3D
## As mãos deste corpo chegam mais alto ou mais baixo do que chegavam quando a atuação foi escrita.
var _alcance := 1.0


static func criar(novos: DadosDoPersonagem, novo_palco: Node3D, novo_rig: ModeloHumanoide, novo_shape: Node3D, novo_rosto: RostoExpressivo) -> AtuacaoDoSkatista:
	var a := AtuacaoDoSkatista.new()
	a.dados = novos
	a.palco = novo_palco
	a.rig = novo_rig
	a.shape = novo_shape
	a.rosto = novo_rosto
	a._alcance = AnimacoesDeSkatista.alcance(String(novos.id), novo_rig)
	a._por_shape(AnimacoesDeSkatista.EM_PE)
	return a


func tocar(qual: String) -> void:
	_anim = AnimacoesDeSkatista.de(String(dados.id), qual)
	_repouso()
	if _anim.is_empty():
		tocando = ""
		return
	tocando = qual
	_t = 0.0
	_proximo_evento = 0
	rig.aplicar_imediato({})
	_amostrar()


## Para na hora e volta ao descanso.
func parar() -> void:
	tocando = ""
	_repouso()


func duracao() -> float:
	return float((_anim["quadros"] as Array)[-1][0]) if tocando != "" else 0.0


func _repouso() -> void:
	palco.position = Vector3.ZERO
	palco.rotation.y = 0.0
	rig.position.y = 0.0
	rig.definir_influencia_pose(0.0)
	_por_shape(AnimacoesDeSkatista.EM_PE)
	_tirar_adereco()
	if rosto:
		rosto.definir(RostoExpressivo.Expressao.NORMAL)


func _por_shape(s: Array) -> void:
	shape.position = (s[0] as Vector3) * _alcance
	shape.rotation_degrees = s[1]


func _process(delta: float) -> void:
	if tocando == "":
		return
	_t += delta
	var eventos: Array = _anim["eventos"]
	while _proximo_evento < eventos.size() and _t >= float(eventos[_proximo_evento][0]):
		_acontecer(eventos[_proximo_evento][1])
		_proximo_evento += 1
	var fim := duracao()
	if _t < fim:
		_amostrar()
		return
	var qual := tocando
	_t = fim
	_amostrar()
	tocando = ""
	if qual != "completa":  # a completa termina segurando a pose: a cena troca em seguida
		_repouso()
	terminou.emit(qual)


## Último valor de um extra até o quadro `i`.
func _extra(i: int, chave: String, padrao: Variant) -> Variant:
	for k in range(i, -1, -1):
		var q: Array = _anim["quadros"][k]
		if q.size() > 2 and (q[2] as Dictionary).has(chave):
			return q[2][chave]
	return padrao


func _amostrar() -> void:
	var quadros: Array = _anim["quadros"]
	var i := 0
	while i < quadros.size() - 2 and _t >= float(quadros[i + 1][0]):
		i += 1
	var t0 := float(quadros[i][0])
	var p := clampf((_t - t0) / maxf(float(quadros[i + 1][0]) - t0, 0.001), 0.0, 1.0)
	p = smoothstep(0.0, 1.0, p)
	var de: Dictionary = AnimacoesDeSkatista.EM_PE_FIRME.merged(quadros[i][1], true)
	var ate: Dictionary = AnimacoesDeSkatista.EM_PE_FIRME.merged(quadros[i + 1][1], true)
	var pose := {}
	for junta: String in de.merged(ate):
		pose[junta] = (de.get(junta, Vector3.ZERO) as Vector3).lerp(ate.get(junta, Vector3.ZERO), p)
	rig.aplicar_imediato(pose)
	var influencia := minf(_t / ENTRADA, 1.0)
	if tocando != "completa":
		influencia = minf(influencia, (duracao() - _t) / SAIDA)
	rig.definir_influencia_pose(clampf(influencia, 0.0, 1.0))
	var s0: Array = _extra(i, "s", AnimacoesDeSkatista.EM_PE)
	var s1: Array = _extra(i + 1, "s", AnimacoesDeSkatista.EM_PE)
	_por_shape([(s0[0] as Vector3).lerp(s1[0], p), (s0[1] as Vector3).lerp(s1[1], p)])
	palco.position = (_extra(i, "p", Vector3.ZERO) as Vector3).lerp(_extra(i + 1, "p", Vector3.ZERO), p)
	palco.rotation.y = deg_to_rad(lerpf(float(_extra(i, "g", 0.0)), float(_extra(i + 1, "g", 0.0)), p))
	rig.position.y = lerpf(float(_extra(i, "y", 0.0)), float(_extra(i + 1, "y", 0.0)), p)


func _acontecer(evento: String) -> void:
	if evento.begins_with("cara:"):
		if rosto:
			rosto.definir(RostoExpressivo.Expressao[evento.trim_prefix("cara:")])
		return
	if SONS.has(evento):
		Audio.tocar(SONS[evento], -8.0)
	match evento:
		"celular":
			var m := MalhaLowPoly.new()
			m.caixa(Vector3.ZERO, Vector3(0.075, 0.15, 0.014), Color(0.08, 0.08, 0.1))
			m.caixa(Vector3(0, 0.004, -0.009), Vector3(0.064, 0.125, 0.004), Color(0.7, 0.95, 1.0))
			_por_adereco("hand_r", m, Vector3(-0.09, 0.0, 0.07), Vector3(90, 0, 0))
		"chifrinho":  # indicador e mindinho em pé
			var m := MalhaLowPoly.new()
			for lado: float in [-1.0, 1.0]:
				m.caixa(Vector3(-0.05, 0, lado * 0.032), Vector3(0.11, 0.022, 0.022), rig.aparencia["pele"])
			_por_adereco("hand_r", m, Vector3(-0.1, 0.0, 0.0), Vector3.ZERO)
		"sem_celular", "sem_chifrinho":
			_tirar_adereco()
	aconteceu.emit(evento)


func _por_adereco(osso: String, m: MalhaLowPoly, desvio: Vector3, giro: Vector3) -> void:
	_tirar_adereco()
	if silhueta:
		return
	_adereco = m.instancia(Materiais.personagem())
	_adereco.position = rig.posicao_repouso(osso) + desvio
	_adereco.rotation_degrees = giro
	rig.anexo(osso).add_child(_adereco)


func _tirar_adereco() -> void:
	if is_instance_valid(_adereco):
		_adereco.queue_free()
	_adereco = null
