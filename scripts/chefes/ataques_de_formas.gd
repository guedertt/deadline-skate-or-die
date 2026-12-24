class_name AtaquesDeFormas
## Os golpes que nasceram com as formas dos chefes (6.3). Mesma regra de AtaquesDeChefes: AVISO → EXECUÇÃO → RECUPERAÇÃO, tudo
## desviável com derrapada e também com ollie ou distância. Os seis primeiros são de uma terceira forma só.


static func criar(id: String, chefe: Chefe) -> AtaquesDeChefes.Ataque:
	match id:
		"esfregoes_vivos": return EsfregoesVivos.new(chefe)
		"capotagem": return Capotagem.new(chefe)
		"vagao_sem_fim": return VagaoSemFim.new(chefe)
		"geiser": return Geiser.new(chefe)
		"linha_de_montagem": return LinhaDeMontagem.new(chefe)
		"sorriso": return Sorriso.new(chefe)
	match id:
		"varrida": return Varrida.new(chefe)
		"sequencia": return Sequencia.new(chefe)
		"bote_da_grade": return BoteDaGrade.new(chefe)
		"puxao": return Puxao.new(chefe)
		"copia": return Copia.new(chefe)
		"nado": return Nado.new(chefe)
		"divisao": return Divisao.new(chefe)
	return null


## O skatista está no chão (ou rente a ele) nesta altura? Quem pulou ou está no corrimão passa por cima.
static func rente(j: Jogador, y: float, altura := 0.9) -> bool:
	return not j.esta_no_ar() and absf(j.global_position.y - y) < altura and not (j.no_skate and j.skate.estado == ControladorDoSkate.EstadoSkate.GRIND)


static func no_mundo(chefe: Chefe, malha: Mesh) -> MeshInstance3D:
	var peca := MeshInstance3D.new()
	peca.mesh = malha
	var pai := EfeitosVisuais.container(chefe.get_tree())
	(pai if pai else chefe.get_parent()).add_child(peca)
	return peca


static func soltar(pecas: Array) -> void:
	for p: Variant in pecas:
		if is_instance_valid(p):
			(p as Node).queue_free()
	pecas.clear()


# =============================================================================================
# --- Varrida: meia-lua rente ao chão com o que ele tiver na mão. Pule! ------------------------------
class Varrida:
	extends AtaquesDeChefes.Ataque
	const PREPARO := 0.95
	const GOLPE := 0.3
	const ABERTURA := 200.0
	const TIRAS := 9
	var raio := 5.0
	var base := 0.0
	var acertou := false
	var soou := false

	func iniciar() -> void:
		encarar_jogador()
		base = chefe.rumo
		raio = chefe.dados.raio_colisao + 2.2 + escala() * 0.8
		for i in TIRAS:
			var dir := FuncoesAuxiliares.direcao_do_rumo(base + deg_to_rad(lerpf(ABERTURA * 0.5, -ABERTURA * 0.5, i / float(TIRAS - 1))))
			EfeitosVisuais.telegrafo_retangulo(chefe.global_position, dir, raio, raio * 0.42, PREPARO + GOLPE * i / TIRAS, Color(1.0, 0.75, 0.1, 0.55))

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			var t := smoothstep(0.0, 1.0, tempo / PREPARO)
			chefe.pose_ataque = {"tronco": Vector3(24, 65.0 * t, 0), "braco_d": Vector3(-55, 0, -70.0 * t), "braco_e": Vector3(-70, 0, 30.0 * t), "quadril_pos": Vector3(0, -0.12 * t, 0)}
			return false
		var g := clampf((tempo - PREPARO) / GOLPE, 0.0, 1.0)
		chefe.pose_ataque = {"tronco": Vector3(30, lerpf(65.0, -75.0, g), 0), "braco_d": Vector3(-65, 0, lerpf(-70.0, 50.0, g)), "braco_e": Vector3(-60, 0, 10), "quadril_pos": Vector3(0, -0.14, 0)}
		if not soou:
			soou = true
			Audio.tocar_em("chefe_pancada", chefe.global_position, -5.0, 0.1)
			EfeitosVisuais.onda_de_impacto(chefe.global_position, raio, Color(1.0, 0.8, 0.3), 0.3, 0.6)
		var j := jogador()
		if g < 1.0 and j and not acertou and AtaquesDeFormas.rente(j, chefe.global_position.y, 1.1):
			var para := FuncoesAuxiliares.achatar(j.global_position - chefe.global_position)
			var angulo := rad_to_deg(angle_difference(base, FuncoesAuxiliares.rumo_da_direcao(para)))
			var agora := lerpf(ABERTURA * 0.5, -ABERTURA * 0.5, g)
			if para.length() < raio and absf(angulo) < ABERTURA * 0.5 + 6.0 and angulo >= agora - 25.0 and angulo <= agora + 40.0:
				acertou = j.receber_dano(chefe.dano_de_ataque(0.9), chefe.global_position)
		return tempo > PREPARO + GOLPE + 0.7


