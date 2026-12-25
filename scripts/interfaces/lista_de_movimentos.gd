class_name ListaDeMovimentos
extends Control
## Menu de golpes: uma estante de fitas VHS (PrateleiraDeFitas, em 3D) com uma fita por movimento e uma
## prateleira por categoria. A fita escolhida sai da pilha e a ficha curta aparece na capa embaixo;
## VER MANOBRA / VER GOLPE põe a fita na Filmadora, que passa o movimento ao vivo na telinha.
## Usada no TAB durante a fase, na pausa e no menu. Esc na filmadora volta para a mesma fita; Esc na
## estante pede para fechar (`voltar_pedido`).

signal voltar_pedido

const CATEGORIAS := [
	["pe", "GOLPES A PÉ"], ["aereas", "MANOBRAS"], ["chao", "GRIND E MANUAL"], ["especiais", "COMBOS ESPECIAIS"], ["controles", "CONTROLES"],
]
const ACOES_BASICAS := [
	["mover_frente", "Remar / andar"], ["mover_tras", "Frear / ré"], ["mover_esquerda", "Virar à esquerda"],
	["mover_direita", "Virar à direita"], ["pular", "Ollie / pulo"], ["acelerar", "Remada forte / correr"],
	["derrapar", "Derrapar / rolar a pé"], ["frear", "Frear / powerslide"], ["alternar_skate", "Subir / descer do skate"], ["interagir", "Interagir"], ["mochila", "Mochila: meus itens"], ["pausar", "Pausar"],
]
## Cores do texto da lombada: [comum, escolhida]. O fundo é a etiqueta (PrateleiraDeFitas) ou, na fita
## bloqueada, o plástico preto. Contraste conferido em teste.
const TINTA_DA_ETIQUETA := [Color("17130e"), Color("17130e")]
const TINTA_DO_PLASTICO := [Color("b4afa4"), Color("ffe14a")]
const CORPO_DO_NOME := 20
const CAPA := Rect2(48, 612, 1192, 100)

var categoria_inicial := "pe"
var com_botao_voltar := true
## Fichas e botões na mesma ordem das fitas.
var fichas: Array[FichaDeMovimento] = []
var fitas: Array[Button] = []
var filmadora: Filmadora

var _prateleira: PrateleiraDeFitas
var _janela: Control
var _rolo: Control
var _capa: VBoxContainer
var _lado: Control
var _ver: Button
var _escolhida := -1
## Canto de cada fita na tela com a estante sem rolar.
var _lugares: PackedVector2Array = PackedVector2Array()
## Categoria → [primeira fita, uma depois da última].
var _faixas := {}
var _pelo_mouse := false


func _ready() -> void:
	add_to_group(Toque.ROLA_COM_O_DEDO)
	BaseFixa.prender(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	_montar()
	mostrar_categoria(categoria_inicial)


func _exit_tree() -> void:
	# A telinha não pode sobrar viva se alguém fechar a tela inteira.
	if filmadora:
		filmadora.queue_free()
		filmadora = null


# --- Montagem ----------------------------------------------------------------------------------------
func _montar() -> void:
	_prateleira = PrateleiraDeFitas.new()
	add_child(_prateleira)
	_janela = Control.new()
	_janela.position = PrateleiraDeFitas.JANELA.position
	_janela.size = PrateleiraDeFitas.JANELA.size
	_janela.clip_contents = true
	_janela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_janela)
	_rolo = Control.new()
	_rolo.size = _janela.size
	_rolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_janela.add_child(_rolo)
	for c: Array in CATEGORIAS:
		_montar_categoria(c[0], c[1])
	_prateleira.fechar_estante()
	_ligar_vizinhos()

	_capa = VBoxContainer.new()
	_capa.position = CAPA.position
	_capa.size = CAPA.size
	_capa.alignment = BoxContainer.ALIGNMENT_CENTER
	_capa.add_theme_constant_override("separation", 2)
	_capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_capa)

	_lado = Control.new()
	_lado.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_lado)
	var titulo := TemaDaInterface.titulo_pixo("GOLPES", 50, Constantes.COR_AMARELO)
	titulo.position = Vector2(890, 16)
	titulo.size = Vector2(364, 70)
	_lado.add_child(titulo)
	var coluna := VBoxContainer.new()
	coluna.position = Vector2(910, 412)
	coluna.size = Vector2(330, 180)
	coluna.add_theme_constant_override("separation", 10)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lado.add_child(coluna)
	_ver = TemaDaInterface.botao_principal("VER MANOBRA", ver_escolhida, 26)
	coluna.add_child(_ver)
	if com_botao_voltar:
		coluna.add_child(TemaDaInterface.botao("VOLTAR", func() -> void: voltar_pedido.emit(), 20))
	var conta := TemaDaInterface.rotulo(_resumo_de_liberados(), 18, Constantes.COR_PAPEL, true, 5)
	conta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(conta)
	var bilhete := BilheteDasFitas.criar(1, 340.0)
	bilhete.position = Vector2(900, 84)
	bilhete.rotation = deg_to_rad(1.2)
	_lado.add_child(bilhete)


