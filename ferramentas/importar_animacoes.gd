extends SceneTree
## Converte as bibliotecas de animação da Quaternius (CC0) em uma AnimationLibrary do projeto,
## com nomes em português e trilhas apontando para "Armature/Skeleton3D:<osso>".
##
## Uso (na raiz do projeto):
##   Godot --headless --path . -s res://ferramentas/importar_animacoes.gd
##
## Fontes (pasta ignorada pelo importador, ver recursos/modelos_3d/originais):
##   UAL1_Standard.fbx — Universal Animation Library (versão Unreal: ossos com nomes UE, em cm)
##   UAL2_Standard.glb — Universal Animation Library 2 (versão Unreal/Godot)

const DESTINO := "res://recursos/animacoes/humanoide.res"
## Versão para hordas (zumbis): sem os dedos e pontas dos pés, menos da metade das trilhas.
const DESTINO_LEVE := "res://recursos/animacoes/humanoide_leve.res"
const OSSOS_IGNORADOS_NO_LEVE := ["index", "middle", "ring", "pinky", "thumb", "ball"]
const CAMINHO_ESQUELETO := "Armature/Skeleton3D"

const UAL1 := {
	"Idle_Loop": "parado", "Idle_Talking_Loop": "parado_conversando", "Walk_Loop": "andar",
	"Walk_Formal_Loop": "andar_formal", "Jog_Fwd_Loop": "trotar", "Sprint_Loop": "correr",
	"Crouch_Idle_Loop": "agachado", "Crouch_Fwd_Loop": "agachado_andar", "Jump_Start": "pulo_inicio",
	"Jump_Loop": "pulo_ar", "Jump_Land": "pulo_aterrissar", "Punch_Jab": "soco_jab",
	"Punch_Cross": "soco_direto", "Hit_Chest": "dano_peito",
	"Hit_Head": "dano_cabeca", "Death01": "morte", "Roll": "rolamento", "Dance_Loop": "danca",
	"Sword_Attack": "golpe_amplo", "Sword_Idle": "guarda_arma", "Push_Loop": "empurrar",
	"Interact": "interagir", "Sitting_Idle_Loop": "sentado", "Spell_Simple_Shoot": "lancar",
	"PickUp_Table": "pegar",
}
const UAL2 := {
	"Zombie_Idle_Loop": "zumbi_parado", "Zombie_Walk_Fwd_Loop": "zumbi_andar",
	"Zombie_Scratch": "zumbi_arranhar", "Hit_Knockback": "dano_forte", "LayToIdle": "levantar",
	"Melee_Hook": "gancho", "Idle_FoldArms_Loop": "parado_bracos_cruzados",
	"Idle_TalkingPhone_Loop": "parado_celular", "Idle_No_Loop": "negar", "Yes": "comemorar",
	"NinjaJump_Start": "salto_inicio", "NinjaJump_Idle_Loop": "salto_ar",
	"NinjaJump_Land": "salto_aterrissar", "Slide_Start": "carrinho_inicio", "Slide_Loop": "carrinho",
	"Slide_Exit": "carrinho_fim", "Shield_Dash_RM": "investida", "OverhandThrow": "arremesso",
	"Sword_Regular_A": "golpe_a", "Sword_Regular_B": "golpe_b", "Sword_Regular_C": "golpe_c",
	"Sword_Regular_Combo": "golpe_combo", "Idle_Rail_Loop": "encostado", "Consume": "comer",
	"Sword_Block": "bloquear", "Walk_Carry_Loop": "andar_carregando",
}


func _init() -> void:
	var biblioteca := AnimationLibrary.new()
	var total := 0
	total += _importar("res://recursos/modelos_3d/originais/UAL1_Standard.fbx", UAL1, 100.0, biblioteca)
	total += _importar("res://recursos/modelos_3d/originais/UAL2_Standard.glb", UAL2, 1.0, biblioteca)
	var erro := ResourceSaver.save(biblioteca, DESTINO, ResourceSaver.FLAG_COMPRESS)
	print("[Animações] %d clipes salvos em %s (erro=%d)" % [total, DESTINO, erro])
	var leve := AnimationLibrary.new()
	for nome in biblioteca.get_animation_list():
		leve.add_animation(nome, _sem_dedos(biblioteca.get_animation(nome)))
	erro = maxi(erro, ResourceSaver.save(leve, DESTINO_LEVE, ResourceSaver.FLAG_COMPRESS))
	print("[Animações] versão leve salva em %s" % DESTINO_LEVE)
	quit(0 if erro == OK and total == UAL1.size() + UAL2.size() else 1)


