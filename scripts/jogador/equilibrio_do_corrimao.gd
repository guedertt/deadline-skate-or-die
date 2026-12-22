class_name EquilibrioDoCorrimao
extends RefCounted
## Equilíbrio por reação: de tempos em tempos o corpo PENDE para um lado da tela e o jogador dá
## um toque no lado oposto. Primeira metade da janela = perfeito; segunda = segurou. Lado errado ou
## tarde demais = tropeço; dois tropeços seguidos derrubam e um acerto limpa. Segurar não conta (quem
## chama só passa toques novos). Lógica pura, sem nós: dá para testar sozinha.

enum Resultado { NADA, PENDEU, PERFEITO, SEGUROU, MEIO, TROPECOU, CAIU }

const PRIMEIRA := 0.8
const JANELA_INICIAL := 0.6
const JANELA_FINAL := 0.35
const INTERVALO_INICIAL := 1.4
const INTERVALO_FINAL := 0.7
## Segundos de trilho até a janela e o intervalo chegarem ao mínimo.
const TEMPO_ATE_O_MINIMO := 9.0
const CHANCE_DE_DOIS_TOQUES := 0.5
const FOLGA_DO_SEGUNDO_TOQUE := 0.25

## Lado da tela para onde o corpo pende: −1 esquerda, 1 direita, 0 firme.
var pendendo := 0
var restante := 0.0
var janela := 0.0
var tropecos := 0
var toques := 1
var tempo := 0.0
## Escolhe o lado (trocável nos testes e nas capturas).
var sortear_lado := func() -> int: return -1 if randf() < 0.5 else 1
var _atributo := 0.0
var _tipo := Trilho.TipoDeTrilho.NORMAL
var _proxima := PRIMEIRA


func iniciar(atributo: float, tipo: Trilho.TipoDeTrilho) -> void:
	tempo = 0.0
	tropecos = 0
	pendendo = 0
	_proxima = PRIMEIRA
	trocar_de_trilho(atributo, tipo)


## Mudou de trilho no meio de uma linha: a dificuldade continua de onde estava.
func trocar_de_trilho(atributo: float, tipo: Trilho.TipoDeTrilho) -> void:
	_atributo = atributo
	_tipo = tipo
	pendendo = 0
	_proxima = maxf(_proxima, 0.5)


func tamanho_da_janela() -> float:
	return lerpf(JANELA_INICIAL, JANELA_FINAL, clampf(tempo / TEMPO_ATE_O_MINIMO, 0.0, 1.0)) * (1.0 + _atributo * 0.7)


func intervalo() -> float:
	var base := lerpf(INTERVALO_INICIAL, INTERVALO_FINAL, clampf(tempo / TEMPO_ATE_O_MINIMO, 0.0, 1.0)) * (1.0 + _atributo * 0.5)
	return base * (0.65 if _tipo == Trilho.TipoDeTrilho.ENFERRUJADO else 1.0)


## Ainda na metade boa da janela?
func no_ponto() -> bool:
	return pendendo != 0 and restante > janela * 0.5


## `toque`: −1 = apertou esquerda agora, 1 = direita, 0 = nada novo.
func avancar(delta: float, toque: int) -> Resultado:
	tempo += delta
	if pendendo == 0:
		_proxima -= delta
		if _proxima <= 0.0:
			pender(int(sortear_lado.call()))
			return Resultado.PENDEU
		return Resultado.NADA
	restante -= delta
	if toque != 0:
		if toque != -pendendo:
			return tropecar()
		var perfeito := no_ponto()
		toques -= 1
		if toques > 0:
			restante = maxf(restante, FOLGA_DO_SEGUNDO_TOQUE * 1.4)
			return Resultado.MEIO
		tropecos = 0
		_firmar()
		return Resultado.PERFEITO if perfeito else Resultado.SEGUROU
	if restante <= 0.0:
		return tropecar()
	return Resultado.NADA


func pender(lado: int) -> void:
	pendendo = lado
	toques = 2 if _tipo == Trilho.TipoDeTrilho.TORTO and randf() < CHANCE_DE_DOIS_TOQUES else 1
	janela = tamanho_da_janela() + (FOLGA_DO_SEGUNDO_TOQUE if toques == 2 else 0.0)
	restante = janela


## Errou o toque, perdeu a hora ou bateu num zumbi agarrado.
func tropecar() -> Resultado:
	tropecos += 1
	_firmar()
	return Resultado.CAIU if tropecos >= 2 else Resultado.TROPECOU


func _firmar() -> void:
	pendendo = 0
	restante = 0.0
	_proxima = intervalo()
