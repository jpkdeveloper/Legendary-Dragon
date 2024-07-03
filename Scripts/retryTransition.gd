extends SubViewport
class_name RetryTransition

func retry():
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	await get_tree().process_frame
	await get_tree().process_frame

	var level = GameManager.get_level_region() as LevelRegion
	var knightRef = level.PlayerRef as PlayerCharacter
	knightRef.current_color = knightRef.originalColor

	var windRef = level.WindRef as Winds
	windRef.current_wind_color = windRef.default_wind_color_value

	var winRef = level.WinTextRef as WinText
	winRef.current_color = winRef.original_color


	var image_texture: ImageTexture = ImageTexture.new()
	var viewport_texture = get_texture() as ViewportTexture
	GameManager.full_screen_texture = image_texture.create_from_image(viewport_texture.get_image())
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	GameManager.change_scene(GameManager.GameState.Game)
