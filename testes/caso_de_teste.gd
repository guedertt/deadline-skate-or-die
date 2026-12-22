class_name CasoDeTeste
extends RefCounted
## Base das suítes de teste. Cada método cujo nome começa com "teste_" é executado pelo
## executor (testes/executar_testes.gd). As verificações registram falhas sem interromper.

var falhas: PackedStringArray = []
var verificacoes := 0
## Raiz da árvore de cenas (para testes que precisam instanciar nós).
var raiz: Node
var _teste_atual := ""


func preparar(nome_teste: String, nova_raiz: Node) -> void:
	_teste_atual = nome_teste
	raiz = nova_raiz


func verificar(condicao: bool, mensagem: String) -> void:
	verificacoes += 1
	if not condicao:
		falhas.append("%s: %s" % [_teste_atual, mensagem])


func verificar_igual(obtido, esperado, mensagem: String) -> void:
	verificacoes += 1
	if typeof(obtido) != typeof(esperado) and not (typeof(obtido) in [TYPE_INT, TYPE_FLOAT] and typeof(esperado) in [TYPE_INT, TYPE_FLOAT]):
		falhas.append("%s: %s (tipos diferentes: obtido %s, esperado %s)" % [_teste_atual, mensagem, obtido, esperado])
	elif obtido != esperado:
		falhas.append("%s: %s (obtido %s, esperado %s)" % [_teste_atual, mensagem, obtido, esperado])


func verificar_proximo(obtido: float, esperado: float, tolerancia: float, mensagem: String) -> void:
	verificacoes += 1
	if absf(obtido - esperado) > tolerancia:
		falhas.append("%s: %s (obtido %.3f, esperado %.3f ± %.3f)" % [_teste_atual, mensagem, obtido, esperado, tolerancia])


func verificar_vazio(lista: PackedStringArray, mensagem: String) -> void:
	verificacoes += 1
	if not lista.is_empty():
		falhas.append("%s: %s:\n      - %s" % [_teste_atual, mensagem, "\n      - ".join(lista)])
