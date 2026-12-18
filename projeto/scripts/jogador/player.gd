class_name Player
extends CharacterBody3D
## Jogador em primeira pessoa: movimento, posturas, estamina, pulo, vault,
## inclinar, dano de queda, câmera (recuo, FOV, head bob) e ligação com as armas.
## Valores da Parte 5 do prompt mestre.

signal health_changed(health: float)
signal stamina_changed(stamina: float)
signal stance_changed(stance: int)
signal died
signal pause_requested

enum Stance { STAND, CROUCH, PRONE }

# --- Velocidades (m/s) ---
const SPEED_WALK := 4.0
const SPEED_SPRINT := 6.0
const SPEED_CROUCH := 2.0
const SPEED_ADS := 2.5
const SPEED_PRONE := 0.8
const ACCEL_TIME := 0.12            # tempo para chegar na velocidade / parar
const AIR_CONTROL := 0.3
const JUMP_HEIGHT := 0.9
const GRAVITY := 9.8

# --- Estamina ---
const STAMINA_MAX := 100.0
const SPRINT_COST := 15.0           # por segundo
const JUMP_COST := 20.0
const STAMINA_REGEN := 25.0         # por segundo
const REGEN_DELAY := 1.0
const SPRINT_FIRE_DELAY := 0.15     # tempo para "sair da corrida" e poder atirar

# --- Corpo ---
const MAX_HEALTH := 100.0
const FALL_SAFE_HEIGHT := 4.0
const FALL_DAMAGE_PER_METER := 10.0
const RADIUS := 0.3
const HEIGHTS := [1.8, 1.2, 0.6]    # em pé, agachado, deitado
const EYE_HEIGHTS := [1.65, 1.05, 0.4]
const VAULT_MAX_HEIGHT := 1.2
const VAULT_TIME := 0.5
const LEAN_OFFSET := 0.35
const LEAN_ROLL_DEG := 12.0

# --- Câmera ---
const MAX_PITCH := 89.0
const MOUSE_DEG_PER_PX := 0.12
const TOUCH_DEG_PER_PX := 0.2
const STICK_DEG_PER_SEC := 160.0
const GYRO_DEG_PER_RAD := 57.3

const STEP_LENGTH := [1.6, 1.15, 0.9]   # passo andando em pé / agachado / deitado
const COLLISION_MASK := 1 | 2           # mundo + corpos

@onready var head: Node3D = $Cabeca
@onready var camera: Camera3D = $Cabeca/Camera3D
@onready var weapon: WeaponController = $Cabeca/Camera3D/Armas
@onready var collision: CollisionShape3D = $Colisao

var input_state := InputState.new()
var health := MAX_HEALTH
var stamina := STAMINA_MAX
var stance := Stance.STAND
var is_sprinting := false
var is_dead := false
var spawn_transform: Transform3D

var _yaw := 0.0
var _pitch := 0.0
var recoil := Vector2.ZERO          # (sobe, lado) em graus
var _regen_timer := 0.0
var _sprint_lock := 0.0
var _was_on_floor := true
var _peak_y := 0.0
var _eye_height := 1.65
var _lean := 0.0
var _bob_time := 0.0
var _step_accum := 0.0
var _vaulting := false
var _vault_t := 0.0
var _vault_from := Vector3.ZERO
var _vault_to := Vector3.ZERO
var _base_fov := 80.0
var _capsule: CapsuleShape3D


func _ready() -> void:
	set_process(false)          # só começa depois que as armas estiverem prontas
	set_physics_process(false)
	spawn_transform = global_transform
	_yaw = rotation_degrees.y
	_capsule = collision.shape.duplicate()
	collision.shape = _capsule
	_apply_stance_shape(Stance.STAND)
	var sim := ProjectileSim.new()
	sim.name = "Projeteis"
	get_parent().add_child.call_deferred(sim)
	await sim.ready
	weapon.setup(self, camera, sim)
	set_process(true)
	set_physics_process(true)
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_base_fov = float(Config.get_value("video", "fov", 80.0))


