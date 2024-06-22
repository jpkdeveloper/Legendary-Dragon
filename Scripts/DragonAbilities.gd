extends Node

@export var dragon_cast_point: Node3D

@export var target_reticle_prefab: PackedScene
@export var fireball_prefab: PackedScene
@export var fireball_napalm_prefab: PackedScene
@export var firebreath_prefab: PackedScene

var player_character: Node3D

func _ready():
	player_character = $"../../PlayerCharacter"

func _basic_fireball_ability():
	#var fireball_instance = fireball_prefab.instantiate()
	#get_tree().root.get_child(0).add_child(fireball_instance)

	#var fireball_cast_vector = dragon_cast_point.global_transform.origin
	#fireball_instance.init(fireball_cast_vector, Vector3(0,0,1), 3)

	pass

func _napalm_fireball_ability():
	var fireball_napalm = fireball_napalm_prefab.instantiate()
	get_tree().root.get_child(0).add_child(fireball_napalm)

	fireball_napalm.change_pos(dragon_cast_point.global_transform.origin)
	fireball_napalm.change_velocity(Vector3(0,1,0.5), 20)

	await get_tree().create_timer(2.0).timeout

	fireball_napalm.change_pos(player_character.global_transform.origin + Vector3(0, 40, 0))
	fireball_napalm.change_velocity(Vector3(0,-1,0), 30)

	var target_reticle = target_reticle_prefab.instantiate()
	get_tree().root.get_child(0).add_child(target_reticle)
	target_reticle.global_transform.origin = player_character.global_transform.origin
	await get_tree().create_timer(6.0).timeout
	target_reticle.queue_free()
	pass

func _firebreath_ability():
	var firebreath_instance = fireball_napalm_prefab.instantiate()
	firebreath_instance.change_pos(dragon_cast_point.global_transform.origin)
	get_tree().root.get_child(0).add_child(firebreath_instance)
	#var worldTransform = dragon_cast_point.basis.inverse()

	firebreath_instance.change_pos(dragon_cast_point.global_transform.origin)
	firebreath_instance.change_velocity(Vector3(0,0,1), 5)