func _montar_categoria(id: String, nome: String) -> void:
	var placa := TemaDaInterface.rotulo_marcador(nome, 24, Constantes.COR_PAPEL, 0)
	var r := _prateleira.nova_prateleira()
	placa.position = r.position + Vector2(18, 0)
	placa.size = r.size
	placa.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rolo.add_child(placa)
	var primeira := fichas.size()
	for f in fichas_da_categoria(id):
		_adicionar_fita(f)
	_faixas[id] = [primeira, fichas.size()]


## Fichas de uma categoria, da classe mais fácil para a mais difícil.
static func fichas_da_categoria(id: String) -> Array[FichaDeMovimento]:
	var lista: Array[FichaDeMovimento] = []
	match id:
		"pe":
			for g: DadosDoGolpe in BancoDeDados.golpes():
				if do_skatista(g):
					lista.append(FichaDeMovimento.do_golpe(g))
			lista.sort_custom(func(a: FichaDeMovimento, b: FichaDeMovimento) -> bool:
				return a.classe < b.classe or (a.classe == b.classe and a.tokens.size() < b.tokens.size()))
		"aereas", "chao":
			for m: DadosDaManobra in BancoDeDados.manobras():
				if m.eh_continua() == (id == "chao") and do_skatista(m):
					lista.append(FichaDeMovimento.da_manobra(m))
			lista.sort_custom(func(a: FichaDeMovimento, b: FichaDeMovimento) -> bool:
				return a.classe < b.classe or (a.classe == b.classe and a.nome < b.nome))
		"especiais":
			for c: DadosDoComboEspecial in BancoDeDados.combos_especiais():
				lista.append(FichaDeMovimento.do_combo(c))
		"controles":
			for par: Array in ACOES_BASICAS:
				lista.append(FichaDeMovimento.do_controle(par[0], par[1]))
	return lista


## Movimentos exclusivos só aparecem para o dono (o skatista da corrida ou o selecionado no menu).
static func do_skatista(movimento: Resource) -> bool:
	var dono: StringName = movimento.get("personagem")
	return dono == &"" or String(dono) == Salvamento._personagem_em_jogo()


func _resumo_de_liberados() -> String:
	var total := 0
	var liberados := 0
	for f in fichas:
		if f.tipo in ["golpe", "manobra"]:
			total += 1
			liberados += 0 if f.bloqueado else 1
	return "%d DE %d FITAS" % [liberados, total]


func _adicionar_fita(f: FichaDeMovimento) -> void:
	var i := _prateleira.nova_fita(f.cor, f.bloqueado, f.dominio)
	var r := _prateleira.retangulo(i)
	var b := Button.new()
	b.position = r.position
	b.size = r.size
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# Quem mostra a escolha é a fita 3D (sai da pilha e clareia): nenhum estado do botão pinta nada.
	for estado: String in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(estado, StyleBoxEmpty.new())
	var linha := HBoxContainer.new()
	linha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	linha.offset_left = 44
	linha.offset_right = -22
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(linha)
	if f.bloqueado:
		linha.add_child(TemaDaInterface.icone("lock_closed", 20, TINTA_DO_PLASTICO[0]))
	var nome := TemaDaInterface.rotulo_marcador(f.nome_na_fita(), CORPO_DO_NOME, Color.BLACK, 0)
	nome.name = "Nome"
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nome.size_flags_vertical = Control.SIZE_FILL
	nome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nome.clip_text = true
	linha.add_child(nome)
	var letra := letra_da_lombada(nome.text, f.tokens.size())
	nome.add_theme_font_override("font", letra[0])
	nome.add_theme_font_size_override("font_size", letra[1])
	if f.acao != "":
		linha.add_child(TemaDaInterface.tecla(f.acao, 28))
	elif f.tokens.size() > 0:
		var teclas := TemaDaInterface.teclas_da_sequencia(f.tokens, 27 if f.tokens.size() < 7 else 25)
		teclas.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		teclas.modulate.a = 0.55 if f.bloqueado else 1.0
		linha.add_child(teclas)
	b.focus_entered.connect(_escolher.bind(i))
	b.mouse_entered.connect(_passar_o_mouse.bind(b))
	b.pressed.connect(_apertar.bind(i))
	_rolo.add_child(b)
	fichas.append(f)
	fitas.append(b)
	_lugares.append(r.position)
	_pintar(i, false)


