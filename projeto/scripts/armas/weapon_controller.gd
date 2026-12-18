class_name WeaponController
extends Node3D
## Controla as armas do jogador: tiro, recuo, dispersão, recarga, troca, mira,
## hitscan + projétil e efeitos (som, flash, marca de bala, hitmarker).
## Fica como filho da câmera. O Player chama tick() a cada quadro de física.

signal weapon_changed(data: WeaponData)
signal ammo_changed(mag: int, reserve: int)
signal hit_confirmed(kind: String, damage: float)   # kind: hit / cabeca / abate
signal shot_fired(data: WeaponData)
signal reload_started(duration: float)

enum State { READY, DRAWING, RELOADING, CYCLING }

const LOADOUT := [
	"res://dados/armas/p9_cangaco.tres",
	"res://dados/armas/fa7_jagunco.tres",
	"res://dados/armas/sr90_gaviao.tres",
]
const HIP_POSITION := Vector3(0.2, -0.2, -0.46)
const SIGHT_HEIGHT := 0.06         # altura da massa de mira: a ponta fica no centro da tela ao mirar
const PRONE_RECOIL := 0.7          # deitado: −30% de recuo
const STANCE_SPREAD := [1.0, 0.75, 0.55]   # em pé, agachado, deitado
const MOVE_SPREAD := 1.5           # andando a 100% soma +150% na dispersão
const AIR_SPREAD := 4.0            # no ar: 4× a dispersão
const PATTERN_RESET := 0.3         # segundos sem atirar para reiniciar o padrão de recuo
const DECAL_MAX := 50
const DECAL_LIFETIME := 20.0
const HIT_MASK := 1 | Hitbox.LAYER_HITBOX

var player: Node                   # precisa de: add_recoil(), get_exclude_rids()
var camera: Camera3D
var projectiles: ProjectileSim
var infinite_reserve := true       # campo de treino: munição reserva nunca acaba

var weapons: Array[WeaponData] = []
var mags: Array[int] = []
var reserves: Array[int] = []
var current := 0
var state := State.DRAWING
var state_timer := 0.0
var reload_total := 1.0
var aim_progress := 0.0            # 0 = sem mirar, 1 = mirando
var bloom := 0.0                   # abertura extra da mira por tiros seguidos
var shot_index := 0
var time_since_shot := 99.0
var bob_offset := Vector3.ZERO     # balanço vindo do Player

var _ctx := {"fire": false, "aim": false, "moving": 0.0, "airborne": false, "stance": 0, "sprinting": false}
var _cooldown := 0.0
var _trigger_was_down := false
var _auto_reload := false
var _reload_sound_done := false
var _bolt_sound_done := true
var _kick := 0.0
var _flash_timer := 0.0
var _models: Array[Node3D] = []
var _flashes: Array[MeshInstance3D] = []
var _decals: Array[MeshInstance3D] = []
var _decal_times: Array[float] = []
var _decal_index := 0
var _decal_mesh: QuadMesh
var _rng := RandomNumberGenerator.new()


func setup(owner_player: Node, cam: Camera3D, sim: ProjectileSim) -> void:
	player = owner_player
	camera = cam
	projectiles = sim
	projectiles.projectile_hit.connect(_on_projectile_hit)
	for path in LOADOUT:
		var data: WeaponData = load(path)
		weapons.append(data)
		mags.append(data.mag_size)
		reserves.append(data.mag_size * data.reserve_mags)
		_build_model(data)
	_build_decal_pool()
	_rng.randomize()
	current = 1  # começa com o fuzil
	_select(current)


var data: WeaponData:
	get: return weapons[current]


