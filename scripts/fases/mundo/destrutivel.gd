class_name Destrutivel
extends PontoDoMundo
## Objetos que quebram quando o skatista passa rápido por eles, quando uma manobra explode
## perto ou com um golpe a pé. Cada um vira uma arma ou um prêmio:
##  - HIDRANTE: vira um gêiser que joga para o alto e afasta os zumbis em volta.
##  - BARRIL: explode e queima os zumbis por perto.
##  - VITRINE: estilhaça e solta latinhas (e às vezes cura).
##  - POSTE: tomba para longe do jogador e esmaga (com choque) os zumbis na linha da queda.

enum Tipo { HIDRANTE, BARRIL, VITRINE, POSTE }

const PONTOS := {Tipo.HIDRANTE: 150, Tipo.BARRIL: 200, Tipo.VITRINE: 150, Tipo.POSTE: 250}
const RAIO_IMPACTO := 3.6
const VELOCIDADE_PARA_QUEBRAR := 6.0
const DURACAO_GEISER := 7.0

@export var tipo: Tipo = Tipo.HIDRANTE

var quebrado := false
var _visual: Node3D
var _geiser := 0.0
var _jato: CPUParticles3D


func _ready() -> void:
	super()
	_visual = Node3D.new()
	add_child(_visual)
	var m := MalhaLowPoly.new()
	match tipo:
		Tipo.HIDRANTE:
			m.cilindro(Vector3.ZERO, 0.2, 0.75, 7, Color(0.88, 0.12, 0.1))
			m.esfera(Vector3(0, 0.78, 0), Vector3(0.2, 0.13, 0.2), Color(0.88, 0.12, 0.1), 6, 3)
			m.cilindro(Vector3(0, 0.48, 0), 0.07, 0.56, 5, Color(0.95, 0.85, 0.2), Vector3(0, 0, 90))
			m.cilindro(Vector3(0, 0.9, 0), 0.05, 0.1, 5, Color(0.95, 0.85, 0.2))
		Tipo.BARRIL:
			m.cilindro(Vector3.ZERO, 0.36, 1.0, 8, Color(0.85, 0.28, 0.1))
			for y: float in [0.3, 0.68]:
				m.cilindro(Vector3(0, y, 0), 0.375, 0.06, 8, Color(0.3, 0.3, 0.3))
			# Faixa de perigo e símbolo de inflamável.
			m.cilindro(Vector3(0, 0.45, 0), 0.37, 0.16, 8, Constantes.COR_AMARELO)
			m.caixa(Vector3(0, 0.53, 0.37), Vector3(0.16, 0.16, 0.02), Constantes.COR_PRETO, Vector3(0, 0, 45))
		Tipo.VITRINE:
			# Vidro inteiro com reflexo, moldura e o preço pichado.
			m.caixa(Vector3(0, 1.3, 0), Vector3(7.6, 2.3, 0.06), Color(0.55, 0.75, 0.85, 1.0))
			m.caixa(Vector3(-2.2, 1.6, 0.04), Vector3(0.5, 1.6, 0.01), Color(0.85, 0.95, 1.0), Vector3(0, 0, -30))
			m.caixa(Vector3(1.4, 1.2, 0.04), Vector3(0.3, 1.2, 0.01), Color(0.85, 0.95, 1.0), Vector3(0, 0, -30))
			m.caixa(Vector3(0, 0.12, 0), Vector3(7.8, 0.24, 0.2), Color(0.2, 0.2, 0.22))
			m.caixa(Vector3(0, 2.48, 0), Vector3(7.8, 0.12, 0.2), Color(0.2, 0.2, 0.22))
			var saldao := placa_pichada("QUEIMA TOTAL", 60, Constantes.COR_AMARELO, true)
			saldao.position = Vector3(0, 1.6, 0.06)
			saldao.rotation.z = deg_to_rad(4.0)
			_visual.add_child(saldao)
		Tipo.POSTE:
			m.cilindro(Vector3.ZERO, 0.22, 0.3, 6, Color(0.35, 0.35, 0.37))
			m.cilindro(Vector3.ZERO, 0.1, 5.4, 6, Color(0.42, 0.42, 0.45))
			m.caixa(Vector3(0, 5.3, 0.5), Vector3(0.12, 0.12, 1.1), Color(0.42, 0.42, 0.45))
			m.caixa(Vector3(0, 5.18, 1.0), Vector3(0.36, 0.14, 0.5), Color(0.25, 0.25, 0.27))
			# Fita de "risco elétrico" e o adesivo de aviso.
			m.cilindro(Vector3(0, 1.4, 0), 0.105, 0.3, 6, Constantes.COR_AMARELO)
			m.caixa(Vector3(0, 1.55, 0.11), Vector3(0.16, 0.16, 0.01), Constantes.COR_PRETO, Vector3(0, 0, 45))
	_visual.add_child(instancia_de(m))
	if tipo == Tipo.POSTE:
		var luz := OmniLight3D.new()
		luz.light_color = Color(1.0, 0.85, 0.55)
		luz.omni_range = 7.0
		luz.light_energy = 0.9
		luz.position = Vector3(0, 4.9, 1.0)
		luz.shadow_enabled = false
		_visual.add_child(luz)
	Eventos.manobra_executada.connect(_ao_manobrar)
	Eventos.golpe_executado.connect(_ao_golpear)


