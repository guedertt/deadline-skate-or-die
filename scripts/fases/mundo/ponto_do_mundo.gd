class_name PontoDoMundo
extends Node3D
## Base dos pontos de interesse do mapa: lançadores, destrutíveis, gaps, linhas de grind,
## máquina de refri, cofre, esconderijo, sobrevivente e sucateiro.
##
## Todos entram no grupo dos interativos. O mini planeta do HUD marca um pino para cada um
## que `aparece_no_mapa()`, na cor de `cor_no_mapa()`. Os que usam a tecla de interagir
## respondem a pode_interagir(), texto_interacao() e interagir().
## Cada fase escolhe quais tipos e quantos aparecem (ConstrutorDeBairro.mundo).

## Cores dos pinos no mini mapa, por família de ponto.
const COR_LANCADOR := Color(0.3, 0.85, 1.0)
const COR_DESTRUTIVEL := Color(1.0, 0.5, 0.15)
const COR_GAP := Color(0.95, 0.95, 0.95)
const COR_LOJA := Color(1.0, 0.85, 0.2)
const COR_DESAFIO := Color(0.85, 0.4, 1.0)
const COR_AJUDA := Color(1.0, 0.3, 0.35)

static var _jogador_em_cache: Jogador


func _ready() -> void:
	add_to_group(Constantes.GRUPO_INTERATIVOS)


func pode_interagir() -> bool:
	return false


func texto_interacao() -> String:
	return ""


func interagir(_jogador: Jogador) -> void:
	pass


func aparece_no_mapa() -> bool:
	return true


func cor_no_mapa() -> Color:
	return COR_GAP


## O jogador da fase (com cache; nulo fora de uma fase).
func jogador() -> Jogador:
	if _jogador_em_cache == null or not is_instance_valid(_jogador_em_cache) or not _jogador_em_cache.is_inside_tree():
		_jogador_em_cache = get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador if is_inside_tree() else null
	return _jogador_em_cache


func distancia_ao_jogador() -> float:
	var j := jogador()
	return INF if j == null else global_position.distance_to(j.global_position)


## Pontos (com o número flutuando no mundo) e XP de recompensa.
func recompensar(pontos: int, xp: float, onde: Vector3 = Vector3.INF) -> void:
	var pontuacao := get_tree().get_first_node_in_group(Constantes.GRUPO_PONTUACAO) as SistemaDePontuacao
	if pontuacao and pontos > 0:
		pontuacao.adicionar(pontos, global_position + Vector3(0, 2.4, 0) if onde == Vector3.INF else onde)
	var sistema_xp := get_tree().get_first_node_in_group(Constantes.GRUPO_XP) as SistemaDeXP
	if sistema_xp and xp > 0.0:
		sistema_xp.adicionar(xp * (1.0 + Corrida.ciclo * 0.5))


## Solta itens no chão (xp, latinha, cura, fita...).
func soltar(tipo: String, valor: float, quantidade := 1, espalhar := 1.5) -> void:
	var recompensas := get_tree().get_first_node_in_group(Constantes.GRUPO_RECOMPENSAS) as SistemaDeRecompensas
	if recompensas == null:
		return
	for i in quantidade:
		var desvio := Vector3(randf_range(-espalhar, espalhar), 0, randf_range(-espalhar, espalhar))
		recompensas.soltar(tipo, global_position + desvio, valor)


## Pede uma escolha de 3 melhorias (como subir de nível).
func pedir_melhoria(origem: String) -> void:
	var melhorias := get_tree().get_first_node_in_group(Constantes.GRUPO_MELHORIAS) as SistemaDeMelhorias
	if melhorias:
		melhorias.solicitar_escolha(origem)


## Latinhas da corrida (as que você levaria para a Oficina): gastar aqui é uma troca.
func gastar_latinhas(quantidade: int) -> bool:
	if Corrida.latinhas_coletadas < quantidade:
		return false
	Corrida.latinhas_coletadas -= quantidade
	Eventos.latinhas_alterados.emit(Corrida.latinhas_coletadas)
	Audio.tocar("coleta_moeda", -4.0, 0.0, 0.6)
	return true


## Malha com o material do cenário (cores por vértice, atlas de texturas).
static func instancia_de(malha: MalhaLowPoly, sombra := true) -> MeshInstance3D:
	var instancia := MeshInstance3D.new()
	instancia.mesh = malha.construir(Materiais.cenario())
	if not sombra:
		instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instancia


## Caixa de colisão sólida (camada do mundo).
func colisao(centro: Vector3, tamanho: Vector3) -> StaticBody3D:
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Constantes.CAMADA_MUNDO
	corpo.collision_mask = 0
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = tamanho
	forma.shape = caixa
	forma.position = centro
	corpo.add_child(forma)
	add_child(corpo)
	return corpo


## Letra de placa escrita à mão com pincel (preços, avisos). Pixo não é placa: é tinta na parede (Pixo).
static func placa_a_mao(texto: String, tamanho: int, cor: Color, fixa := false) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.font = TemaDaInterface.fonte_marcador()
	r.font_size = tamanho
	r.outline_size = 0 if fixa else maxi(6, tamanho / 8)
	r.outline_modulate = Constantes.COR_PRETO
	r.modulate = cor
	r.pixel_size = 0.01
	if not fixa:
		r.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	r.no_depth_test = false
	return r
