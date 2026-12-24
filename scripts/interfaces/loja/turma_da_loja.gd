class_name TurmaDaLoja
extends Node3D
## Quem mora na loja: os skatistas liberados que não são o escolhido, cada um na sua, e o Seu Zé.
##   BODE lixa um shape ou dorme no sofá de pneu · RATA desmonta um rolamento no chão · TIJOLO leva a mesma
##   caixa de um lado para o outro · CORRE lê o celular e reclama da nota · MARROM cola cartaz (depois que o
##   palco existe, afina a guitarra) · FOMINHA roda pião no chão e briga com ele quando para
## De vez em quando olham para o objeto escolhido no menu. Na primeira vez que a loja aparece num estado
## novo, param tudo e olham espantados para a novidade.
##
## Um boneco por quadro é montado, para a loja abrir no mesmo tempo de sempre.

const LUGARES := {
	"bode": [Vector3(2.9, 0, 1.5), -41.0],
	"rata": [Vector3(1.05, 0, 1.3), -8.0],
	"tijolo": [Vector3(-4.4, 0, -2.5), 90.0],
	"corre": [Vector3(-2.6, 0, 1.45), 34.0],
	"marrom": [Vector3(-2.85, 0, -0.7), 22.0],
	"fominha": [Vector3(-0.75, 0, 1.55), 6.0],
}
const TIJOLO_VAI_ATE := -2.95
const ESPANTO := 5.0
const MADEIRA := Color(0.55, 0.4, 0.26)
const DORMINDO := RostoExpressivo.Expressao.FELIZ

const SENTADO := {"quadril_pos": Vector3(0, -0.46, 0), "tronco": Vector3(14, 0, 0), "cabeca": Vector3(12, 0, 0), "perna_e": Vector3(-84, 0, 9), "canela_e": Vector3(82, 0, 0),
	"perna_d": Vector3(-84, 0, -9), "canela_d": Vector3(82, 0, 0), "braco_e": Vector3(-34, 0, 6), "antebraco_e": Vector3(-62, 0, 0), "braco_d": Vector3(-34, 0, -6), "antebraco_d": Vector3(-62, 0, 0)}
const NO_CHAO := {"quadril_pos": Vector3(0, -0.74, 0), "tronco": Vector3(20, 0, 0), "cabeca": Vector3(20, 0, 0), "perna_e": Vector3(-78, 0, 42), "canela_e": Vector3(112, 0, 0),
	"perna_d": Vector3(-78, 0, -42), "canela_d": Vector3(112, 0, 0), "braco_e": Vector3(-42, 0, -4), "antebraco_e": Vector3(-56, 0, 0), "braco_d": Vector3(-42, 0, 4), "antebraco_d": Vector3(-56, 0, 0)}
const AJOELHADA := {"quadril_pos": Vector3(0, -0.5, 0), "tronco": Vector3(44, 0, 0), "cabeca": Vector3(8, 0, 0), "perna_e": Vector3(-14, 0, 8), "canela_e": Vector3(100, 0, 0), "perna_d": Vector3(-14, 0, -8), "canela_d": Vector3(100, 0, 0),
	"braco_e": Vector3(-72, 0, 14), "antebraco_e": Vector3(-6, 0, 0), "braco_d": Vector3(-78, 0, -4), "antebraco_d": Vector3(-10, 0, 0)}
const DEITADO := {"quadril_pos": Vector3(0, -0.4, 0), "quadril": Vector3(-86, 0, 0), "cabeca": Vector3(14, 30, 0), "perna_e": Vector3(-22, 0, 6), "canela_e": Vector3(44, 0, 0), "perna_d": Vector3(6, 0, -8), "canela_d": Vector3(24, 0, 0),
	"braco_e": Vector3(-26, 0, -14), "antebraco_e": Vector3(-70, 30, 0), "braco_d": Vector3(18, 0, -34), "antebraco_d": Vector3(-20, 0, 0)}

var estado: DadosDaLoja
var bonecos: Dictionary = {}
## Seu Zé.
var dono: BonecoDaLoja
## Quem ainda falta montar (um por quadro).
var _fila: Array[String] = []
var _aderecos: Dictionary = {}
var _tempo := 0.0
var _espanto := 0.0
var _novidade := Vector3.ZERO
var _foco: Variant = null
var _roncos: Array = []
var _rumo_do_tijolo := 1.0
var _pausa_do_tijolo := 1.5
var _caixa: Node3D
var _reclama: Label3D
var _vassoura: Node3D
var _lixa: Node3D
var _piao: Node3D


