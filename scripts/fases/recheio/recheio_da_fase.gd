class_name RecheioDaFase
extends RefCounted
## O que enche a fase depois que a planta está pronta. Cada lugar tem a sua subclasse
## (scripts/fases/recheio/recheio_*.gd) com as peças do tema; aqui fica o que é igual para todos:
##  1. fixos(): imagem forte, mobília dos lugares para entrar e zumbis em situação (à mão);
##  2. linhas de combo com nome, cada peça apontando para a próxima;
##  3. atalhos: lajes altas que só se alcançam deslizando;
##  4. manobras do tema onde ainda sobra vazio (ver OcupacaoDoLugar);
##  5. acontecimentos, adereços, coisas que quebram e cartazes da Glub.
## Tudo sai de um sorteio com semente fixa: a fase é sempre a mesma.

## Metros até a manobra mais próxima a partir dos quais o lugar ganha uma peça nova (~1,2 s de skate).
const DISTANCIA_ALVO := 10.5
const LIMITE_DE_PECAS := 90
const RECEITAS := [
	["rampa", "trilho", "borda", "salto", "trilho", "borda"],
	["borda", "salto", "trilho", "trilho", "rampa", "borda"],
	["trilho", "trilho", "borda", "salto", "borda", "trilho"],
	["salto", "borda", "trilho", "salto", "trilho", "borda", "trilho"],
	["borda", "trilho", "salto", "borda", "trilho"],
]
const COMPRIMENTO := {"rampa": 3.0, "trilho": 8.0, "borda": 6.5, "salto": 3.4}
const VAO_DA_LINHA := 5.0
## Laje dos atalhos.
const ALTURA_DO_ATALHO := 3.4

var pista: ConstrutorDeBairro
var oc: OcupacaoDoLugar
var rng := RandomNumberGenerator.new()
var quebraveis := Quebraveis.new()
var acontecimentos := Acontecimentos.new()
var linhas: Array[LinhaDeCombo] = []
## Pontos (no alto da laje) dos atalhos.
var atalhos: Array[Vector3] = []
## Nome do adereço → quantos.
var aderecos: Dictionary = {}
var cartazes := 0
## [posição, rotação] de cada cartaz.
var onde_ha_cartaz: Array = []
## Zumbis em situação: [posição, rotação em graus, nome da pose (SituacoesDeZumbi)].
var situacoes: Array = []
## De onde a câmera da entrada vê a imagem forte: [posição da câmera, ponto olhado].
var vista_forte: Array = [Vector3(0, 14, 40), Vector3.ZERO]
## Onde fica o nome da fase: [posição, rotação]. Vazio = procurar um vão perto da largada.
var nome_em: Array = []
var pecas_de_manobra := 0
## Objetos que dizem que lugar é este (orelhão, moto de entrega, guarda-sol...).
var tema: CenarioDoTema
var _alturas: Dictionary = {}
## Detalhes pequenos: malha à parte, em blocos que somem de longe.
var miuda := MalhaLowPoly.new()


func _init(nova_pista: ConstrutorDeBairro) -> void:
	pista = nova_pista
	tema = CenarioDoTema.new(self)
	rng.seed = hash(String(nova_pista.paleta["nome"])) + 77


# --- Cada fase responde ---------------------------------------------------------------------------------
func nomes_das_linhas() -> PackedStringArray:
	return []


func fixos() -> void:
	pass


## Peças do tema. `rampa` e `salto` recebem posição e rotação; `trilho` e `borda`, as pontas no chão.
func rampa(p: Vector3, rot: float) -> void:
	pista.rampa(p, rot, 3.2, 3.0, 1.0)


func trilho(a: Vector3, b: Vector3) -> void:
	pista.corrimao(a, b, 0.55)


func borda(a: Vector3, b: Vector3) -> void:
	pista.ledge(a, b, 0.45, 0.8)


func salto(p: Vector3, rot: float) -> void:
	lombada(p, rot, 0.7, ConstrutorDeCenario.COR_MADEIRA, ConstrutorDeCenario.MAT_MADEIRA)


func coisas_que_quebram() -> void:
	pass


func enfeites() -> void:
	pass


func coisas_que_acontecem() -> void:
	pass


## Declara os objetos do lugar (tema.tipo / tema.na_parede) e finca os que têm lugar certo (tema.por).
func objetos_do_tema() -> void:
	pass


