class_name GerenciadorDeInimigos
extends Node3D
## Gerencia todos os zumbis da fase: pool de instâncias (sem criar/destruir durante o jogo),
## grade espacial para consultas rápidas ("quem está no raio da manobra?"), separação entre
## zumbis (sem física entre eles), caminhos pela malha de navegação, reposicionamento de
## zumbis que ficaram muito longe e pool de projéteis.

const TAMANHO_CELULA := 3.0
## Zumbi que ficou longe demais do jogador reaparece espalhado em outro canto (vagando).
const DISTANCIA_REPOSICIONAR := 95.0

## 93% do cruzeiro do skate sem melhoria nenhuma.
const TETO_DA_PRESSA := ControladorDoSkate.VELOCIDADE_MAXIMA * ControladorDoSkate.FATOR_CRUZEIRO * 0.93

## Pressa do Sufoco (SistemaDeDificuldade.mult_velocidade).
var mult_velocidade := 1.0
var vozes := VozesDaHorda.new()
var _cena_zumbi: PackedScene
var _cena_projetil: PackedScene
var jogador: Jogador
var ativos: Array[Inimigo] = []
var limite := 110
## Função que devolve um ponto de surgimento válido (definida pelo SistemaDeOndas).
var gerador_de_pontos: Callable
## Ponto espalhado pelo bairro, longe do jogador, para zumbis vagantes (SistemaDeOndas).
var gerador_de_pontos_vagantes: Callable

var _pool: Dictionary = {}
var _projeteis_livres: Array[ProjetilInimigo] = []
var _projeteis_ativos: Array[ProjetilInimigo] = []
var _grade: Dictionary = {}
var _tempo_reposicionar := 0.0
var _mapa: RID


func _ready() -> void:
	add_child(vozes)
	add_to_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	limite = BancoDeDados.balanceamento().max_inimigos
	_mapa = get_world_3d().navigation_map


func definir_jogador(novo: Jogador) -> void:
	jogador = novo


# --- Surgimento ---------------------------------------------------------------------------
func pode_gerar() -> bool:
	return ativos.size() < limite


func gerar(dados: DadosDoInimigo, posicao: Vector3, elite: bool = false, mult_vida: float = 1.0,
		mult_dano: float = 1.0) -> Inimigo:
	if dados == null:
		return null
	var inimigo := _obter_do_pool(dados.id)
	if inimigo.get_parent() == null:
		add_child(inimigo)
	inimigo.gerenciador = self
	inimigo.ativar(dados, posicao, elite, mult_vida, mult_dano)
	ativos.append(inimigo)
	EfeitosVisuais.poeira(posicao, 5)
	return inimigo


func _obter_do_pool(id: StringName) -> Inimigo:
	var lista: Array = _pool.get(id, [])
	if not lista.is_empty():
		return lista.pop_back()
	var inimigo := _nova_instancia()
	inimigo.name = "Zumbi_%s_%d" % [id, randi() % 100000]
	return inimigo


## Instancia a cena reutilizável do zumbi (cenas/inimigos/zumbi.tscn).
func _nova_instancia() -> Inimigo:
	if _cena_zumbi == null:
		_cena_zumbi = load(Constantes.CENA_ZUMBI)
	return _cena_zumbi.instantiate() as Inimigo


## Pré-cria instâncias para evitar engasgos no meio da partida.
func preaquecer(dados: DadosDoInimigo, quantidade: int) -> void:
	if dados == null:
		return
	AparenciaDeZumbis.preaquecer(dados)
	var lista: Array = _pool.get(dados.id, [])
	for i in quantidade:
		var inimigo := _nova_instancia()
		add_child(inimigo)
		inimigo.ativar(dados, Vector3(0, -500 - i, 0), false, 1.0, 1.0)
		inimigo.desativar()
		lista.append(inimigo)
	_pool[dados.id] = lista


func devolver(inimigo: Inimigo) -> void:
	if not is_instance_valid(inimigo):
		return
	ativos.erase(inimigo)
	if not inimigo.ativo and not inimigo.visible:
		return
	inimigo.desativar()
	inimigo.global_position = Vector3(0, -500, 0)
	var lista: Array = _pool.get(inimigo.dados.id, [])
	if not lista.has(inimigo):
		lista.append(inimigo)
	_pool[inimigo.dados.id] = lista


## Mata todos os zumbis (fim da fase / chefe derrotado), sem recompensas.
func limpar_todos(com_efeito: bool = true) -> void:
	for inimigo in ativos.duplicate():
		if com_efeito and inimigo.esta_vivo():
			EfeitosVisuais.sangue(inimigo.global_position + Vector3(0, 1, 0), 0.8)
		devolver(inimigo)
	for projetil in _projeteis_ativos.duplicate():
		devolver_projetil(projetil)


