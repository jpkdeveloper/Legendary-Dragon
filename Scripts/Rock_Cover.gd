class_name RockCover
extends Projectile

@export var knockback: float = 15
@export var TimeLimit: float = 30
@export var DamageArea: Area3D

var hasHitTerrain: bool = false
var was_touching_player: bool = false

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

	var touching_player = false
	if !hasHitTerrain:
		for collider in DamageArea.get_overlapping_bodies():
			var collisionLayerName = GameManager.get_layer(collider.get_collision_layer())
			if collisionLayerName == "Player":
				touching_player = true
				collider.take_damage()

			if collisionLayerName == "Enemy":
				if collider is RigidBody3D:
					var rigidbody = collider as RigidBody3D
					var direction = rigidbody.global_position - global_position
					rigidbody.apply_impulse(direction * knockback)
					collider.take_damage(100)

	var level = GameManager.get_level_region() as LevelRegion
	var player = level.PlayerRef as PlayerCharacter
	var push_direction = player.global_position - global_position
	push_direction.y = 0
	push_direction = push_direction.normalized()
	if push_direction == Vector3.ZERO:
		push_direction = Vector3(0, 0, 1)
	var push_magnitude = 30
	if touching_player:
		# Push the player so that they don't get stuck
		player.set_movement_allowed(false)
		player.set_knockback(push_direction, push_magnitude)
	elif was_touching_player:
		# Stop pushing the player
		player.set_movement_allowed(true)
		player.set_knockback(push_direction, 0)
	was_touching_player = touching_player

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
