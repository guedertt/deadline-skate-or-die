class_name InterfaceDoMapa
extends CanvasLayer
## O pouco que fica na tela do mapa: skatista, nível e latinhas pequenos no topo, o balão da conversa em
## cima de quem fala, a tecla da vez embaixo e, nas primeiras visitas, os comandos.

signal entrar_pedido

const VISITAS_COM_DICA := 3

var botao_entrar: Button
var _raiz: Control
var _nivel: PanelContainer
var _latinhas: Label
var _douradas: Label
var _linha_douradas: HBoxContainer
var _dicas: Control
var _com_dicas := false
var _linha_entrar: HBoxContainer
var _linha_falar: HBoxContainer
var _balao: Control
var _nome_do_balao: Label
var _texto_do_balao: Label
var _pular: Control
var _nomes: Array = []


func _ready() -> void:
	layer = 2
	_raiz = Control.new()
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.theme = TemaDaInterface.tema()
	add_child(_raiz)
	_montar_topo()
	_montar_comandos()
	_montar_balao()
	atualizar()


func _texto_do_nivel() -> String:
	var dados := BancoDeDados.personagem(StringName(Corrida.personagem_id))
	var texto := "%s · NÍVEL %d" % [(dados.nome if dados else "?").to_upper(), Corrida.nivel]
	return texto if Corrida.ciclo == 0 else texto + " · CICLO %d" % (Corrida.ciclo + 1)


func _montar_topo() -> void:
	var linha := HBoxContainer.new()
	linha.position = Vector2(26, 20)
	linha.add_theme_constant_override("separation", 12)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(linha)
	_nivel = TemaDaInterface.fita(_texto_do_nivel(), 15)
	linha.add_child(_nivel)
	linha.add_child(TemaDaInterface.icone_latinha(24))
	_latinhas = TemaDaInterface.rotulo_xerox("0", 22, Constantes.COR_PAPEL, 3)
	linha.add_child(_latinhas)
	_linha_douradas = HBoxContainer.new()
	_linha_douradas.add_theme_constant_override("separation", 4)
	var lata := TemaDaInterface.icone_latinha(24)
	lata.modulate = Color(1.7, 1.15, 0.2)
	_linha_douradas.add_child(lata)
	_douradas = TemaDaInterface.rotulo_xerox("", 20, Color(1.0, 0.82, 0.3), 3)
	_linha_douradas.add_child(_douradas)
	linha.add_child(_linha_douradas)


func _montar_comandos() -> void:
	_dicas = TemaDaInterface.linha_de_comandos([[["mover_frente", "mover_esquerda", "mover_tras", "mover_direita"], "ANDAR"], ["pular", "OLLIE"],
		["ver_mapa", "VER TUDO (SEGURE)"], ["pausar", "MENU"]], 24.0, 14)
	_dicas.position = Vector2(26, 676)
	_raiz.add_child(_dicas)
	_com_dicas = Salvamento.contar_dica("mapa_da_cidade") <= VISITAS_COM_DICA
	if Configuracoes.no_celular():
		_com_dicas = false  # os botões já estão na tela
	_dicas.visible = _com_dicas
	_linha_entrar = _comando_da_vez("entrar_na_fase")
	botao_entrar = TemaDaInterface.botao_principal("ENTRAR", entrar_pedido.emit, 34 if Configuracoes.no_celular() else 24)
	botao_entrar.focus_mode = Control.FOCUS_NONE
	_linha_entrar.add_child(botao_entrar)
	_linha_falar = _comando_da_vez("interagir")
	_linha_falar.modulate.a = 0.0 if Configuracoes.no_celular() else 1.0
	_linha_falar.add_child(TemaDaInterface.rotulo("FALAR", 22, Constantes.COR_PAPEL, true, 7))
	_pular = TemaDaInterface.linha_de_comandos([["ui_accept", "PULAR"]], 60.0 if Configuracoes.no_celular() else 26.0, 16)
	_pular.position = Vector2(1130, 670)
	if Configuracoes.no_celular():
		_pular.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 40)
	_pular.visible = false
	_raiz.add_child(_pular)


func _comando_da_vez(acao: String) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 10)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.position = Vector2(340, 612)
	linha.size = Vector2(600, 60)
	if Configuracoes.no_celular():
		# O polegar direito alcança; FALAR é um botão da camada de toque.
		linha.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		TemaDaInterface.posicionar_no_centro(linha, Vector2(-660, -210), Vector2(300, 90))
	else:
		linha.add_child(TemaDaInterface.tecla(acao, 40))
	linha.visible = false
	_raiz.add_child(linha)
	return linha


