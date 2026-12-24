class_name Derrapada
extends Node
## O dash do skate (ação "derrapar"). Compara a direção pedida com o rumo; sem direção, sai para a frente:
##  - LADO:   shape atravessado, desliza de lado e volta ao rumo quase sem perder velocidade;
##  - TRAS:   giro de 180° na rabeta e sai para o outro lado;
##  - FRENTE: remada explosiva que atravessa a horda e termina mais rápido;
##  - AR:     deslocamento curto, uma vez por pulo, sem cancelar a manobra.
## Invencível no começo. Tem cargas que voltam com o tempo (ou na hora, ao concluir uma manobra).
## Se um golpe teria acertado logo no começo, é um DESVIO PERFEITO: câmera lenta curta, +1 no combo
## e a próxima manobra bate mais forte. Números em balanceamento.tres (grupo Derrapada).

signal comecou(tipo: Tipo)

enum Tipo { LADO, TRAS, FRENTE, AR }

const ESCALA_DO_TEMPO := 0.3
const MARCAS_DURAM := 3.5
## Um toque até este tempo antes de poder derrapar fica guardado.
const TOQUE_GUARDADO := 0.12

var jogador: Jogador
var cargas := 2
var ativa := false
var tipo := Tipo.LADO
## −1 = esquerda, 1 = direita do rumo (derrapada de lado).
var sinal := 1.0
## Velocidade somada ao voo durante a derrapada no ar.
var extra_no_ar := Vector3.ZERO
## A próxima manobra (menos o ollie) causa dano extra.
var bonus_pronto := false

var _tempo := 0.0
var _inicio := -10.0
var _direcao := Vector3.FORWARD
var _frente := Vector3.FORWARD
var _velocidade_antes := 0.0
var _recarga := 0.0
var _usou_no_ar := false
var _recarga_perfeito := 0.0
## Desvios perfeitos nesta fase (o jogador nasce de novo a cada uma).
var perfeitos := 0
var _tempo_lento := 0.0
var _tique_de_fogo := 0.0
## Por onde o rastro de fogo passou (marco Rastro que explode).
var _rastro: Array[Vector3] = []
var _marcas: MeshInstance3D
var _pontos: PackedVector3Array = []
var _ultimo_aviso := Vector3(-1, -1, -1)


func _ready() -> void:
	jogador = get_parent() as Jogador
	jogador.manobras.manobra_concluida.connect(_ao_concluir_manobra)
	jogador.skate.aterrissou.connect(func(_t, _v): _usou_no_ar = false)
	jogador.skate.grind_iniciado.connect(func(_m): _usou_no_ar = false)
	jogador.skate.decolou.connect(_ao_decolar)
	cargas = cargas_maximas()


func _exit_tree() -> void:
	if _tempo_lento > 0.0:
		Engine.time_scale = 1.0


func cargas_maximas() -> int:
	return BancoDeDados.balanceamento().derrapada_cargas + jogador.habilidades.nivel("roda_reserva")


## 0 a 1: quanto da derrapada já passou (animação).
func progresso() -> float:
	return clampf(_tempo / BancoDeDados.balanceamento().derrapada_duracao, 0.0, 1.0)


func _physics_process(delta: float) -> void:
	_recarga_perfeito = maxf(_recarga_perfeito - delta, 0.0)
	if _tempo_lento > 0.0:
		_tempo_lento -= delta / maxf(Engine.time_scale, 0.05)
		if _tempo_lento <= 0.0 and is_equal_approx(Engine.time_scale, ESCALA_DO_TEMPO):
			Engine.time_scale = 1.0
	var maximo := cargas_maximas()
	if cargas < maximo:
		_recarga += delta
		if _recarga >= BancoDeDados.balanceamento().derrapada_recarga:
			_recarga = 0.0
			cargas += 1
			Audio.tocar("tecla_velha", -14.0, 0.0, 1.5)
	else:
		cargas = maximo
		_recarga = 0.0
	var aviso := Vector3(cargas, maximo, snappedf(_recarga / BancoDeDados.balanceamento().derrapada_recarga, 0.1))
	if aviso != _ultimo_aviso:
		_ultimo_aviso = aviso
		Eventos.cargas_da_derrapada.emit(cargas, maximo, aviso.z)


