class_name CameraDoMapa
extends Camera3D
## Câmera do mapa: perto, atrás e acima do skatista, com suavidade, chegando para a frente quando um prédio
## entra no meio. Segurar a tecla do mapa sobe para a vista da cidade inteira; uma cena curta pode
## tomar a câmera emprestada (`mostrar`).

const DISTANCIA := 9.6
const INCLINACAO := 0.47
const DISTANCIA_MINIMA := 3.6
const ALVO := Vector3(0, 1.9, 0)
const CAMPO := 46.0
const CAMPO_DO_ALTO := 40.0
const SENSIBILIDADE := 0.005
const INCLINACAO_NA_PORTA := 0.3
## Parte da tela que a vista da porta usa: lados, em cima (nível e latinhas) e embaixo (botão ENTRAR).
const FOLGA_DA_PORTA := Vector3(0.93, 0.83, 0.6)

var relevo: RelevoDoMapa
var skatista: SkatistaDoMapa
## 0 = no skatista, 1 = no alto.
var altura_do_mapa := 0.0
var no_alto := false
## Vista de cima: ponto olhado e distância.
var centro := Vector3.ZERO
var distancia_do_alto := 186.0

var _giro := 0.0
var _inclina := INCLINACAO
var _distancia := DISTANCIA
var _foco := Vector3.ZERO
var _emprestada := Transform3D()
var _emprestimo := 0.0
var _emprestimo_alvo := 0.0
## Diante de uma porta: os pontos que têm de caber na tela e quanto a câmera já foi para lá.
var _da_porta := PackedVector3Array()
var _na_porta := 0.0
var _vista_da_porta := Transform3D()
## Quem gira a câmera na mão diante da porta fica com ela até sair dali.
var _largou_a_porta := false


func _ready() -> void:
	fov = CAMPO
	far = 420.0
	near = 0.1


func colocar(giro: float) -> void:
	_giro = giro
	_foco = skatista.position + ALVO
	_distancia = DISTANCIA
	_aplicar(1.0)


## Direção no plano do mundo para o comando (x = direita, y = para baixo na tela).
func para_o_mundo(comando: Vector2) -> Vector2:
	return comando.rotated(-_giro)


func girar(comando: Vector2) -> void:
	if comando.length() > 0.004:
		_largou_a_porta = true
	_giro = wrapf(_giro - comando.x, -PI, PI)
	_inclina = clampf(_inclina + comando.y, 0.2, 1.15)


## Empresta a câmera para uma cena curta olhando `alvo` a partir de `de`.
func mostrar(de: Vector3, alvo: Vector3) -> void:
	_emprestada = Transform3D(Basis.IDENTITY, de).looking_at(alvo, Vector3.UP)
	_emprestimo_alvo = 1.0


func devolver() -> void:
	_emprestimo_alvo = 0.0


## Diante de uma porta, enquadra o skatista, o nome do lugar e o tapume (lista vazia = câmera normal).
func olhar_a_porta(pontos: PackedVector3Array) -> void:
	if pontos.is_empty():
		_largou_a_porta = false
		_da_porta = pontos
		return
	_da_porta = PackedVector3Array() if _largou_a_porta else pontos


## A vista mais próxima, olhando para a porta, em que todos os pontos cabem na tela com folga.
static func enquadramento(pontos: PackedVector3Array, proporcao: float) -> Transform3D:
	var base := Basis(Vector3.RIGHT, -INCLINACAO_NA_PORTA)
	var ty := tan(deg_to_rad(CAMPO * 0.5))
	var tx := ty * proporcao * FOLGA_DA_PORTA.x
	var cima := ty * FOLGA_DA_PORTA.y
	var baixo := ty * FOLGA_DA_PORTA.z
	var direita := -INF
	var esquerda := -INF
	var topo := -INF
	var pe := -INF
	for p in pontos:
		var q := p * base  # no referencial da câmera
		direita = maxf(direita, q.x + tx * q.z)
		esquerda = maxf(esquerda, -q.x + tx * q.z)
		topo = maxf(topo, q.y + cima * q.z)
		pe = maxf(pe, -q.y + baixo * q.z)
	var z := maxf((direita + esquerda) / (2.0 * tx), (topo + pe) / (cima + baixo))
	# O que sobrar na altura fica embaixo do quadro: o assunto encosta no alto.
	return Transform3D(base, base * Vector3((direita - esquerda) * 0.5, lerpf(topo - cima * z, baixo * z - pe, 0.5), z))


func na_porta() -> bool:
	return _na_porta > 0.98


func emprestada() -> bool:
	return _emprestimo > 0.02


func _process(delta: float) -> void:
	if skatista == null:
		return
	_aplicar(delta)


func _aplicar(delta: float) -> void:
	# Vai girando para trás de quem anda; vindo na direção da câmera, ela fica quieta.
	var v := skatista.velocidade
	if v.length() > 2.0:
		var desvio := wrapf(atan2(-v.x, -v.y) - _giro, -PI, PI)
		_giro = wrapf(_giro + desvio * maxf(cos(desvio) + 0.35, 0.0) * 0.95 * delta, -PI, PI)
	_foco = _foco.lerp(skatista.position + ALVO, 1.0 - exp(-9.0 * delta))
	var para_tras := Basis(Vector3.UP, _giro) * Basis(Vector3.RIGHT, -_inclina) * Vector3.BACK
	var livre := _distancia_livre(_foco, para_tras)
	_distancia = lerpf(_distancia, livre, 1.0 - exp(-(16.0 if livre < _distancia else 3.0) * delta))
	var perto := Transform3D(Basis.IDENTITY, _foco + para_tras * _distancia).looking_at(_foco, Vector3.UP)
	_na_porta = move_toward(_na_porta, 0.0 if _da_porta.is_empty() else 1.0, delta * 1.9)
	if not _da_porta.is_empty():
		var tela := get_viewport().get_visible_rect().size
		var nova := enquadramento(_da_porta, tela.x / maxf(tela.y, 1.0))
		_vista_da_porta = nova if _na_porta < 0.05 else _vista_da_porta.interpolate_with(nova, 1.0 - exp(-10.0 * delta))
		# O comando de andar acompanha: para cima na tela é para dentro da porta.
		_giro = lerp_angle(_giro, 0.0, 1.0 - exp(-5.0 * delta))
	if _na_porta > 0.0:
		perto = perto.interpolate_with(_vista_da_porta, smoothstep(0.0, 1.0, _na_porta))
	altura_do_mapa = move_toward(altura_do_mapa, 1.0 if no_alto else 0.0, delta * 2.0)
	var alto := Transform3D(Basis.IDENTITY, centro + Vector3(0, 0.86, 0.52).normalized() * distancia_do_alto).looking_at(centro, Vector3.UP)
	var t := smoothstep(0.0, 1.0, altura_do_mapa)
	var final := perto.interpolate_with(alto, t)
	_emprestimo = move_toward(_emprestimo, _emprestimo_alvo, delta * 2.2)
	if _emprestimo > 0.0:
		final = final.interpolate_with(_emprestada, smoothstep(0.0, 1.0, _emprestimo))
	global_transform = final
	fov = lerpf(CAMPO, CAMPO_DO_ALTO, t)


func _distancia_livre(de: Vector3, direcao: Vector3) -> float:
	var d := 0.8
	while d < DISTANCIA:
		if relevo.solido(de + direcao * d):
			return maxf(d - 0.5, DISTANCIA_MINIMA)
		d += 0.4
	return DISTANCIA