## Velocidade de quem persegue, com a pressa do Sufoco: nunca passa do skate em cruzeiro.
func no_ritmo(velocidade: float) -> float:
	return velocidade if mult_velocidade <= 1.0 else maxf(minf(velocidade * mult_velocidade, TETO_DA_PRESSA), velocidade)


func quantidade_viva() -> int:
	var total := 0
	for inimigo in ativos:
		if inimigo.esta_vivo():
			total += 1
	return total


# --- Atualização --------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	_reconstruir_grade()
	_tempo_reposicionar -= delta
	if _tempo_reposicionar <= 0.0:
		_tempo_reposicionar = 1.0
		_reposicionar_distantes()


func _celula(posicao: Vector3) -> Vector2i:
	return Vector2i(floori(posicao.x / TAMANHO_CELULA), floori(posicao.z / TAMANHO_CELULA))


func _reconstruir_grade() -> void:
	_grade.clear()
	for inimigo in ativos:
		if not inimigo.esta_vivo():
			continue
		var c := _celula(inimigo.global_position)
		if _grade.has(c):
			_grade[c].append(inimigo)
		else:
			_grade[c] = [inimigo]


func _reposicionar_distantes() -> void:
	if jogador == null or not gerador_de_pontos.is_valid():
		return
	for inimigo in ativos:
		if not inimigo.esta_vivo():
			continue
		if FuncoesAuxiliares.distancia_horizontal(inimigo.global_position, jogador.global_position) > DISTANCIA_REPOSICIONAR:
			var vagante := gerador_de_pontos_vagantes.is_valid()
			var ponto: Variant = gerador_de_pontos_vagantes.call() if vagante else gerador_de_pontos.call()
			if ponto is Vector3:
				inimigo.global_position = ponto
				inimigo.velocity = Vector3.ZERO
				if vagante and inimigo.ia:
					inimigo.ia.vagar_em(ponto)


## Acorda os zumbis vagantes num raio (um deles viu o jogador e chamou o grupo).
func alertar_proximos(centro: Vector3, raio: float) -> void:
	for alvo in alvos_no_raio(centro, raio, 6.0):
		var inimigo := alvo as Inimigo
		if inimigo and inimigo.ia and inimigo.ia.esta_vagando():
			inimigo.ia.alertar()


## Quantos vivos estão perseguindo (ou atacando) e quantos estão vagando pelo bairro.
func contar_por_estado() -> Vector2i:
	var perseguindo := 0
	var vagando := 0
	for inimigo in ativos:
		if not inimigo.esta_vivo():
			continue
		if inimigo.ia and inimigo.ia.esta_vagando():
			vagando += 1
		else:
			perseguindo += 1
	return Vector2i(perseguindo, vagando)


## Devolve ao pool o vagante mais distante do jogador (abre vaga para quem está perto).
func reciclar_vagante_distante(distancia_minima: float) -> bool:
	if jogador == null:
		return false
	var escolhido: Inimigo = null
	var maior := distancia_minima
	for inimigo in ativos:
		if not inimigo.esta_vivo() or inimigo.ia == null or not inimigo.ia.esta_vagando():
			continue
		var d := FuncoesAuxiliares.distancia_horizontal(inimigo.global_position, jogador.global_position)
		if d > maior:
			maior = d
			escolhido = inimigo
	if escolhido == null:
		return false
	devolver(escolhido)
	return true


## Lotação cheia no Sufoco: o comum mais longe do jogador sai para entrar alguém mais forte.
func trocar_comum_distante(distancia_minima: float) -> bool:
	if jogador == null:
		return false
	var escolhido: Inimigo = null
	var maior := distancia_minima
	for inimigo in ativos:
		if inimigo.esta_vivo() and inimigo.dados.id == &"comum" and not inimigo.elite:
			var d := FuncoesAuxiliares.distancia_horizontal(inimigo.global_position, jogador.global_position)
			if d > maior:
				maior = d
				escolhido = inimigo
	if escolhido == null:
		return false
	devolver(escolhido)
	return true


