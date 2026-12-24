class_name SistemaDeOndas
extends Node
## Surgimento procedural dos zumbis, em ondas e em dois grupos com lotação própria:
## - PERSEGUIDORES: fluxo contínuo (taxa da dificuldade) num anel ao redor do jogador, de
##   preferência fora da visão da câmera e em grupinhos de 1 a 3; mais hordas periódicas que
##   chegam de uma direção só.
## - RITMO: aperta (o surgimento sobe) → pico (horda) → respiro (só vagantes). Cada volta é mais
##   forte que a anterior. Com o chefe em campo e no Sufoco o ritmo é outro (ver _atualizar_ritmo).
## - VAGANTES: espalhados pelo bairro inteiro (longe do jogador e uns dos outros), zanzando
##   até perceberem o jogador. Quem explora encontra zumbis em todo canto, sem um "bolo".
## A lotação total cresce com o tempo até o teto da fase (menor nas primeiras fases). Quando
## lota, o vagante mais distante é reciclado para abrir vaga perto da ação.

const RAIO_MIN := 24.0
const RAIO_MAX := 40.0
const DISTANCIA_SEGURA := 16.0
enum Ritmo { APERTA, PICO, RESPIRO, CHEFE, SUFOCO }

## Duração de cada parte da onda (mínimo, máximo), em segundos.
const DURACAO_APERTA := Vector2(35.0, 45.0)
const DURACAO_PICO := 14.0
const DURACAO_RESPIRO := Vector2(12.0, 15.0)
## Surgimento no começo e no fim do aperto, e durante o pico (que já traz a horda).
const FATOR_APERTA := Vector2(0.75, 1.5)
const FATOR_PICO := 0.8
## Quanto cada volta fica mais forte que a anterior.
const CRESCIMENTO_POR_CICLO := 0.12
const INTERVALO_HORDA_CHEFE := 40.0
## Elites numa horda de elites (metade das hordas do último ato).
const ELITES_NA_HORDA_FORTE := 0.55
## No Sufoco lotado, um comum a pelo menos tantos metros dá lugar a um tipo mais forte.
const DISTANCIA_DA_TROCA := 20.0
## Segundos iniciais sem surgimentos: tempo para o jogador se situar na pista.
const CARENCIA_INICIAL := 4.0
## Teto de zumbis vivos antes do multiplicador da fase (max_inimigos_mult:
## 0,7 na primeira até 1,18 na última → ~42 a ~71). As opções de vídeo não mudam nada aqui.
const TETO_BASE := 60.0
## Parte da lotação reservada aos vagantes espalhados.
const FRACAO_VAGANTES := 0.4
const DISTANCIA_MINIMA_VAGANTE := 38.0
const ESPACO_ENTRE_VAGANTES := 9.0
const INTERVALO_VAGANTES := 1.2

var fase: DadosDaFase
var jogador: Jogador
var gerenciador: GerenciadorDeInimigos
var dificuldade: SistemaDeDificuldade
## Limites da pista no plano XZ (x, z, largura, profundidade).
var limites := Rect2(-60, -60, 120, 120)
var ativo := true
var tempo := 0.0

var _acumulador := 0.0
var _proxima_horda := 0.0
var ritmo := Ritmo.APERTA
var tempo_no_ritmo := 0.0
var duracao_do_ritmo := 40.0
## Voltas completas (aperta → pico → respiro) desde o começo da fase.
var ciclo_de_onda := 0
## Perseguidores que surgiram em cada volta (testes e régua).
var surgidos_por_ciclo: Array[int] = [0]
var _espera_vagantes := 0.0
var _populou := false
var _hordas_do_sufoco := 0
## Zumbis em situação da fase (RecheioDaFase.situacoes): [posição, rotação, pose].
var situacoes: Array = []
var _rng := RandomNumberGenerator.new()
var _espaco: PhysicsDirectSpaceState3D


