class_name AparenciaDeZumbis
## Gera aparências variadas de zumbis para o ModeloHumanoide: cada tipo tem um "figurino" de
## base (presidiário-bomba, tropa de choque, paciente cuspidor...) e os comuns sorteiam entre
## vários civis (trabalhador, executivo, torcedor, skatista, corredora, médico, punk...).
## Pele esverdeada/acinzentada, rasgos, manchas de gosma e olhos brilhando. Cada variação
## gera um material compartilhado, então há um número fixo de variantes por tipo.

const VARIANTES_POR_TIPO := 6

const PELES := [Color(0.62, 0.66, 0.5), Color(0.5, 0.58, 0.44), Color(0.6, 0.55, 0.6), Color(0.45, 0.5, 0.42),
	Color(0.7, 0.68, 0.55), Color(0.4, 0.45, 0.48)]
const CABELOS := ["", "Hair_Buzzed", "Hair_SimpleParted", "Hair_Long", "Hair_Buns", "Hair_BuzzedFemale"]
const CORES_CABELO := [Color(0.1, 0.08, 0.06), Color(0.3, 0.22, 0.12), Color(0.55, 0.5, 0.45), Color(0.15, 0.12, 0.1)]

## Figurinos civis: [camisa, calça, tênis, detalhe, tipo_manga, tipo_calca, estampa_camisa, estampa_calca, acessórios]
const CIVIS := [
	{"nome": "trabalhador", "camisa": Color(0.55, 0.2, 0.15), "calca": Color(0.22, 0.28, 0.4), "tenis": Color(0.3, 0.2, 0.12),
		"detalhe": Color(0.15, 0.12, 0.1), "tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 5, "estampa_calca": 0,
		"acessorios": ["capacete_obra"], "altura_tenis": 0.24},
	{"nome": "executivo", "camisa": Color(0.85, 0.85, 0.82), "calca": Color(0.12, 0.13, 0.17), "tenis": Color(0.08, 0.06, 0.05),
		"detalhe": Color(0.6, 0.1, 0.1), "tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 4, "estampa_calca": 0, "acessorios": []},
	{"nome": "torcedor", "camisa": Color(0.15, 0.45, 0.2), "calca": Color(0.85, 0.85, 0.8), "tenis": Color(0.9, 0.9, 0.9),
		"detalhe": Color(0.95, 0.85, 0.1), "tipo_manga": 2, "tipo_calca": 1, "estampa_camisa": 6, "estampa_calca": 0,
		"acessorios": [], "meias": true},
	{"nome": "skatista", "camisa": Color(0.35, 0.35, 0.4), "calca": Color(0.4, 0.35, 0.25), "tenis": Color(0.15, 0.15, 0.15),
		"detalhe": Color(0.9, 0.2, 0.2), "tipo_manga": 3, "tipo_calca": 1, "estampa_camisa": 3, "estampa_calca": 2,
		"acessorios": ["bone"]},
	{"nome": "corredora", "camisa": Color(0.9, 0.3, 0.55), "calca": Color(0.1, 0.1, 0.12), "tenis": Color(0.3, 0.8, 0.9),
		"detalhe": Color(0.95, 0.95, 0.95), "tipo_manga": 1, "tipo_calca": 3, "estampa_camisa": 0, "estampa_calca": 3,
		"acessorios": [], "corpo": "feminino", "meias": true},
	{"nome": "medico", "camisa": Color(0.82, 0.86, 0.86), "calca": Color(0.25, 0.5, 0.45), "tenis": Color(0.85, 0.85, 0.85),
		"detalhe": Color(0.25, 0.5, 0.45), "tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 4, "estampa_calca": 0, "acessorios": []},
	{"nome": "punk", "camisa": Color(0.12, 0.12, 0.13), "calca": Color(0.2, 0.18, 0.3), "tenis": Color(0.08, 0.08, 0.08),
		"detalhe": Color(0.8, 0.1, 0.4), "tipo_manga": 1, "tipo_calca": 2, "estampa_camisa": 2, "estampa_calca": 1,
		"acessorios": ["moicano", "corrente"], "altura_tenis": 0.28},
	{"nome": "estudante", "camisa": Color(0.2, 0.3, 0.6), "calca": Color(0.25, 0.3, 0.45), "tenis": Color(0.85, 0.2, 0.2),
		"detalhe": Color(0.9, 0.9, 0.9), "tipo_manga": 2, "tipo_calca": 2, "estampa_camisa": 1, "estampa_calca": 1,
		"acessorios": ["mochila"]},
	{"nome": "feirante", "camisa": Color(0.95, 0.75, 0.2), "calca": Color(0.3, 0.25, 0.2), "tenis": Color(0.3, 0.3, 0.3),
		"detalhe": Color(0.2, 0.5, 0.2), "tipo_manga": 1, "tipo_calca": 1, "estampa_camisa": 1, "estampa_calca": 0,
		"acessorios": ["oculos"], "corpo": "feminino"},
]

## Figurinos do lugar (v5): em cada mapa, parte dos zumbis comuns e corredores veste quem
## trabalhava ou passava ali. Misturados com os civis de sempre (CHANCE_DO_LUGAR).
const CHANCE_DO_LUGAR := 0.55
## Lugares em que quase todo mundo está a caráter (ninguém vai de terno ao parque aquático).
const CHANCES_PROPRIAS := {"glub_park": 0.9}
const FIGURINOS_DO_LUGAR := {
	"pizzaria": [
		{"camisa": Color(0.95, 0.94, 0.9), "calca": Color(0.9, 0.88, 0.84), "tenis": Color(0.2, 0.2, 0.2), "detalhe": Color(0.85, 0.12, 0.1),
			"tipo_manga": 2, "tipo_calca": 2, "estampa_camisa": 0, "estampa_calca": 0, "acessorios": ["chapeu_chef"]},
		{"camisa": Color(0.85, 0.15, 0.1), "calca": Color(0.15, 0.15, 0.2), "tenis": Color(0.9, 0.9, 0.9), "detalhe": Color(0.85, 0.15, 0.1),
			"detalhe2": Color(0.1, 0.1, 0.1), "tipo_manga": 2, "tipo_calca": 2, "estampa_camisa": 1, "estampa_calca": 0, "acessorios": ["bone", "bag_entrega"]},
		{"camisa": Color(0.2, 0.55, 0.25), "calca": Color(0.1, 0.1, 0.12), "tenis": Color(0.1, 0.1, 0.1), "detalhe": Color(0.95, 0.95, 0.9),
			"tipo_manga": 1, "tipo_calca": 2, "estampa_camisa": 6, "estampa_calca": 0, "acessorios": [], "corpo": "feminino"},
	],
	"metro": [
		{"camisa": Color(0.16, 0.2, 0.36), "calca": Color(0.12, 0.14, 0.24), "tenis": Color(0.05, 0.05, 0.05), "detalhe": Color(0.95, 0.8, 0.2),
			"tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 4, "estampa_calca": 0, "acessorios": ["quepe"]},
		{"camisa": Color(0.4, 0.4, 0.42), "calca": Color(0.15, 0.15, 0.17), "tenis": Color(0.08, 0.06, 0.05), "detalhe": Color(0.5, 0.1, 0.1),
			"tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 4, "estampa_calca": 0, "acessorios": ["fone"]},
		{"camisa": Color(0.55, 0.3, 0.6), "calca": Color(0.25, 0.3, 0.45), "tenis": Color(0.9, 0.9, 0.9), "detalhe": Color(0.95, 0.7, 0.2),
			"tipo_manga": 2, "tipo_calca": 2, "estampa_camisa": 1, "estampa_calca": 1, "acessorios": ["mochila"], "corpo": "feminino"},
	],
	"glub_park": [
		{"camisa": Color(0.6, 0.62, 0.48), "calca": Color(0.92, 0.45, 0.36), "tenis": Color(0.45, 0.5, 0.42), "detalhe": Color(0.97, 0.8, 0.25),
			"tipo_manga": 0, "tipo_calca": 1, "estampa_camisa": 0, "estampa_calca": 0, "acessorios": ["boia_patinho", "touca", "protetor_nariz"], "corpo": "masculino"},
		{"camisa": Color(0.3, 0.45, 0.62), "calca": Color(0.3, 0.45, 0.62), "tenis": Color(0.95, 0.75, 0.2), "detalhe": Color(0.94, 0.9, 0.8),
			"tipo_manga": 1, "tipo_calca": 1, "estampa_camisa": 1, "estampa_calca": 0, "acessorios": ["snorkel", "pe_de_pato"]},
		{"camisa": Color(0.93, 0.76, 0.32), "calca": Color(0.93, 0.76, 0.32), "tenis": Color(0.4, 0.7, 0.75), "detalhe": Color(0.92, 0.45, 0.36),
			"tipo_manga": 1, "tipo_calca": 1, "estampa_camisa": 1, "estampa_calca": 0, "acessorios": ["touca", "boia_patinho"], "corpo": "feminino"},
		{"camisa": Color(0.93, 0.9, 0.82), "calca": Color(0.2, 0.42, 0.46), "tenis": Color(0.9, 0.9, 0.88), "detalhe": Color(0.95, 0.5, 0.15),
			"tipo_manga": 2, "tipo_calca": 2, "estampa_camisa": 0, "estampa_calca": 0, "acessorios": ["colete_salva_vidas", "bone"]},
		{"camisa": Color(0.36, 0.8, 0.28), "calca": Color(0.36, 0.8, 0.28), "tenis": Color(0.92, 0.45, 0.36), "detalhe": Color(0.94, 0.92, 0.8),
			"tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 0, "estampa_calca": 0, "acessorios": ["cabeca_mascote"], "luvas": true},
	],
	"usina": [
		{"camisa": Color(0.95, 0.78, 0.1), "calca": Color(0.95, 0.78, 0.1), "tenis": Color(0.12, 0.12, 0.12), "detalhe": Color(0.2, 0.2, 0.2),
			"tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 0, "estampa_calca": 0, "acessorios": ["mascara_gas"], "luvas": true},
		{"camisa": Color(0.95, 0.5, 0.1), "calca": Color(0.2, 0.25, 0.35), "tenis": Color(0.3, 0.2, 0.12), "detalhe": Color(0.9, 0.9, 0.9),
			"tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 5, "estampa_calca": 0, "acessorios": ["capacete_obra"]},
		{"camisa": Color(0.9, 0.92, 0.9), "calca": Color(0.25, 0.25, 0.3), "tenis": Color(0.1, 0.1, 0.1), "detalhe": Color(0.3, 0.6, 0.9),
			"tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 4, "estampa_calca": 0, "acessorios": ["oculos"]},
	],
	"marco_zero": [
		{"camisa": Color(0.55, 0.45, 0.2), "calca": Color(0.5, 0.42, 0.2), "tenis": Color(0.1, 0.1, 0.1), "detalhe": Color(0.9, 0.85, 0.3),
			"tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 5, "estampa_calca": 0, "acessorios": ["capacete_bombeiro"], "luvas": true},
		{"camisa": Color(0.3, 0.33, 0.22), "calca": Color(0.28, 0.3, 0.2), "tenis": Color(0.12, 0.1, 0.08), "detalhe": Color(0.2, 0.2, 0.15),
			"tipo_manga": 3, "tipo_calca": 2, "estampa_camisa": 0, "estampa_calca": 0, "acessorios": ["capacete_obra"]},
		{"camisa": Color(0.25, 0.22, 0.2), "calca": Color(0.2, 0.18, 0.17), "tenis": Color(0.1, 0.1, 0.1), "detalhe": Color(0.4, 0.1, 0.1),
			"tipo_manga": 1, "tipo_calca": 1, "estampa_camisa": 2, "estampa_calca": 1, "acessorios": []},
	],
}

static var _cache: Dictionary = {}
## Lugar da fase atual (id da fase); o GerenciadorDeInimigos atualiza ao montar a fase.
static var lugar := ""


## Aparência para um zumbi do tipo indicado. `variante` escolhe entre as variações (0..N-1).
static func gerar(dados: DadosDoInimigo, elite: bool, variante: int) -> Dictionary:
	var chave := "%s|%s|%d|%s" % [dados.id if dados else &"comum", elite, variante % VARIANTES_POR_TIPO, lugar]
	if _cache.has(chave):
		return _cache[chave]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(chave)
	var a := ModeloHumanoide.aparencia_padrao()
	var civil: Dictionary = CIVIS[rng.randi() % CIVIS.size()]
	a.merge(civil, true)
	a.erase("nome")
	a["corpo"] = civil.get("corpo", "feminino" if rng.randf() < 0.3 else "masculino")
	a["cabelo"] = CABELOS[rng.randi() % CABELOS.size()]
	a["cor_cabelo"] = CORES_CABELO[rng.randi() % CORES_CABELO.size()]
	a["barba"] = a["corpo"] == "masculino" and rng.randf() < 0.25
	a["pele"] = PELES[rng.randi() % PELES.size()]
	a["zumbi"] = 1.0
	a["rasgos"] = rng.randf_range(0.35, 0.8)
	a["sujeira"] = rng.randf_range(0.4, 0.9)
	a["semente"] = rng.randf_range(0.0, 100.0)
	a["olhos"] = Color(1.0, 0.95, 0.4)
	a["brilho_olhos"] = 0.8
	a["gosma"] = Color(0.45, 0.95, 0.2) if rng.randf() < 0.7 else Color(0.7, 0.3, 0.95)
	a["acessorios"] = (civil.get("acessorios", []) as Array).duplicate()
	var tipo := dados.comportamento if dados else DadosDoInimigo.Comportamento.COMUM
	var do_lugar: Array = FIGURINOS_DO_LUGAR.get(lugar, [])
	if not do_lugar.is_empty() and tipo == DadosDoInimigo.Comportamento.COMUM and rng.randf() < float(CHANCES_PROPRIAS.get(lugar, CHANCE_DO_LUGAR)):
		var figurino: Dictionary = do_lugar[rng.randi() % do_lugar.size()]
		a.merge(figurino, true)
		a["acessorios"] = (figurino.get("acessorios", []) as Array).duplicate()
		if figurino.has("corpo"):
			a["corpo"] = figurino["corpo"]
	if lugar == "marco_zero":
		a["sujeira"] = 1.0  # tudo coberto de fuligem
	match tipo:
		DadosDoInimigo.Comportamento.CORREDOR:
			a["tipo_manga"] = 1
			a["tipo_calca"] = 3 if a["corpo"] == "feminino" else 1
			a["estampa_calca"] = 3
			a["camisa"] = Color(0.85, 0.55, 0.1).lerp(Color(0.2, 0.6, 0.9), rng.randf())
			a["acessorios"] = []
			a["pele"] = Color(0.55, 0.5, 0.58)
		DadosDoInimigo.Comportamento.TANQUE:
			a["corpo"] = "masculino"
			a["camisa"] = Color(0.12, 0.14, 0.2)
			a["manga"] = Color(0.12, 0.14, 0.2)
			a["calca"] = Color(0.1, 0.11, 0.15)
			a["tipo_manga"] = 3
			a["luvas"] = true
			a["detalhe2"] = Color(0.08, 0.08, 0.08)
			a["altura_tenis"] = 0.32
			a["tenis"] = Color(0.08, 0.08, 0.08)
			a["acessorios"] = ["placas", "capacete_obra"] if rng.randf() < 0.3 else ["placas"]
			a["cabelo"] = "Hair_Buzzed"
		DadosDoInimigo.Comportamento.EXPLOSIVO:
			a["camisa"] = Color(0.95, 0.45, 0.1)
			a["calca"] = Color(0.95, 0.45, 0.1)
			a["tipo_manga"] = 2
			a["estampa_camisa"] = 0
			a["detalhe"] = Color(0.1, 0.1, 0.1)
			a["acessorios"] = ["explosivos"]
			a["gosma"] = Color(1.0, 0.55, 0.1)
		DadosDoInimigo.Comportamento.ATIRADOR:
			a["camisa"] = Color(0.6, 0.75, 0.85)
			a["calca"] = Color(0.6, 0.75, 0.85)
			a["tipo_manga"] = 2
			a["estampa_camisa"] = 0
			a["tipo_calca"] = 2
			a["tenis"] = Color(0.85, 0.85, 0.85)
			a["acessorios"] = ["garganta"]
			a["gosma"] = Color(0.55, 1.0, 0.2)
			a["brilho_olhos"] = 1.4
			a["olhos"] = Color(0.6, 1.0, 0.3)
		DadosDoInimigo.Comportamento.MUTANTE:
			a["tipo_manga"] = 0
			a["tipo_calca"] = 1
			a["estampa_calca"] = 1
			a["pele"] = Color(0.6, 0.45, 0.62)
			a["rasgos"] = 1.0
			a["acessorios"] = ["pustulas"]
			a["gosma"] = Color(0.75, 0.3, 1.0)
			a["cabelo"] = ""
	if elite:
		a["olhos"] = Color(1.0, 0.2, 0.15)
		a["brilho_olhos"] = 3.0
		a["detalhe"] = Color(0.9, 0.15, 0.1)
	_cache[chave] = a
	return a


## Prepara todas as variações de um tipo (malhas e materiais) no carregamento da fase.
static func preaquecer(dados: DadosDoInimigo) -> void:
	for v in VARIANTES_POR_TIPO:
		ModeloHumanoide.preaquecer(gerar(dados, false, v))
		ModeloHumanoide.preaquecer(gerar(dados, true, v))


## Clipe de caminhada de cada tipo.
static func clipe_andar(dados: DadosDoInimigo) -> StringName:
	match dados.comportamento if dados else DadosDoInimigo.Comportamento.COMUM:
		DadosDoInimigo.Comportamento.CORREDOR:
			return &"correr"
		DadosDoInimigo.Comportamento.MUTANTE:
			return &"agachado_andar"
		DadosDoInimigo.Comportamento.TANQUE:
			return &"andar_carregando"
	return &"zumbi_andar"
