class_name BilheteDasFitas
extends PanelContainer
## Papel colado com as próximas fitas: nome, como se consegue e quanto falta. Fica na pausa e na estante.


static func criar(quantas: int, largura: float) -> BilheteDasFitas:
	var b := BilheteDasFitas.new()
	b.name = "BilheteDasFitas"
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_stylebox_override("panel", TemaDaInterface.papel_colado(Color("f3e7b8")))
	b.custom_minimum_size.x = largura
	var lista := CaminhoDasFitas.proximas(quantas)
	b.visible = not lista.is_empty()
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 1)
	b.add_child(coluna)
	coluna.add_child(TemaDaInterface.rotulo_marcador("próxima fita" if lista.size() == 1 else "próximas fitas", 15, Constantes.COR_VERMELHO.darkened(0.2), 0))
	for m in lista:
		var linha := HBoxContainer.new()
		coluna.add_child(linha)
		var nome := TemaDaInterface.rotulo(String(m.get("nome")).to_upper(), 17, Constantes.COR_PRETO, true, 0)
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_child(nome)
		linha.add_child(TemaDaInterface.rotulo(CaminhoDasFitas.contagem(m), 15, Constantes.COR_PRETO, true, 0))
		var como := TemaDaInterface.rotulo(CaminhoDasFitas.como(m), 14, Constantes.COR_TINTA, false, 0)
		como.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		como.custom_minimum_size.x = largura - 30.0
		coluna.add_child(como)
	return b
