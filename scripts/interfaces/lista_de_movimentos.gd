class_name ListaDeMovimentos
extends Control
## Lista de golpes e manobras no estilo dos jogos de luta: categorias à esquerda (fitas VHS numa
## prateleira 3D, ver PrateleiraDeFitas), comandos
## (ícones das teclas reais, respeitando teclas redefinidas) no meio e, à direita, os detalhes
## do movimento escolhido — inclusive COMO LIBERAR o que ainda está bloqueado (conquista e
## progresso). Usada no TAB durante o jogo, na pausa e nas configurações.

signal voltar_pedido

const CATEGORIAS := [
	["pe", "GOLPES A PÉ", "hand"],
	["aereas", "MANOBRAS", "arrow_rotate"],
	["chao", "GRIND E MANUAL", "tag_infinite"],
	["especiais", "COMBOS ESPECIAIS", "fire"],
	["controles", "CONTROLES", "book_open"],
]
const ACOES_BASICAS := [
	["mover_frente", "Remar / andar para frente"], ["mover_tras", "Frear / ré"], ["mover_esquerda", "Virar à esquerda"],
	["mover_direita", "Virar à direita"], ["pular", "Ollie / pulo"], ["acelerar", "Remada forte / correr"],
	["frear", "Frear / Rolar a pé"], ["alternar_skate", "Subir / descer do skate"], ["interagir", "Interagir"], ["pausar", "Pausar"],
]

var categoria_inicial := "pe"
var com_botao_voltar := true
var _botoes_categoria: Dictionary = {}
var _prateleira: PrateleiraDeFitas
var _titulo_categoria: TituloPixo
var _linhas: VBoxContainer
var _rolagem: ScrollContainer
var _detalhe: VBoxContainer
var _linha_atual: Button
var _categoria := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	_montar()
	mostrar_categoria(categoria_inicial)


func _montar() -> void:
	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 26)
	add_child(margem)
	var colunas := HBoxContainer.new()
	colunas.add_theme_constant_override("separation", 18)
	margem.add_child(colunas)

	# Categorias.
	var esquerda := VBoxContainer.new()
	esquerda.custom_minimum_size = Vector2(250, 0)
	esquerda.add_theme_constant_override("separation", 10)
	colunas.add_child(esquerda)
	var titulo := TemaDaInterface.titulo_pixo("LISTA DE GOLPES", 34, Constantes.COR_AMARELO)
	esquerda.add_child(titulo)
	esquerda.add_child(TemaDaInterface.espacador(6))
	_prateleira = PrateleiraDeFitas.new()
	for c in CATEGORIAS:
		_prateleira.categorias.append([c[0], c[1]])
	_prateleira.escolhida.connect(mostrar_categoria)
	esquerda.add_child(_prateleira)
	_botoes_categoria = _prateleira.botoes
	var vao := Control.new()
	vao.size_flags_vertical = Control.SIZE_EXPAND_FILL
	esquerda.add_child(vao)
	esquerda.add_child(_resumo_de_liberados())
	if com_botao_voltar:
		esquerda.add_child(TemaDaInterface.botao("VOLTAR", func(): voltar_pedido.emit(), 20))

	# Lista.
	var meio := VBoxContainer.new()
	meio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meio.add_theme_constant_override("separation", 6)
	colunas.add_child(meio)
	_titulo_categoria = TemaDaInterface.titulo_pixo("", 40, Constantes.COR_ROSA)
	_titulo_categoria.centralizado = false
	meio.add_child(_titulo_categoria)
	var moldura := TemaDaInterface.painel(Color(0.06, 0.06, 0.06, 0.9))
	moldura.size_flags_vertical = Control.SIZE_EXPAND_FILL
	meio.add_child(moldura)
	_rolagem = ScrollContainer.new()
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	moldura.add_child(_rolagem)
	_linhas = VBoxContainer.new()
	_linhas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_linhas.add_theme_constant_override("separation", 2)
	_rolagem.add_child(_linhas)

	# Detalhes.
	var direita := TemaDaInterface.painel(Color(0.1, 0.1, 0.1, 0.95), Constantes.COR_TINTA)
	direita.custom_minimum_size = Vector2(360, 0)
	colunas.add_child(direita)
	_detalhe = VBoxContainer.new()
	_detalhe.add_theme_constant_override("separation", 10)
	direita.add_child(_detalhe)


