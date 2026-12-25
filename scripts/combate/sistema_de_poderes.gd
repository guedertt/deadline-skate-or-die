class_name SistemaDePoderes
extends Node
## Poderes da corrida (v4): onze poderes de rua, um poder exclusivo por personagem e as
## fusões (evolução de dois poderes no nível máximo). Cada um é uma melhoria com `habilidade`
## preenchida (dados/melhorias/poder_*.tres); o nível vem de AtributosDoJogador.
##
##  Rua:      trilha_de_gasolina, boombox, corrente, latas_bomba, spray_toxico,
##            corrimao_eletrico, cachorro_punk, rojao, shape_bumerangue, camera_lenta,
##            clone_fantasma.
##  Exclusivos: berro_do_bode (Bode), marmitas_bomba (Corre), microfonia (Marrom),
##            ratazanas (Rata), chuva_de_tijolos (Tijolo), pioes (Fominha).
##  Fusões:   inferno_de_rojao (gasolina + rojão), show_de_alta_tensao (boombox + corrimão
##            elétrico), matilha_fantasma (cachorro + clone), shape_acorrentado (corrente +
##            bumerangue), nuvem_quimica (spray + latas-bomba).
##
## Projéteis, minas e bichos são nós simples no container de efeitos, atualizados aqui.

const COR_FOGO := Color(1.0, 0.45, 0.1)
const COR_TOXICO := Color(0.55, 1.0, 0.2)
const COR_ELETRICO := Color(0.5, 0.85, 1.0)
const COR_SOM := Color(1.0, 0.35, 0.75)
const COR_FANTASMA := Color(0.55, 0.95, 1.0)
const MAX_POCAS := 30

@onready var jogador: Jogador = get_parent()

var _relogio := 0.0
## Piões girando ao mesmo tempo.
const MAX_PIOES := 6

var _recargas: Dictionary = {}
var _projeteis: Array = []
var _pocas: Array = []
var _boomboxes: Array = []
var _caes: Array = []
var _marmitas: Array = []
var _pioes: Array = []
var _batidas := 0
var _bumerangues: Array = []
var _fantasmas: Array = []
var _orbita: Node3D
var _acertos_orbita: Dictionary = {}
var _camera_lenta := 0.0
var _gerenciador: Node
var _material_fantasma: StandardMaterial3D


func _ready() -> void:
	var skate := get_node_or_null("../ControladorDoSkate") as ControladorDoSkate
	if skate:
		skate.decolou.connect(_ao_decolar)
		skate.grind_terminado.connect(_ao_sair_do_grind)
	Eventos.manobra_executada.connect(_ao_manobrar)
	Eventos.combo_atualizado.connect(_ao_combo)
	Eventos.batida.connect(_ao_bater)


func _exit_tree() -> void:
	if _camera_lenta > 0.0:
		Engine.time_scale = 1.0
	for lista in [_pocas, _boomboxes, _caes, _marmitas, _pioes, _bumerangues, _fantasmas, _projeteis]:
		for item in lista:
			var visual = item.get("visual") if item is Dictionary else null
			if visual is Node and is_instance_valid(visual):
				visual.queue_free()
	if _orbita and is_instance_valid(_orbita):
		_orbita.queue_free()


func nivel(id: String) -> int:
	return jogador.atributos.nivel_habilidade(id) if jogador and jogador.atributos else 0


func _marco(chave: String) -> bool:
	if not jogador.marcos.tem(chave):
		return false
	jogador.marcos.usou(chave)
	return true


func _mult() -> float:
	return jogador.atributos.mult_dano


## Multiplicador de dano das manobras (câmera lenta ligada).
func mult_dano_manobra() -> float:
	return 1.3 + 0.1 * nivel("camera_lenta") if _camera_lenta > 0.0 else 1.0


func camera_lenta_ativa() -> bool:
	return _camera_lenta > 0.0


func _pronto(id: String, intervalo: float) -> bool:
	if float(_recargas.get(id, 0.0)) > 0.0:
		return false
	_recargas[id] = intervalo
	return true


func _ger() -> Node:
	if _gerenciador == null or not is_instance_valid(_gerenciador):
		_gerenciador = get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	return _gerenciador


func _mais_proximo(centro: Vector3, raio: float, ignorar: Array = []) -> Node3D:
	var g := _ger()
	return g.alvo_mais_proximo(centro, raio, ignorar) if g else null


func _alvos(centro: Vector3, raio: float) -> Array:
	var g := _ger()
	return g.alvos_no_raio(centro, raio, 4.0) if g else []


func _container() -> Node:
	return EfeitosVisuais.container(get_tree())


# --- Laço -------------------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	_relogio += delta
	for id in _recargas.keys():
		_recargas[id] = float(_recargas[id]) - delta
	if _camera_lenta > 0.0:
		# A câmera lenta conta em tempo real (delta já vem desacelerado).
		_camera_lenta -= delta / maxf(Engine.time_scale, 0.05)
		if _camera_lenta <= 0.0 or not jogador.pode_agir():
			_camera_lenta = 0.0
			Engine.time_scale = 1.0
			if jogador.pode_agir() and _marco("corta"):
				jogador.marcos.area(jogador.global_position, 8.0, 45.0, {"repulsao": 10.0}, COR_FANTASMA)
				Audio.tocar("impacto_grave", -2.0, 0.0, 1.2)
	_atualizar_projeteis(delta)
	_atualizar_pocas(delta)
	_atualizar_boomboxes(delta)
	_atualizar_marmitas(delta)
	_atualizar_pioes(delta)
	_atualizar_bumerangues(delta)
	_atualizar_fantasmas(delta)
	_atualizar_caes(delta)
	_atualizar_orbita(delta)
	if not jogador.pode_agir():
		return
	_trilha_de_gasolina()
	_boombox()
	_corrente()
	_latas_bomba()
	_spray_toxico()
	_corrimao_eletrico()
	_shape_bumerangue()
	_berro_do_bode()
	_marmitas_bomba()
	_microfonia()
	_ratazanas()
	_chuva_de_tijolos()


# --- Gatilhos ---------------------------------------------------------------------------------
func _ao_decolar() -> void:
	var n := nivel("rojao")
	if n == 0 or not _pronto("rojao", 0.35):
		return
	var quantos := (2 if nivel("inferno_de_rojao") > 0 else 1) + (1 if _marco("rojao_duplo") else 0)
	var ignorar: Array = []
	for i in quantos:
		var alvo := _mais_proximo(jogador.global_position, 18.0, ignorar)
		if alvo == null:
			return
		ignorar.append(alvo)
		_disparar_rojao(alvo, n)


func _ao_manobrar(manobra: DadosDaManobra, dano: float, _pontos: int, _critico: bool) -> void:
	if not is_instance_valid(jogador) or not jogador.pode_agir():
		return
	if manobra.tipo != DadosDaManobra.Tipo.OLLIE:
		_acender_trilha(jogador.global_position, 16.0)
	var nc := nivel("clone_fantasma")
	if nc > 0 and dano > 0.0 and manobra.tipo != DadosDaManobra.Tipo.OLLIE and _pronto("clone_fantasma", 0.5):
		_fantasmas.append({"t": 0.45, "pos": jogador.global_position, "dano": dano * (0.35 + 0.07 * nc), "manobra": manobra.nome})
		if _marco("eco_do_eco"):
			_fantasmas.append({"t": 0.95, "pos": jogador.global_position, "dano": dano * (0.35 + 0.07 * nc), "manobra": manobra.nome})


