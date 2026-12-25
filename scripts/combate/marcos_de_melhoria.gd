class_name MarcosDeMelhoria
extends Node
## Marcos das melhorias (nível 3 e máximo): o que muda de verdade no jogo quando uma carta chega lá.
## A tabela com nomes e textos fica em ferramentas/marcos_das_melhorias.json (vira `marcos` em
## DadosDaMelhoria); aqui ficam os efeitos das melhorias comuns. Os marcos dos poderes
## (poder_*) estão junto de cada poder, em SistemaDePoderes e HabilidadesEspeciais.

const COR_CORTE := Color(0.95, 0.95, 1.0)
const COR_IMPACTO := Color(1.0, 0.75, 0.3)
const ATRASO_DO_CORTE := 0.2
const DURACAO_DO_EMBALO := 8.0
const RECARGA_DA_QUEDA := 20.0

@onready var jogador: Jogador = get_parent()

## Quantas vezes cada marco já agiu (testes e depuração).
var usos: Dictionary = {}
var _recargas: Dictionary = {}
var _manobras := 0
var _gemas := 0
var _embalo := 0.0
var _rumo_antes := 0.0
var _curva := 0.0
var _velocidade_antes := 0.0
var _combo_guardado := 0.0
var _tempo_guardado := 0.0


func _ready() -> void:
	jogador.skate.aterrissou.connect(_ao_aterrissar)
	jogador.skate.caiu.connect(_ao_cair)
	jogador.derrapada.comecou.connect(func(_t): _ao_derrapar())
	jogador.ferido.connect(_ao_ser_ferido)
	Eventos.combo_atualizado.connect(_ao_combo)
	Eventos.inimigo_morto.connect(_ao_matar)
	Eventos.item_coletado.connect(_ao_coletar)
	Eventos.subiu_de_nivel.connect(func(_n): if tem("embalo_de_nivel"): _embalo = DURACAO_DO_EMBALO; usou("embalo_de_nivel"))


func tem(chave: String) -> bool:
	return jogador.atributos != null and jogador.atributos.tem_marco(chave)


func usou(chave: String) -> void:
	usos[chave] = int(usos.get(chave, 0)) + 1


## Tem o marco e ele está fora da recarga? (gasta a recarga)
func pronto(chave: String, intervalo: float) -> bool:
	if not tem(chave) or float(_recargas.get(chave, 0.0)) > 0.0:
		return false
	_recargas[chave] = intervalo
	usou(chave)
	return true


func area(centro: Vector3, raio: float, dano: float, info: Dictionary, cor := COR_IMPACTO) -> Array:
	var dados := {"tipo": "marco", "repulsao": 6.0, "origem": centro, "cor": cor}
	dados.merge(info, true)
	var atingidos := SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano * jogador.atributos.mult_dano, dados)
	EfeitosVisuais.onda_de_impacto(centro, raio, cor, 0.3, 1.2)
	return atingidos


func alvos(centro: Vector3, raio: float) -> Array:
	var g := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	return g.alvos_no_raio(centro, raio, 4.0) if g else []


func puxar(centro: Vector3, raio: float, forca: float, maximo := 99) -> int:
	var n := 0
	for alvo in alvos(centro, raio):
		if n >= maximo:
			break
		if alvo.has_method("aplicar_repulsao"):
			var para := FuncoesAuxiliares.achatar(centro - alvo.global_position)
			if para.length() > 0.6:
				alvo.aplicar_repulsao(para.normalized() * forca)
				n += 1
	return n


## Repete algo daqui a pouco, no tempo do jogo (para na pausa).
func depois(segundos: float, o_que: Callable) -> void:
	get_tree().create_timer(segundos, false, true).timeout.connect(func() -> void:
		if is_instance_valid(self) and is_inside_tree() and is_instance_valid(jogador) and jogador.pode_agir():
			o_que.call())


