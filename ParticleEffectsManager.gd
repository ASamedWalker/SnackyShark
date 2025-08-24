extends Node2D

# Particle Effects Manager - Creates immersive visual effects
# Handles eating, splashing, destruction, and environmental particle effects

class_name ParticleEffectsManager

# Effect pools for performance optimization
var bubble_pools: Array[CPUParticles2D] = []
var splash_pools: Array[CPUParticles2D] = []
var destruction_pools: Array[CPUParticles2D] = []

# Configuration
@export var max_pool_size: int = 10
@export var effect_duration: float = 3.0

func _ready():
	# Set up particle effect pools
	add_to_group("particle_effects")
	create_particle_pools()
	print("Particle Effects Manager initialized with pools")

func create_particle_pools():
	# Create reusable particle effect pools for performance
	
	# Bubble effect pool for eating fish
	for i in range(max_pool_size):
		var bubble_particles = create_bubble_effect()
		bubble_particles.emitting = false
		add_child(bubble_particles)
		bubble_pools.append(bubble_particles)
	
	# Splash effect pool for water movement
	for i in range(max_pool_size):
		var splash_particles = create_splash_effect()
		splash_particles.emitting = false
		add_child(splash_particles)
		splash_pools.append(splash_particles)
	
	# Destruction effect pool for obstacles/enemies
	for i in range(max_pool_size):
		var destruction_particles = create_destruction_effect()
		destruction_particles.emitting = false
		add_child(destruction_particles)
		destruction_pools.append(destruction_particles)

func create_bubble_effect() -> CPUParticles2D:
	# Create bubble burst effect for when fish are eaten
	var particles = CPUParticles2D.new()
	
	# Basic properties
	particles.amount = 15
	particles.lifetime = 1.5
	particles.one_shot = true
	
	# Emission properties
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 20.0
	
	# Movement properties
	particles.direction = Vector2(0, -1)
	particles.spread = 45.0
	particles.initial_velocity_min = 30.0
	particles.initial_velocity_max = 80.0
	particles.gravity = Vector2(0, -50)  # Bubbles float upward
	
	# Visual properties
	particles.scale_amount_min = 0.3
	particles.scale_amount_max = 1.2
	particles.scale_amount_curve = create_scale_curve()
	
	# Color animation - bubbles start white and fade to blue
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(1.0, 1.0, 1.0, 0.8))
	gradient.add_point(0.5, Color(0.7, 0.9, 1.0, 0.6))
	gradient.add_point(1.0, Color(0.4, 0.7, 1.0, 0.0))
	particles.color_ramp = gradient
	
	return particles

func create_splash_effect() -> CPUParticles2D:
	# Create water splash effect for movement
	var particles = CPUParticles2D.new()
	
	# Basic properties
	particles.amount = 25
	particles.lifetime = 2.0
	particles.one_shot = true
	
	# Emission properties
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(15, 10)
	
	# Movement properties
	particles.direction = Vector2(0, -1)
	particles.spread = 60.0
	particles.initial_velocity_min = 40.0
	particles.initial_velocity_max = 120.0
	particles.gravity = Vector2(0, 80)  # Water droplets fall
	particles.linear_accel_min = -20.0
	particles.linear_accel_max = -40.0
	
	# Visual properties
	particles.scale_amount_min = 0.2
	particles.scale_amount_max = 0.8
	
	# Color animation - water droplets
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(0.8, 0.95, 1.0, 0.9))
	gradient.add_point(0.7, Color(0.6, 0.85, 1.0, 0.5))
	gradient.add_point(1.0, Color(0.4, 0.7, 0.9, 0.0))
	particles.color_ramp = gradient
	
	return particles

func create_destruction_effect() -> CPUParticles2D:
	# Create explosion effect for destruction
	var particles = CPUParticles2D.new()
	
	# Basic properties
	particles.amount = 30
	particles.lifetime = 2.5
	particles.one_shot = true
	
	# Emission properties
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINT
	
	# Movement properties - explosive burst
	particles.direction = Vector2(1, 0)
	particles.spread = 45.0
	particles.initial_velocity_min = 60.0
	particles.initial_velocity_max = 150.0
	particles.angular_velocity_min = -180.0
	particles.angular_velocity_max = 180.0
	particles.gravity = Vector2(0, 30)
	particles.linear_accel_min = -30.0
	particles.linear_accel_max = -50.0
	
	# Visual properties
	particles.scale_amount_min = 0.4
	particles.scale_amount_max = 1.5
	particles.scale_amount_curve = create_explosion_scale_curve()
	
	# Color animation - fiery explosion colors
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(1.0, 1.0, 0.8, 1.0))
	gradient.add_point(0.3, Color(1.0, 0.6, 0.2, 0.9))
	gradient.add_point(0.6, Color(0.8, 0.3, 0.1, 0.6))
	gradient.add_point(1.0, Color(0.4, 0.2, 0.1, 0.0))
	particles.color_ramp = gradient
	
	return particles

