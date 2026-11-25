extends RigidBody3D
class_name Whelp

@export var health: int = 5
@export var movement_speed: float = 5.0
@export var rotation_speed: float = 0.1
@export var attack_range: float = 2.5
@export var attack_delay_seconds: float = 1.5
@export var attack_time_seconds: float = 0.6

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var anim_tree: AnimationTree = $Model/whelp_anim_tree
@onready var anim_player: AnimationPlayer = $Model/whelp_anim_player

var movement_delta: float
var isDead: bool = false

var last_attack_time: float = 0.0
var attacking = false

func _ready():
	anim_tree["parameters/State/transition_request"] = "BaseState"
	HitFlash.prepare($Model/metarig/Skeleton3D/Whelp as MeshInstance3D)
	nav_agent.velocity_computed.connect(Callable(_on_velocity_computed))

func init(spawnLocation: Vector3):
	global_position = spawnLocation

func take_damage(amount: int):
	if(isDead):
		return
	health -= amount
	flash_hit()
	if(health <= 0):
		_die();

func flash_hit():
	HitFlash.flash($Model/metarig/Skeleton3D/Whelp as MeshInstance3D)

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

func look_follow(state: PhysicsDirectBodyState3D, current_transform: Transform3D, target_position: Vector3) -> void:
	var forward_local_axis: Vector3 = Vector3(0, 0, 1)
	var forward_dir: Vector3 = (current_transform.basis * forward_local_axis).normalized()
	var target_dir: Vector3 = (target_position - current_transform.origin).normalized()
	var local_speed: float = clampf(rotation_speed, 0, acos(forward_dir.dot(target_dir)))

	#if forward_dir.dot(target_dir) > 1e-4:
	state.angular_velocity = local_speed * forward_dir.cross(target_dir) / state.step

func _integrate_forces(state):
	if isDead:
		return
	var level = GameManager.get_level_region() as LevelRegion
	look_follow(state, global_transform, level.PlayerRef.global_transform.origin)

func _process(_delta):
	if isDead:
		return
	var level = GameManager.get_level_region() as LevelRegion
	var player = level.PlayerRef as PlayerCharacter
	var time = Time.get_unix_time_from_system()
	var distance = global_position.distance_to(player.global_position)

	if attacking:
		if time < last_attack_time + attack_time_seconds:
			# Return early if we're still doing the attack
			return
		else:
			attacking = false
			if distance < attack_range:
				player.take_damage()

	if distance > attack_range:
		# Move towards the player
		if nav_agent.target_position != level.PlayerRef.global_position:
			# Player has moved since the last path, update destination
			nav_agent.target_position = level.PlayerRef.global_position
	else:
		# Within attack range
		nav_agent.target_position = global_position # Stop moving
		if time >= last_attack_time + attack_delay_seconds:
			attacking = true
			last_attack_time = time
			SoundManager.WhelpAttack.playing = true
			anim_tree["parameters/Attack/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE

func _die():
	isDead = true
	anim_tree["parameters/State/transition_request"] = "DeathState"
	SoundManager.WhelpDeath.playing = true
	#stop agent from moving
	await get_tree().create_timer(2.0).timeout
	queue_free()
