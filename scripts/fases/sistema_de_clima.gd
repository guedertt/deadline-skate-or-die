class_name SistemaDeClima
extends Node3D
## Ambiente e clima da fase: céu procedural com nuvens, sol/lua, neblina, luz ambiente,
## chuva com relâmpagos, partículas atmosféricas (poeira, cinzas, vagalumes, esporos, brasas)
## e som ambiente. O clima é sorteado entre os possíveis de cada fase.
##
## Hora do céu (0 a 2), lida do GerenciadorDeFases a cada quadro:
##   0 fim de tarde · 0.25 pôr do sol · 0.4 crepúsculo · 0.55 noite · 1 madrugada (chefe)
##   1.6 fim da madrugada · 1.85 aurora · 2 amanhecer (fim do sufoco, em menos de 2 s).
## No Sufoco a hora para na madrugada e o céu avermelha sem parar (`vermelho`, 0 a 1).
## O fim de tarde usa as cores de cada fase; a noite é roxa e escura, com bolsões de luz:
## os postes acendem, uma luz fraca acompanha o skatista e os olhos dos zumbis brilham.

const CLIMAS := ["por_do_sol", "limpo", "nublado", "chuva", "neblina"]

## Elevação mínima da luz direcional: sol/lua rasante demais gera listras de sombra no chão.
const ELEVACAO_MINIMA := 18.0

var clima := "por_do_sol"
var ambiente: WorldEnvironment
var sol: DirectionalLight3D
var hora := 0.0
## Hora fixa (cenário do menu); negativa = segue o relógio da fase.
var hora_fixa := -1.0
## Vermelho do Sufoco (0 a 1), lido do GerenciadorDeFases a cada quadro.
var vermelho := 0.0
var _giro := 0.0
var _ceu: ShaderMaterial
var _chuva: CPUParticles3D
var _particulas: CPUParticles3D
var _luz_jogador: OmniLight3D
var _quadros: Array = []
var _cobertura := 0.42
var _energia_sol := 1.0
var _energia_ambiente := 0.6
var _proximo_relampago := 12.0
var _clarao := 0.0
var _luzes_da_pista: LuzesProximas


func configurar(fase: DadosDaFase, clima_forcado: String = "") -> void:
	if fase.climas.is_empty():
		clima = "por_do_sol"
	else:
		clima = clima_forcado if clima_forcado != "" else fase.climas[randi() % fase.climas.size()]
	if clima == "noite":
		clima = "limpo"  # dados antigos: a noite agora vem do relógio
	_criar_ceu()
	_criar_sol()
	_criar_ambiente(fase)
	_montar_quadros(fase)
	_criar_luz_do_jogador()
	_criar_particulas(fase.particulas)
	if clima == "chuva":
		_criar_chuva()
	RenderingServer.global_shader_parameter_set("molhado", 1.0 if clima == "chuva" else 0.0)
	tocar_som_ambiente(String(fase.id), clima)
	aplicar_hora(maxf(hora_fixa, 0.0))


## Som ambiente de cada lugar (a chuva cobre tudo quando cai).
static func tocar_som_ambiente(id_da_fase: String, qual_clima: String) -> void:
	var ambientes := {"pizzaria": ["ambiente_pizzaria", -9.0], "metro": ["ambiente_metro", -7.0],
		"glub_park": ["ambiente_parque", -8.0], "usina": ["ambiente_usina", -8.0], "marco_zero": ["ambiente_destrocos", -7.0]}
	if qual_clima == "chuva":
		Audio.tocar_ambiente("chuva", -10.0)
	elif ambientes.has(id_da_fase):
		Audio.tocar_ambiente(ambientes[id_da_fase][0], ambientes[id_da_fase][1])
	else:
		Audio.tocar_ambiente("vento", -12.0)


