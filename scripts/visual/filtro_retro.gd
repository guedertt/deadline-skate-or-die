class_name FiltroRetro
extends CanvasLayer
## Pós-processamento lo-fi (estilo PS1/fita): o mundo 3D é pixelizado para cerca de 270 linhas
## (na intensidade padrão), com pontilhado, granulado, vinheta e leve aberração cromática.
## A interface fica numa camada acima e continua nítida. A tremedeira dos vértices e a
## textura entortada ficam nos shaders (parâmetros globais definidos pelas Configuracoes).

## Linhas verticais da imagem nas pontas do controle de intensidade (0 → 1).
const LINHAS_MINIMA := 540.0
const LINHAS_MAXIMA := 225.0

@onready var _tela: ColorRect = $Tela


func _ready() -> void:
	# Fica abaixo da interface (camada 2): pixeliza só o mundo 3D, não o HUD.
	layer = -1
	_aplicar()
	Configuracoes.alterado.connect(_aplicar)
	get_viewport().size_changed.connect(_aplicar)


## Tamanho do pixel lo-fi para uma altura de tela e intensidade (inteiro, ≥ 1).
static func tamanho_do_pixel(altura_tela: float, intensidade: float) -> int:
	if intensidade < 0.05:
		return 1
	var linhas := lerpf(LINHAS_MINIMA, LINHAS_MAXIMA, clampf(intensidade, 0.0, 1.0))
	return maxi(1, ceili(altura_tela / linhas - 0.05))


func _aplicar() -> void:
	visible = Configuracoes.filtro_retro
	var material := _tela.material as ShaderMaterial
	if material == null:
		return
	var i := clampf(Configuracoes.intensidade_retro, 0.0, 1.0)
	# Altura real da janela em pixels (com esticamento "canvas_items" o retângulo visível é lógico).
	var altura := float(get_window().size.y) if get_window() else 720.0
	material.set_shader_parameter("tamanho_pixel", float(tamanho_do_pixel(altura, i)))
	material.set_shader_parameter("niveis_cor", lerpf(72.0, 22.0, i))
	material.set_shader_parameter("vinheta", lerpf(0.15, 0.5, i))
	material.set_shader_parameter("aberracao", lerpf(0.0, 0.3, i))
	material.set_shader_parameter("granulado", lerpf(0.0, 0.07, i))
