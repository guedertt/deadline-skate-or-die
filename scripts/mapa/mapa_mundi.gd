class_name MapaMundi
extends Node3D
## Mapa-múndi da corrida: o bairro inteiro como uma MAQUETE de compensado em cima de uma mesa,
## à noite, sob uma luminária (estilo mapa de ilha de jogo de plataforma, versão punk low-poly).
## Cada fase tem o seu marco (pista velha, pizzaria com a pizza gigante, metrô com o trem saindo
## do túnel, usina com a torre soltando vapor, cratera pegando fogo) e as pistas bônus têm os delas.
## Em volta: carrinhos nas ruas, postes acesos, zumbizinhos de miniatura (mais perto do fim) e,
## em cima da mesa, a lata gigante de Glub Cola. Os caminhos entre os nós são tracejados de spray: os abertos em
## cor, os fechados em cinza (os secretos nem aparecem até alguém achar a saída). Um caminho que
## abriu agora é pichado na frente do jogador, traço por traço.
##
## O skatista (miniatura do personagem da corrida em cima do skate) anda de nó em nó com as
## setas/WASD; ENTER/ESPAÇO entra na fase ou pista bônus; ESC salva e volta ao menu.
## A câmera segue de cima com desfoque de miniatura (tilt-shift). As regras estão no MapaDaCorrida.

const ALTURA_CAMINHO := 0.035
const VELOCIDADE := 11.0
const ESCALA_SKATISTA := 0.85
const COR_BASE := Color(0.2, 0.19, 0.22)
const COR_COMPENSADO := Color(0.78, 0.64, 0.45)
const COR_FECHADO := Color(0.42, 0.42, 0.44)
const AREA := Rect2(-42, -21, 84, 41)
## Altura do skatista em cima do disco do nó e no chão da maquete (as rodas encostam).
const ALTURA_NO_PAD := 0.13
const ALTURA_NO_CHAO := 0.02

## Bairros (chão colorido em volta de cada fase) e as cores dos predinhos de cada um.
const BAIRROS := {
	"pista_velha": {"chao": Color(0.5, 0.34, 0.3), "predios": [Color(0.9, 0.5, 0.38), Color(0.95, 0.78, 0.4), Color(0.88, 0.55, 0.75)], "altura": 1.6},
	"pizzaria": {"chao": Color(0.5, 0.3, 0.24), "predios": [Color(0.85, 0.32, 0.25), Color(0.95, 0.82, 0.55), Color(0.62, 0.36, 0.25)], "altura": 1.9},
	"metro": {"chao": Color(0.25, 0.27, 0.34), "predios": [Color(0.5, 0.55, 0.68), Color(0.42, 0.44, 0.52), Color(0.62, 0.6, 0.58)], "altura": 3.6},
	"glub_park": {"chao": Color(0.36, 0.5, 0.52), "predios": [Color(0.45, 0.68, 0.72), Color(0.92, 0.75, 0.32), Color(0.9, 0.5, 0.42)], "altura": 1.5},
	"usina": {"chao": Color(0.3, 0.34, 0.24), "predios": [Color(0.55, 0.58, 0.5), Color(0.42, 0.45, 0.32), Color(0.75, 0.66, 0.3)], "altura": 2.1},
	"marco_zero": {"chao": Color(0.2, 0.15, 0.14), "predios": [Color(0.36, 0.3, 0.3), Color(0.3, 0.26, 0.28), Color(0.42, 0.34, 0.3)], "altura": 2.8},
}

var no_atual := ""
var _camera: Camera3D
var _atributos_camera: CameraAttributesPractical
var _skatista: Node3D
var _boneco: ModeloHumanoide
var _prancha: Node3D
var _viajando := false
var _rota := PackedVector3Array()
var _indice_rota := 0
var _destino := ""
var _entrando := false
var _tempo := 0.0
var _pads: Dictionary = {}
var _rotulos_bonus: Dictionary = {}
var _tracos: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _alvo_camera := Vector3.ZERO
var _ajuste_postura: Dictionary = {}
var _inclinacao := 0.0
# Interface.
var _ficha_tag: PanelContainer
var _ficha_nome: TituloPixo
var _ficha_descricao: Label
var _ficha_estado: HBoxContainer
var _ficha_segredo: Label
var _botao_entrar: Button
var _aviso: Label


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not Corrida.ativa:
		Corrida.nova_corrida(Salvamento.personagem_selecionado())
	_rng.seed = 4242
	no_atual = Corrida.no_do_mapa if not MapaDaCorrida.no(Corrida.no_do_mapa).is_empty() else MapaDaCorrida.INICIO
	_montar_ambiente()
	_montar_mesa()
	_montar_bairros()
	_montar_caminhos()
	_montar_nos()
	_montar_skatista()
	_montar_interface()
	_atualizar_ficha()
	_alvo_camera = _posicao_3d(no_atual)
	_posicionar_camera(1.0)
	Audio.tocar_musica("menu", 1.0)
	_revelar_caminhos_novos()


func _posicao_3d(id: String) -> Vector3:
	var p := MapaDaCorrida.posicao(id)
	return Vector3(p.x, 0.0, p.y)


# --- Ambiente: quarto escuro, lua pela janela e a luminária em cima da maquete -------------------
func _montar_ambiente() -> void:
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.04, 0.03, 0.07)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.36, 0.62)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.08
	env.fog_enabled = true
	env.fog_light_color = Color(0.1, 0.07, 0.16)
	env.fog_density = 0.006
	ambiente.environment = env
	add_child(ambiente)
	var lua := DirectionalLight3D.new()
	lua.light_color = Color(0.62, 0.6, 1.0)
	lua.light_energy = 0.55
	lua.rotation_degrees = Vector3(-58, -35, 0)
	lua.shadow_enabled = false
	add_child(lua)
	var luminaria := SpotLight3D.new()
	luminaria.light_color = Color(1.0, 0.8, 0.55)
	luminaria.light_energy = 5.0
	luminaria.spot_range = 90.0
	luminaria.spot_angle = 48.0
	luminaria.spot_attenuation = 0.6
	luminaria.shadow_enabled = true
	luminaria.shadow_bias = 0.08
	luminaria.shadow_normal_bias = 2.0
	luminaria.position = Vector3(-14, 34, 20)
	add_child(luminaria)
	luminaria.look_at(Vector3(2, 0, -2), Vector3.UP)
	_camera = Camera3D.new()
	_camera.fov = 34.0
	_camera.far = 260.0
	_atributos_camera = CameraAttributesPractical.new()
	_atributos_camera.dof_blur_far_enabled = true
	_atributos_camera.dof_blur_near_enabled = true
	_atributos_camera.dof_blur_amount = 0.09
	_camera.attributes = _atributos_camera
	add_child(_camera)
	_camera.make_current()