# --- Esfregões Vivos (Zelador, forma 3): saem das costas e batem um por vez, em leque ----------------
class EsfregoesVivos:
	extends AtaquesDeChefes.Ataque
	const PREPARO := 1.0
	const ENTRE := 0.32
	const QUANTOS := 5
	const COMPRIMENTO := 15.0
	const LARGURA := 1.9
	var direcoes: Array[Vector3] = []
	var cabos: Array = []
	var batidos := 0
	var acertou := false
	var origem := Vector3.ZERO

	func iniciar() -> void:
		encarar_jogador()
		origem = chefe.global_position
		var sentido := 1.0 if randf() < 0.5 else -1.0
		for i in QUANTOS:
			var d := FuncoesAuxiliares.direcao_do_rumo(chefe.rumo + deg_to_rad((i - 2) * 24.0 * sentido))
			direcoes.append(d)
			EfeitosVisuais.telegrafo_retangulo(origem, d, COMPRIMENTO, LARGURA, PREPARO + ENTRE * i, Color(0.6, 0.85, 1.0, 0.7))
			var m := MalhaLowPoly.new()
			m.viga(Vector3.ZERO, Vector3(0, 0, COMPRIMENTO - 1.4), Vector2(0.16, 0.16), Color(0.5, 0.34, 0.18))
			for k in 7:
				m.viga(Vector3(0, 0, COMPRIMENTO - 1.5), Vector3((k - 3) * 0.3, -0.12, COMPRIMENTO - 0.1), Vector2(0.17, 0.12), Color(0.82, 0.83, 0.78) if k % 2 == 0 else Color(0.62, 0.68, 0.66))
			var cabo := AtaquesDeFormas.no_mundo(chefe, m.construir(Materiais.cenario()))
			cabo.global_position = origem + Vector3(0, escala() * 0.9, 0)
			cabo.scale = Vector3.ONE * 0.05
			cabos.append(cabo)
		Audio.tocar_em("cuspe", origem, 0.0, 0.0)

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"tronco": Vector3(38, 0, sin(tempo * 9.0) * 6.0), "braco_e": Vector3(-20, 0, 40), "braco_d": Vector3(-20, 0, -40), "cabeca": Vector3(-34, 0, 0)}
		for i in cabos.size():
			var cabo: MeshInstance3D = cabos[i]
			if not is_instance_valid(cabo):
				continue
			var falta := PREPARO + ENTRE * i - tempo
			var alto := 1.15 + sin(tempo * 6.0 + i) * 0.12
			var desce := clampf(1.0 - falta / 0.14, 0.0, 1.0)
			var volta := clampf((-falta - 0.35) / 0.4, 0.0, 1.0)
			var inclina := lerpf(alto, 0.05, desce)
			var d := direcoes[i]
			cabo.global_transform = Transform3D(Basis.looking_at(-(d * cos(inclina) + Vector3.UP * sin(inclina)), Vector3.UP if inclina < 1.4 else d), origem + Vector3(0, lerpf(escala() * 0.9, 0.2, desce), 0))
			cabo.scale = Vector3.ONE * clampf(minf(tempo / 0.4, 1.0) * (1.0 - volta), 0.05, 1.0)
		while batidos < QUANTOS and tempo >= PREPARO + ENTRE * batidos:
			var d := direcoes[batidos]
			batidos += 1
			EfeitosVisuais.poeira(origem + d * COMPRIMENTO * 0.8, 8)
			Audio.tocar_em("impacto_forte", origem + d * 8.0, -3.0, 0.12)
			var j := jogador()
			if j and not acertou and AtaquesDeFormas.rente(j, origem.y, 1.2):
				var l := FuncoesAuxiliares.achatar(j.global_position - origem)
				if l.dot(d) > 0.0 and l.dot(d) < COMPRIMENTO and (l - d * l.dot(d)).length() < LARGURA * 0.5 + 0.2:
					acertou = j.receber_dano(chefe.dano_de_ataque(0.95), origem)
		return tempo > PREPARO + ENTRE * QUANTOS + 0.9

	func encerrar() -> void:
		AtaquesDeFormas.soltar(cabos)


# --- Capotagem (Rei do Trânsito, forma 3): o carro rola de lado por uma faixa larga -------------------
class Capotagem:
	extends AtaquesDeChefes.Ataque
	const PREPARO := 1.25
	const COMPRIMENTO := 22.0
	const LARGURA := 6.0
	const RAPIDEZ := 17.0
	var direcao := Vector3.FORWARD
	var andou := 0.0
	var acertou := false
	var fim := -1.0

	func iniciar() -> void:
		encarar_jogador()
		direcao = chefe.frente()
		EfeitosVisuais.telegrafo_retangulo(chefe.global_position, direcao, COMPRIMENTO, LARGURA, PREPARO, Color(1.0, 0.3, 0.05, 0.75))
		Audio.tocar_em("chefe_rugido", chefe.global_position, -5.0, 0.0)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			chefe.pose_ataque = {"capota": Vector3(-16.0 * sin(tempo * 14.0), 0, 0), "quadril_pos": Vector3(0, -0.15, 0)}
			return false
		if fim < 0.0:
			andou += RAPIDEZ * delta
			chefe.velocidade_ataque = direcao * RAPIDEZ
			chefe.pose_ataque = {"rolar": Vector3(andou / COMPRIMENTO * 1080.0, 0, 0)}
			if randf() < 0.6:
				EfeitosVisuais.particulas(chefe.global_position + Vector3(randf_range(-2, 2), 0.3, randf_range(-2, 2)), Color(1.0, 0.7, 0.2), 4, 6.0, 0.2, 0.4)
			var j := jogador()
			if j and not acertou:
				var l := FuncoesAuxiliares.achatar(j.global_position - chefe.global_position)
				if absf(l.dot(direcao)) < 2.0 and (l - direcao * l.dot(direcao)).length() < LARGURA * 0.5 and j.global_position.y - chefe.global_position.y < 3.0:
					acertou = j.receber_dano(chefe.dano_de_ataque(1.1), chefe.global_position - direcao)
			if andou >= COMPRIMENTO or (andou > 3.0 and chefe.is_on_wall()):
				fim = tempo
				chefe.velocidade_ataque = Vector3.ZERO
				Eventos.tremer_camera.emit(0.5)
				Audio.tocar_em("chefe_pancada", chefe.global_position, 0.0)
			return false
		chefe.pose_ataque = {"capota": Vector3(sin(tempo * 9.0) * 5.0, 0, 0)}
		return tempo > fim + 1.1  # de rodas para o ar: hora de bater


