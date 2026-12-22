class_name PichacoesDeDificuldade
extends HBoxContainer
## As três dificuldades pichadas ao lado de DROPAR, cada uma com a sua frase. A escolhida fica
## acesa, com um risco de spray embaixo; as outras ficam quase apagadas no muro.
## Mouse: clique. Teclado e controle: ↑/↓ na seleção chamam `passar`.

signal escolhida(id: String)

var _botoes: Dictionary = {}


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	for d: DadosDaDificuldade in BancoDeDados.dificuldades():
		var b := Button.new()
		b.name = String(d.id).to_pascal_case()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(252, 42)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for estado in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(estado, StyleBoxEmpty.new())
		var nome := TemaDaInterface.rotulo_com_fonte(d.nome.to_upper(), TemaDaInterface.fonte_grafite(), 25, d.cor, 6)
		nome.name = "Nome"
		nome.position = Vector2(6, -3)
		nome.rotation = deg_to_rad([-2.0, 1.2, -1.4][d.indice])
		nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(nome)
		var frase := TemaDaInterface.rotulo_marcador(d.frase, 13, Constantes.COR_TEXTO, 4)
		frase.name = "Frase"
		frase.position = Vector2(10, 24)
		frase.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(frase)
		b.draw.connect(_desenhar.bind(b, d))
		b.pressed.connect(_escolher.bind(String(d.id)))
		add_child(b)
		_botoes[String(d.id)] = b
	_atualizar()


## Vai para a dificuldade vizinha (sem dar a volta).
func passar(sentido: int) -> void:
	var ids := _botoes.keys()
	_escolher(ids[clampi(ids.find(Salvamento.dificuldade_selecionada()) + sentido, 0, ids.size() - 1)])


func _escolher(id: String) -> void:
	if id == Salvamento.dificuldade_selecionada():
		return
	Salvamento.selecionar_dificuldade(id)
	Audio.tocar("clique", -8.0)
	_atualizar()
	escolhida.emit(id)


func _atualizar() -> void:
	for id in _botoes:
		var b: Button = _botoes[id]
		b.modulate.a = 1.0 if id == Salvamento.dificuldade_selecionada() else 0.42
		b.queue_redraw()


## Risco de spray embaixo da escolhida, com dois escorridos.
func _desenhar(b: Button, d: DadosDaDificuldade) -> void:
	if String(d.id) != Salvamento.dificuldade_selecionada():
		return
	var largura := (b.get_node("Nome") as Label).size.x + 8.0
	var pontos := PackedVector2Array()
	for i in 9:
		pontos.append(Vector2(4 + largura * i / 8.0, 25.0 + sin(i * 2.1) * 1.6))
	b.draw_polyline(pontos, Constantes.COR_PRETO, 7.0)
	b.draw_polyline(pontos, d.cor, 3.5)
	for x: float in [0.3, 0.72]:
		b.draw_line(Vector2(largura * x, 26), Vector2(largura * x, 33 + 6 * x), d.cor, 2.0)