func _instancia(m: MalhaLowPoly, sombra := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m.construir(Materiais.cenario())
	if not sombra:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _brilho(m: MalhaLowPoly, cor: Color, energia := 2.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m.construir(Materiais.brilhante(cor, energia))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _luz(posicao: Vector3, cor: Color, alcance := 7.0, energia := 1.6) -> void:
	var l := OmniLight3D.new()
	l.light_color = cor
	l.omni_range = alcance
	l.light_energy = energia
	l.position = posicao
	add_child(l)


func _texto_3d(texto: String, posicao: Vector3, tamanho := 64, cor := Color.WHITE, contorno := 14, billboard := true) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.font = TemaDaInterface.fonte_pixo()
	r.font_size = tamanho
	r.pixel_size = 0.01
	r.modulate = cor
	r.outline_modulate = Constantes.COR_PRETO
	r.outline_size = contorno
	r.position = posicao
	r.billboard = BaseMaterial3D.BILLBOARD_ENABLED if billboard else BaseMaterial3D.BILLBOARD_DISABLED
	r.no_depth_test = false
	add_child(r)
	return r


# --- Mesa e base de compensado ----------------------------------------------------------------------
func _montar_mesa() -> void:
	var m := MalhaLowPoly.new()
	# Mesa de madeira escura e a base da maquete (compensado com a borda à mostra).
	m.caixa(Vector3(0, -1.75, 0), Vector3(170, 1.0, 120), Color(0.2, 0.13, 0.09))
	m.caixa(Vector3(0, -0.6, -0.5), Vector3(AREA.size.x + 2.0, 1.2, AREA.size.y + 2.0), COR_COMPENSADO, Vector3.ZERO, COR_BASE)
	# Bagunça em volta: lata de spray deitada, folhas de zine, lápis e fita crepe.
	m.cilindro(Vector3(-50, -1.25, 18), 1.1, 4.2, 10, Color(0.95, 0.3, 0.55), Vector3(0, 0, 90))
	m.cilindro(Vector3(-50 - 4.2, -1.25, 18), 1.1, 0.8, 10, Color(0.85, 0.85, 0.88), Vector3(0, 0, 90), 0.6)
	m.caixa(Vector3(50, -1.22, 14), Vector3(13, 0.05, 17), Constantes.COR_PAPEL, Vector3(0, 18, 0))
	m.caixa(Vector3(47, -1.19, 21), Vector3(13, 0.05, 17), Color(0.95, 0.88, 0.5), Vector3(0, -9, 0))
	m.viga(Vector3(38, -1.1, -30), Vector3(50, -1.1, -26), Vector2(0.45, 0.45), Color(0.95, 0.75, 0.2))
	m.cilindro(Vector3(-46, -1.25, -26), 2.6, 1.0, 14, Color(0.88, 0.82, 0.62))
	m.cilindro(Vector3(-46, -1.24, -26), 1.6, 1.02, 14, Color(0.2, 0.13, 0.09))
	# A lata de Glub Cola (o fio da história) em pé na mesa, do lado da maquete.
	m.cilindro(Vector3(50, -1.25, -14), 2.4, 7.0, 14, Color(0.25, 0.7, 0.2))
	m.cilindro(Vector3(50, 1.9, -14), 2.41, 1.2, 14, Color(0.95, 0.95, 0.9))
	m.cilindro(Vector3(50, 5.75, -14), 2.4, 0.3, 14, Color(0.75, 0.76, 0.78), Vector3.ZERO, 2.0)
	_instancia(m)
	var marca := _texto_3d("GLUB", Vector3(50, 2.5, -11.55), 150, Color(0.1, 0.35, 0.1), 0, false)
	marca.pixel_size = 0.012
	var placa := _texto_3d("BAIRRO-MAQUETE · NÃO MEXER", Vector3(0, -0.6, AREA.end.y + 1.02), 90, Constantes.COR_AMARELO, 16, false)
	placa.pixel_size = 0.012
	var zine := _texto_3d("DEADLINE\nZINE #4", Vector3(50, -1.16, 14), 120, Constantes.COR_PRETO, 0, false)
	zine.rotation_degrees = Vector3(-90, 18, 0)


# --- Bairros, quarteirões e marcos ----------------------------------------------------------------
func _montar_bairros() -> void:
	var chao := MalhaLowPoly.new()
	var predios := MalhaLowPoly.new()
	var janelas := MalhaLowPoly.new()
	var fogo := MalhaLowPoly.new()
	# Ruas pintadas (a grade do bairro) por baixo de tudo.
	var x := AREA.position.x + 4.0
	while x < AREA.end.x:
		chao.caixa(Vector3(x, 0.006, AREA.get_center().y), Vector3(0.12, 0.01, AREA.size.y - 2.0), Color(0.33, 0.32, 0.34))
		x += 7.0
	var z := AREA.position.y + 3.5
	while z < AREA.end.y:
		chao.caixa(Vector3(AREA.get_center().x, 0.006, z), Vector3(AREA.size.x - 2.0, 0.01, 0.12), Color(0.33, 0.32, 0.34))
		z += 7.0
	for id in BAIRROS:
		var centro := _posicao_3d(id)
		var cor: Color = BAIRROS[id]["chao"]
		var lados := 12
		for i in lados:
			var a := TAU * float(i) / lados
			var b := TAU * float(i + 1) / lados
			var raio_a := 8.5 + sin(a * 3.0 + centro.x) * 1.2
			var raio_b := 8.5 + sin(b * 3.0 + centro.x) * 1.2
			chao.triangulo(centro + Vector3(0, 0.012, 0), centro + Vector3(cos(b) * raio_b, 0.012, sin(b) * raio_b),
				centro + Vector3(cos(a) * raio_a, 0.012, sin(a) * raio_a), cor)
	# Predinhos em volta, sem cair em cima de nós e caminhos.
	var evitar: Array = []
	for c in MapaDaCorrida.CAMINHOS:
		for p in MapaDaCorrida.tracado(c, 16):
			evitar.append(p)
	var tentativas := 0
	var colocados := 0
	while colocados < 190 and tentativas < 2000:
		tentativas += 1
		var p := Vector2(_rng.randf_range(AREA.position.x + 1.5, AREA.end.x - 1.5), _rng.randf_range(AREA.position.y + 1.5, AREA.end.y - 1.5))
		var longe := true
		for id in MapaDaCorrida.NOS:
			if p.distance_to(MapaDaCorrida.posicao(id)) < 4.4:
				longe = false
				break
		if longe:
			for q in evitar:
				if p.distance_to(q) < 1.7:
					longe = false
					break
		if not longe:
			continue
		var bairro := _bairro_mais_perto(p)
		var dados: Dictionary = BAIRROS[bairro]
		var lista: Array = dados["predios"]
		var cor: Color = lista[_rng.randi() % lista.size()]
		var tamanho := Vector3(_rng.randf_range(0.9, 2.1), _rng.randf_range(0.5, float(dados["altura"])), _rng.randf_range(0.9, 2.1))
		if bairro == "pista_velha" and _rng.randf() < 0.35:
			_arvore(predios, Vector3(p.x, 0, p.y), _rng.randf_range(0.8, 1.5))
		elif bairro == "marco_zero":
			# Destruído: prédios tortos, partidos e sem luz (uma ou outra janela pegando fogo).
			var torto := Vector3(_rng.randf_range(-16, 16), _rng.randf_range(0, 360), _rng.randf_range(-16, 16))
			predios.caixa(Vector3(p.x, tamanho.y * 0.4, p.y), tamanho * Vector3(1, 0.8, 1), cor.darkened(_rng.randf_range(0.1, 0.4)), torto, Color(0.12, 0.1, 0.1))
			if _rng.randf() < 0.3:
				fogo.caixa(Vector3(p.x, 0.3 + _rng.randf() * tamanho.y * 0.5, p.y + tamanho.z * 0.5 + 0.02), Vector3(0.24, 0.2, 0.02), Color.WHITE)
		else:
			predios.caixa(Vector3(p.x, tamanho.y * 0.5, p.y), tamanho, cor.darkened(_rng.randf_range(0.0, 0.25)), Vector3(0, _rng.randf_range(-6, 6), 0), cor.darkened(0.35))
			for k in int(tamanho.y / 0.6):
				if _rng.randf() < 0.45:
					janelas.caixa(Vector3(p.x + _rng.randf_range(-0.3, 0.3) * tamanho.x, 0.35 + k * 0.6, p.y + tamanho.z * 0.5 + 0.01),
						Vector3(0.22, 0.22, 0.02), Color.WHITE)
		colocados += 1
	_instancia(chao, false)
	_instancia(predios)
	_brilho(janelas, Color(1.0, 0.78, 0.42), 2.2)
	_brilho(fogo, Color(1.0, 0.45, 0.12), 3.0)
	_marco_pista_velha(_posicao_3d("pista_velha"))
	_marco_pizzaria(_posicao_3d("pizzaria"))
	_marco_metro(_posicao_3d("metro"))
	_marco_parque(_posicao_3d("glub_park"))
	_marco_usina(_posicao_3d("usina"))
	_marco_cratera(_posicao_3d("marco_zero"))
	_montar_detalhes(evitar)
	_marco_grind(_posicao_3d("corrimao_sem_fim"), false)
	_marco_show(_posicao_3d("show_de_manobras"))
	_marco_revanche(_posicao_3d("revanche_do_rei"))
	_marco_grind(_posicao_3d("trilho_energizado"), true)
	_marco_grind(_posicao_3d("toboga_sem_fim"), false)


func _bairro_mais_perto(p: Vector2) -> String:
	var melhor := "pista_velha"
	var distancia := INF
	for id in BAIRROS:
		var d := p.distance_to(MapaDaCorrida.posicao(id))
		if d < distancia:
			distancia = d
			melhor = id
	return melhor


func _arvore(m: MalhaLowPoly, base: Vector3, altura: float) -> void:
	m.cilindro(base, 0.12, altura * 0.45, 5, Color(0.32, 0.22, 0.15))
	var copa := Color(0.24, 0.42, 0.22) if _rng.randf() < 0.6 else Color(0.42, 0.3, 0.55)
	m.cilindro(base + Vector3(0, altura * 0.35, 0), 0.6 * altura * 0.6, altura * 0.8, 6, copa, Vector3.ZERO, 0.0)


## Os marcos ficam atrás do nó (z negativo), para não cobrir o skatista.
func _marco_pista_velha(c: Vector3) -> void:
	var m := MalhaLowPoly.new()
	var o := c + Vector3(0, 0, -3.6)
	# Quarter pipe (degraus curvos), funbox e a skate shop com letreiro.
	for i in 6:
		var a := float(i) / 6.0
		m.caixa(o + Vector3(-1.5, 0.1 + a * a * 1.2, -0.6 + a * 0.8), Vector3(3.0, 0.2 + a * a * 2.4, 0.3), Color(0.72, 0.68, 0.62))
	m.caixa(o + Vector3(1.6, 0.2, 1.0), Vector3(1.4, 0.4, 1.0), Color(0.95, 0.35, 0.55))
	m.caixa(o + Vector3(2.8, 0.9, -1.0), Vector3(2.2, 1.8, 1.6), Color(0.9, 0.5, 0.38), Vector3.ZERO, Color(0.4, 0.2, 0.15))
	m.viga(o + Vector3(-0.2, 0.45, 1.6), o + Vector3(1.4, 0.45, 1.6), Vector2(0.05, 0.05), Color(0.7, 0.72, 0.76))
	_instancia(m)
	var letreiro := MalhaLowPoly.new()
	letreiro.caixa(o + Vector3(2.8, 1.95, -0.15), Vector3(1.9, 0.35, 0.06), Color.WHITE)
	_brilho(letreiro, Color(1.0, 0.35, 0.6), 3.0)
	_luz(o + Vector3(1.5, 2.0, 0.5), Color(1.0, 0.55, 0.45), 7.0, 1.4)


func _marco_pizzaria(c: Vector3) -> void:
	var m := MalhaLowPoly.new()
	var o := c + Vector3(0, 0, -3.7)
	# Pizzaria de esquina: salão creme, toldo listrado, motos de entrega e a pizza gigante no teto.
	m.caixa(o + Vector3(0, 0.75, 0), Vector3(4.0, 1.5, 2.4), Color(0.92, 0.84, 0.66), Vector3.ZERO, Color(0.5, 0.3, 0.22))
	m.caixa(o + Vector3(2.6, 0.55, -0.2), Vector3(1.4, 1.1, 1.8), Color(0.65, 0.3, 0.22), Vector3.ZERO, Color(0.4, 0.2, 0.15))
	for i in 8:
		var cor := Color(0.85, 0.15, 0.12) if i % 2 == 0 else Color(0.95, 0.92, 0.85)
		m.caixa(o + Vector3(-1.75 + i * 0.5, 1.12, 1.45), Vector3(0.5, 0.06, 0.6), cor, Vector3(-22, 0, 0))
	m.viga(o + Vector3(0, 1.5, 0), o + Vector3(0, 2.3, 0), Vector2(0.08, 0.08), Color(0.3, 0.3, 0.32))
	m.cilindro(o + Vector3(0, 3.0, -0.06), 1.15, 0.14, 10, Color(0.95, 0.68, 0.25), Vector3(90, 0, 0))
	m.cilindro(o + Vector3(0, 3.0, 0.08), 1.0, 0.02, 10, Color(0.92, 0.45, 0.18), Vector3(90, 0, 0))
	for p: Vector2 in [Vector2(-0.45, 0.3), Vector2(0.4, 0.45), Vector2(0.1, -0.35), Vector2(-0.4, -0.45), Vector2(0.55, -0.15)]:
		m.cilindro(o + Vector3(p.x, 3.0 + p.y, 0.1), 0.17, 0.02, 7, Color(0.75, 0.12, 0.1), Vector3(90, 0, 0))
	for i in 3:
		var base := c + Vector3(-2.6 + i * 0.7, 0, 1.6)
		m.caixa(base + Vector3(0, 0.18, 0), Vector3(0.22, 0.2, 0.6), Color(0.85, 0.18, 0.12))
		m.caixa(base + Vector3(0, 0.38, -0.18), Vector3(0.26, 0.22, 0.24), Color(0.95, 0.92, 0.85))
	_instancia(m)
	var neon := MalhaLowPoly.new()
	neon.caixa(o + Vector3(0, 1.32, 1.22), Vector3(2.6, 0.22, 0.04), Color.WHITE)
	_brilho(neon, Color(1.0, 0.3, 0.2), 3.0)
	_luz(o + Vector3(0, 2.4, 1.6), Color(1.0, 0.55, 0.3), 8.0, 1.6)


func _marco_metro(c: Vector3) -> void:
	var m := MalhaLowPoly.new()
	var o := c + Vector3(0, 0, -3.4)
	# Vala do metrô cortando o bairro: a boca do túnel e o trem saindo dela.
	m.caixa(o + Vector3(-0.5, 0.02, 0.2), Vector3(7.0, 0.02, 1.6), Color(0.06, 0.06, 0.08))
	for lado: float in [-0.3, 0.3]:
		m.viga(o + Vector3(-4.0, 0.05, 0.2 + lado), o + Vector3(3.0, 0.05, 0.2 + lado), Vector2(0.05, 0.05), Color(0.62, 0.62, 0.66))
	m.caixa(o + Vector3(3.2, 0.9, 0.2), Vector3(0.6, 1.8, 2.6), Color(0.45, 0.45, 0.5), Vector3.ZERO, Color(0.3, 0.3, 0.34))
	m.caixa(o + Vector3(2.88, 0.55, 0.2), Vector3(0.04, 1.1, 1.2), Color(0.02, 0.02, 0.03))
	for i in 3:
		var x := 1.8 - i * 1.55
		m.caixa(o + Vector3(x, 0.42, 0.2), Vector3(1.45, 0.62, 0.9), Color(0.78, 0.8, 0.84), Vector3.ZERO, Color(0.55, 0.56, 0.6))
		m.caixa(o + Vector3(x, 0.32, 0.66), Vector3(1.45, 0.1, 0.02), Color(0.2, 0.4, 0.85))
	# Entrada da estação com o totem do "M".
	m.caixa(o + Vector3(-2.6, 0.25, -1.8), Vector3(0.15, 0.5, 1.6), Color(0.55, 0.55, 0.58))
	m.caixa(o + Vector3(-1.0, 0.25, -1.8), Vector3(0.15, 0.5, 1.6), Color(0.55, 0.55, 0.58))
	for i in 4:
		m.caixa(o + Vector3(-1.8, 0.02, -1.2 - i * 0.35), Vector3(1.45, 0.03, 0.32), Color(0.12, 0.12, 0.14).lightened(0.05 * i))
	m.viga(o + Vector3(-0.6, 0, -1.0), o + Vector3(-0.6, 2.4, -1.0), Vector2(0.1, 0.1), Color(0.3, 0.3, 0.32))
	_instancia(m)
	var farois := MalhaLowPoly.new()
	farois.caixa(o + Vector3(-2.48, 0.45, 0.2), Vector3(0.04, 0.16, 0.6), Color.WHITE)
	_brilho(farois, Color(1.0, 0.95, 0.7), 3.0)
	var placa := MalhaLowPoly.new()
	placa.caixa(o + Vector3(-0.6, 2.6, -1.0), Vector3(0.6, 0.6, 0.12), Color.WHITE)
	_brilho(placa, Color(0.3, 0.55, 1.0), 3.0)
	var letra := _texto_3d("M", o + Vector3(-0.6, 2.6, -0.93), 60, Color(0.95, 0.95, 1.0), 0, false)
	letra.pixel_size = 0.009
	_luz(o + Vector3(0, 1.2, 0.8), Color(0.5, 0.7, 1.0), 7.0, 1.6)
	_luz(o + Vector3(-3.0, 0.6, 0.2), Color(1.0, 0.2, 0.15), 3.5, 1.2)


## Glub Park: a torre com os tobogãs enrolados, as piscinas secas e o mascote na entrada.
func _marco_parque(c: Vector3) -> void:
	var m := MalhaLowPoly.new()
	var o := c + Vector3(0, 0, -3.6)
	m.cilindro(o + Vector3(1.6, 0, 0), 0.35, 3.4, 8, Color(0.92, 0.88, 0.74))
	m.cilindro(o + Vector3(1.6, 3.4, 0), 0.75, 0.5, 8, Color(0.92, 0.45, 0.36), Vector3.ZERO, 0.0)
	for faixa: Array in [[0.95, 3.1, Color(0.95, 0.75, 0.25)], [1.45, 2.5, Color(0.92, 0.5, 0.4)]]:
		var raio: float = faixa[0]
		var alto: float = faixa[1]
		for i in 26:
			var a := i * 0.32
			var b := (i + 1) * 0.32
			m.viga(o + Vector3(1.6 + cos(a) * raio, alto * (1.0 - i / 26.0) + 0.06, sin(a) * raio),
				o + Vector3(1.6 + cos(b) * raio, alto * (1.0 - (i + 1) / 26.0) + 0.06, sin(b) * raio), Vector2(0.26, 0.1), faixa[2])
	for p: Vector3 in [Vector3(-2.6, 0, -0.8), Vector3(-1.0, 0, 0.7), Vector3(-3.1, 0, 1.1)]:
		m.cilindro(o + p, 0.85, 0.05, 10, Color(0.9, 0.9, 0.82))
		m.cilindro(o + p + Vector3(0, 0.03, 0), 0.68, 0.03, 10, Color(0.36, 0.62, 0.68))
	_instancia(m)
	var gota := MalhaLowPoly.new()
	gota.esfera(o + Vector3(-1.4, 0.75, -1.2), Vector3(0.62, 0.68, 0.6), Color.WHITE, 8, 5)
	gota.cilindro(o + Vector3(-1.4, 1.2, -1.2), 0.42, 0.7, 7, Color.WHITE, Vector3.ZERO, 0.0)
	_brilho(gota, Color(0.4, 0.95, 0.25), 1.6)
	var oculos := MalhaLowPoly.new()
	oculos.caixa(o + Vector3(-1.4, 0.95, -0.62), Vector3(0.9, 0.2, 0.1), Color(0.05, 0.05, 0.06))
	_instancia(oculos)
	_luz(o + Vector3(-0.5, 1.6, 1.0), Color(0.5, 1.0, 0.55), 7.0, 1.4)


func _marco_usina(c: Vector3) -> void:
	var m := MalhaLowPoly.new()
	var o := c + Vector3(0, 0, -3.8)
	# Torre de resfriamento (cintura fina), cúpula do reator e duas chaminés listradas.
	var torre := o + Vector3(-1.4, 0, 0)
	m.cilindro(torre, 1.7, 2.4, 14, Color(0.72, 0.72, 0.68), Vector3.ZERO, 1.05, false)
	m.cilindro(torre + Vector3(0, 2.4, 0), 1.05, 1.3, 14, Color(0.72, 0.72, 0.68), Vector3.ZERO, 1.3, false)
	m.cilindro(torre + Vector3(0, 0.02, 0), 1.6, 0.04, 14, Color(0.1, 0.1, 0.1))
	m.esfera(o + Vector3(1.6, 0.6, 0.6), Vector3(1.1, 1.1, 1.1), Color(0.8, 0.8, 0.78), 10, 6)
	m.cilindro(o + Vector3(1.6, 0, 0.6), 1.1, 0.6, 10, Color(0.6, 0.6, 0.58))
	for x: float in [2.6, 3.3]:
		for k in 6:
			m.cilindro(o + Vector3(x, k * 0.6, -1.2), 0.2, 0.6, 8, Color(0.85, 0.2, 0.15) if k % 2 == 0 else Color(0.95, 0.95, 0.92))
	_instancia(m)
	var poca := MalhaLowPoly.new()
	for bolha: Vector3 in [Vector3(-3.4, 0.02, 1.6), Vector3(-2.8, 0.021, 1.9), Vector3(-3.1, 0.022, 1.2)]:
		poca.cilindro(c + bolha, 0.35 + absf(bolha.z - 1.5) * 0.4, 0.02, 9, Color.WHITE)
	_brilho(poca, Constantes.COR_TOXICO, 2.5)
	var aviso := MalhaLowPoly.new()
	aviso.caixa(torre + Vector3(0, 2.3, 1.12), Vector3(0.9, 0.22, 0.04), Color.WHITE)
	_brilho(aviso, Color(0.55, 1.0, 0.35), 3.0)
	_fumaca(torre + Vector3(0, 3.8, 0), Color(0.82, 0.86, 0.82, 0.5), 22, 2.6)
	_fumaca(o + Vector3(2.6, 3.7, -1.2), Color(0.45, 0.45, 0.48, 0.55), 10, 1.6)
	_luz(o + Vector3(0, 1.2, 1.6), Constantes.COR_TOXICO, 7.0, 1.6)


func _marco_cratera(c: Vector3) -> void:
	var m := MalhaLowPoly.new()
	var o := c + Vector3(0, 0, -3.2)
	# A cratera: anel de entulho, o fundo em brasa e prédios tombados em volta, pegando fogo.
	var lados := 16
	for i in lados:
		var a := TAU * float(i) / lados
		var b := TAU * float(i + 1) / lados
		m.triangulo(o + Vector3(0, 0.02, 0), o + Vector3(cos(b) * 2.6, 0.02, sin(b) * 2.0), o + Vector3(cos(a) * 2.6, 0.02, sin(a) * 2.0), Color(0.08, 0.06, 0.06))
		var p := o + Vector3(cos(a) * 2.8, 0.15, sin(a) * 2.2)
		m.caixa(p, Vector3(_rng.randf_range(0.4, 0.8), _rng.randf_range(0.2, 0.5), 0.4), Color(0.38, 0.32, 0.3), Vector3(_rng.randf_range(-20, 20), rad_to_deg(-a), 0))
	for dados: Array in [[Vector3(-3.4, 0, -1.0), Vector3(1.0, 3.2, 1.0), Vector3(0, 0, 24)], [Vector3(3.6, 0, -0.6), Vector3(1.2, 2.6, 1.2), Vector3(-18, 20, 0)],
			[Vector3(1.4, 0, -2.6), Vector3(0.9, 3.8, 0.9), Vector3(14, 0, -10)]]:
		var tamanho: Vector3 = dados[1]
		m.caixa(o + (dados[0] as Vector3) + Vector3(0, tamanho.y * 0.45, 0), tamanho, Color(0.34, 0.3, 0.3), dados[2], Color(0.12, 0.1, 0.1))
	_instancia(m)
	var brasa := MalhaLowPoly.new()
	brasa.cilindro(o + Vector3(0, 0.03, 0), 1.2, 0.02, 12, Color.WHITE)
	_brilho(brasa, Color(1.0, 0.35, 0.1), 3.0)
	for p: Vector3 in [Vector3(-3.4, 2.2, -0.6), Vector3(3.4, 1.8, -0.4), Vector3(0, 0.3, 0)]:
		_chamas(o + p)
	_fumaca(o + Vector3(0, 0.6, 0), Color(0.18, 0.14, 0.14, 0.6), 26, 3.2)
	_luz(o + Vector3(0, 1.4, 0.8), Color(1.0, 0.4, 0.15), 9.0, 2.2)


## Coluna de fumaça (ou vapor) subindo de um ponto.
func _fumaca(posicao: Vector3, cor: Color, quantidade: int, escala: float) -> void:
	var fumaca := CPUParticles3D.new()
	fumaca.amount = quantidade
	fumaca.lifetime = 3.2
	fumaca.direction = Vector3(0.3, 1, 0)
	fumaca.spread = 12.0
	fumaca.gravity = Vector3(0.25, 0.25, 0)
	fumaca.initial_velocity_min = 0.4
	fumaca.initial_velocity_max = 0.7
	fumaca.scale_amount_min = 1.0
	fumaca.scale_amount_max = escala
	fumaca.mesh = Materiais.malha_particula(0.45)
	fumaca.color = cor
	fumaca.position = posicao
	add_child(fumaca)


## Foguinho de miniatura (chamas aditivas subindo).
func _chamas(posicao: Vector3) -> void:
	var chamas := CPUParticles3D.new()
	chamas.amount = 12
	chamas.lifetime = 0.7
	chamas.direction = Vector3.UP
	chamas.spread = 18.0
	chamas.gravity = Vector3(0, 1.2, 0)
	chamas.initial_velocity_min = 0.3
	chamas.initial_velocity_max = 0.6
	chamas.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	chamas.emission_sphere_radius = 0.2
	chamas.scale_amount_min = 0.6
	chamas.scale_amount_max = 1.2
	chamas.mesh = Materiais.malha_particula(0.22, true)
	var rampa := Gradient.new()
	rampa.set_color(0, Color(1.0, 0.85, 0.3, 1.0))
	rampa.set_color(1, Color(1.0, 0.2, 0.05, 0.0))
	chamas.color_ramp = rampa
	chamas.position = posicao
	add_child(chamas)


## Miudezas da maquete: carrinhos nas ruas, postes acesos e zumbizinhos (mais perto do fim).
func _montar_detalhes(evitar: Array) -> void:
	var m := MalhaLowPoly.new()
	var lampadas := MalhaLowPoly.new()
	var cores_carro := [Color(0.85, 0.25, 0.2), Color(0.2, 0.45, 0.75), Color(0.95, 0.8, 0.25), Color(0.9, 0.9, 0.88), Color(0.3, 0.6, 0.35)]
	var colocados := 0
	var tentativas := 0
	while colocados < 70 and tentativas < 1500:
		tentativas += 1
		var vertical := _rng.randf() < 0.5
		var p: Vector2
		if vertical:
			p = Vector2(AREA.position.x + 4.0 + 7.0 * _rng.randi_range(0, 11), _rng.randf_range(AREA.position.y + 1.5, AREA.end.y - 1.5))
		else:
			p = Vector2(_rng.randf_range(AREA.position.x + 1.5, AREA.end.x - 1.5), AREA.position.y + 3.5 + 7.0 * _rng.randi_range(0, 5))
		if not AREA.grow(-1.0).has_point(p) or not _livre(p, evitar, 1.2, 3.6):
			continue
		var tipo := colocados % 3
		var base := Vector3(p.x, 0, p.y)
		if tipo == 0:
			# Carrinho (alguns capotados lá pro fim).
			var cor: Color = cores_carro[_rng.randi() % cores_carro.size()]
			var capotado := p.x > 18.0 and _rng.randf() < 0.5
			var giro := Vector3(0, 90.0 if vertical else 0.0, 180.0 if capotado else 0.0)
			m.caixa(base + Vector3(0, 0.16, 0), Vector3(0.9, 0.26, 0.45) if not vertical else Vector3(0.45, 0.26, 0.9), cor.darkened(0.35 if capotado else 0.0), Vector3(0, 0, giro.z))
			m.caixa(base + Vector3(0, 0.36, 0), Vector3(0.5, 0.18, 0.4) if not vertical else Vector3(0.4, 0.18, 0.5), cor.darkened(0.2), Vector3.ZERO)
		elif tipo == 1:
			# Poste com a lâmpada acesa.
			var lado := Vector3(0.55, 0, 0) if vertical else Vector3(0, 0, 0.55)
			m.viga(base + lado, base + lado + Vector3(0, 1.1, 0), Vector2(0.05, 0.05), Color(0.3, 0.3, 0.32))
			lampadas.caixa(base + lado + Vector3(0, 1.12, 0), Vector3(0.16, 0.08, 0.16), Color.WHITE)
		else:
			# Zumbizinho de miniatura, torto, mais comum perto da cratera.
			if _rng.randf() > remap(p.x, AREA.position.x, AREA.end.x, 0.25, 1.0):
				continue
			var pele := Color(0.48, 0.58, 0.42).darkened(_rng.randf_range(0.0, 0.3))
			var inclinado := Vector3(_rng.randf_range(-15, 15), 0, _rng.randf_range(-15, 15))
			m.caixa(base + Vector3(0, 0.2, 0), Vector3(0.18, 0.4, 0.12), Color(0.35, 0.3, 0.35), inclinado)
			m.caixa(base + Vector3(0.03, 0.47, 0), Vector3(0.16, 0.16, 0.16), pele, inclinado)
			m.caixa(base + Vector3(0.1, 0.32, 0.08), Vector3(0.05, 0.05, 0.22), pele, inclinado)
		colocados += 1
	_instancia(m)
	_brilho(lampadas, Color(1.0, 0.8, 0.5), 2.6)


func _livre(p: Vector2, evitar: Array, raio_caminho: float, raio_no: float) -> bool:
	for id in MapaDaCorrida.NOS:
		if p.distance_to(MapaDaCorrida.posicao(id)) < raio_no:
			return false
	for q in evitar:
		if p.distance_to(q) < raio_caminho:
			return false
	return true


func _marco_grind(c: Vector3, eletrico: bool) -> void:
	var m := MalhaLowPoly.new()
	var o := c + Vector3(0, 0, -2.8)
	# Corrimão comprido em zigue-zague em cima de postinhos.
	var pontos := [Vector3(-3, 0.7, 0.6), Vector3(-1, 0.7, -0.6), Vector3(1, 0.7, 0.6), Vector3(3, 0.7, -0.6)]
	for i in pontos.size():
		m.viga(o + pontos[i], o + Vector3(pontos[i].x, 0, pontos[i].z), Vector2(0.08, 0.08), Color(0.5, 0.5, 0.55))
		if i > 0:
			m.viga(o + pontos[i - 1], o + pontos[i], Vector2(0.1, 0.1), Color(0.78, 0.8, 0.85) if not eletrico else Color(0.35, 0.75, 1.0))
	_instancia(m)
	if eletrico:
		_luz(o + Vector3(0, 1.4, 0), Color(0.35, 0.75, 1.0), 5.0, 1.6)
	_rotulo_de_bonus(c, "corrimao_sem_fim" if not eletrico else "trilho_energizado")


func _marco_show(c: Vector3) -> void:
	var m := MalhaLowPoly.new()
	var o := c + Vector3(0, 0, -2.8)
	m.caixa(o + Vector3(0, 0.3, 0), Vector3(4.0, 0.6, 1.8), Color(0.15, 0.13, 0.12))
	for x: float in [-1.9, 1.9]:
		m.viga(o + Vector3(x, 0.6, -0.8), o + Vector3(x, 2.6, -0.8), Vector2(0.12, 0.12), Color(0.2, 0.2, 0.22))
	m.viga(o + Vector3(-1.9, 2.6, -0.8), o + Vector3(1.9, 2.6, -0.8), Vector2(0.14, 0.14), Color(0.2, 0.2, 0.22))
	for x: float in [-1.2, 1.2]:
		m.caixa(o + Vector3(x, 1.0, -0.5), Vector3(0.6, 0.8, 0.5), Color(0.06, 0.06, 0.07))
	_instancia(m)
	_luz(o + Vector3(0, 2.2, 0.6), Color(1.0, 0.25, 0.5), 6.0, 2.0)
	_rotulo_de_bonus(c, "show_de_manobras")


func _marco_revanche(c: Vector3) -> void:
	var m := MalhaLowPoly.new()
	var o := c + Vector3(0, 0, -2.6)
	# Ringue de alambrado com barris pegando fogo.
	var lados := 10
	for i in lados:
		var a := TAU * float(i) / lados
		var b := TAU * float(i + 1) / lados
		var pa := o + Vector3(cos(a) * 2.0, 0, sin(a) * 1.4)
		var pb := o + Vector3(cos(b) * 2.0, 0, sin(b) * 1.4)
		m.viga(pa, pa + Vector3(0, 1.1, 0), Vector2(0.06, 0.06), Color(0.45, 0.46, 0.5))
		m.viga(pa + Vector3(0, 1.05, 0), pb + Vector3(0, 1.05, 0), Vector2(0.04, 0.04), Color(0.55, 0.56, 0.6))
		m.viga(pa + Vector3(0, 0.5, 0), pb + Vector3(0, 0.5, 0), Vector2(0.03, 0.03), Color(0.55, 0.56, 0.6))
	m.cilindro(o + Vector3(-1.2, 0, 0.2), 0.25, 0.6, 8, Color(0.5, 0.18, 0.1))
	m.cilindro(o + Vector3(1.2, 0, -0.2), 0.25, 0.6, 8, Color(0.5, 0.18, 0.1))
	_instancia(m)
	_luz(o + Vector3(0, 1.2, 0), Color(1.0, 0.5, 0.2), 6.0, 2.0)
	_rotulo_de_bonus(c, "revanche_do_rei")


## "?" flutuando nas pistas bônus que ainda não dá para alcançar.
func _rotulo_de_bonus(c: Vector3, id: String) -> void:
	var r := _texto_3d("?", c + Vector3(0, 3.2, -2.6), 160, Constantes.COR_VERDE_ACIDO, 24)
	_rotulos_bonus[id] = r


# --- Caminhos de spray ----------------------------------------------------------------------------
func _montar_caminhos() -> void:
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.26, 0.03, 0.58)
	for c in MapaDaCorrida.CAMINHOS:
		var chave := MapaDaCorrida.chave_do_caminho(c)
		var aberto := MapaDaCorrida.caminho_aberto(c)
		var tipo := String(c[2])
		# Caminho normal fechado: tracejado cinza, para ver a estrada adiante.
		if not aberto and tipo == "normal":
			add_child(_tracejado(c, caixa, COR_FECHADO, 0.55))
		var cor := Constantes.COR_ROSA
		if tipo == "secreta":
			cor = Constantes.COR_VERDE_ACIDO
		elif tipo == "bonus":
			cor = Constantes.COR_CIANO
		var tracos := _tracejado(c, caixa, cor, 1.0)
		tracos.visible = aberto
		add_child(tracos)
		_tracos[chave] = tracos


func _tracejado(c: Array, caixa: BoxMesh, cor: Color, escala: float) -> MultiMeshInstance3D:
	var pontos := MapaDaCorrida.tracado(c, 60)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = caixa
	var lista: Array = []
	var acumulado := 0.0
	var passo := 0.95
	var proximo := 0.6
	for i in range(1, pontos.size()):
		var a := pontos[i - 1]
		var b := pontos[i]
		var trecho := a.distance_to(b)
		while proximo <= acumulado + trecho:
			var t := (proximo - acumulado) / trecho
			var p := a.lerp(b, t)
			var rumo := (b - a).normalized()
			var base := Basis(Vector3.UP, atan2(rumo.x, rumo.y)).scaled(Vector3(escala, 1.0, escala))
			lista.append(Transform3D(base, Vector3(p.x, ALTURA_CAMINHO, p.y)))
			proximo += passo
		acumulado += trecho
	# As pontas ficam embaixo dos nós: some com o que cai dentro deles.
	var a0 := MapaDaCorrida.posicao(c[0])
	var b0 := MapaDaCorrida.posicao(c[1])
	var filtrada: Array = []
	for t in lista:
		var q := Vector2(t.origin.x, t.origin.z)
		if q.distance_to(a0) > 1.5 and q.distance_to(b0) > 1.5:
			filtrada.append(t)
	multi.instance_count = filtrada.size()
	for i in filtrada.size():
		multi.set_instance_transform(i, filtrada[i])
		multi.set_instance_color(i, cor.darkened(0.12 * float(i % 2)))
	var instancia := MultiMeshInstance3D.new()
	instancia.multimesh = multi
	instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.emission_enabled = true
	material.emission = cor
	material.emission_energy_multiplier = 0.35 if escala >= 1.0 else 0.0
	material.roughness = 1.0
	instancia.material_override = material
	return instancia


## Caminhos que abriram desde a última visita: pichados traço por traço, com o chiado do spray.
func _revelar_caminhos_novos() -> void:
	var novos: Array = []
	for c in MapaDaCorrida.CAMINHOS:
		var chave := MapaDaCorrida.chave_do_caminho(c)
		if MapaDaCorrida.caminho_aberto(c) and not Corrida.caminhos_vistos.has(chave):
			novos.append(chave)
	for chave in novos:
		Corrida.caminhos_vistos.append(chave)
	if novos.is_empty():
		return
	var atraso := 0.7
	for chave in novos:
		var tracos: MultiMeshInstance3D = _tracos[chave]
		var total := tracos.multimesh.instance_count
		tracos.multimesh.visible_instance_count = 0
		var tween := create_tween()
		tween.tween_interval(atraso)
		tween.tween_callback(Audio.tocar.bind("spray", -4.0))
		tween.tween_method(_mostrar_tracos.bind(tracos), 0.0, float(total), maxf(total * 0.045, 0.4))
		atraso += maxf(total * 0.045, 0.4) + 0.3
	_atualizar_nos()


func _mostrar_tracos(valor: float, tracos: MultiMeshInstance3D) -> void:
	tracos.multimesh.visible_instance_count = int(valor)
	if int(valor) >= tracos.multimesh.instance_count:
		tracos.multimesh.visible_instance_count = -1


# --- Nós ---------------------------------------------------------------------------------------------
func _montar_nos() -> void:
	for id in MapaDaCorrida.NOS:
		var pad := Node3D.new()
		pad.name = "No_" + id
		pad.position = _posicao_3d(id)
		add_child(pad)
		var m := MalhaLowPoly.new()
		var bonus := MapaDaCorrida.eh_bonus(id)
		m.cilindro(Vector3(0, 0, 0), 1.35 if not bonus else 1.15, 0.1, 8 if bonus else 14, Constantes.COR_PRETO)
		var disco := MeshInstance3D.new()
		disco.mesh = m.construir(Materiais.cenario())
		pad.add_child(disco)
		var tampa := MeshInstance3D.new()
		var cil := CylinderMesh.new()
		cil.top_radius = 1.12 if not bonus else 0.95
		cil.bottom_radius = cil.top_radius
		cil.height = 0.06
		cil.radial_segments = 8 if bonus else 14
		tampa.mesh = cil
		tampa.position = Vector3(0, 0.1, 0)
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		tampa.material_override = material
		pad.add_child(tampa)
		# Bandeirinha com o número da fase (ou a estrela do bônus).
		var dados := MapaDaCorrida.no(id)
		var texto := str(MapaDaCorrida.indice_da_fase(id) + 1) if not bonus else "★"
		var haste := MalhaLowPoly.new()
		haste.viga(Vector3(1.0, 0, -0.5), Vector3(1.0, 1.9, -0.5), Vector2(0.05, 0.05), Color(0.8, 0.8, 0.8))
		var haste_mi := MeshInstance3D.new()
		haste_mi.mesh = haste.construir(Materiais.cenario())
		pad.add_child(haste_mi)
		var bandeira := Label3D.new()
		bandeira.text = texto
		bandeira.font = TemaDaInterface.fonte_pixo()
		bandeira.font_size = 70
		bandeira.pixel_size = 0.01
		bandeira.outline_size = 14
		bandeira.outline_modulate = Constantes.COR_PRETO
		bandeira.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		bandeira.position = Vector3(1.0, 2.2, -0.5)
		pad.add_child(bandeira)
		_pads[id] = {"no": pad, "tampa": material, "bandeira": bandeira}
	_atualizar_nos()


func _atualizar_nos() -> void:
	var alcancaveis := MapaDaCorrida.alcancaveis()
	for id in _pads:
		var info: Dictionary = _pads[id]
		var material: StandardMaterial3D = info["tampa"]
		var bonus := MapaDaCorrida.eh_bonus(id)
		var alcancavel := alcancaveis.has(id)
		var cor := Color(0.3, 0.3, 0.32)
		if MapaDaCorrida.concluido(id):
			cor = Constantes.COR_OURO if bonus else Constantes.COR_VERDE_SPRAY
		elif alcancavel:
			cor = Constantes.COR_CIANO if bonus else Constantes.COR_AMARELO
		material.albedo_color = cor if alcancavel or MapaDaCorrida.concluido(id) else cor.darkened(0.2)
		(info["no"] as Node3D).visible = alcancavel or not bonus
		(info["bandeira"] as Label3D).modulate = cor.lightened(0.2)
		if _rotulos_bonus.has(id):
			(_rotulos_bonus[id] as Label3D).visible = not alcancavel


# --- Skatista ---------------------------------------------------------------------------------------
func _montar_skatista() -> void:
	_skatista = Node3D.new()
	_skatista.name = "Skatista"
	add_child(_skatista)
	_skatista.position = _posicao_3d(no_atual) + Vector3(0, ALTURA_NO_PAD, 0)
	var sombra := MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = 0.55
	disco.bottom_radius = 0.55
	disco.height = 0.01
	sombra.mesh = disco
	sombra.material_override = Materiais.translucido(Color(0, 0, 0, 0.45), false)
	sombra.position = Vector3(0, 0.01, 0)
	_skatista.add_child(sombra)
	_prancha = Node3D.new()
	_skatista.add_child(_prancha)
	var skate := ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas())
	skate.scale = Vector3.ONE * ESCALA_SKATISTA
	_prancha.add_child(skate)
	var dados := BancoDeDados.personagem(StringName(Corrida.personagem_id))
	if dados:
		_boneco = ModeloHumanoide.criar(dados.aparencia_completa())
		_boneco.scale = Vector3.ONE * ESCALA_SKATISTA
		_boneco.rotation.y = PI * 0.5
		_prancha.add_child(_boneco)
		_boneco.tocar(&"parado")
		_boneco.definir_influencia_pose(1.0)
		_ajuste_postura = dados.ajuste_postura
		_boneco.aplicar_imediato(_pose_no_skate(0.0, 0.0))
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.85, 0.7)
	luz.omni_range = 3.5
	luz.light_energy = 1.2
	luz.position = Vector3(0, 1.6, 0.6)
	_skatista.add_child(luz)


