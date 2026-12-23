extends SceneTree
## Vazio de cenário: de cada fase, a vista de cima (verde perto de um objeto do tema, vermelho vazio) antes e depois das
## peças da 6.2, e a porcentagem de casas vazias. Não precisa de tela. Uso (na raiz do projeto):
##   SO=pizzaria,usina "$GODOT" --headless --path . -s ferramentas/qa/vazio_de_cenario.gd
## Grava documentacao/mapas_de_vazios/cenario_<fase>_<antes|depois>.png e junta os números em cenario.json.

const PASTA := "res://documentacao/mapas_de_vazios/"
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
	var regua = load("res://testes/vazio_de_cenario.gd")
	var vazios = load("res://testes/mapa_de_vazios.gd")
	var ficheiro := PASTA + "cenario.json"
	var numeros = JSON.parse_string(FileAccess.get_file_as_string(ficheiro)) if FileAccess.file_exists(ficheiro) else {}
	for fase in load("res://scripts/utilidades/banco_de_dados.gd").fases():
		var id := String(fase.id)
		if not so.is_empty() and not so.has(id):
			continue
		root.get_node("Corrida").nova_corrida("bode")
		root.get_node("Corrida").indice_fase = fase.indice
		var pista = load(fase.cena_pista).instantiate()
		root.add_child(pista)
		pista.assar_navegacao()
		await physics_frame
		await physics_frame
		var chao = vazios.medir(pista)
		for quando: String in ["antes", "depois"]:
			var v = regua.medir(pista, quando == "antes", chao)
			v.desenhar().save_png(PASTA + "cenario_%s_%s.png" % [id, quando])
			numeros["%s_%s" % [id, quando]] = {"casas": v.casas.size(), "vazias": v.vazias(), "objetos": v.objetos.size()}
			print("%s %s: %d casas, %d vazias (%.1f%%), %d objetos" % [id, quando, v.casas.size(), v.vazias(), v.fracao() * 100.0, v.objetos.size()])
		print("   manobra: %d celulas, %d vazias, media %.2f s" % [chao.celulas(), chao.vazias(), chao.tempo_medio()])
		for casa in chao.tempos:
			if chao.tempos[casa] > 3.0:
				print("   sem manobra perto: ", casa)
		pista.free()
	var arquivo := FileAccess.open(ficheiro, FileAccess.WRITE)
	arquivo.store_string(JSON.stringify(numeros, "\t"))
	arquivo.close()
	quit()