## Adianta a volta da próxima carga (marco Troco de roda).
func adiantar_recarga(segundos: float) -> void:
	if cargas < cargas_maximas():
		_recarga += segundos


func _ao_concluir_manobra(manobra: DadosDaManobra) -> void:
	if manobra.tipo != DadosDaManobra.Tipo.OLLIE and cargas < cargas_maximas():
		cargas += 1
		_recarga = 0.0


## Dá para derrapar agora?
func pode() -> bool:
	return not ativa and jogador.pode_agir() and cargas > 0 \
		and not (_usou_no_ar and jogador.skate.estado == ControladorDoSkate.EstadoSkate.NO_AR)


## Tenta derrapar para `direcao` (mundo). Sem carga (ou já usada no ar), só o som seco.
func tentar(direcao: Vector3) -> bool:
	direcao = FuncoesAuxiliares.achatar(direcao)
	if ativa or not jogador.pode_agir() or direcao.length() < 0.1:
		return false
	var skate := jogador.skate
	var no_ar := skate.estado == ControladorDoSkate.EstadoSkate.NO_AR
	if cargas <= 0 or (no_ar and _usou_no_ar):
		Audio.tocar("derrapada_vazia", -5.0, 0.05)
		return false
	var bal := BancoDeDados.balanceamento()
	cargas -= 1
	ativa = true
	_tempo = 0.0
	_inicio = jogador.tempo
	_tique_de_fogo = 0.0
	_frente = jogador.direcao_frente()
	_velocidade_antes = jogador.velocidade_horizontal()
	_direcao = direcao.normalized()
	var angulo := rad_to_deg(_frente.signed_angle_to(_direcao, Vector3.UP))
	sinal = -1.0 if angulo > 0.0 else 1.0
	if no_ar:
		tipo = Tipo.AR
		_usou_no_ar = true
	elif absf(angulo) <= 45.0:
		tipo = Tipo.FRENTE
		jogador.rumo = FuncoesAuxiliares.rumo_da_direcao(_direcao)
	elif absf(angulo) >= 135.0:
		tipo = Tipo.TRAS
		jogador.rumo = FuncoesAuxiliares.rumo_da_direcao(_direcao)
	else:
		tipo = Tipo.LADO
		_direcao = _frente.cross(Vector3.UP).normalized() * sinal
	jogador.esquivar(bal.derrapada_invencivel)
	jogador.animacoes.ao_derrapar(tipo)
	Audio.tocar("derrapada", -4.0, 0.06, 1.25 if tipo == Tipo.FRENTE else 1.0)
	EfeitosVisuais.poeira(jogador.global_position, 5)
	if not no_ar:
		_comecar_marcas()
	comecou.emit(tipo)
	return true


## Metros que a derrapada percorre na direção dela.
func distancia() -> float:
	var bal := BancoDeDados.balanceamento()
	match tipo:
		Tipo.LADO: return bal.derrapada_distancia_lado
		Tipo.FRENTE: return bal.derrapada_distancia_frente
		Tipo.AR: return bal.derrapada_distancia_ar
	return maxf(bal.derrapada_distancia_minima, _velocidade_antes * 0.8 * bal.derrapada_duracao)


## Sai forte e perde força (a média do perfil é 1, então a distância fica certa).
func _rapidez() -> float:
	return distancia() / BancoDeDados.balanceamento().derrapada_duracao * (1.5 - progresso())


## Um passo no chão: o ControladorDoSkate entrega o movimento enquanto a derrapada dura.
func processar_no_chao(delta: float) -> void:
	var j := jogador
	var horizontal := _direcao * _rapidez()
	if tipo == Tipo.LADO:
		horizontal += _frente * _velocidade_antes * lerpf(1.0, BancoDeDados.balanceamento().derrapada_manter_lado, progresso())
	var normal := j.get_floor_normal() if j.is_on_floor() else Vector3.UP
	var v := horizontal
	if j.is_on_floor() and normal.y > 0.2:
		v.y = -(normal.x * horizontal.x + normal.z * horizontal.z) / normal.y
	else:
		v.y = j.velocity.y - ControladorDoSkate.GRAVIDADE_AR * delta
	j.velocity = v
	j.move_and_slide()
	_marcar_chao()
	if Engine.get_physics_frames() % 2 == 0 and j.is_on_floor():
		EfeitosVisuais.faiscas(j.global_position + Vector3(0, 0.06, 0), Color(1.0, 0.78, 0.35), 3)
	_avancar(delta)
	if not ativa:
		_sair_com_velocidade()


