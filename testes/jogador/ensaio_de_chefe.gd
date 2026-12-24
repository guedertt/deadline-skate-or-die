class_name EnsaioDeChefe
extends RefCounted
## Para cada ataque de chefe: põe o skatista PARADO no pior ponto do aviso, vê quando ele apanha e
## procura uma derrapada que o tire ileso (depois dela ele só segue andando para o mesmo lado).
## O chefe usado é o maior que tem aquele ataque; os do lugar valem para qualquer chefe.

const DIRECOES := ["mover_direita", "mover_esquerda", "mover_tras", "mover_frente"]
## Quanto antes do golpe a derrapada sai (s).
const ANTECEDENCIAS := [0.1, 0.18, 0.3, 0.45, 0.7]
## Ninguém reage antes disto depois que o ataque começa.
const REACAO := 0.25
const VEZES := 12

var pista: PistaDeEnsaio
var _apanhou := -1.0
var _relogio := 0.0


func _init(nova_pista: PistaDeEnsaio) -> void:
	pista = nova_pista
	pista.jogador.ferido.connect(func(_d): _apanhou = _relogio if _apanhou < 0.0 else _apanhou)


static func maior_chefe_com(ataque: String) -> DadosDoChefe:
	var melhor: DadosDoChefe = null
	for c: DadosDoChefe in BancoDeDados.chefes():
		if (ataque in c.golpes() or ataque in AtaquesDeChefes.ATAQUE_DO_LUGAR.values()) \
				and (melhor == null or c.raio_colisao > melhor.raio_colisao):
			melhor = c
	return melhor


static func _distancia(ataque: String, d: DadosDoChefe) -> float:
	match ataque:
		"pancada": return d.raio_colisao + (2.2 + d.escala * 0.55) * 0.6
		"giro_cutelo", "varrida": return d.raio_colisao + 1.2
		"investida", "vomito_em_leque": return d.raio_colisao + 4.0
		"onda_circular", "pancada_em_linha", "pizza_giratoria", "poca_toxica", "invocar": return d.raio_colisao + 5.0
	return d.raio_colisao + 7.0


## Roda o ataque uma vez. `derrapadas`: [[momento, ação de direção], ...]. Devolve o instante em que
## o skatista apanhou, ou −1 se saiu ileso.
func rodar(ataque: String, dados: DadosDoChefe, fase2: bool, derrapadas: Array, pular_em := -1.0, andar := "", embalo := INF) -> float:
	pista.colocar(Vector3.ZERO, 0.0 if embalo == INF else embalo, 0.0 if embalo == INF else 8.0)
	pista.gerenciador.pode = false
	pista.gerenciador.pontos_no_jogador = 1 if ataque == "desabamento" else 0
	var chefe := Chefe.new()
	chefe.configurar(dados, pista.jogador, 1.0, 0.1)
	chefe.position = Vector3(0, 0.05, _distancia(ataque, dados))
	pista.add_child(chefe)
	chefe.rig.raiz.position.y = 0.0
	chefe.invulneravel = false
	chefe.fase2 = fase2
	chefe.rumo = PI
	await pista.passos(2)
	chefe.estado = Chefe.Estado.ATACANDO
	chefe.ataque_atual = AtaquesDeChefes.criar(ataque, chefe)
	chefe.ataque_atual.iniciar()
	_apanhou = -1.0
	_relogio = 0.0
	var proxima := 0
	var folga := 0.0
	var no_ollie := 0
	while _relogio < 9.0 and _apanhou < 0.0 and folga < 0.3:
		if andar != "" and _relogio >= REACAO:
			Input.action_press(andar)
		# Quem escapa pulando pula de novo sempre que pousa.
		if pular_em >= 0.0 and _relogio >= pular_em and not pista.jogador.esta_no_ar():
			no_ollie += 1
			if no_ollie % 8 < 4:
				Input.action_press("pular")
			else:
				Input.action_release("pular")
		if proxima < derrapadas.size() and _relogio >= float(derrapadas[proxima][0]):
			PistaDeEnsaio.soltar_teclas()
			Input.action_press(derrapadas[proxima][1])
			Input.action_press("derrapar")
			proxima += 1
		elif proxima > 0:
			Input.action_release("derrapar")
		await pista.passos(1)
		_relogio += 1.0 / 60.0
		# Terminou: o que ficou no ar ou no chão ainda conta por um instante, o chefe não.
		if chefe.estado != Chefe.Estado.ATACANDO:
			chefe.set_physics_process(false)
			folga += 1.0 / 60.0
	var resultado := _apanhou
	PistaDeEnsaio.soltar_teclas()
	chefe.queue_free()
	for zona in pista.get_tree().get_nodes_in_group(Constantes.GRUPO_PERIGOS):
		zona.queue_free()
	for projetil in pista.gerenciador._projeteis_ativos.duplicate():
		pista.gerenciador.devolver_projetil(projetil)
	await pista.passos(2)
	return resultado


