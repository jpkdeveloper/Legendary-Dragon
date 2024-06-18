extends Node

const INITIAL_ATTACK_DELAY = 3.0

const GUST_COOLDOWN = 10.0
const GUST_KNOCKBACK_DIRECTION = Vector3(0, 0, 1)
const GUST_TIME_SECONDS = 3.0
const GUST_MAGNITUDE_MIN = 2.0
const GUST_MAGNITUDE_MAX = 35.0

var doing_gust_attack = false
var gust_magnitude_change_per_second: float
var current_gust_magnitude = 0.0

@export var dragon_animation_player: AnimationPlayer
@export var dragon_animation: String

@onready var player = get_node("/root/Level/PlayerCharacter")

# Called when the node enters the scene tree for the first time.
func _ready():
	_attack_cycle()

func _attack_cycle():
	await get_tree().create_timer(INITIAL_ATTACK_DELAY).timeout
	while true:
		#start_gust_attack()
		await get_tree().create_timer(GUST_COOLDOWN).timeout

func start_gust_attack():
	dragon_animation_player.play(dragon_animation)
	gust_magnitude_change_per_second = (GUST_MAGNITUDE_MAX - GUST_MAGNITUDE_MIN) / GUST_TIME_SECONDS
	current_gust_magnitude = GUST_MAGNITUDE_MIN
	doing_gust_attack = true

func _physics_process(delta):
	if doing_gust_attack:
		current_gust_magnitude += gust_magnitude_change_per_second * delta
		if current_gust_magnitude > GUST_MAGNITUDE_MAX:
			doing_gust_attack = false
			current_gust_magnitude = 0.0
		player.set_knockback(GUST_KNOCKBACK_DIRECTION, current_gust_magnitude)