# ---------------------------------------------------------------------------
# Câmera (todo quadro de tela, para ficar suave)
# ---------------------------------------------------------------------------
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_add_look(event.relative * MOUSE_DEG_PER_PX)


func _process(delta: float) -> void:
	if is_dead:
		return
	# Controle (analógico direito)
	var stick := Input.get_vector("olhar_esquerda", "olhar_direita", "olhar_cima", "olhar_baixo")
	if stick != Vector2.ZERO:
		_add_look(stick * STICK_DEG_PER_SEC * delta)
	# Toque (arrasto na metade direita da tela)
	if input_state.look_pixels != Vector2.ZERO:
		_add_look(input_state.look_pixels * TOUCH_DEG_PER_PX)
		input_state.look_pixels = Vector2.ZERO
	_apply_gyroscope(delta)

	# Recuperação do recuo quando para de atirar
	if weapon.weapons.size() > 0 and weapon.time_since_shot > 0.12:
		recoil = recoil.move_toward(Vector2.ZERO, weapon.data.recoil_recovery * delta)

	_pitch = clampf(_pitch, -MAX_PITCH, MAX_PITCH)
	rotation.y = deg_to_rad(_yaw)
	head.rotation = Vector3(deg_to_rad(clampf(_pitch + recoil.x, -MAX_PITCH, MAX_PITCH)), deg_to_rad(-recoil.y), 0.0)
	_update_lean(delta)
	_update_camera_offsets(delta)
	_update_fov(delta)


## Soma movimento de câmera em graus, já com a sensibilidade certa.
func _add_look(deg: Vector2) -> void:
	var sens := _current_sensitivity()
	_yaw -= deg.x * sens
	_pitch -= deg.y * sens


func _current_sensitivity() -> float:
	var key := "sensitivity"
	if weapon.weapons.size() > 0 and weapon.aim_progress > 0.5:
		key = "sensitivity_scope" if weapon.data.has_scope else "sensitivity_ads"
	# Com zoom, a câmera gira mais devagar na mesma proporção (sensação constante).
	return float(Config.get_value("controles", key, 1.0)) * (camera.fov / _base_fov)


func _apply_gyroscope(delta: float) -> void:
	var mode: String = Config.get_value("controles", "gyroscope", "desligado")
	if mode == "desligado" or (mode == "so_mirando" and weapon.aim_progress < 0.5):
		return
	var g := Input.get_gyroscope()
	if g == Vector3.ZERO:
		return
	# Em paisagem: girar o celular para os lados = eixo X; inclinar = eixo Y.
	var flip := -1.0 if DisplayServer.screen_get_orientation() == DisplayServer.SCREEN_REVERSE_LANDSCAPE else 1.0
	var k := float(Config.get_value("controles", "gyro_sensitivity", 1.0)) * GYRO_DEG_PER_RAD * delta * flip
	_yaw += g.x * k
	_pitch -= g.y * k


func add_recoil(kick: Vector2) -> void:
	recoil += kick


func get_exclude_rids() -> Array[RID]:
	return [get_rid()]


