class_name ConstrutorDeBairro
extends ConstrutorDeCenario
## Bairro apertado (131 × 131 m, a menor das seis fases) montado em 3 × 3 quarteirões ligados por ruas, cercado por uma
## avenida de perímetro (área proibida, isolada com fita e vigiada pela viatura) e por prédios
## de fundo. Cada pista define a paleta (tema), a zona de cada quarteirão e o centro (a
## "assinatura" da fase, onde fica a arena dos chefes) e chama montar_bairro().
##
## Biblioteca de zonas (funções zona_*): skatepark com bowl, half-pipe, praça com terraço,
## estacionamento com rampa para o terraço, telhados ligados por pontes, quadra, obras,
## comércio e terreno baldio com acampamento. Cada zona é escrita em coordenadas locais do
## quarteirão (-28 a 28), encolhidas para 37 m de lado (_p e _t convertem posições e tamanhos,
## _e um comprimento só), e pode ser girada em múltiplos de 90° (_r soma a rotação).

const MEIO := 65.5
const METADE_QUARTEIRAO := 18.5
const CENTROS := [-46.0, 0.0, 46.0]
const RUAS := [-23.0, 23.0]
## As zonas foram desenhadas em quarteirões de 56 m.
const ENCOLHER := METADE_QUARTEIRAO / 28.0
## Calçada entre o último quarteirão e o limite do mapa.
const BORDA := MEIO - 64.5
const LARGURA_ASFALTO := 6.0
const CALCADA := 1.5
const ANEL := 18.0
## Onde começam os trechos de 18 m entre os cruzamentos (dois por quarteirão).
const TRECHOS_DA_RUA := [-64.3, -46.3, -18.0, 0.0, 28.2, 46.2]
const NOMES_LOJAS := ["PADARIA", "FARMÁCIA", "BAR DO ZÉ", "LAN HOUSE", "AÇOUGUE", "BORRACHARIA", "SKATE SHOP",
	"LOTÉRICA", "PASTELARIA", "SALÃO DA RAT", "SORVETERIA", "MERCADINHO", "ELETRÔNICA", "LANCHONETE"]

## Tema visual da pista. As pistas trocam os valores antes de chamar montar_bairro().
var paleta := {
	"concreto": Color(0.72, 0.68, 0.62), "asfalto": Color(0.3, 0.3, 0.34), "calcada": Color(0.86, 0.83, 0.76),
	"grama": Color(0.4, 0.68, 0.26), "terra": Color(0.62, 0.46, 0.32), "muro": Color(0.78, 0.74, 0.7),
	"piscina": Color(0.38, 0.72, 0.9), "quadra": Color(0.85, 0.45, 0.25), "fundo": Color(0.3, 0.26, 0.32),
	"luz": Color(1.0, 0.8, 0.52), "agua": Color(0.25, 0.55, 0.75),
	"predios": [Color(0.88, 0.48, 0.36), Color(0.95, 0.78, 0.38), Color(0.48, 0.66, 0.86), Color(0.62, 0.8, 0.52),
		Color(0.86, 0.56, 0.76), Color(0.95, 0.9, 0.78)],
	"destaques": [Color(1.0, 0.35, 0.6), Color(0.2, 0.8, 0.95), Color(1.0, 0.85, 0.2), Color(0.5, 0.9, 0.3),
		Color(1.0, 0.55, 0.2), Color(0.62, 0.42, 0.95)],
	"destruicao": 0.12, "janelas": 0.15, "perigo": "", "arvores": "urbana", "nome": "SKATE OR DIE",
}
## Zonas dos 9 quarteirões, linha a linha (norte → sul, oeste → leste). "nome@90" fixa a rotação.
var zonas: Array = []
var _zc := Vector3.ZERO
var _zr := 0.0
var _ze := 1.0
var _arena := Vector2(0, 12)
var _caixas: Array = []
var _muros: Array = []
## Pontos de interesse desta pista: {tipo: quantidade}. Cada pista escolhe os seus em
## _construir() para as fases não ficarem iguais (ver _distribuir_mundo e ORDEM_DO_MUNDO).
var mundo: Dictionary = {}
## Frentes de loja (comércio) onde cabe uma vitrine quebrável: [posição, rotação].
var _vitrines: Array = []
## Pontos de calçada que sobraram (o sucateiro viaja entre eles).
var calcadas_livres: Array = []

const ORDEM_DO_MUNDO := ["fio", "fio_eletrico", "colchao", "bueiro", "carro_capotado", "forno", "esconderijo", "sobrevivente",
	"vitrine", "hidrante", "barril", "poste", "guarda_sol", "quiosque", "boia", "sorvete", "refri", "cofre", "sucateiro"]


## Monta o mapa inteiro. Chamado pelas pistas no fim de _construir().
func montar_bairro() -> void:
	malha.tamanho_bloco = 40.0
	limites = Rect2(-MEIO, -MEIO, MEIO * 2.0, MEIO * 2.0)
	margem_externa = ANEL
	ponto_inicial = Vector3(0, 0.4, RUAS[1])
	rumo_inicial = PI
	_fundo_distante()
	_ruas()
	_perimetro()
	_ze = ENCOLHER
	for i in 9:
		var linha := i / 3
		var coluna := i % 3
		var nome: String = zonas[i] if i < zonas.size() else "terreno"
		_zc = Vector3(CENTROS[coluna], 0, CENTROS[linha])
		_zr = 0.0 if i == 4 else float([0, 90, 180, 270][rng.randi() % 4])
		if "@" in nome:
			_zr = float(nome.get_slice("@", 1))
			nome = nome.get_slice("@", 0)
		_arena = Vector2(0, 12)
		if has_method("zona_" + nome):
			call("zona_" + nome)
		else:
			push_warning("Zona desconhecida: %s" % nome)
			zona_terreno()
		if i == 4:
			ponto_arena = _p(_arena.x, _arena.y)
	_zc = Vector3.ZERO
	_zr = 0.0
	_ze = 1.0
	_props_de_rua()
	_distribuir_interativos()
	_distribuir_mundo()


# --- Coordenadas locais do quarteirão --------------------------------------------------------------
func _p(x: float, z: float, y := 0.0) -> Vector3:
	return _zc + Basis(Vector3.UP, deg_to_rad(_zr)) * Vector3(x * _ze, y, z * _ze)


## Tamanho e comprimento na escala do quarteirão (a altura não muda).
func _t(x: float, y: float, z: float) -> Vector3:
	return Vector3(x * _ze, y, z * _ze)


func _e(valor: float) -> float:
	return valor * _ze


func _r(graus: float) -> float:
	return graus + _zr


func _ret(x: float, z: float, largura: float, profundidade: float) -> Rect2:
	var a := _p(x, z)
	var b := _p(x + largura, z + profundidade)
	return Rect2(minf(a.x, b.x), minf(a.z, b.z), absf(b.x - a.x), absf(b.z - a.z))


## Tamanho local (x, z) convertido para o mundo (troca os eixos com rotação de 90°/270°).
func _meia(x: float, z: float) -> Vector2:
	return (Vector2(x, z) if int(round(_zr / 90.0)) % 2 == 0 else Vector2(z, x)) * _ze


func _area_quarteirao() -> Rect2:
	var meia := 28.0 * _ze  # a pista bônus usa a zona em tamanho cheio
	return Rect2(_zc.x - meia, _zc.z - meia, meia * 2.0, meia * 2.0)


func _cor(chave: String) -> Color:
	return paleta.get(chave, Color.MAGENTA)


func _destaque() -> Color:
	var lista: Array = paleta["destaques"]
	return lista[rng.randi() % lista.size()]


func _cor_predio() -> Color:
	var lista: Array = paleta["predios"]
	return lista[rng.randi() % lista.size()]


func _chao_quarteirao(material: int, cor_a: Color, cor_b: Color, buraco := Rect2()) -> void:
	if buraco.size == Vector2.ZERO:
		chao(_area_quarteirao(), 0.0, cor_a, cor_b, 4.0, 1.0, true, material)
	else:
		chao_com_buraco(_area_quarteirao(), buraco, 0.0, cor_a, cor_b, 4.0, material)


## Poste com o braço virado para o meio do quarteirão (o 3º argumento é ignorado; fica por clareza).
func _poste(x: float, z: float, _rotacao := 0.0, y := 0.0) -> void:
	poste_urbano(_p(x, z, y), _r(rad_to_deg(atan2(x, z))), _cor("luz"))


func _caixa(x: float, z: float, y := 0.0) -> void:
	_caixas.append(_p(x, z, y))


## Lugar para um muro de grafite interativo (de frente para `rotacao`).
func _muro_livre(x: float, z: float, rotacao: float, y := 0.0) -> void:
	_muros.append([_p(x, z, y), _r(rotacao)])


func _arvores_em(pontos: Array) -> void:
	for p: Vector2 in pontos:
		arvore(_p(p.x, p.y), paleta["arvores"])


