class_name EfeitosDoShape
extends Node
## O tempero das peças épicas, lendárias e malditas (shape, trucks e rodas) dentro da fase. Os números vêm do .tres
## da peça (`efeito` e `efeito_valores`); aqui fica como cada efeito age, ligado aos eventos do jogador pela tabela
## EFEITOS. Cada peça tem a sua recarga; enquanto um efeito roda, `deck`, `_valores`, `_recarga` e `_abates` são dela.
##
## Limite de poder: tudo que o skate INTEIRO causa sai de um orçamento só, de LIMITE do dano que o próprio skatista
## já causou na fase. Três peças com efeito dividem os mesmos 8%. Passou disso, o efeito aparece mas não machuca. Nada aqui mexe no teto de dano dos chefes.

const LIMITE := 0.08
const MAXIMO_POCAS := 10
const INTERVALO_DAS_POCAS := 0.25

## efeito: {evento: função}. Eventos: manobra, aterrissagem, corrimao (a cada quadro no trilho), derrapada (a cada
## quadro derrapando), abate, combo.
const EFEITOS := {
	"latinha": {"manobra": "_latinha"},
	"peixe": {"manobra": "_peixe"},
	"brasa": {"corrimao": "_brasa"},
	"chiado": {"combo": "_chiado"},
	"empurrao": {"aterrissagem": "_empurrao"},
	"gelo": {"derrapada": "_gelo"},
	"fenda": {"aterrissagem": "_fenda"},
	"gosma": {"aterrissagem": "_gosma", "manobra": "_gosma_da_manobra"},
	"fantasma": {"abate": "_fantasma"},
	"mordida": {"manobra": "_mordida"},
	"badalada": {"combo": "_badalada"},
	"quique": {"aterrissagem": "_quique"},
	"dentada": {"corrimao": "_dentada"},
	"descarga": {"corrimao": "_descarga"},
	"agarrao": {"aterrissagem": "_agarrao"},
	"corrente": {"combo": "_corrente"},
	"reflexo": {"manobra": "_reflexo"},
	"vento": {"derrapada": "_vento"},
	"orbita": {"aterrissagem": "_orbita"},
	"efervescer": {"aterrissagem": "_efervescer", "derrapada": "_efervescer"},
	"encarada": {"manobra": "_encarada"},
}
const TIPOS_COM_EFEITO := ["deck", "trucks", "rodas"]

@onready var jogador: Jogador = get_parent()

var deck: DadosDoComponente
## Quantas vezes o efeito agiu e quanto dano ele e o skatista causaram (testes e tabela de força).
var usos := 0
var dano_do_shape := 0.0
var dano_do_skatista := 0.0

var _valores: Dictionary = {}
var _eventos: Dictionary = {}
var _recarga := 0.0
var _manobra: DadosDaManobra
var _dano_da_manobra := 20.0
var _causando := false
var _abates := 0
var _combo_antes := 0
var _pocas: Array[Dictionary] = []
var _proxima_poca := 0
var _tempo_das_pocas := 0.0
var _ultima_poca := Vector3.INF
## As peças com efeito: {"peca", "recarga", "abates"}. `_vez` é a que está agindo.
var _pecas: Array[Dictionary] = []
var _vez := {}
var _tempo_no_ar := 0.0
var _tempo_do_olhar := 0.0


func _ready() -> void:
	equipar_tudo(TIPOS_COM_EFEITO.map(func(tipo: String) -> DadosDoComponente: return BancoDeDados.componente(StringName(Salvamento.peca_equipada(tipo)))))
	jogador.skate.aterrissou.connect(_ao_aterrissar)
	Eventos.manobra_executada.connect(_ao_manobrar)
	Eventos.inimigo_morto.connect(_ao_matar)
	Eventos.combo_atualizado.connect(_ao_combo)
	Eventos.combo_finalizado.connect(func(_c, _p, _i): _ao_combo(0, 1.0, PackedStringArray(), 0))
	Eventos.dano_causado.connect(_ao_causar_dano)


## Passa a valer só o efeito desta peça (nula ou sem efeito: nada acontece).
func equipar(nova: DadosDoComponente) -> void:
	equipar_tudo([nova])


