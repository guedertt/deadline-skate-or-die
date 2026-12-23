class_name TeclaNaParede
extends Node3D
## Tecla de teclado velho parafusada na parede (peça de verdade, com volume): mostra a mesma coisa que a
## TeclaDeSucata da interface e troca junto quando o jogador passa do teclado para o controle.

const LADO := 0.27
const FUNDO := 0.07
const COR := Color("cfc4a3")

var token := ""


static func criar(novo_token: String) -> TeclaNaParede:
	var t := TeclaNaParede.new()
	t.token = novo_token
	return t


func _ready() -> void:
	_montar()
	Eventos.dispositivo_alterado.connect(func(_c: Variant) -> void: _montar())
	Configuracoes.alterado.connect(_montar)


func _montar() -> void:
	for f in get_children():
		f.queue_free()
	var simbolo: Dictionary = {"seta": TemaDaInterface.SETA_DO_TOKEN[token]} if TemaDaInterface.SETA_DO_TOKEN.has(token) \
		else TeclaDeSucata.simbolo_da_acao(TemaDaInterface.ACAO_DO_TOKEN.get(token, token), Configuracoes.usando_controle)
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(0, 0, FUNDO * 0.3), Vector3(LADO, LADO, FUNDO * 0.6), COR.darkened(0.35))
	m.caixa(Vector3(0, 0.008, FUNDO * 0.8), Vector3(LADO * 0.8, LADO * 0.78, FUNDO * 0.4), COR)
	var tinta: Color = simbolo.get("cor", TeclaDeSucata.TINTA)
	var frente := FUNDO + 0.004
	if simbolo.has("seta"):
		var giro := Basis(Vector3.BACK, -float(TeclaDeSucata.SETAS[simbolo["seta"]]))
		var r := LADO * 0.24
		var q := func(x: float, y: float) -> Vector3: return giro * Vector3(x * r, y * r, 0) + Vector3(0, 0.008, frente)
		m.triangulo(q.call(-0.95, 0.0), q.call(0.95, 0.0), q.call(0.0, 1.1), tinta)
		m.triangulo(q.call(-0.38, -1.0), q.call(0.38, -1.0), q.call(0.38, 0.0), tinta)
		m.triangulo(q.call(-0.38, -1.0), q.call(0.38, 0.0), q.call(-0.38, 0.0), tinta)
	add_child(PontoDoMundo.instancia_de(m))
	var texto := String(simbolo.get("texto", ""))
	if texto != "":
		var letra := Label3D.new()
		letra.text = texto
		letra.font = TemaDaInterface.fonte_titulo()
		letra.font_size = 64 if texto.length() <= 2 else 38
		letra.pixel_size = LADO * 0.0085
		letra.outline_size = 0
		letra.modulate = tinta
		letra.shaded = true
		letra.double_sided = false
		letra.position = Vector3(0, 0.008, frente)
		add_child(letra)
