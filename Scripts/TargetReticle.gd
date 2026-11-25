extends Node
class_name TargetReticle

@export var particleSystem: CPUParticles3D

func init(pos: Vector3, time: float):
	particleSystem.lifetime = time
	self.global_position = pos
	particleSystem.emitting = true;
	await get_tree().create_timer(time).timeout
	self.queue_free()
