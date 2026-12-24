class_name SistemaDeCombate
extends Node
## Transforma manobras em dano: cada manobra concluída gera uma onda de impacto ao redor do
## skatista (raio e dano conforme a classe e o combo). Também cuida do dano contínuo em grinds
## e manuais, do "atropelo" em alta velocidade e da pancada com o shape quando a pé.

const RAIO_ATROPELO := 1.5
const RAIO_PULSO_GRIND := 3.3
const RAIO_PULSO_MANUAL := 2.6
const ALCANCE_PANCADA := 2.6
const RECARGA_PANCADA := 0.5

@onready var jogador: Jogador = get_parent()

var _recarga_pancada := 0.0
var _pulso := 0.0
var _ultimos_atropelos: Dictionary = {}


## Luta a pé (golpes estilo jogo de luta), criada junto com o jogador.
var luta: LutaAPe


func _ready() -> void:
	(get_node("../SistemaDeManobras") as SistemaDeManobras).manobra_concluida.connect(_ao_concluir_manobra)
	luta = LutaAPe.new()
	luta.name = "LutaAPe"
	get_parent().add_child.call_deferred(luta)


# --- Manobras -------------------------------------------------------------------------------
func _ao_concluir_manobra(manobra: DadosDaManobra) -> void:
	jogador.passiva.ao_concluir()
	var info := jogador.combos.registrar(manobra)
	var calculo := CalculadoraDeDano.calcular_manobra(manobra, info, jogador.atributos)
	if info.get("manobra_da_vez", false):
		calculo["dano"] = float(calculo["dano"]) * ManobraDaVez.BONUS_DANO
		Eventos.aviso.emit(CentralDeAvisos.Tipo.MANOBRA, "MANOBRA DA VEZ! ×3", {})
		Audio.tocar("nivel_acima", -6.0, 0.0, 1.3)
	# Câmera lenta (poder) e a passiva (variedade da Rata, ritmo do Fominha).
	calculo["dano"] = float(calculo["dano"]) * jogador.poderes.mult_dano_manobra() * jogador.passiva.mult_manobra(int(info.get("variedade", 1))) \
		* jogador.derrapada.usar_bonus(manobra) * jogador.marcos.mult_dano_manobra()
	# A onda cresce de verdade com a força da corrida (até +15%).
	calculo["raio"] = float(calculo["raio"]) * (1.0 + 0.15 * jogador.atributos.forca)
	var centro := jogador.global_position
	var cor := FuncoesAuxiliares.cor_viva_da_classe(manobra.classe)
	var dados := {
		"tipo": "manobra", "critico": calculo["critico"], "classe": manobra.classe,
		"repulsao": (3.0 + manobra.classe * 1.6) * (1.0 + 0.7 * jogador.atributos.forca), "origem": centro, "cor": cor,
		"forca": jogador.atributos.forca,
	}
	jogador.marcos.antes_da_onda(centro, float(calculo["raio"]))
	jogador.proprios.medir(manobra)
	var atingidos := _aplicar_por_familia(manobra, calculo, centro, dados)
	jogador.proprios.parar_de_medir()
	jogador.efeitos_de_manobra.ao_concluir(manobra, calculo, centro, cor)
	Eventos.manobra_executada.emit(manobra, calculo["dano"], info["pontos"], calculo["critico"])
	if info["especial"]:
		_executar_especial(info["especial"], calculo, centro)
	jogador.habilidades.ao_concluir_manobra(manobra, calculo, atingidos)
	jogador.marcos.ao_manobrar(manobra, calculo, centro, dados, atingidos)
	jogador.proprios.agir(manobra, centro, float(calculo["raio"]), float(calculo["dano"]), atingidos)
	Corrida.manobras_executadas += 1
	Salvamento.incrementar("manobras")
	jogador.fitas.ao_manobrar(manobra, atingidos.size())


