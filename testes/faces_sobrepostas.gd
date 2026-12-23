class_name FacesSobrepostas
extends RefCounted
## Régua das paredes que piscam: acha faces no mesmo plano (menos de 2 mm), viradas para o mesmo lado, que se cruzam.
## Usada pelos testes e por ferramentas/qa/faces_sobrepostas.gd. Vale só o que alguém pode ver: face enterrada em
## coisa sólida e fundo de caixa encostado no chão ficam de fora.

const PLANO := 0.002
const CASA := 4.0
## Cruzamento menor que isto (m²) não se percebe.
const AREA_MINIMA := 0.004


## [id, índice da fase ou −1, id do bônus] das 11 pistas.
static func pistas() -> Array:
	var lista: Array = []
	for fase: DadosDaFase in BancoDeDados.fases():
		lista.append([String(fase.id), fase.indice, ""])
	for id: String in ["corrimao_sem_fim", "show_de_manobras", "trilho_energizado", "toboga_sem_fim", "revanche_do_rei"]:
		lista.append([id, -1, id])
	return lista


static func montar(lugar: Array, raiz: Node) -> ConstrutorDeCenario:
	Corrida.nova_corrida("bode")
	var cena := "res://cenas/pistas/pista_bonus.tscn"
	if lugar[1] >= 0:
		Corrida.indice_fase = lugar[1]
		Corrida.bonus_atual = ""
		cena = (BancoDeDados.fases()[lugar[1]] as DadosDaFase).cena_pista
	else:
		Corrida.bonus_atual = lugar[2]
	var pista := (load(cena) as PackedScene).instantiate() as ConstrutorDeCenario
	raiz.add_child(pista)
	Corrida.bonus_atual = ""
	return pista


## [nome, função que cria o nó] dos cenários e objetos feitos só para as cutscenes.
static func lugares_de_cutscene() -> Array:
	var lista: Array = []
	for c: GDScript in [CenarioCano, CenarioFabrica, CenarioPassarela, CenarioRua, CenarioTelhados]:
		lista.append([c.get_global_name(), func() -> Node3D:
			var no: CenarioDeCutscene = c.new()
			no.construir()
			return no])
	for f: String in ["maquina_de_glub", "caixote", "caixa_com_endereco", "copo", "bandeja", "caixa_de_pizza", "guitarra", "alavanca", "lata_esmagada", "caixa_de_som", "barreira", "moto"]:
		lista.append(["objeto " + f, Callable(PecasDeCena, f)])
	lista.append(["objeto caminhao", PecasDeCena.caminhao.bind(false)])
	lista.append(["objeto corrimao", PecasDeCena.corrimao.bind(6.0, 0.6)])
	lista.append(["objeto papel", PecasDeCena.papel.bind("GLUB")])
	lista.append(["objeto carro", PecasDeCena.carro.bind(Color.RED)])
	return lista


## Liga ou desliga a anotação de quem criou cada face (lenta: só para a ferramenta).
static func rastrear(ligado: bool) -> void:
	MalhaLowPoly.rastreando = ligado
	MalhaLowPoly.rastro.clear()


## Lista de {"ponto", "normal", "area", "origem_a", "origem_b"}.
static func procurar(no: Node3D) -> Array:
	var planos: Dictionary = {}
	for m: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
		# Gente e o shape do segredo (que gira) ficam de fora: a régua é do cenário.
		if m.is_visible_in_tree() and m.mesh is ArrayMesh and not _dono(m).begins_with("modelo_humanoide") and not _dono(m).begins_with("segredo_de_shape"):
			_juntar(m, planos)
	# Objeto repetido: confere a malha uma vez, no primeiro lugar em que ela aparece.
	for mm: MultiMeshInstance3D in no.find_children("Tema_*", "MultiMeshInstance3D", true, false):
		var amostra := MeshInstance3D.new()
		amostra.name = mm.name
		amostra.mesh = mm.multimesh.mesh
		mm.add_child(amostra)
		amostra.transform = mm.get_meta("primeiro")
		_juntar(amostra, planos)
	var espaco := no.get_world_3d().direct_space_state if no.is_inside_tree() else null
	var achadas: Array = []
	for chave: Vector4i in planos:
		var lista: Array = planos[chave]
		var vizinha: Array = planos.get(chave + Vector4i(0, 0, 0, 1), [])
		if lista.size() + vizinha.size() > 1:
			_cruzar(lista, vizinha, espaco, achadas)
	return achadas


