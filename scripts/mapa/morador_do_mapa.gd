class_name MoradorDoMapa
extends Node3D
## Gente do mapa: cada um fica num canto de uma ilha e tem falas curtas (1 a 3 frases) que mudam conforme
## as fases vencidas. Conversa com a tecla de interagir. Uma fala útil para cada duas de graça, e
## ninguém conta o que o jogador ainda não viu.

const ALCANCE := 3.2

## "falas": [[fase que precisa estar vencida ("" = sempre), [falas]], ...] do começo para o fim da história;
## vale o último grupo aberto. Cada fala é uma lista de frases (uma por balão).
const GENTE := {
	"dono_da_loja": {
		"nome": "SEU ZÉ", "ilha": "pista_velha", "lugar": Vector3(-8.6, 0, 7.4), "rumo": 35.0, "gesto": "bracos",
		"aparencia": {"corpo": "masculino", "cabelo": "Hair_Long", "cor_cabelo": Color(0.62, 0.6, 0.57), "barba": true, "pele": Color(0.8, 0.6, 0.48),
			"camisa": Color(0.45, 0.12, 0.12), "tipo_manga": 1, "estampa_camisa": 5, "calca": Color(0.2, 0.24, 0.34), "acessorios": ["bone_tras"]},
		"falas": [
			["", [
				["Fechei a loja pra almoço em 1998.", "Tô voltando agora."],
				["Zumbi não dá troco.", "Mas também não reclama do preço."],
				["Aquele corrimão vermelho sobe no telhado da loja.", "Eu nunca subi. Tenho medo de altura e de corrimão."]]],
			["pista_velha", [
				["O Zelador me devia três mensalidades.", "Agora me deve um telhado."],
				["Você varreu a pista melhor que ele."],
				["Tem gente que só vai embora quando o dia nasce.", "Dizem que é aí que se vê coisa."]]],
			["metro", [
				["Me perguntaram se vendo guarda-chuva.", "Choveu verde ontem."],
				["Todo mundo que entra aqui quer desconto de herói."],
				["Lata dourada não se vende.", "Junta as doze e a gente conversa sobre um shape."]]],
			["usina", [
				["Meu bigode tá brilhando no escuro.", "Economizo na luz."],
				["Se o mundo acabar de vez, a troca de rodinha é por minha conta."],
				["Lá em cima o asfalto tá solto.", "Vai embalado que ele aguenta."]]],
		]},
	"fominha": {  # skatista: o corpo sai do banco de dados e, liberado, a conversa muda
		"nome": "FOMINHA", "ilha": "pista_velha", "lugar": Vector3(5.2, 0, 8.6), "rumo": -30.0, "gesto": "nada", "skatista": "fominha",
		"liberado": [
			["Agora é só mais uma.", "Contigo olhando, então são duas."],
			["Faz na batida que vale mais.", "Olha o círculo no chão."],
			["Vai indo que eu já vou.", "Mentira."]],
		"falas": [
			["", [
				["Só mais uma. Depois eu vou.", "Mentira."],
				["Quinze manobras num combo só.", "Quem fizer isso anda comigo."],
				["Minha mãe já chamou.", "Finjo que é o fone."]]],
			["metro", [
				["Um combo de 15. Aí eu largo a pista.", "Largo pra andar contigo."],
				["Ou me dá 1.600 latinhas.", "Tô montando outro fone."],
				["Escuta a música.", "Eu só caio quando erro a batida."]]],
			["usina", [
				["O recreio acabou faz meses.", "Ninguém me avisou direito."],
				["Quinze seguidas. Eu conto daqui."],
				["Zumbi não sabe esperar a vez.", "Nem eu."]]],
		]},
	"sucateiro": {
		"nome": "SUCATEIRO", "ilha": "metro", "lugar": Vector3(-14.0, 0, -2.6), "rumo": 40.0, "gesto": "bracos",
		"aparencia": {"pele": Color(0.62, 0.44, 0.32), "camisa": Color(0.45, 0.38, 0.22), "calca": Color(0.25, 0.28, 0.35), "cor_cabelo": Color(0.75, 0.75, 0.72),
			"barba": true, "tipo_manga": 2, "sujeira": 0.6, "acessorios": ["gorro", "mochila"], "detalhe": Color(0.8, 0.25, 0.15)},
		"falas": [
			["", [
				["Esse trem? É meu.", "Falta só tirar daqui."],
				["Tudo tem preço.", "Menos geladeira. Geladeira eu dou."],
				["Pega impulso na rampinha e cai no teto do vagão.", "Deixei uma coisa brilhando lá no fundo."]]],
			["metro", [
				["Ouvi uma coisa de seis patas correndo no túnel.", "Achei que era promoção."],
				["Comprei um vagão. Veio com passageiro."],
				["Combo comprido acende luz onde não tem lâmpada.", "Já vi. No escuro."]]],
			["usina", [
				["Cano de usina vale ouro.", "Ouro, aqui, não vale nada."],
				["Achei um capacete com cabeça dentro.", "Devolvi. Era do Osvaldo."],
				["Eu apareço nas fases também.", "Guarda latinha pra mim."]]],
		]},
	"motoboy": {
		"nome": "MOTOBOY", "ilha": "pizzaria", "lugar": Vector3(-5.4, 0, 0.6), "rumo": 30.0, "gesto": "celular",
		"aparencia": {"corpo": "masculino", "cabelo": "Hair_Buzzed", "pele": Color(0.5, 0.34, 0.24), "camisa": Color(0.85, 0.2, 0.15), "tipo_manga": 2, "estampa_camisa": 4,
			"calca": Color(0.16, 0.17, 0.2), "tenis": Color(0.1, 0.1, 0.1), "acessorios": ["capacete_obra", "mochila"]},
		"falas": [
			["", [
				["O cliente pediu pra deixar na portaria.", "A portaria mordeu."],
				["Nota 4,8. Perdi meio ponto porque a rua sumiu."],
				["Sobe pelos engradados do lado da loja.", "Lá em cima tem mais que pizza."]]],
			["pizzaria", [
				["Voltou a ter forno! Só que agora ele cospe."],
				["O cara do cone me multou por entregar voando."],
				["Faz as três tampinhas aqui.", "Tem uma porta que só abre pra quem capricha."]]],
			["glub_park", [
				["Entreguei no parque. Me pagaram em boia."],
				["Já pensei em largar tudo e virar zumbi. Mas eles não têm folga."],
				["Precisa ver tudo de longe? Segura a tecla do mapa.", "Eu decoro caminho assim."]]],
		]},
	"senhora": {
		"nome": "DONA NEIDE", "ilha": "glub_park", "lugar": Vector3(-14.0, 0, 1.6), "rumo": 55.0, "gesto": "nada",
		"aparencia": {"corpo": "feminino", "cabelo": "Hair_Buns", "cor_cabelo": Color(0.82, 0.8, 0.8), "pele": Color(0.85, 0.66, 0.54), "camisa": Color(0.6, 0.45, 0.7), "tipo_manga": 3,
			"estampa_camisa": 2, "calca": Color(0.55, 0.42, 0.5), "tipo_calca": 3, "tenis": Color(0.7, 0.3, 0.35), "acessorios": ["oculos"]},
		"falas": [
			["", [
				["Não assusta os pombos, meu filho.", "Eles já morreram uma vez."],
				["Esse aqui é o Valdir. Só come unha."],
				["O escorregador grande engole a gente inteira.", "Quem desce sem soltar sai em outro lugar."]]],
			["glub_park", [
				["Aquele boneco verde foi embora?", "Era tão educado. Só gritava."],
				["Trouxe pão. Eles preferem a ambulância."],
				["Atrás da cabeça do mascote brilha uma coisa.", "O Valdir viu."]]],
			["marco_zero", [
				["Voltou inteiro! Senta, come."],
				["Os pombos botaram ovo.", "O ovo já nasceu andando."],
				["Quando tudo recomeça, as latinhas voltam pro lugar.", "As douradas, não."]]],
		]},
	"fa": {
		"nome": "FÃ DO PRO", "ilha": "usina", "lugar": Vector3(9.0, 0, 1.4), "rumo": -20.0, "gesto": "cartaz",
		"aparencia": {"corpo": "masculino", "cabelo": "Hair_SimpleParted", "cor_cabelo": Color(0.9, 0.8, 0.35), "pele": Color(0.86, 0.68, 0.55), "camisa": Color(0.2, 0.6, 0.25), "tipo_manga": 1,
			"estampa_camisa": 3, "calca": Color(0.25, 0.3, 0.45), "tipo_calca": 1, "meias": true, "acessorios": ["bone", "munhequeira_e"]},
		"falas": [
			["", [
				["Você viu ele? O cara do cartaz!", "Ele me deu um autógrafo. Na testa."],
				["Ele disse que bebe três por dia. Deve ser saudável."],
				["O cano amarelo atravessa a ilha inteira.", "Eu vi ele fazer. Quer dizer, no comercial."]]],
			["usina", [
				["Faz tempo que ele não posta nada."],
				["Decorei o comercial: \"abriu, bebeu, mudou\".", "Mudou o quê, né?"],
				["Dizem que ele treina onde o asfalto acaba."]]],
			["marco_zero", [
				["Guardei o cartaz.", "Desenhei bigode."],
				["Agora sou seu fã. Assina aqui?"],
				["Subiu a escada do parque?", "De lá sai um corrimão rosa que eu nunca tive coragem."]]],
		]},
}

