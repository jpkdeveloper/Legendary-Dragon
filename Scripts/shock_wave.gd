extends CPUParticles3D
class_name ShockWave

func init(pos: Vector3, size: float):
	emitting = true
	(mesh as QuadMesh).size = Vector2(size, size)
	global_position = pos
	await get_tree().create_timer(2).timeout
	self.queue_free()

