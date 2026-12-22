class_name EstiloDeSucata
extends StyleBox
## StyleBox que desenha uma peça da Sucata3D do tamanho exato do controle (a peça é montada nesse
## tamanho, não esticada). As margens do texto são as normais de um StyleBox.

var peca: Sucata3D.Peca = Sucata3D.Peca.TABUA
var estado := "normal"
var semente := 0
## Tinta por cima da peça (branco = nada).
var tinta := Color.WHITE


func _draw(tela: RID, area: Rect2) -> void:
	if area.size.x < 4.0 or area.size.y < 4.0:
		return
	# Sem semente própria (estilo do tema global), o tamanho faz as vezes dela.
	var s := semente if semente != 0 else int(area.size.x) * 31 + int(area.size.y)
	var textura := Sucata3D.textura(peca, area.size, estado, s)
	RenderingServer.canvas_item_add_texture_rect(tela, area.grow(Sucata3D.FOLGA), textura.get_rid(), false, tinta)
