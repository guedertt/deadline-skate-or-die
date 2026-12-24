class_name RastroDoShape
extends MeshInstance3D
## O rastro da raridade: fitas largas e fracas que saem do shape nas manobras, com partículas do tema. Vem por
## baixo do rastro fino da família (FitaDeRastro), que continua mandando na leitura. Também guarda as marcas
## no chão dos lendários e malditos e o brilho das rodas de quem fechou um conjunto.
## Só existe durante a manobra. O tema da peça manda no desenho e a raridade dá a força (POR_RARIDADE): raro é um
## risco fino, épico ganha partículas, lendário é mais forte e marca o pouso, maldito cresce com o combo.
## Shape, trucks, rodas e lixa entram na conta: a peça mais rara aparece inteira; as outras, só um toque.
## Tudo é reaproveitado: uma malha, até três emissores e no máximo MAXIMO_MARCAS marcas.

const DURACAO := 0.42
const MAXIMO := 34
const MAXIMO_MARCAS := 5
const TEMPO_DA_MARCA := 3.5
## [força da fita, largura, partículas] por raridade: comum, raro, épico, lendário, maldito.
const POR_RARIDADE := [[0.0, 0.0, 0.0], [0.3, 0.5, 0.0], [0.42, 1.0, 1.0], [0.54, 1.15, 1.3], [0.32, 0.7, 1.0]]
## No combo COMBO_CHEIO o maldito chega ao máximo: soma isto à força e à largura.
const COMBO_CHEIO := 12.0
const MALDITO_CHEIO := [0.28, 0.65]
## Peça que não é a mais rara: só estas partículas do tema dela.
const TOQUE := 3
const ORDEM := ["deck", "trucks", "rodas", "lixa"]