## Onde a turma fica parada nas cutscenes que usam esta pista: [centro, meia]. Nada do recheio nasce ali.
func palcos_das_cutscenes() -> Array:
	return []


func quantos_quebraveis() -> int:
	return 60


## 0 = cartaz novo … 5 = só um pedaço queimado do sorriso.
func estrago_dos_cartazes() -> int:
	return 0


# --- Montagem --------------------------------------------------------------------------------------------
func montar() -> void:
	quebraveis.name = "Quebraveis"
	acontecimentos.name = "Acontecimentos"
	miuda.tamanho_bloco = 24.0
	fixos()
	var fita := FitaEscondida.da_fase(String(Corrida.dados_da_fase().id))
	if fita:
		pista.ponto_do_mundo(fita, FitaEscondida.LUGARES[String(Corrida.dados_da_fase().id)], 0.0)
	oc = OcupacaoDoLugar.new(pista)
	for l: Dictionary in pista.lugares:
		for p: Vector3 in l["portas"]:
			oc.ocupar(p, Vector2(1.8, 1.8), 0.0)
	_achar_vaga_do_nome()
	# Saída livre: o skatista larga remando em frente.
	var frente := Vector3(sin(pista.rumo_inicial), 0, cos(pista.rumo_inicial))
	oc.ocupar(Vector3(pista.ponto_inicial.x, 0, pista.ponto_inicial.z) + frente * 13.0, Vector2(1.8, 13.0), pista.rumo_inicial)
	for palco: Array in palcos_das_cutscenes():
		oc.ocupar(palco[0], palco[1], 0.0)
	oc.aproximar(_pontos_de_manobra())
	for i in 2:
		_montar_atalho()
	var nomes := nomes_das_linhas()
	for i in nomes.size():
		_montar_linha(nomes[i], i)
	_preencher()
	coisas_que_acontecem()
	coisas_que_quebram()
	_espalhar_quebraveis()
	enfeites()
	_por_cartazes()
	objetos_do_tema()
	tema.montar()
	pista.add_child(quebraveis)
	pista.add_child(acontecimentos)
	for l in linhas:
		pista.add_child(l)
	_finalizar_miudezas()


func _finalizar_miudezas() -> void:
	for pedaco in miuda.construir_blocos(Materiais.cenario()):
		var no := MeshInstance3D.new()
		no.name = "Miudezas"
		no.mesh = pedaco
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		no.visibility_range_end = 72.0
		pista.add_child(no)


func _pontos_de_manobra() -> PackedVector3Array:
	var pontos := PackedVector3Array()
	for m: Array in pista.manobraveis:
		pontos.append(m[1])
	for t: Trilho in pista.find_children("*", "Trilho", true, false):
		var partes := maxi(1, int(t.comprimento() / 3.0))
		for i in partes + 1:
			pontos.append(t.ponto_em(float(i) / partes))
	for no in pista.find_children("*", "Lancador", true, false):
		pontos.append((no as Node3D).global_position)
	return pontos


## Um vão de 10 m perto da largada, no campo de visão do skatista, para o nome da fase. Quem
## não deixa passar por baixo (o muro da Pista Velha) escolhe o lugar à mão.
func _achar_vaga_do_nome() -> void:
	if nome_em.is_empty():
		var inicio := Vector3(pista.ponto_inicial.x, 0, pista.ponto_inicial.z)
		for d in range(10, 34, 2):
			for desvio: float in [0.0, 0.2, -0.2, 0.4, -0.4, 0.6, -0.6, 0.85, -0.85, 1.2, -1.2, 1.6, -1.6]:
				var g := pista.rumo_inicial + desvio
				var p := inicio + Vector3(sin(g), 0, cos(g)) * d
				if oc.livre(p, Vector2(5.0, 1.0), g):
					nome_em = [p, rad_to_deg(g) + 180.0]
					oc.ocupar(p, Vector2(5.2, 2.0), g)
					return
	else:
		oc.ocupar(nome_em[0], Vector2(5.0, 1.6), deg_to_rad(nome_em[1]))
	if nome_em.is_empty():
		nome_em = [Vector3(pista.ponto_inicial.x, 0, pista.ponto_inicial.z) + Vector3(sin(pista.rumo_inicial), 0, cos(pista.rumo_inicial)) * 12.0, rad_to_deg(pista.rumo_inicial) + 180.0]


var _folga_da_linha := 1.5
var _vao := VAO_DA_LINHA