# ---------------------------------------------------------------------------
# Ciclo principal (chamado pelo Player no _physics_process)
# ---------------------------------------------------------------------------
func tick(delta: float, ctx: Dictionary) -> void:
	_ctx = ctx
	_cooldown -= delta
	time_since_shot += delta
	state_timer -= delta
	_update_state()

	var want_aim: bool = ctx.aim and not ctx.sprinting and state != State.DRAWING
	aim_progress = move_toward(aim_progress, 1.0 if want_aim else 0.0, delta / data.ads_time)
	bloom = maxf(0.0, bloom - data.spread_recovery * delta)
	if time_since_shot > maxf(PATTERN_RESET, data.fire_interval() * 1.5):
		shot_index = 0

	if _auto_reload and _cooldown <= 0.0:
		_auto_reload = false
		start_reload()

	var fire: bool = ctx.fire
	if fire and state == State.READY and not ctx.sprinting and _cooldown <= 0.0:
		if data.fire_mode == WeaponData.FireMode.AUTO or not _trigger_was_down:
			_try_fire()
	_trigger_was_down = fire


func _update_state() -> void:
	match state:
		State.DRAWING:
			if state_timer <= 0.0:
				state = State.READY
		State.RELOADING:
			if not _reload_sound_done and state_timer <= reload_total * 0.35:
				_reload_sound_done = true
				Audio.play_2d("recarga_entrada", -4.0)
			if state_timer <= 0.0:
				_finish_reload()
		State.CYCLING:
			if not _bolt_sound_done and state_timer <= data.fire_interval() * 0.6:
				_bolt_sound_done = true
				Audio.play_2d("ferrolho", -4.0)
			if state_timer <= 0.0:
				state = State.READY


# ---------------------------------------------------------------------------
# Tiro
# ---------------------------------------------------------------------------
func _try_fire() -> void:
	var i := current
	if mags[i] <= 0:
		if not _trigger_was_down:
			Audio.play_2d("seco")
			start_reload()
		return
	mags[i] -= 1
	_cooldown = data.fire_interval()
	time_since_shot = 0.0

	var spread := current_spread()
	for p in data.pellets:
		_fire_pellet(spread)

	var recoil := data.recoil_for_shot(shot_index)
	if _ctx.stance == 2:
		recoil *= PRONE_RECOIL
	player.add_recoil(recoil)
	shot_index += 1
	bloom += data.spread_per_shot

	_play_shot_effects()
	shot_fired.emit(data)
	ammo_changed.emit(mags[i], reserves[i])

	if data.fire_mode == WeaponData.FireMode.BOLT and mags[i] > 0:
		state = State.CYCLING
		state_timer = data.fire_interval()
		_bolt_sound_done = false
	if mags[i] == 0:
		_auto_reload = true


## Dispersão atual em graus (também usada para desenhar a mira na tela).
func current_spread() -> float:
	var base := lerpf(data.spread_hip, data.spread_ads, aim_progress)
	var move_mult := AIR_SPREAD if _ctx.airborne else 1.0 + float(_ctx.moving) * MOVE_SPREAD
	var stance_mult: float = STANCE_SPREAD[int(_ctx.stance)]
	# Primeiro tiro mirado e parado é preciso (regra da Parte 6).
	if aim_progress >= 0.99 and float(_ctx.moving) < 0.05 and not _ctx.airborne and bloom <= 0.001:
		return 0.0
	return (base + bloom) * move_mult * stance_mult


func _fire_pellet(spread: float) -> void:
	var origin := camera.global_position
	var dir := _apply_spread(-camera.global_basis.z, spread)
	var exclude: Array[RID] = player.get_exclude_rids()
	var extra := {"weapon": data}

	if data.hitscan_range > 0.0:
		var to := origin + dir * data.hitscan_range
		var query := PhysicsRayQueryParameters3D.create(origin, to, HIT_MASK, exclude)
		query.collide_with_areas = true
		var result := get_world_3d().direct_space_state.intersect_ray(query)
		if not result.is_empty():
			_resolve_hit(result, origin.distance_to(result.position), data)
			return
		if data.hitscan_range >= 400.0:
			return  # pistola: errou o tiro, não precisa simular mais
		# Depois do trecho instantâneo, a bala continua como projétil (queda de bala).
		projectiles.spawn(to, dir * data.muzzle_velocity, data.hitscan_range, exclude, extra, false)
	else:
		projectiles.spawn(origin, dir * data.muzzle_velocity, 0.0, exclude, extra, true)