## [fonte, corpo] do nome na lombada: caneta grossa; se não couber ao lado das teclas, letra menor e, por
## último, a fonte estreita dos títulos. Nunca menos de 18.
static func letra_da_lombada(texto: String, teclas: int) -> Array:
	var espaco := 326.0 - teclas * (30.0 if teclas < 7 else 27.0)
	for letra: Array in [[TemaDaInterface.fonte_marcador(), CORPO_DO_NOME], [TemaDaInterface.fonte_marcador(), 18], [TemaDaInterface.fonte_titulo(), 20]]:
		if (letra[0] as Font).get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, letra[1]).x <= espaco:
			return letra
	return [TemaDaInterface.fonte_titulo(), 18]


## Setas: cima/baixo na mesma coluna (pulando de prateleira), esquerda/direita entre as colunas e, no
## fim da linha, o botão de ver.
func _ligar_vizinhos() -> void:
	for id: String in _faixas:
		for i in range(_faixas[id][0], _faixas[id][1]):
			var coluna: int = (i - int(_faixas[id][0])) % 2
			var b := fitas[i]
			b.focus_neighbor_top = b.get_path_to(fitas[_vizinha(id, i, -1)])
			b.focus_neighbor_bottom = b.get_path_to(fitas[_vizinha(id, i, 1)])
			b.focus_neighbor_left = b.get_path_to(fitas[i - 1] if coluna == 1 else b)
			if coluna == 0 and i + 1 < int(_faixas[id][1]):
				b.focus_neighbor_right = b.get_path_to(fitas[i + 1])


func _vizinha(id: String, i: int, sentido: int) -> int:
	var de: int = _faixas[id][0]
	var ate: int = _faixas[id][1]
	var coluna := (i - de) % 2
	var alvo := i + 2 * sentido
	if alvo >= de and alvo < ate:
		return alvo
	# Última linha com uma fita só: desce/sobe para a que existir.
	if sentido > 0 and coluna == 1 and alvo == ate and (ate - de) % 2 == 1:
		return ate - 1
	var ordem := CATEGORIAS.map(func(c: Array) -> String: return c[0])
	var outra: int = ordem.find(id) + sentido
	if outra < 0 or outra >= ordem.size():
		return i
	var faixa: Array = _faixas[ordem[outra]]
	if sentido > 0:
		return mini(int(faixa[0]) + coluna, int(faixa[1]) - 1)
	var resto: int = (int(faixa[1]) - int(faixa[0])) % 2
	var base: int = int(faixa[1]) - (resto if resto > 0 else 2)
	return mini(base + coluna, int(faixa[1]) - 1)


# --- Escolha ------------------------------------------------------------------------------------------
func mostrar_categoria(id: String) -> void:
	if not _faixas.has(id):
		return
	_escolher(_faixas[id][0])
	# A plaquinha da prateleira aparece junto com a primeira fita.
	_prateleira.rolar_para((_prateleira.retangulo(_escolhida).position.y - 74.0) / PrateleiraDeFitas.PIXELS)
	_prateleira.rolagem = _prateleira.alvo_da_rolagem
	_prateleira._rolo.position.y = _prateleira.rolagem
	if is_inside_tree() and not filmadora:
		focar()


func categoria_atual() -> String:
	for id: String in _faixas:
		if _escolhida >= int(_faixas[id][0]) and _escolhida < int(_faixas[id][1]):
			return id
	return ""


func _passar_o_mouse(b: Button) -> void:
	# Pelo mouse a estante não rola sozinha: a fita já está debaixo do ponteiro.
	if filmadora or not is_zero_approx(_prateleira.rolagem - _prateleira.alvo_da_rolagem):
		return
	_pelo_mouse = true
	b.grab_focus()
	_pelo_mouse = false


func _escolher(i: int) -> void:
	if i == _escolhida:
		return
	if _escolhida >= 0:
		_pintar(_escolhida, false)
		Audio.tocar("selecionar", -14.0, 0.05)
	_escolhida = i
	_pintar(i, true)
	_prateleira.escolher(i)
	if not _pelo_mouse:
		_prateleira.mostrar(i)
	_escrever_a_capa(fichas[i])


