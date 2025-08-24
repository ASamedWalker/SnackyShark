extends Area2D

# Environmental Obstacle System - Dynamic underwater hazards
# Creates immersive underwater challenges: currents, whirlpools, moving seaweed

class_name EnvironmentalObstacle

enum ObstacleType { CURRENT, WHIRLPOOL, MOVING_SEAWEED }

@export var obstacle_type: ObstacleType = ObstacleType.CURRENT
@export var base_speed: float = 60.0
@export var effect_strength: float = 1.0
@export var effect_radius: float = 100.0

# Visual and behavior variables
var visual_effects: Node2D
var particle_system: CPUParticles2D
var time_alive: float = 0.0
var animation_time: float = 0.0

# Current-specific variables
var current_direction: Vector2 = Vector2(-1, 0)
var current_force_multiplier: float = 150.0

# Whirlpool-specific variables
var whirlpool_center: Vector2
var rotation_speed: float = 2.0
var suction_strength: float = 80.0
var whirlpool_radius: float = 120.0

# Moving seaweed variables
var seaweed_segments: Array[Node2D] = []
var sway_amplitude: float = 30.0
var sway_frequency: float = 1.5
var growth_segments: int = 5

func _ready():
	# Set up the environmental obstacle
	add_to_group("environmental_obstacles")
	whirlpool_center = position
	
	# Set up collision detection
	setup_collision_area()
	
	# Create visual effects based on type
	setup_visual_effects()
	
	# Connect area signals
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	print("Environmental obstacle created: ", ObstacleType.keys()[obstacle_type])

func setup_collision_area():
	# Create collision shape based on obstacle type
	var collision = CollisionShape2D.new()
	
	match obstacle_type:
		ObstacleType.CURRENT:
			# Rectangular area for current flow
			var rect_shape = RectangleShape2D.new()
			rect_shape.size = Vector2(effect_radius * 2, effect_radius)
			collision.shape = rect_shape
		
		ObstacleType.WHIRLPOOL:
			# Circular area for whirlpool
			var circle_shape = CircleShape2D.new()
			circle_shape.radius = whirlpool_radius
			collision.shape = circle_shape
		
		ObstacleType.MOVING_SEAWEED:
			# Multiple small collision areas for seaweed segments
			var rect_shape = RectangleShape2D.new()
			rect_shape.size = Vector2(40, effect_radius)
			collision.shape = rect_shape
	
	add_child(collision)

func setup_visual_effects():
	# Create visual representation and effects
	visual_effects = Node2D.new()
	visual_effects.name = "VisualEffects"
	add_child(visual_effects)
	
	match obstacle_type:
		ObstacleType.CURRENT:
			create_current_visuals()
		ObstacleType.WHIRLPOOL:
			create_whirlpool_visuals()
		ObstacleType.MOVING_SEAWEED:
			create_seaweed_visuals()

func create_current_visuals():
	# Create flowing water current visual effect
	var current_lines = Node2D.new()
	current_lines.name = "CurrentLines"
	visual_effects.add_child(current_lines)
	
	# Create flowing lines to show current direction
	for i in range(8):
		var line = ColorRect.new()
		line.size = Vector2(60, 3)
		line.color = Color(0.6, 0.8, 1.0, 0.4)
		line.position = Vector2(
			-effect_radius + (i * 30),
			randf_range(-effect_radius/2, effect_radius/2)
		)
		current_lines.add_child(line)
		
		# Animate the flowing lines
		var tween = create_tween()
		tween.set_loops()
		var start_x = line.position.x
		tween.tween_property(line, "position:x", start_x + 100, 2.0)
		tween.tween_callback(func(): line.position.x = start_x - 100)
	
	# Create particle system for water flow
	create_current_particles()

func create_current_particles():
	# Particle system for current flow visualization
	particle_system = CPUParticles2D.new()
	particle_system.name = "CurrentParticles"
	visual_effects.add_child(particle_system)
	
	# Configure particles
	particle_system.amount = 30
	particle_system.lifetime = 3.0
	particle_system.emitting = true
	
	# Emission properties
	particle_system.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particle_system.emission_rect_extents = Vector2(effect_radius, effect_radius/2)
	
	# Movement properties
	particle_system.direction = Vector2(current_direction.x, current_direction.y)
	particle_system.initial_velocity_min = 40.0
	particle_system.initial_velocity_max = 80.0
	
	# Visual properties
	particle_system.scale_amount_min = 0.2
	particle_system.scale_amount_max = 0.6
	particle_system.color = Color(0.7, 0.9, 1.0, 0.6)

