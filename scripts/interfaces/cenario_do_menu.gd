class_name CenarioDoMenu
extends ConstrutorDeCenario
## Cenário 3D do menu principal: uma LOJA DE SKATE de bairro, à noite, vista por dentro.
## Cada opção do menu é um objeto da loja (o menu é diegético):
##   porta de vidro → JOGAR (lá fora: a rua, o poste e zumbis passando) · o seu skatista → CONTINUAR
##   parede de shapes → GARAGEM · cortiça com fotos e recortes → CONQUISTAS
##   balcão com a caixa registradora → OFICINA · TV de tubo → CONFIGURAÇÕES
##   caderno de recordes no balcão → ESTATÍSTICAS
## A câmera fica na visão geral (o skatista sempre no quadro); o objeto em foco acende o contorno
## e faz a câmera virar um pouco para ele. Clicar no objeto entra (sinal ponto_clicado).
##
## Seleção de skatista: a câmera sai pela porta e se vira para a calçada, onde os cinco
## skatistas ficam lado a lado sob o poste, na frente da vitrine. A câmera desliza até o
## escolhido, que dá um passo à frente e manda uma manobra; os bloqueados são silhuetas de xerox.

signal ponto_clicado(nome: String)

const POSICOES_SELECAO := [-3.2, -1.6, 0.0, 1.6, 3.2]
const Z_CALCADA := -7.2
## Visão geral da loja: [posição da câmera, para onde olha].
const VISAO_GERAL := [Vector3(0.2, 1.75, 4.4), Vector3(-1.2, 1.35, -3.0)]
## Quanto a câmera pode virar (graus) para o objeto em foco sem perder o skatista do quadro.
const VIRADA_MAXIMA := 25.0
## Onde flutua o nome de cada objeto, longe das placas que o objeto já tem (MURAL DA FAMA, SHAPES...).
const POSICAO_DO_ROTULO := {
	"jogar": Vector3(0, 2.3, -4.8),
	"continuar": Vector3(-1.4, 0.32, 0.1),
	"configuracoes": Vector3(2.8, 2.05, 0.6),
	"estatisticas": Vector3(4.1, 1.55, 0.6),
	"oficina": Vector3(3.4, 2.0, 0.6),
}

var _personagem: ModeloHumanoide
var _skate: Node3D
var _suporte: Node3D
var _zumbis: Array = []
var _camera: Camera3D
var _tempo := 0.0
var _selecao := false
var _mistura_selecao := 0.0
var _giro := 20.0
var _dados_atuais: DadosDoPersonagem
var _comemorando := 0.0
var _ponto := ""
var _pos_camera := Vector3.ZERO
var _olhar_camera := Vector3.ZERO
var _destaques: Dictionary = {}
var _rotulos: Dictionary = {}
var _sob_mouse := ""
var _desligados: Array = []
var _mouse_mexeu_em := -10.0
var _neon: Array = []
var _tubos: Array = []
var _tela_tv: StandardMaterial3D
# Seleção (lá fora).
var _fila: Dictionary = {}
var _foco_selecao := ""
var _x_camera_selecao := 0.0


func _construir() -> void:
	var clima := get_parent().get_node_or_null("Ambiente") as SistemaDeClima
	if clima:
		clima.hora_fixa = 0.6  # noite
		clima.configurar(BancoDeDados.fase(0), "limpo")
	limites = Rect2(-30, -30, 60, 60)
	_montar_loja()
	_montar_rua()
	_montar_pontos_clicaveis()
	_suporte = Node3D.new()
	_suporte.name = "Personagem"
	_suporte.position = Vector3(-1.4, 0, -0.6)
	add_child(_suporte)
	_criar_zumbis()
	_camera = Camera3D.new()
	_camera.name = "Camera"
	_camera.fov = 58.0
	_camera.far = 300.0
	add_child(_camera)
	_camera.make_current()
	_pos_camera = VISAO_GERAL[0]
	_olhar_camera = VISAO_GERAL[1]
	mostrar_personagem(Salvamento.personagem_selecionado())