func _ao_combo(contagem: int, _multiplicador: float, _nomes: PackedStringArray, _pontos: int) -> void:
	var n := nivel("camera_lenta")
	if n == 0 or contagem < (4 if _marco("lenta_mais_cedo") else 5) or _camera_lenta > 0.0:
		return
	if not _pronto("camera_lenta", maxf(22.0 - 2.0 * n, 12.0)):
		return
	_camera_lenta = 1.6 + 0.3 * n
	Engine.time_scale = 0.55
	Eventos.aviso.emit(CentralDeAvisos.Tipo.MANOBRA, "CÂMERA LENTA!", {"cor": COR_FANTASMA})
	Audio.tocar("combo_especial", -6.0, 0.0, 0.6)


func _ao_sair_do_grind() -> void:
	var n := nivel("corrimao_eletrico")
	if n == 0 or not jogador.habilidades:
		return
	jogador.habilidades.corrente_eletrica(jogador.global_position, (10.0 + 6.0 * n) * _mult(), 2 + n, [], COR_ELETRICO)
	EfeitosVisuais.faiscas(jogador.global_position + Vector3(0, 0.3, 0), COR_ELETRICO, 16)
	if _marco("curto_circuito"):
		_explodir(jogador.global_position, 4.5, (20.0 + 8.0 * n) * _mult(), COR_ELETRICO)


# --- Trilha de gasolina (fusão: Inferno de Rojão) -----------------------------------------------
func _trilha_de_gasolina() -> void:
	var n := nivel("trilha_de_gasolina")
	if n == 0 or not jogador.no_skate or not jogador.is_on_floor() or jogador.velocidade_horizontal() < 5.0:
		return
	if not _pronto("gasolina_poca", 0.42):
		return
	var visual := MeshInstance3D.new()
	var malha := MalhaLowPoly.new()
	var larga := 1.5 if _marco("poca_larga") else 1.0
	malha.cilindro(Vector3.ZERO, randf_range(0.55, 0.8) * larga, 0.02, 7, Color(0.16, 0.12, 0.1))
	visual.mesh = malha.construir(Materiais.cenario())
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_container().add_child(visual)
	visual.global_position = jogador.global_position + Vector3(0, 0.03, 0)
	visual.rotation.y = randf() * TAU
	_pocas.append({"visual": visual, "pos": visual.global_position, "vida": 10.0})
	while _pocas.size() > MAX_POCAS:
		var velha: Dictionary = _pocas.pop_front()
		if is_instance_valid(velha["visual"]):
			velha["visual"].queue_free()


func _atualizar_pocas(delta: float) -> void:
	for i in range(_pocas.size() - 1, -1, -1):
		var p: Dictionary = _pocas[i]
		p["vida"] -= delta
		if p["vida"] <= 0.0:
			if is_instance_valid(p["visual"]):
				p["visual"].queue_free()
			_pocas.remove_at(i)


## Põe fogo nas poças perto de `centro` (manobra ou explosão de rojão na fusão).
func _acender_trilha(centro: Vector3, raio: float) -> void:
	var n := nivel("trilha_de_gasolina")
	if n == 0 or _pocas.is_empty() or not jogador.habilidades:
		return
	var duracao := (2.5 + 0.3 * n) * (2.0 if nivel("inferno_de_rojao") > 0 else 1.0)
	var acesas := 0
	for i in range(_pocas.size() - 1, -1, -1):
		var p: Dictionary = _pocas[i]
		if (p["pos"] as Vector3).distance_to(centro) > raio:
			continue
		jogador.habilidades.criar_zona(p["pos"], 2.25 if _marco("poca_larga") else 1.5, (6.0 + 3.0 * n) * _mult(), duracao, "fogo")
		if acesas < 5 and _marco("gasolina_explosiva"):
			_explodir(p["pos"], 2.6, (10.0 + 5.0 * n) * _mult(), COR_FOGO)
		if is_instance_valid(p["visual"]):
			p["visual"].queue_free()
		_pocas.remove_at(i)
		acesas += 1
	if acesas >= 3:
		EfeitosVisuais.texto_flutuante(jogador.global_position + Vector3(0, 2.2, 0), "FOGO NA TRILHA!", COR_FOGO, 30)
		Audio.tocar("explosao", -12.0, 0.1, 1.4)


# --- Boombox (fusão: Show de Alta Tensão) --------------------------------------------------------
func _boombox() -> void:
	var n := nivel("boombox")
	if n == 0 or _mais_proximo(jogador.global_position, 10.0) == null:
		return
	if not _pronto("boombox", maxf(14.0 - n, 8.0)):
		return
	if _marco("dueto"):
		var lado := jogador.direcao_frente().cross(Vector3.UP) * 2.6
		_largar_boombox(jogador.global_position + lado, n)
		_largar_boombox(jogador.global_position - lado, n)
	else:
		_largar_boombox(jogador.global_position, n)
	Audio.tocar("combo", -8.0, 0.0, 0.7)


func _largar_boombox(ponto: Vector3, n: int) -> void:
	var malha := MalhaLowPoly.new()
	malha.caixa(Vector3(0, 0.3, 0), Vector3(0.9, 0.5, 0.32), Color(0.12, 0.12, 0.13))
	malha.cilindro(Vector3(-0.24, 0.3, 0.16), 0.16, 0.03, 8, Color(0.75, 0.75, 0.7), Vector3(90, 0, 0))
	malha.cilindro(Vector3(0.24, 0.3, 0.16), 0.16, 0.03, 8, Color(0.75, 0.75, 0.7), Vector3(90, 0, 0))
	malha.viga(Vector3(-0.35, 0.58, 0), Vector3(0.35, 0.58, 0), Vector2(0.04, 0.04), Color(0.6, 0.6, 0.6))
	malha.caixa(Vector3(0, 0.48, 0.17), Vector3(0.3, 0.07, 0.02), COR_SOM)
	var visual := MeshInstance3D.new()
	visual.mesh = malha.construir(Materiais.personagem())
	_container().add_child(visual)
	visual.global_position = ponto
	visual.rotation.y = jogador.rotation.y
	_boomboxes.append({"visual": visual, "vida": 5.0 + n, "pulso": 0.0, "n": n})


func _atualizar_boomboxes(delta: float) -> void:
	for i in range(_boomboxes.size() - 1, -1, -1):
		var b: Dictionary = _boomboxes[i]
		var visual: Node3D = b["visual"]
		b["vida"] -= delta
		b["pulso"] -= delta
		if not is_instance_valid(visual) or b["vida"] <= 0.0:
			if is_instance_valid(visual):
				visual.queue_free()
			_boomboxes.remove_at(i)
			continue
		var batida := 1.0 + 0.12 * maxf(b["pulso"] - 0.55, 0.0) / 0.35
		visual.scale = Vector3.ONE * batida
		if b["pulso"] <= 0.0:
			b["pulso"] = 0.9
			var n: int = b["n"]
			var raio := 4.5 + 0.3 * n
			var centro := visual.global_position
			SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, (5.0 + 3.0 * n) * _mult(),
				{"tipo": "som", "repulsao": 7.0, "origem": centro, "cor": COR_SOM, "atordoamento": 0.5 if _marco("grave_tonto") else 0.0})
			EfeitosVisuais.onda_de_impacto(centro + Vector3(0, 0.2, 0), raio, Color(COR_SOM, 0.55), 0.3, 0.5)
			Audio.tocar("impacto", -14.0, 0.05, 0.5)
			if nivel("show_de_alta_tensao") > 0 and jogador.habilidades:
				jogador.habilidades.corrente_eletrica(centro, (8.0 + 4.0 * n) * _mult(), 3, [], COR_ELETRICO)


