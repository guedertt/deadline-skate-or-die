class_name SistemaDeXP
extends Node
## Experiência da corrida. XP vem das "gemas" deixadas pelos zumbis (SistemaDeRecompensas).
## Ao subir de nível, o jogo pausa e oferece melhorias (SistemaDeMelhorias). Vários níveis
## de uma vez geram várias escolhas em sequência.

var nivel := 1
var xp := 0.0
var jogador: Jogador
var _melhorias: SistemaDeMelhorias


func _ready() -> void:
	add_to_group(Constantes.GRUPO_XP)
	nivel = max(Corrida.nivel, 1)
	xp = Corrida.xp
	_emitir.call_deferred()


func configurar(novo_jogador: Jogador, melhorias: SistemaDeMelhorias) -> void:
	jogador = novo_jogador
	_melhorias = melhorias


func necessaria() -> float:
	return SistemaDeNiveis.xp_necessaria(nivel)


func adicionar(quantidade: float) -> void:
	if quantidade <= 0.0:
		return
	var mult := jogador.atributos.mult_xp if jogador else 1.0
	xp += quantidade * mult
	var subiu := 0
	while xp >= necessaria():
		xp -= necessaria()
		nivel += 1
		subiu += 1
	Corrida.nivel = nivel
	Corrida.xp = xp
	_emitir()
	if subiu > 0:
		Eventos.subiu_de_nivel.emit(nivel)
		Audio.tocar("nivel_acima")
		if jogador:
			EfeitosVisuais.onda_de_impacto(jogador.global_position, 5.0, Constantes.COR_TOXICO, 0.5, 2.0)
			EfeitosVisuais.texto_flutuante(jogador.global_position + Vector3(0, 1.0, 0), "NÍVEL %d!" % nivel, Constantes.COR_TOXICO, 48)
		if _melhorias:
			for i in subiu:
				_melhorias.solicitar_escolha("nivel")


func _emitir() -> void:
	Eventos.xp_alterada.emit(xp, necessaria(), nivel)
