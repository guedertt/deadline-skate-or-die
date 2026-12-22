class_name MenuDaLoja
extends Control
## Menu do Esc na loja (menu principal): uma página de zine por cima da loja, com VOLTAR PRA LOJA,
## CONFIGURAÇÕES, CONTROLES, CUTSCENES (rever as que já passaram) e SAIR DO JOGO (pede para
## apertar de novo). Esc volta um nível; sem nada aberto, fecha o menu (queue_free).

const TAMANHO_FOLHA := Vector2(640, 560)

var _folha: Control
var _opcoes: VBoxContainer
var _voltar: Button
var _sair: Button
var _sub: Control
var _sair_armado := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	var escurecer := ColorRect.new()
	escurecer.color = Color(0.02, 0.02, 0.03, 0.55)
	escurecer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(escurecer)
	_folha = FolhaDeZine.folha(TAMANHO_FOLHA, 31.0, 1.8)
	add_child(_folha)
	var cabecalho := TemaDaInterface.rotulo_marcador(_cabecalho(), 13, Constantes.COR_PRETO, 0)
	cabecalho.position = Vector2(34, 18)
	_folha.add_child(cabecalho)
	var titulo := FolhaDeZine.titulo_recortado("E AÍ?", 70)
	titulo.position = Vector2(34, 44)
	_folha.add_child(titulo)
	var risco := ColorRect.new()
	risco.color = Constantes.COR_PRETO
	risco.position = Vector2(36, 146)
	risco.size = Vector2(TAMANHO_FOLHA.x - 72, 3)
	_folha.add_child(risco)
	_opcoes = VBoxContainer.new()
	_opcoes.position = Vector2(52, 164)
	_opcoes.add_theme_constant_override("separation", 2)
	_folha.add_child(_opcoes)
	_montar_opcoes()
	var dica := TemaDaInterface.rotulo_marcador(_rodape(), 13, Color(0, 0, 0, 0.6), 0)
	dica.position = Vector2(56, TAMANHO_FOLHA.y - 60)
	_folha.add_child(dica)
	var caveira := TemaDaInterface.icone("skull", 50, Color(0, 0, 0, 0.7))
	caveira.position = Vector2(TAMANHO_FOLHA.x - 96, TAMANHO_FOLHA.y - 90)
	caveira.rotation = deg_to_rad(-10.0)
	_folha.add_child(caveira)
	Audio.tocar("folha", -2.0)
	# A folha entra deslizando de baixo e assenta torta.
	var alvo := _folha.position.y
	_folha.position.y += 220.0
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_folha, "position:y", alvo, 0.28)
	_focar.call_deferred(_voltar)


## O menu do mapa (MenuDoMapa) troca estes três.
func _cabecalho() -> String:
	return "ZINE DA LOJA · EDIÇÃO DE BOLSO"


func _rodape() -> String:
	return TeclaDeSucata.com_teclas("{ui_cancel} volta pra loja")


func _montar_opcoes() -> void:
	_voltar = _opcao("VOLTAR PRA LOJA", fechar, TemaDaInterface.TipoDeBotao.PRINCIPAL, 30)
	_opcao("CONFIGURAÇÕES", _abrir_configuracoes)
	_opcao("CONTROLES", _abrir_controles)
	_opcao("CUTSCENES", _abrir_cutscenes)
	_sair = _opcao("SAIR DO JOGO", _ao_sair, TemaDaInterface.TipoDeBotao.PERIGO)


func _opcao(texto: String, acao: Callable, tipo := TemaDaInterface.TipoDeBotao.COMUM, tamanho := 26) -> Button:
	var b := FolhaDeZine.opcao(texto, acao, _opcoes.get_child_count(), tipo, tamanho, 420.0)
	_opcoes.add_child(b)
	return b


func fechar() -> void:
	queue_free()


func _ao_sair() -> void:
	if not _sair_armado:
		_sair_armado = true
		_sair.text = "   CERTEZA? APERTA DE NOVO"
		Audio.tocar("folha", -8.0)
		return
	Cenas.sair_do_jogo()


func _mostrar_sub(tela: Control) -> void:
	_sub = tela
	_folha.visible = false
	add_child(tela)
	tela.tree_exited.connect(_ao_fechar_sub)


func _ao_fechar_sub() -> void:
	_sub = null
	if is_inside_tree():
		_folha.visible = true
		_focar.call_deferred(_voltar)


func _abrir_configuracoes() -> void:
	var cena: PackedScene = load(Constantes.CENA_CONFIGURACOES)
	_mostrar_sub(cena.instantiate())


func _abrir_controles() -> void:
	var lista := ListaDeMovimentos.new()
	lista.categoria_inicial = "controles"
	lista.voltar_pedido.connect(lista.queue_free)
	_mostrar_sub(lista)
	lista.focar.call_deferred()


func _abrir_cutscenes() -> void:
	var tela := TelaDeCutscenes.new()
	_mostrar_sub(tela)


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("ui_cancel"):
		return
	get_viewport().set_input_as_handled()
	if _sub != null and is_instance_valid(_sub):
		if _sub is ListaDeMovimentos or _sub is TelaDeCutscenes:
			_sub.queue_free()
		return
	fechar()


func _focar(controle: Control) -> void:
	if is_instance_valid(controle) and controle.is_inside_tree() and controle.is_visible_in_tree():
		controle.grab_focus()
