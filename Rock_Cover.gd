extends "res://Scripts/Projectile.gd"

@export var knockback: float = 2
@export var DamageArea: Area3D
#@export var particleSystem: GPUParticles3D

var hasHitTerrain: bool = false

func _ready():
	pass

func _physics_process(delta):
	super._physics_process(delta)
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		#print("I collided with ", collision.get_collider().name)
		var collider = collision.get_collider()
		_on_collision(collider)

	if !hasHitTerrain:
		for collider in DamageArea.get_overlapping_bodies():
			var collisionLayerName = GameManager.get_layer(collider.get_collision_layer())
			if collisionLayerName == "Player":
				print("Attacked %s" % collider.name)
				return

			if collisionLayerName == "Enemy":
				print("Attacked %s" % collider.name)
				if collider is RigidBody3D:
					var rigidbody = collider as RigidBody3D
					var direction = rigidbody.global_position - global_position
					rigidbody.apply_impulse(direction * knockback)
					collider.take_damage(100)


func _on_collision(collider):
	var collisionLayer = collider.get_collision_layer()
	var collisionLayerName = GameManager.get_layer(collisionLayer)

	if collisionLayerName == "Terrain":
		hasHitTerrain = true

func destroy_rock():
	GameManager.clear_cover_rock(self)
