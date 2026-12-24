extends Node
## Executor dos testes automatizados.
##
##   Godot --headless --path . res://testes/executar_testes.tscn            (tudo)
##   Godot --headless --path . res://testes/executar_testes.tscn -- --rapido (sem integração)
##   ... -- --desempenho     (só a medição com a horda; rode sozinha)
##   ... -- --cenario=_nome  (um cenário só)
## ferramentas/qa/testes.sh roda tudo dividido em processos simultâneos e soma o resultado.
##
## 1) Carrega todos os scripts e cenas do projeto (pega erros de sintaxe e referências quebradas).
## 2) Roda as suítes unitárias (testes/<pasta>/teste_*.gd, métodos "teste_*").
## 3) Roda o teste de integração (partida simulada na cena real do jogo).
## Sai com código 0 se tudo passou, 1 caso contrário. O salvamento real não é alterado.

const PASTAS_DE_SUITES := ["res://testes/manobras", "res://testes/combate", "res://testes/progressao",
	"res://testes/inimigos", "res://testes/fases", "res://testes/interface"]

const CASOS := preload("res://testes/jogador/teste_integracao.gd")

var _falhas: PackedStringArray = []
var _verificacoes := 0
var _testes := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Salvamento.gravacao_ativa = false
	# As cutscenes de chefe pausam o jogo por alguns segundos: os testes medem tempo real.
	ApresentacaoDeChefe.ativa = false
	TrocaDeForma.ativa = false
	PichacaoDoMuro.ativa = false
	EntradaDaFase.ativa = false
	# Os acontecimentos da fase ferem e matam zumbis: têm teste próprio.
	Acontecimentos.ativos = false
	TelaDeMelhorias.instantanea = true
	Salvamento.dados = Salvamento._dados_padrao()
	print("\n===== DEADLINE: SKATE OR DIE — testes automatizados =====")
	var inicio := Time.get_ticks_msec()
	var cenarios := _cenarios_pedidos()
	if cenarios.is_empty() or cenarios.size() > CASOS.CENARIOS.size():
		# --pasta=interface (ou "carregar") e --suite=corpos rodam só um pedaço do teste rápido, para dividir em processos.
		var so_pasta := _opcao("--pasta=")
		if so_pasta in ["", "carregar"] and _opcao("--suite=") == "":
			_carregar_tudo()
		for pasta in PASTAS_DE_SUITES:
			if so_pasta == "" or pasta.ends_with("/" + so_pasta):
				_rodar_pasta(pasta)
	if not cenarios.is_empty():
		print("\n[Integração] partida simulada na cena real do jogo...")
		var integracao := CASOS.new()
		await integracao.executar(self, cenarios)
		_testes += 1
		_verificacoes += integracao.verificacoes
		_falhas.append_array(integracao.falhas)
		print("  verificações: %d, falhas: %d" % [integracao.verificacoes, integracao.falhas.size()])
		var tempos: Dictionary = integracao.get("tempos_medidos")
		if not tempos.is_empty():
			print("  desempenho com %d zumbis: física %.2f ms/quadro, processo %.2f ms/quadro" % [tempos["zumbis"], tempos["fisica_ms"], tempos["processo_ms"]])
	if _testes == 0:
		_falhas.append("executor: nenhum teste rodou (confira o nome da pasta, da suíte ou do cenário)")
	print("\n===== RESULTADO =====")
	print("Testes: %d | verificações: %d | falhas: %d | tempo: %.1f s" % [_testes, _verificacoes, _falhas.size(), (Time.get_ticks_msec() - inicio) / 1000.0])
	for falha in _falhas:
		print("  FALHOU  " + falha)
	if _falhas.is_empty():
		print("TODOS OS TESTES PASSARAM.")
	get_tree().paused = false
	Engine.time_scale = 1.0
	# Solta a música e o som ambiente antes de sair (no modo sem áudio o servidor não os libera sozinho).
	Audio.parar_todos_os_loops()
	Audio.parar_ambiente()
	Audio.parar_musica(0.01)
	await get_tree().create_timer(0.1).timeout
	Audio.liberar_tudo()
	await get_tree().process_frame
	get_tree().quit(0 if _falhas.is_empty() else 1)


## Cenários de integração escolhidos pela linha de comando (vazio = nenhum).
func _cenarios_pedidos() -> Array:
	for argumento in OS.get_cmdline_user_args():
		if argumento == "--rapido" or argumento.begins_with("--pasta=") or argumento.begins_with("--suite="):
			return []
		if argumento == "--desempenho":
			return ["_desempenho_com_horda"]
		if argumento.begins_with("--cenario="):
			return [argumento.trim_prefix("--cenario=")]
	return CASOS.CENARIOS + ["_desempenho_com_horda"]


func _opcao(nome: String) -> String:
	for argumento in OS.get_cmdline_user_args():
		if argumento.begins_with(nome):
			return argumento.trim_prefix(nome)
	return ""


## Carrega todos os scripts e cenas: qualquer erro de compilação ou caminho quebrado vira falha.
func _carregar_tudo() -> void:
	var arquivos: PackedStringArray = []
	for pasta in ["res://scripts", "res://cenas", "res://dados", "res://recursos"]:
		_listar(pasta, arquivos)
	var quebrados := 0
	for caminho in arquivos:
		var recurso := ResourceLoader.load(caminho)
		if recurso == null:
			quebrados += 1
			_falhas.append("carregamento: não foi possível carregar %s" % caminho)
		elif recurso is GDScript and not (recurso as GDScript).can_instantiate():
			quebrados += 1
			_falhas.append("carregamento: script com erro de compilação %s" % caminho)
		elif recurso is PackedScene and not (recurso as PackedScene).can_instantiate():
			quebrados += 1
			_falhas.append("carregamento: cena inválida %s" % caminho)
	_testes += 1
	_verificacoes += arquivos.size()
	print("[Carregamento] %d arquivos verificados, %d com problema." % [arquivos.size(), quebrados])


func _listar(pasta: String, saida: PackedStringArray) -> void:
	var dir := DirAccess.open(pasta)
	if dir == null:
		return
	for sub in dir.get_directories():
		_listar(pasta.path_join(sub), saida)
	for arquivo in dir.get_files():
		var limpo := arquivo.trim_suffix(".remap")
		if limpo.get_extension() in ["gd", "tscn", "tres", "gdshader"]:
			saida.append(pasta.path_join(limpo))


func _rodar_pasta(pasta: String) -> void:
	var dir := DirAccess.open(pasta)
	if dir == null:
		return
	for arquivo in dir.get_files():
		if arquivo.begins_with("teste_") and arquivo.ends_with(".gd") and arquivo != "teste_integracao.gd" and (_opcao("--suite=") == "" or arquivo.contains(_opcao("--suite="))):
			_rodar_suite(pasta.path_join(arquivo))


func _rodar_suite(caminho: String) -> void:
	var script := load(caminho) as GDScript
	if script == null:
		_falhas.append("%s: não compila" % caminho)
		return
	var suite := script.new() as CasoDeTeste
	var falhas_antes := 0
	print("\n[Suíte] %s" % caminho.get_file())
	for metodo in script.get_script_method_list():
		var nome: String = metodo["name"]
		if not nome.begins_with("teste_"):
			continue
		_testes += 1
		falhas_antes = suite.falhas.size()
		suite.preparar(nome, self)
		suite.call(nome)
		var resultado := "ok" if suite.falhas.size() == falhas_antes else "FALHOU"
		print("  %-45s %s" % [nome, resultado])
	_verificacoes += suite.verificacoes
	_falhas.append_array(suite.falhas)
