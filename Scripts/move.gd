extends Node

# Properties
const MOVE_DISTANCE = 5.0  # Distance to move left and right
const MOVE_DURATION = 2.0  # Time to complete one full movement (seconds)

# Internal variables

func _ready():
	start_movement()

func start_movement():
	var tween : Tween
	var positions = [
		self.position,
		self.position + Vector3(MOVE_DISTANCE, 0, 0)
	]
	var position_idx = 0

	while true:
		tween = create_tween()
		tween.set_trans(Tween.TRANS_LINEAR)
		tween.set_ease(Tween.EASE_IN_OUT)
		position_idx = (position_idx + 1) % len(positions)
		var target_position = positions[position_idx]
		tween.tween_property(self, "position", target_position, MOVE_DURATION)
		await tween.finished
		tween.kill()
