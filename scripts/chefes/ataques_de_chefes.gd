class_name AtaquesDeChefes
## Biblioteca de ataques dos chefes. Cada ataque é uma pequena máquina de estados com
## AVISO (telegrafia visível) → EXECUÇÃO → RECUPERAÇÃO, o que torna todos desviáveis.
## Ataques: pancada, investida, giro_cutelo, vomito_em_leque, poca_toxica, salto_esmagador,
## teleporte, onda_circular, invocar, chuva_de_destrocos, pancada_em_linha, emergir.
## Ataques do lugar (qualquer chefe ganha o do lugar em que luta, ver ataque_do_lugar):
## pizza_giratoria (pizzaria), trem_fantasma (metrô), onda_da_piscina (Glub Park), barris_radioativos (usina) e
## desabamento (Marco Zero).

const NOMES := {
	"pancada": "Pancada", "investida": "Investida", "giro_cutelo": "Giro do Cutelo",
	"vomito_em_leque": "Vômito em Leque", "poca_toxica": "Poças Tóxicas", "salto_esmagador": "Salto Esmagador",
	"teleporte": "Teleporte", "onda_circular": "Onda de Choque", "invocar": "Invocação",
	"chuva_de_destrocos": "Chuva de Destroços", "pancada_em_linha": "Pancada em Linha", "emergir": "Emergir",
	"pizza_giratoria": "Pizza Giratória", "trem_fantasma": "Trem Fantasma", "barris_radioativos": "Barris Radioativos",
	"desabamento": "Desabamento",
	"apito": "Apito", "boia": "Boia no Laço", "barrigada": "Barrigada no Molhado",
	"quicada": "Quicada", "rolo": "Rolo", "jato_de_glub": "Jato de Glub", "encher": "Encher", "furo": "Furo",
	"onda_da_piscina": "Onda da Piscina",
	# 6.3, golpes das formas (AtaquesDeFormas)
	"varrida": "Varrida", "esfregoes_vivos": "Esfregões Vivos", "sequencia": "Sequência", "capotagem": "Capotagem", "bote_da_grade": "Bote da Grade",
	"vagao_sem_fim": "Vagão Sem Fim", "geiser": "Gêiser de Glub", "puxao": "Puxão", "linha_de_montagem": "Linha de Montagem", "copia": "Cópia da Manobra",
	"sorriso": "O Sorriso", "nado": "Nado no Seco", "divisao": "Divisão",
}
## Golpes que não pegam quem está no ar em cima do skate (ou no corrimão): cada forma de cada chefe tem ao menos um.
const PELO_AR := ["varrida", "onda_circular", "encher", "poca_toxica", "jato_de_glub", "barrigada", "boia", "esfregoes_vivos", "puxao", "nado", "onda_da_piscina"]
## O ataque que o lugar empresta a qualquer chefe que lute nele (id da fase → ataque).
const ATAQUE_DO_LUGAR := {
	"pizzaria": "pizza_giratoria", "metro": "trem_fantasma", "glub_park": "onda_da_piscina", "usina": "barris_radioativos", "marco_zero": "desabamento",
}


static func ataque_do_lugar(id_fase: String) -> String:
	return String(ATAQUE_DO_LUGAR.get(id_fase, ""))


static func criar(id: String, chefe: Chefe) -> Ataque:
	match id:
		"pancada": return Pancada.new(chefe)
		"investida": return Investida.new(chefe)
		"giro_cutelo": return GiroCutelo.new(chefe)
		"vomito_em_leque": return VomitoEmLeque.new(chefe)
		"poca_toxica": return PocaToxica.new(chefe)
		"salto_esmagador": return SaltoEsmagador.new(chefe)
		"teleporte": return Teleporte.new(chefe)
		"onda_circular": return OndaCircular.new(chefe)
		"invocar": return Invocar.new(chefe)
		"chuva_de_destrocos": return ChuvaDeDestrocos.new(chefe)
		"pancada_em_linha": return PancadaEmLinha.new(chefe)
		"emergir": return Emergir.new(chefe)
		"pizza_giratoria": return PizzaGiratoria.new(chefe)
		"trem_fantasma": return TremFantasma.new(chefe)
		"barris_radioativos": return BarrisRadioativos.new(chefe)
		"desabamento": return Desabamento.new(chefe)
	match id:
		"apito": return Apito.new(chefe)
		"boia": return Boia.new(chefe)
		"barrigada": return Barrigada.new(chefe)
		"quicada": return Quicada.new(chefe)
		"rolo": return Rolo.new(chefe)
		"jato_de_glub": return JatoDeGlub.new(chefe)
		"encher": return Encher.new(chefe)
		"furo": return Furo.new(chefe)
		"onda_da_piscina": return OndaDaPiscina.new(chefe)
	var da_forma := AtaquesDeFormas.criar(id, chefe)
	if da_forma:
		return da_forma
	push_warning("Ataque de chefe desconhecido: %s" % id)
	return Pancada.new(chefe)


## Preferência de cada ataque conforme a distância do jogador.
static func peso_por_distancia(id: String, distancia: float) -> float:
	match id:
		"pancada", "giro_cutelo":
			return 3.0 if distancia < 7.0 else 0.4
		"investida", "pancada_em_linha", "salto_esmagador":
			return 2.5 if distancia > 6.0 else 0.8
		"vomito_em_leque", "chuva_de_destrocos":
			return 1.8 if distancia > 5.0 else 0.8
		"teleporte", "emergir":
			return 1.6 if distancia > 8.0 else 0.6
		"invocar":
			return 0.8
		"onda_circular":
			return 1.4
		"poca_toxica":
			return 1.1
		"pizza_giratoria", "barris_radioativos":
			return 1.6 if distancia > 4.0 else 0.7
		"trem_fantasma", "desabamento", "onda_da_piscina":
			return 1.3
		"apito":
			return 0.9
		"boia", "rolo":
			return 2.0 if distancia > 6.0 else 0.8
		"barrigada", "quicada":
			return 2.2 if distancia > 5.0 else 1.0
		"jato_de_glub":
			return 1.8 if distancia < 14.0 else 0.7
		"encher":
			return 1.5
		"furo":
			return 0.8
		"varrida":
			return 3.0 if distancia < 7.5 else 0.5
		"sequencia", "capotagem", "bote_da_grade", "vagao_sem_fim", "nado", "copia":
			return 2.3 if distancia > 6.0 else 1.1
		"esfregoes_vivos", "puxao":
			return 2.2 if distancia < 15.0 else 0.6
		"geiser", "linha_de_montagem", "sorriso", "divisao":
			return 2.0
	return 1.0


## Agenda uma ação no relógio da física. Se o chefe sair de cena antes, ela não acontece mais.
static func depois(chefe: Chefe, segundos: float, acao: Callable) -> void:
	var relogio := Timer.new()
	relogio.process_callback = Timer.TIMER_PROCESS_PHYSICS
	relogio.one_shot = true
	relogio.wait_time = segundos
	relogio.timeout.connect(acao)
	relogio.timeout.connect(relogio.queue_free)
	chefe.add_child(relogio)
	relogio.start()


static func _criar_poca(arvore: SceneTree, ponto: Vector3, dps: float) -> void:
	ZonaDePerigo.criar(arvore, ponto, 2.6, dps, 7.0, "toxico")
	Audio.tocar_em("cuspe", ponto, -4.0, 0.2)


static func _criar_fogo(arvore: SceneTree, ponto: Vector3, dps: float) -> void:
	ZonaDePerigo.criar(arvore, ponto, 2.0, dps, 4.0, "fogo")


# =============================================================================================
class Ataque:
	extends RefCounted
	var chefe: Chefe
	var tempo := 0.0

	func _init(dono: Chefe) -> void:
		chefe = dono

	func iniciar() -> void:
		pass

	## Retorna true quando o ataque terminou.
	func atualizar(_delta: float) -> bool:
		return true

	func encerrar() -> void:
		pass

	func jogador() -> Jogador:
		return chefe.jogador

	func pos_jogador() -> Vector3:
		return chefe.jogador.global_position if chefe.jogador else chefe.global_position + chefe.frente() * 5.0

	func escala() -> float:
		return chefe.dados.escala

	func arvore() -> SceneTree:
		return chefe.get_tree()

	func encarar_jogador() -> void:
		var direcao := FuncoesAuxiliares.achatar(pos_jogador() - chefe.global_position)
		if direcao.length() > 0.05:
			chefe.rumo = FuncoesAuxiliares.rumo_da_direcao(direcao)

	func gerenciador() -> GerenciadorDeInimigos:
		return arvore().get_first_node_in_group(Constantes.GRUPO_GERENCIADOR_INIMIGOS) as GerenciadorDeInimigos

	func ferir_area(centro: Vector3, raio: float, fator: float) -> bool:
		return SistemaDeDano.ferir_jogador_em_area(arvore(), centro, raio, chefe.dano_de_ataque(fator), 2.6)