## cores das fitas; largura (m); no_chao: desenha rente ao piso; p = partículas:
## [quantas, tamanho, velocidade, gravidade, vida, cor, cor 2, soma luz, giro].
const RASTROS := {
	"luz": {"cores": [Color(0.3, 1.0, 0.85), Color(1.0, 0.3, 0.75)], "largura": 0.05},
	"fantasma": {"cores": [Color(0.55, 0.88, 1.0)], "largura": 0.22, "p": [8, 0.16, 0.3, 0.4, 0.6, Color(0.6, 0.9, 1.0, 0.35), Color(0.6, 0.9, 1.0, 0.2), true, 0.0]},
	"queijo": {"cores": [Color(1.0, 0.8, 0.26), Color(1.0, 0.72, 0.2)], "largura": 0.035, "p": [10, 0.05, 0.8, -5.0, 0.6, Color(1.0, 0.8, 0.3), Color(0.86, 0.2, 0.12), false, 90.0]},
	"cores": {"cores": [Color(0.95, 0.25, 0.3), Color(1.0, 0.82, 0.25), Color(0.25, 0.8, 0.45), Color(0.3, 0.5, 1.0)], "largura": 0.11, "no_chao": true},
	"pixels": {"cores": [Color(0.3, 1.0, 0.45)], "largura": 0.05, "p": [18, 0.055, 1.4, -2.0, 0.6, Color(1.0, 0.82, 0.2), Color(0.95, 0.25, 0.55), false, 0.0]},
	"folhas": {"cores": [Color(0.9, 0.87, 0.78)], "largura": 0.04, "p": [14, 0.13, 1.5, -1.2, 1.0, Color(0.92, 0.9, 0.82), Color(0.76, 0.73, 0.66), false, 220.0]},
	"ondas": {"cores": [Color(0.9, 0.32, 0.22)], "largura": 0.05, "aneis": Color(0.95, 0.42, 0.3)},
	"agua": {"cores": [Color(0.4, 0.85, 0.95), Color(0.75, 0.97, 1.0)], "largura": 0.08, "p": [16, 0.06, 1.4, -6.0, 0.6, Color(0.6, 0.92, 1.0), Color(0.3, 0.7, 0.9), false, 0.0]},
	"brasa": {"cores": [Color(1.0, 0.5, 0.1), Color(1.0, 0.26, 0.05)], "largura": 0.08, "p": [16, 0.05, 0.9, 1.6, 0.7, Color(1.0, 0.7, 0.2), Color(1.0, 0.3, 0.05), true, 0.0]},
	"chiado": {"cores": [Color(0.8, 0.86, 0.9), Color(0.35, 0.4, 0.45)], "largura": 0.09, "p": [18, 0.06, 0.6, 0.0, 0.3, Color(1.0, 1.0, 1.0), Color(0.15, 0.16, 0.18), false, 0.0]},
	"som": {"cores": [Color(0.96, 0.78, 0.4)], "largura": 0.05, "aneis": Color(1.0, 0.84, 0.45)},
	"gelo": {"cores": [Color(0.7, 0.92, 1.0)], "largura": 0.12, "p": [14, 0.11, 0.4, -0.5, 0.9, Color(0.86, 0.97, 1.0, 0.6), Color(0.6, 0.86, 1.0, 0.5), false, 40.0]},
	"fogo": {"cores": [Color(1.0, 0.36, 0.06), Color(1.0, 0.76, 0.2), Color(0.8, 0.1, 0.05)], "largura": 0.1, "p": [22, 0.13, 0.8, 2.6, 0.55, Color(1.0, 0.62, 0.16), Color(0.9, 0.16, 0.05), true, 60.0]},
	"gosma": {"cores": [Color(0.5, 0.96, 0.24), Color(0.3, 0.72, 0.16)], "largura": 0.12, "p": [14, 0.075, 0.9, -7.0, 0.7, Color(0.56, 1.0, 0.3), Color(0.3, 0.7, 0.16), false, 0.0]},
	"fumaca": {"cores": [Color(0.62, 0.7, 0.66)], "largura": 0.14, "p": [16, 0.22, 0.5, 1.0, 1.0, Color(0.7, 0.8, 0.74, 0.4), Color(0.36, 0.4, 0.4, 0.35), false, 40.0]},
	"tempo": {"cores": [Color(0.92, 0.78, 0.4), Color(0.75, 0.1, 0.12)], "largura": 0.045, "p": [12, 0.05, 0.6, 0.4, 0.9, Color(0.95, 0.84, 0.5), Color(0.8, 0.12, 0.12), true, 120.0], "aneis": Color(0.95, 0.8, 0.45)},
	"ouro": {"cores": [Color(1.0, 0.8, 0.25)], "largura": 0.08, "p": [14, 0.05, 0.7, -0.6, 0.8, Color(1.0, 0.9, 0.45), Color(1.0, 0.68, 0.12), true, 90.0]},
	"faisca": {"cores": [Color(0.45, 0.84, 1.0)], "largura": 0.05, "p": [12, 0.045, 1.8, -3.0, 0.4, Color(0.7, 0.93, 1.0), Color(0.3, 0.6, 1.0), true, 0.0]},
	"gas": {"cores": [Color(0.8, 0.95, 0.2)], "largura": 0.09, "p": [10, 0.16, 0.4, 0.8, 0.8, Color(0.8, 0.95, 0.25, 0.4), Color(0.5, 0.7, 0.1, 0.3), false, 30.0]},
	"chifre": {"cores": [Color(0.96, 0.88, 0.5), Color(0.6, 0.3, 0.7)], "largura": 0.05},
	"penas": {"cores": [Color(0.96, 0.94, 0.9), Color(0.95, 0.6, 0.7)], "largura": 0.06, "p": [12, 0.1, 0.9, -0.5, 1.0, Color(1.0, 0.98, 0.94), Color(0.96, 0.8, 0.84), false, 120.0]},
	"dentes": {"cores": [Color(0.97, 0.93, 0.82), Color(0.86, 0.3, 0.36)], "largura": 0.06, "p": [12, 0.055, 1.2, -5.0, 0.7, Color(0.99, 0.96, 0.86), Color(0.92, 0.84, 0.64), false, 200.0]},
	"trem": {"cores": [Color(1.0, 0.8, 0.4), Color(0.7, 0.9, 1.0)], "largura": 0.05, "no_chao": true, "p": [18, 0.05, 2.0, -3.0, 0.45, Color(1.0, 0.86, 0.45), Color(0.8, 0.94, 1.0), true, 0.0]},
	"terra": {"cores": [Color(0.5, 0.64, 0.38), Color(0.42, 0.32, 0.24)], "largura": 0.09, "p": [16, 0.08, 1.0, -6.0, 0.7, Color(0.46, 0.34, 0.24), Color(0.5, 0.66, 0.38), false, 90.0]},
	"elos": {"cores": [Color(0.78, 0.8, 0.88), Color(0.75, 0.14, 0.16)], "largura": 0.055, "p": [14, 0.06, 1.0, -4.0, 0.6, Color(0.86, 0.88, 0.95), Color(0.9, 0.3, 0.2), false, 160.0]},
	"moedas": {"cores": [Color(1.0, 0.82, 0.3)], "largura": 0.05, "p": [8, 0.06, 1.0, -5.0, 0.6, Color(1.0, 0.85, 0.35), Color(0.8, 0.56, 0.14), false, 200.0]},
	"espelho": {"cores": [Color(1.0, 0.5, 0.75), Color(0.45, 0.85, 1.0), Color(1.0, 0.9, 0.45)], "largura": 0.05, "p": [14, 0.06, 1.2, 0.0, 0.5, Color(1.0, 1.0, 1.0), Color(0.6, 0.85, 1.0), true, 0.0]},
	"vento": {"cores": [Color(0.86, 0.95, 1.0), Color(0.55, 0.8, 0.9)], "largura": 0.13, "p": [12, 0.09, 1.8, 0.6, 0.6, Color(0.9, 0.97, 1.0, 0.5), Color(0.6, 0.84, 0.92, 0.4), false, 180.0]},
	"estrelas": {"cores": [Color(0.55, 0.45, 0.95), Color(1.0, 0.86, 0.55)], "largura": 0.09, "p": [18, 0.055, 0.5, 0.0, 0.9, Color(1.0, 0.95, 0.75), Color(0.65, 0.6, 1.0), true, 60.0]},
	"bolhas": {"cores": [Color(0.5, 0.95, 0.3), Color(0.85, 1.0, 0.6)], "largura": 0.08, "p": [18, 0.075, 0.7, 1.8, 0.8, Color(0.7, 1.0, 0.45, 0.8), Color(0.92, 1.0, 0.8, 0.7), false, 0.0]},
	"olhar": {"cores": [Color(0.66, 0.9, 0.2), Color(0.85, 0.1, 0.14)], "largura": 0.07, "p": [14, 0.06, 0.6, -1.0, 0.7, Color(0.98, 0.95, 0.86), Color(0.85, 0.12, 0.14), false, 60.0]},
	"poeira": {"cores": [Color(0.75, 0.42, 0.3)], "largura": 0.08, "p": [12, 0.09, 0.7, -3.0, 0.6, Color(0.78, 0.45, 0.32), Color(0.9, 0.84, 0.76), false, 90.0]},
}
const CORES_DAS_MARCAS := {"racho": Color(1.0, 0.42, 0.08), "gosma": Color(0.42, 0.9, 0.2), "cruz": Color(0.75, 0.95, 0.85), "trilho": Color(1.0, 0.8, 0.42),
	"mao": Color(0.4, 0.55, 0.3), "corrente": Color(0.8, 0.82, 0.92), "orbita": Color(0.7, 0.6, 1.0), "bolhas": Color(0.62, 1.0, 0.36), "olho": Color(0.8, 0.14, 0.16)}

