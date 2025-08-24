extends Node2D

# Dolphin Enemy - Medium Danger
# Special behavior: Sine wave swimming pattern with occasional jumps

@export var base_speed: float = 120.0
@export var wave_amplitude: float = 50.0
@export var wave_frequency: float = 3.0
@export var jump_chance: float = 0.3  # 30% chance to jump when player is near

# State management
enum DolphinState { SWIMMING, PREPARING_JUMP, JUMPING, COOLDOWN }
var current_state = DolphinState.SWIMMING
var state_timer: float = 0.0

# Movement variables
var start_y: float
var time_passed: float = 0.0
var original_speed: float
var player_detection_range: float = 200.0

# Jump variables
var jump_target_y: float
var jump_duration: float = 1.5
var jump_cooldown: float = 3.0

func _ready():
	# Store starting position for wave movement
	start_y = position.y
	original_speed = base_speed
	
	# Add to enemy group
	add_to_group("enemies")
	
	# Set up warning indicator (could be a sprite or particles)
	setup_warning_system()

func _process(delta):
	# Update state timer
	state_timer += delta
	time_passed += delta
	
	# Get difficulty multiplier from game
	var difficulty_multiplier = get_difficulty_multiplier()
	var current_speed = base_speed * difficulty_multiplier
	
	# State machine for dolphin behavior
	match current_state:
		DolphinState.SWIMMING:
			handle_swimming_state(delta, current_speed)
		DolphinState.PREPARING_JUMP:
			handle_preparing_jump_state(delta)
		DolphinState.JUMPING:
			handle_jumping_state(delta)
		DolphinState.COOLDOWN:
			handle_cooldown_state(delta, current_speed)
	
	# Remove when off-screen
	if position.x < -100:
		trigger_destruction_effect()
		queue_free()

func handle_swimming_state(delta: float, speed: float):
	# Normal sine wave swimming
	position.x -= speed * delta
	position.y = start_y + sin(time_passed * wave_frequency) * wave_amplitude
	
	# Check if player is nearby and consider jumping
	if should_attempt_jump():
		current_state = DolphinState.PREPARING_JUMP
		state_timer = 0.0
		show_warning_indicator()
		print("Dolphin preparing to jump!")

func handle_preparing_jump_state(delta: float):
	# Slow down and prepare for jump
	position.x -= (base_speed * 0.3) * delta  # Move slower while preparing
	position.y = start_y + sin(time_passed * wave_frequency) * wave_amplitude
	
	# Show visual warning for 1 second
	if state_timer >= 1.0:
		execute_jump()

func handle_jumping_state(delta: float):
	# Fast jump toward player's last known position
	var jump_progress = state_timer / jump_duration
	
	if jump_progress >= 1.0:
		# Jump completed
		current_state = DolphinState.COOLDOWN
		state_timer = 0.0
		hide_warning_indicator()
		print("Dolphin jump completed!")
	else:
		# Interpolate jump movement
		var start_pos_y = start_y
		var target_y = jump_target_y
		position.y = lerp(start_pos_y, target_y, ease_out_quad(jump_progress))
		position.x -= (base_speed * 2.0) * delta  # Move faster during jump

func handle_cooldown_state(delta: float, speed: float):
	# Resume normal swimming after jump
	position.x -= speed * delta
	position.y = start_y + sin(time_passed * wave_frequency) * wave_amplitude
	
	# Return to swimming state after cooldown
	if state_timer >= jump_cooldown:
		current_state = DolphinState.SWIMMING
		state_timer = 0.0

func should_attempt_jump() -> bool:
	# Check if conditions are met for jumping
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return false
	
	# Only jump if player is within detection range
	var distance_to_player = abs(player.global_position.x - position.x)
	if distance_to_player > player_detection_range:
		return false
	
	# Random chance to jump
	return randf() < jump_chance and current_state == DolphinState.SWIMMING

func execute_jump():
	# Start the jump sequence
	current_state = DolphinState.JUMPING
	state_timer = 0.0
	
	# Calculate jump target based on player position
	var player = get_tree().get_first_node_in_group("player")
	if player:
		jump_target_y = player.global_position.y
	else:
		jump_target_y = start_y - 100  # Default jump upward
	
	# Ensure jump target is within screen bounds
	jump_target_y = clamp(jump_target_y, 150, 700)

func setup_warning_system():
	# Create a simple warning indicator (could be enhanced with sprites/particles)
	if not has_node("WarningSprite"):
		var warning = Sprite2D.new()
		warning.name = "WarningSprite"
		warning.modulate = Color.RED
		warning.modulate.a = 0.0  # Start invisible
		add_child(warning)
		
		# Could load an exclamation mark sprite
		# warning.texture = preload("res://assets/warning_icon.png")

func show_warning_indicator():
	if has_node("WarningSprite"):
		var warning = $WarningSprite
		var tween = create_tween()
		tween.tween_property(warning, "modulate:a", 0.8, 0.3)
		tween.parallel().tween_property(warning, "scale", Vector2(1.5, 1.5), 0.3)

func hide_warning_indicator():
	if has_node("WarningSprite"):
		var warning = $WarningSprite
		var tween = create_tween()
		tween.tween_property(warning, "modulate:a", 0.0, 0.2)
		tween.parallel().tween_property(warning, "scale", Vector2(1.0, 1.0), 0.2)

func trigger_destruction_effect():
	# Trigger destruction particle effect when enemy is destroyed
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.particle_effects:
		game_node.particle_effects.play_destruction_effect(global_position, "enemy", 1.2)

func get_difficulty_multiplier() -> float:
	# Get current difficulty from game manager
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_method("get_difficulty_multiplier"):
		return game_node.get_difficulty_multiplier()
	return 1.0

func ease_out_quad(t: float) -> float:
	# Smooth easing function for jump animation
	return 1.0 - (1.0 - t) * (1.0 - t)