func configurar(nova_fase: DadosDaFase, novo_jogador: Jogador, novo_gerenciador: GerenciadorDeInimigos,
		nova_dificuldade: SistemaDeDificuldade, novos_limites: Rect2) -> void:
	fase = nova_fase
	jogador = novo_jogador
	gerenciador = novo_gerenciador
	dificuldade = nova_dificuldade
	limites = novos_limites
	_rng.randomize()
	gerenciador.gerador_de_pontos = ponto_de_surgimento
	gerenciador.gerador_de_pontos_vagantes = ponto_para_vagante
	for id in fase.composicao:
		var dados := BancoDeDados.inimigo(StringName(id))
		if dados:
			gerenciador.preaquecer(dados, 6 if id == "comum" else 2)


func _physics_process(delta: float) -> void:
	if not ativo or jogador == null or not jogador.pode_agir():
		return
	tempo += delta
	if tempo < CARENCIA_INICIAL:
		return
	var contagem := gerenciador.contar_por_estado()
	var lotacao := _limite_atual()
	# No sufoco quase todo mundo vem atrás do jogador.
	var alvo_vagantes := int(round(lotacao * (0.15 if dificuldade.sufoco else FRACAO_VAGANTES)))
	# O bairro já começa com zumbis espalhados (metade dos vagantes de uma vez).
	if not _populou:
		_populou = true
		var em_situacao := _popular_situacoes(int(alvo_vagantes * 0.5))
		for i in int(alvo_vagantes * 0.5) - em_situacao:
			gerar_vagante()
	_atualizar_ritmo(delta)
	# Perseguidores: fluxo contínuo, em grupinhos.
	_acumulador += dificuldade.taxa_de_surgimento() * fator_do_ritmo() * delta
	var tentativas := 0
	while _acumulador >= 1.0 and tentativas < 3:
		_acumulador -= 1.0
		tentativas += 1
		if contagem.x >= lotacao - alvo_vagantes:
			break
		var novos := _gerar_grupinho(mini(1 + _rng.randi() % 3, lotacao - alvo_vagantes - contagem.x))
		contagem.x += novos
		surgidos_por_ciclo[ciclo_de_onda] += novos
	_acumulador = min(_acumulador, 3.0)
	# Vagantes: repõe aos poucos.
	_espera_vagantes -= delta
	if _espera_vagantes <= 0.0:
		_espera_vagantes = INTERVALO_VAGANTES
		if contagem.y < alvo_vagantes:
			gerar_vagante()


# --- Ritmo -----------------------------------------------------------------------------------------
## Quanto do surgimento de perseguidores vale agora.
func fator_do_ritmo() -> float:
	var volta := 1.0 + CRESCIMENTO_POR_CICLO * ciclo_de_onda
	match ritmo:
		Ritmo.APERTA:
			return lerpf(FATOR_APERTA.x, FATOR_APERTA.y, clampf(tempo_no_ritmo / duracao_do_ritmo, 0.0, 1.0)) * volta
		Ritmo.PICO:
			return FATOR_PICO * volta
		Ritmo.RESPIRO:
			return 0.0
	return 1.0