func _process(delta: float) -> void:
	_tempo += delta
	if _viajando:
		_andar(delta)
	elif not _entrando:
		_ler_direcao()
	# Pulsar o nó atual.
	if _pads.has(no_atual):
		var no: Node3D = _pads[no_atual]["no"]
		no.scale = Vector3.ONE * (1.0 + sin(_tempo * 5.0) * 0.04)
	_posicionar_camera(delta)


func _posicionar_camera(delta: float) -> void:
	_alvo_camera = _alvo_camera.lerp(_skatista.position, 1.0 - exp(-4.0 * delta))
	var balanco := Vector3(sin(_tempo * 0.3) * 0.6, 0, cos(_tempo * 0.23) * 0.3)
	var pos := _alvo_camera + Vector3(0, 21.0, 21.0) + balanco
	_camera.position = pos
	# Olha um pouco à frente (para baixo na tela): o skatista fica acima da ficha.
	_camera.look_at(_alvo_camera + Vector3(0, 0.0, 3.4), Vector3.UP)
	var distancia := pos.distance_to(_alvo_camera)
	_atributos_camera.dof_blur_far_distance = distancia + 5.0
	_atributos_camera.dof_blur_far_transition = 9.0
	_atributos_camera.dof_blur_near_distance = maxf(distancia - 9.0, 1.0)
	_atributos_camera.dof_blur_near_transition = 5.0


