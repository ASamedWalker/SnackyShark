extends Node2D

# Orca Enemy - High Danger
# Special behavior: Charges at player when in range with telegraphed attacks

@export var base_speed: float = 100.0
@export var charge_speed: float = 300.0
@export var detection_range: float = 250.0
@export var charge_range: float = 150.0
@export var charge_warning_time: float = 1.5

# State management
enum OrcaState { PATROLLING, DETECTING, CHARGING, RECOVERING }
var current_state = OrcaState.PATROLLING
var state_timer: float = 0.0

# Movement variables
var start_y: float
var patrol_amplitude: float = 30.0
var patrol_frequency: float = 1.5
var time_passed: float = 0.0

# Charge variables
var charge_target: Vector2
var charge_start_pos: Vector2
var charge_duration: float = 0.8
var recovery_time: float = 2.0

# Visual effects
var warning_tween: Tween
var size_tween: Tween

func _ready():
	# Store starting position
	start_y = position.y
	
	# Add to enemy group
	add_to_group("enemies")
	add_to_group("orcas")
	
	# Set up visual effects
	setup_visual_effects()
	
	print("Orca spawned - High danger predator!")

func _process(delta):
	state_timer += delta
	time_passed += delta
	
	# Get difficulty multiplier
	var difficulty_multiplier = get_difficulty_multiplier()
	
	# State machine for orca behavior
	match current_state:
		OrcaState.PATROLLING:
			handle_patrol_state(delta, difficulty_multiplier)
		OrcaState.DETECTING:
			handle_detection_state(delta)
		OrcaState.CHARGING:
			handle_charge_state(delta)
		OrcaState.RECOVERING:
			handle_recovery_state(delta, difficulty_multiplier)
	
	# Remove when off-screen
	if position.x < -150:
		trigger_destruction_effect()
		queue_free()

func handle_patrol_state(delta: float, difficulty_multiplier: float):
	# Normal patrol movement with bobbing
	var current_speed = base_speed * difficulty_multiplier
	position.x -= current_speed * delta
	position.y = start_y + sin(time_passed * patrol_frequency) * patrol_amplitude
	
	# Check for player in detection range
	var player = get_tree().get_first_node_in_group("player")
	if player and is_player_in_range(player, detection_range):
		initiate_detection(player)

func handle_detection_state(delta: float):
	# Slow down and focus on player
	position.x -= (base_speed * 0.2) * delta  # Move very slowly while detecting
	
	# Track player position
	var player = get_tree().get_first_node_in_group("player")
	if player:
		# Face toward player (direction calculated but could be used for future AI enhancements)
		var _direction_to_player = (player.global_position - position).normalized()
		
		# Check if player is in charge range
		if is_player_in_range(player, charge_range):
			if state_timer >= charge_warning_time:
				initiate_charge(player)
		else:
			# Player moved away, return to patrol
			if state_timer >= 2.0:
				return_to_patrol()
	else:
		# No player found, return to patrol
		return_to_patrol()

func handle_charge_state(delta: float):
	# Fast charge toward target position
	var charge_progress = state_timer / charge_duration
	
	if charge_progress >= 1.0:
		# Charge completed
		start_recovery()
	else:
		# Interpolate charge movement
		var current_pos = lerp(charge_start_pos, charge_target, ease_in_quad(charge_progress))
		position = current_pos

func handle_recovery_state(delta: float, difficulty_multiplier: float):
	# Slow movement after charge
	position.x -= (base_speed * 0.5 * difficulty_multiplier) * delta
	
	# Slight downward drift during recovery
	position.y += 20 * delta
	
	# Return to patrol after recovery
	if state_timer >= recovery_time:
		return_to_patrol()

func initiate_detection(player: Node2D):
	current_state = OrcaState.DETECTING
	state_timer = 0.0
	
	# Visual warning effects
	show_detection_warning()
	
	print("Orca detected player - preparing to charge!")

func initiate_charge(player: Node2D):
	current_state = OrcaState.CHARGING
	state_timer = 0.0
	
	# Set charge parameters
	charge_start_pos = position
	charge_target = player.global_position
	
	# Add some prediction based on player movement (could be enhanced)
	var player_body = player as CharacterBody2D
	if player_body:
		charge_target += player_body.velocity * 0.3  # Predict where player will be
	
	# Visual and audio effects
	show_charge_effects()
	
	print("Orca charging at position: ", charge_target)

func start_recovery():
	current_state = OrcaState.RECOVERING
	state_timer = 0.0
	
	# Hide warning effects
	hide_warning_effects()
	
	# Brief flash to show impact
	flash_white()
	
	print("Orca charge completed - recovering...")

func return_to_patrol():
	current_state = OrcaState.PATROLLING
	state_timer = 0.0
	start_y = position.y  # Update patrol center
	
	# Reset visual effects
	hide_warning_effects()
	
	print("Orca returning to patrol")

func is_player_in_range(player: Node2D, range: float) -> bool:
	var distance = position.distance_to(player.global_position)
	return distance <= range

func setup_visual_effects():
	# Create warning overlay
	if not has_node("WarningOverlay"):
		var overlay = ColorRect.new()
		overlay.name = "WarningOverlay"
		overlay.size = Vector2(80, 60)  # Adjust based on orca sprite size
		overlay.position = Vector2(-40, -30)  # Center on orca
		overlay.color = Color.RED
		overlay.color.a = 0.0  # Start invisible
		add_child(overlay)

func show_detection_warning():
	if has_node("WarningOverlay"):
		var overlay = $WarningOverlay
		warning_tween = create_tween()
		warning_tween.set_loops()
		warning_tween.tween_property(overlay, "color:a", 0.3, 0.3)
		warning_tween.tween_property(overlay, "color:a", 0.0, 0.3)

func show_charge_effects():
	# Increase size during charge
	size_tween = create_tween()
	size_tween.tween_property(self, "scale", Vector2(1.4, 1.4), 0.2)
	
	# Change color to indicate danger
	modulate = Color.RED

func hide_warning_effects():
	if warning_tween:
		warning_tween.kill()
	
	if has_node("WarningOverlay"):
		$WarningOverlay.color.a = 0.0
	
	if size_tween:
		size_tween.kill()
	
	# Reset scale and color
	scale = Vector2(1.0, 1.0)
	modulate = Color.WHITE

func flash_white():
	var flash_tween = create_tween()
	flash_tween.tween_property(self, "modulate", Color.WHITE, 0.1)
	flash_tween.tween_property(self, "modulate", Color(1.5, 1.5, 1.5), 0.05)
	flash_tween.tween_property(self, "modulate", Color.WHITE, 0.1)

func trigger_destruction_effect():
	# Trigger destruction particle effect when enemy is destroyed
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.particle_effects:
		game_node.particle_effects.play_destruction_effect(global_position, "enemy", 1.5)  # Larger effect for Orca

func get_difficulty_multiplier() -> float:
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_method("get_difficulty_multiplier"):
		return game_node.get_difficulty_multiplier()
	return 1.0

func ease_in_quad(t: float) -> float:
	return t * t
