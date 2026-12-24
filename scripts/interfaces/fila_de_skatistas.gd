class_name FilaDeSkatistas
extends Node3D
## Seleção na calçada: todos os skatistas do banco de dados lado a lado sob o poste, cada um com o NOME PICHADO NO CHÃO na
## frente dele. O escolhido dá um passo à frente, ganha um círculo de spray em volta dos pés e o apelido
## embaixo do nome; bloqueado é silhueta de xerox com "???" cinza.
##
## Cada um tem a atuação dele (AtuacaoDoSkatista): curta ao passar, completa ao confirmar, e o movimento
## exclusivo a cada 6 s. Os vizinhos reagem. O poste e a câmera daqui respondem ao que acontece.

signal skatista_clicado(id: String)
signal completa_terminou

const Z_CALCADA := -6.35
## Espaço entre eles: folgado até cinco; daí em diante a fila aperta para caber na largura.
const ESPACO := 1.32
const LARGURA_DA_FILA := 5.4
const PASSO := 0.55
## Distância do nome aos pés (para o lado da rua) e largura máxima dele, em metros.
const NOME_EM := 1.32
const LARGURA_DO_NOME := 0.84  # fração do espaço entre eles
const ESPERA_DO_EXCLUSIVO := 6.0
## A fila ocupa a parte esquerda da tela: a ficha fica à direita.
const CAMERA := Vector3(-1.46, 3.0, Z_CALCADA - 6.35)
const OLHAR := Vector3(-1.46, 0.42, Z_CALCADA)
const COR_BLOQUEADO := Color(0.55, 0.55, 0.54)

## id → {raiz, palco, rig, atuacao, nome, circulo, apelido, x, dados, liberado, giro, passo, olhar, pulo}.
var skatistas: Dictionary = {}
var foco := ""

var _espaco := ESPACO
var _x_camera := 0.0
var _tremor := 0.0
var _balanco := 0.0
var _tempo := 0.0
var _parado := 0.0
var _poste: Node3D
var _luz: SpotLight3D
var _rachadura: Node3D


func _ready() -> void:
	_montar_poste()


## O poste fica de lado, atrás da fila, e balança com o berro do Bode.
func _montar_poste() -> void:
	_poste = Node3D.new()
	_poste.position = Vector3(3.85, 0, -5.75)
	_poste.rotation.y = deg_to_rad(90.0)
	add_child(_poste)
	for parte: Array in PecasKenney.partes(PecasKenney.PASTA_URBANO + "detail-light-single.glb"):
		var m := MeshInstance3D.new()
		m.mesh = parte[0]
		m.transform = Transform3D(Basis().scaled(Vector3.ONE * 5.2)) * (parte[1] as Transform3D)
		_poste.add_child(m)
	_luz = SpotLight3D.new()
	_luz.position = Vector3(0, 5.6, Z_CALCADA - 1.0)
	_luz.rotation_degrees = Vector3(-90, 0, 0)
	_luz.light_color = Color(1.0, 0.82, 0.55)
	_luz.light_energy = 11.0
	_luz.spot_range = 10.0
	_luz.spot_angle = 44.0
	_luz.shadow_enabled = true
	add_child(_luz)


func montar() -> void:
	desmontar()
	var lista := BancoDeDados.personagens()
	_espaco = minf(ESPACO, LARGURA_DA_FILA / maxf(lista.size() - 1, 1.0))
	for i in lista.size():
		_criar(lista[i], i, lista.size())


func desmontar() -> void:
	for id: String in skatistas:
		(skatistas[id]["raiz"] as Node3D).queue_free()
		(skatistas[id]["chao"] as Node3D).queue_free()
	skatistas.clear()
	foco = ""
	if is_instance_valid(_rachadura):
		_rachadura.queue_free()