# --- Pancada: golpe pesado à frente ------------------------------------------------------------
class Pancada:
	extends Ataque
	const PREPARO := 0.95
	var centro := Vector3.ZERO
	var raio := 3.0
	var golpeou := false

	func iniciar() -> void:
		encarar_jogador()
		raio = 2.2 + escala() * 0.55
		centro = chefe.global_position + chefe.frente() * (chefe.dados.raio_colisao + raio * 0.6)
		EfeitosVisuais.telegrafo_circulo(centro, raio, PREPARO)
		Audio.tocar_em("zumbi_ataque", chefe.global_position, 0.0, 0.05)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			var t := tempo / PREPARO
			chefe.pose_ataque = {"braco_d": Vector3(-170.0 * t, 0, -10), "braco_e": Vector3(-150.0 * t, 0, 10),
				"tronco": Vector3(-15.0 * t, 0, 0), "arma": Vector3(-30.0 * t, 0, 0)}
		elif not golpeou:
			golpeou = true
			chefe.pose_ataque = {"braco_d": Vector3(-20, 0, -10), "braco_e": Vector3(-20, 0, 10), "tronco": Vector3(35, 0, 0)}
			ferir_area(centro, raio, 1.0)
			EfeitosVisuais.onda_de_impacto(centro, raio * 1.3, Color(1.0, 0.5, 0.2), 0.4, 2.5)
			EfeitosVisuais.poeira(centro, 16)
			Audio.tocar_em("chefe_pancada", centro, 0.0)
			Eventos.tremer_camera.emit(0.4)
		return tempo > PREPARO + 0.7


# --- Investida: corrida em linha reta ------------------------------------------------------------
class Investida:
	extends Ataque
	const PREPARO := 0.85
	const COMPRIMENTO := 18.0
	var direcao := Vector3.FORWARD
	var percorrido := 0.0
	var acertou := false
	var terminou_corrida := false
	var tempo_fim := 0.0

	func iniciar() -> void:
		encarar_jogador()
		direcao = chefe.frente()
		EfeitosVisuais.telegrafo_retangulo(chefe.global_position, direcao, COMPRIMENTO, chefe.dados.raio_colisao * 2.0 + 0.8, PREPARO)
		Audio.tocar_em("chefe_rugido", chefe.global_position, -6.0, 0.05)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			chefe.pose_ataque = {"tronco": Vector3(35, 0, 0), "braco_e": Vector3(40, 0, 20), "braco_d": Vector3(40, 0, -20)}
			chefe.velocidade_ataque = Vector3.ZERO
			return false
		if not terminou_corrida:
			var rapidez := chefe.dados.velocidade * (6.5 if chefe.fase2 else 5.5)
			chefe.velocidade_ataque = direcao * rapidez
			percorrido += rapidez * delta
			chefe.pose_ataque = {"tronco": Vector3(30, 0, 0), "braco_e": Vector3(-60, 0, 20), "braco_d": Vector3(-60, 0, -20),
				"perna_e": Vector3(sin(tempo * 25.0) * 45.0, 0, 0), "perna_d": Vector3(-sin(tempo * 25.0) * 45.0, 0, 0)}
			if randf() < 0.5:
				EfeitosVisuais.poeira(chefe.global_position, 2)
			if not acertou and jogador():
				var distancia := FuncoesAuxiliares.distancia_horizontal(pos_jogador(), chefe.global_position)
				if distancia < chefe.dados.raio_colisao + 0.9:
					acertou = jogador().receber_dano(chefe.dano_de_ataque(1.1), chefe.global_position - direcao)
			var bateu := tempo - PREPARO > 0.2 and chefe.is_on_wall()
			if percorrido >= COMPRIMENTO or bateu:
				terminou_corrida = true
				tempo_fim = tempo
				chefe.velocidade_ataque = Vector3.ZERO
				if bateu:
					EfeitosVisuais.poeira(chefe.global_position + direcao * chefe.dados.raio_colisao, 18)
					Audio.tocar_em("chefe_pancada", chefe.global_position, -2.0)
					Eventos.tremer_camera.emit(0.35)
					tempo_fim += 0.6  # Fica tonto depois de bater na parede: janela para punir!
			return false
		chefe.pose_ataque = {"tronco": Vector3(20, 0, 0)}
		return tempo > tempo_fim + 0.6


# --- Giro do Cutelo: gira com a arma estendida -------------------------------------------------
class GiroCutelo:
	extends Ataque
	const PREPARO := 0.55
	var duracao := 2.4
	var raio := 3.5
	var proximo_dano := 0.0

	func iniciar() -> void:
		duracao = 3.0 if chefe.fase2 else 2.4
		raio = chefe.dados.raio_colisao + 2.3
		EfeitosVisuais.telegrafo_circulo(chefe.global_position, raio, PREPARO)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			chefe.pose_ataque = {"braco_e": Vector3(0, 0, 85), "braco_d": Vector3(0, 0, -85), "tronco": Vector3(0, 40.0 * tempo / PREPARO, 0)}
			return false
		var fim := PREPARO + duracao
		if tempo < fim:
			chefe.rumo += delta * 11.0
			chefe.pose_ataque = {"braco_e": Vector3(0, 0, 85), "braco_d": Vector3(0, 0, -85), "arma": Vector3(0, 0, -60)}
			var para_jogador := FuncoesAuxiliares.achatar(pos_jogador() - chefe.global_position)
			chefe.velocidade_ataque = para_jogador.normalized() * chefe.dados.velocidade * 0.75 if para_jogador.length() > 1.0 else Vector3.ZERO
			proximo_dano -= delta
			if proximo_dano <= 0.0:
				proximo_dano = 0.3
				ferir_area(chefe.global_position, raio, 0.6)
				EfeitosVisuais.onda_de_impacto(chefe.global_position, raio, Color(0.9, 0.9, 1.0), 0.2, 0.8)
				Audio.tocar_em("manobra", chefe.global_position, -4.0, 0.1)
			return false
		chefe.velocidade_ataque = Vector3.ZERO
		chefe.pose_ataque = {"tronco": Vector3(25, 0, 10)}
		return tempo > fim + 0.8


# --- Vômito em Leque: rajadas de projéteis ácidos ---------------------------------------------------
class VomitoEmLeque:
	extends Ataque
	const PREPARO := 0.6
	var rajadas := 3
	var feitas := 0
	var proxima := 0.0

	func iniciar() -> void:
		rajadas = 4 if chefe.fase2 else 3
		encarar_jogador()
		Audio.tocar_em("cuspe", chefe.global_position, 0.0, 0.0)

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.girar_para(pos_jogador(), delta, 3.0)
		if tempo < PREPARO:
			chefe.pose_ataque = {"tronco": Vector3(-30.0 * tempo / PREPARO, 0, 0)}
			return false
		if feitas < rajadas:
			proxima -= delta
			chefe.pose_ataque = {"tronco": Vector3(30, 0, 0)}
			if proxima <= 0.0:
				proxima = 0.45
				feitas += 1
				_disparar()
			return false
		chefe.pose_ataque = {}
		return tempo > PREPARO + rajadas * 0.45 + 0.5

	func _disparar() -> void:
		var g := gerenciador()
		if g == null:
			return
		var origem := chefe.global_position + Vector3(0, escala() * 1.4, 0) + chefe.frente() * chefe.dados.raio_colisao
		var alvo := pos_jogador() + Vector3(0, 0.8, 0)
		var base := (alvo - origem).normalized()
		var quantidade := 7 if chefe.fase2 else 5
		var abertura := deg_to_rad(70.0)
		var deslocamento := (feitas % 2) * abertura / float(quantidade) * 0.5
		for i in quantidade:
			var angulo := -abertura * 0.5 + abertura * float(i) / float(quantidade - 1) + deslocamento
			g.disparar_projetil(origem, base.rotated(Vector3.UP, angulo), 13.0, chefe.dano_de_ataque(0.55), 28.0,
				Color(0.6, 1.0, 0.15), 3.0, 0.0, 1.4)
		Audio.tocar_em("cuspe", origem, -2.0, 0.1)


