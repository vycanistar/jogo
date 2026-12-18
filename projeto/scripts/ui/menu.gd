extends Node3D
## Menu principal: cubo girando ao fundo (herança da Fase 0), título, versão e botões.

const ROTATION_SPEED := Vector3(0.4, 0.9, 0.0)  # radianos por segundo em cada eixo
const TRAINING_SCENE := "res://cenas/mapas/campo_treino.tscn"

@onready var cube: MeshInstance3D = $Cubo
@onready var title_label: Label = $Interface/Titulo
@onready var info_label: Label = $Interface/Info


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	title_label.text = "Operação Sertão v%s" % GameState.GAME_VERSION
	print("[Menu] Operação Sertão v%s iniciado em %s (%s)." % [
		GameState.GAME_VERSION, OS.get_name(), OS.get_model_name()])
	_build_buttons()


func _process(delta: float) -> void:
	cube.rotation += ROTATION_SPEED * delta
	info_label.text = "%d FPS  |  %s  |  %s" % [
		Engine.get_frames_per_second(),
		OS.get_model_name(),
		RenderingServer.get_current_rendering_method(),
	]


func _build_buttons() -> void:
	var box := VBoxContainer.new()
	box.theme = UITheme.build()
	box.custom_minimum_size = Vector2(460, 0)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	$Interface.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.position.y += 110   # abaixo do cubo
	var play := Button.new()
	play.text = "CAMPO DE TREINO"
	play.custom_minimum_size.y = 80
	play.pressed.connect(func() -> void: get_tree().change_scene_to_file(TRAINING_SCENE))
	box.add_child(play)
	var hint := Label.new()
	hint.text = "Multiplayer chega na Fase 2"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 20)
	box.add_child(hint)
	var quit := Button.new()
	quit.text = "SAIR"
	quit.custom_minimum_size.y = 64
	quit.pressed.connect(func() -> void: get_tree().quit())
	box.add_child(quit)
