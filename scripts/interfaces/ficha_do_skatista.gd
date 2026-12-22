class_name FichaDoSkatista
extends Control
## Ficha do skatista na seleção: um TAPUME 3D com a folha pregada e um objeto dele pendurado no prego.
## Uma cor só (a do skatista); o resto é madeira, preto e papel. De cima para baixo: apelido, uma frase,
## três ícones com até cinco palavras (passiva, movimento, poder) e as cinco barras.
## Segurar SHIFT (LT no controle) troca a folha pelos textos completos, números e sequência de teclas.
## Bloqueado: o que falta para liberar, com progresso, e o preço em latinhas.

signal comprar(dados: DadosDoPersonagem)

const TAMANHO := Vector2(376, 580)
const EIXOS := ["VELOCIDADE", "VIDA", "MANOBRAS", "NA MÃO", "SORTE"]
const TINTA := Color("15110e")
const LIMITE_DA_FRASE := 70
const PALAVRAS_DO_RESUMO := 5

var dados: DadosDoPersonagem
## Todo texto da folha (o teste confere se cabe).
var textos: Array[Label] = []
var botao_comprar: Button

var _mundo: Node3D
var _objeto: Node3D
var _simples: Control
var _detalhes: Control
var _tempo := 0.0
var _certeza := false


func _init() -> void:
	custom_minimum_size = TAMANHO
	size = TAMANHO
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_montar_tapume()


static func liberado(d: DadosDoPersonagem) -> bool:
	return Salvamento.personagem_liberado(d.id)


func mostrar(novos: DadosDoPersonagem) -> void:
	dados = novos
	_certeza = false
	botao_comprar = null
	textos.clear()
	for folha: Control in [_simples, _detalhes]:
		if folha:
			folha.queue_free()
	_simples = _folha()
	_detalhes = _folha()
	_detalhes.visible = false
	if liberado(dados):
		_escrever_simples()
		_escrever_detalhes()
	else:
		_escrever_bloqueado()
	_pendurar_objeto()


func detalhes_abertos() -> bool:
	return _detalhes != null and _detalhes.visible


func abrir_detalhes(abertos: bool) -> void:
	if dados == null or not liberado(dados) or abertos == _detalhes.visible:
		return
	_detalhes.visible = abertos
	_simples.visible = not abertos
	Audio.tocar("folha", -14.0)


func _folha() -> Control:
	var f := Control.new()
	f.size = TAMANHO
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.rotation = deg_to_rad(0.6)
	add_child(f)
	return f


