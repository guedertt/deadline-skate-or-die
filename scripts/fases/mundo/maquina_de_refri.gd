class_name MaquinaDeRefri
extends PontoDoMundo
## Máquina de refrigerante: paga latinhas e cura. Sem latinhas, dá para chutar a máquina
## (às vezes cai um refri, às vezes não cai nada). Depois de usar, ela esfria um tempo.

const PRECO := 3
const CURA := 0.35
const CURA_DO_CHUTE := 0.12
const CHANCE_DO_CHUTE := 0.4
const RECARGA := 40.0

var _recarga := 0.0
var _luz: OmniLight3D
var _painel: MeshInstance3D


func _ready() -> void:
	super()
	var m := MalhaLowPoly.new()
	var cor: Color = [Color(0.8, 0.1, 0.12), Color(0.15, 0.35, 0.75), Color(0.95, 0.5, 0.1)][absi(hash(global_position)) % 3]
	m.caixa(Vector3(0, 0.95, 0), Vector3(1.0, 1.9, 0.8), cor)
	m.caixa(Vector3(-0.15, 1.15, 0.41), Vector3(0.55, 1.2, 0.02), Color(0.12, 0.14, 0.16))
	for i in 4:
		m.caixa(Vector3(-0.15, 0.7 + i * 0.28, 0.43), Vector3(0.5, 0.04, 0.02), Color(0.6, 0.6, 0.62))
		for k in 3:
			m.caixa(Vector3(-0.32 + k * 0.17, 0.79 + i * 0.28, 0.43), Vector3(0.08, 0.14, 0.02),
				[Color(0.9, 0.2, 0.2), Color(0.3, 0.8, 0.3), Color(1.0, 0.85, 0.2)][(i + k) % 3])
	m.caixa(Vector3(0.33, 1.3, 0.41), Vector3(0.18, 0.4, 0.02), Color(0.3, 0.3, 0.32))
	m.caixa(Vector3(0.0, 0.25, 0.41), Vector3(0.7, 0.2, 0.03), Color(0.08, 0.08, 0.08))
	# Amassado e adesivos.
	m.caixa(Vector3(0.38, 0.5, 0.405), Vector3(0.2, 0.25, 0.01), Color(0.95, 0.95, 0.9), Vector3(0, 0, 12))
	add_child(instancia_de(m))
	colisao(Vector3(0, 0.95, 0), Vector3(1.0, 1.9, 0.8))
	var placa := placa_pichada("REFRI %d" % PRECO, 34, Constantes.COR_PAPEL, true)
	placa.position = Vector3(0, 2.05, 0.42)
	add_child(placa)
	_luz = OmniLight3D.new()
	_luz.light_color = cor.lightened(0.4)
	_luz.omni_range = 4.0
	_luz.light_energy = 0.8
	_luz.position = Vector3(0, 1.3, 0.9)
	_luz.shadow_enabled = false
	add_child(_luz)


func _process(delta: float) -> void:
	_recarga = maxf(_recarga - delta, 0.0)
	_luz.visible = _recarga <= 0.0 or int(_recarga * 3.0) % 7 == 0


func pode_interagir() -> bool:
	return _recarga <= 0.0


func aparece_no_mapa() -> bool:
	return _recarga <= 0.0


func cor_no_mapa() -> Color:
	return Color(1.0, 0.35, 0.35)


func texto_interacao() -> String:
	if Corrida.latinhas_coletadas >= PRECO:
		return "Comprar refri (%d latinhas, cura %d%%)" % [PRECO, int(CURA * 100)]
	return "Chutar a máquina (sem latinhas)"


func interagir(j: Jogador) -> void:
	_recarga = RECARGA
	EfeitosVisuais.poeira(global_position + Vector3(0, 0.3, 0.6), 6)
	if gastar_latinhas(PRECO):
		j.curar(j.atributos.vida_maxima * CURA)
		Audio.tocar("coleta_moeda", -2.0, 0.0, 0.8)
		EfeitosVisuais.texto_flutuante(global_position + Vector3(0, 2.4, 0), "GLUB GLUB", Color(1.0, 0.4, 0.4), 28)
		return
	Audio.tocar("impacto", -2.0, 0.1, 0.8)
	Eventos.tremer_camera.emit(0.12)
	if randf() < CHANCE_DO_CHUTE:
		j.curar(j.atributos.vida_maxima * CURA_DO_CHUTE)
		EfeitosVisuais.texto_flutuante(global_position + Vector3(0, 2.4, 0), "CAIU UM!", Color(1.0, 0.4, 0.4), 28)
	else:
		EfeitosVisuais.texto_flutuante(global_position + Vector3(0, 2.4, 0), "NADA...", Constantes.COR_TEXTO_SECUNDARIO, 26)
