class_name ProporcoesDoCorpo
extends RefCounted
## Proporções de um skatista, por dado (`aparencia.proporcoes`): cada osso ganha uma escala, e a origem do filho vai
## para onde a escala do pai a leva. O corpo inteiro continua desenhado nas medidas-padrão; quem converte para o corpo
## de verdade é isto aqui (vértices em CorpoGeometrico, repouso e pele em ModeloHumanoide). Os clipes só giram ossos,
## então continuam valendo. A sola fica sempre em y = 0.
##
## Chaves (1.0 = corpo padrão): ombro e quadril (largura), corpo (profundidade do tronco), tronco e pernas e bracos
## (comprimento), grossura_das_pernas, grossura_dos_bracos, maos, pes, cabeca. A altura geral é `aparencia.escala`.

const PADRAO := {"ombro": 1.0, "quadril": 1.0, "corpo": 1.0, "tronco": 1.0, "pernas": 1.0, "bracos": 1.0,
	"grossura_das_pernas": 1.0, "grossura_dos_bracos": 1.0, "maos": 1.0, "pes": 1.0, "cabeca": 1.0}

static var _cache := {}

## Origem de cada osso no corpo-padrão e no corpo de verdade, e a escala dele.
var antes := {}
var depois := {}
var escala := {}
var cabeca := 1.0
## Altura do quadril em relação ao corpo-padrão (os clipes e as poses fixas sobem e descem nesta medida).
var quadril := 1.0
var pele: Skin


## As proporções desta aparência, ou null se ela usa o corpo-padrão. `esq` ainda no repouso original.
static func de(aparencia: Dictionary, esq: Skeleton3D, pele_original: Skin) -> ProporcoesDoCorpo:
	var pedidas: Dictionary = aparencia.get("proporcoes", {})
	if pedidas.is_empty():
		return null
	var chave := (var_to_str(pedidas) + String(aparencia.get("corpo", ""))).hash()
	if not _cache.has(chave):
		var p := ProporcoesDoCorpo.new()
		p._calcular(PADRAO.merged(pedidas, true), esq, pele_original)
		_cache[chave] = p
	return _cache[chave]


func _calcular(q: Dictionary, esq: Skeleton3D, pele_original: Skin) -> void:
	cabeca = q["cabeca"]
	var repouso := {}
	for i in esq.get_bone_count():
		var nome := esq.get_bone_name(i)
		repouso[nome] = esq.get_bone_global_rest(i)
		antes[nome] = (repouso[nome] as Transform3D).origin
	for i in esq.get_bone_count():
		var nome := esq.get_bone_name(i)
		var pai := esq.get_bone_parent(i)
		var nome_do_pai := esq.get_bone_name(pai) if pai >= 0 else ""
		escala[nome] = _escala_do_osso(nome, nome_do_pai, q)
		depois[nome] = antes[nome] if nome_do_pai == "" else depois[nome_do_pai] + (escala[nome_do_pai] as Basis) * (antes[nome] - antes[nome_do_pai])
	# A sola volta para o chão.
	var sobe: float = float(q["pes"]) * (antes["foot_l"] as Vector3).y - (depois["foot_l"] as Vector3).y
	for i in esq.get_bone_count():
		if esq.get_bone_parent(i) >= 0:
			depois[esq.get_bone_name(i)] += Vector3(0, sobe, 0)
	quadril = (depois["pelvis"] as Vector3).y / (antes["pelvis"] as Vector3).y
	pele = pele_original.duplicate()
	for b in pele.get_bind_count():
		var nome := String(pele.get_bind_name(b))
		if nome == "" and pele.get_bind_bone(b) >= 0:
			nome = esq.get_bone_name(pele.get_bind_bone(b))
		if repouso.has(nome):
			var novo := Transform3D((repouso[nome] as Transform3D).basis, depois[nome])
			pele.set_bind_pose(b, novo.affine_inverse() * (repouso[nome] as Transform3D) * pele.get_bind_pose(b))


