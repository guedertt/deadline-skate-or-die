class_name CenarioDoMenu
extends ConstrutorDeCenario
## Cenário 3D do menu principal: uma LOJA DE SKATE de bairro, à noite, vista por dentro.
## Cada opção do menu é um objeto da loja (o menu é diegético), da esquerda para a direita:
##   parede de shapes → GARAGEM · o seu skatista → CONTINUAR · porta de vidro → JOGAR (lá fora: a rua e
##   zumbis passando) · cortiça com fotos → CONQUISTAS · TV nos engradados → CONFIGURAÇÕES ·
##   fliperama → RECORDES (o placar é o ranking de verdade) · bancada → OFICINA
## O balcão é só cenário: a caixa registradora mostra as latinhas do jogador.
##
## A loja MUDA com a história: `estado` é o da fase mais avançada já vencida (DadosDaLoja, dados/loja), as
## coisas que cada fase deixou estão em MudancasDaLoja e quem mora ali (a turma e o Seu Zé), em TurmaDaLoja.
## No último estado a parede da vitrine caiu e a cidade amanhece do outro lado.
##
## O objeto escolhido não tem moldura: recebe um foco de luz, SE MEXE (`_mexer`) e o resto da loja
## escurece. A câmera chega um pouco mais perto dele em 0,35 s. O nome aparece numa plaquinha de
## madeira do MenuPrincipal, na posição de `lugar_da_plaquinha`.
##
## Seleção de skatista: a câmera sai pela porta e se vira para a calçada (FilaDeSkatistas).

signal ponto_clicado(nome: String)
## O mouse andou de verdade até outro objeto.
signal ponto_apontado(nome: String)

## Visão geral da loja: [posição da câmera, para onde olha].
const VISAO_GERAL := [Vector3(-0.1, 1.8, 4.9), Vector3(-0.12, 1.32, -3.0)]
const TEMPO_DA_CAMERA := 0.35
## Parte do ângulo até o objeto que a câmera vira, e quantos metros ela avança para ele.
const VIRADA := 0.42
const APROXIMACAO := 0.85
## Quanto o resto da loja escurece com um objeto escolhido.
const ESCURECER := 0.35
## O mouse só rouba a escolha depois de andar isto (pixels da base 1280×720).
const FOLGA_DO_MOUSE := 6.0

var fila: FilaDeSkatistas

var _personagem: ModeloHumanoide
var _skate: Node3D
var _suporte: Node3D
var _atuacao: AtuacaoDoSkatista
var _zumbis: Array = []
var _camera: Camera3D
var _tempo := 0.0
var _selecao := false
var _mistura_selecao := 0.0
var _giro := 20.0
## Objetos do menu: nome → {centro, tamanho, luz, forca (0 a 1), moveis: Array[Node3D]}.
var _pontos: Dictionary = {}
var _ponto := ""
var _de_camera: Array = []
var _tempo_camera := 1.0
var _pos_camera := Vector3.ZERO
var _olhar_camera := Vector3.ZERO
var _desligados: Array = []
var _mouse := Vector2.ZERO
var _mouse_origem := Vector2.ZERO
var _mouse_mexeu_em := -10.0
var _neon: Label3D
var _tubos: Array = []
## Luzes de dentro da loja: [luz, energia normal].
var _luzes_da_loja: Array = []
var _clima: SistemaDeClima
var _ambiente_normal := -1.0
var _escuro := 0.0
var _tela_tv: MeshInstance3D
var _placar: Label3D
var _visor_da_caixa: Label3D
## Como a loja está (depende da fase mais avançada já vencida) e o que isso trouxe para dentro dela.
var estado: DadosDaLoja
var mudancas: MudancasDaLoja
var turma: TurmaDaLoja


func _construir() -> void:
	estado = DadosDaLoja.das_fases(Salvamento.dados["fases_vencidas"])
	_clima = get_parent().get_node_or_null("Ambiente") as SistemaDeClima
	if _clima:
		_clima.hora_fixa = estado.hora
		_clima.configurar(BancoDeDados.fase(0), "limpo")
		_clima.tingir(estado.tinta_do_ceu)
	limites = Rect2(-30, -30, 60, 60)
	_montar_casca()
	_parede_de_shapes()
	_montar_porta()
	_montar_cortica()
	_montar_balcao()
	_montar_tv()
	_montar_fliperama()
	_montar_oficina()
	# CONTINUAR = o seu skatista, parado na loja com o shape (ver _suporte).
	_ponto_da_loja("continuar", Vector3(-1.4, 0.98, -0.6), Vector3(1.1, 1.95, 0.4), Vector3(-1.1, 3.3, 1.2))
	_montar_rua()
	_montar_areas()
	_suporte = Node3D.new()
	_suporte.name = "Personagem"
	_suporte.position = Vector3(-1.4, 0, -0.6)
	add_child(_suporte)
	_criar_zumbis()
	mudancas = MudancasDaLoja.new()
	add_child(mudancas)
	mudancas.montar(self, estado)
	turma = TurmaDaLoja.new()
	turma.name = "Turma"
	add_child(turma)
	turma.montar(estado, Salvamento.loja_mudou(estado.indice))
	_camera = Camera3D.new()
	_camera.name = "Camera"
	_camera.fov = 64.0
	_camera.far = 300.0
	add_child(_camera)
	_camera.make_current()
	_pos_camera = VISAO_GERAL[0]
	_olhar_camera = VISAO_GERAL[1]
	_de_camera = [_pos_camera, _olhar_camera]
	fila = FilaDeSkatistas.new()
	fila.name = "Fila"
	add_child(fila)
	mostrar_personagem(Salvamento.personagem_selecionado())
	atualizar_numeros()


## A parede da vitrine já caiu?
func _aberta() -> bool:
	return estado.indice >= 6