# --- Corrente com cadeado (fusão: Shape Acorrentado) ---------------------------------------------
func _corrente() -> void:
	var n := nivel("corrente")
	if n == 0 or nivel("shape_acorrentado") > 0:
		return
	if _mais_proximo(jogador.global_position, 4.0) == null:
		return
	if not _pronto("corrente", maxf(2.2 - 0.2 * n, 1.0)):
		return
	_volta_da_corrente(n, 3.8)
	if _marco("volta_larga"):
		jogador.marcos.depois(0.3, _volta_da_corrente.bind(n, 5.6))


func _volta_da_corrente(n: int, raio: float) -> void:
	var centro := jogador.global_position
	SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, (9.0 + 6.0 * n) * _mult(),
		{"tipo": "corrente", "repulsao": 6.0, "origem": centro, "cor": Color(0.8, 0.8, 0.85), "lancamento": 6.0 if _marco("cadeado_pesado") else 0.0})
	var giro := Node3D.new()
	var malha := MalhaLowPoly.new()
	for k in 9:
		malha.caixa(Vector3(0.4 + k * 0.38, 0, 0), Vector3(0.3, 0.07, 0.14), Color(0.6, 0.6, 0.62), Vector3(90.0 * (k % 2), 0, 0))
	malha.caixa(Vector3(3.75, 0, 0), Vector3(0.32, 0.36, 0.14), Color(0.85, 0.7, 0.2))
	var instancia := MeshInstance3D.new()
	instancia.mesh = malha.construir(Materiais.personagem())
	giro.add_child(instancia)
	_container().add_child(giro)
	giro.global_position = centro + Vector3(0, 0.9, 0)
	giro.scale = Vector3.ONE * raio / 3.8
	var t := giro.create_tween()
	t.tween_property(giro, "rotation:y", giro.rotation.y - TAU, 0.3)
	t.tween_callback(giro.queue_free)
	Audio.tocar("manobra", -6.0, 0.1, 1.5)


func _atualizar_orbita(delta: float) -> void:
	var n := nivel("shape_acorrentado")
	if n == 0 or not jogador.pode_agir():
		if _orbita and is_instance_valid(_orbita):
			_orbita.visible = false
		return
	if _orbita == null or not is_instance_valid(_orbita):
		_orbita = Node3D.new()
		var malha := MalhaLowPoly.new()
		for k in 8:
			malha.caixa(Vector3(0.3 + k * 0.36, 0, 0), Vector3(0.28, 0.06, 0.12), Color(0.6, 0.6, 0.62), Vector3(90.0 * (k % 2), 0, 0))
		malha.caixa(Vector3(3.3, 0, 0), Vector3(0.4, 0.06, 1.3), Color(0.85, 0.2, 0.25))
		malha.caixa(Vector3(3.3, -0.07, 0.4), Vector3(0.3, 0.08, 0.1), Color(0.2, 0.2, 0.2))
		malha.caixa(Vector3(3.3, -0.07, -0.4), Vector3(0.3, 0.08, 0.1), Color(0.2, 0.2, 0.2))
		var instancia := MeshInstance3D.new()
		instancia.mesh = malha.construir(Materiais.personagem())
		_orbita.add_child(instancia)
		_container().add_child(_orbita)
	_orbita.visible = true
	_orbita.global_position = jogador.global_position + Vector3(0, 0.8, 0)
	_orbita.rotation.y -= delta * 4.2
	var ponta := _orbita.global_position + _orbita.global_basis.x * 3.3
	for alvo in _alvos(ponta, 1.2):
		var id: int = alvo.get_instance_id()
		if _relogio - float(_acertos_orbita.get(id, -10.0)) < 0.45:
			continue
		_acertos_orbita[id] = _relogio
		SistemaDeDano.aplicar(alvo, 34.0 * _mult(), {"tipo": "corrente", "repulsao": 7.0, "origem": _orbita.global_position,
			"cor": Color(0.85, 0.2, 0.25)})
	if _acertos_orbita.size() > 300:
		_acertos_orbita.clear()


# --- Latas-bomba (fusão: Nuvem Química) ------------------------------------------------------------
func _latas_bomba() -> void:
	var n := nivel("latas_bomba")
	if n == 0:
		return
	var alvo := _mais_proximo(jogador.global_position, 14.0)
	if alvo == null or not _pronto("latas_bomba", maxf(4.6 - 0.4 * n, 2.2)):
		return
	_arremessar_lata(alvo, n)
	if _marco("lata_dupla"):
		var outro := _mais_proximo(jogador.global_position, 14.0, [alvo])
		_arremessar_lata(outro if outro else alvo, n)


func _arremessar_lata(alvo: Node3D, n: int) -> void:
	var malha := MalhaLowPoly.new()
	malha.cilindro(Vector3(0, -0.14, 0), 0.08, 0.28, 7, Color(0.85, 0.15, 0.2))
	malha.cilindro(Vector3(0, 0.14, 0), 0.05, 0.06, 6, Color(0.8, 0.8, 0.8))
	var ao_chegar := func(p: Vector3) -> void:
		_explodir(p, 2.4 + 0.2 * n, (14.0 + 8.0 * n) * _mult(), Color(1.0, 0.6, 0.2))
		if _marco("lata_de_fragmento"):
			for i in 3:
				var perto := p + Vector3(cos(TAU * i / 3.0), 0, sin(TAU * i / 3.0)) * 2.6
				jogador.marcos.depois(0.12 + 0.08 * i, _explodir.bind(perto, 1.8, (8.0 + 4.0 * n) * _mult(), Color(1.0, 0.8, 0.3)))
		if nivel("nuvem_quimica") > 0 and jogador.habilidades:
			jogador.habilidades.criar_zona(p, 3.0, 12.0 * _mult(), 4.0, "toxico")
	_lancar(_visual_de(malha), jogador.global_position + Vector3(0, 1.4, 0), alvo, 0.6, 2.4, Vector3(9, 0, 6), ao_chegar)


# --- Spray tóxico (fusão: Nuvem Química) -------------------------------------------------------------
func _spray_toxico() -> void:
	var n := nivel("spray_toxico")
	if n == 0 or not jogador.no_skate or not jogador.habilidades:
		return
	var estado := jogador.skate.estado
	var solto := jogador.velocidade_horizontal() > 7.0 and jogador.marcos.tem("spray_solto")
	if estado != ControladorDoSkate.EstadoSkate.MANUAL and estado != ControladorDoSkate.EstadoSkate.GRIND:
		if not solto:
			return
		jogador.marcos.usou("spray_solto")
	if not _pronto("spray_toxico", 0.45):
		return
	var raio := (2.3 if nivel("nuvem_quimica") > 0 else 1.5) * (1.5 if _marco("nuvem_grossa") else 1.0)
	jogador.habilidades.criar_zona(jogador.global_position, raio, (4.0 + 3.0 * n) * _mult(), 3.0, "toxico")


# --- Corrimão elétrico (fusão: Show de Alta Tensão) --------------------------------------------------
func _corrimao_eletrico() -> void:
	var n := nivel("corrimao_eletrico")
	if n == 0 or not jogador.no_skate or jogador.skate.estado != ControladorDoSkate.EstadoSkate.GRIND:
		return
	if not _pronto("corrimao_eletrico", maxf(0.65 - 0.05 * n, 0.35)):
		return
	var origem := jogador.global_position + Vector3(0, 0.2, 0)
	var alvos := _alvos(jogador.global_position, 5.5)
	alvos.sort_custom(func(a, b): return a.global_position.distance_squared_to(origem) < b.global_position.distance_squared_to(origem))
	for i in mini(alvos.size(), 1 + n):
		var alvo: Node3D = alvos[i]
		EfeitosVisuais.raio_eletrico(origem, alvo.global_position + Vector3(0, 1.0, 0), COR_ELETRICO)
		SistemaDeDano.aplicar(alvo, (7.0 + 5.0 * n) * _mult(), {"tipo": "eletrico", "repulsao": 1.0, "cor": COR_ELETRICO, "atordoamento": 0.8 if _marco("trilho_que_prende") else 0.2})
	if not alvos.is_empty():
		Audio.tocar("raio", -12.0, 0.1)


