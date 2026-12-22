extends Node
## Anima o modelo 3D de um ícone do HUD: "girar" (latinha, volta inteira em Y) ou "balancar"
## (caveira: vai e volta, sobe e desce, e a mandíbula bate os dentes).

var alvo: Node3D
var velocidade := 1.2
var modo := "girar"
var _tempo := 0.0


func _process(delta: float) -> void:
	if alvo == null:
		return
	_tempo += delta
	if modo == "girar":
		alvo.rotate_y(velocidade * delta)
		return
	alvo.rotation.y = sin(_tempo * 1.7) * 0.75
	alvo.rotation.z = sin(_tempo * 3.4) * 0.08
	alvo.position.y = absf(sin(_tempo * 3.4)) * 0.035
	var mandibula := alvo.get_node_or_null("Mandibula") as Node3D
	if mandibula:
		mandibula.rotation.x = maxf(0.0, sin(_tempo * 9.0)) * 0.32
