class_name RoteiroDeCutscene
extends RefCounted
## Base dos roteiros (scripts/cutscenes/roteiros/<id>.gd). `escrever()` declara lugares, elenco e objetos e
## escreve a cena em PASSOS, que a CenaDeCutscene executa em ordem:
##   cena(lugar)       troca de lugar (corte seco, fusão, xerox ou preto)
##   acao(segundos)    movimentos em paralelo; corre direto e avança sozinha
##   fala(quem, texto) espera o jogador; a cena continua viva atrás
##   narra(texto)      caixa amarela, também espera
##   quadro(titulo)    página inteira de zine (no máximo dois por cutscene)
##   credito(...)      tira de papel no canto, com a cena rodando
##
## Cada passo leva uma lista de GESTOS: funções prontas (poe, vai, rola, manobra, pose, cam, som...) que
## começam juntas; `em(t, gesto)` atrasa um deles. Avançar uma fala antes da hora executa o que faltava.

var c: CenaDeCutscene
var passos: Array[Dictionary] = []
var lugares: Dictionary = {}
## chave → Callable que cria o AtorDeCena.
var elenco: Dictionary = {}
## chave → Callable que cria o Node3D.
var objetos: Dictionary = {}

## Sobrescrito por cada roteiro.
func escrever() -> void:
	pass


# --- Declarações ------------------------------------------------------------------------------------------
## Lugar de verdade (a pista da fase) ou `cenario` (CenarioDeCutscene) com o céu daquela fase.
func lugar(chave: String, fase: String, hora: float, opcoes: Dictionary = {}) -> void:
	lugares[chave] = {"fase": fase, "hora": hora}.merged(opcoes)


func turma(quem: Array) -> void:
	for id: String in quem:
		elenco[id] = AtorDeCena.skatista.bind(id)


## Alguém da turma com outra roupa.
func da_turma(id: String, roupa: Dictionary) -> void:
	elenco[id] = AtorDeCena.skatista.bind(id, roupa)


func zumbi(chave: String, tipo: String, variante: int, de_onde: String, escala := 1.0) -> void:
	elenco[chave] = AtorDeCena.de_zumbi.bind(chave, tipo, variante, de_onde, escala)


## Vários zumbis iguais em tipo: z0, z1, z2... (devolve as chaves).
func zumbis(prefixo: String, quantos: int, de_onde: String, tipos := ["comum"]) -> Array:
	var chaves := []
	for i in quantos:
		var chave := "%s%d" % [prefixo, i]
		zumbi(chave, tipos[i % tipos.size()], i, de_onde)
		chaves.append(chave)
	return chaves


func chefe(chave: String, id: String, de_onde: String, escala := 1.0) -> void:
	elenco[chave] = AtorDeCena.de_chefe.bind(chave, id, de_onde, escala)


func figurante(chave: String, aparencia: Dictionary, com_rosto := true) -> void:
	elenco[chave] = AtorDeCena.de_aparencia.bind(chave, aparencia, com_rosto)


## O figurante depois do gole: mesma roupa, pele e olhos de zumbi.
func figurante_zumbi(chave: String, aparencia: Dictionary) -> void:
	elenco[chave] = func() -> AtorDeCena:
		var a := AtorDeCena.de_aparencia(chave, aparencia.merged({"zumbi": 1.0, "pele": Color(0.55, 0.66, 0.44), "olhos": Color(1.0, 0.95, 0.4), "brilho_olhos": 0.9,
			"rasgos": 0.45, "sujeira": 0.6, "semente": 7.0, "gosma": AparenciaDeZumbis.MUSGO, "magreza": 0.85, "braco_extra": 0.16, "bizarro": {"tipo": "comum", "erro": "esticado", "elite": false}}, true))
		a.virar_zumbi()
		return a


func objeto(chave: String, criar: Callable) -> void:
	objetos[chave] = criar


func lata(chave := "lata", escala := 0.36) -> void:
	objetos[chave] = func() -> Node3D:
		var no := ModeloDeLatinha.criar(escala)
		no.set_meta("pega", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))  # em pé quando a mão vai para a frente
		return no


# --- Passos ---------------------------------------------------------------------------------------------------
func cena(chave: String, gestos: Array = [], corte := "seco", hora := -1.0) -> void:
	passos.append({"tipo": "cena", "lugar": chave, "gestos": gestos, "corte": corte, "hora": hora, "dur": 0.0})


func acao(duracao: float, gestos: Array = []) -> void:
	passos.append({"tipo": "acao", "gestos": gestos, "dur": duracao})


func fala(quem: String, texto: String, gestos: Array = []) -> void:
	passos.append({"tipo": "fala", "quem": quem, "texto": texto, "gestos": gestos, "dur": 0.0})


func narra(texto: String, gestos: Array = []) -> void:
	passos.append({"tipo": "narracao", "quem": "", "texto": texto, "gestos": gestos, "dur": 0.0})


