class_name HUD
extends Control
## Interface da partida: mira dinâmica, hitmarker, luneta, vida, estamina,
## munição, arma, postura, barra de recarga e FPS.

const HITMARKER_TIME := 0.25
const KILLMARKER_TIME := 0.45

var player: Player
var _hit_timer := 0.0
var _hit_kind := ""
var _font: Font

var _ammo_label: Label
var _weapon_label: Label
var _stance_label: Label
var _fps_label: Label
var _info_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = ThemeDB.fallback_font
	_ammo_label = _make_label(40, HORIZONTAL_ALIGNMENT_RIGHT)
	_weapon_label = _make_label(22, HORIZONTAL_ALIGNMENT_RIGHT)
	_stance_label = _make_label(20, HORIZONTAL_ALIGNMENT_LEFT)
	_fps_label = _make_label(18, HORIZONTAL_ALIGNMENT_LEFT)
	_info_label = _make_label(24, HORIZONTAL_ALIGNMENT_CENTER)


func bind(p: Player) -> void:
	player = p
	p.weapon.ammo_changed.connect(func(mag: int, reserve: int) -> void: _ammo_label.text = "%d / %d" % [mag, reserve])
	p.weapon.weapon_changed.connect(func(data: WeaponData) -> void: _weapon_label.text = data.display_name)
	p.weapon.hit_confirmed.connect(_on_hit)
	p.stance_changed.connect(func(_s: int) -> void: _update_stance())
	p.died.connect(func() -> void: _show_info("Você morreu — voltando..."))
	p.health_changed.connect(func(h: float) -> void:
		if h < Player.MAX_HEALTH and h > 0.0:
			_show_info("Dano de queda!"))
	_update_stance()
	_weapon_label.text = p.weapon.data.display_name
	_ammo_label.text = "%d / %d" % [p.weapon.mags[p.weapon.current], p.weapon.reserves[p.weapon.current]]


func _make_label(font_size: int, align: HorizontalAlignment) -> Label:
	var lbl := Label.new()
	lbl.horizontal_alignment = align
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", 6)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)
	return lbl


func _show_info(text: String) -> void:
	_info_label.text = text
	_info_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.5)
	tw.tween_property(_info_label, "modulate:a", 0.0, 0.5)


func _update_stance() -> void:
	_stance_label.text = ["EM PÉ", "AGACHADO", "DEITADO"][player.stance]


func _on_hit(kind: String, _damage: float) -> void:
	_hit_kind = kind
	_hit_timer = KILLMARKER_TIME if kind == "abate" else HITMARKER_TIME


func _process(delta: float) -> void:
	_hit_timer = maxf(0.0, _hit_timer - delta)
	# Posições (a tela do celular pode ter proporções diferentes)
	_ammo_label.position = Vector2(size.x - 420, 18)
	_ammo_label.size = Vector2(320, 50)
	_weapon_label.position = Vector2(size.x - 420, 66)
	_weapon_label.size = Vector2(320, 30)
	_stance_label.position = Vector2(24, 92)
	_fps_label.position = Vector2(24, 118)
	_info_label.position = Vector2(0, size.y * 0.3)
	_info_label.size = Vector2(size.x, 40)
	_fps_label.visible = Config.get_value("video", "show_fps", true)
	if _fps_label.visible:
		_fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	queue_redraw()


func _draw() -> void:
	if player == null or player.weapon.weapons.is_empty():
		return
	var center := size * 0.5
	var weapon := player.weapon
	if weapon.is_scoped():
		_draw_scope(center)
	else:
		_draw_crosshair(center, weapon)
	_draw_hitmarker(center)
	_draw_bars()
	if weapon.state == WeaponController.State.RELOADING:
		var w := 220.0
		var rect := Rect2(center.x - w * 0.5, center.y + 70, w, 10)
		draw_rect(rect, Color(0, 0, 0, 0.5))
		draw_rect(Rect2(rect.position, Vector2(w * weapon.reload_progress(), 10)), Color(1, 0.8, 0.3, 0.9))
		_draw_text_centered("RECARREGANDO", Vector2(center.x, center.y + 105), 18)


## Mira com 4 traços: a distância entre eles mostra a dispersão real.
func _draw_crosshair(center: Vector2, weapon: WeaponController) -> void:
	if weapon.aim_progress > 0.6:
		draw_circle(center, 2.5, Color(1, 1, 1, 0.9))   # mirando: só um ponto
		return
	var cam := player.camera
	var gap := tan(deg_to_rad(weapon.current_spread())) / tan(deg_to_rad(cam.fov * 0.5)) * size.y * 0.5
	gap = maxf(gap, 5.0)
	var color := Color(1, 1, 1, 0.9)
	var len := 12.0
	for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var a: Vector2 = center + dir * gap
		draw_line(a + dir * 1.0, a + dir * len, Color(0, 0, 0, 0.6), 4.0)
		draw_line(a, a + dir * len, color, 2.0)
	draw_circle(center, 1.5, color)


## Luneta: fundo preto com círculo transparente, retículo e marcas de queda de bala.
func _draw_scope(center: Vector2) -> void:
	var r := size.y * 0.46
	var black := Color(0, 0, 0, 1)
	draw_rect(Rect2(0, 0, center.x - r, size.y), black)
	draw_rect(Rect2(center.x + r, 0, size.x - center.x - r, size.y), black)
	# Anel grosso nas bordas do círculo para "fechar" os cantos
	draw_arc(center, r + size.y * 0.25, 0, TAU, 96, black, size.y * 0.5, true)
	draw_line(center + Vector2(-r, 0), center + Vector2(r, 0), black, 1.5)
	draw_line(center + Vector2(0, -r), center + Vector2(0, r), black, 1.5)
	for i in range(1, 5):   # marcas abaixo do centro para compensar a queda em longas distâncias
		var y := center.y + i * r * 0.08
		draw_line(Vector2(center.x - 10 + i, y), Vector2(center.x + 10 - i, y), black, 2.0)


func _draw_hitmarker(center: Vector2) -> void:
	if _hit_timer <= 0.0:
		return
	var color := Color.WHITE
	var len := 9.0
	match _hit_kind:
		"cabeca": color = Color(1, 0.85, 0.1)
		"abate":
			color = Color(1, 0.2, 0.15)
			len = 14.0
	var total := KILLMARKER_TIME if _hit_kind == "abate" else HITMARKER_TIME
	color.a = clampf(_hit_timer / total * 1.5, 0.0, 1.0)
	for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var dir: Vector2 = d.normalized()
		draw_line(center + dir * 8.0, center + dir * (8.0 + len), color, 3.0)


func _draw_bars() -> void:
	var x := 24.0
	var w := 260.0
	# Vida
	draw_rect(Rect2(x, 22, w, 22), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(x, 22, w * player.health / Player.MAX_HEALTH, 22), Color(0.85, 0.2, 0.15, 0.9))
	_draw_text(" VIDA %d" % ceili(player.health), Vector2(x + 4, 40), 16)
	# Estamina
	draw_rect(Rect2(x, 52, w, 12), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(x, 52, w * player.stamina / Player.STAMINA_MAX, 12), Color(0.95, 0.8, 0.3, 0.9))


func _draw_text(text: String, pos: Vector2, font_size: int) -> void:
	draw_string_outline(_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color.BLACK)
	draw_string(_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)


func _draw_text_centered(text: String, pos: Vector2, font_size: int) -> void:
	var w := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	_draw_text(text, pos - Vector2(w * 0.5, 0), font_size)