func aparece_no_mapa() -> bool:
	return not quebrado


func cor_no_mapa() -> Color:
	return COR_DESTRUTIVEL


func _ao_manobrar(manobra: DadosDaManobra, _dano: float, _pontos: int, _critico: bool) -> void:
	if not quebrado and manobra and manobra.classe >= 1 and distancia_ao_jogador() < RAIO_IMPACTO + manobra.classe * 0.4:
		quebrar()


func _ao_golpear(_golpe: DadosDoGolpe, _acertos: int, _sequencia: int) -> void:
	if not quebrado and distancia_ao_jogador() < 2.6:
		quebrar()


func _physics_process(delta: float) -> void:
	if quebrado:
		if _geiser > 0.0:
			_atualizar_geiser(delta)
		return
	var j := jogador()
	if j == null or not j.pode_agir():
		return
	var d := FuncoesAuxiliares.distancia_horizontal(j.global_position, _centro_de_colisao())
	var alcance := 4.0 if tipo == Tipo.VITRINE else 1.1
	if tipo == Tipo.VITRINE:
		# A vitrine é larga: mede a distância até o plano do vidro.
		var local := to_local(j.global_position)
		d = absf(local.z) if absf(local.x) < 3.9 else INF
		alcance = 0.9
	if d < alcance and j.no_skate and j.velocidade_horizontal() >= VELOCIDADE_PARA_QUEBRAR and absf(j.global_position.y - global_position.y) < 2.0:
		quebrar()


func _centro_de_colisao() -> Vector3:
	return global_position


func quebrar() -> void:
	if quebrado:
		return
	quebrado = true
	var pontos: int = PONTOS[tipo]
	recompensar(pontos, 4.0)
	Salvamento.incrementar("destruidos")
	Eventos.tremer_camera.emit(0.15)
	match tipo:
		Tipo.HIDRANTE:
			_visual.scale = Vector3(1.0, 0.35, 1.0)
			_geiser = DURACAO_GEISER
			_montar_jato()
			Audio.tocar("cuspe", -2.0, 0.0, 0.5)
			EfeitosVisuais.texto_flutuante(global_position + Vector3(0, 2.0, 0), "GÊISER!", Color(0.5, 0.8, 1.0), 30)
		Tipo.BARRIL:
			_visual.visible = false
			var dano := 70.0 * Corrida.multiplicador_do_ciclo()
			var atingidos := SistemaDeDano.aplicar_em_area(get_tree(), global_position, 5.0, dano,
				{"tipo": "especial", "classe": 3, "repulsao": 9.0, "origem": global_position, "cor": Color(1.0, 0.5, 0.1)})
			for alvo in atingidos:
				if is_instance_valid(alvo) and alvo.has_method("aplicar_queimadura"):
					alvo.aplicar_queimadura(dano * 0.12, 3.0)
			EfeitosVisuais.explosao(global_position + Vector3(0, 0.5, 0), 5.0, Color(1.0, 0.5, 0.1))
			Eventos.tremer_camera.emit(0.45)
			Audio.tocar("explosao", 0.0)
			var j := jogador()
			if j and distancia_ao_jogador() < 2.2:
				j.receber_dano(8.0, global_position)
		Tipo.VITRINE:
			_visual.visible = false
			EfeitosVisuais.particulas(global_position + Vector3(0, 1.3, 0.2), Color(0.75, 0.9, 1.0), 40, 6.0, 0.1, 0.9, 14.0, true)
			Audio.tocar("impacto_forte", -4.0, 0.1, 1.6)
			soltar("latinha", 1.0 + floorf(Corrida.ciclo * 0.5), 3 + randi() % 3, 2.5)
			if randf() < 0.35:
				soltar("cura", 20.0)
		Tipo.POSTE:
			_tombar()


