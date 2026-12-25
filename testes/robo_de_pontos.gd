class_name RoboDePontos
extends PartidaSimulada
## Robô que mede PONTOS para acertar as metas de estrelas: joga a fase do começo ao amanhecer, com o chefe de
## verdade, em três jeitos de jogar, e anota de onde vem cada ponto.
##
## O que é de verdade: zumbis, dano que quebra o combo, janela do combo, corrimão (com as pendidas), chefe,
## cartas, Sufoco. O que é faz de conta: ele não morre (só se mede vitória), a manobra sai sem passar pelo
## teclado e o desvio é sorteado. Usado por ferramentas/qa/medir_pontos.sh.

## sai_da_frente: a mesma coisa que o desvio, para o robô que pode morrer (acertado para o médio vencer a primeira fase em
## 70 a 85% das vezes; as outras fases são medidas com ele parado nesse valor).
## classes: quantas vezes cada classe entra no sorteio (1 a 5). erro: queda por manobra. desvio: parte do tempo
## em que ele sai da frente. trilho: chance de o combo passar por um corrimão. reacao: segundos até responder à
## pendida; perdida: chance de errar o lado. sufoco: quando vai embora pelo portão.
static var PERFIS := {
	"iniciante": {"classes": [5, 3, 0, 0, 0], "combo": [2, 4], "ritmo": 1.45, "respiro": 2.4, "erro": 0.14, "desvio": 0.15, "sai_da_frente": 0.75, "trilho": 0.15, "reacao": 0.7, "perdida": 0.3,
		"sufoco": 60.0, "cartas": "fraca"},
	"medio": {"classes": [2, 4, 3, 1, 0], "combo": [4, 7], "ritmo": 1.2, "respiro": 1.4, "erro": 0.08, "desvio": 0.4, "sai_da_frente": 0.9, "trilho": 0.4, "reacao": 0.45, "perdida": 0.12,
		"sufoco": 120.0, "cartas": "media"},
	"bom": {"classes": [1, 2, 4, 3, 2], "combo": [7, 13], "ritmo": 1.0, "respiro": 0.7, "erro": 0.045, "desvio": 0.7, "sai_da_frente": 0.95, "trilho": 0.65, "reacao": 0.28, "perdida": 0.04,
		"sufoco": 180.0, "cartas": "boa"},
}

var perfil := "medio"
## Só usa as fitas que o salvamento tem (ferramentas/qa/ritmo_das_fitas.gd); normalmente ele conhece todas.
var so_com_fita := false
var skatista := "bode"
## Quem pode morrer joga como gente: chega, manda a manobra e sai rolando para onde há menos zumbi.
var bate_e_sai := false
var _p: Dictionary
var _faltam := 0
var _com_trilho := false
var _pendeu := 0.0
var _toque := ""
var _chefe_caiu := false
var _desvio := 0.0
## Dentro do combo aberto: pontos de cada fonte, antes dos multiplicadores.
## (extras = linhas, desvio perfeito, zumbi pulado e combo especial).
var _no_combo := {"manobras": 0.0, "corrimao": 0.0, "extras": 0.0}
var _fontes := {"manobras": 0.0, "corrimao": 0.0, "extras": 0.0, "abates": 0.0}
var _antes_do_quadro := 0.0
var _por_classe: Dictionary = {}


func preparar(qual: String, indice: int, semente: int) -> void:
	perfil = qual
	_p = PERFIS[qual]
	politica = _p["cartas"]
	limite = 1.0e9
	var melhorias := {}
	var nivel := 1
	if indice > 0:
		var curva := ReguaDeForca.niveis()
		nivel = int(curva[indice]["comeco"])
		Corrida.personagem_id = "bode"
		melhorias = ReguaDeForca.montar(politica, ReguaDeForca.cartas(curva, indice, 0), semente)
	seed(semente)
	iniciar(indice, melhorias, nivel, skatista)
	_rng.seed = semente * 101 + indice
	for m: DadosDaManobra in BancoDeDados.manobras():
		if m.personagem == &"" and m.classe <= 5 and ((m.tipo == DadosDaManobra.Tipo.AEREA and m.id != &"ollie") or (so_com_fita and m.tipo != DadosDaManobra.Tipo.GRIND)):
			if not _por_classe.has(m.classe):
				_por_classe[m.classe] = []
			_por_classe[m.classe].append(m)
	_novo_combo()
	Eventos.combo_finalizado.connect(_ao_fechar)
	jogo.jogador.skate.grind_terminado.connect(func() -> void: _espera = 0.35)


