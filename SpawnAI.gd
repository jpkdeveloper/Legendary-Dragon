extends RigidBody3D

@export var movement_speed: float = 4.0
@export var attack_range: float = 2.0
@export var attack_time_seconds: float = 0.5
@export var attack_delay_seconds: float = 2.0

@onready var player = $/root/Level/PlayerCharacter
@onready var nav_agent = $NavigationAgent3D

var last_player_pos = Vector3.ZERO
var last_attack_time = 0.0

func _ready():
	nav_agent.velocity_computed.connect(Callable(_on_velocity_computed))

func set_movement_target(movement_target: Vector3):
	nav_agent.set_target_position(movement_target)

func _physics_process(delta):
	if nav_agent.is_navigation_finished():
		return

	var next_path_position: Vector3 = nav_agent.get_next_path_position()
	var new_velocity: Vector3 = global_position.direction_to(next_path_position) * movement_speed
	if nav_agent.avoidance_enabled:
		nav_agent.set_velocity(new_velocity)
	else:
		_on_velocity_computed(new_velocity)

func _on_velocity_computed(safe_velocity: Vector3):
	linear_velocity = safe_velocity

func _process(delta):
	var time = Time.get_unix_time_from_system()

	if time < last_attack_time + attack_time_seconds:
		# Return early if we're still doing the attack
		return

	var pos = global_position
	var player_pos = player.global_position
	var distance = pos.distance_to(player_pos)
	if distance > attack_range:
		# Move towards the player
		if player_pos != last_player_pos:
			# Player has moved since the last path, update destination
			nav_agent.target_position = player_pos
			last_player_pos = player_pos
	elif time >= last_attack_time + attack_time_seconds:
		# Within attack range
		_attack_player()
		last_attack_time = time
		nav_agent.target_position = pos
		sleeping = true

func _attack_player():
	# TODO: Play animation
	await get_tree().create_timer(attack_time_seconds).timeout
	if global_position.distance_to(player.global_position) < attack_range:
		print("TODO: Do damage to player")
		pass