static var _malhas_das_marcas := {}

## A fita da família: quando ela liga, este rastro liga junto.
var fonte: FitaDeRastro
var tipo := ""
var marca := ""
var raridade := 0
## Combo da partida (EfeitosDoShape avisa): o maldito cresce com ele.
var combo := 0
var marcas_no_chao: Array[MeshInstance3D] = []

var _estilo: Dictionary = {}
var _pivo: Node3D
var _malha := ImmediateMesh.new()
## [idade, centro, lado (vetor da largura do skate)].
var _pontos: Array = []
var _emissor: CPUParticles3D
var _rodas: CPUParticles3D
var _toques: Array[CPUParticles3D] = []
var _temas_de_toque: Array = []
var _anel := 0.0
var _proxima_marca := 0


## Peças com rastro, da mais rara para a mais comum (empate: shape, trucks, rodas, lixa).
static func por_ordem(pecas: Dictionary) -> Array[DadosDoComponente]:
	var lista: Array[DadosDoComponente] = []
	for raro in [4, 3, 2, 1]:
		for t: String in ORDEM:
			var c: DadosDoComponente = BancoDeDados.componente(StringName(pecas.get(t, "")))
			if c != null and c.raridade == raro and RASTROS.has(c.rastro):
				lista.append(c)
	return lista