## Aperta → pico → respiro, em voltas. Chefe: fluxo baixo e meia horda de tempos em tempos.
## Sufoco: uma horda atrás da outra, sem respiro.
func _atualizar_ritmo(delta: float) -> void:
	tempo_no_ritmo += delta
	if dificuldade.sufoco or dificuldade.chefe_em_combate:
		var novo := Ritmo.SUFOCO if dificuldade.sufoco else Ritmo.CHEFE
		var intervalo := dificuldade.do_ato("horda") if dificuldade.sufoco else INTERVALO_HORDA_CHEFE
		if ritmo != novo:
			_mudar_ritmo(novo, INF)
			_proxima_horda = intervalo
		_proxima_horda = minf(_proxima_horda, intervalo * 1.15) - delta
		if _proxima_horda <= 0.0:
			_proxima_horda = intervalo * _rng.randf_range(0.85, 1.15)
			gerar_horda(1.0 if dificuldade.sufoco else 0.5)
		return
	if ritmo == Ritmo.SUFOCO or ritmo == Ritmo.CHEFE:
		_mudar_ritmo(Ritmo.APERTA, _rng.randf_range(DURACAO_APERTA.x, DURACAO_APERTA.y))
	if tempo_no_ritmo < duracao_do_ritmo:
		return
	match ritmo:
		Ritmo.APERTA:
			_mudar_ritmo(Ritmo.PICO, DURACAO_PICO)
			gerar_horda()
		Ritmo.PICO:
			_mudar_ritmo(Ritmo.RESPIRO, _rng.randf_range(DURACAO_RESPIRO.x, DURACAO_RESPIRO.y))
			_acumulador = 0.0
			Eventos.respiro_iniciado.emit(duracao_do_ritmo)
		Ritmo.RESPIRO:
			ciclo_de_onda += 1
			surgidos_por_ciclo.append(0)
			_mudar_ritmo(Ritmo.APERTA, _rng.randf_range(DURACAO_APERTA.x, DURACAO_APERTA.y))


func _mudar_ritmo(novo: Ritmo, duracao: float) -> void:
	if ritmo == Ritmo.RESPIRO:
		Eventos.respiro_terminado.emit()
	ritmo = novo
	tempo_no_ritmo = 0.0
	duracao_do_ritmo = duracao


## Da segunda fase em diante, a primeira volta só tem gente conhecida.
func em_primeira_onda() -> bool:
	return ciclo_de_onda == 0 and ritmo < Ritmo.CHEFE and not fase.primeira_onda.is_empty()


func _chance_de_elite() -> float:
	return 0.0 if em_primeira_onda() else dificuldade.chance_elite()


## Lotação de agora: teto da fase (cresce com o ciclo) × crescimento com o tempo.
func _limite_atual() -> int:
	var teto := TETO_BASE * fase.max_inimigos_mult
	teto += Corrida.ciclo * 6
	return mini(int(round(teto * dificuldade.fator_lotacao())), gerenciador.limite)


## Perseguidores juntos (1 a 3) num ponto do anel: chegam como grupinho, não espalhados um a um.
func _gerar_grupinho(quantidade: int) -> int:
	var centro: Variant = ponto_de_surgimento()
	if centro == null:
		return 0
	var gerados := 0
	for i in maxi(quantidade, 1):
		var ponto: Variant = centro if i == 0 else _validar_ponto((centro as Vector3) + Vector3(_rng.randf_range(-2.5, 2.5), 0, _rng.randf_range(-2.5, 2.5)))
		if ponto == null:
			continue
		if gerar_um(ponto) != null:
			gerados += 1
	return gerados


func tipos_liberados() -> Dictionary:
	if em_primeira_onda():
		return fase.primeira_onda
	var pesos := {}
	for id in fase.composicao:
		var liberacao: float = float(fase.tempo_liberacao.get(id, 0.0))
		if Corrida.ciclo > 0:
			liberacao *= 0.4
		if tempo >= liberacao:
			pesos[id] = float(fase.composicao[id])
	if pesos.is_empty():
		pesos["comum"] = 1.0
	if dificuldade.sufoco and pesos.has("comum") and pesos.size() > 1:
		pesos["comum"] = float(pesos["comum"]) * dificuldade.do_ato("comuns")
	return pesos


