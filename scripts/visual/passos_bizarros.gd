class_name PassosBizarros
extends RefCounted
## Os clipes próprios dos zumbis (v6.3): cada tipo anda, para e cai do seu jeito errado. São poses do PoseProcedural
## assadas uma vez em animações comuns, então custam o mesmo que os clipes da biblioteca, mesmo com 120 na tela.

const JUNTAS := ["quadril", "tronco", "cabeca", "braco_e", "antebraco_e", "braco_d", "antebraco_d", "perna_e", "canela_e", "perna_d", "canela_d"]
## nome: [duração, repete]
const CLIPES := {
	"bz_arrasta": [1.9, true], "bz_quatro": [0.62, true], "bz_quatro_parado": [2.4, true], "bz_mole": [1.3, true], "bz_ponta": [0.9, true],
	"bz_lado": [1.1, true], "bz_pesado": [1.5, true],
	"bz_morte_comum": [0.8, false], "bz_morte_corredor": [0.75, false], "bz_morte_cuspidor": [0.9, false], "bz_morte_mutante": [0.9, false], "bz_morte_tanque": [0.9, false],
}
const ANDAR := {&"comum": &"bz_arrasta", &"corredor": &"bz_quatro", &"cuspidor": &"bz_mole", &"explosivo": &"bz_ponta", &"mutante": &"bz_lado", &"tanque": &"bz_pesado"}


static func _onda(t: float, fase := 0.0) -> float:
	return sin((t + fase) * TAU)


