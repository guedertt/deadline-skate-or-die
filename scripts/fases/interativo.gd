class_name Interativo
extends Node3D
## Objetos com os quais o jogador interage (tecla E):
##  - CAIXA: Caixa de suprimentos. Uso único: cura, XP ou latinhas.
##  - GRAFITE: Muro para "taguear". Uso único: XP, pontos e bônus de Multiplicador de Rua.

enum Tipo { CAIXA, GRAFITE }

@export var tipo: Tipo = Tipo.CAIXA

var usado := false
var _visual: Node3D
var _luz: OmniLight3D
var _tempo := 0.0
## Pichação da "manobra da vez" (só nos muros): o nome em spray e as teclas parafusadas embaixo.
var _da_vez: Node3D
var _faixa_do_chefe: Node3D

## Onde a tag é pintada (no espaço do muro) e o espaço que ela tem.
const LUGAR_DA_TAG := Vector3(0, 1.12, 0.2)
const ESPACO_DA_TAG := Vector2(3.3, 1.75)
const VERDE_DA_VEZ := Color(0.32, 0.72, 0.08)


func _ready() -> void:
	add_to_group(Constantes.GRUPO_INTERATIVOS)
	_visual = Node3D.new()
	add_child(_visual)
	var m := MalhaLowPoly.new()
	match tipo:
		Tipo.CAIXA:
			m.caixa(Vector3(0, 0.4, 0), Vector3(1.0, 0.8, 0.8), Color(0.35, 0.4, 0.25))
			m.caixa(Vector3(0, 0.4, 0.41), Vector3(0.5, 0.5, 0.02), Color(0.9, 0.9, 0.85))
			m.caixa(Vector3(0, 0.4, 0.42), Vector3(0.12, 0.36, 0.02), Color(0.8, 0.1, 0.1))
			m.caixa(Vector3(0, 0.4, 0.425), Vector3(0.36, 0.12, 0.02), Color(0.8, 0.1, 0.1))
		Tipo.GRAFITE:
			m.material = ConstrutorDeCenario.MAT_PICHADO
			m.caixa(Vector3(0, 1.4, 0), Vector3(4.0, 2.8, 0.4), Color(0.72, 0.69, 0.65))
			m.material = ConstrutorDeCenario.MAT_LISO
			m.cilindro(Vector3(1.6, 0.12, 0.42), 0.05, 0.24, 8, Color(0.82, 0.16, 0.14))  # latas de spray no pé
			m.cilindro(Vector3(1.42, 0.05, 0.5), 0.05, 0.24, 8, Color(0.2, 0.2, 0.22), Vector3(90, 40, 0))
			# Tela pronta: um pixo velho meio coberto pela tinta cinza da prefeitura.
			_pintar(Pixo.criar("pixo", ["nao_pare_de_remar", "rip_skatepark", "a_rua_e_nossa", "deadline"][get_index() % 4], 0.62, Color(0.25, 0.24, 0.27), 0.4), Vector3(0.1, 1.2, 0.2), 2.0, -3.0)
			var cinza := Pixo.criar("tinta", "cinza_1", 1.0, Color(0.6, 0.59, 0.57), 0.9)
			cinza.size = Vector3(2.7, Pixo.FUNDURA, 1.15)
			_pintar(cinza, Vector3(-0.25, 1.15, 0.2), 0.0, -2.0)
	var instancia := MeshInstance3D.new()
	instancia.mesh = m.construir(Materiais.cenario())
	_visual.add_child(instancia)
	if tipo == Tipo.GRAFITE:
		Pixo.aceitar(instancia)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Constantes.CAMADA_MUNDO
	corpo.collision_mask = 0
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	match tipo:
		Tipo.CAIXA:
			caixa.size = Vector3(1.0, 0.8, 0.8)
		Tipo.GRAFITE:
			caixa.size = Vector3(4.0, 2.8, 0.4)
	forma.shape = caixa
	forma.position = Vector3(0, caixa.size.y * 0.5, 0)
	corpo.add_child(forma)
	add_child(corpo)