func create_scale_curve() -> Curve:
	# Create scaling curve for bubble effects
	var curve = Curve.new()
	curve.add_point(Vector2(0.0, 0.2))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1.0, 0.1))
	return curve

func create_explosion_scale_curve() -> Curve:
	# Create scaling curve for explosion effects
	var curve = Curve.new()
	curve.add_point(Vector2(0.0, 0.1))
	curve.add_point(Vector2(0.2, 1.2))
	curve.add_point(Vector2(0.8, 0.8))
	curve.add_point(Vector2(1.0, 0.0))
	return curve

# Public interface for triggering effects

func play_eating_effect(pos: Vector2, fish_size: float = 1.0):
	# Play bubble burst effect when fish is eaten
	var particles = get_available_bubble_particle()
	if particles:
		particles.global_position = pos
		particles.amount = int(15 * fish_size)  # More bubbles for bigger fish
		particles.emission_sphere_radius = 20.0 * fish_size
		particles.restart()
		print("Playing eating effect at: ", pos)

func play_splash_effect(pos: Vector2, velocity: Vector2 = Vector2.ZERO, intensity: float = 1.0):
	# Play water splash effect
	var particles = get_available_splash_particle()
	if particles:
		particles.global_position = pos
		particles.amount = int(25 * intensity)
		
		# Adjust splash direction based on movement velocity
		if velocity.length() > 0:
			particles.direction = velocity.normalized()
		else:
			particles.direction = Vector2(0, -1)
		
		particles.initial_velocity_min = 40.0 * intensity
		particles.initial_velocity_max = 120.0 * intensity
		particles.restart()
		print("Playing splash effect at: ", pos, " with intensity: ", intensity)

func play_destruction_effect(pos: Vector2, destruction_type: String = "default", size: float = 1.0):
	# Play destruction effect for obstacles/enemies
	var particles = get_available_destruction_particle()
	if particles:
		particles.global_position = pos
		particles.amount = int(30 * size)
		
		# Customize effect based on destruction type
		match destruction_type:
			"enemy":
				# Red/orange explosion for enemies
				var gradient = Gradient.new()
				gradient.add_point(0.0, Color(1.0, 0.4, 0.4, 1.0))
				gradient.add_point(0.3, Color(1.0, 0.6, 0.2, 0.9))
				gradient.add_point(0.6, Color(0.8, 0.3, 0.1, 0.6))
				gradient.add_point(1.0, Color(0.4, 0.2, 0.1, 0.0))
				particles.color_ramp = gradient
			
			"obstacle":
				# Brown/gray explosion for obstacles
				var gradient = Gradient.new()
				gradient.add_point(0.0, Color(0.8, 0.7, 0.5, 1.0))
				gradient.add_point(0.3, Color(0.6, 0.5, 0.3, 0.9))
				gradient.add_point(0.6, Color(0.4, 0.3, 0.2, 0.6))
				gradient.add_point(1.0, Color(0.2, 0.2, 0.2, 0.0))
				particles.color_ramp = gradient
			
			"powerup":
				# Golden explosion for power-ups
				var gradient = Gradient.new()
				gradient.add_point(0.0, Color(1.0, 1.0, 0.4, 1.0))
				gradient.add_point(0.3, Color(1.0, 0.8, 0.2, 0.9))
				gradient.add_point(0.6, Color(0.8, 0.6, 0.1, 0.6))
				gradient.add_point(1.0, Color(0.4, 0.4, 0.1, 0.0))
				particles.color_ramp = gradient
		
		particles.initial_velocity_min = 60.0 * size
		particles.initial_velocity_max = 150.0 * size
		particles.restart()
		print("Playing destruction effect at: ", pos, " type: ", destruction_type)

