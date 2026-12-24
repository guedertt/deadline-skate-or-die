class_name PerigoDaArena
extends Node3D
## O perigo da última forma de cada chefe: de tempos em tempos parte do chão da arena vira problema. Avisa 1,5 s antes, deixa
## sempre mais da metade do chão livre e não pega quem está no ar ou no corrimão. Some em menos de 1 s quando o chefe cai.
## Um tipo é uma linha da tabela TIPOS: o desenho da marca, a cor e quanto fere (ou, no sabão, escorrega).

enum Desenho { FAIXAS, DISCOS, METADE }

const AVISO := 1.5
const DESCANSO := 2.6
const SOME := 0.6
## Altura acima do meio da arena até onde ele pega.
const ALTURA := 1.4
const TIPOS := {
	"sabao": {"desenho": Desenho.DISCOS, "cor": Color(0.55, 0.85, 1.0, 0.55), "dano": 0.0, "dura": 6.0, "som": "cuspe"},
	"oleo": {"desenho": Desenho.FAIXAS, "cor": Color(1.0, 0.45, 0.08, 0.6), "dano": 0.35, "dura": 3.6, "som": "raio"},
	"eletrico": {"desenho": Desenho.FAIXAS, "cor": Color(0.45, 0.75, 1.0, 0.6), "dano": 0.35, "dura": 3.2, "som": "raio"},
	"mare": {"desenho": Desenho.METADE, "cor": Color(0.35, 0.95, 0.2, 0.6), "dano": 0.3, "dura": 4.4, "som": "cuspe"},
	"pistoes": {"desenho": Desenho.FAIXAS, "cor": Color(0.95, 0.6, 0.1, 0.55), "dano": 0.55, "dura": 1.2, "som": "chefe_pancada"},
	"jatos": {"desenho": Desenho.DISCOS, "cor": Color(0.4, 1.0, 0.25, 0.6), "dano": 0.4, "dura": 2.6, "som": "explosao"},
}

var tipo := "oleo"
var chefe: Chefe
var centro := Vector3.ZERO
var raio := 18.0
## Marcas de agora. Faixa: {"eixo", "meio", "metade"}; disco: {"em", "raio"}; metade: faixa que vai até a cerca.
var marcas: Array[Dictionary] = []
var valendo := false
var _relogio := 1.2
var _acertou := 0.0
var _visual: MeshInstance3D
var _pecas: Node3D
var _embalo := Vector3.INF
var _saindo := false


static func criar(novo_chefe: Chefe, novo_tipo: String) -> PerigoDaArena:
	var p := PerigoDaArena.new()
	p.name = "PerigoDaArena"
	p.tipo = novo_tipo
	p.chefe = novo_chefe
	var arena := novo_chefe.get_tree().get_first_node_in_group(Constantes.GRUPO_ARENA) as ArenaDoChefe
	p.centro = arena.centro if arena else novo_chefe.global_position
	p.raio = (arena.raio - 1.0) if arena else 18.0
	p.process_physics_priority = 50  # depois do skatista: o sabão segura a direção que ele trazia
	novo_chefe.get_parent().add_child(p)
	return p


func _dados() -> Dictionary:
	return TIPOS[tipo]


## O ponto está dentro de alguma marca?
func pega(p: Vector3) -> bool:
	var d := Vector2(p.x - centro.x, p.z - centro.z)
	if d.length() > raio:
		return false
	for m in marcas:
		if m.has("em"):
			if d.distance_to(m["em"]) < float(m["raio"]):
				return true
		elif absf(d.dot(m["eixo"]) - float(m["meio"])) < float(m["metade"]):
			return true
	return false


func sortear() -> void:
	marcas.clear()
	match int(_dados()["desenho"]):
		Desenho.FAIXAS:
			var eixo := Vector2.RIGHT.rotated(randf() * PI)
			var empurra := randf_range(-0.08, 0.08) * raio
			for k: float in [-0.58, 0.0, 0.58]:
				marcas.append({"eixo": eixo, "meio": k * raio + empurra, "metade": raio * 0.115})
		Desenho.METADE:
			var eixo := Vector2.RIGHT.rotated(randf() * TAU)
			marcas.append({"eixo": eixo, "meio": raio * 0.54, "metade": raio * 0.48})
		Desenho.DISCOS:
			# Um perto do skatista, os outros espalhados sem se encostar.
			var tamanho := raio * 0.19
			var j := chefe.jogador if is_instance_valid(chefe) else null
			if j:
				marcas.append({"em": Vector2(j.global_position.x - centro.x, j.global_position.z - centro.z).limit_length(raio - tamanho), "raio": tamanho})
			for tentativa in 60:
				if marcas.size() >= 8:
					break
				var p := Vector2.RIGHT.rotated(randf() * TAU) * sqrt(randf()) * (raio - tamanho)
				if marcas.all(func(m: Dictionary) -> bool: return p.distance_to(m["em"]) > tamanho * 2.3):
					marcas.append({"em": p, "raio": tamanho})