func _exit_tree() -> void:
	super()
	for a in ["mover_esquerda", "mover_direita"]:
		Input.action_release(a)
	if Eventos.combo_finalizado.is_connected(_ao_fechar):
		Eventos.combo_finalizado.disconnect(_ao_fechar)


func _novo_combo() -> void:
	_faltam = _rng.randi_range(_p["combo"][0], _p["combo"][1])
	_com_trilho = _rng.randf() < _p["trilho"]


func _ao_matar(p: Vector3, d: DadosDoInimigo, elite: bool) -> void:
	super(p, d, elite)
	_fontes["abates"] += jogo.pontuacao.valor_do_abate(d, elite) * jogo.pontuacao.fator


func _ao_fechar(_contagem: int, total: int, interrompido: bool) -> void:
	if not interrompido:
		for f: String in _no_combo:
			_fontes[f] += total * jogo.pontuacao.multiplicador * jogo.pontuacao.fator * _no_combo[f] / maxf(_no_combo["manobras"] + _no_combo["corrimao"] + _no_combo["extras"], 1.0)
	_no_combo = {"manobras": 0.0, "corrimao": 0.0, "extras": 0.0}
	_novo_combo()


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
	j.vida = maxf(j.vida, j.atributos.vida_maxima)
	_contar_o_quadro(j)
	_desvio -= delta
	if _desvio <= 0.0:
		_desvio = 0.5
		if _rng.randf() < (_chance_de_sair(j) if bate_e_sai else _p["desvio"]):
			j.esquivar(0.5)
	var no_skate_livre := j.skate.estado == ControladorDoSkate.EstadoSkate.ROLANDO or j.skate.estado == ControladorDoSkate.EstadoSkate.NO_AR
	if j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
		_equilibrar(j, delta)
	elif no_skate_livre:
		_soltar_toque()
		_andar(j, delta)
		_espera -= delta
		if _espera <= 0.0:
			_manobrar(j)
	_marcos()


func _chance_de_sair(_j: Jogador) -> float:
	return _p["sai_da_frente"]


## De onde o robô quer distância: a média dos zumbis e chefes por perto, os mais próximos pesando mais.
func _andar(j: Jogador, delta: float) -> void:
	if not bate_e_sai or _espera < 0.45:
		super(j, delta)
		return
	var fuga := Vector3.ZERO
	for i in jogo.inimigos.alvos_no_raio(j.global_position, 9.0):
		var para := FuncoesAuxiliares.achatar(j.global_position - (i as Node3D).global_position)
		fuga += para.normalized() / maxf(para.length(), 0.6)
	# Do chefe ele se afasta mais: os golpes dele alcançam longe.
	for c in jogo.chefes.chefes_vivos:
		if is_instance_valid(c) and c.esta_vivo():
			var para := FuncoesAuxiliares.achatar(j.global_position - c.global_position)
			if para.length() < 11.0:
				fuga += para.normalized() * 1.5
	if fuga.length() < 0.05:
		super(j, delta)
		return
	# Sai em curva, como quem está em cima de um skate, e não bate na parede: segue pelo chão navegável.
	var rumo := FuncoesAuxiliares.rumo_da_direcao(fuga)
	j.rumo = lerp_angle(j.rumo, rumo, minf(delta * 5.0, 1.0))
	var v := fuga.normalized() * 7.5
	j.velocity.x = v.x
	j.velocity.z = v.z


## O que entrou no combo desde o último quadro sem ser manobra: tempo no trilho ou extra.
func _contar_o_quadro(j: Jogador) -> void:
	var agora := j.combos.pontos_acumulados
	var veio := agora - _antes_do_quadro
	if veio > 0.0:
		var qual := "extras"
		if j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND and veio < 60.0:
			qual = "corrimao"
		_no_combo[qual] += veio
	_antes_do_quadro = agora


func _equilibrar(j: Jogador, delta: float) -> void:
	var e := j.corrimao.equilibrio
	if e.pendendo == 0:
		_pendeu = 0.0
		_soltar_toque()
		return
	_pendeu += delta
	if _pendeu >= _p["reacao"] and _toque == "":
		var lado := -e.pendendo if _rng.randf() > _p["perdida"] else e.pendendo
		_toque = "mover_direita" if lado > 0 else "mover_esquerda"
		Input.action_press(_toque)


func _soltar_toque() -> void:
	if _toque != "":
		Input.action_release(_toque)
		_toque = ""


