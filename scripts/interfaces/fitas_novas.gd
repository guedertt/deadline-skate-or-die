class_name FitasNovas
extends CanvasLayer
## Apresenta as fitas que o jogador acabou de ganhar, uma por vez: a fita cai na estante, entra na filmadora e o skatista
## faz o movimento na telinha, com as teclas acendendo e o que ela faz na luta. Qualquer botão manda a fita para a estante
## e vem a próxima; Esc pula todas. Na fase, ela espera o respiro entre ondas; sem respiro, o resultado ou a morte. A fila mora no salvamento: se o jogo fechar no meio, ela aparece no menu ou no mapa.

## Deixa o resultado aparecer antes de cobrir a tela.
const ESPERA := 2.2
## No respiro da fase não há tela para ler antes.
const ESPERA_NA_FASE := 0.5
## A tecla que a pessoa já estava apertando não fecha a fita.
const ESPERA_PARA_FECHAR := 0.5

## Devolve se agora pode cobrir a tela.
var pode := Callable()
var mostrando := ""
var filmadora: Filmadora

var _espera := 0.0
var _raiz: Control
var _estante: PrateleiraDeFitas
var _nomes: Array[Label] = []
var _fila: Array = []
var _i := -1
var _caidas := 0
var _botao: Button
var _papel: Control
var _foco_de_antes: Control
var _pausei := false
var _rodando := 0.0


static func criar(pai: Node, quando: Callable) -> FitasNovas:
	var tela := FitasNovas.new()
	tela.name = "FitasNovas"
	tela.layer = 91
	tela.pode = quando
	tela.process_mode = Node.PROCESS_MODE_ALWAYS
	pai.add_child(tela)
	return tela


func _exit_tree() -> void:
	_soltar_pausa()


func _process(delta: float) -> void:
	if mostrando == "":
		if Salvamento.proxima_fita_a_mostrar() == "" or not pode.is_valid() or not pode.call():
			_espera = 0.0
			return
		_espera += delta
		if _espera > (ESPERA_NA_FASE if _na_fase() else ESPERA):
			_abrir()
		return
	_rodando += delta
	for nome: String in ["Placa", "Recado"]:
		(_raiz.get_node(nome) as Control).visible = _estante.perto < 0.01
	for i in _nomes.size():
		_nomes[i].visible = i < _caidas and _estante.perto < 0.01
		_nomes[i].position = _estante.retangulo(i).position + Vector2(44, 0) + _estante.deslocamento_da_fita(i)


func _input(evento: InputEvent) -> void:
	if mostrando == "":
		return
	if _botao == null:
		# A fita ainda está caindo: o botão que ficou atrás não pode receber o Enter.
		if evento is InputEventKey or evento is InputEventJoypadButton or evento is InputEventJoypadMotion:
			get_viewport().set_input_as_handled()
		return
	var apertou: bool = (evento is InputEventKey or evento is InputEventJoypadButton) and evento.is_pressed() and not evento.is_echo()
	if evento is InputEventKey or evento is InputEventJoypadButton or evento is InputEventJoypadMotion:
		get_viewport().set_input_as_handled()
	if not apertou or _rodando < ESPERA_PARA_FECHAR:
		return
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		pular_todas()
	else:
		confirmar()


## No meio da partida (o jogo corria e foi esta tela que parou)?
func _na_fase() -> bool:
	return not get_tree().paused and get_parent() is GerenciadorDeFases


func _abrir() -> void:
	_fila = (Salvamento.dados["fitas_a_mostrar"] as Array).filter(func(a: String) -> bool: return CaminhoDasFitas.movimento(a) != null)
	if _fila.is_empty():
		Salvamento.dados["fitas_a_mostrar"] = []
		return
	mostrando = _fila[0]
	_foco_de_antes = get_viewport().gui_get_focus_owner()
	if not get_tree().paused:
		get_tree().paused = true
		_pausei = true
	_raiz = Control.new()
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.theme = TemaDaInterface.tema()
	_raiz.ready.connect(func() -> void: BaseFixa.prender(_raiz), CONNECT_ONE_SHOT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_raiz)
	_estante = PrateleiraDeFitas.new()
	_raiz.add_child(_estante)
	var placa := TemaDaInterface.rotulo_marcador("FITA NOVA" if _fila.size() == 1 else "FITAS NOVAS", 24, Constantes.COR_PAPEL, 0)
	var r := _estante.nova_prateleira()
	placa.position = r.position + Vector2(18, 8)
	placa.name = "Placa"
	_raiz.add_child(placa)
	_nomes.clear()
	for alvo: String in _fila:
		var m := CaminhoDasFitas.movimento(alvo)
		var i := _estante.nova_fita(FuncoesAuxiliares.cor_viva_da_classe(int(m.get("classe"))), false)
		var nome := TemaDaInterface.rotulo_marcador(String(m.get("nome")).to_upper(), 20, ListaDeMovimentos.TINTA_DA_ETIQUETA[0], 0)
		nome.size = _estante.retangulo(i).size
		nome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nome.visible = false
		_raiz.add_child(nome)
		_nomes.append(nome)
		_estante.guardar_no_alto(i)
	_estante.fechar_estante()
	var recado := TemaDaInterface.rotulo(TeclaDeSucata.com_teclas("Já dá para usar. Depois de passar aqui, ela fica na estante do menu de golpes."), 20, Constantes.COR_TINTA, false, 0)
	recado.name = "Recado"
	recado.position = ListaDeMovimentos.CAPA.position + Vector2(0, 34)
	_raiz.add_child(recado)
	_i = -1
	_caidas = 0
	_proxima()