func equipar_tudo(novas: Array) -> void:
	_pecas.clear()
	for c: DadosDoComponente in novas:
		if c != null and EFEITOS.has(c.efeito):
			_pecas.append({"peca": c, "recarga": 0.0, "abates": 0})
	_pegar_a_vez(_pecas[0] if not _pecas.is_empty() else {"peca": null, "recarga": 0.0, "abates": 0})
	for p in _pocas:
		p["resta"] = 0.0
		(p["no"] as Node3D).visible = false


func _pegar_a_vez(qual: Dictionary) -> void:
	_vez = qual
	deck = qual["peca"]
	_valores = deck.efeito_valores if deck else {}
	_eventos = EFEITOS.get(deck.efeito, {}) if deck else {}
	_recarga = qual["recarga"]
	_abates = qual["abates"]


func _largar_a_vez() -> void:
	_vez["recarga"] = _recarga
	_vez["abates"] = _abates


func _valor(chave: String, padrao := 0.0) -> float:
	return float(_valores.get(chave, padrao))


## Cada peça que liga para este evento age, uma de cada vez.
func _chamar(evento: String) -> void:
	if not jogador.pode_agir():
		return
	if _pecas.size() <= 1:
		if _eventos.has(evento):
			call(_eventos[evento])
		return
	for p in _pecas:
		if (EFEITOS[(p["peca"] as DadosDoComponente).efeito] as Dictionary).has(evento):
			_largar_a_vez()
			_pegar_a_vez(p)
			call(_eventos[evento])
			_largar_a_vez()


func _pronto() -> bool:
	if _recarga > 0.0:
		return false
	_recarga = _valor("recarga")
	usos += 1
	return true


# --- Eventos ------------------------------------------------------------------------------------------------
func _ao_manobrar(manobra: DadosDaManobra, dano: float, _pontos: int, _critico: bool) -> void:
	_manobra = manobra
	_dano_da_manobra = maxf(dano, 1.0)
	_chamar("manobra")


func _ao_aterrissar(tempo: float, _velocidade: float) -> void:
	_tempo_no_ar = tempo
	if _manobra != null and _vivas():
		_vivas().pulso = 1.0
	_chamar("aterrissagem")
	# Lendário e maldito deixam a marca de onde caíram depois de uma manobra.
	var rastro := _rastro()
	if rastro and rastro.marca != "" and _manobra != null:
		rastro.marcar(jogador.global_position)
	_manobra = null


func _ao_matar(_posicao: Vector3, _dados: DadosDoInimigo, _elite: bool) -> void:
	_abates += 1
	_largar_a_vez()
	for p in _pecas:
		if not is_same(p, _vez):
			p["abates"] = int(p["abates"]) + 1
	_chamar("abate")


func _ao_combo(contagem: int, _mult: float, _nomes: PackedStringArray, _pontos: int) -> void:
	var vida := _vida()
	if vida:
		vida.combo = contagem
	if _vivas():
		_vivas().combo = contagem
	if _rastro():
		_rastro().combo = contagem
	if contagem > _combo_antes:
		_combo_antes = contagem
		_chamar("combo")
	_combo_antes = contagem


func _ao_causar_dano(_posicao: Vector3, valor: float, _critico: bool, _cor: Color) -> void:
	if _causando:
		dano_do_shape += valor
	else:
		dano_do_skatista += valor


func _physics_process(delta: float) -> void:
	_recarga = maxf(_recarga - delta, 0.0)
	for p in _pecas:
		if not is_same(p, _vez):
			p["recarga"] = maxf(float(p["recarga"]) - delta, 0.0)
	_cuidar_do_olho(delta)
	if jogador.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
		_chamar("corrimao")
	if jogador.esquivando() and jogador.no_skate:
		_chamar("derrapada")
	else:
		_ultima_poca = Vector3.INF
	var rastro := _rastro()
	if rastro and jogador.is_on_floor():
		rastro.definir_chao(jogador.global_position.y)
	_cuidar_das_pocas(delta)


func _vida() -> ShapeVivo:
	return jogador.animacoes.visual.vida if jogador.animacoes.visual else null


func _vivas() -> PecasVivas:
	return jogador.animacoes.visual.pecas_vivas if jogador.animacoes.visual else null