func _direcao_pedida() -> Vector2:
	var d := Vector2.ZERO
	if Input.is_action_pressed("manobra_direita") or Input.is_action_pressed("ui_right"):
		d.x += 1.0
	if Input.is_action_pressed("manobra_esquerda") or Input.is_action_pressed("ui_left"):
		d.x -= 1.0
	if Input.is_action_pressed("manobra_baixo") or Input.is_action_pressed("ui_down"):
		d.y += 1.0
	if Input.is_action_pressed("manobra_cima") or Input.is_action_pressed("ui_up"):
		d.y -= 1.0
	return d


func _ler_direcao() -> void:
	var d := _direcao_pedida()
	if d == Vector2.ZERO:
		return
	var destino := MapaDaCorrida.vizinho_na_direcao(no_atual, d)
	if destino != "":
		viajar_para(destino)


## Anda pelo caminho até um nó vizinho (aberto).
func viajar_para(destino: String) -> bool:
	if _viajando or _entrando:
		return false
	var caminho := MapaDaCorrida.caminho_entre(no_atual, destino)
	if caminho.is_empty() or not MapaDaCorrida.caminho_aberto(caminho):
		return false
	var pontos := MapaDaCorrida.tracado(caminho, 40)
	if caminho[0] != no_atual:
		pontos.reverse()
	_rota = PackedVector3Array()
	var origem := MapaDaCorrida.posicao(no_atual)
	var chegada := MapaDaCorrida.posicao(destino)
	for p in pontos:
		# Em cima do disco do nó fica mais alto; fora dele, as rodas vão no chão da maquete.
		var perto := minf(p.distance_to(origem), p.distance_to(chegada))
		var y := lerpf(ALTURA_NO_PAD, ALTURA_NO_CHAO, clampf((perto - 1.1) / 0.5, 0.0, 1.0))
		_rota.append(Vector3(p.x, y, p.y))
	_indice_rota = 1
	_destino = destino
	_viajando = true
	return true


