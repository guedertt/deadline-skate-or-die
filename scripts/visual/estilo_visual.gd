class_name EstiloVisual
## Os três estilos de imagem (Lo-fi, PS1 e Bonito), trocados na hora. Lo-fi é o PS1 com o FiltroRetro por cima.
## O Bonito usa as mesmas malhas e cores: os shaders compartilhados (cenário, bonecos, shapes, mar de Glub e gosma)
## recebem o código da versão Bonito, então todo material que já existe muda junto, sem procurar um por um. Os
## ambientes registrados em `vestir_ambiente` ganham sombra de contato, neblina com volume e reflexo.

enum { LOFI, PS1, BONITO }
const NOMES := ["LO-FI", "PS1", "BONITO"]

const PASTA := "res://recursos/shaders/"
const PARES := {"ps1": "ps1_bonito", "boneco": "boneco_bonito", "mar_de_glub": "mar_de_glub_bonito", "liquido_toxico": "liquido_toxico_bonito", "shape_vivo": ""}

static var _bonito_agora := false
static var _shaders := {}  # nome → Shader em uso (segurado para não sair da memória com o código trocado)
static var _codigos := {}  # nome → [código do PS1, código do Bonito]
static var _avulsos := {}
static var _ambientes: Array[WeakRef] = []


static func bonito() -> bool:
	return Configuracoes.estilo == BONITO


static func _codigo(nome: String, qual_bonito: bool) -> String:
	if not _codigos.has(nome):
		var original := load(PASTA + nome + ".gdshader") as Shader
		_shaders[nome] = original
		var outro: String
		if PARES[nome] != "":
			outro = (load(PASTA + String(PARES[nome]) + ".gdshader") as Shader).code
		else:
			# O shape vivo só ganha verniz: o resto do desenho é o mesmo.
			outro = original.code.replace("diffuse_lambert, specular_disabled", "diffuse_burley, specular_schlick_ggx").replace("ROUGHNESS = 1.0;", "ROUGHNESS = 0.34;\n\tSPECULAR = 0.5;")
		_codigos[nome] = [original.code, outro]
	return _codigos[nome][1 if qual_bonito else 0]


## Deixa tudo conforme as Configuracoes. Pode ser chamado a qualquer momento.
static func aplicar() -> void:
	var agora := bonito()
	if agora != _bonito_agora:
		for nome: String in PARES:
			var codigo := _codigo(nome, agora)
			(_shaders[nome] as Shader).code = codigo
		_bonito_agora = agora
	vestir_material(Materiais.cenario(), agora)
	Materiais.suavizar(agora)
	RenderingServer.global_shader_parameter_set("detalhe_textura", float(Configuracoes.textura))
	var macias: bool = agora and Configuracoes.sombras >= 1
	var filtro := RenderingServer.SHADOW_QUALITY_HARD
	if macias:
		filtro = [RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][clampi(Configuracoes.sombras - 1, 0, 2)]
	RenderingServer.directional_soft_shadow_filter_set_quality(filtro)
	RenderingServer.directional_shadow_atlas_set_size(int(Configuracoes.nivel("mapa_de_sombras", Configuracoes.sombras)), true)
	for i in range(_ambientes.size() - 1, -1, -1):
		var env := _ambientes[i].get_ref() as Environment
		if env == null:
			_ambientes.remove_at(i)
		else:
			_vestir(env)


## As texturas do Bonito só ficam na memória enquanto ele está ligado.
static func vestir_material(material: ShaderMaterial, com_texturas: bool) -> void:
	for nome: String in ["bonito_cor", "bonito_relevo"]:
		material.set_shader_parameter(nome, load("res://recursos/texturas/%s.png" % nome) if com_texturas else null)


## Shader próprio de um estilo, sem mexer no que está em uso (miniaturas do menu de vídeo).
static func shader_avulso(nome: String, qual_bonito: bool) -> Shader:
	var chave := "%s_%s" % [nome, qual_bonito]
	if not _avulsos.has(chave):
		var s := Shader.new()
		s.code = _codigo(nome, qual_bonito)
		_avulsos[chave] = s
	return _avulsos[chave]


## Nome do shader compartilhado que este material usa, ou "" se ele não muda com o estilo.
static func nome_do_shader(material: Material) -> String:
	var m := material as ShaderMaterial
	if m and m.shader:
		var nome := m.shader.resource_path.get_file().get_basename()
		if PARES.has(nome):
			return nome
	return ""


# --- Ambiente ------------------------------------------------------------------------------------
## Registra o ambiente de uma cena jogável: ele acompanha o estilo, os níveis e o brilho até deixar de existir.
static func vestir_ambiente(env: Environment) -> void:
	env.set_meta("de_fabrica", {"limiar": env.glow_hdr_threshold, "bloom": env.glow_bloom, "ajuste": env.adjustment_enabled, "reflexo": env.reflected_light_source,
		"contraste": env.adjustment_contrast, "saturacao": env.adjustment_saturation})
	_ambientes = _ambientes.filter(func(a: WeakRef) -> bool: return a.get_ref() != null)
	_ambientes.append(weakref(env))
	_vestir(env)


static func _vestir(env: Environment) -> void:
	var f: Dictionary = env.get_meta("de_fabrica")
	var agora := bonito()
	var luz: int = Configuracoes.iluminacao
	var claridade: float = Configuracoes.brilho
	env.adjustment_enabled = f["ajuste"] or not is_equal_approx(claridade, 1.0)
	env.adjustment_brightness = claridade
	env.adjustment_contrast = float(f["contraste"]) * (1.06 if agora and f["ajuste"] else 1.0)
	env.adjustment_saturation = float(f["saturacao"]) * (1.08 if agora and f["ajuste"] else 1.0)
	env.ssao_enabled = agora and luz >= 2
	env.ssao_radius = 0.9
	env.ssao_intensity = 2.6
	env.ssao_power = 1.7
	env.ssao_light_affect = 0.3
	# Neblina com volume: fina, só para a luz dos postes aparecer. A neblina de sempre continua cuidando do longe.
	env.volumetric_fog_enabled = agora and luz >= 2 and env.fog_enabled
	env.volumetric_fog_density = 0.006
	env.volumetric_fog_length = 48.0
	env.volumetric_fog_anisotropy = 0.35
	env.volumetric_fog_ambient_inject = 0.25
	env.volumetric_fog_sky_affect = 0.0
	# Só o que emite luz (néon, fogo, gosma) passa do limiar.
	env.glow_hdr_threshold = 1.0 if agora else float(f["limiar"])
	env.glow_bloom = 0.0 if agora else float(f["bloom"])
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY if agora and Configuracoes.reflexos >= 1 and env.sky != null \
		else (Environment.REFLECTION_SOURCE_DISABLED if agora else int(f["reflexo"])) as Environment.ReflectionSource
	env.ssr_enabled = agora and Configuracoes.reflexos >= 2
	env.ssr_max_steps = 48
	env.ssr_fade_in = 0.2
	env.ssr_fade_out = 2.5
	env.ssr_depth_tolerance = 0.4