# --- Loja -----------------------------------------------------------------------------------------------
func _montar_loja() -> void:
	var madeira := Color(0.45, 0.3, 0.2)
	var parede := Color(0.2, 0.22, 0.26)
	# Piso quadriculado, teto e paredes (a do fundo tem a porta e a vitrine).
	var anterior := _mat(MAT_AZULEJO)
	for ix in 12:
		for iz in 10:
			var cor := Color(0.5, 0.48, 0.45) if (ix + iz) % 2 == 0 else Color(0.11, 0.11, 0.12)
			malha.quad(Vector3(-6 + ix, 0, -5 + iz), Vector3(-5 + ix, 0, -5 + iz), Vector3(-5 + ix, 0, -4 + iz), Vector3(-6 + ix, 0, -4 + iz), cor, Vector3.UP)
	malha.material = anterior
	colisao_caixa(Vector3(0, -0.5, 0), Vector3(12, 1, 10))
	bloco(Vector3(0, 3.75, 0), Vector3(12.4, 0.3, 10.4), Color(0.16, 0.16, 0.18), 0.0, Color(0, 0, 0, 0), false, MAT_LISO)
	bloco(Vector3(-6.1, 1.8, 0), Vector3(0.2, 3.6, 10), parede, 0.0, Color(0, 0, 0, 0), true, MAT_TIJOLO)
	bloco(Vector3(6.1, 1.8, 0), Vector3(0.2, 3.6, 10), parede.lightened(0.05), 0.0, Color(0, 0, 0, 0), true, MAT_REBOCO)
	bloco(Vector3(0, 1.8, 5.1), Vector3(12.4, 3.6, 0.2), parede, 0.0, Color(0, 0, 0, 0), true, MAT_TIJOLO)
	# Parede do fundo: mureta + vitrine à esquerda, porta no meio, parede cheia à direita.
	bloco(Vector3(-3.4, 0.45, -5.1), Vector3(5.4, 0.9, 0.25), parede, 0.0, Color(0, 0, 0, 0), true, MAT_TIJOLO)
	bloco(Vector3(-3.4, 3.25, -5.1), Vector3(5.4, 0.7, 0.25), parede, 0.0, Color(0, 0, 0, 0), true, MAT_TIJOLO)
	bloco(Vector3(3.5, 1.8, -5.1), Vector3(5.2, 3.6, 0.25), parede, 0.0, Color(0, 0, 0, 0), true, MAT_TIJOLO)
	bloco(Vector3(0, 3.15, -5.1), Vector3(1.8, 0.9, 0.25), parede, 0.0, Color(0, 0, 0, 0), true, MAT_TIJOLO)
	for x: float in [-6.0, -0.9, 0.9]:
		bloco(Vector3(x, 1.35, -5.1), Vector3(0.12, 2.7, 0.3), COR_METAL.darkened(0.3), 0.0, Color(0, 0, 0, 0), false, MAT_LISO)
	malha.viga(Vector3(-6.0, 2.85, -5.08), Vector3(-0.9, 2.85, -5.08), Vector2(0.1, 0.1), COR_METAL.darkened(0.3))
	# Vidros (porta e vitrine): leves, com reflexo.
	var vidro := MeshInstance3D.new()
	var placas := MalhaLowPoly.new()
	placas.caixa(Vector3(-3.45, 1.875, -5.1), Vector3(5.1, 1.95, 0.03), Color.WHITE)
	placas.caixa(Vector3(0, 1.35, -5.1), Vector3(1.7, 2.6, 0.03), Color.WHITE)
	vidro.mesh = placas.construir()
	vidro.material_override = Materiais.translucido(Color(0.55, 0.75, 0.95, 0.08), false)
	vidro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(vidro)
	_letreiro(Vector3(-3.4, 2.55, -4.96), 0.0, "ABERTO ATÉ O FIM DO MUNDO", Color(0.3, 1.0, 0.6), 0.0016)
	# Neon de dentro, em cima da porta ("volte sempre"; sair do jogo fica no menu do Esc).
	_neon.append(_letreiro(Vector3(0, 3.1, -4.9), 0.0, "VOLTE SEMPRE", Constantes.COR_ROSA, 0.004))
	_destaque("jogar", Vector3(0, 1.35, -4.95), Vector3(1.9, 2.7, 0.05))
	# CONTINUAR = o seu skatista, parado na loja com o skate (ver _suporte).
	_destaque("continuar", Vector3(-1.4, 0.98, -0.95), Vector3(1.3, 1.95, 0.05))

	_parede_de_shapes()

	# Cortiça (fundo, à direita da porta) com fotos, recortes e tachinhas.
	bloco(Vector3(3.8, 1.75, -4.93), Vector3(3.4, 1.9, 0.08), Color(0.7, 0.5, 0.3), 0.0, Color(0, 0, 0, 0), false, MAT_MADEIRA)
	var papeis := [Constantes.COR_PAPEL, Color(0.95, 0.9, 0.5), Color(0.9, 0.6, 0.7), Color(0.6, 0.8, 0.9)]
	for i in 16:
		var p := Vector3(rng.randf_range(2.35, 5.25), rng.randf_range(1.05, 2.45), -4.88)
		malha.caixa(p, Vector3(rng.randf_range(0.3, 0.5), rng.randf_range(0.3, 0.45), 0.01), papeis[i % 4], Vector3(0, 0, rng.randf_range(-12, 12)))
		malha.caixa(p + Vector3(0, 0.15, 0.01), Vector3(0.04, 0.04, 0.02), CORES_GRAFITE[i % CORES_GRAFITE.size()])
	placa(Vector3(3.8, 2.95, -4.9), 0.0, "CONQUISTAS", Color(0.1, 0.1, 0.12), Constantes.COR_PAPEL, 2.6)
	_destaque("conquistas", Vector3(3.8, 1.75, -4.86), Vector3(3.5, 2.0, 0.05))

	# Balcão (direita) com caixa registradora, caderno de recordes e a TV de tubo.
	bloco(Vector3(3.9, 0.5, 0.5), Vector3(4.0, 1.0, 1.0), madeira, 0.0, madeira.lightened(0.15), true, MAT_MADEIRA)
	malha.caixa(Vector3(3.9, 1.02, 0.5), Vector3(4.1, 0.05, 1.1), Color(0.2, 0.18, 0.17))
	malha.caixa(Vector3(4.2, 1.25, 0.45), Vector3(0.6, 0.4, 0.5), Color(0.3, 0.3, 0.32))
	malha.caixa(Vector3(4.2, 1.5, 0.3), Vector3(0.5, 0.18, 0.08), Color(0.12, 0.3, 0.15))
	# Frente do balcão: adesivos colados (sem placa; o nome aparece quando o balcão está em foco).
	for i in 7:
		var adesivo := Vector3(2.3 + i * 0.52 + rng.randf_range(-0.1, 0.1), rng.randf_range(0.3, 0.8), 1.005)
		malha.caixa(adesivo, Vector3(rng.randf_range(0.18, 0.34), rng.randf_range(0.12, 0.24), 0.01),
			CORES_GRAFITE[i % CORES_GRAFITE.size()].darkened(0.15), Vector3(0, 0, rng.randf_range(-14, 14)))
	_destaque("oficina", Vector3(3.9, 0.95, 0.5), Vector3(4.1, 1.95, 1.1))
	# Ferramentas penduradas atrás do balcão.
	malha.caixa(Vector3(5.97, 2.0, 0.3), Vector3(0.04, 1.2, 3.0), Color(0.55, 0.45, 0.32))
	for i in 5:
		var base := Vector3(5.93, 2.4, -0.8 + i * 0.5)
		malha.viga(base, base + Vector3(0, -0.6 - 0.1 * (i % 2), 0), Vector2(0.05, 0.05), COR_METAL.darkened(0.1 * i))
	# Caderno de recordes aberto.
	malha.caixa(Vector3(5.0, 1.06, 0.55), Vector3(0.6, 0.03, 0.42), Constantes.COR_PAPEL, Vector3(0, -15, 0))
	malha.caixa(Vector3(5.0, 1.08, 0.55), Vector3(0.02, 0.01, 0.42), Color(0.2, 0.2, 0.2), Vector3(0, -15, 0))
	_destaque("estatisticas", Vector3(5.0, 1.1, 0.55), Vector3(0.7, 0.12, 0.55))
	# TV de tubo com antena e chiado.
	malha.caixa(Vector3(2.3, 1.42, 0.45), Vector3(0.8, 0.7, 0.65), Color(0.18, 0.17, 0.16))
	malha.viga(Vector3(2.2, 1.77, 0.4), Vector3(1.95, 2.25, 0.35), Vector2(0.02, 0.02), COR_METAL)
	malha.viga(Vector3(2.4, 1.77, 0.4), Vector3(2.7, 2.2, 0.35), Vector2(0.02, 0.02), COR_METAL)
	var tela := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.58, 0.46)
	tela.mesh = quad
	_tela_tv = StandardMaterial3D.new()
	_tela_tv.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tela_tv.albedo_color = Color(0.55, 0.75, 0.9)
	tela.material_override = _tela_tv
	tela.position = Vector3(2.3, 1.44, 0.785)
	add_child(tela)
	_letreiro(Vector3(2.3, 1.44, 0.795), 0.0, "AJUSTES", Color(0.05, 0.1, 0.15), 0.0011, false)
	_destaque("configuracoes", Vector3(2.3, 1.45, 0.5), Vector3(0.9, 0.8, 0.75))
	add_child(_luz_fixa(Vector3(2.3, 1.45, 1.2), Color(0.55, 0.75, 0.9), 2.5, 0.8))

	# Meio da loja: mini funbox, banco e o skatista escolhido de bobeira.
	funbox(Vector3(-2.6, 0, 2.2), 90.0, 2.0, 2.4, 0.4, Constantes.COR_ROSA)
	banco(Vector3(1.2, 0, 3.6), 0.0, 2.2, Color(0.35, 0.3, 0.28))
	pneus(Vector3(-4.8, 0, 3.8), 2)
	grafite(Vector3(-5.95, 1.0, 2.5), 90.0, "BODE", 90, CORES_GRAFITE[0])
	grafite(Vector3(0.0, 2.4, 4.98), 180.0, "", 120)
	# Luzes: tubos fluorescentes (um pisca) e o brilho do neon.
	for p: Vector3 in [Vector3(-3, 3.55, -1.5), Vector3(3, 3.55, -1.5), Vector3(-3, 3.55, 2.5), Vector3(3, 3.55, 2.5)]:
		var tubo := MalhaLowPoly.new()
		tubo.caixa(p, Vector3(1.6, 0.08, 0.16), Color.WHITE)
		var tubo_mi := MeshInstance3D.new()
		tubo_mi.mesh = tubo.construir(Materiais.brilhante(Color(0.85, 0.95, 1.0), 2.5))
		tubo_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(tubo_mi)
		var l := _luz_fixa(p - Vector3(0, 0.4, 0), Color(0.85, 0.92, 1.0), 6.5, 0.9)
		add_child(l)
		_tubos.append([tubo_mi, l])
	add_child(_luz_fixa(Vector3(0, 2.7, -4.2), Constantes.COR_ROSA, 5.0, 1.4))


