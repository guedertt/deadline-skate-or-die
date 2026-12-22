class_name HabilidadesEspeciais
extends Node
## Habilidades especiais obtidas por melhorias (interagem com o skate e as manobras):
##  - onda_de_choque (Aterrissagem Sísmica): aterrissar após muito tempo no ar gera onda de dano.
##  - skate_flamejante: manobras incendeiam zumbis; rastro de fogo em alta velocidade.
##  - impacto_eletrico (Rodas Elétricas): raios saltam do impacto para zumbis próximos.
##  - turbo (Nitro Punk): combos de 4+ manobras dão turbo de velocidade e atropelo triplo.
##  - giro_mortal: manobras com giro ≥ 360° criam um anel de lâminas giratórias.
##  - escudo (Escudo de Bueiro): bloqueia um golpe periodicamente.
##  - rastro_de_borracha, roda_reserva e freada_brusca mudam a derrapada (ver Derrapada).

@onready var jogador: Jogador = get_parent()

var _escudo_pronto := false
var _recarga_escudo := 0.0
var _tempo_laminas := 0.0
var _nivel_laminas := 0
var _visual_laminas: Node3D
var _acertos_laminas: Dictionary = {}
var _zonas: Array = []
var _tempo_rastro := 0.0
var _relogio := 0.0


func _ready() -> void:
	(get_node("../ControladorDoSkate") as ControladorDoSkate).aterrissou.connect(_ao_aterrissar)
	Eventos.combo_atualizado.connect(_ao_combo)


func nivel(habilidade: String) -> int:
	return jogador.atributos.nivel_habilidade(habilidade) if jogador.atributos else 0


# --- Gatilhos ------------------------------------------------------------------------------
func _ao_aterrissar(tempo_no_ar: float, _velocidade_vertical: float) -> void:
	var n := nivel("onda_de_choque")
	if n == 0 or tempo_no_ar < 0.45 or not jogador.pode_agir():
		return
	var dano := (12.0 + 10.0 * n) * jogador.atributos.mult_dano * (1.0 + minf(tempo_no_ar, 2.0) * 0.5)
	var raio := (3.5 + 0.5 * n) * jogador.atributos.raio_impacto_mult
	var centro := jogador.global_position
	SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano, {"tipo": "onda", "repulsao": 9.0, "cor": Color(1.0, 0.6, 0.2)})
	EfeitosVisuais.onda_de_impacto(centro, raio, Color(1.0, 0.55, 0.2), 0.4, 2.2)
	EfeitosVisuais.poeira(centro, 14)
	if jogador.marcos.tem("replica"):
		jogador.marcos.usou("replica")
		jogador.marcos.depois(0.28, func() -> void:
			SistemaDeDano.aplicar_em_area(get_tree(), centro, raio * 1.3, dano * 0.6, {"tipo": "onda", "repulsao": 7.0, "cor": Color(1.0, 0.6, 0.2)})
			EfeitosVisuais.onda_de_impacto(centro, raio * 1.3, Color(1.0, 0.7, 0.3), 0.35, 1.6))
	if jogador.marcos.tem("cratera"):
		jogador.marcos.usou("cratera")
		criar_zona(centro, raio * 0.7, 16.0 * jogador.atributos.mult_dano, 2.5, "fogo")
	Eventos.tremer_camera.emit(0.25)
	Audio.tocar("chefe_pancada", -8.0, 0.1, 1.3)


func ao_concluir_manobra(manobra: DadosDaManobra, calculo: Dictionary, atingidos: Array) -> void:
	var a := jogador.atributos
	var centro := jogador.global_position
	var nf := nivel("skate_flamejante")
	if nf > 0:
		for alvo in atingidos:
			if is_instance_valid(alvo) and alvo.has_method("aplicar_queimadura"):
				alvo.aplicar_queimadura((3.0 + 3.0 * nf) * a.mult_dano, 3.0)
		if not atingidos.is_empty():
			EfeitosVisuais.particulas(centro + Vector3(0, 0.4, 0), Color(1.0, 0.45, 0.1), 10, 5.0, 0.2, 0.5, -3.0, true)
	var ne := nivel("impacto_eletrico")
	if ne > 0 and manobra.tipo != DadosDaManobra.Tipo.OLLIE:
		var tonto := 0.0
		if jogador.marcos.tem("choque_tonto"):
			jogador.marcos.usou("choque_tonto")
			tonto = 0.7
		var descarga := corrente_eletrica.bind(centro, float(calculo["dano"]) * (0.35 + 0.05 * ne), 1 + ne, atingidos, Color(0.5, 0.85, 1.0), tonto)
		descarga.call()
		if jogador.marcos.tem("raio_dobrado"):
			jogador.marcos.usou("raio_dobrado")
			jogador.marcos.depois(0.18, descarga)
	var ng := nivel("giro_mortal")
	if ng > 0 and manobra.tem_giro_completo():
		_ativar_laminas(ng)


