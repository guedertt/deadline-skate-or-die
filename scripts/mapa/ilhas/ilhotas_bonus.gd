extends IlhaDoMapa
## As ilhotas das pistas bônus: pequenas, meio escondidas, cada uma com uma peça grande que diz o que é.

const VERDE := Color(0.55, 1.0, 0.3)


func _init() -> void:
	borda_do_lugar = ["entulho", "vazio", "tapume", "pneus", "vazio", "muro"]


func _desenhar_contorno() -> void:
	altura = {"corrimao_sem_fim": 8.0, "show_de_manobras": 9.0, "trilho_energizado": 9.0, "toboga_sem_fim": 13.0, "revanche_do_rei": 14.0}.get(id, 8.0)
	contorno = contorno_de([9.6, 8.8, 9.4, 9.0, 9.8, 8.8, 9.6, 9.2, 9.5, 8.9], 0.6)


func _montar_lugar() -> void:
	entrada = Vector3(0, 0, -1.4)
	chegada = Vector3(0, 0, 3.2)
	lugar_do_tapume = Vector3(5.2, 0, -0.4)
	call("_" + id)
	luz(Vector3(0, 3.4, 0), Color(0.6, 1.0, 0.45), 11.0, 1.8)
	latinhas = [Vector3(-6.4, 0, 3.0), Vector3(2.0, 0, 6.6)]


## A boca no chão, com o contorno pichado em verde.
func _boca(cor := Color(0.08, 0.08, 0.1)) -> void:
	malha.material = MAT_LISO
	for i in 10:
		var a := TAU * i / 10
		var b := TAU * (i + 1) / 10
		malha._triangulo_orientado(Vector3(0, 0.03, -1.4), Vector3(cos(b) * 1.8, 0.03, -1.4 + sin(b) * 1.8), Vector3(cos(a) * 1.8, 0.03, -1.4 + sin(a) * 1.8), cor, Vector3.UP)
		_malha_brilho(VERDE, 1.6).viga(Vector3(cos(a) * 1.8, 0.05, -1.4 + sin(a) * 1.8), Vector3(cos(b) * 1.8, 0.05, -1.4 + sin(b) * 1.8), Vector2(0.14, 0.06), Color.WHITE)


## Corrimão em saca-rolha subindo para o nada.
func _corrimao_sem_fim() -> void:
	_boca()
	var antes := Vector3(3.4, 0.3, -4.6)
	for i in range(1, 34):
		var a := i * 0.42
		var r := 3.4 - i * 0.045
		var p := Vector3(cos(a) * r, 0.3 + i * 0.27, -4.6 + sin(a) * r)
		malha.viga(antes, p, Vector2(0.16, 0.16), Color(0.85, 0.3, 0.22))
		if i % 4 == 0:
			malha.viga(p, Vector3(p.x * 0.1, p.y - 0.8, -4.6), Vector2(0.07, 0.07), Color(0.45, 0.46, 0.5))
		antes = p
	malha.cilindro(Vector3(0, 0, -4.6), 0.3, 9.4, 7, Color(0.4, 0.41, 0.46))
	colisao_cilindro(Vector3(0, 0, -4.6), 0.4, 9.0)
	corrimao(Vector3(-5.6, 0, 1.6), Vector3(-1.6, 0, 5.8), 0.62)


## Palco com caixas de som e a guitarra gigante.
func _show_de_manobras() -> void:
	malha.material = MAT_MADEIRA
	bloco(Vector3(0, 0.5, -5.2), Vector3(9.0, 1.0, 3.8), Color(0.32, 0.22, 0.2))
	malha.material = MAT_LISO
	for x: float in [-3.6, 3.6]:
		for j in 2:
			bloco(Vector3(x, 1.9 + j * 1.7, -5.6), Vector3(1.7, 1.6, 1.3), Color(0.1, 0.1, 0.12), 0)
			malha.cilindro(Vector3(x, 1.9 + j * 1.7, -4.96), 0.6, 0.06, 9, Color(0.35, 0.35, 0.4), Vector3(90, 0, 0))
	var antigo := malha.base
	malha.base = Transform3D(Basis.from_euler(Vector3(0, 0, deg_to_rad(-22.0))), Vector3(0.2, 3.2, -6.0))
	malha.esfera(Vector3(0, 0, 0), Vector3(1.6, 1.4, 0.35), Color(0.9, 0.2, 0.3), 8, 5)
	malha.esfera(Vector3(0, 1.4, 0), Vector3(1.15, 1.0, 0.33), Color(0.9, 0.2, 0.3), 8, 5)
	malha.caixa(Vector3(0, 4.0, 0.2), Vector3(0.42, 4.6, 0.16), Color(0.5, 0.33, 0.2))
	malha.caixa(Vector3(0, 6.6, 0.2), Vector3(0.75, 1.0, 0.18), Color(0.12, 0.12, 0.13))
	malha.caixa(Vector3(0, 0.3, 0.36), Vector3(0.9, 0.2, 0.1), Color(0.9, 0.9, 0.9))
	malha.base = antigo
	letreiro = letra(LetreiroDoLugar.Tipo.LAMPADAS, "SHOW", Vector3(0, 0.52, -3.18), 0, 0.8, Color(0.6, 0.95, 0.35), 3.0)
	_boca()


