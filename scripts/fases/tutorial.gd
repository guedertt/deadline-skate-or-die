class_name Tutorial
extends Node
## Tutorial interativo da Fase 1 (na primeira partida, ou quando ativado nas configurações).
## Cada passo mostra um cartão no HUD (título, explicação e as teclas) e espera o jogador
## cumprir o objetivo. As hordas ficam paradas até o passo de luta, que traz um zumbi de treino.
## Pode ser pulado a qualquer momento (ação "pular_tutorial": Backspace / botão Voltar).

## As teclas entram nos textos como {ação} (TeclaDeSucata.com_teclas): valem as redefinidas e o controle.
const PASSOS := [
	{"id": "remar", "titulo": "REMA!", "acoes": ["mover_frente", "mover_esquerda", "mover_direita", "acelerar"],
		"texto": "Segure {mover_frente} para remar e {mover_esquerda} ou {mover_direita} para virar. {acelerar} rema mais forte. {derrapar} DERRAPA: por um instante nada te acerta."},
	{"id": "ollie", "titulo": "OLLIE", "acoes": ["pular"],
		"texto": "{pular} dá um ollie. Toda manobra que você acerta solta uma ONDA DE DANO em volta. Mande 2 ollies."},
	{"id": "grind", "titulo": "GRIND", "acoes": ["manobra_grind", "mover_esquerda", "mover_direita"],
		"texto": "Chegue num corrimão, ledge ou borda e aperte {manobra_grind} para GRINDAR. PENDEU? Um toque pro lado CONTRÁRIO."},
	{"id": "descer", "titulo": "A PÉ", "acoes": ["alternar_skate"],
		"texto": "Aperte {alternar_skate} para DESCER do skate. A pé você corre, sobe escada e sai na mão."},
	{"id": "soco", "titulo": "SAI NA MÃO", "acoes": ["manobra_flip"],
		"texto": "{manobra_flip} = SOCO. Um zumbi de treino apareceu: bata nele até derrubar!"},
	{"id": "subir", "titulo": "DE VOLTA PRO SHAPE", "acoes": ["alternar_skate"],
		"texto": "{alternar_skate} de novo para SUBIR no skate. No skate você é rápido; a pé, você é forte."},
	{"id": "conquistas", "titulo": "LIBERA TUDO", "acoes": ["lista_de_golpes"],
		"texto": "Abater zumbis, grindar e mandar manobras libera NOVAS MANOBRAS e GOLPES (veja CONQUISTAS no menu). {lista_de_golpes} mostra seus golpes."},
	{"id": "relogio", "titulo": "ATÉ O AMANHECER", "acoes": [],
		"texto": "O TEMPO corre do fim de tarde à madrugada. De noite chega um MINICHEFE; de madrugada, o CHEFE. Derrubou o chefe? Vem o SUFOCO: 3 minutos, baús cada vez melhores e um PORTÃO pra quem quiser sair com tudo. E não cruze a LINHA VERMELHA: a polícia vigia a avenida!"},
]
## No celular, os passos que falam de tecla dizem onde pôr o dedo.
const NO_TOQUE := {
	"remar": "Encoste o dedo no lado ESQUERDO da tela e arraste para remar e virar. Até a BORDA do círculo, rema mais forte. DERRAPA: por um instante nada te acerta.",
	"ollie": "O botão OLLIE pula. Toda manobra que você acerta solta uma ONDA DE DANO em volta. Mande 2 ollies.",
	"descer": "Toque em DESCER para sair do skate. A pé você corre, sobe escada e sai na mão.",
	"soco": "Um zumbi de treino apareceu: SOCO nele até derrubar! Para girar a câmera, arraste num lugar vazio da tela.",
	"subir": "Toque em SKATE para SUBIR de novo. No skate você é rápido; a pé, você é forte.",
}
const TEMPO_MAXIMO_GRIND := 60.0
const ATRASO_INICIAL := 0.8

var jogador: Jogador
var passo := -1
var ativo := false
var pulado := false
var _jogo: GerenciadorDeFases
var _tempo_no_passo := 0.0
var _tempo_rapido := 0.0
var _contadores := {"ollie": 0, "grind": 0, "socos": 0, "abates": 0}
var _boneco: Inimigo


func iniciar(novo_jogador: Jogador) -> void:
	jogador = novo_jogador
	_jogo = get_parent() as GerenciadorDeFases
	ativo = true
	passo = -1
	_contadores = {"ollie": 0, "grind": 0, "socos": 0, "abates": 0}
	Eventos.manobra_executada.connect(_ao_executar)
	Eventos.golpe_executado.connect(_ao_golpe)
	Eventos.inimigo_morto.connect(_ao_matar)
	_pausar_hordas(true)
	_jogo.xp.segurar(true)
	# Espera a apresentação da fase sair da tela antes do primeiro cartão.
	await get_tree().create_timer(ATRASO_INICIAL, false).timeout
	if ativo and passo == -1:
		_avancar()