# --- Vagão Sem Fim (Mãe do Metrô, forma 3): vira trem e passa pela arena em três trechos ------------------
class VagaoSemFim:
	extends AtaquesDeChefes.Ataque
	const PREPARO := 1.5
	const RAPIDEZ := 18.0
	const LARGURA := 3.4
	const VAGOES := 4
	const DISTANCIA := 3.6
	var pontos: Array[Vector3] = []
	var total := 0.0
	var andou := 0.0
	var acertou := 0.0
	var vagoes: Array = []

	func iniciar() -> void:
		var arena := arvore().get_first_node_in_group(Constantes.GRUPO_ARENA) as ArenaDoChefe
		var meio := arena.centro if arena else pos_jogador()
		var raio := minf((arena.raio if arena else 18.0) - 4.0, 15.0)
		pontos = [chefe.global_position]
		var ida := FuncoesAuxiliares.achatar(pos_jogador() - chefe.global_position)
		var angulo := atan2(ida.z, ida.x)
		pontos.append(_dentro(pos_jogador() + ida.normalized() * 6.0, meio, raio))
		angulo += deg_to_rad(randf_range(110.0, 150.0)) * (1.0 if randf() < 0.5 else -1.0)
		pontos.append(_dentro(meio + Vector3(cos(angulo), 0, sin(angulo)) * raio, meio, raio))
		pontos.append(_dentro(meio - Vector3(cos(angulo), 0, sin(angulo)).rotated(Vector3.UP, 0.5) * raio, meio, raio))
		var chega := PREPARO
		for i in pontos.size() - 1:
			var d := FuncoesAuxiliares.achatar(pontos[i + 1] - pontos[i])
			EfeitosVisuais.telegrafo_retangulo(pontos[i], d, d.length(), LARGURA, chega, Color(1.0, 0.85, 0.15, 0.7))
			chega += d.length() / RAPIDEZ
			total += d.length()
		for i in VAGOES:
			var vagao := AtaquesDeFormas.no_mundo(chefe, ConstrutorDeFormas.vagao(chefe.dados, i))
			vagao.scale = Vector3.ONE * escala() * 0.62
			vagao.visible = false
			vagoes.append(vagao)
		Audio.tocar_em("trem", chefe.global_position, -2.0, 0.0)

	func _dentro(p: Vector3, meio: Vector3, raio: float) -> Vector3:
		var d := FuncoesAuxiliares.achatar(p - meio).limit_length(raio)
		var g := gerenciador()
		var alvo := Vector3(meio.x + d.x, chefe.global_position.y, meio.z + d.z)
		return g.ponto_navegavel(alvo) if g else alvo

	## Lugar e direção a `s` metros do começo do caminho.
	func no_caminho(s: float) -> Array:
		var falta := maxf(s, 0.0)
		for i in pontos.size() - 1:
			var d := pontos[i + 1] - pontos[i]
			var c := FuncoesAuxiliares.achatar(d).length()
			if falta <= c or i == pontos.size() - 2:
				return [pontos[i] + d * clampf(falta / maxf(c, 0.1), 0.0, 1.0), FuncoesAuxiliares.achatar(d).normalized()]
			falta -= c
		return [pontos[-1], Vector3.FORWARD]

	func atualizar(delta: float) -> bool:
		tempo += delta
		acertou = maxf(acertou - delta, 0.0)
		if tempo < PREPARO:
			chefe.girar_para(pontos[1], delta, 6.0)
			chefe.pose_ataque = {"esticar": Vector3(tempo / PREPARO, 0, 0), "tronco": Vector3(-10, 0, 0)}
			return false
		andou += RAPIDEZ * delta
		var resta := total + VAGOES * DISTANCIA
		var cabeca := no_caminho(minf(andou, total))
		chefe.global_position = (cabeca[0] as Vector3) + Vector3(0, 0.2, 0)
		chefe.velocity = Vector3.ZERO
		chefe.rumo = FuncoesAuxiliares.rumo_da_direcao(cabeca[1])
		chefe.pose_ataque = {"esticar": Vector3(1, 0, 0)}
		_ferir_perto(chefe.global_position, 1.0)
		for i in vagoes.size():
			var s := andou - (i + 1) * DISTANCIA
			var v: MeshInstance3D = vagoes[i]
			v.visible = s > 0.0 and s < total - 1.0
			if v.visible:
				var lugar := no_caminho(s)
				v.global_position = lugar[0]
				v.rotation.y = FuncoesAuxiliares.rumo_da_direcao(lugar[1])
				_ferir_perto(lugar[0], 0.7)
		return andou >= resta + RAPIDEZ * 0.7

	func _ferir_perto(p: Vector3, fator: float) -> void:
		var j := jogador()
		if j and acertou <= 0.0 and FuncoesAuxiliares.distancia_horizontal(j.global_position, p) < LARGURA * 0.5 + 0.1 and absf(j.global_position.y - p.y) < 2.6:
			if j.receber_dano(chefe.dano_de_ataque(fator), p):
				acertou = 1.2

	func encerrar() -> void:
		AtaquesDeFormas.soltar(vagoes)