func montar(novo: DadosDaLoja, novidade: bool) -> void:
	estado = novo
	_criar_dono()
	if novidade:
		_espanto = ESPANTO
		_novidade = estado.novidade


## Quem aparece: os liberados, menos o escolhido.
func definir_escolhido(id: String) -> void:
	for quem: String in LUGARES:
		var fica := quem != id and Salvamento.personagem_liberado(StringName(quem))
		if fica and not bonecos.has(quem) and not _fila.has(quem):
			_fila.append(quem)
		elif not fica:
			_fila.erase(quem)
			if bonecos.has(quem):
				(bonecos[quem] as Node).queue_free()
				(_aderecos[quem] as Node).queue_free()
				bonecos.erase(quem)
				_aderecos.erase(quem)


## Monta quem falta de uma vez (testes).
func montar_tudo() -> void:
	while not _fila.is_empty():
		_criar(_fila.pop_front())


## O objeto escolhido no menu (null = nenhum): de vez em quando eles olham para lá.
func reparar_em(ponto: Variant) -> void:
	_foco = ponto


## Volume de cada um, para conferir que não tampa os objetos do menu.
func ocupados() -> Array:
	var lista: Array = []
	var altura := {"bode": 0.95 if _bode_acordado() else 0.72, "rata": 0.95, "tijolo": 1.85, "corre": 1.36, "marrom": 1.45 if estado.indice >= 4 else 1.05, "fominha": 0.95}
	for quem: String in bonecos:
		var p := (bonecos[quem] as Node3D).position
		var largo := Vector3(1.5, 0, 1.3) if quem == "bode" else Vector3(0.7, 0, 0.7)
		lista.append([quem, AABB(Vector3(p.x - largo.x * 0.5, 0, p.z - largo.z * 0.5), largo + Vector3(0, altura[quem], 0))])
	return lista


# --- Montagem ------------------------------------------------------------------------------------------------
func _criar(quem: String) -> void:
	var dados := BancoDeDados.personagem(StringName(quem))
	var b := BonecoDaLoja.criar(dados.aparencia_completa())
	b.name = "Turma_" + quem
	b.position = LUGARES[quem][0]
	b.rotation.y = deg_to_rad(LUGARES[quem][1])
	add_child(b)
	bonecos[quem] = b
	var a := Node3D.new()
	a.name = "Aderecos_" + quem
	a.transform = b.transform
	add_child(a)
	_aderecos[quem] = a
	call("_montar_" + quem, b, a)


func _malha(m: MalhaLowPoly) -> MeshInstance3D:
	return m.instancia(Materiais.personagem())


func _bode_acordado() -> bool:
	return estado.indice % 2 == 1


func _montar_bode(b: BonecoDaLoja, a: Node3D) -> void:
	# Sofá: três pneus de assento, três de encosto, uma tábua e uma manta.
	var m := MalhaLowPoly.new()
	var borracha := Color(0.09, 0.09, 0.1)
	for x: float in [-0.56, 0.0, 0.56]:
		m.tubo(Vector3(x, 0, 0), 0.3, 0.15, 0.17, 10, borracha)
		m.tubo(Vector3(x, 0.17, 0), 0.3, 0.15, 0.16, 10, borracha.lightened(0.05))
		m.cilindro(Vector3(x, 0.42, -0.44), 0.29, 0.17, 10, borracha.lightened(0.03), Vector3(78, 0, 0))
	m.caixa(Vector3(0, 0.35, 0), Vector3(1.7, 0.04, 0.5), MADEIRA)
	m.caixa(Vector3(0.05, 0.385, 0.01), Vector3(1.55, 0.04, 0.54), Color(0.55, 0.22, 0.2))
	for i in 5:
		m.caixa(Vector3(-0.6 + i * 0.32, 0.407, 0.01), Vector3(0.07, 0.004, 0.54), Color(0.9, 0.78, 0.4))
	a.add_child(_malha(m))
	if _bode_acordado():
		b.position += b.basis.z * 0.1
		b.pose(SENTADO)
		b.cara(RostoExpressivo.Expressao.CONCENTRADO)
		var shape := MalhaLowPoly.new()
		shape.caixa(Vector3(0, 0, 0), Vector3(0.74, 0.03, 0.22), Color(0.82, 0.64, 0.4))
		for x: float in [-1.0, 1.0]:
			shape.caixa(Vector3(0.4 * x, 0.02, 0), Vector3(0.12, 0.03, 0.18), Color(0.82, 0.64, 0.4), Vector3(0, 0, 14.0 * x))
		var no := _malha(shape)
		no.position = Vector3(0, 0.66, 0.46)
		no.rotation_degrees = Vector3(12, 0, 0)
		a.add_child(no)
		var lixa := MalhaLowPoly.new()
		lixa.caixa(Vector3.ZERO, Vector3(0.13, 0.05, 0.1), Color(0.2, 0.2, 0.21))
		_lixa = _malha(lixa)
		_lixa.position = Vector3(-0.1, 0.71, 0.45)
		a.add_child(_lixa)
	else:
		_lixa = null
		b.rotation.y += PI * 0.5
		b.position += Basis(Vector3.UP, deg_to_rad(LUGARES["bode"][1])).x * -0.05
		b.pose(DEITADO)
		b.cara(DORMINDO)
		_roncar(a, Vector3(-0.72, 0.75, 0.1))


