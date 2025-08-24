extends Node

# Sound Manager for Snacky Shark
# Handles all audio effects and background music

# Preload sound effects
var sound_effects = {
	"shark_hit": preload("res://assets/sharkHit.wav"),
	"explosion": preload("res://assets/Explosion.wav"),
	"goal": preload("res://assets/goal4.wav"),
	"game_over": preload("res://assets/GO.wav"),
	"background_music": preload("res://assets/gameSong.wav")
}

# Audio players
var sfx_player: AudioStreamPlayer
var music_player: AudioStreamPlayer

func _ready():
	# Add to sound_manager group for easy access
	add_to_group("sound_manager")
	
	# Create audio players
	sfx_player = AudioStreamPlayer.new()
	music_player = AudioStreamPlayer.new()
	music_player.name = "music_player"  # Name it for easy access
	
	add_child(sfx_player)
	add_child(music_player)
	
	# Configure music player
	music_player.stream = sound_effects["background_music"]
	music_player.volume_db = -5  # Background music volume
	
	# Set up looping by connecting the finished signal
	music_player.finished.connect(_on_music_finished)
	
	# Start music automatically
	music_player.play()

func play_sound(sound_name: String, volume: float = 0.0):
	# Play a sound effect
	if sound_name in sound_effects:
		sfx_player.stream = sound_effects[sound_name]
		sfx_player.volume_db = volume
		sfx_player.play()
	else:
		print("Sound not found: ", sound_name)

func play_shark_hit():
	play_sound("shark_hit", -5.0)

func play_explosion():
	play_sound("explosion", -3.0)

func play_goal():
	play_sound("goal", -8.0)

func play_game_over():
	play_sound("game_over", 0.0)

func start_music():
	if not music_player.playing:
		music_player.play()

func stop_music():
	music_player.stop()

func _on_music_finished():
	# Restart the music when it finishes to create a loop
	music_player.play()

func test_audio():
	# Test function to verify audio is working
	play_sound("goal", 0.0)