func _montar_balao() -> void:
	_balao = Control.new()
	_balao.size = Vector2(330, 116)
	_balao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_balao.visible = false
	_raiz.add_child(_balao)
	var papel := Panel.new()
	papel.size = _balao.size
	papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	papel.add_theme_stylebox_override("panel", Sucata3D.estilo(Sucata3D.Peca.PAPELAO, "normal", 5))
	_balao.add_child(papel)
	_texto_do_balao = TemaDaInterface.rotulo_marcador("", 19, Constantes.COR_PRETO, 0)
	_texto_do_balao.autowrap_mode = TextServer.AUTOWRAP_WORD
	_texto_do_balao.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto_do_balao.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto_do_balao.position = Vector2(24, 24)
	_texto_do_balao.size = Vector2(282, 72)
	_balao.add_child(_texto_do_balao)
	var fita := TemaDaInterface.fita_dymo("NOME", Color(0.75, 0.16, 0.14), 17, -3.0)
	fita.position = Vector2(14, -12)
	_balao.add_child(fita)
	_nome_do_balao = fita.find_children("*", "Label", true, false)[0]
	if not Configuracoes.no_celular():
		var tecla := TemaDaInterface.tecla("interagir", 26)
		tecla.position = Vector2(290, 88)
		_balao.add_child(tecla)


# --- Estado ------------------------------------------------------------------------------------------------
func atualizar() -> void:
	(_nivel.get_node("Texto") as Label).text = _texto_do_nivel()
	_latinhas.text = FuncoesAuxiliares.formatar_numero(Corrida.latinhas_coletadas)
	var achadas := Salvamento.latinhas_douradas()
	_linha_douradas.visible = achadas > 0
	_douradas.text = "%d/%d" % [achadas, Salvamento.TOTAL_DE_DOURADAS]


## Pulinho no número quando pega latinha.
func pulsar(dourada := false) -> void:
	atualizar()
	var no: Label = _douradas if dourada else _latinhas
	no.pivot_offset = no.size * 0.5
	no.scale = Vector2.ONE * (1.7 if dourada else 1.35)
	create_tween().tween_property(no, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func oferecer(entrar: String, falar: bool) -> void:
	_linha_entrar.visible = entrar != ""
	if entrar != "" and botao_entrar.text != entrar:
		botao_entrar.text = entrar
	_linha_falar.visible = falar and entrar == "" and not _balao.visible


## O que o botão de conversar diz no celular ("" = não há com quem falar).
func oferta_do_toque() -> String:
	if _balao.visible:
		return "SEGUIR"
	return "FALAR" if _linha_falar.visible else ""


## No celular o dedo aciona ENTRAR direto. Devolve se o toque era nele.
func entrar_com_o_dedo(ponto: Vector2) -> bool:
	if not botao_entrar.is_visible_in_tree() or not botao_entrar.get_global_rect().grow(BotaoDeToque.FOLGA_DO_DEDO).has_point(ponto):
		return false
	entrar_pedido.emit()
	return true


func oferecendo_entrada() -> bool:
	return _linha_entrar.visible


func falar(nome: String, texto: String) -> void:
	_balao.visible = true
	_nome_do_balao.text = nome
	_texto_do_balao.text = texto
	_balao.pivot_offset = Vector2(165, 116)
	_balao.scale = Vector2.ONE * 0.8
	create_tween().tween_property(_balao, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func calar() -> void:
	_balao.visible = false


func falando() -> bool:
	return _balao.visible


func texto_do_balao() -> String:
	return _texto_do_balao.text


## O balão acompanha a cabeça de quem fala, sem sair da tela.
func seguir(camera: Camera3D, ponto: Vector3) -> void:
	if camera.is_position_behind(ponto):
		return
	var p := camera.unproject_position(ponto) - Vector2(165, 128)
	_balao.position = p.clamp(Vector2(16, 66), _raiz.size - Vector2(346, 150))


## Cena da ponte: só a dica de pular.
func em_cena(ligada: bool) -> void:
	_pular.visible = ligada
	_dicas.visible = not ligada and _com_dicas
	_linha_entrar.visible = false
	_linha_falar.visible = false


## Nomes das ilhas na vista de cima. `lista` = [[nome, ponto no mundo, chegou?], ...].
func mostrar_nomes(camera: Camera3D, lista: Array, quanto: float) -> void:
	_dicas.modulate.a = 1.0 - quanto
	if _nomes.size() != lista.size():  # uma ilha bônus abriu com o mapa na tela
		for velho: Label in _nomes:
			velho.queue_free()
		_nomes.clear()
		for item: Array in lista:
			var r := TemaDaInterface.rotulo_pixo(item[0], 24 if item[3] == Constantes.COR_AMARELO else 18, item[3], 9)
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_raiz.add_child(r)
			_nomes.append(r)
	for i in lista.size():
		var r: Label = _nomes[i]
		r.visible = quanto > 0.6 and not camera.is_position_behind(lista[i][1])
		if r.visible:
			r.modulate.a = (quanto - 0.6) / 0.4 * (1.0 if lista[i][2] else 0.55)
			r.position = camera.unproject_position(lista[i][1]) - Vector2(r.size.x * 0.5, 0)


func esconder(sim: bool) -> void:
	visible = not sim