# --- Loja -----------------------------------------------------------------------------------------------
## Piso, paredes, vitrine, luzes e a tralha encostada.
func _montar_casca() -> void:
	var parede := Color(0.24, 0.26, 0.31)
	var anterior := _mat(MAT_AZULEJO)
	for ix in 12:
		for iz in 10:
			var cor := Color(0.5, 0.48, 0.45) if (ix + iz) % 2 == 0 else Color(0.13, 0.13, 0.14)
			malha.quad(Vector3(-6 + ix, 0, -5 + iz), Vector3(-5 + ix, 0, -5 + iz), Vector3(-5 + ix, 0, -4 + iz), Vector3(-6 + ix, 0, -4 + iz), cor, Vector3.UP)
	malha.material = anterior
	colisao_caixa(Vector3(0, -0.5, 0), Vector3(12, 1, 10))
	var nada := Color(0, 0, 0, 0)
	var teto := Color(0.16, 0.16, 0.18)
	if _aberta():
		# O teto caiu junto com a parede: sobra um recorte dentado, com o céu por cima.
		bloco(Vector3(2.6, 3.75, 0), Vector3(7.2, 0.3, 10.4), teto, 0.0, nada, false, MAT_LISO)
		bloco(Vector3(-3.6, 3.75, 1.5), Vector3(5.2, 0.3, 7.4), teto, 0.0, nada, false, MAT_LISO)
		for i in 7:
			bloco(Vector3(-5.9 + i * 0.75, 3.75, -2.35 - 0.3 * (i % 3)), Vector3(0.62, 0.28, 0.9), teto.lightened(0.05 * (i % 2)), i * 17.0, nada, false, MAT_LISO)
		for i in 4:
			bloco(Vector3(-1.1 - 0.28 * (i % 2), 3.72, -4.9 + i * 0.7), Vector3(0.8, 0.26, 0.6), teto, i * 23.0, nada, false, MAT_LISO)
	else:
		bloco(Vector3(0, 3.75, 0), Vector3(12.4, 0.3, 10.4), teto, 0.0, nada, false, MAT_LISO)
	bloco(Vector3(-6.1, 1.8, 0), Vector3(0.2, 3.6, 10), parede, 0.0, nada, true, MAT_TIJOLO)
	bloco(Vector3(6.1, 1.8, 0), Vector3(0.2, 3.6, 10), parede.lightened(0.05), 0.0, nada, true, MAT_REBOCO)
	bloco(Vector3(0, 1.8, 5.1), Vector3(12.4, 3.6, 0.2), parede, 0.0, nada, true, MAT_TIJOLO)
	# Parede do fundo: mureta + vitrine à esquerda, porta no meio, parede cheia à direita.
	if _aberta():
		for i in 9:
			var alto: float = [3.1, 2.3, 1.3, 0.75, 0.35, 0.25, 0.4, 0.3, 0.62][i]
			bloco(Vector3(-5.85 + i * 0.6, alto * 0.5, -5.1), Vector3(0.62, alto, 0.25), parede, 0.0, nada, true, MAT_TIJOLO)
		bloco(Vector3(-1.05, 3.2, -5.1), Vector3(0.36, 0.7, 0.25), parede, 0.0, nada, false, MAT_TIJOLO)
	else:
		bloco(Vector3(-3.4, 0.45, -5.1), Vector3(5.4, 0.9, 0.25), parede, 0.0, nada, true, MAT_TIJOLO)
		bloco(Vector3(-3.4, 3.25, -5.1), Vector3(5.4, 0.7, 0.25), parede, 0.0, nada, true, MAT_TIJOLO)
	bloco(Vector3(3.5, 1.8, -5.1), Vector3(5.2, 3.6, 0.25), parede, 0.0, nada, true, MAT_TIJOLO)
	bloco(Vector3(0, 3.15, -5.1), Vector3(1.8, 0.9, 0.25), parede, 0.0, nada, true, MAT_TIJOLO)
	for x: float in ([-0.9, 0.9] if _aberta() else [-6.0, -0.9, 0.9]):
		bloco(Vector3(x, 1.35, -5.1), Vector3(0.12, 2.7, 0.3), COR_METAL.darkened(0.3), 0.0, nada, false, MAT_LISO)
	if _aberta():
		_letreiro(Vector3(-4.3, 0.5, -3.63), 0.0, "ABERTO DEPOIS DO FIM", Constantes.COR_PAPEL, 0.0013, false)
	else:
		malha.viga(Vector3(-6.0, 2.85, -5.08), Vector3(-0.9, 2.85, -5.08), Vector2(0.1, 0.1), COR_METAL.darkened(0.3))
		_vidro(self, Vector3(-3.45, 1.875, -5.1), Vector3(5.1, 1.95, 0.03))
		_letreiro(Vector3(-3.4, 2.62, -4.96), 0.0, "ABERTO ATÉ O FIM DO MUNDO", Color(0.3, 1.0, 0.6), 0.0016)
	# Adesivos e cartazes velhos onde sobrou parede: loja de bairro não tem parede limpa.
	for i in 22:
		var onde := Vector3(rng.randf_range(1.0, 5.8), rng.randf_range(2.75, 3.4), -4.96)
		if i >= 12:
			onde = Vector3(5.98, rng.randf_range(0.4, 3.2), rng.randf_range(-4.8, -3.7) if i % 2 == 0 else rng.randf_range(0.6, 3.0))
		var medida := Vector2(rng.randf_range(0.14, 0.36), rng.randf_range(0.1, 0.26))
		var cor: Color = CORES_GRAFITE[i % CORES_GRAFITE.size()].lerp(Color(0.3, 0.29, 0.3), rng.randf_range(0.45, 0.75))
		if i >= 12:
			malha.caixa(onde, Vector3(0.012, medida.y, medida.x), cor, Vector3(rng.randf_range(-16, 16), 0, 0))
		else:
			malha.caixa(onde, Vector3(medida.x, medida.y, 0.012), cor, Vector3(0, 0, rng.randf_range(-16, 16)))
	if estado.indice < 3:  # depois entra o banco da estação
		banco(Vector3(-3.9, 0, 1.4), 90.0, 1.8, Color(0.35, 0.3, 0.28))
	pneus(Vector3(5.2, 0, 1.4), 2)
	# Caixa de papelão com shapes velhos na promoção.
	malha.caixa(Vector3(-2.9, 0.22, -3.0), Vector3(0.6, 0.44, 0.45), Color(0.6, 0.44, 0.27), Vector3(0, 14, 0))
	for i in 4:
		malha.caixa(Vector3(-3.08 + i * 0.12, 0.55, -3.0), Vector3(0.03, 0.8, 0.22), (CORES_GRAFITE[(i * 2) % CORES_GRAFITE.size()] as Color).darkened(0.25), Vector3(0, 14, -6 + i * 5))
	# Luzes: tubos fluorescentes (um pisca).
	for p: Vector3 in [Vector3(-2.6, 3.55, -2.6), Vector3(2.6, 3.55, -2.6), Vector3(-2.6, 3.55, 1.6), Vector3(2.6, 3.55, 1.6)]:
		var tubo := MalhaLowPoly.new()
		tubo.caixa(p, Vector3(1.6, 0.08, 0.16), Color.WHITE)
		var tubo_mi := tubo.instancia(Materiais.brilhante(Color(0.85, 0.95, 1.0), 2.5))
		tubo_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(tubo_mi)
		var l := _luz_fixa(p - Vector3(0, 0.4, 0), Color(0.85, 0.92, 1.0), 7.0, 1.5)
		add_child(l)
		_luzes_da_loja.append([l, l.light_energy])
		_tubos.append([tubo_mi, l])


func _vidro(pai: Node3D, centro: Vector3, tamanho: Vector3) -> void:
	var placas := MalhaLowPoly.new()
	placas.caixa(centro, tamanho, Color.WHITE)
	var vidro := placas.instancia(Materiais.translucido(Color(0.55, 0.75, 0.95, 0.08), false))
	vidro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(vidro)


## Registra um objeto do menu: a área de clique e o foco de luz que acende quando ele é escolhido.
func _ponto_da_loja(nome: String, centro: Vector3, tamanho: Vector3, luz_em: Vector3) -> void:
	var foco := SpotLight3D.new()
	foco.light_color = Color(1.0, 0.9, 0.7)
	foco.light_energy = 0.0
	foco.spot_range = 7.0
	foco.spot_angle = 38.0
	foco.spot_angle_attenuation = 0.6
	foco.position = luz_em
	add_child(foco)
	foco.look_at(centro, Vector3.UP if absf((centro - luz_em).normalized().y) < 0.98 else Vector3.BACK)
	var dados: Dictionary = _pontos.get_or_add(nome, {"moveis": []})
	dados.merge({"centro": centro, "tamanho": tamanho, "luz": foco, "forca": 0.0}, true)


## Peça que se mexe quando o objeto dela é escolhido. A origem da malha é o gancho/dobradiça.
func _movel(nome: String, posicao: Vector3, m: MalhaLowPoly, rotacao := Vector3.ZERO) -> Node3D:
	var no := m.instancia(Materiais.cenario())
	no.position = posicao
	no.rotation_degrees = rotacao
	no.set_meta("rotacao", no.rotation)
	add_child(no)
	var dados: Dictionary = _pontos.get_or_add(nome, {"moveis": []})
	(dados["moveis"] as Array).append(no)
	return no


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
	var centro_z := -2.62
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
	_luzes_da_loja.append([luz_parede, luz_parede.light_energy])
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
		var solto := MalhaLowPoly.new()
		_deck_pendurado(solto, Vector3(0, -0.47, 0), cor, cor2, i)
		_movel("garagem", centro + Vector3(0, 0.47, 0), solto)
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
	_ponto_da_loja("garagem", Vector3(-5.85, 1.95, centro_z), Vector3(0.12, 2.4, 4.6), Vector3(-3.4, 3.3, centro_z))