# --- Poças Tóxicas: áreas de dano contínuo perto do jogador -----------------------------------------
class PocaToxica:
	extends Ataque
	const PREPARO := 0.5
	var lancou := false

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"tronco": Vector3(-25, 0, 0), "braco_e": Vector3(-120, 0, 30), "braco_d": Vector3(-120, 0, -30)}
		if tempo >= PREPARO and not lancou:
			lancou = true
			var quantidade := 5 if chefe.fase2 else 3
			var base := pos_jogador() + FuncoesAuxiliares.achatar(jogador().velocity if jogador() else Vector3.ZERO) * 0.5
			var g := gerenciador()
			for i in quantidade:
				var ponto := base if i == 0 else base + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
				if g:
					ponto = g.ponto_navegavel(ponto)
				EfeitosVisuais.telegrafo_circulo(ponto, 2.6, 1.0, Color(0.5, 1.0, 0.1, 0.85))
				var dps := chefe.dano_de_ataque(0.45)
				var a := arvore()
				AtaquesDeChefes.depois(chefe, 1.0, AtaquesDeChefes._criar_poca.bind(a, ponto, dps))
			Audio.tocar_em("cuspe", chefe.global_position, 0.0)
		return tempo > PREPARO + 1.1


# --- Salto Esmagador: pula e cai em cima do jogador ----------------------------------------------
class SaltoEsmagador:
	extends Ataque
	const PREPARO := 0.5
	const DURACAO_VOO := 1.1
	var alvo := Vector3.ZERO
	var origem := Vector3.ZERO
	var decolou := false
	var aterrissou := false
	var tempo_pouso := 0.0
	var raio := 4.5

	func iniciar() -> void:
		encarar_jogador()
		raio = 3.5 + escala() * 0.35

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			chefe.pose_ataque = {"quadril_pos": Vector3(0, -0.25, 0), "tronco": Vector3(30, 0, 0),
				"braco_e": Vector3(30, 0, 20), "braco_d": Vector3(30, 0, -20)}
			return false
		if not decolou:
			decolou = true
			origem = chefe.global_position
			alvo = pos_jogador() + FuncoesAuxiliares.achatar(jogador().velocity if jogador() else Vector3.ZERO) * 0.35
			var g := gerenciador()
			if g:
				alvo = g.ponto_navegavel(alvo)
			EfeitosVisuais.telegrafo_circulo(alvo, raio, DURACAO_VOO)
			chefe.velocity.y = Chefe.GRAVIDADE * DURACAO_VOO * 0.5
			Audio.tocar_em("chefe_rugido", origem, -6.0, 0.1)
			EfeitosVisuais.poeira(origem, 12)
		if not aterrissou:
			var restante := FuncoesAuxiliares.achatar(alvo - chefe.global_position)
			chefe.velocidade_ataque = FuncoesAuxiliares.achatar(alvo - origem) / DURACAO_VOO if restante.length() > 0.4 else Vector3.ZERO
			chefe.pose_ataque = {"braco_e": Vector3(-160, 0, 20), "braco_d": Vector3(-160, 0, -20), "perna_e": Vector3(-40, 0, 0), "perna_d": Vector3(-40, 0, 0)}
			if (tempo > PREPARO + 0.3 and chefe.is_on_floor()) or tempo > PREPARO + DURACAO_VOO + 1.0:
				aterrissou = true
				tempo_pouso = tempo
				chefe.velocidade_ataque = Vector3.ZERO
				ferir_area(chefe.global_position, raio, 1.2)
				EfeitosVisuais.onda_de_impacto(chefe.global_position, raio * 1.4, Color(1.0, 0.45, 0.15), 0.5, 3.0)
				EfeitosVisuais.poeira(chefe.global_position, 24)
				Audio.tocar_em("chefe_pancada", chefe.global_position, 2.0)
				Eventos.tremer_camera.emit(0.6)
			return false
		chefe.pose_ataque = {"quadril_pos": Vector3(0, -0.3, 0), "tronco": Vector3(40, 0, 0)}
		return tempo > tempo_pouso + 0.9


# --- Teleporte: some e reaparece atrás do jogador ----------------------------------------------------
class Teleporte:
	extends Ataque
	var reapareceu := false
	var golpeou := false

	func iniciar() -> void:
		chefe.invulneravel = true
		EfeitosVisuais.particulas(chefe.global_position + Vector3(0, 1.5, 0), Color(0.15, 0.05, 0.2), 30, 5.0, 0.4, 0.8, -1.0)
		Audio.tocar_em("raio", chefe.global_position, -6.0, 0.1)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < 0.4:
			chefe.rig.definir_flash(tempo / 0.4)
			return false
		if tempo < 0.9:
			chefe.rig.raiz.visible = false
			return false
		if not reapareceu:
			reapareceu = true
			var j := jogador()
			var destino := pos_jogador() - (j.direcao_frente() if j else Vector3.FORWARD) * 3.6
			var g := gerenciador()
			if g:
				destino = g.ponto_navegavel(destino)
			chefe.global_position = destino + Vector3(0, 0.3, 0)
			chefe.rig.raiz.visible = true
			chefe.rig.definir_flash(0.0)
			encarar_jogador()
			EfeitosVisuais.particulas(chefe.global_position + Vector3(0, 1.5, 0), Color(0.15, 0.05, 0.2), 30, 5.0, 0.4, 0.8, -1.0)
			EfeitosVisuais.telegrafo_retangulo(chefe.global_position, chefe.frente(), 4.2, 3.0, 0.45)
			chefe.invulneravel = false
		if tempo < 1.35:
			chefe.pose_ataque = {"braco_d": Vector3(-140, 0, -40), "braco_e": Vector3(-140, 0, 40), "tronco": Vector3(-10, 30, 0)}
			return false
		if not golpeou:
			golpeou = true
			chefe.pose_ataque = {"braco_d": Vector3(-40, 0, -10), "braco_e": Vector3(-40, 0, 10), "tronco": Vector3(30, -30, 0)}
			var centro := chefe.global_position + chefe.frente() * 2.2
			ferir_area(centro, 2.2, 0.9)
			EfeitosVisuais.onda_de_impacto(centro, 2.5, Color(0.6, 0.2, 0.8), 0.25, 1.5)
			Audio.tocar_em("zumbi_ataque", centro, 0.0)
		return tempo > 1.9

	func encerrar() -> void:
		chefe.rig.raiz.visible = true
		chefe.rig.definir_flash(0.0)


# --- Onda de Choque: anel que se expande — pule por cima! ----------------------------------------
class OndaCircular:
	extends Ataque
	const PREPARO := 0.9
	const ALCANCE := 22.0
	const DURACAO := 1.8
	var ondas: Array = []
	var quantidade := 1

	func iniciar() -> void:
		quantidade = 2 if chefe.fase2 else 1
		EfeitosVisuais.telegrafo_circulo(chefe.global_position, chefe.dados.raio_colisao + 2.0, PREPARO, Color(1.0, 0.6, 0.1, 0.85))
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "PULE A ONDA DE CHOQUE!", {"duracao": 1.4})

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			var t := tempo / PREPARO
			chefe.pose_ataque = {"braco_e": Vector3(-170.0 * t, 0, 10), "braco_d": Vector3(-170.0 * t, 0, -10), "perna_e": Vector3(-50.0 * t, 0, 0)}
			return false
		while ondas.size() < quantidade and tempo >= PREPARO + ondas.size() * 0.75:
			ondas.append({"inicio": tempo, "acertou": false, "centro": chefe.global_position})
			chefe.pose_ataque = {"tronco": Vector3(30, 0, 0), "braco_e": Vector3(-20, 0, 10), "braco_d": Vector3(-20, 0, -10)}
			EfeitosVisuais.onda_de_impacto(chefe.global_position, ALCANCE, Color(1.0, 0.55, 0.15), DURACAO, 1.2)
			EfeitosVisuais.poeira(chefe.global_position, 20)
			Audio.tocar_em("chefe_pancada", chefe.global_position, 2.0)
			Eventos.tremer_camera.emit(0.45)
		var j := jogador()
		for onda in ondas:
			var t := (tempo - float(onda["inicio"])) / DURACAO
			if t > 1.0 or onda["acertou"] or j == null:
				continue
			var raio := ALCANCE * t
			var distancia := FuncoesAuxiliares.distancia_horizontal(j.global_position, onda["centro"])
			var no_chao := not j.esta_no_ar() and j.global_position.y - (onda["centro"] as Vector3).y < 1.0
			if absf(distancia - raio) < 0.9 and no_chao:
				onda["acertou"] = j.receber_dano(chefe.dano_de_ataque(0.9), onda["centro"])
		return tempo > PREPARO + (quantidade - 1) * 0.75 + DURACAO