var id := ""
var _boneco: ModeloHumanoide
var _proxima := 0
var _grupo := -1
var _tempo := 0.0


static func criar(novo_id: String) -> MoradorDoMapa:
	var m := MoradorDoMapa.new()
	m.id = novo_id
	m.name = "Morador_" + novo_id
	return m


func _ready() -> void:
	var dados: Dictionary = GENTE[id]
	_boneco = ModeloHumanoide.criar(BancoDeDados.personagem(StringName(dados["skatista"])).aparencia_completa() if dados.has("skatista") else dados["aparencia"])
	add_child(_boneco)
	rotation.y = deg_to_rad(float(dados["rumo"]))
	_boneco.tocar({"bracos": &"parado_bracos_cruzados", "celular": &"parado_celular"}.get(dados["gesto"], &"parado"))
	RostoExpressivo.prender(_boneco)
	match id:
		"senhora":
			_pombos()
		"fa":
			_cartaz()
		"sucateiro":
			_carrinho()


func nome() -> String:
	return GENTE[id]["nome"]


## A próxima conversa (frases em ordem). O grupo de falas acompanha as fases vencidas.
func conversar() -> Array:
	var dados: Dictionary = GENTE[id]
	var liberado := dados.has("skatista") and Salvamento.personagem_liberado(StringName(dados["skatista"]))
	var grupos: Array = [["", dados["liberado"]]] if liberado else dados["falas"]
	var grupo := 0 if liberado else grupo_atual()
	if grupo != _grupo:
		_grupo = grupo
		_proxima = 0
	var falas: Array = grupos[grupo][1]
	var fala: Array = falas[_proxima % falas.size()]
	_proxima += 1
	return fala


