extends Node

const ROCK_COVER_LAYER_MASK = 1 << 2
const MAX_RAY_DISTANCE = 1000

enum NapalmLocations
{
	Even,
	Odd,
	All,
}

@export var gust_time_secs: float = 3.0
@export var gust_magnitude_min: float = 2.0
@export var gust_magnitude_max: float = 20

@export var pound_time_secs: float = 1.0
@export var pound_magnitude_min: float = 5
@export var pound_magnitude_max: float = 30

@export var dragon_napalm_cast_point: Node3D
@export var dragon_firebreath_cast_point: Node3D

@export var fireball_prefab: PackedScene
@export var fireball_napalm_prefab: PackedScene
@export var firebreath_prefab: PackedScene

@export var rock_summon_fall_speed: float
@export var rock_summon_height_offset: float
@export var rock_summon_reticle_duration: float
@export var rock_summon_reticle_offset: float = 0.2

@onready var world3d: World3D = get_tree().get_root().get_world_3d()

var knockback_direction = Vector3(0, 0, 1)
var knockback_los_raycast_dest
var doing_knockback = false
var knockback_magnitude_change_per_second: float
var knockback_time: float
var current_knockback_magnitude = 0.0
var max_knockback_magnitude = 0.0

func _ready():
	knockback_los_raycast_dest = (knockback_direction) * 1000
	pass

func basic_fireball_ability():
	#var fireball_instance = fireball_prefab.instantiate()
	#get_tree().root.get_child(0).add_child(fireball_instance)

	#var fireball_cast_vector = dragon_cast_point.global_transform.origin
	#fireball_instance.init(fireball_cast_vector, Vector3(0,0,1), 3)

	pass

func napalm_fireball_ability_at_player(amount: int):
	var base_position = dragon_napalm_cast_point.global_transform.origin
	var level = GameManager.get_level_region() as LevelRegion
	var player = level.PlayerRef as PlayerCharacter
	var fireballs = []

	for i in range(amount):
		var fireball_napalm = fireball_napalm_prefab.instantiate()
		get_tree().root.get_child(0).add_child(fireball_napalm)
		fireballs.append(fireball_napalm)
		fireball_napalm.change_pos(base_position)
		fireball_napalm.change_velocity(Vector3(0, 1, 0.5), 20)

	await get_tree().create_timer(2.0).timeout

	for i in range(amount):
		fireballs[i].change_pos(player.global_transform.origin + Vector3(0, 40, 0))
		fireballs[i].change_velocity(Vector3(0,-1,0), 30)
		_spawn_target_reticle(player.global_transform.origin, Vector3(0,-1,0))
		await get_tree().create_timer(1).timeout

	pass

func napalm_fireball_ability_at_points(location: NapalmLocations):
	var base_position = dragon_napalm_cast_point.global_transform.origin
	var level = GameManager.get_level_region() as LevelRegion
	var player = level.PlayerRef as PlayerCharacter
	var points = level.fireball_hit_points
	var fireballs = []

	if(location == NapalmLocations.Even):
		for i in range(0, points.size(), 2):
			var fireball_napalm = fireball_napalm_prefab.instantiate()
			get_tree().root.get_child(0).add_child(fireball_napalm)
			fireballs.append([fireball_napalm, points[i].global_position])

	elif(location == NapalmLocations.Odd):
		for i in range(1, points.size(), 2):
			var fireball_napalm = fireball_napalm_prefab.instantiate()
			get_tree().root.get_child(0).add_child(fireball_napalm)
			fireballs.append([fireball_napalm, points[i].global_position])

	else: #All
		for i in range(0, points.size()):
			var fireball_napalm = fireball_napalm_prefab.instantiate()
			get_tree().root.get_child(0).add_child(fireball_napalm)
			fireballs.append([fireball_napalm, points[i].global_position])

	for i in range(fireballs.size()):
		fireballs[i][0].change_pos(base_position)
		fireballs[i][0].change_velocity(Vector3(0, 1, 0.5), 20)

	await get_tree().create_timer(2.0).timeout

	for i in range(fireballs.size()):
		fireballs[i][0].change_pos(fireballs[i][1] + Vector3(0, 40, 0))
		fireballs[i][0].change_velocity(Vector3(0,-1,0), 30)
		_spawn_target_reticle(fireballs[i][1], Vector3(0,-0.5,0))
		await get_tree().create_timer(0.2).timeout

	pass


