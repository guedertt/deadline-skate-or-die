class_name PainelDeManobras
extends Control
## Centro do HUD: manobras e combo, só com valores do sistema real.
## - Nome da manobra executada entrando de lado (grande, na fonte de rua) com classe, dano e
##   pontos que o SistemaDeManobras informou;
## - histórico do combo (as últimas manobras, a mais nova em destaque);
## - placar do combo: pontos acumulados × multiplicador do combo (os dois fatores do
##   SistemaDeCombos) e a janela de tempo do combo;
## - ao fechar o combo, o ganho real que entrou na pontuação (Eventos.combo_pontuado), ou
##   "COMBO PERDIDO" quando ele é interrompido.

const COR_PAUSADO := Color(0.76, 0.75, 0.71)
## Largura máxima do histórico do combo (base 1280): o retrato de vida termina 150 px antes do meio.
const LARGURA_HISTORICO := 290.0
const MAXIMO_NO_HISTORICO := 3

var _manobra_caixa: VBoxContainer
var _manobra: Label
var _detalhe: Label
var _combo: VBoxContainer
var _combo_contagem: Label
var _combo_placar: Label
var _historico: HFlowContainer
var _janela: BarraSpray
var _final: VBoxContainer
var _final_titulo: Label
var _final_valor: Label
var _tempo_manobra := 0.0
var _tempo_final := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Nome da manobra (acima do combo, abaixo do skatista).
	_manobra_caixa = VBoxContainer.new()
	_manobra_caixa.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	TemaDaInterface.posicionar_no_centro(_manobra_caixa, Vector2(-420, -284), Vector2(840, 0))
	_manobra_caixa.add_theme_constant_override("separation", -4)
	_manobra_caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_manobra_caixa.modulate.a = 0.0
	add_child(_manobra_caixa)
	_manobra = TemaDaInterface.rotulo_pixo("", 46, Constantes.COR_PAPEL, 10)
	_manobra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_manobra.add_theme_color_override("font_shadow_color", Constantes.COR_PRETO)
	_manobra.add_theme_constant_override("shadow_offset_x", 5)
	_manobra.add_theme_constant_override("shadow_offset_y", 5)
	_manobra.add_theme_constant_override("shadow_outline_size", 10)
	_manobra_caixa.add_child(_manobra)
	_detalhe = TemaDaInterface.rotulo("", 19, Constantes.COR_PAPEL, false, 5)
	_detalhe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_manobra_caixa.add_child(_detalhe)

	# Combo em andamento.
	_combo = VBoxContainer.new()
	_combo.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	TemaDaInterface.posicionar_no_centro(_combo, Vector2(-330, -196), Vector2(660, 0))
	_combo.add_theme_constant_override("separation", 3)
	_combo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo.visible = false
	add_child(_combo)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 12)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo.add_child(linha)
	var fita := TemaDaInterface.fita("COMBO", 17, Constantes.COR_VERDE_ACIDO)
	fita.rotation = deg_to_rad(-4.0)
	fita.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(fita)
	_combo_contagem = TemaDaInterface.rotulo_xerox("x0", 40, Constantes.COR_VERDE_ACIDO, 4)
	linha.add_child(_combo_contagem)
	_combo_placar = TemaDaInterface.rotulo_xerox("", 26, Constantes.COR_PAPEL, 3)
	_combo_placar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(_combo_placar)
	var linha_barra := HBoxContainer.new()
	linha_barra.alignment = BoxContainer.ALIGNMENT_CENTER
	linha_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo.add_child(linha_barra)
	_janela = BarraSpray.criar(Constantes.COR_VERDE_ACIDO, Vector2(380, 9), 0, 6.0)
	_janela.escorridos = false
	linha_barra.add_child(_janela)
	# Histórico em linhas de no máximo ~300 px no meio da tela: por mais longa que seja a sequência,
	# as fitas quebram linha em vez de crescer para os lados e entrar embaixo do retrato de vida.
	_historico = HFlowContainer.new()
	_historico.alignment = FlowContainer.ALIGNMENT_CENTER
	_historico.custom_minimum_size = Vector2(LARGURA_HISTORICO, 0)
	_historico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_historico.add_theme_constant_override("h_separation", 5)
	_historico.add_theme_constant_override("v_separation", 2)
	_historico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo.add_child(_historico)

	# Resultado do combo (carimbo).
	_final = VBoxContainer.new()
	_final.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	TemaDaInterface.posicionar_no_centro(_final, Vector2(-330, -178), Vector2(660, 0))
	_final.add_theme_constant_override("separation", -6)
	_final.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_final.modulate.a = 0.0
	add_child(_final)
	_final_titulo = TemaDaInterface.rotulo_pixo("", 22, Constantes.COR_PAPEL, 6)
	_final_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_final.add_child(_final_titulo)
	_final_valor = TemaDaInterface.rotulo_xerox("", 44, Constantes.COR_VERDE_ACIDO, 5)
	_final_valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_final.add_child(_final_valor)

	Eventos.manobra_iniciada.connect(_ao_iniciar_manobra)
	Eventos.manobra_executada.connect(_ao_executar_manobra)
	Eventos.manobra_falhou.connect(_ao_falhar)
	Eventos.combo_atualizado.connect(_ao_atualizar_combo)
	Eventos.combo_tempo.connect(_ao_tempo_combo)
	Eventos.combo_finalizado.connect(_ao_finalizar_combo)
	Eventos.combo_pontuado.connect(_ao_pontuar_combo)
	Eventos.combo_especial.connect(_ao_combo_especial)