# --- Cachorro punk (fusão: Matilha Fantasma) -----------------------------------------------------------
func _atualizar_caes(delta: float) -> void:
	var n := nivel("cachorro_punk")
	var matilha := nivel("matilha_fantasma") > 0
	var quantos := 0 if n == 0 else (3 if matilha else 1) + (1 if _marco("dupla_de_rua") else 0)
	while _caes.size() > quantos:
		var sobra: Dictionary = _caes.pop_back()
		if is_instance_valid(sobra["visual"]):
			sobra["visual"].queue_free()
	while _caes.size() < quantos:
		_caes.append(_novo_cao(matilha, _caes.size()))
	for i in _caes.size():
		var cao: Dictionary = _caes[i]
		if cao["fantasma"] != matilha:
			if is_instance_valid(cao["visual"]):
				cao["visual"].queue_free()
			cao = _novo_cao(matilha, i)
			_caes[i] = cao
		_mover_cao(cao, i, n, delta)


func _novo_cao(fantasma: bool, indice: int) -> Dictionary:
	var malha := MalhaLowPoly.new()
	var pelo := Color(0.12, 0.1, 0.1) if indice % 2 == 0 else Color(0.55, 0.35, 0.2)
	malha.caixa(Vector3(0, 0.42, 0), Vector3(0.32, 0.3, 0.7), pelo)
	malha.caixa(Vector3(0, 0.62, 0.42), Vector3(0.28, 0.26, 0.3), pelo)
	malha.caixa(Vector3(0, 0.56, 0.62), Vector3(0.16, 0.13, 0.16), pelo.lightened(0.2))
	malha.caixa(Vector3(-0.1, 0.8, 0.38), Vector3(0.07, 0.14, 0.05), pelo, Vector3(0, 0, -15))
	malha.caixa(Vector3(0.1, 0.8, 0.38), Vector3(0.07, 0.14, 0.05), pelo, Vector3(0, 0, 15))
	malha.caixa(Vector3(0, 0.5, 0.28), Vector3(0.34, 0.07, 0.08), Color(0.85, 0.15, 0.2))
	for lado in [-1.0, 1.0]:
		malha.caixa(Vector3(lado * 0.17, 0.52, 0.28), Vector3(0.04, 0.07, 0.04), Color(0.85, 0.85, 0.85))
		malha.caixa(Vector3(lado * 0.11, 0.14, 0.24), Vector3(0.08, 0.28, 0.08), pelo)
		malha.caixa(Vector3(lado * 0.11, 0.14, -0.24), Vector3(0.08, 0.28, 0.08), pelo)
	malha.viga(Vector3(0, 0.5, -0.34), Vector3(0, 0.72, -0.56), Vector2(0.05, 0.05), pelo)
	var visual := MeshInstance3D.new()
	visual.mesh = malha.construir(Materiais.personagem())
	if fantasma:
		visual.material_override = _material_do_fantasma()
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_container().add_child(visual)
	visual.global_position = jogador.global_position + Vector3(1.5, 0, -1.0)
	return {"visual": visual, "estado": 0, "alvo": null, "t": 0.0, "recarga": 0.6 * indice, "fantasma": fantasma}


func _mover_cao(cao: Dictionary, indice: int, n: int, delta: float) -> void:
	var visual: Node3D = cao["visual"]
	if not is_instance_valid(visual):
		return
	cao["recarga"] -= delta
	cao["t"] += delta
	var destino: Vector3
	var velocidade := 9.0
	match cao["estado"]:
		0:
			var lado := Vector3(cos(indice * 2.1), 0, sin(indice * 2.1)) * 1.6
			destino = jogador.global_position - jogador.direcao_frente() * 1.4 + lado
			velocidade = clampf(visual.global_position.distance_to(destino) * 3.0, 0.0, maxf(jogador.velocidade_horizontal() + 4.0, 9.0))
			if cao["recarga"] <= 0.0 and jogador.pode_agir():
				var alvo := _mais_proximo(visual.global_position, 10.0)
				if alvo:
					cao["alvo"] = alvo
					cao["estado"] = 1
					cao["t"] = 0.0
		1:
			var alvo = cao["alvo"]
			if not is_instance_valid(alvo) or not alvo.esta_vivo() or cao["t"] > 2.0:
				cao["estado"] = 0
				cao["recarga"] = 0.3
				return
			destino = alvo.global_position
			velocidade = 14.0
			if FuncoesAuxiliares.distancia_horizontal(visual.global_position, destino) < 0.9 + alvo.raio_de_acerto():
				var dano := (10.0 + 6.0 * n) * _mult() * (1.3 if cao["fantasma"] else 1.0)
				SistemaDeDano.aplicar(alvo, dano, {"tipo": "mordida", "repulsao": 2.0, "atordoamento": 0.5,
					"origem": visual.global_position, "cor": COR_FANTASMA if cao["fantasma"] else Color(0.95, 0.3, 0.3)})
				if _marco("mordida_que_espalha"):
					SistemaDeDano.aplicar_em_area(get_tree(), destino, 2.0, dano * 0.7, {"tipo": "mordida", "repulsao": 4.0, "atordoamento": 0.5}, 3.0, [alvo])
				EfeitosVisuais.texto_flutuante(visual.global_position + Vector3(0, 1.2, 0), "AU!", Constantes.COR_PAPEL, 22)
				cao["estado"] = 0
				cao["recarga"] = maxf(1.6 - 0.15 * n, 0.7)
	var deslocamento := FuncoesAuxiliares.achatar(destino - visual.global_position)
	if deslocamento.length() > 0.05:
		var passo := minf(deslocamento.length(), velocidade * delta)
		visual.global_position += deslocamento.normalized() * passo
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(deslocamento.x, deslocamento.z), minf(delta * 12.0, 1.0))
	visual.global_position.y = lerpf(visual.global_position.y, jogador.global_position.y if cao["estado"] == 0 else destino.y, minf(delta * 8.0, 1.0))
	visual.position.y += absf(sin(cao["t"] * 14.0)) * 0.06 if velocidade > 1.0 else 0.0


func _material_do_fantasma() -> StandardMaterial3D:
	if _material_fantasma == null:
		_material_fantasma = Materiais.translucido(Color(COR_FANTASMA, 0.45), true)
	return _material_fantasma


