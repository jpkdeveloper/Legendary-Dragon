extends RigidBody3D

func init(cast_point: Node3D, local_direction: Vector3, speed: float):
	print("Check Ability 2")
	global_transform.origin = cast_point.global_transform.origin
	linear_velocity = local_direction * speed

func test():
	print("test")
