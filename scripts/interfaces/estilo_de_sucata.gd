class_name EstiloDeSucata
extends StyleBox
## StyleBox que desenha uma peça da Sucata3D do tamanho exato do controle (a peça é montada nesse
## tamanho, não esticada). As margens do texto são as normais de um StyleBox.
##
## Com `dono` (um Button vestido por TemaDaInterface.vestir_botao ou uma placa de TemaDaInterface.pregar_letra),
## a letra e o ícone fazem parte da peça 3D: o texto continua no Button ou no Label, para foco, testes e
## busca, mas quem o desenha é a tábua.

var peca: Sucata3D.Peca = Sucata3D.Peca.TABUA
var estado := "normal"
var semente := 0
## Tinta por cima da peça (branco = nada).
var tinta := Color.WHITE
## Id do controle que usa este estilo (0 = nenhum). Id, e não referência, para não prender o controle.
var dono := 0
## Id do Label com o texto, quando o dono é uma placa e não um botão.
var rotulo := 0
var cor_da_letra := Constantes.COR_PAPEL
## O estilo de foco é desenhado por cima do normal: num botão com dono ele não desenha nada.
var so_foco := false
var _ultima: ImageTexture


func _controle() -> Control:
	return instance_from_id(dono) as Control if dono != 0 and is_instance_id_valid(dono) else null


func _label() -> Label:
	return instance_from_id(rotulo) as Label if rotulo != 0 and is_instance_id_valid(rotulo) else null


## Tábua sem letra leva conteúdo solto por cima (papel, etiquetas): essa fica reta.
func _inclinada() -> bool:
	var b := _controle() as Button
	return _label() != null or (b != null and b.text != "")


func letra(area: Vector2) -> Dictionary:
	var l := _label()
	if l:
		return {"texto": l.text.to_upper() if l.uppercase else l.text, "fonte": l.get_theme_font("font"), "corpo": l.get_theme_font_size("font_size"), "cor": cor_da_letra,
			"alinhamento": l.horizontal_alignment, "area": l.get_rect()}
	var b := _controle() as Button
	if b == null or (b.text == "" and b.icon == null):
		return {}
	var dentro := Rect2(content_margin_left, content_margin_top, area.x - content_margin_left - content_margin_right, area.y - content_margin_top - content_margin_bottom)
	var d := {"texto": b.text, "fonte": b.get_theme_font("font"), "corpo": b.get_theme_font_size("font_size"), "cor": cor_da_letra, "alinhamento": b.alignment, "area": dentro}
	if b.icon:
		var lado := minf(maxf(b.get_theme_constant("icon_max_width"), 16.0), dentro.size.y + 6.0)
		var vao := float(b.get_theme_constant("h_separation")) if b.text != "" else 0.0
		var corpo_do_texto: float = (d["fonte"] as Font).get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, d["corpo"]).x
		# Ícone e texto andam juntos, no meio da tábua.
		var x := dentro.position.x if b.alignment == HORIZONTAL_ALIGNMENT_LEFT else maxf(dentro.position.x, dentro.get_center().x - (corpo_do_texto + vao + lado) * 0.5)
		d["icone"] = b.icon
		d["icone_lado"] = lado
		d["icone_x"] = x + lado * 0.5
		# Desenho branco pega a cor da letra; figura colorida (latinha) fica como é.
		d["icone_cor"] = Color.WHITE if b.icon.resource_path.contains("icones_pixel") else cor_da_letra
		d["area"] = Rect2(x + lado + vao, dentro.position.y, dentro.end.x - x - lado - vao, dentro.size.y)
		d["alinhamento"] = HORIZONTAL_ALIGNMENT_LEFT
	return d


func _semente(area: Vector2) -> int:
	# Sem semente própria (estilo do tema global), o tamanho faz as vezes dela.
	return semente if semente != 0 else int(area.x) * 31 + int(area.y)


## Tudo que muda a cara da peça parada.
func chave(area: Vector2) -> String:
	var l := letra(area)
	return "%d|%s|%d|%s|%s|%s" % [peca, area.ceil(), _semente(area), "" if l.is_empty() else "%s|%d|%s|%s|%d|%s" % [l["texto"], l["corpo"], (l["cor"] as Color).to_html(),
		Rect2i(l["area"] as Rect2), l["alinhamento"], (l["fonte"] as Font).get_instance_id()], l.get("icone", null) != null, Sucata3D.escala_da_tela()]


func montar(area: Vector2) -> Madeira3D:
	return Madeira3D.criar(peca, area, _semente(area), letra(area), _inclinada())


func foto(area: Vector2) -> Sucata3D.Foto:
	return Sucata3D.foto(self, area, "desligado" if estado == "desligado" else ("normal" if dono != 0 else estado))


func _draw(tela: RID, area: Rect2) -> void:
	if area.size.x < 4.0 or area.size.y < 4.0:
		return
	if not Madeira3D.tem_volume(peca):
		var chapada := Sucata3D.textura(peca, area.size, estado, _semente(area.size))
		RenderingServer.canvas_item_add_texture_rect(tela, area.grow(Sucata3D.FOLGA), chapada.get_rid(), false, tinta)
		return
	if so_foco and dono != 0:
		return
	var b := _controle()
	var onde := Sucata3D.lugar_da_foto(peca, area)
	var viva := Sucata3D.viva_de(b) if b else null
	if viva and estado != "desligado":
		_por_na_tela(tela, onde, viva.get_texture().get_rid(), viva.altura_da_sombra())
		return
	var f := foto(area.size)
	if f.pronta:
		_ultima = f.textura
	elif b:
		f.avisar(b)
	# Enquanto a foto nova não sai (o texto mudou), fica a anterior: nunca uma peça vazia.
	_por_na_tela(tela, onde, (_ultima if _ultima and not f.pronta else f.textura).get_rid(), 1.0 if estado != "apertado" else 0.4)


## A sombra é a própria peça em preto, mais para baixo e para a direita.
func _por_na_tela(tela: RID, onde: Rect2, textura: RID, altura: float) -> void:
	if peca != Sucata3D.Peca.MOLDURA:
		RenderingServer.canvas_item_add_texture_rect(tela, Rect2(onde.position + Vector2(3.5, 5.0) * altura, onde.size), textura, false, Color(0, 0, 0, 0.42))
	RenderingServer.canvas_item_add_texture_rect(tela, onde, textura, false, tinta)