# --- Gêiser de Glub (Glubão, forma 3): colunas de Glub abrem uma atrás da outra, seguindo o skatista -----
class Geiser:
	extends AtaquesDeChefes.Ataque
	const QUANTOS := 6
	const ENTRE := 0.42
	const AVISO := 1.0
	const RAIO := 2.1
	var furos: Array = []
	var abertos := 0

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"esticar": Vector3(0, 0.3 * absf(sin(tempo * 5.0)), 0), "braco_e": Vector3(-150, 0, 20), "braco_d": Vector3(-150, 0, -20)}
		if furos.size() < QUANTOS and tempo >= furos.size() * ENTRE:
			var j := jogador()
			# Mira um pouco adiante: quem muda de direção sai da marca.
			var p := pos_jogador() + FuncoesAuxiliares.achatar(j.velocity if j else Vector3.ZERO) * (0.35 if furos.size() % 2 == 1 else 0.0)
			var g := gerenciador()
			furos.append([g.ponto_navegavel(p) if g else p, tempo + AVISO])
			EfeitosVisuais.telegrafo_circulo(furos[-1][0], RAIO, AVISO, Color(0.45, 1.0, 0.2, 0.85))
		while abertos < furos.size() and tempo >= float(furos[abertos][1]):
			var p: Vector3 = furos[abertos][0]
			abertos += 1
			ferir_area(p, RAIO, 0.75)
			for k in 4:
				EfeitosVisuais.particulas(p + Vector3(0, k * 1.1, 0), Color(0.45, 1.0, 0.25), 10, 9.0 - k, 0.4, 0.8, 14.0)
			EfeitosVisuais.onda_de_impacto(p, RAIO * 1.2, Color(0.5, 1.0, 0.3), 0.3, 2.4)
			Audio.tocar_em("cuspe", p, 0.0, 0.15)
		return tempo > QUANTOS * ENTRE + AVISO + 0.7


# --- Linha de Montagem (Prensa, forma 3): prensas caem em faixas alternadas; troque de faixa ----------------
class LinhaDeMontagem:
	extends AtaquesDeChefes.Ataque
	const AVISO := 1.25
	const FAIXAS := 7
	const LARGURA := 3.6
	const COMPRIMENTO := 26.0
	const GOLPES := 3
	var origem := Vector3.ZERO
	var direcao := Vector3.FORWARD
	var lado := Vector3.RIGHT
	var feitos := 0
	var avisados := 0
	var blocos: Array = []

	func iniciar() -> void:
		encarar_jogador()
		direcao = chefe.frente()
		lado = Vector3.UP.cross(direcao)
		origem = pos_jogador() - direcao * COMPRIMENTO * 0.5
		origem.y = chefe.global_position.y
		_avisar()

	func _faixa(i: int) -> Vector3:
		return origem + lado * (i - (FAIXAS - 1) * 0.5) * LARGURA

	func _avisar() -> void:
		for i in FAIXAS:
			if (i + avisados) % 2 == (FAIXAS / 2) % 2:
				EfeitosVisuais.telegrafo_retangulo(_faixa(i), direcao, COMPRIMENTO, LARGURA - 0.3, AVISO, Color(1.0, 0.6, 0.05, 0.75))
		avisados += 1
		Audio.tocar_em("sirene", chefe.global_position, -14.0, 0.0)

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.pose_ataque = {"prensar": Vector3(clampf(1.0 - fmod(tempo, AVISO) / 0.3, 0.0, 1.0) if feitos > 0 else 0.0, 0, 0), "braco_d": Vector3(-120, 0, -20), "braco_e": Vector3(-120, 0, 20)}
		if feitos < GOLPES and tempo >= AVISO * (feitos + 1):
			_bater()
			if feitos < GOLPES:
				_avisar()
		return tempo > AVISO * GOLPES + 0.8

	func _bater() -> void:
		AtaquesDeFormas.soltar(blocos)
		var j := jogador()
		for i in FAIXAS:
			if (i + feitos) % 2 != (FAIXAS / 2) % 2:
				continue
			var m := MalhaLowPoly.new()
			for k in 5:
				m.caixa(Vector3(0, 0.55, (k + 0.5) * COMPRIMENTO / 5.0), Vector3(LARGURA - 0.5, 1.1, COMPRIMENTO / 5.0 - 0.5), Color(0.34, 0.34, 0.37), Vector3.ZERO, Color(0.95, 0.65, 0.08))
			var bloco := AtaquesDeFormas.no_mundo(chefe, m.construir(Materiais.cenario()))
			bloco.global_transform = Transform3D(Basis.looking_at(-direcao, Vector3.UP), _faixa(i) + Vector3(0, 0.05, 0))
			var t := bloco.create_tween()
			t.tween_interval(0.25)
			t.tween_property(bloco, "global_position:y", bloco.global_position.y + 9.0, 0.45)
			t.tween_callback(bloco.queue_free)
			blocos.append(bloco)
			if j:
				var l := FuncoesAuxiliares.achatar(j.global_position - _faixa(i))
				if absf(l.dot(lado)) < (LARGURA - 0.3) * 0.5 and l.dot(direcao) > 0.0 and l.dot(direcao) < COMPRIMENTO and absf(j.global_position.y - origem.y) < 2.4:
					j.receber_dano(chefe.dano_de_ataque(0.85), _faixa(i))
		feitos += 1
		Eventos.tremer_camera.emit(0.35)
		Audio.tocar_em("chefe_pancada", pos_jogador(), -3.0, 0.05)

	func encerrar() -> void:
		AtaquesDeFormas.soltar(blocos)


