class_name LetreiroDoLugar
extends Node3D
## O nome do lugar no mapa como objeto de verdade: letras com volume presas numa placa, conforme o lugar.
## Luminoso (pizzaria, loja), placa esmaltada de estação (metrô), placa de obra (usina), chapa recortada e
## aparafusada (Pista Velha, Marco Zero), letras de madeira com lâmpadas (palco) ou riscado na pedra (lápide).
## Nada flutua: a face de trás das letras entra na placa.

enum Tipo { LUMINOSO, CAIXA_DE_LUZ, ESTACAO, OBRA, CHAPA, LAMPADAS, PEDRA }

const GROSSURA := {Tipo.LUMINOSO: 0.14, Tipo.CAIXA_DE_LUZ: 0.05, Tipo.ESTACAO: 0.05, Tipo.OBRA: 0.04, Tipo.CHAPA: 0.22, Tipo.LAMPADAS: 0.2, Tipo.PEDRA: 0.02}

var texto := ""
var tipo := Tipo.CHAPA
var cor := Color.WHITE
## Metade da largura e da altura das letras (metros).
var meia := Vector2.ONE
var _letras: MeshInstance3D
var _tinta := StandardMaterial3D.new()
var _luzes: StandardMaterial3D
var _placa: MeshInstance3D
var _moldura := MalhaLowPoly.new()


## `altura` = corpo da letra em metros; `largura` = o máximo que o texto pode ocupar.
static func criar(novo_tipo: Tipo, novo_texto: String, altura: float, largura: float, nova_cor: Color, fonte: Font = null) -> LetreiroDoLugar:
	var l := LetreiroDoLugar.new()
	l.name = "Letreiro"
	l.texto = novo_texto
	l.tipo = novo_tipo
	l.cor = nova_cor
	l._montar(altura, largura, fonte if fonte else TemaDaInterface.fonte_titulo())
	return l


func _montar(altura: float, largura: float, fonte: Font) -> void:
	var m := TextMesh.new()
	m.text = texto
	m.font = fonte
	m.font_size = 48
	m.curve_step = 6.0
	m.depth = GROSSURA[tipo]
	m.pixel_size = altura / 48.0
	var medida := m.get_aabb().size
	if medida.x > largura:
		m.pixel_size *= largura / medida.x
		medida = m.get_aabb().size
	if medida.x <= 0.0:  # sem desenho de letra (janela fechada): mede pela fonte
		medida = Vector3(fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x, 34.0, 0) * m.pixel_size
	meia = Vector2(medida.x, medida.y) * 0.5
	var meio := m.get_aabb().get_center()
	_tinta.roughness = 0.6
	_tinta.albedo_color = cor
	_letras = MeshInstance3D.new()
	_letras.name = "Letras"
	_letras.mesh = m
	_letras.material_override = _tinta
	_letras.position = Vector3(-meio.x, -meio.y, GROSSURA[tipo] * 0.4)
	add_child(_letras)
	_por_placa()
	if not _moldura.esta_vazia():
		_placa = _moldura.instancia()
		_placa.name = "Placa"
		add_child(_placa)