## Pose do clipe em `t` (0 a 1).
static func pose(nome: String, t: float) -> Dictionary:
	var s := _onda(t)
	var co := _onda(t, 0.25)
	match nome:
		"bz_arrasta":
			# Um passo, para no meio com o pé no ar, e só então puxa a outra perna, que vem arrastada.
			var a := smoothstep(0.0, 0.26, t) - smoothstep(0.5, 0.86, t)
			var trava := smoothstep(0.2, 0.3, t) * (1.0 - smoothstep(0.46, 0.52, t))
			return {"quadril_pos": Vector3(0.03 * a, -0.05 - 0.03 * trava, 0), "quadril": Vector3(4, 10.0 * a, 5.0 * a), "tronco": Vector3(14.0 + 8.0 * trava, -14.0 * a, -9.0 * a), "cabeca": Vector3(-6.0 - 8.0 * trava, 8.0 * a, 16.0 * trava),
				"perna_e": Vector3(14.0 - 46.0 * a, 0, 3), "canela_e": Vector3(8.0 + 34.0 * trava, 0, 0), "perna_d": Vector3(-8.0 + 34.0 * a, -14, -7), "canela_d": Vector3(12.0 + 10.0 * a, 0, 0),
				"braco_e": Vector3(-16.0 + 22.0 * a, 0, 5), "antebraco_e": Vector3(-14, 0, 0), "braco_d": Vector3(-8.0 - 26.0 * a, 0, -5), "antebraco_d": Vector3(-8.0 - 14.0 * trava, 0, 0)}
		"bz_quatro", "bz_quatro_parado":
			# De barriga para cima, mãos e pés no chão, a cabeça virada para a frente e para cima.
			var forte := 1.0 if nome == "bz_quatro" else 0.0
			var resp := (1.0 - forte) * s
			return {"quadril_pos": Vector3(0, -0.4 + 0.05 * absf(s) * forte + 0.012 * resp, 0), "quadril": Vector3(-78.0 + 6.0 * co * forte, 180.0, 5.0 * s * forte), "tronco": Vector3(-14.0 + 8.0 * co * forte + 2.0 * resp, 0, 6.0 * s * forte),
				"cabeca": Vector3(-88.0 + 10.0 * co * forte, 180.0 + 6.0 * resp, 10.0 * s * forte),
				"braco_e": Vector3(102.0 + 34.0 * s * forte, 0, 26), "antebraco_e": Vector3(-14.0 - 16.0 * maxf(co, 0.0) * forte, 0, 0), "braco_d": Vector3(102.0 - 34.0 * s * forte, 0, -26), "antebraco_d": Vector3(-14.0 - 16.0 * maxf(-co, 0.0) * forte, 0, 0),
				"perna_e": Vector3(2.0 - 30.0 * s * forte, 0, 20), "canela_e": Vector3(80.0 + 18.0 * maxf(-co, 0.0) * forte, 0, 0), "perna_d": Vector3(2.0 + 30.0 * s * forte, 0, -20), "canela_d": Vector3(80.0 + 18.0 * maxf(co, 0.0) * forte, 0, 0)}
		"bz_mole":
			# Tudo mole: os braços balançam atrasados e o corpo ondula.
			return {"quadril_pos": Vector3(0.05 * s, -0.04 - 0.03 * absf(co), 0), "quadril": Vector3(-6, 8.0 * s, 8.0 * s), "tronco": Vector3(10.0 + 6.0 * co, -10.0 * s, -14.0 * s), "cabeca": Vector3(4.0 * co, 0, 12.0 * _onda(t, 0.15)),
				"perna_e": Vector3(-26.0 * s, 0, 4), "canela_e": Vector3(12.0 + 34.0 * maxf(co, 0.0), 0, 0), "perna_d": Vector3(26.0 * s, 0, -4), "canela_d": Vector3(12.0 + 34.0 * maxf(-co, 0.0), 0, 0),
				"braco_e": Vector3(30.0 * _onda(t, -0.15), 0, 16.0 + 8.0 * s), "antebraco_e": Vector3(-16.0 + 20.0 * _onda(t, -0.3), 0, 0), "braco_d": Vector3(-30.0 * _onda(t, -0.15), 0, -16.0 + 8.0 * s), "antebraco_d": Vector3(-16.0 - 20.0 * _onda(t, -0.3), 0, 0)}
		"bz_ponta":
			# Passinhos na ponta dos pés, os braços abertos para não encostar em nada.
			return {"quadril_pos": Vector3(0.025 * s, 0.075 + 0.025 * absf(co), 0), "quadril": Vector3(0, 6.0 * s, 4.0 * s), "tronco": Vector3(-6.0, -5.0 * s, -5.0 * s), "cabeca": Vector3(6, 0, 5.0 * s),
				"perna_e": Vector3(-14.0 * s, 0, 5), "canela_e": Vector3(6.0 + 16.0 * maxf(co, 0.0), 0, 0), "perna_d": Vector3(14.0 * s, 0, -5), "canela_d": Vector3(6.0 + 16.0 * maxf(-co, 0.0), 0, 0),
				"braco_e": Vector3(-8, 0, 62.0 + 6.0 * s), "antebraco_e": Vector3(-20, 0, 24), "braco_d": Vector3(-8, 0, -62.0 + 6.0 * s), "antebraco_d": Vector3(-20, 0, -24)}
		"bz_lado":
			# Anda de lado: abre uma perna, a outra vem buscar. Cada corpo puxa para um canto.
			var abre := 0.5 + 0.5 * s
			return {"quadril_pos": Vector3(0.04 * co, -0.07 - 0.05 * abre, 0), "quadril": Vector3(4, 0, 7.0 * co), "tronco": Vector3(16, 10.0 * _onda(t, 0.4), 12.0 * co), "cabeca": Vector3(-10, -14.0 * s, 10.0 * co),
				"perna_e": Vector3(-12, 0, 5.0 + 24.0 * abre), "canela_e": Vector3(26.0 - 12.0 * abre, 0, -6), "perna_d": Vector3(-6, 0, -5.0 - 22.0 * abre), "canela_d": Vector3(20.0 + 22.0 * maxf(co, 0.0), 0, 6),
				"braco_e": Vector3(-34.0 + 18.0 * s, 0, 20), "antebraco_e": Vector3(-36, 0, 0), "braco_d": Vector3(24.0 - 22.0 * _onda(t, 0.3), 0, -34), "antebraco_d": Vector3(-28, 0, 0)}
		"bz_pesado":
			return {"quadril_pos": Vector3(0.07 * s, -0.07 - 0.05 * absf(co), 0), "quadril": Vector3(4, 14.0 * s, 7.0 * s), "tronco": Vector3(10.0 + 5.0 * absf(co), 0, -8.0 * s), "cabeca": Vector3(-6, 0, 0),
				"perna_e": Vector3(-24.0 * s, 0, 9), "canela_e": Vector3(14.0 + 22.0 * maxf(co, 0.0), 0, 0), "perna_d": Vector3(24.0 * s, 0, -9), "canela_d": Vector3(14.0 + 22.0 * maxf(-co, 0.0), 0, 0),
				"braco_e": Vector3(10.0 * s, 0, 24), "antebraco_e": Vector3(-22, 0, 0), "braco_d": Vector3(-10.0 * s, 0, -24), "antebraco_d": Vector3(-22, 0, 0)}
		"bz_morte_comum":
			# Desaba reto, como roupa que perdeu o cabide.
			var q := t * t
			return {"quadril_pos": Vector3(0, -0.74 * q, 0), "quadril": Vector3(10.0 * q, 40.0 * q, 0), "tronco": Vector3(96.0 * q, 0, 24.0 * q), "cabeca": Vector3(40.0 * q, 0, 50.0 * q), "perna_e": Vector3(-118.0 * q, 0, 30.0 * q), "canela_e": Vector3(150.0 * q, 0, 0),
				"perna_d": Vector3(-104.0 * q, 0, -34.0 * q), "canela_d": Vector3(144.0 * q, 0, 0), "braco_e": Vector3(-60.0 * q, 0, 40.0 * q), "braco_d": Vector3(20.0 * q, 0, -60.0 * q)}
		"bz_morte_corredor":
			# Vira e encolhe as quatro patas, feito aranha seca.
			var q := smoothstep(0.0, 0.6, t)
			var tremor := _onda(t * 5.0) * 8.0 * (1.0 - t)
			return {"quadril_pos": Vector3(0, -0.4 + 0.3 * sin(minf(t * 2.0, 1.0) * PI) - 0.36 * q, 0), "quadril": Vector3(-78.0 - 14.0 * q, 180.0, 170.0 * q), "tronco": Vector3(-14.0 + 40.0 * q, 0, 0), "cabeca": Vector3(-88.0 + 100.0 * q, 180, 0),
				"braco_e": Vector3(102.0 - 170.0 * q + tremor, 0, 30), "antebraco_e": Vector3(-14.0 - 110.0 * q, 0, 0), "braco_d": Vector3(102.0 - 170.0 * q - tremor, 0, -30), "antebraco_d": Vector3(-14.0 - 110.0 * q, 0, 0),
				"perna_e": Vector3(2.0 - 110.0 * q - tremor, 0, 24), "canela_e": Vector3(80.0 + 60.0 * q, 0, 0), "perna_d": Vector3(2.0 - 110.0 * q + tremor, 0, -24), "canela_d": Vector3(80.0 + 60.0 * q, 0, 0)}
		"bz_morte_cuspidor":
			# Murcha: roda em volta do próprio pescoço e fica no chão.
			var q := smoothstep(0.0, 1.0, t)
			return {"quadril_pos": Vector3(0.2 * _onda(t) * (1.0 - t), -0.78 * q, 0), "quadril": Vector3(-86.0 * q, 260.0 * q, 0), "tronco": Vector3(-20.0 * sin(t * PI), 0, 40.0 * _onda(t) * (1.0 - t)), "cabeca": Vector3(-50.0 * sin(t * PI) + 30.0 * q, 0, 70.0 * _onda(t) * (1.0 - t)),
				"braco_e": Vector3(-150.0 * sin(t * PI), 0, 70.0 * q), "braco_d": Vector3(-120.0 * sin(t * PI), 0, -70.0 * q), "perna_e": Vector3(-20.0 * q, 0, 24.0 * q), "perna_d": Vector3(-8.0 * q, 0, -24.0 * q), "canela_e": Vector3(30.0 * sin(t * PI), 0, 0)}
		"bz_morte_mutante":
			# Cada corpo quer cair para um lado; ninguém ganha.
			var q := smoothstep(0.15, 1.0, t)
			var briga := _onda(t * 2.0) * 26.0 * (1.0 - t)
			return {"quadril_pos": Vector3(0, -0.62 * q, 0), "quadril": Vector3(20.0 * q, 90.0 * q, briga), "tronco": Vector3(30.0 * q, 0, briga * 1.4 - 74.0 * q), "cabeca": Vector3(0, 0, -briga * 1.5), "perna_e": Vector3(-80.0 * q, 0, 50.0 * q), "canela_e": Vector3(110.0 * q, 0, 0),
				"perna_d": Vector3(-100.0 * q, 0, -46.0 * q), "canela_d": Vector3(130.0 * q, 0, 0), "braco_e": Vector3(-30, 0, 90.0 * q + briga), "braco_d": Vector3(-30, 0, -90.0 * q + briga)}
		"bz_morte_tanque":
			# Tomba de cara, duro como uma geladeira empurrada.
			var q := pow(t, 2.6)
			var bate := maxf(0.0, t - 0.86) * 60.0 * (1.0 - t)
			return {"quadril_pos": Vector3(0, -0.74 * q + 0.02 * bate, 0.35 * q), "quadril": Vector3(88.0 * q - bate, 0, 0), "tronco": Vector3(-2, 0, 0), "braco_e": Vector3(-14, 0, 24.0 + 30.0 * q), "braco_d": Vector3(-14, 0, -24.0 - 30.0 * q), "perna_e": Vector3(0, 0, 8), "perna_d": Vector3(0, 0, -8)}
	return {}


