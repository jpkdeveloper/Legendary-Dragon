extends Node

const ROCK_COVER_LAYER_MASK = 1 << 2

@export var gust_direction = Vector3(0, 0, 1)
@export var gust_time_secs = 3.0
@export var gust_magnitude_min = 2.0
@export var gust_magnitude_max = 10.0

@export var dragon_napalm_cast_point: Node3D
@export var dragon_firebreath_cast_point: Node3D

@export var target_reticle_prefab: PackedScene
@export var fireball_prefab: PackedScene
@export var fireball_napalm_prefab: PackedScene
@export var firebreath_prefab: PackedScene
@export var whelp_summon_prefab: PackedScene

@export var whelp_summonPoint1: Node3D
@export var whelp_summonPoint2: Node3D
@export var whelp_summonPoint3: Node3D
@export var whelp_summonPoint4: Node3D

@onready var player_character: Node3D = $"../../PlayerCharacter"
@onready var world3d = get_tree().get_root().get_world_3d()

var gust_los_raycast_dest
var doing_gust_attack = false
var gust_magnitude_change_per_second: float
var current_gust_magnitude = 0.0

func _ready():
	gust_los_raycast_dest = (-gust_direction) * 1000
	pass

func _basic_fireball_ability():
	#var fireball_instance = fireball_prefab.instantiate()
	#get_tree().root.get_child(0).add_child(fireball_instance)

	#var fireball_cast_vector = dragon_cast_point.global_transform.origin
	#fireball_instance.init(fireball_cast_vector, Vector3(0,0,1), 3)

	pass

func _napalm_fireball_ability():
	var fireball_napalm = fireball_napalm_prefab.instantiate()
	get_tree().root.get_child(0).add_child(fireball_napalm)

	fireball_napalm.change_pos(dragon_napalm_cast_point.global_transform.origin)
	fireball_napalm.change_velocity(Vector3(0,1,0.5), 20)

	await get_tree().create_timer(2.0).timeout

	fireball_napalm.change_pos(player_character.global_transform.origin + Vector3(0, 40, 0))
	fireball_napalm.change_velocity(Vector3(0,-1,0), 30)

	var target_reticle = target_reticle_prefab.instantiate()
	get_tree().root.get_child(0).add_child(target_reticle)
	target_reticle.global_transform.origin = player_character.global_transform.origin
	await get_tree().create_timer(6.0).timeout
	target_reticle.queue_free()
	pass

func _firebreath_ability():
	var firebreath_instance = firebreath_prefab.instantiate()
	get_tree().root.get_child(0).add_child(firebreath_instance)
	firebreath_instance.change_pos(dragon_firebreath_cast_point.global_transform.origin)
	var worldDir = dragon_firebreath_cast_point.to_global(Vector3(0,1,0).normalized())
	var localDir = firebreath_instance.to_local(worldDir).normalized()
	localDir = Vector3(localDir.x, 0, localDir.z)
	firebreath_instance.change_velocity(localDir, 10)

func _summon_rocks_1():
	var cover_rock = GameManager.add_cover_rock()

	cover_rock.change_pos(player_character.global_transform.origin + Vector3(0, 40, 0))
	cover_rock.change_velocity(Vector3(0,-1,0), 20)

	var target_reticle = target_reticle_prefab.instantiate()
	get_tree().root.get_child(0).add_child(target_reticle)
	target_reticle.global_transform.origin = player_character.global_transform.origin
	await get_tree().create_timer(6.0).timeout
	target_reticle.queue_free()

func _summon_whelps_1():
	var whelp_summon1 = whelp_summon_prefab.instantiate()
	var whelp_summon2 = whelp_summon_prefab.instantiate()
	get_tree().root.get_child(0).add_child(whelp_summon1)
	get_tree().root.get_child(0).add_child(whelp_summon2)

	var whelp_height = Vector3(0, 40, 0)
	whelp_summon1.global_transform.origin = whelp_summonPoint1.global_position + whelp_height
	whelp_summon2.global_transform.origin = whelp_summonPoint2.global_position + whelp_height

func _summon_whelps_2():
	var whelp_summon1 = whelp_summon_prefab.instantiate()
	var whelp_summon2 = whelp_summon_prefab.instantiate()
	var whelp_summon3 = whelp_summon_prefab.instantiate()
	var whelp_summon4 = whelp_summon_prefab.instantiate()
	get_tree().root.get_child(0).add_child(whelp_summon1)
	get_tree().root.get_child(0).add_child(whelp_summon2)
	get_tree().root.get_child(0).add_child(whelp_summon3)
	get_tree().root.get_child(0).add_child(whelp_summon4)

	var whelp_height = Vector3(0, 40, 0)
	whelp_summon1.global_transform.origin = whelp_summonPoint1.global_position + whelp_height
	whelp_summon2.global_transform.origin = whelp_summonPoint2.global_position + whelp_height
	whelp_summon3.global_transform.origin = whelp_summonPoint3.global_position + whelp_height
	whelp_summon4.global_transform.origin = whelp_summonPoint4.global_position + whelp_height

func _wing_gust():
	gust_magnitude_change_per_second = (gust_magnitude_max - gust_magnitude_min) / gust_time_secs
	current_gust_magnitude = gust_magnitude_min
	doing_gust_attack = true

func _physics_process(delta):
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
		if not collision.is_empty():
			player_character.set_knockback(gust_direction, current_gust_magnitude)
