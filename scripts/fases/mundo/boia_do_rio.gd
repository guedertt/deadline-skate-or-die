class_name BoiaDoRio
extends Node3D
## Boia solta no rio lento do Glub Park. O rio está seco, mas a correnteza de Glub que sobrou ainda
## leva as boias: elas dão a volta no parque e quem encosta ganha um empurrão no sentido do rio.

const VELOCIDADE := 4.0
const EMPURRAO := 15.0
const RAIO := 1.5

var trilha: TrilhoCurvo
var t := 0.0
var _recarga := 0.0
var _visual: Node3D


func _ready() -> void:
	_visual = Node3D.new()
	add_child(_visual)
	var cores := [Color(0.95, 0.55, 0.42), Color(0.95, 0.78, 0.25), Color(0.4, 0.75, 0.8)]
	_visual.add_child(montar(cores[absi(hash(t)) % 3], 0.95))


## Boia redonda listrada (serve também para a boia gigante).
static func montar(cor: Color, raio: float) -> MeshInstance3D:
	var m := MalhaLowPoly.new()
	var gomos := 12
	var grosso := raio * 0.34
	for i in gomos:
		var a0 := TAU * i / gomos
		var a1 := TAU * (i + 1) / gomos
		var tom := cor if i % 2 == 0 else Color(0.93, 0.9, 0.82)
		for k in 6:
			var b0 := TAU * k / 6.0
			var b1 := TAU * (k + 1) / 6.0
			var p := func(a: float, b: float) -> Vector3:
				var r := raio - grosso + cos(b) * grosso
				return Vector3(cos(a) * r, grosso + sin(b) * grosso, sin(a) * r)
			var meio := (a0 + a1) * 0.5
			var fora := Vector3(cos(meio) * cos((b0 + b1) * 0.5), sin((b0 + b1) * 0.5), sin(meio) * cos((b0 + b1) * 0.5))
			m.quad(p.call(a0, b0), p.call(a1, b0), p.call(a1, b1), p.call(a0, b1), tom, fora)
	return PontoDoMundo.instancia_de(m)


func _physics_process(delta: float) -> void:
	if trilha == null:
		return
	t = fposmod(t + VELOCIDADE * delta / trilha.comprimento(), 1.0)
	global_position = trilha.ponto_em(t)
	_visual.rotation.y += delta * 0.8
	_visual.position.y = 0.06 + sin(t * 400.0) * 0.05
	_recarga -= delta
	if _recarga > 0.0:
		return
	var j := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if j == null or not j.pode_agir() or j.global_position.distance_squared_to(global_position) > RAIO * RAIO:
		return
	if j.no_skate and j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
		return
	_recarga = 1.2
	var rumo := trilha.direcao_em(t)
	j.velocity = Vector3(rumo.x * EMPURRAO, maxf(j.velocity.y, 1.0), rumo.z * EMPURRAO)
	if j.no_skate:
		j.rumo = FuncoesAuxiliares.rumo_da_direcao(rumo)
		j.skate.ativar_turbo(1.3, 1.6)
	_visual.scale = Vector3(1.25, 0.6, 1.25)
	create_tween().tween_property(_visual, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	Audio.tocar("ollie", -4.0, 0.1, 0.6)