## Cada família tem um papel (ver DadosDaManobra.Familia): é isso que faz valer a pena variar.
##  - FLIP (certeiro): o zumbi mais perto leva ×2,4; os outros, numa área menor, ×0,45.
##  - GIRO (vendaval): área ×1,45, empurrão ×2,2, dano ×0,85.
##  - PEGADA (atordoa): dano ×0,9 e atordoamento de 1,4 s.
func _aplicar_por_familia(manobra: DadosDaManobra, calculo: Dictionary, centro: Vector3, dados: Dictionary) -> Array:
	var raio: float = calculo["raio"]
	var dano: float = calculo["dano"]
	if manobra.eh_maldita():
		# Fora das famílias: a horda inteira em volta leva o dano cheio.
		dados["repulsao"] = float(dados["repulsao"]) * 1.4
		return SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano, dados, 7.0)
	match manobra.familia():
		DadosDaManobra.Familia.FLIP:
			var alvo := _mais_proximo(centro, raio * 1.8)
			var atingidos: Array = []
			if alvo:
				var certeiro := dados.duplicate()
				certeiro["repulsao"] = float(dados["repulsao"]) * 1.3
				SistemaDeDano.aplicar(alvo, dano * 2.4, certeiro)
				atingidos.append(alvo)
				EfeitosVisuais.onda_de_impacto(alvo.global_position, 1.2, Color.WHITE, 0.2, 1.8)
			atingidos.append_array(SistemaDeDano.aplicar_em_area(get_tree(), centro, raio * 0.6, dano * 0.45, dados, 5.0, atingidos))
			calculo["raio"] = raio * 0.6
			return atingidos
		DadosDaManobra.Familia.GIRO:
			dados["repulsao"] = float(dados["repulsao"]) * 2.2
			calculo["raio"] = raio * 1.45
			return SistemaDeDano.aplicar_em_area(get_tree(), centro, raio * 1.45, dano * 0.85, dados, 5.0)
		DadosDaManobra.Familia.PEGADA:
			dados["atordoamento"] = 1.4
			var tontos := SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano * 0.9, dados, 5.0)
			for alvo in tontos:
				if is_instance_valid(alvo):
					EfeitosVisuais.texto_flutuante(alvo.global_position + Vector3(0, 2.0, 0), "TONTO", Color(1.0, 0.9, 0.3), 22)
			return tontos
	return SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano, dados, 5.0)


func _mais_proximo(centro: Vector3, raio: float) -> Node3D:
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	var melhor: Node3D = null
	var menor := INF
	if gerenciador:
		for alvo in gerenciador.alvos_no_raio(centro, raio, 5.0):
			var d := FuncoesAuxiliares.distancia_horizontal(alvo.global_position, centro)
			if d < menor:
				menor = d
				melhor = alvo
	for chefe in get_tree().get_nodes_in_group(Constantes.GRUPO_CHEFES):
		if chefe is Node3D and chefe.has_method("esta_vivo") and chefe.esta_vivo():
			var d := FuncoesAuxiliares.distancia_horizontal((chefe as Node3D).global_position, centro)
			if d < raio and d < menor:
				menor = d
				melhor = chefe
	return melhor


func _executar_especial(especial: DadosDoComboEspecial, calculo: Dictionary, centro: Vector3) -> void:
	var raio: float = calculo["raio"] + especial.raio_extra
	var dano: float = calculo["dano"] * especial.multiplicador_dano
	var dados := {"tipo": "especial", "critico": true, "classe": 5, "repulsao": 10.0, "origem": centro, "cor": especial.cor}
	var atingidos := SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano, dados, 6.0)
	match especial.efeito:
		"fogo":
			for alvo in atingidos:
				if is_instance_valid(alvo) and alvo.has_method("aplicar_queimadura"):
					alvo.aplicar_queimadura(dano * 0.15, 3.0)
			EfeitosVisuais.particulas(centro + Vector3(0, 0.5, 0), Color(1.0, 0.5, 0.1), 40, 9.0, 0.3, 0.8, -2.0, true)
		"raio":
			jogador.habilidades.corrente_eletrica(centro, dano * 0.6, 8, atingidos, especial.cor)
		"furacao":
			jogador.habilidades.criar_zona(centro, raio, dano * 0.5, 2.5, "furacao")
		"toxico":
			jogador.habilidades.criar_zona(centro, raio, dano * 0.4, 3.0, "toxico")
	EfeitosVisuais.explosao(centro, raio, especial.cor)
	Eventos.tremer_camera.emit(0.55)
	Audio.tocar("combo_especial", 0.0, 0.0)