## `pivo` é o nó que gira com o shape. Vale para o skate montado com `pecas`.
static func criar(pivo: Node3D, fita: FitaDeRastro, pecas: Dictionary) -> RastroDoShape:
	var lista := por_ordem(pecas)
	var conjunto := ConjuntosDePecas.completo(pecas)
	if lista.is_empty() and conjunto == "":
		return null
	var r := RastroDoShape.new()
	r.name = "RastroDoShape"
	r.fonte = fita
	if not lista.is_empty():
		r.raridade = lista[0].raridade
		r.tipo = lista[0].rastro
		r.marca = lista[0].marca
		for c in lista.slice(1):
			if c.rastro != r.tipo and not c.rastro in r._temas_de_toque:
				r._temas_de_toque.append(c.rastro)
	r._estilo = RASTROS.get(r.tipo, {})
	r._pivo = pivo
	pivo.add_child(r)
	if conjunto != "":
		r._acender_rodas(ConjuntosDePecas.CONJUNTOS[conjunto]["cor"])
	return r


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = _malha
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)
	var material := Materiais.translucido(Color(1, 1, 1, 0.998), false).duplicate() as StandardMaterial3D
	material.vertex_color_use_as_albedo = true
	# Por baixo da fita da família, que é desenhada depois.
	material.render_priority = -1
	material_override = material
	var quantas := float(POR_RARIDADE[raridade][2])
	if _estilo.has("p") and quantas > 0.0:
		var p: Array = (_estilo["p"] as Array).duplicate()
		p[0] = int(float(p[0]) * quantas)
		_emissor = _emissor_de(p)
	for tema: String in _temas_de_toque.slice(0, 2):
		_toques.append(_emissor_de(_particulas_do_toque(RASTROS[tema])))


## Poucas partículas, pequenas, com a cara do tema (ou só a cor, se o tema não tem partícula).
static func _particulas_do_toque(estilo: Dictionary) -> Array:
	var p: Array = (estilo.get("p", [0, 0.05, 0.8, -1.0, 0.5, estilo["cores"][0], estilo["cores"][0], true, 0.0]) as Array).duplicate()
	p[0] = TOQUE
	p[1] = float(p[1]) * 0.75
	return p


func limpar() -> void:
	_pontos.clear()
	_malha.clear_surfaces()
	if _emissor:
		_emissor.emitting = false
	for t in _toques:
		t.emitting = false


func _emissor_de(p: Array) -> CPUParticles3D:
	var e := montar_emissor(p, Vector3(0.12, 0.02, 0.4))
	add_child(e)
	return e


