extends RigidBody3D

func init(cast_point: Vector3, local_direction: Vector3, speed: float):
	print("Check Ability 2")
	global_transform.origin = cast_point
	linear_velocity = local_direction * speed