## O Olho procura o zumbi mais perto cinco vezes por segundo.
func _cuidar_do_olho(delta: float) -> void:
	var vivas := _vivas()
	if vivas == null or not vivas.tem("olho"):
		return
	_tempo_do_olhar -= delta
	if _tempo_do_olhar > 0.0:
		return
	_tempo_do_olhar = 0.2
	var alvo := _mais_perto(18.0)
	vivas.olhar_para = alvo.global_position + Vector3(0, 1.2, 0) if alvo else Vector3.INF


func _rastro() -> RastroDoShape:
	return jogador.animacoes.visual.rastro if jogador.animacoes.visual else null


# --- Dano com orçamento ------------------------------------------------------------------------------------------
func tem_orcamento() -> bool:
	return dano_do_shape < dano_do_skatista * LIMITE


func _ferir(alvo: Node, dano: float, info := {}) -> void:
	_causando = true
	SistemaDeDano.aplicar(alvo, minf(dano, maxf(dano_do_skatista * LIMITE - dano_do_shape, 0.5)), _info(alvo, info))
	_causando = false


func _ferir_area(centro: Vector3, raio: float, dano: float, info := {}) -> void:
	for alvo in _alvos(centro, raio):
		_ferir(alvo, dano, info.merged({"origem": centro}))


func _info(alvo: Node, extra: Dictionary) -> Dictionary:
	var base := {"tipo": "shape", "repulsao": 0.0, "cor": deck.cor_secundaria if deck else Color.WHITE}
	if alvo is Node3D and not extra.has("origem"):
		base["origem"] = jogador.global_position
	return base.merged(extra, true)


func _alvos(centro: Vector3, raio: float) -> Array:
	var g := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	return g.alvos_no_raio(centro, raio, 4.0) if g else []


func _mais_perto(raio: float) -> Node3D:
	var g := get_tree().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	return g.alvo_mais_proximo(jogador.global_position, raio) if g else null


## Só zumbi comum: chefe não escorrega nem anda devagar.
static func _eh_zumbi(alvo: Node) -> bool:
	return alvo.has_method("apressar")


# --- Efeitos -------------------------------------------------------------------------------------------------------
## Dourados e Lata Premiada: manobra difícil às vezes solta uma latinha.
func _latinha() -> void:
	if _manobra.classe < _valor("classe_minima") or _recarga > 0.0 or randf() > _valor("chance"):
		return
	if not _pronto():
		return
	var recompensas := get_tree().get_first_node_in_group(Constantes.GRUPO_RECOMPENSAS) as SistemaDeRecompensas
	if recompensas:
		recompensas.soltar("latinha", jogador.global_position, 1.0 + Corrida.ciclo)
	EfeitosVisuais.faiscas(jogador.global_position + Vector3(0, 0.8, 0), Constantes.COR_OURO, 8)


## Aquário: o peixe pula do skate e morde um zumbi.
func _peixe() -> void:
	if _manobra.classe < _valor("classe_minima") or _recarga > 0.0 or randf() > _valor("chance"):
		return
	var alvo := _mais_perto(_valor("raio"))
	if alvo == null or not _pronto():
		return
	var dano := _dano_da_manobra * _valor("dano")
	_arremessar(_modelo_do_peixe(), alvo, 0.45, 1.6, func(quem: Node3D) -> void:
		_ferir(quem, dano, {"atordoamento": 0.6})
		EfeitosVisuais.particulas(quem.global_position + Vector3(0, 1.2, 0), deck.cor_primaria, 12, 3.0, 0.12, 0.5, -8.0, false)
		Audio.tocar_em("mordida_do_shape", quem.global_position, -6.0))


## Lava: o corrimão esquenta quem está perto.
func _brasa() -> void:
	if _recarga > 0.0:
		return
	_recarga = _valor("intervalo")
	var dps := _dano_da_manobra * _valor("dps")
	var pegou := false
	for alvo in _alvos(jogador.global_position, _valor("raio")):
		if alvo.has_method("aplicar_queimadura") and tem_orcamento():
			alvo.aplicar_queimadura(dps, _valor("tempo"))
			# A queimadura não passa por dano_causado: entra no orçamento pelo que vai causar.
			dano_do_shape += dps * _valor("intervalo")
			pegou = true
	if pegou:
		usos += 1
	EfeitosVisuais.particulas(jogador.global_position + Vector3(0, 0.3, 0), Color(1.0, 0.5, 0.1), 5, 2.4, 0.08, 0.5, 2.0, true)


