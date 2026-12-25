class_name ConstrutorDeCenario
extends Node3D
## Base de todas as pistas. Cada pista (scripts/fases/cenarios/*.gd) sobrescreve _construir()
## e usa as ferramentas daqui: chão, blocos, rampas, quarter pipes, half-pipes, bowls
## rebaixados, escadas com corrimão, bancos e bordas grindáveis, carros, caçambas, postes,
## prédios, grafites, perigos, objetos interativos e peças dos kits Kenney (árvores, carros,
## postes, barreiras...). Toda a geometria estática vira uma única malha (desempenho) e um
## único corpo estático com várias formas de colisão; cada peça Kenney vira um MultiMesh.
## A malha de navegação dos zumbis é gerada (assada) a partir dessas colisões.
##
## Texturas: `malha.material` escolhe um ladrilho do atlas do cenário (MAT_*), projetado no
## mundo pelo shader PS1 e tingido pela cor de cada peça.

const COR_CONCRETO := Color(0.46, 0.45, 0.44)
const COR_CONCRETO_ESCURO := Color(0.3, 0.3, 0.31)
const COR_ASFALTO := Color(0.17, 0.17, 0.19)
const COR_METAL := Color(0.55, 0.57, 0.6)
const COR_FERRUGEM := Color(0.45, 0.24, 0.12)
const COR_MADEIRA := Color(0.42, 0.3, 0.18)
const CORES_GRAFITE := [Color(0.95, 0.3, 0.6), Color(0.3, 0.9, 0.95), Color(0.98, 0.85, 0.2),
	Color(0.55, 0.95, 0.3), Color(1.0, 0.45, 0.15), Color(0.7, 0.45, 1.0), Color(0.95, 0.15, 0.15)]
const FRASES_GRAFITE := ["SKATE OR DIE", "BODE", "NÃO PARE DE REMAR", "ZUMBI NÃO ANDA DE SKATE",
	"AQUI JAZ A PISTA", "CORRE!", "VIVA O ASFALTO", "O FIM É RADICAL", "MORDE AQUI", "DEADLINE",
	"SEM CHÃO", "KICKFLIP > BALA", "RIP SKATEPARK", "REMA OU MORRE", "ATÉ O OSSO", "PUNK NÃO MORRE"]

# Ladrilhos do atlas (recursos/texturas/atlas_cenario.png, ver ferramentas/gerar_texturas.py).
const MAT_LISO := -1
const MAT_REBOCO := 0
const MAT_CONCRETO := 1
const MAT_ASFALTO := 2
const MAT_TIJOLO := 3
const MAT_MADEIRA := 4
const MAT_AZULEJO := 5
const MAT_CHAPA := 6
const MAT_GRAMA := 7
const MAT_TERRA := 8
const MAT_ONDULADO := 9
const MAT_BLOQUETE := 10
const MAT_LISTRAS := 11
const MAT_CALCADA := 12
const MAT_PICHADO := 13
const MAT_PEDRA := 14
const MAT_FERRUGEM := 15

## Malha principal (geometria estática opaca).
var malha := MalhaLowPoly.new()
## Malhas que brilham (janelas acesas, lâmpadas, neon), agrupadas por cor.
var malhas_brilho: Dictionary = {}
var corpo: StaticBody3D
var regiao: NavigationRegion3D
## Limites jogáveis no plano XZ.
var limites := Rect2(-55, -55, 110, 110)
## Faixa além dos limites onde ainda dá para andar (área proibida, vigiada pela viatura).
## As paredes invisíveis ficam em limites.grow(margem_externa).
var margem_externa := 0.0
var ponto_inicial := Vector3(0, 0.3, 0)
var rumo_inicial := 0.0
var ponto_arena := Vector3.ZERO
var rng := RandomNumberGenerator.new()
var _luzes_disponiveis := 8
var _objetos: Node3D
## Malhas inteiras à parte (fundo distante): não são divididas em blocos nem fazem sombra.
var malhas_extras: Array[MalhaLowPoly] = []
var luzes: LuzesProximas
## Peças Kenney: caminho do .glb → lista de transformações (viram um MultiMesh cada).
var _pecas: Dictionary = {}
## Planta baixa simplificada para o mini planeta do HUD: pisos [Rect2, y, cor] e volumes
## grandes (prédios, muros altos, contêineres) [centro, tamanho, rotação em graus].
var planta_chao: Array = []
var planta_volumes: Array = []
## Buracos em que se anda de skate (bowls e piscinas secas): são a própria peça, ninguém põe objeto dentro.
var areas_de_manobra: Array[Rect2] = []
## Topos de plataforma em que cabe gente: [área, altura].
var pisos_altos: Array = []
## O que a planta já tem de objeto do lugar (carro, orelhão, mesa, engradado...): [nome, posição].
var objetos_da_planta: Array = []
## Lugar que ficou a céu aberto porque o teto veio abaixo: [nome, área, quantas peças do desabamento se veem].
var desabados: Array = []
## Rampas, quarter pipes e bowls: [tipo, ponto de entrada, rotação, comprimento] (ver MapaDeVazios e OcupacaoDoLugar).
var manobraveis: Array = []
## Lugares para entrar: {"nome", "centro", "meia" (x, z), "rotacao", "portas" (pontos do lado de fora)}.
var lugares: Array = []
## Tudo que enche a fase (linhas de combo, quebráveis, acontecimentos...). Nulo nas pistas bônus.
var recheio: RecheioDaFase
## Prédios do horizonte: [centro no chão, tamanho] (o topo deles também leva pixo).
var predios_do_horizonte: Array = []
## Paredes desenhadas (blocos altos): [centro, tamanho, rotação, faces com janela (1/-1 = ±Z, 2/-2 = ±X), altura
## da última janela, cor]. É onde o pixo pode ficar.
var paredes: Array = []
## Copas das árvores (x, z, raio): não têm colisão, mas tampam a câmera das cenas de chefe.
var copas: Array[Vector3] = []


func _ready() -> void:
	rng.seed = hash(String(name)) + 1337
	_luzes_disponiveis = int(Configuracoes.nivel("luzes_extras", Configuracoes.iluminacao))
	regiao = NavigationRegion3D.new()
	regiao.name = "Navegacao"
	add_child(regiao)
	corpo = StaticBody3D.new()
	corpo.name = "Colisao"
	corpo.collision_layer = Constantes.CAMADA_MUNDO
	corpo.collision_mask = 0
	regiao.add_child(corpo)
	_objetos = Node3D.new()
	_objetos.name = "Objetos"
	add_child(_objetos)
	luzes = LuzesProximas.new()
	luzes.name = "Luzes"
	add_child(luzes)
	_construir()
	if recheio:
		recheio.montar()
	PixosDaFase.new(self).espalhar((get_script() as Script).resource_path.get_file().get_basename())
	_paredes_invisiveis()
	_finalizar_malhas()
	luzes.preparar(_luzes_disponiveis)
	Configuracoes.alterado.connect(luzes.mudar_orcamento_da_iluminacao)


## Sobrescrito por cada pista.
func _construir() -> void:
	pass


func _finalizar_malhas() -> void:
	if malha.tamanho_bloco > 0.0:
		var indice := 0
		for pedaco in malha.construir_blocos(Materiais.cenario()):
			var parte := MeshInstance3D.new()
			parte.name = "Geometria_%d" % indice
			parte.mesh = pedaco
			Pixo.aceitar(parte)
			regiao.add_child(parte)
			indice += 1
	else:
		var instancia := MeshInstance3D.new()
		instancia.name = "Geometria"
		instancia.mesh = malha.construir(Materiais.cenario())
		Pixo.aceitar(instancia)
		regiao.add_child(instancia)
	for extra in malhas_extras:
		var fundo := MeshInstance3D.new()
		fundo.name = "Fundo"
		fundo.mesh = extra.construir(Materiais.cenario())
		fundo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Pixo.aceitar(fundo)
		add_child(fundo)
	for chave in malhas_brilho:
		var dados: Array = malhas_brilho[chave]
		var brilho := MeshInstance3D.new()
		brilho.mesh = (dados[0] as MalhaLowPoly).construir(Materiais.brilhante(dados[1], dados[2]))
		brilho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(brilho)
	for caminho in _pecas:
		var transformacoes: Array = _pecas[caminho]
		for parte in PecasKenney.partes(caminho):
			var multi := MultiMesh.new()
			multi.transform_format = MultiMesh.TRANSFORM_3D
			multi.mesh = parte[0]
			multi.instance_count = transformacoes.size()
			for i in transformacoes.size():
				multi.set_instance_transform(i, (transformacoes[i] as Transform3D) * (parte[1] as Transform3D))
			var multi_instancia := MultiMeshInstance3D.new()
			multi_instancia.name = "Pecas_" + String(caminho).get_file().get_basename()
			multi_instancia.multimesh = multi
			add_child(multi_instancia)


## Peça de um kit Kenney (caminho do .glb), com escala uniforme. `colisao` (tamanho de uma
## caixa apoiada no chão, já em metros) é opcional.
func peca(caminho: String, posicao: Vector3, rotacao_y: float = 0.0, escala: float = 1.0,
		colisao := Vector3.ZERO) -> void:
	var t := Transform3D(Basis(Vector3.UP, deg_to_rad(rotacao_y)).scaled(Vector3.ONE * escala), posicao)
	if not _pecas.has(caminho):
		_pecas[caminho] = []
	_pecas[caminho].append(t)
	if colisao != Vector3.ZERO:
		colisao_caixa(posicao + Vector3(0, colisao.y * 0.5, 0), colisao, rotacao_y)