# --- O Sorriso (Pro Morto, forma 3): a boca do cartaz persegue pelo chão, para, e fecha ------------------------
class Sorriso:
	extends AtaquesDeChefes.Ataque
	const PERSEGUE := 1.3
	const PARA := 0.8
	const RAIO := 3.0
	const RAPIDEZ := 8.5
	const MORDIDAS := 2
	var boca: MeshInstance3D
	var em := Vector3.ZERO
	var inicio := 0.0
	var parou := false
	var mordidas := 0

	func iniciar() -> void:
		encarar_jogador()
		em = chefe.global_position + chefe.frente() * 3.0
		boca = AtaquesDeFormas.no_mundo(chefe, ConstrutorDeFormas.boca_do_cartaz())
		boca.global_position = em + Vector3(0, 0.12, 0)

	func atualizar(delta: float) -> bool:
		tempo += delta
		var t := tempo - inicio
		chefe.pose_ataque = {"braco_e": Vector3(-80, 0, 70), "braco_d": Vector3(-80, 0, -70), "cabeca": Vector3(-20, 0, sin(tempo * 7.0) * 10.0)}
		if mordidas >= MORDIDAS:
			return t > 0.7
		if t < PERSEGUE:
			var alvo := pos_jogador()
			alvo.y = lerpf(em.y, alvo.y if absf(alvo.y - em.y) < 3.0 and not (jogador() and jogador().esta_no_ar()) else em.y, 0.2)
			em = em.move_toward(alvo, RAPIDEZ * delta)
			_abrir(1.0)
			return false
		if not parou:
			parou = true
			EfeitosVisuais.telegrafo_circulo(em, RAIO, PARA, Color(1.0, 0.1, 0.2, 0.9))
			Audio.tocar_em("mordida_do_shape", em, -6.0, 0.0)
		if t < PERSEGUE + PARA:
			_abrir(1.15)
			return false
		ferir_area(em, RAIO, 1.05)
		_abrir(0.15)
		EfeitosVisuais.onda_de_impacto(em, RAIO * 1.2, Color(1.0, 0.95, 0.85), 0.3, 1.6)
		Audio.tocar_em("chefe_pancada", em, -3.0, 0.1)
		Eventos.tremer_camera.emit(0.3)
		mordidas += 1
		inicio = tempo
		parou = false
		if mordidas >= MORDIDAS and is_instance_valid(boca):
			boca.queue_free()
		return false

	func _abrir(quanto: float) -> void:
		if is_instance_valid(boca):
			boca.global_position = em + Vector3(0, 0.12, 0)
			boca.rotation.y = lerp_angle(boca.rotation.y, chefe.rumo, 0.2)
			boca.scale = Vector3(RAIO, 1.0, RAIO * quanto)

	func encerrar() -> void:
		if is_instance_valid(boca):
			boca.queue_free()


# =============================================================================================
# --- Sequência (Rei, forma 2): três investidas curtas, cada uma mirando de novo ------------------------------
class Sequencia:
	extends AtaquesDeChefes.Ataque
	const PREPARO := 0.8
	const COMPRIMENTO := 13.0
	const RAPIDEZ := 19.0
	const VEZES := 3
	var direcao := Vector3.FORWARD
	var inicio := 0.0
	var andou := 0.0
	var feitas := 0
	var acertou := false

	func iniciar() -> void:
		_mirar()

	func _mirar() -> void:
		encarar_jogador()
		direcao = chefe.frente()
		inicio = tempo
		andou = 0.0
		acertou = false
		EfeitosVisuais.telegrafo_retangulo(chefe.global_position, direcao, COMPRIMENTO, chefe.dados.raio_colisao * 2.0 + 0.6, PREPARO, Color(1.0, 0.95, 0.6, 0.8))
		Audio.tocar_em("sirene", chefe.global_position, -12.0, 0.0)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if feitas >= VEZES:
			chefe.pose_ataque = {"tronco": Vector3(28, 0, 0)}
			return tempo > inicio + 1.0
		if tempo - inicio < PREPARO:
			chefe.velocidade_ataque = Vector3.ZERO
			chefe.pose_ataque = {"tronco": Vector3(32, 0, 0), "braco_e": Vector3(35, 0, 22), "braco_d": Vector3(35, 0, -22)}
			return false
		chefe.velocidade_ataque = direcao * RAPIDEZ
		andou += RAPIDEZ * delta
		chefe.pose_ataque = {"tronco": Vector3(36, 0, 0), "braco_e": Vector3(-60, 0, 20), "braco_d": Vector3(-60, 0, -20),
			"perna_e": Vector3(sin(tempo * 25.0) * 45.0, 0, 0), "perna_d": Vector3(-sin(tempo * 25.0) * 45.0, 0, 0)}
		if not acertou and jogador() and FuncoesAuxiliares.distancia_horizontal(pos_jogador(), chefe.global_position) < chefe.dados.raio_colisao + 0.8 \
				and pos_jogador().y - chefe.global_position.y < escala() * 1.2:
			acertou = jogador().receber_dano(chefe.dano_de_ataque(0.8), chefe.global_position - direcao)
		if andou >= COMPRIMENTO or (andou > 3.0 and chefe.is_on_wall()):
			chefe.velocidade_ataque = Vector3.ZERO
			EfeitosVisuais.poeira(chefe.global_position, 12)
			feitas += 1
			inicio = tempo
			if feitas < VEZES:
				_mirar()
		return false


