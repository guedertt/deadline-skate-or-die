class_name BotaoDeToque
extends Control
## Um botão da camada de toque: a mesma tecla de sucata das telas, grande, com a palavra do que ela faz e uma
## faixa de cor. Não lê o dedo sozinho: quem distribui os dedos é ControlesDeToque.

## Ação do InputMap que o botão aperta.
var acao := ""
var rotulo := ""
var cor := Constantes.COR_PAPEL
## Lado da tecla antes do tamanho escolhido nas opções. x > y vira tecla comprida.
var medida := Vector2(100, 100)
## Dedo que está em cima (-1 = nenhum).
var dedo := -1
## Quanto o alvo passa da borda desenhada: dedo não é mouse.
const FOLGA_DO_DEDO := 10.0


static func criar(nova_acao: String, texto: String, nova_medida: Vector2, nova_cor: Color) -> BotaoDeToque:
	var b := BotaoDeToque.new()
	b.name = nova_acao.to_pascal_case()
	b.acao = nova_acao
	b.rotulo = texto
	b.medida = nova_medida
	b.cor = nova_cor
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return b


func escrever(texto: String) -> void:
	if rotulo != texto:
		rotulo = texto
		queue_redraw()


## Centro na tela e escala escolhida pela pessoa.
func colocar(centro: Vector2, escala: float) -> void:
	var lado := (medida * escala).round()
	var canto := (centro - lado * 0.5).round()
	if lado != size or canto != position:
		size = lado
		position = canto
		queue_redraw()


func tem(ponto: Vector2) -> bool:
	return is_visible_in_tree() and Rect2(position, size).grow(FOLGA_DO_DEDO).has_point(ponto)


func apertar(novo_dedo: int) -> void:
	dedo = novo_dedo
	enviar(acao, true)
	queue_redraw()


func soltar() -> void:
	if dedo < 0:
		return
	dedo = -1
	enviar(acao, false)
	queue_redraw()


## Entra pelo mesmo caminho das teclas: vale para quem pergunta ao Input e para quem espera o evento.
static func enviar(qual: String, apertado: bool, forca := 1.0) -> void:
	var evento := InputEventAction.new()
	evento.action = qual
	evento.pressed = apertado
	evento.strength = forca if apertado else 0.0
	Input.parse_input_event(evento)


func _draw() -> void:
	var area := Rect2(Vector2.ZERO, size)
	var apertado := dedo >= 0
	if DisplayServer.get_name() == "headless":
		draw_rect(area, Sucata3D.TECLA_COR)
	else:
		var estilo := EstiloDeSucata.new()
		estilo.peca = Sucata3D.Peca.TECLA
		var foto := Sucata3D.foto(estilo, size, "apertado" if apertado else "normal")
		foto.avisar(self)
		draw_texture_rect(foto.textura, Sucata3D.lugar_da_foto(Sucata3D.Peca.TECLA, area), false)
	var desce := size.y * (0.04 if apertado else 0.0)
	var faixa := Rect2(size.x * 0.2, size.y * 0.69 + desce, size.x * 0.6, maxf(size.y * 0.06, 4.0))
	draw_rect(faixa, cor)
	var fonte := TemaDaInterface.fonte_titulo()
	var cabe := size.x * 0.76
	var linhas := PackedStringArray([rotulo])
	var corpo := _corpo_que_cabe(fonte, linhas, int(size.y * 0.34), cabe)
	if corpo < size.y * 0.24 and rotulo.contains(" "):
		# Frase comprida ("CHUTAR A MÁQUINA"): em duas linhas a letra sai maior.
		linhas = em_duas_linhas(rotulo)
		corpo = _corpo_que_cabe(fonte, linhas, int(size.y * 0.27), cabe)
	var passo := corpo * 1.04
	var base := size.y * 0.4 + desce + (fonte.get_ascent(corpo) - fonte.get_descent(corpo)) * 0.5 - passo * (linhas.size() - 1) * 0.5
	for i in linhas.size():
		var largura := fonte.get_string_size(linhas[i], HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x
		draw_string(fonte, Vector2((size.x - largura) * 0.5, base + passo * i), linhas[i], HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, TeclaDeSucata.TINTA)


static func _corpo_que_cabe(fonte: Font, linhas: PackedStringArray, corpo: int, cabe: float) -> int:
	var maior := 1.0
	for linha in linhas:
		maior = maxf(maior, fonte.get_string_size(linha, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x)
	return corpo if maior <= cabe else maxi(int(corpo * cabe / maior), 10)


## Corta no espaço que deixa as duas linhas mais parecidas.
static func em_duas_linhas(texto: String) -> PackedStringArray:
	var melhor := texto.find(" ")
	for i in texto.length():
		if texto[i] == " " and absi(i * 2 - texto.length()) < absi(melhor * 2 - texto.length()):
			melhor = i
	return PackedStringArray([texto.left(melhor), texto.substr(melhor + 1)])