func _por_placa() -> void:
	var l := meia.x * 2.0
	var a := meia.y * 2.0
	match tipo:
		Tipo.LUMINOSO:  # chapa escura no muro, moldura de tubo e as letras acesas
			_moldura.caixa(Vector3(0, 0, -0.1), Vector3(l + 0.6, a + 0.5, 0.18), Color(0.16, 0.07, 0.07))
			_acender_material(cor)
			for y: float in [-1.0, 1.0]:
				_tubo(Vector3(0, y * (meia.y + 0.17), 0.03), Vector3(l + 0.44, 0.06, 0.06), Color(1.0, 0.85, 0.4))
			for x: float in [-1.0, 1.0]:
				_tubo(Vector3(x * (meia.x + 0.2), 0, 0.03), Vector3(0.06, a + 0.34, 0.06), Color(1.0, 0.85, 0.4))
				_moldura.viga(Vector3(x * meia.x * 0.7, meia.y + 0.2, -0.1), Vector3(x * meia.x * 0.7, meia.y + 0.55, -0.55), Vector2(0.06, 0.06), Color(0.3, 0.3, 0.33))
		Tipo.CAIXA_DE_LUZ:  # caixa de acrílico de comércio de bairro: fundo aceso, letra pintada
			_moldura.caixa(Vector3(0, 0, -0.16), Vector3(l + 0.5, a + 0.42, 0.26), Color(0.32, 0.33, 0.36))
			_tubo(Vector3(0, 0, -0.02), Vector3(l + 0.36, a + 0.28, 0.04), Color(1.0, 0.86, 0.5), 1.25)
		Tipo.ESTACAO:  # esmalte azul com friso, pendurada por duas hastes
			_moldura.caixa(Vector3(0, 0, -0.05), Vector3(l + 0.9, a + 0.44, 0.1), Color(0.1, 0.25, 0.62))
			_moldura.caixa(Vector3(0, -meia.y - 0.13, -0.035), Vector3(l + 0.9, 0.09, 0.1), Color(0.95, 0.8, 0.15))
			for x: float in [-1.0, 1.0]:
				_moldura.caixa(Vector3(x * (meia.x + 0.45), 0, -0.05), Vector3(0.07, a + 0.5, 0.14), Color(0.75, 0.77, 0.8))
				_moldura.viga(Vector3(x * meia.x * 0.75, meia.y + 0.2, -0.05), Vector3(x * meia.x * 0.6, meia.y + 0.75, -0.05), Vector2(0.05, 0.05), Color(0.6, 0.62, 0.66))
		Tipo.OBRA:  # chapa amarela com tarja preta e parafusos nos cantos
			_moldura.caixa(Vector3(0, 0, -0.06), Vector3(l + 0.5, a + 0.34, 0.12), Color(0.12, 0.11, 0.1))
			_moldura.caixa(Vector3(0, 0, -0.03), Vector3(l + 0.4, a + 0.24, 0.1), Color(0.96, 0.76, 0.14))
			for x: float in [-1.0, 1.0]:
				for y: float in [-1.0, 1.0]:
					_moldura.caixa(Vector3(x * (meia.x + 0.13), y * (meia.y + 0.05), 0.03), Vector3(0.06, 0.06, 0.04), Color(0.55, 0.55, 0.58), Vector3(0, 0, 30))
		Tipo.CHAPA:  # letra recortada, com parafuso; a placa é da própria construção
			for i in 4:
				var x := lerpf(-meia.x, meia.x, (i + 0.5) / 4.0)
				_moldura.viga(Vector3(x, 0, -0.16), Vector3(x, 0, -0.02), Vector2(0.07, 0.07), Color(0.35, 0.3, 0.28))
		Tipo.LAMPADAS:  # tábua com lâmpadas de camarim em volta
			_moldura.caixa(Vector3(0, 0, -0.07), Vector3(l + 0.7, a + 0.34, 0.12), Color(0.2, 0.12, 0.12))
			var n := maxi(4, int(l / 0.42))
			for i in n + 1:
				for y: float in [-1.0, 1.0]:
					_tubo(Vector3(lerpf(-meia.x - 0.2, meia.x + 0.2, float(i) / n), y * (meia.y + 0.09), 0.03), Vector3.ONE * 0.09, Color(1.0, 0.85, 0.5))
		Tipo.PEDRA:
			pass


func _acender_material(brilho: Color) -> void:
	_tinta.emission_enabled = true
	_tinta.emission = brilho
	_tinta.emission_energy_multiplier = 1.3


func _tubo(p: Vector3, t: Vector3, brilho: Color, forca := 2.0) -> void:
	if _luzes == null:
		_luzes = StandardMaterial3D.new()
		_luzes.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_luzes.albedo_color = brilho * forca
		_luzes.set_meta("cor", _luzes.albedo_color)
	var c := BoxMesh.new()
	c.size = t
	c.material = _luzes
	var i := MeshInstance3D.new()
	i.mesh = c
	i.position = p
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(i)


## Ilha apagada: sem luz e sem cor.
func acender(acesa: bool) -> void:
	var cinza := cor.get_luminance() * 0.35
	_tinta.albedo_color = cor if acesa else Color(cinza, cinza, cinza * 1.08)
	if tipo == Tipo.LUMINOSO:
		_tinta.emission_enabled = acesa
	if _luzes:
		_luzes.albedo_color = _luzes.get_meta("cor") if acesa else Color(0.2, 0.2, 0.22)
	if _placa:
		_placa.set_instance_shader_parameter("sem_cor", 0.0 if acesa else 1.0)
		_placa.set_instance_shader_parameter("tinta", Color.WHITE if acesa else IlhaDoMapa.CINZA)


## Os quatro cantos das letras, no espaço de quem é pai do letreiro.
func cantos() -> PackedVector3Array:
	var p := PackedVector3Array()
	for canto: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		p.append(transform * Vector3(meia.x * canto.x, meia.y * canto.y, GROSSURA[tipo] * 0.9))
	return p