func _altura(x: float, z: float) -> float:
	var de := Vector3(centro.x + x, centro.y + 2.4, centro.z + z)
	var bateu := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, de - Vector3(0, 7.0, 0), Constantes.CAMADA_MUNDO))
	return centro.y if bateu.is_empty() else float(bateu["position"].y)


## Desenha as marcas em ladrilhos que acompanham o chão. O aviso é a borda acesa e o miolo fraco; valendo, o miolo enche.
func _desenhar() -> void:
	_apagar()
	var m := MalhaLowPoly.new()
	for marca in marcas:
		if marca.has("em"):
			var em: Vector2 = marca["em"]
			var y := _altura(em.x, em.y) + 0.07
			var r: float = marca["raio"]
			for i in 14:
				var a := em + Vector2.RIGHT.rotated(TAU * i / 14.0) * r
				var b := em + Vector2.RIGHT.rotated(TAU * (i + 1) / 14.0) * r
				m.triangulo(Vector3(em.x, y, em.y), Vector3(b.x, y, b.y), Vector3(a.x, y, a.y), Color.WHITE)
				m.triangulo(Vector3(em.x, y, em.y), Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Color.WHITE)
			continue
		var eixo: Vector2 = marca["eixo"]
		var ao_longo := eixo.orthogonal()
		var meia: float = marca["metade"]
		var tiras := maxi(int(ceilf(meia * 2.0 / 4.5)), 1)
		for k in tiras:
			var x0 := float(marca["meio"]) - meia + meia * 2.0 * k / tiras
			var x1 := float(marca["meio"]) - meia + meia * 2.0 * (k + 1) / tiras
			var alcance := sqrt(maxf(raio * raio - minf(absf(x0), absf(x1)) * minf(absf(x0), absf(x1)), 0.0))
			var passos := maxi(int(alcance * 2.0 / 2.5), 1)
			for i in passos:
				var z0 := -alcance + alcance * 2.0 * i / passos
				var z1 := -alcance + alcance * 2.0 * (i + 1) / passos
				var c := eixo * (x0 + x1) * 0.5 + ao_longo * (z0 + z1) * 0.5
				if c.length() > raio:
					continue
				var y := _altura(c.x, c.y) + 0.07
				var cantos: Array[Vector3] = []
				for par: Vector2 in [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]:
					var q := eixo * par.x + ao_longo * par.y
					cantos.append(Vector3(q.x, y, q.y))
				m.quad(cantos[0], cantos[1], cantos[2], cantos[3], Color.WHITE, Vector3.UP)
	_visual = MeshInstance3D.new()
	_visual.mesh = m.construir()
	_visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pele := StandardMaterial3D.new()
	pele.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pele.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pele.cull_mode = BaseMaterial3D.CULL_DISABLED
	pele.albedo_color = Color(_dados()["cor"], 0.12)
	_visual.material_override = pele
	add_child(_visual)
	_visual.global_position = Vector3(centro.x, 0.0, centro.z)


func _apagar() -> void:
	if is_instance_valid(_visual):
		_visual.queue_free()
	if is_instance_valid(_pecas):
		_pecas.queue_free()
	_visual = null
	_pecas = null