func _resumo_de_liberados() -> Control:
	var total := 0
	var liberados := 0
	for m in BancoDeDados.manobras():
		if not _do_skatista(m):
			continue
		total += 1
		liberados += 1 if Salvamento.manobra_desbloqueada(m) else 0
	for g in BancoDeDados.golpes():
		if not _do_skatista(g):
			continue
		total += 1
		liberados += 1 if Salvamento.golpe_desbloqueado(g) else 0
	var caixa := VBoxContainer.new()
	caixa.add_child(TemaDaInterface.rotulo_marcador("LIBERADOS", 16, Constantes.COR_TEXTO_SECUNDARIO))
	caixa.add_child(TemaDaInterface.rotulo_pixo("%d / %d" % [liberados, total], 30, Constantes.COR_VERDE_SPRAY, 6))
	var barra := BarraSpray.criar(Constantes.COR_VERDE_SPRAY, Vector2(220, 14), 0, 6.0)
	barra.definir(liberados, total)
	caixa.add_child(barra)
	return caixa


## Movimentos exclusivos só aparecem para o dono (o skatista da corrida ou o selecionado no menu).
func _do_skatista(movimento: Resource) -> bool:
	var dono: StringName = movimento.get("personagem")
	return dono == &"" or String(dono) == Salvamento._personagem_em_jogo()


func _marcar_exclusivo(movimento: Resource) -> void:
	var dono: StringName = movimento.get("personagem")
	if dono == &"":
		return
	var dados := BancoDeDados.personagem(dono)
	_atributo("extra_estrela", "EXCLUSIVO", (dados.nome if dados else String(dono)).to_upper(), Constantes.COR_ROSA)


func mostrar_categoria(id: String) -> void:
	if _categoria == id and _linhas.get_child_count() > 0:
		return
	_categoria = id
	if _prateleira and _prateleira.is_inside_tree():
		_prateleira.selecionar(id)
	for c in CATEGORIAS:
		if c[0] == id:
			_titulo_categoria.definir_texto(c[1])
	for filho in _linhas.get_children():
		_linhas.remove_child(filho)
		filho.queue_free()
	_linha_atual = null
	match id:
		"pe":
			var golpes := BancoDeDados.golpes().duplicate()
			golpes.sort_custom(func(a, b): return a.classe < b.classe or (a.classe == b.classe and a.sequencia.size() < b.sequencia.size()))
			for g in golpes:
				if not _do_skatista(g):
					continue
				_adicionar_linha(g.nome, g.sequencia, not Salvamento.golpe_desbloqueado(g), _detalhar_golpe.bind(g), g.classe)
		"aereas", "chao":
			var lista: Array = []
			for m in BancoDeDados.manobras():
				var aerea: bool = m.tipo == DadosDaManobra.Tipo.OLLIE or m.tipo == DadosDaManobra.Tipo.AEREA
				if aerea == (id == "aereas") and _do_skatista(m):
					lista.append(m)
			lista.sort_custom(func(a, b): return a.classe < b.classe or (a.classe == b.classe and a.nome < b.nome))
			for m in lista:
				var tokens: PackedStringArray = PackedStringArray(["P"]) if m.tipo == DadosDaManobra.Tipo.OLLIE else m.sequencia
				_adicionar_linha(m.nome, tokens, not Salvamento.manobra_desbloqueada(m), _detalhar_manobra.bind(m), m.classe)
		"especiais":
			for c in BancoDeDados.combos_especiais():
				_adicionar_linha(c.nome, PackedStringArray(), false, _detalhar_combo.bind(c), 4, _nomes_do_combo(c))
		"controles":
			for par in ACOES_BASICAS:
				var acao: String = par[0]
				_adicionar_linha(par[1], PackedStringArray(), false, _detalhar_controle.bind(acao, par[1]), 0, "", acao)
	if _linhas.get_child_count() > 0:
		_selecionar(_linhas.get_child(0) as Button)


func _nomes_do_combo(combo: DadosDoComboEspecial) -> String:
	var nomes: PackedStringArray = []
	for id in combo.sequencia:
		var m := BancoDeDados.manobra(StringName(id))
		nomes.append(m.nome if m else String(id))
	return " › ".join(nomes)


