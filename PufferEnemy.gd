extends Node2D

# Pufferfish Enemy - Low Danger
# Special behavior: Inflates when player approaches, becoming a larger obstacle

@export var base_speed: float = 80.0
@export var float_amplitude: float = 20.0
@export var float_frequency: float = 2.5
@export var inflation_range: float = 120.0
@export var max_inflation_scale: float = 2.0

# State management
enum PufferState { DEFLATED, INFLATING, INFLATED, DEFLATING }
var current_state = PufferState.DEFLATED
var state_timer: float = 0.0

# Movement variables
var start_y: float
var time_passed: float = 0.0
var original_scale: Vector2
var inflation_speed: float = 2.0
var deflation_speed: float = 1.5

# Visual effects
var inflation_tween: Tween
var spike_particles: CPUParticles2D

func _ready():
	# Store starting values
	start_y = position.y
	original_scale = scale
	
	# Add to enemy group
	add_to_group("enemies")
	add_to_group("puffers")
	
	# Set up visual effects
	setup_spike_effects()
	
	print("Pufferfish spawned - Will inflate when threatened!")

func _process(delta):
	state_timer += delta
	time_passed += delta
	
	# Get difficulty multiplier
	var difficulty_multiplier = get_difficulty_multiplier()
	var current_speed = base_speed * difficulty_multiplier
	
	# Basic movement (same for all states)
	position.x -= current_speed * delta
	position.y = start_y + sin(time_passed * float_frequency) * float_amplitude
	
	# State machine for pufferfish behavior
	match current_state:
		PufferState.DEFLATED:
			handle_deflated_state()
		PufferState.INFLATING:
			handle_inflating_state()
		PufferState.INFLATED:
			handle_inflated_state()
		PufferState.DEFLATING:
			handle_deflating_state()
	
	# Remove when off-screen
	if position.x < -100:
		trigger_destruction_effect()
		queue_free()

func handle_deflated_state():
	# Check if player is approaching
	var player = get_tree().get_first_node_in_group("player")
	if player and is_player_in_range(player, inflation_range):
		start_inflation()

func handle_inflating_state():
	# Visual inflation handled by tween
	# Check if inflation is complete
	if state_timer >= (1.0 / inflation_speed):
		complete_inflation()

func handle_inflated_state():
	# Stay inflated and check if player moved away
	var player = get_tree().get_first_node_in_group("player")
	if not player or not is_player_in_range(player, inflation_range * 1.5):  # Larger range to prevent flickering
		start_deflation()

func handle_deflating_state():
	# Visual deflation handled by tween
	# Check if deflation is complete
	if state_timer >= (1.0 / deflation_speed):
		complete_deflation()

func start_inflation():
	current_state = PufferState.INFLATING
	state_timer = 0.0
	
	# Visual inflation effect
	if inflation_tween:
		inflation_tween.kill()
	
	inflation_tween = create_tween()
	inflation_tween.parallel().tween_property(self, "scale", original_scale * max_inflation_scale, 1.0 / inflation_speed)
	inflation_tween.parallel().tween_property(self, "modulate", Color(1.2, 0.8, 0.8), 1.0 / inflation_speed)  # Reddish tint
	
	# Activate spike particles
	if spike_particles:
		spike_particles.emitting = true
	
	# Slow down movement when inflating
	float_frequency *= 0.5
	
	print("Pufferfish inflating - becoming dangerous!")

func complete_inflation():
	current_state = PufferState.INFLATED
	state_timer = 0.0
	
	# Add pulsing effect when fully inflated
	if inflation_tween:
		inflation_tween.kill()
	
	inflation_tween = create_tween()
	inflation_tween.set_loops()
	inflation_tween.tween_property(self, "scale", original_scale * max_inflation_scale * 1.1, 0.5)
	inflation_tween.tween_property(self, "scale", original_scale * max_inflation_scale, 0.5)
	
	print("Pufferfish fully inflated - maximum danger!")

func start_deflation():
	current_state = PufferState.DEFLATING
	state_timer = 0.0
	
	# Visual deflation effect
	if inflation_tween:
		inflation_tween.kill()
	
	inflation_tween = create_tween()
	inflation_tween.parallel().tween_property(self, "scale", original_scale, 1.0 / deflation_speed)
	inflation_tween.parallel().tween_property(self, "modulate", Color.WHITE, 1.0 / deflation_speed)
	
	# Stop spike particles
	if spike_particles:
		spike_particles.emitting = false
	
	# Resume normal movement speed
	float_frequency *= 2.0
	
	print("Pufferfish deflating - becoming safer")

func complete_deflation():
	current_state = PufferState.DEFLATED
	state_timer = 0.0
	
	print("Pufferfish deflated - back to normal")

func is_player_in_range(player: Node2D, range: float) -> bool:
	var distance = position.distance_to(player.global_position)
	return distance <= range

func setup_spike_effects():
	# Create particle system for spikes/danger indication
	spike_particles = CPUParticles2D.new()
	spike_particles.name = "SpikeParticles"
	spike_particles.emitting = false
	
	# Configure particles
	spike_particles.amount = 20
	spike_particles.lifetime = 0.8
	# Note: emission rate is controlled by amount and lifetime in Godot 4
	
	# Particle properties
	spike_particles.direction = Vector2(0, -1)
	spike_particles.initial_velocity_min = 30.0
	spike_particles.initial_velocity_max = 60.0
	spike_particles.angular_velocity_min = -180.0
	spike_particles.angular_velocity_max = 180.0
	
	# Visual properties
	spike_particles.scale_amount_min = 0.3
	spike_particles.scale_amount_max = 0.8
	spike_particles.color = Color.ORANGE_RED
	
	# Spread
	spike_particles.spread = 45.0
	
	add_child(spike_particles)

func trigger_destruction_effect():
	# Trigger destruction particle effect when enemy is destroyed
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.particle_effects:
		game_node.particle_effects.play_destruction_effect(global_position, "enemy", 0.8)  # Smaller effect for Puffer

func get_difficulty_multiplier() -> float:
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_method("get_difficulty_multiplier"):
		return game_node.get_difficulty_multiplier()
	return 1.0

func get_current_threat_level() -> String:
	# Return threat level based on current state for UI or other systems
	match current_state:
		PufferState.DEFLATED:
			return "low"
		PufferState.INFLATING, PufferState.DEFLATING:
			return "medium"
		PufferState.INFLATED:
			return "high"
		_:
			return "low"
