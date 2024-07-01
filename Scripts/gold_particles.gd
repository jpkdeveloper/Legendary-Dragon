extends GPUParticles3D
class_name GoldParticles

var sound_tracks = []
var rng = RandomNumberGenerator.new()
var audio_cooldown_max = 0.25
var current_audio_cooldown = 0

func _ready():
	emitting = false
	sound_tracks.append(SoundManager.Coin1)
	sound_tracks.append(SoundManager.Coin2)
	sound_tracks.append(SoundManager.Coin3)
	sound_tracks.append(SoundManager.Coin4)

func activate():
	emitting = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if(emitting):
		current_audio_cooldown -= delta
		if(current_audio_cooldown < 0):
			var current_track_index = rng.randi_range(0, sound_tracks.size() - 1)
			sound_tracks[current_track_index].playing = true
			current_audio_cooldown = audio_cooldown_max

