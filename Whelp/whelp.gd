extends Node

@export var animation_tree: AnimationTree
@export var animation_player: AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready():
	animation_tree["parameters/State/transition_request"] = "BaseState"

func _attack():
	animation_tree["parameters/Attack/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE

func _death():
	animation_tree["parameters/State/transition_request"] = "DeathState"
