class_name TelaDeConquistas
extends Control
## As conquistas na cortiça da loja (QuadroDeCortica): um grupo por trecho, um objeto por conquista. O papel da
## direita conta a escolhida: nome, regra, quanto falta e o que ela dá. Conquista nova é pregada na entrada.

const PAPEL := Rect2(882, 378, 380, 318)

var quadro: QuadroDeCortica
## Conquistas e botões na mesma ordem das casas do quadro.
var conquistas: Array[DadosDaConquista] = []
var botoes: Array[Button] = []

var _grupo := 0
var _rolo: Control
var _abas: Array[Button] = []
var _voltar: Button
var _papel: PanelContainer
var _texto: VBoxContainer
var _primeiras: PackedInt32Array = PackedInt32Array()
var _ultima: PackedInt32Array = PackedInt32Array()


func _ready() -> void:
	add_to_group(Toque.ROLA_COM_O_DEDO)
	BaseFixa.prender(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	quadro = QuadroDeCortica.new()
	add_child(quadro)
	_rolo = Control.new()
	_rolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rolo)
	var novas := Salvamento.pregar_conquistas()
	for g in TrofeusDasConquistas.GRUPOS.size():
		_primeiras.append(botoes.size())
		var lista := TrofeusDasConquistas.do_grupo(g)
		for i in lista.size():
			var c := lista[i]
			var r := quadro.por(c, g, i, Salvamento.conquista_obtida(c.id), String(c.id) in novas)
			r.position.x += g * Palco3D.BASE.x
			var b := Palco3D.botao_invisivel(r, String(c.id))
			b.tooltip_text = ""
			b.focus_entered.connect(_escolher.bind(botoes.size()))
			b.mouse_entered.connect(_passar_o_mouse.bind(b))
			b.pressed.connect(_apertar.bind(botoes.size()))
			_rolo.add_child(b)
			conquistas.append(c)
			botoes.append(b)
		_ultima.append(botoes.size() - 1)
	_montar_topo()
	_papel = TemaDaInterface.folha_colada(Constantes.COR_PAPEL)
	_papel.position = PAPEL.position
	_papel.custom_minimum_size = PAPEL.size
	_papel.size = PAPEL.size
	_papel.rotation = deg_to_rad(-1.0)
	add_child(_papel)
	_texto = VBoxContainer.new()
	_texto.add_theme_constant_override("separation", 4)
	_papel.add_child(_texto)
	_ligar_vizinhos()
	var comeco := 0
	for i in conquistas.size():
		if String(conquistas[i].id) in novas:
			comeco = i
			break
	quadro.ir_para(_grupo_de(comeco), true)
	botoes[comeco].grab_focus.call_deferred()
	if not novas.is_empty():
		_pregar_novas(novas)


## "112 / 150", com o tempo em minutos.
static func conta(c: DadosDaConquista) -> String:
	var valor := minf(Salvamento.valor_da_conquista(c), c.meta)
	if c.estatistica == "tempo_jogado":
		return "%d / %d min" % [int(valor / 60.0), int(c.meta / 60.0)]
	return "%s / %s" % [FuncoesAuxiliares.formatar_numero(int(valor)), FuncoesAuxiliares.formatar_numero(int(c.meta))]


func _montar_topo() -> void:
	var titulo := TemaDaInterface.titulo_pixo("CONQUISTAS", 37, Constantes.COR_PAPEL)
	titulo.position = Vector2(16, 16)
	titulo.size = Vector2(300, 70)
	add_child(titulo)
	for g in TrofeusDasConquistas.GRUPOS.size():
		var feitas := 0
		for i in range(_primeiras[g], _ultima[g] + 1):
			feitas += 1 if Salvamento.conquista_obtida(conquistas[i].id) else 0
		var aba := TemaDaInterface.botao("%s %d/%d" % [TrofeusDasConquistas.GRUPOS[g], feitas, _ultima[g] - _primeiras[g] + 1], ir_para_o_grupo.bind(g), 14)
		var passo := 684.0 / TrofeusDasConquistas.GRUPOS.size()
		aba.position = Vector2(334 + g * passo, 18)
		aba.custom_minimum_size = Vector2(passo - 8.0, 48)
		add_child(aba)
		_abas.append(aba)
	var total := TemaDaInterface.rotulo_pixo("%d / %d" % [Salvamento.total_de_conquistas(), conquistas.size()], 24, Constantes.COR_VERDE_SPRAY, 6)
	total.position = Vector2(1018, 26)
	total.size = Vector2(100, 34)
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(total)
	_voltar = TemaDaInterface.botao("VOLTAR", queue_free, 18)
	_voltar.position = Vector2(1126, 18)
	_voltar.custom_minimum_size = Vector2(140, 48)
	add_child(_voltar)


