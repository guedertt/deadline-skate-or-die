class_name AbaDeVideo
extends VBoxContainer
## A aba Vídeo das configurações (menu e pausa): Estilo, Tela, Qualidade e Desempenho. Tudo vale na hora. A opção com
## foco é explicada numa linha embaixo, com quanto ela pesa. Mudar tela, resolução ou monitor pergunta "FICOU BOM?" e
## volta sozinho em 10 s.

const SEGUNDOS_PARA_CONFIRMAR := 10.0
const RESOLUCOES := ["1280x720", "1366x768", "1600x900", "1920x1080", "2560x1440", "3840x2160"]
const LIMITES := [30, 60, 75, 120, 144, 165, 240, 0]
## Opção → [explicação, quanto pesa].
const EXPLICACOES := {
	"estilo": ["O jeito da imagem. Muda na hora, em qualquer lugar do jogo.", "LO-FI e PS1 são leves; BONITO pesa bastante"],
	"intensidade_retro": ["Tamanho do pixel, tremedeira e granulado do estilo Lo-fi.", "Não pesa"],
	"modo_de_tela": ["Sem borda ocupa a tela toda e deixa trocar de programa rápido. Cheia é a tela só do jogo.", "Não pesa"],
	"resolucao": ["Tamanho da janela. Na tela toda vale a resolução do monitor; para aliviar, use a escala.", "Pesa bastante"],
	"monitor": ["Em qual monitor o jogo aparece.", "Não pesa"],
	"brilho": ["Claridade da imagem. 100% é como o jogo foi feito.", "Não pesa"],
	"campo_de_visao": ["Quanto a câmera enxerga para os lados. 72° é o padrão.", "Pesa pouco"],
	"predefinicao": ["Escolhe as oito opções abaixo de uma vez. Mexeu numa delas, vira Personalizada.", "Depende"],
	"textura": ["Relevo e nitidez das superfícies. Só muda no estilo Bonito.", "Pesa pouco"],
	"iluminacao": ["Quantos postes acendem perto de você; no Bonito, também a sombra de contato e a neblina com volume.", "Pesa bastante"],
	"sombras": ["Sombra do sol e da lua: até onde vai e o quanto é nítida.", "Pesa bastante"],
	"reflexos": ["Brilho do céu no chão molhado, na gosma e no azulejo. Só muda no estilo Bonito.", "Alta pesa bastante"],
	"efeitos": ["Quantidade de chuva, poeira, brasa e vagalume.", "Pesa pouco"],
	"distancia": ["Até onde a cidade aparece.", "Pesa um pouco"],
	"antisserrilhado": ["Alisa o serrilhado das bordas. FXAA borra um pouco; MSAA é mais limpo.", "FXAA pesa pouco; MSAA pesa bastante"],
	"escala_de_resolucao": ["Resolução só do 3D: menos é mais borrado e bem mais leve. Letras e botões não mudam.", "É o que mais alivia"],
	"vsync": ["Evita a imagem cortada ao meio. Prende o jogo no ritmo do monitor.", "Não pesa"],
	"limite_de_fps": ["Teto de quadros por segundo. Menos quadros esquentam menos o aparelho.", "Alivia"],
	"mostrar_fps": ["Mostra os quadros por segundo no alto da tela.", "Não pesa"],
	"detectar": ["Mede este aparelho por alguns segundos e escolhe a predefinição que segura 60 FPS no estilo atual.", "Não muda a quantidade de zumbis"],
}

var controles := {}
var _cartoes: Array[Button] = []
var _explicacao: Label
var _peso: Label
var _rolagem: ScrollContainer
var _caixa: VBoxContainer
var _pergunta: Control
var _conta: Label
var _resta := 0.0
var _antes := {}
var _detectar: Button


func _init() -> void:
	name = "Vídeo"
	add_theme_constant_override("separation", 6)