func _luz_fixa(posicao: Vector3, cor: Color, alcance: float, energia: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = posicao
	l.light_color = cor
	l.omni_range = alcance
	l.light_energy = energia
	return l


func _letreiro(posicao: Vector3, rotacao_y: float, texto: String, cor: Color, tamanho: float, brilha := true) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.font = TemaDaInterface.fonte_pixo()
	r.font_size = 96
	r.pixel_size = tamanho
	r.modulate = Color(cor.r * 1.6, cor.g * 1.6, cor.b * 1.6) if brilha else cor
	r.outline_size = 0
	r.double_sided = false
	r.shaded = false
	r.rotation = Vector3(0, deg_to_rad(rotacao_y), 0)
	r.position = posicao
	add_child(r)
	return r


## Parede de shapes (esquerda): painel perfurado com moldura de madeira, trilho de spots, decks
## com bico e rabeta arredondados e estampas, alguns montados (trucks e rodas), etiquetas de preço
## penduradas e uma prateleira embaixo com rodas, caixas de truck e rolos de lixa.
func _parede_de_shapes() -> void:
	var x_parede := -5.98
	var centro_z := -1.7
	# Painel perfurado e moldura.
	malha.caixa(Vector3(x_parede, 1.95, centro_z), Vector3(0.03, 2.3, 4.6), Color(0.36, 0.3, 0.24))
	for iy in 9:
		for iz in 18:
			malha.caixa(Vector3(x_parede + 0.016, 0.95 + iy * 0.25, centro_z - 2.12 + iz * 0.25), Vector3(0.004, 0.035, 0.035), Color(0.12, 0.1, 0.09))
	for borda: Array in [[Vector3(0, 1.15, 0), Vector3(0.06, 0.08, 4.72)], [Vector3(0, -1.15, 0), Vector3(0.06, 0.08, 4.72)],
			[Vector3(0, 0, 2.32), Vector3(0.06, 2.38, 0.08)], [Vector3(0, 0, -2.32), Vector3(0.06, 2.38, 0.08)]]:
		malha.caixa(Vector3(x_parede + 0.02, 1.95, centro_z) + (borda[0] as Vector3), borda[1], Color(0.5, 0.34, 0.2))
	# Trilho de spots em cima, com a luz batendo na parede.
	malha.caixa(Vector3(-5.55, 3.56, centro_z), Vector3(0.08, 0.06, 4.4), Color(0.08, 0.08, 0.09))
	for i in 4:
		var spot := Vector3(-5.5, 3.47, centro_z - 1.65 + i * 1.1)
		malha.caixa(spot, Vector3(0.14, 0.16, 0.14), Color(0.1, 0.1, 0.11), Vector3(0, 0, -35))
		_malha_brilho(Color(1.0, 0.9, 0.7), 2.2).caixa(spot + Vector3(0.06, -0.07, 0), Vector3(0.05, 0.03, 0.1), Color.WHITE)
	var luz_parede := SpotLight3D.new()
	luz_parede.position = Vector3(-4.6, 3.35, centro_z)
	luz_parede.light_color = Color(1.0, 0.88, 0.7)
	luz_parede.light_energy = 2.4
	luz_parede.spot_range = 5.0
	luz_parede.spot_angle = 55.0
	add_child(luz_parede)
	luz_parede.look_at(Vector3(x_parede, 1.9, centro_z), Vector3.UP)
	# Decks pendurados (a face da estampa para dentro da loja).
	var cores := [Color(0.95, 0.3, 0.55), Color(0.2, 0.8, 0.9), Color(0.98, 0.82, 0.2), Color(0.5, 0.9, 0.3),
		Color(1.0, 0.5, 0.2), Color(0.62, 0.42, 0.95), Color(0.9, 0.9, 0.88), Color(0.15, 0.15, 0.16)]
	for i in 8:
		var coluna := i % 4
		var linha := i / 4
		var centro := Vector3(x_parede + 0.07, 2.42 - linha * 1.02, centro_z - 1.65 + coluna * 1.1)
		var cor: Color = cores[i]
		var cor2: Color = (cores[(i + 3) % cores.size()] as Color).lightened(0.15)
		_deck_pendurado(centro, cor, cor2, i)
		# Gancho e etiqueta de preço.
		malha.viga(centro + Vector3(-0.06, 0.47, 0), centro + Vector3(0.1, 0.47, 0), Vector2(0.02, 0.02), COR_METAL)
		var etiqueta := centro + Vector3(0.06, 0.36, 0.17)
		malha.caixa(etiqueta, Vector3(0.01, 0.1, 0.07), Constantes.COR_PAPEL, Vector3(rng.randf_range(-10, 10), 0, 0))
		malha.caixa(etiqueta + Vector3(0.006, 0.02, 0), Vector3(0.004, 0.02, 0.05), Constantes.COR_VERMELHO)
	# Prateleira com rodas, caixas de truck e lixa.
	malha.caixa(Vector3(-5.82, 0.62, centro_z), Vector3(0.36, 0.05, 4.4), Color(0.45, 0.32, 0.2))
	for i in 3:
		malha.viga(Vector3(-5.98, 0.55, centro_z - 2.0 + i * 2.0), Vector3(-5.66, 0.6, centro_z - 2.0 + i * 2.0), Vector2(0.03, 0.03), COR_METAL)
	for i in 10:
		var z := centro_z - 2.0 + i * 0.42
		match i % 3:
			0:
				for k in 4:
					malha.caixa(Vector3(-5.78 + (k % 2) * 0.12, 0.69 + (k / 2) * 0.1, z), Vector3(0.09, 0.09, 0.05), CORES_GRAFITE[(i + k) % CORES_GRAFITE.size()])
			1:
				malha.caixa(Vector3(-5.8, 0.75, z), Vector3(0.26, 0.2, 0.3), cores[i % cores.size()].darkened(0.25))
				malha.caixa(Vector3(-5.66, 0.78, z), Vector3(0.01, 0.06, 0.2), Constantes.COR_PAPEL)
			_:
				malha.caixa(Vector3(-5.8, 0.72, z), Vector3(0.2, 0.14, 0.14), Color(0.08, 0.08, 0.08))
	# Placa baixa (o teto fica em 3,6 m) entre a moldura e o trilho de spots.
	malha.caixa(Vector3(-5.93, 3.32, centro_z), Vector3(0.06, 0.4, 2.0), Color(0.1, 0.1, 0.12))
	var nome_da_parede := Label3D.new()
	nome_da_parede.text = "GARAGEM"
	nome_da_parede.font = TemaDaInterface.fonte_titulo()
	nome_da_parede.font_size = 64
	nome_da_parede.outline_size = 0
	nome_da_parede.modulate = Constantes.COR_AMARELO
	nome_da_parede.pixel_size = 0.0055
	nome_da_parede.double_sided = false
	nome_da_parede.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	nome_da_parede.rotation_degrees = Vector3(0, 90, 0)
	nome_da_parede.position = Vector3(-5.895, 3.32, centro_z)
	add_child(nome_da_parede)
	_destaque("garagem", Vector3(-5.85, 1.95, centro_z), Vector3(0.08, 2.4, 4.7))


## Um deck pendurado: corpo, bico e rabeta arredondados (degraus), estampa e, às vezes, montado.
func _deck_pendurado(centro: Vector3, cor: Color, cor2: Color, indice: int) -> void:
	var x := centro.x
	malha.caixa(centro, Vector3(0.035, 0.74, 0.23), cor)
	for ponta: float in [1.0, -1.0]:
		malha.caixa(centro + Vector3(0, ponta * 0.395, 0), Vector3(0.035, 0.05, 0.19), cor)
		malha.caixa(centro + Vector3(0, ponta * 0.43, 0), Vector3(0.035, 0.03, 0.12), cor)
	var face := Vector3(x + 0.02, centro.y, centro.z)
	match indice % 5:
		0:  # faixas
			for k in 3:
				malha.caixa(face + Vector3(0, -0.2 + k * 0.2, 0), Vector3(0.005, 0.07, 0.23), cor2)
		1:  # faixa diagonal
			malha.caixa(face, Vector3(0.005, 0.7, 0.07), cor2, Vector3(28, 0, 0))
		2:  # xadrez
			for k in 6:
				malha.caixa(face + Vector3(0, -0.25 + (k / 2) * 0.25, -0.055 + (k % 2) * 0.11), Vector3(0.005, 0.12, 0.11), cor2 if (k + k / 2) % 2 == 0 else cor)
		3:  # alvo
			malha.caixa(face, Vector3(0.005, 0.22, 0.2), cor2)
			malha.caixa(face + Vector3(0.002, 0, 0), Vector3(0.005, 0.12, 0.11), cor)
			malha.caixa(face + Vector3(0.004, 0, 0), Vector3(0.005, 0.05, 0.05), cor2)
		_:  # chevron
			malha.caixa(face + Vector3(0, 0.05, -0.05), Vector3(0.005, 0.3, 0.05), cor2, Vector3(35, 0, 0))
			malha.caixa(face + Vector3(0, 0.05, 0.05), Vector3(0.005, 0.3, 0.05), cor2, Vector3(-35, 0, 0))
	if indice % 3 == 1:  # montado: trucks e rodas
		for ponta: float in [0.24, -0.24]:
			malha.caixa(Vector3(x + 0.06, centro.y + ponta, centro.z), Vector3(0.07, 0.05, 0.2), COR_METAL)
			for lado: float in [0.11, -0.11]:
				malha.caixa(Vector3(x + 0.09, centro.y + ponta, centro.z + lado), Vector3(0.06, 0.06, 0.04), Color(0.92, 0.88, 0.75))


## Contorno que acende quando o objeto está em foco (teclado ou mouse): arestas brilhando e um
## véu bem leve por dentro.
func _destaque(nome: String, centro: Vector3, tamanho: Vector3) -> void:
	var caixa := MeshInstance3D.new()
	var malha_caixa := BoxMesh.new()
	malha_caixa.size = tamanho + Vector3(0.08, 0.08, 0.08)
	caixa.mesh = malha_caixa
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.95, 0.75, 0.0)
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_FRONT  # só as faces de dentro: uma camada de brilho
	caixa.material_override = material
	caixa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	caixa.position = centro
	add_child(caixa)
	# Arestas (12) da caixa.
	var meia := (tamanho + Vector3(0.1, 0.1, 0.1)) * 0.5
	var arestas := MalhaLowPoly.new()
	var grossura := Vector2(0.025, 0.025)
	for a in 2:
		for b in 2:
			var sa := -1.0 if a == 0 else 1.0
			var sb := -1.0 if b == 0 else 1.0
			arestas.viga(Vector3(-meia.x, sa * meia.y, sb * meia.z), Vector3(meia.x, sa * meia.y, sb * meia.z), grossura, Color.WHITE)
			arestas.viga(Vector3(sa * meia.x, -meia.y, sb * meia.z), Vector3(sa * meia.x, meia.y, sb * meia.z), grossura, Color.WHITE)
			arestas.viga(Vector3(sa * meia.x, sb * meia.y, -meia.z), Vector3(sa * meia.x, sb * meia.y, meia.z), grossura, Color.WHITE)
	var contorno := MeshInstance3D.new()
	var material_contorno := StandardMaterial3D.new()
	material_contorno.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_contorno.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_contorno.albedo_color = Color(Constantes.COR_AMARELO, 0.0)
	contorno.mesh = arestas.construir(material_contorno)
	contorno.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	contorno.position = centro
	add_child(contorno)
	_destaques[nome] = {"material": material, "contorno": material_contorno, "centro": centro, "tamanho": tamanho}


