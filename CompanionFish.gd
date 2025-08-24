extends Node2D

# AI Companion Helper Fish
# A friendly fish that assists the player in various ways

signal item_collected(item_type, points)
signal danger_warning(danger_type, position)

# Companion states
enum CompanionState {
	FOLLOWING,      # Following the player
	COLLECTING,     # Moving to collect an item
	WARNING,        # Warning about danger
	CELEBRATING,    # Celebrating with player
	PROTECTING      # Protecting player from danger
}

# Current state
var current_state: int = CompanionState.FOLLOWING
var player: Node2D = null
var target_item: Node2D = null
var current_danger: Node2D = null

# Movement parameters
var follow_distance: float = 100.0
var movement_speed: float = 250.0
var collection_radius: float = 200.0
var danger_detection_radius: float = 300.0

# Behavior parameters
var loyalty_level: float = 1.0  # How helpful the companion is
var bravery_level: float = 0.7  # How willing to face danger
var collection_efficiency: float = 0.8  # How good at collecting items

# Visual parameters
var base_color: Color = Color.CYAN
var warning_color: Color = Color.RED
var happy_color: Color = Color.GOLD

# Animation variables
var bob_amplitude: float = 10.0
var bob_frequency: float = 2.0
var time_alive: float = 0.0

# Performance optimization
var performance_timer: float = 0.0

# Sprite and components
var sprite: Sprite2D
var collision_area: Area2D
var detection_area: Area2D
var glow_effect: Sprite2D

func _ready():
	# Find player
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("CompanionFish: No player found!")
		queue_free()
		return
	
	# Set up visual components
	_setup_visuals()
	
	# Set up collision detection
	_setup_collision()
	
	# Start following player
	position = player.position + Vector2(follow_distance, 0)
	
	print("AI Companion Fish activated! 🐟")

func _setup_visuals():
	# Main sprite
	sprite = Sprite2D.new()
	sprite.texture = preload("res://assets/fish_green.png")
	sprite.scale = Vector2(0.6, 0.6)  # Smaller than player
	sprite.modulate = base_color
	add_child(sprite)
	
	# Glow effect for special states
	glow_effect = Sprite2D.new()
	glow_effect.texture = preload("res://assets/fish_green.png")
	glow_effect.scale = Vector2(0.7, 0.7)
	glow_effect.modulate = Color(1, 1, 1, 0.3)
	glow_effect.visible = false
	add_child(glow_effect)
	move_child(glow_effect, 0)  # Behind main sprite

func _setup_collision():
	# Collection area
	collision_area = Area2D.new()
	collision_area.collision_layer = 0
	collision_area.collision_mask = 32  # Collectibles layer
	
	var collision_shape = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 20.0
	collision_shape.shape = shape
	collision_area.add_child(collision_shape)
	
	add_child(collision_area)
	
	# Detection area for dangers
	detection_area = Area2D.new()
	detection_area.collision_layer = 0
	detection_area.collision_mask = 4  # Enemy layer
	
	var detection_shape = CollisionShape2D.new()
	var detection_circle = CircleShape2D.new()
	detection_circle.radius = danger_detection_radius
	detection_shape.shape = detection_circle
	detection_area.add_child(detection_shape)
	
	add_child(detection_area)
	
	# Connect signals
	collision_area.area_entered.connect(_on_item_collected)
	detection_area.area_entered.connect(_on_danger_detected)
	detection_area.area_exited.connect(_on_danger_exited)

func _process(delta):
	if not player:
		return
	
	time_alive += delta
	performance_timer += delta
	
	# Update behavior based on state (less frequently for performance)
	if performance_timer >= 0.1:  # Update every 0.1 seconds instead of every frame
		match current_state:
			CompanionState.FOLLOWING:
				_follow_player(delta * 10)  # Compensate for reduced frequency
				if performance_timer >= 0.3:  # Scan for items less frequently
					_scan_for_items()
			CompanionState.COLLECTING:
				_move_to_collect(delta * 10)
			CompanionState.WARNING:
				_warn_about_danger(delta * 10)
			CompanionState.CELEBRATING:
				_celebrate(delta * 10)
			CompanionState.PROTECTING:
				_protect_player(delta * 10)
		
		performance_timer = 0.0
	else:
		# Still do basic following every frame but simpler
		match current_state:
			CompanionState.FOLLOWING:
				_follow_player(delta)
			CompanionState.COLLECTING:
				_move_to_collect(delta)
			CompanionState.WARNING:
				_warn_about_danger(delta)
			CompanionState.CELEBRATING:
				_celebrate(delta)
			CompanionState.PROTECTING:
				_protect_player(delta)
	
	# Apply bobbing animation (every frame for smoothness)
	sprite.position.y = sin(time_alive * bob_frequency) * bob_amplitude
	
	# Update rotation to face movement direction
	if velocity.length() > 10:
		sprite.rotation = velocity.angle()

var velocity: Vector2 = Vector2.ZERO

func _follow_player(delta):
	# Follow the player at a comfortable distance
	var distance_to_player = position.distance_to(player.position)
	var desired_position = player.position + Vector2(-follow_distance, sin(time_alive) * 30)
	
	if distance_to_player > follow_distance * 1.5:
		# Move closer to player
		var direction = (desired_position - position).normalized()
		velocity = direction * movement_speed
		position += velocity * delta
	else:
		# Gentle following movement
		var direction = (desired_position - position).normalized()
		velocity = direction * movement_speed * 0.5
		position += velocity * delta
	
	# Match player's vertical movement loosely
	if abs(player.velocity.y) > 50:
		position.y = lerp(position.y, player.position.y, 2.0 * delta)