## TV de Tubo: no combo 6 (e a cada 6), o chiado deixa os próximos tontos.
func _chiado() -> void:
	if _combo_antes % int(_valor("combo")) != 0 or not _pronto():
		return
	for alvo in _alvos(jogador.global_position, _valor("raio")):
		_ferir(alvo, 0.5, {"atordoamento": _valor("tonto")})
	_pulsar()
	EfeitosVisuais.onda_de_impacto(jogador.global_position, _valor("raio"), Color(0.85, 0.92, 1.0), 0.35, 0.8)
	Audio.tocar("chiado_da_tv", -10.0)


## Amplificador: aterrissagem empurra um pouco mais.
func _empurrao() -> void:
	if _manobra == null or not _pronto():
		return
	for alvo in _alvos(jogador.global_position, _valor("raio")):
		var para := FuncoesAuxiliares.achatar(alvo.global_position - jogador.global_position)
		if alvo.has_method("aplicar_repulsao") and _eh_zumbi(alvo):
			alvo.aplicar_repulsao((para.normalized() if para.length() > 0.1 else Vector3.RIGHT) * _valor("forca"))
	_pulsar()
	EfeitosVisuais.onda_de_impacto(jogador.global_position, _valor("raio"), deck.cor_secundaria, 0.25, 0.5)
	Audio.tocar("impacto_grave", -14.0, 0.05, 0.8)


## Freezer: a derrapada deixa gelo no chão.
func _gelo() -> void:
	if _ultima_poca.distance_to(jogador.global_position) < _valor("raio") * 0.9 or not jogador.is_on_floor():
		return
	if _ultima_poca == Vector3.INF:
		usos += 1
	_ultima_poca = jogador.global_position
	_por_poca("gelo", jogador.global_position)


## Asfalto Vivo: cair de uma manobra difícil abre uma fenda de fogo curta para a frente.
func _fenda() -> void:
	if _manobra == null or _manobra.classe < _valor("classe_minima") or not _pronto():
		return
	var frente := FuncoesAuxiliares.achatar(jogador.velocity)
	frente = frente.normalized() if frente.length() > 0.5 else jogador.direcao_frente()
	var ja: Array = []
	var dano := _dano_da_manobra * _valor("dano")
	for i in 3:
		var ponto := jogador.global_position + frente * _valor("comprimento") * (i + 0.6) / 3.0
		for alvo in _alvos(ponto, _valor("raio")):
			if not alvo in ja:
				ja.append(alvo)
				_ferir(alvo, dano, {"atordoamento": 0.3, "origem": ponto})
		EfeitosVisuais.particulas(ponto + Vector3(0, 0.2, 0), Color(1.0, 0.5, 0.1), 8, 3.4, 0.16, 0.6, 2.0, true)
	var rastro := _rastro()
	if rastro:
		rastro.marcar(jogador.global_position + frente * _valor("comprimento") * 0.5)
	Audio.tocar("impacto_grave", -8.0)


## Glub Pura: poça que faz zumbi escorregar.
func _gosma() -> void:
	if _manobra != null and _pronto():
		_por_poca("gosma", jogador.global_position)


func _gosma_da_manobra() -> void:
	# Manual e corrimão também pingam (quem não sai do chão não aterrissa).
	if _manobra.tipo != DadosDaManobra.Tipo.AEREA and jogador.is_on_floor() and _pronto():
		_por_poca("gosma", jogador.global_position)


## Caixão: a cada 25 abates sai um fantasma, que ataca uma vez.
func _fantasma() -> void:
	if _abates < int(_valor("abates")):
		return
	var alvo := _mais_perto(_valor("raio"))
	if alvo == null:
		return
	_abates = 0
	usos += 1
	var dano := _dano_da_manobra * _valor("dano")
	_arremessar(_modelo_do_fantasma(), alvo, 0.7, 2.4, func(quem: Node3D) -> void:
		_ferir(quem, dano, {"atordoamento": 0.8, "repulsao": 6.0})
		EfeitosVisuais.onda_de_impacto(quem.global_position, 2.0, Color(0.7, 1.0, 0.86), 0.35, 0.8))
	Audio.tocar("maldita", -12.0, 0.0, 1.5)