func _andar(delta: float) -> void:
	var restante := VELOCIDADE * delta
	while restante > 0.0 and _indice_rota < _rota.size():
		var alvo := _rota[_indice_rota]
		var para := alvo - _skatista.position
		var distancia := para.length()
		if distancia <= restante:
			_skatista.position = alvo
			restante -= distancia
			_indice_rota += 1
		else:
			_skatista.position += para / distancia * restante
			restante = 0.0
		if para.length() > 0.001:
			var antes := _prancha.rotation.y
			_prancha.rotation.y = lerp_angle(_prancha.rotation.y, atan2(para.x, para.z), 0.35)
			# Inclina o corpo para dentro da curva.
			_inclinacao = lerpf(_inclinacao, clampf(wrapf(_prancha.rotation.y - antes, -PI, PI) * 6.0, -0.35, 0.35), 0.2)
	if _boneco:
		_boneco.aplicar(_pose_no_skate(_tempo, _inclinacao), 12.0, delta)
	if _indice_rota >= _rota.size():
		_chegar()


## Postura em cima do shape (a mesma base do jogo): pés no shape, joelhos dobrados. Andando, o
## corpo dá um "bombeado" ritmado e inclina nas curvas.
func _pose_no_skate(tempo: float, inclinacao: float) -> Dictionary:
	var bombeado := sin(tempo * 7.0) * 0.5 + 0.5 if _viajando else 0.0
	var pose := {
		"quadril_pos": Vector3(0, 0.1 - bombeado * 0.05, 0),
		"tronco": Vector3(8 + bombeado * 6.0, 0, rad_to_deg(inclinacao) * 0.6),
		"cabeca": Vector3(0, -70, 0),
		"perna_e": Vector3(-25 - bombeado * 8.0, 0, 14), "canela_e": Vector3(45 + bombeado * 14.0, 0, -6),
		"perna_d": Vector3(-25 - bombeado * 8.0, 0, -14), "canela_d": Vector3(45 + bombeado * 14.0, 0, 6),
		"braco_e": Vector3(sin(tempo * 3.5) * 10.0, 0, 28), "antebraco_e": Vector3(-25, 0, 0),
		"braco_d": Vector3(-sin(tempo * 3.5) * 10.0, 0, -28), "antebraco_d": Vector3(-25, 0, 0),
	}
	for junta in _ajuste_postura:
		pose[junta] = pose.get(junta, Vector3.ZERO) + (_ajuste_postura[junta] as Vector3)
	return pose


