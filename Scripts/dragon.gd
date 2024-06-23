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

var standPatterns: Array = [
	["Stand_Roar_Summon", "Stand_Roar_Rocks", "Stand_Gust"],
	["Stand_Fireball", "Stand_Fireball", "Stand_Gust"],
	["Stand_Roar_Summon", "Stand_Gust", "Stand_Roar_Rocks"],
]

var animationQueue: Array = []

var currentState: State
var currentHealth: int = 10
var transitionTime: float = 0.5
var Ground_FSM: AnimationNodeStateMachinePlayback
var Stand_FSM: AnimationNodeStateMachinePlayback

var animation_time_remaining = 0.0  # Remaining cooldown time

var isDead: bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	Ground_FSM = dragon_animation_tree.get("parameters/Ground_FSM/playback")
	Stand_FSM = dragon_animation_tree.get("parameters/Stand_FSM/playback")
	dragon_animation_tree.set("parameters/Transition/transition_request", "GroundState")
	pass

func _process(delta):
	if(isDead):
		return
	animation_time_remaining -= delta

	if(animation_time_remaining > 0):
		return

	if animationQueue != null && animationQueue.size() > 0:
		var time
		if currentState != State.Stand:
			Ground_FSM.travel(animationQueue[0])
			time = Ground_FSM.get_current_length()
		else:
			Stand_FSM.travel(animationQueue[0])
			time = Stand_FSM.get_current_length()
		animationQueue.pop_front()
		animation_time_remaining = time + transitionTime
		return

	if(currentState == State.Ground):
		var randomIndex = randi() % groundPatterns.size()
		var selectedPattern = groundPatterns[randomIndex]
		animationQueue = groundPatterns[randomIndex].duplicate()
	else:
		var randomIndex = randi() % standPatterns.size()
		var selectedPattern = standPatterns[randomIndex]
		animationQueue = standPatterns[randomIndex].duplicate()
	pass

func take_damage(damage: int):
	if(isDead):
		return
	currentHealth = currentHealth - damage
	if currentState != State.Stand && currentHealth <= 5:
		dragon_animation_tree.set("parameters/Transition/transition_request", "StandState")
		animationQueue.clear()
		currentState = State.Stand
	if(currentHealth <= 0):
		die()

func die():
	if(currentState == State.Stand):
		Stand_FSM.travel("Stand_Death")
	else:
		Ground_FSM.travel("Ground_Death")
	await get_tree().create_timer(3).timeout
	dragon_animation_tree.active = false;
	pass
