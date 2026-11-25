extends Node
class_name LevelRegion

@export var Camera: MainCamera
@export var PlayerRef: PlayerCharacter
@export var PlayerHealthRef: PlayerHealth
@export var DragonRef: Dragon
@export var DragonHealthRef:DragonHP
@export var FrameBufferRef: FrameBuffer
@export var ArenaRef: Arena
@export var WindRef: Winds
@export var RetryRef: RetryTransition
@export var GoldParticleRef: GoldParticles
@export var WinTextRef: WinText

@export var MAXROCKS: int = 2
@export var MAXWHELPS: int = 12

@export var RockSpawnHeight: float = 30
@export var WhelpSpawnHeight: float = 30

@export var rock_cover_prefab: PackedScene
@export var whelp_prefab: PackedScene

@export var rock_cover_points: Array[Node3D] = []
@export var whelp_spawn_points: Array[Node3D] = []
@export var fireball_hit_points: Array[Node3D] = []

var currentWhelps: Array[Whelp] = []
var rock_cover_occupied_array: = []

func _ready():
	if OS.has_feature("web"):
		GameManager.convert_gpu_particles_to_cpu(self)
	currentWhelps.resize(MAXWHELPS)
	rock_cover_occupied_array.resize(rock_cover_points.size())

func add_rock_cover() -> RockCover:
	if count_non_null_elements(rock_cover_occupied_array) >= MAXROCKS:
		remove_oldest_rock_cover()

	var indices = find_empty_indices(rock_cover_occupied_array)
	var index = select_random_element(indices)

	var rock_cover = rock_cover_prefab.instantiate() as RockCover
	get_tree().root.get_child(0).add_child(rock_cover)

	rock_cover_occupied_array[index] = ([rock_cover, Time.get_unix_time_from_system()])
	rock_cover.global_position = rock_cover_points[index].global_position

	return rock_cover

func remove_oldest_rock_cover():
	var oldest_rock_index = find_oldest_cover_rock_index(rock_cover_occupied_array)
	if oldest_rock_index != -1:
		rock_cover_occupied_array[oldest_rock_index][0].destroy_rock()
		rock_cover_occupied_array[oldest_rock_index] = null

func remove_rock_cover(cover_rock: RockCover):
	for i in range(rock_cover_occupied_array.size()):
		if rock_cover_occupied_array[i] != null && rock_cover_occupied_array[i][0] == cover_rock:
			rock_cover_occupied_array[i][0].destroy_rock()
			rock_cover_occupied_array[i] = null
			return

func remove_all_rock_covers():
	for i in range(rock_cover_occupied_array.size()):
		if rock_cover_occupied_array[i] != null:
			rock_cover_occupied_array[i][0].destroy_rock()
			rock_cover_occupied_array[i] = null
			return

func add_whelp_spawns():
	for spawn_point in whelp_spawn_points:
		if(is_array_full(currentWhelps)):
			return
		var whelp_summon = whelp_prefab.instantiate() as Whelp
		get_tree().root.get_child(0).add_child(whelp_summon)
		var pointLocation = spawn_point.global_position;
		whelp_summon.init(Vector3(pointLocation.x, WhelpSpawnHeight, pointLocation.z))
		for j in range(currentWhelps.size()):
			if(currentWhelps[j] == null):
				currentWhelps[j] = whelp_summon
				break

func remove_whelp_spawn(whelp: Whelp):
	for i in range(currentWhelps.size()):
		if(currentWhelps[i] == whelp):
			whelp.queue_free()
			currentWhelps[i] = null
			return
	pass

func kill_and_remove_whelp_spawns():
	for i in range(currentWhelps.size()):
		if currentWhelps[i] != null:
			currentWhelps[i]._die()
			currentWhelps[i] = null
	pass

func count_non_null_elements(arr: Array):
	var count = 0
	for element in arr:
		if element != null:
			count += 1
	return count

func find_oldest_cover_rock_index(arr: Array):
	var oldest_index = -1
	var oldest_time = INF
	for i in range(len(arr)):
		if arr[i] != null and arr[i][1] < oldest_time:
			oldest_time = arr[i][1]
			oldest_index = i
	return oldest_index

func find_empty_indices(arr):
	var empty_indices = []
	for i in range(len(arr)):
		if arr[i] == null:
			empty_indices.append(i)
	return empty_indices

func select_random_element(arr: Array):
	if len(arr) > 0:
		return arr[randi() % len(arr)]
	return -1

func is_array_full(arr: Array) -> bool:
	for element in arr:
		if element == null:
			return false
	return true

func win_game():
	kill_and_remove_whelp_spawns()
	SoundManager.Victory_Music.playing = true
	PlayerHealthRef._blend_out()
	await get_tree().create_timer(6).timeout
	WinTextRef._blend_in()
	GoldParticleRef.activate()
