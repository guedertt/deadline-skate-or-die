class_name IndicadorDeTrilho
extends Node3D
## Mostra no mundo qual corrimão/borda dá para grindar: um trecho do trilho acende perto do
## skatista (branco quando está chegando, amarelo pulsando quando já dá para encaixar) e, ao
## alcance do botão, aparece a tecla de grind em cima dele.

const ALCANCE_DE_AVISO := 6.0
const MEIO_TRECHO := 1.3

var jogador: Jogador
var _faixa: MeshInstance3D
var _tecla: Sprite3D
var _letra: Label3D
var _material: StandardMaterial3D
var _tempo := 0.0


func _ready() -> void:
	top_level = true
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.no_depth_test = false
	_material.albedo_color = Color(1, 1, 1, 0.6)
	_material.emission_enabled = true
	_faixa = MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.09, 0.05, 1.0)
	_faixa.mesh = caixa
	_faixa.material_override = _material
	_faixa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_faixa)
	_tecla = Sprite3D.new()
	_tecla.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_tecla.no_depth_test = true
	_tecla.fixed_size = true
	_tecla.pixel_size = 0.001
	_tecla.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_tecla.render_priority = 10
	add_child(_tecla)
	_letra = Label3D.new()
	_letra.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_letra.no_depth_test = true
	_letra.fixed_size = true
	_letra.pixel_size = 0.001
	_letra.font = TemaDaInterface.fonte_titulo()
	_letra.font_size = 24
	_letra.outline_size = 0
	_letra.modulate = TeclaDeSucata.TINTA
	_letra.render_priority = 11
	_letra.offset = Vector2(0, 3)
	_tecla.add_child(_letra)
	_escrever_tecla()
	Eventos.dispositivo_alterado.connect(func(_c): _escrever_tecla())
	Configuracoes.alterado.connect(_escrever_tecla)
	visible = false


func _escrever_tecla() -> void:
	var s := TeclaDeSucata.simbolo_da_acao("manobra_grind", Configuracoes.usando_controle)
	_tecla.texture = Sucata3D.textura(Sucata3D.Peca.TECLA, Vector2(44.0 * float(s.get("largura", 1.0)), 44.0))
	_letra.text = TeclaDeSucata.nome_da_tecla("manobra_grind")


func _process(delta: float) -> void:
	_tempo += delta
	if jogador == null or not is_instance_valid(jogador) or not jogador.no_skate or not jogador.pode_agir():
		visible = false
		return
	var skate := jogador.skate
	if skate.estado == ControladorDoSkate.EstadoSkate.GRIND or skate.estado == ControladorDoSkate.EstadoSkate.CAIDO:
		visible = false
		return
	var trilho := skate.trilho_proximo(ALCANCE_DE_AVISO)
	if trilho == null:
		visible = false
		return
	var ao_alcance := skate.pode_grindar()
	var t := trilho.parametro(jogador.global_position)
	var meio := MEIO_TRECHO / maxf(trilho.comprimento(), 0.1)
	var a := trilho.ponto_em(clampf(t - meio, 0.0, 1.0))
	var b := trilho.ponto_em(clampf(t + meio, 0.0, 1.0))
	var comprimento := a.distance_to(b)
	if comprimento < 0.05:
		visible = false
		return
	visible = true
	var centro := (a + b) * 0.5 + Vector3(0, 0.04, 0)
	_faixa.global_position = centro
	var direcao := (b - a).normalized()
	var cima := Vector3.UP if absf(direcao.y) < 0.95 else Vector3.RIGHT
	_faixa.global_basis = Basis.looking_at(direcao, cima)
	_faixa.scale = Vector3(1.0, 1.0, comprimento)
	var pulso := 0.5 + 0.5 * sin(_tempo * 10.0)
	var cor := Constantes.COR_AMARELO if ao_alcance else Color(1, 1, 1)
	_material.albedo_color = Color(cor, (0.55 + pulso * 0.4) if ao_alcance else 0.35)
	_material.emission = cor
	_material.emission_energy_multiplier = (1.4 + pulso) if ao_alcance else 0.6
	_tecla.visible = ao_alcance
	if ao_alcance:
		_tecla.global_position = trilho.ponto_em(t) + Vector3(0, 0.55 + pulso * 0.06, 0)