func _ready() -> void:
	_rolagem = ScrollContainer.new()
	_rolagem.follow_focus = true
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_rolagem)
	_caixa = VBoxContainer.new()
	_caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_caixa.add_theme_constant_override("separation", 9)
	_rolagem.add_child(_caixa)
	_grupo("ESTILO")
	_montar_estilos()
	_deslizante("Intensidade do Lo-fi", "intensidade_retro", 0.0, 1.0, 0.05, "%")
	_grupo("TELA")
	if not Configuracoes.no_celular():
		_opcoes_da_janela()
	_deslizante("Brilho", "brilho", 0.7, 1.4, 0.05, "%")
	_deslizante("Campo de visão", "campo_de_visao", 60.0, 100.0, 1.0, "°")
	_grupo("QUALIDADE")
	_seletor("Predefinição", "predefinicao", ["Baixa", "Média", "Alta", "Ultra", "Personalizada"], [0, 1, 2, 3, 4])
	_seletor("Textura", "textura", ["Baixa", "Média", "Alta"], [0, 1, 2])
	_seletor("Iluminação", "iluminacao", ["Baixa", "Média", "Alta"], [0, 1, 2])
	_seletor("Sombras", "sombras", ["Desligadas", "Média", "Alta", "Ultra"], [0, 1, 2, 3])
	_seletor("Reflexos", "reflexos", ["Desligados", "Médios", "Altos"], [0, 1, 2])
	_seletor("Efeitos e partículas", "efeitos", ["Poucos", "Médios", "Muitos", "Ultra"], [0, 1, 2, 3])
	_seletor("Distância de visão", "distancia", ["Curta", "Média", "Longa", "Muito longa"], [0, 1, 2, 3])
	_seletor("Antisserrilhado", "antisserrilhado", ["Desligado", "FXAA", "MSAA 2×", "MSAA 4×"], [0, 1, 2, 3])
	_grupo("DESEMPENHO")
	_detectar = TemaDaInterface.botao("DETECTAR PARA MIM", detectar, 20)
	_detectar.name = "Detectar"
	_detectar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_ouvir(_detectar, "detectar")
	_caixa.add_child(_detectar)
	_deslizante("Escala de resolução", "escala_de_resolucao", 50.0, 100.0, 5.0, "p")
	if not Configuracoes.no_celular():
		_alternador("Sincronização vertical (VSync)", "vsync")
	_seletor("Limite de FPS", "limite_de_fps", LIMITES.map(func(n: int) -> String: return "Sem limite" if n == 0 else str(n)), LIMITES)
	_seletor("Mostrar FPS", "mostrar_fps", ["Não", "Só o número", "Detalhado"], [0, 1, 2])
	_montar_explicacao()
	Configuracoes.alterado.connect(atualizar)
	atualizar()
	explicar("estilo")


## Só no computador: no celular a janela é a tela.
func _opcoes_da_janela() -> void:
	_seletor("Modo de tela", "modo_de_tela", ["Janela", "Sem borda", "Cheia"], [0, 1, 2])
	var tamanhos := RESOLUCOES.filter(func(r: String) -> bool: return _cabe(r))
	if Configuracoes.resolucao != "" and not Configuracoes.resolucao in tamanhos:
		tamanhos.append(Configuracoes.resolucao)
	_seletor("Resolução da janela", "resolucao", ["Automática"] + tamanhos.map(func(r: String) -> String: return r.replace("x", " × ")), [""] + tamanhos)
	var telas := maxi(DisplayServer.get_screen_count(), 1)
	_seletor("Monitor", "monitor", ["Automático"] + range(telas).map(func(i: int) -> String: return "Monitor %d" % (i + 1)), [-1] + range(telas))


# --- Montagem ------------------------------------------------------------------------------------
func _grupo(texto: String) -> void:
	_caixa.add_child(TemaDaInterface.rotulo_pixo(texto, 28, Constantes.COR_PRETO, 0))


