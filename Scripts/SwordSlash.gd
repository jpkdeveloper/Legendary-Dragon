extends "res://Scripts/Projectile.gd"

@export var knockback: float = 5
@export var particleSystem: GPUParticles3D

func _ready():
	particleSystem.visible = true
	particleSystem.emitting = true
	await get_tree().create_timer(0.35).timeout
	queue_free()

func _physics_process(delta):
	super._physics_process(delta)
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		#print("I collided with ", collision.get_collider().name)
		var collider = collision.get_collider()
		_on_collision(collider)

func _on_collision(collider):
	var collisionLayer = collider.get_collision_layer()
	var collisionLayerName = GameManager.get_layer(collisionLayer)

	if collisionLayerName == "Rock":
		return

	if collisionLayerName == "Enemy":
		if collider is RigidBody3D:
			var rigidbody = collider as RigidBody3D
			var direction = rigidbody.global_position - global_position
			rigidbody.apply_impulse(direction * knockback)
		collider.take_damage(1)

	print("Attacked %s" % collider.name)
	queue_free()