## Boca do Inferno: do combo 10 em diante, cada manobra morde o zumbi mais perto.
func _mordida() -> void:
	if _combo_antes + 1 < int(_valor("combo")):
		return
	var alvo := _mais_perto(_valor("raio"))
	if alvo == null or not _pronto():
		return
	_pulsar()
	_ferir(alvo, _dano_da_manobra * _valor("dano"), {"atordoamento": 0.4})
	EfeitosVisuais.particulas(alvo.global_position + Vector3(0, 1.0, 0), Color(1.0, 0.3, 0.1), 12, 4.0, 0.12, 0.45, -6.0, true)
	Audio.tocar("rugido_do_shape" if _combo_antes + 1 == int(_valor("combo")) else "mordida_do_shape", -5.0)


## O Prazo: combo que chega a 12 dá a badalada (explosão pequena e mais tempo de combo).
func _badalada() -> void:
	if _combo_antes != int(_valor("combo")) or not _pronto():
		return
	_ferir_area(jogador.global_position, _valor("raio"), _dano_da_manobra * _valor("dano"), {"repulsao": 5.0})
	jogador.combos.tempo_restante += _valor("janela")
	jogador.combos.janela_total = maxf(jogador.combos.janela_total, jogador.combos.tempo_restante)
	_pulsar()
	EfeitosVisuais.explosao(jogador.global_position, _valor("raio"), Color(1.0, 0.86, 0.45))
	Audio.tocar("badalada_do_shape", -4.0, 0.0)


## Os `quantos` alvos mais perto do skatista.
func _mais_pertos(raio: float, quantos: int) -> Array:
	var lista := _alvos(jogador.global_position, raio)
	lista.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return a.global_position.distance_squared_to(jogador.global_position) < b.global_position.distance_squared_to(jogador.global_position))
	return lista.slice(0, quantos)


func _empurrar(alvo: Node3D, forca: float) -> void:
	if not _eh_zumbi(alvo):
		return
	var para := FuncoesAuxiliares.achatar(alvo.global_position - jogador.global_position)
	alvo.aplicar_repulsao((para.normalized() if para.length() > 0.1 else Vector3.RIGHT) * forca)


## Mola de Colchão: cair de um pulo alto quica todo mundo em volta.
func _quique() -> void:
	if _manobra == null or _tempo_no_ar < _valor("ar") or not _pronto():
		return
	for alvo in _alvos(jogador.global_position, _valor("raio")):
		_ferir(alvo, 0.5, {"atordoamento": _valor("tonto")})
		_empurrar(alvo, _valor("forca"))
	_pulsar()
	EfeitosVisuais.onda_de_impacto(jogador.global_position, _valor("raio"), deck.cor_secundaria, 0.3, 0.5)
	Audio.tocar("impacto_grave", -14.0, 0.05, 1.5)


## Mandíbula: no corrimão, abocanha quem está mais perto.
func _dentada() -> void:
	if _recarga > 0.0:
		return
	_recarga = _valor("intervalo")
	var alvo := _mais_perto(_valor("raio"))
	if alvo == null:
		return
	usos += 1
	_pulsar()
	_ferir(alvo, _dano_da_manobra * _valor("dano"), {"atordoamento": 0.3})
	Audio.tocar_em("mordida_do_shape", alvo.global_position, -9.0)


## Trilho de Trem: corrimão vira linha viva e solta descarga.
func _descarga() -> void:
	if _recarga > 0.0:
		return
	_recarga = _valor("intervalo")
	var lista := _alvos(jogador.global_position, _valor("raio"))
	if lista.is_empty():
		return
	usos += 1
	for alvo in lista:
		_ferir(alvo, _dano_da_manobra * _valor("dano"), {"atordoamento": _valor("tonto")})
		EfeitosVisuais.particulas(alvo.global_position + Vector3(0, 1.0, 0), Color(0.75, 0.92, 1.0), 5, 2.6, 0.07, 0.3, 0.0, true)
	_pulsar()
	Audio.tocar("raio", -14.0)