# --- Tapume em 3D -------------------------------------------------------------------------------------------
func _montar_tapume() -> void:
	var quadro := SubViewportContainer.new()
	quadro.stretch = true
	quadro.stretch_shrink = 2
	quadro.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	quadro.position = Vector2(-30, -20)
	quadro.size = TAMANHO + Vector2(50, 40)
	quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(quadro)
	var vista := SubViewport.new()
	vista.own_world_3d = true
	vista.transparent_bg = true
	quadro.add_child(vista)
	_mundo = Node3D.new()
	vista.add_child(_mundo)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = quadro.size.y / 100.0
	camera.position = Vector3(-0.05, 0, 10)
	_mundo.add_child(camera)
	camera.make_current()
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.58, 0.72)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	ambiente.environment = env
	_mundo.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.light_color = Color(1.0, 0.88, 0.68)
	luz.rotation_degrees = Vector3(-48, -34, 0)
	luz.shadow_enabled = true
	luz.directional_shadow_max_distance = 30.0
	_mundo.add_child(luz)
	var m := MalhaLowPoly.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 5:
		var alto := 5.7 + rng.randf_range(-0.16, 0.1)
		var tom := Color(0.47, 0.33, 0.21).darkened(rng.randf_range(0.0, 0.26))
		var x := -1.5 + i * 0.75
		m.caixa(Vector3(x, rng.randf_range(-0.05, 0.05), -0.1 - 0.02 * (i % 2)), Vector3(0.72, alto, 0.12), tom, Vector3(0, 0, rng.randf_range(-0.5, 0.5)))
		for k in 4:  # veios
			m.caixa(Vector3(x + rng.randf_range(-0.28, 0.28), rng.randf_range(-2.4, 2.4), -0.036), Vector3(0.018, rng.randf_range(0.4, 1.4), 0.006), tom.darkened(0.32))
	for y: float in [2.35, -2.5]:
		m.caixa(Vector3(0, y, -0.24), Vector3(3.9, 0.3, 0.1), Color(0.34, 0.24, 0.15))
	# A folha, com a ponta de baixo levantada, e os pregos.
	var papel := Constantes.COR_PAPEL
	m.caixa(Vector3(0.0, 0.05, 0.0), Vector3(3.36, 5.3, 0.02), papel, Vector3(0, 0, -0.6))
	m.triangulo(Vector3(1.2, -2.6, 0.02), Vector3(1.66, -2.6, 0.32), Vector3(1.66, -2.1, 0.02), papel.darkened(0.12))
	for p: Vector2 in [Vector2(-1.52, 2.55), Vector2(-1.5, -2.45)]:
		m.cilindro(Vector3(p.x, p.y, 0.0), 0.055, 0.1, 6, Color(0.5, 0.5, 0.54), Vector3(90, 0, 0))
	m.cilindro(Vector3(1.4, 2.7, 0.0), 0.05, 0.34, 6, Color(0.5, 0.5, 0.54), Vector3(90, 0, 0))
	_mundo.add_child(m.instancia(Materiais.cenario()))


func _pendurar_objeto() -> void:
	if _objeto:
		_objeto.queue_free()
	var m := MalhaLowPoly.new()
	m.viga(Vector3.ZERO, Vector3(0, -0.22, 0), Vector2(0.025, 0.025), Color(0.75, 0.7, 0.55))
	_desenhar_objeto(m, String(dados.id))
	_objeto = m.instancia(Materiais.personagem())
	_objeto.position = Vector3(1.4, 2.7, 0.5)
	if not liberado(dados):
		var preto := StandardMaterial3D.new()
		preto.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		preto.albedo_color = Color(0.05, 0.05, 0.06)
		(_objeto as MeshInstance3D).material_override = preto
	_mundo.add_child(_objeto)


