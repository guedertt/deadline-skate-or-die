class_name FichaDeMovimento
extends RefCounted
## O que o menu de fitas sabe sobre um movimento: nome, teclas, cor da classe, se está bloqueado e as
## três linhas curtas da ficha. Serve para golpe a pé, manobra, combo especial e controle.

const LINHAS := 3
## Nome da contagem de cada estatística ("37 / 50 abates"). Vale o começo da chave.
const UNIDADES := [["abates_a_pe", "abates a pé"], ["abates", "abates"], ["golpes_a_pe", "golpes certos"], ["grinds", "grinds"],
	["latinhas", "latinhas"], ["manobras_fortes", "manobras Insanas ou Lendárias"], ["manobras", "manobras"], ["melhor_combo", "no combo"],
	["melhor_sequencia", "golpes seguidos"], ["minichefes", "minichefes"], ["chefes", "chefes"], ["combos", "combos"],
	["elites", "elites"], ["fases_concluidas", "fases"], ["teimosias", "Teimosias"], ["variedade", "manobras diferentes"],
	["tempo_jogado", "segundos de rua"], ["vitorias", "vitórias"]]

var tipo := ""
var recurso: Resource
var nome := ""
var tokens: PackedStringArray = PackedStringArray()
var classe := 0
var cor := Constantes.COR_PAPEL
var bloqueado := false
var linhas: PackedStringArray = PackedStringArray()
## Só nos controles: ação do InputMap.
var acao := ""
## Só nas bloqueadas: o que falta e a contagem.
var como_liberar := ""
var progresso := ""


## Tem demonstração na filmadora?
func tem_fita() -> bool:
	return recurso != null


func nome_na_fita() -> String:
	return "???" if bloqueado else nome.to_upper()


func texto_do_botao() -> String:
	return "VER GOLPE" if tipo == "golpe" else ("VER COMBO" if tipo == "combo" else "VER MANOBRA")


static func do_golpe(g: DadosDoGolpe) -> FichaDeMovimento:
	var f := FichaDeMovimento.new()
	f.tipo = "golpe"
	f.recurso = g
	f.nome = g.nome
	f.tokens = g.sequencia
	f.classe = g.classe
	f.cor = FuncoesAuxiliares.cor_viva_da_classe(g.classe)
	# As teclas já estão na fita: tira o "→ → SOCO: " do começo.
	var texto := g.descricao
	var corte := texto.find(": ")
	if corte > 0 and corte < 24:
		texto = texto.substr(corte + 2)
	var partes: PackedStringArray = ["DANO %d" % roundi(BancoDeDados.balanceamento().dano_pancada_a_pe * g.dano),
		"ALCANCE %s m%s" % [FuncoesAuxiliares.numero_com_virgula(g.alcance), " EM VOLTA" if g.em_area else ""]]
	if g.lancamento > 0.0:
		partes.append("JOGA PRO ALTO")
	if g.atordoamento > 0.0:
		partes.append("ATORDOA %s s" % FuncoesAuxiliares.numero_com_virgula(g.atordoamento))
	f.linhas = [_maiuscula(texto), " · ".join(partes)]
	if g.personagem != &"":
		f.linhas.append("SÓ " + _dono(g.personagem))
	elif g.com_shape:
		f.linhas.append("BATE COM O SHAPE")
	f._trancar(not Salvamento.golpe_desbloqueado(g), "golpe", g.id)
	return f


