extends WorldEnvironment


# Parameters for the lerp
@export var min_energy: float = 4
@export var max_energy: float = 8
@export var lerp_duration: float = 3.0

# Internal variables
var lerp_time: float = 0.0
var lerp_direction: bool = true  # True for forward, False for backward

func _process(delta):
	var lerp_factor = lerp_time / lerp_duration

	var new_energy = lerp(min_energy, max_energy, lerp_factor)
	environment.ambient_light_energy = new_energy

	lerp_time += delta * (1 if lerp_direction else -1)


	if lerp_time >= lerp_duration:
		lerp_time = lerp_duration
		lerp_direction = false
	elif lerp_time <= 0:
		lerp_time = 0
		lerp_direction = true
