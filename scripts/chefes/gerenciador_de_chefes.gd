class_name GerenciadorDeChefes
extends Node
## Minichefe e chefe final da fase. Quem decide a hora é o relógio da fase (GerenciadorDeFases):
## o minichefe chega de noite e o chefe final de madrugada, quando o tempo da fase acaba.
## Derrotar o chefe abre o sufoco (até o amanhecer).

signal chefe_final_derrotado(dados: DadosDoChefe, posicao: Vector3)

const VIDA_NA_VOLTA := 0.6
## Revanche das pistas bônus: as três formas, com menos vida.
const VIDA_NA_REVANCHE := 0.6

var fase: DadosDaFase
var jogador: Jogador
var recompensas: SistemaDeRecompensas
var pontuacao: SistemaDePontuacao
var ponto_arena := Vector3.ZERO
var chefes_vivos: Array[Chefe] = []
var minichefes_gerados := 0
var chefe_final_invocado := false
var chefe_final_morto := false


func _ready() -> void:
	add_to_group(Constantes.GRUPO_GERENCIADOR_CHEFES)


func configurar(nova_fase: DadosDaFase, novo_jogador: Jogador, rec: SistemaDeRecompensas, pont: SistemaDePontuacao,
		arena: Vector3) -> void:
	fase = nova_fase
	jogador = novo_jogador
	recompensas = rec
	pontuacao = pont
	ponto_arena = arena


## Gera o minichefe da fase (o primeiro da lista dos dados), perto do jogador.
func gerar_minichefe_da_fase() -> void:
	if fase == null or fase.minichefes.is_empty():
		return
	_gerar_minichefe(StringName(fase.minichefes[0]))
	minichefes_gerados += 1


## O minichefe da fase volta no último ato do Sufoco: menos vida, já na segunda forma e sem apresentação.
func trazer_minichefe_de_volta() -> Chefe:
	if fase == null or fase.minichefes.is_empty():
		return null
	var dados := BancoDeDados.chefe(StringName(fase.minichefes[0]))
	if dados == null:
		return null
	var chefe := _criar(dados, _ponto_perto_do_jogador(15.0, 20.0))
	chefe.voltar_no_sufoco(VIDA_NA_VOLTA)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "%s VOLTOU!" % dados.nome.to_upper(), {})
	Eventos.chefe_surgiu.emit(chefe, dados)
	return chefe


func _ponto_perto_do_jogador(distancia_min: float, distancia_max: float) -> Vector3:
	var gerenciador := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS) as GerenciadorDeInimigos
	var base := jogador.global_position if jogador else ponto_arena
	for tentativa in 10:
		var ponto := FuncoesAuxiliares.ponto_em_anel(base, distancia_min, distancia_max)
		if gerenciador:
			ponto = gerenciador.ponto_navegavel(ponto)
		if FuncoesAuxiliares.distancia_horizontal(ponto, base) > distancia_min * 0.6:
			return ponto
	return ponto_arena


func _gerar_minichefe(id: StringName) -> void:
	var dados := BancoDeDados.chefe(id)
	if dados == null:
		return
	var posicao := _ponto_perto_do_jogador(13.0, 18.0)
	var chefe := _criar(dados, posicao)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "MINICHEFE: %s" % dados.nome.to_upper(), {})
	Eventos.chefe_surgiu.emit(chefe, dados)


func invocar_chefe_final() -> void:
	if chefe_final_invocado or fase == null:
		return
	chefe_final_invocado = true
	var dados := BancoDeDados.chefe(fase.chefe)
	if dados == null:
		push_error("Fase sem chefe válido: %s" % fase.chefe)
		return
	# Nasce na arena (o coração da fase); se o jogador estiver longe demais dela (mapa grande)
	# ou em cima dela, nasce perto dele.
	var posicao := ponto_arena
	if jogador:
		var distancia := FuncoesAuxiliares.distancia_horizontal(jogador.global_position, ponto_arena)
		if distancia < 10.0 or distancia > 45.0:
			posicao = _ponto_perto_do_jogador(14.0, 18.0)
	var chefe := _criar(dados, posicao)
	Eventos.chefe_surgiu.emit(chefe, dados)


## Chefe escolhido pelo id (revanche das pistas bônus): nasce como o chefe final da fase.
func invocar_chefe(id: StringName) -> void:
	var dados := BancoDeDados.chefe(id)
	if dados == null or chefe_final_invocado:
		return
	chefe_final_invocado = true
	var posicao := ponto_arena
	if jogador and FuncoesAuxiliares.distancia_horizontal(jogador.global_position, ponto_arena) < 10.0:
		posicao = _ponto_perto_do_jogador(14.0, 18.0)
	var chefe := _criar(dados, posicao, VIDA_NA_REVANCHE)
	Eventos.chefe_surgiu.emit(chefe, dados)


func _criar(dados: DadosDoChefe, posicao: Vector3, parte_da_vida := 1.0) -> Chefe:
	var chefe := (load(Constantes.CENA_CHEFE) as PackedScene).instantiate() as Chefe
	chefe.name = "Chefe_%s" % dados.id
	var mult := Corrida.multiplicador_do_ciclo()
	var d := Corrida.dificuldade()
	chefe.configurar(dados, jogador, fase.mult_vida * mult * d.mult_vida * parte_da_vida, fase.mult_dano * sqrt(mult) * d.mult_dano)
	add_child(chefe)
	chefe.global_position = posicao + Vector3(0, 0.3, 0)
	chefe.derrotado.connect(_ao_derrotar)
	chefes_vivos.append(chefe)
	return chefe


func _ao_derrotar(chefe: Chefe) -> void:
	chefes_vivos.erase(chefe)
	var dados := chefe.dados
	var posicao := chefe.global_position
	var bal := BancoDeDados.balanceamento()
	if recompensas:
		recompensas.recompensa_de_chefe(posicao, dados)
	if pontuacao:
		pontuacao.adicionar(dados.pontos if dados.pontos > 0 else (bal.pontos_minichefe if dados.eh_mini else bal.pontos_chefe), posicao + Vector3(0, 3, 0))
	if dados.eh_mini:
		Corrida.minichefes_derrotados += 1
		Salvamento.incrementar("minichefes")
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "%s DERROTADO!" % dados.nome.to_upper(), {"fixo": true})
	else:
		Corrida.chefes_derrotados += 1
		Salvamento.incrementar("chefes")
		Salvamento.incrementar_do_personagem("chefes")
		var jogador := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
		if jogador and not jogador.no_skate:
			Salvamento.incrementar_do_personagem("chefes_a_pe")
		# Na pista bônus o chefe é só a revanche: a fita dele sai da fase dele.
		if not Corrida.em_bonus():
			CaminhoDasFitas.entregar("chefe:" + String(dados.id))
		SistemaDeComponentes.sortear_do_chefe(String(dados.id))
		chefe_final_morto = true
		chefe_final_derrotado.emit(dados, posicao)
	Eventos.chefe_derrotado.emit(dados)


## Faixa da luta de agora: a do chefe na forma dele, a do minichefe, ou "" sem luta.
func musica_da_luta() -> String:
	var faixa := ""
	for chefe in chefes_vivos:
		if not is_instance_valid(chefe) or not chefe.esta_vivo():
			continue
		if not chefe.dados.eh_mini:
			return TrilhaSonora.nome_do_chefe(String(chefe.dados.id), chefe.forma + 1)
		faixa = "minichefe"
	return faixa


func chefe_final_vivo() -> bool:
	for chefe in chefes_vivos:
		if is_instance_valid(chefe) and not chefe.dados.eh_mini and chefe.esta_vivo():
			return true
	return false

