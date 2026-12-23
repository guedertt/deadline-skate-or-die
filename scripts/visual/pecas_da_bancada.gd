class_name PecasDaBancada
extends OficinaDeObjetos
## A peça de cada melhoria da Oficina. Cada uma fica em cima de uma chapa com um furo por nível: nível comprado é
## parafuso apertado no furo (`furos()`). Melhoria nova sem função aqui: o teste reprova.

const TABELA := {
	"saude_de_ferro": "coração de motor", "treino_de_rua": "halter de cano", "mente_afiada": "rádio velho", "bolso_magnetico": "ímã com latinhas",
	"sucateiro": "carrinho de sucata", "sorte_grande": "dado de porca", "respiracao_de_combo": "fole", "segunda_chance": "coração remendado",
}
## Tamanho da chapa de baixo (m) e altura em que a peça senta.
const CHAPA := Vector3(1.24, 0.07, 1.0)


static func tem(id: String) -> bool:
	return TABELA.has(id) and PecasDaBancada.new().has_method("_" + id)


static func construir(id: String) -> MeshInstance3D:
	var o := PecasDaBancada.new()
	if tem(id):
		o.call("_" + id)
	return o.modelo()


## Onde ficam os furos na chapa, da esquerda para a direita, na beira da frente.
static func furos(quantos: int) -> PackedVector3Array:
	var lista := PackedVector3Array()
	for i in quantos:
		lista.append(Vector3((i - (quantos - 1) * 0.5) * 0.21, CHAPA.y, CHAPA.z * 0.5 - 0.13))
	return lista


static func chapa(quantos: int) -> MeshInstance3D:
	var malha := MalhaLowPoly.new()
	malha.caixa(Vector3(0, CHAPA.y * 0.5, 0), CHAPA, FERRO_ESCURO, Vector3.ZERO, FERRO_ESCURO.lightened(0.12))
	for lado: float in [-1.0, 1.0]:
		malha.caixa(Vector3(lado * CHAPA.x * 0.5, CHAPA.y * 0.5, 0), Vector3(0.05, CHAPA.y * 1.4, CHAPA.z), FERRUGEM)
	for f in furos(quantos):
		malha.cilindro(f, 0.068, 0.006, 8, TINTA)
	return malha.instancia()


static func parafuso_de_nivel() -> MeshInstance3D:
	var malha := MalhaLowPoly.new()
	malha.cilindro(Vector3(0, -0.06, 0), 0.035, 0.07, 6, FERRO)
	malha.cilindro(Vector3.ZERO, 0.085, 0.06, 6, LATAO)
	malha.cilindro(Vector3(0, 0.06, 0), 0.05, 0.02, 6, LATAO.lightened(0.3))
	return malha.instancia()


## Chave de boca: aperta o parafuso quando compra e escorrega quando faltam latinhas.
static func chave() -> MeshInstance3D:
	var o := PecasDaBancada.new()
	o.placa(pontos([-7, 0, -6, -76, -13, -86, -9, -98, 9, -98, 13, -86, 6, -76, 7, 0, 17, 9, 17, 26, 7, 32, 6, 15, -6, 15, -7, 32, -17, 26, -17, 9]), -4, 4, FERRO.lightened(0.12))
	o.placa(pontos([-3, -14, -3, -66, 3, -66, 3, -14]), -5, 5, VERMELHO)
	return o.modelo()


# --- As oito peças ----------------------------------------------------------------------------------------
func _saude_de_ferro() -> void:
	coracao(Vector3(0, 0, 0), 36, 15, Color("b8402f"))
	for i in 4:  # aletas do cilindro
		caixa(Vector3(0, -14 + i * 9, 0), Vector3(52 - absf(i - 2.0) * 5, 3, 44), FERRO)
	for lado: float in [-1.0, 1.0]:
		cano_torto([Vector3(lado * 14, 22, 0), Vector3(lado * 16, 42, 0), Vector3(lado * 34, 46, 0)], 7, FERRO_ESCURO)
		cano(Vector3(lado * 34, 46, 0), Vector3(lado * 42, 47, 0), 9, LATAO)
	cano(Vector3(0, 18, 0), Vector3(0, 40, 0), 6, LATAO)
	parafuso(Vector3(0, 2, 22), 8, LATAO)