func _chegar() -> void:
	_viajando = false
	_inclinacao = 0.0
	if _boneco:
		_boneco.aplicar(_pose_no_skate(0.0, 0.0), 10.0)
	no_atual = _destino
	Corrida.no_do_mapa = no_atual
	_prancha.position.y = 0.0
	var tween := create_tween()
	tween.tween_property(_prancha, "position:y", 0.45, 0.12).set_ease(Tween.EASE_OUT)
	tween.tween_property(_prancha, "position:y", 0.0, 0.14).set_ease(Tween.EASE_IN)
	Audio.tocar("aterrissagem", -10.0, 0.1)
	_atualizar_ficha()


# --- Entrar / sair ------------------------------------------------------------------------------------
func _unhandled_input(evento: InputEvent) -> void:
	if _entrando or Cenas.esta_trocando():
		return
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		voltar_ao_menu()
	elif evento.is_action_pressed("ui_accept") or evento.is_action_pressed("pular"):
		get_viewport().set_input_as_handled()
		entrar()


func entrar() -> bool:
	if _viajando or _entrando:
		return false
	if not MapaDaCorrida.pode_entrar(no_atual):
		_avisar("ESSA JÁ FOI! ESCOLHA OUTRO CAMINHO.")
		return false
	_entrando = true
	Audio.tocar("ollie", -4.0)
	# Kickflip na frente da fase antes de entrar.
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_prancha, "position:y", 0.9, 0.22).set_ease(Tween.EASE_OUT)
	tween.tween_property(_prancha, "rotation:z", TAU, 0.42)
	tween.chain().tween_property(_prancha, "position:y", 0.0, 0.2).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(Cenas.entrar_no_do_mapa.bind(no_atual))
	return true