# --- Manobras -----------------------------------------------------------------------------------
## Multiplicador de dano das manobras (embalo de nível e ligado no 220).
func mult_dano_manobra() -> float:
	var m := 1.0
	if _embalo > 0.0:
		m *= 1.35
	if tem("ligado_no_220") and jogador.vida >= jogador.atributos.vida_maxima - 0.5:
		m *= 1.25
		usou("ligado_no_220")
	return m


## Antes da onda bater: puxa para dentro.
func antes_da_onda(centro: Vector3, raio: float) -> void:
	if tem("puxao_da_onda"):
		usou("puxao_da_onda")
		puxar(centro, raio * 1.6, 7.0)


## Depois da onda da manobra (`dados` = info do dano usado nela).
func ao_manobrar(manobra: DadosDaManobra, calculo: Dictionary, centro: Vector3, dados: Dictionary, atingidos: Array) -> void:
	if manobra.tipo == DadosDaManobra.Tipo.OLLIE:
		return
	_manobras += 1
	var dano: float = calculo["dano"]
	var raio: float = calculo["raio"]
	var repique := dados.duplicate()
	repique["tipo"] = "marco"
	repique["critico"] = false
	if tem("corte_explosivo"):
		usou("corte_explosivo")
		depois(ATRASO_DO_CORTE, func() -> void:
			SistemaDeDano.aplicar_em_area(get_tree(), centro, raio + 1.5, dano, repique)
			EfeitosVisuais.explosao(centro, raio, Color(1.0, 0.6, 0.3))
			Audio.tocar("explosao", -13.0, 0.1, 1.4))
	elif tem("corte_duplo"):
		usou("corte_duplo")
		depois(ATRASO_DO_CORTE, func() -> void:
			SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano * 0.5, repique)
			EfeitosVisuais.onda_de_impacto(centro, raio, COR_CORTE, 0.2, 0.4)
			Audio.tocar("impacto", -10.0, 0.05, 1.5))
	if tem("onda_que_fica"):
		usou("onda_que_fica")
		depois(0.5, func() -> void:
			SistemaDeDano.aplicar_em_area(get_tree(), centro, raio * 0.6, dano * 0.4, repique)
			EfeitosVisuais.onda_de_impacto(centro, raio * 0.6, COR_IMPACTO, 0.3, 1.0))
	if tem("manobra_dobrada") and _manobras % 3 == 0:
		usou("manobra_dobrada")
		depois(0.1, func() -> void:
			SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, dano, repique)
			EfeitosVisuais.onda_de_impacto(centro, raio * 0.9, Color(0.6, 0.9, 1.0), 0.18, 0.6))
	if manobra.classe >= 3:
		if tem("aplauso"):
			usou("aplauso")
			var largo := repique.duplicate()
			largo["repulsao"] = 9.0
			SistemaDeDano.aplicar_em_area(get_tree(), centro, raio * 1.7, dano * 0.35, largo, 5.0, atingidos)
			EfeitosVisuais.onda_de_impacto(centro, raio * 1.7, Constantes.COR_OURO, 0.4, 0.8)
		if tem("plateia_parada"):
			usou("plateia_parada")
			SistemaDeDano.aplicar_em_area(get_tree(), centro, raio * 1.7, 1.0, {"tipo": "marco", "repulsao": 0.0, "atordoamento": 1.2})
	if bool(calculo["critico"]):
		ao_critico(centro, dano, atingidos)
	if pronto("pe_quente", 2.5):
		jogador.esquivar(0.4)


