extends Node3D

@export var dragon_animation_player: AnimationPlayer
@export var dragon_animation_tree: AnimationTree

enum State
{
	Ground,
	Stand,
}

var groundPatterns: Array = [
	["Ground_Roar_Summon", "Ground_UpwardFireball", "Ground_UpwardFireball", "Ground_UpwardFireball"],
	["Ground_Roar_Summon", "Ground_Roar_Summon", "Ground_Roar_Rocks", "Ground_FireBreath1"],
	["Ground_Roar_Rocks", "Ground_FireBreath1"],
	["Ground_Roar_Rocks", "Ground_FireBreath2"],
	["Ground_UpwardFireball", "Ground_UpwardFireball", "Ground_Roar_Rocks", "Ground_FireBreath1"],
	["Ground_UpwardFireball", "Ground_Roar_Summon", "Ground_UpwardFireball", "Ground_UpwardFireball"],
]

var animationQueue: Array = []

var currentState: State
var maxHealth: float = 200
var currentHealth: float = 200
var transitionTime: float = 0.5
var Ground_FSM: AnimationNodeStateMachinePlayback
var Stand_FSM: AnimationNodeStateMachinePlayback

var animation_time_remaining = 0.0  # Remaining cooldown time

# Called when the node enters the scene tree for the first time.
func _ready():
	Ground_FSM = dragon_animation_tree.get("parameters/Ground_FSM/playback")
	Stand_FSM = dragon_animation_tree.get("parameters/Stand_FSM/playback")
	dragon_animation_tree.set("parameters/Transition/transition_request", "GroundState")
	pass

func _process(delta):

	animation_time_remaining -= delta

	if(animation_time_remaining > 0):
		return

	if animationQueue != null && animationQueue.size() > 0:
		Ground_FSM.travel(animationQueue[0])
		var time = Ground_FSM.get_current_length()
		animationQueue.pop_front()
		animation_time_remaining = time + transitionTime
		return

	if(currentState == State.Ground):
		var randomIndex = randi() % groundPatterns.size()
		var selectedPattern = groundPatterns[randomIndex]
		animationQueue = groundPatterns[randomIndex].duplicate()
	pass

func dealDamage(damage: float):
	currentHealth =- damage
	if(currentHealth <= 0):
		die()

func deal_damage():
	currentHealth =- 1
	if currentState != State.Stand && currentHealth < maxHealth / 2:
		currentState = State.Stand
		dragon_animation_tree.set("parameters/Transition/transition_request", "StandState")
		animationQueue.clear()
	if(currentHealth <= 0):
		die()

func die():
	pass
