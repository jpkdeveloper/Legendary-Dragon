extends Node3D

@export var health: int = 5
@export var movement_speed: float = 4.0
@export var rotation_speed: float = 0.05
@export var attack_range: float = 2.5
@export var attack_delay_seconds: float = 2.5
@export var attack_time_seconds: float = 1.0

@onready var player = $/root/Level/PlayerCharacter
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var anim_tree: AnimationTree = $Model/whelp_anim_tree
@onready var anim_player: AnimationPlayer = $Model/whelp_anim_player

var movement_delta: float
var isDead: bool = false

var last_player_pos = Vector3.ZERO
var last_attack_time: float = 0.0
var attacking = false

func _ready():
	anim_tree["parameters/State/transition_request"] = "BaseState"
	nav_agent.velocity_computed.connect(Callable(_on_velocity_computed))

func take_damage():
	health -= 0
	if(health <= 0):
		isDead = true
		_die();


func set_movement_target(movement_target: Vector3):
	nav_agent.set_target_position(movement_target)

func _physics_process(delta):
	if isDead || nav_agent.is_navigation_finished():
		return

	movement_delta = movement_speed * delta
	var next_path_position: Vector3 = nav_agent.get_next_path_position()
	var new_velocity: Vector3 = global_position.direction_to(next_path_position) * movement_delta
	if nav_agent.avoidance_enabled:
		nav_agent.set_velocity(new_velocity)
	else:
		_on_velocity_computed(new_velocity)

func _on_velocity_computed(safe_velocity: Vector3):
	global_position = global_position.move_toward(global_position + safe_velocity, movement_delta)

func _process(_delta):
	if(isDead):
		return
	var time = Time.get_unix_time_from_system()
	var distance = global_position.distance_to(player.global_position)

	transform = transform.interpolate_with(transform.looking_at(player.global_position, Vector3(0, 1, 0), true), rotation_speed)

	if attacking:
		if time < last_attack_time + attack_time_seconds:
			# Return early if we're still doing the attack
			return
		else:
			attacking = false
			if distance < attack_range:
				print("TODO: Do damage to player")

	if distance > attack_range:
		# Move towards the player
		if player.global_position != last_player_pos:
			# Player has moved since the last path, update destination
			nav_agent.target_position = player.global_position
			last_player_pos = player.global_position
	else:
		# Within attack range
		nav_agent.target_position = global_position # Stop moving
		if time >= last_attack_time + attack_delay_seconds:
			attacking = true
			last_attack_time = time
			anim_tree["parameters/Attack/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE

func _die():
	anim_tree["parameters/State/transition_request"] = "DeathState"
