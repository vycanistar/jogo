class_name PauseMenu
extends Control
## Menu de pausa com as configurações principais (salvas em user://config.cfg).

signal resumed

var player: Player
var _gyro_options := ["desligado", "so_mirando", "sempre"]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # funciona com o jogo pausado
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UITheme.build()
	visible = false
	_build()


func open() -> void:
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close() -> void:
	visible = false
	get_tree().paused = false
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if player:
		player.refresh_settings()
	resumed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pausa"):
		close()
		get_viewport().set_input_as_handled()


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.55)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 640)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	add_child(panel)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)

	var title := Label.new()
	title.text = "PAUSA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	box.add_child(title)

	_add_button(box, "CONTINUAR", close)
	_add_slider(box, "Sensibilidade (câmera)", "controles", "sensitivity", 0.2, 3.0, 0.05)
	_add_slider(box, "Sensibilidade (mirando)", "controles", "sensitivity_ads", 0.2, 3.0, 0.05)
	_add_slider(box, "Sensibilidade (luneta)", "controles", "sensitivity_scope", 0.2, 3.0, 0.05)
	_add_slider(box, "Campo de visão (FOV)", "video", "fov", 65.0, 100.0, 1.0)
	_add_gyro(box)
	_add_check(box, "Balanço da câmera (head bob)", "video", "head_bob")
	_add_check(box, "Mostrar FPS", "video", "show_fps")
	_add_check(box, "Botão de tiro esquerdo", "controles", "left_fire_button")
	_add_check(box, "Vibração ao atirar", "controles", "vibration")
	_add_button(box, "VOLTAR AO MENU", func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://cenas/principal/menu.tscn"))


func _add_button(parent: Control, text: String, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 64
	b.pressed.connect(action)
	parent.add_child(b)


func _add_slider(parent: Control, text: String, section: String, key: String, min_v: float, max_v: float, step: float) -> void:
	var lbl := Label.new()
	parent.add_child(lbl)
	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step
	slider.custom_minimum_size.y = 44
	slider.value = float(Config.get_value(section, key, min_v))
	var refresh := func(v: float) -> void: lbl.text = "%s: %s" % [text, ("%d" % v) if step >= 1.0 else ("%.2f" % v)]
	refresh.call(slider.value)
	slider.value_changed.connect(func(v: float) -> void:
		refresh.call(v)
		Config.set_value(section, key, v))
	parent.add_child(slider)


func _add_check(parent: Control, text: String, section: String, key: String) -> void:
	var c := CheckButton.new()
	c.text = text
	c.button_pressed = bool(Config.get_value(section, key, true))
	c.toggled.connect(func(on: bool) -> void: Config.set_value(section, key, on))
	parent.add_child(c)


func _add_gyro(parent: Control) -> void:
	var lbl := Label.new()
	lbl.text = "Giroscópio"
	parent.add_child(lbl)
	var opt := OptionButton.new()
	for name in ["Desligado", "Só mirando", "Sempre"]:
		opt.add_item(name)
	opt.selected = maxi(0, _gyro_options.find(Config.get_value("controles", "gyroscope", "desligado")))
	opt.item_selected.connect(func(i: int) -> void: Config.set_value("controles", "gyroscope", _gyro_options[i]))
	parent.add_child(opt)