func _criar_ceu() -> void:
	_ceu = ShaderMaterial.new()
	_ceu.shader = load("res://recursos/shaders/ceu.gdshader")
	match clima:
		"nublado", "neblina":
			_cobertura = 0.72
		"chuva":
			_cobertura = 0.95
		"limpo":
			_cobertura = 0.22
	_ceu.set_shader_parameter("cobertura_nuvens", _cobertura)


func _criar_sol() -> void:
	sol = DirectionalLight3D.new()
	sol.name = "Sol"
	sol.shadow_bias = 0.18
	sol.shadow_normal_bias = 3.0
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sol)
	_seguir_opcoes()
	Configuracoes.alterado.connect(_seguir_opcoes)


## Sombra, partículas e chão molhado acompanham as opções de vídeo no meio da fase.
func _seguir_opcoes() -> void:
	var alcance := float(Configuracoes.nivel("alcance_das_sombras", Configuracoes.sombras))
	sol.shadow_enabled = alcance > 0.0
	if alcance > 0.0:
		sol.directional_shadow_max_distance = alcance
	var quantas := int(Configuracoes.nivel("particulas_clima", Configuracoes.efeitos))
	if _particulas and _particulas.amount != maxi(int(quantas * 0.25), 40):
		_particulas.amount = maxi(int(quantas * 0.25), 40)
	if _chuva and _chuva.amount != quantas:
		_chuva.amount = quantas


func _criar_ambiente(fase: DadosDaFase) -> void:
	var env := Environment.new()
	var ceu := Sky.new()
	ceu.sky_material = _ceu
	ceu.radiance_size = Sky.RADIANCE_SIZE_64
	env.background_mode = Environment.BG_SKY
	env.sky = ceu
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.92
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_sky_affect = 0.25
	env.fog_light_energy = 1.0
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 1.1
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.1
	env.adjustment_saturation = 1.1 if fase.indice <= 1 else 0.98
	ambiente = WorldEnvironment.new()
	ambiente.name = "Ambiente"
	ambiente.environment = env
	add_child(ambiente)
	EstiloVisual.vestir_ambiente(env)