func _montar_rata(b: BonecoDaLoja, a: Node3D) -> void:
	b.pose(NO_CHAO)
	b.cara(RostoExpressivo.Expressao.CONCENTRADO)
	# Pano com o rolamento em pedaços: esferas em fila, blindagem, chave.
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0.008, 0.72), Vector3(0.75, 0.014, 0.46), Color(0.28, 0.42, 0.6), Vector3(0, 6, 0))
	for i in 7:
		m.esfera(Vector3(-0.26 + i * 0.06, 0.035, 0.62), Vector3(0.02, 0.02, 0.02), Color(0.85, 0.87, 0.9))
	for x: float in [0.0, 0.13]:
		m.tubo(Vector3(-0.14 + x, 0.016, 0.8), 0.055, 0.03, 0.02, 10, Color(0.8, 0.82, 0.86))
	m.caixa(Vector3(0.22, 0.03, 0.76), Vector3(0.05, 0.03, 0.26), Constantes.COR_VERMELHO, Vector3(0, 22, 0))
	for i in 4:
		m.cilindro(Vector3(0.52 + 0.09 * (i % 2), 0, 0.5 + 0.12 * (i / 2)), 0.045, 0.06, 8, Color(0.95, 0.9, 0.75))
	a.add_child(_malha(m))
	var rolamento := MalhaLowPoly.new()
	rolamento.tubo(Vector3(0, -0.015, 0), 0.055, 0.025, 0.03, 10, Color(0.82, 0.84, 0.88))
	b.na_mao(_malha(rolamento), true, Vector3(0.03, 0, 0.04), Vector3(60, 0, 0))
	var chave := MalhaLowPoly.new()
	chave.caixa(Vector3(0, 0, 0.04), Vector3(0.025, 0.025, 0.2), Constantes.COR_AMARELO)
	b.na_mao(_malha(chave), false, Vector3(-0.02, 0, 0.03), Vector3(0, 0, 90))


func _montar_tijolo(b: BonecoDaLoja, _a: Node3D) -> void:
	b.rig.tocar(&"andar", 0.0, 0.9)
	b.rig.pose.so_em_cima = true
	b.pose(_carregando())
	var m := MalhaLowPoly.new()
	m.caixa(Vector3.ZERO, Vector3(0.52, 0.4, 0.4), Color(0.72, 0.54, 0.34))
	m.caixa(Vector3(0, 0.202, 0), Vector3(0.52, 0.006, 0.09), Color(0.9, 0.84, 0.62))
	m.caixa(Vector3(0, 0, 0.202), Vector3(0.3, 0.18, 0.006), Color(0.9, 0.86, 0.75))
	_caixa = _malha(m)
	_caixa.position = Vector3(0, 1.12, 0.44)
	b.add_child(_caixa)
	var r := Label3D.new()
	r.text = "COISAS"
	r.font = TemaDaInterface.fonte_marcador()
	r.font_size = 48
	r.pixel_size = 0.0019
	r.outline_size = 0
	r.modulate = Color(0.15, 0.13, 0.12)
	r.position = Vector3(0, 0, 0.208)
	_caixa.add_child(r)


