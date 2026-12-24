class_name AtorDeCena
extends Node3D
## Um boneco de cutscene: skatista (com o shape: anda, corre, rema, dá ollie e grinda com as mesmas poses do
## jogo), zumbi, chefe ou figurante. A CenaDeCutscene chama `atualizar(delta)` a cada quadro.
##
## Ele nunca congela: parado, respira, olha para quem fala (ou em volta) e o zumbi perambula.

## No antebraço, Y vira a mão para dentro quando é negativo no braço esquerdo (_e) e positivo no direito (_d).
const POSES := {
	"agachado": {"quadril_pos": Vector3(0, -0.4, 0.04), "tronco": Vector3(34, 0, 0), "cabeca": Vector3(12, 0, 0),
		"perna_e": Vector3(-96, 0, 10), "canela_e": Vector3(118, 0, 0), "perna_d": Vector3(-70, 0, -10), "canela_d": Vector3(128, 0, 0),
		"braco_d": Vector3(-62, 0, -6), "antebraco_d": Vector3(-18, 0, 0), "braco_e": Vector3(-20, 0, 16), "antebraco_e": Vector3(-50, 0, 0)},
	"susto": {"tronco": Vector3(-12, 0, 0), "cabeca": Vector3(-6, 0, 0), "braco_e": Vector3(-55, 0, 38), "antebraco_e": Vector3(-75, 0, 0),
		"braco_d": Vector3(-55, 0, -38), "antebraco_d": Vector3(-75, 0, 0), "perna_e": Vector3(-6, 0, 6), "perna_d": Vector3(8, 0, -6)},
	"comemora": {"braco_e": Vector3(0, 0, 150), "antebraco_e": Vector3(0, 0, 20), "braco_d": Vector3(0, 0, -150), "antebraco_d": Vector3(0, 0, -20), "cabeca": Vector3(-14, 0, 0)},
	"cruza": {"braco_e": Vector3(-30, 0, 10), "antebraco_e": Vector3(-72, -72, 0), "braco_d": Vector3(-24, 0, -10), "antebraco_d": Vector3(-62, 72, 0), "cabeca": Vector3(-4, 0, 0)},
	"aponta": {"braco_d": Vector3(-85, 0, -10), "tronco": Vector3(4, 0, 0), "braco_e": Vector3(0, 0, 10)},
	"aponta_baixo": {"braco_d": Vector3(-52, 0, -8), "tronco": Vector3(10, 0, 0), "braco_e": Vector3(0, 0, 10)},
	"sentado": {"quadril_pos": Vector3(0, -0.72, -0.05), "tronco": Vector3(-6, 0, 0), "cabeca": Vector3(-8, 0, 0), "perna_e": Vector3(-86, 0, 10), "canela_e": Vector3(40, 0, 0),
		"perna_d": Vector3(-80, 0, -12), "canela_d": Vector3(70, 0, 0), "braco_e": Vector3(28, 0, 22), "antebraco_e": Vector3(-10, 0, 0), "braco_d": Vector3(28, 0, -22), "antebraco_d": Vector3(-10, 0, 0)},
	"sentado_lata": {"quadril_pos": Vector3(0, -0.72, -0.05), "tronco": Vector3(8, 0, 0), "cabeca": Vector3(16, 0, 0), "perna_e": Vector3(-86, 0, 14), "canela_e": Vector3(66, 0, 0),
		"perna_d": Vector3(-86, 0, -14), "canela_d": Vector3(66, 0, 0), "braco_e": Vector3(-46, 0, 2), "antebraco_e": Vector3(-46, 0, 0), "braco_d": Vector3(-46, 0, -2), "antebraco_d": Vector3(-46, 0, 0)},
	"lata_na_mao": {"braco_d": Vector3(-46, 0, -6), "antebraco_d": Vector3(-62, 14, 0), "cabeca": Vector3(14, -8, 0), "braco_e": Vector3(0, 0, 10)},
	"bebe": {"braco_d": Vector3(-74, 0, -4), "antebraco_d": Vector3(-104, 34, 0), "cabeca": Vector3(-34, 0, 0), "tronco": Vector3(-8, 0, 0), "braco_e": Vector3(0, 0, 12)},
	"brinde": {"braco_d": Vector3(-158, 0, -12), "antebraco_d": Vector3(-8, 0, 0), "cabeca": Vector3(-16, 0, 0), "braco_e": Vector3(0, 0, 18)},
	"engasga": {"tronco": Vector3(30, 0, 0), "cabeca": Vector3(24, 0, 0), "braco_e": Vector3(-60, 0, -8), "antebraco_e": Vector3(-96, -20, 0), "braco_d": Vector3(-60, 0, 8), "antebraco_d": Vector3(-96, 20, 0),
		"perna_e": Vector3(-16, 0, 8), "canela_e": Vector3(26, 0, 0), "perna_d": Vector3(-10, 0, -8), "canela_d": Vector3(22, 0, 0), "quadril_pos": Vector3(0, -0.06, 0)},
	"torto": {"quadril": Vector3(0, 0, 8), "tronco": Vector3(16, 14, 10), "cabeca": Vector3(-10, 0, 26), "braco_e": Vector3(-30, 0, 34), "antebraco_e": Vector3(-60, 0, 0), "braco_d": Vector3(12, 0, -20), "antebraco_d": Vector3(-20, 0, 0)},
	"guitarra": {"tronco": Vector3(8, 10, 0), "braco_e": Vector3(-34, 0, 40), "antebraco_e": Vector3(-72, -4, 0), "braco_d": Vector3(2, 0, -26), "antebraco_d": Vector3(-74, 44, 0),
		"perna_e": Vector3(-14, 0, 14), "canela_e": Vector3(18, 0, 0), "perna_d": Vector3(8, 0, -14)},
	"guitarrada_arma": {"tronco": Vector3(-8, 54, 0), "braco_e": Vector3(-90, 0, -40), "antebraco_e": Vector3(-40, 0, 0), "braco_d": Vector3(-96, 0, -30), "antebraco_d": Vector3(-50, 0, 0), "perna_e": Vector3(-20, 0, 12), "canela_e": Vector3(20, 0, 0), "perna_d": Vector3(18, 0, -10)},
	"guitarrada": {"tronco": Vector3(16, -58, 0), "braco_e": Vector3(-84, 0, -20), "antebraco_e": Vector3(-10, 0, 0), "braco_d": Vector3(-84, 0, 20), "antebraco_d": Vector3(-10, 0, 0), "perna_e": Vector3(-34, 0, 12), "canela_e": Vector3(30, 0, 0), "perna_d": Vector3(24, 0, -10)},
	"varre": {"tronco": Vector3(14, 0, 0), "cabeca": Vector3(10, 0, 0), "braco_d": Vector3(-40, 0, 4), "antebraco_d": Vector3(-6, 0, 0), "braco_e": Vector3(-52, 0, -22), "antebraco_e": Vector3(-34, 0, 0)},
	"puxa": {"quadril_pos": Vector3(0, -0.1, -0.1), "tronco": Vector3(-24, 0, 0), "cabeca": Vector3(14, 0, 0), "braco_e": Vector3(-88, 0, -6), "braco_d": Vector3(-88, 0, 6), "antebraco_e": Vector3(-6, 0, 0), "antebraco_d": Vector3(-6, 0, 0),
		"perna_e": Vector3(-36, 0, 8), "canela_e": Vector3(20, 0, 0), "perna_d": Vector3(-20, 0, -8), "canela_d": Vector3(40, 0, 0)},
	"pendurado": {"braco_e": Vector3(-168, 0, 8), "braco_d": Vector3(-168, 0, -8), "tronco": Vector3(4, 0, 0), "cabeca": Vector3(-20, 0, 0), "perna_e": Vector3(26, 0, 6), "canela_e": Vector3(50, 0, 0), "perna_d": Vector3(10, 0, -6), "canela_d": Vector3(36, 0, 0)},
	"pilota": {"quadril_pos": Vector3(0, -0.22, 0), "tronco": Vector3(24, 0, 0), "cabeca": Vector3(-18, 0, 0), "braco_e": Vector3(-62, 0, 12), "antebraco_e": Vector3(-22, 0, 0), "braco_d": Vector3(-62, 0, -12), "antebraco_d": Vector3(-22, 0, 0),
		"perna_e": Vector3(-76, 0, 16), "canela_e": Vector3(84, 0, 0), "perna_d": Vector3(-76, 0, -16), "canela_d": Vector3(84, 0, 0)},
	"equilibra": {"quadril_pos": Vector3(0, -0.12, 0), "tronco": Vector3(14, 0, 0), "braco_e": Vector3(0, 0, 78), "braco_d": Vector3(0, 0, -78), "antebraco_e": Vector3(-14, 0, 0), "antebraco_d": Vector3(-14, 0, 0),
		"perna_e": Vector3(-30, 0, 16), "canela_e": Vector3(44, 0, 0), "perna_d": Vector3(-24, 0, -16), "canela_d": Vector3(42, 0, 0)},
	"disfarce": {"tronco": Vector3(16, 8, 0), "cabeca": Vector3(-6, 0, 14), "braco_e": Vector3(-78, 0, 8), "antebraco_e": Vector3(-10, 0, 0), "braco_d": Vector3(-66, 0, -8), "antebraco_d": Vector3(-26, 0, 0)},
	"mao_na_cara": {"braco_d": Vector3(-72, 0, 30), "antebraco_d": Vector3(-108, 0, 0), "cabeca": Vector3(24, 0, 0), "tronco": Vector3(10, 0, 0), "braco_e": Vector3(0, 0, 10)},
	"caido": {"quadril_pos": Vector3(0, -0.82, 0), "quadril": Vector3(-84, 0, 0), "braco_e": Vector3(0, 0, 70), "braco_d": Vector3(0, 0, -80), "perna_e": Vector3(-10, 0, 14), "perna_d": Vector3(4, 0, -12), "canela_e": Vector3(20, 0, 0), "cabeca": Vector3(-8, 16, 0)},
	"ajoelhado": {"quadril_pos": Vector3(0, -0.42, 0), "tronco": Vector3(20, 0, 0), "cabeca": Vector3(16, 0, 0), "perna_e": Vector3(-6, 0, 8), "canela_e": Vector3(96, 0, 0), "perna_d": Vector3(-6, 0, -8), "canela_d": Vector3(96, 0, 0), "braco_e": Vector3(-16, 0, 12), "braco_d": Vector3(-16, 0, -12)},
	"ajoelhado_shape": {"quadril_pos": Vector3(0, -0.42, 0), "tronco": Vector3(14, 0, 0), "cabeca": Vector3(20, 0, 0), "perna_e": Vector3(-6, 0, 8), "canela_e": Vector3(96, 0, 0), "perna_d": Vector3(-6, 0, -8), "canela_d": Vector3(96, 0, 0),
		"braco_e": Vector3(-56, 0, 4), "antebraco_e": Vector3(-34, 0, 0), "braco_d": Vector3(-56, 0, -4), "antebraco_d": Vector3(-34, 0, 0)},
	"joinha": {"braco_d": Vector3(-64, 0, -14), "antebraco_d": Vector3(-56, 0, 0), "braco_e": Vector3(0, 0, 10)},
	"chama": {"braco_d": Vector3(-20, 0, -138), "antebraco_d": Vector3(-20, 0, -14), "braco_e": Vector3(0, 0, 12), "tronco": Vector3(2, 0, 6)},
	"celular": {"braco_d": Vector3(-44, 0, -4), "antebraco_d": Vector3(-78, 10, 0), "cabeca": Vector3(24, -4, 0), "braco_e": Vector3(0, 0, 10)},
	"bandeja": {"braco_d": Vector3(0, 0, -56), "antebraco_d": Vector3(0, 0, -104), "braco_e": Vector3(-30, 0, 20), "antebraco_e": Vector3(-60, 0, 0)},
	"arremessa": {"braco_d": Vector3(-120, 0, -20), "antebraco_d": Vector3(-20, 0, 0), "tronco": Vector3(18, -26, 0), "braco_e": Vector3(20, 0, 30), "perna_e": Vector3(-26, 0, 8), "canela_e": Vector3(20, 0, 0), "perna_d": Vector3(20, 0, -8)},
}
const SUBIDA_DO_GRIND := 0.3
const DESCIDA_DO_GRIND := 0.36