## Quadros-chave do dia. O fim de tarde vem dos dados da fase; o resto é a paleta da noite,
## ajustada pelo clima (chuva e neblina engrossam a neblina e clareiam o ambiente).
func _montar_quadros(fase: DadosDaFase) -> void:
	var az := fase.angulo_sol.y
	var neblina_mult := {"nublado": 1.3, "chuva": 1.6, "neblina": 2.4}.get(clima, 1.0) as float
	var sol_mult := {"nublado": 0.6, "chuva": 0.5, "neblina": 0.55}.get(clima, 1.0) as float
	var amb_mult := {"nublado": 1.2, "chuva": 1.3, "neblina": 1.2}.get(clima, 1.0) as float
	var d := fase.densidade_neblina * neblina_mult
	var topo := fase.cor_ceu_topo
	var horizonte := fase.cor_ceu_horizonte
	if clima == "chuva":
		topo = topo.darkened(0.35)
		horizonte = horizonte.lerp(Color(0.3, 0.3, 0.36), 0.55)
	elif clima == "nublado" or clima == "neblina":
		horizonte = horizonte.lerp(fase.cor_neblina, 0.4)
	var base := {
		"h": 0.0, "topo": topo, "horizonte": horizonte, "chao": fase.cor_chao, "sol": fase.cor_sol,
		"e_sol": fase.energia_sol * sol_mult, "elevacao": 28.0, "az": az,
		"amb": fase.cor_ambiente, "e_amb": fase.energia_ambiente * amb_mult,
		"neblina": fase.cor_neblina.darkened(0.1), "d_neb": d, "estrelas": 0.0, "lampadas": 0.0,
		"nuvens": Color(0.36, 0.26, 0.32), "noite": 0.0,
	}
	_quadros = [
		base,
		_quadro(base, {"h": 0.25, "topo": topo.lerp(Color(0.3, 0.2, 0.48), 0.6), "horizonte": Color(1.0, 0.47, 0.36),
			"sol": Color(1.0, 0.5, 0.3), "e_sol": base["e_sol"] * 0.75, "elevacao": 12.0,
			"amb": fase.cor_ambiente.lerp(Color(0.56, 0.42, 0.6), 0.5), "e_amb": base["e_amb"] * 0.9,
			"neblina": fase.cor_neblina.lerp(Color(0.72, 0.42, 0.5), 0.5), "d_neb": d * 1.05,
			"lampadas": 0.25, "nuvens": Color(0.46, 0.25, 0.36), "noite": 0.05}),
		_quadro(base, {"h": 0.4, "topo": Color(0.16, 0.12, 0.32), "horizonte": Color(0.62, 0.3, 0.42),
			"sol": Color(0.9, 0.45, 0.42), "e_sol": 0.08, "elevacao": 6.0,
			"amb": Color(0.42, 0.34, 0.58), "e_amb": maxf(base["e_amb"] * 0.82, 0.62),
			"neblina": Color(0.4, 0.26, 0.42), "d_neb": d * 1.2, "estrelas": 0.2,
			"lampadas": 0.85, "nuvens": Color(0.22, 0.15, 0.27), "noite": 0.35}),
		_quadro(base, {"h": 0.55, "topo": Color(0.08, 0.07, 0.2), "horizonte": Color(0.3, 0.17, 0.36),
			"chao": Color(0.06, 0.05, 0.08), "sol": Color(0.62, 0.66, 1.0), "e_sol": 0.32, "elevacao": 42.0, "az": az + 160.0,
			"amb": Color(0.3, 0.27, 0.52), "e_amb": 0.5 * amb_mult, "neblina": Color(0.2, 0.14, 0.3),
			"d_neb": d * 1.5, "estrelas": 0.4, "lampadas": 1.0, "nuvens": Color(0.12, 0.1, 0.2), "noite": 0.75}),
		_quadro(base, {"h": 1.0, "topo": Color(0.035, 0.03, 0.09), "horizonte": Color(0.15, 0.08, 0.2),
			"chao": Color(0.03, 0.025, 0.05), "sol": Color(0.5, 0.56, 0.95), "e_sol": 0.22, "elevacao": 55.0, "az": az + 180.0,
			"amb": Color(0.24, 0.21, 0.43), "e_amb": 0.4 * amb_mult, "neblina": Color(0.09, 0.06, 0.15),
			"d_neb": d * 2.0, "estrelas": 0.6, "lampadas": 1.0, "nuvens": Color(0.06, 0.05, 0.12), "noite": 1.0}),
		_quadro(base, {"h": 1.6, "topo": Color(0.05, 0.045, 0.13), "horizonte": Color(0.2, 0.14, 0.32),
			"chao": Color(0.03, 0.025, 0.05), "sol": Color(0.55, 0.6, 0.95), "e_sol": 0.22, "elevacao": 30.0, "az": az + 180.0,
			"amb": Color(0.25, 0.23, 0.45), "e_amb": 0.42 * amb_mult, "neblina": Color(0.11, 0.08, 0.18),
			"d_neb": d * 1.9, "estrelas": 0.5, "lampadas": 1.0, "nuvens": Color(0.08, 0.07, 0.15), "noite": 0.95}),
		_quadro(base, {"h": 1.85, "topo": Color(0.24, 0.24, 0.48), "horizonte": Color(0.95, 0.52, 0.48),
			"sol": Color(1.0, 0.55, 0.42), "e_sol": 0.1, "elevacao": 5.0, "az": az + 180.0,
			"amb": Color(0.46, 0.4, 0.6), "e_amb": 0.62 * amb_mult, "neblina": Color(0.45, 0.32, 0.45),
			"d_neb": d * 1.3, "estrelas": 0.15, "lampadas": 0.6, "nuvens": Color(0.42, 0.26, 0.36), "noite": 0.4}),
		_quadro(base, {"h": 2.0, "topo": Color(0.42, 0.52, 0.82), "horizonte": Color(1.0, 0.72, 0.55),
			"sol": Color(1.0, 0.78, 0.6), "e_sol": base["e_sol"] * 0.85, "elevacao": 18.0, "az": az + 180.0,
			"amb": Color(0.62, 0.6, 0.74), "e_amb": base["e_amb"], "neblina": Color(0.85, 0.7, 0.65),
			"d_neb": d, "lampadas": 0.15, "nuvens": Color(0.6, 0.45, 0.5), "noite": 0.0}),
	]


