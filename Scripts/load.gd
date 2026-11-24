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
	_warm_up_shaders()
	await get_tree().create_timer(1).timeout
	GameManager.load_game_scene()
	await get_tree().create_timer(2).timeout
	GameManager.change_scene(GameManager.GameState.Intro)

func _warm_up_shaders():
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var holder := Node3D.new()
	holder.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(holder)
	holder.global_transform = camera.global_transform.translated_local(Vector3(0, 0, -6))

	for prefab in WARMUP_PREFABS:
		var instance := prefab.instantiate()
		_neutralize(instance)
		holder.add_child(instance)
		_restart_particles(instance)

	# Keep them alive for a few frames so they are actually drawn, then clean up.
	for i in 3:
		await get_tree().process_frame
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