var chave := ""
var rig: ModeloHumanoide
var boneco: BonecoNoSkate
var rosto: RostoExpressivo
## Chefe que não é humanoide (Mãe do Metrô, Glubão): o objeto devolvido pelo ConstrutorDeChefes.
var forma: Object
var pose_da_forma: Dictionary = {}
var de_skate := false
var zumbi := false
## Segue o piso do lugar (raio para baixo). Desligado em cima de coisas que se movem.
var no_chao := true
## O mundo passa por baixo (perseguições): rema sem sair do lugar.
var velocidade_do_mundo := 0.0
## Ficou no caminho e vem com o cenário (não rema).
var andando_no_mundo := false
var falando := false
## Alvo da cabeça escolhido pelo roteiro: Node3D, Vector3 ou null (= quem fala, ou em volta).
var alvo_do_olhar: Variant = null
## Quem está falando agora (a cena preenche).
var quem_fala: AtorDeCena

var _clipe_parado := &"parado"
var _clipe_andar := &"andar"
var _clipe_solto := &""
var _t_clipe := 0.0
var _trajeto: TrajetoDeCena
var _t_mov := 0.0
var _dur_mov := 1.0
var _facil := false
var _de_costas := false
var _y_livre := false
var _pose_extra: Dictionary = {}
var _nome_da_pose := ""
var _peso_da_pose := 0.0
var _suavidade_da_pose := 9.0
var _giro_alvo := 0.0
var _girando := false
var _acena := 0.0
var _olhar: OlharDeCena
var _tempo := 0.0
var _troca_de_olhar := 0.0
var _olhar_solto := Vector3.ZERO
var _ciclo := 0.0
var _agacha := false
var _acao: Dictionary = {}  # manobra ou grind em curso
var _virado := 0.0
var _vaga := 0.0
var _origem_da_ronda := Vector3.ZERO
var _t_ronda := 0.0
var _velocidade := 0.0
var _treme := 0.0
var _fase := 0.0


