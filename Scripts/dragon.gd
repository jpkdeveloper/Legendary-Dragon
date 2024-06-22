extends Node3D

@export var dragon_animation_player: AnimationPlayer

var health: float = 1000

# Called when the node enters the scene tree for the first time.
func _ready():
	pass


func dealDamage(damage: float):
	health =- damage
	if(health <= 0):
		die()

func die():
	pass