# --- Invocação: chama zumbis para a briga -----------------------------------------------------------
class Invocar:
	extends Ataque
	const PREPARO := 1.0
	var invocou := false

	func iniciar() -> void:
		Audio.tocar_em("chefe_rugido", chefe.global_position, 0.0, 0.1)

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"braco_e": Vector3(-160, 0, 40), "braco_d": Vector3(-160, 0, -40), "tronco": Vector3(-20, 0, 0)}
		if tempo >= PREPARO and not invocou:
			invocou = true
			Eventos.tremer_camera.emit(0.3)
			var g := gerenciador()
			var dados_inimigo := BancoDeDados.inimigo(chefe.dados.invocacao)
			if g and dados_inimigo:
				var fase := Corrida.dados_da_fase()
				var mult := Corrida.multiplicador_do_ciclo()
				var quantidade := (3 if chefe.dados.eh_mini else 5) + (2 if chefe.fase2 else 0) + Corrida.ciclo
				for i in quantidade:
					if not g.pode_gerar():
						break
					var angulo := TAU * float(i) / float(quantidade) + randf() * 0.4
					var ponto := chefe.global_position + Vector3(cos(angulo), 0, sin(angulo)) * randf_range(4.0, 7.0)
					ponto = g.ponto_navegavel(ponto)
					EfeitosVisuais.onda_de_impacto(ponto, 1.2, Color(0.5, 1.0, 0.3), 0.4, 1.0)
					g.gerar(dados_inimigo, ponto + Vector3(0, 0.2, 0), false, fase.mult_vida * mult, fase.mult_dano * mult)
			EfeitosVisuais.onda_de_impacto(chefe.global_position, 8.0, Color(0.5, 1.0, 0.3), 0.5, 2.0)
		return tempo > PREPARO + 0.6


# --- Chuva de Destroços: entulho cai do céu ------------------------------------------------------------
class ChuvaDeDestrocos:
	extends Ataque
	const DURACAO := 2.6
	const AVISO := 1.1
	const QUEDA := 20.0
	const RAIO := 1.7
	var proximo := 0.0
	var contagem := 0

	func iniciar() -> void:
		Audio.tocar_em("chefe_rugido", chefe.global_position, -4.0, 0.1)

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"braco_e": Vector3(-170, 0, 20 + sin(tempo * 20.0) * 10.0), "braco_d": Vector3(-170, 0, -20 - sin(tempo * 20.0) * 10.0)}
		if tempo < DURACAO:
			proximo -= delta
			if proximo <= 0.0:
				proximo = 0.15 if chefe.fase2 else 0.22
				contagem += 1
				var j := jogador()
				var base := pos_jogador()
				if j and contagem % 3 == 1:
					# Mira só parte do caminho: quem derrapa e segue andando sai da marca.
					base += FuncoesAuxiliares.achatar(j.velocity) * 0.45
				else:
					base += Vector3(randf_range(-7, 7), 0, randf_range(-7, 7))
				var g := gerenciador()
				if g:
					base = g.ponto_navegavel(base)
					EfeitosVisuais.telegrafo_circulo(base, RAIO, AVISO, Color(1.0, 0.3, 0.05, 0.8))
					g.disparar_projetil(base + Vector3(0, QUEDA * AVISO, 0), Vector3.DOWN, QUEDA, chefe.dano_de_ataque(0.6), 30.0,
						Color(0.55, 0.45, 0.35), 0.0, RAIO, 2.4)
			return false
		chefe.pose_ataque = {}
		return tempo > DURACAO + 1.0


# --- Pancada em Linha: sequência de explosões em linha reta ------------------------------------------
class PancadaEmLinha:
	extends Ataque
	const PREPARO := 0.9
	const COMPRIMENTO := 17.0
	const PASSO := 1.7
	var direcao := Vector3.FORWARD
	var origem := Vector3.ZERO
	var indice := 0
	var proximo := 0.0

	func iniciar() -> void:
		encarar_jogador()
		direcao = chefe.frente()
		origem = chefe.global_position + direcao * chefe.dados.raio_colisao
		EfeitosVisuais.telegrafo_retangulo(origem, direcao, COMPRIMENTO, 2.6, PREPARO)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			var t := tempo / PREPARO
			chefe.pose_ataque = {"braco_d": Vector3(-175.0 * t, 0, -5), "braco_e": Vector3(-175.0 * t, 0, 5), "tronco": Vector3(-20.0 * t, 0, 0)}
			return false
		chefe.pose_ataque = {"braco_d": Vector3(-10, 0, -5), "braco_e": Vector3(-10, 0, 5), "tronco": Vector3(45, 0, 0)}
		var total := int(COMPRIMENTO / PASSO)
		proximo -= delta
		while indice < total and proximo <= 0.0:
			proximo += 0.07
			var ponto := origem + direcao * (PASSO * (indice + 0.5))
			indice += 1
			ferir_area(ponto, 1.6, 0.9)
			EfeitosVisuais.particulas(ponto, Color(0.6, 0.5, 0.4), 8, 6.0, 0.3, 0.6, 14.0)
			EfeitosVisuais.onda_de_impacto(ponto, 1.6, Color(1.0, 0.5, 0.2), 0.25, 1.4)
			if indice % 2 == 0:
				Audio.tocar_em("impacto_forte", ponto, -6.0, 0.15)
		if indice == 1:
			Eventos.tremer_camera.emit(0.4)
		return indice >= total and tempo > PREPARO + total * 0.07 + 0.7


# --- Emergir: afunda no chão, persegue por baixo e irrompe sob o jogador ------------------------------
class Emergir:
	extends Ataque
	var marcou := false
	var emergiu := false
	var proxima_poeira := 0.0
	const RAIO := 3.6

	func iniciar() -> void:
		chefe.invulneravel = true
		Audio.tocar_em("chefe_rugido", chefe.global_position, -4.0, 0.1)

	func atualizar(delta: float) -> bool:
		tempo += delta
		var altura_oculta := -escala() * 2.6
		if tempo < 0.6:
			chefe.rig.raiz.position.y = lerpf(0.0, altura_oculta, tempo / 0.6)
			EfeitosVisuais.poeira(chefe.global_position, 2)
			return false
		if tempo < 2.4:
			chefe.rig.raiz.position.y = altura_oculta
			var para_jogador := FuncoesAuxiliares.achatar(pos_jogador() - chefe.global_position)
			chefe.velocidade_ataque = para_jogador.normalized() * chefe.dados.velocidade * 2.6 if para_jogador.length() > 0.8 else Vector3.ZERO
			proxima_poeira -= delta
			if proxima_poeira <= 0.0:
				proxima_poeira = 0.08
				EfeitosVisuais.poeira(chefe.global_position, 3)
			return false
		if not marcou:
			marcou = true
			chefe.velocidade_ataque = Vector3.ZERO
			EfeitosVisuais.telegrafo_circulo(chefe.global_position, RAIO, 0.7)
			Audio.tocar_em("chefe_pancada", chefe.global_position, -8.0)
		if tempo < 3.1:
			return false
		if not emergiu:
			emergiu = true
			chefe.invulneravel = false
			ferir_area(chefe.global_position, RAIO, 1.2)
			EfeitosVisuais.onda_de_impacto(chefe.global_position, RAIO * 1.4, Color(0.7, 0.5, 0.3), 0.4, 2.5)
			EfeitosVisuais.poeira(chefe.global_position, 28)
			EfeitosVisuais.particulas(chefe.global_position, Color(0.4, 0.3, 0.2), 20, 10.0, 0.35, 0.9, 16.0)
			Eventos.tremer_camera.emit(0.55)
			Audio.tocar_em("chefe_rugido", chefe.global_position, 0.0, 0.1)
		chefe.rig.raiz.position.y = lerpf(chefe.rig.raiz.position.y, 0.0, 1.0 - exp(-14.0 * delta))
		chefe.pose_ataque = {"braco_e": Vector3(-170, 0, 30), "braco_d": Vector3(-170, 0, -30)}
		return tempo > 3.7

	func encerrar() -> void:
		chefe.rig.raiz.position.y = 0.0
		chefe.invulneravel = false