func quadro(titulo: String, linha := "", duracao := 2.4, gestos: Array = []) -> void:
	passos.append({"tipo": "quadro", "titulo": titulo, "texto": linha, "gestos": gestos, "dur": duracao})


func credito(titulo: String, linha: String, duracao: float, gestos: Array = []) -> void:
	passos.append({"tipo": "credito", "titulo": titulo, "texto": linha, "gestos": gestos, "dur": duracao})


## Pergunta do tutorial: só aparece na primeira vez (Cenas.perguntar_tutorial).
func pergunta_do_tutorial() -> void:
	passos.append({"tipo": "pergunta", "gestos": [], "dur": 0.0})


# --- Gestos -----------------------------------------------------------------------------------------------------
func em(t: float, gesto: Variant) -> Array:
	return [t, gesto]


## Vários gestos juntos no mesmo instante.
func juntos(gestos: Array) -> Callable:
	return func() -> void:
		for g: Callable in gestos:
			g.call()


## Põe em cena. opcoes: skate, shape ("costas"/"mao"/"sem"), pose, cara, estrago, chao, vaga, em (objeto em que está).
func poe(quem: String, pos: Vector3, olhando: Vector3, opcoes: Dictionary = {}) -> Callable:
	return func() -> void: c.por_ator(quem, pos, olhando, opcoes)


func tira(quem: String) -> Callable:
	return func() -> void: c.ator(quem).visible = false


## Anda (ou corre, conforme a velocidade) pelos pontos.
func vai(quem: String, pontos: Variant, duracao: float, opcoes: Dictionary = {}) -> Callable:
	var lista: Array = pontos if pontos is Array else [pontos]
	return func() -> void: c.ator(quem).mover(lista, duracao, opcoes)


## O mesmo de skate (sobe no shape se estiver a pé).
func rola(quem: String, pontos: Variant, duracao: float, opcoes: Dictionary = {}) -> Callable:
	var lista: Array = pontos if pontos is Array else [pontos]
	return func() -> void:
		var a := c.ator(quem)
		if not a.de_skate:
			a.no_skate()
		a.mover(lista, duracao, opcoes)


func sobe_no_skate(quem: String) -> Callable:
	return func() -> void: c.ator(quem).no_skate()


func desce_do_skate(quem: String, shape := "costas") -> Callable:
	return func() -> void: c.ator(quem).a_pe(shape)


func manobra(quem: String, id: String, altura := 0.9, duracao := 0.72, gira := true) -> Callable:
	return func() -> void: c.ator(quem).manobra(id, altura, duracao, gira)


## Grinda o corrimão que existe: `qual` é o objeto que vem no cenário em movimento ou um ponto perto do trilho da pista.
func grinda(quem: String, id: String, qual: Variant, duracao: float) -> Callable:
	return func() -> void: c.ator(quem).grindar(id, c.objeto(qual) if qual is String else c.lugar_atual.trilho_perto(qual), duracao)


func agacha(quem: String, sim := true) -> Callable:
	return func() -> void: c.ator(quem).agachar(sim)


func para(quem: String) -> Callable:
	return func() -> void: c.ator(quem).parar()


func vira(quem: String, para_onde: Variant) -> Callable:
	return func() -> void: c.ator(quem).virar(c.ator(para_onde).position if para_onde is String else para_onde)


## Cabeça: outro ator, um objeto, um ponto ou null (volta ao automático).
func olha(quem: Variant, alvo: Variant) -> Callable:
	return func() -> void:
		for q: String in (quem if quem is Array else [quem]):
			c.ator(q).alvo_do_olhar = c.no_de(alvo) if alvo is String else alvo


func pose(quem: String, nome: String, suavidade := 9.0) -> Callable:
	return func() -> void: c.ator(quem).fazer_pose(nome, suavidade)


func acena(quem: String, duracao := 1.6) -> Callable:
	return func() -> void: c.ator(quem).acenar(duracao)


func clipe(quem: String, nome: String, velocidade := 1.0, em_ciclo := false) -> Callable:
	return func() -> void: c.ator(quem).clipe(StringName(nome), velocidade, em_ciclo)


func cara(quem: Variant, expressao: String) -> Callable:
	return func() -> void:
		for q: String in (quem if quem is Array else [quem]):
			c.ator(q).expressao(expressao)


func estrago(quem: String, quanto: int) -> Callable:
	return func() -> void: c.ator(quem).rosto.definir_estrago(quanto)


func sacode(quem: String, forca: float) -> Callable:
	return func() -> void: c.ator(quem).tremer(forca)


## A arma do chefe sai da mão e deita no chão (senão ela fica em pé sozinha quando ele cai).
func larga_arma(quem: String) -> Callable:
	return func() -> void: c.ator(quem).largar_arma()


func pose_da_forma(quem: String, pose_nova: Dictionary) -> Callable:
	return func() -> void: c.ator(quem).pose_da_forma = pose_nova


# --- Objetos ---
func poe_obj(chave: String, pos: Vector3, giro := Vector3.ZERO, escala := 1.0) -> Callable:
	return func() -> void: c.por_objeto(chave, pos, giro, escala)


