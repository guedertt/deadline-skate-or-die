class_name RigDeForma
extends RigProcedural
## Corpo que deixou de ser de gente (carro, aranha leve, vagão, máquina). Além das juntas, entende:
##  - rolar.x: graus de capotagem, sem suavização   - capota.x: balanço para o lado   - esticar.x: 0 a 1, alonga o tronco
##  - prensar.x: 0 a 1, desce o bloco da máquina

var centro_de_giro := 0.0
var _estica := 0.0
var _prensa := 0.0
var _capota := 0.0


## Passo de quem tem 4 ou 6 patas, com os braços soltos. `ciclo` anda com a velocidade.
func passo(ciclo: float, andando: float) -> Dictionary:
	var s := sin(ciclo)
	var pose := {"quadril_pos": Vector3(0, absf(s) * 0.06 * andando, 0), "tronco": Vector3(s * 3.0 * andando, 0, cos(ciclo) * 4.0 * andando + sin(ciclo * 0.6) * 1.5),
		"braco_e": Vector3(-20 + s * 18.0, 0, 8), "braco_d": Vector3(-20 - s * 18.0, 0, -8)}
	var i := 0
	while juntas.has("pata_%d" % i):
		var f := ciclo * 1.5 + (PI if i % 2 == 0 else 0.0) + (PI if i > 1 and not juntas.has("pata_4") else 0.0)
		pose["pata_%d" % i] = Vector3(sin(f) * 24.0 * andando, 0, cos(f) * 10.0 * andando)
		i += 1
	return pose


func aplicar(pose: Dictionary, suavidade: float, delta: float) -> void:
	super(pose, suavidade, delta)
	var fator := 1.0 - exp(-suavidade * delta)
	_estica = lerpf(_estica, (pose.get("esticar", Vector3.ZERO) as Vector3).x, fator)
	_capota = lerpf(_capota, (pose.get("capota", Vector3.ZERO) as Vector3).x, fator)
	_prensa = lerpf(_prensa, (pose.get("prensar", Vector3.ZERO) as Vector3).x, minf(fator * 3.0, 1.0))
	var corpo := juntas["tronco"] as Node3D
	corpo.scale = Vector3(1.0 - 0.12 * _estica, 1.0 - 0.1 * _estica, 1.0 + 0.45 * _estica)
	var rolar := (pose.get("rolar", Vector3.ZERO) as Vector3).x
	corpo.rotation += Vector3(deg_to_rad(rolar), 0, deg_to_rad(_capota))
	if juntas.has("bloco"):
		(juntas["bloco"] as Node3D).position.y = (posicoes_base["bloco"] as Vector3).y - 0.32 * _prensa + sin(Time.get_ticks_msec() * 0.004) * 0.03
