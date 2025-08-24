extends Area2D

# PowerUp script for special abilities like Frenzy Chomp
# When collected, grants temporary powers to the player

@export var power_type: String = "frenzy_chomp"
@export var duration: float = 5.0  # How long the power-up lasts
@export var float_speed: float = 15.0
@export var float_amplitude: float = 10.0
@export var rotation_speed: float = 2.0

# Power-up type definitions
var power_up_types = {
	"frenzy_chomp": {
		"name": "Frenzy Chomp",
		"color": Color.GOLD,
		"scale": 1.0,
		"rotation_speed": 2.0
	},
	"speed_dash": {
		"name": "Speed Dash", 
		"color": Color.CYAN,
		"scale": 0.8,
		"rotation_speed": 4.0
	},
	"magnet": {
		"name": "Fish Magnet",
		"color": Color.PURPLE,
		"scale": 1.2,
		"rotation_speed": 1.0
	},
	"size_growth": {
		"name": "Mega Shark",
		"color": Color.ORANGE_RED,
		"scale": 1.4,
		"rotation_speed": 1.5
	},
	"shield": {
		"name": "Protective Shield",
		"color": Color.LIGHT_BLUE,
		"scale": 1.1,
		"rotation_speed": 3.0
	},
	"forward_boost": {
		"name": "Forward Boost",
		"color": Color.LIME_GREEN,  # Brighter green for visibility
		"scale": 1.2,  # Slightly larger for importance
		"rotation_speed": 3.0  # Reduced rotation for readability
	}
}

var start_y: float
var time_passed: float = 0.0

func _ready():
	# Store starting position for floating animation
	start_y = position.y
	
	# Set up collision layers
	collision_layer = 64  # New layer for power-ups
	collision_mask = 16   # Can be collected by player
	
	# Add to power-ups group
	add_to_group("powerups")
	
	# Apply visual style based on power-up type
	apply_power_up_style()

func _process(delta):
	# Get difficulty multiplier from game manager for progressive difficulty
	var difficulty_multiplier = 1.0
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_method("get_difficulty_multiplier"):
		difficulty_multiplier = min(game_node.get_difficulty_multiplier(), 2.0)  # Cap power-up speed at 2x
	
	# Move left with the world with difficulty-adjusted speed (reduced for easier collection)
	position.x -= 60 * difficulty_multiplier * delta
	
	# Floating animation
	time_passed += delta
	position.y = start_y + sin(time_passed * float_speed / 10.0) * float_amplitude
	
	# Rotate for visual appeal
	rotation += rotation_speed * delta
	
	# Remove when off-screen
	if position.x < -100:
		call_deferred("queue_free")

func apply_power_up(player):
	# Apply the power-up effect to the player
	match power_type:
		"frenzy_chomp":
			# Get upgraded duration from game
			var game_node = get_tree().get_first_node_in_group("game")
			var actual_duration = duration
			if game_node and game_node.has_method("get_upgraded_frenzy_duration"):
				actual_duration = game_node.get_upgraded_frenzy_duration()
			
			player.activate_frenzy_mode(actual_duration)
			print("FRENZY CHOMP ACTIVATED! Duration: ", actual_duration, " seconds")
		
		"speed_dash":
			player.activate_speed_dash(3.0)  # 3 second speed boost
			print("SPEED DASH ACTIVATED! Triple speed for 3 seconds!")
		
		"magnet":
			player.activate_magnet(8.0)  # 8 second magnet effect
			print("FISH MAGNET ACTIVATED! Auto-collect nearby fish for 8 seconds!")
		
		"size_growth":
			player.activate_size_growth(6.0)  # 6 second mega shark
			print("MEGA SHARK ACTIVATED! Bigger and stronger for 6 seconds!")
		
		"shield":
			player.activate_shield(10.0)  # 10 second protection
			print("PROTECTIVE SHIELD ACTIVATED! One-hit protection for 10 seconds!")
		
		"forward_boost":
			player.activate_forward_boost()
			print("FORWARD BOOST ACTIVATED! Propelling forward!")
		
		_:
			print("Unknown power-up type: ", power_type)

func apply_power_up_style():
	# Apply visual styling based on power-up type
	if power_type in power_up_types:
		var style = power_up_types[power_type]
		
		# Apply color to main sprite
		if has_node("Sprite2D"):
			$Sprite2D.modulate = style["color"]
		
		# Apply pulsing outline color for glowing effect
		if has_node("OutlineSprite"):
			$OutlineSprite.modulate = Color(style["color"].r, style["color"].g, style["color"].b, 0.4)
			
			# Create pulsing glow effect
			var pulse_tween = create_tween()
			pulse_tween.set_loops()
			pulse_tween.tween_property($OutlineSprite, "modulate:a", 0.8, 0.8)
			pulse_tween.tween_property($OutlineSprite, "modulate:a", 0.2, 0.8)
		
		# Apply scale
		scale = Vector2(style["scale"], style["scale"])
		
		# Apply rotation speed
		rotation_speed = style["rotation_speed"]
		
		# Special effects for forward boost
		if power_type == "forward_boost":
			add_forward_boost_effects()
		
		print("Applied style for ", style["name"], " power-up")

func set_power_type(new_type: String):
	# Set power-up type and update visuals
	power_type = new_type
	apply_power_up_style()

func add_forward_boost_effects():
	# Special visual effects for forward boost power-ups
	
	# Add arrow indicators to show direction
	for i in range(3):
		var arrow = Sprite2D.new()
		arrow.name = "Arrow" + str(i)
		
		# Create simple arrow using HUD plus rotated
		if has_node("Sprite2D") and $Sprite2D.texture:
			arrow.texture = $Sprite2D.texture
			arrow.rotation = PI/2  # Point right
			arrow.scale = Vector2(0.6, 0.6)
			arrow.position = Vector2(30 + (i * 15), 0)  # Trail to the right
			arrow.modulate = Color.LIME_GREEN
			arrow.modulate.a = 0.8 - (i * 0.2)  # Fading trail
			add_child(arrow)
			
			# Animate arrows moving forward
			var move_tween = create_tween()
			move_tween.set_loops()
			move_tween.tween_property(arrow, "position:x", arrow.position.x + 20, 1.0)
			move_tween.tween_callback(func(): arrow.position.x = 30 + (i * 15))
	
	print("Added forward boost visual effects")