# =============================================================================================
# Ataques do lugar
# --- Pizza Giratória (pizzaria): leque de pizzas rodando rente ao chão -------------------------
class PizzaGiratoria:
	extends Ataque
	const PREPARO := 0.7
	var lancou := false

	func iniciar() -> void:
		encarar_jogador()
		EfeitosVisuais.telegrafo_retangulo(chefe.global_position, chefe.frente(), 14.0, 4.5, PREPARO, Color(1.0, 0.7, 0.1, 0.7))

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			var t := tempo / PREPARO
			chefe.pose_ataque = {"braco_d": Vector3(-40, 0, -90.0 * t), "tronco": Vector3(0, 35.0 * t, 0)}
			return false
		if not lancou:
			lancou = true
			chefe.pose_ataque = {"braco_d": Vector3(-80, 0, 60), "tronco": Vector3(0, -30, 0)}
			var g := gerenciador()
			var quantas := 5 if chefe.fase2 else 3
			for i in quantas:
				var angulo := deg_to_rad(-30.0 + 60.0 * i / maxf(quantas - 1, 1))
				var direcao := chefe.frente().rotated(Vector3.UP, angulo)
				if g:
					g.disparar_projetil(chefe.global_position + Vector3(0, 0.8, 0) + direcao * chefe.dados.raio_colisao, direcao,
						13.0, chefe.dano_de_ataque(0.55), 24.0, Color(1.0, 0.75, 0.2), 0.0, 0.0, 1.6)
			Audio.tocar_em("cuspe", chefe.global_position, -2.0, 0.2)
		return tempo > PREPARO + 0.6


# --- Trem Fantasma (metrô): uma faixa acende no chão e um vagão passa voando por ela -------------
class TremFantasma:
	extends Ataque
	const PREPARO := 1.5
	const COMPRIMENTO := 44.0
	const LARGURA := 3.8
	var origem := Vector3.ZERO
	var direcao := Vector3.FORWARD
	var vagao: MeshInstance3D
	var passou := false

	func iniciar() -> void:
		var alvo := pos_jogador()
		direcao = FuncoesAuxiliares.achatar(alvo - chefe.global_position).normalized().rotated(Vector3.UP, PI * 0.5)
		if direcao.length() < 0.1:
			direcao = Vector3.RIGHT
		origem = alvo - direcao * COMPRIMENTO * 0.5
		EfeitosVisuais.telegrafo_retangulo(origem, direcao, COMPRIMENTO, LARGURA, PREPARO, Color(1.0, 0.9, 0.2, 0.8))
		Audio.tocar_em("chefe_rugido", chefe.global_position, -6.0, 0.1)

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"braco_e": Vector3(-160, 0, 20), "braco_d": Vector3(-160, 0, -20)}
		if tempo >= PREPARO and not passou:
			passou = true
			Audio.tocar_em("trem", origem + direcao * COMPRIMENTO * 0.5, 2.0, 0.0)
			vagao = MeshInstance3D.new()
			var caixa := BoxMesh.new()
			caixa.size = Vector3(3.0, 3.4, 12.0)
			vagao.mesh = caixa
			var material := StandardMaterial3D.new()
			material.albedo_color = Color(0.75, 0.78, 0.82)
			material.emission_enabled = true
			material.emission = Color(0.3, 0.35, 0.4)
			vagao.material_override = material
			chefe.get_tree().current_scene.add_child(vagao)
			vagao.global_position = origem - direcao * 8.0 + Vector3(0, 1.7, 0)
			vagao.look_at(vagao.global_position + direcao, Vector3.UP)
			var t := vagao.create_tween()
			t.tween_property(vagao, "global_position", origem + direcao * (COMPRIMENTO + 8.0) + Vector3(0, 1.7, 0), 0.7)
			t.tween_callback(vagao.queue_free)
			var passos := int(COMPRIMENTO / 3.0)
			for i in passos:
				ferir_area(origem + direcao * (i * 3.0 + 1.5), LARGURA * 0.55, 1.2)
			Eventos.tremer_camera.emit(0.5)
		if tempo >= PREPARO:
			chefe.pose_ataque = {}
		return tempo > PREPARO + 0.9


# --- Barris Radioativos (usina): barris caem nas marcas e viram poças verdes ----------------------
class BarrisRadioativos:
	extends Ataque
	const QUEDA := 1.1
	var alvos: Array[Vector3] = []
	var caiu := false

	func iniciar() -> void:
		var g := gerenciador()
		var quantos := 4 if chefe.fase2 else 3
		for i in quantos:
			var p := pos_jogador() + (Vector3(randf_range(-4.5, 4.5), 0, randf_range(-4.5, 4.5)) if i > 0 else Vector3.ZERO)
			if g:
				p = g.ponto_navegavel(p)
			alvos.append(p)
			EfeitosVisuais.telegrafo_circulo(p, 2.3, QUEDA, Color(0.5, 1.0, 0.15, 0.85))
			if g:
				g.disparar_projetil(p + Vector3(0, 16, 0), Vector3.DOWN, 16.0 / QUEDA, 0.0, 20.0, Color(0.85, 0.85, 0.2), 0.0, 0.0, 1.8)
		Audio.tocar_em("chefe_rugido", chefe.global_position, -6.0, 0.1)

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"braco_e": Vector3(-150, 0, 10), "braco_d": Vector3(-150, 0, -10)}
		if tempo >= QUEDA and not caiu:
			caiu = true
			chefe.pose_ataque = {}
			for p in alvos:
				ferir_area(p, 2.3, 0.7)
				ZonaDePerigo.criar(arvore(), p, 2.4, chefe.dano_de_ataque(0.25), 6.0, "toxico")
				EfeitosVisuais.onda_de_impacto(p, 3.0, Color(0.5, 1.0, 0.2), 0.35, 2.0)
			Audio.tocar_em("explosao", alvos[0], -6.0, 0.1)
		return tempo > QUEDA + 0.5


# --- Desabamento (Marco Zero): entulho em chamas cai em volta e deixa fogo no chão --------------
class Desabamento:
	extends Ataque
	const DURACAO := 2.2
	const AVISO := 1.1
	const QUEDA := 18.0
	var proximo := 0.0

	func iniciar() -> void:
		Audio.tocar_em("chefe_pancada", chefe.global_position, 0.0, 0.1)
		Eventos.tremer_camera.emit(0.6)

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"tronco": Vector3(30, 0, 0), "braco_e": Vector3(-30, 0, 30), "braco_d": Vector3(-30, 0, -30)}
		if tempo < DURACAO:
			proximo -= delta
			if proximo <= 0.0:
				proximo = 0.32 if chefe.fase2 else 0.45
				var g := gerenciador()
				var base := pos_jogador() + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
				if g:
					base = g.ponto_navegavel(base)
					EfeitosVisuais.telegrafo_circulo(base, 2.4, AVISO, Color(1.0, 0.35, 0.05, 0.85))
					g.disparar_projetil(base + Vector3(0, QUEDA * AVISO, 0), Vector3.DOWN, QUEDA, chefe.dano_de_ataque(0.7), 30.0,
						Color(0.35, 0.3, 0.28), 0.0, 2.4, 3.0)
					# O fogo só começa quando o entulho cai (antes acendia junto com o aviso).
					var a := arvore()
					AtaquesDeChefes.depois(chefe, AVISO, AtaquesDeChefes._criar_fogo.bind(a, base, chefe.dano_de_ataque(0.15)))
			return false
		chefe.pose_ataque = {}
		return tempo > DURACAO + 0.8