# --- Ruas, perímetro e fundo ---------------------------------------------------------------------
func _ruas() -> void:
	var asfalto := _cor("asfalto")
	var calcada := _cor("calcada")
	var meia_rua := LARGURA_ASFALTO * 0.5
	# Colisão: as faixas entre os quarteirões e a borda (os quarteirões têm a própria).
	for c: float in RUAS:
		colisao_caixa(Vector3(c, -0.5, 0), Vector3(LARGURA_ASFALTO + CALCADA * 2.0, 1.0, MEIO * 2.0))
		colisao_caixa(Vector3(0, -0.5, c), Vector3(MEIO * 2.0, 1.0, LARGURA_ASFALTO + CALCADA * 2.0))
	for lado: float in [-1.0, 1.0]:
		colisao_caixa(Vector3(lado * (MEIO - BORDA * 0.5), -0.5, 0), Vector3(BORDA, 1.0, MEIO * 2.0))
		colisao_caixa(Vector3(0, -0.5, lado * (MEIO - BORDA * 0.5)), Vector3(MEIO * 2.0, 1.0, BORDA))
	var fim := MEIO - BORDA
	var cruza: float = RUAS[1]
	var trechos := [Vector2(-fim, -cruza - meia_rua), Vector2(-cruza + meia_rua, cruza - meia_rua), Vector2(cruza + meia_rua, fim)]
	var trechos_calcada := [Vector2(-fim, -cruza - meia_rua - CALCADA), Vector2(-cruza + meia_rua + CALCADA, cruza - meia_rua - CALCADA), Vector2(cruza + meia_rua + CALCADA, fim)]
	for c: float in RUAS:
		# Asfalto (as ruas verticais passam direto; as horizontais param nos cruzamentos).
		chao(Rect2(c - meia_rua, -fim, LARGURA_ASFALTO, fim * 2.0), 0.0, asfalto, asfalto.lightened(0.05), 6.0, 1.0, false, MAT_ASFALTO)
		for t: Vector2 in trechos:
			chao(Rect2(t.x, c - meia_rua, t.y - t.x, LARGURA_ASFALTO), 0.0, asfalto, asfalto.lightened(0.05), 6.0, 1.0, false, MAT_ASFALTO)
		# Calçadas.
		for lado: float in [-1.0, 1.0]:
			var x0: float = c + (meia_rua if lado > 0 else -meia_rua - CALCADA)
			for t: Vector2 in trechos:
				chao(Rect2(x0, t.x, CALCADA, t.y - t.x), 0.03, calcada, calcada.darkened(0.06), 2.0, 1.0, false, MAT_CALCADA)
			for t: Vector2 in trechos_calcada:
				chao(Rect2(t.x, x0, t.y - t.x, CALCADA), 0.03, calcada, calcada.darkened(0.06), 2.0, 1.0, false, MAT_CALCADA)
		# Faixas: tracejado central e faixas de pedestre nos cruzamentos.
		for t: Vector2 in trechos:
			var z := t.x + 3.0
			while z < t.y - 3.0:
				faixa(Vector3(c, 0, z), Vector3(c, 0, z + 3.0), 0.22, Color(1.0, 0.82, 0.2))
				faixa(Vector3(z, 0, c), Vector3(z + 3.0, 0, c), 0.22, Color(1.0, 0.82, 0.2))
				z += 6.0
		for c2: float in RUAS:
			for lado: float in [-1.0, 1.0]:
				for k in 5:
					var deslocamento := -2.0 + k * 1.0
					var z0 := c2 + lado * (meia_rua + 0.6)
					faixa(Vector3(c + deslocamento, 0, z0 - 0.7), Vector3(c + deslocamento, 0, z0 + 0.7), 0.5, Color(0.95, 0.95, 0.92))
					faixa(Vector3(z0 - 0.7, 0, c + deslocamento), Vector3(z0 + 0.7, 0, c + deslocamento), 0.5, Color(0.95, 0.95, 0.92))
	# Calçada da borda (entre os quarteirões e o limite).
	for area: Rect2 in [Rect2(-MEIO, -MEIO, MEIO * 2.0, BORDA), Rect2(-MEIO, fim, MEIO * 2.0, BORDA),
			Rect2(-MEIO, -fim, BORDA, fim * 2.0), Rect2(fim, -fim, BORDA, fim * 2.0)]:
		chao(area, 0.03, calcada, calcada.darkened(0.06), 2.0, 1.0, false, MAT_CALCADA)


func _perimetro() -> void:
	var asfalto := _cor("asfalto").darkened(0.15)
	var fora := MEIO + ANEL
	# Avenida do perímetro (área proibida): anda-se nela, mas a viatura vem.
	chao(Rect2(-fora, -fora, fora * 2.0, ANEL), 0.0, asfalto, asfalto.lightened(0.04), 6.0, 1.0, true, MAT_ASFALTO)
	chao(Rect2(-fora, MEIO, fora * 2.0, ANEL), 0.0, asfalto, asfalto.lightened(0.04), 6.0, 1.0, true, MAT_ASFALTO)
	chao(Rect2(-fora, -MEIO, ANEL, MEIO * 2.0), 0.0, asfalto, asfalto.lightened(0.04), 6.0, 1.0, true, MAT_ASFALTO)
	chao(Rect2(MEIO, -MEIO, ANEL, MEIO * 2.0), 0.0, asfalto, asfalto.lightened(0.04), 6.0, 1.0, true, MAT_ASFALTO)
	# Linha vermelha listrada no limite + fita zebrada com cavaletes e placas de aviso.
	var anterior := _mat(MAT_LISTRAS)
	for lado: float in [-1.0, 1.0]:
		var d: float = lado * (MEIO + 0.5)
		faixa(Vector3(-MEIO - 1.0, 0, d), Vector3(MEIO + 1.0, 0, d), 0.9, Color(1.0, 0.2, 0.15))
		faixa(Vector3(d, 0, -MEIO - 1.0), Vector3(d, 0, MEIO + 1.0), 0.9, Color(1.0, 0.2, 0.15))
	malha.material = anterior
	for lado: float in [-1.0, 1.0]:
		var d: float = lado * (MEIO + 1.4)
		fita_zebrada(Vector3(-MEIO - 1.4, 0, d), Vector3(MEIO + 1.4, 0, d), 0.95, false)
		fita_zebrada(Vector3(d, 0, -MEIO - 1.4), Vector3(d, 0, MEIO + 1.4), 0.95, false)
		var x := -MEIO + 2.0
		while x < MEIO:
			cavalete(Vector3(x, 0, d), 0.0)
			cavalete(Vector3(d, 0, x), 90.0)
			x += 12.0
	for i in 4:
		var angulo := i * 90.0
		var base := Basis(Vector3.UP, deg_to_rad(angulo))
		for k: float in [-42.0, -5.0, 32.0]:
			var p := base * Vector3(k + 5.0, 2.6, MEIO + 2.4)
			placa(p, angulo + 180.0, "ÁREA ISOLADA — POLÍCIA", Color(0.08, 0.1, 0.2), Color(1.0, 0.9, 0.3), 12.0, false, 1.25)
			malha.viga(base * Vector3(k + 2.0, 0, MEIO + 2.45), base * Vector3(k + 2.0, 2.2, MEIO + 2.45), Vector2(0.08, 0.08), COR_METAL)
			malha.viga(base * Vector3(k + 8.0, 0, MEIO + 2.45), base * Vector3(k + 8.0, 2.2, MEIO + 2.45), Vector2(0.08, 0.08), COR_METAL)
	# Postes da avenida e prédios de fundo (o limite físico de verdade).
	for i in 4:
		var angulo := i * 90.0
		var base := Basis(Vector3.UP, deg_to_rad(angulo))
		var k := -MEIO
		while k < MEIO:
			poste_urbano(base * Vector3(k, 0, MEIO + 15.5), angulo, _cor("luz"))
			k += 40.0
		var s := -fora - 20.0
		while s < fora + 20.0:
			var largura := rng.randf_range(12.0, 22.0)
			var altura := rng.randf_range(12.0, 34.0)
			var centro := base * Vector3(s + largura * 0.5, 0, fora + 7.5)
			predio(centro, Vector3(largura - 0.6, altura, 14.0), _cor_predio().darkened(0.25), angulo, paleta["janelas"],
				[MAT_REBOCO, MAT_TIJOLO, MAT_REBOCO][rng.randi() % 3], [-1.0])
			if rng.randf() < 0.4:
				caixa_dagua(centro + Vector3(0, altura, 0))
			s += largura


func _fundo_distante() -> void:
	# Chão até o horizonte (sem colisão) e silhuetas de prédios ao longe: nada de vazio.
	# Vai numa malha à parte, inteira (sempre visível, sem sombra).
	var principal := malha
	malha = MalhaLowPoly.new()
	malhas_extras.append(malha)
	var fora := MEIO + ANEL
	var longe := 480.0
	chao_sem_colisao_em_moldura(Rect2(-longe, -longe, longe * 2.0, longe * 2.0), Rect2(-fora, -fora, fora * 2.0, fora * 2.0))
	for i in 56:
		var angulo := rng.randf() * TAU
		var distancia := rng.randf_range(150.0, 255.0)
		var centro := Vector3(cos(angulo) * distancia, 0, sin(angulo) * distancia)
		var tamanho := Vector3(rng.randf_range(16, 34), rng.randf_range(25, 95), rng.randf_range(16, 34))
		var cor := _cor("fundo").darkened(rng.randf_range(0.1, 0.4))
		malha.caixa(centro + Vector3(0, tamanho.y * 0.5, 0), tamanho, cor, Vector3(0, rad_to_deg(-angulo), 0))
		predios_do_horizonte.append([centro, tamanho])
		for j in 6:
			if rng.randf() < paleta["janelas"] * 2.0:
				var p := centro + Vector3(rng.randf_range(-0.4, 0.4) * tamanho.x, rng.randf_range(4.0, tamanho.y - 2.0), 0)
				_malha_brilho(Color(1.0, 0.75, 0.4), 1.4).caixa(p, Vector3(1.4, 1.6, tamanho.z + 0.1), Color.WHITE, Vector3(0, rad_to_deg(-angulo), 0))
	malha = principal


