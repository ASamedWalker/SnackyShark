extends Area2D

# Fish prey script for Snacky Shark
# Handles different types of fish that the shark can hunt and eat

# Configurable properties that can be set in the editor
@export var type: String = "fish"
@export var points: int = 100

# Movement speeds - fish are nimble and fast
@export var swim_speed: float = 80.0   # Slightly slower than shark
@export var float_speed: float = 25.0  # Natural swimming motion
@export var float_amplitude: float = 12.0  # Gentle up/down movement

# Internal variables for swimming animation
var start_y: float
var time_passed: float = 0.0

func _ready():
	# Store the starting Y position for swimming animation
	start_y = position.y

func _process(delta):
	# Get difficulty multiplier from game manager for progressive difficulty
	var difficulty_multiplier = 1.0
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_method("get_difficulty_multiplier"):
		difficulty_multiplier = min(game_node.get_difficulty_multiplier(), 2.0)  # Cap fish speed at 2x
	
	# Fish swim left (trying to escape) with difficulty-adjusted speed
	position.x -= swim_speed * difficulty_multiplier * delta
	
	# Create a natural swimming motion
	time_passed += delta
	position.y = start_y + sin(time_passed * float_speed / 10.0) * float_amplitude
	
	# Remove fish when it escapes off-screen to the left
	if position.x < -100:
		call_deferred("queue_free")

func set_fish_sprite(sprite_filename: String):
	# Set the fish's individual sprite image
	if has_node("Sprite2D"):
		var sprite_path = "res://assets/" + sprite_filename
		var texture = load(sprite_path)
		$Sprite2D.texture = texture
		# Clear any sprite sheet properties
		$Sprite2D.hframes = 1
		$Sprite2D.vframes = 1
		$Sprite2D.frame = 0
		
		# Special behavior for skeleton fish - make them more sinister
		if "skeleton" in sprite_filename:
			swim_speed = 60.0  # Slower, more menacing
			float_amplitude = 20.0  # More dramatic movement
			$Sprite2D.modulate = Color(1.0, 0.8, 0.8)  # Slightly red tint for danger