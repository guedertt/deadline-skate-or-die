extends CasoDeTeste
## Cada skatista é reconhecido só pela sombra, e tudo que é preso ao corpo cabe em todos os corpos (6.3).

var _modelos := {}


func _modelo(dados: DadosDoPersonagem) -> ModeloHumanoide:
	var m := ModeloHumanoide.criar(dados.aparencia_completa())
	raiz.add_child(m)
	return m


## Caixa do corpo em repouso, já na escala de quem é.
func _caixa(m: ModeloHumanoide) -> AABB:
	var c := (m.malhas[0] as MeshInstance3D).mesh.get_aabb()
	return AABB(c.position * m.scale.y, c.size * m.scale.y)


func teste_sola_no_chao_em_todos_os_corpos() -> void:
	for dados: DadosDoPersonagem in BancoDeDados.personagens():
		var m := _modelo(dados)
		verificar_proximo(_caixa(m).position.y, 0.0, 0.03, "%s não pisa no chão" % dados.id)
		# O repouso do esqueleto e a pele batem: no repouso, cada osso leva o vértice para onde ele foi desenhado.
		var pele := (m.malhas[0] as MeshInstance3D).skin
		for b in pele.get_bind_count():
			var osso := m.esqueleto.find_bone(pele.get_bind_name(b)) if pele.get_bind_name(b) != &"" else pele.get_bind_bone(b)
			var t := m.esqueleto.get_bone_global_rest(osso) * pele.get_bind_pose(b)
			verificar(t.origin.length() < 0.002, "%s: a pele do osso %d saiu do lugar (%s)" % [dados.id, osso, t.origin])
		m.free()


## Largura e altura da sombra, de frente e de lado, em faixas: nenhum par é parecido.
func teste_silhuetas_diferentes() -> void:
	var sombras := {}
	for dados: DadosDoPersonagem in BancoDeDados.personagens():
		var m := _modelo(dados)
		var malha := (m.malhas[0] as MeshInstance3D).mesh
		var faixas: Array[float] = []
		faixas.resize(24)
		faixas.fill(0.0)
		var ossos_do_braco := []
		for i in m.esqueleto.get_bone_count():
			if m.esqueleto.get_bone_name(i).begins_with("upperarm") or m.esqueleto.get_bone_name(i).begins_with("lowerarm") or m.esqueleto.get_bone_name(i).begins_with("hand"):
				ossos_do_braco.append(i)
		var vertices: PackedVector3Array = malha.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in vertices:
			var p := v * m.scale.y
			var k := clampi(int(p.y / 0.2), 0, 11)
			if absf(p.x) < 0.42:  # sem os braços em T
				faixas[k] = maxf(faixas[k], absf(p.x))
			faixas[12 + k] = maxf(faixas[12 + k], absf(p.z))
		sombras[dados.id] = faixas
		m.free()
	var ids := sombras.keys()
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			var soma := 0.0
			for k in 24:
				soma += absf(sombras[ids[i]][k] - sombras[ids[j]][k])
			verificar(soma > 0.75, "A sombra de %s e a de %s são parecidas (%.2f)" % [ids[i], ids[j], soma])


func teste_proporcoes_do_pedido() -> void:
	var topo := {}
	var ombro := {}
	for id: String in ["bode", "rata", "tijolo", "corre", "marrom", "fominha"]:
		var m := _modelo(BancoDeDados.personagem(StringName(id)))
		topo[id] = m.posicao_real("Head").y * m.scale.y
		ombro[id] = m.posicao_real("upperarm_l").x * m.scale.x
		_modelos[id] = m
	for id: String in ["bode", "tijolo", "corre", "marrom"]:
		verificar(topo["rata"] < topo[id] - 0.12, "A Rata é a menor dos adultos (contra %s)" % id)
	for id: String in ["bode", "rata", "tijolo", "marrom"]:
		verificar(topo["corre"] > topo[id] + 0.05, "O Corre é o mais comprido (contra %s)" % id)
	for id: String in ["bode", "rata", "corre", "marrom"]:
		verificar(ombro["tijolo"] > ombro[id] * 1.3, "O Tijolo tem o ombro muito mais largo (contra %s)" % id)
	for id: String in ["bode", "rata", "tijolo", "corre", "marrom"]:
		var outro := _modelos[id] as ModeloHumanoide
		var ele := _modelos["fominha"] as ModeloHumanoide
		verificar(topo["fominha"] < topo[id] - 0.1, "O Fominha é o menor de todos (contra %s)" % id)
		verificar(ele.cabeca.size.x * ele.scale.x > outro.cabeca.size.x * outro.scale.x, "E tem a maior cabeça (contra %s)" % id)
	verificar((_modelos["bode"] as ModeloHumanoide).proporcoes == null, "O Bode não muda")
	var bag := TralhaDosSkatistas.BAG
	verificar(bag.x > ombro["corre"] * 2.0 and bag.y > 0.55, "A bag do Corre é maior que o tronco dele")
	for id: String in _modelos:
		(_modelos[id] as Node).free()