func tira_obj(chave: String) -> Callable:
	return func() -> void: c.objeto(chave).visible = false


## Na mão direita ("mao_d"), esquerda ("mao_e"), na cintura ("cintura") ou nas costas de alguém.
func segura(quem: String, chave: String, onde := "mao_d") -> Callable:
	return func() -> void: c.segurar(quem, chave, onde)


## Leva um objeto pelos pontos. opcoes: giro (graus por segundo, Vector3), arco (altura do arremesso), reto, facil, vira.
func leva(chave: String, pontos: Variant, duracao: float, opcoes: Dictionary = {}) -> Callable:
	var lista: Array = pontos if pontos is Array else [pontos]
	return func() -> void: c.levar(chave, lista, duracao, opcoes)


## Só em cenário em movimento: o objeto chega ao skatista daqui a `segundos`.
func passa(chave: String, x: float, y: float, segundos: float) -> Callable:
	return func() -> void: c.lugar_atual.cenario.passar(c.objeto(chave), x, y, segundos)


## Um boneco que ficou no caminho (vem com o mundo).
func passa_ator(quem: String, x: float, segundos: float, opcoes: Dictionary = {}) -> Callable:
	return func() -> void:
		c.por_ator(quem, Vector3(x, 0, 0), Vector3(x * 0.4, 0, -10), {"chao": false}.merged(opcoes, true))
		c.ator(quem).andando_no_mundo = true
		c.lugar_atual.cenario.passar(c.ator(quem), x, 0.0, segundos)


func velocidade(v: float) -> Callable:
	return func() -> void: c.definir_velocidade_do_mundo(v)


# --- Câmera ---
## Corta para (ou viaja até, com duracao) a posição olhando para a mira.
func cam(pos: Vector3, mira: Vector3, duracao := 0.0, campo := 48.0, giro := 0.0) -> Callable:
	return func() -> void: c.camera.plano(pos, mira, duracao, campo, giro)


## Corta para o primeiro plano e já sai andando até o segundo.
func cam_de(pos: Vector3, mira: Vector3, ate: Vector3, mira_ate: Vector3, duracao: float, campo := 48.0, campo_ate := -1.0) -> Callable:
	return func() -> void:
		c.camera.plano(pos, mira, 0.0, campo, 0.0)
		c.camera.plano(ate, mira_ate, duracao, campo_ate if campo_ate > 0.0 else campo, 0.0)


## Corre junto: desvio e mira no espaço do boneco (+Z para onde ele vai).
func cam_segue(quem: String, desvio: Vector3, mira := Vector3(0, 1.0, 0), campo := 55.0, giro := 0.0, suave := 6.0) -> Callable:
	return func() -> void: c.camera.seguir(c.no_de(quem), desvio, mira, campo, giro, false, suave)


## Parada num ponto, virando para acompanhar.
func cam_olha(pos: Vector3, quem: String, mira := Vector3(0, 1.1, 0), campo := 48.0, giro := 0.0) -> Callable:
	return func() -> void: c.camera.seguir(c.no_de(quem), pos, mira, campo, giro, true)


func cam_trilho(pontos: Array, mira: Variant, duracao: float, campo := 52.0) -> Callable:
	return func() -> void: c.camera.trilho(pontos, c.no_de(mira) if mira is String else mira, duracao, campo)


func treme(forca: float) -> Callable:
	return func() -> void: c.camera.tremor = maxf(c.camera.tremor, forca)


func peixe(forca: float) -> Callable:
	return func() -> void:
		c.camera.peixe = forca
		c.legenda.definir_peixe(forca)


# --- Som e efeitos ---
func som(nome: String, volume := -4.0, tom := 1.0) -> Callable:
	return func() -> void: Audio.tocar(nome, volume, 0.04, tom)


func musica(nome: String, transicao := 0.8) -> Callable:
	return func() -> void:
		if nome == "":
			Audio.parar_musica(transicao)
		else:
			Audio.tocar_musica(nome, transicao)


func volume_da_musica(volume_db: float, duracao := 0.4) -> Callable:
	return func() -> void: Audio.baixar_musica(volume_db, duracao)


func clarao(cor: Color, duracao: float) -> Callable:
	return func() -> void: c.legenda.clarao(cor, duracao)


## "poeira", "gosma", "faiscas", "explosao", "onda", "farinha" num ponto do lugar.
func efeito(tipo: String, pos: Vector3, tamanho := 1.0) -> Callable:
	return func() -> void: c.efeito(tipo, pos, tamanho)


## O mesmo, no lugar em que o boneco estiver na hora.
func efeito_em(tipo: String, quem: String, altura := 0.1, tamanho := 1.0) -> Callable:
	return func() -> void: c.efeito(tipo, c.no_de(quem).global_position + Vector3(0, altura, 0), tamanho)


func chama(funcao: Callable) -> Callable:
	return funcao
