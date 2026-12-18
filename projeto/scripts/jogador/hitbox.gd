class_name Hitbox
extends Area3D
## Uma zona do corpo que pode ser acertada (cabeça, tronco, braço, perna).
## Fica na camada de colisão 3 ("hitbox"). O tiro encontra a Hitbox e repassa
## o dano para o "dono" (primeiro pai que tenha o método apply_hit).

const LAYER_HITBOX := 4  # valor em bits da camada 3

@export_enum("cabeca", "tronco", "braco", "perna") var zone := "tronco"


func _init() -> void:
	collision_layer = LAYER_HITBOX
	collision_mask = 0
	monitoring = false


func get_damage_owner() -> Node:
	var node := get_parent()
	while node and not node.has_method("apply_hit"):
		node = node.get_parent()
	return node
