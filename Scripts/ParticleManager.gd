extends Node

@export var _target_reticle_prefab: PackedScene

func request_target_reticle(pos: Vector3, time: float):
	var target_reticle = _target_reticle_prefab.instantiate() as TargetReticle
	get_tree().root.get_child(0).add_child(target_reticle)
	target_reticle.init(pos, time)
