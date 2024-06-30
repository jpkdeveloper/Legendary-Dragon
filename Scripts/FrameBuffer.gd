extends Node
class_name FrameBuffer
@export var dragonViewport: Viewport
@export var playerViewport: Viewport

@export var dragon_texture_rects: Array[TextureRect]
@export var player_texture_rects: Array[TextureRect]
@export var dragon_frames = 20;
@export var player_frames = 10;
@export var dragon_opacity = 0.2;
@export var player_opacity = 0.3;

var overlay_texture: Texture2D

var dragon_frames_active: bool = false
var dragon_frame_counter = 0;
var dragon_frame_iterator: int = 0
var dragon_frame_timer: float = 0
var dragon_clear_timer: float = 0

var player_frames_active: bool = false
var player_frame_counter = 0;
var player_frame_iterator: int = 0
var player_frame_timer: float = 0
var player_clear_timer: float = 0

func _ready():

	for textureRect in dragon_texture_rects:
		textureRect.modulate = Color(1, 1, 1, dragon_opacity)

	for textureRect in player_texture_rects:
		textureRect.modulate = Color(1, 1, 1, player_opacity)

func _process(delta):
	_dragon_frames(delta)
	_player_frames(delta)

func _dragon_frames(delta):
	dragon_frame_timer -= delta

	if(dragon_frame_timer <= 0):
		dragon_frames_active = false

	dragon_frame_counter += 1
	if(dragon_frame_counter >= dragon_frames):
		if(!dragon_frames_active):
			dragon_texture_rects[dragon_frame_iterator].texture = null
		else:
			var image_texture: ImageTexture = ImageTexture.new()
			var viewport_texture = dragonViewport.get_texture() as ViewportTexture
			image_texture = image_texture.create_from_image(viewport_texture.get_image())
			dragon_texture_rects[dragon_frame_iterator].texture = image_texture

		dragon_frame_iterator += 1
		if(dragon_frame_iterator + 1 >= dragon_texture_rects.size()):
			dragon_frame_iterator = 0

		dragon_frame_counter = 0

func _player_frames(delta):
	player_frame_timer -= delta

	if(player_frame_timer <= 0):
		player_frames_active = false

	player_frame_counter += 1
	if(player_frame_counter >= player_frames):
		if(!player_frames_active):
			player_texture_rects[player_frame_iterator].texture = null
		else:
			var image_texture: ImageTexture = ImageTexture.new()
			var viewport_texture = playerViewport.get_texture() as ViewportTexture
			image_texture = image_texture.create_from_image(viewport_texture.get_image())
			player_texture_rects[player_frame_iterator].texture = image_texture

		player_frame_iterator += 1
		if(player_frame_iterator + 1 >= player_texture_rects.size()):
			player_frame_iterator = 0

		player_frame_counter = 0

func activate_dragon_frame_buffer(time: float):
	dragon_frames_active = true
	dragon_frame_timer = time

func activate_player_frame_buffer(time: float):
	player_frames_active = true
	player_frame_timer = time