static func _carregando() -> Dictionary:
	return {"tronco": Vector3(-7, 0, 0), "cabeca": Vector3(4, 0, 0), "braco_e": Vector3(-44, 0, 7), "antebraco_e": Vector3(-46, 0, 0), "braco_d": Vector3(-44, 0, -7), "antebraco_d": Vector3(-46, 0, 0)}


func _montar_corre(b: BonecoDaLoja, a: Node3D) -> void:
	var caixote := PecasDeCena.caixote()
	caixote.scale = Vector3(0.75, 0.7, 0.75)
	a.add_child(caixote)
	b.pose(_no_celular(0.0))
	var m := MalhaLowPoly.new()
	m.caixa(Vector3.ZERO, Vector3(0.085, 0.16, 0.014), Color(0.07, 0.07, 0.08))
	var celular := _malha(m)
	var tela := MalhaLowPoly.new()
	tela.caixa(Vector3(0, 0, -0.009), Vector3(0.07, 0.135, 0.003), Color.WHITE)
	celular.add_child(tela.instancia(Materiais.brilhante(Color(0.55, 0.85, 1.0), 1.6)))
	b.na_mao(celular, false, Vector3(-0.02, 0.0, 0.05), Vector3(-90, 0, 0))
	_reclama = Label3D.new()
	_reclama.text = "4,7?!"
	_reclama.font = TemaDaInterface.fonte_marcador()
	_reclama.font_size = 64
	_reclama.pixel_size = 0.0026
	_reclama.outline_size = 16
	_reclama.outline_modulate = Color(0.06, 0.05, 0.05)
	_reclama.modulate = Constantes.COR_AMARELO
	_reclama.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_reclama.visible = false
	a.add_child(_reclama)


static func _no_celular(bravo: float) -> Dictionary:
	var p := SENTADO.duplicate()
	p["cabeca"] = Vector3(lerpf(-6, -14, bravo), 0, 0)
	p["tronco"] = Vector3(lerpf(16, -4, bravo), 0, 0)
	p["braco_d"] = Vector3(-46, 0, -4)
	p["antebraco_d"] = Vector3(-72, -8, 0)
	p["braco_e"] = Vector3(-24, 0, 6).lerp(Vector3(-50, 0, 58), bravo)
	p["antebraco_e"] = Vector3(-52, 0, 0).lerp(Vector3(-48, 0, 10), bravo)
	return p


func _montar_marrom(b: BonecoDaLoja, a: Node3D) -> void:
	if estado.indice >= 4:
		# No palco, sentada na caixa, afinando.
		var m := MalhaLowPoly.new()
		m.caixa(Vector3(0, 0.38, 0), Vector3(0.46, 0.4, 0.4), Color(0.12, 0.12, 0.13))
		m.caixa(Vector3(0, 0.38, 0.202), Vector3(0.38, 0.32, 0.004), Color(0.28, 0.26, 0.25))
		a.add_child(_malha(m))
		b.position.y = 0.18
		b.pose(_tocando(0.0))
		var guitarra := PecasDeCena.guitarra()
		guitarra.position = Vector3(-0.1, 0.86, 0.3)
		guitarra.rotation_degrees = Vector3(-8, 0, 20)
		b.add_child(guitarra)
		return
	b.pose(AJOELHADA)
	b.cara(RostoExpressivo.Expressao.PROVOCANDO)
	# Cartaz do show no chão, balde de cola e o rolo.
	var folha := MalhaLowPoly.new()
	folha.caixa(Vector3(0, 0.008, 0.78), Vector3(0.62, 0.008, 0.8), Color(0.95, 0.92, 0.82), Vector3(0, -4, 0))
	folha.caixa(Vector3(0.01, 0.014, 0.66), Vector3(0.5, 0.004, 0.36), Color(0.75, 0.2, 0.4), Vector3(0, -4, 0))
	folha.cilindro(Vector3(0.52, 0, 0.62), 0.13, 0.22, 8, Color(0.75, 0.76, 0.78), Vector3.ZERO, 0.15)
	folha.cilindro(Vector3(0.52, 0.19, 0.62), 0.13, 0.01, 8, Color(0.96, 0.95, 0.9))
	a.add_child(_malha(folha))
	var r := Label3D.new()
	r.text = "SHOW HOJE"
	r.font = TemaDaInterface.fonte_grafite()
	r.font_size = 48
	r.pixel_size = 0.0021
	r.outline_size = 0
	r.modulate = Color(0.1, 0.09, 0.1)
	r.position = Vector3(0, 0.016, 1.02)
	r.rotation_degrees = Vector3(-90, -4, 0)
	a.add_child(r)
	var rolo := MalhaLowPoly.new()
	rolo.cilindro(Vector3(0, 0, -0.09), 0.035, 0.18, 8, Color(0.95, 0.94, 0.9), Vector3(90, 0, 0))
	rolo.viga(Vector3(0, 0, 0), Vector3(-0.16, 0.05, 0), Vector2(0.02, 0.02), Constantes.COR_VERMELHO)
	b.na_mao(_malha(rolo), false, Vector3(-0.1, -0.02, 0.02))