## Emissor de partículas a partir da lista `p` de RASTROS (serve também à Garagem).
static func montar_emissor(p: Array, caixa: Vector3) -> CPUParticles3D:
	var e := CPUParticles3D.new()
	e.amount = maxi(3, int(p[0]) / (3 if Configuracoes.reduzir_efeitos else 1))
	e.lifetime = p[4]
	e.local_coords = false
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	e.emission_box_extents = caixa
	e.direction = Vector3.UP
	e.spread = 60.0
	e.initial_velocity_min = float(p[2]) * 0.4
	e.initial_velocity_max = p[2]
	e.gravity = Vector3(0, p[3], 0)
	e.scale_amount_min = 0.5
	e.scale_amount_max = 1.2
	if float(p[8]) > 0.0:
		e.angle_max = 360.0
		e.angular_velocity_min = -float(p[8])
		e.angular_velocity_max = p[8]
	var cores := Gradient.new()
	cores.set_color(0, (p[5] as Color).srgb_to_linear())  # a partícula usa a cor crua: sem isto ela sai desbotada
	cores.set_color(1, (p[6] as Color).srgb_to_linear())
	e.color_initial_ramp = cores
	var some := Gradient.new()
	some.set_color(0, Color.WHITE)
	some.set_color(1, Color(1, 1, 1, 0))
	some.add_point(0.6, Color.WHITE)
	e.color_ramp = some
	e.mesh = Materiais.malha_particula(p[1], p[7])
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	e.emitting = false
	return e


## Conjunto completo: as rodas soltam faísca da cor do tema durante a manobra.
func _acender_rodas(cor: Color) -> void:
	_rodas = _emissor_de([12, 0.05, 0.7, 0.6, 0.5, cor, cor.lightened(0.4), true, 0.0])
	_rodas.name = "FaiscasDoConjunto"
	_rodas.emission_box_extents = Vector3(0.14, 0.01, 0.22)


func ligado() -> bool:
	return fonte != null and is_instance_valid(fonte) and fonte.ligada and _pivo.is_visible_in_tree()


func _process(delta: float) -> void:
	var t := _pivo.global_transform
	var liga := ligado()
	if _rodas:
		_rodas.position = t.origin + Vector3(0, -0.1, 0)
		_rodas.basis = Basis(Vector3.UP, t.basis.get_euler().y)
		_rodas.emitting = liga
	_cuidar_das_marcas(delta)
	if _estilo.is_empty():
		return
	for toque in _toques:
		toque.position = t.origin
		toque.basis = t.basis.orthonormalized()
		toque.emitting = liga
	if _emissor:
		_emissor.position = t.origin
		_emissor.basis = t.basis.orthonormalized()
		_emissor.emitting = liga
	if not liga and _pontos.is_empty():
		return
	for ponto: Array in _pontos:
		ponto[0] += delta
	while not _pontos.is_empty() and float(_pontos[0][0]) > DURACAO:
		_pontos.pop_front()
	if liga:
		if not _pontos.is_empty() and (_pontos[-1][1] as Vector3).distance_to(t.origin) > 6.0:
			_pontos.clear()  # Teleporte: não estica a fita pelo mapa.
		_pontos.append([0.0, t.origin, t.basis.x.normalized()])
		if _pontos.size() > MAXIMO:
			_pontos.pop_front()
		if _estilo.has("aneis") and raridade >= DadosDoComponente.Raridade.EPICO:
			_anel -= delta
			if _anel <= 0.0:
				_anel = 0.5 if Configuracoes.reduzir_efeitos else 0.24
				EfeitosVisuais.onda_de_impacto(t.origin, 0.75, _estilo["aneis"], 0.3, 0.12)
	_desenhar()


func _desenhar() -> void:
	_malha.clear_surfaces()
	if _pontos.size() < 2:
		return
	var cores: Array = _estilo["cores"]
	var medida := forca_e_largura()
	var largura: float = float(_estilo["largura"]) * medida.y
	var forca := medida.x * (0.5 if Configuracoes.reduzir_efeitos else 1.0)
	var no_chao: bool = _estilo.get("no_chao", false)
	for f in cores.size():
		var desvio := (f - (cores.size() - 1) * 0.5) * largura * 1.05
		_malha.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for ponto: Array in _pontos:
			var centro: Vector3 = ponto[1]
			var lado: Vector3 = ponto[2]
			if no_chao:
				lado = Vector3(lado.x, 0, lado.z).normalized() if absf(lado.y) < 0.95 else Vector3.RIGHT
				centro.y -= 0.14 + minf(_altura_do_chao(), 3.0)
			var c: Color = cores[f]
			c.a = forca * (1.0 - float(ponto[0]) / DURACAO)
			for s: float in [-0.5, 0.5]:
				_malha.surface_set_color(c)
				_malha.surface_add_vertex(centro + lado * (desvio + s * largura))
		_malha.surface_end()