func _manobrar(j: Jogador) -> void:
	if _faltam <= 0:
		# Acabou o combo dele: respira até a janela fechar e os pontos entrarem.
		if j.combos.esta_ativo():
			_espera = 0.1
			return
		_novo_combo()
		_espera = _p["respiro"]
		return
	var alvo := _alvo(j)
	if alvo == null or FuncoesAuxiliares.distancia_horizontal(alvo.global_position, j.global_position) > 7.0:
		_espera = 0.15
		return
	_faltam -= 1
	if _com_trilho and j.combos.contagem >= 1:
		_com_trilho = false
		if _pegar_trilho(j):
			return
	var classe := _sortear_classe()
	var lista: Array = _por_classe[classe]
	if so_com_fita:
		lista = lista.filter(Salvamento.manobra_desbloqueada)
		while lista.is_empty():
			classe -= 1
			lista = _por_classe[classe].filter(Salvamento.manobra_desbloqueada)
	var m: DadosDaManobra = lista[_rng.randi() % lista.size()]
	_espera = maxf(0.95, m.duracao + 0.6) * _p["ritmo"]
	# Classe mais alta, mais chão: a Lendária cai duas vezes mais que a Fácil.
	if _rng.randf() < _p["erro"] * (0.7 + 0.2 * classe):
		j.skate.cair("robô")
		_antes_do_quadro = 0.0
		return
	var antes := j.combos.pontos_acumulados
	if so_com_fita and m.tipo == DadosDaManobra.Tipo.AEREA:
		# No jogo toda manobra aérea começa num Ollie, e ele conta nos desafios.
		j.manobras.manobra_concluida.emit(BancoDeDados.manobra(&"ollie"))
	j.manobras.manobra_concluida.emit(m)
	var agora := j.combos.pontos_acumulados
	_no_combo["manobras"] += maxf(agora - antes, 0.0)
	_antes_do_quadro = agora


func _sortear_classe() -> int:
	var pesos: Array = _p["classes"]
	var soma := 0
	for p: int in pesos:
		soma += p
	var n := _rng.randi() % soma
	for i in pesos.size():
		n -= int(pesos[i])
		if n < 0:
			return i + 1
	return 1


## O corrimão mais perto (até 25 m), pela ponta de cá. A ida custa o tempo que a perna levaria.
func _pegar_trilho(j: Jogador) -> bool:
	var melhor: Trilho
	var perto := 25.0
	for t: Trilho in get_tree().get_nodes_in_group(Constantes.GRUPO_TRILHOS):
		if t.comprimento() < 5.0:
			continue
		var d := t.ponto_em(0.05).distance_to(j.global_position)
		if d < perto:
			perto = d
			melhor = t
	if melhor == null:
		return false
	var antes := j.combos.pontos_acumulados
	j.global_position = melhor.ponto_em(0.05)
	j.velocity = melhor.direcao_em(0.05) * 9.0
	var grinds: Array = [&"fifty_fifty", &"nosegrind", &"smith_grind"].map(BancoDeDados.manobra)
	if so_com_fita:
		grinds = grinds.filter(Salvamento.manobra_desbloqueada)
	var feito := j.skate.iniciar_grind(grinds[_rng.randi() % grinds.size()], melhor)
	_no_combo["corrimao"] += maxf(j.combos.pontos_acumulados - antes, 0.0)
	_antes_do_quadro = j.combos.pontos_acumulados
	return feito


func _marcos() -> void:
	if jogo.chefes.chefe_final_morto and not _chefe_caiu:
		_chefe_caiu = true
		medidas["ate_o_chefe"] = jogo.pontos_da_fase()
		medidas["tempo_do_chefe"] = snappedf(jogo.tempo, 1.0)
		medidas["fontes_ate_o_chefe"] = _arredondar(_fontes)
	if _chefe_caiu and (jogo.tempo_sufoco >= float(_p["sufoco"]) - 0.5 or jogo.encerrada):
		_encerrar()


static func _arredondar(d: Dictionary) -> Dictionary:
	var r := {}
	for f: String in d:
		r[f] = int(d[f])
	return r


func _encerrar() -> void:
	medidas["total"] = jogo.pontos_da_fase()
	medidas["latinhas"] = Corrida.latinhas_coletadas
	medidas["dano_do_shape"] = int(jogo.jogador.shape.dano_do_shape)
	medidas["dano_do_skatista"] = int(jogo.jogador.shape.dano_do_skatista)
	medidas["usos_do_shape"] = jogo.jogador.shape.usos
	medidas["fontes"] = _arredondar(_fontes)
	medidas["dano_da_fita"] = _arredondar(jogo.jogador.proprios.dano_da_fita)
	medidas["dano_do_efeito"] = _arredondar(jogo.jogador.proprios.dano_do_efeito)
	medidas["melhor_combo"] = Corrida.melhor_combo
	for sobra in ["escolhas", "vivos", "dano_por_minuto", "nivel_em"]:
		medidas.erase(sobra)
	super()
	medidas.erase("melhorias")