static func _tocando(t: float) -> Dictionary:
	var p := SENTADO.duplicate()
	p["tronco"] = Vector3(10, 8, 0)
	p["cabeca"] = Vector3(16 + sin(t * 1.1) * 4.0, 14, 6)
	p["braco_e"] = Vector3(-52, 0, 34)
	p["antebraco_e"] = Vector3(-62 + sin(t * 2.0) * 5.0, 26, 0)
	p["braco_d"] = Vector3(-16, 0, -20)
	p["antebraco_d"] = Vector3(-80 + maxf(sin(t * 3.2), 0.0) * 16.0, -30, 0)
	return p


func _montar_fominha(b: BonecoDaLoja, a: Node3D) -> void:
	b.pose(NO_CHAO)
	b.cara(RostoExpressivo.Expressao.CONCENTRADO)
	var m := MalhaLowPoly.new()
	m.cilindro(Vector3.ZERO, 0.008, 0.05, 6, Color(0.75, 0.77, 0.8))
	m.cilindro(Vector3(0, 0.045, 0), 0.03, 0.1, 8, Color(0.9, 0.25, 0.2), Vector3.ZERO, 0.11)
	m.cilindro(Vector3(0, 0.145, 0), 0.11, 0.03, 8, Color(1.0, 0.8, 0.12))
	m.cilindro(Vector3(0, 0.175, 0), 0.11, 0.05, 8, Color(0.16, 0.42, 0.82), Vector3.ZERO, 0.03)
	m.caixa(Vector3(0.06, 0.16, 0), Vector3(0.1, 0.032, 0.05), Constantes.COR_PAPEL)
	_piao = _malha(m)
	_piao.position = Vector3(0, 0, 0.72)
	a.add_child(_piao)
	# A fieira largada e o caderno da escola servindo de pista.
	var resto := MalhaLowPoly.new()
	resto.caixa(Vector3(0, 0.006, 0.72), Vector3(0.62, 0.012, 0.46), Color(0.25, 0.5, 0.85), Vector3(0, -8, 0))
	resto.caixa(Vector3(0, 0.013, 0.72), Vector3(0.56, 0.004, 0.4), Color(0.96, 0.95, 0.88), Vector3(0, -8, 0))
	for i in 5:
		resto.viga(Vector3(0.36 + 0.05 * i, 0.012, 0.56 + 0.07 * (i % 2)), Vector3(0.41 + 0.05 * i, 0.012, 0.56 + 0.07 * ((i + 1) % 2)), Vector2(0.012, 0.012), Color(0.95, 0.92, 0.8))
	a.add_child(_malha(resto))


func _roncar(pai: Node3D, onde: Vector3) -> void:
	for i in 3:
		var z := Label3D.new()
		z.text = "z"
		z.font = TemaDaInterface.fonte_marcador()
		z.font_size = 96
		z.pixel_size = 0.0014 + 0.0007 * i
		z.outline_size = 0
		z.modulate = Constantes.COR_PAPEL
		z.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		pai.add_child(z)
		_roncos.append([z, onde, i / 3.0])