func grupo_atual() -> int:
	var grupos: Array = GENTE[id]["falas"]
	var ultimo := 0
	for i in grupos.size():
		if String(grupos[i][0]) == "" or Salvamento.fase_vencida(grupos[i][0]):
			ultimo = i
	return ultimo


## Vira para o skatista enquanto ele está por perto.
func olhar(ponto: Vector3, delta: float) -> void:
	var d := ponto - global_position
	rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-5.0 * delta))


func cabeca() -> Vector3:
	return global_position + Vector3(0, 2.15, 0)


func _process(delta: float) -> void:
	_tempo += delta
	for i in get_child_count():
		var p := get_child(i)
		if p.has_meta("pombo"):
			p.rotation.x = 0.7 if fmod(_tempo * 1.4 + i * 0.37, 1.0) < 0.3 else 0.0


func _pombos() -> void:
	for i in 5:
		var m := MalhaLowPoly.new()
		var cinza := Color(0.5, 0.56, 0.5)
		m.caixa(Vector3(0, 0.2, 0), Vector3(0.18, 0.17, 0.32), cinza)
		m.caixa(Vector3(0, 0.36, 0.17), Vector3(0.12, 0.14, 0.13), Color(0.36, 0.5, 0.4))
		m.caixa(Vector3(0, 0.35, 0.27), Vector3(0.05, 0.04, 0.09), Color(0.9, 0.6, 0.2))
		m.caixa(Vector3(0.065, 0.39, 0.19), Vector3(0.03, 0.06, 0.06), Color(1.0, 0.95, 0.3))
		m.caixa(Vector3(-0.065, 0.38, 0.19), Vector3(0.03, 0.04, 0.04), Color(1.0, 0.3, 0.2))
		m.caixa(Vector3(0, 0.2, -0.22), Vector3(0.14, 0.05, 0.16), cinza.darkened(0.25))
		for x: float in [-0.05, 0.05]:
			m.caixa(Vector3(x, 0.05, 0.02), Vector3(0.025, 0.12, 0.025), Color(0.85, 0.5, 0.3))
		var no := m.instancia()
		var a := 0.5 + i * 0.42
		no.position = Vector3(sin(a) * (1.1 + 0.2 * (i % 2)), 0, cos(a) * (1.1 + 0.25 * (i % 2)))
		no.rotation.y = a + PI + 0.4 * (i % 3)
		no.set_meta("pombo", true)
		add_child(no)


