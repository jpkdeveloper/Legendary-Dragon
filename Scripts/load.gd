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

# On web, the page's own loading bar (downloading + starting the engine) fills to this
# percent, and this screen carries the same bar on from there to 100%.
const WEB_START_PERCENT := 0

const ORANGE := Color(1, 0.35366, 0.204007)
const DARK_PURPLE := Color(0.0649107, 6.70822e-07, 0.0419247)
const BAR_SIZE := Vector2(380, 80)
const BAR_BORDER := 4

var _steps_total := 1
var _steps_done := 0
var _bar: Panel
var _bar_fill: ColorRect
var _bar_label: Label
var _play_button: Button
var _started := false

func _ready():
	# Hide the warm-up geometry so the title can be drawn immediately, then bring
	# it in a piece at a time. Each new material compiles its shader on first draw,
	# which can take a while in a browser; doing it one piece per frame keeps the
	# page responsive and means nothing compiles later during gameplay.
	if OS.has_feature("web"):
		GameManager.convert_gpu_particles_to_cpu(self)
	# The load screen is just the picture, the text and the bar: switch off the heat
	# distortion overlay that comes with the hidden level copy so it doesn't warp the title.
	for overlay in find_children("HeatDistortionPP", "", true, false):
		overlay.visible = false
	var warm_nodes: Array[Node3D] = []
	for child in get_children():
		if child is MeshInstance3D or child.name == "PrimaryLevel":
			child.visible = false
			warm_nodes.append(child)

	# warm-up pieces + prefabs + (scenes loaded, level built, level pre-rendered)
	_steps_total = warm_nodes.size() + WARMUP_PREFABS.size() + 3
	$CanvasLayer/Label.visible = false
	_build_bar()
	_show_progress()

	# Draw the title (2D only) before any 3D rendering, since the first 3D frame
	# is what triggers the long shader compiles.
	get_viewport().disable_3d = true
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().disable_3d = false
	_hide_web_splash()
	# Without threads this loads on the main thread, so only start it once the title is up.
	await get_tree().process_frame
	GameManager.request_scene_loading()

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

func _percent() -> int:
	var base := WEB_START_PERCENT if OS.has_feature("web") else 0
	return int(base + (100.0 - base) * _steps_done / _steps_total)

func _show_progress():
	var p := _percent()
	_bar_label.text = "Loading: %d%%" % p
	_bar_fill.size.x = (BAR_SIZE.x - 2 * BAR_BORDER) * p / 100.0

func _hide_web_splash():
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.hideLoadingSplash && window.hideLoadingSplash()")

func _build_bar():
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_bar = Panel.new()
	_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_bar.offset_left = 20
	_bar.offset_right = 20 + BAR_SIZE.x
	_bar.offset_top = -30 - BAR_SIZE.y
	_bar.offset_bottom = -30
	_bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_bar.clip_contents = true
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_theme_stylebox_override("panel", _button_style(Color(DARK_PURPLE, 0.85), ORANGE))
	layer.add_child(_bar)
	_bar_fill = ColorRect.new()
	_bar_fill.color = Color(ORANGE, 0.35)
	_bar_fill.position = Vector2(BAR_BORDER, BAR_BORDER)
	_bar_fill.size = Vector2(0, BAR_SIZE.y - 2 * BAR_BORDER)
	_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_child(_bar_fill)
	_bar_label = Label.new()
	_bar_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bar_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_bar_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style_text(_bar_label)
	_bar.add_child(_bar_label)

func _style_text(c: Control):
	c.add_theme_font_size_override("font_size", 40)
	c.add_theme_color_override("font_color", ORANGE)
	c.add_theme_color_override("font_shadow_color", DARK_PURPLE)
	c.add_theme_color_override("font_outline_color", Color(0.0923971, 0.0923971, 0.0923971))
	c.add_theme_constant_override("shadow_offset_x", 3)
	c.add_theme_constant_override("shadow_offset_y", 3)
	c.add_theme_constant_override("outline_size", 4)
	c.add_theme_constant_override("shadow_outline_size", 4)

func _show_play_button():
	var button := Button.new()
	button.text = "Play"
	button.focus_mode = Control.FOCUS_ALL
	button.disabled = true
	button.modulate.a = 0.0
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.offset_left = 20
	button.offset_right = 20 + 250
	button.offset_top = -30 - BAR_SIZE.y
	button.offset_bottom = -30
	button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	button.add_theme_font_size_override("font_size", 46)
	# Light text with a thick dark outline and a drop shadow, like the title lettering.
	var ink := Color(0.10, 0.0, 0.06)
	var cream := Color(1.0, 0.97, 0.86)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		button.add_theme_color_override(color_name, cream)
	button.add_theme_color_override("font_outline_color", ink)
	button.add_theme_color_override("font_shadow_color", Color(ink, 0.9))
	button.add_theme_constant_override("outline_size", 9)
	button.add_theme_constant_override("shadow_offset_x", 3)
	button.add_theme_constant_override("shadow_offset_y", 4)
	button.add_theme_constant_override("shadow_outline_size", 9)
	button.add_theme_stylebox_override("normal", _pill_style(Color(1.0, 0.42, 0.16), Color(1.0, 0.82, 0.45)))
	button.add_theme_stylebox_override("hover", _pill_style(Color(1.0, 0.56, 0.24), Color(1.0, 0.92, 0.65)))
	button.add_theme_stylebox_override("pressed", _pill_style(Color(0.88, 0.32, 0.12), Color(1.0, 0.82, 0.45)))
	button.add_theme_stylebox_override("focus", _pill_style(Color(1.0, 0.5, 0.2), Color(1.0, 0.95, 0.75)))
	button.add_theme_stylebox_override("disabled", _pill_style(Color(1.0, 0.42, 0.16), Color(1.0, 0.82, 0.45)))
	button.pressed.connect(_on_play)
	# Same top-most layer as the bar, so nothing in the hidden level copy can swallow clicks.
	_bar.get_parent().add_child(button)
	_play_button = button
	# Fade the loading bar out, then fade the Play button in.
	var tween := create_tween()
	tween.tween_property(_bar, "modulate:a", 0.0, 0.35)
	tween.tween_callback(func(): _bar.visible = false)
	tween.tween_property(button, "modulate:a", 1.0, 0.5)
	await tween.finished
	button.disabled = false
	button.grab_focus()

func _pill_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(4)
	style.set_corner_radius_all(40)
	style.shadow_color = Color(1.0, 0.35, 0.2, 0.5)
	style.shadow_size = 14
	return style

func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(BAR_BORDER)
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
		if instance.has_method("flash_hit"):
			instance.flash_hit()  # compiles the hit-flash overlay shader now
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