func play_power_activation_effect(pos: Vector2, power_type: String = "default"):
	# Special effect for power-up activation
	var particles = get_available_bubble_particle()
	if particles:
		particles.global_position = pos
		particles.amount = 20
		
		# Customize colors based on power type
		var gradient = Gradient.new()
		match power_type:
			"speed_dash":
				gradient.add_point(0.0, Color(0.2, 1.0, 1.0, 0.8))
				gradient.add_point(0.5, Color(0.4, 0.8, 0.8, 0.6))
				gradient.add_point(1.0, Color(0.1, 0.4, 0.4, 0.0))
			"magnet":
				gradient.add_point(0.0, Color(1.0, 0.2, 1.0, 0.8))
				gradient.add_point(0.5, Color(0.8, 0.4, 0.8, 0.6))
				gradient.add_point(1.0, Color(0.4, 0.1, 0.4, 0.0))
			"shield":
				gradient.add_point(0.0, Color(0.2, 0.2, 1.0, 0.8))
				gradient.add_point(0.5, Color(0.4, 0.4, 0.8, 0.6))
				gradient.add_point(1.0, Color(0.1, 0.1, 0.4, 0.0))
			"forward_boost":
				gradient.add_point(0.0, Color(0.2, 1.0, 0.2, 0.8))
				gradient.add_point(0.5, Color(0.4, 0.8, 0.4, 0.6))
				gradient.add_point(1.0, Color(0.1, 0.4, 0.1, 0.0))
			_:
				gradient.add_point(0.0, Color(1.0, 1.0, 1.0, 0.8))
				gradient.add_point(0.5, Color(0.7, 0.9, 1.0, 0.6))
				gradient.add_point(1.0, Color(0.4, 0.7, 1.0, 0.0))
		
		particles.color_ramp = gradient
		particles.restart()
		print("Playing power activation effect at: ", pos, " type: ", power_type)

# Pool management functions

func get_available_bubble_particle() -> CPUParticles2D:
	# Find an available bubble particle from the pool
	for particles in bubble_pools:
		if not particles.emitting:
			return particles
	
	# If all are in use, return the first one (it will restart)
	return bubble_pools[0] if bubble_pools.size() > 0 else null

func get_available_splash_particle() -> CPUParticles2D:
	# Find an available splash particle from the pool
	for particles in splash_pools:
		if not particles.emitting:
			return particles
	
	return splash_pools[0] if splash_pools.size() > 0 else null

func get_available_destruction_particle() -> CPUParticles2D:
	# Find an available destruction particle from the pool
	for particles in destruction_pools:
		if not particles.emitting:
			return particles
	
	return destruction_pools[0] if destruction_pools.size() > 0 else null

# Environmental effects

func create_ambient_bubbles(pos: Vector2):
	# Create gentle ambient bubble effects
	var particles = get_available_bubble_particle()
	if particles:
		particles.global_position = pos
		particles.amount = 8
		particles.lifetime = 4.0
		particles.one_shot = false  # Continuous ambient effect
		particles.emission_sphere_radius = 30.0
		particles.initial_velocity_min = 10.0
		particles.initial_velocity_max = 30.0
		particles.restart()

func stop_ambient_effects():
	# Stop all continuous ambient effects
	for particles in bubble_pools:
		if not particles.one_shot:
			particles.emitting = false
			particles.one_shot = true  # Reset to one-shot mode

# Water trail effect for fast movement

func create_water_trail(start_pos: Vector2, end_pos: Vector2):
	# Create a trail of water droplets between two points
	var distance = start_pos.distance_to(end_pos)
	var direction = (end_pos - start_pos).normalized()
	var trail_points = int(distance / 20.0)  # One effect every 20 pixels
	
	for i in range(trail_points):
		var trail_pos = start_pos + direction * (i * 20.0)
		var particles = get_available_splash_particle()
		if particles:
			particles.global_position = trail_pos
			particles.amount = 5
			particles.lifetime = 1.0
			particles.emission_rect_extents = Vector2(5, 5)
			particles.initial_velocity_min = 20.0
			particles.initial_velocity_max = 40.0
			particles.restart()
			
			# Small delay between trail segments
			await get_tree().create_timer(0.05).timeout

func create_combo_celebration_effect(pos: Vector2, combo_count: int):
	# Special celebration effect for high combos
	var intensity = min(combo_count / 5.0, 3.0)  # Scale with combo but cap at 3x
	
	# Multiple bursts for high combos
	for burst in range(int(intensity)):
		var particles = get_available_destruction_particle()
		if particles:
			particles.global_position = pos + Vector2(randf_range(-20, 20), randf_range(-20, 20))
			particles.amount = int(20 * intensity)
			
			# Rainbow colors for celebration
			var gradient = Gradient.new()
			gradient.add_point(0.0, Color(1.0, 0.2, 0.8, 1.0))
			gradient.add_point(0.2, Color(1.0, 0.6, 0.2, 0.9))
			gradient.add_point(0.4, Color(1.0, 1.0, 0.2, 0.8))
			gradient.add_point(0.6, Color(0.2, 1.0, 0.2, 0.7))
			gradient.add_point(0.8, Color(0.2, 0.6, 1.0, 0.5))
			gradient.add_point(1.0, Color(0.6, 0.2, 1.0, 0.0))
			particles.color_ramp = gradient
			
			particles.initial_velocity_min = 80.0 * intensity
			particles.initial_velocity_max = 200.0 * intensity
			particles.restart()
		
		# Small delay between bursts
		if burst < intensity - 1:
			await get_tree().create_timer(0.1).timeout