func _montar_jato() -> void:
	_jato = CPUParticles3D.new()
	_jato.amount = 60
	_jato.lifetime = 1.2
	_jato.direction = Vector3.UP
	_jato.spread = 8.0
	_jato.gravity = Vector3(0, -14, 0)
	_jato.initial_velocity_min = 11.0
	_jato.initial_velocity_max = 14.0
	_jato.scale_amount_min = 1.0
	_jato.scale_amount_max = 2.0
	_jato.color = Color(0.6, 0.85, 1.0, 0.75)
	_jato.mesh = Materiais.malha_particula(0.25)
	_jato.position = Vector3(0, 0.3, 0)
	_jato.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_jato)


## Gêiser: lança o jogador que passar em cima e espalha os zumbis em volta.
func _atualizar_geiser(delta: float) -> void:
	_geiser -= delta
	if _geiser <= 0.0:
		_jato.emitting = false
		return
	var j := jogador()
	if j and j.pode_agir():
		var rel := j.global_position - global_position
		if Vector2(rel.x, rel.z).length() < 0.9 and rel.y > -0.3 and rel.y < 1.5:
			if j.no_skate and j.skate.estado != ControladorDoSkate.EstadoSkate.GRIND:
				j.skate._decolar()
			j.global_position.y += 0.15
			j.velocity.y = 15.0
	if Engine.get_physics_frames() % 10 == 0:
		SistemaDeDano.aplicar_em_area(get_tree(), global_position, 3.0, 4.0,
			{"tipo": "agua", "classe": 1, "repulsao": 7.0, "origem": global_position, "cor": Color(0.5, 0.8, 1.0)})


## O poste cai para longe do jogador: dano em linha e faíscas onde a luminária bate.
func _tombar() -> void:
	var j := jogador()
	var para_fora := Vector3.FORWARD
	if j:
		para_fora = FuncoesAuxiliares.achatar(global_position - j.global_position).normalized()
		if para_fora.length() < 0.1:
			para_fora = Vector3.FORWARD
	var eixo := Vector3.UP.cross(para_fora).normalized()
	var giro := create_tween()
	var inicio := _visual.transform
	giro.tween_method(func(t: float):
		_visual.transform = Transform3D(Basis(eixo, t * deg_to_rad(86.0)), Vector3.ZERO) * inicio,
		0.0, 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	giro.tween_callback(func():
		var dano := 90.0 * Corrida.multiplicador_do_ciclo()
		for i in 3:
			var ponto := global_position + para_fora * (1.5 + i * 1.8)
			SistemaDeDano.aplicar_em_area(get_tree(), ponto, 1.6, dano,
				{"tipo": "especial", "classe": 3, "repulsao": 6.0, "origem": global_position, "cor": Color(0.6, 0.9, 1.0), "atordoamento": 1.2})
		var ponta := global_position + para_fora * 5.2 + Vector3(0, 0.3, 0)
		EfeitosVisuais.faiscas(ponta, Color(0.6, 0.9, 1.0), 24)
		EfeitosVisuais.luz_rapida(ponta + Vector3(0, 0.6, 0), Color(0.6, 0.9, 1.0), 6.0, 0.3)
		Eventos.tremer_camera.emit(0.35)
		Audio.tocar("impacto_forte", -2.0, 0.1, 0.7))
	EfeitosVisuais.texto_flutuante(global_position + Vector3(0, 3.0, 0), "LÁ VAI O POSTE!", COR_DESTRUTIVEL, 30)