## Chão distante só na moldura entre `fora` e `dentro` (sem colisão; não atravessa os buracos do mapa).
func chao_sem_colisao_em_moldura(fora: Rect2, dentro: Rect2) -> void:
	var cor := _cor("fundo")
	for f: Rect2 in [Rect2(fora.position.x, fora.position.y, fora.size.x, dentro.position.y - fora.position.y),
			Rect2(fora.position.x, dentro.end.y, fora.size.x, fora.end.y - dentro.end.y),
			Rect2(fora.position.x, dentro.position.y, dentro.position.x - fora.position.x, dentro.size.y),
			Rect2(dentro.end.x, dentro.position.y, fora.end.x - dentro.end.x, dentro.size.y)]:
		chao(f, -0.02, cor, cor.darkened(0.1), 40.0, 1.0, false, MAT_ASFALTO)


func _props_de_rua() -> void:
	var asfalto_meio := LARGURA_ASFALTO * 0.5
	for c: float in RUAS:
		for inicio: float in TRECHOS_DA_RUA:
			var pos := inicio + 2.3
			# Postes (braço virado para a rua) e árvores nas calçadas.
			poste_urbano(Vector3(c + asfalto_meio + 0.8, 0.03, pos), 90.0, _cor("luz"))
			poste_urbano(Vector3(c - asfalto_meio - 0.8, 0.03, pos + 11.5), -90.0, _cor("luz"))
			poste_urbano(Vector3(pos, 0.03, c + asfalto_meio + 0.8), 0.0, _cor("luz"))
			poste_urbano(Vector3(pos + 11.5, 0.03, c - asfalto_meio - 0.8), 180.0, _cor("luz"))
			if paleta["arvores"] != "morta" or rng.randf() < 0.5:
				arvore(Vector3(c - asfalto_meio - 0.8, 0.03, pos), "urbana" if paleta["arvores"] != "morta" else "morta")
				# (nunca bem na frente de onde o skatista larga)
				if Vector2(pos, c).distance_to(Vector2(ponto_inicial.x, ponto_inicial.z)) > 7.0:
					arvore(Vector3(pos, 0.03, c - asfalto_meio - 0.8), "urbana" if paleta["arvores"] != "morta" else "morta")
			# Um carro estacionado de um lado só (alguns destruídos): a rua é estreita e o skate passa pelo outro.
			var lado_do_carro := -1.0 if rng.randf() < 0.5 else 1.0
			if rng.randf() < 0.45:
				var p := Vector3(c + lado_do_carro * 2.1, 0, pos + rng.randf_range(0, 5))
				carro_kenney(p, 0.0 if lado_do_carro > 0 else 180.0, "", rng.randf() < paleta["destruicao"])
			if rng.randf() < 0.45 and not (c > 0 and absf(pos) < 9.0):
				var p2 := Vector3(pos + rng.randf_range(0, 5), 0, c - lado_do_carro * 2.1)
				carro_kenney(p2, 90.0 if lado_do_carro < 0 else -90.0, "", rng.randf() < paleta["destruicao"])
			# Mobiliário urbano.
			match rng.randi() % 6:
				0: hidrante(Vector3(c + asfalto_meio + 0.6, 0.03, pos + 6.0))
				1: lixeira(Vector3(c - asfalto_meio - 0.6, 0.03, pos + 6.0))
				2: orelhao(Vector3(pos + 6.0, 0.03, c + asfalto_meio + 1.2), 0.0)
				3: ponto_de_onibus(Vector3(c + asfalto_meio + 0.8, 0.03, pos + 6.0), -90.0)
				4: banco(Vector3(pos + 6.0, 0.03, c - asfalto_meio - 0.8), 0.0, 3.0)
				_: lixeira(Vector3(pos + 6.0, 0.03, c + asfalto_meio + 0.6))
		# Semáforos nos cruzamentos.
		for c2: float in RUAS:
			semaforo(Vector3(c + asfalto_meio + 1.0, 0.03, c2 + asfalto_meio + 1.0), 0.0)
			semaforo(Vector3(c - asfalto_meio - 1.0, 0.03, c2 - asfalto_meio - 1.0), 180.0)


func _distribuir_interativos() -> void:
	# Sorteio próprio, com semente da pista: a fase é a mesma toda vez que abre (e o que a régua conferiu é o que se joga).
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash(name) + 4242
	_embaralhar(_caixas, sorteio)
	var escolhidas: Array[Vector3] = []
	for p: Vector3 in _caixas:
		var longe := true
		for e in escolhidas:
			if e.distance_to(p) < 35.0:
				longe = false
		if longe:
			escolhidas.append(p)
		if escolhidas.size() >= 8:
			break
	for p in escolhidas:
		interativo(Interativo.Tipo.CAIXA, p)
	_embaralhar(_muros, sorteio)
	for i in mini(4, _muros.size()):
		interativo(Interativo.Tipo.GRAFITE, _muros[i][0], _muros[i][1])


# --- Pontos de interesse ----------------------------------------------------------------------------
## Trechos de rua entre os cruzamentos (18 m), longe do ponto inicial: [início, direção].
func _trechos_de_rua() -> Array:
	var trechos: Array = []
	for c: float in RUAS:
		for de: float in TRECHOS_DA_RUA:
			trechos.append([Vector3(c, 0.03, de), Vector3(0, 0, 1)])
			trechos.append([Vector3(de, 0.03, c), Vector3(1, 0, 0)])
	trechos = trechos.filter(func(t: Array) -> bool:
		return ((t[0] as Vector3) + (t[1] as Vector3) * 9.0).distance_to(ponto_inicial) > 16.0)
	_embaralhar(trechos)
	return trechos


func _embaralhar(lista: Array, sorteio := rng) -> void:
	for i in range(lista.size() - 1, 0, -1):
		var j := sorteio.randi() % (i + 1)
		var tmp = lista[i]
		lista[i] = lista[j]
		lista[j] = tmp


## Rotação (graus) que vira a frente (+Z) de um objeto para a direção dada.
static func _rotacao_para(direcao: Vector3) -> float:
	return rad_to_deg(atan2(direcao.x, direcao.z))


## Espalha os pontos de interesse escolhidos pela pista (`mundo`) pelas ruas e calçadas.
## Cada trecho de rua recebe uma coisa no meio (fio com lançadores, lançador, esconderijo,
## sobrevivente); as calçadas (3 vagas por trecho) recebem os objetos menores.
## Os lugares da v5 (ConstrutorDeLugar) passam as próprias vagas: `trechos_prontos` ([início,
## direção], 18 m livres) e `vagas_prontas` ([ponto, rotação]).
func _distribuir_mundo(trechos_prontos: Array = [], vagas_prontas: Array = []) -> void:
	if mundo.is_empty():
		return
	var trechos := trechos_prontos.duplicate() if not trechos_prontos.is_empty() else _trechos_de_rua()
	if not trechos_prontos.is_empty():
		_embaralhar(trechos)
	var calcadas: Array = vagas_prontas.duplicate()
	if vagas_prontas.is_empty():
		for t: Array in trechos:
			var inicio: Vector3 = t[0]
			var direcao: Vector3 = t[1]
			var lateral := Vector3.UP.cross(direcao)
			for vaga: Vector2 in [Vector2(1, 9), Vector2(1, 15), Vector2(-1, 15)]:
				var ponto := inicio + direcao * vaga.y + lateral * vaga.x * 3.75
				calcadas.append([ponto, _rotacao_para(-lateral * vaga.x)])
	_embaralhar(calcadas)
	_embaralhar(_vitrines)
	for tipo: String in ORDEM_DO_MUNDO:
		for i in int(mundo.get(tipo, 0)):
			match tipo:
				"fio", "fio_eletrico":
					if trechos.is_empty():
						break
					var t: Array = trechos.pop_back()
					var fio := LinhaDeFio.new()
					fio.eletrico = tipo == "fio_eletrico"
					var direcao: Vector3 = t[1]
					ponto_do_mundo(fio, t[0], _rotacao_para(direcao))
					for passo: float in [2.0, 16.0]:
						var lancador := Lancador.new()
						lancador.tipo = Lancador.Tipo.BUEIRO if fio.eletrico else Lancador.Tipo.COLCHAO
						ponto_do_mundo(lancador, (t[0] as Vector3) + direcao * passo, _rotacao_para(direcao))
				"colchao", "bueiro", "carro_capotado", "forno", "esconderijo", "sobrevivente":
					if trechos.is_empty():
						break
					var t: Array = trechos.pop_back()
					var direcao: Vector3 = t[1] * (1.0 if rng.randf() < 0.5 else -1.0)
					var meio: Vector3 = (t[0] as Vector3) + (t[1] as Vector3) * 9.0
					var novo: PontoDoMundo
					match tipo:
						"esconderijo":
							novo = Esconderijo.new()
						"sobrevivente":
							novo = Sobrevivente.new()
						_:
							var lancador := Lancador.new()
							lancador.tipo = {"colchao": Lancador.Tipo.COLCHAO, "bueiro": Lancador.Tipo.BUEIRO,
								"carro_capotado": Lancador.Tipo.CARRO_CAPOTADO, "forno": Lancador.Tipo.FORNO}[tipo]
							novo = lancador
					ponto_do_mundo(novo, meio, _rotacao_para(direcao))
				"vitrine":
					if _vitrines.is_empty():
						break
					var v: Array = _vitrines.pop_back()
					var vitrine := Destrutivel.new()
					vitrine.tipo = Destrutivel.Tipo.VITRINE
					ponto_do_mundo(vitrine, v[0], v[1])
				_:
					if calcadas.is_empty():
						break
					var c: Array = calcadas.pop_back()
					var novo: PontoDoMundo
					match tipo:
						"hidrante", "barril", "poste", "guarda_sol", "quiosque", "boia", "sorvete":
							var d := Destrutivel.new()
							d.tipo = {"hidrante": Destrutivel.Tipo.HIDRANTE, "barril": Destrutivel.Tipo.BARRIL,
								"poste": Destrutivel.Tipo.POSTE, "guarda_sol": Destrutivel.Tipo.GUARDA_SOL, "quiosque": Destrutivel.Tipo.QUIOSQUE,
								"boia": Destrutivel.Tipo.BOIA, "sorvete": Destrutivel.Tipo.SORVETE}[tipo]
							novo = d
						"refri":
							novo = MaquinaDeRefri.new()
						"cofre":
							novo = Cofre.new()
						"sucateiro":
							novo = Sucateiro.new()
					ponto_do_mundo(novo, c[0], c[1])
	# O sucateiro viaja pelas calçadas que sobraram.
	calcadas_livres.clear()
	for c: Array in calcadas:
		calcadas_livres.append(c[0])
	for no in _objetos.get_children():
		if no is Sucateiro:
			var lista: Array[Vector3] = []
			for p: Vector3 in calcadas_livres.slice(0, 8):
				lista.append(p)
			lista.append((no as Sucateiro).position)
			(no as Sucateiro).pontos = lista