func voltar_ao_menu() -> void:
	Corrida.no_do_mapa = no_atual
	Corrida.salvar_checkpoint()
	Salvamento.salvar()
	Cenas.ir_para_menu()


# --- Interface -------------------------------------------------------------------------------------
func _montar_interface() -> void:
	var camada := CanvasLayer.new()
	camada.layer = 2
	add_child(camada)
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.theme = TemaDaInterface.tema()
	camada.add_child(raiz)
	# Cabeçalho: título pichado, ciclo, personagem e latinhas.
	var topo := VBoxContainer.new()
	topo.position = Vector2(40, 18)
	topo.add_theme_constant_override("separation", 2)
	raiz.add_child(topo)
	var titulo := TemaDaInterface.titulo_pixo("MAPA DA CIDADE", 46, Constantes.COR_AMARELO)
	titulo.centralizado = false
	titulo.rotation = deg_to_rad(-2.5)
	topo.add_child(titulo)
	var dados := BancoDeDados.personagem(StringName(Corrida.personagem_id))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	topo.add_child(linha)
	linha.add_child(TemaDaInterface.fita("CICLO %d" % (Corrida.ciclo + 1), 18, Constantes.COR_ROSA))
	linha.add_child(TemaDaInterface.fita("%s · NÍVEL %d" % [(dados.nome if dados else "?").to_upper(), Corrida.nivel], 18))
	var latas := HBoxContainer.new()
	latas.add_theme_constant_override("separation", 4)
	latas.add_child(TemaDaInterface.icone_latinha(26))
	latas.add_child(TemaDaInterface.rotulo_xerox(FuncoesAuxiliares.formatar_numero(Corrida.latinhas_coletadas), 24))
	linha.add_child(latas)
	# Ficha do nó (papel de zine colado com fita, embaixo à esquerda).
	var ficha := PanelContainer.new()
	var estilo := TemaDaInterface.caixa_estilo(Constantes.COR_PAPEL, Constantes.COR_PRETO, 3, 2, 18.0)
	estilo.shadow_color = Color(0, 0, 0, 0.6)
	estilo.shadow_size = 1
	estilo.shadow_offset = Vector2(8, 8)
	ficha.add_theme_stylebox_override("panel", estilo)
	ficha.anchor_top = 1.0
	ficha.anchor_bottom = 1.0
	ficha.offset_left = 40
	ficha.offset_top = -236
	ficha.offset_right = 620
	ficha.offset_bottom = -30
	ficha.rotation = deg_to_rad(-1.2)
	ficha.grow_vertical = Control.GROW_DIRECTION_BEGIN
	raiz.add_child(ficha)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 4)
	ficha.add_child(coluna)
	var cabeca := HBoxContainer.new()
	coluna.add_child(cabeca)
	_ficha_tag = TemaDaInterface.selo("FASE 1", Constantes.COR_AMARELO, 18)
	cabeca.add_child(_ficha_tag)
	_ficha_nome = TemaDaInterface.titulo_pixo("A PISTA VELHA", 38, Constantes.COR_ROSA)
	_ficha_nome.centralizado = false
	coluna.add_child(_ficha_nome)
	_ficha_descricao = TemaDaInterface.rotulo_marcador("", 16, Constantes.COR_PRETO, 0)
	_ficha_descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ficha_descricao.custom_minimum_size = Vector2(540, 0)
	coluna.add_child(_ficha_descricao)
	_ficha_estado = HBoxContainer.new()
	_ficha_estado.add_theme_constant_override("separation", 8)
	coluna.add_child(_ficha_estado)
	_ficha_segredo = TemaDaInterface.rotulo_marcador("", 15, Color(0.1, 0.45, 0.15), 0)
	_ficha_segredo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ficha_segredo.custom_minimum_size = Vector2(540, 0)
	coluna.add_child(_ficha_segredo)
	# Botões e comandos (embaixo à direita).
	var acoes := VBoxContainer.new()
	acoes.anchor_left = 1.0
	acoes.anchor_right = 1.0
	acoes.anchor_top = 1.0
	acoes.anchor_bottom = 1.0
	acoes.offset_left = -440
	acoes.offset_right = -40
	acoes.offset_top = -210
	acoes.offset_bottom = -34
	acoes.alignment = BoxContainer.ALIGNMENT_END
	acoes.grow_vertical = Control.GROW_DIRECTION_BEGIN
	acoes.add_theme_constant_override("separation", 10)
	raiz.add_child(acoes)
	_aviso = TemaDaInterface.rotulo_pixo("", 22, Constantes.COR_LARANJA, 6)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	acoes.add_child(_aviso)
	_botao_entrar = TemaDaInterface.botao_principal("ENTRAR", entrar, 28)
	_botao_entrar.rotation = deg_to_rad(-1.5)
	acoes.add_child(_botao_entrar)
	acoes.add_child(TemaDaInterface.botao("SALVAR E SAIR", voltar_ao_menu, 20))
	var dica := TemaDaInterface.linha_de_comandos([[["mover_esquerda", "mover_direita"], "ANDAR"], ["ui_accept", "ENTRAR"], ["pausar", "SAIR"]])
	dica.alignment = BoxContainer.ALIGNMENT_END
	acoes.add_child(dica)


