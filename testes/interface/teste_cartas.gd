extends CasoDeTeste
## Cartas de melhoria: nenhum texto vaza, a raridade é um material, a ordem de entrada e as fichas.

const LETRA_MINIMA := 10


func _na_arvore(no: Node) -> void:
	(Engine.get_main_loop() as SceneTree).root.get_node("Configuracoes").add_child(no)


func _todas() -> Array:
	var sistema := SistemaDeMelhorias.new()
	var lista: Array = BancoDeDados.melhorias().duplicate()
	lista.append_array(sistema._alternativas())
	sistema.free()
	return lista


## O teste do vazamento: todas as cartas, em todos os níveis, letra por letra dentro do lugar dela.
func teste_nenhum_texto_vaza() -> void:
	var quadro := Rect2(Vector2.ZERO, CartaDeMelhoria.TAMANHO).grow(-16.0)
	for m: DadosDaMelhoria in _todas():
		for nivel in m.nivel_maximo:
			var onde := "%s nível %d" % [m.id, nivel + 1]
			var carta := CartaDeMelhoria.criar(m, nivel % 4, nivel)
			_na_arvore(carta)
			verificar(carta.textos.size() >= 4, "%s: carta sem texto" % onde)
			for par: Array in carta.textos:
				var r: Label = par[0]
				var lugar: Rect2 = par[1]
				verificar(r.get_meta("coube"), "%s: \"%s\" não coube" % [onde, r.text])
				verificar(quadro.encloses(lugar), "%s: o espaço de \"%s\" sai da carta" % [onde, r.text])
				verificar(r.size.is_equal_approx(lugar.size), "%s: \"%s\" empurrou o próprio espaço (%s > %s)" % [onde, r.text, r.size, lugar.size])
				verificar_igual(r.get_visible_line_count(), r.get_line_count(), "%s: \"%s\" cortado" % [onde, r.text])
				verificar(r.get_theme_font_size("font_size") >= LETRA_MINIMA, "%s: \"%s\" ilegível" % [onde, r.text])
				verificar(not RegEx.create_from_string("\\d\\.\\d").search(r.text), "%s: número com ponto em \"%s\"" % [onde, r.text])
			for i in carta.textos.size():
				for j in range(i + 1, carta.textos.size()):
					verificar(not (carta.textos[i][1] as Rect2).intersects(carta.textos[j][1]), "%s: textos sobrepostos" % onde)
			carta.free()


func teste_frases_e_marcos_dentro_do_limite() -> void:
	for m: DadosDaMelhoria in _todas():
		verificar(m.frase != "" and m.frase.length() <= CartaDeMelhoria.LIMITE_DA_FRASE, "%s: frase com %d letras" % [m.id, m.frase.length()])
		for marco in m.marcos:
			verificar(String(marco["texto"]).length() <= CartaDeMelhoria.LIMITE_DA_FRASE, "%s: marco com %d letras" % [m.id, String(marco["texto"]).length()])


func teste_marco_troca_a_frase_e_ganha_selo() -> void:
	var m := BancoDeDados.melhoria(&"lixa_afiada")
	for nivel in m.nivel_maximo:
		var carta := CartaDeMelhoria.criar(m, 0, nivel)
		_na_arvore(carta)
		var marco := m.marco_do_nivel(nivel + 1)
		var frase := carta.find_child("Frase", true, false) as Label
		verificar_igual(carta.find_child("Muda", true, false) != null, not marco.is_empty(), "Selo MUDA no nível %d" % (nivel + 1))
		verificar_igual(frase.text, marco.get("texto", m.frase), "Frase do nível %d" % (nivel + 1))
		carta.free()


func teste_quatro_raridades_quatro_materiais() -> void:
	var pecas := {}
	var cores := {}
	for tipo in CartaDeMelhoria.Tipo.size():
		pecas[CartaDeMelhoria.PECAS[tipo]] = true
		cores[CartaDeMelhoria.COR_DO_NOME_DA_RARIDADE[tipo]] = true
		var malha := Sucata3D.montar(CartaDeMelhoria.PECAS[tipo], CartaDeMelhoria.TAMANHO / Sucata3D.PIXEL, 1)
		var caixa := malha.get_aabb()
		verificar(malha.get_surface_count() == 1 and caixa.size.x >= 130.0 and caixa.size.x < 150.0 and caixa.size.y < 215.0, "Peça %d fora do tamanho (%s)" % [tipo, caixa.size])
	verificar_igual(pecas.size(), 4, "Cada raridade tem a sua peça")
	verificar_igual(cores.size(), 4, "Cada raridade tem a sua cor")
	for m: DadosDaMelhoria in BancoDeDados.melhorias():
		verificar_igual(CartaDeMelhoria.tipo_da(m) == CartaDeMelhoria.Tipo.FUSAO, not m.evolucao_de.is_empty(), "%s: fusão é quem tem evolucao_de" % m.id)


func teste_ordem_de_entrada() -> void:
	var opcoes := [BancoDeDados.melhoria(&"giro_mortal"), BancoDeDados.melhoria(&"fusao_nuvem_quimica"), BancoDeDados.melhoria(&"lixa_afiada"), BancoDeDados.melhoria(&"nitro_punk")]
	verificar_igual(TelaDeMelhorias.ordem_de_entrada(opcoes), [2, 3, 0, 1] as Array[int], "Da mais comum para a mais rara")
	var total: float = 0.03 + 3.0 * TelaDeMelhorias.PASSO_DA_ENTRADA + CartaDeMelhoria.ENTRADA.max()
	verificar(total < 1.0, "A entrada inteira leva menos de 1 s (%.2f)" % total)


## As fichas repetem os números da descrição da habilidade: se uma conta mudar, as duas mudam.
func teste_fichas_batem_com_a_descricao() -> void:
	var numero := RegEx.create_from_string("\\d+(,\\d+)?")
	for m: DadosDaMelhoria in BancoDeDados.melhorias():
		for nivel in range(1, m.nivel_maximo + 1):
			var fichas := FichasDeMelhoria.de(m, nivel)
			verificar(not fichas.is_empty() and fichas.size() <= FichasDeMelhoria.MAXIMO, "%s nível %d: %d fichas" % [m.id, nivel, fichas.size()])
			if m.habilidade == "" or m.eh_evolucao() or not m.efeitos.is_empty():
				continue
			var texto := HabilidadesEspeciais.descrever(m.habilidade, nivel)
			for f in fichas:
				var valor := numero.search(f[1]).get_string()
				verificar(RegEx.create_from_string("(^|[^\\d,])" + valor.trim_suffix(",0") + "(,0)?([^\\d]|$)").search(texto) != null,
					"%s nível %d: ficha %s não está em \"%s\"" % [m.id, nivel, f[1], texto])
