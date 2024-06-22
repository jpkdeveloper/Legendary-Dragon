extends Node

@export var particleSystem: GPUParticles3D

# Called when the node enters the scene tree for the first time.
func _ready():
	particleSystem.emitting = true