# --- Seu Zé ----------------------------------------------------------------------------------------------------
func _criar_dono() -> void:
	dono = BonecoDaLoja.criar((MoradorDoMapa.GENTE["dono_da_loja"]["aparencia"] as Dictionary).merged({"rosto": {"largura": 1.08, "queixo_largo": 1.2, "nariz": Vector2(1.4, 1.1), "sobrancelha": 1.3}}))
	dono.name = "Dono"
	dono.position = Vector3(-4.62, 0.0, -4.62)
	dono.rotation.y = deg_to_rad(12.0)
	add_child(dono)
	match estado.dono:
		"cochila":
			dono.cara(DORMINDO)
			_roncar(self, Vector3(-4.42, 1.5, -4.0))
		"varre":
			dono.position = Vector3(-3.8, 0, -3.2)
			dono.rotation.y = deg_to_rad(35.0)
			dono.cara(RostoExpressivo.Expressao.CANSADO)
			var m := MalhaLowPoly.new()
			m.viga(Vector3(0, 0, 0), Vector3(0, 1.3, 0), Vector2(0.035, 0.035), Color(0.72, 0.54, 0.34))
			m.caixa(Vector3(0, 0.1, 0), Vector3(0.36, 0.2, 0.09), Color(0.85, 0.7, 0.3))
			_vassoura = _malha(m)
			dono.add_child(_vassoura)
		"segura":
			dono.cara(RostoExpressivo.Expressao.MEDO)
		"mascara":
			var mascara := MalhaLowPoly.new()
			var olhos := dono.rig.olhos if dono.rig.olhos != Vector3.ZERO else dono.rig.posicao_repouso("Head") + Vector3(0, 0.12, 0.16)
			MudancasDaLoja.desenhar_mascara(mascara, olhos + Vector3(0, 0, 0.05), 1.35)
			dono.rig.adicionar_malha_no_osso("Head", mascara.construir(Materiais.personagem()))
		"cafe":
			dono.cara(RostoExpressivo.Expressao.FELIZ)
			var bule := MalhaLowPoly.new()
			bule.cilindro(Vector3.ZERO, 0.1, 0.2, 9, Color(0.75, 0.2, 0.18), Vector3.ZERO, 0.075)
			bule.viga(Vector3(0.08, 0.06, 0), Vector3(0.19, 0.17, 0), Vector2(0.03, 0.03), Color(0.75, 0.2, 0.18))
			bule.viga(Vector3(-0.09, 0.05, 0), Vector3(-0.15, 0.14, 0), Vector2(0.02, 0.03), Color(0.1, 0.1, 0.1))
			dono.na_mao(_malha(bule), false, Vector3(-0.08, -0.1, 0.05), Vector3(0, 0, 90))
			var canecas := MalhaLowPoly.new()
			for i in 5:
				var p := Vector3(-5.1 + i * 0.22, 1.045, -3.82 + 0.05 * (i % 2))
				canecas.cilindro(p, 0.05, 0.09, 8, [Constantes.COR_PAPEL, Color(0.3, 0.6, 0.85), Color(0.95, 0.75, 0.2), Color(0.85, 0.35, 0.5), Color(0.4, 0.75, 0.4)][i])
				canecas.cilindro(p + Vector3(0, 0.085, 0), 0.04, 0.008, 8, Color(0.25, 0.14, 0.08))
			add_child(_malha(canecas))
	dono.pose(_pose_do_dono(0.0))


func _pose_do_dono(t: float) -> Dictionary:
	var folego := sin(t * 1.4)
	match estado.dono:
		"varre":
			var v := sin(t * 2.2)
			return {"tronco": Vector3(20, v * 12.0, 0), "cabeca": Vector3(14, 0, 0), "braco_e": Vector3(-52, 0, -6 + v * 8.0), "antebraco_e": Vector3(-34, 0, 0),
				"braco_d": Vector3(-30, 0, 8 + v * 8.0), "antebraco_d": Vector3(-46, 0, 0), "perna_e": Vector3(-12, 0, 8), "canela_e": Vector3(12, 0, 0), "perna_d": Vector3(10, 0, -8)}
		"segura":  # as duas mãos na caixa registradora
			return {"tronco": Vector3(16, -18, 0), "cabeca": Vector3(-6 + folego * 2.0, 30, 0), "braco_e": Vector3(-64, 0, -12), "antebraco_e": Vector3(-14, 0, 0), "braco_d": Vector3(-60, 0, 26), "antebraco_d": Vector3(-14, 0, 0)}
		"mascara":
			return {"tronco": Vector3(10 + folego * 2.0, 0, 0), "cabeca": Vector3(4, sin(t * 0.5) * 26.0, 0), "braco_e": Vector3(-42, 0, 22), "antebraco_e": Vector3(-34, 0, 0), "braco_d": Vector3(-42, 0, -22), "antebraco_d": Vector3(-34, 0, 0)}
		"cafe":
			var serve := smoothstep(0.2, 0.6, sin(t * 0.8))
			return {"tronco": Vector3(12, serve * 10.0, 0), "cabeca": Vector3(10, 0, 0), "braco_e": Vector3(-30, 0, 24), "antebraco_e": Vector3(-46, 0, 0), "braco_d": Vector3(-62 - serve * 14.0, 0, 4), "antebraco_d": Vector3(-34, 0, serve * 24.0)}
	return {"quadril_pos": Vector3(0, -0.06, 0), "quadril": Vector3(8, 0, 0), "tronco": Vector3(42.0 + folego * 2.5, 0, 0), "cabeca": Vector3(26, 0, 24),
		"braco_e": Vector3(-88, 0, 26), "antebraco_e": Vector3(-30, 60, 0), "braco_d": Vector3(-88, 0, -26), "antebraco_d": Vector3(-30, -60, 0)}


