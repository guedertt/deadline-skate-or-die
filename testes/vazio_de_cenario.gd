class_name VazioDeCenario
extends RefCounted
## Régua do vazio de CENÁRIO (a MapaDeVazios mede o vazio de manobra): grade de 6 × 6 m sobre o chão em que dá
## para andar; casa vazia = nenhum objeto do tema a menos de 8 m. A arena do chefe e o miolo das linhas de combo
## ficam de fora, porque precisam de espaço (e os bowls, que já são a peça). Usada pelos testes e por ferramentas/qa/vazio_de_cenario.gd.

const CASA := 6
const PERTO := 8.0
const MAXIMO := 0.05
const RAIO_DA_ARENA := 9.0
## Coisa pequena (tomate, chinelo) não enche lugar: só conta objeto de pelo menos isto de altura.
const ALTURA_MINIMA := 0.5

var chao: MapaDeVazios
## Canto da casa → distância ao objeto mais próximo (INF = nenhum).
var casas: Dictionary = {}
var objetos: Array = []


## `antes` = só com o que a fase já tinha na 6.1.
static func medir(pista: ConstrutorDeCenario, antes := false, chao_pronto: MapaDeVazios = null) -> VazioDeCenario:
	var v := VazioDeCenario.new()
	v.chao = chao_pronto if chao_pronto else MapaDeVazios.medir(pista)
	for o: Array in pista.recheio.tema.objetos:
		if not antes or not o[2]:
			v.objetos.append(o)
	var m := v.chao
	for z in range(0, m.fundura, CASA):
		for x in range(0, m.largura, CASA):
			var quantos := 0
			for dz in CASA:
				for dx in CASA:
					var i := m._indice(x + dx, z + dz)
					if i >= 0 and m.chao[i] == 1:
						quantos += 1
			var c := Vector2(m.origem.x + x + CASA * 0.5, m.origem.y + z + CASA * 0.5)
			if quantos < CASA * CASA / 3 or v._fica_de_fora(pista, c):
				continue
			var menor := INF
			for o: Array in v.objetos:
				menor = minf(menor, c.distance_to(Vector2(o[1].x, o[1].z)))
			v.casas[Vector2i(x, z)] = menor
	return v


func _fica_de_fora(pista: ConstrutorDeCenario, c: Vector2) -> bool:
	if c.distance_to(Vector2(pista.ponto_arena.x, pista.ponto_arena.z)) < RAIO_DA_ARENA:
		return true
	for a in pista.areas_de_manobra:
		if a.has_point(c):
			return true
	for l: LinhaDeCombo in pista.recheio.linhas:
		for i in l.passos.size():
			var a: Vector3 = l.passos[i][1]
			var b: Vector3 = l.passos[i][2]
			if Geometry2D.get_closest_point_to_segment(c, Vector2(a.x, a.z), Vector2(b.x, b.z)).distance_to(c) < 2.5:
				return true
	return false


func vazias() -> int:
	return casas.values().filter(func(d: float) -> bool: return d >= PERTO).size()


func fracao() -> float:
	return float(vazias()) / maxi(casas.size(), 1)


## Vista de cima: verde perto de objeto, vermelho vazio, ponto branco = objeto.
func desenhar() -> Image:
	var escala := 4
	var img := Image.create(chao.largura * escala, chao.fundura * escala, false, Image.FORMAT_RGB8)
	img.fill(Color(0.1, 0.1, 0.12))
	for z in chao.fundura:
		for x in chao.largura:
			if chao.chao[z * chao.largura + x] == 1:
				img.fill_rect(Rect2i(x * escala, z * escala, escala, escala), Color(0.3, 0.3, 0.33))
	for casa: Vector2i in casas:
		var d: float = casas[casa]
		var cor := Color(0.85, 0.15, 0.12) if d >= PERTO else Color(0.2, 0.6, 0.3).lerp(Color(0.8, 0.75, 0.25), d / PERTO)
		img.fill_rect(Rect2i(casa.x * escala + 1, casa.y * escala + 1, CASA * escala - 2, CASA * escala - 2), cor)
	for o: Array in objetos:
		var p := Vector2i(roundi((o[1].x - chao.origem.x) * escala), roundi((o[1].z - chao.origem.y) * escala))
		img.fill_rect(Rect2i(p - Vector2i(3, 3), Vector2i(7, 7)), Color.WHITE)
	return img