## Mãos de Zumbi: ao cair, mãos seguram os pés dos mais próximos.
func _agarrao() -> void:
	if _manobra == null or _recarga > 0.0:
		return
	var lista := _mais_pertos(_valor("raio"), int(_valor("quantos")))
	if lista.is_empty() or not _pronto():
		return
	for alvo in lista:
		_ferir(alvo, _dano_da_manobra * _valor("dano"), {"atordoamento": _valor("tonto")})
		EfeitosVisuais.particulas(alvo.global_position + Vector3(0, 0.2, 0), Color(0.42, 0.32, 0.22), 7, 2.2, 0.1, 0.5, -6.0, false)
	_pulsar()


## Algema: a corrente arrebenta no combo 10 e chicoteia; depois, a cada quatro manobras.
func _corrente() -> void:
	var quebra := int(_valor("combo"))
	if _combo_antes < quebra or (_combo_antes - quebra) % int(_valor("cada")) != 0:
		return
	usos += 1
	for alvo in _mais_pertos(_valor("raio"), int(_valor("quantos"))):
		_ferir(alvo, _dano_da_manobra * _valor("dano"), {"repulsao": 4.0, "atordoamento": 0.3})
		EfeitosVisuais.faiscas(alvo.global_position + Vector3(0, 1.0, 0), Color(0.86, 0.88, 0.96), 6)
	_pulsar()
	EfeitosVisuais.onda_de_impacto(jogador.global_position, _valor("raio"), deck.cor_primaria, 0.3, 0.5)
	Audio.tocar("impacto_grave", -10.0, 0.0, 1.9 if _combo_antes == quebra else 1.5)


## Globo de Festa: o reflexo pega três zumbis, que param para olhar.
func _reflexo() -> void:
	if _manobra.classe < _valor("classe_minima") or _recarga > 0.0:
		return
	var lista := _mais_pertos(_valor("raio"), int(_valor("quantos")))
	if lista.is_empty() or not _pronto():
		return
	var cores := [Color(1.0, 0.5, 0.75), Color(0.45, 0.85, 1.0), Color(1.0, 0.9, 0.45)]
	for i in lista.size():
		_ferir(lista[i], 0.5, {"atordoamento": _valor("tonto")})
		EfeitosVisuais.particulas(lista[i].global_position + Vector3(0, 1.6, 0), cores[i % 3], 6, 1.4, 0.09, 0.5, 0.0, true)


## Hélice de Ventilador: a derrapada sopra quem está perto.
func _vento() -> void:
	if _recarga > 0.0:
		return
	var lista := _alvos(jogador.global_position, _valor("raio"))
	if lista.is_empty() or not _pronto():
		return
	for alvo in lista:
		_empurrar(alvo, _valor("forca"))
	EfeitosVisuais.poeira(jogador.global_position, 8)


## Planeta: quem fica tempo no ar cai com peso e puxa os zumbis para perto.
func _orbita() -> void:
	if _manobra == null or _tempo_no_ar < _valor("ar") or _recarga > 0.0:
		return
	var lista := _alvos(jogador.global_position, _valor("raio"))
	if lista.is_empty() or not _pronto():
		return
	for alvo in lista:
		_ferir(alvo, _dano_da_manobra * _valor("dano"), {"atordoamento": 0.5})
		if FuncoesAuxiliares.distancia_horizontal(alvo.global_position, jogador.global_position) > 2.0:
			_empurrar(alvo, -_valor("forca"))
	EfeitosVisuais.onda_de_impacto(jogador.global_position, _valor("raio"), deck.cor_primaria, 0.4, 0.5)


## Glub Efervescente: larga uma pastilha que estoura pouco depois.
func _efervescer() -> void:
	if (_manobra == null and not jogador.esquivando()) or not _pronto():
		return
	var onde := jogador.global_position
	var raio := _valor("raio")
	var dano := _dano_da_manobra * _valor("dano")
	var cor := deck.cor_primaria
	EfeitosVisuais.particulas(onde + Vector3(0, 0.1, 0), cor.lightened(0.3), 6, 1.2, 0.08, _valor("espera"), 1.5, false)
	await get_tree().create_timer(_valor("espera"), false).timeout
	if not is_instance_valid(jogador) or not is_inside_tree() or _pecas.is_empty():
		return
	_ferir_area(onde, raio, dano, {"atordoamento": 0.3, "cor": cor})
	EfeitosVisuais.onda_de_impacto(onde, raio, cor, 0.25, 0.5)
	EfeitosVisuais.particulas(onde + Vector3(0, 0.3, 0), cor, 10, 3.2, 0.1, 0.5, -5.0, false)