func _pintar(i: int, escolhida: bool) -> void:
	var nome := fitas[i].find_child("Nome", true, false) as Label
	var tintas: Array = TINTA_DO_PLASTICO if fichas[i].bloqueado else TINTA_DA_ETIQUETA
	nome.add_theme_color_override("font_color", tintas[1 if escolhida else 0])


func _escrever_a_capa(f: FichaDeMovimento) -> void:
	for filho in _capa.get_children():
		_capa.remove_child(filho)
		filho.queue_free()
	for i in mini(f.linhas.size(), FichaDeMovimento.LINHAS):
		var l := TemaDaInterface.rotulo(f.linhas[i], 20, Constantes.COR_TINTA, false, 0)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		_capa.add_child(l)
		var largura := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		if largura > CAPA.size.x:
			l.add_theme_font_size_override("font_size", 18)
	_ver.text = f.texto_do_botao()
	_ver.disabled = not f.tem_fita()
	_ver.visible = f.tem_fita()
	_ver.focus_neighbor_left = _ver.get_path_to(fitas[_escolhida])


func focar() -> void:
	if filmadora == null and _escolhida >= 0 and fitas[_escolhida].is_inside_tree() and fitas[_escolhida].is_visible_in_tree():
		fitas[_escolhida].grab_focus()


func _process(_delta: float) -> void:
	_rolo.position.y = -_prateleira.rolagem_em_pixels()
	# O texto acompanha a fita, tanto a que sai quanto a que ainda está voltando para a pilha.
	for i in fitas.size():
		fitas[i].position = _lugares[i] + _prateleira.deslocamento_da_fita(i)


# --- Filmadora -----------------------------------------------------------------------------------------
func _apertar(i: int) -> void:
	_escolher(i)
	ver_escolhida()


func ver_escolhida() -> void:
	var f := fichas[_escolhida]
	if filmadora or not f.tem_fita():
		return
	Audio.tocar("clique", -5.0)
	filmadora = Filmadora.new()
	filmadora.visible = false
	add_child(filmadora)
	_mostrar_estante(false)
	_prateleira.aproximar(_escolhida, _ligar_filmadora.bind(f))


func _ligar_filmadora(f: FichaDeMovimento) -> void:
	if filmadora == null:
		return
	filmadora.visible = true
	filmadora.ligar(f)
	var volta := TemaDaInterface.botao("VOLTAR", fechar_filmadora, 20)
	volta.position = Vector2(1080, 640)
	filmadora.add_child(volta)
	volta.grab_focus()


## Volta para a estante, na mesma fita. Solta a cena ao vivo inteira.
func fechar_filmadora() -> void:
	if filmadora == null:
		return
	filmadora.queue_free()
	filmadora = null
	Audio.tocar("clique", -8.0, 0.0, 0.8)
	_prateleira.afastar()
	_mostrar_estante(true)
	focar()


func _mostrar_estante(visivel: bool) -> void:
	for no: Control in [_janela, _capa, _lado]:
		no.visible = visivel


# --- Entrada --------------------------------------------------------------------------------------------
func _input(evento: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if filmadora:
		if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar") or evento.is_action_pressed("lista_de_golpes"):
			get_viewport().set_input_as_handled()
			fechar_filmadora()
		return
	if evento is InputEventMouseButton and evento.pressed:
		var roda := (evento as InputEventMouseButton).button_index
		if roda == MOUSE_BUTTON_WHEEL_UP or roda == MOUSE_BUTTON_WHEEL_DOWN:
			get_viewport().set_input_as_handled()
			_prateleira.rolar_para(_prateleira.alvo_da_rolagem + (-1.0 if roda == MOUSE_BUTTON_WHEEL_UP else 1.0))
		return
	var salto := 0
	if evento.is_action_pressed("ui_page_down") or _ombro(evento, JOY_BUTTON_RIGHT_SHOULDER):
		salto = 1
	elif evento.is_action_pressed("ui_page_up") or _ombro(evento, JOY_BUTTON_LEFT_SHOULDER):
		salto = -1
	if salto != 0:
		get_viewport().set_input_as_handled()
		var ordem := CATEGORIAS.map(func(c: Array) -> String: return c[0])
		mostrar_categoria(ordem[posmod(ordem.find(categoria_atual()) + salto, ordem.size())])


func _ombro(evento: InputEvent, botao: JoyButton) -> bool:
	var b := evento as InputEventJoypadButton
	return b != null and b.pressed and b.button_index == botao
