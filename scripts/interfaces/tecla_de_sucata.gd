class_name TeclaDeSucata
extends Control
## Tecla de teclado velho (peça 3D da Sucata3D) com a letra da ação por cima. Mostra a tecla
## configurada ou, se a última entrada veio do controle, o botão dele; troca na hora. Afunda
## enquanto a ação está apertada.

const SETAS := {"cima": 0.0, "direita": PI * 0.5, "baixo": PI, "esquerda": -PI * 0.5}
const TINTA := Color(0.13, 0.11, 0.09)

## Ação do InputMap (ou "" se a tecla mostra um símbolo fixo).
var acao := ""
var altura := 44.0
## Símbolo fixo: {"texto", "seta", "sinal", "cor", "largura"}. Usado quando `acao` está vazia.
var simbolo := {}
## Faz o clique de teclado velho quando a ação é apertada (só nas teclas de comando na tela).
var com_som := false
var apertada := false
## Apaga a tecla (comando que ainda falta digitar).
var acesa := true
var _rotulo: Label
## No celular a tecla da tela é o próprio botão: tocar nela aperta a ação. As de uma sequência digitada, não.
var tocavel := false
## O que a tecla diz no celular, quando ela vale pela tecla e pelo texto ao lado ("ENTRAR").
var texto_no_toque := ""
var _tocada := false

static var _quadro_do_som := -1


static func criar(nova_acao: String, nova_altura := 44.0, novo_simbolo := {}) -> TeclaDeSucata:
	var t := TeclaDeSucata.new()
	t.acao = nova_acao
	t.altura = nova_altura
	t.simbolo = novo_simbolo
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t._rotulo = Label.new()
	t._rotulo.add_theme_font_override("font", TemaDaInterface.fonte_titulo())
	t._rotulo.add_theme_constant_override("outline_size", 0)
	t._rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t._rotulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	t._rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_child(t._rotulo)
	t.atualizar()
	return t


func _ready() -> void:
	Eventos.dispositivo_alterado.connect(func(_c): atualizar())
	Configuracoes.alterado.connect(atualizar)
	visibility_changed.connect(_largar)
	tree_exiting.connect(_largar)
	Configuracoes.combo_do_controle.connect(func(qual: String, agora: bool) -> void:
		if qual == acao and is_visible_in_tree():
			definir_apertada(agora))


func atualizar() -> void:
	if acao != "":
		simbolo = simbolo_da_acao(acao, Configuracoes.usando_controle)
		if Configuracoes.usando_toque and texto_no_toque != "":
			simbolo = {"texto": texto_no_toque, "largura": 0.8 + texto_no_toque.length() * 0.22}
	mouse_filter = Control.MOUSE_FILTER_STOP if tocavel and Configuracoes.usando_toque else Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(roundf(altura * float(simbolo.get("largura", 1.0))), altura)
	size = custom_minimum_size
	var texto := String(simbolo.get("texto", ""))
	_rotulo.text = texto
	_rotulo.visible = texto != ""
	var corpo := altura * (0.5 if texto.length() <= 2 or texto.contains("+") else 0.36)
	_rotulo.add_theme_font_size_override("font_size", maxi(9, int(corpo)))
	_rotulo.add_theme_color_override("font_color", simbolo.get("cor", TINTA))
	_posicionar()
	queue_redraw()


func _posicionar() -> void:
	var afunda := altura * 0.05 if apertada else 0.0
	_rotulo.position = Vector2(0, afunda)
	_rotulo.size = Vector2(custom_minimum_size.x, altura * 0.88)
	modulate.a = 1.0 if acesa else 0.4


func definir_apertada(valor: bool) -> void:
	if apertada == valor:
		return
	apertada = valor
	_posicionar()
	queue_redraw()


func acender(valor: bool) -> void:
	acesa = valor
	_posicionar()
	queue_redraw()


## Dedo não é mouse: o alvo passa um pouco da tecla.
func _has_point(ponto: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).grow(14.0 if Configuracoes.usando_toque else 0.0).has_point(ponto)


func _gui_input(evento: InputEvent) -> void:
	var clique := evento as InputEventMouseButton
	if not tocavel or not Configuracoes.usando_toque or clique == null or clique.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if clique.pressed:
		_tocada = true
		BotaoDeToque.enviar(acao, true)
	else:
		_largar()


func _largar() -> void:
	if _tocada:
		_tocada = false
		BotaoDeToque.enviar(acao, false)


func _input(evento: InputEvent) -> void:
	if acao == "" or evento is InputEventMouseMotion or not is_visible_in_tree() or not evento.is_action(acao):
		return
	var agora := evento.is_action_pressed(acao, true)
	if agora and not apertada and com_som and _quadro_do_som != Engine.get_process_frames():
		_quadro_do_som = Engine.get_process_frames()
		Audio.tocar("tecla_velha", -10.0, 0.06)
	definir_apertada(agora)


