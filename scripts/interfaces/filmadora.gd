class_name Filmadora
extends Control
## A imagem da telinha da filmadora e o que está escrito nela: cena ao vivo (EstudioDeManobra) com
## olho de peixe e chiado, REC piscando, data de 2003 e, na base da moldura, as teclas que acendem no
## momento certo. Bloqueada: o que falta para liberar e quanto já foi feito.

const DATA := "22 AGO 2003"
const TINTA_DE_VIDEO := Color(0.96, 0.96, 0.9)

var estudio: EstudioDeManobra
var ficha: FichaDeMovimento

var _tela: TextureRect
var _material: ShaderMaterial
var _rec: Label
var _relogio_da_fita: Label
var _ritmo: Label
var _nome: Label
var _base: VBoxContainer
var _teclas: Array[TeclaDeSucata] = []
var _passo := -1
var _tempo := 0.0
var _chiado := 1.0
var _ciclo_visto := 0


func _init() -> void:
	name = "Filmadora"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func ligar(nova: FichaDeMovimento, pecas := {}) -> void:
	ficha = nova
	estudio = EstudioDeManobra.new()
	estudio.pecas = pecas
	add_child(estudio)
	estudio.filmar(ficha)
	var r := PrateleiraDeFitas.retangulo_da_telinha()
	_tela = TextureRect.new()
	_tela.texture = estudio.get_texture()
	_tela.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tela.stretch_mode = TextureRect.STRETCH_SCALE
	_tela.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tela.position = r.position
	_tela.size = r.size
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = ShaderMaterial.new()
	_material.shader = load("res://recursos/shaders/telinha_de_filmadora.gdshader")
	_material.set_shader_parameter("ruido", 0.03 if Configuracoes.reduzir_efeitos else 0.09)
	_tela.material = _material
	add_child(_tela)
	_rec = _escrever("● REC", r.position + Vector2(26, 16), 24)
	_rec.add_theme_color_override("font_color", Color(1.0, 0.22, 0.16))
	_escrever(DATA, r.end + Vector2(-190, -46), 22)
	_relogio_da_fita = _escrever("", Vector2(r.end.x - 150, r.position.y + 16), 22)
	_ritmo = _escrever("", Vector2(r.position.x + 26, r.end.y - 46), 22)
	_nome = _escrever("", Vector2(r.position.x, r.end.y - 84), 26)
	_nome.size.x = r.size.x
	_nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_base = VBoxContainer.new()
	_base.position = Vector2(r.position.x, r.end.y + 16)
	_base.size = Vector2(r.size.x, 128)
	_base.alignment = BoxContainer.ALIGNMENT_CENTER
	_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_base)
	if ficha.bloqueado:
		_mostrar_o_que_falta()
	_process(0.0)


func _escrever(texto: String, lugar: Vector2, tamanho: int) -> Label:
	var l := TemaDaInterface.rotulo_com_fonte(texto, TemaDaInterface.fonte_mono(), tamanho, TINTA_DE_VIDEO, 6)
	l.position = lugar
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _mostrar_o_que_falta() -> void:
	_nome.text = "BLOQUEADA"
	for par: Array in [[ficha.como_liberar, 21, Constantes.COR_PAPEL], [ficha.progresso, 28, Constantes.COR_AMARELO]]:
		if par[0] == "":
			continue
		var l := TemaDaInterface.rotulo(par[0], par[1], par[2], par[1] > 24, 5)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_base.add_child(l)


## Teclas do passo que está passando (no combo, muda a cada manobra).
func _trocar_passo(i: int) -> void:
	_passo = i
	if ficha.bloqueado:
		return
	var passo := estudio.passos[i]
	_nome.text = String(passo["recurso"].get("nome")).to_upper()
	for filho in _base.get_children():
		_base.remove_child(filho)
		filho.queue_free()
	_teclas.clear()
	var tokens := PackedStringArray()
	for par: Array in passo["teclas"]:
		tokens.append(par[0])
	var fileira := TemaDaInterface.teclas_da_sequencia(tokens, 60)
	fileira.alignment = BoxContainer.ALIGNMENT_CENTER
	_base.add_child(fileira)
	for t in fileira.get_children():
		(t as TeclaDeSucata).acender(false)
		t.set_process_input(false)
		_teclas.append(t as TeclaDeSucata)
	if ficha.tipo == "combo":
		var l := TemaDaInterface.rotulo("%d de %d" % [i + 1, estudio.passos.size()], 20, Constantes.COR_PAPEL, false, 5)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_base.add_child(l)


func _process(delta: float) -> void:
	if estudio == null:
		return
	_tempo += delta
	if estudio.ciclos != _ciclo_visto:
		_ciclo_visto = estudio.ciclos
		_chiado = 0.7
	_chiado = move_toward(_chiado, 0.0, delta * 3.2)
	_material.set_shader_parameter("chiado", _chiado * (0.4 if Configuracoes.reduzir_efeitos else 1.0))
	_rec.modulate.a = 1.0 if fmod(_tempo, 1.0) < 0.6 else 0.0
	var s := int(_tempo) + 197
	_relogio_da_fita.text = "0:%02d:%02d" % [s / 60, s % 60]
	_ritmo.text = "CÂMERA LENTA" if estudio.lento else "► RODANDO"
	var passo := estudio.passo_atual()
	if passo != _passo:
		_trocar_passo(passo)
	for i in _teclas.size():
		var estado := estudio.estado_da_tecla(i)
		if _teclas[i].acesa != (estado > 0):
			_teclas[i].acender(estado > 0)
			if estado == 1:
				Audio.tocar("tecla_velha", -14.0, 0.05)
		if _teclas[i].apertada != (estado == 1):
			_teclas[i].definir_apertada(estado == 1)
