extends "res://Scripts/Projectile.gd"

@export var particleTrail1: GPUParticles3D
@export var particleTrail2: GPUParticles3D

func _ready():
	await get_tree().create_timer(5.0).timeout
	particleTrail1.emitting = false
	particleTrail2.emitting = false
	await get_tree().create_timer(1.0).timeout
	queue_free()

func _physics_process(delta):
	super._physics_process(delta)

