extends Node3D
class_name Dragon

@export var dragon_animation_player: AnimationPlayer
@export var dragon_animation_tree: AnimationTree
@export var transitionTime: float = 1.0
@export var dragon_max_hp: float = 150
@export var debug = false;

enum State
{
	Ground,
	Stand,
}

var groundPatterns: Array = [
	["Ground_Fireball_Points_Player", "Ground_Roar_Summon"],
	["Ground_Roar_Rocks", "Ground_FireBreath_1"],
	["Ground_Roar_Rocks", "Ground_FireBreath_2"],
	["Ground_Fireball_Points_Player", "Ground_Roar_Rocks", "Ground_FireBreath_1"],
	["Ground_Roar_Rocks", "Ground_Fireball_Points_Player", "Ground_FireBreath_2"],
	["Ground_Fireball_Points_Even", "Ground_Pound", "Ground_Roar_Summon"],
	["Ground_Fireball_Points_Odd", "Ground_Pound", "Ground_Roar_Summon"],
	["Ground_Fireball_Points_All", "Ground_Roar_Rocks", "Ground_Pound"],
	["Ground_Roar_Rocks", "Ground_Pound", "Ground_FireBreath_1"],
	["Ground_Pound", "Ground_Roar_Rocks", "Ground_FireBreath_2"],
	["Ground_Fireball_Points_Player", "Ground_Pound"],
	["Ground_Roar_Summon", "Ground_Roar_Summon", "Ground_Pound"]
]

var standPatterns: Array = [
	["Stand_Roar_Summon", "Stand_Roar_Rocks", "Stand_Gust"],
	["Stand_Fireball_Points_Player", "Stand_Gust"],
	["Stand_Roar_Summon", "Stand_Fireball_Points_Player", "Stand_Roar_Rocks"],
	["Stand_Fireball_Points_All", "Stand_Roar_Rocks", "Stand_Gust"],
]

var animationQueue: Array = []

var currentState: State
var currentHealth: int
var Ground_FSM: AnimationNodeStateMachinePlayback
var Stand_FSM: AnimationNodeStateMachinePlayback

var transition_time_remaining = 0.0  # Remaining cooldown time

var isDead: bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	HitFlash.prepare($Armature/Skeleton3D/Dragonlp as MeshInstance3D)
	if(debug):
		return
	currentHealth = dragon_max_hp
	var level = GameManager.get_level_region() as LevelRegion
	var hpBar = level.DragonHealthRef as DragonHP
	hpBar.set_max_hp(dragon_max_hp)
	hpBar.set_hp_amount(dragon_max_hp)

	Ground_FSM = dragon_animation_tree.get("parameters/Ground_FSM/playback")
	Stand_FSM = dragon_animation_tree.get("parameters/Stand_FSM/playback")
	dragon_animation_tree.set("parameters/Transition/transition_request", "GroundState")
	pass

func _process(delta):
	if(isDead || debug):
		return

	if(currentState == State.Ground):
		var current_animation = Ground_FSM.get_current_node()
		if(current_animation != "Ground_Idle"):
			return
	else:
		var current_animation = Stand_FSM.get_current_node()
		if(current_animation != "Stand_Idle"):
			return

	transition_time_remaining -= delta
	if(transition_time_remaining > 0):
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

		transition_time_remaining = transitionTime
		return

	elif(currentState == State.Ground):
		var randomIndex = randi() % groundPatterns.size()
		var selectedPattern = groundPatterns[randomIndex]
		animationQueue = groundPatterns[randomIndex].duplicate()
	else:
		var randomIndex = randi() % standPatterns.size()
		var selectedPattern = standPatterns[randomIndex]
		animationQueue = standPatterns[randomIndex].duplicate()
	pass

func take_damage(damage: int):
	if(isDead || debug):
		return
	currentHealth = currentHealth - damage
	flash_hit()
	var level = GameManager.get_level_region() as LevelRegion
	var hpBar = level.DragonHealthRef as DragonHP
	hpBar.set_hp_amount(currentHealth)
	if currentState != State.Stand && currentHealth <= dragon_max_hp / 2:
		dragon_animation_tree.set("parameters/Transition/transition_request", "StandState")
		animationQueue.clear()
		transition_time_remaining = 0
		currentState = State.Stand
	if(currentHealth <= 0):
		die()

func flash_hit():
	HitFlash.flash($Armature/Skeleton3D/Dragonlp as MeshInstance3D)

func die():
	isDead = true
	if(currentState == State.Stand):
		Stand_FSM.travel("Stand_Death")
	else:
		Ground_FSM.travel("Ground_Death")
	var level = GameManager.get_level_region() as LevelRegion
	var knightRef = level.PlayerRef as PlayerCharacter
	knightRef.immune = true
