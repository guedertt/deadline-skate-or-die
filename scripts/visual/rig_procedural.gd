class_name RigProcedural
extends RefCounted
## "Esqueleto" procedural: uma hierarquia de Node3D (juntas) com malhas low-poly penduradas.
## As animações são poses (dicionários de rotações em graus) misturadas suavemente a cada
## quadro, o que garante transições fluidas entre estados (andar → pular → aterrissar...).

var raiz: Node3D
var juntas: Dictionary = {}
var posicoes_base: Dictionary = {}
var malhas: Array[GeometryInstance3D] = []
var _rotacoes: Dictionary = {}
var _deslocamento_quadril := Vector3.ZERO


func _init(nome_raiz: String = "Modelo") -> void:
	raiz = Node3D.new()
	raiz.name = nome_raiz


## Cria uma junta. `pai` pode ser o nome de outra junta ou vazio (filha da raiz).
func adicionar_junta(nome: String, pai: String, posicao: Vector3, malha: Mesh = null,
		material: Material = null) -> Node3D:
	var junta := Node3D.new()
	junta.name = nome.capitalize().replace(" ", "")
	junta.position = posicao
	var no_pai: Node3D = juntas.get(pai, raiz)
	no_pai.add_child(junta)
	juntas[nome] = junta
	posicoes_base[nome] = posicao
	_rotacoes[nome] = Vector3.ZERO
	if malha:
		anexar_malha(nome, malha, material)
	return junta


func anexar_malha(nome_junta: String, malha: Mesh, material: Material = null, deslocamento := Vector3.ZERO) -> MeshInstance3D:
	var instancia := MeshInstance3D.new()
	instancia.mesh = malha
	instancia.position = deslocamento
	if material:
		instancia.material_override = material
	(juntas.get(nome_junta, raiz) as Node3D).add_child(instancia)
	# Apenas malhas com o shader PS1 recebem flash/tinta (parâmetros de instância).
	if material == null or material is ShaderMaterial:
		malhas.append(instancia)
	return instancia


func junta(nome: String) -> Node3D:
	return juntas.get(nome)


## Mistura a pose atual em direção à pose alvo. Rotações em graus; "quadril_pos" é deslocamento.
func aplicar(pose: Dictionary, suavidade: float, delta: float) -> void:
	var fator := 1.0 - exp(-suavidade * delta)
	for nome in juntas:
		var alvo: Vector3 = pose.get(nome, Vector3.ZERO) * (PI / 180.0)
		var atual: Vector3 = _rotacoes[nome]
		atual = atual.lerp(alvo, fator)
		_rotacoes[nome] = atual
		(juntas[nome] as Node3D).rotation = atual
	var alvo_quadril: Vector3 = pose.get("quadril_pos", Vector3.ZERO)
	_deslocamento_quadril = _deslocamento_quadril.lerp(alvo_quadril, fator)
	if juntas.has("quadril"):
		juntas["quadril"].position = posicoes_base["quadril"] + _deslocamento_quadril


## Aplica a pose imediatamente (sem mistura).
func aplicar_imediato(pose: Dictionary) -> void:
	aplicar(pose, 1000.0, 1.0)


func definir_flash(valor: float) -> void:
	for m in malhas:
		if is_instance_valid(m):
			m.set_instance_shader_parameter("flash", valor)


func definir_tinta(cor: Color) -> void:
	for m in malhas:
		if is_instance_valid(m):
			m.set_instance_shader_parameter("tinta", cor)


func definir_brilho(valor: float) -> void:
	for m in malhas:
		if is_instance_valid(m):
			m.set_instance_shader_parameter("brilho_extra", valor)


func definir_sombras(ativas: bool) -> void:
	for m in malhas:
		if is_instance_valid(m):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ativas else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
