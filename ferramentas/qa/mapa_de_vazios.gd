extends SceneTree
## Mapa de vazios: de cada fase, a vista de cima com o tempo de skate até a manobra mais próxima e o
## número de vazios (mais de 3 s). Não precisa de tela. Uso (na raiz do projeto):
##   MODO=depois SO=pizzaria,usina "$GODOT" --headless --path . -s ferramentas/qa/mapa_de_vazios.gd
## Grava documentacao/mapas_de_vazios/<fase>_<modo>.png e junta os números em numeros.json.
## Verde: até 1 s · amarelo: até 2 s · laranja: até 3 s · vermelho: vazio.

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
	var modo := OS.get_environment("MODO") if OS.get_environment("MODO") != "" else "depois"
	var so := OS.get_environment("SO").split(",", false)
	var regua = load("res://testes/mapa_de_vazios.gd")
	var banco = load("res://scripts/utilidades/banco_de_dados.gd")
	DirAccess.make_dir_recursive_absolute(PASTA)
	var ficheiro := PASTA + "numeros.json"
	var numeros = JSON.parse_string(FileAccess.get_file_as_string(ficheiro)) if FileAccess.file_exists(ficheiro) else {}
	for fase in banco.fases():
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
		var m = regua.medir(pista)
		m.desenhar(pista).save_png(PASTA + "%s_%s.png" % [id, modo])
		var tipos := {}
		for e in m.elementos:
			tipos[e[0]] = tipos.get(e[0], 0) + 1
		numeros["%s_%s" % [id, modo]] = {"celulas": m.celulas(), "vazias": m.vazias(), "lentas": m.vazias(1.5), "media": snappedf(m.tempo_medio(), 0.01), "tipos": tipos}
		print("%s: %d celulas, %d vazias (%.1f%%), %d acima de 1,5 s, media %.2f s, %s" % [id, m.celulas(), m.vazias(), m.fracao_vazia() * 100.0, m.vazias(1.5), m.tempo_medio(), tipos])
		pista.free()
	var arquivo := FileAccess.open(ficheiro, FileAccess.WRITE)
	arquivo.store_string(JSON.stringify(numeros, "\t"))
	arquivo.close()
	quit()
