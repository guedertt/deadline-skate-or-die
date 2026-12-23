class_name CaminhoDasFitas
## Como cada fita (manobra ou golpe) se consegue e quais estão mais perto de sair. A fita é chamada pelo alvo:
## "manobra:<id>" ou "golpe:<id>". Os dados vêm de ferramentas/fitas_e_efeitos.py.

const NIVEIS := ["", "BRONZE", "PRATA", "OURO"]
const CORES_DO_DOMINIO := [Color.WHITE, Color("c9803f"), Color("cfd8e0"), Color("ffcf3a")]


static func todas() -> Array[DadosDeMovimento]:
	var lista: Array[DadosDeMovimento] = []
	lista.assign(BancoDeDados.manobras() + BancoDeDados.golpes())
	return lista


static func alvo(m: DadosDeMovimento) -> String:
	return ("manobra:%s" if m is DadosDaManobra else "golpe:%s") % m.get("id")


static func movimento(qual: String) -> DadosDeMovimento:
	var id := StringName(qual.get_slice(":", 1))
	return BancoDeDados.manobra(id) if qual.begins_with("manobra:") else BancoDeDados.golpe(id)


static func liberada(m: DadosDeMovimento) -> bool:
	return Salvamento.manobra_desbloqueada(m) if m is DadosDaManobra else Salvamento.golpe_desbloqueado(m)


static func conquista(m: DadosDeMovimento) -> DadosDaConquista:
	return BancoDeDados.conquista(StringName(m.forma.get_slice(":", 1))) if m.forma.begins_with("conquista:") else null


## Fita que se ganha em `forma` ("fita:pizzaria", "bonus:show_de_manobras", "chefe:glubao"). Nula se não há ou já é dele.
static func do_lugar(forma: String) -> DadosDeMovimento:
	for m in todas():
		if m.forma == forma:
			return null if Salvamento.tem_fita(alvo(m)) else m
	return null


## Entrega a fita do lugar, se ainda falta.
static func entregar(forma: String) -> bool:
	var m := do_lugar(forma)
	return m != null and Salvamento.ganhar_fita(alvo(m))


static func como(m: DadosDeMovimento) -> String:
	var c := conquista(m)
	if c == null:
		return m.como
	# A descrição da conquista termina dizendo o que ela libera; aqui basta o que fazer.
	return "%s: %s" % [c.nome, c.descricao.split(" Libera ")[0]]


## [feito, meta]; meta 0 = não se conta (fita escondida, pista bônus, chefe).
static func progresso(m: DadosDeMovimento) -> Array:
	var c := conquista(m)
	if c:
		return [minf(Salvamento.valor_da_conquista(c), c.meta), c.meta]
	if m.forma == "desafio":
		var meta := int(m.desafio["meta"])
		return [mini(Salvamento.progresso_do_desafio(alvo(m)), meta), meta]
	return [0, 0]


static func contagem(m: DadosDeMovimento) -> String:
	var c := conquista(m)
	if c:
		return FichaDeMovimento.contagem(c)
	var p := progresso(m)
	return "%d / %d" % p if int(p[1]) > 0 else ""


## Dá para ir atrás dela agora? Desafio pede as fitas de que depende; lugar e chefe pedem a fase alcançada.
static func ao_alcance(m: DadosDeMovimento) -> bool:
	if liberada(m) or m.forma in ["inicial", "skatista", ""]:
		return false
	var dono: StringName = m.get("personagem")
	if dono != &"" and String(dono) != Salvamento._personagem_em_jogo():
		return false
	var onde := m.forma.get_slice(":", 1)
	match m.forma.get_slice(":", 0):
		"desafio":
			for id: String in m.desafio["com"]:
				if not liberada(BancoDeDados.manobra(StringName(id)) if m is DadosDaManobra else BancoDeDados.golpe(StringName(id))):
					return false
			return true
		"fita":
			return _chegou_na_fase(onde)
		"chefe":
			for f: DadosDaFase in BancoDeDados.fases():
				if String(f.chefe) == onde:
					return _chegou_na_fase(String(f.id))
		"bonus":
			return MapaDaCorrida.alcancaveis().has(onde) if Corrida.ativa else false
		"conquista":
			return true
	return false


static func _chegou_na_fase(id: String) -> bool:
	var i := BancoDeDados.indice_da_fase(id)
	return i == 0 or Salvamento.fase_vencida(id) or Salvamento.fase_vencida(String(BancoDeDados.fase(i - 1).id))


## De 1 a `quantas` fitas mais perto de sair: primeiro as que já andaram, depois a mais fácil. A da fase em que o
## jogador está passa na frente das outras de lugar.
static func proximas(quantas := 3) -> Array[DadosDeMovimento]:
	var lista: Array[DadosDeMovimento] = []
	for m in todas():
		if ao_alcance(m):
			lista.append(m)
	lista.sort_custom(func(a: DadosDeMovimento, b: DadosDeMovimento) -> bool: return _perto(a) > _perto(b))
	return lista.slice(0, quantas)


static func _perto(m: DadosDeMovimento) -> float:
	var p := progresso(m)
	var valor := -0.1 * int(m.get("classe"))
	if float(p[1]) > 0.0:
		return valor + float(p[0]) / float(p[1])
	var aqui := String(Corrida.dados_da_fase().id) if Corrida.ativa else ""
	return valor + (0.45 if m.forma.get_slice(":", 1) == aqui or m.forma == "chefe:%s" % (Corrida.dados_da_fase().chefe if Corrida.ativa else "") else 0.1)


# --- Domínio ---------------------------------------------------------------------------------------------
## 0 = nenhum, 1 bronze, 2 prata, 3 ouro. Só muda o desenho: nenhum número de combate lê isto.
static func dominio(m: DadosDeMovimento) -> int:
	return dominio_com(int(m.get("classe")), Salvamento.usos_da_fita(alvo(m)))


static func dominio_com(classe: int, usos: int) -> int:
	var bal := BancoDeDados.balanceamento()
	var nivel := 0
	for tabela: PackedInt32Array in [bal.dominio_bronze, bal.dominio_prata, bal.dominio_ouro]:
		if usos >= tabela[clampi(classe, 1, tabela.size()) - 1]:
			nivel += 1
	return nivel


## Usos que faltam para o próximo nível: [usos, meta] (meta 0 = já é ouro).
static func rumo_ao_dominio(m: DadosDeMovimento) -> Array:
	var bal := BancoDeDados.balanceamento()
	var usos := Salvamento.usos_da_fita(alvo(m))
	var nivel := dominio(m)
	if nivel >= 3:
		return [usos, 0]
	var tabela: PackedInt32Array = [bal.dominio_bronze, bal.dominio_prata, bal.dominio_ouro][nivel]
	return [usos, tabela[clampi(int(m.get("classe")), 1, tabela.size()) - 1]]