## Troca o ladrilho da malha principal e devolve o anterior (para restaurar depois).
func _mat(novo: int) -> int:
	var anterior := malha.material
	malha.material = novo
	return anterior


func _malha_brilho(cor: Color, energia: float = 2.0) -> MalhaLowPoly:
	var chave := "%s_%.1f" % [cor.to_html(), energia]
	if not malhas_brilho.has(chave):
		malhas_brilho[chave] = [MalhaLowPoly.new(), cor, energia]
	return malhas_brilho[chave][0]


## O recheio e o tema dele apontam um para o outro: sem soltar aqui, cada visita à fase ficaria na memória.
func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_PREDELETE and recheio:
		recheio.tema = null


## Pontos dos objetos em lote que quebram (ver Quebraveis).
func pontos_que_quebram() -> PackedVector3Array:
	return recheio.quebraveis.pontos() if recheio else PackedVector3Array()


## Assa a malha de navegação (chamado pelo GerenciadorDeFases durante o carregamento).
func assar_navegacao() -> void:
	ligar_trilhos()
	var nav := NavigationMesh.new()
	nav.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav.geometry_collision_mask = Constantes.CAMADA_MUNDO
	nav.cell_size = 0.3
	nav.cell_height = 0.25
	nav.agent_radius = 0.6
	nav.agent_height = 1.75
	nav.agent_max_climb = 0.5
	nav.agent_max_slope = 50.0
	nav.region_min_size = 4.0
	nav.edge_max_error = 1.6
	nav.filter_baking_aabb = AABB(Vector3(limites.position.x - 2, -6, limites.position.y - 2),
		Vector3(limites.size.x + 4, 40, limites.size.y + 4))
	regiao.navigation_mesh = nav
	regiao.bake_navigation_mesh(false)


# --- Colisão ------------------------------------------------------------------------------
func colisao_caixa(centro: Vector3, tamanho: Vector3, rotacao_y: float = 0.0) -> void:
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = tamanho
	forma.shape = caixa
	forma.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(rotacao_y)), centro)
	corpo.add_child(forma)


func colisao_convexa(pontos: PackedVector3Array) -> void:
	var forma := CollisionShape3D.new()
	var convexa := ConvexPolygonShape3D.new()
	convexa.points = pontos
	forma.shape = convexa
	corpo.add_child(forma)


func _paredes_invisiveis() -> void:
	var r := limites.grow(margem_externa)
	var altura := 40.0
	var espessura := 4.0
	var cx := r.get_center().x
	var cz := r.get_center().y
	colisao_caixa(Vector3(cx, altura * 0.5 - 2, r.position.y - espessura * 0.5), Vector3(r.size.x + espessura * 2, altura, espessura))
	colisao_caixa(Vector3(cx, altura * 0.5 - 2, r.end.y + espessura * 0.5), Vector3(r.size.x + espessura * 2, altura, espessura))
	colisao_caixa(Vector3(r.position.x - espessura * 0.5, altura * 0.5 - 2, cz), Vector3(espessura, altura, r.size.y))
	colisao_caixa(Vector3(r.end.x + espessura * 0.5, altura * 0.5 - 2, cz), Vector3(espessura, altura, r.size.y))


# --- Chão --------------------------------------------------------------------------------------
## Chão em ladrilhos com variação de cor (y = altura do topo).
func chao(area: Rect2, y: float, cor_a: Color, cor_b: Color, ladrilho: float = 4.0, espessura: float = 1.0,
		com_colisao := true, material := MAT_CONCRETO) -> void:
	planta_chao.append([area, y, cor_a])
	var anterior := _mat(material)
	var nx := int(ceil(area.size.x / ladrilho))
	var nz := int(ceil(area.size.y / ladrilho))
	for ix in nx:
		for iz in nz:
			var x0 := area.position.x + ix * ladrilho
			var z0 := area.position.y + iz * ladrilho
			var x1 := minf(x0 + ladrilho, area.end.x)
			var z1 := minf(z0 + ladrilho, area.end.y)
			var mistura := rng.randf()
			var cor := cor_a.lerp(cor_b, mistura * mistura)
			if rng.randf() < 0.04:
				cor = cor.darkened(0.1)
			malha.quad(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), cor, Vector3.UP)
	malha.material = anterior
	if com_colisao:
		colisao_caixa(Vector3(area.get_center().x, y - espessura * 0.5, area.get_center().y), Vector3(area.size.x, espessura, area.size.y))


## Faixas já pintadas: [área no chão, altura do chão, camada, cor].
var _faixas: Array = []


## Faixas pintadas no asfalto (sem colisão). Onde duas se cruzam, a de cima sobe uma camada: tinta no mesmo
## plano pisca. Cor igual pode ficar por baixo; cor diferente cobre a que já estava lá.
func faixa(de: Vector3, ate: Vector3, largura: float, cor: Color) -> void:
	var direcao := (ate - de)
	direcao.y = 0.0
	var lateral := direcao.normalized().cross(Vector3.UP) * largura * 0.5
	var area := Rect2(de.x, de.z, 0, 0)
	for p: Vector3 in [de - lateral, de + lateral, ate - lateral, ate + lateral]:
		area = area.expand(Vector2(p.x, p.z))
	var camada := 0
	var ocupadas: Array = []
	for outra: Array in _faixas:
		if absf(outra[1] - de.y) < 0.1 and area.intersects(outra[0]):
			if outra[3] == cor:
				ocupadas.append(outra[2])
			else:
				camada = maxi(camada, int(outra[2]) + 1)
	while camada in ocupadas:
		camada += 1
	_faixas.append([area, de.y, camada, cor])
	var y := Vector3(0, 0.025 + 0.004 * camada, 0)
	malha.quad(de - lateral + y, de + lateral + y, ate + lateral + y, ate - lateral + y, cor, Vector3.UP)


# --- Blocos e obstáculos -----------------------------------------------------------------------
func bloco(centro: Vector3, tamanho: Vector3, cor: Color, rotacao_y: float = 0.0, cor_topo := Color(0, 0, 0, 0),
		com_colisao := true, material := -2) -> void:
	if tamanho.y >= 1.5 and tamanho.x * tamanho.z >= 3.0 and malhas_extras.find(malha) < 0:
		planta_volumes.append([centro, tamanho, rotacao_y])
	var anterior := malha.material
	if material != -2:
		malha.material = material
	malha.caixa(centro, tamanho, cor, Vector3(0, rotacao_y, 0), cor_topo)
	malha.material = anterior
	if com_colisao:
		colisao_caixa(centro, tamanho, rotacao_y)
		if tamanho.y >= 1.0 and malhas_extras.find(malha) < 0:
			paredes.append([centro, tamanho, rotacao_y, [], 0.0, cor])


func _transformacao(posicao: Vector3, rotacao_y: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(rotacao_y)), posicao)


## Rampa de lançamento (kicker). Sobe ao longo do +Z local. `posicao` = início da rampa no chão.
func rampa(posicao: Vector3, rotacao_y: float, largura: float, comprimento: float, altura: float,
		cor: Color = COR_MADEIRA, cor_superficie := Color(0.32, 0.3, 0.28), material := MAT_MADEIRA) -> void:
	var t := _transformacao(posicao, rotacao_y)
	manobraveis.append(["rampa", posicao, rotacao_y, comprimento])
	var perfil := PackedVector2Array([Vector2(0, 0), Vector2(comprimento, 0), Vector2(comprimento, altura)])
	var anterior := _mat(material)
	malha.prisma(perfil, largura, cor, t, cor_superficie)
	malha.material = anterior
	var pontos := PackedVector3Array()
	for p in perfil:
		pontos.append(t * Vector3(-largura * 0.5, p.y, p.x))
		pontos.append(t * Vector3(largura * 0.5, p.y, p.x))
	colisao_convexa(pontos)
	# Coping metálico na borda.
	malha.viga(t * Vector3(-largura * 0.5, altura, comprimento), t * Vector3(largura * 0.5, altura, comprimento),
		Vector2(0.08, 0.08), COR_METAL)