## Olho: do combo 5 em diante, encara o zumbi mais perto, que trava.
func _encarada() -> void:
	if _combo_antes + 1 < int(_valor("combo")) or _recarga > 0.0:
		return
	var alvo := _mais_perto(_valor("raio"))
	if alvo == null or not _pronto():
		return
	_pulsar()
	_ferir(alvo, _dano_da_manobra * _valor("dano"), {"atordoamento": _valor("tonto")})
	EfeitosVisuais.particulas(alvo.global_position + Vector3(0, 1.5, 0), deck.cor_primaria, 7, 1.6, 0.08, 0.4, 0.0, true)


func _pulsar() -> void:
	if _vivas():
		_vivas().pulso = 1.0
	var vida := _vida()
	if vida:
		vida.pulso = 1.0


# --- Coisas que saem do shape --------------------------------------------------------------------------------------
## Vai do skate até o alvo num arco e some depois de acertar.
func _arremessar(modelo: Node3D, alvo: Node3D, duracao: float, altura: float, ao_chegar: Callable) -> void:
	var pai := EfeitosVisuais.container(get_tree())
	if pai == null:
		return
	pai.add_child(modelo)
	var de := jogador.global_position + Vector3(0, 0.3, 0)
	modelo.global_position = de
	var t := modelo.create_tween()
	t.tween_method(func(k: float) -> void:
		if not is_instance_valid(alvo) or not alvo.is_inside_tree():
			return
		var ate := alvo.global_position + Vector3(0, 1.2, 0)
		modelo.global_position = de.lerp(ate, k) + Vector3(0, altura * 4.0 * k * (1.0 - k), 0)
		modelo.rotation = Vector3(-lerpf(0.9, -0.9, k), atan2(ate.x - de.x, ate.z - de.z), 0), 0.0, 1.0, duracao)
	t.tween_callback(func() -> void:
		if is_instance_valid(alvo) and alvo.is_inside_tree() and is_instance_valid(self):
			ao_chegar.call(alvo))
	t.tween_property(modelo, "scale", Vector3.ONE * 0.01, 0.15)
	t.tween_callback(modelo.queue_free)


static var _malhas := {}


func _modelo_do_peixe() -> Node3D:
	if not _malhas.has("peixe"):
		var m := MalhaLowPoly.new()
		m.esfera(Vector3.ZERO, Vector3(0.11, 0.14, 0.22), Color(0.55, 0.78, 0.4), 7, 5)
		m.prisma(PackedVector2Array([Vector2(-0.18, 0), Vector2(-0.38, 0.15), Vector2(-0.32, 0), Vector2(-0.38, -0.12)]), 0.04, Color(0.98, 0.56, 0.2))
		for x: float in [-0.09, 0.09]:
			m.esfera(Vector3(x, 0.05, 0.12), Vector3.ONE * 0.05, Color(0.98, 0.96, 0.8), 6, 4)
			m.esfera(Vector3(x * 1.4, 0.05, 0.14), Vector3.ONE * 0.022, Color(0.06, 0.05, 0.05), 5, 3)
		for x: float in [-0.04, 0.0, 0.04]:
			m.caixa(Vector3(x, -0.05, 0.2), Vector3(0.025, 0.05, 0.02), Color(0.98, 0.97, 0.9))
		_malhas["peixe"] = m.construir(Materiais.personagem())
	return _instancia_de("peixe", null)