## Procura até `maximo` derrapadas (uma por carga) que evitem tudo. Devolve
## {acerta: apanhou parado?, saida: [] ou a lista de derrapadas, tentativas}.
## Sem gastar carga: sai andando para um lado, ou dá um ollie quando o golpe chega. Devolve o plano que deu certo ("" = nenhum).
func sem_derrapar(ataque: String, dados: DadosDoChefe, fase2: bool, momento: float) -> String:
	for antes: float in [0.12, 0.25, 0.4]:
		if momento - antes >= REACAO and await rodar(ataque, dados, fase2, [], momento - antes) < 0.0:
			return "ollie"
	for direcao: String in DIRECOES:
		if await rodar(ataque, dados, fase2, [], -1.0, direcao) < 0.0:
			return "andar"
	# De skate, em cruzeiro (8 m/s), passando pelo pior ponto na hora em que o golpe começa.
	for k in 8:
		if await rodar(ataque, dados, fase2, [], -1.0, "mover_frente", TAU * k / 8.0) < 0.0:
			return "passar andando de skate"
	# Rajada comprida: anda e pula na hora do primeiro golpe.
	for direcao: String in DIRECOES:
		for antes: float in [0.12, 0.3]:
			if await rodar(ataque, dados, fase2, [], momento - antes, direcao) < 0.0:
				return "andar e ollie"
	return ""


func procurar(ataque: String, fase2: bool, maximo: int) -> Dictionary:
	var dados := maior_chefe_com(ataque)
	var parado: float = await rodar(ataque, dados, fase2, [])
	if parado < 0.0:
		return {"acerta": false, "saida": [], "tentativas": 1, "momento": -1.0}
	var tentativas := 1
	# Cada entrada: [derrapadas feitas, momento em que apanhou mesmo assim].
	var fila := [[[], parado]]
	while not fila.is_empty():
		var atual: Array = fila.pop_front()
		var feitas: Array = atual[0]
		var melhores := []
		for antes: float in ANTECEDENCIAS:
			var momento := float(atual[1]) - antes
			var livre := REACAO if feitas.is_empty() else float(feitas[-1][0]) + 0.3
			if momento < livre:
				continue
			for direcao: String in DIRECOES:
				var plano := feitas + [[momento, direcao]]
				var apanhou: float = await rodar(ataque, dados, fase2, plano)
				tentativas += 1
				if apanhou < 0.0:
					return {"acerta": true, "saida": plano, "tentativas": tentativas, "momento": parado}
				melhores.append([plano, apanhou])
		if feitas.size() + 1 < maximo:
			# Segue só de onde mais aguentou.
			melhores.sort_custom(func(a, b): return a[1] > b[1])
			fila.append_array(melhores.slice(0, 2))
	return {"acerta": true, "saida": [], "tentativas": tentativas, "momento": parado}