func _sair_com_velocidade() -> void:
	var bal := BancoDeDados.balanceamento()
	var saida := _direcao
	var rapidez := 0.0
	match tipo:
		Tipo.LADO:
			saida = _frente
			rapidez = _velocidade_antes * bal.derrapada_manter_lado
		Tipo.TRAS:
			rapidez = maxf(_velocidade_antes * bal.derrapada_manter_tras, 3.0)
		Tipo.FRENTE:
			var teto := jogador.skate.velocidade_maxima()
			rapidez = maxf(maxf(_velocidade_antes, minf(_velocidade_antes * bal.derrapada_ganho_frente, teto)), 5.0)
	jogador.velocity = Vector3(saida.x * rapidez, jogador.velocity.y, saida.z * rapidez)


## Ollie no meio da derrapada: ela acaba ali e o pulo leva a velocidade de saída.
func _ao_decolar() -> void:
	if ativa and tipo != Tipo.AR:
		cancelar()
		_sair_com_velocidade()


## No ar: só soma um empurrão ao voo (o skate continua mandando na queda e na manobra).
func processar_no_ar(delta: float) -> void:
	extra_no_ar = _direcao * _rapidez()
	_avancar(delta)
	if not ativa:
		extra_no_ar = Vector3.ZERO


func _avancar(delta: float) -> void:
	_tempo += delta
	var fogo := jogador.habilidades.nivel("rastro_de_borracha")
	if fogo > 0 and tipo != Tipo.AR:
		_tique_de_fogo -= delta
		if _tique_de_fogo <= 0.0:
			_tique_de_fogo = 0.07
			jogador.habilidades.criar_zona(jogador.global_position, 1.3, HabilidadesEspeciais.fogo_da_borracha(fogo) * jogador.atributos.mult_dano, 2.4,
				"fogo_grudento" if jogador.marcos.tem("borracha_derretida") else "fogo")
			if jogador.marcos.tem("borracha_derretida"):
				jogador.marcos.usou("borracha_derretida")
			_rastro.append(jogador.global_position)
	if _tempo >= BancoDeDados.balanceamento().derrapada_duracao - 0.001:
		_terminar()


func _terminar() -> void:
	ativa = false
	extra_no_ar = Vector3.ZERO
	_soltar_marcas()
	if jogador.marcos.tem("rastro_que_explode") and not _rastro.is_empty():
		jogador.marcos.usou("rastro_que_explode")
		for ponto in [_rastro[0], _rastro[_rastro.size() / 2], _rastro[-1]]:
			jogador.marcos.area(ponto, 2.4, 18.0, {"repulsao": 6.0})
			EfeitosVisuais.explosao(ponto, 1.8, Color(1.0, 0.5, 0.15))
		Audio.tocar("explosao", -10.0, 0.1, 1.2)
	_rastro.clear()
	var n := jogador.habilidades.nivel("freada_brusca")
	if n > 0:
		if jogador.marcos.tem("freada_que_puxa"):
			jogador.marcos.usou("freada_que_puxa")
			jogador.marcos.puxar(jogador.global_position, HabilidadesEspeciais.raio_da_freada(n) * 1.8, 9.0)
		_onda_da_freada(n)
		if jogador.marcos.tem("freada_dupla"):
			jogador.marcos.usou("freada_dupla")
			jogador.marcos.depois(0.3, _onda_da_freada.bind(n))