# --- Montagem ----------------------------------------------------------------------------------------
## `roupa` troca partes da aparência (o uniforme do Tijolo).
static func skatista(id: String, roupa := {}, nova_chave := "") -> AtorDeCena:
	var a := AtorDeCena.new()
	a.chave = nova_chave if nova_chave != "" else id
	a.name = "Ator_" + a.chave
	a.set_meta("skatista", id)
	a.set_meta("roupa", roupa)
	return a


static func de_aparencia(nova_chave: String, aparencia: Dictionary, com_rosto := false) -> AtorDeCena:
	var a := AtorDeCena.new()
	a.chave = nova_chave
	a.name = "Ator_" + nova_chave
	a.rig = ModeloHumanoide.criar(aparencia)
	a.set_meta("com_rosto", com_rosto)
	return a


static func de_zumbi(nova_chave: String, tipo: String, variante: int, lugar: String, escala := 1.0) -> AtorDeCena:
	var dados := BancoDeDados.inimigo(StringName(tipo))
	AparenciaDeZumbis.lugar = lugar
	var a := de_aparencia(nova_chave, AparenciaDeZumbis.gerar(dados, false, variante))
	a.zumbi = true
	a._clipe_parado = &"zumbi_parado"
	a._clipe_andar = AparenciaDeZumbis.clipe_andar(dados)
	a.rig.scale *= escala
	return a


func virar_zumbi() -> void:
	zumbi = true
	_clipe_parado = &"zumbi_parado"
	_clipe_andar = &"zumbi_andar"


static func de_chefe(nova_chave: String, id: String, lugar: String, escala := 1.0) -> AtorDeCena:
	var dados: DadosDoChefe = load("res://dados/chefes/%s.tres" % id)
	var a := AtorDeCena.new()
	a.chave = nova_chave
	a.name = "Ator_" + nova_chave
	a.zumbi = true
	var modelo := ConstrutorDeChefes.construir(dados, lugar)
	if modelo is ModeloHumanoide:
		a.rig = modelo
		a._clipe_parado = &"zumbi_parado"
		a._clipe_andar = ConstrutorDeChefes.clipe_andar(dados)
	else:
		a.forma = modelo
		a.add_child(modelo.raiz)
	a.set_meta("escala", escala)
	return a


func _ready() -> void:
	if has_meta("skatista"):
		var dados := BancoDeDados.personagem(StringName(String(get_meta("skatista"))))
		boneco = BonecoNoSkate.new()
		add_child(boneco)
		boneco.montar(dados.aparencia_completa().merged(get_meta("roupa"), true), dados.ajuste_postura, _pecas_de(dados))
		boneco.fita.set_process(false)
		boneco.fita.visible = false
		rig = boneco.rig
		rosto = RostoExpressivo.prender(rig)
		a_pe()
	elif rig:
		add_child(rig)
		if get_meta("com_rosto", false):
			rosto = RostoExpressivo.prender(rig)
	if rig:
		if has_meta("escala"):
			rig.scale *= float(get_meta("escala"))
		_olhar = OlharDeCena.new()
		_olhar.name = "Olhar"
		rig.esqueleto.add_child(_olhar)
		rig.guardar_bracos()
		rig.tocar(_clipe_parado, 0.0, randf_range(0.9, 1.1))
		if rig.tocador:
			rig.tocador.seek(randf() * 2.0, true)
	elif forma:
		(forma.raiz as Node3D).scale *= float(get_meta("escala", 1.0))
	_fase = randf() * TAU