# --- Linhas de combo -------------------------------------------------------------------------------------
func _montar_linha(nome: String, numero: int) -> void:
	for encolher in 5:
		var receita: Array = RECEITAS[numero % RECEITAS.size()] if encolher == 0 else RECEITAS[4]
		# Lugar apertado (a Pista Velha): primeiro as peças chegam mais perto das coisas, depois
		# as peças da linha são as curtas e os vãos encolhem um metro (continuam 5 peças).
		_folga_da_linha = 1.5 if encolher < 3 else 1.15
		_vao = VAO_DA_LINHA if encolher < 4 else 4.0
		if encolher == 4:
			receita = ["salto", "trilho", "salto", "borda", "salto"]
		for tentativa in (mini(500 * (encolher + 1), 1500) if encolher < 4 else 4000):
			var p := oc.ponto(rng.randi() % oc.casas.size())
			if not oc.casa_livre(p):
				continue
			var trecho: Array = []
			if _seguir(p, TAU * (rng.randi() % 24) / 24.0, receita, trecho):
				_construir_linha(nome, receita, trecho)
				return
	push_warning("Sem espaço para a linha %s" % nome)


## Acha (com volta atrás) onde cabe cada peça da receita a partir de `p` no rumo `giro`.
func _seguir(p: Vector3, giro: float, receita: Array, trecho: Array) -> bool:
	var i := trecho.size()
	if i == receita.size():
		return true
	var comprimento: float = COMPRIMENTO[receita[i]]
	var vao := 0.0 if i == 0 else _vao
	var viradas := [0.0] if i == 0 else [0.0, 0.22, -0.22, 0.45, -0.45, 0.65, -0.65]
	if i > 0 and rng.randf() < 0.5:
		viradas = [0.22, -0.22, 0.45, -0.45, 0.0, 0.65, -0.65]
	for v: float in viradas:
		var g := giro + v
		var d := Vector3(sin(g), 0, cos(g))
		var a := p + d * vao
		var b := a + d * comprimento
		if not oc.livre((a + b) * 0.5, Vector2(_folga_da_linha, comprimento * 0.5 + 0.5), g):
			continue
		if i > 0 and not oc.livre((p + a) * 0.5, Vector2(_folga_da_linha - 0.5, vao * 0.5 - 0.6), g):
			continue
		var cruza := false
		for k in trecho.size() - 1:
			if ((trecho[k][0] as Vector3) + (trecho[k][1] as Vector3)).distance_to(a + b) < 16.0:
				cruza = true
		if cruza:
			continue
		trecho.append([a, b, g])
		if _seguir(b, g, receita, trecho):
			return true
		trecho.pop_back()
	return false


func _construir_linha(nome: String, receita: Array, trecho: Array) -> void:
	var linha := LinhaDeCombo.new()
	linha.name = "Linha_%d" % linhas.size()
	linha.nome = nome
	for i in receita.size():
		var a: Vector3 = trecho[i][0]
		var b: Vector3 = trecho[i][1]
		_construir_peca(receita[i], a, b, rad_to_deg(trecho[i][2]))
		linha.passos.append([receita[i], a, b])
		if i > 0:
			var de: Vector3 = trecho[i - 1][1]
			_seta(de.lerp(a, 0.42), a - de)
			oc.ocupar((de + a) * 0.5, Vector2(1.0, _vao * 0.5), trecho[i][2])
	linhas.append(linha)


## Seta de spray no chão, de uma peça para a outra.
func _seta(p: Vector3, direcao: Vector3) -> void:
	var d := direcao.normalized()
	var lado := d.cross(Vector3.UP)
	var cor := Color(0.62, 0.86, 0.2)
	var y := Vector3(0, 0.04, 0)
	for s: float in [-1.0, 1.0]:
		miuda.quad(p + y + d * 0.7, p + y + d * 0.4, p + y - d * 0.35 + lado * s * 0.75, p + y - d * 0.05 + lado * s * 0.8, cor, Vector3.UP)


func _construir_peca(tipo: String, a: Vector3, b: Vector3, rot: float) -> void:
	match tipo:
		"rampa":
			rampa(a, rot)
		"trilho":
			trilho(a, b)
		"borda":
			borda(a, b)
		"salto":
			salto((a + b) * 0.5, rot)
	oc.ocupar((a + b) * 0.5, Vector2(1.6, a.distance_to(b) * 0.5 + 0.8), deg_to_rad(rot))
	oc.aproximar(PackedVector3Array([a, (a + b) * 0.5, b]))


