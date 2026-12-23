class_name DesafiosDasFitas
extends Node
## Dentro da fase: conta o que cada desafio pede, entrega a fita quando ele fecha (uma por vez) e conta os usos para
## o domínio. Fica no Jogador; quem avisa é o SistemaDeCombate (manobra) e a LutaAPe (golpe).

## Folga mínima entre duas fitas de desafio (s): a segunda sai na manobra seguinte.
const FOLGA := 4.0

@onready var jogador: Jogador = get_parent()

var _faltam: Array[DadosDeMovimento] = []
## Desafios "mesmo combo" já contados neste combo (ou nesta sequência de golpes).
var _contados := {}
var _golpes_da_sequencia: PackedStringArray = []
var _ultima := -INF


func _ready() -> void:
	_listar()
	Eventos.fita_nova.connect(_ao_ganhar)
	Eventos.combo_finalizado.connect(func(_c, _p, _i) -> void: _contados.clear())


func _listar() -> void:
	_faltam.assign(CaminhoDasFitas.todas().filter(func(m: DadosDeMovimento) -> bool:
		return m.forma == "desafio" and not Salvamento.tem_fita(CaminhoDasFitas.alvo(m))))


func _ao_ganhar(alvo: String) -> void:
	_listar()
	jogador.manobras.atualizar_disponiveis()
	var m := CaminhoDasFitas.movimento(alvo)
	if m == null:
		return
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "FITA NOVA: %s" % String(m.get("nome")).to_upper(),
		{"fixo": true, "grande": true, "duracao": 3.0, "cor": FuncoesAuxiliares.cor_viva_da_classe(int(m.get("classe")))})
	Audio.tocar("nivel_acima", -5.0, 0.0, 1.15)


func ao_manobrar(manobra: DadosDaManobra, acertos: int) -> void:
	_usar(manobra)
	_conferir(true, String(manobra.id), jogador.combos.ids, jogador.combos.contagem, acertos)


func ao_golpear(golpe: DadosDoGolpe, acertos: int, sequencia: int) -> void:
	_usar(golpe)
	if sequencia <= 1:
		_golpes_da_sequencia.clear()
		_contados.clear()
	_golpes_da_sequencia.append(String(golpe.id))
	_conferir(false, String(golpe.id), _golpes_da_sequencia, sequencia, acertos)


func _conferir(de_skate: bool, feito: String, seguidos: PackedStringArray, contagem: int, acertos: int) -> void:
	var pronta: DadosDeMovimento = null
	for m in _faltam:
		if (m is DadosDaManobra) != de_skate:
			continue
		var alvo := CaminhoDasFitas.alvo(m)
		if cumpre(m.desafio, feito, seguidos, contagem, acertos) and not (m.desafio["tipo"] == "mesmo_combo" and _contados.has(alvo)):
			_contados[alvo] = true
			Salvamento.somar_no_desafio(alvo)
		if pronta == null and Salvamento.progresso_do_desafio(alvo) >= int(m.desafio["meta"]):
			pronta = m
	if pronta and jogador.tempo - _ultima > FOLGA:
		_ultima = jogador.tempo
		Salvamento.ganhar_fita(CaminhoDasFitas.alvo(pronta))


## O que acabou de ser feito conta para este desafio? `seguidos` já traz o que foi feito por último.
static func cumpre(d: Dictionary, feito: String, seguidos: PackedStringArray, contagem: int, acertos: int) -> bool:
	var com: PackedStringArray = d["com"]
	match String(d["tipo"]):
		"acertar":
			return feito in com and contagem >= int(d.get("combo", 1))
		"zumbis":
			return feito in com and acertos >= int(d["zumbis"])
		"seguidas":
			# O pulo entre as duas não quebra a linha: quem anda sempre dá um Ollie antes da próxima.
			var sem_pulo := PackedStringArray(Array(seguidos).filter(func(id: String) -> bool: return id != "ollie" or "ollie" in com))
			return feito == com[com.size() - 1] and sem_pulo.size() >= com.size() and sem_pulo.slice(-com.size()) == com
		"mesmo_combo":
			return feito in com and Array(com).all(func(id: String) -> bool: return id in seguidos)
	return false


func _usar(m: DadosDeMovimento) -> void:
	var alvo := CaminhoDasFitas.alvo(m)
	var antes := CaminhoDasFitas.dominio(m)
	Salvamento.contar_uso(alvo)
	var agora := CaminhoDasFitas.dominio(m)
	if agora > antes:
		Eventos.dominio_subiu.emit(alvo, agora)
		Eventos.aviso.emit(CentralDeAvisos.Tipo.MANOBRA, "%s DE %s!" % [String(m.get("nome")).to_upper(), CaminhoDasFitas.NIVEIS[agora]],
			{"cor": CaminhoDasFitas.CORES_DO_DOMINIO[agora]})
		Audio.tocar("estrela", -6.0, 0.0, 0.9 + 0.15 * agora)