## Na história, cada um anda com o shape dele; quem o jogador escolheu anda com o que está equipado (se já
## trocou o de fábrica).
static func _pecas_de(dados: DadosDoPersonagem) -> Dictionary:
	var pecas := ConstrutorDeSkate.pecas_equipadas()
	if String(dados.id) == Salvamento.personagem_selecionado() and pecas["deck"] != "deck_basico":
		return pecas
	return ConstrutorDeSkate.pecas_equipadas().merged({"deck": dados.shape_proprio}, true)


# --- Ordens do roteiro ----------------------------------------------------------------------------------
## Aparece num ponto (espaço do pai) já virado para `olhando`. Limpa pose, manobra e caminho.
func por(pos: Vector3, olhando: Vector3, opcoes: Dictionary = {}) -> void:
	visible = true
	_trajeto = null
	_acao = {}
	_virado = 0.0
	_girando = false
	_acena = 0.0
	_vaga = 0.0
	_agacha = false
	_velocidade = 0.0
	_clipe_solto = &""
	_nome_da_pose = ""
	_pose_extra = {}
	_peso_da_pose = 0.0
	_treme = 0.0
	alvo_do_olhar = null
	no_chao = bool(opcoes.get("chao", true))
	position = pos
	rotation = Vector3(0, atan2(olhando.x - pos.x, olhando.z - pos.z), 0)
	if boneco:
		if bool(opcoes.get("skate", false)):
			no_skate()
		else:
			a_pe(String(opcoes.get("shape", "costas")))
	if rig and not de_skate:
		rig.definir_influencia_pose(0.0)
		rig.tocar(_clipe_parado, 0.0, randf_range(0.9, 1.1), true)
		if rig.tocador:
			rig.tocador.seek(randf() * 2.0, true)
	if rosto:
		rosto.definir(RostoExpressivo.Expressao.NORMAL)
		rosto.definir_estrago(int(opcoes.get("estrago", 0)))
	if opcoes.has("pose"):
		fazer_pose(String(opcoes["pose"]), 40.0)
		_peso_da_pose = 1.0
		if rig:
			rig.definir_influencia_pose(1.0)
			rig.aplicar_imediato(_pose_extra)
	if opcoes.has("cara") and rosto:
		rosto.definir(RostoExpressivo.Expressao[String(opcoes["cara"])])
	if float(opcoes.get("vaga", 0.0)) > 0.0:
		_vaga = opcoes["vaga"]
		_origem_da_ronda = pos
		_t_ronda = randf_range(0.0, 2.0)
	_assentar()


func a_pe(shape := "costas") -> void:
	de_skate = false
	_acao = {}
	if boneco == null:
		return
	boneco.position = Vector3.ZERO
	boneco.inclinacao.rotation = Vector3.ZERO
	boneco.giro_corpo.rotation = Vector3.ZERO
	boneco.rig.rotation.y = 0.0
	boneco.skate_modelo.visible = shape != "sem"
	match shape:
		"mao": boneco.shape_na_mao()
		_: boneco.shape_nas_costas()
	rig.definir_influencia_pose(0.0)
	rig.tocar(_clipe_parado, 0.15)


func no_skate() -> void:
	if boneco == null:
		return
	de_skate = true
	_nome_da_pose = ""
	_pose_extra = {}
	boneco.skate_modelo.visible = true
	if boneco.skate_modelo.get_parent() != boneco.pivo_skate:
		boneco.skate_modelo.reparent(boneco.pivo_skate, false)
	boneco.skate_modelo.transform = Transform3D(Basis.IDENTITY, Vector3(0, -BonecoNoSkate.ALTURA_PIVO, 0))
	boneco.pivo_skate.position = Vector3(0, BonecoNoSkate.ALTURA_PIVO, 0)
	boneco.pivo_skate.rotation = Vector3.ZERO
	rig.pose.so_em_cima = false
	rig.definir_influencia_pose(1.0)
	_posar_no_skate(0.0, true)


## Percorre os pontos (a partir de onde está). opcoes: facil (acelera e freia), y (usa a altura dos pontos),
## costas (anda de ré), reto (sem curva), clipe (nome do clipe das pernas).
func mover(pontos: Array, duracao: float, opcoes: Dictionary = {}) -> void:
	var lista: Array = [position]
	lista.append_array(pontos)
	_trajeto = TrajetoDeCena.new(lista, not bool(opcoes.get("reto", false)))
	_t_mov = 0.0
	_dur_mov = maxf(duracao, 0.05)
	_facil = bool(opcoes.get("facil", false))
	_de_costas = bool(opcoes.get("costas", false))
	_y_livre = bool(opcoes.get("y", false))
	_girando = false
	_vaga = 0.0
	_clipe_solto = &""
	if rig and not de_skate:
		var v := _trajeto.comprimento / _dur_mov
		if opcoes.has("clipe"):
			rig.tocar(StringName(String(opcoes["clipe"])), 0.2)
		elif zumbi:
			rig.tocar(_clipe_andar, 0.2, clampf(v / 1.1, 0.7, 2.4))
		elif v > 3.2:
			rig.tocar(&"correr", 0.2, clampf(v / 6.0, 0.75, 1.5))
		elif v > 1.9:
			rig.tocar(&"trotar", 0.2, clampf(v / 3.0, 0.8, 1.3))
		else:
			rig.tocar(&"andar", 0.2, clampf(v / 1.35, 0.7, 1.5))


