extends Node3D

# Prefabs spawned mid-fight. Drawing each once during the load screen makes the
# renderer compile their shaders now instead of hitching on first use.
const WARMUP_PREFABS: Array[PackedScene] = [
	preload("res://Prefabs/basic_fireball.tscn"),
	preload("res://Prefabs/napalm.tscn"),
	preload("res://Prefabs/napalm_fireball.tscn"),
	preload("res://Prefabs/fire_breath.tscn"),
	preload("res://Prefabs/hit_particles.tscn"),
	preload("res://Prefabs/shock_wave.tscn"),
	preload("res://Prefabs/sword_slash.tscn"),
	preload("res://Prefabs/target_reticle.tscn"),
	preload("res://Prefabs/rock_cover.tscn"),
	preload("res://Prefabs/gold_particles.tscn"),
	preload("res://Prefabs/WhelpRigidBody3D.tscn"),
]

@onready var _label: Label = $CanvasLayer/Label

var _steps_total := 1
var _steps_done := 0
var _play_button: Button
var _started := false

func _ready():
	# Hide the warm-up geometry so the title can be drawn immediately, then bring
	# it in a piece at a time. Each new material compiles its shader on first draw,
	# which can take a while in a browser; doing it one piece per frame keeps the
	# page responsive and means nothing compiles later during gameplay.
	if OS.has_feature("web"):
		GameManager.convert_gpu_particles_to_cpu(self)
	var warm_nodes: Array[Node3D] = []
	for child in get_children():
		if child is MeshInstance3D or child.name == "PrimaryLevel":
			child.visible = false
			warm_nodes.append(child)

	# warm-up pieces + prefabs + (scenes loaded, level built, level pre-rendered)
	_steps_total = warm_nodes.size() + WARMUP_PREFABS.size() + 3
	_show_progress()
	GameManager.request_scene_loading()

	# Draw the title (2D only) before any 3D rendering, since the first 3D frame
	# is what triggers the long shader compiles.
	get_viewport().disable_3d = true
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().disable_3d = false

	for node in warm_nodes:
		await get_tree().process_frame
		node.visible = true
		await get_tree().process_frame
		_step()
	await _warm_up_prefabs()

	# Wait for the big scenes, build the level, and render it once off-screen.
	while not GameManager.scenes_loaded():
		await get_tree().process_frame
	_step()
	GameManager.load_game_scene()
	await get_tree().process_frame
	_step()
	await GameManager.warm_up_game_scene(self)
	_step()
	_show_play_button()

func _step():
	_steps_done += 1
	_show_progress()

func _show_progress():
	_label.text = "Loading: %d%%" % int(100.0 * _steps_done / _steps_total)

func _show_play_button():
	_label.text = "Loading: 100%"
	_label.visible = false
	var orange := Color(1, 0.35366, 0.204007)
	var dark_purple := Color(0.0649107, 6.70822e-07, 0.0419247)
	var button := Button.new()
	button.text = "Play"
	button.focus_mode = Control.FOCUS_ALL
	button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	button.offset_left = 20
	button.offset_right = 20 + 260
	button.offset_top = -120
	button.offset_bottom = -30
	button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# Same text styling as the "Loading" label (orange with a dark purple shadow and outline).
	button.add_theme_font_size_override("font_size", 50)
	button.add_theme_color_override("font_color", orange)
	button.add_theme_color_override("font_hover_color", Color(1, 0.55, 0.38))
	button.add_theme_color_override("font_pressed_color", Color(1, 0.75, 0.6))
	button.add_theme_color_override("font_focus_color", orange)
	button.add_theme_color_override("font_outline_color", Color(0.0923971, 0.0923971, 0.0923971))
	button.add_theme_color_override("font_shadow_color", dark_purple)
	button.add_theme_constant_override("outline_size", 5)
	button.add_theme_constant_override("shadow_offset_x", 5)
	button.add_theme_constant_override("shadow_outline_size", 5)
	button.add_theme_stylebox_override("normal", _button_style(Color(dark_purple, 0.85), orange))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.16, 0.02, 0.1, 0.95), Color(1, 0.55, 0.38)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.03, 0.0, 0.02, 0.95), Color(1, 0.75, 0.6)))
	button.add_theme_stylebox_override("focus", _button_style(Color(0, 0, 0, 0), Color(1, 0.75, 0.6)))
	button.pressed.connect(_on_play)
	# Its own top-most layer: the load scene's hidden level copy has a full-screen
	# post-processing rectangle that would otherwise sit on top and swallow clicks.
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	layer.add_child(button)
	button.grab_focus()
	_play_button = button

func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(4)
	style.set_corner_radius_all(10)
	return style

func _on_play():
	if _started:
		return
	_started = true
	GameManager.change_scene(GameManager.GameState.Intro)

func _unhandled_input(event):
	# Enter or Space also starts, once the button is showing.
	if _play_button != null and event.is_action_pressed("ui_accept"):
		_on_play()

func _warm_up_prefabs():
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		_steps_done += WARMUP_PREFABS.size()
		return
	var holder := Node3D.new()
	holder.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(holder)
	holder.global_transform = camera.global_transform.translated_local(Vector3(0, 0, -6))

	for prefab in WARMUP_PREFABS:
		await get_tree().process_frame
		var instance := prefab.instantiate()
		_neutralize(instance)
		holder.add_child(instance)
		_restart_particles(instance)
		await get_tree().process_frame
		await get_tree().process_frame
		instance.queue_free()
		_step()
	holder.queue_free()

# Strip gameplay behaviour so the copies only render.
func _neutralize(node: Node):
	for child in node.get_children():
		if child is AudioStreamPlayer or child is AudioStreamPlayer3D or child is Timer:
			child.queue_free()
		else:
			_neutralize(child)
	if node.get_script() != null:
		node.set_script(null)
	if node is CollisionObject3D:
		node.collision_layer = 0
		node.collision_mask = 0
	if node is RigidBody3D:
		node.freeze = true

func _restart_particles(node: Node):
	if node is GPUParticles3D:
		node.emitting = true
		node.restart()
	elif node is CPUParticles3D:
		node.emitting = true
		node.restart()
	for child in node.get_children():
		_restart_particles(child)
