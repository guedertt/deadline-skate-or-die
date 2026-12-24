class_name AnelDaBatida
extends Node3D
## O círculo no chão do Fominha: um anel fecha até os pés a cada batida da música, então dá para acertar o ritmo sem
## som nenhum. O anel de dentro clareia enquanto vale; em volta dele, cinco marcas acendem com os degraus da passiva.

const RAIO := 0.72
const LONGE := 2.1
const COR := Color(1.0, 0.82, 0.12)
const COR_CERTA := Color(0.45, 1.0, 0.35)
const COR_ERRADA := Color(1.0, 0.35, 0.25)

var passiva: PassivaDoPersonagem
var _alvo: MeshInstance3D
var _fecha: MeshInstance3D
var _marcas: Array[MeshInstance3D] = []
var _resposta := 0.0
var _cor_da_resposta := COR_CERTA


static func criar(nova: PassivaDoPersonagem) -> AnelDaBatida:
	var a := AnelDaBatida.new()
	a.name = "AnelDaBatida"
	a.passiva = nova
	return a


func _ready() -> void:
	top_level = true
	_alvo = _anel(0.05)
	_fecha = _anel(0.035)
	for i in PassivaDoPersonagem.MAX_DEGRAUS:
		var m := MalhaLowPoly.new()
		var a := TAU * i / PassivaDoPersonagem.MAX_DEGRAUS - PI * 0.5
		m.caixa(Vector3(cos(a), 0, sin(a)) * (RAIO + 0.17), Vector3(0.2, 0.012, 0.07), Color.WHITE, Vector3(0, -rad_to_deg(a) + 90.0, 0))
		_marcas.append(_no(m))
	passiva.bateu.connect(_ao_bater)


func _anel(grosso: float) -> MeshInstance3D:
	var m := MalhaLowPoly.new()
	m.tubo(Vector3.ZERO, RAIO + grosso, RAIO - grosso, 0.012, 28, Color.WHITE)
	return _no(m)


func _no(m: MalhaLowPoly) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = COR
	var no := m.instancia(material)
	no.material_override = material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(no)
	return no


func _ao_bater(certa: bool) -> void:
	_resposta = 1.0
	_cor_da_resposta = COR_CERTA if certa else COR_ERRADA


func _process(delta: float) -> void:
	var jogador := passiva.jogador
	visible = is_instance_valid(jogador) and jogador.pode_agir()
	if not visible:
		return
	_resposta = move_toward(_resposta, 0.0, delta * 3.0)
	global_position = _chao(jogador)
	var fracao := Audio.fracao_da_batida
	_fecha.scale = Vector3(1, 1, 1) * lerpf(LONGE, 1.0, fracao)
	_pintar(_fecha, COR, fracao * 0.75)
	var vale := PassivaDoPersonagem.na_batida()
	var cor := Color.WHITE if vale else COR.darkened(0.25)
	_pintar(_alvo, cor.lerp(_cor_da_resposta, _resposta), 0.95 if vale or _resposta > 0.0 else 0.5)
	for i in _marcas.size():
		var acesa := i < passiva.degraus
		_pintar(_marcas[i], COR_CERTA if acesa else COR.darkened(0.5), 0.95 if acesa else 0.3)


func _pintar(no: MeshInstance3D, cor: Color, alfa: float) -> void:
	(no.material_override as StandardMaterial3D).albedo_color = Color(cor.r, cor.g, cor.b, alfa)


## No ar o círculo continua desenhado no piso, embaixo dele.
func _chao(jogador: Jogador) -> Vector3:
	var p := jogador.global_position
	if not jogador.is_on_floor():
		var raio := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.4, 0), p - Vector3(0, 14, 0), Constantes.CAMADA_MUNDO)
		var batida := jogador.get_world_3d().direct_space_state.intersect_ray(raio)
		if not batida.is_empty():
			p = batida["position"]
	return p + Vector3(0, 0.04, 0)