func _atualizar_ficha() -> void:
	if _ficha_nome == null:
		return
	var dados := MapaDaCorrida.no(no_atual)
	var bonus := MapaDaCorrida.eh_bonus(no_atual)
	var tag := "FASE %d" % (MapaDaCorrida.indice_da_fase(no_atual) + 1)
	var cor_tag := Constantes.COR_AMARELO
	if bonus:
		var regras := {"grind": "PISTA BÔNUS · SÓ GRIND", "manobras": "PISTA BÔNUS · SÓ MANOBRAS", "revanche": "PISTA BÔNUS · REVANCHE"}
		tag = regras.get(String(dados["regra"]), "PISTA BÔNUS")
		cor_tag = Constantes.COR_CIANO
	(_ficha_tag.get_node("Texto") as Label).text = tag
	_ficha_tag.add_theme_stylebox_override("panel", TemaDaInterface.adesivo(cor_tag, Constantes.COR_TINTA, 3, 4, TemaDaInterface.INCLINACAO, 8))
	_ficha_nome.texto = MapaDaCorrida.nome(no_atual).to_upper()
	_ficha_descricao.text = MapaDaCorrida.descricao(no_atual)
	for filho in _ficha_estado.get_children():
		filho.queue_free()
	if not bonus:
		var fase := BancoDeDados.fase(MapaDaCorrida.indice_da_fase(no_atual))
		var estrelas := Salvamento.estrelas_da_fase(fase.id) if fase else 0
		for i in 3:
			_ficha_estado.add_child(TemaDaInterface.icone("extra_estrela", 30, Constantes.COR_AMARELO if i < estrelas else Color(0.55, 0.53, 0.5)))
	var estado := ""
	var cor_estado := Constantes.COR_AMARELO
	if MapaDaCorrida.concluido(no_atual):
		estado = "BÔNUS FEITO" if bonus else "CONCLUÍDA · DÁ PARA REJOGAR"
		cor_estado = Constantes.COR_VERDE_SPRAY
	else:
		estado = "NOVA!" if not bonus else "VALE LATINHAS + 1 MELHORIA"
		cor_estado = Constantes.COR_AMARELO if not bonus else Constantes.COR_CIANO
	_ficha_estado.add_child(TemaDaInterface.selo(estado, cor_estado, 16))
	_ficha_segredo.text = ""
	if MapaDaCorrida.SEGREDOS.has(no_atual):
		if MapaDaCorrida.secreta_achada(no_atual):
			_ficha_segredo.text = "✔ saída secreta achada!"
		else:
			_ficha_segredo.text = "✱ tem uma saída secreta aqui. " + String(MapaDaCorrida.SEGREDOS[no_atual]["dica"]).to_lower()
	_botao_entrar.disabled = not MapaDaCorrida.pode_entrar(no_atual)
	_botao_entrar.text = "ENTRAR" if not MapaDaCorrida.concluido(no_atual) else "REJOGAR"
	_aviso.text = ""


func _avisar(texto: String) -> void:
	_aviso.text = texto
	_aviso.modulate.a = 1.0
	var tween := _aviso.create_tween()
	tween.tween_interval(1.6)
	tween.tween_property(_aviso, "modulate:a", 0.0, 0.5)
