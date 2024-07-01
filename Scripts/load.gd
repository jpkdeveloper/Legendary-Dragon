extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready():
	await get_tree().create_timer(10).timeout
	GameManager.change_scene(GameManager.GameState.Intro)
	pass # Replace with function body.