func teste_melhorias_em_todos_os_corpos() -> void:
	var antes := Corrida.melhorias.duplicate()
	for dados: DadosDoPersonagem in BancoDeDados.personagens():
		var m := _modelo(dados)
		var no_skate := Node3D.new()
		m.add_child(no_skate)
		var shape := ConstrutorDeSkate.construir(ConstrutorDeSkate.pecas_equipadas())
		m.add_child(shape)
		var pecas := PecasDasMelhorias.new(m, no_skate, shape)
		var com_peca := 0
		for melhoria: DadosDaMelhoria in BancoDeDados.melhorias():
			for n: int in [1, melhoria.nivel_maximo]:
				for peca in pecas.construir(String(melhoria.id), n):
					var malha := peca as MeshInstance3D
					if malha == null or malha.mesh == null or not m.is_ancestor_of(malha) or no_skate.is_ancestor_of(malha):
						continue
					com_peca += 1
					var meio := malha.global_transform * malha.mesh.get_aabb().get_center()
					verificar(meio.is_finite() and meio.y > -0.3 and meio.y < 3.2 and Vector2(meio.x, meio.z).length() < 1.7,
						"%s nível %d fora do corpo de %s (%s)" % [melhoria.id, n, dados.id, meio])
		verificar(com_peca > 30, "%s ficou sem as peças das melhorias (%d)" % [dados.id, com_peca])
		m.free()
	Corrida.melhorias = antes


func teste_a_bag_abre_e_fecha() -> void:
	var m := _modelo(BancoDeDados.personagem(&"corre"))
	verificar(m.tampa_da_bag != null, "O Corre tem a tampa da bag")
	m.tampa_da_bag.abrir(0.3)
	for i in 10:
		m.tampa_da_bag._process(0.02)
	verificar(m.tampa_da_bag.aberta(), "A bag abre num estalo")
	for i in 60:
		m.tampa_da_bag._process(0.02)
	verificar(not m.tampa_da_bag.aberta(), "E fecha depois")
	m.free()
	var bode := _modelo(BancoDeDados.personagem(&"bode"))
	verificar(bode.tampa_da_bag == null, "Só ele tem bag")
	bode.free()


## Quem é a Marrom, sem fantasia e sem piada.
func teste_ficha_da_marrom() -> void:
	var marrom := BancoDeDados.personagem(&"marrom")
	verificar_igual(marrom.frase, "Indígena, punk e barulhenta. Resolve no braço e pede bis.", "Texto da ficha")
	var texto := (marrom.frase + marrom.descricao).to_lower()
	for palavra: String in ["tribo", "cocar", "pena ", "arco", "espírito", "ancestral", "guerreira"]:
		verificar(not texto.contains(palavra), "A ficha da Marrom não usa '%s'" % palavra)
	verificar("amplificador" in marrom.aparencia["acessorios"], "Ela leva o amplificador nas costas")


## Trocar de aba na Garagem com uma foto no meio: a que está sendo tirada termina, o resto sai da fila.
func teste_fila_de_fotos_esvazia_no_meio() -> void:
	var foto := FotoDaPeca.new()
	for i in 4:
		foto._fila.append({"id": "peca_%d" % i})
	foto._esperando = 1
	foto.esvaziar()
	verificar_igual(foto._fila.size(), 1, "A foto em curso fica")
	foto._esperando = 0
	foto.esvaziar()
	verificar(foto._fila.is_empty(), "Sem foto em curso, esvazia tudo")
	foto.free()
