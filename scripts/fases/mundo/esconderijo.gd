class_name Esconderijo
extends PontoDoMundo
## Esconderijo trancado: um cercado de alambrado com portão e cadeado, com a caixa de alguém
## lá dentro (fita misteriosa, latinhas e cura). Abre de dois jeitos: pagando latinhas ao
## portão ou estourando o cadeado com uma manobra de FLIP (certeira) colado no portão.

const TAMANHO := 4.4
const ALTURA := 2.4

## No Glub Park o esconderijo é a cabine do salva-vidas (telhado listrado e boia na parede).
var cabine := false
var preco := 12
var aberto := false
var _portao: Node3D
var _corpo_portao: StaticBody3D


func _ready() -> void:
	super()
	preco = 12 + Corrida.indice_fase * 3
	var m := MalhaLowPoly.new()
	var metal := Color(0.45, 0.47, 0.5)
	var meia := TAMANHO * 0.5
	# Postes, travessas e "tela" (faixas finas).
	for canto: Vector2 in [Vector2(-meia, -meia), Vector2(meia, -meia), Vector2(meia, meia), Vector2(-meia, meia)]:
		m.cilindro(Vector3(canto.x, 0, canto.y), 0.06, ALTURA, 5, metal)
	for lado in 4:
		var a := [Vector2(-meia, -meia), Vector2(meia, -meia), Vector2(meia, meia), Vector2(-meia, meia)][lado] as Vector2
		var b := [Vector2(meia, -meia), Vector2(meia, meia), Vector2(-meia, meia), Vector2(-meia, -meia)][lado] as Vector2
		if lado == 2:
			# Lado do portão (frente, +Z): só as pontas fixas.
			m.viga(Vector3(a.x, ALTURA, a.y), Vector3(a.x - 1.0, ALTURA, a.y), Vector2(0.05, 0.05), metal)
			m.viga(Vector3(b.x, ALTURA, b.y), Vector3(b.x + 1.0, ALTURA, b.y), Vector2(0.05, 0.05), metal)
			continue
		m.viga(Vector3(a.x, ALTURA, a.y), Vector3(b.x, ALTURA, b.y), Vector2(0.05, 0.05), metal)
		m.viga(Vector3(a.x, 0.1, a.y), Vector3(b.x, 0.1, b.y), Vector2(0.05, 0.05), metal)
		for i in 9:
			var p := Vector2(a).lerp(b, (i + 0.5) / 9.0)
			m.viga(Vector3(p.x, 0.1, p.y), Vector3(p.x, ALTURA, p.y), Vector2(0.015, 0.015), metal.darkened(0.2))
	# Caixote de dentro.
	m.caixa(Vector3(0, 0.4, -0.6), Vector3(1.2, 0.8, 0.9), Color(0.5, 0.36, 0.2))
	m.caixa(Vector3(0, 0.82, -0.6), Vector3(1.25, 0.06, 0.95), Color(0.42, 0.3, 0.16))
	add_child(instancia_de(m))
	# Colisão das três paredes.
	colisao(Vector3(0, ALTURA * 0.5, -meia), Vector3(TAMANHO, ALTURA, 0.2))
	colisao(Vector3(-meia, ALTURA * 0.5, 0), Vector3(0.2, ALTURA, TAMANHO))
	colisao(Vector3(meia, ALTURA * 0.5, 0), Vector3(0.2, ALTURA, TAMANHO))
	colisao(Vector3(-meia + 0.5, ALTURA * 0.5, meia), Vector3(1.0, ALTURA, 0.2))
	colisao(Vector3(meia - 0.5, ALTURA * 0.5, meia), Vector3(1.0, ALTURA, 0.2))
	# Portão de duas folhas com corrente e cadeado.
	_portao = Node3D.new()
	_portao.position = Vector3(-meia + 1.0, 0, meia)
	var folha := MalhaLowPoly.new()
	folha.viga(Vector3(0, 0.1, 0), Vector3(TAMANHO - 2.0, 0.1, 0), Vector2(0.05, 0.05), metal)
	folha.viga(Vector3(0, ALTURA - 0.1, 0), Vector3(TAMANHO - 2.0, ALTURA - 0.1, 0), Vector2(0.05, 0.05), metal)
	for i in 6:
		var x := (i + 0.5) / 6.0 * (TAMANHO - 2.0)
		folha.viga(Vector3(x, 0.1, 0), Vector3(x, ALTURA - 0.1, 0), Vector2(0.02, 0.02), metal.darkened(0.2))
	folha.caixa(Vector3((TAMANHO - 2.0) * 0.5, 1.1, 0.06), Vector3(0.26, 0.3, 0.1), Constantes.COR_AMARELO)
	_portao.add_child(instancia_de(folha))
	add_child(_portao)
	_corpo_portao = colisao(Vector3(0, ALTURA * 0.5, meia), Vector3(TAMANHO - 2.0, ALTURA, 0.2))
	if cabine:
		_montar_cabine()
	var placa := placa_pichada("SÓ SALVA-VIDAS" if cabine else "PROPRIEDADE PRIVADA", 30, Constantes.COR_VERMELHO, true)
	placa.position = Vector3(0, ALTURA + 0.35, meia + 0.05)
	add_child(placa)
	Eventos.manobra_executada.connect(_ao_manobrar)