# --- Rojão no ollie (fusão: Inferno de Rojão) --------------------------------------------------------
func _disparar_rojao(alvo: Node3D, n: int) -> void:
	var malha := MalhaLowPoly.new()
	malha.cilindro(Vector3(0, -0.25, 0), 0.07, 0.5, 6, Color(0.9, 0.15, 0.15))
	malha.cilindro(Vector3(0, 0.25, 0), 0.07, 0.1, 6, Color(0.95, 0.85, 0.3))
	malha.viga(Vector3(0, -0.25, 0), Vector3(0, -0.9, 0), Vector2(0.02, 0.02), Color(0.6, 0.45, 0.25))
	var visual := _visual_de(malha)
	var ao_chegar := func(p: Vector3) -> void:
		_explodir(p, 2.2 + 0.2 * n, (12.0 + 7.0 * n) * _mult(), Color(1.0, 0.3, 0.6))
		EfeitosVisuais.particulas(p + Vector3(0, 1.0, 0), Color(1.0, 0.9, 0.3), 16, 7.0, 0.12, 0.6, 4.0, true)
		if _marco("rojao_de_vara"):
			for alvo_da_faisca in _alvos(p, 7.0).slice(0, 3):
				EfeitosVisuais.raio_eletrico(p + Vector3(0, 0.8, 0), alvo_da_faisca.global_position + Vector3(0, 1.0, 0), Color(1.0, 0.85, 0.3))
				SistemaDeDano.aplicar(alvo_da_faisca, (8.0 + 4.0 * n) * _mult(), {"tipo": "explosao", "repulsao": 4.0, "origem": p, "cor": Color(1.0, 0.85, 0.3)})
		if nivel("inferno_de_rojao") > 0:
			_acender_trilha(p, 6.0)
			if jogador.habilidades:
				jogador.habilidades.criar_zona(p, 1.8, (6.0 + 3.0 * n) * _mult(), 3.0, "fogo")
	_lancar(visual, jogador.global_position + Vector3(0, 1.2, 0), alvo, 0.45, 1.6, Vector3.ZERO, ao_chegar, true)
	Audio.tocar("ollie", -8.0, 0.1, 1.8)


# --- Shape-bumerangue a pé (fusão: Shape Acorrentado) -------------------------------------------------
func _shape_bumerangue() -> void:
	var n := nivel("shape_bumerangue")
	if n == 0 or (jogador.no_skate and not _marco("bumerangue_no_skate")) or nivel("shape_acorrentado") > 0:
		return
	var alvo := _mais_proximo(jogador.global_position, 12.0)
	if alvo == null or not _pronto("shape_bumerangue", maxf(3.4 - 0.3 * n, 1.6)):
		return
	var direcao := FuncoesAuxiliares.achatar(alvo.global_position - jogador.global_position).normalized()
	_arremessar_shape(direcao, n)
	if _marco("bumerangue_duplo"):
		_arremessar_shape(-direcao, n)


func _arremessar_shape(direcao: Vector3, n: int) -> void:
	var malha := MalhaLowPoly.new()
	malha.caixa(Vector3.ZERO, Vector3(0.36, 0.05, 1.25), Color(0.95, 0.75, 0.2))
	malha.caixa(Vector3(0, -0.06, 0.38), Vector3(0.3, 0.07, 0.09), Color(0.3, 0.3, 0.3))
	malha.caixa(Vector3(0, -0.06, -0.38), Vector3(0.3, 0.07, 0.09), Color(0.3, 0.3, 0.3))
	var visual := _visual_de(malha)
	_bumerangues.append({"visual": visual, "t": 0.0, "direcao": direcao, "n": n, "acertos": {}})
	Audio.tocar("manobra", -6.0, 0.1, 1.2)


func _atualizar_bumerangues(delta: float) -> void:
	for i in range(_bumerangues.size() - 1, -1, -1):
		var b: Dictionary = _bumerangues[i]
		var visual: Node3D = b["visual"]
		b["t"] += delta
		var k: float = b["t"] / 1.2
		if k >= 1.0 or not is_instance_valid(visual):
			if is_instance_valid(visual):
				visual.queue_free()
			_bumerangues.remove_at(i)
			continue
		var ida := sin(k * PI)
		var lado := Vector3.UP.cross(b["direcao"]) * sin(k * TAU) * 1.4
		visual.global_position = jogador.global_position + Vector3(0, 1.0, 0) + b["direcao"] * ida * 9.0 + lado
		visual.rotation.y += delta * 22.0
		var volta := 0 if k < 0.5 else 1
		for alvo in _alvos(visual.global_position, 1.3):
			var chave := "%d_%d" % [alvo.get_instance_id(), volta]
			if b["acertos"].has(chave):
				continue
			b["acertos"][chave] = true
			SistemaDeDano.aplicar(alvo, (12.0 + 7.0 * b["n"]) * _mult(), {"tipo": "shape", "repulsao": 4.0,
				"origem": visual.global_position, "cor": Color(0.95, 0.75, 0.2)})


# --- Clone fantasma (fusão: Matilha Fantasma) ----------------------------------------------------------
func _atualizar_fantasmas(delta: float) -> void:
	for i in range(_fantasmas.size() - 1, -1, -1):
		var f: Dictionary = _fantasmas[i]
		f["t"] -= delta
		if f["t"] > 0.0:
			continue
		_fantasmas.remove_at(i)
		var pos: Vector3 = f["pos"]
		var malha := MalhaLowPoly.new()
		malha.caixa(Vector3(0, 0.1, 0), Vector3(0.3, 0.05, 1.1), Color.WHITE)
		malha.caixa(Vector3(0, 0.95, 0), Vector3(0.45, 0.7, 0.3), Color.WHITE)
		malha.caixa(Vector3(0, 1.5, 0), Vector3(0.32, 0.32, 0.3), Color.WHITE)
		malha.caixa(Vector3(-0.12, 0.42, 0), Vector3(0.14, 0.62, 0.16), Color.WHITE, Vector3(0, 0, 8))
		malha.caixa(Vector3(0.12, 0.42, 0), Vector3(0.14, 0.62, 0.16), Color.WHITE, Vector3(0, 0, -8))
		var visual := MeshInstance3D.new()
		visual.mesh = malha.construir()
		visual.material_override = _material_do_fantasma()
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_container().add_child(visual)
		visual.global_position = pos + Vector3(0, 0.3, 0)
		var t := visual.create_tween()
		t.set_parallel(true)
		t.tween_property(visual, "rotation:y", TAU, 0.6)
		t.tween_property(visual, "position:y", visual.position.y + 1.2, 0.6)
		t.tween_property(visual, "scale", Vector3(1.3, 1.3, 1.3), 0.6)
		t.chain().tween_callback(visual.queue_free)
		if _marco("eco_que_puxa"):
			jogador.marcos.puxar(pos, 6.0, 8.0)
		SistemaDeDano.aplicar_em_area(get_tree(), pos, 3.0, f["dano"], {"tipo": "fantasma", "repulsao": 5.0, "origem": pos, "cor": COR_FANTASMA})
		EfeitosVisuais.onda_de_impacto(pos, 3.0, COR_FANTASMA, 0.3, 1.2)
		EfeitosVisuais.texto_flutuante(pos + Vector3(0, 2.4, 0), "ECO: " + String(f["manobra"]).to_upper(), COR_FANTASMA, 22)


# --- Exclusivos --------------------------------------------------------------------------------------
## Bode: berro que empurra e deixa os zumbis tontos.
func _berro_do_bode() -> void:
	var n := nivel("berro_do_bode")
	if n == 0 or _mais_proximo(jogador.global_position, 6.0) == null:
		return
	if not _pronto("berro_do_bode", maxf(11.0 - n, 6.0)):
		return
	_berrar(n)
	if _marco("bis"):
		jogador.marcos.depois(0.7, _berrar.bind(n))


func _berrar(n: int) -> void:
	var centro := jogador.global_position
	var raio := 5.0 + 0.5 * n
	SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, (8.0 + 5.0 * n) * _mult(),
		{"tipo": "berro", "repulsao": 9.0, "atordoamento": 1.2, "origem": centro, "cor": Constantes.COR_AMARELO,
			"lancamento": 7.0 if _marco("berro_que_joga") else 0.0})
	EfeitosVisuais.onda_de_impacto(centro + Vector3(0, 1.0, 0), raio, Constantes.COR_AMARELO, 0.4, 2.0)
	EfeitosVisuais.onda_de_impacto(centro + Vector3(0, 1.4, 0), raio * 0.7, Constantes.COR_AMARELO, 0.3, 1.2)
	EfeitosVisuais.texto_flutuante(centro + Vector3(0, 2.6, 0), "BÉÉÉÉÉÉ!", Constantes.COR_AMARELO, 40)
	Eventos.tremer_camera.emit(0.15)
	Audio.tocar("chefe_rugido", -8.0, 0.05, 1.9)


