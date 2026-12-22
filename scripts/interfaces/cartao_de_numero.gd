class_name CartaoDeNumero
extends Control
## Papel colado com fita: ícone pixel, número grande e o nome embaixo. É o mesmo no fim de jogo e na fase
## concluída. O valor final fica na meta "valor_final" (o fim de jogo conta até ele).


static func criar(icone: String, titulo: String, valor: String, destaque := false, tamanho := Vector2(268, 96), corpo := 42) -> CartaoDeNumero:
	var cartao := CartaoDeNumero.new()
	cartao.size = tamanho
	cartao.custom_minimum_size = tamanho
	cartao.pivot_offset = tamanho * 0.5
	cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cartao.set_meta("valor_final", valor)
	var papel := PanelContainer.new()
	papel.size = tamanho
	papel.custom_minimum_size = tamanho
	papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	papel.add_theme_stylebox_override("panel", TemaDaInterface.papel_colado(Constantes.COR_VERDE_ACIDO if destaque else Constantes.COR_PAPEL))
	cartao.add_child(papel)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	papel.add_child(linha)
	var figura := TemaDaInterface.icone_pixel(icone, tamanho.y * 0.5)
	figura.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(figura)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", -8)
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_child(coluna)
	var numero := TemaDaInterface.rotulo(valor, corpo, Constantes.COR_PRETO, true, 0)
	numero.name = "Valor"
	coluna.add_child(numero)
	coluna.add_child(TemaDaInterface.rotulo_pixo(titulo, 14, Constantes.COR_CONCRETO_ESCURO, 0))
	cartao.add_child(TemaDaInterface.pedaco_de_fita(Vector2(tamanho.x * 0.5 - 30, -8), -4.0))
	return cartao