func _criar(dados: DadosDoPersonagem, i: int, total: int) -> void:
	# A câmera olha para a loja: o x do mundo cresce para a esquerda da tela.
	var x := ((total - 1) * 0.5 - i) * _espaco
	var liberado := Salvamento.personagem_liberado(dados.id)
	var raiz := Node3D.new()
	raiz.name = "Fila_" + String(dados.id)
	raiz.position = Vector3(x, 0, Z_CALCADA)
	raiz.rotation.y = PI
	add_child(raiz)
	var palco := Node3D.new()
	raiz.add_child(palco)
	var rig := ModeloHumanoide.criar(dados.aparencia_completa())
	palco.add_child(rig)
	rig.tocar(dados.animacao_parado, 0.0, 0.9 + 0.05 * i)
	var shape := ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas())
	palco.add_child(shape)
	var atuacao := AtuacaoDoSkatista.criar(dados, palco, rig, shape, RostoExpressivo.prender(rig) if liberado else null)
	raiz.add_child(atuacao)
	atuacao.aconteceu.connect(_ao_acontecer.bind(String(dados.id)))
	atuacao.terminou.connect(_ao_terminar)
	if not liberado:
		atuacao.silhueta = true
		_xerox(rig)
		_xerox(shape)
	var chao := _criar_nome(dados, i, x, liberado)
	_area(raiz, Vector3(0, 0.95, 0), Vector3(_espaco * 0.8, 1.95, 0.6), String(dados.id))
	_area(chao, Vector3.ZERO, Vector3(LARGURA_DO_NOME * _espaco, 0.06, 0.75), String(dados.id))
	skatistas[String(dados.id)] = {"raiz": raiz, "palco": palco, "rig": rig, "shape": shape, "atuacao": atuacao, "x": x, "dados": dados, "liberado": liberado,
		"chao": chao, "nome": chao.get_node("Escrito/Nome"), "circulo": chao.get_node("Circulo"), "apelido": chao.get_node("Escrito/Apelido"), "escorridos": chao.get_node("Escrito/Escorridos"),
		"giro": 0.0, "passo": 0.0, "olhar": 0.0, "pulo": 0.0}


## Nome pichado na calçada (deitado, de pé para quem olha da rua), com escorrido, círculo e apelido.
func _criar_nome(dados: DadosDoPersonagem, i: int, x: float, liberado: bool) -> Node3D:
	var chao := Node3D.new()
	chao.name = "Chao_" + String(dados.id)
	# Espaço local: X = direita da tela, Y = para longe da câmera, Z = para cima.
	chao.transform = Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)), Vector3(x, 0.02, Z_CALCADA - PASSO - NOME_EM))
	add_child(chao)
	# As letras se viram um pouco para a câmera, senão a perspectiva deita as das pontas.
	var escrito := Node3D.new()
	escrito.name = "Escrito"
	escrito.rotation.z = 0.28 * atan2(x - CAMERA.x, chao.position.z - CAMERA.z)
	chao.add_child(escrito)
	var fonte := TemaDaInterface.fonte_grafite()
	var texto := dados.nome.to_upper() if liberado else "???"
	var nome := Label3D.new()
	nome.name = "Nome"
	nome.text = texto
	nome.font = fonte
	nome.font_size = 128
	nome.outline_size = 20
	nome.outline_modulate = Color(0.05, 0.05, 0.05, 0.9)
	nome.shaded = false
	nome.double_sided = false
	nome.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var largura := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 128).x
	nome.pixel_size = minf(LARGURA_DO_NOME * _espaco / largura, 0.0044)
	nome.rotation.z = deg_to_rad((4.0 + i % 3) * (-1.0 if i % 2 == 0 else 1.0))
	escrito.add_child(nome)
	var metade := largura * nome.pixel_size * 0.5
	var gotas := MalhaLowPoly.new()
	for k in 3:
		var gx := lerpf(-metade * 0.8, metade * 0.8, [0.12, 0.55, 0.9][(k + i) % 3]) + 0.04 * k
		var alto := 0.13 + 0.06 * ((k + i) % 3)
		gotas.quad(Vector3(gx - 0.012, -0.14 - alto, -0.004), Vector3(gx + 0.012, -0.14 - alto, -0.004), Vector3(gx + 0.012, -0.12, -0.004), Vector3(gx - 0.012, -0.12, -0.004), Color.WHITE, Vector3(0, 0, 1))
	var tinta := StandardMaterial3D.new()
	tinta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tinta.cull_mode = BaseMaterial3D.CULL_DISABLED
	var escorridos := gotas.instancia(tinta)
	escorridos.name = "Escorridos"
	escrito.add_child(escorridos)
	var apelido := Label3D.new()
	apelido.name = "Apelido"
	apelido.text = dados.estilo if liberado else "bloqueado"
	apelido.font = TemaDaInterface.fonte_marcador()
	apelido.font_size = 64
	apelido.pixel_size = 0.0027
	apelido.outline_size = 14
	apelido.modulate = Constantes.COR_PAPEL
	apelido.position = Vector3(0, -0.4, 0)
	apelido.visible = false
	escrito.add_child(apelido)
	var circulo := MeshInstance3D.new()
	circulo.name = "Circulo"
	var quad := QuadMesh.new()
	quad.size = Vector2(1.75, 1.75)
	circulo.mesh = quad
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/circulo_de_spray.gdshader")
	material.set_shader_parameter("cor", Constantes.COR_VERDE_ACIDO if liberado else COR_BLOQUEADO)
	circulo.material_override = material
	circulo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	circulo.position = Vector3(0, NOME_EM, -0.006)
	chao.add_child(circulo)
	return chao


