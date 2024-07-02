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
@export var intro_scene: PackedScene
@export var game_scene: PackedScene

var _level_region: LevelRegion
var current_scene: Node
var full_screen_texture: Texture

var scene_paths = {}
var game_state: GameState = GameState.Load
var gameSceneToStart : Node
var loadedScene = true

func _ready():
	var root = get_tree().root
	current_scene = root.get_child(root.get_child_count() - 1)
	scene_paths[GameState.Load] = load_scene
	scene_paths[GameState.Intro] = intro_scene
	scene_paths[GameState.Game] = game_scene

func change_scene(state: GameState):
	call_deferred("_deferred_switch_scene", state)

func _deferred_switch_scene(state: GameState):
	for child in get_children():
		child.queue_free()

	current_scene.free()
	game_state = state
	if(game_state == GameState.Load):
		current_scene = scene_paths[GameState.Load].instantiate()

	elif(game_state == GameState.Intro):
		current_scene = scene_paths[GameState.Intro].instantiate()
		_level_region = current_scene as LevelRegion

	elif(game_state == GameState.Game):
		if(loadedScene):
			current_scene = gameSceneToStart
			loadedScene = false
		else:
			current_scene = scene_paths[GameState.Game].instantiate()
		_level_region = current_scene as LevelRegion

	get_tree().root.add_child(current_scene)
	get_tree().current_scene = current_scene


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
	gameSceneToStart = scene_paths[GameState.Game].instantiate()