func _montar_pontos_clicaveis() -> void:
	# Garagem e conquistas já têm placa na parede: não ganham nome flutuando.
	var nomes := {"jogar": "JOGAR", "continuar": "CONTINUAR", "garagem": "", "conquistas": "",
		"oficina": "OFICINA", "estatisticas": "RECORDES", "configuracoes": "CONFIGURAÇÕES"}
	for nome in _destaques:
		var info: Dictionary = _destaques[nome]
		var area := Area3D.new()
		area.name = "Clique_" + nome
		area.collision_layer = 1 << 19
		area.collision_mask = 0
		area.input_ray_pickable = true
		var forma := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = (info["tamanho"] as Vector3) + Vector3(0.2, 0.2, 0.3)
		forma.shape = caixa
		area.add_child(forma)
		area.position = info["centro"]
		add_child(area)
		area.mouse_exited.connect(_ao_passar_mouse.bind(nome, false))
		area.input_event.connect(_ao_mouse_na_area.bind(nome))
		var rotulo := Label3D.new()
		rotulo.text = String(nomes.get(nome, nome.to_upper()))
		rotulo.font = TemaDaInterface.fonte_pixo()
		rotulo.font_size = 64
		rotulo.fixed_size = true  # mesmo tamanho na tela, perto ou longe
		rotulo.pixel_size = 0.0008
		rotulo.outline_size = 14
		rotulo.modulate = Constantes.COR_AMARELO
		rotulo.outline_modulate = Constantes.COR_PRETO
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rotulo.no_depth_test = true
		rotulo.position = POSICAO_DO_ROTULO.get(nome, (info["centro"] as Vector3) + Vector3(0, (info["tamanho"] as Vector3).y * 0.5 + 0.25, 0.2))
		rotulo.visible = false
		add_child(rotulo)
		_rotulos[nome] = rotulo