## Setas: a grade continua no grupo do lado; subindo da primeira linha, os grupos.
func _ligar_vizinhos() -> void:
	for g in _abas.size():
		for i in range(_primeiras[g], _ultima[g] + 1):
			var b := botoes[i]
			var lugar := i - _primeiras[g]
			var coluna := lugar % QuadroDeCortica.COLUNAS
			var linha := lugar / QuadroDeCortica.COLUNAS
			var antes := i - 1
			var depois := i + 1
			if coluna == 0:
				antes = _na_linha(g - 1, linha, QuadroDeCortica.COLUNAS - 1) if g > 0 else i
			if coluna == QuadroDeCortica.COLUNAS - 1 or i == _ultima[g]:
				depois = _na_linha(g + 1, linha, 0) if g < _abas.size() - 1 else i
			b.focus_neighbor_left = b.get_path_to(botoes[antes])
			b.focus_neighbor_right = b.get_path_to(botoes[depois])
			b.focus_neighbor_top = b.get_path_to(_abas[g] if linha == 0 else botoes[i - QuadroDeCortica.COLUNAS])
			var embaixo := mini(i + QuadroDeCortica.COLUNAS, _ultima[g])
			b.focus_neighbor_bottom = b.get_path_to(botoes[embaixo if (embaixo - _primeiras[g]) / QuadroDeCortica.COLUNAS > linha else i])
		_abas[g].focus_neighbor_bottom = _abas[g].get_path_to(botoes[_primeiras[g]])
		_abas[g].focus_neighbor_right = _abas[g].get_path_to(_abas[g + 1] if g + 1 < _abas.size() else _voltar)
		_abas[g].focus_neighbor_left = _abas[g].get_path_to(_abas[maxi(g - 1, 0)])
	_voltar.focus_neighbor_left = _voltar.get_path_to(_abas[-1])
	_voltar.focus_neighbor_bottom = _voltar.get_path_to(botoes[_primeiras[0]])


func _na_linha(g: int, linha: int, coluna: int) -> int:
	return mini(_primeiras[g] + linha * QuadroDeCortica.COLUNAS + coluna, _ultima[g])


func _grupo_de(i: int) -> int:
	for g in range(_primeiras.size() - 1, -1, -1):
		if i >= _primeiras[g]:
			return g
	return 0


func grupo_atual() -> int:
	return _grupo


func ir_para_o_grupo(g: int) -> void:
	botoes[_primeiras[posmod(g, _primeiras.size())]].grab_focus()


func _passar_o_mouse(b: Button) -> void:
	# Com a cortiça andando, o ponteiro passa por cima de casas que ninguém escolheu.
	if absf(quadro.andou() - _grupo * Palco3D.BASE.x) < 4.0:
		b.grab_focus()


func _escolher(i: int) -> void:
	_grupo = _grupo_de(i)
	quadro.ir_para(_grupo)
	quadro.escolher(i)
	for g in _abas.size():
		_abas[g].modulate = Color.WHITE if g == _grupo else Color(0.62, 0.6, 0.58)
	Audio.tocar("folha", -10.0)
	_escrever(conquistas[i])


func _apertar(i: int) -> void:
	if quadro.escolhida != i:
		botoes[i].grab_focus()
	quadro.rodar()
	Audio.tocar("placa_balanca", -8.0)


func _process(_delta: float) -> void:
	_rolo.position.x = -quadro.andou()