func ao_critico(centro: Vector3, dano: float, atingidos: Array) -> void:
	var saltos := 4 if tem("ricochete_em_cadeia") else (1 if tem("ricochete") else 0)
	if saltos > 0:
		usou("ricochete_em_cadeia" if saltos > 1 else "ricochete")
		var ja := atingidos.duplicate()
		var g := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
		var de := centro + Vector3(0, 1.0, 0)
		for i in saltos:
			var alvo: Node3D = g.alvo_mais_proximo(de, 10.0, ja) if g else null
			if alvo == null:
				break
			ja.append(alvo)
			var ate := alvo.global_position + Vector3(0, 1.0, 0)
			EfeitosVisuais.raio_eletrico(de, ate, Color(1.0, 0.95, 0.4))
			SistemaDeDano.aplicar(alvo, dano * 0.6, {"tipo": "marco", "critico": true, "repulsao": 3.0, "origem": de, "cor": Color(1.0, 0.95, 0.4)})
			de = ate
	for alvo in atingidos:
		if not is_instance_valid(alvo) or not alvo.has_method("esta_vivo") or not alvo.esta_vivo():
			continue
		if tem("critico_tonto"):
			usou("critico_tonto")
			SistemaDeDano.aplicar(alvo, 0.5, {"tipo": "marco", "repulsao": 0.0, "atordoamento": 1.2})
		if tem("golpe_final") and alvo is Inimigo and alvo.vida < alvo.vida_maxima * 0.35:
			usou("golpe_final")
			SistemaDeDano.aplicar(alvo, alvo.vida + 1.0, {"tipo": "especial", "classe": 3, "critico": true, "repulsao": 8.0, "origem": centro})


## Pulsos do manual e do grind.
func mult_do_pulso() -> float:
	if tem("sola_grudada"):
		usou("sola_grudada")
		return 1.5
	return 1.0


# --- Atropelo ------------------------------------------------------------------------------------
func mult_atropelo() -> float:
	return 2.0 if tem("atropelo_pesado") else 1.0


func ao_atropelar(alvo: Node3D, dano: float) -> void:
	if tem("atropelo_pesado"):
		usou("atropelo_pesado")
	if tem("cometa") and jogador.velocidade_horizontal() > 11.0:
		usou("cometa")
		var p := alvo.global_position
		SistemaDeDano.aplicar_em_area(get_tree(), p, 2.4, dano * 0.8, {"tipo": "marco", "repulsao": 7.0, "origem": p, "cor": COR_IMPACTO}, 3.0, [alvo])
		EfeitosVisuais.explosao(p, 1.8, Color(1.0, 0.55, 0.2))


# --- Combo -----------------------------------------------------------------------------------------
func _ao_combo(contagem: int, _m: float, _n: PackedStringArray, _p: int) -> void:
	if contagem >= 4 and contagem % 4 == 0 and tem("puxao_de_combo"):
		usou("puxao_de_combo")
		var centro := jogador.global_position
		var n := 0
		for alvo in alvos(centro, 11.0):
			if n >= 4:
				break
			if FuncoesAuxiliares.distancia_horizontal(alvo.global_position, centro) < 2.5 or not alvo.has_method("aplicar_repulsao"):
				continue
			n += 1
			EfeitosVisuais.raio_eletrico(centro + Vector3(0, 1.0, 0), alvo.global_position + Vector3(0, 1.0, 0), Constantes.COR_OURO)
			alvo.aplicar_repulsao(FuncoesAuxiliares.achatar(centro - alvo.global_position).normalized() * 14.0)
			SistemaDeDano.aplicar(alvo, 8.0 * jogador.atributos.mult_dano, {"tipo": "marco", "repulsao": 0.0, "cor": Constantes.COR_OURO})
	if contagem >= 5 and contagem % 5 == 0 and tem("segundo_folego"):
		usou("segundo_folego")
		jogador.curar(jogador.atributos.vida_maxima * 0.05)


## O combo fechou inteiro: metade do multiplicador espera pelo próximo por 5 s.
func ao_fechar_combo(multiplicador: float) -> void:
	if tem("combo_guardado") and multiplicador > 1.3:
		_combo_guardado = 1.0 + (multiplicador - 1.0) * 0.5
		_tempo_guardado = 5.0


func multiplicador_inicial() -> float:
	if _tempo_guardado <= 0.0:
		return 1.0
	usou("combo_guardado")
	_tempo_guardado = 0.0
	return _combo_guardado


## Uma pancada que não quebra o combo.
func segurar_combo() -> bool:
	return jogador.combos.contagem > 0 and pronto("combo_teimoso", 12.0)