func napalm_fireball_ability_at_odd_points():
	napalm_fireball_ability_at_points(NapalmLocations.Odd)
func napalm_fireball_ability_at_even_points():
	napalm_fireball_ability_at_points(NapalmLocations.Even)
func napalm_fireball_ability_at_all_points():
	napalm_fireball_ability_at_points(NapalmLocations.All)

func firebreath_ability():
	var firebreath_instance = firebreath_prefab.instantiate()
	get_tree().root.get_child(0).add_child(firebreath_instance)
	firebreath_instance.change_pos(dragon_firebreath_cast_point.global_transform.origin)
	var worldDir = dragon_firebreath_cast_point.to_global(Vector3(0,1,0).normalized())
	var localDir = firebreath_instance.to_local(worldDir).normalized()
	localDir = Vector3(localDir.x, 0, localDir.z)
	firebreath_instance.change_velocity(localDir, 10)

func summon_rocks():
	var level_region = GameManager.get_level_region() as LevelRegion
	var rock_cover = level_region.add_rock_cover()
	var rock_transform_pos = rock_cover.global_position
	var pos = Vector3(rock_transform_pos.x, rock_summon_height_offset, rock_transform_pos.z)
	rock_cover.change_pos(pos)
	rock_cover.change_velocity(Vector3(0,-1,0), rock_summon_fall_speed)
	_spawn_target_reticle(pos, Vector3(0,-1,0))

func summon_whelps():
	var level_region = GameManager.get_level_region() as LevelRegion
	level_region.add_whelp_spawns()

func ground_pound():
	knockback_magnitude_change_per_second = -(pound_magnitude_max - pound_magnitude_min) / pound_time_secs
	current_knockback_magnitude = pound_magnitude_max
	max_knockback_magnitude = pound_magnitude_max
	knockback_time = pound_time_secs
	doing_knockback = true

func wing_gust():
	SoundManager.Wind.playing = true
	knockback_magnitude_change_per_second = (gust_magnitude_max - gust_magnitude_min) / gust_time_secs
	current_knockback_magnitude = gust_magnitude_min
	max_knockback_magnitude = gust_magnitude_max
	knockback_time = gust_time_secs
	doing_knockback = true

func _physics_process(delta):
	var level = GameManager.get_level_region() as LevelRegion
	var player = level.PlayerRef as PlayerCharacter

	if doing_knockback:
		knockback_time -= delta
		if knockback_time <= 0:
			doing_knockback = false
			current_knockback_magnitude = 0.0
			player.set_knockback(knockback_los_raycast_dest, current_knockback_magnitude)
			return
		else:
			current_knockback_magnitude += knockback_magnitude_change_per_second * delta
		# Raycast from player in opposite direction of gust
		# apply knockback if player is not behind a rock
		var query = PhysicsRayQueryParameters3D.create(
			player.global_position,
			player.global_position + -knockback_los_raycast_dest,
			ROCK_COVER_LAYER_MASK
		)
		var collision = world3d.direct_space_state.intersect_ray(query)
		if collision.is_empty():
			player.set_knockback(knockback_los_raycast_dest, current_knockback_magnitude)


func _spawn_target_reticle(pos: Vector3, dir: Vector3):
	var rayHit = _get_raycast_hit(pos, dir)
	if(rayHit.size() == 0):
		return

	var pos_ray_offset = rock_summon_reticle_offset + rayHit.position.y
	var pos_modified = Vector3(rayHit.position.x, pos_ray_offset, rayHit.position.z)
	ParticleManager.request_target_reticle(pos_modified, rock_summon_reticle_duration)

func _get_raycast_hit(pos: Vector3, dir: Vector3) -> Dictionary:
	var space_state = GameManager.get_level_region().get_world_3d().direct_space_state
	var rayCastQuery = PhysicsRayQueryParameters3D.create(pos, pos + dir * MAX_RAY_DISTANCE)
	rayCastQuery.collision_mask = GameManager.get_bitmask("Terrain")
	var rayHit = space_state.intersect_ray(rayCastQuery)
	return rayHit
