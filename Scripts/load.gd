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

	# Draw the title (2D only) before any 3D rendering, since the first 3D frame
	# is what triggers the long shader compiles.
	var progress := _make_progress_label()
	get_viewport().disable_3d = true
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().disable_3d = false

	var total := warm_nodes.size() + WARMUP_PREFABS.size() + 1
	var done := 0
	for node in warm_nodes:
		done += 1
		progress.text = "Preparing effects %d%%" % (100 * done / total)
		await get_tree().process_frame
		node.visible = true
		await get_tree().process_frame
	await _warm_up_prefabs(progress, done, total)

	# Keep the load screen up until the big scenes have finished loading.
	progress.text = "Loading..."
	GameManager.request_scene_loading()
	while not GameManager.scenes_loaded():
		await get_tree().process_frame
	GameManager.load_game_scene()
	progress.text = "Preparing level..."
	await get_tree().process_frame
	await GameManager.warm_up_game_scene(self)
	GameManager.change_scene(GameManager.GameState.Intro)

func _warm_up_prefabs(progress: Label, done: int, total: int):
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var holder := Node3D.new()
	holder.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(holder)
	holder.global_transform = camera.global_transform.translated_local(Vector3(0, 0, -6))

	for prefab in WARMUP_PREFABS:
		done += 1
		progress.text = "Preparing effects %d%%" % (100 * done / total)
		await get_tree().process_frame
		var instance := prefab.instantiate()
		_neutralize(instance)
		holder.add_child(instance)
		_restart_particles(instance)
		await get_tree().process_frame
		await get_tree().process_frame
		instance.queue_free()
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

func _make_progress_label() -> Label:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	label.offset_top = -80
	label.offset_bottom = -40
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	label.text = "Loading..."
	layer.add_child(label)
	return label