func _scan_for_items():
	# Look for nearby collectibles
	var collectibles = get_tree().get_nodes_in_group("collectibles")
	var closest_item = null
	var closest_distance = collection_radius
	
	for item in collectibles:
		if not is_instance_valid(item) or not item.visible:
			continue
			
		var distance = position.distance_to(item.position)
		if distance < closest_distance:
			# Check if it's worth collecting based on efficiency
			if randf() < collection_efficiency:
				closest_distance = distance
				closest_item = item
	
	if closest_item:
		# Start collecting
		target_item = closest_item
		current_state = CompanionState.COLLECTING
		sprite.modulate = happy_color
		glow_effect.visible = true

func _move_to_collect(delta):
	if not target_item or not is_instance_valid(target_item):
		# Item disappeared, return to following
		current_state = CompanionState.FOLLOWING
		sprite.modulate = base_color
		glow_effect.visible = false
		return
	
	# Move toward the item
	var direction = (target_item.position - position).normalized()
	velocity = direction * movement_speed * 1.5  # Faster when collecting
	position += velocity * delta
	
	# Check if close enough to collect
	if position.distance_to(target_item.position) < 30:
		_collect_item()

func _collect_item():
	if target_item and is_instance_valid(target_item):
		# Get item data before it's freed
		var points = target_item.get("points") if target_item.has_method("get") else 10
		var item_type = target_item.get("type") if target_item.has_method("get") else "fish"
		
		# Collect the item
		if target_item.has_method("collect"):
			target_item.collect()
		else:
			target_item.visible = false
			target_item.queue_free()
		
		# Emit signal for game to handle points
		item_collected.emit(item_type, points * loyalty_level)
		
		# Visual feedback
		_create_collection_effect()
		
		# Return to following
		current_state = CompanionState.FOLLOWING
		sprite.modulate = base_color
		glow_effect.visible = false
		target_item = null

func _warn_about_danger(delta):
	if not current_danger or not is_instance_valid(current_danger):
		current_state = CompanionState.FOLLOWING
		sprite.modulate = base_color
		return
	
	# Flash warning color
	sprite.modulate = warning_color if int(time_alive * 4) % 2 == 0 else base_color
	
	# Position between player and danger
	var danger_direction = (current_danger.position - player.position).normalized()
	var warning_position = player.position + danger_direction * 80
	position = position.lerp(warning_position, 5.0 * delta)
	
	# Face the danger
	sprite.rotation = danger_direction.angle()

func _celebrate(delta):
	# Spin and change colors
	sprite.rotation += 10.0 * delta
	sprite.modulate = happy_color
	
	# Return to following after celebration
	if time_alive > 2.0:
		current_state = CompanionState.FOLLOWING
		sprite.modulate = base_color
		sprite.rotation = 0

func _protect_player(delta):
	# Move between player and danger with brave behavior
	if not current_danger or not is_instance_valid(current_danger):
		current_state = CompanionState.FOLLOWING
		sprite.modulate = base_color
		return
	
	var protection_position = player.position + (current_danger.position - player.position).normalized() * 50
	position = position.lerp(protection_position, 8.0 * delta * bravery_level)
	
	# Glow effect when protecting
	glow_effect.visible = true
	glow_effect.modulate = Color.RED

func _on_item_collected(area):
	# Direct collection by companion
	if area.is_in_group("collectibles"):
		_collect_item()

func _on_danger_detected(area):
	if area.is_in_group("enemies"):
		current_danger = area
		
		# Decide action based on bravery
		if randf() < bravery_level and player.get("is_frenzy_mode"):
			current_state = CompanionState.PROTECTING
		else:
			current_state = CompanionState.WARNING
		
		# Emit warning signal
		danger_warning.emit("enemy", area.position)

func _on_danger_exited(area):
	if area == current_danger:
		current_danger = null
		if current_state == CompanionState.WARNING or current_state == CompanionState.PROTECTING:
			current_state = CompanionState.FOLLOWING
			sprite.modulate = base_color
			glow_effect.visible = false

func _create_collection_effect():
	# Simple particle effect for collection
	var particles = CPUParticles2D.new()
	particles.emitting = true
	particles.amount = 10
	particles.lifetime = 0.5
	particles.one_shot = true
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.spread = 45.0
	particles.initial_velocity_min = 50
	particles.initial_velocity_max = 100
	particles.scale_amount_min = 0.5
	particles.scale_amount_max = 1.0
	particles.color = happy_color
	
	add_child(particles)
	
	# Auto-remove particles
	particles.emitting = false
	await particles.finished
	particles.queue_free()

func celebrate_with_player():
	# Called when player achieves something special
	current_state = CompanionState.CELEBRATING
	time_alive = 0.0  # Reset for celebration timing

func upgrade_companion(upgrade_type: String):
	# Improve companion abilities
	match upgrade_type:
		"loyalty":
			loyalty_level = min(loyalty_level + 0.2, 2.0)
		"bravery":
			bravery_level = min(bravery_level + 0.1, 1.0)
		"efficiency":
			collection_efficiency = min(collection_efficiency + 0.1, 1.0)
		"speed":
			movement_speed += 25
		"range":
			collection_radius += 50
			_update_detection_radius()

func _update_detection_radius():
	# Update the detection area when range changes
	if detection_area and detection_area.has_node("CollisionShape2D"):
		var shape = detection_area.get_node("CollisionShape2D").shape as CircleShape2D
		if shape:
			shape.radius = danger_detection_radius

func set_companion_color(new_color: Color):
	base_color = new_color
	sprite.modulate = base_color