## O objeto de cada um, pendurado com a origem no prego.
static func _desenhar_objeto(m: MalhaLowPoly, id: String) -> void:
	match id:
		"bode":  # chifre
			var p := Vector3(0, -0.24, 0)
			var a := -90.0
			for i in 8:
				var q := p + Vector3(cos(deg_to_rad(a)), sin(deg_to_rad(a)), 0) * 0.13
				var g := 0.17 - i * 0.019
				m.viga(p, q, Vector2(g, g), Color(0.86, 0.78, 0.6).darkened(0.09 * (i % 2)))
				p = q
				a += 25.0
		"rata":  # ratoeira
			m.caixa(Vector3(0, -0.52, 0), Vector3(0.4, 0.62, 0.06), Color(0.72, 0.52, 0.32))
			m.viga(Vector3(-0.15, -0.5, 0.05), Vector3(0.15, -0.5, 0.05), Vector2(0.045, 0.045), Color(0.75, 0.75, 0.78))
			for x: float in [-0.15, 0.15]:
				m.viga(Vector3(x, -0.5, 0.05), Vector3(x, -0.28, 0.1), Vector2(0.025, 0.025), Color(0.75, 0.75, 0.78))
			m.viga(Vector3(-0.15, -0.28, 0.1), Vector3(0.15, -0.28, 0.1), Vector2(0.025, 0.025), Color(0.75, 0.75, 0.78))
			m.caixa(Vector3(0, -0.7, 0.06), Vector3(0.15, 0.12, 0.08), Color(0.98, 0.8, 0.2), Vector3(0, 0, 12))
		"tijolo":
			m.caixa(Vector3(0, -0.42, 0), Vector3(0.62, 0.34, 0.26), Color(0.7, 0.28, 0.18), Vector3(0, 18, -5))
			for k in 3:
				m.caixa(Vector3(-0.17 + k * 0.17, -0.42, 0.13), Vector3(0.1, 0.16, 0.04), Color(0.3, 0.1, 0.07), Vector3(0, 18, -5))
			m.viga(Vector3(-0.2, -0.24, 0), Vector3(0, -0.02, 0), Vector2(0.025, 0.025), Color(0.75, 0.7, 0.55))
		"corre":  # bag térmica
			m.caixa(Vector3(0, -0.56, 0), Vector3(0.56, 0.56, 0.36), Color(0.92, 0.3, 0.12), Vector3(0, 20, 0))
			m.caixa(Vector3(0, -0.29, 0), Vector3(0.6, 0.05, 0.4), Color(0.16, 0.14, 0.15), Vector3(0, 20, 0))
			m.caixa(Vector3(0.06, -0.58, 0.18), Vector3(0.34, 0.16, 0.02), Constantes.COR_PAPEL, Vector3(0, 20, 0))
		"marrom":  # baqueta quebrada
			var pau := Color(0.85, 0.64, 0.38)
			m.viga(Vector3(-0.02, -0.18, 0), Vector3(0.05, -0.56, 0), Vector2(0.075, 0.075), pau)
			m.viga(Vector3(0.05, -0.56, 0), Vector3(-0.14, -0.92, 0.06), Vector2(0.07, 0.07), pau.darkened(0.1))
			m.viga(Vector3(0.03, -0.5, 0.02), Vector3(0.1, -0.64, 0.05), Vector2(0.025, 0.025), pau.lightened(0.3))
			m.esfera(Vector3(-0.15, -0.95, 0.06), Vector3(0.055, 0.08, 0.055), pau.lightened(0.1))
			m.caixa(Vector3(0.02, -0.34, 0), Vector3(0.09, 0.1, 0.09), Color(0.1, 0.1, 0.1), Vector3(0, 0, 10))


func _process(delta: float) -> void:
	_tempo += delta
	if _objeto and is_instance_valid(_objeto):
		_objeto.rotation = Vector3(0, sin(_tempo * 0.9) * 0.35, sin(_tempo * 1.7) * 0.07)


# --- Textos ---------------------------------------------------------------------------------------------------
func _texto(folha: Control, texto: String, lugar: Rect2, fonte: Font, maximo: int, minimo: int, linhas := 1, cor := TINTA) -> Label:
	var r := TemaDaInterface.texto_no_lugar(folha, texto, lugar, fonte, maximo, minimo, linhas, cor)
	textos.append(r)
	return r


## Tarja da cor do skatista com o texto em preto.
func _tarja(folha: Control, texto: String) -> void:
	var cor := dados.cor_destaque if liberado(dados) else Color(0.62, 0.62, 0.6)
	var faixa := Polygon2D.new()
	faixa.polygon = PackedVector2Array([Vector2(30, 48), Vector2(306, 43), Vector2(310, 84), Vector2(122, 87), Vector2(34, 86)])
	faixa.color = cor
	folha.add_child(faixa)
	_texto(folha, texto.to_upper(), Rect2(42, 44, 256, 42), TemaDaInterface.fonte_pixo(), 28, 18).vertical_alignment = VERTICAL_ALIGNMENT_CENTER


## Desenho em duas cores: tinta e a cor do skatista.
func _icone(folha: Control, nome: String, lugar: Vector2, lado: float) -> void:
	var t := TemaDaInterface.icone_pixel(nome, lado)
	t.position = lugar
	t.size = Vector2(lado, lado)
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/duas_cores.gdshader")
	material.set_shader_parameter("cor", dados.cor_destaque)
	t.material = material
	folha.add_child(t)