func _process(delta: float) -> void:
	_tempo += delta
	if tipo == Tipo.CAIXA and not usado:
		_visual.position.y = absf(sin(_tempo * 2.0)) * 0.05
	elif tipo == Tipo.GRAFITE and not usado and _tempo > 0.5:
		_tempo = 0.0
		_mostrar_bloqueio(bloqueado_pelo_chefe())


func pode_interagir() -> bool:
	return not usado


func _pintar(d: Decal, p: Vector3, giro := 0.0, ordem := 0.0) -> Decal:
	add_child(d)
	d.transform = Transform3D(Pixo.base_da_parede(0.0, giro), p)
	d.sorting_offset = ordem
	return d


## A assinatura do skatista em uso (o Bode empresta a dele se faltar pintura).
static func tag_do(jogador: Jogador) -> String:
	var id := String(jogador.dados_personagem.id) if jogador and jogador.dados_personagem else "bode"
	return id if TracosDasTags.TRACOS.has(id) else "bode"


static func area_da_tag(id: String) -> Vector2:
	return Pixo.medida("tag", id, Pixo.letra_que_cabe("tag", id, 1.5, ESPACO_DA_TAG))


## O chefe da fase está vivo? Então ninguém para para pintar.
func bloqueado_pelo_chefe() -> bool:
	if tipo != Tipo.GRAFITE or not is_inside_tree():
		return false
	for no in get_tree().get_nodes_in_group(Constantes.GRUPO_CHEFES):
		var chefe := no as Chefe
		if chefe and chefe.dados and not chefe.dados.eh_mini and chefe.estado != Chefe.Estado.MORRENDO:
			return true
	return false


## Tábuas em X e fita zebrada na frente do muro enquanto o chefe da fase estiver de pé.
func _mostrar_bloqueio(sim: bool) -> void:
	if sim and _faixa_do_chefe == null:
		var m := MalhaLowPoly.new()
		m.material = ConstrutorDeCenario.MAT_MADEIRA
		for lado: float in [-1.0, 1.0]:
			m.caixa(Vector3(0, 1.3, 0.24 + lado * 0.022), Vector3(3.7, 0.24, 0.04), Color(0.62, 0.44, 0.26), Vector3(0, 0, 26.0 * lado))
		_faixa_do_chefe = PontoDoMundo.instancia_de(m)
		add_child(_faixa_do_chefe)
	if _faixa_do_chefe:
		_faixa_do_chefe.visible = sim


## Cor do pino no mini planeta.
func cor_no_mapa() -> Color:
	match tipo:
		Tipo.GRAFITE:
			return Constantes.COR_PAPEL
	return Constantes.COR_VERDE_ACIDO


func texto_interacao() -> String:
	match tipo:
		Tipo.CAIXA:
			return "Abrir caixa de suprimentos"
		Tipo.GRAFITE:
			return "Muro fechado: derrube o chefe primeiro" if bloqueado_pelo_chefe() else "Taguear o muro"
	return "Interagir"


func interagir(jogador: Jogador) -> void:
	if not pode_interagir():
		return
	match tipo:
		Tipo.CAIXA:
			usado = true
			_abrir_caixa(jogador)
		Tipo.GRAFITE:
			if bloqueado_pelo_chefe():
				_mostrar_bloqueio(true)
				Audio.tocar("erro", -6.0)
				Eventos.aviso.emit(CentralDeAvisos.Tipo.ERRO, "MURO FECHADO: DERRUBE O CHEFE", {})
				return
			if get_tree().paused or PichacaoDoMuro.em_curso:
				return
			usado = true
			if not PichacaoDoMuro.ativa:
				_taguear(jogador)
				return
			var cena := PichacaoDoMuro.new()
			cena.name = "PichacaoDoMuro"
			cena.terminou.connect(_taguear.bind(jogador))
			get_parent().add_child(cena)
			cena.iniciar(self, jogador)