func _importar(caminho: String, nomes: Dictionary, escala_posicao: float, biblioteca: AnimationLibrary) -> int:
	var fbx := caminho.ends_with(".fbx")
	var documento: GLTFDocument = FBXDocument.new() if fbx else GLTFDocument.new()
	var estado: GLTFState = FBXState.new() if fbx else GLTFState.new()
	if documento.append_from_file(caminho, estado) != OK:
		push_error("Não foi possível ler %s" % caminho)
		return 0
	var raiz := documento.generate_scene(estado)
	var tocador: AnimationPlayer = raiz.find_children("*", "AnimationPlayer", true, false)[0]
	var contagem := 0
	for nome_original: StringName in tocador.get_animation_list():
		var curto := String(nome_original).get_slice("|", String(nome_original).get_slice_count("|") - 1)
		if not nomes.has(curto):
			continue
		var origem := tocador.get_animation(nome_original)
		var anim := _converter(origem, escala_posicao, curto.ends_with("_RM"))
		anim.loop_mode = Animation.LOOP_LINEAR if curto.ends_with("_Loop") else Animation.LOOP_NONE
		biblioteca.add_animation(nomes[curto], anim)
		contagem += 1
	raiz.free()
	for curto in nomes:
		if not biblioteca.has_animation(nomes[curto]):
			push_error("Clipe %s não encontrado em %s" % [curto, caminho])
	return contagem


func _sem_dedos(origem: Animation) -> Animation:
	var anim := origem.duplicate(true) as Animation
	for t in range(anim.get_track_count() - 1, -1, -1):
		var osso := String(anim.track_get_path(t)).get_slice(":", 1)
		for prefixo: String in OSSOS_IGNORADOS_NO_LEVE:
			if osso.begins_with(prefixo):
				anim.remove_track(t)
				break
	return anim


## Copia só as trilhas de ossos (menos "root"), reescreve o caminho, ajusta a escala das
## posições e, nos clipes com deslocamento de raiz (_RM), mantém o quadril no lugar.
func _converter(origem: Animation, escala_posicao: float, remover_deslocamento: bool) -> Animation:
	var anim := Animation.new()
	anim.length = origem.length
	anim.step = origem.step
	for t in origem.get_track_count():
		var caminho := String(origem.track_get_path(t))
		if not caminho.contains(":"):
			continue
		var osso := caminho.get_slice(":", 1)
		if osso == "root":
			continue
		var tipo := origem.track_get_type(t)
		if tipo != Animation.TYPE_POSITION_3D and tipo != Animation.TYPE_ROTATION_3D and tipo != Animation.TYPE_SCALE_3D:
			continue
		# Só o quadril se desloca; posições dos outros ossos ficam no repouso do modelo
		# (as proporções dos corpos diferem um pouco do manequim das animações).
		if tipo == Animation.TYPE_POSITION_3D and osso != "pelvis":
			continue
		if tipo == Animation.TYPE_SCALE_3D:
			continue
		var nova := anim.add_track(tipo)
		anim.track_set_path(nova, NodePath("%s:%s" % [CAMINHO_ESQUELETO, osso]))
		anim.track_set_interpolation_type(nova, Animation.INTERPOLATION_LINEAR)
		var inicial := Vector3.ZERO
		for k in origem.track_get_key_count(t):
			var valor: Variant = origem.track_get_key_value(t, k)
			if tipo == Animation.TYPE_POSITION_3D:
				var p: Vector3 = valor * escala_posicao
				if k == 0:
					inicial = p
				if remover_deslocamento:
					# Eixos locais do osso raiz: x = lado, y = trás, z = altura.
					p = Vector3(inicial.x, inicial.y, p.z)
				valor = p
			anim.track_insert_key(nova, origem.track_get_key_time(t, k), valor)
	return anim