## Duas rampinhas costas com costas: passa dos dois lados.
func lombada(p: Vector3, rot: float, altura: float, cor: Color, material: int, largura := 3.0) -> void:
	var d := Vector3(sin(deg_to_rad(rot)), 0, cos(deg_to_rad(rot)))
	# Um dedo entre as costas das duas: encostadas, os canos do topo ocupariam o mesmo plano e piscariam.
	pista.rampa(p - d * 1.745, rot, largura, 1.7, altura, cor, cor.lightened(0.12), material)
	pista.rampa(p + d * 1.745, rot + 180.0, largura, 1.7, altura, cor, cor.lightened(0.12), material)


# --- Atalhos -----------------------------------------------------------------------------------------------
## Rampinha, corrimão que sobe e uma laje no alto com prêmio: sem escada, só deslizando.
func _montar_atalho() -> void:
	for tentativa in 15000:
		var p := oc.ponto(rng.randi() % oc.casas.size())
		if not oc.casa_livre(p):
			continue
		var g := TAU * (rng.randi() % 16) / 16.0
		var d := Vector3(sin(g), 0, cos(g))
		# Sem lugar para o comprido, o corrimão fica 3 m mais curto (e mais em pé).
		var fim := 21.0 if tentativa < 1500 else 18.0
		if not oc.livre(p + d * (fim * 0.5 + 0.5), Vector2(1.5, fim * 0.5 + 1.5), g) or not oc.livre(p + d * fim, Vector2(2.9, 3.0), g):
			continue
		if atalhos.any(func(q: Vector3) -> bool: return Vector2(q.x - p.x, q.z - p.z).length() < (45.0 if tentativa < 900 else 28.0)):
			continue
		var topo := p + d * fim + Vector3(0, ALTURA_DO_ATALHO, 0)
		var de := p + d * 5.0 + Vector3(0, 0.6, 0)
		var ate := p + d * (fim - 2.8) + Vector3(0, ALTURA_DO_ATALHO + 0.35, 0)
		pista.malha.viga(de, ate, Vector2(0.13, 0.13), Color(0.95, 0.8, 0.15))
		for k in 4:
			var q := de.lerp(ate, k / 3.0)
			pista.malha.viga(Vector3(q.x, 0, q.z), q, Vector2(0.08, 0.08), ConstrutorDeCenario.COR_METAL.darkened(0.25))
		pista.trilho(de + Vector3(0, 0.07, 0), ate + Vector3(0, 0.07, 0), "Atalho")
		_laje_do_atalho(topo, rad_to_deg(g))
		var achado := AchadoDoLugar.new()
		achado.tipo = AchadoDoLugar.Tipo.MOCHILA
		achado.bilhete = "SÓ CHEGA QUEM DESLIZA"
		pista.ponto_do_mundo(achado, topo + d * 1.2, rad_to_deg(g) + 180.0)
		atalhos.append(topo)
		oc.ocupar(p + d * (fim * 0.5 + 0.5), Vector2(1.5, fim * 0.5 + 1.5), g)
		oc.ocupar(topo, Vector2(3.2, 3.2), g)
		oc.aproximar(PackedVector3Array([de, ate]))
		return
	push_warning("Sem espaço para um atalho em %s" % pista.paleta["nome"])


func _laje_do_atalho(topo: Vector3, rot: float) -> void:
	pista.bloco(topo - Vector3(0, 0.15, 0), Vector3(5.0, 0.3, 5.0), pista.paleta["concreto"], rot, (pista.paleta["concreto"] as Color).lightened(0.1), true, ConstrutorDeCenario.MAT_CONCRETO)
	var t := pista._transformacao(topo, rot)
	for x: float in [-2.2, 2.2]:
		for z: float in [-2.2, 2.2]:
			var pe := t * Vector3(x, 0, z)
			pista.malha.viga(Vector3(pe.x, 0, pe.z), pe - Vector3(0, 0.2, 0), Vector2(0.18, 0.18), ConstrutorDeCenario.COR_FERRUGEM)
			pista.colisao_caixa(Vector3(pe.x, topo.y * 0.5, pe.z), Vector3(0.2, topo.y, 0.2), rot)