# --- Peças comuns (paredes, balcões, rampas compridas, guarda-corpos) ---------------------------------
## Parede reta de `de` a `ate` (pontos no chão) com vãos [início, fim] em metros a partir de
## `de`. Acima de cada vão fica uma verga a partir de `altura_vao`.
func parede(de: Vector3, ate: Vector3, altura: float, cor: Color, vaos: Array = [], altura_vao := 3.6,
		espessura := 0.6, material := MAT_REBOCO) -> void:
	var direcao := ate - de
	var comprimento := direcao.length()
	direcao /= comprimento
	var rotacao := rad_to_deg(atan2(direcao.x, direcao.z)) + 90.0
	altura -= _desnivel(de, ate, de.y + altura, espessura)
	var cortes: Array[float] = [0.0]
	for v: Vector2 in vaos:
		cortes.append(v.x)
		cortes.append(v.y)
	cortes.append(comprimento)
	for i in range(0, cortes.size(), 2):
		var a := cortes[i]
		var b := cortes[i + 1]
		if b - a > 0.05:
			var meio := de + direcao * (a + b) * 0.5
			bloco(meio + Vector3(0, altura * 0.5, 0), Vector3(b - a, altura, espessura), cor, rotacao, cor.lightened(0.1), true, material)
	for v: Vector2 in vaos:
		var meio := de + direcao * (v.x + v.y) * 0.5
		bloco(meio + Vector3(0, (altura + altura_vao) * 0.5, 0), Vector3(v.y - v.x, altura - altura_vao, espessura), cor,
			rotacao, cor.lightened(0.1), true, material)


## Balcão comprido (inox, concreto...) com as duas bordas grindáveis.
func balcao(de: Vector3, ate: Vector3, altura := 0.8, largura := 1.0, cor := Color(0.7, 0.72, 0.75), nome := "Balcão de inox") -> void:
	var meio := (de + ate) * 0.5
	var direcao := ate - de
	var comprimento := Vector2(direcao.x, direcao.z).length()
	var rotacao := rad_to_deg(atan2(direcao.x, direcao.z)) + 90.0
	bloco(meio + Vector3(0, altura * 0.5, 0), Vector3(comprimento, altura, largura), cor.darkened(0.25), rotacao, cor, true, MAT_CHAPA)
	var t := _transformacao(meio, rotacao)
	for lado: float in [-1.0, 1.0]:
		var a := t * Vector3(-comprimento * 0.5, altura + 0.02, lado * (largura * 0.5 - 0.03))
		var b := t * Vector3(comprimento * 0.5, altura + 0.02, lado * (largura * 0.5 - 0.03))
		malha.viga(a, b, Vector2(0.05, 0.05), cor.lightened(0.2))
		trilho(a + Vector3(0, 0.04, 0), b + Vector3(0, 0.04, 0), nome)


## Rampa (kicker comprido) de `de` (chão, y de `de`) até `ate` (topo), com largura; serve de
## acesso a plataformas para o skatista e para os zumbis (a navegação passa por ela).
func rampa_entre(de: Vector3, ate: Vector3, largura: float, cor := COR_CONCRETO, material := MAT_CONCRETO) -> void:
	var horizontal := Vector3(ate.x - de.x, 0, ate.z - de.z)
	var rotacao := rad_to_deg(atan2(horizontal.x, horizontal.z))
	manobraveis.append(["rampa", de, rotacao, horizontal.length()])
	var base := Vector3(de.x, de.y, de.z)
	var t := _transformacao(base, rotacao)
	var comprimento := horizontal.length()
	var altura := ate.y - de.y
	var perfil := PackedVector2Array([Vector2(0, 0), Vector2(comprimento, 0), Vector2(comprimento, altura)])
	var anterior := _mat(material)
	malha.prisma(perfil, largura, cor, t, cor.lightened(0.08))
	malha.material = anterior
	var pontos := PackedVector3Array()
	for p in perfil:
		pontos.append(t * Vector3(-largura * 0.5, p.y, p.x))
		pontos.append(t * Vector3(largura * 0.5, p.y, p.x))
	colisao_convexa(pontos)


var _postes_de_guarda: Dictionary = {}


## Guarda-corpo grindável na borda de uma plataforma (postes + cano).
func guarda_corpo(de: Vector3, ate: Vector3, altura := 0.95, cor := Color(0.95, 0.78, 0.12)) -> void:
	var a := de + Vector3(0, altura, 0)
	var b := ate + Vector3(0, altura, 0)
	malha.viga(a, b, Vector2(0.06, 0.06), cor)
	var passos := maxi(1, int(de.distance_to(ate) / 2.5))
	for i in passos + 1:
		var p := de.lerp(ate, float(i) / passos)
		# Dois guarda-corpos na mesma quina dividem o poste.
		if _postes_de_guarda.has(Vector3i(p * 10.0)):
			continue
		_postes_de_guarda[Vector3i(p * 10.0)] = true
		malha.viga(p, p + Vector3(0, altura, 0), Vector2(0.05, 0.05), COR_METAL.darkened(0.2))
	trilho(a + Vector3(0, 0.05, 0), b + Vector3(0, 0.05, 0), "Guarda-corpo")


## Lugar para entrar: quatro paredes com portas largas, teto (andável) e luz. `portas`: [lado, desvio,
## largura], com lado 0 = frente (+Z), 1 = +X, 2 = fundos, 3 = −X. O chão é o que já existe embaixo.
## Pé-direito de 3,5 m para cima: a câmera cabe dentro.
func comodo(nome: String, centro: Vector3, rotacao_y: float, tamanho: Vector3, cor: Color, portas: Array, piso := Color(0.6, 0.58, 0.54),
		material := MAT_REBOCO, com_teto := true) -> Transform3D:
	var t := _transformacao(centro, rotacao_y)
	var h := Vector2(tamanho.x, tamanho.z) * 0.5
	var cantos := [[Vector3(-h.x, 0, h.y), Vector3(h.x, 0, h.y)], [Vector3(h.x, 0, h.y), Vector3(h.x, 0, -h.y)],
		[Vector3(h.x, 0, -h.y), Vector3(-h.x, 0, -h.y)], [Vector3(-h.x, 0, -h.y), Vector3(-h.x, 0, h.y)]]
	var saidas: Array[Vector3] = []
	var altura_da_porta := minf(3.1, tamanho.y - 0.4)
	for lado in 4:
		var a: Vector3 = cantos[lado][0]
		var b: Vector3 = cantos[lado][1]
		var vaos: Array = []
		for p: Array in portas:
			if int(p[0]) == lado:
				var meio: float = a.distance_to(b) * 0.5 + float(p[1])
				vaos.append(Vector2(meio - float(p[2]) * 0.5, meio + float(p[2]) * 0.5))
				var fora := (a + b).normalized()
				saidas.append(t * (a.lerp(b, meio / a.distance_to(b)) + fora * 2.2))
		vaos.sort_custom(func(v: Vector2, w: Vector2) -> bool: return v.x < w.x)
		# As paredes da frente e dos fundos fecham as quinas; as laterais encaixam entre elas.
		var ponta := (b - a).normalized() * (0.25 if lado % 2 == 0 else -0.25)
		var desconto := 0.25 if lado % 2 == 0 else -0.25
		vaos = vaos.map(func(v: Vector2) -> Vector2: return v + Vector2.ONE * desconto)
		parede(t * (a - ponta), t * (b + ponta), tamanho.y, cor, vaos, altura_da_porta, 0.5, material)
	var antigo := malha.base
	var anterior := _mat(MAT_AZULEJO)
	malha.base = t
	malha.caixa(Vector3(0, 0.02, 0), Vector3(tamanho.x - 0.4, 0.03, tamanho.z - 0.4), piso)
	malha.base = antigo
	malha.material = anterior
	if com_teto:
		bloco(t * Vector3(0, tamanho.y - 0.15, 0), Vector3(tamanho.x - 0.5, 0.3, tamanho.z - 0.5), cor.darkened(0.2), rotacao_y, cor.darkened(0.3), true, MAT_CONCRETO)
	luz(t * Vector3(0, tamanho.y - 0.9, 0), _cor("luz"), clampf(maxf(tamanho.x, tamanho.z) * 1.1, 9.0, 16.0), 1.5)
	lugares.append({"nome": nome, "centro": centro, "meia": h, "rotacao": rotacao_y, "portas": saidas})
	return t


