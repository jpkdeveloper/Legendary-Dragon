extends CharacterBody3D
class_name Projectile

func change_velocity(local_direction: Vector3, speed: float):
	velocity = local_direction * speed

func change_pos(pos: Vector3):
	global_transform.origin = pos

func rotate_towards_dir(dir: Vector3):
	global_transform.basis.looking_at(dir)

func _physics_process(delta):
	move_and_slide()
