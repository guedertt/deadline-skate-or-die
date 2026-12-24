class_name VisualDasMelhorias
extends Node
## O personagem muda conforme as melhorias da corrida: cada melhoria ganha uma peça própria
## presa a um osso (capacete, joelheiras, asinhas nas costas, corrente no pescoço, munhequeira
## com espinhos...) ou ao skate (molas, serra no nariz, rodas elétricas, fogo na rabeta). A
## peça cresce, ganha detalhes e passa a brilhar com o nível. Com muitas melhorias aparece
## uma aura da cor da categoria dominante embaixo do skate e faíscas em volta do corpo.
## Ao escolher uma melhoria, a peça surge com um "pop" e o corpo pisca na cor da categoria.
##
## As peças do corpo são desenhadas em coordenadas do modelo em repouso (+Z frente, +X lado
## esquerdo do personagem, origem nos pés; braços abertos em T) e presas com
## ModeloHumanoide.adicionar_malha_no_osso. As do skate usam as coordenadas do skate (origem
## no chão, nariz em +Z) num nó irmão do modelo do skate, para sobreviver a trocas de peça.

const CORES_CATEGORIA := [
	Color(0.16, 0.86, 1.0),    # Movimento
	Color(1.0, 0.27, 0.56),    # Combate
	Color(0.42, 0.95, 0.3),    # Sobrevivência
	Color(1.0, 0.82, 0.2),     # Utilidade
	Color(0.72, 0.45, 1.0),    # Habilidade
]
## Soma de níveis a partir da qual surgem a aura sob o skate e as faíscas em volta do corpo.
const NIVEIS_AURA := 6
const NIVEIS_FAISCAS := 12
const DURACAO_PULSO := 0.7

var jogador: Jogador
var _animacoes: AnimacoesDoJogador
var _rig: ModeloHumanoide
var _no_skate: Node3D
## id da melhoria → nós criados para ela.
var _pecas: Dictionary = {}
var _construtor: PecasDasMelhorias
var _serra: Node3D
var _aura: MeshInstance3D
var _faiscas: CPUParticles3D
var _halo: MeshInstance3D
var _forca_do_halo := 0.0
var _pulso := 0.0
var _cor_pulso := Color.WHITE
var _tempo := 0.0


func _ready() -> void:
	_animacoes = jogador.animacoes
	_rig = _animacoes.rig
	_no_skate = Node3D.new()
	_no_skate.name = "MelhoriasDoSkate"
	_no_skate.position = Vector3(0, -AnimacoesDoJogador.ALTURA_PIVO_SKATE, 0)
	_animacoes.pivo_skate.add_child(_no_skate)
	_construtor = PecasDasMelhorias.new(_rig, _no_skate, _animacoes.skate_modelo)
	for id in Corrida.melhorias:
		_reconstruir(String(id), false)
	_atualizar_aura()
	Eventos.melhoria_escolhida.connect(_ao_escolher)
	Eventos.melhoria_automatica.connect(func(m: DadosDaMelhoria, _n: int) -> void:
		_reconstruir(String(m.id), false)
		_atualizar_aura())


func _ao_escolher(melhoria: DadosDaMelhoria, _nivel: int) -> void:
	_reconstruir(String(melhoria.id), true)
	# O capacete muda onde ficam os óculos e a coroa.
	if String(melhoria.id) == "capacete_rachado":
		for dependente in ["olho_de_lince", "estilo_lendario"]:
			if Corrida.nivel_da_melhoria(dependente) > 0:
				_reconstruir(dependente, false)
	_atualizar_aura()
	_cor_pulso = CORES_CATEGORIA[clampi(melhoria.categoria, 0, CORES_CATEGORIA.size() - 1)]
	_pulso = DURACAO_PULSO
	if jogador.is_inside_tree():
		EfeitosVisuais.onda_de_impacto(jogador.global_position + Vector3(0, 0.1, 0), 2.6, _cor_pulso, 0.45, 1.6)
		EfeitosVisuais.particulas(jogador.global_position + Vector3(0, 1.0, 0), _cor_pulso, 16, 4.0, 0.12, 0.6, -2.0, true)


func _process(delta: float) -> void:
	_tempo += delta
	if _serra:
		_serra.rotation.x = fmod(_serra.rotation.x + delta * (9.0 + jogador.velocidade_horizontal() * 1.5), TAU)
	if _aura:
		_aura.visible = jogador.no_skate and jogador.is_on_floor() and not (jogador.estado == Jogador.Estado.MORTO)
		var s := 1.0 + sin(_tempo * 4.0) * 0.06
		_aura.scale = Vector3(s, 0.08, s)
	_brilhar_o_shape(delta)
	if _faiscas:
		_faiscas.emitting = not (jogador.estado == Jogador.Estado.MORTO)
	if _pulso > 0.0:
		_pulso = maxf(_pulso - delta, 0.0)
		var k := _pulso / DURACAO_PULSO
		_rig.definir_tinta(Color.WHITE.lerp(_cor_pulso, k * 0.8))
		_rig.definir_brilho(k * 0.9)
		if _pulso <= 0.0:
			_rig.definir_tinta(Color.WHITE)
			_rig.definir_brilho(0.0)