func _modelo_do_fantasma() -> Node3D:
	if not _malhas.has("fantasma"):
		var m := MalhaLowPoly.new()
		var pano := Color.WHITE
		m.esfera(Vector3(0, 0.3, 0), Vector3(0.3, 0.32, 0.28), pano, 8, 5)
		m.cilindro(Vector3(0, -0.45, 0), 0.38, 0.75, 8, pano, Vector3.ZERO, 0.29)
		for x: float in [-0.12, 0.12]:
			m.esfera(Vector3(x, 0.34, 0.25), Vector3(0.05, 0.08, 0.04), Color(0.05, 0.1, 0.08), 5, 4)
		m.esfera(Vector3(0, 0.16, 0.27), Vector3(0.07, 0.09, 0.03), Color(0.05, 0.1, 0.08), 5, 4)
		_malhas["fantasma"] = m.construir()
	var material := Materiais.translucido(Color(0.75, 1.0, 0.88, 0.62), false).duplicate() as StandardMaterial3D
	material.vertex_color_use_as_albedo = true
	return _instancia_de("fantasma", material)


static func _instancia_de(nome: String, material: Material) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = _malhas[nome]
	no.material_override = material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return no


# --- Poças (gelo e gosma) ----------------------------------------------------------------------------------------------
func _por_poca(tipo: String, onde: Vector3) -> void:
	var poca: Dictionary
	if _pocas.size() < MAXIMO_POCAS:
		var no := MeshInstance3D.new()
		no.top_level = true
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(no)
		poca = {"no": no}
		_pocas.append(poca)
	else:
		poca = _pocas[_proxima_poca]
		_proxima_poca = (_proxima_poca + 1) % MAXIMO_POCAS
	var no: MeshInstance3D = poca["no"]
	no.mesh = _malha_da_poca()
	no.material_override = _material_da_poca(tipo)
	no.global_position = onde + Vector3(0, 0.025, 0)
	no.rotation.y = randf() * TAU
	no.scale = Vector3(_valor("raio"), 1.0, _valor("raio"))
	no.visible = true
	poca.merge({"tipo": tipo, "resta": _valor("tempo"), "raio": _valor("raio"), "centro": onde, "pegos": {}, "lento": _valor("lento", 0.5), "tonto": _valor("tonto")}, true)


static func _malha_da_poca() -> Mesh:
	if not _malhas.has("poca"):
		var m := MalhaLowPoly.new()
		var antes := Vector3.ZERO
		for i in 19:
			var a := TAU * (i % 18) / 18.0
			var p := Vector3(cos(a), 0, sin(a)) * (0.86 + 0.14 * sin(a * 5.0) * cos(a * 2.0))
			if i > 0:
				m.triangulo(Vector3.ZERO, p, antes, Color.WHITE)
			antes = p
		_malhas["poca"] = m.construir()
	return _malhas["poca"]


static func _material_da_poca(tipo: String) -> Material:
	return Materiais.translucido(Color(0.7, 0.93, 1.0, 0.5) if tipo == "gelo" else Color(0.42, 0.9, 0.2, 0.62), false)


func _cuidar_das_pocas(delta: float) -> void:
	_tempo_das_pocas -= delta
	var conferir := _tempo_das_pocas <= 0.0
	if conferir:
		_tempo_das_pocas = INTERVALO_DAS_POCAS
	for p in _pocas:
		if float(p["resta"]) <= 0.0:
			continue
		p["resta"] = float(p["resta"]) - delta
		var no: MeshInstance3D = p["no"]
		no.visible = float(p["resta"]) > 0.0
		var some := float(p["raio"]) * clampf(float(p["resta"]) / 0.5, 0.05, 1.0)
		no.scale = Vector3(some, 1.0, some)
		if not conferir or not no.visible:
			continue
		for alvo in _alvos(p["centro"], p["raio"]):
			if not _eh_zumbi(alvo):
				continue
			if p["tipo"] == "gelo":
				alvo.apressar(p["lento"], INTERVALO_DAS_POCAS * 1.6)
			elif not (p["pegos"] as Dictionary).has(alvo.get_instance_id()):
				# Escorrega uma vez por poça: perde o pé e desliza para o lado em que ia.
				p["pegos"][alvo.get_instance_id()] = true
				_ferir(alvo, 0.5, {"atordoamento": p["tonto"]})
				var ia := FuncoesAuxiliares.achatar(alvo.velocity)
				alvo.aplicar_repulsao((ia.normalized() if ia.length() > 0.2 else Vector3(randf() - 0.5, 0, randf() - 0.5).normalized()) * 5.0)
