class_name CameraDeChefe
extends RefCounted
## Escolhe de onde filmar um chefe (apresentação e troca de forma): dá a volta nele até achar um lugar de onde ele
## aparece inteiro, sem parede, toldo nem copa de árvore na frente.

const VOLTAS := [0.0, 25.0, -25.0, 50.0, -50.0, 80.0, -80.0, 110.0, -110.0, 145.0, -145.0, 180.0]
## Espaço livre em volta da lente (m).
const FOLGA := 0.55


## Ponto do olho. `centro` é o peito do chefe; `dir`, o lado preferido (o do jogador); `altura`, a da lente.
static func olho(chefe: Node3D, centro: Vector3, dir: Vector3, distancia: float, altura: float) -> Vector3:
	var melhor := centro + dir * 3.0
	var maior := 0.0
	for perto: float in [1.0, 0.72]:
		for graus: float in VOLTAS:
			var ponto := chefe.global_position + dir.rotated(Vector3.UP, deg_to_rad(graus)) * distancia * perto + Vector3(0, altura, 0)
			var livre := ate_onde(chefe, centro, ponto)
			if livre >= 1.0:
				return ponto
			if livre * perto > maior:
				maior = livre * perto
				melhor = centro.lerp(ponto, livre * 0.9)
	return melhor


## Quanto do caminho do chefe até a lente está livre (0 a 1).
static func ate_onde(chefe: Node3D, centro: Vector3, ponto: Vector3) -> float:
	var espaco := chefe.get_world_3d().direct_space_state
	var livre := 1.0
	var lado := (ponto - centro).cross(Vector3.UP).normalized() * 0.8
	for desvio: Vector3 in [Vector3.ZERO, lado, -lado]:  # o chefe é largo: as beiradas também precisam aparecer
		var alvo := centro + desvio
		var fim := ponto + desvio + (ponto - centro).normalized() * FOLGA  # paralelas: placa colada na lente também conta
		var batida := espaco.intersect_ray(PhysicsRayQueryParameters3D.create(alvo, fim, Constantes.CAMADA_MUNDO))
		if not batida.is_empty():
			livre = minf(livre, minf(alvo.distance_to(batida["position"]) / alvo.distance_to(fim), 0.99))
	if livre >= 1.0:
		var bola := SphereShape3D.new()
		bola.radius = FOLGA
		var pergunta := PhysicsShapeQueryParameters3D.new()
		pergunta.shape = bola
		pergunta.transform = Transform3D(Basis.IDENTITY, ponto + Vector3(0, 0.2, 0))
		pergunta.collision_mask = Constantes.CAMADA_MUNDO
		if ponto.y - chefe.global_position.y > FOLGA and not espaco.intersect_shape(pergunta, 1).is_empty():
			livre = 0.9
	var fase := chefe.get_tree().get_first_node_in_group(Constantes.GRUPO_FASE) as GerenciadorDeFases
	if fase and is_instance_valid(fase.pista):
		var a := Vector2(centro.x, centro.z)
		var b := Vector2(ponto.x, ponto.z)
		for copa: Vector3 in fase.pista.copas:
			var c := Vector2(copa.x, copa.y)
			var junto := Geometry2D.get_closest_point_to_segment(c, a, b)
			if junto.distance_to(c) < copa.z + FOLGA:
				livre = minf(livre, clampf((a.distance_to(junto) - copa.z) / maxf(a.distance_to(b), 0.1), 0.0, 0.95))
	return livre
