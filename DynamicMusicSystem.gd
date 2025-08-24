extends Node

# Dynamic Music System for SnackyShark
# Adjusts music intensity based on gameplay events and player performance

signal intensity_changed(new_level)

# Music intensity levels
enum MusicIntensity {
	CALM = 0,      # Normal swimming
	ACTIVE = 1,    # Collecting fish, building combo
	INTENSE = 2,   # High combo, many enemies
	CRITICAL = 3,  # Low health, boss battle
	EPIC = 4       # Boss battle climax, huge combos
}

# Current intensity level
var current_intensity: int = MusicIntensity.CALM
var target_intensity: int = MusicIntensity.CALM

# Music layers (each layer adds to intensity)
var music_layers = {}
var layer_players = {}

# Intensity factors
var combo_factor: float = 0.0
var danger_factor: float = 0.0
var boss_factor: float = 0.0
var health_factor: float = 1.0
var score_factor: float = 0.0

# Smooth transition
var transition_speed: float = 2.0
var intensity_blend: float = 0.0

# References
var game_node: Node2D
var player_node: Node2D

func _ready():
	# Load music layers
	_load_music_layers()
	
	# Set up layer players
	_setup_layer_players()
	
	# Start with calm music
	_update_music_layers()

func _process(delta):
	# Smoothly transition between intensity levels
	if intensity_blend < float(target_intensity):
		intensity_blend = min(intensity_blend + transition_speed * delta, float(target_intensity))
		_update_music_layers()
	elif intensity_blend > float(target_intensity):
		intensity_blend = max(intensity_blend - transition_speed * delta, float(target_intensity))
		_update_music_layers()

func _load_music_layers():
	# In a real implementation, you'd load different music files for each layer
	# For now, we'll use volume and pitch adjustments on the base track
	music_layers = {
		MusicIntensity.CALM: {
			"volume": -5.0,
			"pitch": 1.0,
			"description": "Calm underwater ambience"
		},
		MusicIntensity.ACTIVE: {
			"volume": -3.0,
			"pitch": 1.05,
			"description": "Rhythmic swimming beats"
		},
		MusicIntensity.INTENSE: {
			"volume": -1.0,
			"pitch": 1.1,
			"description": "Fast-paced action music"
		},
		MusicIntensity.CRITICAL: {
			"volume": 0.0,
			"pitch": 1.15,
			"description": "Urgent danger theme"
		},
		MusicIntensity.EPIC: {
			"volume": 2.0,
			"pitch": 1.2,
			"description": "Epic boss battle music"
		}
	}

func _setup_layer_players():
	# Get reference to the main music player from SoundManager
	var sound_manager = get_tree().get_first_node_in_group("sound_manager")
	if sound_manager and sound_manager.has_node("music_player"):
		layer_players["main"] = sound_manager.get_node("music_player")

func _update_music_layers():
	# Update the main music player based on intensity
	if "main" in layer_players and layer_players["main"]:
		var player = layer_players["main"]
		
		# Interpolate between intensity levels
		var lower_intensity = int(intensity_blend)
		var upper_intensity = min(lower_intensity + 1, MusicIntensity.EPIC)
		var blend_factor = intensity_blend - float(lower_intensity)
		
		# Get settings for both levels
		var lower_settings = music_layers[lower_intensity]
		var upper_settings = music_layers[upper_intensity]
		
		# Interpolate volume and pitch
		var target_volume = lerp(lower_settings["volume"], upper_settings["volume"], blend_factor)
		var target_pitch = lerp(lower_settings["pitch"], upper_settings["pitch"], blend_factor)
		
		# Apply smooth transitions
		player.volume_db = target_volume
		player.pitch_scale = target_pitch

func update_intensity_factors(combo: int, enemies_nearby: int, player_health: int, score: int, boss_active: bool):
	# Update all intensity factors
	
	# Combo factor (0-1 based on combo count)
	combo_factor = clamp(float(combo) / 10.0, 0.0, 1.0)
	
	# Danger factor (0-1 based on nearby enemies)
	danger_factor = clamp(float(enemies_nearby) / 5.0, 0.0, 1.0)
	
	# Boss factor (instant high intensity)
	boss_factor = 1.0 if boss_active else 0.0
	
	# Health factor (inverse - low health = high intensity)
	health_factor = 1.0 - clamp(float(player_health) / 3.0, 0.0, 1.0)
	
	# Score factor (gradual increase with score)
	score_factor = clamp(float(score) / 5000.0, 0.0, 1.0)
	
	# Calculate target intensity
	_calculate_target_intensity()

func _calculate_target_intensity():
	# Calculate weighted intensity score
	var intensity_score = 0.0
	
	# Boss battles override everything
	if boss_factor > 0:
		target_intensity = MusicIntensity.EPIC
		return
	
	# Weight different factors
	intensity_score += combo_factor * 2.0      # Combos heavily influence music
	intensity_score += danger_factor * 1.5     # Enemies moderately influence
	intensity_score += health_factor * 3.0     # Low health strongly influences
	intensity_score += score_factor * 0.5      # Score slightly influences
	
	# Convert score to intensity level
	if intensity_score >= 4.0:
		target_intensity = MusicIntensity.CRITICAL
	elif intensity_score >= 2.5:
		target_intensity = MusicIntensity.INTENSE
	elif intensity_score >= 1.0:
		target_intensity = MusicIntensity.ACTIVE
	else:
		target_intensity = MusicIntensity.CALM
	
	# Emit signal when intensity changes
	if target_intensity != current_intensity:
		current_intensity = target_intensity
		intensity_changed.emit(current_intensity)

func set_boss_battle_mode(active: bool):
	# Special handling for boss battles
	boss_factor = 1.0 if active else 0.0
	_calculate_target_intensity()
	
	if active:
		# Immediate transition for boss battles
		intensity_blend = float(MusicIntensity.EPIC)
		_update_music_layers()

func trigger_event(event_type: String):
	# Handle special music events
	match event_type:
		"fish_collected":
			# Brief intensity spike
			_temporary_intensity_boost(0.5, 1.0)
		"power_up_activated":
			# Medium intensity boost
			_temporary_intensity_boost(1.0, 2.0)
		"enemy_destroyed":
			# Strong intensity boost
			_temporary_intensity_boost(1.5, 1.5)
		"life_lost":
			# Immediate high intensity
			target_intensity = MusicIntensity.CRITICAL
		"game_over":
			# Fade to calm
			target_intensity = MusicIntensity.CALM
			transition_speed = 0.5

func _temporary_intensity_boost(amount: float, duration: float):
	# Create a temporary intensity boost
	intensity_blend = min(intensity_blend + amount, float(MusicIntensity.EPIC))
	
	# Return to normal after duration
	var timer = Timer.new()
	timer.wait_time = duration
	timer.one_shot = true
	timer.timeout.connect(func(): _calculate_target_intensity())
	add_child(timer)
	timer.start()

func get_current_intensity_name() -> String:
	# Return human-readable intensity level
	match current_intensity:
		MusicIntensity.CALM:
			return "Calm Swimming"
		MusicIntensity.ACTIVE:
			return "Active Hunting"
		MusicIntensity.INTENSE:
			return "Intense Action"
		MusicIntensity.CRITICAL:
			return "Critical Danger"
		MusicIntensity.EPIC:
			return "Epic Battle"
	return "Unknown"