## Bobina de raio com os trilhos em volta.
func _trilho_energizado() -> void:
	_boca()
	malha.material = MAT_FERRUGEM
	malha.cilindro(Vector3(0, 0, -5.4), 1.4, 1.0, 9, Color(0.5, 0.42, 0.4), Vector3.ZERO, 1.0)
	malha.material = MAT_LISO
	for i in 7:
		malha.tubo(Vector3(0, 1.1 + i * 0.7, -5.4), 0.95 - i * 0.05, 0.4, 0.34, 9, Color(0.78, 0.45, 0.25))
	malha.cilindro(Vector3(0, 1, -5.4), 0.34, 5.2, 7, Color(0.55, 0.57, 0.62))
	_malha_brilho(Color(0.5, 0.85, 1.0), 2.6).esfera(Vector3(0, 6.9, -5.4), Vector3.ONE * 1.1, Color.WHITE, 8, 6)
	for q: Array in [[Vector3(2.4, 5.4, -4.4), Vector3(3.6, 3.2, -4.2)], [Vector3(-2.2, 6.0, -4.8), Vector3(-3.8, 4.0, -4.4)], [Vector3(0.9, 8.4, -5.0), Vector3(2.2, 9.4, -5.6)]]:
		_malha_brilho(Color(0.6, 0.9, 1.0), 3.0).viga(Vector3(0, 6.9, -5.4), q[0], Vector2(0.1, 0.1), Color.WHITE)
		_malha_brilho(Color(0.6, 0.9, 1.0), 3.0).viga(q[0], q[1], Vector2(0.07, 0.07), Color.WHITE)
	colisao_cilindro(Vector3(0, 0, -5.4), 1.4, 7.0)
	var volta := PackedVector3Array()
	for i in 9:
		var a := PI * 0.24 + i * 0.25
		volta.append(Vector3(cos(a) * 6.6, 0.6, sin(a) * 6.6 - 0.6))
	trilho_curvo(volta, Color(0.65, 0.66, 0.72), 2, 0.14)


## Caracol de tobogã que entra no próprio rabo.
func _toboga_sem_fim() -> void:
	_boca()
	malha.material = MAT_LISO
	for i in 30:
		var a := i * 0.5
		var b := (i + 1) * 0.5
		var r := 3.3
		var pa := Vector3(cos(a) * r, 0.5 + i * 0.26, -4.4 + sin(a) * r * 0.9)
		var pb := Vector3(cos(b) * r, 0.5 + (i + 1) * 0.26, -4.4 + sin(b) * r * 0.9)
		malha.viga(pa, pb, Vector2(1.2, 0.14), [Color(0.3, 0.75, 1.0), Color(1.0, 0.8, 0.25), Color(1.0, 0.45, 0.6)][i / 10])
	malha.cilindro(Vector3(0, 0, -4.4), 0.4, 8.6, 8, Color(0.9, 0.88, 0.84))
	malha.cilindro(Vector3(0, 8.6, -4.4), 2.4, 1.4, 9, Color(0.55, 1.0, 0.35), Vector3.ZERO, 0.1)
	colisao_cilindro(Vector3(0, 0, -4.4), 0.5, 8.0)
	corrimao(Vector3(-6.0, 0, 2.6), Vector3(-0.6, 0, 6.2), 0.62)


## Cone de trânsito gigante com a coroa e os carros amassados em volta.
func _revanche_do_rei() -> void:
	malha.material = MAT_LISO
	var p := Vector3(0, 0, -5.0)
	malha.caixa(p + Vector3(0, 0.2, 0), Vector3(5.0, 0.4, 5.0), Color(0.95, 0.42, 0.1), Vector3(0, 12, 0))
	for i in 4:
		var y := 0.4 + i * 1.7
		malha.cilindro(p + Vector3(0, y, 0), 2.0 - i * 0.46, 1.7, 10, Color(1.0, 0.45, 0.1) if i % 2 == 0 else Color(0.95, 0.95, 0.9), Vector3.ZERO, 1.54 - i * 0.46)
	for i in 6:  # coroa
		var a := TAU * i / 6
		malha.cilindro(p + Vector3(cos(a) * 0.7, 6.4, sin(a) * 0.7), 0.26, 1.0, 4, Color(1.0, 0.8, 0.2), Vector3.ZERO, 0.02)
	malha.cilindro(p + Vector3(0, 6.1, 0), 0.9, 0.5, 9, Color(1.0, 0.8, 0.2))
	colisao_cilindro(p, 2.5, 7.0)
	carro(Vector3(-6.0, 0, -2.0), 30, Color(0.3, 0.45, 0.7), true)
	carro(Vector3(-5.6, 0, 5.2), 100, Color(0.7, 0.6, 0.2), true)
	_boca()