func parar() -> void:
	_trajeto = null
	_velocidade = 0.0
	if rig and not de_skate:
		rig.tocar(_clipe_parado, 0.25)


func virar(para: Vector3, na_hora := false) -> void:
	var d := para - position
	if Vector2(d.x, d.z).length() < 0.01:
		return
	_giro_alvo = atan2(d.x, d.z)
	_girando = true
	if na_hora:
		rotation.y = _giro_alvo
		_girando = false


func fazer_pose(nome: String, suavidade := 9.0) -> void:
	_nome_da_pose = nome
	_acena = 0.0
	_suavidade_da_pose = suavidade
	if nome != "":
		_pose_extra = POSES.get(nome, {})
		if _peso_da_pose < 0.05 and rig and rig.pose and not de_skate:
			rig.aplicar_imediato(_pose_extra)


func acenar(duracao: float) -> void:
	_nome_da_pose = "aceno"
	_suavidade_da_pose = 14.0
	_acena = duracao


## Clipe de uma vez só (soco, dano, dança...): no fim volta sozinho ao clipe parado.
## O que o chefe leva na mão direita cai ao lado dele, deitado.
func largar_arma() -> void:
	for no: MeshInstance3D in rig.anexo("hand_r", true).find_children("*", "MeshInstance3D", true, false):
		if not no.visible:
			continue
		var caida := MeshInstance3D.new()
		caida.mesh = no.mesh
		caida.material_override = no.material_override
		var tamanho := no.get_aabb()
		caida.position = Vector3(-1.5, 0.06, 0.2) - tamanho.get_center() * rig.scale.x + Vector3(0, tamanho.size.y * 0.5 * rig.scale.x, 0)
		caida.scale = rig.scale
		add_child(caida)
		no.visible = false


func clipe(nome: StringName, velocidade := 1.0, em_ciclo := false) -> void:
	if rig == null or not rig.tem_animacao(nome):
		return
	_clipe_solto = nome
	_t_clipe = INF if em_ciclo else rig.duracao(nome) / maxf(velocidade, 0.05)
	_nome_da_pose = ""
	rig.tocar(nome, 0.12, velocidade, true)


func expressao(nome: String) -> void:
	if rosto:
		rosto.definir(RostoExpressivo.Expressao[nome])


func agachar(sim: bool) -> void:
	_agacha = sim


## Tremelique de quem está virando zumbi.
func tremer(forca: float) -> void:
	_treme = forca


func manobra(id: String, altura: float, duracao: float, giro_do_corpo := true) -> void:
	if boneco == null or not de_skate:
		return
	var m := BancoDeDados.manobra(StringName(id))
	_acao = {"tipo": "ar", "m": m, "t": 0.0, "dur": duracao, "altura": altura, "y0": position.y, "gira": giro_do_corpo}
	Audio.tocar("ollie", -6.0, 0.08)


## Pula no trilho, desliza por ele e desce rodando do outro lado. `trilho` é um Trilho da pista ou, no cenário em
## movimento, o corrimão que vem vindo (aí quem anda é ele, e o skatista só entra na linha). A altura e a linha saem
## sempre da peça: não há como raspar no ar.
func grindar(id: String, trilho: Node3D, duracao: float) -> void:
	if boneco == null or not de_skate or trilho == null:
		return
	_acao = {"tipo": "grind", "m": BancoDeDados.manobra(StringName(id)), "t": 0.0, "dur": duracao, "trilho": trilho, "de": position, "altura": 0.0}
	if velocidade_do_mundo <= 0.0:
		var ponta := _pontas_do_trilho(trilho)
		var rumo := _trajeto.direcao(clampf(_t_mov / _dur_mov, 0.0, 1.0)) if _trajeto else Vector3(sin(rotation.y), 0, cos(rotation.y))
		var ao_longo := (ponta[1] - ponta[0]).normalized()
		if ao_longo.dot(rumo) < 0.0:
			ponta.reverse()
			ao_longo = -ao_longo
		var v := maxf(_velocidade, 3.0)
		var inteiro := ponta[0].distance_to(ponta[1])
		var entra := clampf((position - ponta[0]).dot(ao_longo) + v * SUBIDA_DO_GRIND, 0.25, maxf(inteiro - 1.5, 0.25))
		_acao.merge({"entra": ponta[0] + ao_longo * entra, "sai": ponta[0] + ao_longo * minf(entra + v * duracao, inteiro - 0.2), "rumo": ao_longo * v})
		_trajeto = null
	Audio.tocar("ollie", -8.0, 0.08)


## As duas pontas do tampo do trilho, no espaço em que o boneco anda.
func _pontas_do_trilho(trilho: Node3D) -> Array[Vector3]:
	var para_ca := (get_parent() as Node3D).global_transform.affine_inverse()
	if trilho is Trilho:
		return [para_ca * (trilho as Trilho).a_global(), para_ca * (trilho as Trilho).b_global()]
	var pontas: PackedVector3Array = trilho.get_meta("trilho")
	var t := para_ca * trilho.global_transform
	return [t * pontas[0], t * pontas[1]]