func _ao_passar_mouse(nome: String, dentro: bool) -> void:
	if _selecao or nome in _desligados:
		return
	if dentro:
		_sob_mouse = nome
	elif _sob_mouse == nome:
		_sob_mouse = ""


## Só um movimento de verdade do mouse acende o objeto. Quando a câmera anda (A/D), o Godot repete
## o último movimento para atualizar o picking; esse objeto que passa sob o cursor parado não pode
## roubar o foco do teclado.
func _input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		_mouse_mexeu_em = _tempo


func _ao_mouse_na_area(_camera_evento: Node, evento: InputEvent, _posicao: Vector3, _normal: Vector3, _forma: int, nome: String) -> void:
	if _selecao or nome in _desligados:
		return
	if evento is InputEventMouseMotion:
		if _tempo - _mouse_mexeu_em < 0.15:
			_ao_passar_mouse(nome, true)
	elif evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		ponto_clicado.emit(nome)


## Leva a câmera até um objeto da loja ("" = visão geral). O mouse por cima de um objeto só
## acende o contorno e mostra o nome (mover a câmera com o mouse faria o objeto fugir do cursor).
func focar_ponto(nome: String) -> void:
	_ponto = nome if _destaques.has(nome) else ""
	_sob_mouse = ""


## Liga/desliga um objeto (ex.: CONTINUAR sem corrida salva): desligado não acende nem responde ao clique.
func ativar_ponto(nome: String, ativo: bool) -> void:
	_desligados.erase(nome)
	if not ativo:
		_desligados.append(nome)


## Troca o nome que flutua sobre o objeto em foco (o único texto da loja).
func definir_rotulo(nome: String, texto: String) -> void:
	if _rotulos.has(nome):
		(_rotulos[nome] as Label3D).text = texto