func _ao_combo(contagem: int, _multiplicador: float, _nomes: PackedStringArray, _pontos: int) -> void:
	var nt := nivel("turbo")
	if nt > 0 and contagem >= 4 and contagem % 4 == 0:
		jogador.skate.ativar_turbo(1.25, 2.0 + nt)
		if jogador.marcos.tem("escapamento"):
			jogador.marcos.usou("escapamento")
			jogador.marcos.area(jogador.global_position, 4.0, 30.0, {"repulsao": 9.0}, Color(1.0, 0.5, 0.1))
			EfeitosVisuais.explosao(jogador.global_position, 3.4, Color(1.0, 0.5, 0.1))
		Eventos.aviso.emit(CentralDeAvisos.Tipo.MANOBRA, "NITRO PUNK!", {"cor": Color(1.0, 0.5, 0.1)})
		Audio.tocar("combo", -4.0, 0.0, 1.3)


## Bloqueio do Escudo de Bueiro. Retorna true se o golpe foi anulado.
func tentar_bloquear(origem: Vector3) -> bool:
	if nivel("escudo") == 0 or not _escudo_pronto:
		return false
	_escudo_pronto = false
	_recarga_escudo = _tempo_recarga_escudo()
	var pos := jogador.global_position
	EfeitosVisuais.onda_de_impacto(pos, 2.5, Color(0.4, 0.7, 1.0), 0.3, 2.0)
	EfeitosVisuais.faiscas(pos + Vector3(0, 1, 0), Color(0.6, 0.8, 1.0), 14)
	EfeitosVisuais.texto_flutuante(pos, "BLOQUEADO!", Color(0.5, 0.8, 1.0), 34)
	if origem != Vector3.INF:
		SistemaDeDano.aplicar_em_area(get_tree(), pos, 3.0, 10.0 * jogador.atributos.mult_dano, {"tipo": "escudo", "repulsao": 10.0})
	Audio.tocar("impacto_forte", -4.0, 0.0, 1.5)
	if jogador.marcos.tem("estilhacos"):
		jogador.marcos.usou("estilhacos")
		var acertados := 0
		for alvo in jogador.marcos.alvos(pos, 8.0):
			if acertados >= 6:
				break
			acertados += 1
			EfeitosVisuais.raio_eletrico(pos + Vector3(0, 1.0, 0), alvo.global_position + Vector3(0, 1.0, 0), Color(0.75, 0.8, 0.85))
			SistemaDeDano.aplicar(alvo, 22.0 * jogador.atributos.mult_dano, {"tipo": "escudo", "repulsao": 5.0, "origem": pos})
	Eventos.escudo_alterado.emit(false)
	return true


func _tempo_recarga_escudo() -> float:
	return max(14.0 - 2.0 * nivel("escudo"), 5.0)


# --- Efeitos contínuos ------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	_relogio += delta
	if nivel("escudo") > 0 and not _escudo_pronto:
		_recarga_escudo -= delta
		if _recarga_escudo <= 0.0:
			_escudo_pronto = true
			if jogador.marcos.tem("tampa_arremessada") and jogador.pode_agir():
				jogador.marcos.usou("tampa_arremessada")
				jogador.poderes.arremessar_tampas(3)
			Eventos.escudo_alterado.emit(true)
	_atualizar_laminas(delta)
	_atualizar_rastro_de_fogo(delta)
	_atualizar_zonas(delta)


func _atualizar_rastro_de_fogo(delta: float) -> void:
	var n := nivel("skate_flamejante")
	if n == 0 or not jogador.no_skate or not jogador.is_on_floor():
		return
	var em_brasa := jogador.marcos.tem("asfalto_em_brasa")
	if jogador.velocidade_horizontal() < (5.0 if em_brasa else 9.0):
		return
	if em_brasa:
		jogador.marcos.usou("asfalto_em_brasa")
	_tempo_rastro -= delta
	if _tempo_rastro <= 0.0:
		_tempo_rastro = 0.22
		criar_zona(jogador.global_position, 1.3, (4.0 + 2.0 * n) * jogador.atributos.mult_dano, 3.2 if em_brasa else 1.6, "fogo")