# --- Bote da Grade (Mãe, forma 2): sobe na cerca, mira de lá e se joga ------------------------------------------
class BoteDaGrade:
	extends AtaquesDeChefes.Ataque
	const SUBIR := 0.7
	const MIRAR := 1.0
	const VOO := 0.45
	const RAIO := 3.7
	var de := Vector3.ZERO
	var grade := Vector3.ZERO
	var alvo := Vector3.ZERO
	var marcou := false
	var caiu := -1.0

	func iniciar() -> void:
		de = chefe.global_position
		var arena := arvore().get_first_node_in_group(Constantes.GRUPO_ARENA) as ArenaDoChefe
		if arena:
			var fora := FuncoesAuxiliares.achatar(de - arena.centro)
			fora = fora.normalized() if fora.length() > 0.5 else -chefe.frente()
			grade = arena.centro + fora * (arena.raio - 2.2)
			grade.y = arena.centro.y + 3.2
		else:
			grade = de - chefe.frente() * 5.0 + Vector3(0, 3.2, 0)
		Audio.tocar_em("chefe_rugido", de, -6.0, 0.1)

	func atualizar(delta: float) -> bool:
		tempo += delta
		chefe.velocity = Vector3.ZERO
		if caiu >= 0.0:
			chefe.pose_ataque = {"tronco": Vector3(25, 0, 0)}
			return tempo > caiu + 0.9
		if tempo < SUBIR:
			var t := smoothstep(0.0, 1.0, tempo / SUBIR)
			chefe.global_position = de.lerp(grade, t) + Vector3(0, sin(t * PI) * 1.6, 0)
			return false
		if not marcou:
			marcou = true
			var j := jogador()
			alvo = pos_jogador() + FuncoesAuxiliares.achatar(j.velocity if j else Vector3.ZERO) * 0.3
			var g := gerenciador()
			if g:
				alvo = g.ponto_navegavel(alvo)
			EfeitosVisuais.telegrafo_circulo(alvo, RAIO, MIRAR + VOO)
		if tempo < SUBIR + MIRAR:
			chefe.global_position = grade
			chefe.girar_para(alvo, delta, 8.0)
			chefe.pose_ataque = {"tronco": Vector3(-25, 0, sin(tempo * 16.0) * 4.0), "braco_e": Vector3(-130, 0, 30), "braco_d": Vector3(-130, 0, -30)}
			return false
		var t := minf((tempo - SUBIR - MIRAR) / VOO, 1.0)
		chefe.global_position = grade.lerp(alvo + Vector3(0, 0.15, 0), t) + Vector3(0, sin(t * PI) * 1.4, 0)
		chefe.pose_ataque = {"tronco": Vector3(35, 0, 0), "braco_e": Vector3(-170, 0, 10), "braco_d": Vector3(-170, 0, -10)}
		if t >= 1.0:
			caiu = tempo
			ferir_area(alvo, RAIO, 1.1)
			EfeitosVisuais.onda_de_impacto(alvo, RAIO * 1.3, Color(1.0, 0.45, 0.25), 0.4, 2.6)
			EfeitosVisuais.poeira(alvo, 20)
			Audio.tocar_em("chefe_pancada", alvo, 0.0)
			Eventos.tremer_camera.emit(0.5)
		return false

	func encerrar() -> void:
		if caiu < 0.0 and marcou:
			chefe.global_position = alvo + Vector3(0, 0.3, 0)
		elif caiu < 0.0:
			chefe.global_position = de + Vector3(0, 0.3, 0)


# --- Puxão (Açougueiro com ganchos, Prensa com o braço): vem rente ao chão e traz quem pegar --------------------
class Puxao:
	extends AtaquesDeChefes.Ataque
	const PREPARO := 0.95
	const ALCANCE := 15.0
	const LARGURA := 1.8
	const IDA := 0.3
	var direcao := Vector3.FORWARD
	var pegou := false
	var gancho: Array = []

	func iniciar() -> void:
		encarar_jogador()
		direcao = chefe.frente()
		EfeitosVisuais.telegrafo_retangulo(chefe.global_position, direcao, ALCANCE, LARGURA, PREPARO, Color(0.9, 0.9, 1.0, 0.75))
		var m := MalhaLowPoly.new()
		m.viga(Vector3(-0.3, 0, 0), Vector3(-0.3, 0, 0.9), Vector2(0.14, 0.14), Color(0.75, 0.75, 0.8))
		m.viga(Vector3(-0.3, 0, 0.9), Vector3(0.35, 0, 1.1), Vector2(0.14, 0.14), Color(0.75, 0.75, 0.8))
		m.viga(Vector3(0.35, 0, 1.1), Vector3(0.45, 0, 0.45), Vector2(0.1, 0.1), Color(0.9, 0.9, 0.95))
		var ponta := AtaquesDeFormas.no_mundo(chefe, m.construir(Materiais.cenario()))
		var c := MalhaLowPoly.new()
		for i in 12:
			c.caixa(Vector3(0, 0, (i + 0.5) / 12.0), Vector3(0.14 if i % 2 == 0 else 0.05, 0.05 if i % 2 == 0 else 0.14, 0.07), Color(0.4, 0.4, 0.43))
		var corrente := AtaquesDeFormas.no_mundo(chefe, c.construir(Materiais.cenario()))
		ponta.visible = false
		corrente.visible = false
		gancho = [ponta, corrente]

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			var t := tempo / PREPARO
			chefe.pose_ataque = {"braco_d": Vector3(60.0 * t, 0, -40.0 * t), "tronco": Vector3(5, 45.0 * t, 0)}
			return false
		var t := (tempo - PREPARO) / IDA
		var longe := ALCANCE * (t if t < 1.0 else maxf(2.0 - t * 0.75 - 0.25, 0.0))
		chefe.pose_ataque = {"braco_d": Vector3(-85, 0, 0), "tronco": Vector3(24, -20, 0)}
		var origem := chefe.global_position + Vector3(0, 0.45, 0)
		if is_instance_valid(gancho[0]):
			gancho[0].visible = longe > 0.3
			gancho[1].visible = longe > 0.3
			gancho[0].global_transform = Transform3D(Basis.looking_at(-direcao, Vector3.UP), origem + direcao * longe)
			gancho[1].global_transform = Transform3D(Basis.looking_at(-direcao, Vector3.UP), origem)
			gancho[1].scale = Vector3(1, 1, maxf(longe, 0.1))
		var j := jogador()
		if j and not pegou and t < 1.05 and AtaquesDeFormas.rente(j, chefe.global_position.y, 1.2):
			var l := FuncoesAuxiliares.achatar(j.global_position - chefe.global_position)
			var frente := l.dot(direcao)
			if frente > 0.0 and frente < longe + 0.8 and (l - direcao * frente).length() < LARGURA * 0.5 + 0.1:
				pegou = j.receber_dano(chefe.dano_de_ataque(0.7), chefe.global_position)
				if pegou:
					j.velocity = -direcao * minf(frente * 1.6, 17.0) + Vector3(0, 2.0, 0)
					EfeitosVisuais.texto_flutuante(j.global_position + Vector3(0, 2.0, 0), "FISGOU!", Constantes.COR_VERMELHO, 30)
					Audio.tocar_em("impacto", j.global_position, 0.0, 0.1)
		return tempo > PREPARO + IDA * 2.4 + 0.7

	func encerrar() -> void:
		AtaquesDeFormas.soltar(gancho)


