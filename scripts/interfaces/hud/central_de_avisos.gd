class_name CentralDeAvisos
extends Node
## Decide o que aparece, quando e onde. Todo aviso do jogo chega por Eventos.aviso(tipo, texto, dados):
## - PERIGO: placa de metal no topo, abaixo dos pontos (cai, bate e treme);
## - MANOBRA: adesivo pequeno ao lado do skatista (PertoDoSkatista);
## - PREMIO: papelão que entra pela borda direita, abaixo das latinhas;
## - ERRO: sem frase, o contador de combo racha (PainelDeManobras);
## - DICA: uma linha pequena no rodapé, acima das teclas.
## Fila: um PERIGO por vez, na frente dos outros; um PREMIO por vez; MANOBRA e DICA trocam a antiga.
## Quem esperou mais de 3 s é descartado, a não ser que `dados.fixo` seja verdadeiro.
## Outros dados: "duracao", "cor", "melhoria", "nivel" e "manobra" (DadosDeMovimento): MANOBRA NOVA ocupa o lugar do perigo, com nome em
## pichação e as teclas, 2,5 s.

enum Tipo { PERIGO, MANOBRA, PREMIO, ERRO, DICA }

const ESPERA_MAXIMA := 3.0
const DURACAO := {Tipo.PERIGO: 2.2, Tipo.MANOBRA: 1.0, Tipo.PREMIO: 1.8, Tipo.ERRO: 0.8, Tipo.DICA: 3.0}

## Lugar das placas (o HUD entrega; sem eles, só a fila funciona).
var lugar_do_perigo: Control
var lugar_do_premio: Control
var rotulo_da_dica: Label
var perto_do_skatista: PertoDoSkatista
var painel_de_manobras: PainelDeManobras
## A viatura ocupa o lugar do PERIGO enquanto o jogador está fora da área.
var perigo_ocupado := false

var fila: Dictionary = {Tipo.PERIGO: [], Tipo.PREMIO: []}
var atual: Dictionary = {Tipo.PERIGO: {}, Tipo.PREMIO: {}}
var _restante: Dictionary = {Tipo.PERIGO: 0.0, Tipo.PREMIO: 0.0}
var _tempo_dica := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	Eventos.aviso.connect(receber)


static func aparece(tipo: int) -> bool:
	return Configuracoes.avisos_na_tela == 0 or tipo in [Tipo.PERIGO, Tipo.PREMIO, Tipo.ERRO]


func receber(tipo: int, texto: String, dados: Dictionary = {}) -> void:
	if not aparece(tipo):
		return
	match tipo:
		Tipo.PERIGO, Tipo.PREMIO:
			(fila[tipo] as Array).append({"texto": texto, "dados": dados, "espera": 0.0})
			_chamar_proximos()
		Tipo.MANOBRA:
			if perto_do_skatista:
				perto_do_skatista.mostrar_adesivo(texto, dados.get("cor", Constantes.COR_VERDE_ACIDO), DURACAO[Tipo.MANOBRA])
		Tipo.ERRO:
			if painel_de_manobras:
				painel_de_manobras.rachar(texto)
		Tipo.DICA:
			_tempo_dica = float(dados.get("duracao", DURACAO[Tipo.DICA]))
			if rotulo_da_dica:
				rotulo_da_dica.text = texto
				rotulo_da_dica.modulate.a = 1.0


func _process(delta: float) -> void:
	avancar(delta)


## Passa o tempo da fila (separado do _process para os testes).
func avancar(delta: float) -> void:
	for tipo: int in fila:
		if not (atual[tipo] as Dictionary).is_empty():
			_restante[tipo] -= delta
			if _restante[tipo] <= 0.0:
				atual[tipo] = {}
		for espera: Dictionary in fila[tipo]:
			espera["espera"] += delta
		fila[tipo] = (fila[tipo] as Array).filter(func(i: Dictionary) -> bool:
			return i["espera"] <= ESPERA_MAXIMA or bool(i["dados"].get("fixo", false)))
	if _tempo_dica > 0.0:
		_tempo_dica -= delta
		if rotulo_da_dica:
			rotulo_da_dica.modulate.a = clampf(_tempo_dica / 0.4, 0.0, 1.0)
	_chamar_proximos()


func _chamar_proximos() -> void:
	if (atual[Tipo.PERIGO] as Dictionary).is_empty() and not (fila[Tipo.PERIGO] as Array).is_empty() and not perigo_ocupado:
		_mostrar(Tipo.PERIGO)
	# O prêmio espera o perigo sair: uma coisa de cada vez.
	if (atual[Tipo.PREMIO] as Dictionary).is_empty() and not (fila[Tipo.PREMIO] as Array).is_empty() \
			and (atual[Tipo.PERIGO] as Dictionary).is_empty() and (fila[Tipo.PERIGO] as Array).is_empty():
		_mostrar(Tipo.PREMIO)


func _mostrar(tipo: int) -> void:
	var item: Dictionary = (fila[tipo] as Array).pop_front()
	atual[tipo] = item
	var duracao: float = float(item["dados"]["duracao"]) if item["dados"].has("manobra") else minf(float(item["dados"].get("duracao", DURACAO[tipo])), DURACAO[tipo])
	_restante[tipo] = duracao
	if tipo == Tipo.PERIGO and lugar_do_perigo:
		if item["dados"].has("manobra"):
			_manobra_nova(item, duracao)
		else:
			_placa_de_perigo(item, duracao)
	elif tipo == Tipo.PREMIO and lugar_do_premio:
		_papelao_de_premio(item, duracao)


