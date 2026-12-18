class_name UITheme
extends RefCounted
## Tema visual simples para os menus: letras grandes (tela de 6") e cores do sertão.

static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 26
	var normal := _box(Color(0.25, 0.13, 0.08, 0.92))
	var hover := _box(Color(0.55, 0.25, 0.14, 0.95))
	var pressed := _box(Color(0.75, 0.45, 0.15, 0.95))
	for cls in ["Button", "OptionButton", "CheckButton"]:
		theme.set_stylebox("normal", cls, normal)
		theme.set_stylebox("hover", cls, hover)
		theme.set_stylebox("pressed", cls, pressed)
		theme.set_stylebox("focus", cls, StyleBoxEmpty.new())
		theme.set_color("font_color", cls, Color(0.97, 0.93, 0.85))
	theme.set_stylebox("panel", "PanelContainer", _box(Color(0.08, 0.05, 0.04, 0.88)))
	theme.set_constant("separation", "VBoxContainer", 14)
	return theme


static func _box(color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(14)
	return sb