static func _juntar(m: MeshInstance3D, planos: Dictionary) -> void:
	var t := m.global_transform
	for s in m.mesh.get_surface_count():
		if (m.mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var listas := m.mesh.surface_get_arrays(s)
		var v: PackedVector3Array = t * (listas[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var indices = listas[Mesh.ARRAY_INDEX]
		var total: int = indices.size() if indices != null and not indices.is_empty() else v.size()
		for i in range(0, total - 2, 3):
			var a := v[i] if total == v.size() and (indices == null or indices.is_empty()) else v[indices[i]]
			var b := v[i + 1] if total == v.size() and (indices == null or indices.is_empty()) else v[indices[i + 1]]
			var c := v[i + 2] if total == v.size() and (indices == null or indices.is_empty()) else v[indices[i + 2]]
			# Frente = ordem horária.
			var n := (c - a).cross(b - a)
			if n.length() < 0.002:
				continue
			n = n.normalized()
			if n.y < -0.9 and a.y < 0.2:
				continue
			var d := n.dot(a)
			var chave := Vector4i(roundi(n.x * 200.0), roundi(n.y * 200.0), roundi(n.z * 200.0), floori(d / PLANO))
			if not planos.has(chave):
				planos[chave] = []
			planos[chave].append([a, b, c, n, d, m])


static func _cruzar(lista: Array, vizinha: Array, espaco: PhysicsDirectSpaceState3D, achadas: Array) -> void:
	var n: Vector3 = lista[0][3]
	var u := (Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).cross(n).normalized()
	var w := n.cross(u)
	var grade: Dictionary = {}
	var chatos: Array = []
	for i in lista.size() + vizinha.size():
		var t: Array = lista[i] if i < lista.size() else vizinha[i - lista.size()]
		var p := PackedVector2Array()
		for k in 3:
			p.append(Vector2(u.dot(t[k]), w.dot(t[k])))
		if Geometry2D.is_polygon_clockwise(p):
			p.reverse()
		var r := Rect2(p[0], Vector2.ZERO).expand(p[1]).expand(p[2])
		chatos.append([p, r, t])
		var vistos: Dictionary = {}
		for x in range(floori(r.position.x / CASA), floori(r.end.x / CASA) + 1):
			for y in range(floori(r.position.y / CASA), floori(r.end.y / CASA) + 1):
				var casa := Vector2i(x, y)
				if not grade.has(casa):
					grade[casa] = PackedInt32Array()
				for j: int in grade[casa]:
					if vistos.has(j):
						continue
					vistos[j] = true
					if i >= lista.size() and j >= lista.size():
						continue
					var corte := r.intersection(chatos[j][1])
					if corte.size.x * corte.size.y < AREA_MINIMA or absf(float(chatos[j][2][4]) - float(t[4])) > PLANO:
						continue
					_conferir(p, chatos[j][0], t, chatos[j][2], u, w, espaco, achadas)
				grade[casa].append(i)


static func _conferir(p: PackedVector2Array, q: PackedVector2Array, tp: Array, tq: Array, u: Vector3, w: Vector3,
		espaco: PhysicsDirectSpaceState3D, achadas: Array) -> void:
	for pedaco: PackedVector2Array in Geometry2D.intersect_polygons(p, q):
		var area := 0.0
		var meio := Vector2.ZERO
		for k in pedaco.size():
			area += pedaco[k].cross(pedaco[(k + 1) % pedaco.size()]) * 0.5
			meio += pedaco[k] / pedaco.size()
		if absf(area) < AREA_MINIMA:
			continue
		var n: Vector3 = tp[3]
		var ponto := u * meio.x + w * meio.y + n * float(tp[4])
		if espaco:
			var consulta := PhysicsPointQueryParameters3D.new()
			consulta.position = ponto + n * 0.03
			consulta.collision_mask = Constantes.CAMADA_MUNDO
			if not espaco.intersect_point(consulta, 1).is_empty():
				continue
		achadas.append({"ponto": ponto, "normal": n, "area": absf(area), "origem_a": _origem(tp), "origem_b": _origem(tq)})


static func _origem(t: Array) -> String:
	return MalhaLowPoly.rastro.get(MalhaLowPoly.chave_do_rastro(t[0], t[1], t[2]), _dono(t[5]))


## Malha de um nó montado fora do construtor: o nome dele e o roteiro do pai.
static func _dono(m: Node) -> String:
	var no := m
	while no and no.get_script() == null:
		no = no.get_parent()
	var nome := (no.get_script() as Script).resource_path.get_file() if no else ""
	return "%s/%s" % [nome, String(m.name).rstrip("0123456789@")]