func _process(delta: float) -> void:
	if _tempo_manobra > 0.0:
		_tempo_manobra -= delta
		_manobra_caixa.modulate.a = clampf(_tempo_manobra / 0.35, 0.0, 1.0)
	if _tempo_final > 0.0:
		_tempo_final -= delta
		_final.modulate.a = clampf(_tempo_final / 0.4, 0.0, 1.0)


static func numero_com_virgula(valor: float, casas := 1) -> String:
	return (("%." + str(casas) + "f") % valor).replace(".", ",")


## Mostra um nome com animação de entrada (vem da esquerda, grande, e assenta girado).
func mostrar(texto: String, detalhe: String, cor: Color, duracao := 1.3, escala := 1.0) -> void:
	_manobra.text = texto.to_upper()
	_manobra.add_theme_color_override("font_color", cor)
	_manobra.visible = texto != ""
	_detalhe.text = detalhe
	_tempo_manobra = duracao
	_manobra_caixa.modulate.a = 1.0
	_manobra.pivot_offset = Vector2(420, 28)
	_manobra.scale = Vector2.ONE * 1.5 * escala
	_manobra.rotation = deg_to_rad(-7.0)
	_manobra.position.x = -60.0
	var tween := _manobra.create_tween().set_parallel()
	tween.tween_property(_manobra, "scale", Vector2.ONE * escala, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_manobra, "rotation", deg_to_rad(-2.0), 0.2)
	tween.tween_property(_manobra, "position:x", 0.0, 0.16).set_ease(Tween.EASE_OUT)


func _ao_iniciar_manobra(manobra: DadosDaManobra) -> void:
	if manobra.tipo == DadosDaManobra.Tipo.AEREA:
		mostrar(manobra.nome + "...", FuncoesAuxiliares.nome_da_classe(manobra.classe),
			FuncoesAuxiliares.cor_da_classe(manobra.classe).darkened(0.2), 0.6, 0.85)


func _ao_executar_manobra(manobra: DadosDaManobra, dano: float, pontos: int, critico: bool) -> void:
	var detalhe := "%s  ·  %d DE DANO  ·  +%s" % [FuncoesAuxiliares.nome_da_classe(manobra.classe).to_upper(), int(dano),
		FuncoesAuxiliares.formatar_numero(pontos)]
	if critico:
		detalhe = "CRÍTICO!  " + detalhe
	mostrar(manobra.nome, detalhe, Constantes.COR_PAPEL if not critico else Constantes.COR_VERDE_ACIDO, 1.3,
		1.0 + manobra.classe * 0.06)