# --- Quadro a quadro ---------------------------------------------------------------------------------------------
func _process(delta: float) -> void:
	if not _fila.is_empty():
		_criar(_fila.pop_front())
	_tempo += delta
	_espanto = maxf(_espanto - delta, 0.0)
	for r: Array in _roncos.duplicate():
		if not is_instance_valid(r[0]):
			_roncos.erase(r)
			continue
		var z: Label3D = r[0]
		var f := fmod(_tempo * 0.28 + float(r[2]), 1.0)
		z.position = (r[1] as Vector3) + Vector3(f * 0.35 + sin(f * 7.0) * 0.05, f * 0.8, 0)
		z.modulate.a = sin(f * PI) * 0.8
	dono.pose(_pose_do_dono(_tempo), delta)
	if is_instance_valid(_vassoura):
		var v := sin(_tempo * 2.2)
		_vassoura.position = Vector3(0.1 + v * 0.26, 0, 0.62)
		_vassoura.rotation_degrees = Vector3(-20, 0, 6.0 + v * 10.0)
	for quem: String in bonecos:
		_viver(quem, bonecos[quem], delta)
	if not bonecos.has("tijolo"):
		return
	_andar_do_tijolo(bonecos["tijolo"], delta)


func _viver(quem: String, b: BonecoDaLoja, delta: float) -> void:
	var dorme := quem == "bode" and not _bode_acordado()
	# Espanto: todo mundo para e olha a novidade (o Bode nem acorda).
	if _espanto > 0.0 and not dorme:
		b.olhar(_novidade)
		b.cara(RostoExpressivo.Expressao.FELIZ if estado.indice == 6 else RostoExpressivo.Expressao.MEDO)
		if _espanto - delta <= 0.0:
			b.cara(RostoExpressivo.Expressao.NORMAL)
		return
	# Uma olhada no objeto escolhido a cada poucos segundos, cada um no seu tempo.
	var repara := _foco != null and not dorme and fmod(_tempo + hash(quem) % 7, 6.5) < 1.8
	b.olhar(_foco if repara else null)
	var t := _tempo + hash(quem) % 10
	match quem:
		"bode":
			if dorme:
				var p := DEITADO.duplicate()
				p["tronco"] = Vector3(sin(t * 1.3) * 3.0, 0, 0)
				b.pose(p, delta)
			else:
				var vai := sin(t * 5.0) if fmod(t, 5.0) < 3.6 else 0.0
				var p := SENTADO.duplicate()
				p["tronco"] = Vector3(18, vai * 4.0, 0)
				p["cabeca"] = Vector3(20, 0, 0)
				p["braco_d"] = Vector3(-46, 0, -2 + vai * 12.0)
				p["braco_e"] = Vector3(-40, 0, 16)
				b.pose(p, delta)
				if is_instance_valid(_lixa):
					_lixa.position.x = -0.1 + vai * 0.16
		"rata":
			var p := NO_CHAO.duplicate()
			p["antebraco_d"] = Vector3(-56, 0, sin(t * 6.0) * 14.0 if fmod(t, 4.0) < 2.6 else 0.0)
			p["tronco"] = Vector3(20 + sin(t * 1.2) * 2.0, 0, 0)
			b.pose(p, delta)
		"corre":
			var f := fmod(t, 11.0)
			var bravo := smoothstep(0.0, 0.3, f) * (1.0 - smoothstep(2.4, 2.8, f))
			b.pose(_no_celular(bravo * (0.8 + 0.2 * sin(t * 14.0))), delta)
			b.cara(RostoExpressivo.Expressao.RAIVA if bravo > 0.4 else RostoExpressivo.Expressao.CONCENTRADO)
			_reclama.visible = bravo > 0.05
			_reclama.position = Vector3(0.1, 1.5 + f * 0.07, 0.1)
			_reclama.modulate.a = bravo
			_reclama.outline_modulate.a = bravo
		"fominha":
			# Roda, bambeia, tomba; ele bate no chão de raiva e solta de novo.
			var f := fmod(t, 8.0)
			var caiu := f > 6.0
			var bambo := smoothstep(3.5, 6.0, f) * 0.35
			_piao.rotation = Vector3(0, 0, 1.35) if caiu else Vector3(sin(t * 7.0) * (0.06 + bambo), t * 24.0, cos(t * 7.0) * (0.06 + bambo))
			_piao.position.y = 0.09 if caiu else 0.014
			var p := NO_CHAO.duplicate()
			var bate := absf(sin((f - 6.0) * 9.0)) if caiu and f < 7.4 else 0.0
			p["cabeca"] = Vector3(24, sin(t * 1.4) * 6.0, 0)
			p["braco_d"] = Vector3(-42 - bate * 40.0, 0, 4)
			p["braco_e"] = Vector3(-42 - bate * 40.0, 0, -4)
			b.pose(p, delta)
			b.cara(RostoExpressivo.Expressao.RAIVA if caiu else RostoExpressivo.Expressao.CONCENTRADO)
		"marrom":
			if estado.indice >= 4:
				b.pose(_tocando(t), delta)
				b.cara(RostoExpressivo.Expressao.CONCENTRADO)
			else:
				var p := AJOELHADA.duplicate()
				p["braco_d"] = Vector3(-78 + sin(t * 3.0) * 12.0, 0, -4 + sin(t * 1.1) * 14.0)
				b.pose(p, delta)