## Corre: marmitas que explodem quando um zumbi chega perto.
func _marmitas_bomba() -> void:
	var n := nivel("marmitas_bomba")
	if n == 0 or jogador.velocidade_horizontal() < 6.0:
		return
	if not _pronto("marmitas_bomba", maxf(2.8 - 0.2 * n, 1.4)):
		return
	var tras := jogador.global_position - jogador.direcao_frente() * 0.8
	var rig := jogador.animacoes.rig
	if rig and rig.tampa_da_bag:
		rig.tampa_da_bag.abrir(0.55)
	_largar_marmita(tras, n)
	if _marco("combo_da_casa"):
		var lado := jogador.direcao_frente().cross(Vector3.UP) * 1.8
		_largar_marmita(tras + lado, n)
		_largar_marmita(tras - lado, n)


func _largar_marmita(ponto: Vector3, n: int) -> void:
	var malha := MalhaLowPoly.new()
	malha.caixa(Vector3(0, 0.18, 0), Vector3(0.5, 0.36, 0.5), Color(0.95, 0.4, 0.1))
	malha.caixa(Vector3(0, 0.38, 0), Vector3(0.52, 0.05, 0.52), Color(0.95, 0.85, 0.3))
	malha.caixa(Vector3(0, 0.2, 0.26), Vector3(0.22, 0.1, 0.01), Constantes.COR_PAPEL)
	var visual := _visual_de(malha)
	visual.global_position = ponto
	_marmitas.append({"visual": visual, "t": 0.0, "n": n})


func _atualizar_marmitas(delta: float) -> void:
	for i in range(_marmitas.size() - 1, -1, -1):
		var m: Dictionary = _marmitas[i]
		var visual: Node3D = m["visual"]
		m["t"] += delta
		if not is_instance_valid(visual):
			_marmitas.remove_at(i)
			continue
		visual.scale = Vector3.ONE * (1.0 + 0.08 * sin(m["t"] * 12.0)) if m["t"] > 0.5 else Vector3.ONE
		var armada: bool = m["t"] > 0.5
		if (armada and not _alvos(visual.global_position, 1.8).is_empty()) or m["t"] > 12.0:
			var n: int = m["n"]
			_explodir(visual.global_position, 3.0, (16.0 + 8.0 * n) * _mult(), Color(1.0, 0.55, 0.15))
			if _marco("marmita_quente"):
				jogador.habilidades.criar_zona(visual.global_position, 2.2, (8.0 + 3.0 * n) * _mult(), 2.5, "fogo")
			visual.queue_free()
			_marmitas.remove_at(i)


## Marrom: microfonia do amplificador nas costas, três anéis de som (dobra a pé).
func _microfonia() -> void:
	var n := nivel("microfonia")
	if n == 0 or _mais_proximo(jogador.global_position, 7.0) == null:
		return
	if not _pronto("microfonia", maxf(7.5 - 0.6 * n, 4.0)):
		return
	var dano := (6.0 + 4.0 * n) * _mult() * (1.6 if not jogador.no_skate else 1.0)
	EfeitosVisuais.texto_flutuante(jogador.global_position + Vector3(0, 2.6, 0), "ÍÍÍÓÓÓÓNNN!", COR_SOM, 34)
	Audio.tocar("raio", -10.0, 0.0, 0.4)
	for k in (4 if _marco("quarto_anel") else 3):
		get_tree().create_timer(0.22 * k, false, true).timeout.connect(_anel_de_microfonia.bind(3.0 + 2.0 * k, dano))


func _anel_de_microfonia(raio: float, dano: float) -> void:
	if not is_inside_tree():
		return
	if not is_instance_valid(jogador) or not jogador.pode_agir():
		return
	var centro := jogador.global_position
	SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano, {"tipo": "som", "repulsao": 5.0, "origem": centro, "cor": COR_SOM,
		"atordoamento": 0.6 if _marco("zumbido") else 0.0})
	EfeitosVisuais.onda_de_impacto(centro + Vector3(0, 1.0, 0), raio, Color(COR_SOM, 0.6), 0.28, 0.45)


## Fominha: a cada 4 batidas da música sai um pião que ricocheteia de zumbi em zumbi.
func _ao_bater(_numero: int) -> void:
	var n := nivel("pioes")
	if n == 0 or not is_instance_valid(jogador) or not jogador.pode_agir():
		return
	_batidas += 1
	if _batidas < 4 or _mais_proximo(jogador.global_position, 12.0) == null:
		return
	_batidas = 0
	for i in (2 if _marco("piao_a_mais") else 1):
		if _pioes.size() < MAX_PIOES:
			_soltar_piao(n, i)
	Audio.tocar("manobra", -10.0, 0.05, 1.5)


func _soltar_piao(n: int, i: int) -> void:
	var malha := MalhaLowPoly.new()
	malha.cilindro(Vector3(0, 0.02, 0), 0.02, 0.1, 5, Color(0.75, 0.77, 0.8))
	malha.cilindro(Vector3(0, 0.1, 0), 0.05, 0.2, 8, Color(0.9, 0.25, 0.2), Vector3.ZERO, 0.24)
	malha.cilindro(Vector3(0, 0.3, 0), 0.24, 0.07, 8, Color(1.0, 0.8, 0.12))
	malha.cilindro(Vector3(0, 0.37, 0), 0.24, 0.1, 8, Color(0.16, 0.42, 0.82), Vector3.ZERO, 0.08)
	malha.caixa(Vector3(0.14, 0.335, 0), Vector3(0.22, 0.075, 0.1), Constantes.COR_PAPEL)
	var visual := _visual_de(malha)
	visual.global_position = jogador.global_position + Vector3(0.5 * (i * 2 - 1), 0.05, 0)
	_pioes.append({"visual": visual, "saltos": 3 + n, "ultimo": null, "t": 0.0, "n": n})


func _atualizar_pioes(delta: float) -> void:
	for i in range(_pioes.size() - 1, -1, -1):
		var p: Dictionary = _pioes[i]
		var visual := p["visual"] as Node3D
		if not is_instance_valid(visual):
			_pioes.remove_at(i)
			continue
		p["t"] += delta
		visual.rotation = Vector3(sin(float(p["t"]) * 9.0) * 0.18, float(p["t"]) * 26.0, 0)
		var ultimo: Variant = p["ultimo"]
		var alvo := _mais_proximo(visual.global_position, 9.0, [ultimo] if is_instance_valid(ultimo) else [])
		if alvo == null or int(p["saltos"]) <= 0 or float(p["t"]) > 7.0:
			_parar_piao(visual, int(p["n"]))
			_pioes.remove_at(i)
			continue
		var ate := alvo.global_position + Vector3(0, 0.05, 0) - visual.global_position
		if ate.length() > 0.7:
			visual.global_position += ate.normalized() * minf(12.0 * delta, ate.length())
			continue
		p["saltos"] = int(p["saltos"]) - 1
		p["ultimo"] = alvo
		SistemaDeDano.aplicar_em_area(get_tree(), visual.global_position, 1.0, (7.0 + 4.0 * int(p["n"])) * _mult(),
			{"tipo": "piao", "repulsao": 4.0, "atordoamento": 0.3, "origem": visual.global_position, "cor": Constantes.COR_AMARELO})
		EfeitosVisuais.faiscas(visual.global_position + Vector3(0, 0.3, 0), Constantes.COR_AMARELO, 6)
		Audio.tocar("impacto", -16.0, 0.1, 1.6)