# ---------------------------------------------------------------------------
# Física (movimento) — 60 vezes por segundo
# ---------------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_gather_device_input()
	var cmd := input_state
	if cmd.pause_pressed:
		pause_requested.emit()
	if _vaulting:
		_process_vault(delta)
		cmd.clear_events()
		return

	_handle_stance_input(cmd)
	_handle_weapon_input(cmd)
	_update_sprint(cmd, delta)

	var on_floor := is_on_floor()
	var wish := Vector3(cmd.move.x, 0.0, -cmd.move.y)
	if wish.length() > 1.0:
		wish = wish.normalized()
	var target := global_transform.basis * wish * _current_speed()
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	var accel := maxf(SPEED_WALK, _current_speed()) / ACCEL_TIME
	if not on_floor:
		accel *= AIR_CONTROL
	horizontal = horizontal.move_toward(target, accel * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z

	if on_floor:
		_peak_y = global_position.y
		if cmd.jump_pressed:
			_try_jump()
	else:
		velocity.y -= GRAVITY * delta
		_peak_y = maxf(_peak_y, global_position.y)

	move_and_slide()
	_check_landing()
	_update_stamina(delta)
	_update_footsteps(delta)

	weapon.tick(delta, {
		"fire": cmd.fire and _sprint_lock <= 0.0,
		"aim": cmd.aim,
		"moving": clampf(horizontal.length() / SPEED_WALK, 0.0, 1.0),
		"airborne": not is_on_floor(),
		"stance": stance,
		"sprinting": is_sprinting,
	})
	cmd.clear_events()


## Junta teclado/mouse/controle com o que os botões de toque escreveram.
func _gather_device_input() -> void:
	var s := input_state
	var kb := Input.get_vector("mover_esquerda", "mover_direita", "mover_tras", "mover_frente")
	s.move = s.touch_move if s.touch_move.length() > 0.05 else kb
	s.sprint = s.touch_sprint or Input.is_action_pressed("correr")
	s.fire = s.touch_fire or Input.is_action_pressed("atirar")
	s.aim = s.touch_aim or Input.is_action_pressed("mirar")
	var key_lean := int(Input.is_action_pressed("inclinar_direita")) - int(Input.is_action_pressed("inclinar_esquerda"))
	s.lean = s.touch_lean if s.touch_lean != 0 else key_lean
	s.jump_pressed = s.jump_pressed or Input.is_action_just_pressed("pular")
	s.crouch_pressed = s.crouch_pressed or Input.is_action_just_pressed("agachar")
	s.prone_pressed = s.prone_pressed or Input.is_action_just_pressed("deitar")
	s.reload_pressed = s.reload_pressed or Input.is_action_just_pressed("recarregar")
	s.switch_pressed = s.switch_pressed or Input.is_action_just_pressed("trocar_arma")
	s.pause_pressed = s.pause_pressed or Input.is_action_just_pressed("pausa")
	for slot in 3:
		if Input.is_action_just_pressed("arma_%d" % (slot + 1)):
			weapon.switch_to(slot)


func _handle_weapon_input(cmd: InputState) -> void:
	if cmd.reload_pressed:
		weapon.start_reload()
	if cmd.switch_pressed:
		weapon.next_weapon()


func _current_speed() -> float:
	if is_sprinting:
		return SPEED_SPRINT
	var speed := SPEED_WALK
	match stance:
		Stance.CROUCH: speed = SPEED_CROUCH
		Stance.PRONE: speed = SPEED_PRONE
	if weapon.aim_progress > 0.5:
		speed = minf(speed, SPEED_ADS)
	return speed


func _update_sprint(cmd: InputState, delta: float) -> void:
	_sprint_lock = maxf(0.0, _sprint_lock - delta)
	var wants := cmd.sprint and cmd.move.y > 0.5 and not cmd.aim and stamina > 0.0
	if cmd.fire:
		if is_sprinting:
			_sprint_lock = SPRINT_FIRE_DELAY  # sai da corrida antes de atirar
		wants = false
	if wants and stance != Stance.STAND:
		_set_stance(Stance.STAND)
		wants = stance == Stance.STAND
	if is_sprinting != wants:
		is_sprinting = wants


func _update_stamina(delta: float) -> void:
	var before := stamina
	if is_sprinting and Vector2(velocity.x, velocity.z).length() > 0.5:
		stamina = maxf(0.0, stamina - SPRINT_COST * delta)
		_regen_timer = REGEN_DELAY
	else:
		_regen_timer -= delta
		if _regen_timer <= 0.0:
			stamina = minf(STAMINA_MAX, stamina + STAMINA_REGEN * delta)
	if stamina <= 0.0:
		is_sprinting = false
	if not is_equal_approx(before, stamina):
		stamina_changed.emit(stamina)


func _try_jump() -> void:
	if stance != Stance.STAND:
		_set_stance(Stance.STAND)   # pular agachado/deitado = levantar
		return
	if _try_vault():
		return
	if stamina < JUMP_COST:
		return
	velocity.y = sqrt(2.0 * GRAVITY * JUMP_HEIGHT)
	stamina -= JUMP_COST
	_regen_timer = REGEN_DELAY
	stamina_changed.emit(stamina)


func _check_landing() -> void:
	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor:
		var fall := _peak_y - global_position.y
		var dmg := fall_damage(fall)
		if dmg > 0.0:
			take_damage(dmg)
		if fall > 0.4:
			Audio.play_2d("aterrissar", -6.0 if fall < 2.0 else 0.0)
		_peak_y = global_position.y
	_was_on_floor = on_floor


## Dano de queda: nada até 4 m; depois 10 de vida por metro (14 m = morte).
static func fall_damage(height: float) -> float:
	return maxf(0.0, height - FALL_SAFE_HEIGHT) * FALL_DAMAGE_PER_METER


func _update_footsteps(delta: float) -> void:
	var speed := Vector2(velocity.x, velocity.z).length()
	if not is_on_floor() or speed < 0.5:
		return
	_step_accum += speed * delta
	var step_len: float = 2.2 if is_sprinting else STEP_LENGTH[stance]
	if _step_accum >= step_len:
		_step_accum = 0.0
		var vol := -8.0
		if is_sprinting:
			vol = -2.0
		elif stance != Stance.STAND or weapon.aim_progress > 0.5:
			vol = -20.0   # agachado/deitado/mirando: quase silencioso
		Audio.play_2d("passo", vol)


# ---------------------------------------------------------------------------
# Posturas (em pé / agachado / deitado)
# ---------------------------------------------------------------------------
func _handle_stance_input(cmd: InputState) -> void:
	if cmd.crouch_pressed:
		_set_stance(Stance.STAND if stance == Stance.CROUCH else Stance.CROUCH)
	if cmd.prone_pressed:
		_set_stance(Stance.STAND if stance == Stance.PRONE else Stance.PRONE)


func _set_stance(new_stance: int) -> void:
	if new_stance == stance:
		return
	if HEIGHTS[new_stance] > HEIGHTS[stance] and not _can_fit(HEIGHTS[new_stance]):
		return  # tem teto em cima: não dá para levantar
	if new_stance != Stance.STAND:
		is_sprinting = false
	stance = new_stance
	_apply_stance_shape(new_stance)
	stance_changed.emit(stance)


func _apply_stance_shape(s: int) -> void:
	_capsule.radius = RADIUS
	_capsule.height = HEIGHTS[s]
	collision.position.y = HEIGHTS[s] * 0.5


func _can_fit(height: float, at := Vector3.INF) -> bool:
	var pos := global_position if at == Vector3.INF else at
	var shape := CapsuleShape3D.new()
	shape.radius = RADIUS - 0.02
	shape.height = height - 0.04
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, pos + Vector3.UP * (height * 0.5 + 0.02))
	query.collision_mask = COLLISION_MASK
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