## Vai com a caixa, põe no chão, limpa a testa, pega a mesma caixa e volta.
func _andar_do_tijolo(b: BonecoDaLoja, delta: float) -> void:
	var de := float((LUGARES["tijolo"][0] as Vector3).x)
	if _pausa_do_tijolo > 0.0 or _espanto > 0.0:
		if _espanto <= 0.0:
			_pausa_do_tijolo -= delta
		var f := clampf(1.0 - absf(_pausa_do_tijolo - 0.9) / 0.9, 0.0, 1.0)
		var baixa := smoothstep(0.0, 0.7, f) if _espanto <= 0.0 else 0.0
		b.rig.tocar(&"parado", 0.2)
		b.rig.pose.so_em_cima = baixa <= 0.01
		var p := _carregando()
		if baixa > 0.0:
			p["tronco"] = Vector3(lerpf(-7, 38, baixa), 0, 0)
			p["quadril_pos"] = Vector3(0, -0.3 * baixa, 0)
			for l: String in ["e", "d"]:
				p["perna_" + l] = Vector3(-62.0 * baixa, 0, 8.0 if l == "e" else -8.0)
				p["canela_" + l] = Vector3(84.0 * baixa, 0, 0)
		b.pose(p, delta)
		_caixa.position = Vector3(0, lerpf(1.12, 0.32, baixa), lerpf(0.44, 0.6, baixa))
		if _pausa_do_tijolo <= 0.0:
			_rumo_do_tijolo = 1.0 if b.position.x < (de + TIJOLO_VAI_ATE) * 0.5 else -1.0
		return
	b.rig.pose.so_em_cima = true
	b.rig.tocar(&"andar", 0.2, 0.9)
	b.pose(_carregando(), delta)
	_caixa.position = Vector3(0, 1.12 + absf(sin(_tempo * 5.0)) * 0.02, 0.44)
	b.rotation.y = rotate_toward(b.rotation.y, PI * 0.5 * _rumo_do_tijolo, delta * 4.0)
	b.position.x += _rumo_do_tijolo * 0.62 * delta
	if (_rumo_do_tijolo > 0.0 and b.position.x >= TIJOLO_VAI_ATE) or (_rumo_do_tijolo < 0.0 and b.position.x <= de):
		b.position.x = clampf(b.position.x, de, TIJOLO_VAI_ATE)
		_pausa_do_tijolo = 1.8