## Assa todos os clipes e põe na biblioteca (uma vez por jogo). `modelo` só empresta o esqueleto.
static func por_na_biblioteca(biblioteca: AnimationLibrary, corpo: Node, esqueleto: Skeleton3D) -> void:
	if biblioteca.has_animation(&"bz_arrasta"):
		return
	var caminho := String(corpo.get_path_to(esqueleto))
	var gerador := PoseProcedural.new()
	esqueleto.add_child(gerador)
	gerador._preparar()
	var antes: Array[Transform3D] = []
	for i in esqueleto.get_bone_count():
		antes.append(esqueleto.get_bone_pose(i))
	for nome: String in CLIPES:
		var duracao: float = CLIPES[nome][0]
		var repete: bool = CLIPES[nome][1]
		var animacao := Animation.new()
		animacao.length = duracao
		animacao.loop_mode = Animation.LOOP_LINEAR if repete else Animation.LOOP_NONE
		var trilhas := {}
		for osso in gerador._ossos:
			trilhas[osso] = animacao.add_track(Animation.TYPE_ROTATION_3D)
			animacao.track_set_path(trilhas[osso], "%s:%s" % [caminho, esqueleto.get_bone_name(osso)])
		var do_quadril := animacao.add_track(Animation.TYPE_POSITION_3D)
		animacao.track_set_path(do_quadril, "%s:pelvis" % caminho)
		var passos := maxi(int(duracao * 14.0), 8)
		for i in passos + 1:
			var t := float(i) / passos
			gerador.aplicar_imediato(pose(nome, t))
			gerador._process_modification_with_delta(0.0)
			for osso: int in trilhas:
				animacao.rotation_track_insert_key(trilhas[osso], t * duracao, esqueleto.get_bone_pose_rotation(osso))
			animacao.position_track_insert_key(do_quadril, t * duracao, esqueleto.get_bone_pose_position(gerador._pelvis))
		biblioteca.add_animation(StringName(nome), animacao)
	for i in antes.size():
		esqueleto.set_bone_pose(i, antes[i])
	gerador.free()
