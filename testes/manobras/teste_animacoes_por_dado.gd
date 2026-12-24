extends CasoDeTeste
## Cada manobra tem a sua animação, descrita em dado (BonecoNoSkate só lê).


func teste_nenhuma_animacao_repetida() -> void:
	var vistas := {}
	for m: DadosDaManobra in BancoDeDados.manobras():
		var chave := var_to_str([m.rotacao_prancha, m.rotacao_corpo, m.altura_shape, m.eixo_do_giro, m.curva_da_prancha, m.curva_do_corpo, m.quadros])
		verificar(not vistas.has(chave), "%s e %s têm a mesma animação" % [m.id, vistas.get(chave, "")])
		vistas[chave] = m.id
		verificar(m.tipo == DadosDaManobra.Tipo.OLLIE or not m.quadros.is_empty(), "%s sem poses" % m.id)


func teste_pares_giram_para_lados_opostos() -> void:
	for par: Array in [["kickflip", "heelflip"], ["kickflip_duplo", "heelflip_duplo"], ["tre_flip", "laser_flip"], ["varial_kickflip", "varial_heelflip"]]:
		var a := BancoDeDados.manobra(par[0]).rotacao_prancha
		var b := BancoDeDados.manobra(par[1]).rotacao_prancha
		verificar(signf(a.x) == -signf(b.x) and signf(a.y) == -signf(b.y), "%s e %s deviam ser espelhados" % par)
	verificar(BancoDeDados.manobra(&"shove_it").rotacao_prancha.y * BancoDeDados.manobra(&"frontside_shove_it").rotacao_prancha.y < 0.0,
		"O Frontside Shove-it gira para o outro lado")
	verificar(BancoDeDados.manobra(&"pop_shove_it").altura_shape > BancoDeDados.manobra(&"shove_it").altura_shape + 0.3, "O Pop Shove-it sobe mais")


func teste_curvas_do_giro() -> void:
	for m: DadosDaManobra in BancoDeDados.manobras():
		if m.eh_continua():
			continue
		for f: Callable in [m.giro_da_prancha_em, m.giro_do_corpo_em]:
			verificar_proximo(f.call(0.0), 0.0, 0.001, "%s começa parada" % m.id)
			verificar_proximo(f.call(1.0), 1.0, 0.001, "%s termina o giro" % m.id)
			var antes := 0.0
			for i in 21:
				var agora: float = f.call(i / 20.0)
				verificar(agora >= antes - 0.0001, "%s: o giro volta para trás" % m.id)
				antes = agora
		# Acabou: o shape volta reto (ou meia-volta certinha), nunca de ponta-cabeça.
		verificar_proximo(fposmod(m.rotacao_prancha.x, 360.0), 0.0, 0.01, "%s termina com as rodas para baixo" % m.id)
		verificar_proximo(fposmod(m.rotacao_prancha.z, 360.0), 0.0, 0.01, "%s termina nivelada" % m.id)
		verificar_proximo(fposmod(m.rotacao_prancha.y, 180.0), 0.0, 0.01, "%s termina alinhada" % m.id)


## Nos cinco corpos: começo e fim com os dois pés no tampo; nas de pé colado, o tempo todo.
func teste_pes_no_shape_nos_cinco_corpos() -> void:
	for dados: DadosDoPersonagem in BancoDeDados.personagens():
		var b := BonecoNoSkate.new()
		raiz.add_child(b)
		b.montar(dados.aparencia_completa(), dados.ajuste_postura, ConstrutorDeSkate.pecas_equipadas())
		b.rig.raiz.rotation.y = PI * 0.5
		for m: DadosDaManobra in BancoDeDados.manobras():
			if m.quadros.is_empty() or m.eh_maldita() or b.rot_raiz == 0.0:
				continue
			var tempos := [0.0, 1.0]
			if m.quadros.all(func(q: Dictionary) -> bool: return q.get("cola_f", 0.0) == 1.0 and q.get("cola_t", 0.0) == 1.0):
				tempos = [0.0, 0.3, 0.5, 0.7, 1.0]
			if m.eh_continua():
				tempos = [0.0]
			for p: float in tempos:
				var pose := b.pose_base()
				if m.eh_continua():
					var alvos := b.posar_continua(pose, m)
					b.pivo_skate.position = alvos["pos"]
					b.pivo_skate.rotation = alvos["rot"]
					b.giro_corpo.rotation = Vector3.ZERO
					b.rig.raiz.rotation.y = b.rot_raiz
					b.posar_continua(pose, m)
				else:
					b.rig.raiz.rotation.y = PI * 0.5
					b.posar_aerea(pose, m, p, m.rotacao_prancha * m.giro_da_prancha_em(p), m.rotacao_corpo * m.giro_do_corpo_em(p))
				b.rot_raiz = PI * 0.5
				for lado: String in ["l", "r"]:
					var pe := _pe(b, pose, lado)
					var no_shape: Vector3 = b.pivo_skate.global_transform.affine_inverse() * pe
					var altura := absf(no_shape.y)
					verificar(absf(no_shape.x) < 0.09 and absf(no_shape.z) < 0.4 and altura > 0.02 and altura < b.topo_local() + 0.13,
						"%s em %s (%.1f): pé %s fora do shape %s" % [m.id, dados.id, p, lado, no_shape])
		raiz.remove_child(b)
		b.free()


## Tornozelo a partir dos ângulos da pose (o caminho de volta da IK).
func _pe(b: BonecoNoSkate, pose: Dictionary, lado: String) -> Vector3:
	var p := b._dados_perna(lado)
	var junta := "e" if lado == "l" else "d"
	var coxa: Vector3 = pose["perna_" + junta]
	var ref: Vector2 = p["ref"]
	var ax := deg_to_rad(coxa.x + ref.x)
	var az := deg_to_rad(coxa.z + ref.y)
	var d1 := Vector3(sin(az), -cos(ax) * cos(az), -sin(ax) * cos(az)).normalized()
	var origem: Vector3 = p["quadril"] + (pose["quadril_pos"] as Vector3) * b.rig.escala_do_quadril() - Vector3(0, b.rig.pose.correcao_altura, 0)
	var joelho := origem + d1 * float(p["l1"])
	# A canela dobra para trás, no plano da coxa com a frente do boneco.
	var frente := (Vector3(0, 0, 1) - d1 * d1.z).normalized()
	var dobra := deg_to_rad((pose["canela_" + junta] as Vector3).x)
	var d2 := d1 * cos(dobra) - frente * sin(dobra)
	return b.rig.esqueleto.global_transform * (joelho + d2 * float(p["l2"]))
