class_name AtaquesDeChefes
## Biblioteca de ataques dos chefes. Cada ataque é uma pequena máquina de estados com
## AVISO (telegrafia visível) → EXECUÇÃO → RECUPERAÇÃO, o que torna todos desviáveis.
## Ataques: pancada, investida, giro_cutelo, vomito_em_leque, poca_toxica, salto_esmagador,
## teleporte, onda_circular, invocar, chuva_de_destrocos, pancada_em_linha, emergir.
## Ataques do lugar (qualquer chefe ganha o do lugar em que luta, ver ataque_do_lugar):
## pizza_giratoria (pizzaria), trem_fantasma (metrô), barris_radioativos (usina) e
## desabamento (Marco Zero).

const NOMES := {
	"pancada": "Pancada", "investida": "Investida", "giro_cutelo": "Giro do Cutelo",
	"vomito_em_leque": "Vômito em Leque", "poca_toxica": "Poças Tóxicas", "salto_esmagador": "Salto Esmagador",
	"teleporte": "Teleporte", "onda_circular": "Onda de Choque", "invocar": "Invocação",
	"chuva_de_destrocos": "Chuva de Destroços", "pancada_em_linha": "Pancada em Linha", "emergir": "Emergir",
	"pizza_giratoria": "Pizza Giratória", "trem_fantasma": "Trem Fantasma", "barris_radioativos": "Barris Radioativos",
	"desabamento": "Desabamento",
}
## O ataque que o lugar empresta a qualquer chefe que lute nele (id da fase → ataque).
const ATAQUE_DO_LUGAR := {
	"pizzaria": "pizza_giratoria", "metro": "trem_fantasma", "usina": "barris_radioativos", "marco_zero": "desabamento",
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
		"trem_fantasma", "desabamento":
			return 1.3
	return 1.0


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
			var rapidez := chefe.velocidade * (6.5 if chefe.fase2 else 5.5)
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
			chefe.velocidade_ataque = para_jogador.normalized() * chefe.velocidade * 0.75 if para_jogador.length() > 1.0 else Vector3.ZERO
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
				a.create_timer(1.0, false).timeout.connect(AtaquesDeChefes._criar_poca.bind(a, ponto, dps))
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
			chefe.velocidade_ataque = para_jogador.normalized() * chefe.velocidade * 2.6 if para_jogador.length() > 0.8 else Vector3.ZERO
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
					a.create_timer(AVISO, false).timeout.connect(AtaquesDeChefes._criar_fogo.bind(a, base, chefe.dano_de_ataque(0.15)))
			return false
		chefe.pose_ataque = {}
		return tempo > DURACAO + 0.8
