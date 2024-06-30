extends Projectile

@export var knockback: float = 5
@export var DamageArea: Area3D
@export var particleSystem: CPUParticles3D

var hit_enemies = []

func _ready():
	particleSystem.visible = true
	particleSystem.emitting = true
	await get_tree().create_timer(0.35).timeout
	queue_free()
	pass

func _physics_process(delta):
	super._physics_process(delta)

	for collider in DamageArea.get_overlapping_bodies():
		var collisionLayerName = GameManager.get_layer(collider.get_collision_layer())
		if collisionLayerName == "Enemy":
			for hit_enemy in hit_enemies:
				if hit_enemy == collider:
					return

			hit_enemies.append(collider)
			if collider is RigidBody3D:
				var rigidbody = collider as RigidBody3D
				var direction = rigidbody.global_position - global_position
				rigidbody.apply_impulse(direction * knockback)

			SoundManager.Hit1.playing = true
			ParticleManager.request_hit_particles(global_position)
			collider.take_damage(1)

	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		#print("I collided with ", collision.get_collider().name)
		var collider = collision.get_collider()
		_on_collision(collider)

func _on_collision(collider):
	var collisionLayer = collider.get_collision_layer()
	#print("bits are: ", collisionLayer)
	var collisionLayerName = GameManager.get_layer(collisionLayer)
	if collisionLayerName == "Rock":
		ParticleManager.request_hit_particles(global_position)
		queue_free()
		return