func _adicionar_linha(nome: String, tokens: PackedStringArray, bloqueado: bool, detalhar: Callable, classe: int,
		texto_direita := "", acao := "") -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 50)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", TemaDaInterface.adesivo(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 0, 0, 0.1, 8))
	b.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	var selecionado := TemaDaInterface.adesivo(Constantes.COR_AMARELO, Constantes.COR_TINTA, 3, 4, 0.1, 8)
	b.add_theme_stylebox_override("focus", selecionado)
	b.set_meta("selecionado", selecionado)
	var linha := HBoxContainer.new()
	linha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	linha.offset_left = 14
	linha.offset_right = -14
	linha.add_theme_constant_override("separation", 10)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(linha)
	if bloqueado:
		linha.add_child(TemaDaInterface.icone("lock_closed", 22, Constantes.COR_TEXTO_SECUNDARIO))
	elif classe > 0:
		var ponto := ColorRect.new()
		ponto.custom_minimum_size = Vector2(8, 26)
		ponto.color = FuncoesAuxiliares.cor_viva_da_classe(classe)
		ponto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ponto.mouse_filter = Control.MOUSE_FILTER_IGNORE
		linha.add_child(ponto)
	var rotulo := TemaDaInterface.rotulo(nome.to_upper(), 24, Constantes.COR_TEXTO_SECUNDARIO if bloqueado else Constantes.COR_TEXTO, true, 5)
	rotulo.name = "Nome"
	rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rotulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rotulo.size_flags_vertical = Control.SIZE_FILL
	linha.add_child(rotulo)
	if acao != "":
		linha.add_child(TemaDaInterface.tecla(acao, 36))
	elif texto_direita != "":
		var r := TemaDaInterface.rotulo_marcador(texto_direita, 14, Constantes.COR_AMARELO, 4)
		r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		r.size_flags_vertical = Control.SIZE_FILL
		linha.add_child(r)
	else:
		var teclas := TemaDaInterface.teclas_da_sequencia(tokens, 34, Color(1, 1, 1, 0.35) if bloqueado else Color.WHITE)
		teclas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		linha.add_child(teclas)
	b.set_meta("bloqueado", bloqueado)
	b.set_meta("detalhar", detalhar)
	b.focus_entered.connect(_selecionar.bind(b))
	b.mouse_entered.connect(func(): b.grab_focus())
	_linhas.add_child(b)


func _selecionar(b: Button) -> void:
	if _linha_atual and is_instance_valid(_linha_atual):
		_pintar_linha(_linha_atual, false)
	_linha_atual = b
	_pintar_linha(b, true)
	for filho in _detalhe.get_children():
		_detalhe.remove_child(filho)
		filho.queue_free()
	(b.get_meta("detalhar") as Callable).call()
	if is_inside_tree():
		_mostrar_linha.call_deferred(b)


## Rola até a linha escolhida, se ela ainda estiver na lista (trocar de categoria no mesmo
## quadro apaga as linhas antigas).
func _mostrar_linha(linha: Control) -> void:
	if is_instance_valid(linha) and linha.is_inside_tree() and _rolagem.is_ancestor_of(linha):
		_rolagem.ensure_control_visible(linha)


func _pintar_linha(b: Button, ativo: bool) -> void:
	# Linha escolhida fica pintada mesmo sem foco (ex.: navegando pelas categorias).
	b.add_theme_stylebox_override("normal", b.get_meta("selecionado") if ativo else StyleBoxEmpty.new())
	var nome := b.find_child("Nome", true, false) as Label
	if nome:
		var bloqueado: bool = b.get_meta("bloqueado")
		nome.add_theme_color_override("font_color", Constantes.COR_TINTA if ativo else (Constantes.COR_TEXTO_SECUNDARIO if bloqueado else Constantes.COR_TEXTO))
		nome.add_theme_constant_override("outline_size", 0 if ativo else 5)


# --- Detalhes ---------------------------------------------------------------------------------------
func _cabecalho(nome: String, cor: Color, selo: String, cor_selo: Color) -> void:
	var t := TemaDaInterface.titulo_pixo(nome, 34 if nome.length() < 14 else 26, cor)
	t.centralizado = false
	_detalhe.add_child(t)
	if selo != "":
		var linha := HBoxContainer.new()
		linha.add_child(TemaDaInterface.selo(selo, cor_selo, 16))
		_detalhe.add_child(linha)