static func _quadro(base: Dictionary, valores: Dictionary) -> Dictionary:
	var q := base.duplicate()
	q["estrelas"] = 0.0
	q.merge(valores, true)
	return q


## Puxa o céu, a neblina e a luz ambiente para uma cor (o alfa é a força). Usado pela loja.
func tingir(cor: Color) -> void:
	if cor.a <= 0.0:
		return
	var alvo := Color(cor.r, cor.g, cor.b)
	for quadro: Dictionary in _quadros:
		for par: Array in [["topo", 0.6], ["horizonte", 1.0], ["neblina", 0.7], ["nuvens", 0.6], ["amb", 0.5]]:
			quadro[par[0]] = (quadro[par[0]] as Color).lerp(alvo, cor.a * float(par[1]))
	aplicar_hora(hora)


## Aplica a hora do céu (0 a 2) a céu, luzes, neblina, postes, luz do skatista e olhos.
func aplicar_hora(nova_hora: float) -> void:
	hora = clampf(nova_hora, 0.0, 2.0)
	if _quadros.is_empty():
		return
	var a: Dictionary = _quadros[0]
	var b: Dictionary = _quadros[0]
	for i in range(1, _quadros.size()):
		b = _quadros[i]
		if hora <= float(b["h"]):
			a = _quadros[i - 1]
			break
		a = b
	var t := 0.0
	if float(b["h"]) > float(a["h"]):
		t = clampf((hora - float(a["h"])) / (float(b["h"]) - float(a["h"])), 0.0, 1.0)
		t = t * t * (3.0 - 2.0 * t)
	var cor := func(chave: String) -> Color: return (a[chave] as Color).lerp(b[chave], t)
	var num := func(chave: String) -> float: return lerpf(float(a[chave]), float(b[chave]), t)
	_ceu.set_shader_parameter("cor_topo", cor.call("topo"))
	_ceu.set_shader_parameter("cor_horizonte", cor.call("horizonte"))
	_ceu.set_shader_parameter("cor_chao", cor.call("chao"))
	_ceu.set_shader_parameter("cor_sol", cor.call("sol"))
	_ceu.set_shader_parameter("cor_nuvens", cor.call("nuvens"))
	_ceu.set_shader_parameter("brilho_estrelas", num.call("estrelas") * (0.35 if _cobertura > 0.7 else 1.0))
	var noite: float = num.call("noite")
	_ceu.set_shader_parameter("tamanho_sol", lerpf(0.035, 0.022, noite))
	_energia_sol = num.call("e_sol")
	sol.light_color = cor.call("sol")
	sol.light_energy = _energia_sol
	sol.rotation_degrees = Vector3(-maxf(num.call("elevacao"), ELEVACAO_MINIMA), num.call("az"), 0)
	var env := ambiente.environment
	_energia_ambiente = num.call("e_amb")
	env.ambient_light_color = cor.call("amb")
	env.ambient_light_energy = _energia_ambiente
	env.fog_light_color = cor.call("neblina")
	env.fog_density = num.call("d_neb")
	if vermelho > 0.0 or _giro != 0.0:
		_avermelhar(env)
	RenderingServer.global_shader_parameter_set("noite", noite)
	var lampadas: float = num.call("lampadas")
	if _luzes_da_pista == null or not is_instance_valid(_luzes_da_pista):
		var fase_no := get_parent()
		if fase_no and fase_no.get("pista") != null:
			_luzes_da_pista = (fase_no.get("pista") as ConstrutorDeCenario).luzes
	if _luzes_da_pista:
		_luzes_da_pista.definir_intensidade(lerpf(0.15, 1.0, lampadas))
		_luzes_da_pista.definir_sufoco(vermelho)
	if _luz_jogador:
		_luz_jogador.light_energy = lampadas * 1.35
		_luz_jogador.visible = lampadas > 0.05