## Acabou o embalo: tomba e some; no máximo, explode.
func _parar_piao(visual: Node3D, n: int) -> void:
	if _marco("piao_bomba"):
		_explodir(visual.global_position, 2.8, (14.0 + 6.0 * n) * _mult(), Constantes.COR_AMARELO)
		visual.queue_free()
		return
	var t := visual.create_tween()
	t.tween_property(visual, "rotation:z", 1.4, 0.35)
	t.tween_property(visual, "scale", Vector3.ONE * 0.05, 0.2)
	t.tween_callback(visual.queue_free)


## Rata: ratazanas que correm até os zumbis e mordem.
func _ratazanas() -> void:
	var n := nivel("ratazanas")
	if n == 0:
		return
	if _mais_proximo(jogador.global_position, 12.0) == null or not _pronto("ratazanas", maxf(5.0 - 0.4 * n, 2.5)):
		return
	var ignorar: Array = []
	var dano := (8.0 + 5.0 * n) * _mult()
	var ao_chegar := func(p: Vector3) -> void:
		var mordidos := SistemaDeDano.aplicar_em_area(get_tree(), p, 1.0, dano,
			{"tipo": "mordida", "repulsao": 1.0, "atordoamento": 0.4, "origem": p, "cor": Color(0.7, 0.7, 0.7)})
		if _marco("rato_bomba"):
			_explodir(p, 2.2, dano * 0.8, Color(0.8, 0.75, 0.7))
		if not mordidos.is_empty():
			EfeitosVisuais.texto_flutuante(p + Vector3(0, 1.4, 0), "NHAC!", Constantes.COR_PAPEL, 20)
	for i in 1 + int(n / 2.0) + (2 if _marco("ninhada") else 0):
		var alvo := _mais_proximo(jogador.global_position, 12.0, ignorar)
		if alvo == null:
			break
		ignorar.append(alvo)
		var malha := MalhaLowPoly.new()
		malha.caixa(Vector3(0, 0.1, 0), Vector3(0.16, 0.14, 0.34), Color(0.38, 0.36, 0.36))
		malha.caixa(Vector3(0, 0.13, 0.2), Vector3(0.1, 0.1, 0.12), Color(0.42, 0.4, 0.4))
		malha.caixa(Vector3(0, 0.2, 0.17), Vector3(0.16, 0.06, 0.02), Color(0.85, 0.6, 0.6))
		malha.viga(Vector3(0, 0.08, -0.17), Vector3(0, 0.05, -0.5), Vector2(0.02, 0.02), Color(0.85, 0.55, 0.6))
		var visual := _visual_de(malha)
		var origem := jogador.global_position + Vector3(randf_range(-0.5, 0.5), 0.05, randf_range(-0.5, 0.5))
		var duracao := clampf(origem.distance_to(alvo.global_position) / 11.0, 0.25, 1.4)
		_lancar(visual, origem, alvo, duracao, 0.15, Vector3.ZERO, ao_chegar, true)
	Audio.tocar("zumbi_ataque", -14.0, 0.1, 2.2)


## Tijolo: tijolos caem do céu em zumbis por perto (com aviso no chão).
func _chuva_de_tijolos() -> void:
	var n := nivel("chuva_de_tijolos")
	if n == 0:
		return
	var alvos := _alvos(jogador.global_position, 13.0)
	if alvos.is_empty() or not _pronto("chuva_de_tijolos", maxf(6.0 - 0.5 * n, 3.0)):
		return
	alvos.shuffle()
	for i in mini(alvos.size(), (2 + n) * (2 if _marco("muro_inteiro") else 1)):
		var ponto: Vector3 = (alvos[i] as Node3D).global_position
		EfeitosVisuais.telegrafo_circulo(ponto, 1.6, 0.55, Color(1.0, 0.45, 0.2, 0.8))
		get_tree().create_timer(0.55 + 0.08 * i, false, true).timeout.connect(_cair_tijolo.bind(ponto, n))


func _cair_tijolo(ponto: Vector3, n: int) -> void:
	if not is_inside_tree():
		return
	if not is_instance_valid(jogador):
		return
	var malha := MalhaLowPoly.new()
	malha.caixa(Vector3.ZERO, Vector3(0.5, 0.24, 0.24), Color(0.7, 0.3, 0.2))
	var visual := _visual_de(malha)
	var ao_chegar := func(p: Vector3) -> void:
		SistemaDeDano.aplicar_em_area(get_tree(), p, 1.6, (14.0 + 8.0 * n) * _mult(),
			{"tipo": "tijolo", "repulsao": 3.0, "atordoamento": 0.6, "origem": p, "cor": Color(0.9, 0.45, 0.3)})
		if _marco("tijolo_que_quebra"):
			jogador.marcos.area(p, 2.6, 8.0 + 4.0 * n, {"tipo": "tijolo", "repulsao": 5.0}, Color(0.9, 0.45, 0.3))
		EfeitosVisuais.poeira(p, 10)
		EfeitosVisuais.particulas(p + Vector3(0, 0.3, 0), Color(0.7, 0.3, 0.2), 8, 4.0, 0.12, 0.5, 9.0)
		Audio.tocar("impacto_forte", -12.0, 0.1, 1.2)
	_lancar(visual, ponto + Vector3(0, 12.0, 0), ponto, 0.28, 0.0, Vector3(6, 0, 4), ao_chegar)


# --- Arremessos dos marcos -----------------------------------------------------------------------------
## Olho Grande: a latinha coletada voa no zumbi mais perto.
func arremessar_latinha(explode: bool) -> void:
	var alvo := _mais_proximo(jogador.global_position, 16.0)
	if alvo == null:
		return
	var visual := MeshInstance3D.new()
	visual.mesh = ModeloDeLatinha.malha()
	visual.material_override = ModeloDeLatinha.material_de_item()
	_container().add_child(visual)
	var ao_chegar := func(p: Vector3) -> void:
		if explode:
			_explodir(p, 2.6, 26.0 * _mult(), Constantes.COR_VERDE_ACIDO)
		else:
			SistemaDeDano.aplicar_em_area(get_tree(), p, 0.9, 20.0 * _mult(), {"tipo": "marco", "repulsao": 5.0, "origem": p, "cor": Constantes.COR_VERDE_ACIDO})
			EfeitosVisuais.faiscas(p, Constantes.COR_VERDE_ACIDO, 8)
	_lancar(visual, jogador.global_position + Vector3(0, 1.3, 0), alvo, 0.35, 0.8, Vector3(14, 0, 9), ao_chegar)


## Escudo de Bueiro: tampas que voam em `quantas` zumbis.
func arremessar_tampas(quantas: int) -> void:
	var ignorar: Array = []
	for i in quantas:
		var alvo := _mais_proximo(jogador.global_position, 16.0, ignorar)
		if alvo == null:
			return
		ignorar.append(alvo)
		var malha := MalhaLowPoly.new()
		malha.cilindro(Vector3.ZERO, 0.42, 0.07, 10, Color(0.36, 0.37, 0.4))
		malha.cilindro(Vector3(0, 0.07, 0), 0.3, 0.02, 10, Color(0.22, 0.23, 0.25))
		var ao_chegar := func(p: Vector3) -> void:
			SistemaDeDano.aplicar_em_area(get_tree(), p, 1.4, 40.0 * _mult(), {"tipo": "escudo", "repulsao": 9.0, "origem": p, "atordoamento": 0.8})
			EfeitosVisuais.faiscas(p, Color(0.8, 0.85, 0.9), 12)
			Audio.tocar("impacto_forte", -10.0, 0.1, 1.6)
		_lancar(_visual_de(malha), jogador.global_position + Vector3(0, 1.1, 0), alvo, 0.4 + 0.08 * i, 0.3, Vector3(0, 20, 0), ao_chegar)


