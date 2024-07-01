extends Node

func playHit1():
	SoundManager.Hit1.playing = true;

func playRoar1():
	SoundManager.Roar1.playing = true;

func playRoar2():
	SoundManager.Roar2.playing = true;

func playHit2():
	SoundManager.Hit2.playing = true;

func stop_music():
	SoundManager.BG_Music.playing = false;

func start_music():
	SoundManager.BG_Music.playing = true;
