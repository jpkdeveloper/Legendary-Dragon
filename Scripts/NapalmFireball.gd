extends Projectile

@export var napalm_prefab: PackedScene

func _ready():
	SoundManager.Shoot.playing = true
	await get_tree().create_timer(10).timeout
	queue_free()

func _physics_process(delta):
	super._physics_process(delta)
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		var collisionLayer = collider.get_collision_layer()
		var collisionLayerName = GameManager.get_layer(collisionLayer)
		print(collisionLayer)
		#print("I collided with ", collisionLayerName)
		if collisionLayerName == "Terrain":
			print("collisional layer name")
			_on_collision(collider)

func _on_collision(collider):
	var napalm = napalm_prefab.instantiate()
	get_tree().root.get_child(0).add_child(napalm)
	napalm.global_position = global_position - Vector3(0, 0.4, 0)
	SoundManager.Fire.playing = true
	queue_free()