## O vermelho sujo do Sufoco por cima da madrugada. A neblina fecha só ao longe: a 25 m de distância ainda passa
## pelo menos 75% da cor do zumbi.
const NEBLINA_DO_SUFOCO := 0.0115


func _avermelhar(env: Environment) -> void:
	var v := vermelho
	for par: Array in [["cor_topo", Color(0.15, 0.012, 0.02)], ["cor_horizonte", Color(0.6, 0.075, 0.035)], ["cor_nuvens", Color(0.3, 0.035, 0.03)], ["cor_chao", Color(0.09, 0.015, 0.015)]]:
		_ceu.set_shader_parameter(par[0], (_ceu.get_shader_parameter(par[0]) as Color).lerp(par[1], v))
	_ceu.set_shader_parameter("brilho_estrelas", float(_ceu.get_shader_parameter("brilho_estrelas")) * (1.0 - v))
	_ceu.set_shader_parameter("cobertura_nuvens", lerpf(_cobertura, maxf(_cobertura, 0.74), v))
	_ceu.set_shader_parameter("redemoinho", smoothstep(0.35, 1.0, v))
	_ceu.set_shader_parameter("giro", _giro)
	sol.light_color = sol.light_color.lerp(Color(1.0, 0.36, 0.26), v * 0.8)
	_energia_sol = lerpf(_energia_sol, maxf(_energia_sol, 0.42), v)
	sol.light_energy = _energia_sol
	env.ambient_light_color = env.ambient_light_color.lerp(Color(0.5, 0.2, 0.24), v * 0.75)
	_energia_ambiente = lerpf(_energia_ambiente, maxf(_energia_ambiente, 0.5), v)
	env.ambient_light_energy = _energia_ambiente
	env.fog_light_color = env.fog_light_color.lerp(Color(0.34, 0.05, 0.035), v)
	if env.fog_density < NEBLINA_DO_SUFOCO:
		env.fog_density = lerpf(env.fog_density, NEBLINA_DO_SUFOCO, v)


## Luz fraca que acompanha o skatista à noite (bolsão de luz em volta dele).
func _criar_luz_do_jogador() -> void:
	_luz_jogador = OmniLight3D.new()
	_luz_jogador.name = "LuzDoSkatista"
	_luz_jogador.light_color = Color(1.0, 0.86, 0.72)
	_luz_jogador.omni_range = 10.0
	_luz_jogador.omni_attenuation = 1.6
	_luz_jogador.shadow_enabled = false
	_luz_jogador.light_energy = 0.0
	_luz_jogador.visible = false
	add_child(_luz_jogador)


## Põe na cena partículas que já começam espalhadas (`preprocess`). O aquecimento é feito em passos largos
## (8 por segundo): o movimento é quase reto, o resultado é o mesmo e a cena abre alguns ms antes.
static func soltar_particulas(pai: Node, particulas: CPUParticles3D) -> void:
	particulas.fixed_fps = 8
	pai.add_child(particulas)
	particulas.fixed_fps = 0


