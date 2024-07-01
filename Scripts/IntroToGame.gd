extends Node3D

@export var animationTree: AnimationTree
@export var transitionViewport: SubViewport

func _ready():
	await get_tree().create_timer(1).timeout
	animationTree["parameters/Transition/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE

func to_game_transition():
	var image_texture: ImageTexture = ImageTexture.new()
	var viewport_texture = transitionViewport.get_texture() as ViewportTexture
	GameManager.full_screen_texture = image_texture.create_from_image(viewport_texture.get_image())
	GameManager.change_scene(GameManager.GameState.Game)

func set_transition_texture():
	pass
	#var image_texture: ImageTexture = ImageTexture.new()
	#var viewport_texture = transitionViewport.get_texture() as ViewportTexture
	#GameManager.full_screen_texture = image_texture.create_from_image(viewport_texture.get_image())
	#print("meowkats")