func gerar_um(posicao: Variant = null) -> Inimigo:
	if gerenciador.quantidade_viva() >= _limite_atual() or not gerenciador.pode_gerar():
		# Lotado: recicla um vagante bem longe para abrir vaga perto da ação.
		if not _abrir_vaga():
			return null
	var id: String = FuncoesAuxiliares.escolher_ponderado(tipos_liberados(), _rng)
	var dados := BancoDeDados.inimigo(StringName(id))
	if dados == null:
		return null
	var ponto: Variant = posicao if posicao != null else ponto_de_surgimento()
	if ponto == null:
		return null
	var elite := _rng.randf() < _chance_de_elite()
	return gerenciador.gerar(dados, ponto, elite, dificuldade.mult_vida(), dificuldade.mult_dano())


## Horda: um grupo grande vindo de uma direção só.
func gerar_horda(tamanho := 1.0) -> void:
	var base_da_horda := 8.0 + tempo / 45.0 + ciclo_de_onda + Corrida.ciclo * 4
	var quantidade := maxi(int(round(base_da_horda * tamanho * Corrida.dificuldade().mult_quantidade)), 4)
	# A horda não passa da lotação (recicla vagantes distantes se precisar).
	quantidade = mini(quantidade, maxi(_limite_atual() + 6 - gerenciador.contar_por_estado().x, 4))
	var angulo := _rng.randf() * TAU
	# Do segundo ato em diante, metade vem de um lado e metade do outro.
	var direcoes := int(dificuldade.do_ato("direcoes")) if dificuldade.sufoco else 1
	var elites := _chance_de_elite() * 0.5
	if dificuldade.sufoco:
		_hordas_do_sufoco += 1
		if dificuldade.ato() == 3 and _hordas_do_sufoco % 2 == 0:
			elites = ELITES_NA_HORDA_FORTE
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "UMA HORDA ESTÁ CHEGANDO!", {})
	Eventos.horda_iniciada.emit()
	Audio.tocar("zumbi_gemido", 0.0, 0.0, 0.8)
	for i in quantidade:
		var lado := angulo + (i % direcoes) * PI * 0.7
		var direcao := Vector3(cos(lado), 0, sin(lado))
		var base := jogador.global_position + direcao * _rng.randf_range(RAIO_MIN, RAIO_MAX)
		base += direcao.cross(Vector3.UP) * _rng.randf_range(-8.0, 8.0)
		var ponto: Variant = _validar_ponto(base)
		if ponto == null:
			ponto = ponto_de_surgimento()
		if ponto == null:
			continue
		if gerenciador.quantidade_viva() >= _limite_atual() + 6 or not gerenciador.pode_gerar():
			if not _abrir_vaga():
				break
		var id: String = FuncoesAuxiliares.escolher_ponderado(tipos_liberados(), _rng)
		var dados := BancoDeDados.inimigo(StringName(id))
		if gerenciador.gerar(dados, ponto, _rng.randf() < elites, dificuldade.mult_vida(), dificuldade.mult_dano()):
			surgidos_por_ciclo[ciclo_de_onda] += 1


func _abrir_vaga() -> bool:
	if gerenciador.reciclar_vagante_distante(DISTANCIA_MINIMA_VAGANTE + 20.0):
		return true
	return dificuldade.ato() >= 2 and gerenciador.trocar_comum_distante(DISTANCIA_DA_TROCA)


## Os primeiros vagantes já estão no lugar, ocupados com alguma coisa.
func _popular_situacoes(maximo: int) -> int:
	var postos := 0
	for s: Array in situacoes:
		if postos >= maximo or gerenciador.quantidade_viva() >= _limite_atual() or not gerenciador.pode_gerar():
			break
		if FuncoesAuxiliares.distancia_horizontal(s[0], jogador.global_position) < DISTANCIA_SEGURA:
			continue
		var inimigo := gerenciador.gerar(BancoDeDados.inimigo(&"comum"), (s[0] as Vector3) + Vector3(0, 0.15, 0), false, dificuldade.mult_vida(), dificuldade.mult_dano())
		if inimigo and inimigo.ia:
			inimigo.ia.ficar_em(s[0], deg_to_rad(s[1]), s[2])
			postos += 1
	return postos


