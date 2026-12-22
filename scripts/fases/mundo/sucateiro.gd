class_name Sucateiro
extends PontoDoMundo
## Sucateiro ambulante: um velho com um carrinho de supermercado cheio de tralha. Vende coisas
## em troca das latinhas da corrida (as que iriam para a Oficina) e, de tempos em tempos,
## empurra o carrinho para outro canto do bairro. O estoque muda conforme a fase.

const TEMPO_PARADO := 75.0
const TEMPO_VIAJANDO := 12.0

## Mercadorias: id → [nome, descrição, preço base, ícone, fases onde aparece (vazio = todas)].
const MERCADORIAS := {
	"marmita": ["MARMITA", "Cura 40% da vida.", 6, "suit_hearts", []],
	"fita": ["FITA MISTERIOSA", "Escolha 1 de 3 melhorias.", 18, "cards_shuffle", []],
	"fita_rara": ["FITA RARA", "Escolha 1 de 4, com chance maior de raras.", 30, "crown_a", [2, 3, 4]],
	"ima": ["ÍMÃ DE GELADEIRA", "Puxa todo o XP do chão agora.", 4, "extra_ima", []],
	"energetico": ["ENERGÉTICO VENCIDO", "Turbo de velocidade por 12 s.", 5, "flask_full", [0, 1, 3]],
	"rolamento": ["ROLAMENTO USADO", "+5% de velocidade máxima nesta corrida.", 12, "extra_roda", [0, 2, 4]],
	"fita_isolante": ["FITA ISOLANTE", "+15 de vida máxima nesta corrida.", 12, "tag_shield", [1, 3, 4]],
	"bombinha": ["BOMBINHA", "Explode tudo em volta (8 m).", 8, "exploding", [1, 2, 4]],
}

var pontos: Array[Vector3] = []
var estoque: Array[String] = []
var _parado := TEMPO_PARADO
var _viajando := 0.0
var _destino := Vector3.ZERO
var _origem := Vector3.ZERO
var _modelo: ModeloHumanoide
var _placa: Label3D


func _ready() -> void:
	super()
	var m := MalhaLowPoly.new()
	var metal := Color(0.62, 0.64, 0.66)
	# Carrinho de supermercado com tralha (rodas, rádio, sacos, um shape quebrado).
	m.caixa(Vector3(0, 0.75, 0.9), Vector3(0.8, 0.55, 1.0), Color(0.5, 0.52, 0.55))
	for x: float in [-0.35, 0.35]:
		for z: float in [0.45, 1.35]:
			m.viga(Vector3(x, 0.1, z), Vector3(x, 0.5, z), Vector2(0.04, 0.04), metal)
			m.cilindro(Vector3(x, 0.08, z), 0.08, 0.06, 6, Color(0.1, 0.1, 0.1), Vector3(0, 0, 90))
	m.viga(Vector3(-0.4, 1.1, 0.35), Vector3(0.4, 1.1, 0.35), Vector2(0.04, 0.04), Color(0.8, 0.2, 0.2))
	m.caixa(Vector3(-0.15, 1.15, 0.9), Vector3(0.45, 0.35, 0.3), Color(0.15, 0.15, 0.18))
	m.cilindro(Vector3(-0.15, 1.17, 1.06), 0.09, 0.02, 8, Color(0.75, 0.75, 0.7), Vector3(90, 0, 0))
	m.caixa(Vector3(0.22, 1.2, 0.8), Vector3(0.35, 0.5, 0.35), Color(0.3, 0.45, 0.25))
	m.caixa(Vector3(0.1, 1.25, 1.15), Vector3(0.18, 0.7, 0.8), Color(0.75, 0.3, 0.55), Vector3(20, 0, 70))
	add_child(instancia_de(m))
	_modelo = ModeloHumanoide.criar(_aparencia())
	add_child(_modelo)
	_modelo.tocar(&"parado_bracos_cruzados")
	_placa = placa_pichada("SUCATEIRO", 40, COR_LOJA)
	_placa.position = Vector3(0, 2.8, 0.4)
	add_child(_placa)
	_montar_estoque()