## (força, multiplicador da largura) da fita agora.
func forca_e_largura() -> Vector2:
	var cheio := clampf(combo / COMBO_CHEIO, 0.0, 1.0) if raridade == DadosDoComponente.Raridade.MALDITO else 0.0
	return Vector2(float(POR_RARIDADE[raridade][0]) + float(MALDITO_CHEIO[0]) * cheio, float(POR_RARIDADE[raridade][1]) + float(MALDITO_CHEIO[1]) * cheio)


## Quanto o skate está acima do chão (só o jogador sabe; fora da fase, o piso é y = 0).
func _altura_do_chao() -> float:
	return maxf(_pivo.global_position.y - _chao - 0.16, 0.0)


var _chao := 0.0


func definir_chao(y: float) -> void:
	_chao = y


# --- Marcas no chão ---------------------------------------------------------------------------------------------
## Deixa a marca do shape no ponto (lendários e malditos). Reaproveita a mais antiga.
func marcar(ponto: Vector3) -> void:
	if marca == "":
		return
	var no: MeshInstance3D
	if marcas_no_chao.size() < MAXIMO_MARCAS:
		no = MeshInstance3D.new()
		no.top_level = true
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		no.mesh = _malha_da_marca(marca)
		no.material_override = (Materiais.translucido(CORES_DAS_MARCAS[marca], marca in ["racho", "cruz", "trilho", "orbita"]) as StandardMaterial3D).duplicate()
		add_child(no)
		marcas_no_chao.append(no)
	else:
		no = marcas_no_chao[_proxima_marca]
		_proxima_marca = (_proxima_marca + 1) % MAXIMO_MARCAS
	no.global_transform = Transform3D(Basis(Vector3.UP, randf() * TAU), ponto + Vector3(0, 0.03, 0))
	no.set_meta("resta", TEMPO_DA_MARCA)
	no.visible = true


func _cuidar_das_marcas(delta: float) -> void:
	for no in marcas_no_chao:
		if not no.visible:
			continue
		var resta: float = float(no.get_meta("resta")) - delta
		no.set_meta("resta", resta)
		no.visible = resta > 0.0
		var cor: Color = CORES_DAS_MARCAS[marca]
		(no.material_override as StandardMaterial3D).albedo_color = Color(cor, 0.75 * clampf(resta / 1.5, 0.0, 1.0))


