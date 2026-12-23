class_name FuncoesAuxiliares
## Funções utilitárias puras (sem estado) usadas por vários sistemas.

## Formata segundos como "MM:SS".
static func formatar_tempo(segundos: float) -> String:
	var total := int(max(segundos, 0.0))
	return "%02d:%02d" % [total / 60, total % 60]


## Formata números inteiros com separador de milhar brasileiro ("1.234.567").
static func formatar_numero(valor: int) -> String:
	var negativo := valor < 0
	var texto := str(abs(valor))
	var resultado := ""
	var contador := 0
	for i in range(texto.length() - 1, -1, -1):
		resultado = texto[i] + resultado
		contador += 1
		if contador % 3 == 0 and i > 0:
			resultado = "." + resultado
	return ("-" if negativo else "") + resultado


## Distância ignorando o eixo Y.
static func distancia_horizontal(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func distancia_horizontal_quadrada(a: Vector3, b: Vector3) -> float:
	var dx := a.x - b.x
	var dz := a.z - b.z
	return dx * dx + dz * dz


## Remove o componente vertical de um vetor.
static func achatar(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


## Converte um ângulo de rumo (yaw) em vetor de direção no plano XZ.
static func direcao_do_rumo(rumo: float) -> Vector3:
	return Vector3(sin(rumo), 0.0, cos(rumo))


## Converte um vetor de direção no plano XZ em ângulo de rumo.
static func rumo_da_direcao(direcao: Vector3) -> float:
	return atan2(direcao.x, direcao.z)


## Diferença angular normalizada em [-PI, PI].
static func diferenca_angular(de: float, para: float) -> float:
	return wrapf(para - de, -PI, PI)


## Aproxima um ângulo de outro com velocidade máxima (rad/s).
static func aproximar_angulo(atual: float, alvo: float, passo: float) -> float:
	var diferenca := diferenca_angular(atual, alvo)
	if abs(diferenca) <= passo:
		return alvo
	return atual + sign(diferenca) * passo


## Suavização exponencial independente de taxa de quadros.
static func suavizar(atual, alvo, velocidade: float, delta: float):
	return lerp(atual, alvo, 1.0 - exp(-velocidade * delta))


## Escolha aleatória ponderada. Recebe um Dictionary {item: peso}.
static func escolher_ponderado(pesos: Dictionary, rng: RandomNumberGenerator = null):
	var total := 0.0
	for chave in pesos:
		total += max(float(pesos[chave]), 0.0)
	if total <= 0.0:
		return null
	var sorteio := (rng.randf() if rng else randf()) * total
	for chave in pesos:
		sorteio -= max(float(pesos[chave]), 0.0)
		if sorteio <= 0.0:
			return chave
	return pesos.keys().back()


## Ponto aleatório em um anel horizontal ao redor de um centro.
static func ponto_em_anel(centro: Vector3, raio_min: float, raio_max: float) -> Vector3:
	var angulo := randf() * TAU
	var raio := randf_range(raio_min, raio_max)
	return centro + Vector3(cos(angulo) * raio, 0.0, sin(angulo) * raio)


## Converte uma sequência de tokens de manobra em texto legível ("↓ ← FLIP").
static func sequencia_para_texto(sequencia: PackedStringArray) -> String:
	var partes: PackedStringArray = []
	for token in sequencia:
		partes.append(Constantes.SIMBOLOS_TOKENS.get(token, token))
	return " ".join(partes)


## Nome de uma classe de manobra.
static func nome_da_classe(classe: int) -> String:
	return Constantes.NOMES_CLASSES[clampi(classe, 0, 6)]


static func cor_da_classe(classe: int) -> Color:
	return Constantes.CORES_CLASSES[clampi(classe, 0, 6)]


## Cor da classe para luz, onda e texto sobre fundo escuro (a Maldita é quase preta: usa o brilho verde).
static func cor_viva_da_classe(classe: int) -> Color:
	return Constantes.COR_BRILHO_MALDITO if classe >= 6 else cor_da_classe(classe)


## Formata o valor de um atributo para exibição ("+12%", "+20", "+0,4 s").
static func formatar_atributo(chave: String, valor: float) -> String:
	var sinal := "+" if valor >= 0.0 else "-"
	var absoluto: float = abs(valor)
	if chave in Constantes.ATRIBUTOS_PERCENTUAIS:
		return "%s%s%%" % [sinal, _decimal(absoluto * 100.0)]
	if chave in ["janela_combo", "estabilidade"]:
		return "%s%s s" % [sinal, _decimal(absoluto)]
	return "%s%s" % [sinal, _decimal(absoluto)]


static func _decimal(valor: float) -> String:
	if is_equal_approx(valor, round(valor)):
		return str(int(round(valor)))
	return numero_com_virgula(valor)


## Número do jeito brasileiro (2,5). Toda ficha e descrição com casa decimal passa por aqui.
static func numero_com_virgula(valor: float, casas := 1) -> String:
	return String.num(valor, casas).pad_decimals(casas).replace(".", ",")


## Interpolação esférica segura entre direções: com vetores quase paralelos o slerp do motor
## gera um eixo de rotação impreciso, então usamos interpolação linear normalizada.
static func slerp_seguro(de: Vector3, para: Vector3, peso: float) -> Vector3:
	if de.length_squared() < 0.000001 or para.length_squared() < 0.000001:
		return para.normalized() if para.length_squared() > 0.000001 else de
	if de.normalized().dot(para.normalized()) > 0.9995:
		return de.lerp(para, peso).normalized()
	return de.slerp(para, peso)


## Lista de arquivos .tres de uma pasta (compatível com exportação, que gera .remap).
static func listar_recursos(pasta: String) -> PackedStringArray:
	var arquivos: PackedStringArray = []
	var dir := DirAccess.open(pasta)
	if dir == null:
		push_error("Pasta de dados não encontrada: %s" % pasta)
		return arquivos
	dir.list_dir_begin()
	var nome := dir.get_next()
	while nome != "":
		if not dir.current_is_dir():
			var limpo := nome.trim_suffix(".remap")
			if limpo.ends_with(".tres") or limpo.ends_with(".res"):
				arquivos.append(pasta.path_join(limpo))
		nome = dir.get_next()
	dir.list_dir_end()
	arquivos.sort()
	return arquivos


## O projeto foi aberto por uma ferramenta de QA ou pelos testes (Godot com "-s script" ou com uma cena na linha
## de comando)? Aí nada é gravado na pasta do jogador, desde o primeiro quadro. Quem usa uma pasta temporária
## e precisa gravar de verdade define GRAVAR_NA_PASTA_TEMPORARIA=1. No jogo exportado é sempre falso.
static func aberto_por_ferramenta() -> bool:
	if not OS.has_feature("editor") or OS.has_environment("GRAVAR_NA_PASTA_TEMPORARIA"):
		return false
	for argumento in OS.get_cmdline_args():
		if argumento in ["-s", "--script"] or argumento.ends_with(".tscn") or argumento.ends_with(".gd"):
			return true
	return false