func _onda_da_freada(n: int) -> void:
	if n > 0:
		var raio := HabilidadesEspeciais.raio_da_freada(n) * jogador.atributos.raio_impacto_mult
		var centro := jogador.global_position
		SistemaDeDano.aplicar_em_area(get_tree(), centro, raio, HabilidadesEspeciais.dano_da_freada(n) * jogador.atributos.mult_dano,
			{"tipo": "onda", "repulsao": 11.0, "cor": Color(1.0, 0.6, 0.2)})
		EfeitosVisuais.onda_de_impacto(centro, raio, Color(1.0, 0.55, 0.2), 0.35, 2.2)
		Audio.tocar("chefe_pancada", -9.0, 0.1, 1.4)


## Pousou, morreu, caiu ou desceu do skate no meio.
func cancelar() -> void:
	if ativa:
		ativa = false
		extra_no_ar = Vector3.ZERO
		_soltar_marcas()


# --- Desvio perfeito ----------------------------------------------------------------------------
## Um golpe com origem teria acertado durante a esquiva. Chamado pelo Jogador.
func ao_evitar_golpe(origem: Vector3) -> void:
	var bal := BancoDeDados.balanceamento()
	if origem == Vector3.INF or _recarga_perfeito > 0.0 or jogador.tempo - _inicio > bal.derrapada_janela_perfeita:
		return
	_recarga_perfeito = bal.derrapada_intervalo_perfeito
	bonus_pronto = true
	perfeitos += 1
	Salvamento.registrar_maximo("desvios_numa_fase", perfeitos)
	jogador.combos.acrescentar("Desvio Perfeito")
	EfeitosVisuais.onda_de_impacto(jogador.global_position, 2.6, Constantes.COR_VERDE_ACIDO, 0.35, 1.6)
	Audio.tocar("critico", -2.0, 0.0, 1.4)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.MANOBRA, "DESVIO PERFEITO!", {})
	if not Configuracoes.reduzir_efeitos and Engine.time_scale > 0.99:
		Engine.time_scale = ESCALA_DO_TEMPO
		_tempo_lento = bal.derrapada_tempo_lento


## Multiplicador da próxima manobra (gasta o bônus; o ollie não gasta).
func usar_bonus(manobra: DadosDaManobra) -> float:
	if not bonus_pronto or manobra.tipo == DadosDaManobra.Tipo.OLLIE:
		return 1.0
	bonus_pronto = false
	return 1.0 + BancoDeDados.balanceamento().derrapada_bonus_perfeito


# --- Marca de roda no chão ------------------------------------------------------------------------
func _comecar_marcas() -> void:
	var pai := EfeitosVisuais.container(get_tree())
	if pai == null:
		return
	_marcas = MeshInstance3D.new()
	_marcas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.04, 0.035, 0.03, 0.72)
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_marcas.material_override = material
	pai.add_child(_marcas)
	_marcas.global_position = Vector3.ZERO
	_pontos = PackedVector3Array()
	_marcar_chao()


func _marcar_chao() -> void:
	if _marcas == null or not is_instance_valid(_marcas) or not jogador.is_on_floor():
		return
	_pontos.append(jogador.global_position + jogador.get_floor_normal() * 0.025)
	if _pontos.size() < 2:
		return
	# Duas faixas: as rodas da frente e as de trás (atravessadas quando derrapa de lado).
	var eixo := _frente * 0.33 if tipo == Tipo.LADO else _direcao.cross(Vector3.UP) * 0.1
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for faixa: float in [-1.0, 1.0]:
		for i in _pontos.size() - 1:
			var a := _pontos[i] + eixo * faixa
			var b := _pontos[i + 1] + eixo * faixa
			var lado := (b - a).cross(Vector3.UP).normalized() * 0.045
			for p: Vector3 in [a - lado, a + lado, b + lado, a - lado, b + lado, b - lado]:
				st.add_vertex(p)
	_marcas.mesh = st.commit()


func _soltar_marcas() -> void:
	if _marcas and is_instance_valid(_marcas):
		var t := _marcas.create_tween()
		t.tween_interval(MARCAS_DURAM * 0.5)
		t.tween_property(_marcas.material_override, "albedo_color:a", 0.0, MARCAS_DURAM * 0.5)
		t.tween_callback(_marcas.queue_free)
	_marcas = null
