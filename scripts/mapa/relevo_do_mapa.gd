class_name RelevoDoMapa
extends RefCounted
## O chão do mapa da cidade, em números: caixas, rampas, cilindros e pisos poligonais com altura, cada um de um
## grupo que liga e desliga (uma ligação quebrada não tem chão). O SkatistaDoMapa pergunta aqui onde
## pode pisar: onde não há chão nenhum é mar, e no mar ninguém entra. Também guarda os trilhos.
##
## Sem física: as mesmas contas valem com ou sem tela, e os testes varrem as bordas inteiras.

const NADA := -INF
## Degrau que o skatista sobe sem pular.
const DEGRAU := 0.35
const ALTURA_DO_SKATISTA := 1.6
const CELULA := 6.0
const RAIO := 0.35
const PONTOS_DO_ANEL := 8

enum Tipo { CAIXA, RAMPA, CILINDRO, PISO }


class Forma:
	var tipo := Tipo.CAIXA
	var centro := Vector2.ZERO
	## Lado local X e Z no plano do mundo.
	var eixo_x := Vector2.RIGHT
	var eixo_z := Vector2.DOWN
	var meio := Vector2.ONE
	var base := 0.0
	var topo := 0.0
	## Rampa: pontos (z local a partir da frente, altura do topo), em ordem crescente de z.
	var perfil := PackedVector2Array()
	var poligono := PackedVector2Array()
	var grupo := ""

	## Altura do topo no ponto, ou NADA fora da forma.
	func altura(p: Vector2) -> float:
		if tipo == Tipo.PISO:
			return topo if Geometry2D.is_point_in_polygon(p, poligono) else NADA
		var d := p - centro
		if tipo == Tipo.CILINDRO:
			return topo if d.length_squared() <= meio.x * meio.x else NADA
		var x := d.dot(eixo_x)
		if absf(x) > meio.x:
			return NADA
		var z := d.dot(eixo_z)
		if absf(z) > meio.y:
			return NADA
		if tipo == Tipo.CAIXA:
			return topo
		z += meio.y
		for i in perfil.size() - 1:
			if z <= perfil[i + 1].x:
				return base + lerpf(perfil[i].y, perfil[i + 1].y, inverse_lerp(perfil[i].x, perfil[i + 1].x, z))
		return base + perfil[-1].y

	func limites() -> Rect2:
		if tipo == Tipo.PISO:
			var r := Rect2(poligono[0], Vector2.ZERO)
			for p in poligono:
				r = r.expand(p)
			return r
		var m := Vector2.ONE * meio.x if tipo == Tipo.CILINDRO \
			else Vector2(absf(eixo_x.x) * meio.x + absf(eixo_z.x) * meio.y, absf(eixo_x.y) * meio.x + absf(eixo_z.y) * meio.y)
		return Rect2(centro - m, m * 2.0)