func create_whirlpool_visuals():
	# Create swirling whirlpool visual effect
	var whirlpool_rings = Node2D.new()
	whirlpool_rings.name = "WhirlpoolRings"
	visual_effects.add_child(whirlpool_rings)
	
	# Create concentric rings that rotate
	for ring in range(4):
		var ring_segments = Node2D.new()
		whirlpool_rings.add_child(ring_segments)
		
		var ring_radius = (ring + 1) * 25.0
		var segments = 8 + (ring * 2)
		
		for i in range(segments):
			var angle = (i * 2 * PI) / segments
			var segment = ColorRect.new()
			segment.size = Vector2(15, 4)
			segment.position = Vector2(
				cos(angle) * ring_radius - segment.size.x/2,
				sin(angle) * ring_radius - segment.size.y/2
			)
			segment.rotation = angle + PI/2
			segment.color = Color(0.4, 0.6, 0.9, 0.8 - ring * 0.15)
			ring_segments.add_child(segment)
		
		# Animate ring rotation
		var tween = create_tween()
		tween.set_loops()
		var rotation_direction = 1 if ring % 2 == 0 else -1
		var rotation_speed_factor = 1.0 + (ring * 0.3)
		tween.tween_property(ring_segments, "rotation", 
			ring_segments.rotation + (rotation_direction * 2 * PI), 
			3.0 / rotation_speed_factor)
	
	# Create whirlpool particle system
	create_whirlpool_particles()

func create_whirlpool_particles():
	# Spiraling particle system for whirlpool
	particle_system = CPUParticles2D.new()
	particle_system.name = "WhirlpoolParticles"
	visual_effects.add_child(particle_system)
	
	# Configure spiraling particles
	particle_system.amount = 50
	particle_system.lifetime = 4.0
	particle_system.emitting = true
	
	# Emission in point pattern for whirlpool center
	particle_system.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINT
	
	# Orbital motion for spiral effect
	particle_system.orbit_velocity_min = 0.5
	particle_system.orbit_velocity_max = 1.5
	particle_system.radial_accel_min = -20.0
	particle_system.radial_accel_max = -40.0
	
	# Visual properties
	particle_system.scale_amount_min = 0.3
	particle_system.scale_amount_max = 0.8
	particle_system.color = Color(0.5, 0.7, 1.0, 0.7)

func create_seaweed_visuals():
	# Create swaying seaweed visual
	var seaweed_base = Node2D.new()
	seaweed_base.name = "SeaweedBase"
	visual_effects.add_child(seaweed_base)
	
	# Create seaweed segments
	for i in range(growth_segments):
		var segment = ColorRect.new()
		segment.size = Vector2(12, 25)
		segment.position = Vector2(-6, -i * 20)
		segment.color = Color(0.2, 0.6, 0.3, 0.8)
		
		# Add slight taper to segments
		var scale_factor = 1.0 - (i * 0.15)
		segment.scale = Vector2(scale_factor, 1.0)
		
		seaweed_base.add_child(segment)
		seaweed_segments.append(segment)
		
		# Create swaying animation for each segment
		var tween = create_tween()
		tween.set_loops()
		var sway_delay = i * 0.2  # Cascade the sway
		var sway_amount = sway_amplitude * (1.0 + i * 0.1)
		
		tween.tween_interval(sway_delay)
		tween.tween_property(segment, "rotation", sway_amount * 0.02, sway_frequency)
		tween.tween_property(segment, "rotation", -sway_amount * 0.02, sway_frequency)
	
	# Add gentle movement to entire seaweed
	var base_tween = create_tween()
	base_tween.set_loops()
	base_tween.tween_property(seaweed_base, "position:x", seaweed_base.position.x + 10, 3.0)
	base_tween.tween_property(seaweed_base, "position:x", seaweed_base.position.x - 10, 3.0)

func _process(delta):
	time_alive += delta
	animation_time += delta
	
	# Update position based on obstacle type
	match obstacle_type:
		ObstacleType.CURRENT:
			update_current_movement(delta)
		ObstacleType.WHIRLPOOL:
			update_whirlpool_effects(delta)
		ObstacleType.MOVING_SEAWEED:
			update_seaweed_movement(delta)
	
	# Remove obstacle when it goes off screen
	if position.x < -200:
		queue_free()

func update_current_movement(delta):
	# Move current obstacle across screen
	var difficulty_multiplier = get_difficulty_multiplier()
	position.x -= base_speed * difficulty_multiplier * delta

func update_whirlpool_effects(delta):
	# Move whirlpool and update center position
	var difficulty_multiplier = get_difficulty_multiplier()
	position.x -= base_speed * 0.7 * difficulty_multiplier * delta
	whirlpool_center = position
	
	# Intensify whirlpool effects over time
	var intensity = 1.0 + sin(animation_time * 2.0) * 0.3
	suction_strength = 80.0 * intensity