func _montar_cabine() -> void:
	var m := MalhaLowPoly.new()
	for i in 8:
		var cor := Color(0.92, 0.45, 0.36) if i % 2 == 0 else Color(0.94, 0.91, 0.82)
		m.caixa(Vector3(-TAMANHO * 0.5 + (i + 0.5) * TAMANHO / 8.0, ALTURA + 0.72, 0), Vector3(TAMANHO / 8.0, 0.1, TAMANHO + 0.6), cor, Vector3(-9, 0, 0))
	add_child(instancia_de(m))
	var boia := BoiaDoRio.montar(Color(0.92, 0.3, 0.22), 0.6)
	boia.rotation.z = deg_to_rad(90.0)
	boia.position = Vector3(TAMANHO * 0.5 + 0.3, 1.5, 0)
	add_child(boia)


func pode_interagir() -> bool:
	return not aberto


func aparece_no_mapa() -> bool:
	return not aberto


func cor_no_mapa() -> Color:
	return COR_DESAFIO


func texto_interacao() -> String:
	return "Pagar o vigia (%d latinhas) · ou estoure o cadeado com um FLIP" % preco


func interagir(_j: Jogador) -> void:
	if gastar_latinhas(preco):
		abrir()
	else:
		Eventos.aviso.emit(CentralDeAvisos.Tipo.DICA, "Faltam latinhas: estoure o cadeado com um FLIP!", {})


func _ao_manobrar(manobra: DadosDaManobra, _dano: float, _pontos: int, _critico: bool) -> void:
	if aberto or manobra == null or manobra.familia() != DadosDaManobra.Familia.FLIP:
		return
	var j := jogador()
	if j and j.global_position.distance_to(to_global(Vector3(0, 1.0, TAMANHO * 0.5))) < 3.2:
		EfeitosVisuais.faiscas(to_global(Vector3(0, 1.1, TAMANHO * 0.5 + 0.1)), Constantes.COR_AMARELO, 16)
		abrir()


func abrir() -> void:
	aberto = true
	_corpo_portao.queue_free()
	var t := create_tween()
	t.tween_property(_portao, "rotation:y", deg_to_rad(100.0), 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Audio.tocar("impacto_forte", -4.0, 0.0, 1.4)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "ESCONDERIJO ABERTO!", {})
	recompensar(600, 10.0)
	var dentro := to_global(Vector3(0, 0.9, -0.6))
	var recompensas := get_tree().get_first_node_in_group(Constantes.GRUPO_RECOMPENSAS) as SistemaDeRecompensas
	if recompensas:
		recompensas.soltar("fita", dentro, 1.0)
		recompensas.soltar("cura", dentro + Vector3(0.6, 0, 0), 30.0)
		for i in 4:
			recompensas.soltar("latinha", dentro + Vector3(randf_range(-0.8, 0.8), 0, 0), 2.0 + Corrida.ciclo)
	Salvamento.incrementar("esconderijos")