## Leva o boneco pela linha do trilho (chão embaixo dele; quem sobe é o `boneco`, em _posar_no_skate).
func _mover_no_trilho(delta: float) -> void:
	var t := float(_acao["t"]) + delta
	var dur: float = _acao["dur"]
	var de: Vector3 = _acao["de"]
	if not _acao.has("entra"):
		var ponta := _pontas_do_trilho(_acao["trilho"])
		var perto := Geometry3D.get_closest_point_to_segment(Vector3(ponta[0].x, ponta[0].y, position.z), ponta[0], ponta[1])
		_acao["altura"] = perto.y - position.y
		position.x = lerpf(de.x, perto.x, clampf(t / SUBIDA_DO_GRIND, 0.0, 1.0))
		return
	var entra: Vector3 = _acao["entra"]
	var sai: Vector3 = _acao["sai"]
	var rumo: Vector3 = _acao["rumo"]
	var onde := sai + rumo * maxf(t - SUBIDA_DO_GRIND - dur, 0.0)
	if t < SUBIDA_DO_GRIND:
		onde = de.lerp(entra, t / SUBIDA_DO_GRIND)
		onde.y = entra.y
	elif t < SUBIDA_DO_GRIND + dur:
		onde = entra.lerp(sai, (t - SUBIDA_DO_GRIND) / dur)
	_velocidade = rumo.length()
	position = Vector3(onde.x, de.y, onde.z)
	_acao["altura"] = onde.y - de.y
	rotation.y = lerp_angle(rotation.y, atan2(rumo.x, rumo.z), 1.0 - exp(-16.0 * delta))
	if t >= SUBIDA_DO_GRIND + dur + DESCIDA_DO_GRIND:
		# Desceu: segue rodando na mesma linha até o roteiro mandar outra coisa.
		mover([position + rumo * 1.4], 1.4)


## Distância (m) entre o eixo do shape e o trilho em que ele desliza agora; -1 fora do trilho. Os testes cobram.
func folga_do_grind() -> float:
	if _acao.get("tipo", "") != "grind" or not _acao.has("raspou") or float(_acao["t"]) > SUBIDA_DO_GRIND + float(_acao["dur"]):
		return -1.0
	var ponta := _pontas_do_trilho(_acao["trilho"])
	var pe := (get_parent() as Node3D).global_transform.affine_inverse() * boneco.to_global(Vector3.ZERO)
	return pe.distance_to(Geometry3D.get_closest_point_to_segment(pe, ponta[0], ponta[1]))


func manobrando() -> bool:
	return not _acao.is_empty()


func andando() -> bool:
	return _trajeto != null


func velocidade_de_skate() -> float:
	return maxf(_velocidade, velocidade_do_mundo) if de_skate else 0.0


## Altura dos olhos no mundo (câmera e olhares).
func ponto_da_cabeca() -> Vector3:
	if rig:
		return rig.anexo("Head").global_transform * (rig.olhos if rig.olhos != Vector3.ZERO else Vector3(0, 1.6, 0))
	return global_position + global_basis.y * 2.0


# --- Quadro a quadro ------------------------------------------------------------------------------------
func atualizar(delta: float) -> void:
	_tempo += delta
	_mover_se(delta)
	if _girando:
		rotation.y = lerp_angle(rotation.y, _giro_alvo, 1.0 - exp(-9.0 * delta))
		if absf(wrapf(_giro_alvo - rotation.y, -PI, PI)) < 0.02:
			_girando = false
	if forma:
		_mexer_forma(delta)
		return
	if rig == null:
		return
	_atualizar_olhar(delta)
	if de_skate:
		_posar_no_skate(delta, false)
		return
	_perambular(delta)
	if _clipe_solto != &"":
		_t_clipe -= delta
		if _t_clipe <= 0.0:
			_clipe_solto = &""
			if _trajeto == null:
				rig.tocar(_clipe_parado, 0.25)
	elif _trajeto == null and not zumbi:
		# Falando de pé, o corpo gesticula.
		rig.tocar(&"parado_conversando" if falando else _clipe_parado, 0.3)
	_posar_a_pe(delta)
	rig.position.x = sin(_tempo * 47.0 + _fase) * 0.02 * _treme


func _mover_se(delta: float) -> void:
	_velocidade = 0.0
	if _acao.get("tipo", "") == "grind":
		_mover_no_trilho(delta)
		return
	if _trajeto == null:
		if no_chao and _acao.is_empty() and _vaga <= 0.0:
			_assentar()
		return
	_t_mov += delta
	var p := clampf(_t_mov / _dur_mov, 0.0, 1.0)
	var antes := position
	var q := p * p * (3.0 - 2.0 * p) if _facil else p
	var alvo := _trajeto.amostra(q)
	var d := _trajeto.direcao(q)
	position.x = alvo.x
	position.z = alvo.z
	if _y_livre or not no_chao:
		position.y = alvo.y
	else:
		position.y = _altura_do_piso(antes.y)
	_velocidade = _trajeto.comprimento / _dur_mov
	if velocidade_do_mundo > 0.0:
		d.z += velocidade_do_mundo * _dur_mov * 0.04  # desviar numa perseguição é ir em diagonal
	if _de_costas:
		d = -d
	if Vector2(d.x, d.z).length() > 0.005:
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-10.0 * delta))
	if p >= 1.0:
		_trajeto = null
		if rig and not de_skate and _clipe_solto == &"":
			rig.tocar(_clipe_parado, 0.25)


func _assentar() -> void:
	if no_chao and is_inside_tree():
		position.y = _altura_do_piso(position.y)


## Piso do lugar embaixo do boneco; sem colisão (cenários de cutscene), o piso é a altura em que ele está.
func _altura_do_piso(padrao: float) -> float:
	var mundo := get_world_3d()
	if mundo == null:
		return padrao
	var de := global_position + Vector3(0, 0.9, 0)
	var raio := PhysicsRayQueryParameters3D.create(de, de + Vector3(0, -7.0, 0), Constantes.CAMADA_MUNDO)
	var achado := mundo.direct_space_state.intersect_ray(raio)
	if achado.is_empty():
		return padrao
	var pai := get_parent() as Node3D
	return (achado["position"] as Vector3).y - (pai.global_position.y if pai else 0.0)


