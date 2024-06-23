extends "res://Scripts/Projectile.gd"

@export var napalm_prefab: PackedScene

func _ready():
	Sound.Shoot.playing = true

func _physics_process(delta):
	super._physics_process(delta)
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		#print("I collided with ", collision.get_collider().name)
		var collider = collision.get_collider()
		var collisionLayer = collider.get_collision_layer()
		var collisionLayerName = GameManager.get_layer(collisionLayer)
		if collisionLayerName == "Terrain":
			#print("collisional layer name")
			_on_collision(collider)

func _on_collision(collider):
	var napalm = napalm_prefab.instantiate()
	get_tree().root.get_child(0).add_child(napalm)
	napalm.global_transform = global_transform
	Sound.Fire.playing = true
	queue_free()

