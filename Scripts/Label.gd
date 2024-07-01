extends CanvasLayer

@export var player: Node3D
@export var dragon: Node3D

@export var label1: Label
@export var label2: Label

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	#label1.text = "Damage taken: " + str(player.damage_taken)
	label2.text = "Dragon health: " + str(dragon.currentHealth)
