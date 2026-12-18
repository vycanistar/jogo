extends Node3D
## Campo de treino (Fase 1): blockout em cubos montado por código.
##  - Estande de tiro: alvos a 10, 25, 50, 100 e 150 m (alguns se movem)
##  - Pista de movimento (esquerda): caixas para vault, túneis, rampas e torre de 6 m
##  - Área de cobertura (direita): muros para treinar inclinar
## Monta também o jogador, HUD, controles de toque e menu de pausa.

const PLAYER_SCENE := preload("res://cenas/jogador/jogador.tscn")
const COLORS := {
	"terra": Color(0.55, 0.3, 0.18),
	"concreto": Color(0.6, 0.6, 0.58),
	"madeira": Color(0.55, 0.38, 0.2),
	"metal": Color(0.38, 0.42, 0.45),
	"marca": Color(0.9, 0.85, 0.7),
}

var _materials := {}
var _checker: ImageTexture
var player: Player


func _ready() -> void:
	_checker = _make_checker_texture()
	_build_environment()
	_build_ground_and_walls()
	_build_shooting_range()
	_build_movement_course()
	_build_cover_area()
	_spawn_player()
	_build_ui()


# ---------------------------------------------------------------------------
# Ambiente: céu, sol com sombra (2 cascatas, padrão mobile) e neblina leve
# ---------------------------------------------------------------------------
func _build_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.32, 0.55, 0.85)
	sky_mat.sky_horizon_color = Color(0.93, 0.8, 0.6)
	sky_mat.ground_horizon_color = Color(0.8, 0.6, 0.42)
	sky_mat.ground_bottom_color = Color(0.45, 0.25, 0.15)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.85
	env.fog_enabled = true
	env.fog_light_color = Color(0.9, 0.8, 0.65)
	env.fog_density = 0.0025
	env.fog_sky_affect = 0.3
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)


# ---------------------------------------------------------------------------
# Chão e muros externos
# ---------------------------------------------------------------------------
func _build_ground_and_walls() -> void:
	_box("Chao", Vector3(80, 1, 230), Vector3(0, -0.5, -95), "terra")
	_box("MuroFundo", Vector3(80, 8, 1), Vector3(0, 4, -210.5), "concreto")
	_box("MuroTras", Vector3(80, 4, 1), Vector3(0, 2, 20.5), "concreto")
	_box("MuroEsq", Vector3(1, 4, 230), Vector3(-40.5, 2, -95), "concreto")
	_box("MuroDir", Vector3(1, 4, 230), Vector3(40.5, 2, -95), "concreto")
	_sign("CAMPO DE TREINO\nAlvos: 10 / 25 / 50 / 100 / 150 m\nEsquerda: pista de movimento | Direita: coberturas",
		Vector3(0, 3.2, 6), 0.012, 180.0)


# ---------------------------------------------------------------------------
# Estande de tiro (corredor central, olhando para -Z)
# ---------------------------------------------------------------------------
func _build_shooting_range() -> void:
	_box("LinhaDeTiro", Vector3(16, 0.02, 0.3), Vector3(0, 0.01, -2), "marca")
	_box("Bancada", Vector3(6, 1.0, 0.6), Vector3(0, 0.5, -3), "madeira")
	for dist in [10, 25, 50, 100, 150]:
		var z := -float(dist)
		_box("Placa_%d" % dist, Vector3(0.1, 1.2, 0.1), Vector3(-9, 0.6, z), "madeira")
		_sign("%d m" % dist, Vector3(-9, 1.6, z), 0.02)
		_box("Marca_%d" % dist, Vector3(18, 0.02, 0.15), Vector3(0, 0.01, z), "marca")
		for x in [-4.0, 0.0, 4.0]:
			_dummy(Vector3(x, 0, z))
	# Alvos em movimento (lado a lado)
	_dummy(Vector3(7, 0, -25), 2.5, 1.2)
	_dummy(Vector3(7, 0, -50), 3.0, 0.9)
	_dummy(Vector3(7, 0, -100), 3.0, 0.7)
	# Pequenas coberturas no meio do estande (para testar acerto parcial)
	_box("Mureta25", Vector3(2, 1.0, 0.3), Vector3(-4, 0.5, -23.5), "concreto")
	_box("Mureta50", Vector3(2, 1.3, 0.3), Vector3(4, 0.65, -48.5), "madeira")


func _dummy(pos: Vector3, amplitude := 0.0, speed := 1.0) -> void:
	var d := TargetDummy.new()
	d.move_amplitude = amplitude
	d.move_speed = speed
	d.position = pos
	d.rotation_degrees.y = 0.0   # o boneco olha para +Z (para o jogador)
	add_child(d)