func _ao_falhar(motivo: String) -> void:
	var queda := motivo.begins_with("Aterrissou") or motivo.begins_with("Perdeu")
	mostrar("QUEDA!" if queda else "", motivo, Constantes.COR_VERMELHO, 1.4)


func _ao_combo_especial(combo: DadosDoComboEspecial) -> void:
	mostrar(combo.nome, combo.descricao, Constantes.COR_VERDE_ACIDO, 1.8, 1.3)


func _ao_atualizar_combo(contagem: int, multiplicador: float, nomes: PackedStringArray, pontos: int) -> void:
	_combo.visible = contagem >= 1
	_final.modulate.a = 0.0
	_tempo_final = 0.0
	_combo_contagem.text = "x%d" % contagem
	_combo_placar.text = "%s × %s" % [FuncoesAuxiliares.formatar_numero(pontos), numero_com_virgula(multiplicador, 2)]
	_combo_contagem.pivot_offset = _combo_contagem.size * 0.5
	_combo_contagem.scale = Vector2.ONE * 1.35
	_combo_contagem.rotation = deg_to_rad(randf_range(-6.0, 6.0))
	_combo_contagem.create_tween().tween_property(_combo_contagem, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)
	for filho in _historico.get_children():
		filho.queue_free()
	var ultimos := nomes.slice(maxi(0, nomes.size() - MAXIMO_NO_HISTORICO))
	for i in ultimos.size():
		var novo := i == ultimos.size() - 1
		var etiqueta := TemaDaInterface.fita(ultimos[i], 13 if not novo else 15,
			Constantes.COR_PAPEL if novo else Constantes.COR_CONCRETO_CLARO.darkened(0.15 * (ultimos.size() - 1 - i)), Constantes.COR_PRETO,
			-0.12 if i % 2 == 0 else 0.1)
		# O "+" vai grudado na fita seguinte, para nunca sobrar sozinho no fim de uma linha.
		var peca := HBoxContainer.new()
		peca.add_theme_constant_override("separation", 3)
		peca.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if i > 0:
			peca.add_child(TemaDaInterface.rotulo_pixo("+", 16, Constantes.COR_VERDE_ACIDO, 5))
		peca.add_child(etiqueta)
		_historico.add_child(peca)


func _ao_tempo_combo(restante: float, total: float, pausado: bool) -> void:
	_janela.definir(restante, maxf(total, 0.01))
	_janela.cor = COR_PAUSADO if pausado else Constantes.COR_VERDE_ACIDO


func _ao_finalizar_combo(contagem: int, _pontos: int, interrompido: bool) -> void:
	_combo.visible = false
	if interrompido and contagem >= 2:
		_carimbar("COMBO x%d" % contagem, "PERDIDO", Constantes.COR_VERMELHO)


## Ganho real do combo fechado (já com o Multiplicador de Rua), vindo do SistemaDePontuacao.
func _ao_pontuar_combo(contagem: int, ganho: int) -> void:
	if contagem >= 2:
		_carimbar("COMBO x%d" % contagem, "+%s" % FuncoesAuxiliares.formatar_numero(ganho), Constantes.COR_VERDE_ACIDO)


func _carimbar(titulo: String, valor: String, cor: Color) -> void:
	_final_titulo.text = titulo
	_final_valor.text = valor
	_final_valor.add_theme_color_override("font_color", cor)
	_final.modulate.a = 1.0
	_tempo_final = 1.8
	_final_valor.pivot_offset = _final_valor.size * 0.5
	_final_valor.scale = Vector2.ONE * 2.0
	_final_valor.rotation = deg_to_rad(-8.0)
	var tween := _final_valor.create_tween().set_parallel()
	tween.tween_property(_final_valor, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_final_valor, "rotation", deg_to_rad(-3.0), 0.18)