# --- Preencher -----------------------------------------------------------------------------------------------
func _preencher() -> void:
	var desistiu := PackedByteArray()
	desistiu.resize(oc.casas.size())
	var tipos := ["borda", "salto", "trilho", "rampa"]
	for volta in 400:
		if pecas_de_manobra >= LIMITE_DE_PECAS:
			break
		var pior := -1
		var maior := DISTANCIA_ALVO
		for z in range(0, oc.fundura, 2):
			for x in range(0, oc.largura, 2):
				var i := z * oc.largura + x
				if oc.casas[i] == OcupacaoDoLugar.PISO and desistiu[i] == 0 and oc.distancia[i] < 900.0 and oc.distancia[i] > maior:
					maior = oc.distancia[i]
					pior = i
		if pior < 0:
			break
		var centro := oc.ponto(pior)
		var pos := false
		for k in 3:
			var tipo: String = tipos[(pecas_de_manobra + k) % tipos.size()]
			if _por_peca(tipo, centro):
				pos = true
				break
		if not pos:
			for dz in range(-3, 4):
				for dx in range(-3, 4):
					var i := oc.indice(centro + Vector3(dx, 0, dz))
					if i >= 0:
						desistiu[i] = 1


## Põe a peça perto do ponto, virada para a manobra mais próxima.
func _por_peca(tipo: String, centro: Vector3) -> bool:
	var comprimento: float = COMPRIMENTO[tipo]
	for desvio: Vector3 in [Vector3.ZERO, Vector3(3, 0, 0), Vector3(-3, 0, 0), Vector3(0, 0, 3), Vector3(0, 0, -3)]:
		var c := centro + desvio
		var melhor := -1.0
		var nota := INF
		for k in 8:
			var g := TAU * k / 8.0
			var d := Vector3(sin(g), 0, cos(g))
			if not oc.livre(c, Vector2(2.4, comprimento * 0.5 + 2.4), g):
				continue
			var i := oc.indice(c + d * 11.0)
			var n := oc.distancia[i] if i >= 0 else 99.0
			if n < nota:
				nota = n
				melhor = g
		if melhor >= 0.0:
			var d := Vector3(sin(melhor), 0, cos(melhor)) * comprimento * 0.5
			_construir_peca(tipo, c - d, c + d, rad_to_deg(melhor))
			pecas_de_manobra += 1
			return true
	return false


# --- Quebráveis, adereços e acontecimentos -------------------------------------------------------------------
## Desenho em dados: cada parte é ["x", centro, tamanho, cor, rotação], ["c", pé, raio, altura, cor, raio do topo,
## rotação], ["e", centro, raios, cor] ou ["v", de, até, grossura, cor]. Cor nula = a da variação (`cores`).
static func partes(lista: Array, cores: Array = [Color.WHITE]) -> Callable:
	return func(m: MalhaLowPoly, v: int) -> void:
		var da_vez: Color = cores[v % cores.size()]
		var folga := -1
		for p: Array in lista:
			# Cada peça fica um fio de cabelo maior que a anterior: encostadas no mesmo plano, elas piscariam.
			folga = (folga + 1) % 7
			var indice := 3 if p[0] in ["x", "e"] else 4
			var cor: Color = da_vez if p[indice] == null else p[indice]
			match p[0]:
				"x":
					m.caixa(p[1], p[2] + Vector3.ONE * 0.005 * folga, cor, p[4] if p.size() > 4 else Vector3.ZERO)
				"c":
					m.cilindro(p[1], p[2] + 0.0025 * folga, p[3] + 0.0025 * folga, 8, cor, p[6] if p.size() > 6 else Vector3.ZERO, p[5] if p.size() > 5 else -1.0)
				"e":
					m.esfera(p[1], p[2], cor, 7, 4)
				"v":
					m.viga(p[1], p[2], Vector2(p[3], p[3]) + Vector2.ONE * 0.005 * folga, cor)


## Mobília: desenho fincado à mão, com colisão se `solido` for dado.
func movel(p: Vector3, rot: float, desenho: Callable, solido := Vector3.ZERO, variacao := 0) -> void:
	var antigo := miuda.base
	miuda.base = pista._transformacao(p, rot)
	desenho.call(miuda, variacao)
	miuda.base = antigo
	if solido != Vector3.ZERO:
		pista.colisao_caixa(p + Vector3(0, solido.y * 0.5, 0), solido, rot)
	tema.anotar("mobília", p)