func _apply_spread(forward: Vector3, spread_deg: float) -> Vector3:
	if spread_deg <= 0.0:
		return forward
	var r := tan(deg_to_rad(spread_deg) * sqrt(_rng.randf()))  # distribuição uniforme no círculo
	var theta := _rng.randf() * TAU
	var right := camera.global_basis.x
	var up := camera.global_basis.y
	return (forward + right * r * cos(theta) + up * r * sin(theta)).normalized()


func _on_projectile_hit(result: Dictionary, bullet: Dictionary) -> void:
	_resolve_hit(result, bullet["distance"], bullet["weapon"])


func _resolve_hit(result: Dictionary, distance: float, weapon: WeaponData) -> void:
	var collider: Object = result.collider
	if collider is Hitbox:
		var hitbox := collider as Hitbox
		var target := hitbox.get_damage_owner()
		if target and not target.get("is_dead"):
			var dmg := DamageCalc.compute(weapon, hitbox.zone, distance)
			var killed: bool = target.apply_hit({
				"damage": dmg, "zone": hitbox.zone, "distance": distance,
				"position": result.position, "weapon_id": weapon.id,
			})
			var kind := "abate" if killed else ("cabeca" if hitbox.zone == "cabeca" else "hit")
			hit_confirmed.emit(kind, dmg)
			Audio.play_2d({"abate": "abate", "cabeca": "hit_cabeca"}.get(kind, "hit"), -2.0)
		return
	_spawn_decal(result.position, result.normal)
	Audio.play_3d("impacto", result.position, -8.0)


# ---------------------------------------------------------------------------
# Recarga e troca
# ---------------------------------------------------------------------------
func start_reload() -> void:
	var i := current
	if state == State.RELOADING or state == State.DRAWING:
		return
	if mags[i] >= data.mag_size or reserves[i] <= 0:
		return
	reload_total = data.reload_time_empty if mags[i] == 0 else data.reload_time
	state = State.RELOADING
	state_timer = reload_total
	_reload_sound_done = false
	Audio.play_2d("recarga_saida", -4.0)
	reload_started.emit(reload_total)


func _finish_reload() -> void:
	var i := current
	var take := mini(data.mag_size - mags[i], reserves[i])
	mags[i] += take
	reserves[i] -= take
	if infinite_reserve and reserves[i] <= 0:
		reserves[i] = data.mag_size * data.reserve_mags
	state = State.READY
	ammo_changed.emit(mags[i], reserves[i])


func reload_progress() -> float:
	if state != State.RELOADING:
		return 0.0
	return 1.0 - clampf(state_timer / reload_total, 0.0, 1.0)


func next_weapon() -> void:
	switch_to((current + 1) % weapons.size())


func switch_to(index: int) -> void:
	if index < 0 or index >= weapons.size() or index == current:
		return
	_select(index)


func _select(index: int) -> void:
	current = index
	state = State.DRAWING
	state_timer = data.draw_time
	aim_progress = 0.0
	bloom = 0.0
	shot_index = 0
	_cooldown = 0.0          # a espera da arma anterior (ex.: ferrolho) não passa para a nova
	_auto_reload = false
	for m in _models.size():
		_models[m].visible = m == current
	weapon_changed.emit(data)
	ammo_changed.emit(mags[current], reserves[current])


func is_scoped() -> bool:
	return data.has_scope and aim_progress > 0.9


# ---------------------------------------------------------------------------
# Visual da arma em primeira pessoa (caixas provisórias)
# ---------------------------------------------------------------------------
func _process(delta: float) -> void:
	if weapons.is_empty():
		return
	_kick = move_toward(_kick, 0.0, delta * 0.6)
	_flash_timer -= delta
	_flashes[current].visible = _flash_timer > 0.0

	var model := _models[current]
	var size := data.model_size
	var ads_pos := Vector3(0.0, -(size.y * 0.5 + SIGHT_HEIGHT), -0.42)
	var t := ease(aim_progress, -2.0)
	var pos := HIP_POSITION.lerp(ads_pos, t) + bob_offset * (1.0 - t * 0.85)
	pos.z += _kick
	var rot := Vector3(_kick * 1.5, 0.0, 0.0)

	if state == State.RELOADING:
		var k := sin(reload_progress() * PI)
		pos.y -= 0.12 * k
		rot.x -= 0.7 * k
		rot.z += 0.4 * k
	elif state == State.DRAWING:
		var d := clampf(state_timer / data.draw_time, 0.0, 1.0)
		pos.y -= 0.3 * d
		rot.x -= 1.0 * d
	model.position = pos
	model.rotation = rot
	model.visible = not is_scoped()