# --- Cópia (Pro Morto, forma 1): repete a última manobra do skatista; quanto mais difícil, maior a pancada ------------
class Copia:
	extends AtaquesDeChefes.Ataque
	const PREPARO := 0.85
	const VOO := 0.9
	var classe := 1
	var raio := 3.0
	var alvo := Vector3.ZERO
	var origem := Vector3.ZERO
	var voou := false
	var caiu := -1.0

	func iniciar() -> void:
		encarar_jogador()
		var vista := chefe.manobra_vista
		classe = clampi(vista.classe, 1, 5) if vista else 1
		raio = 2.6 + classe * 0.35
		EfeitosVisuais.texto_flutuante(chefe.global_position + Vector3(0, escala() * 2.2, 0), "%s? EU TAMBÉM." % (vista.nome.to_upper() if vista else "OLLIE"), Constantes.COR_AMARELO, 34)

	func atualizar(delta: float) -> bool:
		tempo += delta
		if tempo < PREPARO:
			chefe.pose_ataque = {"quadril_pos": Vector3(0, -0.22 * tempo / PREPARO, 0), "tronco": Vector3(26, 0, 0)}
			return false
		if not voou:
			voou = true
			origem = chefe.global_position
			alvo = origem + FuncoesAuxiliares.achatar(pos_jogador() - origem).limit_length(13.0)
			var g := gerenciador()
			if g:
				alvo = g.ponto_navegavel(alvo)
			EfeitosVisuais.telegrafo_circulo(alvo, raio, VOO, Color(1.0, 0.5, 0.05, 0.9))
			chefe.velocity.y = Chefe.GRAVIDADE * VOO * 0.5
			Audio.tocar_em("ollie", origem, 0.0, 0.0)
		if caiu < 0.0:
			var t := (tempo - PREPARO) / VOO
			chefe.velocidade_ataque = FuncoesAuxiliares.achatar(alvo - origem) / VOO if FuncoesAuxiliares.distancia_horizontal(chefe.global_position, alvo) > 0.4 else Vector3.ZERO
			chefe.pose_ataque = {"quadril_pos": Vector3(0, 0.12, 0), "braco_e": Vector3(-20, 0, 80), "braco_d": Vector3(-20, 0, -80), "perna_e": Vector3(-60, 0, 16), "perna_d": Vector3(-60, 0, -16),
				"canela_e": Vector3(90, 0, 0), "canela_d": Vector3(90, 0, 0), "girar_skate": Vector3(360.0 * clampf(t, 0.0, 1.0) * mini(classe, 3), 0, 0)}
			if (t > 0.35 and chefe.is_on_floor()) or t > 1.7:
				caiu = tempo
				chefe.velocidade_ataque = Vector3.ZERO
				ferir_area(chefe.global_position, raio, 0.8 + 0.08 * classe)
				EfeitosVisuais.onda_de_impacto(chefe.global_position, raio * 1.3, Color(1.0, 0.6, 0.15), 0.35, 2.2)
				EfeitosVisuais.poeira(chefe.global_position, 16)
				Audio.tocar_em("chefe_pancada", chefe.global_position, -1.0)
				Eventos.tremer_camera.emit(0.4)
			return false
		return tempo > caiu + 0.8


# --- Nado no Seco (Salva-Vidas, forma 2): duas braçadas pela arena, só as costas para fora. Pule! -----------------------
class Nado:
	extends AtaquesDeChefes.Ataque
	const PREPARO := 0.95
	const COMPRIMENTO := 20.0
	const LARGURA := 2.6
	const RAPIDEZ := 19.0
	const VOLTAS := 2
	var direcao := Vector3.FORWARD
	var inicio := 0.0
	var andou := 0.0
	var feitas := 0
	var acertou := false

	func iniciar() -> void:
		_mirar()

	func _mirar() -> void:
		encarar_jogador()
		direcao = chefe.frente()
		inicio = tempo
		andou = 0.0
		acertou = false
		EfeitosVisuais.telegrafo_retangulo(chefe.global_position, direcao, COMPRIMENTO, LARGURA, PREPARO, Color(0.35, 0.8, 1.0, 0.75))
		Audio.tocar_em("cuspe", chefe.global_position, -3.0, 0.0)

	func atualizar(delta: float) -> bool:
		tempo += delta
		var fundo := -escala() * 0.55
		if feitas >= VOLTAS:
			chefe.rig.raiz.position.y = move_toward(chefe.rig.raiz.position.y, 0.0, delta * 5.0)
			chefe.pose_ataque = {"tronco": Vector3(40, 0, 0)}
			return tempo > inicio + 1.0
		var braco := sin(tempo * 13.0)
		chefe.pose_ataque = {"quadril": Vector3(72, 0, 0), "cabeca": Vector3(-55, 0, 0), "braco_e": Vector3(-150.0 + 70.0 * braco, 0, 16), "braco_d": Vector3(-150.0 - 70.0 * braco, 0, -16),
			"perna_e": Vector3(braco * 18.0, 0, 4), "perna_d": Vector3(-braco * 18.0, 0, -4)}
		chefe.rig.raiz.position.y = move_toward(chefe.rig.raiz.position.y, fundo, delta * 4.0)
		chefe.deitado = true
		if tempo - inicio < PREPARO:
			chefe.velocidade_ataque = Vector3.ZERO
			return false
		chefe.velocidade_ataque = direcao * RAPIDEZ
		andou += RAPIDEZ * delta
		EfeitosVisuais.particulas(chefe.global_position + Vector3(0, 0.2, 0), Color(0.6, 0.95, 1.0), 4, 5.0, 0.2, 0.5)
		var j := jogador()
		if j and not acertou and AtaquesDeFormas.rente(j, chefe.global_position.y, 1.2) and FuncoesAuxiliares.distancia_horizontal(j.global_position, chefe.global_position) < LARGURA * 0.5 + 0.3:
			acertou = j.receber_dano(chefe.dano_de_ataque(0.9), chefe.global_position - direcao)
		if andou >= COMPRIMENTO or (andou > 3.0 and chefe.is_on_wall()):
			chefe.velocidade_ataque = Vector3.ZERO
			feitas += 1
			inicio = tempo
			if feitas < VOLTAS:
				_mirar()
		return false

	func encerrar() -> void:
		chefe.rig.raiz.position.y = 0.0