# --- Dano contínuo e atropelo -------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	_recarga_pancada = max(_recarga_pancada - delta, 0.0)
	if not jogador.pode_agir() or not jogador.no_skate:
		return
	var skate := jogador.skate
	var em_grind := skate.estado == ControladorDoSkate.EstadoSkate.GRIND
	var em_manual := skate.estado == ControladorDoSkate.EstadoSkate.MANUAL
	if em_grind or em_manual:
		_pulso -= delta
		if _pulso <= 0.0:
			var bal := BancoDeDados.balanceamento()
			_pulso = bal.intervalo_pulso_grind * (1.6 if em_manual else 1.0)
			var dano := CalculadoraDeDano.dano_continuo(skate.manobra_continua, jogador.combos.multiplicador, jogador.atributos, em_manual)
			if em_grind:
				dano *= jogador.corrimao.mult_do_pulso()
			dano *= jogador.marcos.mult_do_pulso()
			var raio := (RAIO_PULSO_MANUAL if em_manual else RAIO_PULSO_GRIND) * jogador.atributos.raio_impacto_mult
			var cor := Color(1.0, 0.75, 0.3) if em_grind else Color(0.7, 1.0, 0.5)
			var info := {"tipo": "manobra", "classe": 2, "repulsao": 2.0, "cor": cor}
			jogador.proprios.medir(skate.manobra_continua)
			var alvos := SistemaDeDano.aplicar_em_area(get_tree(), jogador.global_position, raio,
				dano * (1.3 if em_grind else 1.0), info, 3.5)
			EfeitosVisuais.onda_de_impacto(jogador.global_position, raio, cor, 0.2, 0.5)
			if em_grind:
				# Linha: o dano corre pelo trilho, em dois pontos à frente do skatista.
				var frente := FuncoesAuxiliares.achatar(jogador.velocity).normalized()
				for passo in [2.6, 5.2]:
					var ponto := jogador.global_position + frente * float(passo)
					alvos.append_array(SistemaDeDano.aplicar_em_area(get_tree(), ponto, raio * 0.7, dano * 0.8,
						info.duplicate(), 3.5, alvos))
					EfeitosVisuais.onda_de_impacto(ponto, raio * 0.7, cor, 0.18, 0.4)
			else:
				# Fôlego: o manual cura um pouco a cada pulso.
				jogador.curar(jogador.atributos.vida_maxima * 0.012, false)
			jogador.proprios.parar_de_medir()
			jogador.proprios.no_pulso(skate.manobra_continua, dano * 4.0, alvos)
			if not alvos.is_empty():
				Audio.tocar("impacto", -10.0, 0.15)
	else:
		_pulso = 0.0
	if skate.estado == ControladorDoSkate.EstadoSkate.ROLANDO:
		_verificar_atropelo()


func _verificar_atropelo() -> void:
	var bal := BancoDeDados.balanceamento()
	var velocidade := jogador.velocidade_horizontal()
	if velocidade < bal.velocidade_minima_atropelo:
		return
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	if gerenciador == null:
		return
	var direcao := FuncoesAuxiliares.achatar(jogador.velocity).normalized()
	var turbo := jogador.skate.mult_turbo > 1.0
	for alvo in gerenciador.alvos_no_raio(jogador.global_position, RAIO_ATROPELO, 1.6):
		var id: int = alvo.get_instance_id()
		if jogador.tempo - float(_ultimos_atropelos.get(id, -10.0)) < 0.5:
			continue
		_ultimos_atropelos[id] = jogador.tempo
		var dano := (bal.dano_atropelo_base + velocidade * 0.35) * jogador.atributos.mult_dano * (3.0 if turbo else 1.0) * jogador.marcos.mult_atropelo()
		SistemaDeDano.aplicar(alvo, dano, {"tipo": "atropelo", "repulsao": (6.0 + velocidade * 0.4) * (1.6 if jogador.marcos.tem("atropelo_pesado") else 1.0),
			"origem": jogador.global_position - direcao, "cor": Color(0.9, 0.9, 0.9), "forca": jogador.atributos.forca})
		jogador.marcos.ao_atropelar(alvo, dano)
		EfeitosVisuais.sangue(alvo.global_position + Vector3(0, 1.0, 0), 0.6)
		Audio.tocar("impacto", -8.0, 0.2, 0.8)
	if _ultimos_atropelos.size() > 300:
		_ultimos_atropelos.clear()


# --- A pé ----------------------------------------------------------------------------------------
## Pancada simples (compatibilidade): a luta a pé de verdade fica em LutaAPe.
func pancada() -> void:
	if _recarga_pancada > 0.0 or not jogador.pode_agir():
		return
	_recarga_pancada = RECARGA_PANCADA
	jogador.animacoes.ao_pancada()
	Audio.tocar("manobra", -6.0, 0.1, 0.7)
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	if gerenciador == null:
		return
	var frente := jogador.direcao_frente()
	var dano := BancoDeDados.balanceamento().dano_pancada_a_pe * jogador.atributos.mult_dano
	var acertou := false
	for alvo in gerenciador.alvos_no_raio(jogador.global_position, ALCANCE_PANCADA, 2.0):
		var para_alvo := FuncoesAuxiliares.achatar(alvo.global_position - jogador.global_position).normalized()
		if para_alvo.dot(frente) > 0.35:
			SistemaDeDano.aplicar(alvo, dano, {"tipo": "pancada", "repulsao": 5.0, "origem": jogador.global_position})
			acertou = true
	if acertou:
		Audio.tocar("impacto", -4.0)
		Eventos.tremer_camera.emit(0.08)