## O cartaz da Glub com o skatista sorridente.
func _cartaz() -> void:
	var m := MalhaLowPoly.new()
	m.viga(Vector3(0.62, 0.0, 0.2), Vector3(0.62, 2.0, 0.2), Vector2(0.07, 0.07), Color(0.5, 0.36, 0.24))
	m.caixa(Vector3(0.62, 2.2, 0.24), Vector3(1.05, 1.35, 0.05), Color(0.3, 0.72, 0.25), Vector3(0, 0, -5))
	m.caixa(Vector3(0.62, 2.28, 0.28), Vector3(0.52, 0.62, 0.05), Color(0.88, 0.68, 0.54), Vector3(0, 0, -5))
	m.caixa(Vector3(0.64, 2.6, 0.31), Vector3(0.62, 0.2, 0.05), Color(0.95, 0.83, 0.35), Vector3(0, 0, -5))
	m.caixa(Vector3(0.6, 2.1, 0.32), Vector3(0.36, 0.13, 0.03), Color(0.98, 0.98, 0.95), Vector3(0, 0, -5))
	for x: float in [0.5, 0.75]:
		m.caixa(Vector3(x, 2.34, 0.32), Vector3(0.08, 0.1, 0.03), Color(0.1, 0.1, 0.12))
	add_child(m.instancia())
	var r := Label3D.new()
	r.text = "GLUB!"
	r.font = TemaDaInterface.fonte_pixo()
	r.font_size = 64
	r.pixel_size = 0.0045
	r.modulate = Color(1.0, 1.0, 0.8)
	r.outline_size = 0
	r.position = Vector3(0.6, 1.72, 0.29)
	r.rotation.z = deg_to_rad(-5.0)
	add_child(r)


func _carrinho() -> void:
	var m := MalhaLowPoly.new()
	m.caixa(Vector3(1.3, 0.75, 0.1), Vector3(0.8, 0.55, 1.0), Color(0.5, 0.52, 0.55))
	m.caixa(Vector3(1.15, 1.2, 0.1), Vector3(0.45, 0.45, 0.4), Color(0.2, 0.2, 0.24))
	m.caixa(Vector3(1.5, 1.2, 0.0), Vector3(0.3, 0.8, 0.3), Color(0.75, 0.3, 0.55), Vector3(12, 0, 18))
	for x: float in [0.98, 1.62]:
		for z: float in [-0.35, 0.5]:
			m.cilindro(Vector3(x, 0.1, z), 0.1, 0.07, 6, Color(0.1, 0.1, 0.1), Vector3(0, 0, 90))
			m.caixa(Vector3(x, 0.3, z), Vector3(0.05, 0.4, 0.05), Color(0.62, 0.64, 0.66))
	add_child(m.instancia())