# ---------------------------------------------------------------------------
# Vault (escalar obstáculo baixo, até 1,2 m)
# ---------------------------------------------------------------------------
func _try_vault() -> bool:
	var space := get_world_3d().direct_space_state
	var forward := -global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var knee := global_position + Vector3.UP * 0.45
	var q1 := PhysicsRayQueryParameters3D.create(knee, knee + forward * 0.9, COLLISION_MASK, [get_rid()])
	var wall := space.intersect_ray(q1)
	if wall.is_empty():
		return false
	var probe: Vector3 = wall.position + forward * 0.12
	var top_from := Vector3(probe.x, global_position.y + VAULT_MAX_HEIGHT + 0.05, probe.z)
	var top_to := Vector3(probe.x, global_position.y + 0.25, probe.z)
	var top := space.intersect_ray(PhysicsRayQueryParameters3D.create(top_from, top_to, COLLISION_MASK, [get_rid()]))
	if top.is_empty():
		return false  # obstáculo mais alto que 1,2 m (o raio começou dentro dele)
	var height: float = top.position.y - global_position.y
	if height < 0.3 or height > VAULT_MAX_HEIGHT:
		return false
	var landing: Vector3 = top.position + forward * 0.45 + Vector3.UP * 0.03
	if not _can_fit(HEIGHTS[Stance.STAND], landing):
		return false
	_vaulting = true
	_vault_t = 0.0
	_vault_from = global_position
	_vault_to = landing
	velocity = Vector3.ZERO
	is_sprinting = false
	Audio.play_2d("passo", -4.0)
	return true


