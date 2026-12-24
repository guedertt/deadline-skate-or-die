class_name PartidaSimulada
extends Node
## Robô que joga uma fase de verdade (cena real, zumbis reais) para medir ritmo: nível por
## minuto, abates, dano que levaria e segundos para derrubar o chefe. Joga mediano: anda até o
## grupo mais perto, encaixa um combo curto, respira e repete. Não morre: o dano só é somado.
## Usado por ferramentas/qa/tabela_de_forca.gd e pelos testes.

signal terminou(medidas: Dictionary)

## Combo do robô: Fácil → Média → Média → Difícil (só entra quem o jogador médio encaixa).
const COMBO := ["shove_it", "kickflip", "heelflip", "varial_kickflip"]
const INTERVALO := 0.95
const RESPIRO := 2.4

var jogo: GerenciadorDeFases
var indice_fase := 0
var nivel_inicial := 1
var politica := "media"
var limite := 600.0
var com_chefe := false
var medidas := {"nivel_em": {}, "abates": 0, "dano": 0.0, "golpes": 0, "escolhas": [], "vivos": [], "dano_por_minuto": []}
var _passo := 0
var _espera := 1.0
var _parado := 0.0
var _ultima := Vector3.ZERO
var _chefe_desde := -1.0
var _amostra := 0.0
var _rng := RandomNumberGenerator.new()
var _fim := false


func iniciar(indice: int, melhorias: Dictionary = {}, nivel := 1, personagem := "bode", ciclo := 0) -> void:
	indice_fase = indice
	nivel_inicial = nivel
	_rng.seed = 7 + indice
	Corrida.nova_corrida(personagem)
	Corrida.ciclo = ciclo
	Corrida.indice_fase = indice
	Corrida.nivel = nivel
	Corrida.melhorias = melhorias.duplicate()
	jogo = (load(Constantes.CENA_JOGO) as PackedScene).instantiate() as GerenciadorDeFases
	add_child(jogo)
	process_mode = Node.PROCESS_MODE_ALWAYS
	Eventos.inimigo_morto.connect(_ao_matar)


## Joga uma fase que já está aberta (jornada de QA).
func assumir(fase_aberta: GerenciadorDeFases) -> void:
	jogo = fase_aberta
	process_mode = Node.PROCESS_MODE_ALWAYS


func _exit_tree() -> void:
	Input.action_release("mover_frente")
	if Eventos.inimigo_morto.is_connected(_ao_matar):
		Eventos.inimigo_morto.disconnect(_ao_matar)


func _ao_matar(_p: Vector3, _d: DadosDoInimigo, _e: bool) -> void:
	medidas["abates"] += 1


func _physics_process(delta: float) -> void:
	if _fim or jogo == null or jogo.jogador == null:
		return
	if jogo.melhorias.aberta:
		_escolher()
		return
	# Manobra nova no respiro: a tela espera alguém dispensar.
	var fitas := jogo.get_node_or_null("FitasNovas") as FitasNovas
	if fitas and fitas.mostrando != "":
		fitas.pular_todas()
		return
	if get_tree().paused:
		return
	var j := jogo.jogador
	# O dano é contado e devolvido (o robô não morre).
	if j.vida < j.atributos.vida_maxima:
		medidas["dano"] += j.atributos.vida_maxima - j.vida
		medidas["golpes"] += 1
		j.vida = j.atributos.vida_maxima
	_marcar_nivel()
	_andar(j, delta)
	_espera -= delta
	if _espera <= 0.0:
		_manobrar(j)
	_amostra -= delta
	if _amostra <= 0.0:
		_amostra = 5.0
		(medidas["vivos"] as Array).append(jogo.inimigos.quantidade_viva())
		var minuto := int(jogo.tempo / 60.0)
		var por_minuto: Array = medidas["dano_por_minuto"]
		while por_minuto.size() <= minuto:
			por_minuto.append(0)
		por_minuto[minuto] = int(medidas["dano"]) - int(_dano_ate(minuto))
	if com_chefe:
		_acompanhar_chefe()
	if jogo.tempo >= limite:
		_encerrar()


func _dano_ate(minuto: int) -> float:
	var soma := 0.0
	for i in minuto:
		soma += float(medidas["dano_por_minuto"][i])
	return soma


func _marcar_nivel() -> void:
	var niveis: Dictionary = medidas["nivel_em"]
	if not niveis.has(jogo.xp.nivel):
		niveis[jogo.xp.nivel] = snappedf(jogo.tempo, 0.1)


func _acompanhar_chefe() -> void:
	for c in jogo.chefes.chefes_vivos:
		if is_instance_valid(c) and not c.dados.eh_mini and not c.invulneravel and _chefe_desde < 0.0:
			_chefe_desde = jogo.tempo
	if _chefe_desde >= 0.0 and jogo.chefes.chefe_final_morto:
		medidas["segundos_do_chefe"] = jogo.tempo - _chefe_desde
		_encerrar()


func _escolher() -> void:
	var opcoes: Array = jogo.melhorias.opcoes_atuais
	if opcoes.is_empty():
		return
	var carta: DadosDaMelhoria = ReguaDeForca.escolher(opcoes, politica, _rng)
	var tela := jogo.tela_melhorias
	if tela.visible and tela._pode_escolher:
		(medidas["escolhas"] as Array).append(String(carta.id))
		tela._escolher(maxi(opcoes.find(carta), 0))


func _alvo(j: Jogador) -> Node3D:
	for c in jogo.chefes.chefes_vivos:
		if is_instance_valid(c) and c.esta_vivo():
			return c
	return jogo.inimigos.alvo_mais_proximo(j.global_position, 60.0, [])


func _andar(j: Jogador, delta: float) -> void:
	var alvo := _alvo(j)
	if alvo == null:
		Input.action_release("mover_frente")
		return
	var para := FuncoesAuxiliares.achatar(alvo.global_position - j.global_position)
	if para.length() > 1.8:
		j.rumo = lerp_angle(j.rumo, FuncoesAuxiliares.rumo_da_direcao(para), minf(delta * 5.0, 1.0))
		var v := para.normalized() * 7.5
		j.velocity.x = v.x
		j.velocity.z = v.z
	# Preso numa parede: reaparece no ponto navegável mais perto do alvo.
	if _ultima.distance_to(j.global_position) > 1.0:
		_ultima = j.global_position
		_parado = 0.0
	elif para.length() > 4.0:
		_parado += delta
		if _parado > 1.5:
			_parado = 0.0
			j.global_position = jogo.inimigos.ponto_navegavel(alvo.global_position - para.normalized() * 3.0) + Vector3(0, 0.4, 0)


func _manobrar(j: Jogador) -> void:
	var alvo := _alvo(j)
	if alvo == null or FuncoesAuxiliares.distancia_horizontal(alvo.global_position, j.global_position) > 5.0:
		_espera = 0.15
		return
	var manobra := BancoDeDados.manobra(StringName(COMBO[_passo % COMBO.size()]))
	if manobra:
		j.manobras.manobra_concluida.emit(manobra)
	_passo += 1
	_espera = INTERVALO
	if _passo % COMBO.size() == 0:
		_espera = RESPIRO


func _encerrar() -> void:
	_fim = true
	medidas["tempo"] = jogo.tempo
	medidas["nivel"] = jogo.xp.nivel
	medidas["melhorias"] = Corrida.melhorias.duplicate()
	terminou.emit(medidas)
