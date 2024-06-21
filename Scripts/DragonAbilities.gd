extends Node

@export var dragon_cast_point: Node3D

@export var fireball_prefab: PackedScene
@export var fireball_napalm_prefab: PackedScene

var player_character: Node3D

func _ready():
	player_character = $"../../PlayerCharacter"

func _basic_fireball_ability():
	var fireball_instance = fireball_prefab.instantiate()
	add_child(fireball_instance)

	var fireball_cast_vector = dragon_cast_point.global_transform.origin
	fireball_instance.init(fireball_cast_vector, Vector3(0,0,1), 3)

	pass

func _napalm_fireball_ability():
	var fireball_instance = fireball_prefab.instantiate()
	add_child(fireball_instance)

	var fireball_cast_vector = dragon_cast_point.global_transform.origin
	fireball_instance.init(fireball_cast_vector, Vector3(0,1,0.5), 20)

	await get_tree().create_timer(2.0).timeout

	var fireball_napalm = fireball_napalm_prefab.instantiate()
	add_child(fireball_napalm)

	var fireball_napalm_cast_vector = player_character.global_transform.origin + Vector3(0, 40, 0);
	fireball_napalm.init(fireball_napalm_cast_vector, Vector3(0,-1,0), 30)

	pass
