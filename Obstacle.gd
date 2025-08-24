extends Node2D

# Dangerous sea creature obstacle for Snacky Shark
# Handles creature movement and attack behavior

# Configurable properties
@export var scroll_speed = 150.0
@export var creature_type: String = "predator"
@export var bob_amplitude: float = 15.0
@export var bob_speed: float = 2.0

# Creature-specific behaviors
var creature_behaviors = {
	"seahorse": {"speed": 120, "bob": 20, "bob_speed": 3.0},
	"turtle": {"speed": 100, "bob": 10, "bob_speed": 1.5},
	"pufferfish": {"speed": 140, "bob": 25, "bob_speed": 4.0},
	"eel": {"speed": 180, "bob": 30, "bob_speed": 5.0},
	"starfish_octopus": {"speed": 90, "bob": 15, "bob_speed": 2.0}
}

# Internal variables
var start_y: float
var time_passed: float = 0.0

func _ready():
	# Store the starting Y position for bobbing animation
	start_y = position.y
	
	# Apply creature-specific behavior
	apply_creature_behavior()

func _process(delta):
	# Get difficulty multiplier from game manager for progressive difficulty
	var difficulty_multiplier = 1.0
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_method("get_difficulty_multiplier"):
		difficulty_multiplier = game_node.get_difficulty_multiplier()
	
	# Move the creature to the left with difficulty-adjusted speed
	position.x -= scroll_speed * difficulty_multiplier * delta
	
	# Add a menacing bobbing motion
	time_passed += delta
	position.y = start_y + sin(time_passed * bob_speed) * bob_amplitude
	
	# Remove creature when it goes off-screen to the left
	if position.x < -100:
		call_deferred("queue_free")

func set_creature_sprite_sheet(folder: String):
	# Set the creature's attacking sprite from their specific folder
	if has_node("CreatureSprite"):
		var texture_path = "res://assets/" + folder + "/Attack.png"
		var texture = load(texture_path)
		$CreatureSprite.texture = texture
		# Set sprite sheet properties (4 attack frames in 1 row)
		$CreatureSprite.hframes = 4
		$CreatureSprite.vframes = 1
		$CreatureSprite.frame = 0  # Start with first attack frame
		
		# Start attack animation
		start_attack_animation()

func set_skeleton_sprite(skeleton_type: String):
	# Use skeleton fish as more menacing enemies
	if has_node("CreatureSprite"):
		var texture_path = "res://assets/fish_" + skeleton_type + "_skeleton.png"
		var texture = load(texture_path)
		$CreatureSprite.texture = texture
		# Skeleton fish are single sprites, not sprite sheets
		$CreatureSprite.hframes = 1
		$CreatureSprite.vframes = 1
		$CreatureSprite.frame = 0
		
		# Make them more menacing
		$CreatureSprite.scale = Vector2(1.5, 1.5)
		$CreatureSprite.modulate = Color(1.2, 0.8, 0.8)  # Reddish tint

func start_attack_animation():
	# Animate through the 4 attack frames
	var tween = create_tween()
	tween.set_loops()
	# Cycle through frames 0, 1, 2, 3 every 0.2 seconds
	tween.tween_method(set_animation_frame, 0, 3, 0.8)

func set_animation_frame(frame: int):
	if has_node("CreatureSprite"):
		$CreatureSprite.frame = frame

func apply_creature_behavior():
	# Apply specific behavior based on creature type
	if creature_type in creature_behaviors:
		var behavior = creature_behaviors[creature_type]
		scroll_speed = behavior["speed"]
		bob_amplitude = behavior["bob"]
		bob_speed = behavior["bob_speed"]
		
		# Add special visual effects for certain creatures
		match creature_type:
			"seahorse":
				# Purple seahorses are graceful
				modulate.a = 0.9  # Slightly transparent
			"pufferfish":
				# Pufferfish bob more dramatically
				scale = Vector2(1.2, 1.2)  # Puffed up!
			"eel":
				# Eels are darker and more menacing
				modulate = Color(0.8, 0.8, 0.8)
			"starfish_octopus":
				# Red creatures are dangerous-looking
				modulate = Color(1.2, 0.9, 0.9)