# --- Peças -------------------------------------------------------------------------------------------
func _limpar(lugar: Control) -> void:
	for filho in lugar.get_children():
		lugar.remove_child(filho)
		filho.queue_free()


func _placa_de_perigo(item: Dictionary, duracao: float) -> void:
	_limpar(lugar_do_perigo)
	var placa := PanelContainer.new()
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var texto := TemaDaInterface.rotulo(item["texto"], 23 if String(item["texto"]).length() < 34 else 18, Constantes.COR_PAPEL, true, 7)
	texto.name = "Texto"
	placa.add_child(texto)
	TemaDaInterface.pregar_letra(placa, texto, Sucata3D.Peca.PLACA, Sucata3D.semente_do_texto(item["texto"]) + 1, Vector4(28, 5, 28, 8))
	lugar_do_perigo.add_child(placa)
	var medida := placa.get_combined_minimum_size()
	placa.position = Vector2((lugar_do_perigo.size.x - medida.x) * 0.5, 0)
	placa.pivot_offset = Vector2(medida.x * 0.5, 0)
	Audio.tocar("placa_balanca", -2.0, 0.05, 0.75)
	var destino := placa.position
	placa.position.y = destino.y - 60.0
	placa.modulate.a = 0.0
	var t := placa.create_tween()
	t.tween_property(placa, "modulate:a", 1.0, 0.06)
	t.parallel().tween_property(placa, "position:y", destino.y, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if not Configuracoes.reduzir_efeitos:
		for giro: float in [3.0, -2.2, 1.4, -0.7, 0.0]:
			t.tween_property(placa, "rotation", deg_to_rad(giro), 0.055)
	t.tween_interval(maxf(duracao - 0.75, 0.2))
	t.tween_property(placa, "modulate:a", 0.0, 0.2)
	t.tween_callback(placa.queue_free)


## MANOBRA NOVA! (ou GOLPE NOVO!): o nome pichado na cor da classe e as teclas, no topo. Não pausa.
func _manobra_nova(item: Dictionary, duracao: float) -> void:
	_limpar(lugar_do_perigo)
	var m: DadosDeMovimento = item["dados"]["manobra"]
	var cor: Color = item["dados"]["cor"]
	var ficha := FichaDeMovimento.da_manobra(m) if m is DadosDaManobra else FichaDeMovimento.do_golpe(m)
	var coluna := VBoxContainer.new()
	coluna.name = "ManobraNova"
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_theme_constant_override("separation", 0)
	var aviso := TemaDaInterface.fita("MANOBRA NOVA!" if m is DadosDaManobra else "GOLPE NOVO!", 19, cor)
	aviso.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	aviso.rotation = deg_to_rad(-2.0)
	coluna.add_child(aviso)
	var nome := TemaDaInterface.rotulo_com_fonte(item["texto"], TemaDaInterface.fonte_pixacao(), 50 if String(item["texto"]).length() < 15 else 36, cor, 12)
	nome.name = "Texto"
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(nome)
	var teclas := TemaDaInterface.teclas_da_sequencia(ficha.tokens, 36)
	teclas.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_child(teclas)
	lugar_do_perigo.add_child(coluna)
	var medida := coluna.get_combined_minimum_size()
	coluna.position = Vector2((lugar_do_perigo.size.x - medida.x) * 0.5, 0)
	coluna.pivot_offset = medida * 0.5
	coluna.modulate.a = 0.0
	var t := coluna.create_tween()
	if not Configuracoes.reduzir_efeitos:
		coluna.scale = Vector2.ONE * 1.5
		t.set_parallel(true).tween_property(coluna, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(coluna, "modulate:a", 1.0, 0.1)
	t.set_parallel(false)
	t.tween_interval(maxf(duracao - 0.45, 0.2))
	t.tween_property(coluna, "modulate:a", 0.0, 0.25)
	t.tween_callback(coluna.queue_free)


func _papelao_de_premio(item: Dictionary, duracao: float) -> void:
	_limpar(lugar_do_premio)
	var dados: Dictionary = item["dados"]
	var peca := PanelContainer.new()
	peca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	peca.add_theme_stylebox_override("panel", Sucata3D.estilo(Sucata3D.Peca.PAPELAO, "normal",
		Sucata3D.semente_do_texto(item["texto"]) + 1, Vector4(16, 6, 18, 8)))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	peca.add_child(linha)
	if dados.get("melhoria") is DadosDaMelhoria:
		linha.add_child(TemaDaInterface.icone_de_melhoria(dados["melhoria"], 34))
	var texto := TemaDaInterface.rotulo(item["texto"], 19 if String(item["texto"]).length() < 28 else 15, Constantes.COR_PRETO, true, 0)
	texto.name = "Texto"
	linha.add_child(texto)
	if int(dados.get("nivel", 1)) > 1:
		linha.add_child(TemaDaInterface.selo("NV %d" % int(dados["nivel"]), Constantes.COR_PAPEL, 14))
	lugar_do_premio.add_child(peca)
	var medida := peca.get_combined_minimum_size()
	var x := lugar_do_premio.size.x - medida.x
	peca.position = Vector2(x + medida.x + 40.0, 0)
	peca.rotation = deg_to_rad(-1.5)
	var t := peca.create_tween()
	t.tween_property(peca, "position:x", x, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(maxf(duracao - 0.42, 0.2))
	t.tween_property(peca, "position:x", x + medida.x + 40.0, 0.2).set_ease(Tween.EASE_IN)
	t.tween_callback(peca.queue_free)
