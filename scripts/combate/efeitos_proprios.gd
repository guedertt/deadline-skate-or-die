class_name EfeitosProprios
extends Node
## O efeito pequeno que só aquela manobra (ou golpe) tem, além do papel da família. Os números vêm do .tres
## (`efeitos`, de ferramentas/fitas_e_efeitos.py); aqui fica como cada ação age e o desenho no chão.
##
## Teto de força: o que o efeito de uma fita fere nunca passa de LIMITE do que a própria fita já feriu na fase. Passou
## disso, a ação aparece mas não machuca. O domínio (bronze, prata, ouro) só enfeita o desenho.

const LIMITE := 0.08
## Nas contínuas (grind e manual) o efeito age um pulso sim, outros não.
const PULSOS := 4

@onready var jogador: Jogador = get_parent()

## Dano por alvo da fita ("manobra:hardflip"): o que ela feriu e o que o efeito dela feriu (testes e tabela de força).
var dano_da_fita := {}
var dano_do_efeito := {}
var usos := {}

var _medindo := ""
var _causando := ""
var _movimento: DadosDeMovimento
var _dano := 0.0
var _centro := Vector3.ZERO
var _pulsos := 0
var _desenhos: DesenhosDeImpacto


func _ready() -> void:
	Eventos.dano_causado.connect(_ao_causar_dano)
	_desenhos = DesenhosDeImpacto.new()
	_desenhos.name = "DesenhosDeImpacto"
	add_child(_desenhos)


func _ao_causar_dano(_posicao: Vector3, valor: float, _critico: bool, _cor: Color) -> void:
	if _causando != "":
		dano_do_efeito[_causando] = float(dano_do_efeito.get(_causando, 0.0)) + valor
	elif _medindo != "":
		dano_da_fita[_medindo] = float(dano_da_fita.get(_medindo, 0.0)) + valor


## Tudo que ferir entre `medir` e `parar_de_medir` é da própria fita.
func medir(m: DadosDeMovimento) -> void:
	_medindo = CaminhoDasFitas.alvo(m) if m else ""


func parar_de_medir() -> void:
	_medindo = ""


## A fita acertou: desenha e age. `dano` é o dano da onda; `atingidos`, quem já levou.
func agir(m: DadosDeMovimento, centro: Vector3, raio: float, dano: float, atingidos: Array) -> void:
	_movimento = m
	_centro = centro
	_dano = dano
	var alvo := CaminhoDasFitas.alvo(m)
	usos[alvo] = int(usos.get(alvo, 0)) + 1
	_desenhos.mostrar(m, centro, clampf(raio * 0.5, 1.4, 3.4), CaminhoDasFitas.dominio(m), jogador.rumo)
	for e in m.efeitos:
		call("_" + String(e["acao"]), e, atingidos)


## Pulso de grind ou manual: de vez em quando o efeito age de novo, sem desenho.
func no_pulso(m: DadosDeMovimento, dano: float, atingidos: Array) -> void:
	_pulsos += 1
	if m == null or _pulsos % PULSOS != 0:
		return
	_movimento = m
	_centro = jogador.global_position
	_dano = dano
	for e in m.efeitos:
		call("_" + String(e["acao"]), e, atingidos)


# --- Ferramentas ---------------------------------------------------------------------------------------------
func _folga(alvo: String) -> float:
	return float(dano_da_fita.get(alvo, 0.0)) * LIMITE - float(dano_do_efeito.get(alvo, 0.0))


func _ferir(quem: Node, dano: float, qual := "") -> void:
	var alvo := qual if qual != "" else CaminhoDasFitas.alvo(_movimento)
	var pode := minf(dano, _folga(alvo))
	if pode < 0.2 or not is_instance_valid(quem):
		return
	_causando = alvo
	SistemaDeDano.aplicar(quem, pode, {"tipo": "efeito", "repulsao": 0.0, "origem": _centro, "cor": CaminhoDasFitas.movimento(alvo).cor_propria})
	_causando = ""


## Zumbis em volta, do mais perto para o mais longe. O chefe só entra nas ações que ferem: ninguém empurra nem prende ele.
func _perto(raio: float, n := 99, menos: Array = [], de := Vector3.INF, com_chefe := false) -> Array:
	var g := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	if g == null:
		return []
	var c := _centro if de == Vector3.INF else de
	var lista: Array = g.alvos_no_raio(c, raio, 4.0).filter(func(a: Node3D) -> bool:
		return (a is Inimigo or com_chefe) and a.esta_vivo() and not a in menos)
	lista.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return a.global_position.distance_squared_to(c) < b.global_position.distance_squared_to(c))
	return lista.slice(0, n)