func _play_shot_effects() -> void:
	Audio.play_2d("tiro_" + data.sound_kind, -3.0)
	_kick = 0.05 if data.has_scope else 0.03
	_flash_timer = 0.045
	if Config.get_value("controles", "vibration", true) and OS.has_feature("mobile"):
		Input.vibrate_handheld(25 if data.has_scope else 12)


func _build_model(weapon: WeaponData) -> void:
	var root := Node3D.new()
	root.name = "Modelo_" + weapon.id
	root.visible = false
	add_child(root)
	var size := weapon.model_size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = weapon.model_color
	mat.roughness = 0.5
	mat.metallic = 0.4

	_add_box(root, size, Vector3(0, 0, -size.z * 0.5 + 0.08), mat)                      # corpo
	_add_box(root, Vector3(size.x * 0.8, 0.12, 0.06), Vector3(0, -size.y * 0.5 - 0.05, 0.03), mat)  # empunhadura
	_add_box(root, Vector3(0.008, SIGHT_HEIGHT, 0.01), Vector3(0, size.y * 0.5 + SIGHT_HEIGHT * 0.5, -size.z + 0.1), mat)  # massa de mira
	if weapon.category != "pistola":
		_add_box(root, Vector3(size.x * 0.7, 0.14, 0.07), Vector3(0, -size.y * 0.5 - 0.06, -size.z * 0.35), mat)  # pente
	if weapon.has_scope:
		var scope := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.025
		cyl.bottom_radius = 0.025
		cyl.height = 0.32
		cyl.radial_segments = 10
		scope.mesh = cyl
		scope.material_override = mat
		scope.rotation.x = PI / 2.0
		scope.position = Vector3(0, size.y * 0.5 + 0.035, -0.2)
		scope.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(scope)

	var flash := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.05 if weapon.category == "pistola" else 0.08
	sphere.height = sphere.radius * 2.0
	sphere.radial_segments = 8
	sphere.rings = 4
	var fmat := StandardMaterial3D.new()
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fmat.albedo_color = Color(1.0, 0.8, 0.35)
	sphere.material = fmat
	flash.mesh = sphere
	flash.position = Vector3(0, 0, -size.z + 0.04)
	flash.visible = false
	flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(flash)
	_models.append(root)
	_flashes.append(flash)


func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


# ---------------------------------------------------------------------------
# Marcas de bala (pool fixo de 50, somem em 20 s)
# ---------------------------------------------------------------------------
func _build_decal_pool() -> void:
	_decal_mesh = QuadMesh.new()
	_decal_mesh.size = Vector2(0.07, 0.07)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.04, 0.03)
	mat.roughness = 1.0
	_decal_mesh.material = mat


func _spawn_decal(at: Vector3, normal: Vector3) -> void:
	var scene_root := get_tree().current_scene
	var decal: MeshInstance3D
	if _decals.size() < DECAL_MAX:
		decal = MeshInstance3D.new()
		decal.mesh = _decal_mesh
		decal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		scene_root.add_child(decal)
		_decals.append(decal)
		_decal_times.append(0.0)
	decal = _decals[_decal_index]
	_decal_times[_decal_index] = Time.get_ticks_msec() / 1000.0
	_decal_index = (_decal_index + 1) % DECAL_MAX
	decal.visible = true
	decal.global_position = at + normal * 0.004
	var up := Vector3.UP if absf(normal.dot(Vector3.UP)) < 0.99 else Vector3.FORWARD
	decal.look_at(decal.global_position - normal, up)   # o QuadMesh olha para +Z


func _physics_process(_delta: float) -> void:
	if _decals.is_empty():
		return
	var now := Time.get_ticks_msec() / 1000.0
	for i in _decals.size():
		if _decals[i].visible and now - _decal_times[i] > DECAL_LIFETIME:
			_decals[i].visible = false
