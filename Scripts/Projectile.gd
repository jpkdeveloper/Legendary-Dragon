extends CharacterBody3D

func change_velocity(local_direction: Vector3, speed: float):
	velocity = local_direction * speed

func change_rotation(rot: Quaternion):
	change_rotation(rot)

func change_pos(pos: Vector3):
	global_transform.origin = pos

func _physics_process(delta):
	move_and_slide()