## Registra um lugar que já existia na planta.
func lugar(nome: String, centro: Vector3, meia: Vector2, portas: Array) -> void:
	pista.lugares.append({"nome": nome, "centro": centro, "meia": meia, "rotacao": 0.0, "portas": portas})


## Um lugar livre: encostado numa parede ou solto. Vector3.INF se não achar.
func vaga(encostado: bool, folga := 0.8, longe_de := Vector3.INF, distancia := 0.0) -> Vector3:
	for tentativa in 400:
		var p := oc.ponto(rng.randi() % oc.casas.size())
		if not oc.casa_livre(p) or not oc.livre(p, Vector2(folga, folga), 0.0):
			continue
		if oc.encostado(p, ceili(folga) + 1) != encostado:
			continue
		if longe_de != Vector3.INF and p.distance_to(longe_de) < distancia:
			continue
		return p
	return Vector3.INF


## De costas para a parede mais perto.
func de_costas(p: Vector3) -> float:
	for d: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		for passo in [2.0, 3.0]:
			if not oc.casa_livre(p + d * passo):
				return rad_to_deg(atan2(-d.x, -d.z))
	return rng.randf() * 360.0


## Espalha `quantos` de um enfeite. `desenho` recebe (malha, variação 0–3) e desenha na origem.
func enfeite(nome: String, quantos: int, encostado: bool, desenho: Callable, solido := Vector3.ZERO, folga := 0.7) -> void:
	for i in quantos:
		var p := vaga(encostado, folga)
		if p == Vector3.INF:
			continue
		enfeite_em(nome, p, de_costas(p) + rng.randf_range(-12, 12), desenho, solido, i)


func enfeite_em(nome: String, p: Vector3, rot: float, desenho: Callable, solido := Vector3.ZERO, variacao := 0) -> void:
	var antigo := miuda.base
	var tombo := Vector3(rng.randf_range(-0.05, 0.05), 0, rng.randf_range(-0.05, 0.05)) if solido == Vector3.ZERO else Vector3.ZERO
	miuda.base = pista._transformacao(p, rot) * Transform3D(Basis.from_euler(tombo), Vector3.ZERO)
	desenho.call(miuda, variacao % 4)
	miuda.base = antigo
	aderecos[nome] = int(aderecos.get(nome, 0)) + 1
	if solido != Vector3.ZERO:
		pista.colisao_caixa(p + Vector3(0, solido.y * 0.5, 0), solido, rot)
	if _altura_do_desenho(nome, desenho) >= 0.5:
		tema.anotar(nome, p)
	if oc:
		oc.ocupar(p, Vector2(0.6, 0.6), 0.0)


## Chinelo e tomate não enchem lugar: a régua do cenário só conta enfeite de meio metro para cima.
func _altura_do_desenho(nome: String, desenho: Callable) -> float:
	if not _alturas.has(nome):
		var m := MalhaLowPoly.new()
		desenho.call(m, 0)
		_alturas[nome] = m.construir(null).get_aabb().end.y
	return _alturas[nome]


## Fileirinhas de 2 a 4 perto das manobras, onde o skate passa.
func _espalhar_quebraveis() -> void:
	var nomes := quebraveis.tipos.keys()
	if nomes.is_empty():
		return
	# Todo lugar para entrar tem o que quebrar.
	for l: Dictionary in pista.lugares:
		var postos := 0
		for k in 40:
			var meia: Vector2 = l["meia"]
			var q := pista._transformacao(l["centro"], l["rotacao"]) * Vector3(rng.randf_range(-1, 1) * (meia.x - 1.2), 0, rng.randf_range(-1, 1) * (meia.y - 1.2))
			if postos >= 6:
				break
			if absf(q.y) > 0.5 or oc.casa_livre(q):
				quebraveis.por(nomes[(postos + k) % nomes.size()], q, rng.randf() * 360.0)
				oc.ocupar(q, Vector2(0.3, 0.3), 0.0)
				postos += 1
	var volta := 0
	while quebraveis.quantidade() < quantos_quebraveis() and volta < 600:
		volta += 1
		var p := vaga(rng.randf() < 0.3, 0.6)
		if p == Vector3.INF:
			break
		var i := oc.indice(p)
		if oc.distancia[i] > 14.0:
			continue
		var nome: String = nomes[volta % nomes.size()]
		var g := rng.randf() * TAU
		for k in 2 + rng.randi() % 3:
			var q := p + Vector3(sin(g), 0, cos(g)) * k * 1.3
			if oc.casa_livre(q):
				quebraveis.por(nome, q, rng.randf() * 360.0, rng.randf_range(0.85, 1.2))
				oc.ocupar(q, Vector2(0.3, 0.3), 0.0)


