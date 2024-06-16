extends Node

@export var dragon_animation_player: AnimationPlayer
@export var dragon_animation: String
# Called when the node enters the scene tree for the first time.
func _ready():
	dragon_animation_player.play(dragon_animation)