## Trilho: caminho de pontos por onde o skate desliza.
class TrilhoDoMapa:
	var pontos := PackedVector3Array()
	var grupo := ""
	var nome := ""

	func comprimento() -> float:
		var total := 0.0
		for i in pontos.size() - 1:
			total += pontos[i].distance_to(pontos[i + 1])
		return total

	## [ponto, direção] a `s` metros do começo.
	func em(s: float) -> Array:
		for i in pontos.size() - 1:
			var trecho := pontos[i].distance_to(pontos[i + 1])
			if s <= trecho or i == pontos.size() - 2:
				return [pontos[i].lerp(pontos[i + 1], clampf(s / trecho, 0.0, 1.0)), (pontos[i + 1] - pontos[i]).normalized()]
			s -= trecho
		return [pontos[0], Vector3.FORWARD]

	## [distância no plano, metros desde o começo, ponto] do lugar mais perto de `p`.
	func mais_perto(p: Vector3) -> Array:
		var melhor := [INF, 0.0, pontos[0]]
		var antes := 0.0
		for i in pontos.size() - 1:
			var a := pontos[i]
			var b := pontos[i + 1]
			var ab := Vector2(b.x - a.x, b.z - a.z)
			var t := clampf(Vector2(p.x - a.x, p.z - a.z).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
			var q := a.lerp(b, t)
			var d := Vector2(p.x - q.x, p.z - q.z).length()
			if d < melhor[0]:
				melhor = [d, antes + a.distance_to(b) * t, q]
			antes += a.distance_to(b)
		return melhor


var formas: Array[Forma] = []
var trilhos: Array[TrilhoDoMapa] = []
var _celulas: Dictionary = {}
var _fechados: Dictionary = {}


# --- Montagem ---------------------------------------------------------------------------------------
func caixa(centro: Vector3, tamanho: Vector3, rotacao_y := 0.0, grupo := "") -> void:
	var f := _nova(Tipo.CAIXA, Vector2(centro.x, centro.z), rotacao_y, Vector2(tamanho.x, tamanho.z) * 0.5, grupo)
	f.base = centro.y - tamanho.y * 0.5
	f.topo = centro.y + tamanho.y * 0.5
	_guardar(f)


func cilindro(base: Vector3, raio: float, altura: float, grupo := "") -> void:
	var f := _nova(Tipo.CILINDRO, Vector2(base.x, base.z), 0.0, Vector2.ONE * raio, grupo)
	f.base = base.y
	f.topo = base.y + altura
	_guardar(f)


## Rampa que começa em `inicio` e segue o +Z local; `perfil` = (distância, altura acima do início).
func rampa(inicio: Vector3, rotacao_y: float, largura: float, perfil: PackedVector2Array, grupo := "") -> void:
	var comprimento := perfil[-1].x
	var angulo := deg_to_rad(rotacao_y)
	var frente := Vector2(sin(angulo), cos(angulo))
	var f := _nova(Tipo.RAMPA, Vector2(inicio.x, inicio.z) + frente * comprimento * 0.5, rotacao_y, Vector2(largura, comprimento) * 0.5, grupo)
	f.base = inicio.y
	f.perfil = perfil
	for p in perfil:
		f.topo = maxf(f.topo if f.topo != 0.0 else inicio.y, inicio.y + p.y)
	_guardar(f)


func piso(poligono: PackedVector2Array, altura: float, grupo := "", espessura := 1.0) -> void:
	var f := Forma.new()
	f.tipo = Tipo.PISO
	f.poligono = poligono
	f.topo = altura
	f.base = altura - espessura
	f.grupo = grupo
	_guardar(f)


func trilho(pontos: PackedVector3Array, grupo := "", nome := "") -> void:
	var t := TrilhoDoMapa.new()
	t.pontos = pontos
	t.grupo = grupo
	t.nome = nome
	trilhos.append(t)


func _nova(tipo: Tipo, centro: Vector2, rotacao_y: float, meio: Vector2, grupo: String) -> Forma:
	var f := Forma.new()
	f.tipo = tipo
	f.centro = centro
	var a := deg_to_rad(rotacao_y)
	f.eixo_x = Vector2(cos(a), -sin(a))
	f.eixo_z = Vector2(sin(a), cos(a))
	f.meio = meio
	f.grupo = grupo
	return f


func _guardar(f: Forma) -> void:
	formas.append(f)
	var r := f.limites()
	for x in range(floori(r.position.x / CELULA), floori(r.end.x / CELULA) + 1):
		for z in range(floori(r.position.y / CELULA), floori(r.end.y / CELULA) + 1):
			var chave := Vector2i(x, z)
			if not _celulas.has(chave):
				_celulas[chave] = []
			_celulas[chave].append(f)


## Grupo fechado = as formas e trilhos dele não existem para o skatista.
func fechar(grupo: String, fechado := true) -> void:
	if fechado:
		_fechados[grupo] = true
	else:
		_fechados.erase(grupo)


func fechado(grupo: String) -> bool:
	return _fechados.has(grupo)


# --- Perguntas --------------------------------------------------------------------------------------
func _perto(p: Vector2) -> Array:
	return _celulas.get(Vector2i(floori(p.x / CELULA), floori(p.y / CELULA)), [])


## [altura do chão alcançável de `y`, há parede nesse ponto?]. Chão NADA = mar.
func sondar(p: Vector2, y: float) -> Array:
	var chao := NADA
	var parede := false
	for f: Forma in _perto(p):
		if _fechados.has(f.grupo):
			continue
		var h := f.altura(p)
		if h == NADA:
			continue
		if h <= y + DEGRAU:
			chao = maxf(chao, h)
		elif f.base < y + ALTURA_DO_SKATISTA:
			parede = true
	return [chao, parede]


func chao(p: Vector2, y: float) -> float:
	return sondar(p, y)[0]


## Quanto o ponto é ruim para o skatista: 0 = livre; cada ponto do anel no mar ou na parede soma 1;
## 99 = o centro não serve.
func aperto(p: Vector2, y: float) -> int:
	var centro := sondar(p, y)
	if centro[1] or centro[0] == NADA:
		return 99
	var ruins := 0
	for i in PONTOS_DO_ANEL:
		var a := TAU * i / PONTOS_DO_ANEL
		var s := sondar(p + Vector2(cos(a), sin(a)) * RAIO, y)
		if s[1] or s[0] == NADA:
			ruins += 1
	return ruins


## Há algo sólido neste ponto do espaço (para a câmera não entrar em prédio)?
func solido(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for f: Forma in _perto(q):
		if _fechados.has(f.grupo) or p.y < f.base or p.y > f.topo:
			continue
		var h := f.altura(q)
		if h != NADA and p.y < h:
			return true
	return false


## Trilho aberto ao alcance: [trilho, metros desde o começo, ponto] ou [].
func trilho_perto(p: Vector3, alcance := 0.8) -> Array:
	var melhor := []
	var menor := alcance
	for t in trilhos:
		if _fechados.has(t.grupo):
			continue
		var m := t.mais_perto(p)
		var dy: float = p.y - (m[2] as Vector3).y
		if m[0] < menor and dy > -0.3 and dy < 0.45:
			menor = m[0]
			melhor = [t, m[1], m[2]]
	return melhor


## Pontos aonde dá para chegar ROLANDO (sem pular) a partir de `origem`, em passos de `passo` metros:
## {Vector2i: [altura, célula de onde veio]}.
func alcance_rolando(origem: Vector3, passo := 0.5) -> Dictionary:
	var inicio := Vector2i(roundi(origem.x / passo), roundi(origem.z / passo))
	var vistos := {inicio: [origem.y, inicio]}
	var fila := [inicio]
	var i := 0
	while i < fila.size():
		var c: Vector2i = fila[i]
		i += 1
		var y: float = vistos[c][0]
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
			var n := c + d
			if vistos.has(n):
				continue
			var p := Vector2(n) * passo
			if aperto(p, y) > 0:
				continue
			vistos[n] = [chao(p, y), c]
			fila.append(n)
	return vistos


## Caminho (pontos no plano) do alcance até o ponto mais perto de `alvo`.
static func caminho_ate(alcance: Dictionary, alvo: Vector3, passo := 0.5) -> PackedVector2Array:
	var a := Vector2(alvo.x, alvo.z)
	var melhor = null
	var menor := INF
	for c: Vector2i in alcance:
		var d := (Vector2(c) * passo).distance_squared_to(a)
		if d < menor:
			menor = d
			melhor = c
	var pontos := PackedVector2Array()
	while melhor != null:
		pontos.append(Vector2(melhor) * passo)
		var antes: Vector2i = alcance[melhor][1]
		melhor = antes if antes != melhor else null
	pontos.reverse()
	return pontos