static func _malha_da_marca(nome: String) -> Mesh:
	if not _malhas_das_marcas.has(nome):
		var m := MalhaLowPoly.new()
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(nome)
		match nome:
			"racho":
				for i in 6:
					var p := Vector3.ZERO
					var a := TAU * i / 6.0 + rng.randf() * 0.5
					for k in 3:
						var q := p + Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.22, 0.42)
						var l := Vector3(-sin(a), 0, cos(a)) * (0.05 - k * 0.014)
						m.quad(p - l, p + l, q + l * 0.6, q - l * 0.6, Color.WHITE, Vector3.UP)
						p = q
						a += rng.randf_range(-0.7, 0.7)
			"gosma":
				var anterior := Vector3.ZERO
				var primeiro := Vector3.ZERO
				for i in 15:
					var a := TAU * i / 14.0
					var r := 0.55 + 0.22 * sin(a * 5.0) + 0.1 * sin(a * 3.0 + 1.0)
					var p := Vector3(cos(a), 0, sin(a)) * r if i < 14 else primeiro
					if i == 0:
						primeiro = p
					else:
						m.triangulo(Vector3.ZERO, p, anterior, Color.WHITE)
					anterior = p
			"trilho":
				for x: float in [-0.2, 0.2]:
					m.quad(Vector3(x - 0.025, 0.002, -0.7), Vector3(x + 0.025, 0.002, -0.7), Vector3(x + 0.025, 0.002, 0.7), Vector3(x - 0.025, 0.002, 0.7), Color.WHITE, Vector3.UP)
				for i in 5:
					var z := -0.56 + i * 0.28
					m.quad(Vector3(-0.32, 0, z - 0.04), Vector3(0.32, 0, z - 0.04), Vector3(0.32, 0, z + 0.04), Vector3(-0.32, 0, z + 0.04), Color(0.7, 0.7, 0.7), Vector3.UP)
			"mao":
				m.quad(Vector3(-0.17, 0, -0.2), Vector3(0.17, 0, -0.2), Vector3(0.2, 0, 0.14), Vector3(-0.2, 0, 0.14), Color.WHITE, Vector3.UP)
				for i in 5:
					var a := deg_to_rad(-34.0 + i * 17.0) if i < 4 else deg_to_rad(74.0)
					var d := Vector3(sin(a), 0, cos(a))
					var l := Vector3(d.z, 0, -d.x) * 0.04
					var pe := Vector3(-0.15 + i * 0.1, 0, 0.12) if i < 4 else Vector3(0.16, 0, -0.08)
					m.quad(pe - l, pe + l, pe + d * 0.3 + l * 0.7, pe + d * 0.3 - l * 0.7, Color.WHITE, Vector3.UP)
			"corrente":
				for i in 5:
					m.tubo(Vector3((i % 2) * 0.06 - 0.03, 0, -0.52 + i * 0.26), 0.15 if i != 2 else 0.1, 0.095 if i != 2 else 0.06, 0.004, 8, Color.WHITE)
			"orbita":
				m.tubo(Vector3.ZERO, 0.68, 0.62, 0.004, 20, Color.WHITE)
				m.tubo(Vector3.ZERO, 0.42, 0.38, 0.004, 16, Color.WHITE)
				m.cilindro(Vector3(0.65, 0, 0), 0.1, 0.004, 8, Color.WHITE)
				m.cilindro(Vector3(-0.24, 0, 0.32), 0.07, 0.004, 8, Color.WHITE)
				m.cilindro(Vector3.ZERO, 0.16, 0.004, 10, Color.WHITE)
			"bolhas":
				for i in 9:
					var a := TAU * i * 0.382
					var r := 0.12 + 0.055 * i
					m.tubo(Vector3(cos(a) * r, 0, sin(a) * r), 0.05 + 0.016 * (i % 4), 0.03 + 0.01 * (i % 4), 0.004, 8, Color.WHITE)
			"olho":
				m.prisma(PackedVector2Array([Vector2(-0.6, 0), Vector2(0.6, 0), Vector2(0.6, 0.003), Vector2(-0.6, 0.003)]), 0.03, Color.WHITE)
				m.tubo(Vector3.ZERO, 0.3, 0.23, 0.004, 14, Color.WHITE)
				m.cilindro(Vector3.ZERO, 0.11, 0.005, 8, Color.WHITE)
				for i in 5:
					var a := deg_to_rad(-60.0 + i * 30.0)
					m.viga(Vector3(sin(a) * 0.36, 0, cos(a) * 0.36), Vector3(sin(a) * 0.52, 0, cos(a) * 0.52), Vector2(0.03, 0.004), Color.WHITE)
			_:
				m.quad(Vector3(-0.07, 0, -0.6), Vector3(0.07, 0, -0.6), Vector3(0.07, 0, 0.6), Vector3(-0.07, 0, 0.6), Color.WHITE, Vector3.UP)
				m.quad(Vector3(-0.35, 0, -0.28), Vector3(0.35, 0, -0.28), Vector3(0.35, 0, -0.14), Vector3(-0.35, 0, -0.14), Color.WHITE, Vector3.UP)
		_malhas_das_marcas[nome] = m.construir()
	return _malhas_das_marcas[nome]
