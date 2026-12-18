extends Node
## Audio — toca efeitos sonoros com um "pool" de players (reaproveita em vez de criar
## um novo a cada tiro, o que pesaria no celular).
## Uso: Audio.play_2d("tiro_fuzil")   |   Audio.play_3d("impacto", posicao)

const POOL_2D := 12
const POOL_3D := 16

var _players_2d: Array[AudioStreamPlayer] = []
var _players_3d: Array[AudioStreamPlayer3D] = []
var _next_2d := 0
var _next_3d := 0


func _ready() -> void:
	for i in POOL_2D:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players_2d.append(p)
	for i in POOL_3D:
		var p3 := AudioStreamPlayer3D.new()
		p3.unit_size = 6.0
		p3.max_distance = 60.0
		add_child(p3)
		_players_3d.append(p3)
	_apply_volume()


## Som "na cabeça" do jogador (próprios tiros, hitmarker, recarga).
func play_2d(sound_name: String, volume_db := 0.0, pitch := 1.0) -> void:
	var p := _players_2d[_next_2d]
	_next_2d = (_next_2d + 1) % POOL_2D
	p.stream = SoundFactory.get_sound(sound_name)
	p.volume_db = volume_db
	p.pitch_scale = pitch * randf_range(0.96, 1.04)  # leve variação para não cansar o ouvido
	p.play()


## Som posicional no mundo (impactos; na Fase 2, tiros e passos dos outros).
func play_3d(sound_name: String, at: Vector3, volume_db := 0.0) -> void:
	var p := _players_3d[_next_3d]
	_next_3d = (_next_3d + 1) % POOL_3D
	if not p.is_inside_tree():
		return
	p.stream = SoundFactory.get_sound(sound_name)
	p.global_position = at
	p.volume_db = volume_db
	p.play()


## Volume geral × efeitos vindos das configurações.
func _apply_volume() -> void:
	var vol := float(Config.get_value("audio", "master", 1.0)) * float(Config.get_value("audio", "effects", 1.0))
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(vol, 0.0001)))
