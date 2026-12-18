class_name Controles
extends RefCounted
## Cria as ações de entrada (teclado/mouse no PC e controle Bluetooth).
## Os botões de toque da tela do celular ficam em scripts/ui/touch_controls.gd.
##
## Teclado: WASD andar | Shift correr | Espaço pular | C agachar | Z deitar
##          Mouse esq. atirar | Mouse dir. mirar | R recarregar | Q/E inclinar
##          1/2/3 escolher arma | roda do mouse trocar | Esc pausa
## Controle: analógico esq. andar | analógico dir. câmera | RT atirar | LT mirar
##           A pular | B agachar | Y trocar arma | X recarregar | L3 correr
##           LB/RB inclinar | Start pausa

## ação -> lista de eventos
static func _definitions() -> Dictionary:
	return {
		"mover_frente": [_key(KEY_W), _axis(JOY_AXIS_LEFT_Y, -1.0)],
		"mover_tras": [_key(KEY_S), _axis(JOY_AXIS_LEFT_Y, 1.0)],
		"mover_esquerda": [_key(KEY_A), _axis(JOY_AXIS_LEFT_X, -1.0)],
		"mover_direita": [_key(KEY_D), _axis(JOY_AXIS_LEFT_X, 1.0)],
		"olhar_cima": [_axis(JOY_AXIS_RIGHT_Y, -1.0)],
		"olhar_baixo": [_axis(JOY_AXIS_RIGHT_Y, 1.0)],
		"olhar_esquerda": [_axis(JOY_AXIS_RIGHT_X, -1.0)],
		"olhar_direita": [_axis(JOY_AXIS_RIGHT_X, 1.0)],
		"correr": [_key(KEY_SHIFT), _joy(JOY_BUTTON_LEFT_STICK)],
		"pular": [_key(KEY_SPACE), _joy(JOY_BUTTON_A)],
		"agachar": [_key(KEY_C), _joy(JOY_BUTTON_B)],
		"deitar": [_key(KEY_Z)],
		"atirar": [_mouse(MOUSE_BUTTON_LEFT), _axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)],
		"mirar": [_mouse(MOUSE_BUTTON_RIGHT), _axis(JOY_AXIS_TRIGGER_LEFT, 1.0)],
		"recarregar": [_key(KEY_R), _joy(JOY_BUTTON_X)],
		"trocar_arma": [_mouse(MOUSE_BUTTON_WHEEL_UP), _joy(JOY_BUTTON_Y)],
		"arma_1": [_key(KEY_1)],
		"arma_2": [_key(KEY_2)],
		"arma_3": [_key(KEY_3)],
		"inclinar_esquerda": [_key(KEY_Q), _joy(JOY_BUTTON_LEFT_SHOULDER)],
		"inclinar_direita": [_key(KEY_E), _joy(JOY_BUTTON_RIGHT_SHOULDER)],
		"pausa": [_key(KEY_ESCAPE), _joy(JOY_BUTTON_START)],
	}


static func setup_actions() -> void:
	# No celular, o Android transforma cada toque em "clique de mouse" (para os menus
	# funcionarem). Se o clique estivesse ligado a ATIRAR, mexer o joystick atiraria.
	# Por isso, no celular, os botões do mouse ficam fora das ações do jogo.
	var skip_mouse := OS.has_feature("mobile")
	var defs := _definitions()
	for action in defs:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)
		for ev in defs[action]:
			if skip_mouse and ev is InputEventMouseButton:
				continue
			InputMap.action_add_event(action, ev)


static func _key(code: Key) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	return ev


static func _mouse(button: MouseButton) -> InputEventMouseButton:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	return ev


static func _joy(button: JoyButton) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	return ev


static func _axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	return ev