func _para_fora(a: Node3D) -> Vector3:
	var d := FuncoesAuxiliares.achatar(a.global_position - _centro)
	return d.normalized() if d.length() > 0.05 else jogador.direcao_frente()


func _na_frente(a: Node3D) -> bool:
	return _para_fora(a).dot(jogador.direcao_frente()) > 0.45


func _depois(segundos: float, o_que: Callable) -> void:
	jogador.marcos.depois(segundos, o_que)


# --- Ações que empurram, puxam e seguram ------------------------------------------------------------------------
func _empurra(e: Dictionary, _a: Array) -> void:
	for z: Inimigo in _perto(e["raio"]):
		z.aplicar_repulsao(_para_fora(z) * float(e["forca"]))


func _puxa(e: Dictionary, _a: Array) -> void:
	for z: Inimigo in _perto(e["raio"]):
		if z.global_position.distance_to(_centro) > 1.4:
			z.aplicar_repulsao(-_para_fora(z) * float(e["forca"]))


## Traz só os que estão mais longe.
func _pesca(e: Dictionary, _a: Array) -> void:
	var lista := _perto(e["raio"])
	for z: Inimigo in lista.slice(-int(e["n"])):
		z.aplicar_repulsao(-_para_fora(z) * float(e["forca"]))
		EfeitosVisuais.faiscas(z.global_position + Vector3(0, 1, 0), _movimento.cor_propria, 4)


func _roda(e: Dictionary, _a: Array) -> void:
	for z: Inimigo in _perto(e["raio"]):
		z.aplicar_repulsao(_para_fora(z).rotated(Vector3.UP, PI * 0.42) * float(e["forca"]))


func _frente(e: Dictionary, _a: Array) -> void:
	for z: Inimigo in _perto(e["raio"]):
		if _na_frente(z):
			z.aplicar_repulsao(_para_fora(z) * float(e["forca"]))


func _abre(e: Dictionary, _a: Array) -> void:
	var lado := jogador.direcao_frente().cross(Vector3.UP)
	for z: Inimigo in _perto(e["raio"]):
		var s := signf(_para_fora(z).dot(lado))
		z.aplicar_repulsao(lado * (s if s != 0.0 else 1.0) * float(e["forca"]))


func _levanta(e: Dictionary, _a: Array) -> void:
	for z: Inimigo in _perto(e["raio"], e["n"]):
		if z.dados.comportamento != DadosDoInimigo.Comportamento.TANQUE:
			z.velocity.y = maxf(z.velocity.y, float(e["forca"]))


func _prende(e: Dictionary, _a: Array) -> void:
	for z: Inimigo in _perto(e["raio"], e["n"]):
		z.atordoado = maxf(z.atordoado, float(e["tempo"]))
		_marca(z)


func _devagar(e: Dictionary, _a: Array) -> void:
	for z: Inimigo in _perto(e["raio"], e["n"]):
		z.apressar(float(e["fator"]), float(e["tempo"]))
		_marca(z)


func _frente_lenta(e: Dictionary, _a: Array) -> void:
	for z: Inimigo in _perto(e["raio"]):
		if _na_frente(z):
			z.apressar(float(e["fator"]), float(e["tempo"]))
			_marca(z)


func _marca(z: Node3D) -> void:
	EfeitosVisuais.particulas(z.global_position + Vector3(0, 1.9, 0), _movimento.cor_propria, 4, 1.2, 0.1, 0.4, -1.0, true)


# --- Ações que ferem ------------------------------------------------------------------------------------------------
## Pula de um em um, começando por quem ficou de fora da onda.
func _raio(e: Dictionary, atingidos: Array) -> void:
	var de := _centro
	var ja := atingidos.duplicate()
	for i in int(e["saltos"]):
		var lista := _perto(e["alcance"], 1, ja, de, true)
		if lista.is_empty():
			return
		var z: Node3D = lista[0]
		EfeitosVisuais.raio_eletrico(de + Vector3(0, 0.9, 0), z.global_position + Vector3(0, 1.0, 0), _movimento.cor_propria)
		_ferir(z, _dano * float(e["dano"]))
		ja.append(z)
		de = z.global_position