## Acontecimento num lugar livre (longe dos outros). Devolve a posição ou Vector3.INF.
func acontece(nome: String, tipo: Acontecimentos.Tipo, encostado: bool, desenho: Callable, opcoes := {}, folga := 1.2) -> Vector3:
	var p := vaga(encostado, folga, pista.ponto_inicial, 14.0)
	if p == Vector3.INF:
		return p
	acontece_em(nome, tipo, p, de_costas(p), desenho, opcoes)
	oc.ocupar(p, Vector2(folga, folga), 0.0)
	return p


func acontece_em(nome: String, tipo: Acontecimentos.Tipo, p: Vector3, rot: float, desenho: Callable, opcoes := {}) -> void:
	var m := MalhaLowPoly.new()
	if desenho.is_valid():
		desenho.call(m, 0)
	acontecimentos.adicionar(nome, tipo, p, rot, m, opcoes)


func situacao(p: Vector3, rot: float, pose: String) -> void:
	situacoes.append([p, rot, pose])


## Shape escondido desta fase (nada se o jogador já tem).
func segredo(p: Vector3) -> void:
	var s := SegredoDeShape.da_fase(String(Corrida.dados_da_fase().id))
	if s:
		pista.ponto_do_mundo(s, p, 0.0)


func achado(p: Vector3, rot: float, tipo: AchadoDoLugar.Tipo, bilhete: String) -> void:
	var a := AchadoDoLugar.new()
	a.tipo = tipo
	a.bilhete = bilhete
	pista.ponto_do_mundo(a, p, rot)


func letreiro(p: Vector3, rot: float, texto: String, tamanho := 70, cor := Constantes.COR_PAPEL) -> void:
	var r := PontoDoMundo.placa_a_mao(texto, tamanho, cor, true)
	r.double_sided = false
	r.visibility_range_end = 60.0
	pista._objetos.add_child(r)
	r.global_transform = pista._transformacao(p, rot)


# --- Cartazes da Glub ----------------------------------------------------------------------------------------
## Paredes com folga na frente recebem o cartaz do Pro Morto vivo e sorrindo.
func _por_cartazes() -> void:
	var usados: Array[Vector3] = []
	var rotulos := pista.textos_na_parede()
	var formas := pista.corpo.get_children()
	for i in range(formas.size() - 1, 0, -1):
		var k := rng.randi() % (i + 1)
		var tmp := formas[i]
		formas[i] = formas[k]
		formas[k] = tmp
	for forma: CollisionShape3D in formas:
		if cartazes >= 5:
			return
		var caixa := forma.shape as BoxShape3D
		if caixa == null or caixa.size.y < 2.9 or forma.position.y - caixa.size.y * 0.5 > 0.6:
			continue
		for face in 4:
			var normal: Vector3 = forma.basis * ([Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT][face] as Vector3)
			var comprimento := caixa.size.x if face < 2 else caixa.size.z
			if comprimento < 3.2:
				continue
			var meia := (caixa.size.z if face < 2 else caixa.size.x) * 0.5
			var ao_lado := normal.cross(Vector3.UP)
			var desvio := rng.randf_range(-0.5, 0.5) * (comprimento - 3.0)
			var p := Vector3(forma.position.x, 0, forma.position.z) + normal * (meia + 0.115) + ao_lado * desvio
			var i := oc.indice(p + normal * 1.6)
			var j := oc.indice(p + normal * 4.0)
			if i < 0 or j < 0 or oc.casas[i] & 1 == 0 or oc.casas[j] != OcupacaoDoLugar.PISO:
				continue
			if usados.any(func(q: Vector3) -> bool: return q.distance_to(p) < 24.0):
				continue
			if rotulos.any(func(r: Vector3) -> bool: return Vector2(r.x - p.x, r.z - p.z).length() < 5.0):
				continue
			CartazDaGlub.desenhar(self, p, rad_to_deg(atan2(normal.x, normal.z)), clampf((forma.position.y + caixa.size.y * 0.5 - 0.3) / 3.3, 0.8, 1.15), estrago_dos_cartazes())
			usados.append(p)
			onde_ha_cartaz.append([p, rad_to_deg(atan2(normal.x, normal.z))])
			cartazes += 1
			break