## Quarter pipe: curva que sobe ao longo do +Z local até `angulo_max` graus, com plataforma (deck) atrás.
func quarter_pipe(posicao: Vector3, rotacao_y: float, largura: float, raio: float, angulo_max: float = 52.0,
		deck: float = 2.5, cor: Color = COR_CONCRETO, com_trilho := true, material := MAT_CONCRETO) -> void:
	var t := _transformacao(posicao, rotacao_y)
	manobraveis.append(["quarter", posicao, rotacao_y, 0.0])
	var segmentos := 7
	var arco: Array[Vector2] = []
	for i in segmentos + 1:
		var angulo := deg_to_rad(angulo_max) * float(i) / float(segmentos)
		arco.append(Vector2(raio * sin(angulo), raio * (1.0 - cos(angulo))))
	var topo: Vector2 = arco[segmentos]
	var fim_z := topo.x + deck
	var perfil := PackedVector2Array([Vector2(fim_z, 0), Vector2(fim_z, topo.y), Vector2(topo.x, topo.y)])
	for i in range(segmentos, -1, -1):
		if i == segmentos:
			continue
		perfil.append(arco[i])
	var anterior := _mat(material)
	malha.prisma(perfil, largura, cor.darkened(0.15), t, cor)
	malha.material = anterior
	# Colisão: uma peça convexa por segmento do arco + o deck.
	for i in segmentos:
		var a: Vector2 = arco[i]
		var b: Vector2 = arco[i + 1]
		var pontos := PackedVector3Array()
		for lado in [-0.5, 0.5]:
			pontos.append(t * Vector3(largura * lado, a.y, a.x))
			pontos.append(t * Vector3(largura * lado, b.y, b.x))
			pontos.append(t * Vector3(largura * lado, 0.0, b.x))
			pontos.append(t * Vector3(largura * lado, 0.0, a.x))
		colisao_convexa(pontos)
	var centro_deck := t * Vector3(0, topo.y * 0.5, topo.x + deck * 0.5)
	colisao_caixa(centro_deck, Vector3(largura, topo.y, deck), rotacao_y)
	if com_trilho:
		var a := t * Vector3(-largura * 0.5 + 0.3, topo.y + 0.04, topo.x + 0.05)
		var b := t * Vector3(largura * 0.5 - 0.3, topo.y + 0.04, topo.x + 0.05)
		malha.viga(a, b, Vector2(0.1, 0.1), COR_METAL)
		trilho(a + Vector3(0, 0.05, 0), b + Vector3(0, 0.05, 0), "Coping")


## Funbox: caixa com rampas nas duas pontas e bordas grindáveis.
func funbox(centro: Vector3, rotacao_y: float, largura: float, comprimento: float, altura: float,
		cor: Color = COR_CONCRETO) -> void:
	var t := _transformacao(centro, rotacao_y)
	var comp_rampa := altura / tan(deg_to_rad(28.0))
	bloco(centro + Vector3(0, altura * 0.5, 0), Vector3(largura, altura, comprimento), cor, rotacao_y, cor.lightened(0.08), true, MAT_CONCRETO)
	rampa(t * Vector3(0, 0, -comprimento * 0.5 - comp_rampa), rotacao_y, largura, comp_rampa, altura, cor.darkened(0.1), cor, MAT_CONCRETO)
	rampa(t * Vector3(0, 0, comprimento * 0.5 + comp_rampa), rotacao_y + 180.0, largura, comp_rampa, altura, cor.darkened(0.1), cor, MAT_CONCRETO)
	for lado in [-1.0, 1.0]:
		var a := t * Vector3(lado * (largura * 0.5 - 0.05), altura + 0.03, -comprimento * 0.5)
		var b := t * Vector3(lado * (largura * 0.5 - 0.05), altura + 0.03, comprimento * 0.5)
		malha.viga(a, b, Vector2(0.08, 0.08), COR_METAL)
		trilho(a + Vector3(0, 0.04, 0), b + Vector3(0, 0.04, 0), "Borda")


## Escada que desce ao longo do +Z local, com corrimão central grindável.
## A colisão é uma rampa lisa (o skate desliza; os degraus são visuais).
func escada(posicao: Vector3, rotacao_y: float, largura: float, degraus: int, altura_degrau: float = 0.22,
		profundidade: float = 0.42, cor: Color = COR_CONCRETO) -> void:
	var t := _transformacao(posicao, rotacao_y)
	var altura_total := degraus * altura_degrau
	var comprimento := degraus * profundidade
	var anterior := _mat(MAT_CONCRETO)
	for i in degraus:
		var y := altura_total - (i + 1) * altura_degrau
		var z := i * profundidade
		malha.caixa(t * Vector3(0, y * 0.5 + altura_degrau * 0.5, z + profundidade * 0.5),
			Vector3(largura, y + altura_degrau, profundidade), cor.darkened(0.04 * (i % 2)), Vector3(0, rotacao_y, 0))
	malha.material = anterior
	var pontos := PackedVector3Array()
	for lado in [-0.5, 0.5]:
		pontos.append(t * Vector3(largura * lado, altura_total, 0))
		pontos.append(t * Vector3(largura * lado, 0.0, comprimento))
		pontos.append(t * Vector3(largura * lado, 0.0, 0))
	colisao_convexa(pontos)
	var altura_corrimao := 0.85
	var a := t * Vector3(0, altura_total + altura_corrimao, -0.3)
	var b := t * Vector3(0, altura_corrimao, comprimento + 0.3)
	malha.viga(a, b, Vector2(0.07, 0.07), COR_METAL)
	for k in [0.1, 0.5, 0.9]:
		var p := a.lerp(b, k)
		malha.viga(p, Vector3(p.x, p.y - altura_corrimao, p.z), Vector2(0.06, 0.06), COR_METAL.darkened(0.2))
	trilho(a + Vector3(0, 0.05, 0), b + Vector3(0, 0.05, 0), "Corrimão")


## Plataforma elevada (para escadas e quarter pipes) com colisão.
func plataforma(centro: Vector3, tamanho: Vector3, cor: Color = COR_CONCRETO, rotacao_y: float = 0.0,
		material := MAT_CONCRETO) -> void:
	bloco(centro + Vector3(0, tamanho.y * 0.5, 0), tamanho, cor, rotacao_y, cor.lightened(0.06), true, material)
	var meia := Vector2(tamanho.x, tamanho.z) * 0.5
	if absf(sin(deg_to_rad(rotacao_y))) > 0.7:
		meia = Vector2(meia.y, meia.x)
	pisos_altos.append([Rect2(Vector2(centro.x, centro.z) - meia, meia * 2.0), centro.y + tamanho.y])


## Corrimão solto (dois postes + cano) entre dois pontos no chão.
func corrimao(de: Vector3, ate: Vector3, altura: float = 0.6) -> void:
	var a := de + Vector3(0, altura, 0)
	var b := ate + Vector3(0, altura, 0)
	malha.viga(a, b, Vector2(0.07, 0.07), COR_METAL)
	malha.viga(de, a, Vector2(0.06, 0.06), COR_METAL.darkened(0.25))
	malha.viga(ate, b, Vector2(0.06, 0.06), COR_METAL.darkened(0.25))
	trilho(a + Vector3(0, 0.05, 0), b + Vector3(0, 0.05, 0), "Corrimão")


## Banco de concreto grindável.
func banco(centro: Vector3, rotacao_y: float, comprimento: float = 3.5, cor: Color = COR_CONCRETO) -> void:
	var t := _transformacao(centro, rotacao_y)
	bloco(centro + Vector3(0, 0.25, 0), Vector3(comprimento, 0.5, 0.7), cor, rotacao_y, cor.lightened(0.1), true, MAT_CONCRETO)
	for lado in [-1.0, 1.0]:
		var a := t * Vector3(-comprimento * 0.5, 0.52, lado * 0.33)
		var b := t * Vector3(comprimento * 0.5, 0.52, lado * 0.33)
		malha.viga(a, b, Vector2(0.05, 0.05), COR_METAL)
	trilho(t * Vector3(-comprimento * 0.5, 0.56, 0.33), t * Vector3(comprimento * 0.5, 0.56, 0.33), "Borda")
	trilho(t * Vector3(-comprimento * 0.5, 0.56, -0.33), t * Vector3(comprimento * 0.5, 0.56, -0.33), "Borda")


## Gap nomeado (ver Gap): caixa do vão com o centro no chão da decolagem, girada em Y.
func gap(centro: Vector3, tamanho: Vector3, rotacao_y: float, nome: String, pontos := 800) -> Gap:
	var novo := Gap.new()
	novo.name = "Gap_%d" % _objetos.get_child_count()
	novo.tamanho = tamanho
	novo.nome_do_gap = nome
	novo.pontos = pontos
	return ponto_do_mundo(novo, centro, rotacao_y) as Gap


## Coloca um ponto do mundo (lançador, destrutível, NPC...): a posição vem antes de entrar na
## árvore, porque alguns montam trilhos e colisões no _ready.
func ponto_do_mundo(novo: PontoDoMundo, posicao: Vector3, rotacao_y := 0.0) -> PontoDoMundo:
	novo.position = posicao
	novo.rotation.y = deg_to_rad(rotacao_y)
	_objetos.add_child(novo)
	return novo


## Grava quais trilhos da pista formam linhas (o ollie de um cai no outro).
func ligar_trilhos() -> void:
	Trilho.ligar_linhas(find_children("*", "Trilho", true, false))


func trilho(a: Vector3, b: Vector3, nome: String = "Corrimão") -> Trilho:
	var novo := Trilho.new()
	novo.name = "Trilho_%d" % _objetos.get_child_count()
	novo.ponto_a = a
	novo.ponto_b = b
	novo.nome_superficie = nome
	novo.tipo_trilho = tipo_de_trilho(a, b, nome)
	_objetos.add_child(novo)
	return novo


