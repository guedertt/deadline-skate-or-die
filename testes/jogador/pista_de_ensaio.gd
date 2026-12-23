class_name PistaDeEnsaio
extends Node3D
## Chão plano e vazio só com o skatista e um gerenciador de zumbis, para medir movimento e golpes
## sem o resto da fase. `acelerar(n)` roda a física n vezes mais depressa com o mesmo passo de 1/60 s.

var jogador: Jogador
var gerenciador: GerenciadorDeEnsaio
var _passos_antes := 0
var _maximo_antes := 0


class GerenciadorDeEnsaio:
	extends GerenciadorDeInimigos
	## Quantos dos próximos pontos sorteados caem bem em cima do jogador (pior caso).
	var pontos_no_jogador := 0
	var pode := true

	func ponto_navegavel(ponto: Vector3) -> Vector3:
		if pontos_no_jogador > 0:
			pontos_no_jogador -= 1
			return Vector3(jogador.global_position.x, 0.0, jogador.global_position.z)
		return Vector3(ponto.x, 0.0, ponto.z)

	func pode_gerar() -> bool:
		return pode and super()


func _init() -> void:
	name = "PistaDeEnsaio"


func montar(personagem := "bode") -> void:
	Corrida.nova_corrida(personagem)
	caixa(Vector3(0, -0.5, 0), Vector3(600, 1, 600))
	gerenciador = GerenciadorDeEnsaio.new()
	add_child(gerenciador)
	jogador = (load(Constantes.CENA_JOGADOR) as PackedScene).instantiate() as Jogador
	jogador.position = Vector3(0, 0.05, 0)
	add_child(jogador)
	gerenciador.definir_jogador(jogador)


func caixa(centro: Vector3, tamanho: Vector3) -> StaticBody3D:
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Constantes.CAMADA_MUNDO
	var forma := CollisionShape3D.new()
	var malha := BoxShape3D.new()
	malha.size = tamanho
	forma.shape = malha
	corpo.add_child(forma)
	corpo.position = centro
	add_child(corpo)
	return corpo


func trilho(a: Vector3, b: Vector3, tipo := Trilho.TipoDeTrilho.NORMAL) -> Trilho:
	var novo := Trilho.new()
	novo.ponto_a = a
	novo.ponto_b = b
	novo.tipo_trilho = tipo
	add_child(novo)
	return novo


func passos(quantos: int) -> void:
	for i in quantos:
		await get_tree().physics_frame


## Skatista inteiro, no chão, em `posicao`, indo para `rumo` a `rapidez` m/s, com a câmera atrás.
func colocar(posicao: Vector3, rumo := 0.0, rapidez := 0.0) -> void:
	soltar_teclas()
	var j := jogador
	j.derrapada.cancelar()
	j.derrapada.cargas = j.derrapada.cargas_maximas()
	j.derrapada._usou_no_ar = false
	j.derrapada._recarga_perfeito = 0.0
	j.manobras.cancelar()
	j.combos.finalizar(true)
	if j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND:
		j.skate.trilho_atual = null
	j.corrimao.ao_cair()
	j.skate._encerrar_continua()
	j.skate.estado = ControladorDoSkate.EstadoSkate.ROLANDO
	j.skate._recarga_grind = 0.0
	j.vida = j.atributos.vida_maxima
	j._invencivel_ate = 0.0
	j._esquiva_ate = 0.0
	j.rumo = rumo
	j.global_position = posicao + Vector3(0, 0.02, 0)
	j.velocity = FuncoesAuxiliares.direcao_do_rumo(rumo) * rapidez
	j.camera._yaw = rumo + PI


static func soltar_teclas() -> void:
	for acao in ["mover_frente", "mover_tras", "mover_esquerda", "mover_direita", "frear", "derrapar", "pular", "acelerar"]:
		Input.action_release(acao)


func acelerar(vezes: int) -> void:
	_passos_antes = Engine.physics_ticks_per_second
	_maximo_antes = Engine.max_physics_steps_per_frame
	Engine.physics_ticks_per_second = 60 * vezes
	Engine.max_physics_steps_per_frame = 64
	Engine.time_scale = vezes


func velocidade_normal() -> void:
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = _passos_antes
	Engine.max_physics_steps_per_frame = _maximo_antes
