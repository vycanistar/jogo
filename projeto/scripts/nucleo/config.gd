extends Node
## Config — carrega e salva as configurações do jogador em user://config.cfg.
## Uso: Config.get_value("video", "fov", 80) / Config.set_value("video", "fov", 90)

const FILE_PATH := "user://config.cfg"

## Valores padrão de cada seção. Novas opções entram aqui.
const DEFAULTS := {
	"video": {
		"preset": "medio",       # baixo / medio / alto / personalizado
		"fps_limit": 60,
		"fov": 80.0,             # 65 a 100 graus
		"show_fps": true,
		"head_bob": true,        # balanço da câmera ao andar (desligar se der enjoo)
	},
	"audio": {
		"master": 1.0,
		"effects": 1.0,
		"music": 0.7,
		"voices": 1.0,
	},
	"controles": {
		"sensitivity": 1.0,          # câmera normal (sem mirar)
		"sensitivity_ads": 1.0,      # mira de ferro / ponto (o zoom já é compensado)
		"sensitivity_scope": 1.0,    # lunetas (2x, 4x, 8x)
		"gyroscope": "desligado",    # desligado / so_mirando / sempre
		"gyro_sensitivity": 1.0,
		"vibration": true,
		"left_fire_button": true,    # segundo botão de tiro no lado esquerdo
	},
}

var _file := ConfigFile.new()


func _ready() -> void:
	Controles.setup_actions()
	load_config()


## Lê o arquivo do disco. Se não existir, cria com os padrões.
func load_config() -> void:
	var err := _file.load(FILE_PATH)
	if err != OK:
		print("[Config] Nenhuma configuração salva; usando padrões.")
		_apply_defaults()
		save_config()
	else:
		_apply_defaults()  # completa chaves novas que ainda não existiam no arquivo
	_apply_runtime_settings()


func save_config() -> void:
	var err := _file.save(FILE_PATH)
	if err != OK:
		push_error("[Config] Falha ao salvar configurações (erro %d)." % err)


func get_value(section: String, key: String, fallback: Variant = null) -> Variant:
	return _file.get_value(section, key, fallback)


func set_value(section: String, key: String, value: Variant, save_now := true) -> void:
	_file.set_value(section, key, value)
	if save_now:
		save_config()
	_apply_runtime_settings()


## Preenche só o que estiver faltando, sem sobrescrever escolhas do jogador.
func _apply_defaults() -> void:
	for section in DEFAULTS:
		for key in DEFAULTS[section]:
			if not _file.has_section_key(section, key):
				_file.set_value(section, key, DEFAULTS[section][key])


## Aplica na hora as opções que afetam o motor (ex.: limite de FPS).
func _apply_runtime_settings() -> void:
	Engine.max_fps = int(get_value("video", "fps_limit", 60))