## Vetor de separação: afasta o zumbi dos vizinhos e do jogador (evita amontoados).
func separacao(inimigo: Inimigo) -> Vector3:
	var resultado := Vector3.ZERO
	var posicao := inimigo.global_position
	var c := _celula(posicao)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var lista: Array = _grade.get(Vector2i(c.x + dx, c.y + dz), [])
			for outro in lista:
				if outro == inimigo:
					continue
				var diferenca: Vector3 = posicao - outro.global_position
				diferenca.y = 0.0
				var minimo: float = (inimigo.raio_de_acerto() + outro.raio_de_acerto()) * 1.15
				var distancia := diferenca.length()
				if distancia < minimo and distancia > 0.001:
					resultado += diferenca / distancia * (minimo - distancia) * 6.0
				elif distancia <= 0.001:
					resultado += Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
	if jogador:
		var ao_jogador := posicao - jogador.global_position
		ao_jogador.y = 0.0
		var d := ao_jogador.length()
		var minimo := inimigo.raio_de_acerto() + 0.45
		if d < minimo and d > 0.001:
			resultado += ao_jogador / d * (minimo - d) * 8.0
	return resultado.limit_length(4.0)


# --- Consultas espaciais ------------------------------------------------------------------
## Todos os alvos (zumbis vivos e chefes) com centro a até `raio` (mais o raio do alvo).
func alvos_no_raio(centro: Vector3, raio: float, alcance_vertical: float = 4.0) -> Array:
	var resultado: Array = []
	var c_min := _celula(centro - Vector3(raio + 1.5, 0, raio + 1.5))
	var c_max := _celula(centro + Vector3(raio + 1.5, 0, raio + 1.5))
	for x in range(c_min.x, c_max.x + 1):
		for z in range(c_min.y, c_max.y + 1):
			var lista: Array = _grade.get(Vector2i(x, z), [])
			for inimigo in lista:
				if not inimigo.esta_vivo():
					continue
				var limite_raio: float = raio + inimigo.raio_de_acerto()
				if FuncoesAuxiliares.distancia_horizontal_quadrada(inimigo.global_position, centro) > limite_raio * limite_raio:
					continue
				if absf(inimigo.global_position.y - centro.y) > alcance_vertical:
					continue
				resultado.append(inimigo)
	for chefe in get_tree().get_nodes_in_group(Constantes.GRUPO_CHEFES):
		if not chefe.has_method("esta_vivo") or not chefe.esta_vivo():
			continue
		var limite_chefe: float = raio + chefe.raio_de_acerto()
		if FuncoesAuxiliares.distancia_horizontal(chefe.global_position, centro) <= limite_chefe \
				and absf(chefe.global_position.y - centro.y) <= alcance_vertical + 2.0:
			resultado.append(chefe)
	return resultado


func alvo_mais_proximo(centro: Vector3, raio: float, ignorar: Array = []) -> Node3D:
	var melhor: Node3D = null
	var menor := INF
	for alvo in alvos_no_raio(centro, raio, 5.0):
		if alvo in ignorar:
			continue
		var d := centro.distance_squared_to(alvo.global_position)
		if d < menor:
			menor = d
			melhor = alvo
	return melhor


# --- Navegação ----------------------------------------------------------------------------
func calcular_caminho(de: Vector3, ate: Vector3) -> PackedVector3Array:
	if not _mapa.is_valid() or NavigationServer3D.map_get_iteration_id(_mapa) == 0:
		return PackedVector3Array()
	return NavigationServer3D.map_get_path(_mapa, de, ate, true)


func ponto_navegavel(ponto: Vector3) -> Vector3:
	if not _mapa.is_valid() or NavigationServer3D.map_get_iteration_id(_mapa) == 0:
		return ponto
	return NavigationServer3D.map_get_closest_point(_mapa, ponto)


func navegacao_pronta() -> bool:
	return _mapa.is_valid() and NavigationServer3D.map_get_iteration_id(_mapa) > 0


# --- Projéteis --------------------------------------------------------------------------------
func disparar_projetil(origem: Vector3, direcao: Vector3, velocidade: float, dano: float, alcance: float,
		cor: Color, gravidade: float = 2.0, raio_impacto: float = 0.0, tamanho: float = 1.0) -> ProjetilInimigo:
	var projetil: ProjetilInimigo
	if _projeteis_livres.is_empty():
		if _cena_projetil == null:
			_cena_projetil = load(Constantes.CENA_PROJETIL)
		projetil = _cena_projetil.instantiate() as ProjetilInimigo
		projetil.gerenciador = self
		add_child(projetil)
	else:
		projetil = _projeteis_livres.pop_back()
	_projeteis_ativos.append(projetil)
	projetil.disparar(origem, direcao, velocidade, dano, alcance, cor, gravidade, raio_impacto, tamanho)
	return projetil


func limpar_projeteis() -> void:
	for projetil in _projeteis_ativos.duplicate():
		devolver_projetil(projetil)


func devolver_projetil(projetil: ProjetilInimigo) -> void:
	projetil.desativar()
	_projeteis_ativos.erase(projetil)
	if not _projeteis_livres.has(projetil):
		_projeteis_livres.append(projetil)
