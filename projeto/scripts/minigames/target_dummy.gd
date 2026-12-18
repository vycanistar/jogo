class_name TargetDummy
extends Node3D
## Boneco-alvo de treino: tem vida, hitboxes por zona, mostra o dano tomado,
## cai quando "morre" e volta em pé depois de alguns segundos.

signal died

const MAX_HEALTH := 100.0
const RESPAWN_TIME := 3.0

@export var move_amplitude := 0.0   # metros para cada lado (0 = parado)
@export var move_speed := 1.0       # ciclos por segundo × TAU

var health := MAX_HEALTH
var is_dead := false

var _pivot: Node3D
var _material: StandardMaterial3D
var _health_label: Label3D
var _base_position: Vector3
var _time := 0.0
var _flash := 0.0

const BODY_COLOR := Color(0.3, 0.45, 0.25)   # verde-oliva: contrasta com a terra
const FLASH_COLOR := Color(1.0, 0.3, 0.2)


func _ready() -> void:
	_base_position = position
	_time = randf() * 10.0
	_build_body()


func _process(delta: float) -> void:
	if move_amplitude > 0.0 and not is_dead:
		_time += delta
		position = _base_position + basis.x * sin(_time * move_speed) * move_amplitude
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta * 5.0)
		_material.albedo_color = BODY_COLOR.lerp(FLASH_COLOR, _flash)


## Chamado pela arma. Retorna true se este tiro derrubou o boneco.
func apply_hit(info: Dictionary) -> bool:
	if is_dead:
		return false
	var amount: float = info.get("damage", 0.0)
	health = maxf(0.0, health - amount)
	_flash = 1.0
	_spawn_damage_number(amount, info.get("zone", "") == "cabeca", info.get("position", global_position + Vector3.UP))
	_update_label()
	if health <= 0.0:
		_die()
		return true
	return false


func _die() -> void:
	is_dead = true
	died.emit()
	var tw := create_tween()
	tw.tween_property(_pivot, "rotation:x", -PI / 2.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_interval(RESPAWN_TIME)
	tw.tween_property(_pivot, "rotation:x", 0.0, 0.3)
	tw.tween_callback(_respawn)


func _respawn() -> void:
	health = MAX_HEALTH
	is_dead = false
	_update_label()


func _update_label() -> void:
	_health_label.text = "%d" % ceili(health)
	_health_label.modulate = Color.WHITE.lerp(Color.RED, 1.0 - health / MAX_HEALTH)


## Número flutuante com o dano (amarelo = tiro na cabeça).
func _spawn_damage_number(amount: float, headshot: bool, at: Vector3) -> void:
	var lbl := Label3D.new()
	lbl.text = "%d" % roundi(amount)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.fixed_size = true
	lbl.pixel_size = 0.0012
	lbl.font_size = 40 if headshot else 30
	lbl.outline_size = 8
	lbl.modulate = Color(1.0, 0.85, 0.1) if headshot else Color.WHITE
	get_tree().current_scene.add_child(lbl)
	lbl.global_position = at + Vector3(randf_range(-0.1, 0.1), 0.15, 0.0)
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "global_position", lbl.global_position + Vector3.UP * 0.6, 0.8)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tw.chain().tween_callback(lbl.queue_free)


# ---------------------------------------------------------------------------
# Montagem do corpo (caixas e esfera provisórias — arte de verdade na Fase 8)
# ---------------------------------------------------------------------------
func _build_body() -> void:
	_material = StandardMaterial3D.new()
	_material.albedo_color = BODY_COLOR
	_material.roughness = 0.9

	_pivot = Node3D.new()   # gira em torno dos pés quando cai
	_pivot.name = "Pivo"
	add_child(_pivot)

	# zona, tamanho, posição do centro
	_add_part("perna", Vector3(0.17, 0.85, 0.2), Vector3(-0.11, 0.425, 0))
	_add_part("perna", Vector3(0.17, 0.85, 0.2), Vector3(0.11, 0.425, 0))
	_add_part("tronco", Vector3(0.46, 0.62, 0.26), Vector3(0, 1.16, 0))
	_add_part("braco", Vector3(0.12, 0.6, 0.14), Vector3(-0.31, 1.15, 0))
	_add_part("braco", Vector3(0.12, 0.6, 0.14), Vector3(0.31, 1.15, 0))
	_add_part("cabeca", Vector3.ONE * 0.24, Vector3(0, 1.63, 0), true)

	# Corpo físico para o jogador não atravessar (camada 2), separado das hitboxes.
	var body := StaticBody3D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.75
	shape.shape = capsule
	shape.position.y = 0.875
	body.add_child(shape)
	_pivot.add_child(body)

	_health_label = Label3D.new()
	_health_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_health_label.position.y = 2.0
	_health_label.font_size = 48
	_health_label.outline_size = 10
	_health_label.pixel_size = 0.004
	_pivot.add_child(_health_label)
	_update_label()


func _add_part(zone: String, size: Vector3, center: Vector3, sphere := false) -> void:
	var mesh_instance := MeshInstance3D.new()
	if sphere:
		var sm := SphereMesh.new()
		sm.radius = size.x / 2.0
		sm.height = size.x
		sm.radial_segments = 12
		sm.rings = 6
		mesh_instance.mesh = sm
	else:
		var bm := BoxMesh.new()
		bm.size = size
		mesh_instance.mesh = bm
	mesh_instance.material_override = _material
	mesh_instance.position = center
	_pivot.add_child(mesh_instance)

	var hitbox := Hitbox.new()
	hitbox.zone = zone
	hitbox.position = center
	var cs := CollisionShape3D.new()
	if sphere:
		var s := SphereShape3D.new()
		s.radius = size.x / 2.0
		cs.shape = s
	else:
		var b := BoxShape3D.new()
		b.size = size
		cs.shape = b
	hitbox.add_child(cs)
	_pivot.add_child(hitbox)