func _texto(texto: String, tamanho := 17, cor := Constantes.COR_TEXTO) -> void:
	var r := TemaDaInterface.rotulo(texto, tamanho, cor, false, 4)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size = Vector2(320, 0)
	_detalhe.add_child(r)


func _atributo(icone: String, nome: String, valor: String, cor := Constantes.COR_AMARELO) -> void:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	linha.add_child(TemaDaInterface.icone(icone, 24, cor))
	var r := TemaDaInterface.rotulo_marcador(nome, 16, Constantes.COR_TEXTO_SECUNDARIO, 4)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(r)
	linha.add_child(TemaDaInterface.rotulo(valor, 22, cor, true, 5))
	_detalhe.add_child(linha)


func _comando(tokens: PackedStringArray, bloqueado: bool) -> void:
	var teclas := TemaDaInterface.teclas_da_sequencia(tokens, 52, Color(1, 1, 1, 0.4) if bloqueado else Color.WHITE)
	_detalhe.add_child(teclas)


func _como_liberar(conquista: DadosDaConquista) -> void:
	_detalhe.add_child(TemaDaInterface.espacador(4))
	var caixa := TemaDaInterface.painel(Color(0.06, 0.06, 0.06, 0.96), Constantes.COR_VERMELHO)
	_detalhe.add_child(caixa)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 4)
	caixa.add_child(coluna)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 8)
	topo.add_child(TemaDaInterface.icone("lock_closed", 26, Constantes.COR_ROSA))
	topo.add_child(TemaDaInterface.rotulo_pixo("COMO LIBERAR", 22, Constantes.COR_ROSA, 5))
	coluna.add_child(topo)
	if conquista == null:
		coluna.add_child(TemaDaInterface.rotulo("Em breve.", 16))
		return
	coluna.add_child(TemaDaInterface.rotulo(conquista.nome.to_upper(), 22, Constantes.COR_AMARELO, true, 5))
	var d := TemaDaInterface.rotulo(conquista.descricao, 16, Constantes.COR_TEXTO, false, 4)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(290, 0)
	coluna.add_child(d)
	var barra := BarraSpray.criar(Constantes.COR_ROSA, Vector2(280, 16), 0, 6.0)
	barra.definir(Salvamento.valor_da_conquista(conquista), conquista.meta)
	coluna.add_child(barra)
	coluna.add_child(TemaDaInterface.rotulo("%s / %s" % [FuncoesAuxiliares.formatar_numero(int(Salvamento.valor_da_conquista(conquista))),
		FuncoesAuxiliares.formatar_numero(int(conquista.meta))], 16, Constantes.COR_TEXTO_SECUNDARIO, true, 4))


func _detalhar_golpe(g: DadosDoGolpe) -> void:
	var bloqueado := not Salvamento.golpe_desbloqueado(g)
	_cabecalho(g.nome, Constantes.COR_AMARELO, FuncoesAuxiliares.nome_da_classe(g.classe), FuncoesAuxiliares.cor_da_classe(g.classe))
	_comando(g.sequencia, bloqueado)
	_texto(g.descricao)
	var base := BancoDeDados.balanceamento().dano_pancada_a_pe
	_atributo("sword", "DANO", str(int(round(base * g.dano))))
	_marcar_exclusivo(g)
	_atributo("arrow_diagonal", "ALCANCE", ("360°  %.1f m" if g.em_area else "%.1f m") % g.alcance)
	if g.lancamento > 0.0:
		_atributo("pawn_up", "ARREMESSA PRO ALTO", "SIM", Constantes.COR_CIANO)
	if g.atordoamento > 0.0:
		_atributo("hourglass", "ATORDOA", ("%.1f s" % g.atordoamento).replace(".", ","), Constantes.COR_CIANO)
	if g.com_shape:
		_atributo("shield", "BATE COM O SHAPE", "SIM", Constantes.COR_VERMELHO)
	if bloqueado:
		_como_liberar(Salvamento.conquista_da_recompensa("golpe", g.id))