static func da_manobra(m: DadosDaManobra) -> FichaDeMovimento:
	var f := FichaDeMovimento.new()
	f.tipo = "manobra"
	f.recurso = m
	f.nome = m.nome
	f.tokens = PackedStringArray(["P"]) if m.tipo == DadosDaManobra.Tipo.OLLIE else m.sequencia
	f.classe = m.classe
	f.cor = FuncoesAuxiliares.cor_viva_da_classe(m.classe)
	var bal := BancoDeDados.balanceamento()
	var dano: float = bal.dano_por_classe[clampi(m.classe - 1, 0, bal.dano_por_classe.size() - 1)] * m.multiplicador_dano
	var familia: String = DadosDaManobra.DESCRICAO_DO_PAPEL[m.familia()]
	f.linhas = [m.descricao, "DANO %d · %s PONTOS · %s — %s" % [roundi(dano), FuncoesAuxiliares.formatar_numero(m.pontos), m.nome_da_familia(), familia]]
	if m.tipo == DadosDaManobra.Tipo.GRIND:
		f.linhas.append("Perto de corrimão ou borda. Pendeu? Um toque para o lado contrário.")
	elif m.tipo == DadosDaManobra.Tipo.SOLO:
		f.linhas.append(TeclaDeSucata.com_teclas("No chão, andando. Segure o equilíbrio com {mover_frente} e {mover_tras}."))
	elif m.eh_maldita():
		f.linhas.append("No ar, com combo de %d ou mais. Errou a sequência ou tocou o chão no meio: queda feia." % SistemaDeManobras.COMBO_DA_MALDITA)
	elif m.eh_mista():
		f.linhas.append("O primeiro botão já solta uma manobra; termine o resto antes de ela acabar.")
	f._trancar(not Salvamento.manobra_desbloqueada(m), "manobra", m.id)
	return f


static func do_combo(c: DadosDoComboEspecial) -> FichaDeMovimento:
	var f := FichaDeMovimento.new()
	f.tipo = "combo"
	f.recurso = c
	f.nome = c.nome
	f.cor = c.cor
	f.classe = 4
	var nomes: PackedStringArray = []
	for id in c.sequencia:
		var m := BancoDeDados.manobra(StringName(id))
		nomes.append(m.nome if m else String(id))
	f.linhas = [c.descricao, "DANO ×%s · +%s PONTOS" % [FuncoesAuxiliares.numero_com_virgula(c.multiplicador_dano), FuncoesAuxiliares.formatar_numero(c.bonus_pontos)],
		" › ".join(nomes) if not nomes.is_empty() else "%d manobras seguidas, quaisquer." % c.contagem_minima]
	return f


static func do_controle(nova_acao: String, texto: String) -> FichaDeMovimento:
	var f := FichaDeMovimento.new()
	f.tipo = "controle"
	f.nome = texto
	f.acao = nova_acao
	f.cor = Constantes.COR_CIANO
	f.linhas = ["Tecla atual: %s. Troque em Opções › Controles." % Configuracoes.texto_da_acao(nova_acao),
		"No skate: %s FLIP · %s GIRO · %s GRIND · %s MALDITA." % [Configuracoes.texto_da_acao("manobra_flip"), Configuracoes.texto_da_acao("manobra_giro"),
			Configuracoes.texto_da_acao("manobra_grind"), Configuracoes.texto_da_acao("manobra_maldita")],
		"A pé: %s SOCO · %s CHUTE · %s SHAPE. Direções primeiro, botão no fim." % [Configuracoes.texto_da_acao("manobra_flip"),
			Configuracoes.texto_da_acao("manobra_giro"), Configuracoes.texto_da_acao("manobra_grind")]]
	return f


func _trancar(trancada: bool, tipo_da_recompensa: String, id: StringName) -> void:
	bloqueado = trancada
	if not trancada:
		return
	var c := Salvamento.conquista_da_recompensa(tipo_da_recompensa, id)
	if c == null:
		como_liberar = "Ainda não dá para liberar."
		linhas = [como_liberar]
		return
	como_liberar = c.descricao
	progresso = contagem(c)
	linhas = ["PARA LIBERAR: " + c.descricao, progresso]


## "37 / 50 abates"
static func contagem(c: DadosDaConquista) -> String:
	var unidade := ""
	for par: Array in UNIDADES:
		if c.estatistica.begins_with(par[0]):
			unidade = " " + String(par[1])
			break
	return "%s / %s%s" % [FuncoesAuxiliares.formatar_numero(int(minf(Salvamento.valor_da_conquista(c), c.meta))),
		FuncoesAuxiliares.formatar_numero(int(c.meta)), unidade]


static func _dono(id: StringName) -> String:
	var p := BancoDeDados.personagem(id)
	return (p.nome if p else String(id)).to_upper()


static func _maiuscula(texto: String) -> String:
	return texto.left(1).to_upper() + texto.substr(1)