## Sorteio fixo (pela posição) do tipo do trilho: metal pode enferrujar; qualquer um pode
## estar torto. Bordas curtas de banco ficam normais quase sempre.
## A chance cresce com o índice da fase: as últimas pistas têm mais trilhos difíceis.
func tipo_de_trilho(a: Vector3, b: Vector3, nome: String) -> Trilho.TipoDeTrilho:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash(Vector3i(a.round())) ^ hash(Vector3i(b.round())) ^ hash(name)
	var dificuldade := clampf(0.2 + (Corrida.indice_fase + Corrida.ciclo * BancoDeDados.total_de_fases()) * 0.05, 0.2, 0.45)
	if a.distance_to(b) < 4.0:
		dificuldade *= 0.4
	var sorte := sorteio.randf()
	if sorte < dificuldade * 0.55 and nome != "Borda":
		return Trilho.TipoDeTrilho.ENFERRUJADO
	if sorte < dificuldade:
		return Trilho.TipoDeTrilho.TORTO
	return Trilho.TipoDeTrilho.NORMAL


# --- Props urbanos ---------------------------------------------------------------------------------
## Carro abandonado (com colisão). `destruido` amassa e queima.
func carro(centro: Vector3, rotacao_y: float, cor: Color, destruido := false) -> void:
	var t := _transformacao(centro, rotacao_y)
	var m := malha
	var antigo := m.base
	m.base = t
	var lataria := cor.darkened(0.45) if destruido else cor
	m.caixa(Vector3(0, 0.55, 0), Vector3(1.8, 0.6, 4.2), lataria)
	m.caixa(Vector3(0, 1.05, -0.2), Vector3(1.6, 0.5, 2.2), lataria.darkened(0.1))
	m.caixa(Vector3(0, 1.06, 0.92), Vector3(1.5, 0.42, 0.05), Color(0.15, 0.2, 0.25))  # para-brisa
	m.caixa(Vector3(0, 1.06, -1.32), Vector3(1.5, 0.42, 0.05), Color(0.15, 0.2, 0.25))
	for lado in [-1.0, 1.0]:
		m.caixa(Vector3(lado * 0.81, 1.05, -0.2), Vector3(0.05, 0.38, 1.9), Color(0.12, 0.15, 0.18))
		for frente in [-1.3, 1.3]:
			m.cilindro(Vector3(lado * 0.85, 0.32, frente), 0.32, 0.22, 7, Color(0.08, 0.08, 0.08), Vector3(0, 0, 90))
	m.caixa(Vector3(0.55, 0.6, 2.11), Vector3(0.3, 0.12, 0.03), Color(0.9, 0.85, 0.6))
	m.caixa(Vector3(-0.55, 0.6, 2.11), Vector3(0.3, 0.12, 0.03), Color(0.9, 0.85, 0.6))
	m.caixa(Vector3(0.6, 0.65, -2.11), Vector3(0.25, 0.12, 0.03), Color(0.7, 0.05, 0.05))
	m.caixa(Vector3(-0.6, 0.65, -2.11), Vector3(0.25, 0.12, 0.03), Color(0.7, 0.05, 0.05))
	if destruido:
		m.caixa(Vector3(0.3, 1.32, 0.2), Vector3(0.7, 0.05, 0.8), Color(0.05, 0.05, 0.05))
	m.base = antigo
	colisao_caixa(centro + Vector3(0, 0.7, 0), Vector3(1.8, 1.3, 4.2), rotacao_y)
	if destruido and rng.randf() < 0.5:
		fogueira(t * Vector3(0, 1.4, 0.4), 0.6)


func cacamba(centro: Vector3, rotacao_y: float, cor: Color = Color(0.2, 0.35, 0.22)) -> void:
	objetos_da_planta.append(["caçamba", centro])
	var t := _transformacao(centro, rotacao_y)
	malha.caixa(centro + Vector3(0, 0.7, 0), Vector3(2.0, 1.4, 1.3), cor, Vector3(0, rotacao_y, 0))
	malha.caixa(t * Vector3(0, 1.45, -0.1), Vector3(2.05, 0.1, 1.2), cor.darkened(0.3), Vector3(8, rotacao_y, 0))
	malha.caixa(t * Vector3(0, 1.1, 0.66), Vector3(1.0, 0.25, 0.04), Color(0.9, 0.8, 0.2))
	colisao_caixa(centro + Vector3(0, 0.75, 0), Vector3(2.0, 1.5, 1.3), rotacao_y)


func barril(centro: Vector3, cor: Color = Color(0.5, 0.18, 0.1), com_fogo := false) -> void:
	malha.cilindro(centro, 0.33, 0.95, 8, cor)
	malha.cilindro(centro + Vector3(0, 0.3, 0), 0.345, 0.06, 8, cor.darkened(0.3))
	malha.cilindro(centro + Vector3(0, 0.65, 0), 0.345, 0.06, 8, cor.darkened(0.3))
	colisao_caixa(centro + Vector3(0, 0.48, 0), Vector3(0.62, 0.96, 0.62))
	if com_fogo:
		fogueira(centro + Vector3(0, 0.95, 0), 0.4)


func pneus(centro: Vector3, quantidade: int = 3) -> void:
	for i in quantidade:
		malha.cilindro(centro + Vector3(rng.randf_range(-0.05, 0.05), i * 0.26, rng.randf_range(-0.05, 0.05)),
			0.42, 0.25, 8, Color(0.07, 0.07, 0.08))
	colisao_caixa(centro + Vector3(0, quantidade * 0.13, 0), Vector3(0.8, quantidade * 0.26, 0.8))


func cone(centro: Vector3) -> void:
	malha.cilindro(centro, 0.2, 0.55, 6, Color(1.0, 0.45, 0.1), Vector3.ZERO, 0.03)
	malha.cilindro(centro + Vector3(0, 0.25, 0), 0.115, 0.08, 6, Color(0.95, 0.95, 0.9), Vector3.ZERO, 0.1)
	malha.caixa(centro + Vector3(0, 0.02, 0), Vector3(0.45, 0.04, 0.45), Color(0.9, 0.4, 0.08))


func saco_de_lixo(centro: Vector3) -> void:
	malha.esfera(centro + Vector3(0, 0.25, 0), Vector3(0.35, 0.28, 0.3), Color(0.08, 0.08, 0.1), 6, 3)


func arvore_morta(base: Vector3, altura: float = 4.5) -> void:
	var cor := Color(0.18, 0.13, 0.1)
	malha.cilindro(base, 0.22, altura, 6, cor, Vector3.ZERO, 0.1)
	for i in 4:
		var angulo := rng.randf() * TAU
		var inicio := base + Vector3(0, altura * rng.randf_range(0.45, 0.9), 0)
		var fim := inicio + Vector3(cos(angulo) * 1.4, rng.randf_range(0.4, 1.2), sin(angulo) * 1.4)
		malha.viga(inicio, fim, Vector2(0.09, 0.09), cor)
	colisao_caixa(base + Vector3(0, altura * 0.5, 0), Vector3(0.45, altura, 0.45))


## Poste de luz. Gasta uma luz dinâmica do orçamento da qualidade gráfica.
func poste(base: Vector3, cor_luz := Color(1.0, 0.75, 0.45), altura: float = 5.0, rotacao_y: float = 0.0) -> void:
	var t := _transformacao(base, rotacao_y)
	malha.cilindro(base, 0.09, altura, 6, Color(0.22, 0.23, 0.25))
	var ponta := t * Vector3(0, altura, 0.9)
	malha.viga(base + Vector3(0, altura, 0), ponta, Vector2(0.07, 0.07), Color(0.22, 0.23, 0.25))
	_malha_brilho(cor_luz, 3.0).caixa(ponta - Vector3(0, 0.1, 0), Vector3(0.35, 0.1, 0.5), Color.WHITE)
	colisao_caixa(base + Vector3(0, altura * 0.5, 0), Vector3(0.25, altura, 0.25))
	luz(ponta - Vector3(0, 0.4, 0), cor_luz, 11.0, 1.6)


## Ponto de luz dinâmica. Só os mais próximos da câmera acendem de verdade (LuzesProximas),
## dentro do orçamento de luzes da qualidade gráfica.
func luz(posicao: Vector3, cor: Color, alcance: float, energia: float) -> void:
	luzes.registrar(posicao, cor, alcance, energia)


func fogueira(posicao: Vector3, tamanho: float = 0.5) -> void:
	var fogo := CPUParticles3D.new()
	fogo.amount = int(10 + tamanho * 14)
	fogo.lifetime = 0.8
	fogo.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	fogo.emission_sphere_radius = tamanho * 0.6
	fogo.direction = Vector3.UP
	fogo.spread = 12.0
	fogo.gravity = Vector3(0, 2.5, 0)
	fogo.initial_velocity_min = 0.6
	fogo.initial_velocity_max = 1.6
	fogo.scale_amount_min = 0.6
	fogo.scale_amount_max = 1.4
	var rampa_cor := Gradient.new()
	rampa_cor.set_color(0, Color(1.0, 0.85, 0.3, 1.0))
	rampa_cor.set_color(1, Color(0.8, 0.15, 0.05, 0.0))
	fogo.color_ramp = rampa_cor
	fogo.mesh = Materiais.malha_particula(0.35 * tamanho + 0.15, true)
	fogo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_objetos.add_child(fogo)
	fogo.global_position = posicao
	luz(posicao + Vector3(0, 0.5, 0), Color(1.0, 0.5, 0.15), 7.0, 1.4)