func _escrever_simples() -> void:
	_tarja(_simples, dados.estilo)
	_texto(_simples, dados.frase, Rect2(34, 94, 262, 66), TemaDaInterface.fonte_marcador(), 19, 14, 3)
	var resumos := [["passiva", dados.resumo_passiva], ["movimento", dados.resumo_exclusivo], ["poder", dados.resumo_poder]]
	for i in 3:
		var y := 164.0 + i * 86.0
		_icone(_simples, "skatista_%s_%s" % [dados.id, resumos[i][0]], Vector2(34, y), 78)
		_texto(_simples, resumos[i][1], Rect2(126, y + 6, 220, 66), TemaDaInterface.fonte_pixo(), 23, 16, 2).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var valores := eixos(dados)
	for i in EIXOS.size():
		var y := 428.0 + i * 19.0
		_texto(_simples, EIXOS[i], Rect2(36, y, 96, 19), TemaDaInterface.fonte_marcador(), 13, 10)
		for par: Array in [[1.0, Color(TINTA, 0.16)], [valores[i], dados.cor_destaque.darkened(0.12)]]:
			var barra := ColorRect.new()
			barra.position = Vector2(138, y + 7)
			barra.size = Vector2(200.0 * float(par[0]), 6)
			barra.color = par[1]
			barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_simples.add_child(barra)
	var tecla := TemaDaInterface.tecla("detalhes", 24)
	tecla.position = Vector2(34, 527)
	_simples.add_child(tecla)
	_texto(_simples, "segure para ver tudo", Rect2(100, 529, 200, 22), TemaDaInterface.fonte_marcador(), 13, 11)


func _escrever_detalhes() -> void:
	_tarja(_detalhes, dados.estilo)
	var marcador := TemaDaInterface.fonte_marcador()
	var pixo := TemaDaInterface.fonte_pixo()
	_texto(_detalhes, dados.descricao, Rect2(34, 92, 262, 78), marcador, 15, 11, 4)
	_texto(_detalhes, dados.nome_passiva, Rect2(34, 172, 312, 26), pixo, 21, 15)
	_texto(_detalhes, dados.descricao_passiva, Rect2(34, 198, 312, 58), marcador, 15, 11, 3)
	var movimento := dados.movimento_exclusivo()
	_texto(_detalhes, String(movimento.get("nome")) + (" (a pé)" if movimento is DadosDoGolpe else " (no ar)"), Rect2(34, 262, 312, 26), pixo, 21, 13)
	var teclas := TemaDaInterface.teclas_da_sequencia(movimento.get("sequencia"), 28)
	teclas.position = Vector2(34, 290)
	_detalhes.add_child(teclas)
	_texto(_detalhes, resumo_do_movimento(movimento), Rect2(142, 290, 204, 58), marcador, 14, 10, 4)
	var poder := BancoDeDados.melhoria(dados.poder)
	_texto(_detalhes, poder.nome, Rect2(34, 354, 312, 26), pixo, 21, 15)
	_texto(_detalhes, SistemaDePoderes.descrever(poder.habilidade, 1), Rect2(34, 380, 312, 62), marcador, 15, 11, 4)
	var numeros := PackedStringArray()
	for chave: String in dados.atributos:
		numeros.append("%s %s" % [FuncoesAuxiliares.formatar_atributo(chave, float(dados.atributos[chave])), String(Constantes.NOMES_ATRIBUTOS.get(chave, chave)).to_lower()])
	_texto(_detalhes, " · ".join(numeros) if not numeros.is_empty() else "Tudo na média: nenhum bônus, nenhuma fraqueza.", Rect2(34, 452, 312, 78), marcador, 15, 11, 4)


## O que o movimento faz, sem repetir a sequência (que já está em teclas).
static func resumo_do_movimento(movimento: Resource) -> String:
	var texto := String(movimento.get("descricao"))
	if texto.contains(": exclusivo"):
		return texto.substr(texto.find(". ") + 2)
	return texto.substr(texto.find(": ") + 2)