# =============================================================================================
# Glub Park — O Salva-Vidas
# --- Apito: chama reforço e acelera os zumbis de perto por alguns segundos ------------------------
class Apito:
	extends Ataque
	const PREPARO := 0.9
	const RAIO := 16.0
	var apitou := false

	func iniciar() -> void:
		EfeitosVisuais.telegrafo_circulo(chefe.global_position, RAIO, PREPARO, Color(1.0, 0.85, 0.2, 0.35))

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"braco_d": Vector3(-125, 0, 35), "antebraco_d": Vector3(-70, 0, 0), "tronco": Vector3(-14, 0, 0), "cabeca": Vector3(-10, 0, 0)}
		if tempo >= PREPARO and not apitou:
			apitou = true
			Audio.tocar_em("sirene", chefe.global_position, -6.0, 0.0)
			EfeitosVisuais.onda_de_impacto(chefe.global_position, RAIO, Color(1.0, 0.85, 0.2), 0.5, 1.2)
			EfeitosVisuais.texto_flutuante(chefe.global_position + Vector3(0, escala() * 2.1, 0), "PRIIII!", Constantes.COR_AMARELO, 34)
			var g := gerenciador()
			if g:
				for zumbi in g.alvos_no_raio(chefe.global_position, RAIO, 6.0):
					if zumbi.has_method("apressar"):
						zumbi.apressar(1.45, 5.0)
				var dados_inimigo := BancoDeDados.inimigo(chefe.dados.invocacao)
				var fase := Corrida.dados_da_fase()
				var mult := Corrida.multiplicador_do_ciclo()
				for i in 4 if chefe.fase2 else 3:
					if dados_inimigo == null or not g.pode_gerar():
						break
					var ponto := g.ponto_navegavel(chefe.global_position + Vector3(6.5, 0, 0).rotated(Vector3.UP, TAU * i / 4.0))
					EfeitosVisuais.poeira(ponto, 10)
					g.gerar(dados_inimigo, ponto + Vector3(0, 0.2, 0), false, fase.mult_vida * mult, fase.mult_dano * mult)
		return tempo > PREPARO + 0.7


# --- Boia no Laço: arremessada em arco na marca; quem estiver no chão dentro dela fica preso 1 s ---
class Boia:
	extends Ataque
	const PREPARO := 0.55
	const VOO := 1.05
	const RAIO := 1.9
	var alvo := Vector3.ZERO
	var origem := Vector3.ZERO
	var boia: Node3D
	var caiu := false

	func iniciar() -> void:
		encarar_jogador()

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			chefe.pose_ataque = {"braco_d": Vector3(-190.0 * tempo / PREPARO, 0, -20), "tronco": Vector3(-14, 25, 0)}
			return false
		if boia == null and not caiu:
			var j := jogador()
			alvo = pos_jogador() + FuncoesAuxiliares.achatar(j.velocity if j else Vector3.ZERO) * 0.45
			var g := gerenciador()
			if g:
				alvo = g.ponto_navegavel(alvo)
			origem = chefe.global_position + Vector3(0, escala() * 1.6, 0)
			EfeitosVisuais.telegrafo_circulo(alvo, RAIO, VOO, Color(1.0, 0.45, 0.2, 0.85))
			boia = BoiaDoRio.montar(Color(0.92, 0.25, 0.18), RAIO)
			var pai := EfeitosVisuais.container(arvore())
			(pai if pai else chefe.get_parent()).add_child(boia)
			chefe.pose_ataque = {"braco_d": Vector3(-50, 0, -10), "tronco": Vector3(28, -20, 0)}
			Audio.tocar_em("manobra", chefe.global_position, -2.0, 0.1)
		var t := clampf((tempo - PREPARO) / VOO, 0.0, 1.0)
		if boia:
			boia.global_position = origem.lerp(alvo, t) + Vector3(0, sin(t * PI) * 5.0, 0)
			boia.rotation = Vector3(sin(t * PI) * 0.6, tempo * 9.0, 0)
		if t >= 1.0 and not caiu:
			caiu = true
			var j := jogador()
			var perto := j != null and FuncoesAuxiliares.distancia_horizontal(j.global_position, alvo) < RAIO and absf(j.global_position.y - alvo.y) < 1.2
			if perto and not j.esquivando() and j.receber_dano(chefe.dano_de_ataque(0.6), alvo):
				j.prender(1.0)
				EfeitosVisuais.texto_flutuante(j.global_position + Vector3(0, 2.0, 0), "PRESO!", Constantes.COR_VERMELHO, 30)
			EfeitosVisuais.onda_de_impacto(alvo, RAIO * 1.3, Color(1.0, 0.6, 0.35), 0.3, 1.2)
			Audio.tocar_em("impacto", alvo, -2.0, 0.1)
		return tempo > PREPARO + VOO + 1.0

	func encerrar() -> void:
		if is_instance_valid(boia):
			boia.queue_free()
		boia = null
		caiu = true


# --- Barrigada: a faixa fica molhada e ele escorrega de barriga por ela -----------------------------
class Barrigada:
	extends Ataque
	const PREPARO := 1.0
	const COMPRIMENTO := 19.0
	const LARGURA := 2.8
	const RAPIDEZ := 21.0
	var direcao := Vector3.FORWARD
	var percorrido := 0.0
	var acertou := false
	var fim := -1.0

	func iniciar() -> void:
		encarar_jogador()
		direcao = chefe.frente()
		EfeitosVisuais.telegrafo_retangulo(chefe.global_position, direcao, COMPRIMENTO, LARGURA, PREPARO + 0.8, Color(0.35, 0.8, 1.0, 0.7))
		Audio.tocar_em("chefe_rugido", chefe.global_position, -5.0, 0.05)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			chefe.pose_ataque = {"quadril_pos": Vector3(0, -0.2, 0), "tronco": Vector3(-22, 0, 0), "braco_e": Vector3(-150, 0, 30), "braco_d": Vector3(-150, 0, -30)}
			return false
		if fim < 0.0:
			chefe.pose_ataque = {"quadril_pos": Vector3(0, -0.55, 0), "tronco": Vector3(78, 0, 0), "cabeca": Vector3(-60, 0, 0), "braco_e": Vector3(-170, 0, 35),
				"braco_d": Vector3(-170, 0, -35), "perna_e": Vector3(70, 0, 8), "perna_d": Vector3(70, 0, -8)}
			chefe.velocidade_ataque = direcao * RAPIDEZ
			chefe.deitado = true
			percorrido += RAPIDEZ * delta
			EfeitosVisuais.particulas(chefe.global_position + Vector3(0, 0.3, 0), Color(0.6, 0.95, 1.0), 4, 5.0, 0.18, 0.5)
			if not acertou and jogador():
				var perto := FuncoesAuxiliares.distancia_horizontal(pos_jogador(), chefe.global_position) < LARGURA * 0.5 + 0.4
				if perto and not jogador().esta_no_ar() and pos_jogador().y - chefe.global_position.y < 1.3:
					acertou = jogador().receber_dano(chefe.dano_de_ataque(1.05), chefe.global_position - direcao)
			if percorrido >= COMPRIMENTO or (tempo - PREPARO > 0.2 and chefe.is_on_wall()):
				fim = tempo
				chefe.velocidade_ataque = Vector3.ZERO
				Audio.tocar_em("chefe_pancada", chefe.global_position, -5.0)
			return false
		return tempo > fim + 1.1  # caído de barriga: hora de bater