func _escala_do_osso(nome: String, pai: String, q: Dictionary) -> Basis:
	var osso := nome.trim_suffix("_l").trim_suffix("_r")
	match osso:
		"pelvis":
			return Basis.from_scale(Vector3(q["quadril"], q["tronco"], q["corpo"]))
		"spine_01":
			return Basis.from_scale(Vector3(lerpf(q["quadril"], q["ombro"], 0.35), q["tronco"], q["corpo"]))
		"spine_02":
			return Basis.from_scale(Vector3(lerpf(q["quadril"], q["ombro"], 0.7), q["tronco"], q["corpo"]))
		"spine_03", "clavicle":
			return Basis.from_scale(Vector3(q["ombro"], q["tronco"], q["corpo"]))
		"neck_01":
			return Basis.from_scale(Vector3(q["cabeca"], q["tronco"], q["cabeca"]))
		"Head":
			return Basis.from_scale(Vector3.ONE * float(q["cabeca"]))
		"upperarm", "lowerarm":
			return _ao_longo("upperarm", "hand", nome, q["bracos"], q["grossura_dos_bracos"])
		"hand":
			return Basis.from_scale(Vector3.ONE * float(q["maos"]))
		"thigh", "calf":
			return _ao_longo("", "", nome, q["pernas"], q["grossura_das_pernas"])
		"foot":
			return Basis.from_scale(Vector3.ONE * float(q["pes"]))
	return escala.get(pai, Basis.IDENTITY)


## Escala `comprido` ao longo do membro e `grosso` nas outras duas direções.
func _ao_longo(de_osso: String, ate_osso: String, nome: String, comprido: float, grosso: float) -> Basis:
	var eixo := Vector3.UP
	if de_osso != "":
		var lado := nome.right(2)
		eixo = ((antes[ate_osso + lado] as Vector3) - (antes[de_osso + lado] as Vector3)).normalized()
	var d := comprido - grosso
	return Basis(Vector3(grosso, 0, 0) + eixo * (d * eixo.x), Vector3(0, grosso, 0) + eixo * (d * eixo.y), Vector3(0, 0, grosso) + eixo * (d * eixo.z))


## Põe o esqueleto no repouso do corpo de verdade.
func vestir(esq: Skeleton3D) -> void:
	for i in esq.get_bone_count():
		var pai := esq.get_bone_parent(i)
		if pai < 0:
			continue
		var base_do_pai := esq.get_bone_global_rest(pai).basis
		var local := esq.get_bone_rest(i)
		local.origin = base_do_pai.inverse() * ((depois[esq.get_bone_name(i)] as Vector3) - (depois[esq.get_bone_name(pai)] as Vector3))
		esq.set_bone_rest(i, local)
	esq.reset_bone_poses()


## Um ponto do corpo-padrão (preso ao osso) no corpo de verdade.
func ponto(p: Vector3, osso: String) -> Vector3:
	return p if not depois.has(osso) else (depois[osso] as Vector3) + (escala[osso] as Basis) * (p - (antes[osso] as Vector3))


func misturado(p: Vector3, osso: String, osso2: String, peso2: float) -> Vector3:
	return ponto(p, osso) if osso2 == "" or peso2 <= 0.0 else ponto(p, osso).lerp(ponto(p, osso2), peso2)


## Peça dura (bag, amplificador, cinto): vai junto com o osso sem engordar nem esticar.
func ponto_rigido(p: Vector3, osso: String) -> Vector3:
	return p if not depois.has(osso) else (depois[osso] as Vector3) + p - (antes[osso] as Vector3)


## Leva as coordenadas do corpo-padrão para as do corpo de verdade num adereço preso ao osso. Só a cabeça escala, a não
## ser no que é `vestido`.
func do_anexo(osso: String, vestido := false) -> Transform3D:
	if not depois.has(osso):
		return Transform3D.IDENTITY
	var b := Basis.from_scale(Vector3.ONE * cabeca) if osso == "Head" else (escala[osso] as Basis if vestido else Basis.IDENTITY)
	return Transform3D(b, (depois[osso] as Vector3) - b * (antes[osso] as Vector3))