# --- Corpo e movimento ------------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	for chave in _recargas:
		_recargas[chave] = maxf(float(_recargas[chave]) - delta, 0.0)
	_embalo = maxf(_embalo - delta, 0.0)
	_tempo_guardado = maxf(_tempo_guardado - delta, 0.0)
	if not jogador.pode_agir() or not jogador.no_skate:
		return
	var skate := jogador.skate
	var velocidade := jogador.velocidade_horizontal()
	var rolando := skate.estado == ControladorDoSkate.EstadoSkate.ROLANDO and jogador.is_on_floor()
	if rolando and skate.empurrando and velocidade > 3.0:
		_ao_remar()
	# Curva fechada: soma o quanto o rumo virou nos últimos instantes.
	var virou := absf(FuncoesAuxiliares.diferenca_angular(_rumo_antes, jogador.rumo))
	_rumo_antes = jogador.rumo
	_curva = maxf(_curva - delta * 1.2, 0.0) + (virou if rolando and velocidade > 6.0 else 0.0)
	if _curva > 0.7 and pronto("curva_cortante", 0.7):
		_curva = 0.0
		area(jogador.global_position, 2.8, 10.0, {"repulsao": 5.0}, COR_CORTE)
		Audio.tocar("derrapada", -10.0, 0.1, 1.4)
	# Freada: perdeu muita velocidade segurando o freio.
	if rolando and Input.is_action_pressed("frear") and _velocidade_antes > 7.0 and velocidade < 6.0 and pronto("freada_seca", 1.5):
		var frente := jogador.global_position + jogador.direcao_frente() * 2.0
		area(frente, 3.6, 16.0, {"repulsao": 9.0, "atordoamento": 0.8})
		Audio.tocar("chefe_pancada", -10.0, 0.1, 1.5)
		_velocidade_antes = 0.0
	_velocidade_antes = maxf(move_toward(_velocidade_antes, 0.0, 9.0 * delta), velocidade)


func _ao_remar() -> void:
	if pronto("lufada", 0.8):
		var centro := jogador.global_position
		SistemaDeDano.aplicar_em_area(get_tree(), centro, 3.4, 2.0 * jogador.atributos.mult_dano, {"tipo": "marco", "repulsao": 7.0, "origem": centro, "cor": Color(0.8, 0.95, 1.0)})
		EfeitosVisuais.onda_de_impacto(centro, 3.4, Color(0.8, 0.95, 1.0, 0.6), 0.3, 0.4)
	if pronto("remada_cortante", 0.3):
		jogador.habilidades.criar_zona(jogador.global_position, 1.3, 14.0 * jogador.atributos.mult_dano, 1.5, "corte")


## Gravidade na descida (marco Planar, da Mola no Shape).
func mult_gravidade() -> float:
	if tem("planar") and jogador.velocity.y < 0.0 and jogador.skate.tempo_no_ar < 1.4:
		usou("planar")
		return 0.55
	return 1.0


func _ao_aterrissar(tempo_no_ar: float, _v: float) -> void:
	if tempo_no_ar >= 0.5 and tem("queda_pesada"):
		usou("queda_pesada")
		area(jogador.global_position, 3.4, 9.0, {"lancamento": 7.0, "repulsao": 2.0})
		EfeitosVisuais.poeira(jogador.global_position, 12)


func _ao_derrapar() -> void:
	if tem("arrancada"):
		usou("arrancada")
		var p := jogador.global_position
		area(p, 2.8, 18.0, {"repulsao": 7.0})
		EfeitosVisuais.explosao(p, 2.0, Color(1.0, 0.6, 0.25))


