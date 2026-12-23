class_name Pixo
## Tinta de spray na parede: um Decal (projeção que pinta por cima do que está embaixo) com a textura
## que ferramentas/gerar_pixos.py pintou. O tijolo, a sombra e a luz do lugar aparecem através da tinta.
## O Decal só pinta quem está na CAMADA (o cenário fixo): gente, zumbi e coisa que se mexe nunca saem pichados.

const PASTA := "res://recursos/pixos/"
## Camada de desenho (bit) do que aceita tinta.
const CAMADA := 1 << 10
## Altura da letra em pontos da imagem (a mesma tabela de gerar_pixos.py).
const ALTURA_DA_LETRA := {"pixo": 96.0, "tag": 170.0, "turma": 96.0, "bomb": 150.0, "chao": 52.0, "vez": 52.0, "nome": 96.0, "tinta": 96.0}
const TURMAS := ["insones", "laje_fria", "mao_suja", "resto_de_nada"]
const PRETO := Color(0.05, 0.045, 0.055)
const VERMELHO := Color(0.72, 0.07, 0.08)
const BRANCO := Color(0.93, 0.92, 0.88)
const PRATA := Color(0.66, 0.68, 0.72)
## Quanto a projeção entra e sai da parede (metros).
const FUNDURA := 0.36


## "NÃO PARE DE REMAR" -> "nao_pare_de_remar" (igual ao gerador).
static func apelido(texto: String) -> String:
	var s := texto.to_lower()
	for par: Array in [["á", "a"], ["à", "a"], ["â", "a"], ["ã", "a"], ["é", "e"], ["ê", "e"], ["í", "i"], ["ó", "o"], ["ô", "o"], ["õ", "o"], ["ú", "u"], ["ü", "u"], ["ç", "c"]]:
		s = s.replace(par[0], par[1])
	var saida := ""
	for i in s.length():
		var c := s[i]
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			saida += c
		elif not saida.ends_with("_") and saida != "":
			saida += "_"
	return saida.trim_suffix("_")


static func existe(estilo: String, id: String) -> bool:
	return ResourceLoader.exists("%s%s_%s.png" % [PASTA, estilo, id])


static func textura(estilo: String, id: String) -> Texture2D:
	var caminho := "%s%s_%s.png" % [PASTA, estilo, id]
	if not ResourceLoader.exists(caminho):
		push_warning("Falta pintar %s (rode ferramentas/gerar_pixos.py)" % caminho)
		return null
	return load(caminho) as Texture2D


## Largura e altura em metros para a letra ficar com `letra` metros.
static func medida(estilo: String, id: String, letra: float) -> Vector2:
	var t := textura(estilo, id)
	return t.get_size() * letra / float(ALTURA_DA_LETRA[estilo]) if t else Vector2.ZERO


## Base de quem está pintado numa parede virada para `rotacao_y` (graus), com a letra de pé e um giro.
static func base_da_parede(rotacao_y: float, giro := 0.0) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(rotacao_y)) * Basis(Vector3.BACK, deg_to_rad(giro)) * Basis(Vector3.RIGHT, PI * 0.5)


## Um pixo pronto para entrar na cena. `forca` = quanto a tinta cobre (0,3 = velho, desbotado).
static func criar(estilo: String, id: String, letra: float, cor := Color.WHITE, forca := 1.0, fundura := FUNDURA) -> Decal:
	var d := Decal.new()
	d.name = "Pixo_%s_%s" % [estilo, id]
	d.texture_albedo = textura(estilo, id)
	var m := medida(estilo, id, letra)
	d.size = Vector3(maxf(m.x, 0.1), fundura, maxf(m.y, 0.1))
	d.modulate = Color(cor, forca)
	d.cull_mask = CAMADA
	d.normal_fade = 0.55
	d.upper_fade = 0.01
	d.lower_fade = 0.01
	d.distance_fade_enabled = true
	d.distance_fade_begin = 58.0
	d.distance_fade_length = 14.0
	d.set_meta("estilo", estilo)
	d.set_meta("id", id)
	return d


## Deixa a malha aceitar tinta.
static func aceitar(malha: GeometryInstance3D) -> void:
	malha.layers |= CAMADA


## Tamanho de letra que faz o pixo caber em `area` (metros), sem passar de `desejada`.
static func letra_que_cabe(estilo: String, id: String, desejada: float, area: Vector2) -> float:
	var m := medida(estilo, id, 1.0)
	return minf(desejada, minf(area.x / maxf(m.x, 0.01), area.y / maxf(m.y, 0.01)))
