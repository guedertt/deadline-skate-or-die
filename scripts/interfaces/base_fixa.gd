class_name BaseFixa
## Telas montadas em cima de uma cena 3D na base 1280×720 (estante de fitas, cortiça, bancada, fliperama, mochila): em
## tela mais larga ou mais alta que 16:9 os botões cairiam fora do desenho. Enquanto uma delas está aberta, a interface
## inteira volta para 16:9, com faixas nas sobras. Em 16:9 nada muda.

static var _abertas := {}


static func prender(tela: CanvasItem) -> void:
	tela.visibility_changed.connect(_conferir.bind(tela))
	tela.tree_exiting.connect(_soltar.bind(tela.get_instance_id()))
	_conferir(tela)


static func _conferir(tela: CanvasItem) -> void:
	if tela.is_visible_in_tree():
		_abertas[tela.get_instance_id()] = true
		_aplicar()
	else:
		_soltar(tela.get_instance_id())


static func _soltar(id: int) -> void:
	_abertas.erase(id)
	_aplicar()


static func _aplicar() -> void:
	var janela := (Engine.get_main_loop() as SceneTree).root
	var modo := Window.CONTENT_SCALE_ASPECT_EXPAND if _abertas.is_empty() else Window.CONTENT_SCALE_ASPECT_KEEP
	if janela.content_scale_aspect != modo:
		janela.content_scale_aspect = modo