# =============================================================================================
# Glub Park — O Glubão (o rig dele infla e murcha: ver RigDoGlubao)
# --- Quicada: três pulos com a sombra marcando onde cai ----------------------------------------------
class Quicada:
	extends Ataque
	const PREPARO := 0.45
	const VOO := 0.95
	var pulos := 0
	var inicio := 0.0
	var alvo := Vector3.ZERO
	var origem := Vector3.ZERO
	var no_ar := false
	var raio := 3.4

	func iniciar() -> void:
		inicio = PREPARO
		raio = 2.4 + escala() * 0.35

	func atualizar(delta: float) -> bool:
		tempo += delta
		if not no_ar:
			chefe.pose_ataque = {"esticar": Vector3(0, -0.35, 0)}
			chefe.velocidade_ataque = Vector3.ZERO
			if pulos >= 3:
				return tempo > inicio + 0.45
			if tempo < inicio:
				return false
			no_ar = true
			inicio = tempo
			origem = chefe.global_position
			var salto := FuncoesAuxiliares.achatar(pos_jogador() - origem).limit_length(12.0)
			alvo = origem + salto
			var g := gerenciador()
			if g:
				alvo = g.ponto_navegavel(alvo)
			EfeitosVisuais.telegrafo_circulo(alvo, raio, VOO, Color(0.1, 0.35, 0.05, 0.9))
			chefe.velocity.y = Chefe.GRAVIDADE * VOO * 0.5
			Audio.tocar_em("ollie", origem, 0.0, 0.05)
			return false
		chefe.pose_ataque = {"esticar": Vector3(0, 0.25, 0)}
		chefe.velocidade_ataque = FuncoesAuxiliares.achatar(alvo - origem) / VOO if FuncoesAuxiliares.distancia_horizontal(chefe.global_position, alvo) > 0.4 else Vector3.ZERO
		if (tempo - inicio > 0.3 and chefe.is_on_floor()) or tempo - inicio > VOO + 0.6:
			no_ar = false
			pulos += 1
			inicio = tempo + 0.35
			chefe.velocidade_ataque = Vector3.ZERO
			ferir_area(chefe.global_position, raio, 0.95)
			EfeitosVisuais.onda_de_impacto(chefe.global_position, raio * 1.3, Color(0.5, 1.0, 0.3), 0.35, 2.0)
			EfeitosVisuais.particulas(chefe.global_position, Color(0.5, 1.0, 0.3), 16, 7.0, 0.25, 0.6, 14.0)
			Audio.tocar_em("chefe_pancada", chefe.global_position, -3.0)
			Eventos.tremer_camera.emit(0.35)
		return false


# --- Rolo: vira bola e atravessa a arena; na fase 2 vai e volta ---------------------------------------
class Rolo:
	extends Ataque
	const PREPARO := 1.0
	const COMPRIMENTO := 24.0
	const RAPIDEZ := 17.0
	var direcao := Vector3.FORWARD
	var marcou := -1.0
	var percorrido := 0.0
	var acertou := false
	var passadas := 0

	func iniciar() -> void:
		_marcar()

	func _marcar() -> void:
		encarar_jogador()
		direcao = chefe.frente()
		marcou = tempo
		percorrido = 0.0
		acertou = false
		EfeitosVisuais.telegrafo_retangulo(chefe.global_position, direcao, COMPRIMENTO, chefe.dados.raio_colisao * 2.0 + 0.6, PREPARO, Color(0.6, 1.0, 0.2, 0.8))
		Audio.tocar_em("chefe_rugido", chefe.global_position, -6.0, 0.05)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if marcou < 0.0:
			return true
		if tempo - marcou < PREPARO:
			chefe.pose_ataque = {"bola": Vector3((tempo - marcou) / PREPARO, 0, 0), "rolar": Vector3((tempo - marcou) * -60.0, 0, 0)}
			chefe.velocidade_ataque = Vector3.ZERO
			return false
		if percorrido < COMPRIMENTO:
			chefe.pose_ataque = {"bola": Vector3(1, 0, 0), "rolar": Vector3(percorrido * 32.0, 0, 0)}
			chefe.velocidade_ataque = direcao * RAPIDEZ
			percorrido += RAPIDEZ * delta
			if randf() < 0.5:
				EfeitosVisuais.poeira(chefe.global_position, 2)
			if not acertou and jogador() and FuncoesAuxiliares.distancia_horizontal(pos_jogador(), chefe.global_position) < chefe.dados.raio_colisao + 0.7 \
					and pos_jogador().y - chefe.global_position.y < escala() * 1.4:
				acertou = jogador().receber_dano(chefe.dano_de_ataque(1.1), chefe.global_position - direcao)
			if tempo - marcou > PREPARO + 0.2 and chefe.is_on_wall():
				percorrido = COMPRIMENTO
				Eventos.tremer_camera.emit(0.4)
				Audio.tocar_em("chefe_pancada", chefe.global_position, -2.0)
			if percorrido >= COMPRIMENTO:
				passadas += 1
				marcou = tempo if passadas < (2 if chefe.fase2 else 1) else marcou
				if passadas < (2 if chefe.fase2 else 1):
					_marcar()
			return false
		chefe.velocidade_ataque = Vector3.ZERO
		chefe.pose_ataque = {"tonto": Vector3(12, 0, 0)}
		return tempo - marcou > PREPARO + COMPRIMENTO / RAPIDEZ + 1.0


# --- Jato de Glub: o leque aparece no chão e o jato varre de um lado ao outro ----------------------------
class JatoDeGlub:
	extends Ataque
	const PREPARO := 1.05
	const VARRIDA := 1.0
	const ALCANCE := 13.0
	const RAIOS := 7
	var base := 0.0
	var feitos := 0
	var acertou := false

	func iniciar() -> void:
		encarar_jogador()
		base = chefe.rumo
		for i in RAIOS:
			EfeitosVisuais.telegrafo_retangulo(chefe.global_position, _direcao(i), ALCANCE, 1.9, PREPARO + VARRIDA * i / RAIOS, Color(0.5, 1.0, 0.2, 0.6))

	func _direcao(i: int) -> Vector3:
		return FuncoesAuxiliares.direcao_do_rumo(base + deg_to_rad(lerpf(-42.0, 42.0, i / float(RAIOS - 1))))

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			chefe.pose_ataque = {"inflar": Vector3(0.25 * tempo / PREPARO, 0, 0), "tronco": Vector3(-14, 0, 0)}
			return false
		chefe.pose_ataque = {"inflar": Vector3(-0.15, 0, 0), "tronco": Vector3(18, 0, 0)}
		while feitos < RAIOS and tempo >= PREPARO + VARRIDA * feitos / RAIOS:
			var d := _direcao(feitos)
			chefe.rumo = FuncoesAuxiliares.rumo_da_direcao(d)
			feitos += 1
			for k in 6:
				var p := chefe.global_position + d * (2.0 + k * 2.0)
				EfeitosVisuais.particulas(p + Vector3(0, 0.6, 0), Color(0.5, 1.0, 0.25), 5, 4.0, 0.3, 0.5, 12.0)
				if not acertou:
					acertou = SistemaDeDano.ferir_jogador_em_area(arvore(), p, 1.1, chefe.dano_de_ataque(0.8), 0.6)
			Audio.tocar_em("cuspe", chefe.global_position, -3.0, 0.1)
		return tempo > PREPARO + VARRIDA + 0.7


# --- Encher: puxa o ar (e o skatista), cresce e solta uma onda que se pula --------------------------------
class Encher:
	extends Ataque
	const PREPARO := 1.7
	const ALCANCE := 24.0
	const DURACAO := 1.9
	var soltou := -1.0
	var centro := Vector3.ZERO
	var acertou := false

	func iniciar() -> void:
		EfeitosVisuais.telegrafo_circulo(chefe.global_position, chefe.dados.raio_colisao + 3.0, PREPARO, Color(0.6, 1.0, 0.2, 0.85))
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "ELE VAI SOLTAR O AR: PULE!", {"duracao": 1.6})

	func atualizar(delta: float) -> bool:
		tempo += delta
		var j := jogador()
		if tempo < PREPARO:
			chefe.pose_ataque = {"inflar": Vector3(0.55 * tempo / PREPARO, 0, 0)}
			if j and j.pode_agir() and not j.esquivando():
				var puxa := FuncoesAuxiliares.achatar(chefe.global_position - j.global_position)
				if puxa.length() < 18.0 and puxa.length() > chefe.dados.raio_colisao + 2.5 and j.velocity.dot(puxa.normalized()) < 3.5 and not (j.no_skate and j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND):
					j.velocity += puxa.normalized() * 5.0 * delta
				elif puxa.length() <= chefe.dados.raio_colisao + 2.5:
					j.velocity -= puxa.normalized() * maxf(j.velocity.dot(puxa.normalized()), 0.0) * minf(9.0 * delta, 1.0)  # não encosta nele
			if randf() < 0.6:
				var a := randf() * TAU
				EfeitosVisuais.particulas(chefe.global_position + Vector3(cos(a) * 6.0, 1.0, sin(a) * 6.0), Color(0.85, 1.0, 0.8), 1, 1.5, 0.12, 0.5, 0.0)
			return false
		if soltou < 0.0:
			soltou = tempo
			centro = chefe.global_position
			EfeitosVisuais.onda_de_impacto(centro, ALCANCE, Color(0.5, 1.0, 0.3), DURACAO, 1.4)
			Audio.tocar_em("explosao", centro, -4.0, 0.05)
			Eventos.tremer_camera.emit(0.45)
		chefe.pose_ataque = {"inflar": Vector3(-0.3, 0, 0), "esticar": Vector3(0, -0.15, 0)}
		var t := (tempo - soltou) / DURACAO
		if j and not acertou and t <= 1.0:
			var d := FuncoesAuxiliares.distancia_horizontal(j.global_position, centro)
			if absf(d - ALCANCE * t) < 0.9 and not j.esta_no_ar() and j.global_position.y - centro.y < 1.0:
				acertou = j.receber_dano(chefe.dano_de_ataque(0.9), centro)
		return tempo > soltou + DURACAO