## Prédio (fachada com janelas; algumas acesas) — normalmente nas bordas da pista.
func predio(centro_base: Vector3, tamanho: Vector3, cor: Color, rotacao_y: float = 0.0, chance_janela_acesa: float = 0.12,
		material := MAT_REBOCO, faces: Array = [1.0, -1.0]) -> void:
	var t := _transformacao(centro_base, rotacao_y)
	bloco(centro_base + Vector3(0, tamanho.y * 0.5, 0), tamanho, cor, rotacao_y, cor.darkened(0.2), true, material)
	paredes[-1][3] = faces
	var andares := int(tamanho.y / 3.2)
	for andar in andares:
		if 1.8 + andar * 3.2 <= tamanho.y - 0.8:
			paredes[-1][4] = 2.6 + andar * 3.2
	var colunas := int(tamanho.x / 2.6)
	# Janelas: um quad colado em cada fachada pedida (1 = +Z local, -1 = -Z local).
	var anterior := _mat(MAT_LISO)
	for face: float in faces:
		var normal := t.basis.z * face
		for andar in andares:
			for coluna in colunas:
				var x := -tamanho.x * 0.5 + (coluna + 0.5) * tamanho.x / colunas
				var y := 1.8 + andar * 3.2
				if y > tamanho.y - 0.8:
					continue
				var z := face * (tamanho.z * 0.5 + 0.09)
				var acesa := rng.randf() < chance_janela_acesa
				var alvo := _malha_brilho(Color(1.0, 0.72, 0.35), 1.6) if acesa else malha
				var cor_janela := Color.WHITE if acesa else Color(0.08, 0.09, 0.11)
				alvo.quad(t * Vector3(x - 0.55, y - 0.7, z), t * Vector3(x + 0.55, y - 0.7, z), t * Vector3(x + 0.55, y + 0.7, z),
					t * Vector3(x - 0.55, y + 0.7, z), cor_janela, normal)
	malha.material = anterior


## Topos de parede já erguidos: [área no chão, altura].
var _topos: Array = []


## Quanto baixar o topo desta parede para não ficar no mesmo plano do topo de uma vizinha (quina que pisca).
func _desnivel(de: Vector3, ate: Vector3, topo: float, espessura: float) -> float:
	var area := Rect2(de.x, de.z, 0, 0).expand(Vector2(ate.x, ate.z)).grow(espessura * 0.5)
	var baixar := 0.0
	var mudou := true
	while mudou:
		mudou = false
		for outro: Array in _topos:
			if absf(outro[1] - (topo - baixar)) < 0.006 and area.intersects(outro[0]):
				baixar += 0.012
				mudou = true
	_topos.append([area, topo - baixar])
	return baixar


## Muro (com colisão) entre dois pontos.
func muro(de: Vector3, ate: Vector3, altura: float, cor: Color, espessura: float = 0.4, material := MAT_PICHADO) -> void:
	var meio := (de + ate) * 0.5
	var direcao := ate - de
	var comprimento := Vector2(direcao.x, direcao.z).length()
	var rotacao := rad_to_deg(atan2(direcao.x, direcao.z)) + 90.0
	altura -= _desnivel(de, ate, de.y + altura, espessura)
	bloco(meio + Vector3(0, altura * 0.5, 0), Vector3(comprimento, altura, espessura), cor, rotacao, cor.darkened(0.2), true, material)


## Alambrado (grade) entre dois pontos, com postes.
func alambrado(de: Vector3, ate: Vector3, altura: float = 2.4) -> void:
	var cor := Color(0.4, 0.42, 0.45)
	var direcao := ate - de
	var comprimento := direcao.length()
	var postes := int(comprimento / 3.0) + 1
	for i in postes + 1:
		var p := de.lerp(ate, float(i) / postes)
		malha.cilindro(p, 0.05, altura, 5, cor)
	for y in [0.1, altura * 0.5, altura]:
		malha.viga(de + Vector3(0, y, 0), ate + Vector3(0, y, 0), Vector2(0.04, 0.04), cor)
	# "Tela" em diagonais.
	var passos := int(comprimento / 0.8)
	for i in passos:
		var a := de.lerp(ate, float(i) / passos)
		var b := de.lerp(ate, float(i + 1) / passos)
		malha.viga(a + Vector3(0, 0.1, 0), b + Vector3(0, altura, 0), Vector2(0.015, 0.015), cor.darkened(0.2))
	var meio := (de + ate) * 0.5
	var rotacao := rad_to_deg(atan2(direcao.x, direcao.z)) + 90.0
	colisao_caixa(meio + Vector3(0, altura * 0.5, 0), Vector3(comprimento, altura, 0.15), rotacao)


## Pixo na parede (Decal). `rotacao_y` define para onde ele "olha"; `tamanho` / 100 = altura aproximada em metros.
## O nome da fase sai em letra gorda (bomb); o resto é pixação, de uma cor só.
func grafite(posicao: Vector3, rotacao_y: float, texto: String = "", tamanho: int = 160, cor := Color(0, 0, 0, 0), fundura := Pixo.FUNDURA) -> Decal:
	if texto == "":
		texto = FRASES_GRAFITE[rng.randi() % FRASES_GRAFITE.size()]
	if cor.a == 0.0:
		rng.randi()
	# O sorteio do lugar depende da ordem das jogadas: estas 26 mantêm a planta de sempre.
	for i in 26:
		rng.randf_range(0.0, 1.0)
	var id := Pixo.apelido(texto)
	var gordo := Pixo.existe("bomb", id)
	var sorte := absi(hash(texto + str(posicao.snapped(Vector3.ONE))))
	var tinta: Color = Color.WHITE if gordo else [Pixo.PRETO, Pixo.PRETO, Pixo.PRETO, Pixo.VERMELHO, Pixo.PRETO, Pixo.BRANCO][sorte % 6]
	var d := Pixo.criar("bomb" if gordo else "pixo", id, tamanho * (0.0082 if gordo else 0.0076), tinta, 1.0, fundura)
	_objetos.add_child(d)
	d.global_transform = Transform3D(Pixo.base_da_parede(rotacao_y, float(sorte % 70) * 0.1 - 3.5 if not gordo else 0.0), posicao)
	d.set_meta("principal", true)
	return d


## Onde já há letra na parede (pixo ou placa): o recheio não põe nada por cima.
func textos_na_parede() -> Array[Vector3]:
	var lista: Array[Vector3] = []
	for r: Node3D in _objetos.find_children("*", "Label3D", true, false):
		lista.append(r.global_position)
	for d: Decal in _objetos.find_children("*", "Decal", true, false):
		if d.has_meta("principal"):
			lista.append(d.global_position)
	return lista


## Placa com texto (lojas, avisos).
func placa(posicao: Vector3, rotacao_y: float, texto: String, cor_fundo: Color, cor_texto: Color, largura: float = 4.0,
		brilha := false, escala_texto := 1.0) -> void:
	var alvo := _malha_brilho(cor_fundo, 1.2) if brilha else malha
	alvo.caixa(posicao, Vector3(largura, 0.9 * maxf(1.0, escala_texto * 0.8), 0.12), cor_fundo if not brilha else Color.WHITE, Vector3(0, rotacao_y, 0))
	var rotulo := Label3D.new()
	rotulo.text = texto
	rotulo.font = TemaDaInterface.fonte_titulo()
	rotulo.font_size = 64
	rotulo.outline_size = 0
	rotulo.modulate = cor_texto
	rotulo.pixel_size = 0.0085 * escala_texto
	rotulo.double_sided = false
	rotulo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	rotulo.rotation = Vector3(0, deg_to_rad(rotacao_y), 0)
	_objetos.add_child(rotulo)
	var t := _transformacao(posicao, rotacao_y)
	rotulo.global_position = t * Vector3(0, 0, 0.07)


# --- Perigos e interativos ----------------------------------------------------------------------------
func perigo(posicao: Vector3, raio: float, dps: float, tipo: String = "toxico") -> ZonaDePerigo:
	var zona := ZonaDePerigo.new()
	zona.raio = raio
	zona.dano_por_segundo = dps
	zona.tipo = tipo
	_objetos.add_child(zona)
	zona.global_position = posicao
	return zona


func interativo(tipo: Interativo.Tipo, posicao: Vector3, rotacao_y: float = 0.0) -> Interativo:
	var cenas := ["res://cenas/itens/caixa_de_suprimentos.tscn", "res://cenas/itens/muro_de_grafite.tscn"]
	var novo := (load(cenas[tipo]) as PackedScene).instantiate() as Interativo
	novo.tipo = tipo
	_objetos.add_child(novo)
	novo.global_position = posicao
	novo.rotation.y = deg_to_rad(rotacao_y)
	return novo


## Espalha props aleatórios (lixo, cones, pneus) evitando a área central e as rotas de skate.
func espalhar_entulho(quantidade: int, area: Rect2, evitar: Array[Rect2] = []) -> void:
	for i in quantidade:
		var p := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		var bloqueado := false
		for r in evitar:
			if r.has_point(Vector2(p.x, p.z)):
				bloqueado = true
				break
		if bloqueado:
			continue
		match rng.randi() % 4:
			0: saco_de_lixo(p)
			1: cone(p)
			2: pneus(p, rng.randi_range(1, 3))
			3: malha.caixa(p + Vector3(0, 0.03, 0), Vector3(rng.randf_range(0.4, 1.2), 0.06, rng.randf_range(0.3, 0.9)),
				Color(0.25, 0.22, 0.2), Vector3(0, rng.randf() * 180.0, 0))