## Do primeiro zumbi para o que está logo atrás dele.
func _atravessa(e: Dictionary, atingidos: Array) -> void:
	var primeiro := _vivo(atingidos)
	if primeiro == null:
		return
	var rumo := _para_fora(primeiro)
	for z: Node3D in _perto(e["alcance"], 99, [primeiro], Vector3.INF, true):
		if _para_fora(z).dot(rumo) > 0.8 and z.global_position.distance_to(_centro) > primeiro.global_position.distance_to(_centro):
			EfeitosVisuais.raio_eletrico(primeiro.global_position + Vector3(0, 1, 0), z.global_position + Vector3(0, 1, 0), _movimento.cor_propria)
			_ferir(z, _dano * float(e["dano"]))
			return


func _repete(e: Dictionary, atingidos: Array) -> void:
	var z := _vivo(atingidos)
	if z == null:
		return
	var alvo := CaminhoDasFitas.alvo(_movimento)
	var cor := _movimento.cor_propria
	var dano := _dano * float(e["dano"])
	for i in int(e["vezes"]):
		_depois(float(e["intervalo"]) * (i + 1), func() -> void:
			if is_instance_valid(z):
				EfeitosVisuais.onda_de_impacto(z.global_position, 1.0, cor, 0.18, 1.2)
				_ferir(z, dano, alvo))


func _linha(e: Dictionary, _a: Array) -> void:
	var frente := jogador.direcao_frente()
	var alcance: float = e["alcance"]
	EfeitosVisuais.raio_eletrico(_centro + Vector3(0, 0.6, 0), _centro + frente * alcance + Vector3(0, 0.6, 0), _movimento.cor_propria)
	for z: Node3D in _perto(alcance, 99, [], Vector3.INF, true):
		var d := FuncoesAuxiliares.achatar(z.global_position - _centro)
		if d.dot(frente) > 0.0 and (d - frente * d.dot(frente)).length() < 1.1:
			_ferir(z, _dano * float(e["dano"]))


## A onda bate de novo no lugar, mais fraca, uma ou mais vezes.
func _eco(e: Dictionary, _a: Array) -> void:
	var onde := _centro
	var alvo := CaminhoDasFitas.alvo(_movimento)
	var cor := _movimento.cor_propria
	var dano := _dano * float(e["dano"])
	for i in int(e["vezes"]):
		_depois(float(e["atraso"]) * (i + 1), func() -> void:
			EfeitosVisuais.onda_de_impacto(onde, float(e["raio"]) * 0.8, cor, 0.22, 0.5)
			for z: Node3D in _perto(e["raio"], 8, [], onde, true):
				_ferir(z, dano, alvo))


func _vivo(lista: Array) -> Node3D:
	for z in lista:
		if is_instance_valid(z) and z.has_method("esta_vivo") and z.esta_vivo():
			return z
	return null


# --- Ações no próprio skatista ------------------------------------------------------------------------------------------
func _protege(e: Dictionary, _a: Array) -> void:
	jogador.proteger(float(e["tempo"]))


func _embalo(e: Dictionary, _a: Array) -> void:
	var v := FuncoesAuxiliares.achatar(jogador.velocity)
	if v.length() > 1.0 and v.length() < jogador.skate.velocidade_maxima():
		jogador.velocity += v.normalized() * float(e["ganho"])


func _combo(e: Dictionary, _a: Array) -> void:
	var c := jogador.combos
	if c.esta_ativo():
		c.janela_total = maxf(c.janela_total, c.tempo_restante + float(e["tempo"]))
		c.tempo_restante += float(e["tempo"])


func _derrapada(e: Dictionary, _a: Array) -> void:
	jogador.derrapada.adiantar_recarga(BancoDeDados.balanceamento().derrapada_recarga * float(e["fracao"]))


func _cura(e: Dictionary, _a: Array) -> void:
	jogador.curar(jogador.atributos.vida_maxima * float(e["fracao"]), false)


func _latinha(e: Dictionary, _a: Array) -> void:
	if randf() > float(e["chance"]):
		return
	var r := get_tree().get_first_node_in_group(Constantes.GRUPO_RECOMPENSAS) as SistemaDeRecompensas
	if r:
		r.soltar("latinha", jogador.global_position, 1.0 + Corrida.ciclo)