func _proxima() -> void:
	_i += 1
	if _i >= _fila.size():
		fechar()
		return
	mostrando = _fila[_i]
	_estante.derrubar(_i, _fita_caiu.bind(_i))


func _fita_caiu(i: int) -> void:
	_caidas = i + 1
	Audio.tocar("clique", -4.0)
	filmadora = Filmadora.new()
	filmadora.visible = false
	_raiz.add_child(filmadora)
	_estante.aproximar(i, _rodar)


func _rodar() -> void:
	var m := CaminhoDasFitas.movimento(mostrando)
	var ficha := FichaDeMovimento.da_manobra(m) if m is DadosDaManobra else FichaDeMovimento.do_golpe(m)
	filmadora.visible = true
	filmadora.ligar(ficha)
	_papel = Control.new()
	_papel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_papel)
	var titulo := TemaDaInterface.titulo_pixo("FITA NOVA" if _fila.size() == 1 else "FITA NOVA %d DE %d" % [_i + 1, _fila.size()], 52, Constantes.COR_AMARELO)
	titulo.position = Vector2(290, 8)
	titulo.size = Vector2(700, 74)
	_papel.add_child(titulo)
	_rodando = 0.0
	var efeito := TemaDaInterface.fita("NA LUTA: " + m.efeito_texto, 21, Constantes.COR_PAPEL, Constantes.COR_PRETO, -0.04)
	efeito.position = Vector2(60, 652)
	_papel.add_child(efeito)
	_botao = TemaDaInterface.botao_principal("PRA ESTANTE", confirmar, 24)
	_botao.position = Vector2(1000, 632)
	_papel.add_child(_botao)
	if _i < _fila.size() - 1:
		var pular := TemaDaInterface.botao("PULAR TODAS", pular_todas, 18)
		pular.name = "PularTodas"
		pular.focus_mode = Control.FOCUS_NONE
		pular.position = Vector2(1040, 20)
		_papel.add_child(pular)
		var tecla := TemaDaInterface.tecla("pausar", 34)
		tecla.position = Vector2(994, 26)
		_papel.add_child(tecla)
	_botao.grab_focus.call_deferred()
	Audio.tocar("combo_especial", -6.0, 0.0)


## A pessoa viu: a fita vai para a estante e cai a próxima.
func confirmar() -> void:
	if _botao == null or filmadora == null:
		return
	_botao = null
	Salvamento.fita_mostrada(mostrando)
	_papel.queue_free()
	filmadora.queue_free()
	filmadora = null
	Audio.tocar("clique", -6.0)
	_estante.afastar()
	var t := create_tween()
	t.tween_interval(0.12 if Configuracoes.reduzir_efeitos else 0.55)
	t.tween_callback(_proxima)


## Todas para a estante de uma vez: já valem, e a lista de golpes mostra cada uma quando a pessoa quiser.
func pular_todas() -> void:
	for alvo: String in _fila.slice(_i):
		Salvamento.fita_mostrada(alvo)
	Audio.tocar("clique", -6.0)
	fechar()


func fechar() -> void:
	mostrando = ""
	filmadora = null
	_botao = null
	_espera = 0.0
	if _raiz:
		_raiz.queue_free()
		_raiz = null
	_soltar_pausa()
	if is_instance_valid(_foco_de_antes) and _foco_de_antes.is_visible_in_tree():
		_foco_de_antes.grab_focus()


func _soltar_pausa() -> void:
	if _pausei and is_inside_tree():
		get_tree().paused = false
	_pausei = false
