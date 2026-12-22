class_name ModoBonus
extends Node
## Regras de uma pista bônus do mapa-múndi (criado pelo GerenciadorDeFases quando
## Corrida.bonus_atual não está vazio). A fase não tem relógio de anoitecer, minichefe nem
## sufoco: só o tempo da pista bônus e a meta.
##   grind     — latinhas em cima de tudo que dá grind; só se pegam GRINDANDO. Cair custa tempo.
##   manobras  — plateia de zumbis chegando sem parar; a meta é de pontos feitos na pista.
##   revanche  — um chefe antigo surge (com apresentação e arena); derrube antes do tempo.
## Cumprir a meta encerra na hora: latinhas de prêmio + uma escolha de melhoria.

signal terminou(sucesso: bool)

const ESPACO_LATINHAS := 1.7
const PENALIDADE_QUEDA := 3.0
const PLATEIA_MAXIMA := 12
const INTERVALO_PLATEIA := 2.2

var id := ""
var regra := ""
var duracao := 75.0
var meta := 1
var restante := 0.0
var progresso := 0
var total_de_latinhas := 0
var encerrado := false
var sucesso := false
var premio_latinhas := 0
var gerente: GerenciadorDeFases
var _pontos_no_inicio := 0
var _proxima_plateia := 1.0
var _chefe_chamado := false


func configurar(novo_gerente: GerenciadorDeFases, id_no: String) -> void:
	gerente = novo_gerente
	id = id_no
	var dados := MapaDaCorrida.no(id)
	regra = String(dados.get("regra", "grind"))
	duracao = float(dados.get("duracao", 75.0))
	meta = MapaDaCorrida.meta_do_bonus(id)
	restante = duracao
	_pontos_no_inicio = Corrida.pontuacao
	gerente.ondas.ativo = false
	match regra:
		"grind":
			_espalhar_latinhas()
			gerente.recompensas.filtro_de_coleta = _pode_coletar
			if gerente.jogador and gerente.jogador.skate:
				gerente.jogador.skate.caiu.connect(_ao_cair)
		"revanche":
			restante = duracao
	Eventos.item_coletado.connect(_ao_coletar)
	gerente.chefes.chefe_final_derrotado.connect(_ao_derrotar_chefe)
	Eventos.mensagem.emit("BÔNUS: %s" % MapaDaCorrida.nome(id).to_upper(), Constantes.COR_CIANO, 3.0)
	Eventos.mensagem.emit(texto_da_meta(), Constantes.COR_AMARELO, 4.0)


func texto_da_meta() -> String:
	match regra:
		"grind":
			return "PEGUE %d LATINHAS GRINDANDO" % meta
		"manobras":
			return "FAÇA %s PONTOS" % FuncoesAuxiliares.formatar_numero(meta)
		"revanche":
			return "DERRUBE O CHEFE"
	return ""


## Texto curto do progresso (barra de tempo do HUD).
func texto_do_progresso() -> String:
	match regra:
		"grind":
			return "LATINHAS %d/%d" % [progresso, meta]
		"manobras":
			return "PONTOS %s/%s" % [FuncoesAuxiliares.formatar_numero(progresso), FuncoesAuxiliares.formatar_numero(meta)]
		"revanche":
			return "REVANCHE!"
	return ""


func fracao_do_tempo() -> float:
	return clampf(1.0 - restante / maxf(duracao, 1.0), 0.0, 1.0)


func _process(delta: float) -> void:
	if encerrado or get_tree().paused:
		return
	restante -= delta
	match regra:
		"manobras":
			progresso = maxi(Corrida.pontuacao - _pontos_no_inicio, 0)
			_proxima_plateia -= delta
			if _proxima_plateia <= 0.0:
				_proxima_plateia = INTERVALO_PLATEIA
				_chamar_plateia()
		"revanche":
			if not _chefe_chamado and duracao - restante > 1.5:
				_chefe_chamado = true
				gerente.chefes.invocar_chefe(StringName(MapaDaCorrida.no(id).get("chefe", "zelador")))
	if progresso >= meta and regra != "revanche":
		encerrar(true)
	elif restante <= 0.0:
		restante = 0.0
		encerrar(false)


# --- Grind --------------------------------------------------------------------------------------
func _espalhar_latinhas() -> void:
	var total := 0
	for trilho in get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
		var t := trilho as Trilho
		if t == null or not t.is_inside_tree():
			continue
		var a := t.global_transform * t.ponto_a
		var b := t.global_transform * t.ponto_b
		var comprimento := a.distance_to(b)
		var quantidade := maxi(int(comprimento / ESPACO_LATINHAS), 1)
		for i in quantidade:
			var p := a.lerp(b, (float(i) + 0.5) / quantidade)
			gerente.recompensas.soltar("latinha", p + Vector3(0, 0.15, 0), 1.0, true)
			total += 1
	total_de_latinhas = total
	# A meta nunca passa de 70% do que está na pista.
	meta = mini(meta, maxi(int(total * 0.7), 1))


func _pode_coletar(tipo: String) -> bool:
	if tipo != "latinha":
		return true
	var j := gerente.jogador
	return j != null and j.no_skate and j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND


func _ao_cair(_motivo: String) -> void:
	if encerrado:
		return
	restante = maxf(restante - PENALIDADE_QUEDA, 0.0)
	Eventos.mensagem.emit("CAIU! -%d s" % int(PENALIDADE_QUEDA), Constantes.COR_VERMELHO, 1.2)


func _ao_coletar(tipo: String, _valor: float) -> void:
	if encerrado or regra != "grind" or tipo != "latinha":
		return
	progresso += 1


# --- Show de manobras -----------------------------------------------------------------------------
func _chamar_plateia() -> void:
	var j := gerente.jogador
	if j == null or gerente.inimigos.get_child_count() >= PLATEIA_MAXIMA:
		return
	var dados := BancoDeDados.inimigo(&"comum")
	if dados == null:
		return
	var angulo := randf() * TAU
	var limites := gerente.pista.limites.grow(-3.0)
	var p := j.global_position + Vector3(cos(angulo), 0, sin(angulo)) * randf_range(12.0, 18.0)
	p.x = clampf(p.x, limites.position.x, limites.end.x)
	p.z = clampf(p.z, limites.position.y, limites.end.y)
	gerente.inimigos.gerar(dados, p, false, 1.0, 0.0)


# --- Revanche -------------------------------------------------------------------------------------
func _ao_derrotar_chefe(_dados: DadosDoChefe, _posicao: Vector3) -> void:
	if encerrado or regra != "revanche":
		return
	progresso = 1
	encerrar(true)


# --- Fim ------------------------------------------------------------------------------------------
func encerrar(conseguiu: bool) -> void:
	if encerrado:
		return
	encerrado = true
	sucesso = conseguiu
	gerente.recompensas.filtro_de_coleta = Callable()
	if conseguiu:
		premio_latinhas = int(80 * (1.0 + Corrida.ciclo * 0.5))
		Corrida.latinhas_coletadas += premio_latinhas
		Eventos.latinhas_alterados.emit(Corrida.latinhas_coletadas)
		Eventos.mensagem.emit("BÔNUS CONCLUÍDO! +%d LATINHAS" % premio_latinhas, Constantes.COR_OURO, 3.0)
		Audio.tocar("estrela", 0.0)
		gerente.melhorias.solicitar_escolha("bonus")
	else:
		Eventos.mensagem.emit("NÃO DEU... O BÔNUS FECHOU.", Constantes.COR_LARANJA, 3.0)
	terminou.emit(conseguiu)
