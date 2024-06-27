extends Node

const ROCK_COVER_LAYER_MASK = 1 << 2
const MAX_RAY_DISTANCE = 1000

@export var gust_direction = Vector3(0, 0, 1)
@export var gust_time_secs = 3.0
@export var gust_magnitude_min = 2.0
@export var gust_magnitude_max = 20

@export var dragon_napalm_cast_point: Node3D
@export var dragon_firebreath_cast_point: Node3D

@export var fireball_prefab: PackedScene
@export var fireball_napalm_prefab: PackedScene
@export var firebreath_prefab: PackedScene

@export var rock_summon_fall_speed: float
@export var rock_summon_height_offset: float
@export var rock_summon_reticle_duration: float

@onready var player_character: Node3D = $"../../PlayerCharacter"
@onready var world3d = get_tree().get_root().get_world_3d()

var gust_los_raycast_dest
var doing_gust_attack = false
var gust_magnitude_change_per_second: float
var current_gust_magnitude = 0.0

func _ready():
	gust_los_raycast_dest = (-gust_direction) * 1000
	pass

func basic_fireball_ability():
	#var fireball_instance = fireball_prefab.instantiate()
	#get_tree().root.get_child(0).add_child(fireball_instance)

	#var fireball_cast_vector = dragon_cast_point.global_transform.origin
	#fireball_instance.init(fireball_cast_vector, Vector3(0,0,1), 3)

	pass

func napalm_fireball_ability():
	var fireball_napalm = fireball_napalm_prefab.instantiate()
	get_tree().root.get_child(0).add_child(fireball_napalm)

	fireball_napalm.change_pos(dragon_napalm_cast_point.global_transform.origin)
	fireball_napalm.change_velocity(Vector3(0,1,0.5), 20)

	await get_tree().create_timer(2.0).timeout

	fireball_napalm.change_pos(player_character.global_transform.origin + Vector3(0, 40, 0))
	fireball_napalm.change_velocity(Vector3(0,-1,0), 30)

	pass

func firebreath_ability():
	var firebreath_instance = firebreath_prefab.instantiate()
	get_tree().root.get_child(0).add_child(firebreath_instance)
	firebreath_instance.change_pos(dragon_firebreath_cast_point.global_transform.origin)
	var worldDir = dragon_firebreath_cast_point.to_global(Vector3(0,1,0).normalized())
	var localDir = firebreath_instance.to_local(worldDir).normalized()
	localDir = Vector3(localDir.x, 0, localDir.z)
	firebreath_instance.change_velocity(localDir, 10)

func summon_rocks():
	var level = GameManager.get_level_region() as LevelRegion
	var rock_cover = level.add_rock_cover() as RockCover
	var pos = Vector3(rock_cover.x, rock_summon_height_offset, rock_cover.cover.y)
	rock_cover.change_pos(pos)
	rock_cover.change_velocity(Vector3(0,-1,0), rock_summon_fall_speed)
	var space_state = rock_cover.get_world_3d().direct_space_state
	var rayCastQuery = PhysicsRayQueryParameters3D.create(pos, pos + Vector3(0,-1,0) * MAX_RAY_DISTANCE)
	var rayHit = space_state.intersect_ray(rayCastQuery)
	GameManager.request_target_reticle(rayHit, rock_summon_reticle_duration)

func summon_whelps():
	var level = GameManager.get_level_region() as LevelRegion
	level.add_whelp_spawns()

func wing_gust():
	gust_magnitude_change_per_second = (gust_magnitude_max - gust_magnitude_min) / gust_time_secs
	current_gust_magnitude = gust_magnitude_min
	doing_gust_attack = true

func physics_process(delta):
	if doing_gust_attack:
		current_gust_magnitude += gust_magnitude_change_per_second * delta
		if current_gust_magnitude > gust_magnitude_max:
			doing_gust_attack = false
			current_gust_magnitude = 0.0

		# Raycast from player in opposite direction of gust
		# apply knockback if player is not behind a rock
		var query = PhysicsRayQueryParameters3D.create(
			player_character.global_position,
			player_character.global_position + gust_los_raycast_dest,
			ROCK_COVER_LAYER_MASK
		)
		var collision = world3d.direct_space_state.intersect_ray(query)
		if collision.is_empty():
			player_character.set_knockback(gust_direction, current_gust_magnitude)