func _escrever_bloqueado() -> void:
	_tarja(_simples, "Como liberar")
	var marcador := TemaDaInterface.fonte_marcador()
	var pixo := TemaDaInterface.fonte_pixo()
	var cadeado := TemaDaInterface.icone("lock_closed", 92, TINTA)
	cadeado.position = Vector2(142, 104)
	cadeado.size = Vector2(92, 92)
	_simples.add_child(cadeado)
	var conquista := BancoDeDados.conquista(dados.conquista) if dados.conquista != &"" else Salvamento.conquista_da_recompensa("personagem", dados.id)
	if conquista:
		_texto(_simples, conquista.nome.to_upper(), Rect2(34, 210, 312, 34), pixo, 26, 16)
		_texto(_simples, conquista.descricao, Rect2(34, 248, 312, 66), marcador, 18, 13, 3)
		var valor := Salvamento.valor_da_conquista(conquista)
		var fundo := ColorRect.new()
		fundo.position = Vector2(34, 326)
		fundo.size = Vector2(308, 16)
		fundo.color = Color(TINTA, 0.18)
		_simples.add_child(fundo)
		var cheio := ColorRect.new()
		cheio.position = fundo.position
		cheio.size = Vector2(308.0 * clampf(valor / maxf(conquista.meta, 1.0), 0.0, 1.0), 16)
		cheio.color = TINTA
		_simples.add_child(cheio)
		_texto(_simples, "%s de %s" % [FuncoesAuxiliares.formatar_numero(int(valor)), FuncoesAuxiliares.formatar_numero(int(conquista.meta))], Rect2(34, 346, 308, 26), marcador, 18, 13)
	if dados.preco > 0:
		var falta := dados.preco - Salvamento.latinhas()
		_texto(_simples, "ou compre:" if falta <= 0 else "ou junte mais %s latinhas:" % FuncoesAuxiliares.formatar_numero(falta), Rect2(34, 400, 312, 26), marcador, 18, 13)
		botao_comprar = TemaDaInterface.botao(FuncoesAuxiliares.formatar_numero(dados.preco), pedir_compra, 24)
		botao_comprar.focus_mode = Control.FOCUS_NONE
		TemaDaInterface.com_latinha(botao_comprar)
		TemaDaInterface.pintar_principal(botao_comprar, falta <= 0)
		botao_comprar.disabled = falta > 0
		botao_comprar.position = Vector2(34, 432)
		_simples.add_child(botao_comprar)


## Dois toques para gastar: o primeiro pergunta no próprio botão.
func pedir_compra() -> void:
	if botao_comprar == null or botao_comprar.disabled:
		Audio.tocar("erro", -4.0)
		return
	if not _certeza:
		_certeza = true
		botao_comprar.text = "GASTAR %s?" % FuncoesAuxiliares.formatar_numero(dados.preco)
		Audio.tocar("clique", -6.0)
		return
	comprar.emit(dados)


## Cinco eixos (0–1) a partir dos atributos do personagem, para as barras de comparação.
static func eixos(d: DadosDoPersonagem) -> Array:
	var a := d.atributos
	var v := func(chave: String) -> float: return float(a.get(chave, 0.0))
	return [
		clampf(0.5 + v.call("velocidade_maxima") * 2.0 + v.call("aceleracao"), 0.1, 1.0),
		clampf(0.5 + v.call("vida_maxima") / 80.0 + v.call("reducao_dano") * 2.0, 0.1, 1.0),
		clampf(0.5 + v.call("manuseio") * 2.5 + v.call("mult_dano") * 1.5, 0.1, 1.0),
		clampf(0.5 + v.call("dano_a_pe") * 1.2 + v.call("chance_critico") * 2.0, 0.1, 1.0),
		clampf(0.5 + v.call("raio_coleta") * 0.4 + v.call("chance_drop_extra") * 2.0, 0.1, 1.0),
	]
