extends Node3D

@export var particleSystem: CPUParticles3D
@export var DamageArea: Area3D

var active: bool = true

func _ready():
	particleSystem.emitting = true
	await get_tree().create_timer(12.0).timeout
	active = false
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _physics_process(delta):
	if(!active):
		return
	for collider in DamageArea.get_overlapping_bodies():
		var collisionLayerName = GameManager.get_layer(collider.get_collision_layer())
		if collisionLayerName == "Player":
			collider.take_damage()
			return