func _pausar_hordas(pausar: bool) -> void:
	if _jogo and _jogo.ondas:
		_jogo.ondas.ativo = not pausar


func _avancar() -> void:
	if passo >= 0:
		Eventos.tutorial_passo_concluido.emit(passo)
		Audio.tocar("combo", -6.0)
	passo += 1
	_tempo_no_passo = 0.0
	_tempo_rapido = 0.0
	if passo >= PASSOS.size():
		_encerrar(false)
		return
	var dados: Dictionary = PASSOS[passo]
	Eventos.tutorial_passo.emit(passo, PASSOS.size(), dados["titulo"], NO_TOQUE.get(dados["id"], dados["texto"]) if Configuracoes.usando_toque else dados["texto"],
		PackedStringArray([] if Configuracoes.usando_toque else dados["acoes"]))
	match dados["id"]:
		"soco":
			_gerar_boneco()
		"subir":
			# Depois da luta as hordas começam devagar (o resto do tutorial é só leitura).
			_pausar_hordas(false)


## Pula o tutorial (o restante fica marcado como visto).
func pular() -> void:
	if not ativo:
		return
	pulado = true
	_encerrar(true)


func _encerrar(foi_pulado: bool) -> void:
	ativo = false
	_pausar_hordas(false)
	_jogo.xp.segurar(false)
	Eventos.tutorial_encerrado.emit(foi_pulado)
	if not foi_pulado:
		Eventos.aviso.emit(CentralDeAvisos.Tipo.PREMIO, "TUTORIAL CONCLUÍDO! AGORA É COM VOCÊ.", {})
	Salvamento.marcar_tutorial_concluido()
	for sinal_e_metodo in [[Eventos.manobra_executada, _ao_executar], [Eventos.golpe_executado, _ao_golpe],
			[Eventos.inimigo_morto, _ao_matar]]:
		if (sinal_e_metodo[0] as Signal).is_connected(sinal_e_metodo[1]):
			(sinal_e_metodo[0] as Signal).disconnect(sinal_e_metodo[1])


func _process(delta: float) -> void:
	if not ativo or jogador == null or not is_instance_valid(jogador):
		return
	if Input.is_action_just_pressed("pular_tutorial"):
		pular()
		return
	if passo < 0:
		return
	_tempo_no_passo += delta
	var concluido := false
	match PASSOS[passo]["id"]:
		"remar":
			if jogador.no_skate and jogador.velocidade_horizontal() > 6.5:
				_tempo_rapido += delta
			concluido = _tempo_rapido > 1.2
		"ollie":
			concluido = _contadores["ollie"] >= 2
		"grind":
			concluido = _contadores["grind"] >= 1 or _tempo_no_passo > TEMPO_MAXIMO_GRIND
		"descer":
			concluido = not jogador.no_skate
		"soco":
			concluido = _contadores["abates"] >= 1 or _contadores["socos"] >= 6 \
				or (_boneco != null and not is_instance_valid(_boneco))
		"subir":
			concluido = jogador.no_skate
		"conquistas":
			concluido = _tempo_no_passo > 7.0 or Input.is_key_pressed(KEY_TAB)
		"relogio":
			concluido = _tempo_no_passo > 10.0
	if concluido:
		_avancar()


## Zumbi comum fraco e lento na frente do jogador, só para treinar o soco.
func _gerar_boneco() -> void:
	if _jogo == null or _jogo.inimigos == null:
		return
	var frente := jogador.direcao_frente()
	var ponto := jogador.global_position + frente * 5.0 + Vector3(0, 0.5, 0)
	ponto = _jogo.inimigos.ponto_navegavel(ponto)
	_boneco = _jogo.inimigos.gerar(BancoDeDados.inimigo(&"comum"), ponto + Vector3(0, 0.4, 0), false, 0.6, 0.15)


func _ao_executar(manobra: DadosDaManobra, _dano: float, _pontos: int, _critico: bool) -> void:
	match manobra.tipo:
		DadosDaManobra.Tipo.OLLIE:
			_contadores["ollie"] += 1
		DadosDaManobra.Tipo.GRIND:
			_contadores["grind"] += 1


func _ao_golpe(_golpe: DadosDoGolpe, acertos: int, _sequencia: int) -> void:
	_contadores["socos"] += 1 if acertos > 0 else 0


func _ao_matar(_posicao: Vector3, _dados: DadosDoInimigo, _elite: bool) -> void:
	_contadores["abates"] += 1
