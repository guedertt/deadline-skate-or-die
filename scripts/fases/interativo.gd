class_name Interativo
extends Node3D
## Objetos com os quais o jogador interage (tecla E):
##  - CAIXA: Caixa de suprimentos. Uso único: cura, XP ou latinhas.
##  - GRAFITE: Muro para "taguear". Uso único: XP, pontos e bônus de Multiplicador de Rua.

enum Tipo { CAIXA, GRAFITE }

@export var tipo: Tipo = Tipo.CAIXA

var usado := false
var _visual: Node3D
var _luz: OmniLight3D
var _rotulo: Label3D
var _tempo := 0.0
## Pichação da "manobra da vez" (só nos muros de grafite).
var _rotulo_da_vez: Label3D


func _ready() -> void:
	add_to_group(Constantes.GRUPO_INTERATIVOS)
	_visual = Node3D.new()
	add_child(_visual)
	var m := MalhaLowPoly.new()
	match tipo:
		Tipo.CAIXA:
			m.caixa(Vector3(0, 0.4, 0), Vector3(1.0, 0.8, 0.8), Color(0.35, 0.4, 0.25))
			m.caixa(Vector3(0, 0.4, 0.41), Vector3(0.5, 0.5, 0.02), Color(0.9, 0.9, 0.85))
			m.caixa(Vector3(0, 0.4, 0.42), Vector3(0.12, 0.36, 0.02), Color(0.8, 0.1, 0.1))
			m.caixa(Vector3(0, 0.4, 0.425), Vector3(0.36, 0.12, 0.02), Color(0.8, 0.1, 0.1))
		Tipo.GRAFITE:
			m.caixa(Vector3(0, 1.4, 0), Vector3(4.0, 2.8, 0.4), Color(0.5, 0.48, 0.46))
			m.caixa(Vector3(0, 0.15, 0.3), Vector3(0.3, 0.3, 0.2), Color(0.85, 0.2, 0.5))  # lata de spray
			_rotulo = Label3D.new()
			_rotulo.text = "?"
			_rotulo.font = TemaDaInterface.fonte_grafite()
			_rotulo.font_size = 120
			_rotulo.outline_size = 18
			_rotulo.modulate = Color(1, 1, 1, 0.25)
			_rotulo.pixel_size = 0.01
			_rotulo.double_sided = false
			_rotulo.position = Vector3(0, 1.5, 0.22)
			add_child(_rotulo)
	var instancia := MeshInstance3D.new()
	instancia.mesh = m.construir(Materiais.cenario())
	_visual.add_child(instancia)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Constantes.CAMADA_MUNDO
	corpo.collision_mask = 0
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	match tipo:
		Tipo.CAIXA:
			caixa.size = Vector3(1.0, 0.8, 0.8)
		Tipo.GRAFITE:
			caixa.size = Vector3(4.0, 2.8, 0.4)
	forma.shape = caixa
	forma.position = Vector3(0, caixa.size.y * 0.5, 0)
	corpo.add_child(forma)
	add_child(corpo)


func _process(delta: float) -> void:
	_tempo += delta
	if tipo == Tipo.CAIXA and not usado:
		_visual.position.y = absf(sin(_tempo * 2.0)) * 0.05


func pode_interagir() -> bool:
	return not usado


## Cor do pino no mini planeta.
func cor_no_mapa() -> Color:
	match tipo:
		Tipo.GRAFITE:
			return Constantes.COR_PAPEL
	return Constantes.COR_VERDE_ACIDO


func texto_interacao() -> String:
	match tipo:
		Tipo.CAIXA:
			return "Abrir caixa de suprimentos"
		Tipo.GRAFITE:
			return "Taguear o muro"
	return "Interagir"


func interagir(jogador: Jogador) -> void:
	if not pode_interagir():
		return
	match tipo:
		Tipo.CAIXA:
			usado = true
			_abrir_caixa(jogador)
		Tipo.GRAFITE:
			usado = true
			_taguear(jogador)


