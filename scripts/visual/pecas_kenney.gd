class_name PecasKenney
extends RefCounted
## Malhas dos modelos .glb dos kits Kenney (CC0) usados como peças de cenário (árvores, carros,
## postes, barreiras, tendas, andaimes...). Cada modelo vira uma lista de [malha, transformação
## local], com os materiais trocados pela versão PS1 (Materiais.kenney). O ConstrutorDeCenario
## junta todas as cópias de uma peça num único MultiMeshInstance3D (poucas chamadas de desenho).

const PASTA_URBANO := "res://recursos/modelos_3d/cenarios/retro_urbano/"
const PASTA_SKATE := "res://recursos/modelos_3d/cenarios/mini_skate/"
const PASTA_CARROS := "res://recursos/modelos_3d/objetos/carros/"
const PASTA_SOBREVIVENCIA := "res://recursos/modelos_3d/objetos/sobrevivencia/"

static var _cache: Dictionary = {}


## [[Mesh, Transform3D], ...] do modelo (vazio se o arquivo não existir).
static func partes(caminho: String) -> Array:
	if _cache.has(caminho):
		return _cache[caminho]
	var resultado: Array = []
	var cena := load(caminho) as PackedScene
	if cena == null:
		push_warning("Peça Kenney não encontrada: %s" % caminho)
		_cache[caminho] = resultado
		return resultado
	var raiz := cena.instantiate()
	for no in raiz.find_children("*", "MeshInstance3D", true, false):
		var instancia := no as MeshInstance3D
		if instancia.mesh == null:
			continue
		var local := Transform3D.IDENTITY
		var atual: Node = instancia
		while atual != raiz and atual is Node3D:
			local = (atual as Node3D).transform * local
			atual = atual.get_parent()
		resultado.append([_converter(instancia.mesh), local])
	raiz.free()
	_cache[caminho] = resultado
	return resultado


static func _converter(original: Mesh) -> Mesh:
	var malha := original.duplicate() as Mesh
	for i in malha.get_surface_count():
		malha.surface_set_material(i, Materiais.kenney(original.surface_get_material(i)))
	return malha
