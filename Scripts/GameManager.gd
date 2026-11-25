#GameManager
#Autoloaded
extends Node

enum GameState {
	Load = 0,
	Intro = 1,
	Game = 2,
}

var layer_names = {
	"None": 0,
	"Terrain": 1 << 0,
	"Bounds": 1 << 1,
	"Rock": 1 << 2,
	"Player": 1 << 3,
	"Enemy": 1 << 4,
	"Ability": 1 << 5,
}

@export var load_scene: PackedScene
# Intro and game scenes are big, so they are loaded in the background by path
# once the load screen is already showing instead of at startup.
@export_file("*.tscn") var intro_scene_path: String
@export_file("*.tscn") var game_scene_path: String
var intro_scene: PackedScene
var game_scene: PackedScene

var _level_region: LevelRegion
var current_scene: Node
var full_screen_texture: Texture

var game_state: GameState = GameState.Load
var gameSceneToStart : Node
var loadedScene = true

func _ready():
	var root = get_tree().root
	current_scene = root.get_child(root.get_child_count() - 1)

func change_scene(state: GameState):
	call_deferred("_deferred_switch_scene", state)

func _deferred_switch_scene(state: GameState):
	for child in get_children():
		child.queue_free()

	current_scene.free()
	game_state = state
	if(game_state == GameState.Load):
		current_scene = load_scene.instantiate()

	elif(game_state == GameState.Intro):
		current_scene = _get_intro_scene().instantiate()
		_level_region = current_scene as LevelRegion

	elif(game_state == GameState.Game):
		if(loadedScene):
			current_scene = gameSceneToStart
			loadedScene = false
		else:
			current_scene = _get_game_scene().instantiate()
		_level_region = current_scene as LevelRegion

	get_tree().root.add_child(current_scene)
	get_tree().current_scene = current_scene
	if game_state == GameState.Game:
		get_tree().call_group("game_start", "on_game_start")


func get_level_region() -> LevelRegion:
	return _level_region

func get_layer(bitmask: int) -> String:
	for layer_name in layer_names.keys():
		if layer_names[layer_name] == bitmask:
			return layer_name
	return ""

func get_bitmask(layer_name: String) -> int:
	return layer_names.get(layer_name, 0)

func load_game_scene():
	gameSceneToStart = _get_game_scene().instantiate()


func request_scene_loading():
	ResourceLoader.load_threaded_request(intro_scene_path)
	ResourceLoader.load_threaded_request(game_scene_path)

func scenes_loaded() -> bool:
	if intro_scene != null and game_scene != null:
		return true
	return _is_loaded(intro_scene, intro_scene_path) and _is_loaded(game_scene, game_scene_path)

func _is_loaded(scene: PackedScene, path: String) -> bool:
	return scene != null or ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED

func _get_intro_scene() -> PackedScene:
	if intro_scene == null:
		intro_scene = _fetch(intro_scene_path)
	return intro_scene

func _get_game_scene() -> PackedScene:
	if game_scene == null:
		game_scene = _fetch(game_scene_path)
	return game_scene

# Finishes a background load (blocking only if it is not done yet), or loads directly if never requested.
func _fetch(path: String) -> PackedScene:
	if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		return load(path) as PackedScene
	return ResourceLoader.load_threaded_get(path) as PackedScene


# Renders the real, already-instantiated game scene for a few frames in an isolated
# SubViewport (own 3D world, processing disabled) so every shader, render target and
# GPU upload it needs happens during the load screen. The scene is then lifted back
# out untouched and added to the tree for real when the intro hands over.
func warm_up_game_scene(host: Node, frames: int = 4):
	if gameSceneToStart == null:
		return
	_level_region = gameSceneToStart as LevelRegion
	var warm_viewport := SubViewport.new()
	warm_viewport.own_world_3d = true
	warm_viewport.size = Vector2i(1152, 648)
	warm_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	gameSceneToStart.process_mode = Node.PROCESS_MODE_DISABLED
	warm_viewport.add_child(gameSceneToStart)
	host.add_child(warm_viewport)
	for i in frames:
		await get_tree().process_frame
	warm_viewport.remove_child(gameSceneToStart)
	gameSceneToStart.process_mode = Node.PROCESS_MODE_INHERIT
	warm_viewport.queue_free()


# GPU particle shaders take several seconds each to link in browsers (ANGLE/D3D) and
# freeze the page while they do. CPU particles use the normal mesh shader instead, so
# on web swap in CPU particles for any plain GPU particle system with no script.
func convert_gpu_particles_to_cpu(root: Node):
	for child in root.get_children():
		convert_gpu_particles_to_cpu(child)
	if root is GPUParticles3D and root.get_script() == null and root.process_material is ParticleProcessMaterial:
		var cpu := CPUParticles3D.new()
		cpu.convert_from_particles(root)
		cpu.transform = root.transform
		cpu.material_override = root.material_override
		cpu.cast_shadow = root.cast_shadow
		cpu.visible = root.visible
		var parent := root.get_parent()
		var index := root.get_index()
		var node_name := root.name
		parent.remove_child(root)
		root.queue_free()
		cpu.name = node_name
		parent.add_child(cpu)
		parent.move_child(cpu, index)