# --- Furo (fase 2): fura, sai voando pelo caminho marcado e murcha 4 s, levando dano em dobro ---------------
class Furo:
	extends Ataque
	const PREPARO := 1.4
	const RAPIDEZ := 19.0
	const MURCHO := 4.0
	const LARGURA := 3.4
	var pontos: Array[Vector3] = []
	var trecho := 0
	var andou := 0.0
	var acertou := false
	var murchou := -1.0

	func iniciar() -> void:
		chefe.invulneravel = false
		pontos = [chefe.global_position]
		var g := gerenciador()
		var arena := arvore().get_first_node_in_group(Constantes.GRUPO_ARENA) as ArenaDoChefe
		var meio := arena.centro if arena else chefe.global_position
		var raio := minf((arena.raio if arena else 18.0) - 5.0, 15.0)
		var angulo := FuncoesAuxiliares.achatar(chefe.global_position - meio).signed_angle_to(Vector3.RIGHT, Vector3.DOWN)
		for i in 4:
			angulo += deg_to_rad(randf_range(120.0, 160.0))
			var p := meio + Vector3(cos(angulo), 0, sin(angulo)) * raio
			if i == 1:
				p = pos_jogador()
			if g:
				p = g.ponto_navegavel(p)
			pontos.append(p)
		var chega := PREPARO
		for i in pontos.size() - 1:
			var d := FuncoesAuxiliares.achatar(pontos[i + 1] - pontos[i])
			EfeitosVisuais.telegrafo_retangulo(pontos[i], d, d.length(), LARGURA, chega, Color(1.0, 0.35, 0.1, 0.75))
			chega += d.length() / RAPIDEZ
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PERIGO, "FUROU! SAIA DO CAMINHO!", {"duracao": 1.8})
		Audio.tocar_em("cuspe", chefe.global_position, 2.0, 0.0)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			chefe.pose_ataque = {"tonto": Vector3(sin(tempo * 40.0) * 10.0, 0, 0), "inflar": Vector3(0.2, 0, 0)}
			return false
		if trecho < pontos.size() - 1:
			var de := pontos[trecho]
			var ate := pontos[trecho + 1]
			var d := FuncoesAuxiliares.achatar(ate - de)
			var total := maxf(d.length(), 0.1)
			andou += RAPIDEZ * delta
			var t := clampf(andou / total, 0.0, 1.0)
			chefe.global_position = de.lerp(ate, t) + Vector3(0, 0.6, 0)
			chefe.velocity = Vector3.ZERO
			chefe.rumo = FuncoesAuxiliares.rumo_da_direcao(d)
			var gasto := (trecho + t) / (pontos.size() - 1)
			chefe.pose_ataque = {"inflar": Vector3(lerpf(0.2, -0.5, gasto), 0, 0), "rolar": Vector3(0, 0, tempo * 900.0), "tronco": Vector3(70, 0, 0)}
			EfeitosVisuais.particulas(chefe.global_position + Vector3(0, 1.2, 0), Color(0.8, 1.0, 0.7), 3, 5.0, 0.25, 0.5, -1.0)
			if not acertou and jogador() and FuncoesAuxiliares.distancia_horizontal(pos_jogador(), chefe.global_position) < LARGURA * 0.5 + 0.3 \
					and absf(pos_jogador().y - chefe.global_position.y) < 2.4:
				acertou = jogador().receber_dano(chefe.dano_de_ataque(1.0), chefe.global_position - d)
			if t >= 1.0:
				trecho += 1
				andou = 0.0
			return false
		if murchou < 0.0:
			murchou = tempo
			chefe.mult_dano_recebido = 2.0
			EfeitosVisuais.onda_de_impacto(chefe.global_position, 4.0, Color(1.0, 0.9, 0.3), 0.4, 1.2)
			Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "MURCHOU: DANO EM DOBRO!", {})
			Audio.tocar_em("queda", chefe.global_position, 0.0, 0.0)
		var volta := clampf((tempo - murchou - MURCHO + 0.8) / 0.8, 0.0, 1.0)
		chefe.pose_ataque = {"murcho": Vector3(1.0 - volta, 0, 0)}
		return tempo > murchou + MURCHO

	func encerrar() -> void:
		chefe.mult_dano_recebido = 1.0


# --- Onda da Piscina (Glub Park): uma onda verde curta atravessa a marca; pule (ou saia da faixa) ---------
class OndaDaPiscina:
	extends Ataque
	const PREPARO := 1.3
	const COMPRIMENTO := 30.0
	const LARGURA := 11.0
	const RAPIDEZ := 15.0
	var origem := Vector3.ZERO
	var direcao := Vector3.FORWARD
	var onda: MeshInstance3D
	var andou := 0.0
	var acertou := false

	func iniciar() -> void:
		var alvo := pos_jogador()
		direcao = FuncoesAuxiliares.achatar(alvo - chefe.global_position).normalized()
		if direcao.length() < 0.1:
			direcao = chefe.frente()
		origem = alvo - direcao * COMPRIMENTO * 0.45
		EfeitosVisuais.telegrafo_retangulo(origem, direcao, COMPRIMENTO, LARGURA, PREPARO + COMPRIMENTO / RAPIDEZ, Color(0.4, 1.0, 0.3, 0.55))
		Audio.tocar_em("sirene", chefe.global_position, -8.0, 0.0)

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"braco_e": Vector3(-150, 0, 25), "braco_d": Vector3(-150, 0, -25)} if tempo < PREPARO else {}
		if tempo < PREPARO:
			return false
		if onda == null and andou == 0.0:
			var m := MalhaLowPoly.new()
			m.prisma(PackedVector2Array([Vector2(-1.6, 0), Vector2(0.9, 0), Vector2(0.5, 0.9), Vector2(1.0, 1.5), Vector2(0.2, 1.6), Vector2(-0.7, 0.9)]), LARGURA,
				Color(0.3, 0.85, 0.25), Transform3D.IDENTITY, Color(0.85, 1.0, 0.75))
			onda = MeshInstance3D.new()
			onda.mesh = m.construir(Materiais.cenario())
			onda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var pai := EfeitosVisuais.container(arvore())
			(pai if pai else chefe.get_parent()).add_child(onda)
			onda.global_position = origem
			onda.rotation.y = FuncoesAuxiliares.rumo_da_direcao(direcao)
			Audio.tocar_em("cuspe", origem, 0.0, 0.0)
		andou += RAPIDEZ * delta
		var some := clampf((COMPRIMENTO - andou) / 4.0, 0.05, 1.0)
		if is_instance_valid(onda):
			onda.global_position = origem + direcao * andou
			onda.scale.y = some * clampf(andou / 3.0, 0.1, 1.0)
			EfeitosVisuais.particulas(onda.global_position + Vector3(randf_range(-4, 4), 1.2, 0), Color(0.75, 1.0, 0.6), 2, 4.0, 0.2, 0.5)
		var j := jogador()
		if j and not acertou and andou < COMPRIMENTO:
			var l := j.global_position - (origem + direcao * andou)
			var frente := l.dot(direcao)
			var lado := (l - direcao * frente)
			lado.y = 0.0
			if absf(frente) < 0.9 and lado.length() < LARGURA * 0.5 and not j.esta_no_ar() and l.y < 0.8:
				acertou = j.receber_dano(chefe.dano_de_ataque(0.75), origem)
				if acertou:
					j.velocity += direcao * 8.0
		return andou >= COMPRIMENTO

	func encerrar() -> void:
		if is_instance_valid(onda):
			onda.queue_free()
		onda = null
