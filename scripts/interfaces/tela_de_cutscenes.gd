class_name TelaDeCutscenes
extends Control
## Rever cutscenes (menu do Esc da loja): uma folha de zine com a lista dos capítulos da história.
## Os que já passaram podem ser revistos; os outros aparecem riscados com "???".

const TAMANHO_FOLHA := Vector2(760, 560)

var _primeiro: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	var folha := FolhaDeZine.folha(TAMANHO_FOLHA, 53.0, -1.2)
	add_child(folha)
	var titulo := FolhaDeZine.titulo_recortado("CUTSCENES", 54)
	titulo.position = Vector2(34, 30)
	folha.add_child(titulo)
	var risco := ColorRect.new()
	risco.color = Constantes.COR_PRETO
	risco.position = Vector2(36, 116)
	risco.size = Vector2(TAMANHO_FOLHA.x - 72, 3)
	folha.add_child(risco)
	var lista := VBoxContainer.new()
	lista.position = Vector2(50, 130)
	lista.add_theme_constant_override("separation", 0)
	folha.add_child(lista)
	var i := 0
	for c: Dictionary in CatalogoDeCutscenes.LISTA:
		var vista := Salvamento.cutscene_vista(c["id"])
		var texto := "%d. %s" % [i + 1, c["titulo"]] if vista else "%d. ???" % (i + 1)
		var b := FolhaDeZine.opcao(texto, _rever.bind(String(c["id"])), i, TemaDaInterface.TipoDeBotao.COMUM, 22, 640.0)
		b.disabled = not vista
		if vista:
			b.tooltip_text = String(c["resumo"])
			if _primeiro == null:
				_primeiro = b
		lista.add_child(b)
		i += 1
	var voltar := FolhaDeZine.opcao("VOLTAR", queue_free, i, TemaDaInterface.TipoDeBotao.PRINCIPAL, 22, 640.0)
	lista.add_child(voltar)
	if _primeiro == null:
		_primeiro = voltar
	var dica := TemaDaInterface.rotulo_marcador("as que você ainda não viu ficam no ???", 13, Color(0, 0, 0, 0.6), 0)
	dica.position = Vector2(54, TAMANHO_FOLHA.y - 50)
	folha.add_child(dica)
	_focar.call_deferred(_primeiro)


func _rever(id: String) -> void:
	Cenas.tocar_cutscene(id)


func _focar(controle: Control) -> void:
	if is_instance_valid(controle) and controle.is_inside_tree() and controle.is_visible_in_tree():
		controle.grab_focus()