func _montar_estilos() -> void:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 14)
	_caixa.add_child(fila)
	for e in 3:
		var b := Button.new()
		b.name = "Estilo%d" % e
		b.toggle_mode = true
		b.custom_minimum_size = MiniaturaDeEstilo.TAMANHO + Vector2(16, 44)
		for estado: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			b.add_theme_stylebox_override(estado, StyleBoxEmpty.new())
		var moldura := Panel.new()
		moldura.name = "Moldura"
		moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
		moldura.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		b.add_child(moldura)
		var mini := MiniaturaDeEstilo.criar(e)
		mini.position = Vector2(8, 8)
		b.add_child(mini)
		var nome := TemaDaInterface.rotulo_pixo(EstiloVisual.NOMES[e], 24, Constantes.COR_PAPEL, 8)
		nome.name = "Nome"
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nome.position = Vector2(8, 144)
		nome.size.x = MiniaturaDeEstilo.TAMANHO.x
		b.add_child(nome)
		b.pressed.connect(_mudar.bind("estilo", e))
		for sinal: Signal in [b.focus_entered, b.focus_exited, b.mouse_entered, b.mouse_exited]:
			sinal.connect(_pintar_cartoes)
		_ouvir(b, "estilo")
		fila.add_child(b)
		_cartoes.append(b)


func _pintar_cartoes() -> void:
	for e in _cartoes.size():
		var b := _cartoes[e]
		var em_uso: bool = Configuracoes.estilo == e
		b.set_pressed_no_signal(em_uso)
		var caixa := StyleBoxFlat.new()
		caixa.bg_color = Constantes.COR_TINTA
		caixa.set_border_width_all(6 if em_uso else (4 if b.has_focus() or b.is_hovered() else 2))
		caixa.border_color = Constantes.COR_VERDE_ACIDO if em_uso else (Constantes.COR_CIANO if b.has_focus() or b.is_hovered() else Constantes.COR_CONCRETO_ESCURO)
		(b.get_node("Moldura") as Panel).add_theme_stylebox_override("panel", caixa)
		(b.get_node("Nome") as Label).add_theme_color_override("font_color", Constantes.COR_VERDE_ACIDO if em_uso else Constantes.COR_PAPEL)


func _montar_explicacao() -> void:
	var folha := PanelContainer.new()
	folha.name = "Explicacao"
	folha.add_theme_stylebox_override("panel", TemaDaInterface.papel_colado())
	add_child(folha)
	var linhas := VBoxContainer.new()
	linhas.add_theme_constant_override("separation", 0)
	folha.add_child(linhas)
	_explicacao = TemaDaInterface.rotulo("", 17, Constantes.COR_PRETO, false, 0)
	_explicacao.name = "Texto"
	_explicacao.clip_text = true
	linhas.add_child(_explicacao)
	_peso = TemaDaInterface.rotulo("", 15, Color("7a1206"), true, 0)
	_peso.name = "Peso"
	linhas.add_child(_peso)


func explicar(opcao: String) -> void:
	var e: Array = EXPLICACOES[opcao]
	_explicacao.text = e[0]
	_peso.text = "DESEMPENHO: " + String(e[1])


func _ouvir(controle: Control, opcao: String) -> void:
	controle.focus_entered.connect(explicar.bind(opcao))
	controle.mouse_entered.connect(explicar.bind(opcao))


func _linha(texto: String, opcao: String, controle: Control) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 16)
	var rotulo := TemaDaInterface.rotulo(texto, 19, Constantes.COR_PRETO, false, 0)
	rotulo.custom_minimum_size = Vector2(430, 0)
	linha.add_child(rotulo)
	linha.add_child(controle)
	_ouvir(controle, opcao)
	controles[opcao] = controle
	_caixa.add_child(linha)
	return linha


func _seletor(texto: String, opcao: String, nomes: Array, valores: Array) -> void:
	var s := OptionButton.new()
	for i in nomes.size():
		s.add_item(nomes[i])
		s.set_item_metadata(i, valores[i])
	s.custom_minimum_size = Vector2(240, 40)
	s.item_selected.connect(func(i: int) -> void: _mudar(opcao, s.get_item_metadata(i)))
	_linha(texto, opcao, s)