func _detalhar_manobra(m: DadosDaManobra) -> void:
	var bloqueada := not Salvamento.manobra_desbloqueada(m)
	var cor := FuncoesAuxiliares.cor_viva_da_classe(m.classe)
	_cabecalho(m.nome, cor, FuncoesAuxiliares.nome_da_classe(m.classe), cor)
	_comando(PackedStringArray(["P"]) if m.tipo == DadosDaManobra.Tipo.OLLIE else m.sequencia, bloqueada)
	_texto(m.descricao)
	var bal := BancoDeDados.balanceamento()
	var dano: float = bal.dano_por_classe[clampi(m.classe - 1, 0, bal.dano_por_classe.size() - 1)] * m.multiplicador_dano
	_atributo("sword", "DANO", str(int(round(dano))))
	_atributo("token", "PONTOS", FuncoesAuxiliares.formatar_numero(m.pontos))
	_marcar_exclusivo(m)
	_atributo("extra_estrela", "FAMÍLIA", "%s · %s" % [m.nome_da_familia(), m.papel()], Constantes.COR_VERDE_ACIDO)
	_texto(DadosDaManobra.DESCRICAO_DO_PAPEL[m.familia()], 15, Constantes.COR_VERDE_ACIDO)
	if m.tipo == DadosDaManobra.Tipo.GRIND:
		_texto("Precisa de corrimão, borda ou banco perto. Quando o corpo pender, dê UM toque para o lado contrário (← →). Deslizar carrega; o pouso explode.", 15, Constantes.COR_TEXTO_SECUNDARIO)
	elif m.tipo == DadosDaManobra.Tipo.SOLO:
		_texto("Manobra de chão: equilibre com ↑ ↓ enquanto rola.", 15, Constantes.COR_TEXTO_SECUNDARIO)
	elif m.eh_maldita():
		_texto("Só no ar e com combo de %d ou mais. Digite tudo no mesmo voo e feche no %s. Errou a sequência ou tocou o chão no meio: queda feia." %
			[SistemaDeManobras.COMBO_DA_MALDITA, Configuracoes.texto_da_acao("manobra_maldita")], 15, Constantes.COR_TEXTO_SECUNDARIO)
	elif m.eh_mista():
		_texto("O primeiro botão já solta uma manobra; complete o resto antes de ela acabar e ela se transforma. Errou? A primeira sai normal.", 15, Constantes.COR_TEXTO_SECUNDARIO)
	elif m.tipo == DadosDaManobra.Tipo.AEREA:
		_texto("No chão, o ollie sai sozinho antes da manobra.", 15, Constantes.COR_TEXTO_SECUNDARIO)
	if bloqueada:
		_como_liberar(Salvamento.conquista_da_recompensa("manobra", m.id))


func _detalhar_combo(c: DadosDoComboEspecial) -> void:
	_cabecalho(c.nome, c.cor, "COMBO ESPECIAL", c.cor)
	_texto(c.descricao)
	_texto("Sequência: " + _nomes_do_combo(c), 17, Constantes.COR_AMARELO)
	_atributo("fire", "DANO DO COMBO", "×%s" % ("%.1f" % c.multiplicador_dano).replace(".", ","))
	_atributo("token", "BÔNUS", "+" + FuncoesAuxiliares.formatar_numero(c.bonus_pontos))
	if c.contagem_minima > 0:
		_atributo("tokens_stack", "COMBO MÍNIMO", "x%d" % c.contagem_minima)


func _detalhar_controle(acao: String, nome: String) -> void:
	_cabecalho(nome, Constantes.COR_CIANO, "", Color.WHITE)
	var linha := HBoxContainer.new()
	linha.add_child(TemaDaInterface.tecla(acao, 64))
	_detalhe.add_child(linha)
	_texto("Tecla atual: %s. Dá para trocar em Configurações › Controles." % Configuracoes.texto_da_acao(acao), 16, Constantes.COR_TEXTO_SECUNDARIO)
	var j := Configuracoes.texto_da_acao("manobra_flip")
	var k := Configuracoes.texto_da_acao("manobra_giro")
	var l := Configuracoes.texto_da_acao("manobra_grind")
	_texto("Sequências: toque as direções (WASD ou setas) e finalize no botão. No skate: %s = FLIP, %s = GIRO, %s = GRIND. A pé: %s = SOCO, %s = CHUTE, %s = SHAPE. %s fecha as Malditas." % [j, k, l, j, k, l, Configuracoes.texto_da_acao("manobra_maldita")],
		15, Constantes.COR_TEXTO_SECUNDARIO)


func focar() -> void:
	var b: Button = _botoes_categoria.get(_categoria)
	if b:
		b.grab_focus()
