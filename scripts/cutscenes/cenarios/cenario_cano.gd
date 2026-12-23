class_name CenarioCano
extends CenarioDeCutscene
## Por dentro do cano que liga o Glub Park à usina: tubo redondo com anéis, luz verde e um filete de Glub no
## fundo. O piso do meio é y = 0.

const RAIO := 3.4
const LADOS := 12


func construir() -> void:
	repetir(9, 16.0, _trecho, 4.0)


func _trecho(m: MalhaLowPoly, i: int, no: Node3D) -> void:
	var centro := RAIO - 0.12
	for k in 4:
		var z0 := k * 4.0
		for l in LADOS:
			var a0 := TAU * l / LADOS
			var a1 := TAU * (l + 1) / LADOS
			var p := Vector2(sin(a0), -cos(a0)) * RAIO
			var q := Vector2(sin(a1), -cos(a1)) * RAIO
			var cor := Color(0.4, 0.5, 0.4) if (k + i) % 2 == 0 else Color(0.36, 0.44, 0.38)
			if l % 3 == 0:
				cor = cor.darkened(0.12)
			m.quad(Vector3(p.x, p.y + centro, z0), Vector3(q.x, q.y + centro, z0), Vector3(q.x, q.y + centro, z0 + 4.0), Vector3(p.x, p.y + centro, z0 + 4.0),
				cor, Vector3(-(p.x + q.x), -(p.y + q.y), 0).normalized())
		for l in LADOS:
			var a0 := TAU * l / LADOS
			var a1 := TAU * (l + 1) / LADOS
			m.viga(Vector3(sin(a0) * RAIO, -cos(a0) * RAIO + centro, z0), Vector3(sin(a1) * RAIO, -cos(a1) * RAIO + centro, z0), Vector2(0.16 + 0.02 * (l % 2), 0.3), Color(0.24, 0.27, 0.25))
	for lado: float in [-1.0, 1.0]:
		m.viga(Vector3(lado * 2.9, 1.7, 0), Vector3(lado * 2.9, 1.7, 16.0), Vector2(0.14, 0.14), Color(0.6, 0.42, 0.2))
	var gosma := MalhaLowPoly.new()
	for k in 8:
		var x := sin((i * 8 + k) * 0.8) * 0.25
		gosma.quad(Vector3(x - 0.55, 0.03, k * 2.0), Vector3(x + 0.5, 0.03, k * 2.0), Vector3(x + 0.62, 0.03, k * 2.0 + 2.0), Vector3(x - 0.45, 0.03, k * 2.0 + 2.0), Color.WHITE, Vector3.UP)
	brilho(gosma, Color(0.4, 0.95, 0.2), 0.9, no)
	var anel := MalhaLowPoly.new()
	for l in LADOS:
		var a0 := TAU * l / LADOS
		var a1 := TAU * (l + 1) / LADOS
		var r := RAIO - 0.14
		anel.viga(Vector3(sin(a0) * r, -cos(a0) * r + centro, 8.0), Vector3(sin(a1) * r, -cos(a1) * r + centro, 8.0), Vector2(0.06, 0.16), Color.WHITE)
	brilho(anel, Color(0.55, 1.0, 0.35), 1.8, no)
	luz(Vector3(0, 4.6, 8.0), Color(0.6, 1.0, 0.45), 9.0, 1.9, no)
	if i % 4 == 2:
		rotulo("GLUB QUÍMICA\nNÃO ENTRE", 60, Color(0.95, 0.85, 0.3), Vector3(-2.95, 3.0, 5.0), 76.0, no)
