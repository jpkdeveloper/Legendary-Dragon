extends Node

@export var BG_Music: AudioStreamPlayer
@export var Victory_Music: AudioStreamPlayer
@export var Hit1: AudioStreamPlayer
@export var Hit2: AudioStreamPlayer
@export var Shoot: AudioStreamPlayer
@export var Fire: AudioStreamPlayer
@export var Roar1: AudioStreamPlayer
@export var Roar2: AudioStreamPlayer
@export var PlayerAttack: AudioStreamPlayer
@export var PlayerHurt: AudioStreamPlayer
@export var PlayerDeath : AudioStreamPlayer
@export var Charge: AudioStreamPlayer
@export var WhelpAttack: AudioStreamPlayer
@export var WhelpDeath : AudioStreamPlayer
@export var Wind : AudioStreamPlayer
@export var Coin1 : AudioStreamPlayer
@export var Coin2 : AudioStreamPlayer
@export var Coin3 : AudioStreamPlayer
@export var Coin4 : AudioStreamPlayer

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func playHit1():
	Hit1.playing = true;

func playRoar1():
	Roar1.playing = true;

func playRoar2():
	Roar2.playing = true;