# --- Zonas -----------------------------------------------------------------------------------------
## Skatepark: bowl rebaixado, quarter pipe com deck, funbox, kickers, corrimãos, ledges e muro pichado.
func zona_skatepark() -> void:
	var c1 := _cor("concreto")
	var centro_bowl := _p(-10, -8)
	var meia := _meia(12.0, 9.6)
	_chao_quarteirao(MAT_CONCRETO, c1, c1.darkened(0.06), area_do_bowl(centro_bowl, meia))
	bowl(centro_bowl, meia, 5.5, 1.8, _cor("piscina"), _cor("piscina").darkened(0.25), c1)
	quarter_pipe(_p(10, -18), _r(180), _e(16), 5.0, 52.0, 2.5, _destaque())
	funbox(_p(12, 4), _r(90), 4.0, 6.0, 0.9, _destaque())
	rampa(_p(-16, 22), _r(180), 3.0, _e(3.0), 1.0, _destaque(), _destaque())
	# À esquerda do meio: ali na frente é o palco das cutscenes.
	rampa(_p(-9.6, 21), _r(180), 3.0, _e(3.2), 1.2, _destaque(), _destaque())
	rampa(_p(22, 22), _r(270), 3.0, _e(3.0), 1.0, _destaque(), _destaque())
	corrimao(_p(-24, 7), _p(-6, 7), 0.6)
	corrimao(_p(4, 15), _p(20, 15), 0.45)
	ledge(_p(24, -14), _p(24, 6), 0.45, 0.8, _destaque())
	banco(_p(-13, 25.5), _r(0), 6.0)
	muro(_p(-27.6, -27), _p(-27.6, 12), 3.6, _cor("muro"))
	grafite(_p(-27.2, -10, 2.1), _r(90), paleta["nome"], 170, _destaque())
	_muro_livre(-26.6, 19, 90)
	for p: Vector2 in [Vector2(-25, -25), Vector2(25, -25), Vector2(25, 25), Vector2(-25, 25)]:
		_poste(p.x, p.y, rad_to_deg(atan2(-p.x, -p.y)) + 180.0)
	_arvores_em([Vector2(26, 12), Vector2(-14, 26)])
	_caixa(18, 24)
	_caixa(-22, -24)
	gap(centro_bowl + Vector3(0, -1.8, 0), Vector3(meia.x * 2.0, 7.5, meia.y * 2.0), 0.0, "VOO SOBRE O BOWL", 1000)
	_arena = Vector2(-2, 11)


## Half-pipe grande, mini-rampa, ledges, corrimão e kicker.
func zona_half() -> void:
	var c1 := _cor("concreto")
	_chao_quarteirao(MAT_CONCRETO, c1, c1.darkened(0.05))
	half_pipe(_p(0, -8), _r(90), _e(14.0), 7.0, 5.5, 52.0, 2.5, _destaque())
	half_pipe(_p(-14, 17), _r(90), 8.0, 4.0, 2.6, 52.0, 1.6, _destaque())
	ledge(_p(8, 12), _p(24, 12), 0.5, 0.8, _destaque())
	corrimao(_p(6, 22), _p(24, 22), 0.5)
	rampa(_p(16, -24), _r(0), 3.0, _e(3.0), 1.1, _destaque(), _destaque())
	banco(_p(-24, -2), _r(90), 4.0)
	muro(_p(27.6, -27), _p(27.6, 4), 3.0, _cor("muro"))
	grafite(_p(27.2, -12, 1.8), _r(270), "", 140)
	_muro_livre(26.6, 10, 270)
	_poste(-26, -26, 45)
	_poste(26, 26, 225)
	_arvores_em([Vector2(-25, 26), Vector2(4, 26)])
	_caixa(0, -8, 0)
	_caixa(-24, 24)
	_arena = Vector2(14, 2)


## Praça com terraço elevado (escadas com corrimão, rampa), estátua, fonte com borda grindável.
func zona_praca() -> void:
	var calcada := _cor("calcada")
	_chao_quarteirao(MAT_CALCADA, calcada, calcada.darkened(0.06))
	var h := 1.54
	plataforma(_p(0, -16), _t(40, h, 20), _cor("concreto"), _r(0), MAT_BLOQUETE)
	escada(_p(-8, -6), _r(0), 6.0, 7)
	escada(_p(8, -6), _r(0), 6.0, 7)
	rampa(_p(0, 0.5), _r(180), 4.0, _e(6.5), h, _cor("concreto").darkened(0.1), _cor("concreto"), MAT_CONCRETO)
	rampa(_p(26, -16), _r(270), 4.0, _e(6.0), h, _cor("concreto").darkened(0.1), _cor("concreto"), MAT_CONCRETO)
	rampa(_p(-26, -16), _r(90), 4.0, _e(6.0), h, _cor("concreto").darkened(0.1), _cor("concreto"), MAT_CONCRETO)
	ledge(_p(-17, -24, h), _p(-5, -24, h), 0.45, 0.8, _cor("concreto"))
	ledge(_p(5, -24, h), _p(17, -24, h), 0.45, 0.8, _cor("concreto"))
	# Estátua do skatista no terraço.
	bloco(_p(0, -17, h + 0.6), _t(2.4, 1.2, 2.4), _cor("concreto").lightened(0.1), _r(0), Color(0, 0, 0, 0), true, MAT_PEDRA)
	peca(PecasKenney.PASTA_SKATE + "character-skate-boy.glb", _p(0, -17, h + 1.2), _r(180), 3.2)
	colisao_caixa(_p(0, -17, h + 3.0), Vector3(1.2, 3.6, 1.2), _r(0))
	grafite(_p(-16, -5.96, 0.8), _r(0), paleta["nome"], 110, _destaque())
	_muro_livre(16, -4.5, 0)
	canteiro(_p(-15, -19, h), Vector2(5, 5), _r(0))
	canteiro(_p(15, -19, h), Vector2(5, 5), _r(0))
	# Fonte octogonal com borda grindável.
	var centro_fonte := _p(0, 13)
	for i in 8:
		var a := deg_to_rad(i * 45.0 + 22.5)
		var b := deg_to_rad((i + 1) * 45.0 + 22.5)
		ledge(centro_fonte + Vector3(cos(a), 0, sin(a)) * 4.6, centro_fonte + Vector3(cos(b), 0, sin(b)) * 4.6, 0.55 + 0.02 * (i % 2), 0.6, _cor("concreto"))
	malha.cilindro(centro_fonte + Vector3(0, 0.02, 0), 4.3, 0.32, 10, _cor("agua"))
	malha.cilindro(centro_fonte, 0.5, 1.6, 8, _cor("concreto"))
	malha.esfera(centro_fonte + Vector3(0, 1.8, 0), Vector3(0.7, 0.35, 0.7), _cor("agua").lightened(0.3), 6, 3)
	colisao_caixa(centro_fonte + Vector3(0, 0.8, 0), Vector3(1.0, 1.6, 1.0))
	for lado: float in [-1.0, 1.0]:
		banco(_p(lado * 9.5, 13), _r(90), 4.0)
		canteiro(_p(lado * 21, 22), Vector2(6, 6), _r(0))
		_poste(lado * 25, 4, 90 if lado > 0 else 270)
	orelhao(_p(-24, 10), _r(90))
	bloco(_p(22, 10, 1.2), _t(2.4, 2.4, 2.0), Color(0.2, 0.45, 0.3), _r(0))
	placa(_p(22, 11.05, 2.6), _r(0), "BANCA", Color(0.95, 0.85, 0.2), Color(0.1, 0.1, 0.1), 2.2)
	_caixa(0, -12, h)
	_caixa(-24, 24)
	gap(_p(0, -3), _t(40, 5.0, 6.0), _r(0), "PULO DA ESCADARIA", 700)
	_arena = Vector2(10, 3)


## Estacionamento: terraço de 3,5 m (rampa de subida, escada, parapeito grindável) e vagas no térreo.
func zona_estacionamento() -> void:
	var asfalto := _cor("asfalto").lightened(0.06)
	_chao_quarteirao(MAT_ASFALTO, asfalto, asfalto.darkened(0.05))
	var h := 3.5
	var cor_deck := _cor("concreto").darkened(0.08)
	# Embaixo do terraço fica a garagem (duas portas para as vagas, uma para a rua).
	var garagem := comodo("GARAGEM", _p(-14, -8), _r(0), _t(24, h, 36), cor_deck, [[1, _e(-13.6), 4.4], [1, _e(2.6), 4.4], [3, _e(2.3), 4.4]], Color(0.4, 0.4, 0.42), MAT_CONCRETO)
	for z: float in [-6.0, 0.0, 6.0]:
		bloco(garagem * Vector3(-1.5, h * 0.5 - 0.15, z), Vector3(0.6, h - 0.3, 0.6), Color(0.95, 0.78, 0.2), _r(0), Color(0, 0, 0, 0), true, MAT_LISTRAS)
	carro_kenney(garagem * Vector3(-5.4, 0, -8.6), _r(90), "", true)
	carro_kenney(garagem * Vector3(-5.4, 0, 8.4), _r(90))
	corrimao(garagem * Vector3(3.2, 0, -10.4), garagem * Vector3(3.2, 0, -3.4), 0.5)
	luz(garagem * Vector3(3.0, 2.6, 6.5), Color(1.0, 0.85, 0.6), 12.0, 1.3)
	if recheio:
		recheio.achado(garagem * Vector3(-7.1, 0, 3.4), _r(90), AchadoDoLugar.Tipo.ARMARIO, "ACHADOS E COMIDOS")
		recheio.situacao(garagem * Vector3(-3.0, 0, -5.6), _r(200), "fucando")
	rampa(_p(-8, 24), _r(180), 6.0, _e(14.0), h, cor_deck.darkened(0.1), cor_deck, MAT_CONCRETO)
	escada(_p(-2, -16), _r(90), 3.0, 16)
	ledge(_p(-2.6, -25, h), _p(-2.6, -18.5, h), 0.6, 0.5, _destaque())
	ledge(_p(-2.6, -13.5, h), _p(-2.6, 8, h), 0.6, 0.5, _destaque())
	for i in 5:
		carro_kenney(_p(-22, -22 + i * 6.5, h), _r(90), "", rng.randf() < paleta["destruicao"])
	for i in 3:
		carro_kenney(_p(-12, -20 + i * 8.0, h), _r(270))
	rampa(_p(-16, 7.5, h), _r(0), 3.0, _e(2.4), 0.8, _destaque(), _destaque())
	_poste(-25, -25, 45, h)
	_poste(-25, 8, 135, h)
	grafite(_p(-1.95, -5, 1.8), _r(90), "", 120)
	_muro_livre(-1.2, 2, 90)
	# Térreo: vagas pintadas, carros e uma guarita.
	for linha: float in [-20.0, -8.0, 8.0, 20.0]:
		for x: float in [6.0, 10.0, 14.0, 18.0, 22.0]:
			faixa(_p(x - 2.0, linha - 2.4), _p(x - 2.0, linha + 2.4), 0.15, Color(0.95, 0.95, 0.9))
			if rng.randf() < 0.5:
				carro_kenney(_p(x, linha), _r(0.0 if rng.randf() < 0.5 else 180.0), "", rng.randf() < paleta["destruicao"])
	bloco(_p(2, 24, 1.3), _t(3, 2.6, 3), Color(0.9, 0.85, 0.3), _r(0), Color(0.3, 0.3, 0.3), true, MAT_REBOCO)
	peca(PecasKenney.PASTA_URBANO + "detail-dumpster-closed.glb", _p(24, -26), _r(0), 3.4, Vector3(2.0, 1.8, 1.5))
	_poste(4, -12, 90)
	_poste(4, 12, 90)
	_caixa(-16, 0, h)
	_caixa(24, 0)
	gap(_p(2, -8), _t(8, 7.0, 36), _r(0), "SALTO DO TERRAÇO", 1100)
	_arena = Vector2(14, 0)


