extends Node3D

@onready var particleSystem := $GPUParticles3D as GPUParticles3D

func _ready():
	particleSystem.emitting = true
	await get_tree().create_timer(10.0).timeout
	#disable damage and linger for 2 seconds
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _physics_process(delta):
	#check for player and do damage
	pass