func _treino_de_rua() -> void:
	cano(Vector3(-46, 0, 0), Vector3(46, 0, 0), 5, FERRO)
	for lado: float in [-1.0, 1.0]:
		cano(Vector3(lado * 24, 0, 0), Vector3(lado * 33, 0, 0), 30, TINTA.lightened(0.1), 12)
		cano(Vector3(lado * 33, 0, 0), Vector3(lado * 42, 0, 0), 23, FERRUGEM, 12)
		cano(Vector3(lado * 42, 0, 0), Vector3(lado * 47, 0, 0), 9, LATAO, 6)
	for i in 4:
		cano(Vector3(-14 + i * 8, 0, 0), Vector3(-9 + i * 8, 0, 0), 6.4, VERMELHO)


func _mente_afiada() -> void:
	caixa(Vector3(0, -10, 0), Vector3(92, 56, 32), Color("8a4b2a"))
	caixa(Vector3(0, -10, 15), Vector3(84, 48, 4), PAPEL.darkened(0.1))
	disco(Vector3(-21, -12, 18), 18, 4, TINTA, 12)
	for i in 3:
		aro(Vector3(-21, -12, 20.4), 5.0 + i * 5, 1.1, FERRO, 10)
	caixa(Vector3(21, 2, 17.6), Vector3(34, 11, 2), Color("ffd66b"))
	caixa(Vector3(16, 2, 19), Vector3(2, 11, 1), VERMELHO)
	for x: float in [11.0, 31.0]:
		disco(Vector3(x, -20, 19), 6.5, 6, LATAO, 9)
	cano(Vector3(34, 18, -8), Vector3(46, 50, -12), 1.4, FERRO)
	bola(Vector3(46, 50, -12), Vector3(3, 3, 3), VERMELHO, 6, 4)
	aro(Vector3(-4, 18, 0), 20, 2.6, COURO, 8, 0.0, 0.5, 0.6)


func _bolso_magnetico() -> void:
	aro(Vector3(0, 12, 0), 25, 10, VERMELHO, 9, 0.0, 0.5)
	for lado: float in [-1.0, 1.0]:
		cano(Vector3(lado * 25, 12, 0), Vector3(lado * 25, -8, 0), 10, VERMELHO, 6)
		cano(Vector3(lado * 25, -8, 0), Vector3(lado * 25, -22, 0), 10.6, FERRO.lightened(0.25), 6)
	lata(Vector3(-24, -34, 3), 9, 24, GOSMA)
	lata(Vector3(5, -36, 6), 8, 22, OURO)
	lata(Vector3(27, -33, 0), 9, 24, GOSMA)
	for p: Vector3 in [Vector3(-8, -20, 4), Vector3(12, -12, 0), Vector3(-6, -4, 2)]:
		parafuso(p, 4, LATAO)


func _sucateiro() -> void:
	var grade := FERRO.lightened(0.1)
	for y: float in [-14.0, 2.0, 18.0]:
		var abre := 1.0 + (y + 14.0) * 0.006
		for z: float in [-18.0, 18.0]:
			cano(Vector3(-32 * abre, y, z * abre), Vector3(32 * abre, y, z * abre), 1.6, grade, 5)
		for x: float in [-32.0, 32.0]:
			cano(Vector3(x * abre, y, -18 * abre), Vector3(x * abre, y, 18 * abre), 1.6, grade, 5)
	for i in 5:
		for z: float in [-19.0, 19.0]:
			cano(Vector3(-32 + i * 16, -14, z), Vector3(-34 + i * 17, 18, z), 1.3, grade, 5)
	caixa(Vector3(0, -15, 0), Vector3(64, 3, 36), FERRO_ESCURO)
	cano_torto([Vector3(34, 18, -18), Vector3(46, 30, -18), Vector3(46, 30, 18), Vector3(34, 18, 18)], 2.6, VERMELHO)
	for x: float in [-24.0, 24.0]:
		for z: float in [-15.0, 15.0]:
			cano(Vector3(x, -30, z - 3), Vector3(x, -30, z + 3), 8, TINTA, 9)
			cano(Vector3(x, -16, z), Vector3(x, -28, z), 2, FERRO, 5)
	lata(Vector3(-16, 8, 2), 10, 36, GOSMA)
	caixa(Vector3(8, 8, -4), Vector3(18, 34, 16), FERRUGEM, Vector3(10, 20, 24))
	cano(Vector3(18, -8, 6), Vector3(26, 38, 0), 4, LATAO)
	disco(Vector3(0, 18, 8), 11, 5, PAPEL, 10)