func _alternador(texto: String, opcao: String) -> void:
	var b := CheckButton.new()
	b.toggled.connect(func(ligado: bool) -> void: _mudar(opcao, ligado))
	_linha(texto, opcao, b)


func _deslizante(texto: String, opcao: String, minimo: float, maximo: float, passo: float, unidade: String) -> void:
	var d := HSlider.new()
	d.min_value = minimo
	d.max_value = maximo
	d.step = passo
	d.custom_minimum_size = Vector2(320, 28)
	d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d.set_meta("unidade", unidade)
	d.value_changed.connect(func(v: float) -> void: _mudar(opcao, int(v) if unidade == "p" else v))
	var linha := _linha(texto, opcao, d)
	var valor := TemaDaInterface.rotulo("", 18, Constantes.COR_PRETO, true, 0)
	valor.custom_minimum_size = Vector2(80, 0)
	linha.add_child(valor)
	d.set_meta("valor", valor)


static func _cabe(resolucao: String) -> bool:
	if DisplayServer.get_name() == "headless":
		return true
	var tela := DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
	return int(resolucao.get_slice("x", 0)) <= tela.x and int(resolucao.get_slice("x", 1)) <= tela.y


## Põe em cada controle o valor que está valendo (uma predefinição muda vários de uma vez).
func atualizar() -> void:
	for opcao: String in controles:
		var controle: Control = controles[opcao]
		var valor = Configuracoes.get(opcao)
		if controle is OptionButton:
			var s := controle as OptionButton
			for i in s.item_count:
				if s.get_item_metadata(i) == valor:
					s.select(i)
		elif controle is CheckButton:
			(controle as CheckButton).set_pressed_no_signal(valor)
			(controle as CheckButton).text = "Ligado" if valor else "Desligado"
		elif controle is HSlider:
			(controle as HSlider).set_value_no_signal(valor)
			var rotulo: Label = controle.get_meta("valor")
			match String(controle.get_meta("unidade")):
				"%": rotulo.text = "%d%%" % roundi(float(valor) * 100.0)
				"p": rotulo.text = "%d%%" % int(valor)
				_: rotulo.text = "%d°" % roundi(valor)
	(controles["intensidade_retro"] as HSlider).editable = Configuracoes.estilo == EstiloVisual.LOFI
	if controles.has("resolucao"):
		(controles["resolucao"] as OptionButton).disabled = Configuracoes.modo_de_tela != 0
	_pintar_cartoes()


# --- Mudar ----------------------------------------------------------------------------------------
func _mudar(opcao: String, valor) -> void:
	if Configuracoes.get(opcao) == valor:
		atualizar()
		return
	if not controles.get(opcao) is HSlider:
		Audio.tocar("clique", -6.0)
	if opcao in ["modo_de_tela", "resolucao", "monitor"]:
		_antes = {"modo_de_tela": Configuracoes.modo_de_tela, "resolucao": Configuracoes.resolucao, "monitor": Configuracoes.monitor}
		Configuracoes.definir(opcao, valor)
		_perguntar()
		return
	Configuracoes.definir(opcao, valor)