# --- Peças de pista novas (v2) --------------------------------------------------------------------
## Chão com um buraco retangular (para bowls e valetas rebaixados): quatro faixas com colisão.
func chao_com_buraco(area: Rect2, buraco: Rect2, y: float, cor_a: Color, cor_b: Color, ladrilho: float = 4.0,
		material := MAT_CONCRETO) -> void:
	var faixas := [
		Rect2(area.position.x, area.position.y, area.size.x, buraco.position.y - area.position.y),
		Rect2(area.position.x, buraco.end.y, area.size.x, area.end.y - buraco.end.y),
		Rect2(area.position.x, buraco.position.y, buraco.position.x - area.position.x, buraco.size.y),
		Rect2(buraco.end.x, buraco.position.y, area.end.x - buraco.end.x, buraco.size.y),
	]
	for f: Rect2 in faixas:
		if f.size.x > 0.05 and f.size.y > 0.05:
			chao(f, y, cor_a, cor_b, ladrilho, 1.0, true, material)


## Retângulo ocupado por um bowl (para o buraco do chão).
static func area_do_bowl(centro: Vector3, meia: Vector2) -> Rect2:
	return Rect2(centro.x - meia.x, centro.z - meia.y, meia.x * 2.0, meia.y * 2.0)


## Bowl rebaixado ("piscina"): buraco de cantos arredondados com fundo plano em -profundidade e
## paredes em curva de transição (até `angulo_max`, dentro do limite de chão do skate e dos
## zumbis) que sobem até a borda, com faixa de azulejo e coping grindável nos lados retos.
## Também fecha os cantos entre o retângulo do buraco e as curvas. O chão ao redor é feito por
## quem chama, com chao_com_buraco(..., area_do_bowl(centro, meia)).
func bowl(centro: Vector3, meia: Vector2, raio_canto: float, profundidade: float, cor_parede: Color,
		cor_fundo: Color, cor_borda: Color, angulo_max := 46.0) -> void:
	areas_de_manobra.append(area_do_bowl(centro, meia))
	manobraveis.append(["bowl", centro - Vector3(0, profundidade, 0)])
	var th := deg_to_rad(angulo_max)
	var r := profundidade / (1.0 - cos(th))
	var largura_transicao := r * sin(th)
	raio_canto = maxf(raio_canto, largura_transicao + 0.8)
	var n_arco := 6
	var n_perfil := 6
	var cantos := [Vector2(meia.x - raio_canto, meia.y - raio_canto), Vector2(-(meia.x - raio_canto), meia.y - raio_canto),
		Vector2(-(meia.x - raio_canto), -(meia.y - raio_canto)), Vector2(meia.x - raio_canto, -(meia.y - raio_canto))]
	var contorno: Array = []
	for i in 4:
		for k in n_arco + 1:
			var angulo := deg_to_rad(i * 90.0 + 90.0 * k / n_arco)
			contorno.append([cantos[i], Vector2(cos(angulo), sin(angulo))])
	var ponto := func(j: int, k: int) -> Vector3:
		var teta := th * float(k) / n_perfil
		var recuo := largura_transicao - r * sin(teta)
		var dados: Array = contorno[j % contorno.size()]
		var p2: Vector2 = dados[0] + dados[1] * (raio_canto - recuo)
		return Vector3(centro.x + p2.x, centro.y - profundidade + r * (1.0 - cos(teta)), centro.z + p2.y)
	var anterior := malha.material
	for j in contorno.size():
		for k in n_perfil:
			var a: Vector3 = ponto.call(j, k)
			var b: Vector3 = ponto.call(j + 1, k)
			var c: Vector3 = ponto.call(j + 1, k + 1)
			var d: Vector3 = ponto.call(j, k + 1)
			var topo := k == n_perfil - 1
			malha.material = MAT_AZULEJO if topo else MAT_CONCRETO
			malha.quad(a, b, c, d, cor_borda.lightened(0.25) if topo else cor_parede, Vector3.UP)
			colisao_convexa(PackedVector3Array([a, b, c, d, a + Vector3(0, -0.7, 0), b + Vector3(0, -0.7, 0),
				c + Vector3(0, -0.7, 0), d + Vector3(0, -0.7, 0)]))
	# Fundo.
	malha.material = MAT_CONCRETO
	var fundo := Vector3(centro.x, centro.y - profundidade, centro.z)
	for j in contorno.size():
		malha.triangulo(fundo, ponto.call(j + 1, 0), ponto.call(j, 0), cor_fundo)
	colisao_caixa(fundo - Vector3(0, 0.5, 0), Vector3((meia.x - largura_transicao) * 2.0, 1.0, (meia.y - largura_transicao) * 2.0))
	# Cantos entre o retângulo do buraco e a borda curva.
	var quinas := [Vector2(meia.x, meia.y), Vector2(-meia.x, meia.y), Vector2(-meia.x, -meia.y), Vector2(meia.x, -meia.y)]
	for i in 4:
		var q := Vector3(centro.x + quinas[i].x, centro.y, centro.z + quinas[i].y)
		for k in n_arco:
			var p1: Vector3 = ponto.call(i * (n_arco + 1) + k, n_perfil)
			var p2: Vector3 = ponto.call(i * (n_arco + 1) + k + 1, n_perfil)
			malha.triangulo(q, p1, p2, cor_borda)
			malha.triangulo(q, p2, p1, cor_borda)
			colisao_convexa(PackedVector3Array([q, p1, p2, q + Vector3(0, -1, 0), p1 + Vector3(0, -1, 0), p2 + Vector3(0, -1, 0)]))
	malha.material = anterior
	# Coping: cano em toda a borda; trilho grindável nos lados retos.
	for j in contorno.size():
		var a: Vector3 = ponto.call(j, n_perfil)
		var b: Vector3 = ponto.call(j + 1, n_perfil)
		malha.viga(a + Vector3(0, 0.02, 0), b + Vector3(0, 0.02, 0), Vector2(0.09, 0.09), COR_METAL)
		if j % (n_arco + 1) == n_arco and a.distance_to(b) > 1.5:
			trilho(a + Vector3(0, 0.08, 0), b + Vector3(0, 0.08, 0), "Coping do bowl")


## Half-pipe: dois quarter pipes frente a frente com um plano no meio (largura ao longo de X local).
func half_pipe(centro: Vector3, rotacao_y: float, largura: float, plano: float, raio: float,
		angulo := 52.0, deck := 2.5, cor := COR_CONCRETO) -> void:
	var t := _transformacao(centro, rotacao_y)
	quarter_pipe(t * Vector3(0, 0, plano * 0.5), rotacao_y, largura, raio, angulo, deck, cor)
	quarter_pipe(t * Vector3(0, 0, -plano * 0.5), rotacao_y + 180.0, largura, raio, angulo, deck, cor)


## Ledge (borda de concreto grindável) entre dois pontos no chão.
func ledge(de: Vector3, ate: Vector3, altura: float = 0.45, largura: float = 0.8, cor := COR_CONCRETO) -> void:
	var meio := (de + ate) * 0.5
	var direcao := ate - de
	var comprimento := Vector2(direcao.x, direcao.z).length()
	var rotacao := rad_to_deg(atan2(direcao.x, direcao.z)) + 90.0
	bloco(meio + Vector3(0, altura * 0.5, 0), Vector3(comprimento, altura, largura), cor, rotacao, cor.lightened(0.12), true, MAT_CONCRETO)
	var t := _transformacao(meio, rotacao)
	for lado in [-1.0, 1.0]:
		var a := t * Vector3(-comprimento * 0.5, altura + 0.02, lado * (largura * 0.5 - 0.03))
		var b := t * Vector3(comprimento * 0.5, altura + 0.02, lado * (largura * 0.5 - 0.03))
		malha.viga(a, b, Vector2(0.05, 0.05), COR_METAL)
		trilho(a + Vector3(0, 0.04, 0), b + Vector3(0, 0.04, 0), "Ledge")


## Canteiro de concreto com grama e uma árvore; as bordas são grindáveis.
func canteiro(centro: Vector3, tamanho: Vector2, rotacao_y := 0.0, cor := COR_CONCRETO, cor_grama := Color(0.3, 0.6, 0.22),
		com_arvore := true) -> void:
	var t := _transformacao(centro, rotacao_y)
	var altura := 0.5
	for lado in [-1.0, 1.0]:
		ledge(t * Vector3(-tamanho.x * 0.5, 0, lado * (tamanho.y * 0.5 - 0.2)), t * Vector3(tamanho.x * 0.5, 0, lado * (tamanho.y * 0.5 - 0.2)), altura, 0.4, cor)
		bloco(t * Vector3(lado * (tamanho.x * 0.5 - 0.2), altura * 0.5, 0), Vector3(0.4, altura, tamanho.y - 0.8), cor, rotacao_y, cor.lightened(0.12), true, MAT_CONCRETO)
	bloco(centro + Vector3(0, altura * 0.4, 0), Vector3(tamanho.x - 0.8, altura * 0.8, tamanho.y - 0.8), cor_grama, rotacao_y, cor_grama, true, MAT_GRAMA)
	if com_arvore:
		arvore(centro + Vector3(0, altura * 0.8, 0))