## Um deck pendurado: corpo, bico e rabeta arredondados (degraus), estampa e, às vezes, montado.
func _deck_pendurado(m: MalhaLowPoly, centro: Vector3, cor: Color, cor2: Color, indice: int) -> void:
	var x := centro.x
	m.caixa(centro, Vector3(0.035, 0.74, 0.23), cor)
	for ponta: float in [1.0, -1.0]:
		m.caixa(centro + Vector3(0, ponta * 0.395, 0), Vector3(0.035, 0.05, 0.19), cor)
		m.caixa(centro + Vector3(0, ponta * 0.43, 0), Vector3(0.035, 0.03, 0.12), cor)
	var face := Vector3(x + 0.02, centro.y, centro.z)
	match indice % 5:
		0:  # faixas
			for k in 3:
				m.caixa(face + Vector3(0, -0.2 + k * 0.2, 0), Vector3(0.005, 0.07, 0.23), cor2)
		1:  # faixa diagonal
			m.caixa(face, Vector3(0.005, 0.7, 0.07), cor2, Vector3(28, 0, 0))
		2:  # xadrez
			for k in 6:
				m.caixa(face + Vector3(0, -0.25 + (k / 2) * 0.25, -0.055 + (k % 2) * 0.11), Vector3(0.005, 0.12, 0.11), cor2 if (k + k / 2) % 2 == 0 else cor)
		3:  # alvo
			m.caixa(face, Vector3(0.005, 0.22, 0.2), cor2)
			m.caixa(face + Vector3(0.002, 0, 0), Vector3(0.005, 0.12, 0.11), cor)
			m.caixa(face + Vector3(0.004, 0, 0), Vector3(0.005, 0.05, 0.05), cor2)
		_:  # chevron
			m.caixa(face + Vector3(0, 0.05, -0.05), Vector3(0.005, 0.3, 0.05), cor2, Vector3(35, 0, 0))
			m.caixa(face + Vector3(0, 0.05, 0.05), Vector3(0.005, 0.3, 0.05), cor2, Vector3(-35, 0, 0))
	if indice % 3 == 1:  # montado: trucks e rodas
		for ponta: float in [0.24, -0.24]:
			m.caixa(Vector3(x + 0.06, centro.y + ponta, centro.z), Vector3(0.07, 0.05, 0.2), COR_METAL)
			for lado: float in [0.11, -0.11]:
				m.caixa(Vector3(x + 0.09, centro.y + ponta, centro.z + lado), Vector3(0.06, 0.06, 0.04), Color(0.92, 0.88, 0.75))


## Porta de vidro na dobradiça: escolhida, ela abre uma fresta e a plaquinha balança.
func _montar_porta() -> void:
	var m := MalhaLowPoly.new()
	var ferro := COR_METAL.darkened(0.2)
	for x: float in [0.05, 1.63]:
		m.caixa(Vector3(x, 1.32, 0), Vector3(0.09, 2.6, 0.07), ferro)
	for y: float in [0.08, 1.0, 2.58]:
		m.caixa(Vector3(0.84, y, 0), Vector3(1.6, 0.1, 0.06), ferro)
	m.caixa(Vector3(1.5, 1.12, 0.07), Vector3(0.06, 0.36, 0.06), Color(0.85, 0.7, 0.3))
	var porta := _movel("jogar", Vector3(-0.84, 0.0, -5.06), m)
	_vidro(porta, Vector3(0.84, 1.32, 0), Vector3(1.5, 2.5, 0.02))
	var placa_m := MalhaLowPoly.new()
	placa_m.viga(Vector3(-0.2, -0.16, 0), Vector3.ZERO, Vector2(0.012, 0.012), COR_METAL)
	placa_m.viga(Vector3(0.2, -0.16, 0), Vector3.ZERO, Vector2(0.012, 0.012), COR_METAL)
	placa_m.caixa(Vector3(0, -0.29, 0), Vector3(0.62, 0.26, 0.03), Color(0.7, 0.14, 0.1))
	var plaquinha := _movel("jogar", Vector3(0, 0, 0), placa_m)
	plaquinha.reparent(porta, false)
	plaquinha.position = Vector3(0.84, 2.1, 0.07)
	var r := _letreiro(Vector3(0, -0.29, 0.02), 0.0, "ABERTO", Constantes.COR_PAPEL, 0.0013, false)
	r.reparent(plaquinha, false)
	_ponto_da_loja("jogar", Vector3(0, 1.33, -4.98), Vector3(1.66, 2.6, 0.1), Vector3(0, 3.4, -2.6))


## Cortiça com fotos, recortes e tachinhas: os papéis voam quando ela é escolhida.
func _montar_cortica() -> void:
	var centro := Vector3(2.12, 1.72, -4.93)
	bloco(centro, Vector3(1.85, 1.5, 0.08), Color(0.7, 0.5, 0.3), 0.0, Color(0, 0, 0, 0), false, MAT_MADEIRA)
	for borda: Array in [[Vector3(0, 0.78, 0), Vector3(1.98, 0.08, 0.1)], [Vector3(0, -0.78, 0), Vector3(1.98, 0.08, 0.1)],
			[Vector3(0.95, 0, 0), Vector3(0.08, 1.5, 0.1)], [Vector3(-0.95, 0, 0), Vector3(0.08, 1.5, 0.1)]]:
		malha.caixa(centro + (borda[0] as Vector3), borda[1], Color(0.42, 0.27, 0.16))
	var papeis := [Constantes.COR_PAPEL, Color(0.93, 0.86, 0.5), Color(0.86, 0.6, 0.62), Color(0.62, 0.76, 0.82)]
	for i in 14:
		var p := centro + Vector3(-0.68 + (i % 5) * 0.34 + rng.randf_range(-0.07, 0.07), 0.62 - (i / 5) * 0.46 + rng.randf_range(-0.06, 0.04), 0.06 + 0.004 * i)
		var medida := Vector2(rng.randf_range(0.24, 0.34), rng.randf_range(0.28, 0.4))
		var m := MalhaLowPoly.new()
		m.caixa(Vector3(0, -medida.y * 0.45, 0), Vector3(medida.x, medida.y, 0.008), papeis[i % 4])
		if i % 3 == 0:  # foto
			m.caixa(Vector3(0, -medida.y * 0.4, 0.006), Vector3(medida.x * 0.8, medida.y * 0.6, 0.004), Color(0.2, 0.24, 0.3))
			m.caixa(Vector3(0.02, -medida.y * 0.48, 0.009), Vector3(medida.x * 0.18, medida.y * 0.34, 0.004), CORES_GRAFITE[i % CORES_GRAFITE.size()])
		else:
			for k in 3:
				m.caixa(Vector3(-0.02, -medida.y * (0.3 + k * 0.2), 0.006), Vector3(medida.x * (0.7 - 0.12 * (k % 2)), 0.018, 0.002), Color(0.25, 0.24, 0.24))
		m.caixa(Vector3(0, 0, 0.015), Vector3(0.04, 0.04, 0.03), Constantes.COR_VERMELHO)
		_movel("conquistas", p, m, Vector3(0, 0, rng.randf_range(-11, 11)))
	_ponto_da_loja("conquistas", centro + Vector3(0, 0, 0.08), Vector3(1.8, 1.5, 0.14), Vector3(2.2, 3.4, -2.4))


