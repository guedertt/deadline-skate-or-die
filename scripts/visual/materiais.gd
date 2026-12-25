class_name Materiais
## Fábrica (com cache) dos materiais compartilhados. Reutilizar a mesma instância de material
## reduz trocas de estado na GPU — importante com centenas de zumbis na tela.

static var _cache: Dictionary = {}


static func cenario() -> ShaderMaterial:
	if not _cache.has("cenario"):
		_cache["cenario"] = load("res://recursos/materiais/material_ps1.tres")
	return _cache["cenario"]


static func personagem() -> ShaderMaterial:
	if not _cache.has("personagem"):
		_cache["personagem"] = load("res://recursos/materiais/material_ps1_personagem.tres")
	return _cache["personagem"]


## Material com textura (usado na estampa dos shapes). Cada textura gera um material próprio.
static func com_textura(textura: Texture2D) -> ShaderMaterial:
	var material := personagem().duplicate() as ShaderMaterial
	material.set_shader_parameter("usar_textura", true)
	material.set_shader_parameter("textura", textura)
	return material


## Versão PS1 (tremedeira de vértices, textura sem filtro) do material de um modelo dos kits
## Kenney. Materiais com transparência (folhas, grades) viram StandardMaterial3D com recorte
## de alfa e filtro "nearest", para não perder o recorte.
static func kenney(original: Material) -> Material:
	if original == null:
		return personagem()
	var chave := "kenney_%d" % original.get_instance_id()
	if _cache.has(chave):
		return _cache[chave]
	var resultado: Material = original
	if original is BaseMaterial3D:
		var base := original as BaseMaterial3D
		if base.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or base.albedo_texture == null:
			var copia := base.duplicate() as BaseMaterial3D
			copia.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			if base.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				copia.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				copia.alpha_scissor_threshold = 0.5
			copia.roughness = 1.0
			copia.metallic = 0.0
			resultado = copia
			_suavizar_um(chave, copia)
		else:
			resultado = com_textura(base.albedo_texture)
	_cache[chave] = resultado
	return resultado


## Material sem sombreamento que brilha (pickups, olhos, efeitos).
static func brilhante(cor: Color, energia: float = 1.5) -> StandardMaterial3D:
	var chave := "brilho_%s_%.2f" % [cor.to_html(), energia]
	if not _cache.has(chave):
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = cor
		material.emission_enabled = true
		material.emission = cor
		material.emission_energy_multiplier = energia
		material.vertex_color_use_as_albedo = true
		_cache[chave] = material
	return _cache[chave]


## Material translúcido sem sombreamento (ondas de impacto, auras, rastros).
static func translucido(cor: Color, aditivo: bool = true) -> StandardMaterial3D:
	var chave := "trans_%s_%s" % [cor.to_html(), aditivo]
	if not _cache.has(chave):
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if aditivo:
			material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		material.albedo_color = cor
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.no_depth_test = false
		material.disable_receive_shadows = true
		_cache[chave] = material
	return _cache[chave]


## Material para partículas: usa a cor do vértice/partícula, sem sombreamento.
static func particula(aditivo: bool = false) -> StandardMaterial3D:
	var chave := "particula_%s" % aditivo
	if not _cache.has(chave):
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.vertex_color_use_as_albedo = true
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if aditivo:
			material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		material.disable_receive_shadows = true
		_suavizar_um(chave, material)
		_cache[chave] = material
	return _cache[chave]


## Estilo Bonito: partícula redonda e macia, folha e grade sem serrilhado. Nos outros estilos, tudo quadrado como sempre.
static var _macio := false


static func suavizar(ligar: bool) -> void:
	if ligar == _macio:
		return
	_macio = ligar
	for chave: String in _cache:
		_suavizar_um(chave, _cache[chave] as BaseMaterial3D)


static func _suavizar_um(chave: String, material: BaseMaterial3D) -> void:
	if material == null:
		return
	if chave.begins_with("particula_"):
		material.albedo_texture = _bolinha() if _macio else null
	elif chave.begins_with("kenney_"):
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if _macio else BaseMaterial3D.TEXTURE_FILTER_NEAREST


static func _bolinha() -> Texture2D:
	if not _cache.has("bolinha"):
		var rampa := Gradient.new()
		rampa.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		rampa.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)])
		var t := GradientTexture2D.new()
		t.gradient = rampa
		t.width = 32
		t.height = 32
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		_cache["bolinha"] = t
	return _cache["bolinha"]


static func telegrafo(retangular: bool = false) -> ShaderMaterial:
	var chave := "telegrafo_%s" % retangular
	if not _cache.has(chave):
		var material := (load("res://recursos/materiais/material_telegrafo.tres") as ShaderMaterial).duplicate()
		material.set_shader_parameter("retangular", retangular)
		_cache[chave] = material
	return _cache[chave]


static func liquido_toxico() -> ShaderMaterial:
	if not _cache.has("toxico"):
		_cache["toxico"] = load("res://recursos/materiais/material_liquido_toxico.tres")
	return _cache["toxico"]


## Malha simples (quadrado voltado para a câmera) para partículas, com cache.
## Grão solto no ar em volta da câmera: some ao chegar perto da lente, para não virar um quadradão aceso no meio da tela.
static func malha_do_ar(tamanho: float, aditivo: bool) -> QuadMesh:
	var chave := "particula_do_ar_%s" % aditivo
	if not _cache.has(chave):
		var material: StandardMaterial3D = particula(aditivo).duplicate()
		material.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
		material.distance_fade_min_distance = 1.0
		material.distance_fade_max_distance = 2.4
		_cache[chave] = material
	var malha := QuadMesh.new()
	malha.size = Vector2.ONE * tamanho
	malha.material = _cache[chave]
	return malha


static func malha_particula(tamanho: float = 0.15, aditivo: bool = false) -> QuadMesh:
	var chave := "malha_part_%.2f_%s" % [tamanho, aditivo]
	if not _cache.has(chave):
		var malha := QuadMesh.new()
		malha.size = Vector2.ONE * tamanho
		malha.material = particula(aditivo)
		_cache[chave] = malha
	return _cache[chave]
