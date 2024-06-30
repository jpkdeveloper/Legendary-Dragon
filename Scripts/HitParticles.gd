extends GPUParticles3D
class_name HitParticles

func init(pos: Vector3):
	emitting = true
	global_position = pos
	await get_tree().create_timer(1).timeout
	self.queue_free()
