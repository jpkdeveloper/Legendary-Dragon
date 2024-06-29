#GameManager
#Autoloaded
extends Node

enum GameState {
	Load = 0,
	Game = 1
}

var layer_names = {
	"None": 0,
	"Terrain": 1,
	"Bounds": 2,
	"Rock": 3,
	"Player": 4,
	"Enemy": 5,
	"Ability": 6,
}

@export var load_scene: PackedScene
@export var game_scene: PackedScene

var _level_region: LevelRegion
var current_scene: Node

var scene_paths = {}
var game_state: GameState = GameState.Load

func _ready():
	var root = get_tree().root
	current_scene = root.get_child(root.get_child_count() - 1)
	scene_paths[GameState.Load] = load_scene
	scene_paths[GameState.Game] = game_scene

func change_scene(state: GameState):
	call_deferred("_deferred_switch_scene", state)

func _deferred_switch_scene(state: GameState):
	current_scene.free()
	game_state = state
	current_scene = scene_paths[state].instantiate()
	get_tree().root.add_child(current_scene)
	get_tree().current_scene = current_scene

	if(game_state == GameState.Game):
		_level_region = current_scene as LevelRegion
		print(_level_region)
	pass

func get_level_region() -> LevelRegion:
	return _level_region

func get_layer(bitmask: int) -> String:
	for layer_name in layer_names.keys():
		var layer_bitmask = layer_names[layer_name] - 1
		if bitmask & (1 << layer_bitmask) != 0:
			return layer_name
	return ""

# Optional: Method to get bitmask from layer name
func get_bitmask(layer_name: String) -> int:
	return layer_names.get(layer_name)