func _atualizar_olhar(delta: float) -> void:
	if _olhar == null:
		return
	_olhar.aceno = sin(_tempo * 7.5) * 4.0 if falando else 0.0
	if rosto:
		rosto.falando = falando
	var alvo: Variant = alvo_do_olhar
	if alvo == null and not zumbi and is_instance_valid(quem_fala) and quem_fala != self and quem_fala.visible \
			and quem_fala.global_position.distance_to(global_position) < 16.0:
		alvo = quem_fala
	if alvo == null and not zumbi:
		# Ninguém falando: olha em volta de tempos em tempos.
		_troca_de_olhar -= delta
		if _troca_de_olhar <= 0.0:
			_troca_de_olhar = randf_range(1.2, 3.2)
			_olhar_solto = Vector3(randf_range(-3.5, 3.5), randf_range(1.1, 2.1), 5.0)
		_olhar.alvo = global_transform * _olhar_solto
		_olhar.com_alvo = not _nome_da_pose in ["bebe", "engasga", "caido", "lata_na_mao", "sentado_lata", "ajoelhado_shape"]
		return
	_olhar.com_alvo = alvo != null
	if alvo is AtorDeCena:
		_olhar.alvo = (alvo as AtorDeCena).ponto_da_cabeca()
	elif alvo is Node3D and is_instance_valid(alvo):
		_olhar.alvo = (alvo as Node3D).global_position
	elif alvo is Vector3:
		_olhar.alvo = (get_parent() as Node3D).global_transform * (alvo as Vector3)


## Zumbi (ou figurante) que perambula perto de onde foi posto.
func _perambular(delta: float) -> void:
	if _vaga <= 0.0 or _nome_da_pose != "":
		return
	_t_ronda -= delta
	if _trajeto == null and _t_ronda <= 0.0:
		_t_ronda = randf_range(2.0, 4.5)
		var ronda := _vaga
		var a := randf() * TAU
		mover([_origem_da_ronda + Vector3(cos(a), 0, sin(a)) * randf_range(0.3, 1.0) * ronda], randf_range(1.4, 2.6))
		_vaga = ronda


func _posar_a_pe(delta: float) -> void:
	var quer := 1.0 if _nome_da_pose != "" else 0.0
	if _acena > 0.0:
		_acena -= delta
		_pose_extra = {"braco_d": Vector3(0, 0, -150), "antebraco_d": Vector3(0, 0, sin(_tempo * 12.0) * 28.0), "braco_e": Vector3(0, 0, 8), "cabeca": Vector3(0, 0, 6)}
		if _acena <= 0.0:
			_nome_da_pose = ""
	if quer <= 0.0 and _peso_da_pose <= 0.0:
		return
	_peso_da_pose = move_toward(_peso_da_pose, quer, delta * 5.0)
	rig.pose.so_em_cima = _trajeto != null or not _pose_extra.has("perna_e")
	rig.definir_influencia_pose(_peso_da_pose)
	var pose := _pose_extra
	if _peso_da_pose > 0.0:
		# Respira mesmo dentro da pose.
		pose = _pose_extra.duplicate()
		pose["tronco"] = (pose.get("tronco", Vector3.ZERO) as Vector3) + Vector3(sin(_tempo * 1.9 + _fase) * 1.6, sin(_tempo * 0.7 + _fase) * 2.0, 0)
		if falando:
			pose["antebraco_e"] = (pose.get("antebraco_e", Vector3.ZERO) as Vector3) + Vector3(sin(_tempo * 5.0) * 9.0 - 9.0, 0, 0)
		if _nome_da_pose == "guitarra":
			pose["antebraco_d"] = (pose["antebraco_d"] as Vector3) + Vector3(sin(_tempo * 26.0) * 14.0, 0, 0)
			pose["cabeca"] = Vector3(12.0 + sin(_tempo * 13.0) * 16.0, 0, 0)
		rig.aplicar(pose, _suavidade_da_pose, delta)