## Telhados: três prédios de 4 m ligados por pontes de tábua, rampa de subida, escada de descida,
## quarter pipe e kicker nos telhados, parapeitos grindáveis; e uma laje baixa com rampa.
func zona_telhados() -> void:
	var c1 := _cor("asfalto").lightened(0.1)
	_chao_quarteirao(MAT_ASFALTO, c1, c1.darkened(0.05))
	var h := 4.0
	var janelas: float = paleta["janelas"]
	predio(_p(-17, -14), _t(18, h, 24), _cor_predio(), _r(0), janelas, MAT_TIJOLO)
	predio(_p(2, -14), _t(14, h, 24), _cor_predio(), _r(0), janelas, MAT_REBOCO)
	predio(_p(20, -10), _t(12, h, 32), _cor_predio(), _r(0), janelas, MAT_TIJOLO)
	bloco(_p(-6.5, -10, h - 0.06), _t(3.4, 0.2, 2.4), Color(0.55, 0.4, 0.25), _r(0), Color(0, 0, 0, 0), true, MAT_MADEIRA)
	bloco(_p(11.5, -19, h - 0.06), _t(5.4, 0.2, 2.2), Color(0.55, 0.4, 0.25), _r(0), Color(0, 0, 0, 0), true, MAT_MADEIRA)
	rampa(_p(-20, 14), _r(180), 5.0, _e(16.0), h, Color(0.5, 0.36, 0.22), Color(0.6, 0.45, 0.3))
	escada(_p(20, 6), _r(0), 4.0, 18, 0.2222, 0.32)
	quarter_pipe(_p(2, -21.6, h), _r(180), _e(10.0), 2.6, 52.0, 0.6, _destaque())
	rampa(_p(6.2, -6, h), _r(90), 2.6, _e(2.6), 0.7, _destaque(), _destaque())
	ledge(_p(-25.6, -25.6, h), _p(-25.6, -3, h), 0.5, 0.4, _cor("concreto"))
	ledge(_p(-24, -25.6, h), _p(-10, -25.6, h), 0.5, 0.4, _cor("concreto"))
	corrimao(_p(17, -22, h), _p(17, 2, h), 0.5)
	for p: Vector2 in [Vector2(-20, -20), Vector2(-14, -22), Vector2(23, -20)]:
		ar_condicionado(_p(p.x, p.y, h), _r(0))
	caixa_dagua(_p(-12, -6, h))
	caixa_dagua(_p(23, 0, h))
	malha.viga(_p(-22, -8, h), _p(-22, -8, h + 6.0), Vector2(0.08, 0.08), COR_METAL)
	grafite(_p(-17, -1.94, 2.0), _r(0), "", 130)
	grafite(_p(20, 6.06, 2.0), _r(0), "", 110)
	_muro_livre(2, -1.2, 0)
	# Laje baixa ao sul com rampa.
	plataforma(_p(16, 20), _t(16, 2.2, 10), _cor("concreto"), _r(0))
	rampa(_p(2, 20), _r(90), 4.0, _e(6.0), 2.2, _cor("concreto").darkened(0.1), _cor("concreto"), MAT_CONCRETO)
	corrimao(_p(9, 15.6, 2.2), _p(23, 15.6, 2.2), 0.45)
	peca(PecasKenney.PASTA_URBANO + "detail-dumpster-open.glb", _p(-6, 4), _r(90), 3.4, Vector3(2.0, 1.8, 1.6))
	peca(PecasKenney.PASTA_URBANO + "detail-dumpster-closed.glb", _p(-2, 4), _r(90), 3.4, Vector3(2.0, 1.8, 1.6))
	_poste(-26, 26, 135)
	_arvores_em([Vector2(-8, 24), Vector2(-26, 2)])
	_caixa(22, -20, h)
	_caixa(-20, -12, h)
	_caixa(18, 22, 2.2)
	gap(_p(-6.5, -16, h - 1.0), _t(4.0, 5.0, 20.0), _r(0), "ENTRE TELHADOS", 900)
	gap(_p(11.5, -12, h - 1.0), _t(6.0, 5.0, 20.0), _r(0), "PULO DO PRÉDIO", 1000)
	_arena = Vector2(0, 14)


## Quadra poliesportiva com alambrado, tabelas, arquibancada grindável e kickers.
func zona_quadra() -> void:
	var c1 := _cor("concreto")
	_chao_quarteirao(MAT_CONCRETO, c1, c1.darkened(0.05))
	var quadra := _cor("quadra")
	chao(_ret(-14, -22, 28, 44), 0.02, quadra, quadra.darkened(0.04), 4.0, 1.0, false, MAT_LISO)
	var branco := Color(0.95, 0.95, 0.92)
	for lado: float in [-1.0, 1.0]:
		faixa(_p(lado * 13.5, -21.5), _p(lado * 13.5, 21.5), 0.15, branco)
		faixa(_p(-13.5, lado * 21.5), _p(13.5, lado * 21.5), 0.15, branco)
		# Tabelas.
		var base := _p(0, lado * 22.5)
		malha.viga(base, base + Vector3(0, 3.6, 0), Vector2(0.15, 0.15), Color(0.3, 0.3, 0.32))
		bloco(_p(0, lado * 21.8, 3.6), _t(2.0, 1.2, 0.1), branco, _r(0), Color(0, 0, 0, 0), true)
		malha.cilindro(_p(0, lado * 21.2, 3.1), 0.25, 0.04, 8, Color(1.0, 0.4, 0.1))
		colisao_caixa(base + Vector3(0, 1.8, 0), Vector3(0.3, 3.6, 0.3))
	faixa(_p(-13.5, 0), _p(13.5, 0), 0.15, branco)
	for i in 8:
		var a := deg_to_rad(i * 45.0)
		var b := deg_to_rad((i + 1) * 45.0)
		faixa(_p(cos(a) * 3.5, sin(a) * 3.5), _p(cos(b) * 3.5, sin(b) * 3.5), 0.15, branco)
	alambrado(_p(-15, -24), _p(-15, -6))
	alambrado(_p(-15, 6), _p(-15, 24))
	alambrado(_p(15, -24), _p(15, -6))
	alambrado(_p(15, 6), _p(15, 24))
	# Cobertura de zinco com uma telha faltando.
	var zinco := _mat(MAT_ONDULADO)
	for lado: float in [-1.0, 1.0]:
		for k in 6:
			if lado > 0 and k == 3:
				continue
			malha.caixa(_p(lado * 8.4, -20.0 + k * 8.0 + 0.04 * lado, 8.6 + 0.03 * (k % 2)), _t(17.4, 0.12, 7.9), Color(0.62, 0.7, 0.74).darkened(0.08 * (k % 2)), Vector3(0, _r(0), lado * -8.0))
		for z: float in [-23.0, -8.0, 8.0, 23.0]:
			malha.viga(_p(lado * 16.6, z), _p(lado * 16.6, z, 7.6), Vector2(0.26, 0.26), COR_METAL)
			malha.viga(_p(lado * 16.6, z, 7.5), _p(0, z, 9.6), Vector2(0.18, 0.18), COR_METAL)
			colisao_caixa(_p(lado * 16.6, z, 2.0), Vector3(0.35, 4.0, 0.35), _r(0))
	# A telha que falta está no chão, partida, com a terça que caiu junto.
	malha.caixa(_p(9.5, 5.4, 0.1), _t(3.6, 0.08, 2.4), Color(0.56, 0.64, 0.68), Vector3(0, _r(24), 2.5))
	malha.caixa(_p(12.0, 3.0, 0.16), _t(2.6, 0.08, 1.8), Color(0.5, 0.58, 0.62), Vector3(0, _r(-38), -4.0))
	malha.viga(_p(6.8, 7.4, 0.08), _p(11.4, 8.4, 0.14), Vector2(0.12, 0.12), COR_METAL)
	for k in 5:
		malha.viga(_p(3.0 + 3.1 * k, 0.4 + 0.2 * (k % 2), 9.1 - 0.42 * k), _p(3.2 + 3.1 * k, 1.8 + 0.3 * (k % 3), 8.3 - 0.42 * k), Vector2(0.07, 0.07), COR_METAL.darkened(0.2))
	desabados.append(["QUADRA COBERTA", Rect2(_p(0, 0).x - 24, _p(0, 0).z - 24, 48, 48), 8])
	malha.material = zinco
	luz(_p(0, 0, 6.5), Color(1.0, 0.95, 0.8), 18.0, 1.4)
	lugares.append({"nome": "QUADRA COBERTA", "centro": _p(0, 6), "meia": Vector2(11, 17), "rotacao": _r(0), "portas": [_p(-17.5, 0), _p(17.5, 0)]})
	if recheio:
		recheio.situacao(_p(-24.6, 5, 1.5), _r(90), "sentado")
		recheio.situacao(_p(-22.4, -6, 1.0), _r(90), "sentado")
		recheio.achado(_p(-16.2, 3.6), _r(90), AchadoDoLugar.Tipo.MOCHILA, "WO POR FALTA DE VIVOS")
	rampa(_p(-6, 10), _r(0), 3.0, _e(3.0), 1.0, _destaque(), _destaque())
	rampa(_p(6, -10), _r(180), 3.0, _e(3.0), 1.0, _destaque(), _destaque())
	funbox(_p(0, 0), _r(90), 3.0, 4.0, 0.6, _destaque())
	# Arquibancada (oeste): três degraus com bordas grindáveis.
	for i in 3:
		var altura := 0.5 * (3 - i)
		bloco(_p(-25.5 + i * 2.2, 0, altura * 0.5), _t(2.2, altura, 30), _cor("concreto").darkened(0.05 * i), _r(0),
			Color(0, 0, 0, 0), true, MAT_CONCRETO)
		trilho(_p(-24.42 + i * 2.2, -15, altura + 0.04), _p(-24.42 + i * 2.2, 15, altura + 0.04), "Arquibancada")
	ledge(_p(20, -20), _p(20, 20), 0.45, 0.8, _destaque())
	muro(_p(27.6, -26), _p(27.6, 26), 3.0, _cor("muro"))
	grafite(_p(27.2, -8, 1.7), _r(270), "", 140)
	_muro_livre(26.6, 12, 270)
	_poste(-17, -26, 0)
	_poste(17, 26, 180)
	_arvores_em([Vector2(22, -26), Vector2(22, 26)])
	_caixa(-24.5, 0, 1.5)
	_caixa(22, 0)
	_arena = Vector2(0, 8)