func _aparencia() -> Dictionary:
	var a := ModeloHumanoide.aparencia_padrao()
	a["pele"] = Color(0.62, 0.44, 0.32)
	a["camisa"] = Color(0.45, 0.38, 0.22)
	a["calca"] = Color(0.25, 0.28, 0.35)
	a["cor_cabelo"] = Color(0.75, 0.75, 0.72)
	a["barba"] = true
	a["tipo_manga"] = 2
	a["sujeira"] = 0.6
	a["acessorios"] = ["gorro", "mochila"]
	a["detalhe"] = Color(0.8, 0.25, 0.15)
	return a


func _montar_estoque() -> void:
	var fase := Corrida.indice_fase
	var opcoes: Array[String] = []
	for id: String in MERCADORIAS:
		var fases: Array = MERCADORIAS[id][4]
		if fases.is_empty() or fase in fases:
			opcoes.append(id)
	opcoes.shuffle()
	estoque.clear()
	if not "marmita" in opcoes.slice(0, 3):
		estoque.append("marmita")
	for id in opcoes:
		if estoque.size() >= 3:
			break
		if not id in estoque:
			estoque.append(id)


static func preco(id: String) -> int:
	return int(MERCADORIAS[id][2]) + Corrida.ciclo * 4 + Corrida.indice_fase


func pode_interagir() -> bool:
	return _viajando <= 0.0 and not estoque.is_empty()


func cor_no_mapa() -> Color:
	return COR_LOJA


func texto_interacao() -> String:
	return "Negociar com o sucateiro"


func interagir(_j: Jogador) -> void:
	var tela := TelaDoSucateiro.new()
	var fase := get_tree().get_first_node_in_group(Constantes.GRUPO_FASE)
	var interface := fase.get_node_or_null("Interface") if fase else null
	if interface == null:
		return
	interface.add_child(tela)
	tela.abrir(self)
	_modelo.tocar(&"comemorar")
	_parado = minf(_parado, 25.0)


## Entrega a mercadoria comprada (chamado pela tela).
func vender(id: String, j: Jogador) -> bool:
	if not id in estoque or not gastar_latinhas(preco(id)):
		return false
	estoque.erase(id)
	match id:
		"marmita":
			j.curar(j.atributos.vida_maxima * 0.4)
		"fita":
			pedir_melhoria("sucateiro")
		"fita_rara":
			pedir_melhoria("bau")
		"ima":
			var recompensas := get_tree().get_first_node_in_group(Constantes.GRUPO_RECOMPENSAS) as SistemaDeRecompensas
			if recompensas:
				recompensas.atrair_tudo()
		"energetico":
			j.skate.ativar_turbo(1.35, 12.0)
		"rolamento":
			Corrida.somar_bonus("velocidade_maxima", 0.05)
			j.recalcular_atributos()
		"fita_isolante":
			Corrida.somar_bonus("vida_maxima", 15.0)
			j.recalcular_atributos()
		"bombinha":
			var dano := 120.0 * Corrida.multiplicador_do_ciclo()
			SistemaDeDano.aplicar_em_area(get_tree(), j.global_position, 8.0, dano,
				{"tipo": "especial", "classe": 4, "repulsao": 12.0, "origem": j.global_position, "cor": Color(1.0, 0.5, 0.1)})
			EfeitosVisuais.explosao(j.global_position, 8.0, Color(1.0, 0.5, 0.1))
			Eventos.tremer_camera.emit(0.5)
	Salvamento.incrementar("compras_sucateiro")
	return true


func _process(delta: float) -> void:
	if _viajando > 0.0:
		_viajando -= delta
		var t := 1.0 - _viajando / TEMPO_VIAJANDO
		global_position = _origem.lerp(_destino, t)
		var dir := (_destino - _origem)
		if dir.length() > 0.1:
			rotation.y = atan2(dir.x, dir.z)
		if _viajando <= 0.0:
			_chegar()
		return
	_parado -= delta
	if _parado <= 0.0 and pontos.size() > 1:
		_partir()


func _partir() -> void:
	var candidatos := pontos.filter(func(p: Vector3): return p.distance_to(global_position) > 20.0)
	if candidatos.is_empty():
		_parado = TEMPO_PARADO
		return
	_origem = global_position
	_destino = candidatos[randi() % candidatos.size()]
	_viajando = TEMPO_VIAJANDO
	_modelo.tocar(&"andar_carregando")
	_placa.text = "SUCATEIRO (de mudança)"


func _chegar() -> void:
	_parado = TEMPO_PARADO
	_modelo.tocar(&"parado_bracos_cruzados")
	_placa.text = "SUCATEIRO"
	_montar_estoque()