func _criar_particulas(tipo: String) -> void:
	var quantidade := int(Configuracoes.nivel("particulas_clima", Configuracoes.efeitos) * 0.25)
	_particulas = CPUParticles3D.new()
	_particulas.name = "Atmosfera"
	_particulas.amount = max(quantidade, 40)
	_particulas.lifetime = 6.0
	_particulas.preprocess = 6.0
	_particulas.local_coords = false
	_particulas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_particulas.emission_box_extents = Vector3(24, 8, 24)
	_particulas.direction = Vector3(1, 0, 0)
	_particulas.spread = 180.0
	_particulas.initial_velocity_min = 0.1
	_particulas.initial_velocity_max = 0.5
	_particulas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cor := Color(0.8, 0.65, 0.5, 0.6)
	var tamanho := 0.06
	var aditivo := false
	match tipo:
		"cinzas":
			cor = Color(0.55, 0.55, 0.55, 0.8)
			_particulas.gravity = Vector3(0.3, -0.4, 0)
			tamanho = 0.08
		"vagalumes":
			cor = Color(0.7, 1.0, 0.4, 1.0)
			_particulas.gravity = Vector3.ZERO
			aditivo = true
		"esporos":
			cor = Color(0.55, 0.85, 0.3, 0.8)
			_particulas.gravity = Vector3(0, 0.15, 0)
			aditivo = true
			tamanho = 0.07
		"brasas":
			cor = Color(1.0, 0.45, 0.1, 1.0)
			_particulas.gravity = Vector3(0.2, 0.6, 0)
			aditivo = true
			tamanho = 0.07
		_:
			_particulas.gravity = Vector3(0.15, -0.05, 0)
	_particulas.color = cor
	_particulas.mesh = Materiais.malha_particula(tamanho, aditivo)
	soltar_particulas(self, _particulas)


func _criar_chuva() -> void:
	_chuva = CPUParticles3D.new()
	_chuva.name = "Chuva"
	_chuva.amount = int(Configuracoes.nivel("particulas_clima", Configuracoes.efeitos))
	_chuva.lifetime = 0.9
	_chuva.preprocess = 1.0
	_chuva.local_coords = false
	_chuva.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_chuva.emission_box_extents = Vector3(22, 1, 22)
	_chuva.direction = Vector3(0.15, -1, 0)
	_chuva.spread = 3.0
	_chuva.gravity = Vector3(0, -12, 0)
	_chuva.initial_velocity_min = 16.0
	_chuva.initial_velocity_max = 20.0
	var gota := BoxMesh.new()
	gota.size = Vector3(0.025, 0.7, 0.025)
	gota.material = Materiais.translucido(Color(0.6, 0.7, 0.8, 0.35), false)
	_chuva.mesh = gota
	_chuva.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_chuva)


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("molhado", 0.0)


func _process(delta: float) -> void:
	var fase_no := get_parent()
	if hora_fixa >= 0.0:
		if not is_equal_approx(hora, hora_fixa):
			aplicar_hora(hora_fixa)
	elif fase_no and fase_no.has_method("hora_do_ceu"):
		vermelho = fase_no.vermelho_do_sufoco()
		if vermelho > 0.0:
			_giro += delta * 0.22 * smoothstep(0.35, 1.0, vermelho)
		aplicar_hora(fase_no.hora_do_ceu())
	if _luz_jogador and _luz_jogador.visible:
		var jogador := get_tree().get_first_node_in_group(Constantes.GRUPO_JOGADOR) as Node3D
		if jogador:
			_luz_jogador.global_position = jogador.global_position + Vector3(0, 2.4, 0)
	var camera := get_viewport().get_camera_3d()
	if camera:
		var alvo := camera.global_position
		if _particulas:
			_particulas.global_position = alvo
		if _chuva:
			_chuva.global_position = alvo + Vector3(0, 14, 0)
	if clima == "chuva":
		_proximo_relampago -= delta
		if _proximo_relampago <= 0.0:
			_proximo_relampago = randf_range(9.0, 22.0)
			_clarao = 1.0
			Audio.tocar("raio", -2.0, 0.1, 0.5)
	if _clarao > 0.0:
		_clarao = max(_clarao - delta * 2.5, 0.0)
		var pulso := _clarao * (0.6 + 0.4 * sin(_clarao * 40.0))
		_ceu.set_shader_parameter("clarao", pulso * 0.6)
		sol.light_energy = _energia_sol + pulso * 2.0
		ambiente.environment.ambient_light_energy = _energia_ambiente + pulso * 1.2
