extends Sprite2D

# Simple bubble floating animation for underwater atmosphere
# Bubbles slowly rise and gently sway left and right

@export var float_speed: float = 20.0
@export var sway_amplitude: float = 10.0
@export var sway_speed: float = 1.5
@export var reset_y: float = 900.0
@export var spawn_y: float = 100.0

var time_passed: float = 0.0
var start_x: float

func _ready():
	# Store the starting X position for sway calculation
	start_x = position.x
	# Randomize the starting phase for natural variation
	time_passed = randf() * PI * 2

func _process(delta):
	# Increment time for animation calculations
	time_passed += delta
	
	# Move bubble upward
	position.y -= float_speed * delta
	
	# Add gentle left-right sway
	position.x = start_x + sin(time_passed * sway_speed) * sway_amplitude
	
	# Reset bubble position when it goes off-screen at the top
	if position.y < spawn_y:
		position.y = reset_y
		# Randomize X position slightly for variety
		start_x += randf_range(-20, 20)
		# Keep within screen bounds
		start_x = clamp(start_x, 50, 430)