# ---------------------------------------------------------------------------
# Pista de movimento (lado esquerdo, x negativo)
# ---------------------------------------------------------------------------
func _build_movement_course() -> void:
	var x := -24.0
	# Caixas para vault: 0,5 / 0,9 / 1,2 m (pula por cima) e 1,6 m (não dá)
	var heights := [0.5, 0.9, 1.2, 1.6]
	for i in heights.size():
		var h: float = heights[i]
		var z := -8.0 - i * 6.0
		_box("Vault_%.1f" % h, Vector3(3, h, 1.0), Vector3(x, h * 0.5, z), "madeira")
		_sign("%.1f m%s" % [h, "" if h <= 1.2 else " (alto demais)"], Vector3(x, h + 0.6, z), 0.008)
	# Túnel para agachar (teto a 1,4 m) e para deitar (teto a 0,9 m)
	_tunnel("TunelAgachar", Vector3(x, 0, -40), 1.4, "AGACHE (1,4 m)")
	_tunnel("TunelDeitar", Vector3(x, 0, -52), 0.9, "DEITE (0,9 m)")
	# Rampa até plataforma de 3 m e torre de 6 m (teste de dano de queda > 4 m)
	_ramp("Rampa1", Vector3(-32, 0, -62), 3.0, 7.0)
	_box("Plataforma3m", Vector3(6, 0.4, 6), Vector3(-32, 2.8, -72), "metal")
	_ramp("Rampa2", Vector3(-32, 3.0, -75), 3.0, 7.0)
	_box("Torre6m", Vector3(6, 0.4, 6), Vector3(-32, 5.8, -85), "metal")
	_box("TorreBase", Vector3(6, 5.6, 6), Vector3(-32, 2.8, -85), "concreto")
	_sign("6 m — pular daqui tira vida", Vector3(-32, 7.0, -85), 0.01)


func _tunnel(node_name: String, base: Vector3, ceiling: float, label: String) -> void:
	var length := 8.0
	_box(node_name + "_Teto", Vector3(3, 0.3, length), base + Vector3(0, ceiling + 0.15, -length * 0.5), "concreto")
	_box(node_name + "_ParedeE", Vector3(0.3, ceiling + 0.3, length), base + Vector3(-1.65, (ceiling + 0.3) * 0.5, -length * 0.5), "concreto")
	_box(node_name + "_ParedeD", Vector3(0.3, ceiling + 0.3, length), base + Vector3(1.65, (ceiling + 0.3) * 0.5, -length * 0.5), "concreto")
	_sign(label, base + Vector3(0, ceiling + 0.8, 0.2), 0.008)


## Rampa que sobe "rise" metros ao longo de "run" metros na direção -Z.
func _ramp(node_name: String, start: Vector3, rise: float, run: float) -> void:
	var length := sqrt(rise * rise + run * run)
	var angle := atan2(rise, run)
	var center := start + Vector3(0, rise * 0.5, -run * 0.5)
	var body := _box(node_name, Vector3(4, 0.3, length), center, "metal")
	body.rotation.x = angle


# ---------------------------------------------------------------------------
# Área de coberturas (lado direito, x positivo)
# ---------------------------------------------------------------------------
func _build_cover_area() -> void:
	for i in 4:
		var z := -10.0 - i * 9.0
		_box("Cobertura_%d" % i, Vector3(1.2, 2.2, 3.0), Vector3(20 + (i % 2) * 6.0, 1.1, z), "concreto")
		_box("Caixote_%d" % i, Vector3(1.2, 1.2, 1.2), Vector3(26 - (i % 2) * 6.0, 0.6, z - 3.0), "madeira")
	_sign("Use INCLINAR (< >) atrás dos muros", Vector3(23, 3, -6), 0.01)
	for z in [-15.0, -30.0]:
		_dummy(Vector3(30, 0, z))


# ---------------------------------------------------------------------------
# Jogador e interface
# ---------------------------------------------------------------------------
func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 0.05, 0)
	add_child(player)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := HUD.new()
	layer.add_child(hud)
	var touch := TouchControls.new()
	touch.visible = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	layer.add_child(touch)
	var pause := PauseMenu.new()
	layer.add_child(pause)
	pause.player = player
	if player.weapon.weapons.is_empty():   # as armas ficam prontas um quadro depois
		await player.weapon.weapon_changed
	hud.bind(player)
	touch.player = player
	player.pause_requested.connect(pause.open)


# ---------------------------------------------------------------------------
# Peças de construção
# ---------------------------------------------------------------------------
func _box(node_name: String, size: Vector3, center: Vector3, material_key: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = center
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mesh.mesh = bm
	mesh.material_override = _material(material_key)
	body.add_child(mesh)
	var shape := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	shape.shape = bs
	body.add_child(shape)
	add_child(body)
	return body


func _sign(text: String, pos: Vector3, pixel := 0.01, yaw_deg := 0.0, flat := false) -> void:
	var lbl := Label3D.new()
	lbl.text = text
	lbl.pixel_size = pixel
	lbl.font_size = 64
	lbl.outline_size = 12
	lbl.position = pos
	if flat:
		lbl.rotation_degrees = Vector3(-90, 0, 0)   # deitado no chão
	else:
		lbl.rotation_degrees.y = yaw_deg
		lbl.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	add_child(lbl)


## Material com textura quadriculada projetada no mundo (dá noção de distância e velocidade).
func _material(key: String) -> StandardMaterial3D:
	if not _materials.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = COLORS[key]
		m.albedo_texture = _checker
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * 0.5          # quadrados de 1 m
		m.roughness = 0.35 if key == "metal" else 0.9
		m.metallic = 0.5 if key == "metal" else 0.0
		_materials[key] = m
	return _materials[key]


func _make_checker_texture() -> ImageTexture:
	var size := 64
	var img := Image.create(size, size, true, Image.FORMAT_RGB8)
	for y in size:
		for x in size:
			var light := ((x / 32) + (y / 32)) % 2 == 0
			var v := 1.0 if light else 0.82
			if x % 32 == 0 or y % 32 == 0:
				v = 0.7   # linha fina
			img.set_pixel(x, y, Color(v, v, v))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