# --- Projéteis ---------------------------------------------------------------------------------------
func _visual_de(malha: MalhaLowPoly) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.mesh = malha.construir(Materiais.personagem())
	_container().add_child(visual)
	return visual


## Voa de `origem` até o alvo (nó, seguido) ou ponto, em arco; chama `ao_chegar(ponto)`.
func _lancar(visual: Node3D, origem: Vector3, alvo, duracao: float, arco: float, giro: Vector3,
		ao_chegar: Callable, apontar := false) -> void:
	visual.global_position = origem
	var destino: Vector3 = alvo.global_position + Vector3(0, 0.6, 0) if alvo is Node3D else alvo
	_projeteis.append({"visual": visual, "de": origem, "alvo": alvo if alvo is Node3D else null, "ate": destino,
		"t": 0.0, "dur": maxf(duracao, 0.05), "arco": arco, "giro": giro, "ao_chegar": ao_chegar, "apontar": apontar})


func _atualizar_projeteis(delta: float) -> void:
	for i in range(_projeteis.size() - 1, -1, -1):
		var p: Dictionary = _projeteis[i]
		var visual: Node3D = p["visual"]
		if not is_instance_valid(visual):
			_projeteis.remove_at(i)
			continue
		p["t"] += delta
		var alvo = p["alvo"]
		if alvo != null and is_instance_valid(alvo) and alvo.esta_vivo():
			p["ate"] = alvo.global_position + Vector3(0, 0.6, 0)
		var k := clampf(p["t"] / p["dur"], 0.0, 1.0)
		var anterior := visual.global_position
		var ponto: Vector3 = (p["de"] as Vector3).lerp(p["ate"], k) + Vector3.UP * p["arco"] * 4.0 * k * (1.0 - k)
		visual.global_position = ponto
		if p["apontar"] and ponto.distance_squared_to(anterior) > 0.0001:
			var dir := (ponto - anterior).normalized()
			if absf(dir.dot(Vector3.UP)) < 0.98:
				visual.look_at(ponto + dir, Vector3.UP)
		else:
			visual.rotation += (p["giro"] as Vector3) * delta
		if k >= 1.0:
			_projeteis.remove_at(i)
			visual.queue_free()
			(p["ao_chegar"] as Callable).call(ponto)


func _explodir(centro: Vector3, raio: float, dano: float, cor: Color) -> void:
	SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano, {"tipo": "explosao", "repulsao": 8.0, "origem": centro, "cor": cor})
	EfeitosVisuais.explosao(centro, raio, cor)
	Eventos.tremer_camera.emit(0.08)
	Audio.tocar("explosao", -12.0, 0.1, 1.3)


# --- Descrições para a interface --------------------------------------------------------------------
static func descrever(habilidade: String, n: int) -> String:
	match habilidade:
		"trilha_de_gasolina":
			return "No skate acima de 5 m/s você deixa gasolina; cada manobra acende as poças perto (%d/s de fogo por %s s)." % [6 + 3 * n, FuncoesAuxiliares.numero_com_virgula(2.5 + 0.3 * n)]
		"boombox":
			return "A cada %d s larga uma boombox que pulsa por %d s: %d de dano e empurrão em %s m." % [int(maxf(14 - n, 8)), 5 + n, 5 + 3 * n, FuncoesAuxiliares.numero_com_virgula(4.5 + 0.3 * n)]
		"corrente":
			return "Zumbi a menos de 4 m: a corrente com cadeado gira em volta (%d de dano) a cada %s s." % [9 + 6 * n, FuncoesAuxiliares.numero_com_virgula(maxf(2.2 - 0.2 * n, 1.0))]
		"latas_bomba":
			return "A cada %s s arremessa uma lata de spray no zumbi mais perto: explode com %d de dano." % [FuncoesAuxiliares.numero_com_virgula(maxf(4.6 - 0.4 * n, 2.2)), 14 + 8 * n]
		"spray_toxico":
			return "Em manual ou grind você solta nuvens tóxicas (%d/s por 3 s)." % [4 + 3 * n]
		"corrimao_eletrico":
			return "No grind, raios saltam para %d zumbis perto (%d de dano); ao sair do trilho, descarga em cadeia." % [1 + n, 7 + 5 * n]
		"cachorro_punk":
			return "Um vira-lata de coleira de spike corre e morde zumbis a até 10 m (%d de dano, deixa tonto)." % [10 + 6 * n]
		"rojao":
			return "Todo ollie dispara um rojão no zumbi mais perto: explode com %d de dano." % [12 + 7 * n]
		"shape_bumerangue":
			return "A pé, a cada %s s você arremessa o shape como bumerangue (%d na ida e na volta)." % [FuncoesAuxiliares.numero_com_virgula(maxf(3.4 - 0.3 * n, 1.6)), 12 + 7 * n]
		"camera_lenta":
			return "Combo de 5+: o tempo desacelera por %s s e as manobras dão +%d%% de dano (recarga %d s)." % [FuncoesAuxiliares.numero_com_virgula(1.6 + 0.3 * n), 30 + 10 * n, int(maxf(22 - 2 * n, 12))]
		"clone_fantasma":
			return "Um eco fantasma repete cada manobra logo depois, com %d%% do dano em área." % [35 + 7 * n]
		"berro_do_bode":
			return "A cada %d s, com zumbis perto, um BÉÉÉ que empurra e deixa tonto (%d de dano em %s m)." % [int(maxf(11 - n, 6)), 8 + 5 * n, FuncoesAuxiliares.numero_com_virgula(5.0 + 0.5 * n)]
		"marmitas_bomba":
			return "Acima de 6 m/s larga marmitas-bomba para trás a cada %s s (%d de dano)." % [FuncoesAuxiliares.numero_com_virgula(maxf(2.8 - 0.2 * n, 1.4)), 16 + 8 * n]
		"microfonia":
			return "A cada %s s o amplificador solta 3 anéis de microfonia (%d de dano cada; dobra a pé)." % [FuncoesAuxiliares.numero_com_virgula(maxf(7.5 - 0.6 * n, 4.0)), 6 + 4 * n]
		"pioes":
			return "A cada 4 batidas da música solta %s que ricocheteia até %d vezes (%d de dano por batida)." % ["1 pião" if n < 3 else "2 piões, cada um", 3 + n, 7 + 4 * n]
		"ratazanas":
			return "A cada %s s solta %s que mordem zumbis (%d de dano, deixa tonto)." % [FuncoesAuxiliares.numero_com_virgula(maxf(5.0 - 0.4 * n, 2.5)), "1 ratazana" if n < 2 else "%d ratazanas" % (1 + int(n / 2.0)), 8 + 5 * n]
		"chuva_de_tijolos":
			return "A cada %s s caem %d tijolos em zumbis perto (%d de dano cada)." % [FuncoesAuxiliares.numero_com_virgula(maxf(6.0 - 0.5 * n, 3.0)), 2 + n, 14 + 8 * n]
		"inferno_de_rojao":
			return "FUSÃO: dois rojões por ollie; cada explosão acende a gasolina e deixa fogo; o fogo dura o dobro."
		"show_de_alta_tensao":
			return "FUSÃO: cada batida da boombox solta raios em cadeia em 3 zumbis."
		"matilha_fantasma":
			return "FUSÃO: três cães fantasmas mordem com +30% de dano."
		"shape_acorrentado":
			return "FUSÃO: um shape preso na corrente gira em volta de você sem parar (34 de dano por acerto)."
		"nuvem_quimica":
			return "FUSÃO: latas-bomba deixam nuvens tóxicas e o spray fica bem maior."
	return ""
