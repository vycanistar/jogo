class_name ProjectileSim
extends Node3D
## Simula balas "de verdade" (sniper, e fuzis depois de 60 m): velocidade, gravidade
## e tempo de voo. Não cria corpo físico — só avança a posição em passos e testa um
## raio entre o ponto anterior e o novo (barato e preciso).
## No multiplayer (Fase 2) este mesmo código roda no servidor.

signal projectile_hit(result: Dictionary, bullet: Dictionary)

const GRAVITY := 9.8
const MAX_LIFETIME := 3.0
const TRACER_LENGTH := 1.2

var collision_mask := 1 | Hitbox.LAYER_HITBOX
var _bullets: Array[Dictionary] = []
var _tracer_mesh: BoxMesh
var _tracer_material: StandardMaterial3D


func _ready() -> void:
	_tracer_mesh = BoxMesh.new()
	_tracer_mesh.size = Vector3(0.015, 0.015, TRACER_LENGTH)
	_tracer_material = StandardMaterial3D.new()
	_tracer_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tracer_material.albedo_color = Color(1.0, 0.85, 0.5)
	_tracer_mesh.material = _tracer_material


## Dispara uma bala simulada. extra pode levar dados (arma, quem atirou, etc.).
func spawn(origin: Vector3, velocity: Vector3, start_distance: float, exclude: Array[RID], extra: Dictionary, show_tracer := true) -> void:
	var bullet := extra.duplicate()
	bullet["pos"] = origin
	bullet["vel"] = velocity
	bullet["distance"] = start_distance
	bullet["life"] = 0.0
	bullet["exclude"] = exclude
	if show_tracer:
		var tracer := MeshInstance3D.new()
		tracer.mesh = _tracer_mesh
		tracer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(tracer)
		tracer.global_position = origin
		bullet["tracer"] = tracer
	_bullets.append(bullet)


func _physics_process(delta: float) -> void:
	if _bullets.is_empty():
		return
	var space := get_world_3d().direct_space_state
	for i in range(_bullets.size() - 1, -1, -1):
		var b := _bullets[i]
		var from: Vector3 = b["pos"]
		var vel: Vector3 = b["vel"]
		vel.y -= GRAVITY * delta
		var to := from + vel * delta
		var query := PhysicsRayQueryParameters3D.create(from, to, collision_mask, b["exclude"])
		query.collide_with_areas = true
		var result := space.intersect_ray(query)
		if not result.is_empty():
			b["distance"] += from.distance_to(result.position)
			projectile_hit.emit(result, b)
			_remove(i)
			continue
		b["distance"] += from.distance_to(to)
		b["pos"] = to
		b["vel"] = vel
		b["life"] += delta
		if b.has("tracer"):
			var tracer: MeshInstance3D = b["tracer"]
			tracer.global_position = to - vel.normalized() * TRACER_LENGTH * 0.5
			if vel.length_squared() > 0.001:
				tracer.look_at(to + vel, Vector3.UP if absf(vel.normalized().y) < 0.99 else Vector3.RIGHT)
		if b["life"] > MAX_LIFETIME:
			_remove(i)


func _remove(index: int) -> void:
	var b := _bullets[index]
	if b.has("tracer"):
		(b["tracer"] as Node).queue_free()
	_bullets.remove_at(index)


func active_count() -> int:
	return _bullets.size()
