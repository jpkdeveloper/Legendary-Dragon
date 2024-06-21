extends Node

@export var fireball_prefab: PackedScene

func _ready():
	_basic_fireball_ability(Vector3(0, 0, 1), 2)

func _basic_fireball_ability(local_direction: Vector3, speed: float):
	print("Check Ability")
	var fireball_instance = fireball_prefab.instantiate()
	add_child(fireball_instance)

	fireball_instance.init($"../../dragon", local_direction, speed)
	#fireball_script.test()
	print("Check Ability 3")
	pass

func _test():
	print("Animation Test")