func _draw() -> void:
	var area := Rect2(Vector2.ZERO, custom_minimum_size)
	if DisplayServer.get_name() == "headless":
		draw_rect(area, Sucata3D.TECLA_COR)
	else:
		draw_texture_rect(Sucata3D.textura(Sucata3D.Peca.TECLA, area.size, "apertado" if apertada else "normal"), area.grow(Sucata3D.FOLGA), false)
	var centro := Vector2(area.size.x * 0.5, altura * (0.49 if apertada else 0.44))
	var cor: Color = simbolo.get("cor", TINTA)
	if simbolo.has("seta"):
		var r := altura * 0.2
		var giro: float = SETAS[simbolo["seta"]]
		var pontos := PackedVector2Array()
		for p: Vector2 in [Vector2(0, -1.05), Vector2(0.95, 0.05), Vector2(0.38, 0.05), Vector2(0.38, 1.0), Vector2(-0.38, 1.0), Vector2(-0.38, 0.05), Vector2(-0.95, 0.05)]:
			pontos.append((centro + (p * r).rotated(giro)).round())
		draw_colored_polygon(pontos, cor)
		if simbolo.has("analogico"):
			draw_arc(centro, altura * 0.31, 0.0, TAU, 12, cor, maxf(1.5, altura * 0.05))
	match String(simbolo.get("sinal", "")):
		"menu":
			for i in 3:
				draw_rect(Rect2(centro + Vector2(-0.2, -0.17 + i * 0.13) * altura, Vector2(0.4, 0.07) * altura), cor)
		"vista":
			draw_rect(Rect2(centro + Vector2(-0.2, -0.16) * altura, Vector2(0.26, 0.2) * altura), cor, false, 2.0)
			draw_rect(Rect2(centro + Vector2(-0.06, -0.04) * altura, Vector2(0.26, 0.2) * altura), cor)


# --- O que cada ação mostra ------------------------------------------------------------------------
## Símbolo da primeira tecla (ou do botão do controle) configurada para a ação.
static func simbolo_da_acao(nome_da_acao: String, controle: bool) -> Dictionary:
	if Configuracoes.usando_toque and not controle:
		return _do_toque(nome_da_acao)
	var combo := Configuracoes.combo_da_acao(nome_da_acao)
	if controle and not combo.is_empty():
		return {"texto": "+".join(combo.map(func(b: int) -> String: return Configuracoes.nome_do_botao(b))), "largura": 0.5 + combo.size() * 0.95}
	var eventos := InputMap.action_get_events(nome_da_acao) if InputMap.has_action(nome_da_acao) else []
	for evento in eventos:
		var s := _do_controle(evento) if controle else _do_teclado(evento)
		if not s.is_empty():
			return s
	# Ação sem equivalente no aparelho atual: mostra o que houver.
	for evento in eventos:
		var s := _do_teclado(evento) if controle else _do_controle(evento)
		if not s.is_empty():
			return s
	return {"texto": "?", "largura": 1.0}


## O nome que o botão tem na tela do celular (ControlesDeToque).
const NO_TOQUE := {
	"pular": "OLLIE", "manobra_flip": "FLIP", "manobra_giro": "GIRO", "manobra_grind": "GRIND", "manobra_maldita": "MALDITA", "derrapar": "DERRAPA",
	"frear": "FREIO", "alternar_skate": "SKATE", "interagir": "PEGAR", "ver_mapa": "MAPA", "mochila": "ITENS", "lista_de_golpes": "GOLPES",
	"ui_accept": "OK", "ui_cancel": "VOLTAR", "entrar_na_fase": "ENTRAR", "pular_tutorial": "PULAR", "detalhes": "VER MAIS",
	"acelerar": "ATÉ A BORDA",
}


static func _do_toque(nome_da_acao: String) -> Dictionary:
	for lado: String in SETAS:
		if nome_da_acao in ["manobra_" + lado, DirecionalDeToque.MOVER[lado], "camera_" + lado]:
			return {"seta": lado, "analogico": true}
	if nome_da_acao.begins_with("escolha_"):
		return {"texto": nome_da_acao.get_slice("_", 1)}
	if nome_da_acao == "pausar":
		return {"sinal": "menu", "largura": 1.2}
	var texto := String(NO_TOQUE.get(nome_da_acao, nome_da_acao.to_upper()))
	return {"texto": texto, "largura": 0.75 + texto.length() * 0.21}