# --- Divisão (Vulto, forma 2): três dele em volta, um por vez; só o de verdade tem sombra -------------------------------
class Divisao:
	extends AtaquesDeChefes.Ataque
	const SOME := 0.35
	const PREPARO := 1.0
	const ENTRE := 0.4
	const LONGE := 7.0
	const COMPRIMENTO := 12.0
	const LARGURA := 2.2
	const CORRE := 0.42
	var lugares: Array[Vector3] = []
	var direcoes: Array[Vector3] = []
	var corpos: Array = []
	var verdadeiro := 0
	var espalhou := false
	var acertou := 0.0

	func iniciar() -> void:
		chefe.invulneravel = true
		EfeitosVisuais.particulas(chefe.global_position + Vector3(0, 1.5, 0), Color(0.15, 0.05, 0.2), 30, 5.0, 0.4, 0.8, -1.0)
		Audio.tocar_em("raio", chefe.global_position, -8.0, 0.1)

	func _espalhar() -> void:
		espalhou = true
		verdadeiro = randi() % 3
		var g := gerenciador()
		var giro := randf() * TAU
		for i in 3:
			var p := pos_jogador() + Vector3(cos(giro + TAU * i / 3.0), 0, sin(giro + TAU * i / 3.0)) * LONGE
			if g:
				p = g.ponto_navegavel(p)
			var d := FuncoesAuxiliares.achatar(pos_jogador() - p).normalized()
			lugares.append(p)
			direcoes.append(d if d.length() > 0.1 else Vector3.FORWARD)
			EfeitosVisuais.telegrafo_retangulo(p, direcoes[i], COMPRIMENTO, LARGURA, PREPARO + ENTRE * i, Color(0.75, 0.3, 1.0, 0.75))
			EfeitosVisuais.particulas(p + Vector3(0, 1.5, 0), Color(0.15, 0.05, 0.2), 20, 4.0, 0.4, 0.7, -1.0)
			if i == verdadeiro:
				chefe.global_position = p + Vector3(0, 0.2, 0)
				chefe.rumo = FuncoesAuxiliares.rumo_da_direcao(direcoes[i])
				corpos.append(null)
				continue
			var copia = ConstrutorDeChefes.construir(chefe.dados, "", chefe.forma)
			copia.raiz.top_level = true
			chefe.add_child(copia.raiz)
			copia.raiz.global_position = p
			copia.raiz.rotation.y = FuncoesAuxiliares.rumo_da_direcao(direcoes[i])
			copia.definir_sombras(false)
			corpos.append(copia)
		chefe.rig.raiz.visible = true
		chefe.invulneravel = false

	func atualizar(delta: float) -> bool:
		tempo += delta
		acertou = maxf(acertou - delta, 0.0)
		if tempo < SOME:
			chefe.rig.raiz.visible = false
			return false
		if not espalhou:
			_espalhar()
		var t := tempo - SOME
		chefe.velocidade_ataque = Vector3.ZERO
		chefe.pose_ataque = {"tronco": Vector3(30, 0, 0), "braco_e": Vector3(-60, 0, 40), "braco_d": Vector3(-60, 0, -40)}
		for i in 3:
			var c := (t - PREPARO - ENTRE * i) / CORRE
			var corpo: Node3D = corpos[i].raiz if corpos[i] != null and is_instance_valid(corpos[i].raiz) else null
			if c < 0.0:
				if corpos[i] != null:
					corpos[i].aplicar(chefe.pose_ataque, 8.0, delta)
				continue
			if c >= 1.0:
				if corpo and corpo.visible:
					corpo.visible = false
					EfeitosVisuais.particulas(corpo.global_position + Vector3(0, 1.2, 0), Color(0.15, 0.05, 0.2), 16, 4.0, 0.4, 0.6, -1.0)
				continue
			var p := lugares[i] + direcoes[i] * COMPRIMENTO * c
			if i == verdadeiro:
				chefe.velocidade_ataque = direcoes[i] * COMPRIMENTO / CORRE
				p = chefe.global_position
			elif corpo:
				corpo.global_position = p
			var j := jogador()
			if j and acertou <= 0.0 and FuncoesAuxiliares.distancia_horizontal(j.global_position, p) < LARGURA * 0.5 + 0.2 and absf(j.global_position.y - p.y) < 1.8:
				if j.receber_dano(chefe.dano_de_ataque(0.9 if i == verdadeiro else 0.6), p):
					acertou = 0.6
		return t > PREPARO + ENTRE * 2.0 + CORRE + 0.7

	func encerrar() -> void:
		chefe.rig.raiz.visible = true
		chefe.invulneravel = false
		for c: Variant in corpos:
			if c != null and is_instance_valid(c.raiz):
				c.raiz.queue_free()
		corpos.clear()
