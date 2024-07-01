extends Node

func active_arena_cracks():
	var level = GameManager.get_level_region() as LevelRegion
	var arenaRef = level.ArenaRef as Arena
	arenaRef.animate_crack_alpha(true)

func animate_wind_toggle():
	var level = GameManager.get_level_region() as LevelRegion
	var windRef = level.WindRef as Winds
	windRef.animate_wind_toggle()

func activate_dragon_frame_buffer(time: float):
	var level = GameManager.get_level_region() as LevelRegion
	var bufferRef = level.FrameBufferRef as FrameBuffer
	bufferRef.activate_dragon_frame_buffer(time)

func activate_player_frame_buffer(time: float):
	var level = GameManager.get_level_region() as LevelRegion
	var bufferRef = level.FrameBufferRef as FrameBuffer
	bufferRef.activate_player_frame_buffer(time)

func camera_shake():
	var level = GameManager.get_level_region() as LevelRegion
	var cameraRef = level.Camera as MainCamera
	cameraRef.shake_camera()

func win_game():
	var level = GameManager.get_level_region() as LevelRegion
	level.win_game()