## O papel do lado: nome, regra, conta ou carimbo, e o que ela dá, com o objeto.
func _escrever(c: DadosDaConquista) -> void:
	for filho in _texto.get_children():
		_texto.remove_child(filho)
		filho.queue_free()
	var feita := Salvamento.conquista_obtida(c.id)
	var nome := TemaDaInterface.rotulo(c.nome.to_upper(), 27 if c.nome.length() < 21 else 22, Constantes.COR_TINTA, true, 0)
	nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_child(nome)
	var regra := TemaDaInterface.rotulo(regra_de(c), 18, Constantes.COR_TINTA, false, 0)
	regra.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_child(regra)
	if feita:
		var carimbo := TemaDaInterface.selo("FEITO!", Constantes.COR_VERDE_SPRAY, 18)
		carimbo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_texto.add_child(carimbo)
	else:
		_texto.add_child(TemaDaInterface.rotulo_marcador(conta(c), 24, Constantes.COR_VERMELHO, 0))
	var mola := Control.new()
	mola.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_texto.add_child(mola)
	_texto.add_child(TemaDaInterface.rotulo_marcador("GANHOU" if feita else "VALE", 16, Constantes.COR_CONCRETO_ESCURO, 0))
	var premios := HBoxContainer.new()
	premios.name = "Premios"
	premios.add_theme_constant_override("separation", 10)
	_texto.add_child(premios)
	for r in c.recompensas:
		var ganho := HBoxContainer.new()
		ganho.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ganho.add_theme_constant_override("separation", 6)
		premios.add_child(ganho)
		ganho.add_child(MiniaturaDeObjeto.da_recompensa(r, 112 if c.recompensas.size() == 1 else 76))
		var texto := TemaDaInterface.rotulo(nome_da_recompensa(r), 18 if c.recompensas.size() == 1 else 15, Constantes.COR_TINTA, true, 0)
		texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ganho.add_child(texto)


## A regra sem o "Libera ...": o prêmio já aparece embaixo.
static func regra_de(c: DadosDaConquista) -> String:
	return c.descricao.get_slice(" Libera ", 0)


static func nome_da_recompensa(recompensa: String) -> String:
	var tipo := recompensa.get_slice(":", 0)
	var id := StringName(recompensa.get_slice(":", 1))
	match tipo:
		"manobra":
			return "FITA: " + BancoDeDados.manobra(id).nome.to_upper()
		"golpe":
			return "FITA: " + BancoDeDados.golpe(id).nome.to_upper()
		"personagem":
			return "SKATISTA: " + BancoDeDados.personagem(id).nome.to_upper()
		"peca":
			return BancoDeDados.componente(id).nome.to_upper()
	return "+%s LATINHAS" % FuncoesAuxiliares.formatar_numero(int(String(id)))


func _pregar_novas(novas: Array) -> void:
	await get_tree().create_timer(0.35, true, true).timeout
	for i in conquistas.size():
		if String(conquistas[i].id) in novas:
			if not is_inside_tree():
				return
			botoes[i].grab_focus()
			await quadro.pregar(String(conquistas[i].id))
			await get_tree().create_timer(0.25, true, true).timeout


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		queue_free()


func _input(evento: InputEvent) -> void:
	var salto := 0
	if evento is InputEventMouseButton and evento.pressed:
		var roda := (evento as InputEventMouseButton).button_index
		salto = -1 if roda == MOUSE_BUTTON_WHEEL_UP else (1 if roda == MOUSE_BUTTON_WHEEL_DOWN else 0)
	elif evento is InputEventJoypadButton and evento.pressed:
		var botao := (evento as InputEventJoypadButton).button_index
		salto = -1 if botao == JOY_BUTTON_LEFT_SHOULDER else (1 if botao == JOY_BUTTON_RIGHT_SHOULDER else 0)
	elif evento.is_action_pressed("ui_page_down"):
		salto = 1
	elif evento.is_action_pressed("ui_page_up"):
		salto = -1
	if salto != 0:
		get_viewport().set_input_as_handled()
		ir_para_o_grupo(clampi(_grupo + salto, 0, _abas.size() - 1))
