extends Node

func active_arena_cracks():
	var level = GameManager.get_level_region() as LevelRegion
	var arenaRef = level.ArenaRef as Arena
	arenaRef.animate_crack_alpha(true)
