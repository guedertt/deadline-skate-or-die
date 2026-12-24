class_name TelaDeCutscenes
extends Control
## Rever cutscenes (menu do Esc da loja): uma folha de zine com os capítulos que o jogador já viu, na ordem da
## história, em duas colunas. As ligações curtas ficam menores. "VER EM SEQUÊNCIA" toca todas, uma atrás da outra.

const TAMANHO_FOLHA := Vector2(900, 590)
const POR_COLUNA := 6
const LARGURA_DA_COLUNA := 396.0
const ALTURA_DA_LINHA := 52.0

var _primeiro: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = TemaDaInterface.tema()
	var folha := FolhaDeZine.folha(TAMANHO_FOLHA, 53.0, -1.2)
	add_child(folha)
	var titulo := FolhaDeZine.titulo_recortado("CUTSCENES", 54)
	titulo.position = Vector2(34, 30)
	folha.add_child(titulo)
	var risco := ColorRect.new()
	risco.color = Constantes.COR_PRETO
	risco.position = Vector2(36, 116)
	risco.size = Vector2(TAMANHO_FOLHA.x - 72, 3)
	folha.add_child(risco)
	var vistas := CatalogoDeCutscenes.vistas()
	for i in vistas.size():
		var c := CatalogoDeCutscenes.dados(vistas[i])
		var principal: bool = c["tipo"] == "principal"
		var b := FolhaDeZine.opcao(String(c["titulo"]), _rever.bind(vistas[i]), i, TemaDaInterface.TipoDeBotao.COMUM, 23 if principal else 17, LARGURA_DA_COLUNA if principal else LARGURA_DA_COLUNA - 40.0)
		b.tooltip_text = String(c["resumo"])
		b.position = Vector2(44 + (LARGURA_DA_COLUNA + 18) * (i / POR_COLUNA) + (0.0 if principal else 40.0), 134 + ALTURA_DA_LINHA * (i % POR_COLUNA))
		folha.add_child(b)
		if CatalogoDeCutscenes.versao_nova(vistas[i]):
			var selo := TemaDaInterface.fita_dymo("VERSÃO NOVA", Constantes.COR_VERMELHO, 10)
			selo.name = "Nova_" + vistas[i]
			selo.position = b.position + Vector2(b.custom_minimum_size.x - 94, 30)
			selo.rotation_degrees = -3.0
			selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			folha.add_child(selo)
		if _primeiro == null:
			_primeiro = b
	var pe := HBoxContainer.new()
	pe.position = Vector2(44, TAMANHO_FOLHA.y - 104)
	pe.add_theme_constant_override("separation", 24)
	folha.add_child(pe)
	if vistas.size() > 1:
		pe.add_child(FolhaDeZine.opcao("VER EM SEQUÊNCIA", _ver_em_sequencia, 1, TemaDaInterface.TipoDeBotao.PRINCIPAL, 22, 360.0))
	var voltar := FolhaDeZine.opcao("VOLTAR", queue_free, 2, TemaDaInterface.TipoDeBotao.COMUM, 22, 220.0)
	pe.add_child(voltar)
	if _primeiro == null:
		_primeiro = voltar
	if vistas.size() < CatalogoDeCutscenes.LISTA.size():
		var dica := TemaDaInterface.rotulo_marcador("nada ainda. joga primeiro." if vistas.is_empty() else "o resto da história ainda está na rua.", 14, Color(0, 0, 0, 0.6), 0)
		dica.position = Vector2(54, TAMANHO_FOLHA.y - 46) if not vistas.is_empty() else Vector2(54, 150)
		folha.add_child(dica)
	_focar.call_deferred(_primeiro)


func _rever(id: String) -> void:
	Cenas.tocar_cutscene(id)


func _ver_em_sequencia() -> void:
	Cenas.tocar_em_sequencia(CatalogoDeCutscenes.vistas())


func _focar(controle: Control) -> void:
	if is_instance_valid(controle) and controle.is_inside_tree() and controle.is_visible_in_tree():
		controle.grab_focus()