func ponto_em_foco() -> String:
	return _ponto


func ponto_aceso() -> String:
	return _sob_mouse if _sob_mouse != "" else _ponto


# --- Rua (vista pela vitrine e na seleção) --------------------------------------------------------------
func _montar_rua() -> void:
	var calcada := Color(0.5, 0.49, 0.47)
	chao(Rect2(-30, -9.0, 60, 3.8), 0.0, calcada, calcada.darkened(0.08), 2.0, 1.0, true, MAT_CALCADA)
	chao(Rect2(-30, -19.0, 60, 10.0), -0.05, COR_ASFALTO, COR_ASFALTO.lightened(0.05), 5.0, 1.0, true, MAT_ASFALTO)
	chao(Rect2(-30, -22.5, 60, 3.5), 0.0, calcada, calcada.darkened(0.08), 2.0, 1.0, true, MAT_CALCADA)
	for x in range(-28, 30, 6):
		faixa(Vector3(x, 0, -14.0), Vector3(x + 3, 0, -14.0), 0.18, Color(0.9, 0.85, 0.5))
	# Fachada da loja (por fora) com o letreiro grande em neon.
	bloco(Vector3(0, 4.6, -5.3), Vector3(14, 2.0, 0.3), Color(0.12, 0.12, 0.14), 0.0, Color(0, 0, 0, 0), true, MAT_REBOCO)
	_neon.append(_letreiro(Vector3(0, 4.75, -5.47), 180.0, "BODE SKATE SHOP", Constantes.COR_ROSA, 0.0085))
	_letreiro(Vector3(0, 4.05, -5.47), 180.0, "desde o fim do mundo", Constantes.COR_CIANO, 0.0028)
	for x: float in [-6.6, 6.6]:
		bloco(Vector3(x, 2.8, -5.3), Vector3(1.0, 5.6, 0.4), Color(0.22, 0.2, 0.22), 0.0, Color(0, 0, 0, 0), true, MAT_TIJOLO)
	predio(Vector3(-13.5, 0, -1.0), Vector3(12, 9, 8), Color(0.24, 0.22, 0.27), 0.0, 0.15, MAT_TIJOLO)
	predio(Vector3(13.5, 0, -1.0), Vector3(12, 11, 8), Color(0.27, 0.24, 0.22), 0.0, 0.15, MAT_REBOCO)
	predio(Vector3(-8, 0, -27), Vector3(16, 14, 8), Color(0.22, 0.2, 0.25), 0.0, 0.2, MAT_TIJOLO)
	predio(Vector3(10, 0, -27), Vector3(14, 18, 8), Color(0.2, 0.21, 0.24), 0.0, 0.2, MAT_REBOCO)
	# O poste da seleção fica de lado, atrás da fila (o braço se estica sobre os skatistas; não
	# tampa ninguém), e o resto da rua.
	poste_urbano(Vector3(-4.9, 0, -6.4), -90.0, Color(1.0, 0.8, 0.5))
	var cone := SpotLight3D.new()
	cone.position = Vector3(0, 5.0, -7.6)
	cone.rotation_degrees = Vector3(-90, 0, 0)
	cone.light_color = Color(1.0, 0.8, 0.5)
	cone.light_energy = 6.0
	cone.spot_range = 9.0
	cone.spot_angle = 42.0
	cone.shadow_enabled = true
	add_child(cone)
	carro(Vector3(-8.0, 0, -12.5), 95.0, Color(0.35, 0.12, 0.1), true)
	carro(Vector3(9.0, 0, -16.0), -80.0, Color(0.2, 0.3, 0.45), false)
	lixeira(Vector3(4.6, 0, -8.6))
	hidrante(Vector3(-4.6, 0, -8.6))
	for i in 5:
		saco_de_lixo(Vector3(rng.randf_range(-9, -5), 0, rng.randf_range(-8.8, -6.0)))
	grafite(Vector3(-6.62, 1.5, -5.55), 180.0, "", 90)
	grafite(Vector3(-8, 2.5, -22.95), 0.0, "RIP SKATEPARK", 160)


# --- Skatista dentro da loja ---------------------------------------------------------------------------
func mostrar_personagem(id: String) -> void:
	if _selecao:
		focar_skatista(id)
		return
	for filho in _suporte.get_children():
		filho.queue_free()
	var dados := BancoDeDados.personagem(StringName(id))
	if dados == null:
		return
	_skate = ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas())
	_skate.position = Vector3(0.62, 0.42, 0.05)
	_skate.rotation = Vector3(deg_to_rad(-90.0), deg_to_rad(90.0), deg_to_rad(-12.0))
	_suporte.add_child(_skate)
	_personagem = ModeloHumanoide.criar(dados.aparencia_completa())
	_personagem.rotation.y = deg_to_rad(_giro)
	_suporte.add_child(_personagem)
	_personagem.tocar(dados.animacao_parado)
	RostoExpressivo.prender(_personagem)
	_dados_atuais = dados
	_comemorando = 0.0


## Seleção de skatista: sai pela porta e mostra a fila na calçada.
func modo_selecao(ativo: bool) -> void:
	_selecao = ativo
	_sob_mouse = ""
	if ativo:
		_montar_fila()
	else:
		_giro = 20.0
		_desmontar_fila()


func em_selecao() -> bool:
	return _selecao


func girar_personagem(graus: float) -> void:
	if _selecao and _fila.has(_foco_selecao):
		var info: Dictionary = _fila[_foco_selecao]
		info["giro"] = float(info["giro"]) + graus
	else:
		_giro += graus


## Toca a comemoração do personagem uma vez (na seleção: a manobra do escolhido).
func comemorar() -> void:
	if _selecao:
		_manobra_do_escolhido()
		return
	if _personagem == null or _dados_atuais == null:
		return
	var clipe := _dados_atuais.animacao_comemorar
	if not _personagem.tem_animacao(clipe):
		return
	_personagem.tocar(clipe, 0.15, 1.0, true)
	_comemorando = minf(_personagem.duracao(clipe), 2.6)


func atualizar_skate() -> void:
	mostrar_personagem(Salvamento.personagem_selecionado())