func _area(pai: Node3D, centro: Vector3, tamanho: Vector3, id: String) -> void:
	var area := Area3D.new()
	area.collision_layer = 1 << 19
	area.collision_mask = 0
	area.input_ray_pickable = true
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = tamanho if pai.name.begins_with("Fila_") else Vector3(tamanho.x, tamanho.z, tamanho.y)
	forma.shape = caixa
	area.add_child(forma)
	area.position = centro
	pai.add_child(area)
	area.input_event.connect(func(_c: Node, e: InputEvent, _p: Vector3, _n: Vector3, _f: int) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			skatista_clicado.emit(id))


## Bloqueado: silhueta preta granulada, como cópia de xerox estourada.
func _xerox(no: Node) -> void:
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/silhueta_xerox.gdshader")
	for filho: GeometryInstance3D in no.find_children("*", "GeometryInstance3D", true, false):
		filho.material_override = material


# --- Escolha ----------------------------------------------------------------------------------------------
func focar(id: String) -> void:
	if not skatistas.has(id) or foco == id:
		return
	if skatistas.has(foco):
		(skatistas[foco]["atuacao"] as AtuacaoDoSkatista).parar()
	foco = id
	_parado = 0.0
	(skatistas[id]["atuacao"] as AtuacaoDoSkatista).tocar("curta" if skatistas[id]["liberado"] else "negar")
	_reagir(id, 0.0)


## A comemoração inteira do escolhido; `completa_terminou` avisa quando trocar de cena.
func confirmar() -> void:
	if skatistas.has(foco) and skatistas[foco]["liberado"]:
		(skatistas[foco]["atuacao"] as AtuacaoDoSkatista).tocar("completa")


func girar(graus: float) -> void:
	if skatistas.has(foco):
		skatistas[foco]["giro"] = float(skatistas[foco]["giro"]) + graus


func _ao_terminar(qual: String) -> void:
	_parado = 0.0
	if qual == "completa":
		completa_terminou.emit()


## Os outros olham para o escolhido; com `pulo`, saltam do chão que tremeu.
func _reagir(id: String, pulo: float) -> void:
	for outro: String in skatistas:
		if outro != id:
			skatistas[outro]["olhar"] = 0.9
			skatistas[outro]["pulo"] = pulo


func _ao_acontecer(evento: String, id: String) -> void:
	var info: Dictionary = skatistas[id]
	var palco: Node3D = info["palco"]
	var frente := palco.global_basis.z.normalized()
	var boca := palco.global_position + frente * 0.28 + Vector3(0, 1.62, 0)
	match evento:
		"bufada":
			for lado: float in [-1.0, 1.0]:
				EfeitosVisuais.particulas(boca + palco.global_basis.x * 0.07 * lado, Color(0.9, 0.9, 0.88, 0.7), 5, 1.1, 0.09, 0.5, -0.4)
		"berro":
			_balanco = 1.0
			_tremor = 0.5
			for k in 2:
				EfeitosVisuais.onda_de_impacto(palco.global_position + Vector3(0, 0.05 + k * 0.5, 0), 2.6 + k, Constantes.COR_PAPEL, 0.5)
			_reagir(id, 0.0)
		"pancada":
			_tremor = 1.0
			_balanco = maxf(_balanco, 0.5)
			_rachar(palco.global_position + frente * 0.72)
			EfeitosVisuais.poeira(palco.global_position + frente * 0.72, 22)
			EfeitosVisuais.onda_de_impacto(palco.global_position + frente * 0.5, 3.0, Constantes.COR_PAPEL, 0.4)
			_reagir(id, 1.0)
		"soco":
			_tremor = 0.35
			EfeitosVisuais.poeira(palco.global_position + frente * 0.5, 10)
			_reagir(id, 0.4)
		"cuspe":
			EfeitosVisuais.particulas(boca + frente * 0.25 - Vector3(0, 0.12, 0), Color(0.75, 0.95, 0.8), 5, 1.2, 0.05, 0.6, 9.0)
		"remada", "shape":
			EfeitosVisuais.poeira(palco.global_position, 5)