## Vagante: surge num ponto espalhado do bairro e fica zanzando por ali.
func gerar_vagante() -> Inimigo:
	if gerenciador.quantidade_viva() >= _limite_atual() or not gerenciador.pode_gerar():
		return null
	var ponto: Variant = ponto_para_vagante()
	if ponto == null:
		return null
	var id: String = FuncoesAuxiliares.escolher_ponderado(tipos_liberados(), _rng)
	var dados := BancoDeDados.inimigo(StringName(id))
	if dados == null:
		return null
	var inimigo := gerenciador.gerar(dados, ponto, _rng.randf() < _chance_de_elite(), dificuldade.mult_vida(), dificuldade.mult_dano())
	if inimigo and inimigo.ia:
		inimigo.ia.vagar_em(ponto)
	return inimigo


## Ponto aleatório válido para surgir (ou null): no anel em volta do jogador, de preferência
## fora da visão da câmera (atrás ou dos lados), para ninguém "brotar" na frente.
func ponto_de_surgimento() -> Variant:
	if jogador == null:
		return null
	var camera := jogador.get_viewport().get_camera_3d() if jogador.is_inside_tree() else null
	var frente := Vector3.ZERO
	if camera:
		frente = FuncoesAuxiliares.achatar(-camera.global_basis.z).normalized()
	var reserva: Variant = null
	for tentativa in 12:
		var base := FuncoesAuxiliares.ponto_em_anel(jogador.global_position, RAIO_MIN, RAIO_MAX)
		var ponto: Variant = _validar_ponto(base)
		if ponto == null:
			continue
		var direcao := FuncoesAuxiliares.achatar((ponto as Vector3) - jogador.global_position).normalized()
		if frente == Vector3.ZERO or direcao.dot(frente) < 0.35:
			return ponto
		if reserva == null:
			reserva = ponto
	return reserva


## Ponto espalhado pelo bairro para um vagante: longe do jogador e de outros zumbis.
func ponto_para_vagante() -> Variant:
	if jogador == null:
		return null
	var area := limites.grow(-6.0)
	for tentativa in 14:
		var base := Vector3(_rng.randf_range(area.position.x, area.end.x), 0.0, _rng.randf_range(area.position.y, area.end.y))
		if FuncoesAuxiliares.distancia_horizontal(base, jogador.global_position) < DISTANCIA_MINIMA_VAGANTE:
			continue
		var ponto: Variant = _validar_ponto(base)
		if ponto == null:
			continue
		if not gerenciador.alvos_no_raio(ponto, ESPACO_ENTRE_VAGANTES, 6.0).is_empty():
			continue
		return ponto
	return null


func _validar_ponto(base: Vector3) -> Variant:
	base.x = clampf(base.x, limites.position.x + 3.0, limites.end.x - 3.0)
	base.z = clampf(base.z, limites.position.y + 3.0, limites.end.y - 3.0)
	var ponto := base
	if gerenciador.navegacao_pronta():
		ponto = gerenciador.ponto_navegavel(base)
		if FuncoesAuxiliares.distancia_horizontal(ponto, base) > 4.0:
			return null
	else:
		var chao: Variant = _chao_em(base)
		if chao == null:
			return null
		ponto = chao
	if FuncoesAuxiliares.distancia_horizontal(ponto, jogador.global_position) < DISTANCIA_SEGURA:
		return null
	return ponto + Vector3(0, 0.25, 0)


func _chao_em(ponto: Vector3) -> Variant:
	if _espaco == null:
		_espaco = gerenciador.get_world_3d().direct_space_state
	var consulta := PhysicsRayQueryParameters3D.create(ponto + Vector3(0, 30, 0), ponto - Vector3(0, 30, 0), Constantes.CAMADA_MUNDO)
	var resultado := _espaco.intersect_ray(consulta)
	if resultado.is_empty():
		return null
	return resultado["position"]
