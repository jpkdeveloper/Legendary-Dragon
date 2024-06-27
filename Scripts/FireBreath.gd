extends Projectile

@onready var particleSystem1 := $FireBreathTrail1 as CPUParticles3D
@onready var particleSystem2 := $FireBreathTrail2 as CPUParticles3D
@export var DamageArea: Area3D

var timedOut: bool = false

func _ready():
	SoundManager.Fire.playing = true
	await get_tree().create_timer(3.0).timeout
	_time_out()
	queue_free()

func _physics_process(delta):
	if(timedOut):
		return
	super._physics_process(delta)

	for collider in DamageArea.get_overlapping_bodies():
		var collisionLayerName = GameManager.get_layer(collider.get_collision_layer())
		if collisionLayerName == "Player":
			print("Attacked %s" % collider.name)
			collider.take_damage()

	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		#print("I collided with ", collision.get_collider().name)
		var collider = collision.get_collider()
		_on_collision(collider)

func _on_collision(collider):
	var collisionLayer = collider.get_collision_layer()
	var collisionLayerName = GameManager.get_layer(collisionLayer)

	if collisionLayerName == "Rock":
		_time_out()
		return

func _time_out():
	timedOut = true
	particleSystem1.emitting = false
	particleSystem2.emitting = false
	await get_tree().create_timer(1.0).timeout
	queue_free()