## Obras: laje a 3,5 m com rampa de tábuas, andaimes, montes de terra (dirt jumps), manilhas
## grindáveis, contêiner-escritório, guindaste, cones e barreiras.
func zona_obras() -> void:
	var terra := _cor("terra")
	_chao_quarteirao(MAT_TERRA, terra, terra.darkened(0.08))
	var h := 3.5
	var concreto := _cor("concreto").darkened(0.05)
	for x: float in [-25.5, -16.0, -6.5]:
		for z: float in [-25.5, -10.5]:
			bloco(_p(x, z, (h - 0.3) * 0.5), _t(0.6, h - 0.3, 0.6), concreto, _r(0))
	bloco(_p(-16, -18, h - 0.15), _t(20, 0.3, 16), concreto, _r(0), concreto.lightened(0.05), true, MAT_CONCRETO)
	rampa(_p(-20, 3), _r(180), 3.0, _e(13.0), h, Color(0.55, 0.4, 0.25), Color(0.62, 0.46, 0.3))
	rampa(_p(-10, -21, h), _r(90), 3.0, _e(2.4), 0.8, Color(0.55, 0.4, 0.25), Color(0.62, 0.46, 0.3))
	for i in 4:
		peca(PecasKenney.PASTA_URBANO + "scaffolding-structure.glb", _p(-24 + i * 3.6, -27, 0), _r(0), 3.6)
	for p: Vector2 in [Vector2(-22, -14), Vector2(-12, -22)]:
		malha.esfera(_p(p.x, p.y, h), Vector3(1.2, 0.6, 1.2), Color(0.85, 0.75, 0.5), 6, 3)
	# Dirt jumps.
	rampa(_p(4, -14), _r(90), 4.0, _e(4.0), 1.4, terra.darkened(0.1), terra, MAT_TERRA)
	rampa(_p(16, -14), _r(270), 4.0, _e(4.0), 1.4, terra.darkened(0.1), terra, MAT_TERRA)
	rampa(_p(4, -4), _r(90), 4.0, _e(3.5), 1.0, terra.darkened(0.1), terra, MAT_TERRA)
	rampa(_p(15, -4), _r(270), 4.0, _e(3.5), 1.0, terra.darkened(0.1), terra, MAT_TERRA)
	# Manilhas.
	cano(_p(-22, 14, 1.0), _p(-4, 14, 1.0), 1.0, _cor("concreto"))
	cano(_p(-22, 21, 1.0), _p(-8, 23, 1.0), 1.0, _cor("concreto").darkened(0.1))
	conteiner(_p(19, 18), _r(90), rng.randi())
	carro_kenney(_p(6, 22), _r(90), "truck-flat.glb")
	guindaste(_p(22, -22))
	for i in 6:
		barreira(_p(-4 + i * 2.4, 27), _r(0))
	for p: Vector2 in [Vector2(2, 8), Vector2(5, 9), Vector2(8, 8), Vector2(24, 4)]:
		peca(PecasKenney.PASTA_CARROS + "cone.glb", _p(p.x, p.y), rng.randf() * 360.0, 1.4)
	muro(_p(-27.7, 4), _p(-27.7, 27), 2.4, Color(0.25, 0.5, 0.3), 0.2, MAT_ONDULADO)
	grafite(_p(-27.5, 16, 1.4), _r(90), "", 110)
	_muro_livre(-26.6, 26, 90)
	_poste(26, 8, 270)
	_poste(-2, -26, 0)
	_caixa(-16, -18, h)
	_caixa(12, 24)
	gap(_p(10, -14), _t(8.0, 5.0, 4.0), _r(0), "DIRT JUMP DA OBRA", 600)
	_arena = Vector2(8, 4)


## Comércio: duas fileiras de lojas (letreiros, toldos listrados) e um calçadão no meio com
## canteiros, plataforma de carga com corrimão, banca e orelhão.
func zona_comercio() -> void:
	var calcada := _cor("calcada")
	_chao_quarteirao(MAT_CALCADA, calcada, calcada.darkened(0.06))
	var nomes: Array = NOMES_LOJAS.filter(func(n: String) -> bool: return not n in ["PADARIA", "BAR DO ZÉ"])
	_embaralhar(nomes)
	var k := 0
	for lado: float in [-1.0, 1.0]:
		for i in 4:
			var x := -21.0 + i * 14.0
			if lado < 0 and i == 1:
				_padaria(x, -21.5)
				continue
			if lado > 0 and i == 2:
				_bar(x, 21.5)
				continue
			var altura := rng.randf_range(6.5, 10.0)
			var cor := _cor_predio()
			predio(_p(x, lado * 21.5), _t(13.2, altura, 11), cor, _r(0), paleta["janelas"], [MAT_REBOCO, MAT_TIJOLO][rng.randi() % 2])
			var frente: float = lado * 15.98
			var virada := 180.0 if lado > 0 else 0.0
			if lado > 0 and i == 3:
				continue  # a rampa do telhado do bar passa na frente
			var toldo := _destaque()
			var anterior := _mat(MAT_LISTRAS)
			malha.caixa(_p(x, frente - lado * 1.1, 3.0), Vector3(7.6, 0.12, 2.0), toldo, Vector3(-14.0 * lado, _r(0), 0))
			malha.material = anterior
			placa(_p(x, frente - lado * 0.08, 4.4), _r(virada), nomes[k % nomes.size()], cor.darkened(0.6), _destaque().lightened(0.2), 6.6, true, 0.85)
			if k % 2 == 0:
				malha.caixa(_p(x, frente - lado * 0.04, 1.3), Vector3(7.4, 2.4, 0.05), Color(0.1, 0.12, 0.15), Vector3(0, _r(0), 0))
				_vitrines.append([_p(x, frente - lado * 0.12), _r(virada)])
			else:  # porta de aço arriada, pichada de ponta a ponta
				anterior = _mat(MAT_ONDULADO)
				malha.caixa(_p(x, frente - lado * 0.1, 1.3), Vector3(7.4, 2.4, 0.05), Color(0.62, 0.64, 0.66), Vector3(0, _r(0), 0))
				malha.material = anterior
				for peca: Array in [["pixo", "a_rua_e_nossa", -1.9], ["tag", ["fominha", "bode", "tijolo", "corre"][k % 4], 2.3]]:
					var d := Pixo.criar(peca[0], peca[1], Pixo.letra_que_cabe(peca[0], peca[1], 1.1, Vector2(3.4, 2.0)), Pixo.PRETO)
					_objetos.add_child(d)
					d.global_transform = Transform3D(Pixo.base_da_parede(_r(virada), 1.5), _p(x + float(peca[2]) * -lado, frente - lado * 0.12, 1.35))
					d.set_meta("porta_de_aco", true)
			if rng.randf() < 0.5:
				ar_condicionado(_p(x + 3.0, lado * 21.5, altura), _r(0))
			k += 1
	_muro_livre(-28 + 6.6, -15.2, 0)
	canteiro(_p(-14, 0), Vector2(7, 3), _r(0))
	canteiro(_p(14, 0), Vector2(7, 3), _r(0))
	plataforma(_p(0, 9), _t(10, 1.1, 4), _cor("concreto"), _r(0))
	rampa(_p(-8.5, 9), _r(90), 4.0, _e(3.5), 1.1, _cor("concreto").darkened(0.1), _cor("concreto"), MAT_CONCRETO)
	corrimao(_p(-5, 7.2, 1.1), _p(5, 7.2, 1.1), 0.6)
	banco(_p(0, -6), _r(0), 5.0)
	banco(_p(-22, -8), _r(90), 3.5)
	orelhao(_p(22, -8), _r(270))
	bloco(_p(8, -9, 1.2), _t(2.4, 2.4, 2.0), Color(0.2, 0.45, 0.3), _r(0))
	placa(_p(8, -7.95, 2.6), _r(0), "BANCA", Color(0.95, 0.85, 0.2), Color(0.1, 0.1, 0.1), 2.2)
	for x: float in [-24.0, 24.0]:
		_poste(x, 0, 90 if x < 0 else 270)
	lixeira(_p(-6, 6))
	hidrante(_p(20, 12))
	_caixa(0, 9, 1.1)
	_caixa(-22, 12)
	_arena = Vector2(0, 0)


