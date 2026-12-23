extends SceneTree
## Põe um robô de QA (um Node, caminho na variável ROBO) por cima do jogo, no projeto.


func _initialize() -> void:
	var robo: Node = (load(OS.get_environment("ROBO")) as GDScript).new()
	root.add_child.call_deferred(robo)
