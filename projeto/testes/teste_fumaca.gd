extends SceneTree
## Teste de fumaça (smoke test): abre a menu, roda alguns quadros e sai.
## Rodar: ferramentas\rodar_testes.bat  (ou godot --headless --path projeto -s res://testes/teste_fumaca.gd)
## Código de saída 0 = passou; 1 = falhou.

const FRAMES_TO_RUN := 30
var _frames := 0
var _failed := false


func _initialize() -> void:
	var scene: PackedScene = load("res://cenas/principal/menu.tscn")
	if scene == null:
		_fail("Não carregou cenas/principal/menu.tscn")
		return
	root.add_child(scene.instantiate())


func _process(_delta: float) -> bool:
	_frames += 1
	if _failed:
		return true
	if _frames < FRAMES_TO_RUN:
		return false
	_check_autoloads()
	if not _failed:
		print("[Teste] PASSOU: menu rodou %d quadros e os 6 autoloads existem." % _frames)
		quit(0)
	return true


func _check_autoloads() -> void:
	for autoload_name in ["Config", "Eventos", "Rede", "GameState", "Dados", "Audio"]:
		if root.get_node_or_null(autoload_name) == null:
			_fail("Autoload ausente: %s" % autoload_name)
			return


func _fail(msg: String) -> void:
	_failed = true
	push_error("[Teste] FALHOU: " + msg)
	quit(1)