func _abrir_caixa(_jogador: Jogador) -> void:
	var recompensas := get_tree().get_first_node_in_group(Constantes.GRUPO_RECOMPENSAS) as SistemaDeRecompensas
	var sorteio := randi() % 3
	var origem := global_position + Vector3(0, 0.6, 0)
	if recompensas:
		match sorteio:
			0:
				recompensas.soltar("cura", origem, 35.0)
				recompensas.soltar("xp", origem, 6.0)
			1:
				for i in 5:
					recompensas.soltar("xp", origem, 4.0 + Corrida.ciclo * 2.0)
			2:
				for i in 4:
					recompensas.soltar("latinha", origem, 3.0)
	EfeitosVisuais.particulas(origem, Color(0.8, 0.7, 0.4), 16, 5.0, 0.2, 0.6, 9.0)
	Audio.tocar("coleta_moeda", -2.0)
	var tween := create_tween()
	tween.tween_property(_visual, "scale", Vector3(1.2, 0.1, 1.2), 0.25)
	tween.tween_callback(func(): _visual.visible = false)


## Picha (ou apaga, sem manobra) a manobra da vez no alto do muro: o nome em spray e, embaixo, as teclas do comando.
func pichar_manobra_da_vez(manobra: DadosDaManobra) -> void:
	if tipo != Tipo.GRAFITE:
		return
	if _da_vez:
		_da_vez.queue_free()
		_da_vez = null
	if manobra == null:
		return
	var id := Pixo.apelido(manobra.nome)
	if not Pixo.existe("vez", id):
		push_warning("Falta pintar a manobra da vez %s" % manobra.nome)
		return
	_da_vez = Node3D.new()
	_da_vez.name = "DaVez"
	add_child(_da_vez)
	var d := Pixo.criar("vez", id, Pixo.letra_que_cabe("vez", id, 0.34, Vector2(3.7, 0.5)), VERDE_DA_VEZ)
	_da_vez.add_child(d)
	d.transform = Transform3D(Pixo.base_da_parede(0.0, 1.5), Vector3(0, 2.52, 0.2))
	d.sorting_offset = 4.0
	var n := manobra.sequencia.size()
	for i in n:
		var tecla := TeclaNaParede.criar(manobra.sequencia[i])
		tecla.position = Vector3((i - (n - 1) * 0.5) * 0.32, 2.13, 0.2)
		tecla.rotation.z = deg_to_rad([2.0, -3.0, 1.5][i % 3])
		_da_vez.add_child(tecla)
	if is_inside_tree():
		EfeitosVisuais.particulas(global_transform * Vector3(0, 2.4, 0.4), VERDE_DA_VEZ, 10, 2.0, 0.12, 0.6, 2.0)


func _taguear(jogador: Jogador) -> void:
	var id := tag_do(jogador)
	_mostrar_bloqueio(false)
	var tag := _pintar(Pixo.criar("tag", id, 1.0, Pixo.PRETO), LUGAR_DA_TAG)
	var area := area_da_tag(id)
	tag.size = Vector3(area.x, Pixo.FUNDURA, area.y)
	tag.name = "Tag"
	var xp := get_tree().get_first_node_in_group(Constantes.GRUPO_XP) as SistemaDeXP
	if xp:
		xp.adicionar(8.0 + Corrida.ciclo * 4.0)
	var pontuacao := get_tree().get_first_node_in_group(Constantes.GRUPO_PONTUACAO) as SistemaDePontuacao
	if pontuacao:
		pontuacao.multiplicador = min(pontuacao.multiplicador + 0.5, BancoDeDados.balanceamento().multiplicador_rua_maximo)
		pontuacao.adicionar(750, global_position + Vector3(0, 2.5, 0))
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "MURO TAGUEADO! +Multiplicador de Rua", {})
	if not PichacaoDoMuro.ativa:
		Audio.tocar("spray", -6.0)