## Balcão na frente da vitrine: só cenário. O dono cochila e a caixa mostra as latinhas.
func _montar_balcao() -> void:
	var madeira := Color(0.45, 0.3, 0.2)
	bloco(Vector3(-4.3, 0.5, -4.0), Vector3(2.5, 1.0, 0.7), madeira, 0.0, madeira.lightened(0.15), true, MAT_MADEIRA)
	malha.caixa(Vector3(-4.3, 1.02, -4.0), Vector3(2.62, 0.05, 0.82), Color(0.2, 0.18, 0.17))
	for i in 9:
		malha.caixa(Vector3(-5.3 + i * 0.25 + rng.randf_range(-0.06, 0.06), rng.randf_range(0.25, 0.85), -3.645),
			Vector3(rng.randf_range(0.16, 0.3), rng.randf_range(0.1, 0.22), 0.01), CORES_GRAFITE[i % CORES_GRAFITE.size()].darkened(0.25), Vector3(0, 0, rng.randf_range(-16, 16)))
	# Caixa registradora velha.
	var caixa := Vector3(-3.55, 1.05, -4.0)
	malha.caixa(caixa + Vector3(0, 0.11, 0), Vector3(0.56, 0.22, 0.46), Color(0.42, 0.4, 0.36))
	malha.caixa(caixa + Vector3(0, 0.28, 0.02), Vector3(0.5, 0.16, 0.3), Color(0.36, 0.34, 0.31), Vector3(-24, 0, 0))
	for i in 12:
		malha.caixa(caixa + Vector3(-0.18 + (i % 4) * 0.08, 0.31 + (i / 4) * 0.028, 0.16 - (i / 4) * 0.065), Vector3(0.055, 0.03, 0.045), Constantes.COR_PAPEL if i % 4 < 3 else Constantes.COR_VERMELHO)
	malha.caixa(caixa + Vector3(0, 0.5, -0.12), Vector3(0.6, 0.22, 0.12), Color(0.1, 0.11, 0.1))
	_visor_da_caixa = _letreiro(caixa + Vector3(0, 0.5, -0.055), 0.0, "0", Constantes.COR_VERDE_ACIDO, 0.0018)
	# Pote de rolamentos e latinha aberta.
	malha.cilindro(Vector3(-5.35, 1.05, -3.85), 0.1, 0.2, 8, Color(0.55, 0.65, 0.66))
	var lata := ModeloDeLatinha.criar(0.9)
	lata.position = Vector3(-4.05, 1.1, -3.76)
	add_child(lata)
	# Luminária pendurada em cima do balcão.
	malha.viga(Vector3(-4.6, 3.6, -3.7), Vector3(-4.6, 2.75, -3.7), Vector2(0.02, 0.02), Color(0.08, 0.08, 0.08))
	malha.cilindro(Vector3(-4.6, 2.55, -3.7), 0.24, 0.2, 8, Color(0.16, 0.36, 0.28), Vector3.ZERO, 0.08)
	_malha_brilho(Color(1.0, 0.82, 0.5), 2.2).esfera(Vector3(-4.6, 2.55, -3.7), Vector3(0.09, 0.07, 0.09), Color.WHITE)
	var l := _luz_fixa(Vector3(-4.6, 2.3, -3.5), Color(1.0, 0.78, 0.48), 3.4, 1.7)
	add_child(l)
	_luzes_da_loja.append([l, l.light_energy])


## TV de tubo em cima de engradados, com um videogame velho genérico e os fios.
func _montar_tv() -> void:
	var c := Vector3(3.15, 0, -3.0)
	for i in 2:
		var cor: Color = [Color(0.62, 0.16, 0.12), Color(0.16, 0.34, 0.5)][i]
		var y := 0.16 + i * 0.33
		malha.caixa(c + Vector3(0.02 * i, y - 0.13, 0), Vector3(0.9, 0.06, 0.62), cor, Vector3(0, -6 + i * 10, 0))
		malha.caixa(c + Vector3(0.02 * i, y + 0.12, 0), Vector3(0.9, 0.08, 0.62), cor, Vector3(0, -6 + i * 10, 0))
		malha.caixa(c + Vector3(0.02 * i, y, -0.05), Vector3(0.78, 0.2, 0.5), cor.darkened(0.65), Vector3(0, -6 + i * 10, 0))
		for k in 5:
			malha.caixa(c + Vector3(-0.38 + k * 0.19, y, 0.27), Vector3(0.05, 0.22, 0.05), cor.darkened(0.1))
	# Videogame no chão, controle largado e os fios até a TV.
	malha.caixa(c + Vector3(-0.05, 0.05, 0.72), Vector3(0.42, 0.1, 0.3), Color(0.55, 0.54, 0.5), Vector3(0, 12, 0))
	malha.caixa(c + Vector3(-0.05, 0.13, 0.7), Vector3(0.2, 0.1, 0.05), Color(0.2, 0.2, 0.22), Vector3(0, 12, 0))
	malha.caixa(c + Vector3(-0.55, 0.03, 1.0), Vector3(0.2, 0.05, 0.11), Color(0.3, 0.3, 0.32), Vector3(0, -30, 0))
	var fio := [c + Vector3(-0.45, 0.02, 0.98), c + Vector3(-0.42, 0.02, 0.78), c + Vector3(-0.2, 0.03, 0.76)]
	fio.append_array([c + Vector3(0.12, 0.05, 0.66), c + Vector3(0.52, 0.02, 0.6), c + Vector3(0.56, 0.4, 0.34), c + Vector3(0.44, 0.85, 0.1)])
	for i in fio.size() - 1:
		if i != 2:
			malha.viga(fio[i], fio[i + 1], Vector2(0.018, 0.018), Color(0.05, 0.05, 0.06))
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.36, 0), Vector3(0.94, 0.72, 0.5), Color(0.3, 0.25, 0.2))
	m.caixa(Vector3(0, 0.36, -0.32), Vector3(0.66, 0.5, 0.2), Color(0.16, 0.14, 0.13))
	m.caixa(Vector3(-0.1, 0.38, 0.255), Vector3(0.68, 0.56, 0.02), Color(0.07, 0.07, 0.08))
	for k in 2:
		m.cilindro(Vector3(0.36, 0.52 - k * 0.15, 0.25), 0.045, 0.03, 8, Color(0.7, 0.68, 0.6), Vector3(90, 0, 0))
	for k in 4:
		m.caixa(Vector3(0.36, 0.24 - k * 0.035, 0.255), Vector3(0.12, 0.014, 0.01), Color(0.1, 0.09, 0.08))
	var tv := _movel("configuracoes", c + Vector3(0.02, 0.64, 0), m, Vector3(0, -14, 0))
	_tela_tv = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.6, 0.48)
	_tela_tv.mesh = quad
	var material := ShaderMaterial.new()
	material.shader = load("res://recursos/shaders/chiado_de_tv.gdshader")
	_tela_tv.material_override = material
	_tela_tv.position = Vector3(-0.1, 0.38, 0.27)
	tv.add_child(_tela_tv)
	for lado: float in [-1.0, 1.0]:
		var antena := MalhaLowPoly.new()
		antena.viga(Vector3.ZERO, Vector3(lado * 0.24, 0.42, 0), Vector2(0.018, 0.018), COR_METAL)
		antena.esfera(Vector3(lado * 0.24, 0.42, 0), Vector3(0.025, 0.025, 0.025), COR_METAL)
		_movel("configuracoes", Vector3(lado * 0.05, 0.72, 0), antena).reparent(tv, false)
	var l := _luz_fixa(c + Vector3(-0.1, 1.0, 0.9), Color(0.5, 0.7, 0.95), 2.4, 0.9)
	add_child(l)
	_luzes_da_loja.append([l, l.light_energy])
	_ponto_da_loja("configuracoes", c + Vector3(0, 0.76, 0), Vector3(1.0, 1.5, 0.6), c + Vector3(-0.5, 3.3, 1.9))