func _abrir_caixa(_jogador: Jogador) -> void:
	var recompensas := get_tree().get_first_node_in_group(Constantes.GRUPO_RECOMPENSAS) as SistemaDeRecompensas
	var sorteio := randi() % 3
	var origem := global_position + Vector3(0, 0.6, 0)
	if recompensas:
		match sorteio:
			0:
				recompensas.soltar("cura", origem, 35.0)
				recompensas.soltar("xp", origem, 6.0)
			1:
				for i in 5:
					recompensas.soltar("xp", origem, 4.0 + Corrida.ciclo * 2.0)
			2:
				for i in 4:
					recompensas.soltar("latinha", origem, 3.0)
	EfeitosVisuais.particulas(origem, Color(0.8, 0.7, 0.4), 16, 5.0, 0.2, 0.6, 9.0)
	Audio.tocar("coleta_moeda", -2.0)
	var tween := create_tween()
	tween.tween_property(_visual, "scale", Vector3(1.2, 0.1, 1.2), 0.25)
	tween.tween_callback(func(): _visual.visible = false)


## Picha (ou apaga, com texto vazio) a manobra da vez no alto do muro.
func pichar_manobra_da_vez(nome: String) -> void:
	if tipo != Tipo.GRAFITE:
		return
	if _rotulo_da_vez == null:
		_rotulo_da_vez = Label3D.new()
		_rotulo_da_vez.font = TemaDaInterface.fonte_grafite()
		_rotulo_da_vez.font_size = 48
		_rotulo_da_vez.outline_size = 14
		_rotulo_da_vez.outline_modulate = Constantes.COR_PRETO
		_rotulo_da_vez.modulate = Constantes.COR_VERDE_ACIDO
		_rotulo_da_vez.pixel_size = 0.01
		_rotulo_da_vez.double_sided = false
		_rotulo_da_vez.position = Vector3(0, 2.4, 0.23)
		_rotulo_da_vez.rotation.z = deg_to_rad(-3.0)
		add_child(_rotulo_da_vez)
	_rotulo_da_vez.visible = nome != ""
	_rotulo_da_vez.text = "DA VEZ: %s ×3" % nome.to_upper()
	if nome != "" and is_inside_tree():
		EfeitosVisuais.particulas(global_position + Vector3(0, 2.4, 0.4), Constantes.COR_VERDE_ACIDO, 10, 2.0, 0.12, 0.6, 2.0)


func _taguear(_jogador: Jogador) -> void:
	var frase: String = ConstrutorDeCenario.FRASES_GRAFITE[randi() % ConstrutorDeCenario.FRASES_GRAFITE.size()]
	var cor: Color = ConstrutorDeCenario.CORES_GRAFITE[randi() % ConstrutorDeCenario.CORES_GRAFITE.size()]
	_rotulo.text = frase
	_rotulo.modulate = cor
	_rotulo.font_size = 80 if frase.length() > 12 else 110
	var xp := get_tree().get_first_node_in_group(Constantes.GRUPO_XP) as SistemaDeXP
	if xp:
		xp.adicionar(8.0 + Corrida.ciclo * 4.0)
	var pontuacao := get_tree().get_first_node_in_group(Constantes.GRUPO_PONTUACAO) as SistemaDePontuacao
	if pontuacao:
		pontuacao.multiplicador = min(pontuacao.multiplicador + 0.5, BancoDeDados.balanceamento().multiplicador_rua_maximo)
		pontuacao.adicionar(750, global_position + Vector3(0, 2.5, 0))
	EfeitosVisuais.particulas(global_position + Vector3(0, 1.5, 0.4), cor, 24, 3.0, 0.15, 0.8, 2.0)
	Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "MURO TAGUEADO! +Multiplicador de Rua", {})
	Audio.tocar("cuspe", -4.0, 0.0, 1.6)