## Halo embaixo do shape na cor do skatista: nasce apagado e acende com a força da corrida.
func _brilhar_o_shape(delta: float) -> void:
	var forca := jogador.atributos.forca if jogador.atributos else 0.0
	if _halo == null:
		if forca < 0.12:
			return
		_halo = MeshInstance3D.new()
		_halo.name = "BrilhoDoShape"
		var folha := PlaneMesh.new()
		folha.size = Vector2(0.62, 1.3)
		_halo.mesh = folha
		var sombreador := Shader.new()
		sombreador.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 cor : source_color;
uniform float forca = 0.0;
void fragment() {
	float d = length((UV - vec2(0.5)) * 2.0);
	ALBEDO = cor.rgb * forca;
	ALPHA = clamp(1.0 - d, 0.0, 1.0);
}"""
		var material := ShaderMaterial.new()
		material.shader = sombreador
		material.set_shader_parameter("cor", jogador.efeitos_de_manobra.cor_do_skatista())
		_halo.material_override = material
		_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_halo.position = Vector3(0, 0.05, 0)
		_no_skate.add_child(_halo)
	_forca_do_halo = move_toward(_forca_do_halo, forca, delta * 0.4)
	(_halo.material_override as ShaderMaterial).set_shader_parameter("forca", _forca_do_halo * (0.95 + 0.15 * sin(_tempo * 5.0)))


## Quantas peças (nós) a melhoria tem agora (para os testes).
func quantidade_de_pecas(id: String) -> int:
	return (_pecas.get(id, []) as Array).size()


func tem_aura() -> bool:
	return _aura != null and _aura.get_parent() != null


# --- Montagem --------------------------------------------------------------------------------
func _reconstruir(id: String, animar: bool) -> void:
	for no in _pecas.get(id, []):
		if is_instance_valid(no):
			if no is GeometryInstance3D:
				_rig.malhas.erase(no)
			no.queue_free()
	if id == "giro_mortal":
		_serra = null
	var nivel := Corrida.nivel_da_melhoria(id)
	var novos: Array = []
	if nivel > 0:
		_construtor.skate_modelo = _animacoes.skate_modelo
		novos = _construtor.construir(id, nivel)
		if id == "giro_mortal":
			_serra = _construtor.serra
	_pecas[id] = novos
	if animar:
		for no in novos:
			var alvo: Vector3 = (no as Node3D).scale
			(no as Node3D).scale = alvo * 0.05
			var tween := (no as Node3D).create_tween()
			tween.tween_property(no, "scale", alvo * 1.35, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(no, "scale", alvo, 0.18)


# --- Aura (muitas melhorias) -----------------------------------------------------------------
func _atualizar_aura() -> void:
	var total := 0
	var por_categoria := [0, 0, 0, 0, 0]
	for id in Corrida.melhorias:
		var nivel := Corrida.nivel_da_melhoria(id)
		var dados := BancoDeDados.melhoria(StringName(id))
		if dados == null or nivel <= 0:
			continue
		total += nivel
		por_categoria[clampi(dados.categoria, 0, 4)] += nivel
	var dominante := 0
	for i in por_categoria.size():
		if por_categoria[i] > por_categoria[dominante]:
			dominante = i
	var cor: Color = CORES_CATEGORIA[dominante]
	if total >= NIVEIS_AURA:
		if _aura == null:
			# Anel achatado em volta do skate (não um disco cheio: o chão continua visível).
			_aura = MeshInstance3D.new()
			_aura.name = "Aura"
			var anel := TorusMesh.new()
			anel.inner_radius = 0.66
			anel.outer_radius = 0.74
			anel.rings = 20
			anel.ring_segments = 4
			_aura.mesh = anel
			_aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_aura.position = Vector3(0, 0.03, 0)
			_animacoes.visual.add_child(_aura)
		var intensidade := clampf(0.3 + (total - NIVEIS_AURA) * 0.02, 0.3, 0.6)
		_aura.material_override = Materiais.translucido(Color(cor.r, cor.g, cor.b, intensidade))
	if total >= NIVEIS_FAISCAS:
		if _faiscas == null:
			_faiscas = PecasDasMelhorias.particulas(cor, 10, 0.8, 0.05)
			_faiscas.name = "FaiscasDePoder"
			_faiscas.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			_faiscas.emission_sphere_radius = 0.55
			_faiscas.position = Vector3(0, 1.0, 0)
			_faiscas.gravity = Vector3(0, 1.2, 0)
			_animacoes.visual.add_child(_faiscas)
		_faiscas.amount = clampi(8 + (total - NIVEIS_FAISCAS), 8, 24)
		_faiscas.color = cor