## Fliperama: o placar na tela é o ranking de verdade do jogador.
func _montar_fliperama() -> void:
	var m := MalhaLowPoly.new()
	var lado_cor := Color(0.16, 0.12, 0.24)
	for lado: float in [-1.0, 1.0]:
		m.caixa(Vector3(0.42 * lado, 0.95, -0.08), Vector3(0.05, 1.9, 0.62), lado_cor)
		m.caixa(Vector3(0.42 * lado, 0.52, 0.27), Vector3(0.05, 1.04, 0.2), lado_cor)
		# Raio pintado na lateral.
		m.caixa(Vector3(0.448 * lado, 1.1, -0.05), Vector3(0.006, 0.5, 0.12), Constantes.COR_VERDE_ACIDO, Vector3(24, 0, 0))
		m.caixa(Vector3(0.448 * lado, 0.72, 0.03), Vector3(0.006, 0.5, 0.12), Constantes.COR_VERDE_ACIDO, Vector3(24, 0, 0))
	m.caixa(Vector3(0, 0.45, 0.22), Vector3(0.8, 0.9, 0.24), Color(0.1, 0.09, 0.12))
	m.caixa(Vector3(0, 0.98, 0.26), Vector3(0.82, 0.07, 0.34), Color(0.22, 0.2, 0.26), Vector3(14, 0, 0))
	m.caixa(Vector3(0, 1.36, -0.02), Vector3(0.8, 0.72, 0.08), Color(0.05, 0.05, 0.06), Vector3(-12, 0, 0))
	m.caixa(Vector3(0, 1.8, 0.06), Vector3(0.84, 0.24, 0.3), Color(0.12, 0.1, 0.14))
	for k in 2:
		m.caixa(Vector3(-0.1 + 0.2 * k, 0.5, 0.345), Vector3(0.09, 0.16, 0.02), Color(0.45, 0.44, 0.42))
		m.caixa(Vector3(-0.1 + 0.2 * k, 0.53, 0.36), Vector3(0.012, 0.05, 0.01), Color(0.05, 0.05, 0.05))
	for k in 4:
		m.cilindro(Vector3(0.05 + (k % 2) * 0.13, 1.02 - (k / 2) * 0.02, 0.2 + (k / 2) * 0.1), 0.035, 0.03, 8, [Constantes.COR_VERMELHO, Constantes.COR_AMARELO, Constantes.COR_VERDE_ACIDO, Constantes.COR_PAPEL][k])
	var c := Vector3(4.78, 0, -3.35)
	var maquina := _movel("estatisticas", c, m, Vector3(0, -26, 0))
	var alavanca := MalhaLowPoly.new()
	alavanca.viga(Vector3.ZERO, Vector3(0, 0.13, 0), Vector2(0.02, 0.02), COR_METAL)
	alavanca.esfera(Vector3(0, 0.15, 0), Vector3(0.04, 0.04, 0.04), Constantes.COR_VERMELHO)
	_movel("estatisticas", Vector3(-0.22, 1.02, 0.25), alavanca).reparent(maquina, false)
	var brilho := MalhaLowPoly.new()
	brilho.caixa(Vector3(0, 1.8, 0.215), Vector3(0.76, 0.17, 0.01), Color.WHITE)
	var letreiro := brilho.instancia(Materiais.brilhante(Constantes.COR_VERMELHO, 1.3))
	maquina.add_child(letreiro)
	_letreiro(Vector3(0, 1.8, 0.225), 0.0, "ÚLTIMO DROP", Constantes.COR_PAPEL, 0.0009).reparent(maquina, false)
	_placar = _letreiro(Vector3(0, 1.38, 0.055), 0.0, "", Constantes.COR_VERDE_ACIDO, 0.00092)
	_placar.reparent(maquina, false)
	_placar.rotation_degrees = Vector3(-12, 0, 0)
	_placar.font = TemaDaInterface.fonte_mono()
	_placar.font_size = 84
	var l := _luz_fixa(c + Vector3(-0.35, 1.4, 0.8), Color(0.7, 1.0, 0.45), 2.0, 0.8)
	add_child(l)
	_luzes_da_loja.append([l, l.light_energy])
	_ponto_da_loja("estatisticas", c + Vector3(0, 0.97, 0.05), Vector3(0.92, 1.94, 0.6), c + Vector3(-1.0, 3.3, 2.0))


## Oficina: bancada encostada na parede da direita, morsa, shapes desmontados e a luminária.
func _montar_oficina() -> void:
	var madeira := Color(0.5, 0.35, 0.22)
	var z0 := -1.62
	malha.caixa(Vector3(5.6, 0.86, z0), Vector3(0.78, 0.09, 1.9), madeira)
	for z: float in [-0.85, 0.85]:
		for x: float in [5.3, 5.9]:
			malha.caixa(Vector3(x, 0.41, z0 + z), Vector3(0.09, 0.82, 0.09), madeira.darkened(0.25))
	malha.caixa(Vector3(5.62, 0.22, z0), Vector3(0.66, 0.05, 1.7), madeira.darkened(0.3))
	# Embaixo: caixa de rodas e latas de tinta.
	malha.caixa(Vector3(5.6, 0.36, z0 - 0.45), Vector3(0.42, 0.24, 0.5), Color(0.62, 0.45, 0.28))
	for k in 4:
		malha.cilindro(Vector3(5.5 + (k % 2) * 0.16, 0.48, z0 - 0.58 + (k / 2) * 0.2), 0.07, 0.07, 8, Constantes.COR_PAPEL)
		malha.cilindro(Vector3(5.55, 0.245, z0 + 0.1 + k * 0.18), 0.08, 0.2, 8, CORES_GRAFITE[k].darkened(0.2))
	# Morsa com um shape preso, truck solto, parafusos e lixa.
	malha.caixa(Vector3(5.42, 0.98, z0 + 0.5), Vector3(0.2, 0.14, 0.18), Color(0.2, 0.36, 0.5))
	malha.caixa(Vector3(5.36, 1.1, z0 + 0.44), Vector3(0.16, 0.14, 0.06), Color(0.24, 0.42, 0.58))
	malha.caixa(Vector3(5.36, 1.1, z0 + 0.58), Vector3(0.16, 0.14, 0.06), Color(0.24, 0.42, 0.58))
	malha.viga(Vector3(5.36, 1.04, z0 + 0.6), Vector3(5.36, 1.04, z0 + 0.8), Vector2(0.03, 0.03), COR_METAL)
	malha.viga(Vector3(5.26, 1.04, z0 + 0.79), Vector3(5.46, 1.04, z0 + 0.79), Vector2(0.02, 0.02), COR_METAL)
	malha.caixa(Vector3(5.36, 1.38, z0 + 0.51), Vector3(0.22, 0.7, 0.025), Color(0.78, 0.6, 0.36), Vector3(0, 0, 8))
	malha.caixa(Vector3(5.5, 0.93, z0 - 0.1), Vector3(0.12, 0.05, 0.3), COR_METAL, Vector3(0, 30, 0))
	for z: float in [-0.14, 0.14]:
		malha.cilindro(Vector3(5.5, 0.96, z0 - 0.1) + Vector3(z * 0.5, 0, z * 0.87), 0.05, 0.05, 8, Constantes.COR_PAPEL, Vector3(90, 30, 0))
	malha.caixa(Vector3(5.5, 0.915, z0 - 0.6), Vector3(0.24, 0.015, 0.5), Color(0.07, 0.07, 0.08), Vector3(0, -14, 0))
	# Dois shapes crus encostados na bancada.
	for k in 2:
		malha.caixa(Vector3(5.14, 0.4, z0 - 0.75 + k * 0.28), Vector3(0.03, 0.8, 0.22), [Color(0.8, 0.62, 0.38), Color(0.3, 0.55, 0.5)][k], Vector3(0, 0, -11))
	# Painel de ferramentas: cada uma no seu prego.
	malha.caixa(Vector3(5.97, 1.95, z0), Vector3(0.04, 1.1, 1.9), Color(0.55, 0.45, 0.32))
	for i in 6:
		var m := MalhaLowPoly.new()
		var cabo: Color = [Constantes.COR_VERMELHO, Color(0.85, 0.65, 0.15), Color(0.2, 0.4, 0.6)][i % 3]
		match i % 3:
			0:  # chave de boca
				m.caixa(Vector3(0, -0.22, 0), Vector3(0.02, 0.42, 0.045), COR_METAL)
				m.caixa(Vector3(0, -0.02, 0), Vector3(0.024, 0.09, 0.1), COR_METAL.lightened(0.1))
				m.caixa(Vector3(0, -0.44, 0), Vector3(0.024, 0.09, 0.1), COR_METAL.lightened(0.1))
			1:  # martelo
				m.caixa(Vector3(0, -0.24, 0), Vector3(0.03, 0.46, 0.04), Color(0.65, 0.45, 0.25))
				m.caixa(Vector3(0, -0.03, 0), Vector3(0.06, 0.09, 0.22), COR_METAL.darkened(0.2))
			_:  # chave de fenda
				m.caixa(Vector3(0, -0.09, 0), Vector3(0.05, 0.18, 0.05), cabo)
				m.caixa(Vector3(0, -0.29, 0), Vector3(0.016, 0.24, 0.016), COR_METAL)
		_movel("oficina", Vector3(5.92, 2.38, z0 - 0.78 + i * 0.31), m)
	# Luminária de braço: a luz quente da bancada.
	malha.viga(Vector3(5.86, 0.9, z0 + 0.85), Vector3(5.8, 1.45, z0 + 0.8), Vector2(0.03, 0.03), Constantes.COR_VERMELHO.darkened(0.3))
	var cupula := MalhaLowPoly.new()
	cupula.viga(Vector3.ZERO, Vector3(-0.3, 0.16, -0.25), Vector2(0.03, 0.03), Constantes.COR_VERMELHO.darkened(0.3))
	cupula.cilindro(Vector3(-0.32, 0.02, -0.27), 0.14, 0.16, 8, Constantes.COR_VERMELHO.darkened(0.2), Vector3.ZERO, 0.05)
	_movel("oficina", Vector3(5.8, 1.45, z0 + 0.8), cupula)
	_malha_brilho(Color(1.0, 0.8, 0.45), 2.4).esfera(Vector3(5.48, 1.47, z0 + 0.53), Vector3(0.06, 0.05, 0.06), Color.WHITE)
	var l := _luz_fixa(Vector3(5.2, 1.6, z0), Color(1.0, 0.76, 0.42), 2.8, 1.5)
	add_child(l)
	_luzes_da_loja.append([l, l.light_energy])
	_ponto_da_loja("oficina", Vector3(5.62, 1.25, z0), Vector3(0.6, 2.4, 1.8), Vector3(3.6, 3.3, z0 + 0.6))