func update_seaweed_movement(delta):
	# Move seaweed with gentle swaying motion
	var difficulty_multiplier = get_difficulty_multiplier()
	position.x -= base_speed * 0.8 * difficulty_multiplier * delta
	
	# Add vertical swaying movement
	var base_y = position.y
	position.y = base_y + sin(animation_time * sway_frequency) * sway_amplitude * 0.5

func _on_area_entered(area: Area2D):
	# Handle when player or other entities enter obstacle area
	if area.is_in_group("player"):
		apply_environmental_effect(area)

func _on_body_entered(body: Node2D):
	# Handle when physics bodies enter obstacle area
	if body.is_in_group("player"):
		apply_environmental_effect(body)

func _on_area_exited(area: Area2D):
	# Handle when entities exit obstacle area
	if area.is_in_group("player"):
		remove_environmental_effect(area)

func _on_body_exited(body: Node2D):
	# Handle when physics bodies exit obstacle area
	if body.is_in_group("player"):
		remove_environmental_effect(body)

func apply_environmental_effect(target: Node):
	# Apply obstacle-specific effects to the target
	if not target or not is_instance_valid(target):
		return
	
	match obstacle_type:
		ObstacleType.CURRENT:
			apply_current_force(target)
		ObstacleType.WHIRLPOOL:
			apply_whirlpool_force(target)
		ObstacleType.MOVING_SEAWEED:
			apply_seaweed_entanglement(target)

func apply_current_force(target: Node):
	# Apply current force to push/pull the target
	if target.has_method("apply_external_force"):
		var force = current_direction * current_force_multiplier * effect_strength
		target.apply_external_force(force)
		print("Current pushing player with force: ", force)
	elif target.has_method("add_velocity"):
		var velocity_change = current_direction * effect_strength * 50
		target.add_velocity(velocity_change)

func apply_whirlpool_force(target: Node):
	# Apply spiraling force toward whirlpool center
	if not target:
		return
	
	var target_pos = target.global_position
	var distance_to_center = target_pos.distance_to(whirlpool_center)
	
	if distance_to_center < whirlpool_radius:
		# Calculate spiral force
		var direction_to_center = (whirlpool_center - target_pos).normalized()
		var tangent_force = Vector2(-direction_to_center.y, direction_to_center.x)
		
		# Combine inward suction and tangential rotation
		var suction_force = direction_to_center * suction_strength
		var rotation_force = tangent_force * rotation_speed * 30
		var total_force = (suction_force + rotation_force) * effect_strength
		
		if target.has_method("apply_external_force"):
			target.apply_external_force(total_force)
		elif target.has_method("add_velocity"):
			target.add_velocity(total_force * 0.5)
		
		print("Whirlpool affecting player - distance: ", distance_to_center)

func apply_seaweed_entanglement(target: Node):
	# Apply entanglement effect that slows down the target
	if target.has_method("apply_slow_effect"):
		target.apply_slow_effect(0.7, 2.0)  # 70% speed for 2 seconds
	elif target.has_method("set_speed_multiplier"):
		target.set_speed_multiplier(0.6)  # Reduce speed to 60%
	
	print("Player entangled in seaweed!")

func remove_environmental_effect(target: Node):
	# Remove obstacle effects when target exits
	match obstacle_type:
		ObstacleType.CURRENT:
			# Current effects are temporary, no cleanup needed
			pass
		ObstacleType.WHIRLPOOL:
			# Whirlpool effects are temporary, no cleanup needed
			pass
		ObstacleType.MOVING_SEAWEED:
			# Remove seaweed entanglement
			if target.has_method("remove_slow_effect"):
				target.remove_slow_effect()
			elif target.has_method("set_speed_multiplier"):
				target.set_speed_multiplier(1.0)  # Restore normal speed

func get_difficulty_multiplier() -> float:
	# Get difficulty multiplier from game manager
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_method("get_difficulty_multiplier"):
		return game_node.get_difficulty_multiplier()
	return 1.0

func get_obstacle_type_name() -> String:
	# Return human-readable obstacle type name
	return ObstacleType.keys()[obstacle_type].to_lower()

func set_obstacle_properties(type: ObstacleType, strength: float = 1.0, radius: float = 100.0):
	# Configure obstacle properties
	obstacle_type = type
	effect_strength = strength
	effect_radius = radius
	
	match type:
		ObstacleType.WHIRLPOOL:
			whirlpool_radius = radius
		ObstacleType.MOVING_SEAWEED:
			growth_segments = int(radius / 20)  # Scale segments with radius

func intensify_effect(multiplier: float):
	# Temporarily intensify the obstacle effect
	var original_strength = effect_strength
	effect_strength *= multiplier
	
	# Return to normal after some time
	var tween = create_tween()
	tween.tween_interval(3.0)
	tween.tween_property(self, "effect_strength", original_strength, 1.0)