func _sorte_grande() -> void:
	var antes := m.base
	m.base = antes * Transform3D(Basis.from_euler(Vector3(0.38, 0.62, 0.12)), Vector3.ZERO)
	caixa(Vector3.ZERO, Vector3(52, 52, 52), FERRO.lightened(0.15))
	# Cada ponto do dado é uma porca parafusada.
	var pontas := {Vector3.BACK: [Vector2(-14, 14), Vector2.ZERO, Vector2(14, -14)], Vector3.RIGHT: [Vector2(-13, -13), Vector2(13, 13), Vector2(-13, 13), Vector2(13, -13), Vector2.ZERO],
		Vector3.UP: [Vector2.ZERO], Vector3.LEFT: [Vector2(-13, -13), Vector2(13, 13)], Vector3.FORWARD: [Vector2(-13, 0), Vector2(13, 0), Vector2(-13, 15), Vector2(13, 15), Vector2(-13, -15), Vector2(13, -15)]}
	for n: Vector3 in pontas:
		var u := Vector3.UP.cross(n) if absf(n.y) < 0.5 else Vector3.RIGHT
		var v := n.cross(u)
		for p: Vector2 in pontas[n]:
			var c := n * 25.0 + u * p.x + v * p.y
			cano(c, c + n * 6, 7.4, LATAO, 6)
			cano(c + n * 5.6, c + n * 6.6, 3.4, TINTA, 6)
	m.base = antes


func _respiracao_de_combo() -> void:
	var antes := m.base
	m.base = antes * Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(12)), Vector3.ZERO)
	for i in 5:  # sanfona
		var y := -16.0 + i * 8.0
		m.cilindro(Vector3(4, y, 0), 21 + i * 1.5, 4, 10, COURO, Vector3.ZERO, 26 + i * 1.5)
		m.cilindro(Vector3(4, y + 4, 0), 26 + i * 1.5, 4, 10, COURO.lightened(0.12), Vector3.ZERO, 22.5 + i * 1.5)
	for y: float in [-21.0, 26.0]:
		caixa(Vector3(6, y, 0), Vector3(68, 6, 52), MADEIRA)
	cano(Vector3(-28, -21, 0), Vector3(-50, -24, 0), 7, LATAO, 8, 3)
	cano(Vector3(38, 26, 0), Vector3(50, 28, 0), 4, MADEIRA.darkened(0.2))
	cano(Vector3(38, -21, 0), Vector3(50, -22, 0), 4, MADEIRA.darkened(0.2))
	for x: float in [-18.0, 6.0, 30.0]:
		bola(Vector3(x, 26, 26), Vector3(3, 3, 2), LATAO, 6, 4)
	m.base = antes


func _segunda_chance() -> void:
	coracao(Vector3(0, 2, 0), 40, 12, Color("c42f4a"))
	caixa(Vector3(14, 12, 14), Vector3(26, 24, 6), Color("4f86b8"), Vector3(0, 0, -14))
	for i in 4:
		caixa(Vector3(5 + i * 6.5, 25 - i * 1.7, 17), Vector3(1.8, 8, 2), PAPEL, Vector3(0, 0, -14))
		caixa(Vector3(1.0 + i * 6.5, 0.6 - i * 1.7, 17), Vector3(1.8, 8, 2), PAPEL, Vector3(0, 0, -14))
	m.viga(Vector3(-20, 28, 16), Vector3(-12, 8, 17), Vector2(3, 2), TINTA)
	m.viga(Vector3(-12, 8, 17), Vector3(-20, -8, 16), Vector2(3, 2), TINTA)
	for r: Array in [[-17.0, 19.0, 20.0], [-16.0, 1.0, -28.0]]:
		caixa(Vector3(r[0], r[1], 18), Vector3(15, 4, 3), FERRO.lightened(0.2), Vector3(0, 0, r[2]))
	cano_torto([Vector3(8, 30, 0), Vector3(12, 46, 0), Vector3(28, 48, 0)], 5, FERRO_ESCURO)
