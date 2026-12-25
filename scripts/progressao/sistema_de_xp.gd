class_name SistemaDeXP
extends Node
## Experiência da corrida. XP vem das "gemas" deixadas pelos zumbis (SistemaDeRecompensas).
## Ao subir de nível, uma explosão limpa a área e logo depois o jogo pausa e oferece melhorias
## (SistemaDeMelhorias). Vários níveis de uma vez: no máximo duas telas; o resto vira melhoria automática.
## Na pista bônus ninguém sobe de nível.

## Entre a explosão e as cartas (o skatista fica protegido).
const ATRASO_DAS_CARTAS := 0.4
## No máximo uma explosão a cada tanto (s): ela solta gemas, que dão nível, que explodia de novo.
const FOLGA_DA_EXPLOSAO := 3.0
## Quem morre na hora com a explosão (elites não).
const MORREM_NA_EXPLOSAO: Array[StringName] = [&"comum", &"corredor"]

var nivel := 1
var xp := 0.0
var jogador: Jogador
var _melhorias: SistemaDeMelhorias
var _recarga_da_explosao := 0.0
var _segurando := false
var _guardada := 0.0


func _ready() -> void:
	add_to_group(Constantes.GRUPO_XP)
	nivel = max(Corrida.nivel, 1)
	xp = Corrida.xp
	_emitir.call_deferred()


func configurar(novo_jogador: Jogador, melhorias: SistemaDeMelhorias) -> void:
	jogador = novo_jogador
	_melhorias = melhorias


func _physics_process(delta: float) -> void:
	_recarga_da_explosao = maxf(_recarga_da_explosao - delta, 0.0)


func necessaria() -> float:
	return SistemaDeNiveis.xp_necessaria(nivel)


## No tutorial a XP fica guardada: carta de melhoria no meio da explicação só atrapalha.
func segurar(sim: bool) -> void:
	_segurando = sim
	if not sim:
		var guardada := _guardada
		_guardada = 0.0
		adicionar(guardada)


func adicionar(quantidade: float) -> void:
	if quantidade <= 0.0 or Corrida.em_bonus():
		return
	if _segurando:
		_guardada += quantidade
		return
	var mult := (jogador.atributos.mult_xp if jogador else 1.0) * _da_fase()
	xp += quantidade * mult
	var subiu := 0
	while xp >= necessaria():
		xp -= necessaria()
		nivel += 1
		subiu += 1
	Corrida.nivel = nivel
	Corrida.xp = xp
	_emitir()
	if subiu > 0:
		Eventos.subiu_de_nivel.emit(nivel)
		Audio.tocar("nivel_acima")
		if jogador:
			jogador.recalcular_atributos()
			if _recarga_da_explosao <= 0.0:
				_recarga_da_explosao = FOLGA_DA_EXPLOSAO
				explodir()
			elif jogador.pode_agir():
				jogador.esquivar(ATRASO_DAS_CARTAS + 0.4)  # sem explosão, mas protegido até as cartas
			EfeitosVisuais.texto_flutuante(jogador.global_position + Vector3(0, 1.0, 0), "NÍVEL %d!" % nivel, Constantes.COR_TOXICO, 48)
		if _melhorias:
			_melhorias.solicitar_niveis(subiu, ATRASO_DAS_CARTAS)


## Explosão de nível: mata comuns e corredores, empurra o resto e cura um pouco. O chefe só sente
## um dano pequeno, que nunca o derruba.
func explodir() -> void:
	if not jogador.pode_agir():
		return
	var bal := BancoDeDados.balanceamento()
	var centro := jogador.global_position
	var raio := bal.raio_da_explosao_de_nivel
	if jogador.marcos.tem("licao_de_rua"):
		raio = 10.0
		jogador.marcos.usou("licao_de_rua")
	jogador.esquivar(ATRASO_DAS_CARTAS + 0.4)
	jogador.curar(jogador.atributos.vida_maxima * bal.cura_da_explosao_de_nivel)
	var info := {"tipo": "nivel", "repulsao": 13.0, "atordoamento": 0.6, "origem": centro, "cor": Constantes.COR_TOXICO, "forca": 0.6}
	var dano := bal.dano_da_explosao_de_nivel * jogador.atributos.mult_dano
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	for alvo in (gerenciador.alvos_no_raio(centro, raio, 5.0) if gerenciador else []):
		if alvo is Chefe:
			continue
		var morre: bool = alvo is Inimigo and not alvo.elite and alvo.dados.id in MORREM_NA_EXPLOSAO
		SistemaDeDano.aplicar(alvo, maxf(dano, alvo.vida + 1.0) if morre else dano, info.duplicate())
	for chefe in get_tree().get_nodes_in_group(Constantes.GRUPO_CHEFES):
		if chefe is Chefe and chefe.esta_vivo() and FuncoesAuxiliares.distancia_horizontal(chefe.global_position, centro) < raio + chefe.raio_de_acerto():
			SistemaDeDano.aplicar(chefe, minf(chefe.vida_maxima * 0.01, chefe.vida - 1.0), info.duplicate())
	EfeitosVisuais.explosao(centro, raio * 0.6, Constantes.COR_TOXICO)
	EfeitosVisuais.onda_de_impacto(centro, raio, Constantes.COR_TOXICO, 0.45, 2.4)
	EfeitosVisuais.luz_rapida(centro + Vector3(0, 1.5, 0), Constantes.COR_TOXICO, raio * 1.6, 0.4)
	Eventos.tremer_camera.emit(0.4)
	Audio.tocar("explosao", -5.0, 0.0, 0.8)


func _emitir() -> void:
	Eventos.xp_alterada.emit(xp, necessaria(), nivel)


func _da_fase() -> float:
	var fase := Corrida.dados_da_fase()
	return fase.mult_xp if fase else 1.0