func _posar_no_skate(delta: float, imediato: bool) -> void:
	var b := boneco
	var pose := b.pose_base()
	b.rot_raiz = PI * 0.5
	var pos := Vector3(0, BonecoNoSkate.ALTURA_PIVO, 0)
	var rot := Vector3.ZERO
	var y := 0.0
	var girar_shape_livre := false
	if _acao.is_empty():
		var v := maxf(_velocidade, velocidade_do_mundo)
		b.giro_corpo.rotation = Vector3.ZERO
		if _agacha:
			b.pes_no_shape(pose, 0.62)
			pose["tronco"] = Vector3(30, 0, 0)
			pose["braco_e"] = Vector3(0, 0, 52)
			pose["braco_d"] = Vector3(0, 0, -52)
		elif v > 0.6 and _remando():
			_ciclo = fmod(_ciclo + delta * lerpf(1.0, 1.55, clampf(v / 10.0, 0.0, 1.0)), 1.0)
			b.posar_remada(pose, _ciclo)
		else:
			b.pes_no_shape(pose, 0.86 + sin(_tempo * 2.1 + _fase) * 0.012)
			pose["braco_e"] = Vector3(sin(_tempo * 1.7) * 5.0, 0, 34)
			pose["braco_d"] = Vector3(-sin(_tempo * 1.7) * 5.0, 0, -34)
	else:
		_acao["t"] = float(_acao["t"]) + delta
		var t: float = _acao["t"]
		var dur: float = _acao["dur"]
		var m: DadosDaManobra = _acao["m"]
		if _acao["tipo"] == "ar":
			var s := clampf(t / dur, 0.0, 1.0)
			y = float(_acao["altura"]) * 4.0 * s * (1.0 - s)
			var p := inverse_lerp(0.06, 0.94, s)
			if p >= 0.0 and p < 1.0 and m.tipo == DadosDaManobra.Tipo.AEREA:
				b.posar_aerea(pose, m, p, m.rotacao_prancha * m.giro_da_prancha_em(p), m.rotacao_corpo * m.giro_do_corpo_em(p) if _acao["gira"] else 0.0)
				girar_shape_livre = true
			else:
				b.giro_corpo.rotation = Vector3.ZERO
				pos.y += BonecoNoSkate.SUBIDA_NO_AR * sin(s * PI)
				b.pose_de_voo(pose)
		else:
			var trilho: float = _acao["altura"]
			var total := SUBIDA_DO_GRIND + dur + DESCIDA_DO_GRIND
			if t < SUBIDA_DO_GRIND:
				var s := t / SUBIDA_DO_GRIND
				y = trilho * s + 1.1 * s * (1.0 - s)
				b.pose_de_voo(pose)
			elif t < SUBIDA_DO_GRIND + dur:
				if not _acao.has("raspou"):
					_acao["raspou"] = true
					Audio.tocar("aterrissagem", -6.0)
				y = trilho
				var alvos := b.posar_continua(pose, m)
				pos = alvos["pos"]
				rot = alvos["rot"]
				pose["braco_e"] = Vector3(sin(_tempo * 9.0) * 12.0, 0, 75)
				pose["braco_d"] = Vector3(cos(_tempo * 8.0) * 12.0, 0, -75)
				if fmod(t, 0.06) < delta:
					EfeitosVisuais.faiscas(global_position + Vector3(0, 0.1, 0), Color(1.0, 0.85, 0.3), 3)
			else:
				var s := clampf((t - SUBIDA_DO_GRIND - dur) / DESCIDA_DO_GRIND, 0.0, 1.0)
				y = trilho * (1.0 - s) + 1.1 * s * (1.0 - s)
				b.pose_de_voo(pose)
			dur = total
		if t >= dur:
			if m.tipo == DadosDaManobra.Tipo.AEREA and _acao["tipo"] == "ar" and _acao["gira"] and absf(fmod(m.rotacao_corpo, 360.0)) > 1.0:
				_virado = fmod(_virado + m.rotacao_corpo, 360.0)
			_acao = {}
			y = 0.0
			b.giro_corpo.rotation = Vector3.ZERO
			Audio.tocar("aterrissagem", -3.0)
			EfeitosVisuais.poeira(global_position, 6)
	# Só a parte de cima da pose do roteiro (apontar, acenar, segurar a lata) entra por cima do skate.
	if _nome_da_pose != "" and _acao.is_empty():
		for junta: String in _pose_extra:
			if junta in ["braco_e", "braco_d", "antebraco_e", "antebraco_d"]:
				pose[junta] = _pose_extra[junta]
	b.position.y = y
	b.rotation.y = deg_to_rad(_virado)
	var fator := 1.0 if imediato else 1.0 - exp(-20.0 * delta)
	if not girar_shape_livre:
		b.pivo_skate.position = b.pivo_skate.position.lerp(pos, fator)
		b.pivo_skate.rotation = b.pivo_skate.rotation.lerp(rot, fator) if b.pivo_skate.rotation.length() < 1.6 else rot
	if imediato:
		rig.rotation.y = b.rot_raiz
		rig.aplicar_imediato(pose)
		return
	rig.rotation.y = lerp_angle(rig.rotation.y, b.rot_raiz, 1.0 - exp(-12.0 * delta))
	rig.aplicar(pose, b.suavidade, delta)
	_inclinar_com_o_piso(delta)


## Rema por uns impulsos e depois desliza; em perseguição, não para de remar.
func _remando() -> bool:
	return velocidade_do_mundo > 0.5 or fmod(_tempo + _fase, 3.4) < 1.9


## Em rampa, bowl ou tobogã, o skatista acompanha a inclinação do piso.
func _inclinar_com_o_piso(delta: float) -> void:
	var alvo := Vector3.UP
	if no_chao and _acao.is_empty() and _velocidade > 0.2:
		var frente := global_basis.z.normalized()
		var a := _altura_em(global_position + frente * 0.45)
		var c := _altura_em(global_position - frente * 0.45)
		var lado := global_basis.x.normalized()
		var e := _altura_em(global_position + lado * 0.35)
		var d := _altura_em(global_position - lado * 0.35)
		if not is_nan(a + c + e + d):
			alvo = (frente * 0.9 + Vector3(0, a - c, 0)).cross(lado * 0.7 + Vector3(0, e - d, 0)).normalized()
			if alvo.y < 0.0:
				alvo = -alvo
			if alvo.y < 0.35:
				alvo = Vector3.UP
	elif _y_livre and _trajeto and _acao.is_empty():
		var d := _trajeto.direcao(clampf(_t_mov / _dur_mov, 0.0, 1.0)).normalized()
		if d.length() > 0.5 and absf(d.y) < 0.9:
			alvo = d.cross(Vector3.UP.cross(d).normalized()).normalized()
			if alvo.y < 0.0:
				alvo = -alvo
	var local := global_basis.inverse() * alvo
	var quer := Vector3(atan2(local.z, local.y), 0, -atan2(local.x, local.y))
	boneco.rotation.x = lerp_angle(boneco.rotation.x, quer.x, 1.0 - exp(-14.0 * delta))
	boneco.rotation.z = lerp_angle(boneco.rotation.z, quer.z, 1.0 - exp(-14.0 * delta))


func _altura_em(p: Vector3) -> float:
	var de := p + Vector3(0, 0.9, 0)
	var raio := PhysicsRayQueryParameters3D.create(de, de + Vector3(0, -3.0, 0), Constantes.CAMADA_MUNDO)
	var achado := get_world_3d().direct_space_state.intersect_ray(raio)
	return (achado["position"] as Vector3).y if not achado.is_empty() else NAN


## Mãe do Metrô e Glubão respiram e se mexem pelo próprio construtor (pose simples).
func _mexer_forma(delta: float) -> void:
	var pose := pose_da_forma.duplicate()
	var sobe := Vector3(0, sin(_tempo * 2.2 + _fase) * 0.04, 0)
	pose["quadril_pos"] = (pose.get("quadril_pos", Vector3.ZERO) as Vector3) + sobe
	forma.call("aplicar", pose, 5.0, delta)