## Placar do fliperama e visor da caixa registradora (números de verdade).
func atualizar_numeros() -> void:
	_visor_da_caixa.text = FuncoesAuxiliares.formatar_numero(Salvamento.latinhas())
	_placar.text = texto_do_placar(Salvamento.recordes())


static func texto_do_placar(recordes: Array) -> String:
	if recordes.is_empty():
		return "NINGUÉM\nJOGOU\nAINDA"
	var linhas := PackedStringArray()
	for i in mini(recordes.size(), 5):
		var r: Dictionary = recordes[i]
		var dados := BancoDeDados.personagem(StringName(r.get("personagem", "bode")))
		linhas.append("%d %-6s %9s" % [i + 1, (dados.nome if dados else "???").to_upper().left(6), FuncoesAuxiliares.formatar_numero(int(r.get("pontos", 0)))])
	return "\n".join(linhas)


# --- Escolha dos objetos ------------------------------------------------------------------------------------
func _montar_areas() -> void:
	for nome: String in _pontos:
		var info: Dictionary = _pontos[nome]
		var area := Area3D.new()
		area.name = "Clique_" + nome
		area.collision_layer = 1 << 19
		area.collision_mask = 0
		area.input_ray_pickable = true
		var forma := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = info["tamanho"]
		forma.shape = caixa
		area.add_child(forma)
		area.position = info["centro"]
		add_child(area)
		area.input_event.connect(_ao_mouse_na_area.bind(nome))


## Só movimento de verdade passa por aqui (o picking repete eventos quando a câmera anda).
func _input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		_mouse = evento.position
		_mouse_mexeu_em = _tempo


func _ao_mouse_na_area(_camera_evento: Node, evento: InputEvent, _posicao: Vector3, _normal: Vector3, _forma: int, nome: String) -> void:
	if _selecao or nome in _desligados:
		return
	if evento is InputEventMouseMotion:
		apontar(nome)
	elif evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		ponto_clicado.emit(nome)


## O mouse está em cima deste objeto. Só troca a escolha se ele andou agora e mais que a folga desde
## a última troca: objeto que passa sob o cursor parado não conta.
func apontar(nome: String) -> void:
	if nome == _ponto or _tempo - _mouse_mexeu_em > 0.15 or _mouse.distance_to(_mouse_origem) <= FOLGA_DO_MOUSE:
		return
	ponto_apontado.emit(nome)


## Leva a câmera, a luz e o movimento até um objeto da loja ("" = visão geral).
func focar_ponto(nome: String) -> void:
	nome = nome if _pontos.has(nome) else ""
	_mouse_origem = _mouse
	if nome == _ponto:
		return
	_ponto = nome
	_de_camera = [_pos_camera, _olhar_camera]
	_tempo_camera = 0.0
	turma.reparar_em(_pontos[nome]["centro"] if nome != "" else null)
	if nome == "continuar" and _atuacao:
		_atuacao.tocar("curta")


## Liga/desliga um objeto (ex.: CONTINUAR sem corrida salva): desligado não responde ao mouse.
func ativar_ponto(nome: String, ativo: bool) -> void:
	_desligados.erase(nome)
	if not ativo:
		_desligados.append(nome)


func ponto_em_foco() -> String:
	return _ponto


## Área de clique de um objeto na tela, vista da câmera dada por [posição, para onde olha].
func area_na_tela(nome: String, visao: Array) -> Rect2:
	var guardada := _camera.transform
	_camera.look_at_from_position(visao[0], visao[1], Vector3.UP)
	var caixa := AABB((_pontos[nome]["centro"] as Vector3) - (_pontos[nome]["tamanho"] as Vector3) * 0.5, _pontos[nome]["tamanho"])
	var area := Rect2(_camera.unproject_position(caixa.get_endpoint(0)), Vector2.ZERO)
	for i in range(1, 8):
		area = area.expand(_camera.unproject_position(caixa.get_endpoint(i)))
	_camera.transform = guardada
	return area


## Onde fica a plaquinha com o nome: em cima do objeto escolhido.
func lugar_da_plaquinha() -> Vector2:
	if not _pontos.has(_ponto):
		return Vector2.ZERO
	var info: Dictionary = _pontos[_ponto]
	return _camera.unproject_position((info["centro"] as Vector3) + Vector3(0, (info["tamanho"] as Vector3).y * 0.5, 0))