## O que sai do chão enquanto vale: chama, faísca, bolha, pistão ou jato.
func _levantar_pecas() -> void:
	_pecas = Node3D.new()
	add_child(_pecas)
	var cor: Color = _dados()["cor"]
	cor.a = 1.0
	for marca in marcas:
		for i in (1 if marca.has("em") else 5):
			var em := Vector2.ZERO
			if marca.has("em"):
				em = marca["em"]
			else:
				em = (marca["eixo"] as Vector2) * float(marca["meio"]) + (marca["eixo"] as Vector2).orthogonal() * raio * (i - 2) * 0.36
			if em.length() > raio:
				continue
			var p := Vector3(centro.x + em.x, _altura(em.x, em.y), centro.z + em.y)
			if tipo == "pistoes":
				_pistao(p, float(marca["metade"]))
				continue
			var nuvem := CPUParticles3D.new()
			nuvem.amount = 6 if Configuracoes.reduzir_efeitos else 14
			nuvem.lifetime = 0.7
			nuvem.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			nuvem.emission_box_extents = Vector3.ONE * (float(marca.get("raio", raio * 0.12))) * Vector3(0.7, 0.02, 0.7)
			nuvem.direction = Vector3.UP
			nuvem.spread = 12.0
			var alto := {"jatos": 9.0, "mare": 1.6, "sabao": 0.8}.get(tipo, 2.6) as float
			nuvem.initial_velocity_min = alto * 0.5
			nuvem.initial_velocity_max = alto
			nuvem.gravity = Vector3(0, -9.0 if tipo in ["jatos", "mare"] else 0.4, 0)
			nuvem.color = cor
			nuvem.mesh = Materiais.malha_particula(0.3 if tipo != "sabao" else 0.2, true)
			nuvem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_pecas.add_child(nuvem)
			nuvem.global_position = p + Vector3(0, 0.1, 0)


func _pistao(p: Vector3, largura: float) -> void:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.5, 0), Vector3(largura * 1.7, 1.0, largura * 1.7), Color(0.32, 0.32, 0.35), Vector3.ZERO, Color(0.95, 0.7, 0.1))
	m.cilindro(Vector3(0, 1.0, 0), largura * 0.3, 7.0, 8, Color(0.7, 0.7, 0.74))
	var bloco := MeshInstance3D.new()
	bloco.mesh = m.construir(Materiais.cenario())
	_pecas.add_child(bloco)
	bloco.global_position = p + Vector3(0, 7.0, 0)
	var t := bloco.create_tween()
	t.tween_property(bloco, "global_position:y", p.y, 0.14).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_interval(0.5)
	t.tween_property(bloco, "global_position:y", p.y + 7.0, 0.5)


func _physics_process(delta: float) -> void:
	if _saindo:
		return
	_relogio -= delta
	_acertou = maxf(_acertou - delta, 0.0)
	if _relogio <= 0.0:
		_virar()
	if _visual and not valendo:
		(_visual.material_override as StandardMaterial3D).albedo_color.a = lerpf(0.12, 0.34, 1.0 - clampf(_relogio / AVISO, 0.0, 1.0))
	if valendo:
		_pegar(delta)


## Descanso → aviso → valendo → descanso.
func _virar() -> void:
	if marcas.is_empty():
		sortear()
		_desenhar()
		_relogio = AVISO
		return
	if not valendo:
		valendo = true
		_relogio = float(_dados()["dura"])
		if _visual:
			(_visual.material_override as StandardMaterial3D).albedo_color.a = float((_dados()["cor"] as Color).a)
		_levantar_pecas()
		Audio.tocar(String(_dados()["som"]), -7.0, 0.05, 0.8)
		return
	valendo = false
	_embalo = Vector3.INF
	marcas.clear()
	_apagar()
	_relogio = DESCANSO


func _pegar(delta: float) -> void:
	var j := chefe.jogador if is_instance_valid(chefe) else null
	if j == null or not j.pode_agir():
		return
	var no_trilho := j.no_skate and j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND
	if j.esta_no_ar() or no_trilho or j.global_position.y - centro.y > ALTURA or not pega(j.global_position):
		_embalo = Vector3.INF
		return
	if tipo == "sabao":
		# Escorrega: o corpo continua para onde ia, e virar quase não adianta até sair da poça.
		var h := FuncoesAuxiliares.achatar(j.velocity)
		if _embalo == Vector3.INF:
			_embalo = h
		_embalo = _embalo.lerp(h, 1.0 - exp(-1.6 * delta))
		j.velocity = Vector3(_embalo.x, j.velocity.y, _embalo.z)
		return
	if _acertou <= 0.0 and j.receber_dano(chefe.dano_de_ataque(float(_dados()["dano"])), Vector3.INF):
		_acertou = 0.6


func sumir() -> void:
	if _saindo:
		return
	_saindo = true
	valendo = false
	if is_instance_valid(_pecas):
		for no in _pecas.get_children():
			if no is CPUParticles3D:
				(no as CPUParticles3D).emitting = false
	var t := create_tween()
	if is_instance_valid(_visual):
		t.tween_property(_visual.material_override, "albedo_color:a", 0.0, SOME)
	else:
		t.tween_interval(SOME)
	t.tween_callback(queue_free)