## "FICOU BOM?": sem resposta em 10 s, volta ao que era (a imagem pode ter sumido).
func _perguntar() -> void:
	_pergunta = Control.new()
	_pergunta.name = "FicouBom"
	_pergunta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pergunta.mouse_filter = Control.MOUSE_FILTER_STOP
	_pergunta.process_mode = Node.PROCESS_MODE_ALWAYS
	var fundo := TemaDaInterface.fundo_escuro(0.7)
	_pergunta.add_child(fundo)
	var folha := TemaDaInterface.folha_colada()
	folha.set_anchors_preset(Control.PRESET_CENTER)
	TemaDaInterface.posicionar_no_centro(folha, Vector2(-270, -120), Vector2(540, 240))
	folha.rotation = deg_to_rad(-1.2)
	_pergunta.add_child(folha)
	var coluna := VBoxContainer.new()
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 14)
	folha.add_child(coluna)
	var titulo := TemaDaInterface.rotulo_pixo("FICOU BOM?", 50, Constantes.COR_PRETO, 0)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(titulo)
	_conta = TemaDaInterface.rotulo("", 19, Constantes.COR_PRETO, false, 0)
	_conta.name = "Conta"
	_conta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(_conta)
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 20)
	coluna.add_child(fila)
	var ficou := TemaDaInterface.botao_principal("FICOU", responder.bind(true), 24)
	ficou.name = "Ficou"
	var voltar := TemaDaInterface.botao("VOLTAR", responder.bind(false), 22)
	voltar.name = "Voltar"
	fila.add_child(ficou)
	fila.add_child(voltar)
	# Fora das abas: cobre o menu inteiro e prende o foco nos dois botões.
	_menu().add_child(_pergunta)
	for par: Array in [[ficou, voltar], [voltar, ficou]]:
		for lado: String in ["left", "right", "top", "bottom"]:
			(par[0] as Control).set("focus_neighbor_" + lado, (par[0] as Control).get_path_to(par[1]))
		(par[0] as Control).focus_next = (par[0] as Control).get_path_to(par[1])
		(par[0] as Control).focus_previous = (par[0] as Control).get_path_to(par[1])
	ficou.grab_focus()
	_resta = SEGUNDOS_PARA_CONFIRMAR


func _menu() -> Control:
	var no: Node = self
	while no and not no is MenuDeConfiguracoes:
		no = no.get_parent()
	return (no if no else self) as Control


func perguntando() -> bool:
	return _pergunta != null and is_instance_valid(_pergunta)


func responder(ficou: bool) -> void:
	if not perguntando():
		return
	_pergunta.queue_free()
	_pergunta = null
	if not ficou:
		for opcao: String in _antes:
			Configuracoes.set(opcao, _antes[opcao])
		Configuracoes.definir("modo_de_tela", _antes["modo_de_tela"])
	Audio.tocar("clique", -6.0)
	(controles["modo_de_tela"] as Control).grab_focus()


func _process(delta: float) -> void:
	if not perguntando():
		return
	_resta -= delta / maxf(Engine.time_scale, 0.001)
	_conta.text = "Sem resposta, volta como era em %d s." % maxi(ceili(_resta), 0)
	if _resta <= 0.0:
		responder(false)


## A aba saiu da tela com a pergunta aberta: sem resposta, volta.
func _exit_tree() -> void:
	if perguntando():
		_pergunta = null
		for opcao: String in _antes:
			Configuracoes.set(opcao, _antes[opcao])
		Configuracoes.definir("modo_de_tela", _antes["modo_de_tela"])


func detectar() -> void:
	if _detectar.disabled:
		return
	_detectar.disabled = true
	_peso.text = "MEDINDO ESTE COMPUTADOR..."
	var medidor := MedidorDeVideo.new()
	add_child(medidor)
	medidor.terminou.connect(func(p: int) -> void:
		_detectar.disabled = false
		_detectar.grab_focus()
		Audio.tocar("compra", -6.0)
		_explicacao.text = "Pronto: %s segura 60 FPS neste computador, no estilo %s." % [["Baixa", "Média", "Alta", "Ultra"][p], EstiloVisual.NOMES[Configuracoes.estilo]]
		if float(medidor.medidas[-1][1]) >= MedidorDeVideo.LIMITE_EM_MS:
			_explicacao.text = "Este computador fica abaixo de 60 FPS no estilo %s: ficou Baixa, com a escala do 3D em 75%%." % EstiloVisual.NOMES[Configuracoes.estilo]
		_peso.text = "Mudou de estilo? Vale medir de novo.")
	medidor.medir()
