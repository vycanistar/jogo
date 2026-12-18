class_name TouchControls
extends Control
## Controles de toque do celular (multitoque):
##  - Joystick flutuante: toque em qualquer lugar da parte esquerda da tela.
##    Empurrar até a borda (para frente) = correr.
##  - Arrastar na parte direita = girar a câmera / mirar.
##  - Botões desenhados na tela (posições abaixo; o editor de HUD vem na Fase 8).

const JOY_RADIUS := 100.0
const JOY_ZONE := 0.42          # fração da largura da tela que é zona do joystick
const SPRINT_EDGE := 0.95
const COLOR_IDLE := Color(1, 1, 1, 0.22)
const COLOR_PRESSED := Color(1, 0.75, 0.3, 0.55)
const COLOR_BORDER := Color(1, 1, 1, 0.6)

## id, texto, canto da tela (br, bl, tr, tl), deslocamento, raio, tipo (hold, tap, toggle)
const BUTTONS := [
	["fire_r", "ATIRAR", "br", Vector2(-205, -265), 78, "hold"],
	["aim", "MIRAR", "br", Vector2(-75, -350), 50, "toggle"],
	["jump", "PULAR", "br", Vector2(-95, -110), 56, "tap"],
	["crouch", "AGACHAR", "br", Vector2(-225, -78), 46, "tap"],
	["prone", "DEITAR", "br", Vector2(-345, -72), 42, "tap"],
	["reload", "RECARR.", "br", Vector2(-375, -200), 45, "tap"],
	["switch", "ARMA", "tr", Vector2(-95, 185), 46, "tap"],
	["pause", "II", "tr", Vector2(-50, 50), 34, "tap"],
	["fire_l", "ATIRAR", "bl", Vector2(110, -420), 56, "hold"],
	["sprint", "CORRER", "bl", Vector2(265, -440), 44, "toggle"],
	["lean_l", "<", "tl", Vector2(350, 48), 34, "hold"],
	["lean_r", ">", "tl", Vector2(445, 48), 34, "hold"],
]

var player: Player
var _touch_roles := {}          # índice do dedo -> "joy" / "look" / id do botão
var _pressed := {}              # id do botão -> true enquanto pressionado
var _toggled := {}              # id do botão -> estado ligado/desligado
var _joy_center := Vector2.ZERO
var _joy_knob := Vector2.ZERO
var _joy_active := false
var _font: Font


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = ThemeDB.fallback_font


func _input(event: InputEvent) -> void:
	if player == null or not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_on_touch_down(event.index, event.position)
		else:
			_on_touch_up(event.index)
		queue_redraw()
	elif event is InputEventScreenDrag:
		_on_drag(event.index, event.position, event.relative)


func _on_touch_down(index: int, pos: Vector2) -> void:
	var button_id := _button_at(pos)
	if button_id != "":
		if not _button_enabled(button_id):
			return
		_touch_roles[index] = button_id
		_press_button(button_id)
		return
	if pos.x < size.x * JOY_ZONE:
		_touch_roles[index] = "joy"
		_joy_active = true
		_joy_center = pos
		_joy_knob = pos
	else:
		_touch_roles[index] = "look"


func _on_touch_up(index: int) -> void:
	var role: String = _touch_roles.get(index, "")
	_touch_roles.erase(index)
	if role == "joy":
		_joy_active = false
		player.input_state.touch_move = Vector2.ZERO
		_toggled["sprint"] = false   # soltou o joystick: desliga o "correr" travado
		_update_sprint()
	elif role != "" and role != "look":
		_release_button(role)


func _on_drag(index: int, pos: Vector2, relative: Vector2) -> void:
	var role: String = _touch_roles.get(index, "")
	if role == "joy":
		var offset := (pos - _joy_center).limit_length(JOY_RADIUS)
		_joy_knob = _joy_center + offset
		player.input_state.touch_move = Vector2(offset.x, -offset.y) / JOY_RADIUS
		_update_sprint()
		queue_redraw()
	elif role == "look":
		player.input_state.look_pixels += relative


func _update_sprint() -> void:
	var move := player.input_state.touch_move
	var at_edge := move.length() >= SPRINT_EDGE and move.y > 0.7
	player.input_state.touch_sprint = at_edge or _toggled.get("sprint", false)


func _press_button(id: String) -> void:
	_pressed[id] = true
	var s := player.input_state
	match id:
		"fire_r", "fire_l": s.touch_fire = true
		"aim":
			_toggled["aim"] = not _toggled.get("aim", false)
			s.touch_aim = _toggled["aim"]
		"sprint":
			_toggled["sprint"] = not _toggled.get("sprint", false)
			_update_sprint()
		"jump": s.jump_pressed = true
		"crouch": s.crouch_pressed = true
		"prone": s.prone_pressed = true
		"reload": s.reload_pressed = true
		"switch":
			s.switch_pressed = true
			_toggled["aim"] = false
			s.touch_aim = false
		"pause": s.pause_pressed = true
		"lean_l": s.touch_lean = -1
		"lean_r": s.touch_lean = 1


func _release_button(id: String) -> void:
	_pressed.erase(id)
	var s := player.input_state
	match id:
		"fire_r", "fire_l":
			s.touch_fire = _pressed.has("fire_r") or _pressed.has("fire_l")
		"lean_l", "lean_r":
			s.touch_lean = 0


func _button_enabled(id: String) -> bool:
	if id == "fire_l":
		return Config.get_value("controles", "left_fire_button", true)
	return true


func _button_center(def: Array) -> Vector2:
	var offset: Vector2 = def[3]
	match def[2]:
		"br": return Vector2(size.x + offset.x, size.y + offset.y)
		"bl": return Vector2(offset.x, size.y + offset.y)
		"tr": return Vector2(size.x + offset.x, offset.y)
		_: return offset


func _button_at(pos: Vector2) -> String:
	for def in BUTTONS:
		if not _button_enabled(def[0]):
			continue
		var radius: float = def[4]
		if pos.distance_to(_button_center(def)) <= radius * 1.15:  # área de toque um pouco maior
			return def[0]
	return ""


func _process(_delta: float) -> void:
	# Mantém o botão MIRAR coerente se a arma saiu da mira sozinha (troca de arma).
	if player and _toggled.get("aim", false) != player.input_state.touch_aim:
		_toggled["aim"] = player.input_state.touch_aim
	queue_redraw()


func _draw() -> void:
	# Joystick
	var base := _joy_center if _joy_active else Vector2(200, size.y - 200)
	draw_circle(base, JOY_RADIUS, Color(1, 1, 1, 0.08 if not _joy_active else 0.15))
	draw_arc(base, JOY_RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.35), 3.0, true)
	var knob := _joy_knob if _joy_active else base
	var sprinting := player != null and player.input_state.touch_sprint
	draw_circle(knob, 38, COLOR_PRESSED if sprinting else Color(1, 1, 1, 0.4))
	# Botões
	for def in BUTTONS:
		var id: String = def[0]
		if not _button_enabled(id):
			continue
		var center := _button_center(def)
		var radius: float = def[4]
		var active: bool = _pressed.has(id) or _toggled.get(id, false)
		draw_circle(center, radius, COLOR_PRESSED if active else COLOR_IDLE)
		draw_arc(center, radius, 0, TAU, 40, COLOR_BORDER, 2.5, true)
		var font_size := 20 if radius >= 50 else 16
		var label: String = def[1]
		var text_size := _font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		draw_string(_font, center + Vector2(-text_size.x * 0.5, font_size * 0.35), label,
			HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color(1, 1, 1, 0.95))