static func _do_teclado(evento: InputEvent) -> Dictionary:
	if evento is InputEventKey:
		var codigo := (evento as InputEventKey).physical_keycode
		if codigo == KEY_NONE:
			codigo = (evento as InputEventKey).keycode
		match codigo:
			KEY_UP: return {"seta": "cima"}
			KEY_DOWN: return {"seta": "baixo"}
			KEY_LEFT: return {"seta": "esquerda"}
			KEY_RIGHT: return {"seta": "direita"}
			KEY_SPACE: return {"texto": "ESPAÇO", "largura": 2.6}
			KEY_ENTER, KEY_KP_ENTER: return {"texto": "ENTER", "largura": 1.9}
			KEY_SHIFT: return {"texto": "SHIFT", "largura": 1.9}
			KEY_CTRL: return {"texto": "CTRL", "largura": 1.4}
			KEY_ALT: return {"texto": "ALT", "largura": 1.3}
			KEY_ESCAPE: return {"texto": "ESC", "largura": 1.3}
			KEY_TAB: return {"texto": "TAB", "largura": 1.4}
			KEY_BACKSPACE: return {"texto": "APAGAR", "largura": 2.1}
		var nome := OS.get_keycode_string(codigo).to_upper()
		return {"texto": nome, "largura": 1.0 if nome.length() <= 2 else 0.8 + nome.length() * 0.24}
	if evento is InputEventMouseButton:
		match (evento as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT: return {"texto": "MOUSE ESQ.", "largura": 2.6}
			MOUSE_BUTTON_RIGHT: return {"texto": "MOUSE DIR.", "largura": 2.6}
			_: return {"texto": "MOUSE MEIO", "largura": 2.6}
	return {}


static func _do_controle(evento: InputEvent) -> Dictionary:
	if evento is InputEventJoypadButton:
		match (evento as InputEventJoypadButton).button_index:
			JOY_BUTTON_A: return {"texto": "A", "cor": Color(0.13, 0.45, 0.1)}
			JOY_BUTTON_B: return {"texto": "B", "cor": Color(0.68, 0.1, 0.08)}
			JOY_BUTTON_X: return {"texto": "X", "cor": Color(0.1, 0.26, 0.62)}
			JOY_BUTTON_Y: return {"texto": "Y", "cor": Color(0.6, 0.4, 0.0)}
			JOY_BUTTON_LEFT_SHOULDER: return {"texto": "LB", "largura": 1.3}
			JOY_BUTTON_RIGHT_SHOULDER: return {"texto": "RB", "largura": 1.3}
			JOY_BUTTON_LEFT_STICK: return {"texto": "L3"}
			JOY_BUTTON_RIGHT_STICK: return {"texto": "R3"}
			JOY_BUTTON_DPAD_UP: return {"seta": "cima"}
			JOY_BUTTON_DPAD_DOWN: return {"seta": "baixo"}
			JOY_BUTTON_DPAD_LEFT: return {"seta": "esquerda"}
			JOY_BUTTON_DPAD_RIGHT: return {"seta": "direita"}
			JOY_BUTTON_START: return {"sinal": "menu", "largura": 1.2}
			JOY_BUTTON_BACK: return {"sinal": "vista", "largura": 1.2}
	elif evento is InputEventJoypadMotion:
		var eixo := evento as InputEventJoypadMotion
		match eixo.axis:
			JOY_AXIS_TRIGGER_LEFT: return {"texto": "LT", "largura": 1.2}
			JOY_AXIS_TRIGGER_RIGHT: return {"texto": "RT", "largura": 1.2}
			JOY_AXIS_LEFT_X, JOY_AXIS_RIGHT_X: return {"seta": "direita" if eixo.axis_value > 0 else "esquerda", "analogico": true}
			JOY_AXIS_LEFT_Y, JOY_AXIS_RIGHT_Y: return {"seta": "baixo" if eixo.axis_value > 0 else "cima", "analogico": true}
	return {}


## Troca cada {acao} da frase pela tecla que vale agora (as redefinidas e as do controle também).
static func com_teclas(frase: String) -> String:
	for pedaco in frase.split("{").slice(1):
		var acao := pedaco.get_slice("}", 0)
		frase = frase.replace("{%s}" % acao, nome_da_tecla(acao))
	return frase


## Texto curto da tecla (para frases): "ESC", "E", "ENTER", "↑", "LB"...
static func nome_da_tecla(nome_da_acao: String) -> String:
	var s := simbolo_da_acao(nome_da_acao, Configuracoes.usando_controle)
	if s.has("texto"):
		return s["texto"]
	if s.has("seta"):
		return {"cima": "↑", "baixo": "↓", "esquerda": "←", "direita": "→"}[s["seta"]]
	if Configuracoes.usando_toque:
		return "MENU"
	return "START" if s.get("sinal") == "menu" else "SELECT"