const ARVORES_URBANAS := ["tree-large.glb", "tree-park-large.glb", "tree-pine-large.glb", "tree-park-pine-large.glb"]
const ARVORES_MATO := ["tree.glb", "tree-tall.glb", "tree-autumn.glb"]


## Árvore (kit Kenney) com tronco sólido. `tipo` = "urbana", "mato" ou "morta".
func arvore(base: Vector3, tipo := "urbana", escala := 0.0) -> void:
	match tipo:
		"morta":
			arvore_morta(base, rng.randf_range(4.0, 6.0))
			return
		"mato":
			var nome: String = ARVORES_MATO[rng.randi() % ARVORES_MATO.size()]
			peca(PecasKenney.PASTA_SOBREVIVENCIA + nome, base, rng.randf() * 360.0, escala if escala > 0.0 else rng.randf_range(4.6, 6.0))
			copas.append(Vector3(base.x, base.z, 1.5))
		_:
			var nome: String = ARVORES_URBANAS[rng.randi() % ARVORES_URBANAS.size()]
			peca(PecasKenney.PASTA_URBANO + nome, base, rng.randf() * 360.0, escala if escala > 0.0 else rng.randf_range(4.0, 5.2))
			copas.append(Vector3(base.x, base.z, 0.6 * (escala if escala > 0.0 else 4.8)))
	colisao_caixa(base + Vector3(0, 1.5, 0), Vector3(0.6, 3.0, 0.6))


## Poste urbano (kit Kenney) virado para `rotacao_y`, com lâmpada que brilha e luz dinâmica
## (se o orçamento de luzes da qualidade gráfica permitir).
func poste_urbano(base: Vector3, rotacao_y := 0.0, cor_luz := Color(1.0, 0.8, 0.5), duplo := false) -> void:
	var escala := 5.2
	peca(PecasKenney.PASTA_URBANO + ("detail-light-double.glb" if duplo else "detail-light-single.glb"), base, rotacao_y, escala)
	colisao_caixa(base + Vector3(0, 2.5, 0), Vector3(0.3, 5.0, 0.3))
	var t := _transformacao(base, rotacao_y)
	var pontas := [t * Vector3(0, 4.75, -0.95)]
	if duplo:
		pontas = [t * Vector3(0, 4.75, -0.95), t * Vector3(0, 4.75, 0.95)]
	for p: Vector3 in pontas:
		_malha_brilho(cor_luz, 3.0).caixa(p, Vector3(0.36, 0.08, 0.5), Color.WHITE, Vector3(0, rotacao_y, 0))
	luz((pontas[0] as Vector3) - Vector3(0, 0.6, 0), cor_luz, 13.0, 1.4)


const CARROS_KENNEY := ["sedan.glb", "sedan-sports.glb", "hatchback-sports.glb", "suv.glb", "suv-luxury.glb", "taxi.glb",
	"van.glb", "truck.glb", "delivery.glb", "truck-flat.glb"]


## Carro de um kit Kenney, com colisão. `modelo` vazio sorteia um.
func carro_kenney(centro: Vector3, rotacao_y: float, modelo := "", destruido := false) -> void:
	objetos_da_planta.append(["carro", centro])
	if modelo == "":
		modelo = CARROS_KENNEY[rng.randi() % CARROS_KENNEY.size()]
	var escala := 1.45
	peca(PecasKenney.PASTA_CARROS + modelo, centro, rotacao_y + (rng.randf_range(-12, 12) if destruido else 0.0), escala)
	colisao_caixa(centro + Vector3(0, 1.0, 0), Vector3(2.1, 2.0, 4.2), rotacao_y)
	if destruido:
		malha.caixa(centro + Vector3(0, 0.02, 0), Vector3(3.2, 0.05, 5.2), Color(0.05, 0.04, 0.04), Vector3(0, rotacao_y, 0))
		if rng.randf() < 0.45:
			fogueira(centro + Vector3(0, 1.9, 0), 0.6)


## Barreira de concreto (kit Kenney) com colisão.
func barreira(centro: Vector3, rotacao_y: float, forte := true) -> void:
	if forte:
		var nome: String = ["detail-barrier-strong-type-a.glb", "detail-barrier-strong-type-b.glb", "detail-barrier-strong-damaged.glb"][rng.randi() % 3]
		peca(PecasKenney.PASTA_URBANO + nome, centro, rotacao_y, 3.2, Vector3(2.1, 1.05, 0.8))
	else:
		peca(PecasKenney.PASTA_URBANO + "detail-barrier-type-a.glb", centro, rotacao_y, 3.0, Vector3(1.3, 1.2, 0.4))


## Fita zebrada amarela/preta entre dois pontos (sem colisão): uma viga só com o ladrilho de
## listras do atlas. `com_cavaletes` põe um cavalete em cada ponta.
func fita_zebrada(de: Vector3, ate: Vector3, altura := 0.95, com_cavaletes := true) -> void:
	var anterior := _mat(MAT_LISTRAS)
	malha.viga(de + Vector3(0, altura, 0), ate + Vector3(0, altura, 0), Vector2(0.03, 0.12), Color(1.0, 0.85, 0.1))
	malha.material = anterior
	if com_cavaletes:
		for p in [de, ate]:
			cavalete(p, rad_to_deg(atan2((ate - de).x, (ate - de).z)) + 90.0)


## Cavalete listrado de interdição (sem colisão: dá para passar por baixo/por cima).
func cavalete(base: Vector3, rotacao_y: float) -> void:
	var t := _transformacao(base, rotacao_y)
	var anterior := _mat(MAT_LISTRAS)
	malha.caixa(t * Vector3(0, 0.95, 0), Vector3(1.6, 0.28, 0.06), Color(1.0, 0.35, 0.2), Vector3(0, rotacao_y, 0))
	malha.caixa(t * Vector3(0, 0.55, 0), Vector3(1.6, 0.2, 0.06), Color(1.0, 0.35, 0.2), Vector3(0, rotacao_y, 0))
	malha.material = anterior
	for lado in [-0.7, 0.7]:
		malha.viga(t * Vector3(lado, 0, -0.3), t * Vector3(lado, 1.1, 0), Vector2(0.06, 0.06), Color(0.9, 0.9, 0.9))
		malha.viga(t * Vector3(lado, 0, 0.3), t * Vector3(lado, 1.1, 0), Vector2(0.06, 0.06), Color(0.9, 0.9, 0.9))


## Orelhão (telefone público): concha laranja num poste.
func orelhao(base: Vector3, rotacao_y := 0.0) -> void:
	objetos_da_planta.append(["orelhão", base])
	var t := _transformacao(base, rotacao_y)
	malha.cilindro(base, 0.07, 2.3, 6, Color(0.3, 0.3, 0.32))
	var antigo := malha.base
	malha.base = t
	malha.esfera(Vector3(0, 2.1, 0.25), Vector3(0.6, 0.55, 0.6), Color(1.0, 0.5, 0.1), 7, 4)
	malha.caixa(Vector3(0, 1.5, 0.1), Vector3(0.28, 0.4, 0.15), Color(0.2, 0.25, 0.3))
	malha.base = antigo
	colisao_caixa(base + Vector3(0, 1.2, 0), Vector3(0.4, 2.4, 0.4))


func hidrante(base: Vector3) -> void:
	malha.cilindro(base, 0.18, 0.7, 7, Color(0.85, 0.12, 0.1))
	malha.esfera(base + Vector3(0, 0.72, 0), Vector3(0.18, 0.12, 0.18), Color(0.85, 0.12, 0.1), 6, 3)
	malha.cilindro(base + Vector3(0, 0.45, 0), 0.06, 0.5, 5, Color(0.9, 0.85, 0.2), Vector3(0, 0, 90))


func lixeira(base: Vector3, cor := Color(0.95, 0.55, 0.1)) -> void:
	objetos_da_planta.append(["lixeira", base])
	malha.cilindro(base + Vector3(0, 0.5, 0), 0.24, 0.55, 7, cor)
	malha.cilindro(base, 0.04, 0.5, 5, Color(0.25, 0.25, 0.27))


## Ponto de ônibus: cobertura, banco (borda grindável) e placa.
func ponto_de_onibus(centro: Vector3, rotacao_y: float, cor := Color(0.15, 0.5, 0.85)) -> void:
	objetos_da_planta.append(["ponto de ônibus", centro])
	var t := _transformacao(centro, rotacao_y)
	for x in [-1.8, 1.8]:
		malha.viga(t * Vector3(x, 0, -0.6), t * Vector3(x, 2.6, -0.6), Vector2(0.1, 0.1), Color(0.3, 0.3, 0.32))
	var anterior := _mat(MAT_ONDULADO)
	malha.caixa(t * Vector3(0, 2.65, 0), Vector3(4.2, 0.12, 1.8), cor, Vector3(-4, rotacao_y, 0))
	malha.material = anterior
	malha.caixa(t * Vector3(0, 1.4, -0.65), Vector3(3.8, 2.0, 0.05), Color(0.6, 0.75, 0.8), Vector3(0, rotacao_y, 0))
	banco(t * Vector3(0, 0, -0.2), rotacao_y, 3.0)
	placa(t * Vector3(2.3, 2.3, 0.6), rotacao_y, "ÔNIBUS", Color(0.1, 0.3, 0.6), Color.WHITE, 1.4)
	colisao_caixa(t * Vector3(0, 1.4, -0.65), Vector3(3.8, 2.8, 0.2), rotacao_y)


