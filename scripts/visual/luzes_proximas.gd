class_name LuzesProximas
extends Node3D
## Orçamento de luzes dinâmicas para mapas grandes: o cenário registra todos os pontos de luz
## (postes, fogueiras, palco) e só os mais próximos da câmera ganham uma OmniLight3D de verdade.
## A cada meio segundo as luzes livres trocam de lugar com um esmaecimento curto, então andar
## pelo bairro sempre deixa os postes por perto acesos sem gastar dezenas de luzes.
## A intensidade geral acompanha a hora do céu: fraca no fim de tarde, cheia à noite.

const INTERVALO := 0.5
const TEMPO_DE_TROCA := 0.35

var _pedidos: Array = []  # [posicao, cor, alcance, energia]
var _luzes: Array[OmniLight3D] = []
var _alvos: Array[int] = []
var _tempo := 0.0
var _intensidade := 1.0
var _avermelhado := false


func registrar(posicao: Vector3, cor: Color, alcance: float, energia: float) -> void:
	_pedidos.append([posicao, cor, alcance, energia])


## Multiplicador de todas as luzes (0 a 1). Chamado pelo SistemaDeClima a cada quadro.
func definir_intensidade(valor: float) -> void:
	if absf(valor - _intensidade) < 0.01:
		return
	_intensidade = valor
	for j in _luzes.size():
		if _alvos[j] != -1 and _luzes[j].visible:
			_luzes[j].light_energy = float(_pedidos[_alvos[j]][3]) * _intensidade


## Sufoco: os postes avermelham e falham, cada um no seu tempo (no máximo duas mudanças por segundo).
func definir_sufoco(vermelho: float) -> void:
	if vermelho <= 0.0 and not _avermelhado:
		return
	_avermelhado = vermelho > 0.0
	var passo := int(Time.get_ticks_msec() / 500.0)
	for j in _luzes.size():
		if _alvos[j] == -1 or not _luzes[j].visible:
			continue
		var pedido: Array = _pedidos[_alvos[j]]
		_luzes[j].light_color = (pedido[1] as Color).lerp(Color(1.0, 0.16, 0.08), vermelho * 0.85)
		var falha := not Configuracoes.reduzir_efeitos and posmod(hash(Vector2i(passo, _alvos[j])), 100) < int(vermelho * 30.0)
		var alvo := float(pedido[3]) * _intensidade * (0.2 if falha else 1.0)
		_luzes[j].light_energy = lerpf(_luzes[j].light_energy, alvo, 0.25)


## A opção Iluminação mudou no meio da fase.
func mudar_orcamento_da_iluminacao() -> void:
	var novo := mini(int(Configuracoes.nivel("luzes_extras", Configuracoes.iluminacao)), _pedidos.size())
	if novo == _luzes.size():
		return
	for luz in _luzes:
		luz.queue_free()
	_luzes.clear()
	_alvos.clear()
	_tempo = 0.0
	set_process(true)
	preparar(novo)


## Cria as luzes do orçamento (chamado depois de registrar todos os pontos).
func preparar(orcamento: int) -> void:
	for i in mini(orcamento, _pedidos.size()):
		var omni := OmniLight3D.new()
		omni.omni_attenuation = 1.4
		omni.shadow_enabled = false
		omni.light_energy = 0.0
		omni.visible = false
		add_child(omni)
		_luzes.append(omni)
		_alvos.append(-1)
	if _pedidos.size() <= _luzes.size():
		for i in _pedidos.size():
			_aplicar(i, i, false)
		set_process(false)


func _process(delta: float) -> void:
	_tempo -= delta
	if _tempo > 0.0:
		return
	_tempo = INTERVALO
	var camera := get_viewport().get_camera_3d()
	if camera == null or _luzes.is_empty():
		return
	var origem := camera.global_position
	var ordem: Array = []
	for i in _pedidos.size():
		ordem.append([origem.distance_squared_to(_pedidos[i][0]), i])
	ordem.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var desejados: Dictionary = {}
	for k in _luzes.size():
		desejados[ordem[k][1]] = true
	# Luzes que já estão num ponto desejado ficam; as outras vão para os pontos que faltam.
	var faltando: Array = []
	for indice in desejados:
		if not _alvos.has(indice):
			faltando.append(indice)
	for j in _luzes.size():
		if faltando.is_empty():
			break
		if _alvos[j] == -1 or not desejados.has(_alvos[j]):
			_aplicar(j, faltando.pop_back(), true)


func _aplicar(j: int, indice: int, com_transicao: bool) -> void:
	var luz := _luzes[j]
	var pedido: Array = _pedidos[indice]
	_alvos[j] = indice
	if not com_transicao or not luz.visible:
		_posicionar(luz, pedido)
		luz.light_energy = 0.0 if com_transicao else float(pedido[3]) * _intensidade
		if com_transicao:
			create_tween().tween_property(luz, "light_energy", float(pedido[3]) * _intensidade, TEMPO_DE_TROCA)
		return
	var tween := create_tween()
	tween.tween_property(luz, "light_energy", 0.0, TEMPO_DE_TROCA * 0.5)
	tween.tween_callback(_posicionar.bind(luz, pedido))
	tween.tween_property(luz, "light_energy", float(pedido[3]) * _intensidade, TEMPO_DE_TROCA * 0.5)


func _posicionar(luz: OmniLight3D, pedido: Array) -> void:
	luz.visible = true
	luz.position = pedido[0]
	luz.light_color = pedido[1]
	luz.omni_range = pedido[2]