# --- Fila da seleção (lá fora, sob o poste) ------------------------------------------------------------
func _montar_fila() -> void:
	_desmontar_fila()
	var lista := BancoDeDados.personagens()
	for i in lista.size():
		var dados := lista[i] as DadosDoPersonagem
		# A câmera olha para a loja: o x do mundo cresce para a esquerda da tela.
		var x: float = -float(POSICOES_SELECAO[i % POSICOES_SELECAO.size()])
		var raiz := Node3D.new()
		raiz.name = "Fila_" + String(dados.id)
		raiz.position = Vector3(x, 0, Z_CALCADA)
		raiz.rotation.y = PI
		add_child(raiz)
		var liberado := Salvamento.personagem_liberado(dados.id)
		var boneco := ModeloHumanoide.criar(dados.aparencia_completa())
		raiz.add_child(boneco)
		boneco.tocar(dados.animacao_parado, 0.0, 0.9 + 0.05 * i)
		var prancha := ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas())
		prancha.position = Vector3(0.55, 0.42, 0.1)
		prancha.rotation = Vector3(deg_to_rad(-90.0), deg_to_rad(90.0), deg_to_rad(-10.0))
		raiz.add_child(prancha)
		if liberado:
			RostoExpressivo.prender(boneco)
		else:
			_xerox(boneco)
			_xerox(prancha)
		_fila[String(dados.id)] = {"raiz": raiz, "rig": boneco, "prancha": prancha, "x": x, "dados": dados,
			"liberado": liberado, "giro": 0.0, "passo": 0.0, "manobra": 0.0}
	_foco_selecao = ""


func _desmontar_fila() -> void:
	for id in _fila:
		(_fila[id]["raiz"] as Node3D).queue_free()
	_fila.clear()
	_foco_selecao = ""


## Bloqueado: silhueta preta granulada, como cópia de xerox estourada.
func _xerox(no: Node) -> void:
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/silhueta_xerox.gdshader")
	for filho in no.find_children("*", "GeometryInstance3D", true, false):
		(filho as GeometryInstance3D).material_override = material


func focar_skatista(id: String) -> void:
	if not _fila.has(id) or _foco_selecao == id:
		return
	_foco_selecao = id
	_manobra_do_escolhido()


## O escolhido dá um passo à frente, pula e o shape gira embaixo dele (kickflip).
func _manobra_do_escolhido() -> void:
	if not _fila.has(_foco_selecao):
		return
	var info: Dictionary = _fila[_foco_selecao]
	info["manobra"] = 1.0
	var rig: ModeloHumanoide = info["rig"]
	var dados: DadosDoPersonagem = info["dados"]
	if not info["liberado"]:
		rig.tocar(&"negar" if rig.tem_animacao(&"negar") else dados.animacao_parado, 0.15, 1.0, true)
		return
	var clipe := dados.animacao_comemorar if rig.tem_animacao(dados.animacao_comemorar) else &"salto_ar"
	rig.tocar(clipe, 0.12, 1.0, true)
	var prancha: Node3D = info["prancha"]
	var tween := prancha.create_tween()
	tween.tween_property(prancha, "position", Vector3(0.0, 0.05, 0.35), 0.18)
	tween.parallel().tween_property(prancha, "rotation", Vector3(0, deg_to_rad(90.0), 0), 0.18)
	tween.tween_property(prancha, "position:y", 0.9, 0.18).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(prancha, "rotation:z", TAU, 0.36)
	tween.tween_property(prancha, "position:y", 0.05, 0.18).set_ease(Tween.EASE_IN)
	tween.tween_interval(0.8)
	tween.tween_property(prancha, "position", Vector3(0.55, 0.42, 0.1), 0.25)
	tween.parallel().tween_property(prancha, "rotation", Vector3(deg_to_rad(-90.0), deg_to_rad(90.0), deg_to_rad(-10.0)), 0.25)
	Audio.tocar("ollie", -8.0)


func skatista_em_foco() -> String:
	return _foco_selecao


# --- Zumbis na rua -----------------------------------------------------------------------------------
func _criar_zumbis() -> void:
	var tipos := ["comum", "comum", "tanque", "corredor", "cuspidor"]
	for i in tipos.size():
		var dados := BancoDeDados.inimigo(StringName(tipos[i]))
		if dados == null:
			continue
		var zumbi := ModeloHumanoide.criar(AparenciaDeZumbis.gerar(dados, false, i))
		add_child(zumbi)
		var z := -12.0 - (i % 3) * 2.2
		var x := -22.0 + i * 9.0
		var sentido := 1.0 if i % 2 == 0 else -1.0
		zumbi.position = Vector3(x, 0, z)
		zumbi.rotation.y = atan2(sentido, 0.0)
		zumbi.tocar(AparenciaDeZumbis.clipe_andar(dados), 0.0, 0.5 + i * 0.07)
		_zumbis.append({"rig": zumbi, "velocidade": (0.45 + i * 0.06) * sentido})


func _process(delta: float) -> void:
	_tempo += delta
	_mistura_selecao = move_toward(_mistura_selecao, 1.0 if _selecao else 0.0, delta * 0.9)
	_atualizar_camera(delta)
	_atualizar_destaques(delta)
	_atualizar_fila(delta)
	if _personagem:
		_personagem.rotation.y = lerp_angle(_personagem.rotation.y, deg_to_rad(_giro), 1.0 - exp(-10.0 * delta))
	if _comemorando > 0.0:
		_comemorando -= delta
		if _comemorando <= 0.0 and _personagem and _dados_atuais:
			_personagem.tocar(_dados_atuais.animacao_parado, 0.3)
	for z in _zumbis:
		var raiz: Node3D = z["rig"]
		raiz.position.x += float(z["velocidade"]) * delta
		if raiz.position.x > 26.0:
			raiz.position.x = -26.0
		elif raiz.position.x < -26.0:
			raiz.position.x = 26.0
	# Tubo fluorescente que falha, neon tremendo e o chiado da TV.
	if _tubos.size() > 1:
		var falha := sin(_tempo * 23.0) > 0.92 or fmod(_tempo, 7.3) < 0.12
		(_tubos[1][0] as MeshInstance3D).visible = not falha
		(_tubos[1][1] as OmniLight3D).visible = not falha
	for n in _neon:
		(n as Label3D).modulate.a = 0.85 + 0.15 * sin(_tempo * 31.0) * sin(_tempo * 3.1)
	if _tela_tv:
		_tela_tv.albedo_color = Color(0.45, 0.62, 0.8) * randf_range(0.6, 1.0)


