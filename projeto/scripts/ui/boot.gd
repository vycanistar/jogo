extends Node3D
## Cena de boot da Fase 0: gira um cubo e mostra a versão do jogo.
## Serve para provar que o APK abre no Samsung e que o 3D (Vulkan/OpenGL) funciona.

const ROTATION_SPEED := Vector3(0.4, 0.9, 0.0)  # radianos por segundo em cada eixo

@onready var cube: MeshInstance3D = $Cubo
@onready var title_label: Label = $Interface/Titulo
@onready var info_label: Label = $Interface/Info


func _ready() -> void:
	title_label.text = "Operação Sertão v%s" % GameState.GAME_VERSION
	print("[Boot] Operação Sertão v%s iniciado em %s (%s)." % [
		GameState.GAME_VERSION, OS.get_name(), OS.get_model_name()])


func _process(delta: float) -> void:
	cube.rotation += ROTATION_SPEED * delta
	info_label.text = "%d FPS  |  %s  |  %s" % [
		Engine.get_frames_per_second(),
		OS.get_model_name(),
		RenderingServer.get_current_rendering_method(),
	]