# --- Dano recebido e quedas ----------------------------------------------------------------------------
## Pé de Borracha: segura uma queda a cada 20 s (10 s no máximo). True = não caiu.
func segurar_queda() -> bool:
	if jogador.habilidades.nivel("pe_de_borracha") == 0 or float(_recargas.get("queda", 0.0)) > 0.0 or not jogador.pode_agir():
		return false
	_recargas["queda"] = RECARGA_DA_QUEDA * (0.5 if tem("quique") else 1.0)
	EfeitosVisuais.texto_flutuante(jogador.global_position + Vector3(0, 2.2, 0), "QUICOU!", Color(0.5, 1.0, 0.45), 34)
	Audio.tocar("aterrissagem", -4.0, 0.05, 1.5)
	if tem("quique"):
		usou("quique")
		area(jogador.global_position, 3.5, 20.0, {"repulsao": 9.0}, Color(0.5, 1.0, 0.45))
	return true


func _ao_cair(_motivo: String) -> void:
	if tem("queda_de_joelho"):
		usou("queda_de_joelho")
		area(jogador.global_position, 3.5, 22.0, {"repulsao": 9.0, "atordoamento": 0.8})


func _ao_ser_ferido(_dano: float) -> void:
	if tem("cabecada"):
		usou("cabecada")
		area(jogador.global_position, 3.0, 14.0, {"repulsao": 8.0})
	if tem("troco"):
		usou("troco")
		area(jogador.global_position, 2.4, 26.0, {"repulsao": 4.0, "atordoamento": 1.0}, Color(1.0, 0.4, 0.3))
	if jogador.vida > 0.0 and jogador.vida < jogador.atributos.vida_maxima * 0.25 and pronto("ultimo_gas", 60.0):
		jogador.curar(jogador.atributos.vida_maxima * 0.3)
		Audio.tocar("nivel_acima", -6.0, 0.0, 1.2)


# --- Abates e coleta ------------------------------------------------------------------------------------
func _ao_matar(posicao: Vector3, _dados: DadosDoInimigo, _elite: bool) -> void:
	if not jogador.pode_agir():
		return
	if tem("gole_de_abate"):
		usou("gole_de_abate")
		jogador.curar(1.0, false)
	if tem("troco_de_roda"):
		usou("troco_de_roda")
		jogador.derrapada.adiantar_recarga(0.3)
	if tem("sem_freio") and jogador.skate.tempo_turbo > 0.0:
		usou("sem_freio")
		jogador.skate.tempo_turbo = minf(jogador.skate.tempo_turbo + 0.4, 10.0)
	if tem("trevo_bomba") and randf() < 0.1:
		usou("trevo_bomba")
		# Fora da pilha da morte: a explosão pode matar outros.
		depois(0.08, func() -> void:
			area(posicao, 2.6, 24.0, {"repulsao": 6.0}, Color(0.5, 1.0, 0.3))
			EfeitosVisuais.explosao(posicao, 2.2, Color(0.5, 1.0, 0.3)))


## Zumbi que morreu queimando (chamado pelo Inimigo): passa o fogo para os vizinhos.
func ao_morrer_queimando(posicao: Vector3, dps: float) -> void:
	if not tem("fogo_que_pega"):
		return
	usou("fogo_que_pega")
	for alvo in alvos(posicao, 3.2):
		if alvo.has_method("aplicar_queimadura"):
			alvo.aplicar_queimadura(dps, 3.0)


func _ao_coletar(tipo: String, _valor: float) -> void:
	match tipo:
		"xp":
			if tem("pulso_de_gemas"):
				_gemas += 1
				if _gemas >= 20:
					_gemas = 0
					usou("pulso_de_gemas")
					area(jogador.global_position, 5.0, 26.0, {"repulsao": 7.0}, Color(0.35, 0.9, 1.0))
					Audio.tocar("raio", -10.0, 0.0, 1.4)
		"latinha":
			var n := jogador.habilidades.nivel("olho_grande")
			if n > 0:
				jogador.curar(cura_da_latinha(n), false)
			if tem("latinha_arremessada"):
				usou("latinha_arremessada")
				jogador.poderes.arremessar_latinha(tem("latinha_explosiva"))
				if tem("latinha_explosiva"):
					usou("latinha_explosiva")


static func cura_da_latinha(n: int) -> float:
	return 1.0 + n
