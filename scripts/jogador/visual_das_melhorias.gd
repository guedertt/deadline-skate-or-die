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
const OURO := Color(1.0, 0.78, 0.22)
const FERRO := Color(0.46, 0.48, 0.52)
const PRATA := Color(0.78, 0.8, 0.84)
const BORRACHA := Color(0.12, 0.12, 0.13)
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
	for id in Corrida.melhorias:
		_reconstruir(String(id), false)
	_atualizar_aura()
	Eventos.melhoria_escolhida.connect(_ao_escolher)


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
		novos = _construir(id, nivel)
	_pecas[id] = novos
	if animar:
		for no in novos:
			var alvo: Vector3 = (no as Node3D).scale
			(no as Node3D).scale = alvo * 0.05
			var tween := (no as Node3D).create_tween()
			tween.tween_property(no, "scale", alvo * 1.35, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(no, "scale", alvo, 0.18)


## Peça presa a um osso (malha em coordenadas do modelo em repouso).
func _no_osso(osso: String, m: MalhaLowPoly, material: Material = null) -> MeshInstance3D:
	var instancia := _rig.adicionar_malha_no_osso(osso, m.construir(), material)
	instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instancia


## Peça presa ao skate (coordenadas do skate: origem no chão, nariz em +Z).
func _no_skate_malha(m: MalhaLowPoly, material: Material = null) -> MeshInstance3D:
	var instancia := MeshInstance3D.new()
	instancia.mesh = m.construir()
	instancia.material_override = material if material else Materiais.personagem()
	instancia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_no_skate.add_child(instancia)
	return instancia


func _construir(id: String, n: int) -> Array:
	var c := _rig.cabeca.get_center()
	var r := _rig.cabeca.size * 0.5
	var topo := _rig.cabeca.end.y
	var olhos := _rig.olhos
	var testa := olhos.y + 0.04
	var capacete := Corrida.nivel_da_melhoria("capacete_rachado") > 0
	var sk := _medidas_do_skate()
	var roda_x: float = sk["roda_x"]
	var eixo_z: float = sk["eixo_z"]
	var lista: Array = []
	match id:
		"capacete_rachado":
			# Capacete de skate: branco rachado → adesivos → faixa dourada.
			var m := MalhaLowPoly.new()
			var cor := Color(0.94, 0.93, 0.88) if n < 5 else Color(0.85, 0.12, 0.16)
			var raios := Vector3(r.x * 1.34, topo - testa + 0.05, r.z * 1.26)
			var centro := Vector3(0, testa + 0.012, c.z - 0.008)
			_cupula(m, centro, raios, cor, 12, 4)
			m.base = Transform3D(Basis.from_scale(Vector3(raios.x, 1.0, raios.z)), Vector3(0, 0, centro.z))
			m.cilindro(Vector3(0, centro.y - 0.022, 0), 1.0, 0.024, 12, cor.darkened(0.15))
			m.base = Transform3D.IDENTITY
			# Rachaduras.
			var lateral := Vector3(raios.x * 0.93, centro.y + 0.05, c.z + 0.02)
			m.viga(lateral, lateral + Vector3(0.012, 0.03, -0.03), Vector2(0.006, 0.006), BORRACHA)
			m.viga(lateral + Vector3(0.012, 0.03, -0.03), lateral + Vector3(0.0, 0.055, -0.045), Vector2(0.006, 0.006), BORRACHA)
			if n >= 2:
				m.caixa(Vector3(-raios.x * 0.72, centro.y + raios.y * 0.55, c.z + 0.03), Vector3(0.012, 0.04, 0.05), Color(1.0, 0.3, 0.6), Vector3(0, 0, 40))
			if n >= 3:
				m.caixa(Vector3(0.0, centro.y + raios.y * 0.72, c.z + raios.z * 0.66), Vector3(0.05, 0.012, 0.035), Color(0.25, 0.9, 1.0), Vector3(-40, 0, 0))
			if n >= 4:
				for i in 5:
					var a := lerpf(-1.25, 1.25, float(i) / 4.0)
					m.caixa(Vector3(0, centro.y + cos(a) * raios.y + 0.002, c.z + sin(a) * raios.z), Vector3(0.03, 0.01, 0.045), OURO, Vector3(-rad_to_deg(a), 0, 0))
			lista.append(_no_osso("Head", m))
		"olho_de_lince":
			# Óculos de proteção na testa com lentes verdes que brilham mais a cada nível.
			var m := MalhaLowPoly.new()
			var escala := 1.4 if capacete else 1.26
			var y := testa + (0.004 if capacete else 0.012)
			m.base = Transform3D(Basis.from_scale(Vector3(r.x * escala, 1.0, r.z * (escala - 0.04))), Vector3(0, 0, c.z))
			m.cilindro(Vector3(0, y - 0.012, 0), 1.0, 0.024, 12, BORRACHA)
			m.base = Transform3D.IDENTITY
			var frente_z := c.z + r.z * (escala - 0.04) + 0.008
			for lado in [1.0, -1.0]:
				m.cilindro(Vector3(0.036 * lado, y, frente_z - 0.012), 0.03, 0.03, 8, Color(0.3, 0.3, 0.32), Vector3(90, 0, 0))
			lista.append(_no_osso("Head", m))
			var lentes := MalhaLowPoly.new()
			for lado in [1.0, -1.0]:
				lentes.cilindro(Vector3(0.036 * lado, y, frente_z + 0.019), 0.022, 0.004, 8, Color(0.4, 1.0, 0.45), Vector3(90, 0, 0))
			lista.append(_no_osso("Head", lentes, Materiais.brilhante(Color(0.4, 1.0, 0.45), 0.6 + 0.35 * n)))
		"leitura_de_rua":
			# Óculos redondos de leitura.
			var m := MalhaLowPoly.new()
			var z := olhos.z + 0.022
			for lado in [1.0, -1.0]:
				m.tubo(Vector3(0.034 * lado, olhos.y, z), 0.024, 0.018, 0.008, 10, Color(0.15, 0.1, 0.08), Vector3(90, 0, 0))
				m.viga(Vector3(0.058 * lado, olhos.y + 0.004, z), Vector3(r.x * 1.02 * lado, olhos.y + 0.012, c.z), Vector2(0.006, 0.006), Color(0.15, 0.1, 0.08))
			m.viga(Vector3(-0.011, olhos.y + 0.004, z), Vector3(0.011, olhos.y + 0.004, z), Vector2(0.006, 0.006), Color(0.15, 0.1, 0.08))
			lista.append(_no_osso("Head", m))
			if n >= 3:
				var lentes := MalhaLowPoly.new()
				for lado in [1.0, -1.0]:
					lentes.cilindro(Vector3(0.034 * lado, olhos.y, z - 0.002), 0.019, 0.002, 10, Color(0.6, 0.85, 1.0), Vector3(90, 0, 0))
				lista.append(_no_osso("Head", lentes, Materiais.brilhante(Color(0.6, 0.85, 1.0), 0.5)))
		"estilo_lendario":
			# Coroa torta no topo da cabeça; as pedras brilham a partir do nível 3.
			var m := MalhaLowPoly.new()
			var y := topo + (0.045 if capacete else 0.0) - 0.015
			var raio := r.x * (0.62 + 0.05 * n)
			var t := Transform3D(Basis.from_euler(Vector3(0, 0, deg_to_rad(-12))), Vector3(0.01, y, c.z - 0.01))
			m.base = t
			m.tubo(Vector3.ZERO, raio, raio - 0.008, 0.035, 10, OURO)
			for i in 5:
				var a := TAU * float(i) / 5.0
				m.cilindro(Vector3(cos(a) * raio * 0.94, 0.03, sin(a) * raio * 0.94), 0.014, 0.035 + 0.004 * n, 4, OURO, Vector3.ZERO, 0.0)
			m.base = Transform3D.IDENTITY
			lista.append(_no_osso("Head", m))
			var pedras := MalhaLowPoly.new()
			pedras.base = t
			for i in 5:
				var a := TAU * (float(i) + 0.5) / 5.0
				pedras.esfera(Vector3(cos(a) * raio, 0.017, sin(a) * raio), Vector3(0.009, 0.009, 0.009), Color(1.0, 0.25, 0.5) if i % 2 == 0 else Color(0.3, 0.8, 1.0), 4, 3)
			lista.append(_no_osso("Head", pedras, Materiais.brilhante(Color.WHITE, 1.4) if n >= 3 else null))
		"corrente_de_combos":
			# Corrente dourada no pescoço; engrossa e ganha pingente.
			var m := MalhaLowPoly.new()
			var elos := 18
			var grossura := 0.011 + 0.002 * n
			var pontos: Array[Vector3] = []
			for i in elos:
				var a := TAU * float(i) / float(elos)
				pontos.append(Vector3(sin(a) * 0.12, 1.515 - cos(a) * 0.06, 0.008 + cos(a) * 0.112))
			for i in elos:
				m.viga(pontos[i], pontos[(i + 1) % elos], Vector2(grossura, grossura * (0.6 if i % 2 == 0 else 1.0)), OURO if i % 2 == 0 else OURO.darkened(0.15))
			if n >= 3:
				var frente: Vector3 = pontos[0]
				m.viga(frente, frente + Vector3(0, -0.04, 0.006), Vector2(0.008, 0.008), OURO)
				m.cilindro(frente + Vector3(0, -0.085, 0.012), 0.032, 0.012, 8, OURO, Vector3(90, 0, 0))
				m.caixa(frente + Vector3(0, -0.068, 0.02), Vector3(0.022, 0.03, 0.006), Color(1.0, 0.3, 0.5))
			lista.append(_no_osso("spine_03", m))
		"trevo_podre":
			# Broche de trevo de quatro folhas (verde-podre) no peito.
			var m := MalhaLowPoly.new()
			var centro := Vector3(0.085, 1.37, 0.124)
			var cor := Color(0.45, 0.85, 0.25).lerp(Color(0.6, 0.75, 0.15), 0.1 * n)
			for i in 4:
				var a := TAU * float(i) / 4.0 + PI * 0.25
				m.esfera(centro + Vector3(cos(a) * 0.017, sin(a) * 0.017, 0.006), Vector3(0.016, 0.016, 0.007), cor, 6, 3)
			m.viga(centro, centro + Vector3(0.012, -0.035, 0.006), Vector2(0.005, 0.005), cor.darkened(0.3))
			lista.append(_no_osso("spine_03", m, Materiais.brilhante(cor, 0.5) if n >= 3 else null))
		"escudo_de_bueiro":
			# Tampa de bueiro presa no antebraço esquerdo (escudo).
			var m := MalhaLowPoly.new()
			var raio := 0.085 + 0.008 * n
			var t := Transform3D(Basis.IDENTITY, Vector3(0.56, 1.503, -0.075))
			m.base = t
			m.cilindro(Vector3.ZERO, raio, 0.016, 10, FERRO)
			for i in 3:
				var d := (float(i) - 1.0) * raio * 0.5
				m.caixa(Vector3(d, 0.018, 0), Vector3(0.008, 0.006, raio * 1.6), FERRO.darkened(0.35))
				m.caixa(Vector3(0, 0.018, d), Vector3(raio * 1.6, 0.006, 0.008), FERRO.darkened(0.35))
			if n >= 3:
				m.tubo(Vector3(0, 0.0, 0), raio + 0.008, raio - 0.004, 0.022, 10, OURO.darkened(0.2))
			m.base = Transform3D.IDENTITY
			lista.append(_no_osso("lowerarm_l", m))
		"lixa_afiada":
			# Munhequeiras com espinhos (mais espinhos por nível).
			for lado in [1.0, -1.0]:
				var m := MalhaLowPoly.new()
				var centro := Vector3(0.665 * lado, 1.445, -0.074)
				m.cilindro(centro - Vector3(0.026, 0, 0), 0.053, 0.052, 10, BORRACHA, Vector3(0, 0, -90))
				var espinhos := mini(3 + n, 10)
				for i in espinhos:
					var a := TAU * float(i) / float(espinhos)
					var direcao := Vector3(0, cos(a), sin(a))
					m.cilindro(centro + direcao * 0.048, 0.012, 0.03 + 0.003 * n, 4, PRATA if n < 6 else OURO, _euler_para(direcao), 0.0)
				lista.append(_no_osso("lowerarm_l" if lado > 0 else "lowerarm_r", m))
		"folego_de_combo":
			# Relógio digital no pulso direito (tela brilha).
			var m := MalhaLowPoly.new()
			var centro := Vector3(-0.6, 1.445, -0.074)
			m.cilindro(centro - Vector3(0.015, 0, 0), 0.05, 0.03, 10, Color(0.2, 0.75, 0.9), Vector3(0, 0, -90))
			m.caixa(centro + Vector3(0, 0.05, 0), Vector3(0.04, 0.014, 0.05), BORRACHA)
			lista.append(_no_osso("lowerarm_r", m))
			var tela := MalhaLowPoly.new()
			tela.caixa(centro + Vector3(0, 0.058, 0), Vector3(0.03, 0.004, 0.038), Color(0.4, 1.0, 0.6))
			lista.append(_no_osso("lowerarm_r", tela, Materiais.brilhante(Color(0.4, 1.0, 0.6), 0.6 + 0.2 * n)))
		"pancada_brutal":
			# Mãos enfaixadas (fita branca; vermelha nos níveis altos).
			for lado in [1.0, -1.0]:
				var m := MalhaLowPoly.new()
				var cor := Color(0.95, 0.94, 0.9) if n < 4 else Color(0.85, 0.15, 0.15)
				var base := Vector3(0.725 * lado, 1.447, -0.07)
				m.base = Transform3D(Basis.from_scale(Vector3(1.0, 0.62, 1.0)), base)
				for faixa in mini(2 + n / 2, 4):
					m.cilindro(Vector3(0.018 * faixa * lado - 0.005 * lado, 0, 0), 0.05, 0.014, 8, cor.darkened(0.06 * (faixa % 2)), Vector3(0, 0, -90 * lado))
				m.base = Transform3D.IDENTITY
				lista.append(_no_osso("hand_l" if lado > 0 else "hand_r", m))
		"impacto_amplo":
			# Ombreiras (crescem com o nível).
			for lado in [1.0, -1.0]:
				var m := MalhaLowPoly.new()
				var tamanho := 1.0 + 0.05 * n
				var centro := Vector3(0.2 * lado, 1.475, -0.065)
				var raios := Vector3(0.068, 0.048, 0.08) * tamanho
				_cupula(m, centro, raios, Color(0.9, 0.2, 0.25), 8, 3)
				m.caixa(centro + Vector3(0, raios.y * 0.9, 0), Vector3(0.018, 0.012, raios.z * 1.1), Color(0.95, 0.95, 0.95))
				lista.append(_no_osso("upperarm_l" if lado > 0 else "upperarm_r", m))
		"joelheiras":
			# Joelheiras (cotoveleiras a partir do nível 3).
			for lado in [1.0, -1.0]:
				var m := MalhaLowPoly.new()
				var cor := Color(0.16, 0.16, 0.2)
				var tampa := Color(0.95, 0.3, 0.2) if n < 5 else OURO
				m.base = Transform3D(Basis.from_scale(Vector3(0.062, 1.0, 0.086)), Vector3(0.123 * lado, 0, -0.05))
				m.cilindro(Vector3(0, 0.49, 0), 1.0, 0.09, 8, cor)
				m.base = Transform3D.IDENTITY
				m.caixa(Vector3(0.123 * lado, 0.53, 0.036), Vector3(0.085, 0.09, 0.03), tampa, Vector3(-6, 0, 0))
				lista.append(_no_osso("calf_l" if lado > 0 else "calf_r", m))
				if n >= 3:
					var cotovelo := MalhaLowPoly.new()
					cotovelo.base = Transform3D(Basis.from_scale(Vector3(1.0, 0.07, 0.07)), Vector3(0.463 * lado, 1.445, -0.085))
					cotovelo.cilindro(Vector3(-0.03 * lado, 0, 0), 1.0, 0.06, 8, cor, Vector3(0, 0, -90 * lado))
					cotovelo.base = Transform3D.IDENTITY
					cotovelo.caixa(Vector3(0.463 * lado, 1.445, -0.152), Vector3(0.07, 0.07, 0.025), tampa)
					lista.append(_no_osso("lowerarm_l" if lado > 0 else "lowerarm_r", cotovelo))
		"remada_forte":
			# Polainas listradas nas canelas.
			for lado in [1.0, -1.0]:
				var m := MalhaLowPoly.new()
				m.base = Transform3D(Basis.from_scale(Vector3(0.05, 1.0, 0.064)), Vector3(0.1285 * lado, 0, -0.088))
				var faixas := 4 + mini(n, 4)
				for i in faixas:
					var cor := Color(1.0, 0.35, 0.65) if i % 2 == 0 else Color(0.25, 0.9, 1.0)
					m.cilindro(Vector3(0, 0.12 + i * 0.03, 0), 1.0 + i * 0.03, 0.03, 8, cor)
				m.base = Transform3D.IDENTITY
				lista.append(_no_osso("calf_l" if lado > 0 else "calf_r", m))
		"pe_de_borracha":
			# Solado grosso de borracha verde.
			for lado in [1.0, -1.0]:
				var m := MalhaLowPoly.new()
				var cor := Color(0.35, 0.9, 0.35).lerp(Color(1.0, 0.85, 0.2), 0.12 * n)
				m.caixa(Vector3(0.131 * lado, 0.014 + 0.001 * n, -0.006), Vector3(0.104, 0.022 + 0.002 * n, 0.27), cor)
				lista.append(_no_osso("foot_l" if lado > 0 else "foot_r", m))
		"aterrissagem_sismica":
			# Biqueira de aço (e rebites) na ponta do tênis.
			for lado in [1.0, -1.0]:
				var m := MalhaLowPoly.new()
				var centro := Vector3(0.131 * lado, 0.05, 0.095)
				_cupula(m, centro - Vector3(0, 0.02, 0), Vector3(0.053, 0.045, 0.042 + 0.002 * n), FERRO, 8, 3)
				for i in mini(n, 3):
					m.esfera(centro + Vector3((float(i) - 1.0) * 0.025, 0.025, 0.035), Vector3(0.007, 0.007, 0.007), PRATA, 4, 3)
				lista.append(_no_osso("foot_l" if lado > 0 else "foot_r", m))
		"pes_ligeiros":
			# Asinhas nos calcanhares (tênis alado).
			for lado in [1.0, -1.0]:
				var m := MalhaLowPoly.new()
				var raiz := Vector3(0.185 * lado, 0.085, -0.1)
				for pena in 3:
					var ponta := raiz + Vector3((0.035 + pena * 0.004) * lado, 0.05 + pena * 0.025 + 0.006 * n, -0.07 + pena * 0.012)
					m.viga(raiz + Vector3(0, 0, pena * 0.02), ponta, Vector2(0.008, 0.03 - pena * 0.005), Color(1.0, 0.98, 0.9))
				lista.append(_no_osso("foot_l" if lado > 0 else "foot_r", m))
		"energetico":
			# Latinha de energético presa nas costas da cintura (borbulha nos níveis altos).
			var m := MalhaLowPoly.new()
			var centro := Vector3(-0.12, 0.93, -0.175)
			m.cilindro(centro - Vector3(0, 0.055, 0), 0.032, 0.11, 8, Color(0.3, 0.95, 0.3))
			m.cilindro(centro - Vector3(0, 0.01, 0), 0.033, 0.02, 8, Color(0.1, 0.1, 0.1))
			m.cilindro(centro + Vector3(0, 0.055, 0), 0.026, 0.008, 8, PRATA)
			m.caixa(centro + Vector3(0, 0.0, 0.03), Vector3(0.05, 0.11, 0.012), BORRACHA)
			lista.append(_no_osso("pelvis", m))
			if n >= 3:
				var bolhas := _particulas(Color(0.45, 1.0, 0.4), 4 + n, 0.7, 0.05)
				bolhas.position = centro + Vector3(0, 0.07, 0)
				bolhas.direction = Vector3.UP
				bolhas.initial_velocity_min = 0.3
				bolhas.initial_velocity_max = 0.6
				_rig.anexo("pelvis").add_child(bolhas)
				lista.append(bolhas)
		"olho_grande":
			# Pochete amarela cheia de latinhas.
			var m := MalhaLowPoly.new()
			var tamanho := 1.0 + 0.06 * n
			m.base = Transform3D(Basis.from_scale(Vector3(0.18, 1.0, 0.12)), Vector3(0, 0, -0.03))
			m.cilindro(Vector3(0, 0.955, 0), 1.0, 0.025, 10, BORRACHA)
			m.base = Transform3D.IDENTITY
			m.caixa(Vector3(0, 0.95, 0.105), Vector3(0.19, 0.085, 0.06) * tamanho, Color(1.0, 0.82, 0.2))
			m.caixa(Vector3(0, 0.965, 0.14), Vector3(0.17, 0.008, 0.008) * tamanho, BORRACHA)
			for i in mini(n, 4):
				m.cilindro(Vector3(-0.05 + i * 0.033, 0.99 * tamanho, 0.11), 0.009, 0.03, 6, PRATA)
			lista.append(_no_osso("pelvis", m))
		"ima_de_geladeira":
			# Ímã de ferradura pendurado no quadril esquerdo.
			var m := MalhaLowPoly.new()
			var tamanho := 1.0 + 0.1 * n
			var topo_ima := Vector3(0.19, 0.92, 0.0)
			var pontos: Array[Vector3] = []
			for i in 7:
				var a := PI * float(i) / 6.0
				pontos.append(topo_ima + Vector3(0, -0.02 + sin(a) * 0.025 * tamanho, cos(a) * 0.035 * tamanho))
			for i in 6:
				m.viga(pontos[i], pontos[i + 1], Vector2(0.018, 0.022) * tamanho, Color(0.9, 0.12, 0.12))
			for lado in [1.0, -1.0]:
				var base := topo_ima + Vector3(0, -0.02, 0.035 * lado * tamanho)
				m.viga(base, base + Vector3(0, -0.05 * tamanho, 0), Vector2(0.02, 0.022) * tamanho, Color(0.9, 0.12, 0.12))
				m.caixa(base + Vector3(0, -0.06 * tamanho, 0), Vector3(0.022, 0.022, 0.024) * tamanho, PRATA)
			lista.append(_no_osso("pelvis", m))
		"trucks_soltos":
			# Chave de boca pendurada no cinto (lado direito).
			var m := MalhaLowPoly.new()
			var cima := Vector3(-0.19, 0.93, 0.03)
			var baixo := cima + Vector3(-0.012, -0.12 - 0.01 * n, 0.0)
			m.viga(cima, baixo, Vector2(0.012, 0.02), PRATA)
			m.tubo(cima + Vector3(0, -0.004, 0), 0.022, 0.012, 0.012, 8, PRATA, Vector3(0, 0, 90))
			m.tubo(baixo + Vector3(0, -0.012, 0), 0.02, 0.011, 0.012, 6, PRATA, Vector3(0, 0, 90))
			lista.append(_no_osso("pelvis", m))
			# Luva de slide com disco ("puck") na palma.
			for lado_da_mao in [1.0, -1.0]:
				var luva := MalhaLowPoly.new()
				luva.cilindro(Vector3(0.78 * lado_da_mao, 1.41, -0.07), 0.04 + 0.004 * n, 0.014, 8, Color(1.0, 0.55, 0.1) if n >= 2 else Color(0.92, 0.92, 0.92))
				lista.append(_no_osso("hand_l" if lado_da_mao > 0 else "hand_r", luva))
		"mola_no_shape":
			# Molas embaixo do shape.
			var m := MalhaLowPoly.new()
			var cor := PRATA if n < 3 else Color(1.0, 0.82, 0.2)
			for z in [-eixo_z * 1.65, eixo_z * 1.65]:
				var voltas := 3 + mini(n, 3)
				var anterior := Vector3(0.025, 0.137, z)
				for i in range(1, voltas * 6 + 1):
					var a := TAU * float(i) / 6.0
					var ponto := Vector3(cos(a) * 0.025, 0.137 - 0.075 * float(i) / float(voltas * 6), z + sin(a) * 0.025)
					m.viga(anterior, ponto, Vector2(0.007, 0.007), cor)
					anterior = ponto
			lista.append(_no_skate_malha(m))
			# Asinhas nas costas: crescem a cada nível.
			var asas := MalhaLowPoly.new()
			var envergadura := 0.16 + 0.05 * n
			var cor_da_asa := Color(0.95, 0.97, 1.0)
			for lado_da_asa in [1.0, -1.0]:
				var raiz := Vector3(0.05 * lado_da_asa, 1.4, -0.165)
				for pena in 3:
					var comprimento := envergadura * (1.0 - pena * 0.2)
					var ponta := raiz + Vector3(comprimento * lado_da_asa, 0.09 - pena * 0.06, -0.05 - pena * 0.01)
					var corp := cor_da_asa if pena != 1 else CORES_CATEGORIA[0].lerp(cor_da_asa, 0.5)
					asas.viga(raiz + Vector3(0, -pena * 0.025, 0), ponta, Vector2(0.05 - pena * 0.008, 0.012), corp)
			lista.append(_no_osso("spine_03", asas))
		"giro_mortal":
			# Serra circular girando na frente do nariz do skate.
			var eixo := Node3D.new()
			var nariz: float = sk["nariz_z"]
			eixo.position = Vector3(0, 0.2, nariz + 0.06)
			_no_skate.add_child(eixo)
			var m := MalhaLowPoly.new()
			var raio := 0.05 + 0.006 * n
			m.cilindro(Vector3(-0.004, 0, 0), raio, 0.008, 12, PRATA, Vector3(0, 0, -90))
			for i in 12:
				var a := TAU * float(i) / 12.0
				var direcao := Vector3(0, cos(a), sin(a))
				var tangente := Vector3(0, -sin(a), cos(a))
				m.triangulo(direcao * raio + tangente * 0.012, direcao * raio - tangente * 0.012, direcao * (raio + 0.02) + tangente * 0.012, PRATA.darkened(0.1))
				m.triangulo(direcao * raio + tangente * 0.012, direcao * (raio + 0.02) + tangente * 0.012, direcao * raio - tangente * 0.012, PRATA.darkened(0.1))
			m.cilindro(Vector3(-0.01, 0, 0), 0.015, 0.02, 6, Color(0.9, 0.15, 0.15), Vector3(0, 0, -90))
			var serra := MeshInstance3D.new()
			serra.mesh = m.construir()
			serra.material_override = Materiais.personagem()
			serra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			eixo.add_child(serra)
			var suporte := MalhaLowPoly.new()
			suporte.viga(Vector3(0.012, 0.16, nariz - 0.04), Vector3(0.012, 0.2, nariz + 0.06), Vector2(0.01, 0.012), FERRO)
			suporte.viga(Vector3(-0.012, 0.16, nariz - 0.04), Vector3(-0.012, 0.2, nariz + 0.06), Vector2(0.01, 0.012), FERRO)
			lista.append(_no_skate_malha(suporte))
			lista.append(eixo)
			_serra = serra
		"nitro_punk":
			# Tanque de nitro embaixo da rabeta, com bico azul aceso.
			var m := MalhaLowPoly.new()
			var raio := 0.028 + 0.003 * n
			m.cilindro(Vector3(0, 0.105, -0.3), raio, 0.12, 8, Color(0.9, 0.15, 0.12), Vector3(-90, 0, 0))
			m.caixa(Vector3(0, 0.105, -0.36), Vector3(raio * 2.2, 0.012, 0.015), PRATA)
			m.caixa(Vector3(0, 0.105, -0.32), Vector3(raio * 2.2, 0.012, 0.015), PRATA)
			lista.append(_no_skate_malha(m))
			var bico := MalhaLowPoly.new()
			bico.cilindro(Vector3(0, 0.105, -0.42), raio * 0.75, 0.025, 8, Color(0.3, 0.7, 1.0), Vector3(-90, 0, 0), raio * 1.1)
			lista.append(_no_skate_malha(bico, Materiais.brilhante(Color(0.3, 0.7, 1.0), 1.0 + 0.4 * n)))
		"rastro_de_borracha":
			# Rodas de trás em brasa, com fumacinha de borracha queimada.
			var m := MalhaLowPoly.new()
			for lado in [-1.0, 1.0]:
				m.tubo(Vector3(roda_x * lado, ConstrutorDeSkate.RAIO_RODA, -eixo_z), ConstrutorDeSkate.RAIO_RODA + 0.006, ConstrutorDeSkate.RAIO_RODA - 0.008, 0.03, 10, Color(1.0, 0.35, 0.08), Vector3(0, 0, 90))
			lista.append(_no_skate_malha(m, Materiais.brilhante(Color(1.0, 0.35, 0.08), 0.7 + 0.5 * n)))
			var fumaca := _particulas(Color(0.12, 0.11, 0.1, 0.8), 3 + 2 * n, 0.5, 0.06)
			fumaca.position = Vector3(0, 0.03, -eixo_z)
			fumaca.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			fumaca.emission_box_extents = Vector3(roda_x, 0.01, 0.02)
			fumaca.gravity = Vector3(0, 0.8, 0)
			_no_skate.add_child(fumaca)
			lista.append(fumaca)
		"roda_reserva":
			# Rodinhas de skate penduradas no cinto por um cadarço, uma por nível.
			var m := MalhaLowPoly.new()
			for i in n:
				var centro := Vector3(-0.17 + 0.07 * i, 0.86 - 0.02 * i, 0.12)
				m.viga(centro + Vector3(0, 0.1, -0.01), centro, Vector2(0.012, 0.012), Color(0.9, 0.88, 0.8))
				m.cilindro(centro + Vector3(0, -0.03, -0.02), 0.045, 0.045, 10, Color(0.95, 0.9, 0.7) if i == 0 else Constantes.COR_VERDE_ACIDO, Vector3(90, 0, 0))
				m.cilindro(centro + Vector3(0, -0.03, 0.022), 0.018, 0.012, 8, Color(0.4, 0.42, 0.45), Vector3(90, 0, 0))
			lista.append(_no_osso("pelvis", m))
		"freada_brusca":
			# Sapata de freio de trem aparafusada na rabeta.
			var m := MalhaLowPoly.new()
			var z_rabeta: float = sk["rabeta_z"]
			m.caixa(Vector3(0, 0.105, z_rabeta + 0.06), Vector3(0.17, 0.05 + 0.008 * n, 0.07), Color(0.72, 0.16, 0.1), Vector3(-18, 0, 0))
			m.caixa(Vector3(0, 0.14, z_rabeta + 0.075), Vector3(0.05, 0.05, 0.04), Color(0.4, 0.42, 0.45))
			for lado in [-1.0, 1.0]:
				m.cilindro(Vector3(0.055 * lado, 0.132 + 0.004 * n, z_rabeta + 0.06), 0.012, 0.02, 6, Color(0.75, 0.75, 0.78))
			lista.append(_no_skate_malha(m))
		"rodas_eletricas":
			# Aros azuis acesos e faíscas nas rodas.
			var m := MalhaLowPoly.new()
			for z in [-eixo_z, eixo_z]:
				for lado in [-1.0, 1.0]:
					m.tubo(Vector3(roda_x * lado + 0.004, ConstrutorDeSkate.RAIO_RODA, z), ConstrutorDeSkate.RAIO_RODA + 0.004, ConstrutorDeSkate.RAIO_RODA - 0.014, 0.008, 10, Color(0.45, 0.8, 1.0), Vector3(0, 0, 90))
			lista.append(_no_skate_malha(m, Materiais.brilhante(Color(0.45, 0.8, 1.0), 1.0 + 0.3 * n)))
			var faiscas := _particulas(Color(0.55, 0.85, 1.0), 4 + 2 * n, 0.25, 0.03)
			faiscas.position = Vector3(0, 0.02, 0)
			faiscas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			faiscas.emission_box_extents = Vector3(roda_x, 0.01, eixo_z)
			faiscas.spread = 80.0
			faiscas.initial_velocity_min = 0.8
			faiscas.initial_velocity_max = 1.8
			faiscas.gravity = Vector3(0, -4.0, 0)
			_no_skate.add_child(faiscas)
			lista.append(faiscas)
		"rolamentos_turbinados":
			# Calotas laranja acesas no centro das rodas.
			var m := MalhaLowPoly.new()
			for z in [-eixo_z, eixo_z]:
				for lado in [-1.0, 1.0]:
					m.cilindro(Vector3((roda_x - 0.002) * lado, ConstrutorDeSkate.RAIO_RODA, z), 0.016 + 0.002 * n, 0.01, 6, Color(1.0, 0.55, 0.15), Vector3(0, 0, -90 * lado))
			lista.append(_no_skate_malha(m, Materiais.brilhante(Color(1.0, 0.55, 0.15), 0.8 + 0.3 * n)))
		"skate_flamejante":
			# Luz de fogo embaixo do shape e chamas saindo da rabeta.
			var m := MalhaLowPoly.new()
			m.caixa(Vector3(0, 0.124, -0.02), Vector3(0.16, 0.006, 0.62), Color(1.0, 0.5, 0.1))
			lista.append(_no_skate_malha(m, Materiais.brilhante(Color(1.0, 0.5, 0.1), 1.0 + 0.3 * n)))
			var fogo := _particulas(Color(1.0, 0.55, 0.12), 8 + 3 * n, 0.35, 0.07)
			fogo.position = Vector3(0, 0.2, float(sk["rabeta_z"]) + 0.03)
			fogo.direction = Vector3(0, 1, -0.4)
			fogo.spread = 25.0
			fogo.initial_velocity_min = 0.6
			fogo.initial_velocity_max = 1.4
			fogo.gravity = Vector3(0, 1.5, 0)
			var rampa := Gradient.new()
			rampa.set_color(0, Color(1.0, 0.9, 0.35, 1.0))
			rampa.add_point(0.45, Color(1.0, 0.4, 0.08, 0.9))
			rampa.set_color(2, Color(0.6, 0.05, 0.02, 0.0))
			fogo.color_ramp = rampa
			_no_skate.add_child(fogo)
			lista.append(fogo)
		_:
			lista.append_array(_construir_poder(id, n, c, r, olhos))
	return lista


## Peças dos poderes da v4 (um objeto de rua por poder, pendurado no corpo ou no skate).
func _construir_poder(id: String, n: int, c: Vector3, r: Vector3, olhos: Vector3) -> Array:
	var lista: Array = []
	var m := MalhaLowPoly.new()
	match id:
		"poder_trilha_de_gasolina":
			# Galão de gasolina vermelho preso no quadril direito.
			var centro := Vector3(-0.2, 0.92, -0.06)
			m.caixa(centro, Vector3(0.07, 0.15, 0.11), Color(0.8, 0.12, 0.1))
			m.cilindro(centro + Vector3(0, 0.075, 0.035), 0.012, 0.03, 6, Color(0.9, 0.8, 0.2))
			m.viga(centro + Vector3(0, 0.08, -0.03), centro + Vector3(0, 0.08, 0.01), Vector2(0.012, 0.012), BORRACHA)
			lista.append(_no_osso("pelvis", m))
		"poder_boombox":
			# Boombox pendurada nas costas, com os dois falantes para trás.
			var centro := Vector3(0, 1.3, -0.2)
			m.caixa(centro, Vector3(0.26, 0.13, 0.07), Color(0.12, 0.12, 0.13))
			for lado in [1.0, -1.0]:
				m.cilindro(centro + Vector3(0.07 * lado, 0, -0.035), 0.045, 0.012, 8, PRATA, Vector3(90, 0, 0))
			m.viga(centro + Vector3(-0.1, 0.08, 0), centro + Vector3(0.1, 0.08, 0), Vector2(0.012, 0.012), PRATA)
			m.caixa(centro + Vector3(0, 0.03, -0.037), Vector3(0.06, 0.02, 0.004), Color(1.0, 0.35, 0.75))
			lista.append(_no_osso("spine_03", m))
		"poder_corrente":
			# Corrente enrolada na cintura com cadeado na frente.
			var elos := 16
			for i in elos:
				var a0 := TAU * float(i) / elos
				var a1 := TAU * float(i + 1) / elos
				m.viga(Vector3(sin(a0) * 0.17, 0.97, cos(a0) * 0.13), Vector3(sin(a1) * 0.17, 0.97, cos(a1) * 0.13),
					Vector2(0.014, 0.008 if i % 2 == 0 else 0.014), PRATA if i % 2 == 0 else FERRO)
			m.caixa(Vector3(0.06, 0.93, 0.135), Vector3(0.045, 0.05, 0.02), OURO if n >= 3 else FERRO)
			lista.append(_no_osso("pelvis", m))
		"poder_latas_bomba":
			# Latas de spray presas no cinto, do lado esquerdo.
			for i in mini(1 + n, 4):
				var centro := Vector3(0.18 + 0.01 * i, 0.9, 0.06 - 0.05 * i)
				var cor: Color = Constantes.CORES_SPRAY[i % Constantes.CORES_SPRAY.size()]
				m.cilindro(centro - Vector3(0, 0.05, 0), 0.022, 0.1, 7, cor)
				m.cilindro(centro + Vector3(0, 0.05, 0), 0.014, 0.018, 6, PRATA)
			lista.append(_no_osso("pelvis", m))
		"poder_spray_toxico":
			# Máscara de gás com dois filtros verdes.
			var z := olhos.z + 0.03
			var y := olhos.y - 0.075
			m.caixa(Vector3(0, y, z - 0.01), Vector3(0.09, 0.06, 0.04), BORRACHA)
			for lado in [1.0, -1.0]:
				m.cilindro(Vector3(0.05 * lado, y - 0.01, z + 0.01), 0.026, 0.035, 8, Color(0.35, 0.75, 0.25), Vector3(60, 0, -30 * lado))
			lista.append(_no_osso("Head", m))
		"poder_corrimao_eletrico":
			# Fios descascados enrolados nos trucks do skate (amarelo e preto).
			var sk := _medidas_do_skate()
			for z in [sk["eixo_z"], -sk["eixo_z"]]:
				for k in 4:
					var x := lerpf(-0.09, 0.09, k / 3.0)
					m.cilindro(Vector3(x, 0.085, z), 0.016, 0.012, 6, Color(0.95, 0.8, 0.1) if k % 2 == 0 else BORRACHA, Vector3(0, 0, 90))
			lista.append(_no_skate_malha(m))
			if n >= 3:
				var faiscas := _particulas(Color(0.5, 0.85, 1.0), 6, 0.25, 0.04)
				faiscas.position = Vector3(0, 0.09, 0)
				faiscas.initial_velocity_min = 0.6
				faiscas.initial_velocity_max = 1.2
				faiscas.spread = 180.0
				_no_skate.add_child(faiscas)
				lista.append(faiscas)
		"poder_cachorro_punk":
			# Guia de cachorro enrolada no pulso direito.
			var centro := Vector3(-0.62, 1.445, -0.074)
			m.cilindro(centro - Vector3(0.012, 0, 0), 0.05, 0.026, 10, Color(0.85, 0.15, 0.2), Vector3(0, 0, -90))
			m.viga(centro + Vector3(0, -0.04, 0), centro + Vector3(-0.02, -0.22, 0.02), Vector2(0.012, 0.012), Color(0.85, 0.15, 0.2))
			lista.append(_no_osso("lowerarm_r", m))
		"poder_rojao":
			# Dois rojões cruzados nas costas.
			for lado in [1.0, -1.0]:
				var base := Vector3(0.1 * lado, 1.15, -0.2)
				var ponta := Vector3(-0.08 * lado, 1.6, -0.22)
				m.viga(base, ponta, Vector2(0.03, 0.03), Color(0.85, 0.15, 0.15))
				m.viga(ponta, ponta + (ponta - base).normalized() * 0.05, Vector2(0.034, 0.034), Color(0.95, 0.85, 0.3))
			lista.append(_no_osso("spine_03", m))
		"poder_shape_bumerangue":
			# Braçadeira com o adesivo de um shape no braço esquerdo.
			var centro := Vector3(0.32, 1.47, -0.07)
			m.cilindro(centro - Vector3(0.025, 0, 0), 0.058, 0.05, 10, Color(0.95, 0.75, 0.2), Vector3(0, 0, -90))
			m.caixa(centro + Vector3(0, 0.0, 0.058), Vector3(0.05, 0.015, 0.004), Color(0.85, 0.2, 0.25))
			lista.append(_no_osso("upperarm_l", m))
		"poder_camera_lenta":
			# Filmadora VHS presa no ombro direito, com a luz vermelha acesa.
			var centro := Vector3(-0.17, 1.58, 0.0)
			m.caixa(centro, Vector3(0.08, 0.08, 0.17), Color(0.15, 0.15, 0.16))
			m.cilindro(centro + Vector3(0, 0, 0.085), 0.032, 0.05, 8, BORRACHA, Vector3(90, 0, 0))
			m.caixa(centro + Vector3(0, 0.045, -0.04), Vector3(0.02, 0.01, 0.02), Color(1.0, 0.1, 0.1))
			lista.append(_no_osso("spine_03", m))
		"poder_clone_fantasma":
			# Contorno fantasma: auréola translúcida em cima da cabeça.
			m.tubo(Vector3(c.x, _rig.cabeca.end.y + 0.07, c.z), r.x * 0.9, r.x * 0.7, 0.012, 14, Color(0.55, 0.95, 1.0))
			lista.append(_no_osso("Head", m, Materiais.translucido(Color(0.55, 0.95, 1.0, 0.6), true)))
		"poder_berro_do_bode":
			# Chifres de bode saindo da cabeça (crescem com o nível).
			# Curvos para trás e para fora, com anéis escuros, como chifre de bode de verdade.
			var comprimento := 0.09 + 0.014 * n
			for lado in [1.0, -1.0]:
				var anterior := Vector3(r.x * 0.5 * lado, _rig.cabeca.end.y - 0.035, c.z + 0.01)
				for k in 5:
					var t := float(k + 1) / 5.0
					var ponto := Vector3(r.x * (0.5 + 0.55 * t) * lado, _rig.cabeca.end.y - 0.035 + comprimento * sin(t * 1.9) * 0.9,
						c.z + 0.01 - comprimento * 1.3 * t * t)
					var grossura := lerpf(0.042, 0.014, t)
					m.viga(anterior, ponto, Vector2(grossura, grossura), Color(0.88, 0.82, 0.68) if k % 2 == 0 else Color(0.66, 0.58, 0.46))
					anterior = ponto
			lista.append(_no_osso("Head", m))
		"poder_marmitas_bomba":
			# Marmita de entrega laranja presa nas costas da cintura.
			var centro := Vector3(0.1, 0.95, -0.2)
			m.caixa(centro, Vector3(0.12, 0.08, 0.1), Color(0.95, 0.4, 0.1))
			m.caixa(centro + Vector3(0, 0.045, 0), Vector3(0.125, 0.012, 0.105), Color(0.95, 0.85, 0.3))
			lista.append(_no_osso("pelvis", m))
		"poder_microfonia":
			# Mini amplificador nas costas, com grade e botão vermelho.
			var centro := Vector3(0, 1.28, -0.21)
			m.caixa(centro, Vector3(0.2, 0.16, 0.08), Color(0.1, 0.1, 0.1))
			m.caixa(centro + Vector3(0, -0.01, -0.041), Vector3(0.16, 0.1, 0.004), Color(0.3, 0.3, 0.3))
			m.cilindro(centro + Vector3(0.07, 0.065, -0.041), 0.012, 0.01, 6, Color(0.9, 0.15, 0.2), Vector3(90, 0, 0))
			lista.append(_no_osso("spine_03", m))
		"poder_ratazanas":
			# Uma ratazana sentada no ombro esquerdo.
			var centro := Vector3(0.17, 1.6, -0.01)
			m.caixa(centro, Vector3(0.07, 0.06, 0.12), Color(0.38, 0.36, 0.36))
			m.caixa(centro + Vector3(0, 0.02, 0.07), Vector3(0.05, 0.045, 0.05), Color(0.42, 0.4, 0.4))
			m.caixa(centro + Vector3(0, 0.05, 0.06), Vector3(0.07, 0.025, 0.01), Color(0.85, 0.6, 0.6))
			m.viga(centro + Vector3(0, -0.01, -0.06), centro + Vector3(0.05, -0.12, -0.1), Vector2(0.01, 0.01), Color(0.85, 0.55, 0.6))
			lista.append(_no_osso("spine_03", m))
		"poder_chuva_de_tijolos":
			# Cinto de ferramentas com tijolo e colher de pedreiro.
			m.caixa(Vector3(-0.15, 0.9, 0.08), Vector3(0.09, 0.05, 0.05), Color(0.7, 0.3, 0.2))
			m.caixa(Vector3(-0.18, 0.86, -0.02), Vector3(0.03, 0.1, 0.005), PRATA, Vector3(0, 0, 10))
			m.cilindro(Vector3(0, 0.955, 0), 1.0, 0.03, 10, Color(0.45, 0.3, 0.15))
			lista.append(_no_osso("pelvis", m))
		"fusao_inferno_de_rojao", "fusao_show_de_alta_tensao", "fusao_matilha_fantasma", "fusao_shape_acorrentado", "fusao_nuvem_quimica":
			# Fusões: um emblema que brilha no peito + partículas da cor da fusão.
			var cores := {"fusao_inferno_de_rojao": Color(1.0, 0.45, 0.1), "fusao_show_de_alta_tensao": Color(0.5, 0.85, 1.0),
				"fusao_matilha_fantasma": Color(0.55, 0.95, 1.0), "fusao_shape_acorrentado": OURO, "fusao_nuvem_quimica": Color(0.55, 1.0, 0.2)}
			var cor: Color = cores[id]
			var indice := ["fusao_inferno_de_rojao", "fusao_show_de_alta_tensao", "fusao_matilha_fantasma", "fusao_shape_acorrentado", "fusao_nuvem_quimica"].find(id)
			var centro := Vector3(-0.07 + 0.035 * indice, 1.42, 0.128)
			m.cilindro(centro, 0.022, 0.008, 6, cor, Vector3(90, 0, 0))
			lista.append(_no_osso("spine_03", m, Materiais.brilhante(cor, 1.5)))
			var chama := _particulas(cor, 6, 0.5, 0.04)
			chama.position = centro
			chama.direction = Vector3.UP
			chama.initial_velocity_min = 0.2
			chama.initial_velocity_max = 0.5
			_rig.anexo("spine_03").add_child(chama)
			lista.append(chama)
	return lista


## Onde ficam as rodas e as pontas do shape equipado (os shapes têm tamanhos diferentes).
func _medidas_do_skate() -> Dictionary:
	var medidas := {"roda_x": 0.149, "eixo_z": 0.212, "nariz_z": 0.475, "rabeta_z": -0.475}
	var modelo := _animacoes.skate_modelo
	var rodas := modelo.get_node_or_null("Rodas") as MeshInstance3D
	if rodas and rodas.mesh:
		var caixa := rodas.mesh.get_aabb()
		medidas["roda_x"] = caixa.end.x
		medidas["eixo_z"] = caixa.end.z - ConstrutorDeSkate.RAIO_RODA
	var shape := modelo.get_node_or_null("Shape") as MeshInstance3D
	if shape and shape.mesh:
		var caixa_shape := shape.mesh.get_aabb()
		medidas["nariz_z"] = caixa_shape.end.z
		medidas["rabeta_z"] = caixa_shape.position.z
	return medidas


## Partículas pequenas e baratas (coordenadas do mundo: deixam rastro ao andar).
func _particulas(cor: Color, quantidade: int, duracao: float, tamanho: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = maxi(quantidade, 2)
	p.lifetime = duracao
	p.local_coords = false
	p.mesh = Materiais.malha_particula(tamanho, true)
	p.color = cor
	p.gravity = Vector3.ZERO
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rampa := Gradient.new()
	rampa.set_color(0, Color(1, 1, 1, 1))
	rampa.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = rampa
	return p


## Meia esfera (cúpula) virada para cima, para capacete, ombreiras e biqueiras.
func _cupula(m: MalhaLowPoly, centro: Vector3, raios: Vector3, cor: Color, lados: int, aneis: int) -> void:
	for v in aneis:
		var lat0 := PI * 0.5 * float(v) / float(aneis)
		var lat1 := PI * 0.5 * float(v + 1) / float(aneis)
		for h in lados:
			var lon0 := TAU * float(h) / float(lados)
			var lon1 := TAU * float(h + 1) / float(lados)
			var p00 := centro + Vector3(cos(lat0) * cos(lon0), sin(lat0), cos(lat0) * sin(lon0)) * raios
			var p01 := centro + Vector3(cos(lat0) * cos(lon1), sin(lat0), cos(lat0) * sin(lon1)) * raios
			var p10 := centro + Vector3(cos(lat1) * cos(lon0), sin(lat1), cos(lat1) * sin(lon0)) * raios
			var p11 := centro + Vector3(cos(lat1) * cos(lon1), sin(lat1), cos(lat1) * sin(lon1)) * raios
			var fora := (p00 + p01 + p10 + p11) * 0.25 - centro
			var tom := cor.lightened(0.08 * float(v) / float(aneis))
			if v == aneis - 1:
				if (p01 - p00).cross(p10 - p00).dot(fora) < 0.0:
					m.triangulo(p00, p10, p01, tom)
				else:
					m.triangulo(p00, p01, p10, tom)
			else:
				m.quad(p00, p01, p11, p10, tom, fora)


## Rotação (graus) que leva o eixo Y local para `direcao` (espinhos, cones).
func _euler_para(direcao: Vector3) -> Vector3:
	var y := direcao.normalized()
	var x := Vector3.RIGHT if absf(y.dot(Vector3.RIGHT)) < 0.9 else Vector3.FORWARD
	var z := x.cross(y).normalized()
	x = y.cross(z).normalized()
	return Basis(x, y, z).get_euler() * (180.0 / PI)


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
			_faiscas = _particulas(cor, 10, 0.8, 0.05)
			_faiscas.name = "FaiscasDePoder"
			_faiscas.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			_faiscas.emission_sphere_radius = 0.55
			_faiscas.position = Vector3(0, 1.0, 0)
			_faiscas.gravity = Vector3(0, 1.2, 0)
			_animacoes.visual.add_child(_faiscas)
		_faiscas.amount = clampi(8 + (total - NIVEIS_FAISCAS), 8, 24)
		_faiscas.color = cor