## Cria uma zona de dano contínuo: fogo, fogo grudento (deixa tonto), corte, gás tóxico ou furacão
## (puxa os zumbis).
func criar_zona(posicao: Vector3, raio: float, dano_por_segundo: float, duracao: float, tipo: String) -> void:
	var pai := EfeitosVisuais.container(get_tree())
	if pai == null:
		return
	var visual := CPUParticles3D.new()
	visual.amount = 26 if tipo in ["toxico", "furacao"] else 10
	visual.lifetime = 0.6
	visual.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	visual.emission_sphere_radius = raio * 0.7
	visual.direction = Vector3.UP
	visual.spread = 25.0
	visual.gravity = Vector3(0, 3.0, 0)
	visual.initial_velocity_min = 0.5
	visual.initial_velocity_max = 2.0
	var cores := {"fogo": Color(1.0, 0.45, 0.08), "toxico": Color(0.5, 1.0, 0.2), "furacao": Color(0.7, 1.0, 0.85),
		"fogo_grudento": Color(0.85, 0.25, 0.06), "corte": Color(0.85, 0.95, 1.0)}
	var cor: Color = cores.get(tipo, Color.WHITE)
	visual.color = cor
	visual.mesh = Materiais.malha_particula(0.45 if tipo in ["toxico", "furacao"] else (0.12 if tipo == "corte" else 0.3), true)
	if tipo == "furacao":
		visual.orbit_velocity_min = 1.5
		visual.orbit_velocity_max = 2.5
		visual.gravity = Vector3(0, 6.0, 0)
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(visual)
	visual.global_position = posicao + Vector3(0, 0.3, 0)
	_zonas.append({"pos": posicao, "raio": raio, "dps": dano_por_segundo, "tempo": duracao, "tipo": tipo,
		"visual": visual, "tique": 0.0})


func _atualizar_zonas(delta: float) -> void:
	for i in range(_zonas.size() - 1, -1, -1):
		var zona: Dictionary = _zonas[i]
		zona["tempo"] -= delta
		zona["tique"] -= delta
		if zona["tique"] <= 0.0:
			zona["tique"] = 0.3
			var info := {"tipo": zona["tipo"], "repulsao": 0.0, "cor": Color(1.0, 0.6, 0.2),
				"atordoamento": 0.45 if zona["tipo"] == "fogo_grudento" else 0.0}
			var alvos := SistemaDeDano.aplicar_em_area(get_tree(), zona["pos"], zona["raio"], zona["dps"] * 0.3, info, 3.0)
			if zona["tipo"] == "furacao":
				for alvo in alvos:
					if is_instance_valid(alvo) and alvo.has_method("aplicar_repulsao"):
						alvo.aplicar_repulsao(FuncoesAuxiliares.achatar(zona["pos"] - alvo.global_position).normalized() * 6.0)
		if zona["tempo"] <= 0.0:
			var visual: Node = zona["visual"]
			if is_instance_valid(visual):
				visual.emitting = false
				var tween := visual.create_tween()
				tween.tween_interval(0.7)
				tween.tween_callback(visual.queue_free)
			_zonas.remove_at(i)


## Raios que saltam de alvo em alvo (habilidade elétrica e combo "raio").
func corrente_eletrica(origem: Vector3, dano: float, saltos: int, ignorar: Array, cor: Color, tonto := 0.0) -> void:
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	if gerenciador == null:
		return
	var atual := origem + Vector3(0, 1.0, 0)
	var ja_atingidos := ignorar.duplicate()
	for i in saltos:
		var alvo: Node3D = gerenciador.alvo_mais_proximo(atual, 9.0, ja_atingidos)
		if alvo == null:
			break
		ja_atingidos.append(alvo)
		var destino := alvo.global_position + Vector3(0, 1.0, 0)
		EfeitosVisuais.raio_eletrico(atual, destino, cor)
		SistemaDeDano.aplicar(alvo, dano, {"tipo": "eletrico", "repulsao": 1.0, "cor": cor, "atordoamento": tonto})
		atual = destino
	if saltos > 0:
		Audio.tocar("raio", -6.0)


# --- Giro Mortal ------------------------------------------------------------------------------
func _ativar_laminas(n: int) -> void:
	_tempo_laminas = 2.0 + 0.2 * n
	_nivel_laminas = n
	if _visual_laminas == null or not is_instance_valid(_visual_laminas):
		_visual_laminas = Node3D.new()
		_visual_laminas.top_level = true
		var malha := MalhaLowPoly.new()
		for i in 3:
			var angulo := TAU * i / 3.0
			var pos := Vector3(cos(angulo), 0, sin(angulo)) * 2.6
			malha.caixa(pos, Vector3(0.9, 0.06, 0.25), Color(0.85, 0.9, 1.0), Vector3(0, -rad_to_deg(angulo), 0))
		var instancia := MeshInstance3D.new()
		instancia.mesh = malha.construir()
		instancia.material_override = Materiais.brilhante(Color(0.7, 0.95, 1.0), 2.0)
		_visual_laminas.add_child(instancia)
		add_child(_visual_laminas)
	_visual_laminas.visible = true
	_visual_laminas.scale = Vector3.ONE * alcance_das_laminas() / 3.4
	Audio.tocar("manobra", -2.0, 0.0, 1.6)