func caixa_dagua(base: Vector3, cor := Color(0.2, 0.45, 0.75)) -> void:
	malha.cilindro(base, 0.9, 1.4, 8, cor)
	malha.cilindro(base + Vector3(0, 1.4, 0), 0.95, 0.12, 8, cor.darkened(0.2))
	colisao_caixa(base + Vector3(0, 0.75, 0), Vector3(1.6, 1.5, 1.6))


func ar_condicionado(base: Vector3, rotacao_y := 0.0) -> void:
	bloco(base + Vector3(0, 0.45, 0), Vector3(1.4, 0.9, 1.0), Color(0.75, 0.76, 0.78), rotacao_y, Color(0.6, 0.6, 0.62), true, MAT_CHAPA)
	var t := _transformacao(base, rotacao_y)
	malha.cilindro(t * Vector3(0, 0.45, 0.51), 0.33, 0.02, 8, Color(0.2, 0.2, 0.22), Vector3(90, rotacao_y, 0))


const COR_CONTEINERES := [Color(0.75, 0.2, 0.12), Color(0.15, 0.4, 0.65), Color(0.2, 0.55, 0.3), Color(0.85, 0.6, 0.1),
	Color(0.45, 0.45, 0.48), Color(0.6, 0.15, 0.45)]


## Contêiner com bordas de cima grindáveis.
func conteiner(base: Vector3, rotacao_y: float, cor_indice: int) -> void:
	objetos_da_planta.append(["contêiner", base])
	var cor: Color = COR_CONTEINERES[cor_indice % COR_CONTEINERES.size()]
	var t := _transformacao(base, rotacao_y)
	bloco(base + Vector3(0, 1.3, 0), Vector3(2.5, 2.6, 6.0), cor, rotacao_y, cor.darkened(0.15), true, MAT_ONDULADO)
	for lado in [-1.0, 1.0]:
		trilho(t * Vector3(lado * 1.17, 2.62, -2.97), t * Vector3(lado * 1.17, 2.62, 2.97), "Contêiner")


## Cano grosso apoiado em suportes, grindável por cima.
func cano(de: Vector3, ate: Vector3, raio := 0.35, cor := COR_FERRUGEM) -> void:
	var direcao := ate - de
	var rotacao := Vector3(90, rad_to_deg(atan2(direcao.x, direcao.z)), 0)
	malha.cilindro(de, raio, direcao.length(), 8, cor, rotacao)
	var passos := int(direcao.length() / 6.0) + 1
	for i in passos + 1:
		var p := de.lerp(ate, float(i) / passos)
		if p.y - raio > 0.1:
			bloco(Vector3(p.x, (p.y - raio) * 0.5, p.z), Vector3(0.4, p.y - raio, 0.4), COR_METAL.darkened(0.3))
	colisao_caixa((de + ate) * 0.5, Vector3(raio * 2.0, raio * 2.0, direcao.length()), rotacao.y)
	trilho(de + Vector3(0, raio + 0.03, 0), ate + Vector3(0, raio + 0.03, 0), "Cano")


func guindaste(base: Vector3, cor := Color(0.85, 0.62, 0.1)) -> void:
	for dx in [-1.5, 1.5]:
		for dz in [-1.5, 1.5]:
			malha.viga(base + Vector3(dx, 0, dz), base + Vector3(dx * 0.4, 22, dz * 0.4), Vector2(0.25, 0.25), cor)
	malha.viga(base + Vector3(0, 22, 0), base + Vector3(-26, 22, 0), Vector2(0.8, 0.8), cor)
	malha.viga(base + Vector3(0, 22, 0), base + Vector3(8, 22, 0), Vector2(0.8, 0.8), cor)
	malha.caixa(base + Vector3(7, 21, 0), Vector3(3, 2, 3), Color(0.3, 0.3, 0.3))
	malha.viga(base + Vector3(-18, 22, 0), base + Vector3(-18, 9, 0), Vector2(0.05, 0.05), Color(0.1, 0.1, 0.1))
	malha.caixa(base + Vector3(-18, 8.5, 0), Vector3(1.6, 1.0, 1.0), Color(0.25, 0.25, 0.27))
	colisao_caixa(base + Vector3(0, 11, 0), Vector3(3.6, 22, 3.6))


## Vagão de metrô (descarrilado), com o teto grindável.
func vagao(centro: Vector3, rotacao_y: float) -> void:
	var t := _transformacao(centro, rotacao_y)
	var antigo := malha.base
	malha.base = t
	var cor := Color(0.62, 0.64, 0.68)
	var anterior := _mat(MAT_ONDULADO)
	malha.caixa(Vector3(0, 1.9, 0), Vector3(18, 3.0, 3.0), cor, Vector3(0, 0, 4))
	malha.material = anterior
	malha.caixa(Vector3(0, 1.0, 0), Vector3(18.1, 0.35, 3.05), Color(0.85, 0.15, 0.1), Vector3(0, 0, 4))
	for lado in [-1.0, 1.0]:
		for i in 7:
			malha.caixa(Vector3(-7.5 + i * 2.5, 2.35, lado * 1.52), Vector3(1.6, 1.0, 0.04), Color(0.08, 0.1, 0.1), Vector3(0, 0, 4))
	malha.base = antigo
	colisao_caixa(centro + Vector3(0, 1.8, 0), Vector3(3.0, 3.4, 18.0), rotacao_y + 90.0)
	grafite(t * Vector3(0, 2.0, 1.56), rotacao_y, "", 110)
	trilho(t * Vector3(-8.5, 3.55, 1.2), t * Vector3(8.5, 3.45, 1.2), "Teto do vagão")


func onibus(centro: Vector3, rotacao_y: float, cor := Color(0.85, 0.65, 0.12)) -> void:
	objetos_da_planta.append(["ônibus", centro])
	var t := _transformacao(centro, rotacao_y)
	var antigo := malha.base
	malha.base = t
	malha.caixa(Vector3(0, 1.7, 0), Vector3(2.6, 2.8, 11.0), cor)
	malha.caixa(Vector3(0, 0.45, 0), Vector3(2.5, 0.4, 10.8), Color(0.15, 0.15, 0.15))
	for lado in [-1.0, 1.0]:
		for i in 6:
			malha.caixa(Vector3(lado * 1.31, 2.2, -4.2 + i * 1.7), Vector3(0.04, 0.9, 1.3), Color(0.1, 0.12, 0.14))
		for z in [-3.6, 3.6]:
			malha.cilindro(Vector3(lado * 1.2, 0.45, z), 0.48, 0.3, 8, Color(0.06, 0.06, 0.06), Vector3(0, 0, 90))
	malha.caixa(Vector3(0, 3.15, 0), Vector3(2.62, 0.1, 11.02), Color(0.2, 0.2, 0.22))
	malha.base = antigo
	colisao_caixa(centro + Vector3(0, 1.6, 0), Vector3(2.6, 3.2, 11.0), rotacao_y)
	trilho(t * Vector3(0.9, 3.25, -5.2), t * Vector3(0.9, 3.25, 5.2), "Teto do ônibus")
	gap(centro, Vector3(3.8, 6.5, 11.6), rotacao_y, "PULO DO BUZÃO", 900)
	grafite(t * Vector3(1.36, 1.9, 0), rotacao_y + 90.0, "", 110)


func semaforo(base: Vector3, rotacao_y := 0.0) -> void:
	peca(PecasKenney.PASTA_URBANO + "detail-light-traffic.glb", base, rotacao_y, 4.6)
	colisao_caixa(base + Vector3(0, 2.3, 0), Vector3(0.3, 4.6, 0.3))


func palco(centro: Vector3, rotacao_y := 0.0, letreiro := "ÚLTIMO SHOW", pichacao := "SKATE OR DIE") -> void:
	var t := _transformacao(centro, rotacao_y)
	plataforma(centro, Vector3(16, 1.4, 6), Color(0.15, 0.13, 0.12), rotacao_y, MAT_MADEIRA)
	for x in [-7.5, 7.5]:
		bloco(t * Vector3(x, 4.5, -2.5), Vector3(0.5, 9, 0.5), Color(0.2, 0.2, 0.22), rotacao_y)
	malha.caixa(t * Vector3(0, 9, -2.5), Vector3(16, 0.6, 0.6), Color(0.2, 0.2, 0.22), Vector3(0, rotacao_y, 0))
	for x in [-5.0, 5.0]:
		malha.caixa(t * Vector3(x, 2.4, -1.5), Vector3(1.6, 2.0, 1.2), Color(0.06, 0.06, 0.07), Vector3(0, rotacao_y, 0))
	placa(t * Vector3(0, 7.5, -2.1), rotacao_y, letreiro, Color(0.5, 0.05, 0.15), Color(1.0, 0.8, 0.9), 10.0, true, 2.0)
	grafite(t * Vector3(0, 0.6, 3.05), rotacao_y, pichacao, 120, Color(0.95, 0.2, 0.5))
	luz(t * Vector3(0, 6, 2), Color(1.0, 0.2, 0.45), 18.0, 2.0)
