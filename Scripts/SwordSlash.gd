extends GPUParticles3D

# Called when the node enters the scene tree for the first time.
func _ready():
	visible = true
	emitting = true
	await get_tree().create_timer(2.0).timeout
	queue_free()