func _atualizar_camera(delta: float) -> void:
	if _camera == null:
		return
	var ponto := alvo_da_camera(ponto_em_foco())
	var balanco := Vector3(sin(_tempo * 0.21) * 0.08, sin(_tempo * 0.17) * 0.05, 0)
	var dentro_pos: Vector3 = (ponto[0] as Vector3) + balanco
	var dentro_olhar: Vector3 = ponto[1]
	_pos_camera = _pos_camera.lerp(dentro_pos, 1.0 - exp(-3.2 * delta))
	_olhar_camera = _olhar_camera.lerp(dentro_olhar, 1.0 - exp(-3.2 * delta))
	var m := smoothstep(0.0, 1.0, _mistura_selecao)
	if m <= 0.001:
		_camera.position = _pos_camera
		_camera.look_at(_olhar_camera, Vector3.UP)
		return
	# Saindo pela porta: até a porta olhando para fora; depois vira para a calçada.
	if _fila.has(_foco_selecao):
		_x_camera_selecao = lerpf(_x_camera_selecao, float(_fila[_foco_selecao]["x"]), 1.0 - exp(-4.0 * delta))
	# O escolhido fica à esquerda do centro (a ficha ocupa a direita da tela).
	var fora_pos := Vector3(_x_camera_selecao * 0.7 - 0.6, 1.7, Z_CALCADA - 5.6)
	var fora_olhar := Vector3(_x_camera_selecao - 1.5, 1.05, Z_CALCADA)
	var porta_pos := Vector3(0, 1.65, -3.6)
	var porta_olhar := Vector3(0, 1.4, -12.0)
	var pos: Vector3
	var olhar: Vector3
	if m < 0.5:
		var t := m * 2.0
		pos = _pos_camera.lerp(porta_pos, t)
		olhar = _olhar_camera.lerp(porta_olhar, t)
	else:
		var t := (m - 0.5) * 2.0
		pos = porta_pos.lerp(fora_pos, t) + Vector3(sin(t * PI) * 2.2, 0, 0)
		olhar = porta_olhar.lerp(fora_olhar, smoothstep(0.0, 1.0, t))
	_camera.position = pos
	if pos.distance_to(olhar) > 0.01:
		_camera.look_at(olhar, Vector3.UP)


## Visão geral; com um objeto em foco a câmera vira até VIRADA_MAXIMA graus para ele e chega
## meio metro mais perto (o skatista continua no quadro). Devolve [posição, para onde olha].
func alvo_da_camera(nome: String) -> Array:
	var pos: Vector3 = VISAO_GERAL[0]
	var olhar: Vector3 = VISAO_GERAL[1]
	if nome == "" or not _destaques.has(nome):
		return [pos, olhar]
	var centro: Vector3 = _destaques[nome]["centro"]
	var base := olhar - pos
	var para := centro - pos
	var giro_base := atan2(base.x, -base.z)
	var giro_objeto := atan2(para.x, -para.z)
	var giro := clampf(giro_objeto, giro_base - deg_to_rad(VIRADA_MAXIMA), giro_base + deg_to_rad(VIRADA_MAXIMA))
	var distancia := Vector2(base.x, base.z).length()
	var novo_olhar := pos + Vector3(sin(giro), 0, -cos(giro)) * distancia
	novo_olhar.y = lerpf(olhar.y, centro.y, 0.35)
	var aproximar := Vector3(sin(giro), 0, -cos(giro)) * 0.5
	return [pos + aproximar, novo_olhar]


func _atualizar_destaques(delta: float) -> void:
	var foco := "" if _selecao else ponto_aceso()
	for nome in _destaques:
		var material: StandardMaterial3D = _destaques[nome]["material"]
		var alvo := 0.0
		if nome == foco:
			alvo = 0.025 + 0.015 * sin(_tempo * 6.0)
		material.albedo_color.a = move_toward(material.albedo_color.a, alvo, delta * 1.2)
		var contorno: StandardMaterial3D = _destaques[nome]["contorno"]
		contorno.albedo_color.a = move_toward(contorno.albedo_color.a, (0.75 + 0.25 * sin(_tempo * 6.0)) if nome == foco else 0.0, delta * 4.0)
	for nome in _rotulos:
		(_rotulos[nome] as Label3D).visible = nome == foco and foco != ""


func _atualizar_fila(delta: float) -> void:
	for id in _fila:
		var info: Dictionary = _fila[id]
		var raiz: Node3D = info["raiz"]
		var focado: bool = id == _foco_selecao
		info["passo"] = move_toward(float(info["passo"]), 1.0 if focado else 0.0, delta * 3.0)
		raiz.position = Vector3(float(info["x"]), 0, Z_CALCADA - 0.7 * smoothstep(0.0, 1.0, float(info["passo"])))
		var giro_alvo := PI + deg_to_rad(float(info["giro"])) if focado else PI
		if focado and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			info["giro"] = lerpf(float(info["giro"]), 0.0, 1.0 - exp(-1.5 * delta))
		raiz.rotation.y = lerp_angle(raiz.rotation.y, giro_alvo, 1.0 - exp(-8.0 * delta))
		if float(info["manobra"]) > 0.0:
			info["manobra"] = float(info["manobra"]) - delta * 0.6
			if float(info["manobra"]) <= 0.0:
				(info["rig"] as ModeloHumanoide).tocar((info["dados"] as DadosDoPersonagem).animacao_parado, 0.3)
		# Quem pula: o corpo sobe junto com o shape.
		var prancha: Node3D = info["prancha"]
		var pulando: bool = focado and info["liberado"] and float(info["manobra"]) > 0.0
		var subida := maxf(prancha.position.y - 0.45, 0.0) * 0.8 if pulando else 0.0
		(info["rig"] as Node3D).position.y = subida
