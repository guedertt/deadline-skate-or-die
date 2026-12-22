class_name MenuDoMapa
extends MenuDaLoja
## Menu do Esc no mapa da cidade: a mesma página de zine da loja, com SALVAR E SAIR.

signal sair_pedido


func _cabecalho() -> String:
	return "ZINE DO MAPA · DOBRE E GUARDE NO BOLSO"


func _rodape() -> String:
	return TeclaDeSucata.com_teclas("{ui_cancel} volta pra rua")


func _montar_opcoes() -> void:
	_voltar = _opcao("VOLTAR PRA RUA", fechar, TemaDaInterface.TipoDeBotao.PRINCIPAL, 30)
	_opcao("CONFIGURAÇÕES", _abrir_configuracoes)
	_opcao("CONTROLES", _abrir_controles)
	_opcao("SALVAR E SAIR", sair_pedido.emit, TemaDaInterface.TipoDeBotao.PERIGO)
