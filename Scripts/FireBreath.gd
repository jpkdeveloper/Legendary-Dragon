extends "res://Scripts/Projectile.gd"

@onready var particleSystem1 := $FireBreathTrail1 as GPUParticles3D
@onready var particleSystem2 := $FireBreathTrail2 as GPUParticles3D

func _ready():
	await get_tree().create_timer(5.0).timeout
	particleSystem1.emitting = false
	particleSystem2.emitting = false
	await get_tree().create_timer(1.0).timeout
	queue_free()

func _physics_process(delta):
	super._physics_process(delta)