# --- Rua (vista pela vitrine e na seleção) --------------------------------------------------------------
func _montar_rua() -> void:
	var calcada := Color(0.5, 0.49, 0.47)
	chao(Rect2(-30, -9.0, 60, 3.8), 0.0, calcada, calcada.darkened(0.08), 2.0, 1.0, true, MAT_CALCADA)
	chao(Rect2(-30, -19.0, 60, 10.0), -0.05, COR_ASFALTO, COR_ASFALTO.lightened(0.05), 5.0, 1.0, true, MAT_ASFALTO)
	chao(Rect2(-30, -22.5, 60, 3.5), 0.0, calcada, calcada.darkened(0.08), 2.0, 1.0, true, MAT_CALCADA)
	for x in range(-28, 30, 6):
		faixa(Vector3(x, 0, -14.0), Vector3(x + 3, 0, -14.0), 0.18, Color(0.9, 0.85, 0.5))
	# Fachada da loja (por fora) com o letreiro grande em neon. Com a parede caída, sobra o pedaço da porta.
	var centro_x := 3.05 if _aberta() else 0.0
	bloco(Vector3(centro_x, 4.6, -5.3), Vector3(7.9 if _aberta() else 14.0, 2.0, 0.3), Color(0.12, 0.12, 0.14), 0.0, Color(0, 0, 0, 0), true, MAT_REBOCO)
	_neon = _letreiro(Vector3(centro_x, 4.75, -5.47), 180.0, "BODE SKATE SHOP", Constantes.COR_ROSA, 0.0048 if _aberta() else 0.0085)
	_letreiro(Vector3(centro_x, 4.05, -5.47), 180.0, "desde o fim do mundo", Constantes.COR_CIANO, 0.0028)
	for x: float in [-6.6, 6.6]:
		bloco(Vector3(x, 2.8, -5.3), Vector3(1.0, 5.6, 0.4), Color(0.22, 0.2, 0.22), 0.0, Color(0, 0, 0, 0), true, MAT_TIJOLO)
	predio(Vector3(-13.5, 0, -1.0), Vector3(12, 9, 8), Color(0.24, 0.22, 0.27), 0.0, 0.15, MAT_TIJOLO)
	predio(Vector3(13.5, 0, -1.0), Vector3(12, 11, 8), Color(0.27, 0.24, 0.22), 0.0, 0.15, MAT_REBOCO)
	if _aberta():
		_montar_cidade()
	else:
		predio(Vector3(-8, 0, -27), Vector3(16, 14, 8), Color(0.22, 0.2, 0.25), 0.0, 0.2, MAT_TIJOLO)
		grafite(Vector3(-8, 2.5, -22.95), 0.0, "RIP SKATEPARK", 160)
	predio(Vector3(10, 0, -27), Vector3(14, 18, 8), Color(0.2, 0.21, 0.24), 0.0, 0.2, MAT_REBOCO)
	carro(Vector3(-8.0, 0, -12.5), 95.0, Color(0.35, 0.12, 0.1), true)
	carro(Vector3(9.0, 0, -16.0), -80.0, Color(0.2, 0.3, 0.45), false)
	lixeira(Vector3(5.2, 0, -6.2) if estado.indice == 0 else Vector3(-6.9, 0, -6.3))
	hidrante(Vector3(-5.4, 0, -8.5))
	for i in 5:
		saco_de_lixo(Vector3(rng.randf_range(-10, -6.4), 0, rng.randf_range(-7.4, -6.0)))
	grafite(Vector3(-9.0, 1.7, -5.07), 180.0, "", 90)


## Do outro lado da parede caída: casas baixas em ruína e a cidade inteira contra o amanhecer.
func _montar_cidade() -> void:
	chao(Rect2(-90, -110, 180, 87.5), -0.02, Color(0.42, 0.38, 0.38), Color(0.38, 0.35, 0.36), 12.0, 1.0, false)
	for casa: Array in [[Vector3(-16.5, 0, -27), Vector3(7, 4.2, 6), Color(0.5, 0.36, 0.34)], [Vector3(-8.6, 0, -28), Vector3(6, 2.4, 5), Color(0.42, 0.4, 0.46)], [Vector3(-1.4, 0, -27.5), Vector3(4.5, 3.2, 5), Color(0.52, 0.44, 0.34)]]:
		predio(casa[0], casa[1], casa[2], 0.0, 0.5, MAT_REBOCO, [1.0])
		for i in 5:
			bloco((casa[0] as Vector3) + Vector3(-2.2 + i * 1.05, (casa[1] as Vector3).y + 0.2 * (i % 3), 1.2), Vector3(1.0, 0.7 + 0.5 * (i % 2), 2.4), (casa[2] as Color).darkened(0.1), i * 9.0, Color(0, 0, 0, 0), false, MAT_TIJOLO)
	grafite(Vector3(-16.5, 2.0, -23.9), 0.0, "A RUA É NOSSA", 120)
	for i in 13:
		var alto := 8.0 + 13.0 * fposmod(i * 0.618, 1.0)
		var base := Vector3(-62.0 + i * 6.4, 0, -72.0 - 14.0 * fposmod(i * 0.37, 1.0))
		var cor := Color(0.4, 0.32, 0.42).lerp(Color(0.62, 0.46, 0.46), fposmod(i * 0.43, 1.0))
		predio(base, Vector3(5.4, alto, 5.0), cor, 4.0 * (i % 3 - 1), 0.16, MAT_LISO, [1.0])
		if i % 3 != 1:  # topo mordido
			bloco(base + Vector3(1.2, alto + 1.0, 0), Vector3(2.4, 2.4, 4.0), cor.darkened(0.08), 0.0, Color(0, 0, 0, 0), false, MAT_LISO)


# --- Skatista dentro da loja ---------------------------------------------------------------------------
func mostrar_personagem(id: String) -> void:
	var dados := BancoDeDados.personagem(StringName(id))
	if dados == null:
		return
	if _atuacao:
		_atuacao.queue_free()
	for filho in _suporte.get_children():
		filho.queue_free()
	var palco := Node3D.new()
	_suporte.add_child(palco)
	_personagem = ModeloHumanoide.criar(dados.aparencia_completa())
	palco.add_child(_personagem)
	palco.rotation.y = deg_to_rad(_giro)
	turma.definir_escolhido(id)
	_skate = ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas())
	palco.add_child(_skate)
	_personagem.tocar(dados.animacao_parado)
	_atuacao = AtuacaoDoSkatista.criar(dados, palco, _personagem, _skate, RostoExpressivo.prender(_personagem))
	_suporte.add_child(_atuacao)


## Seleção de skatista: sai pela porta e mostra a fila na calçada.
func modo_selecao(ativo: bool) -> void:
	_selecao = ativo
	_camera.fov = 58.0 if ativo else 64.0
	if ativo:
		fila.montar()
	else:
		fila.desmontar()
		atualizar_numeros()


## A câmera já saiu pela porta?
func la_fora() -> bool:
	return _mistura_selecao >= 0.55


func em_selecao() -> bool:
	return _selecao


# --- Zumbis na rua -----------------------------------------------------------------------------------
func _criar_zumbis() -> void:
	var tipos := (["comum", "comum", "tanque", "corredor", "cuspidor", "comum", "corredor"] as Array).slice(0, estado.zumbis)
	for i in tipos.size():
		var dados := BancoDeDados.inimigo(StringName(tipos[i]))
		if dados == null:
			continue
		var zumbi := ModeloHumanoide.criar(AparenciaDeZumbis.gerar(dados, false, i))
		add_child(zumbi)
		var z := -12.0 - (i % 3) * 2.2
		var x := -22.0 + fmod(i * 9.0, 44.0)
		var sentido := 1.0 if i % 2 == 0 else -1.0
		zumbi.position = Vector3(x, 0, z)
		zumbi.rotation.y = atan2(sentido, 0.0)
		zumbi.tocar(AparenciaDeZumbis.clipe_andar(dados), 0.0, 0.5 + i * 0.07)
		_zumbis.append({"rig": zumbi, "velocidade": (0.45 + i * 0.06) * sentido})


