extends Projectile
class_name RockCover

@export var knockback: float = 15
@export var TimeLimit: float = 30
@export var DamageArea: Area3D
#@export var particleSystem: GPUParticles3D

var hasHitTerrain: bool = false

func _ready():
	SoundManager.Shoot.playing = true
	await get_tree().create_timer(TimeLimit).timeout
	GameManager.get_level_region().remove_rock_cover(self)
	collision_layer = 0
	return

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
				return

			if collisionLayerName == "Enemy":
				if collider is RigidBody3D:
					var rigidbody = collider as RigidBody3D
					var direction = rigidbody.global_position - global_position
					rigidbody.apply_impulse(direction * knockback)
					collider.take_damage(100)


func _on_collision(collider):
	var collisionLayer = collider.get_collision_layer()
	var collisionLayerName = GameManager.get_layer(collisionLayer)

	if collisionLayerName == "Terrain" && !hasHitTerrain:
		collision_layer = GameManager.get_bitmask("Rock")
		SoundManager.Hit2.playing = true
		ParticleManager.request_shock_wave(global_position, 15)
		hasHitTerrain = true

func destroy_rock():
	collision_mask &= ~1
	change_velocity(Vector3(0,-1,0), 5)
	await get_tree().create_timer(2.0).timeout
	queue_free()
