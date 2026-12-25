class_name DirecionalDeToque
extends Control
## O direcional da mão esquerda. Nasce onde o dedo encosta. Faz três coisas com um dedo só:
## - anda (mover_*), com força de analógico;
## - escreve a direção das manobras (manobra_*): cada vez que o dedo sai do meio ou muda de lado, uma seta;
## - levado até a borda, rema forte / corre (acelerar).

const RAIO := 96.0
## Fração do raio em que o dedo ainda conta como parado.
const MEIO := 0.24
## A partir daqui é remada forte; solta um pouco antes, para não ficar piscando.
const BORDA := 0.92
const BORDA_SOLTA := 0.8
## A seta sai aqui e só pode se repetir depois de o dedo voltar para perto do meio.
const SAI_A_SETA := 0.5
const VOLTA_A_SETA := 0.34
## Quantos graus a mais o dedo precisa andar para trocar de seta: curva suave não escreve seta à toa.
const FOLGA_DA_SETA := 12.0

const MOVER := {"esquerda": "mover_esquerda", "direita": "mover_direita", "cima": "mover_frente", "baixo": "mover_tras"}

var dedo := -1
var escala := 1.0
var descanso := Vector2.ZERO
var centro := Vector2.ZERO
var valor := Vector2.ZERO
var seta := ""
var forte := false
var _ligadas := {}


func _init() -> void:
	name = "Direcional"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func raio() -> float:
	return RAIO * escala


func encostar(novo_dedo: int, ponto: Vector2) -> void:
	dedo = novo_dedo
	centro = ponto
	arrastar(ponto)


func arrastar(ponto: Vector2) -> void:
	var desvio := ponto - centro
	# Passou da borda: a base vai atrás do dedo, senão a mão escorrega para longe e perde o controle.
	if desvio.length() > raio():
		centro = ponto - desvio.normalized() * raio()
		desvio = ponto - centro
	var quanto := desvio.length() / raio()
	valor = Vector2.ZERO if quanto < MEIO else desvio.normalized() * inverse_lerp(MEIO, BORDA, minf(quanto, BORDA))
	_mover()
	_escrever_seta(desvio, quanto)
	_acelerar(quanto > (BORDA_SOLTA if forte else BORDA))
	queue_redraw()


func soltar() -> void:
	dedo = -1
	valor = Vector2.ZERO
	centro = descanso
	_mover()
	_trocar_seta("")
	_acelerar(false)
	queue_redraw()


func _mover() -> void:
	var forcas := {"esquerda": maxf(-valor.x, 0.0), "direita": maxf(valor.x, 0.0), "cima": maxf(-valor.y, 0.0), "baixo": maxf(valor.y, 0.0)}
	for lado: String in forcas:
		var acao: String = MOVER[lado]
		var forca: float = forcas[lado]
		# Um toque de lado (corrimão, manual) só conta quando o dedo vai mesmo para lá.
		var ligar := forca > (0.12 if _ligadas.has(acao) else 0.2)
		if ligar:
			BotaoDeToque.enviar(acao, true, forca)
			_ligadas[acao] = true
		elif _ligadas.has(acao):
			_ligadas.erase(acao)
			BotaoDeToque.enviar(acao, false)


func _escrever_seta(desvio: Vector2, quanto: float) -> void:
	if quanto < VOLTA_A_SETA:
		_trocar_seta("")
		return
	if quanto < SAI_A_SETA and seta == "":
		return
	var nova := lado_de(desvio)
	if seta != "" and nova != seta:
		var antes: Vector2 = {"cima": Vector2.UP, "baixo": Vector2.DOWN, "esquerda": Vector2.LEFT, "direita": Vector2.RIGHT}[seta]
		if absf(rad_to_deg(antes.angle_to(desvio))) < 45.0 + FOLGA_DA_SETA:
			return
	_trocar_seta(nova)


static func lado_de(v: Vector2) -> String:
	if absf(v.x) > absf(v.y):
		return "direita" if v.x > 0.0 else "esquerda"
	return "baixo" if v.y > 0.0 else "cima"


func _trocar_seta(nova: String) -> void:
	if nova == seta:
		return
	if seta != "":
		BotaoDeToque.enviar("manobra_" + seta, false)
	seta = nova
	if seta != "":
		BotaoDeToque.enviar("manobra_" + seta, true)


func _acelerar(sim: bool) -> void:
	if sim == forte:
		return
	forte = sim
	BotaoDeToque.enviar("acelerar", sim)


func _draw() -> void:
	var r := raio()
	var c := centro if dedo >= 0 else descanso
	draw_circle(c, r, Color(Constantes.COR_PRETO, 0.34))
	draw_arc(c, r, 0.0, TAU, 40, Constantes.COR_VERDE_ACIDO if forte else Color(Constantes.COR_PAPEL, 0.75), 5.0 if forte else 3.0)
	for lado: String in TeclaDeSucata.SETAS:
		var giro: float = TeclaDeSucata.SETAS[lado]
		var pontos := PackedVector2Array()
		for p: Vector2 in [Vector2(0, -0.86), Vector2(0.13, -0.68), Vector2(-0.13, -0.68)]:
			pontos.append(c + (p * r).rotated(giro))
		draw_colored_polygon(pontos, Constantes.COR_VERDE_ACIDO if lado == seta else Color(Constantes.COR_PAPEL, 0.7))
	# A manopla é uma roda de skate.
	var m := c + (valor.normalized() * r * lerpf(MEIO, BORDA, minf(valor.length(), 1.0)) if valor != Vector2.ZERO else Vector2.ZERO)
	draw_circle(m, r * 0.42, Constantes.COR_PRETO)
	draw_circle(m, r * 0.38, Constantes.COR_PAPEL)
	draw_circle(m, r * 0.2, Constantes.COR_CONCRETO_CLARO)
	draw_circle(m, r * 0.1, Constantes.COR_PRETO)
