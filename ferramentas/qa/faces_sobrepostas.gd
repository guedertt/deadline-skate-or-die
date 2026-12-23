extends SceneTree
## Caça às paredes que piscam: monta cada pista e lista as faces no mesmo plano, viradas para o mesmo lado, que se
## cruzam (duas superfícies disputando o mesmo pixel), com a posição e a função do construtor que criou cada uma.
## Não precisa de tela. Uso (na raiz do projeto):
##   SO=pizzaria,usina DETALHE=20 "$GODOT" --headless --path . -s ferramentas/qa/faces_sobrepostas.gd
## SO aceita ids de fase e de pista bônus. Vazio = as 11 pistas. SO=cutscenes confere os cenários e os objetos das cutscenes.

var _comecou := false


func _process(_delta: float) -> bool:
	if not _comecou:
		_comecou = true
		_rodar()
	return false


func _rodar() -> void:
	await process_frame
	root.get_node("Salvamento").gravacao_ativa = false
	var so := OS.get_environment("SO").split(",", false)
	var detalhe := int(OS.get_environment("DETALHE")) if OS.get_environment("DETALHE") != "" else 12
	var regua = load("res://testes/faces_sobrepostas.gd")
	var total := 0
	if so.has("cutscenes"):
		for par: Array in regua.lugares_de_cutscene():
			regua.rastrear(true)
			var no: Node3D = (par[1] as Callable).call()
			root.add_child(no)
			await process_frame
			total += _contar(par[0], regua.procurar(no), detalhe)
			regua.rastrear(false)
			no.free()
	for lugar: Array in regua.pistas():
		if not so.is_empty() and not so.has(lugar[0]):
			continue
		regua.rastrear(true)
		var pista = regua.montar(lugar, root)
		await process_frame
		var achadas: Array = regua.procurar(pista)
		regua.rastrear(false)
		total += _contar(lugar[0], achadas, detalhe)
		pista.free()
	print("TOTAL: %d" % total)
	quit(0 if total == 0 else 1)


func _contar(nome: String, achadas: Array, detalhe: int) -> int:
	var por_origem := {}
	for a: Dictionary in achadas:
		var chave := "%s  ×  %s" % [a["origem_a"], a["origem_b"]]
		if not por_origem.has(chave):
			por_origem[chave] = [0, 0.0, a["ponto"], a["normal"]]
		por_origem[chave][0] += 1
		por_origem[chave][1] += a["area"]
	print("%s: %d faces sobrepostas" % [nome, achadas.size()])
	var chaves := por_origem.keys()
	chaves.sort_custom(func(x: String, y: String) -> bool: return por_origem[x][1] > por_origem[y][1])
	for c: String in chaves.slice(0, detalhe):
		var o: Array = por_origem[c]
		print("   %4d faces %8.1f m²  em %s normal %s  %s" % [o[0], o[1], (o[2] as Vector3).snappedf(0.01), (o[3] as Vector3).snappedf(0.01), c])
	return achadas.size()