func _process_vault(delta: float) -> void:
	_vault_t = minf(1.0, _vault_t + delta / VAULT_TIME)
	var up := minf(1.0, _vault_t * 1.8)                 # primeiro sobe...
	var fwd := smoothstep(0.25, 1.0, _vault_t)          # ...depois avança
	var pos := _vault_from
	pos.y = lerpf(_vault_from.y, _vault_to.y, ease(up, 0.5))
	pos.x = lerpf(_vault_from.x, _vault_to.x, fwd)
	pos.z = lerpf(_vault_from.z, _vault_to.z, fwd)
	global_position = pos
	if _vault_t >= 1.0:
		_vaulting = false
		_peak_y = global_position.y


# ---------------------------------------------------------------------------
# Inclinar, head bob, FOV
# ---------------------------------------------------------------------------
func _update_lean(delta: float) -> void:
	var target := float(input_state.lean)
	if is_sprinting or stance == Stance.PRONE:
		target = 0.0
	_lean = move_toward(_lean, target, delta * 5.0)
	var offset := _lean * LEAN_OFFSET
	if absf(offset) > 0.01:   # não deixa a cabeça atravessar a parede
		var from := head.global_position - head.global_transform.basis.x * head.position.x
		var to := from + global_transform.basis.x * offset
		var hit := get_world_3d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(from, to + global_transform.basis.x * signf(offset) * 0.15, 1, [get_rid()]))
		if not hit.is_empty():
			offset = signf(offset) * maxf(0.0, from.distance_to(hit.position) - 0.15)
	head.position.x = offset
	camera.rotation.z = -_lean * deg_to_rad(LEAN_ROLL_DEG)


func _update_camera_offsets(delta: float) -> void:
	_eye_height = move_toward(_eye_height, EYE_HEIGHTS[stance], delta * 4.0)
	head.position.y = _eye_height
	var speed := Vector2(velocity.x, velocity.z).length()
	var bob := Vector3.ZERO
	if Config.get_value("video", "head_bob", true) and is_on_floor() and speed > 0.5:
		_bob_time += delta * speed * 1.9
		var k := minf(speed / SPEED_WALK, 1.4) * (0.25 if weapon.aim_progress > 0.5 else 1.0)
		bob = Vector3(cos(_bob_time) * 0.015, absf(sin(_bob_time)) * 0.03, 0.0) * k
	camera.position = bob
	weapon.bob_offset = Vector3(-bob.x * 0.6, -bob.y * 0.5, 0.0)


func _update_fov(delta: float) -> void:
	if weapon.weapons.is_empty():
		return
	var target := _base_fov * lerpf(1.0, weapon.data.ads_fov_multiplier, ease(weapon.aim_progress, -2.0))
	camera.fov = move_toward(camera.fov, target, delta * 400.0)


func refresh_settings() -> void:
	_base_fov = float(Config.get_value("video", "fov", 80.0))


# ---------------------------------------------------------------------------
# Vida
# ---------------------------------------------------------------------------
func take_damage(amount: float) -> void:
	if is_dead:
		return
	health = maxf(0.0, health - amount)
	health_changed.emit(health)
	if health <= 0.0:
		_die()


func _die() -> void:
	is_dead = true
	died.emit()
	await get_tree().create_timer(1.5).timeout
	respawn()


func respawn() -> void:
	global_transform = spawn_transform
	velocity = Vector3.ZERO
	_yaw = rotation_degrees.y
	_pitch = 0.0
	recoil = Vector2.ZERO
	health = MAX_HEALTH
	stamina = STAMINA_MAX
	_set_stance(Stance.STAND)
	is_dead = false
	health_changed.emit(health)
	stamina_changed.emit(stamina)