## Padaria: balcão grindável no meio e a porta dos fundos dá na outra rua.
func _padaria(x: float, z: float) -> void:
	var cor := Color(0.9, 0.72, 0.46)
	var t := comodo("PADARIA", _p(x, z), _r(0), _t(13.2, 4.6, 11.0), cor, [[0, 1.6, 4.0], [2, -1.6, 3.4]], Color(0.86, 0.8, 0.68))
	placa(t * Vector3(0, 3.8, _e(5.5) + 0.32), _r(0), "PADARIA PÃO DE ONTEM", cor.darkened(0.6), Color(1.0, 0.88, 0.5), 9.5, true, 0.8)
	balcao(t * Vector3(-3.55, 0, 0.31), t * Vector3(-0.62, 0, 0.31), 0.95, 0.9, Color(0.75, 0.5, 0.3), "Balcão da padaria")
	for i in 5:
		malha.esfera(t * Vector3(-3.24 + i * 0.58, 1.05, 0.31), Vector3(0.24, 0.13, 0.14), Color(0.78, 0.5, 0.22), 6, 3)
	bloco(t * Vector3(-2.31, 1.1, -3.08), Vector3(3.8, 2.2, 0.5), Color(0.5, 0.34, 0.2), _r(0), Color(0, 0, 0, 0), true, MAT_MADEIRA)
	for l in 3:
		for i in 7:
			malha.caixa(t * Vector3(-3.78 + i * 0.48, 0.55 + l * 0.65, -2.84), Vector3(0.42, 0.2, 0.18), Color(0.82, 0.56, 0.28).darkened(0.1 * (i % 3)), Vector3(0, _r(0), 0))
	if recheio:
		recheio.achado(t * Vector3(3.55, 0, 1.23), _r(-90), AchadoDoLugar.Tipo.CAIXA_REGISTRADORA, "FIADO SÓ AMANHÃ (NÃO TEVE AMANHÃ)")
		recheio.situacao(t * Vector3(-1.85, 0, 1.16), _r(180), "preso")


## Bar do Zé: sinuca dentro, churrasco no telhado. A rampa ao lado sobe na laje.
func _bar(x: float, z: float) -> void:
	var cor := Color(0.42, 0.56, 0.5)
	var h := 4.0
	var t := comodo("BAR DO ZÉ", _p(x, z), _r(0), _t(13.2, h, 11.0), cor, [[2, 1.8, 4.0], [0, 1.6, 3.4]], Color(0.5, 0.36, 0.26))
	placa(t * Vector3(-1.8, 3.5, -_e(5.5) - 0.32), _r(180), "BAR DO ZÉ", cor.darkened(0.6), Color(1.0, 0.85, 0.3), 5.0, true)
	# Mesa de sinuca (as tabelas dão grind) e o balcão.
	bloco(t * Vector3(-1.16, 0.4, 0.31), Vector3(2.8, 0.8, 1.6), Color(0.4, 0.24, 0.14), _r(0), Color(0.16, 0.5, 0.26))
	for lado: float in [-0.78, 0.78]:
		trilho(t * Vector3(-2.5, 0.86, 0.31 + lado), t * Vector3(0.18, 0.86, 0.31 + lado), "Sinuca")
	for i in 5:
		malha.esfera(t * Vector3(-1.85 + i * 0.31, 0.88, 0.15 + 0.23 * (i % 2)), Vector3(0.07, 0.07, 0.07), [Color(0.9, 0.2, 0.15), Color(0.95, 0.8, 0.2), Color(0.95, 0.95, 0.9)][i % 3], 5, 3)
	# Rampa, patamar e a laje do churrasco.
	var de := _p(x + 18.0, 13.6)
	var ate := _p(x + 5.0, 13.6)
	rampa_entre(de, ate + Vector3(0, h, 0), 2.8, _cor("concreto").darkened(0.1))
	bloco(_p(x + 2.4, 14.0, h - 0.18), Vector3(3.8, 0.3, 3.5), _cor("concreto"), _r(0), Color(0, 0, 0, 0), true, MAT_CONCRETO)
	guarda_corpo(_p(x + 0.0, 12.0, h), _p(x + 5.0, 12.0, h), 0.9, Color(0.35, 0.5, 0.4))
	guarda_corpo(t * Vector3(-4.16, h, 3.47), t * Vector3(4.16, h, 3.47), 0.9, Color(0.35, 0.5, 0.4))
	lugares.append({"nome": "TELHADO DO BAR", "centro": t * Vector3(0, h, 0), "meia": Vector2(5.0, 4.2), "rotacao": _r(0), "portas": [de]})
	if recheio:
		recheio.achado(t * Vector3(-3.7, 0, 1.85), _r(90), AchadoDoLugar.Tipo.GELADEIRA, "A SAIDEIRA")
		recheio.achado(t * Vector3(-3.39, h, -2), _r(90), AchadoDoLugar.Tipo.MOCHILA, "O CHURRASCO ESFRIOU")
		recheio.situacao(t * Vector3(-1.16, 0, -0.93), _r(0), "preso")
		recheio.situacao(t * Vector3(1.54, h, 1.54), _r(200), "bobo")


## Terreno baldio: campinho de terra, dirt jumps, acampamento de sobreviventes (barracas,
## fogueira, cercas), quarter pipe de madeira caseiro, pneus e carro detonado.
func zona_terreno() -> void:
	var terra := _cor("terra")
	_chao_quarteirao(MAT_TERRA, terra, _cor("grama").lerp(terra, 0.6))
	chao(_ret(-26, 4, 20, 22), 0.02, _cor("grama"), _cor("grama").darkened(0.1), 4.0, 1.0, false, MAT_GRAMA)
	var branco := Color(0.95, 0.95, 0.92)
	for lado: float in [-1.0, 1.0]:
		var z: float = lado * 18.0
		malha.viga(_p(-3, z), _p(-3, z, 2.2), Vector2(0.12, 0.12), branco)
		malha.viga(_p(3, z), _p(3, z, 2.2), Vector2(0.12, 0.12), branco)
		malha.viga(_p(-3, z, 2.2), _p(3, z, 2.2), Vector2(0.12, 0.12), branco)
	rampa(_p(-20, -14), _r(90), 4.0, _e(4.0), 1.3, terra.darkened(0.1), terra, MAT_TERRA)
	rampa(_p(-8, -14), _r(270), 4.0, _e(4.0), 1.3, terra.darkened(0.1), terra, MAT_TERRA)
	quarter_pipe(_p(18, -20), _r(180), _e(6.0), 3.0, 52.0, 1.5, Color(0.55, 0.4, 0.25), true, MAT_MADEIRA)
	for p: Vector2 in [Vector2(-14, 12), Vector2(-20, 18), Vector2(-8, 20)]:
		peca(PecasKenney.PASTA_SOBREVIVENCIA + "tent-canvas.glb", _p(p.x, p.y), rng.randf() * 360.0, 5.5, Vector3(2.6, 2.4, 2.6))
	peca(PecasKenney.PASTA_SOBREVIVENCIA + "campfire-pit.glb", _p(-14, 19), 0.0, 4.0)
	fogueira(_p(-14, 19, 0.3), 0.5)
	peca(PecasKenney.PASTA_SOBREVIVENCIA + "workbench.glb", _p(-22, 10), _r(90), 4.0, Vector3(1.4, 1.2, 1.3))
	for i in 5:
		peca(PecasKenney.PASTA_SOBREVIVENCIA + "fence-fortified.glb", _p(-26 + i * 2.0, 26.6), _r(0), 4.0, Vector3(2.0, 2.1, 0.3))
	barril(_p(-4, 12), Color(0.45, 0.2, 0.12), true)
	barril(_p(8, 22), Color(0.45, 0.2, 0.12), true)
	pneus(_p(10, 6), 3)
	pneus(_p(14, 9), 2)
	pneus(_p(22, 2), 4)
	carro_kenney(_p(16, 18), _r(30), "", true)
	for p: Vector2 in [Vector2(24, 24), Vector2(-25, -4), Vector2(25, -6), Vector2(4, -25)]:
		arvore(_p(p.x, p.y), "mato" if paleta["arvores"] != "morta" else "morta")
	muro(_p(-27.6, -27), _p(-27.6, -6), 2.6, _cor("muro"), 0.3, MAT_TIJOLO)
	grafite(_p(-27.2, -16, 1.5), _r(90), "", 110)
	_muro_livre(-26.6, -2, 90)
	_caixa(-14, 14)
	_caixa(20, -8)
	gap(_p(-14, -14), _t(8.0, 5.0, 4.0), _r(0), "PULO DO TERRÃO", 600)
	_arena = Vector2(0, 0)