func alcance_das_laminas() -> float:
	if jogador.marcos.tem("laminas_longas"):
		jogador.marcos.usou("laminas_longas")
		return 4.8
	return 3.4


func _atualizar_laminas(delta: float) -> void:
	if _tempo_laminas <= 0.0:
		return
	_tempo_laminas -= delta
	if _tempo_laminas <= 0.0 and jogador.marcos.tem("laminas_soltas") and jogador.pode_agir():
		jogador.marcos.usou("laminas_soltas")
		jogador.marcos.area(jogador.global_position, 7.0, 14.0 + 10.0 * _nivel_laminas, {"tipo": "laminas", "repulsao": 6.0}, Color(0.7, 0.95, 1.0))
	if _visual_laminas:
		_visual_laminas.global_position = jogador.global_position + Vector3(0, 0.8, 0)
		_visual_laminas.rotation.y += delta * 9.0
		if _tempo_laminas <= 0.0:
			_visual_laminas.visible = false
			return
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	if gerenciador == null:
		return
	var dano := (10.0 + 8.0 * _nivel_laminas) * jogador.atributos.mult_dano
	for alvo in gerenciador.alvos_no_raio(jogador.global_position, alcance_das_laminas(), 2.5):
		var distancia := FuncoesAuxiliares.distancia_horizontal(alvo.global_position, jogador.global_position)
		if distancia < 1.6:
			continue
		var id: int = alvo.get_instance_id()
		if _relogio - float(_acertos_laminas.get(id, -10.0)) < 0.3:
			continue
		_acertos_laminas[id] = _relogio
		SistemaDeDano.aplicar(alvo, dano, {"tipo": "laminas", "repulsao": 3.0, "origem": jogador.global_position,
			"cor": Color(0.7, 0.95, 1.0)})
	if _acertos_laminas.size() > 300:
		_acertos_laminas.clear()


# --- Números da derrapada (usados também nas descrições) -----------------------------------------
static func fogo_da_borracha(n: int) -> float:
	return 8.0 + 4.0 * n


static func dano_da_freada(n: int) -> float:
	return 24.0 + 14.0 * n


static func raio_da_freada(n: int) -> float:
	return 3.6 + 0.4 * n


# --- Descrições para a interface ----------------------------------------------------------------
static func descrever(habilidade: String, n: int) -> String:
	match habilidade:
		"onda_de_choque":
			return "Aterrissar após 0,45 s no ar: onda de %d+ de dano em %s m." % [12 + 10 * n, FuncoesAuxiliares.numero_com_virgula(3.5 + 0.5 * n)]
		"skate_flamejante":
			return "Queima de %d/s por 3 s nos atingidos; rastro de fogo (%d/s) acima de 9 m/s." % [3 + 3 * n, 4 + 2 * n]
		"impacto_eletrico":
			return "Raio salta para %d zumbis próximos com %d%% do dano da manobra." % [1 + n, 35 + 5 * n]
		"turbo":
			return "A cada 4 manobras no combo: +25%% velocidade e atropelo triplo por %d s." % [2 + n]
		"giro_mortal":
			return "Manobras com giro ≥ 360°: anel de lâminas por %s s (%d de dano por acerto)." % [FuncoesAuxiliares.numero_com_virgula(2.0 + 0.2 * n), 10 + 8 * n]
		"escudo":
			return "Bloqueia um golpe a cada %d s e empurra os zumbis próximos." % [int(max(14 - 2 * n, 5))]
		"rastro_de_borracha":
			return "A derrapada deixa um rastro de fogo no chão: %d/s por 2,4 s." % int(fogo_da_borracha(n))
		"pe_de_borracha":
			return "Uma queda a cada 20 s vira quique: você não cai e o combo continua."
		"olho_grande":
			return "Cada latinha que você pega cura %d de vida." % int(MarcosDeMelhoria.cura_da_latinha(n))
		"roda_reserva":
			return "+%d carga%s de derrapada." % [n, "" if n == 1 else "s"]
		"freada_brusca":
			return "No fim da derrapada, uma onda de %d de dano em %s m empurra os zumbis." % [int(dano_da_freada(n)), FuncoesAuxiliares.numero_com_virgula(raio_da_freada(n))]
	return SistemaDePoderes.descrever(habilidade, n)