## Trincas na calçada, abertas pela pancada do Tijolo.
func _rachar(onde: Vector3) -> void:
	if is_instance_valid(_rachadura):
		_rachadura.queue_free()
	var m := MalhaLowPoly.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for i in 9:
		var a := TAU * i / 9.0 + rng.randf_range(-0.2, 0.2)
		var p := Vector3.ZERO
		for k in 4:
			a += rng.randf_range(-0.5, 0.5)
			var q := p + Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.18, 0.34)
			m.viga(p, q, Vector2(0.06 - 0.013 * k, 0.012), Color(0.06, 0.055, 0.06))
			p = q
	_rachadura = m.instancia(Materiais.cenario())
	_rachadura.position = Vector3(onde.x, 0.012, onde.z)
	add_child(_rachadura)


# --- Quadro a quadro ----------------------------------------------------------------------------------------
## Câmera da calçada: [posição, para onde olha]. Quase parada: a fila inteira cabe sempre.
func visao(delta: float) -> Array:
	if skatistas.has(foco):
		_x_camera = lerpf(_x_camera, float(skatistas[foco]["x"]) * 0.05, 1.0 - exp(-4.0 * delta))
	var treme := Vector3.ZERO
	if _tremor > 0.0 and not Configuracoes.reduzir_efeitos:
		treme = Vector3(sin(_tempo * 71.0), cos(_tempo * 83.0), 0) * 0.05 * _tremor
	return [CAMERA + Vector3(_x_camera, 0, 0) + treme, OLHAR + Vector3(_x_camera, 0, 0) + treme]


func _process(delta: float) -> void:
	_tempo += delta
	_tremor = move_toward(_tremor, 0.0, delta * 2.2)
	_balanco = move_toward(_balanco, 0.0, delta * 0.55)
	_poste.rotation.z = sin(_tempo * 9.0) * 0.07 * _balanco
	_luz.position.x = sin(_tempo * 9.0) * 0.55 * _balanco
	_luz.light_energy = 11.0 * (1.0 - (0.5 * _balanco if sin(_tempo * 40.0) > 0.5 and not Configuracoes.reduzir_efeitos else 0.0))
	if skatistas.has(foco) and skatistas[foco]["liberado"]:
		var atuacao: AtuacaoDoSkatista = skatistas[foco]["atuacao"]
		_parado = _parado + delta if atuacao.tocando == "" else 0.0
		if _parado >= ESPERA_DO_EXCLUSIVO:
			_parado = 0.0
			atuacao.tocar("exclusivo")
	for id: String in skatistas:
		_atualizar(skatistas[id], id == foco, delta)


func _atualizar(info: Dictionary, focado: bool, delta: float) -> void:
	info["passo"] = move_toward(float(info["passo"]), 1.0 if focado else 0.0, delta * 4.0)
	var f := smoothstep(0.0, 1.0, float(info["passo"]))
	info["olhar"] = move_toward(float(info["olhar"]), 0.0, delta)
	info["pulo"] = move_toward(float(info["pulo"]), 0.0, delta * 2.4)
	var raiz: Node3D = info["raiz"]
	raiz.position = Vector3(float(info["x"]), 0.32 * sin(float(info["pulo"]) * PI), Z_CALCADA - PASSO * f)
	if focado and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		info["giro"] = lerpf(float(info["giro"]), 0.0, 1.0 - exp(-1.5 * delta))
	# Vira de leve para quem está fazendo graça.
	var para := 0.0
	if not focado and skatistas.has(foco):
		para = signf(float(skatistas[foco]["x"]) - float(info["x"])) * 0.45 * smoothstep(0.0, 0.3, float(info["olhar"]))
	var frente := atan2(CAMERA.x - raiz.position.x, CAMERA.z - raiz.position.z)
	raiz.rotation.y = lerp_angle(raiz.rotation.y, frente + deg_to_rad(float(info["giro"])) * f - para, 1.0 - exp(-9.0 * delta))
	var cor := Constantes.COR_PAPEL.darkened(0.12)
	if not info["liberado"]:
		cor = COR_BLOQUEADO.lerp(Color(0.72, 0.72, 0.7), f)
	else:
		cor = cor.lerp(Constantes.COR_VERDE_ACIDO, f)
	var nome: Label3D = info["nome"]
	nome.modulate = cor
	nome.scale = Vector3.ONE * lerpf(1.0, 1.18, f)
	var escorridos: MeshInstance3D = info["escorridos"]
	(escorridos.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color = cor
	(info["apelido"] as Label3D).visible = f > 0.6
	((info["circulo"] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("progresso", float(info["passo"]))
