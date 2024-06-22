extends "res://Scripts/Projectile.gd"

@export var particleMain: GPUParticles3D
@export var particleTrail: GPUParticles3D

func _ready():
	await get_tree().create_timer(10.0).timeout
	#disable damage and linger for 2 seconds
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _physics_process(delta):
	super._physics_process(delta)

