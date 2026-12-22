class_name SistemaDeDano
## Aplicação de dano em alvos (zumbis e chefes) — individual ou em área.
## `info` é um dicionário com: tipo ("manobra", "fogo", "eletrico", "explosao", "atropelo"...),
## critico, classe (da manobra), repulsao (força de empurrão), origem (Vector3) e cor.


## Aplica dano em todos os alvos dentro do raio. Retorna a lista de alvos atingidos.
static func aplicar_em_area(arvore: SceneTree, centro: Vector3, raio: float, dano: float, info: Dictionary,
		alcance_vertical: float = 4.5, excluir: Array = []) -> Array:
	var atingidos: Array = []
	if arvore == null or dano <= 0.0:
		return atingidos
	var gerenciador := arvore.get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS)
	if gerenciador == null:
		return atingidos
	if not info.has("origem"):
		info["origem"] = centro
	for alvo in gerenciador.alvos_no_raio(centro, raio, alcance_vertical):
		if alvo in excluir:
			continue
		var distancia := FuncoesAuxiliares.distancia_horizontal(alvo.global_position, centro)
		var raio_alvo: float = alvo.raio_de_acerto() if alvo.has_method("raio_de_acerto") else 0.5
		var proporcao := clampf((distancia - raio_alvo) / max(raio, 0.1), 0.0, 1.0)
		var queda := lerpf(1.0, 0.7, proporcao)
		aplicar(alvo, dano * queda, info)
		atingidos.append(alvo)
	return atingidos


## Aplica dano em um alvo. Retorna o dano efetivamente causado.
static func aplicar(alvo: Node, dano: float, info: Dictionary) -> float:
	if not is_instance_valid(alvo) or not alvo.has_method("receber_dano"):
		return 0.0
	var causado: float = alvo.receber_dano(dano, info)
	if causado > 0.0:
		var cor: Color = info.get("cor", Color.WHITE)
		Eventos.dano_causado.emit(alvo.global_position, causado, bool(info.get("critico", false)), cor)
	return causado


## Dano ao jogador vindo de inimigos/chefes/perigos.
static func ferir_jogador(arvore: SceneTree, dano: float, origem: Vector3) -> bool:
	if arvore == null:
		return false
	var jogador := arvore.get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if jogador == null:
		return false
	return jogador.receber_dano(dano, origem)


## Dano em área ao jogador (explosões, golpes de chefe). Retorna true se acertou.
static func ferir_jogador_em_area(arvore: SceneTree, centro: Vector3, raio: float, dano: float,
		alcance_vertical: float = 2.5) -> bool:
	if arvore == null:
		return false
	var jogador := arvore.get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Jogador
	if jogador == null:
		return false
	if FuncoesAuxiliares.distancia_horizontal(jogador.global_position, centro) > raio:
		return false
	if abs(jogador.global_position.y - centro.y) > alcance_vertical:
		return false
	return jogador.receber_dano(dano, centro)