func _process(delta: float) -> void:
	_tempo += delta
	_mistura_selecao = move_toward(_mistura_selecao, 1.0 if _selecao else 0.0, delta * 0.9)
	_atualizar_camera(delta)
	_atualizar_pontos(delta)
	for z in _zumbis:
		var raiz: Node3D = z["rig"]
		raiz.position.x += float(z["velocidade"]) * delta
		if raiz.position.x > 26.0:
			raiz.position.x = -26.0
		elif raiz.position.x < -26.0:
			raiz.position.x = 26.0
	# Lá fora (na escolha do skatista) a turma já está na calçada.
	_suporte.visible = not la_fora()
	turma.visible = not la_fora()
	# Tubo fluorescente que falha e o neon da fachada tremendo. Com o trem passando, todos piscam.
	var calmo := Configuracoes.reduzir_efeitos
	var falha := not calmo and (sin(_tempo * 23.0) > 0.92 or fmod(_tempo, 7.3) < 0.12)
	_camera.h_offset = 0.0 if calmo else sin(_tempo * 61.0) * 0.012 * mudancas.trem
	_camera.v_offset = 0.0 if calmo else cos(_tempo * 73.0) * 0.016 * mudancas.trem
	(_tubos[1][0] as MeshInstance3D).visible = not falha
	(_tubos[1][1] as OmniLight3D).visible = not falha
	var apaga := not calmo and estado.falha_do_letreiro > 0.0 and fmod(_tempo, 3.7) < estado.falha_do_letreiro and sin(_tempo * 57.0) > -0.3
	_neon.modulate.a = 0.12 if apaga else 0.85 + 0.15 * sin(_tempo * 31.0) * sin(_tempo * 3.1)


## Movimento do objeto escolhido (`f` = 0 a 1).
func _mexer(nome: String, f: float) -> void:
	var moveis: Array = _pontos[nome]["moveis"]
	for i in moveis.size():
		var no: Node3D = moveis[i]
		var base: Vector3 = no.get_meta("rotacao")
		var onda := sin(_tempo * (5.0 + (i % 4) * 0.7) + i * 1.9)
		match nome:
			"garagem":  # shapes balançam no gancho e se batem
				no.rotation = base + Vector3(onda * 0.1 * f, 0, 0)
			"jogar":  # 0 = porta, 1 = plaquinha
				no.rotation = base + (Vector3(0, -0.42 * f, 0) if i == 0 else Vector3(0, 0, onda * 0.16 * f))
			"conquistas":  # vento nos papéis
				no.rotation = base + Vector3(-absf(onda) * 0.55 * f, 0, onda * 0.08 * f)
			"configuracoes":  # 0 = TV tremendo; o resto = antenas
				no.rotation = base + (Vector3(0, 0, sin(_tempo * 47.0) * 0.006 * f) if i == 0 else Vector3(0, 0, onda * 0.13 * f))
			"estatisticas":  # 0 = máquina; 1 = alavanca sozinha
				no.rotation = base + (Vector3.ZERO if i == 0 else Vector3(onda * 0.35 * f, 0, cos(_tempo * 3.7) * 0.35 * f))
			"oficina":  # ferramentas no prego; a última é a luminária
				no.rotation = base + (Vector3(onda * 0.2 * f, 0, 0) if i < 6 else Vector3(0, sin(_tempo * 2.2) * 0.12 * f, 0))


func _atualizar_pontos(delta: float) -> void:
	var foco := "" if _selecao else _ponto
	for nome: String in _pontos:
		var info: Dictionary = _pontos[nome]
		var antes: float = info["forca"]
		info["forca"] = move_toward(antes, 1.0 if nome == foco else 0.0, delta * 4.0)
		var f: float = info["forca"]
		(info["luz"] as SpotLight3D).light_energy = (4.5 if nome == "continuar" else 9.0) * f
		if f > 0.0 or antes > 0.0:
			_mexer(nome, f)
	_tela_tv.set_instance_shader_parameter("chiado", 0.12 + 0.75 * float(_pontos["configuracoes"]["forca"]))
	var pisca: float = _pontos["estatisticas"]["forca"]
	_placar.visible = Configuracoes.reduzir_efeitos or pisca < 0.5 or fmod(_tempo, 0.5) < 0.38
	# O resto da loja escurece.
	_escuro = move_toward(_escuro, 1.0 if foco != "" else 0.0, delta * 4.0)
	var luz := 1.0 - ESCURECER * _escuro
	if mudancas.trem > 0.0 and not Configuracoes.reduzir_efeitos:
		luz *= 1.0 - 0.55 * mudancas.trem * float(sin(_tempo * 38.0) * sin(_tempo * 13.0) > 0.1)
	for par: Array in _luzes_da_loja:
		(par[0] as Light3D).light_energy = float(par[1]) * luz
	if _clima and _clima.ambiente:
		if _ambiente_normal < 0.0 and _clima.hora == _clima.hora_fixa:
			_ambiente_normal = _clima.ambiente.environment.ambient_light_energy
		if _ambiente_normal >= 0.0:
			_clima.ambiente.environment.ambient_light_energy = _ambiente_normal * luz


func _atualizar_camera(delta: float) -> void:
	# Chega no objeto em 0,35 s, freando, sem passar do ponto.
	_tempo_camera = minf(_tempo_camera + delta / TEMPO_DA_CAMERA, 1.0)
	var t := 1.0 - pow(1.0 - _tempo_camera, 3.0)
	var alvo := alvo_da_camera(_ponto)
	_pos_camera = (_de_camera[0] as Vector3).lerp(alvo[0], t)
	_olhar_camera = (_de_camera[1] as Vector3).lerp(alvo[1], t)
	var m := smoothstep(0.0, 1.0, _mistura_selecao)
	if m <= 0.001:
		_camera.look_at_from_position(_pos_camera, _olhar_camera, Vector3.UP)
		return
	# Saindo pela porta: até a porta olhando para fora; depois vira para a calçada.
	var fora := fila.visao(delta)
	var porta_pos := Vector3(0, 1.65, -3.6)
	var porta_olhar := Vector3(0, 1.4, -12.0)
	var pos: Vector3
	var olhar: Vector3
	if m < 0.5:
		pos = _pos_camera.lerp(porta_pos, m * 2.0)
		olhar = _olhar_camera.lerp(porta_olhar, m * 2.0)
	else:
		var s := (m - 0.5) * 2.0
		pos = porta_pos.lerp(fora[0], s) + Vector3(sin(s * PI) * 2.2, 0, 0)
		olhar = porta_olhar.lerp(fora[1], smoothstep(0.0, 1.0, s))
	if pos.distance_to(olhar) > 0.01:
		_camera.look_at_from_position(pos, olhar, Vector3.UP)


## Visão geral; com um objeto escolhido, a câmera vira um tanto para ele e avança menos de um metro
## (a loja continua no quadro). Devolve [posição, para onde olha].
func alvo_da_camera(nome: String) -> Array:
	var pos: Vector3 = VISAO_GERAL[0]
	var olhar: Vector3 = VISAO_GERAL[1]
	if not _pontos.has(nome):
		return [pos, olhar]
	var centro: Vector3 = _pontos[nome]["centro"]
	var base := olhar - pos
	var para := centro - pos
	var giro := lerp_angle(atan2(base.x, -base.z), atan2(para.x, -para.z), VIRADA)
	var frente := Vector3(sin(giro), 0, -cos(giro))
	var novo_olhar := pos + frente * Vector2(base.x, base.z).length()
	novo_olhar.y = lerpf(olhar.y, centro.y, 0.3)
	var avanco := Vector3(para.x, 0, para.z).normalized() * APROXIMACAO
	return [pos + avanco, novo_olhar + avanco]
