class_name AvisoDeCorridaAberta
extends Control
## JOGAR com uma corrida salva: a folha diz o que está em jogo e pergunta. O foco nasce em CONTINUAR; Esc
## volta para a loja sem mexer em nada.

signal continuar_pedido
signal nova_pedida

const TAMANHO := Vector2(690, 470)

var _botao_continuar: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	var escurecer := ColorRect.new()
	escurecer.color = Color(0.02, 0.02, 0.03, 0.55)
	escurecer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(escurecer)
	var folha := FolhaDeZine.folha(TAMANHO, 47.0, -1.4)
	add_child(folha)
	var titulo := FolhaDeZine.titulo_recortado("PERAÍ!", 66)
	titulo.position = Vector2(36, 24)
	folha.add_child(titulo)
	var texto := TemaDaInterface.rotulo_marcador(resumo(Salvamento.corrida_salva()), 20, Constantes.COR_PRETO, 0)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.position = Vector2(42, 128)
	texto.size = Vector2(TAMANHO.x - 84, 130)
	folha.add_child(texto)
	var opcoes := VBoxContainer.new()
	opcoes.position = Vector2(48, 276)
	opcoes.add_theme_constant_override("separation", 6)
	folha.add_child(opcoes)
	_botao_continuar = FolhaDeZine.opcao("CONTINUAR A CORRIDA", _escolher.bind(continuar_pedido), 0, TemaDaInterface.TipoDeBotao.PRINCIPAL, 28, 520.0)
	opcoes.add_child(_botao_continuar)
	opcoes.add_child(FolhaDeZine.opcao("COMEÇAR DO ZERO", _escolher.bind(nova_pedida), 1, TemaDaInterface.TipoDeBotao.PERIGO, 24, 520.0))
	Audio.tocar("folha", -2.0)
	_focar.call_deferred()


static func resumo(salva: Dictionary) -> String:
	var dados := BancoDeDados.personagem(StringName(String(salva.get("personagem_id", "bode"))))
	var vencidas: Array = (salva.get("nos_concluidos", []) as Array).filter(func(id: Variant) -> bool: return not MapaDaCorrida.eh_bonus(String(id)))
	var andou := "nível %d" % int(salva.get("nivel", 1))
	if not vencidas.is_empty():
		andou += ", venceu " + MapaDaCorrida.nome(String(vencidas[-1]))
	if int(salva.get("ciclo", 0)) > 0:
		andou += ", ciclo %d" % (int(salva["ciclo"]) + 1)
	return "Tem uma corrida aberta: %s, %s.\nComeçar outra encerra essa, e as pontes do mapa fecham. Estrelas, latinhas e peças continuam suas." % [
		dados.nome if dados else "?", andou]


func _focar() -> void:
	if is_inside_tree():
		_botao_continuar.grab_focus()


func _escolher(sinal: Signal) -> void:
	# A tela sai antes de a loja reagir: a seleção não abre por baixo dela.
	tree_exited.connect(func() -> void: sinal.emit(), CONNECT_ONE_SHOT)
	queue_free()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") or evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		queue_free()
