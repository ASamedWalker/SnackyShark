extends CharacterBody2D

# Player script for Snacky the Shark
# Handles movement physics and input for the endless runner

# Movement constants
const BASE_JUMP_VELOCITY = -250.0
var jump_velocity = BASE_JUMP_VELOCITY

# Get gravity from the project settings and reduce it for more graceful swimming
var base_gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity = base_gravity * 0.35  # Reduce gravity by 65% for very gentle underwater feel

# Power-up variables
var is_frenzy_mode: bool = false
var is_speed_dash_active: bool = false
var is_magnet_active: bool = false
var is_size_growth_active: bool = false
var is_shield_active: bool = false

# Particle effects variables
var last_splash_position: Vector2 = Vector2.ZERO
var splash_timer: float = 0.0
var splash_interval: float = 0.2  # Time between splash effects

# Environmental effect variables
var external_forces: Array[Vector2] = []
var speed_multiplier: float = 1.0
var slow_effect_timer: Timer

var frenzy_timer: Timer
var speed_dash_timer: Timer
var magnet_timer: Timer
var size_growth_timer: Timer
var shield_timer: Timer

var original_modulate: Color = Color.WHITE
var original_scale: Vector2 = Vector2(1.0, 1.0)
var current_tween: Tween
var magnet_range: float = 150.0

func _ready():
	# Add player to group for AI tracking
	add_to_group("player")
	
	# Connect the DetectionArea to detect collisions with obstacles
	$DetectionArea.area_entered.connect(_on_detection_area_area_entered)
	
	# Connect the CollectionArea to detect collectibles and power-ups
	$CollectionArea.area_entered.connect(_on_collection_area_area_entered)
	
	# Create power-up timers
	setup_power_up_timers()
	
	# Set up environmental effect timer
	setup_environmental_timers()
	
	# Apply speed upgrades
	apply_upgrades()
	
	# Start with swimming animation
	$AnimationPlayer.play("swim_idle")
	
	# Debug: Print collision setup
	print("Player: CollectionArea collision_layer = ", $CollectionArea.collision_layer)
	print("Player: CollectionArea collision_mask = ", $CollectionArea.collision_mask)
	print("Player: CollectionArea position = ", $CollectionArea.position)
	print("Player: CollectionArea collision shape position = ", $CollectionArea/CollectionShape.position)

func _physics_process(delta):
	# Check if game is over - if so, stop all movement
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager and game_manager.has_method("is_game_over_state") and game_manager.is_game_over_state():
		# Game is over - stop all physics and movement
		velocity = Vector2.ZERO
		return
	
	# NEW: Handle continuous horizontal movement like modern games
	handle_horizontal_movement(delta)
	
	# Apply gravity to the player's vertical velocity every frame
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Apply external forces from environmental obstacles
	apply_external_forces(delta)
	
	# Store velocity before movement for splash effects
	var movement_velocity = velocity
	
	# Move the character based on its velocity
	# move_and_slide() uses the velocity property to move the CharacterBody2D
	move_and_slide()
	
	# Create splash effects for movement
	create_movement_splash_effects(delta, movement_velocity)
	
	# Handle magnet power-up
	if is_magnet_active:
		handle_magnet_effect()
	
	# Check boundary conditions (falling off screen, etc.)
	if game_manager and game_manager.has_method("check_boundary_collision"):
		var boundary_hit = game_manager.check_boundary_collision(global_position)
		if boundary_hit:
			print("Player: Boundary collision detected")

func _unhandled_input(event):
	# Check if game is over - if so, ignore input
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager and game_manager.has_method("is_game_over_state") and game_manager.is_game_over_state():
		return
	
	# Handle input for jumping/swimming upward and horizontal movement
	# Check for mouse button press or touch screen input
	if event is InputEventMouseButton and event.pressed:
		# Primary click/tap = jump up
		if event.button_index == MOUSE_BUTTON_LEFT:
			var actual_velocity = jump_velocity
			
			# Apply speed dash multiplier if active
			if is_speed_dash_active:
				actual_velocity *= 3.0
			
			velocity.y = actual_velocity
		
		# Right click = forward boost (alternative for mobile)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			velocity.x += 200
			print("Player: Mouse right-click forward boost")
	
	# Handle screen drag/swipe for horizontal movement (mobile-friendly)
	elif event is InputEventScreenDrag:
		var drag_strength = event.relative.x * 5.0  # Scale sensitivity
		velocity.x += drag_strength
		
		# Cap velocity from drag
		velocity.x = clamp(velocity.x, -500, 500)
		print("Player: Screen drag horizontal movement: ", drag_strength)
	
	# Alternative input handling for testing on desktop
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_SPACE:
			# Spacebar can also trigger the jump for testing
			var actual_velocity = jump_velocity
			
			# Apply speed dash multiplier if active
			if is_speed_dash_active:
				actual_velocity *= 3.0
			
			velocity.y = actual_velocity
		
		# NEW: Horizontal movement controls like modern games
		elif event.keycode == KEY_A or event.keycode == KEY_LEFT:
			# Move backward (left) - allows coming back from forward boosts
			velocity.x -= 250  # Backward movement
			print("Player: Moving backward - velocity.x = ", velocity.x)
		
		elif event.keycode == KEY_D or event.keycode == KEY_RIGHT:
			# Move forward (right) - manual forward movement
			velocity.x += 250  # Forward movement
			print("Player: Moving forward - velocity.x = ", velocity.x)

func handle_horizontal_movement(delta: float):
	# Modern game horizontal movement - continuous while key is held
	var horizontal_input = 0.0
	var movement_speed = 300.0  # Base horizontal movement speed
	
	# Check for continuous key presses
	if Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		horizontal_input -= 1.0
	
	if Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		horizontal_input += 1.0
	
	# Apply horizontal movement with acceleration/deceleration
	if horizontal_input != 0.0:
		# Accelerate in the input direction
		velocity.x += horizontal_input * movement_speed * delta * 8.0  # 8x acceleration
		
		# Cap maximum speed
		var max_speed = 400.0
		velocity.x = clamp(velocity.x, -max_speed, max_speed)
	else:
		# Decelerate when no input (natural drag)
		if abs(velocity.x) > 10.0:
			velocity.x = velocity.x * 0.9  # 10% drag per frame
		else:
			velocity.x = 0.0  # Stop small movements

func _on_detection_area_area_entered(area):
	# Called when player's DetectionArea overlaps with an Area2D
	print("Player: DetectionArea triggered by: ", area.name, " Groups: ", area.get_groups(), " collision_layer: ", area.collision_layer)
	
	# CRITICAL: Don't treat power-ups or collectibles as obstacles!
	if area.is_in_group("powerups") or area.is_in_group("collectibles"):
		print("Player: DetectionArea ignoring power-up/collectible: ", area.get_groups())
		return
	
	# Only treat actual obstacles as deadly
	if area.name == "Area2D" or area.is_in_group("obstacles"):
		if is_frenzy_mode:
			# In frenzy mode, destroy the obstacle instead of dying!
			area.get_parent().call_deferred("queue_free")
			
			# Add bonus points for destroying obstacles
			var game_node = get_tree().get_first_node_in_group("game")
			if game_node and game_node.has_method("add_collectible_points"):
				game_node.add_collectible_points(50)  # Bonus points for obstacle destruction
			
			# Track obstacle destruction for achievements
			if game_node and game_node.has_method("track_obstacle_destroyed"):
				game_node.track_obstacle_destroyed(area.get_parent().global_position)
			
			# Visual feedback - flash yellow and play eating animation
			modulate = Color.YELLOW
			var tween = create_tween()
			tween.tween_property(self, "modulate", Color(2.0, 1.5, 0.5, 1.0), 0.2)
			
			# Play eating animation for chomping obstacles
			play_eating_animation()
			
			print("CHOMP! Destroyed obstacle for 50 points!")
			
			# Play explosion sound for destroyed obstacles
			if game_node and game_node.has_node("SoundManager"):
				game_node.get_node("SoundManager").play_explosion()
		else:
			# Check if shield is active
			if is_shield_active:
				# Shield absorbs the hit
				deactivate_shield()
				print("Shield absorbed obstacle hit!")
			else:
				# Normal mode - hit obstacle means lose a life AND break combo
				var game_node = get_tree().get_first_node_in_group("game")
				if game_node and game_node.has_method("player_hit_obstacle"):
					game_node.player_hit_obstacle()
				
				var game_manager = get_tree().get_first_node_in_group("game_manager")
				if game_manager and game_manager.has_method("lose_life"):
					print("Player: Hit obstacle, calling GameManager.lose_life()")
					game_manager.lose_life("hit obstacle")
				else:
					print("Player: ERROR - GameManager not found or lose_life method missing!")

func _on_collection_area_area_entered(area):
	# Called when player's CollectionArea overlaps with a collectible or power-up
	print("Player: CollectionArea detected: ", area.name, " Groups: ", area.get_groups())
	
	if area.is_in_group("powerups"):
		# Collected a power-up!
		print("Player: Collecting power-up: ", area.power_type if "power_type" in area else "unknown")
		if area.has_method("apply_power_up"):
			area.apply_power_up(self)
		area.call_deferred("queue_free")
	elif area.is_in_group("collectibles"):
		print("Player: Collecting fish: ", area.type, " for ", area.points, " points")
		
		# Get the collectible's point value
		var points = area.points
		
		# Add points to the main game score
		var game_node = get_tree().get_first_node_in_group("game")
		if game_node and game_node.has_method("add_collectible_points"):
			game_node.add_collectible_points(points)
		
		# Visual feedback based on points
		if points > 0:
			print("Collected ", area.type, " for +", points, " points!")
			# Play eating animation
			play_eating_animation()
		else:
			print("WARNING: Ate dangerous ", area.type, " for ", points, " points!")
			# Briefly flash red to indicate danger
			modulate = Color.RED
			var tween = create_tween()
			tween.tween_property(self, "modulate", Color.WHITE, 0.3)
		
		# Remove the collectible immediately
		area.visible = false  # Hide it instantly
		area.call_deferred("queue_free")  # Clean up after frame

func activate_frenzy_mode(duration: float):
	# Activate frenzy mode for the specified duration
	is_frenzy_mode = true
	
	# Start the timer
	frenzy_timer.wait_time = duration
	frenzy_timer.start()
	
	# Visual effects for frenzy mode
	# Make the shark glow golden and larger
	modulate = Color(2.0, 1.5, 0.5, 1.0)  # Golden glow
	scale = Vector2(1.3, 1.3)  # 30% larger
	
	# Play attack animation
	$AnimationPlayer.play("attack")
	
	# Add pulsing animation
	current_tween = create_tween()
	current_tween.set_loops()
	current_tween.tween_property(self, "scale", Vector2(1.4, 1.4), 0.3)
	current_tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.3)
	
	print("FRENZY MODE ACTIVATED! You are invincible for ", duration, " seconds!")

func _on_frenzy_timer_timeout():
	# Deactivate frenzy mode
	is_frenzy_mode = false
	
	# Reset visual effects
	modulate = original_modulate
	scale = Vector2(1.0, 1.0)
	
	# Return to swimming animation
	$AnimationPlayer.play("swim_idle")
	
	# Stop any ongoing tweens
	if current_tween:
		current_tween.kill()
		current_tween = null
	
	print("Frenzy mode ended!")

func apply_upgrades():
	# Apply upgrades from UpgradeManager
	if not UpgradeManager:
		return
	
	# Apply speed upgrade
	var speed_multiplier = UpgradeManager.get_upgrade_effect("shark_speed")
	if speed_multiplier > 1.0:
		jump_velocity = BASE_JUMP_VELOCITY * speed_multiplier
		print("Applied speed upgrade: ", speed_multiplier, "x (", jump_velocity, ")")
	
	# Magnet range will be handled in _process if implemented
	var magnet_range_upgrade = UpgradeManager.get_upgrade_effect("magnet_range")
	if magnet_range_upgrade > 0:
		print("Magnet range upgrade: ", magnet_range_upgrade, "px")

func setup_power_up_timers():
	# Create all power-up timers
	frenzy_timer = Timer.new()
	frenzy_timer.one_shot = true
	frenzy_timer.timeout.connect(_on_frenzy_timer_timeout)
	add_child(frenzy_timer)
	
	speed_dash_timer = Timer.new()
	speed_dash_timer.one_shot = true
	speed_dash_timer.timeout.connect(_on_speed_dash_timer_timeout)
	add_child(speed_dash_timer)
	
	magnet_timer = Timer.new()
	magnet_timer.one_shot = true
	magnet_timer.timeout.connect(_on_magnet_timer_timeout)
	add_child(magnet_timer)
	
	size_growth_timer = Timer.new()
	size_growth_timer.one_shot = true
	size_growth_timer.timeout.connect(_on_size_growth_timer_timeout)
	add_child(size_growth_timer)
	
	shield_timer = Timer.new()
	shield_timer.one_shot = true
	shield_timer.timeout.connect(_on_shield_timer_timeout)
	add_child(shield_timer)

# Speed Dash Power-up
func activate_speed_dash(duration: float):
	is_speed_dash_active = true
	speed_dash_timer.wait_time = duration
	speed_dash_timer.start()
	
	# Add forward momentum to help escape screen boundary
	velocity.x += 200  # Forward push
	print("Speed Dash: Added forward momentum - velocity.x = ", velocity.x)
	
	# Visual effects - cyan glow and speed lines
	modulate = Color.CYAN
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "modulate", Color(1.5, 1.5, 2.0), 0.2)
	tween.tween_property(self, "modulate", Color.CYAN, 0.2)
	current_tween = tween

func _on_speed_dash_timer_timeout():
	is_speed_dash_active = false
	if current_tween:
		current_tween.kill()
	modulate = original_modulate
	print("Speed Dash ended!")

# Magnet Power-up
func activate_magnet(duration: float):
	is_magnet_active = true
	magnet_timer.wait_time = duration
	magnet_timer.start()
	
	# Visual effects - purple glow with pulsing
	modulate = Color.PURPLE
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.5)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.5)
	current_tween = tween

func handle_magnet_effect():
	# Attract nearby collectibles
	var collectibles = get_tree().get_nodes_in_group("collectibles")
	for collectible in collectibles:
		var distance = global_position.distance_to(collectible.global_position)
		if distance <= magnet_range:
			# Pull collectible towards player
			var direction = (global_position - collectible.global_position).normalized()
			collectible.global_position += direction * 200 * get_physics_process_delta_time()

func _on_magnet_timer_timeout():
	is_magnet_active = false
	if current_tween:
		current_tween.kill()
	modulate = original_modulate
	scale = original_scale
	print("Magnet effect ended!")

# Size Growth Power-up
func activate_size_growth(duration: float):
	is_size_growth_active = true
	size_growth_timer.wait_time = duration
	size_growth_timer.start()
	
	# Visual effects - grow larger with orange glow
	modulate = Color.ORANGE_RED
	scale = Vector2(1.8, 1.8)
	
	# Pulsing effect
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "scale", Vector2(1.9, 1.9), 0.3)
	tween.tween_property(self, "scale", Vector2(1.8, 1.8), 0.3)
	current_tween = tween

func _on_size_growth_timer_timeout():
	is_size_growth_active = false
	if current_tween:
		current_tween.kill()
	modulate = original_modulate
	scale = original_scale
	print("Size Growth ended!")

# Shield Power-up
func activate_shield(duration: float):
	is_shield_active = true
	shield_timer.wait_time = duration
	shield_timer.start()
	
	# Visual effects - light blue protective glow
	modulate = Color.LIGHT_BLUE
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "modulate", Color(1.5, 1.5, 2.5), 0.4)
	tween.tween_property(self, "modulate", Color.LIGHT_BLUE, 0.4)
	current_tween = tween

func deactivate_shield():
	# Manually deactivate shield (when hit is absorbed)
	is_shield_active = false
	shield_timer.stop()
	if current_tween:
		current_tween.kill()
	
	# Brief white flash when shield breaks
	modulate = Color.WHITE
	var flash_tween = create_tween()
	flash_tween.tween_property(self, "modulate", original_modulate, 0.2)

func _on_shield_timer_timeout():
	is_shield_active = false
	if current_tween:
		current_tween.kill()
	modulate = original_modulate
	print("Shield protection ended!")

func activate_forward_boost():
	# Immediate forward boost to counteract backward forces
	var boost_force = Vector2(300, 0)  # Moderate forward force (reduced from 800)
	
	# Apply the boost immediately
	velocity.x += boost_force.x
	
	# Safety check: ensure boost doesn't push player off-screen
	# Keep player within reasonable bounds (screen is typically 0-640 width)
	if position.x > 500:  # Too far right
		velocity.x = min(velocity.x, 100)  # Limit forward momentum
		print("Player: Forward boost limited due to screen bounds")
	
	# Visual feedback - green flash and forward motion effect
	modulate = Color.GREEN
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)
	
	# Play eating animation for the boost effect
	play_eating_animation()
	
	# Add forward momentum for a short time to counteract environmental forces
	var boost_timer = get_tree().create_timer(1.5)  # Longer duration
	boost_timer.timeout.connect(func(): 
		# Gradually reduce extra velocity (reduced from 400)
		if velocity.x > 0:
			velocity.x = max(0, velocity.x - 150)
	)
	
	print("Player: Forward boost applied - velocity: ", velocity)

# Environmental Effects System
func setup_environmental_timers():
	# Set up timer for slow effects
	slow_effect_timer = Timer.new()
	slow_effect_timer.one_shot = true
	slow_effect_timer.timeout.connect(_on_slow_effect_timeout)
	add_child(slow_effect_timer)

func apply_external_forces(delta: float):
	# Apply all accumulated external forces from environmental obstacles
	for force in external_forces:
		velocity += force * delta * speed_multiplier
	
	# Clear forces after applying (forces are applied each frame they're active)
	external_forces.clear()

func apply_external_force(force: Vector2):
	# Add external force from environmental obstacles (currents, whirlpools, etc.)
	external_forces.append(force)

func add_velocity(velocity_change: Vector2):
	# Directly modify velocity (alternative to force-based system)
	velocity += velocity_change * speed_multiplier

func apply_slow_effect(slow_factor: float, duration: float):
	# Apply temporary slowdown effect (seaweed entanglement)
	speed_multiplier = slow_factor
	slow_effect_timer.wait_time = duration
	slow_effect_timer.start()
	
	# Visual feedback - slightly green tint for entanglement
	if not is_shield_active:  # Don't override shield effects
		modulate = Color(0.8, 1.0, 0.8)
	
	print("Player slowed by environmental effect: ", slow_factor, "x for ", duration, "s")

func remove_slow_effect():
	# Manually remove slow effect
	speed_multiplier = 1.0
	slow_effect_timer.stop()
	
	# Restore normal color if not in other power-up state
	if not (is_frenzy_mode or is_speed_dash_active or is_shield_active or is_size_growth_active):
		modulate = original_modulate

func _on_slow_effect_timeout():
	# Called when slow effect duration expires
	remove_slow_effect()
	print("Environmental slow effect ended")

func set_speed_multiplier(multiplier: float):
	# Set speed multiplier (used by seaweed entanglement)
	speed_multiplier = multiplier
	if multiplier < 1.0 and not is_shield_active:
		modulate = Color(0.8, 1.0, 0.8)  # Green tint for slowdown
	elif multiplier >= 1.0 and not (is_frenzy_mode or is_speed_dash_active or is_shield_active or is_size_growth_active):
		modulate = original_modulate

func get_current_speed() -> float:
	# Return current movement speed for AI analysis
	return velocity.length()

func get_health() -> float:
	# Return player health for AI analysis (simplified as lives)
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager and game_manager.has_method("get_lives"):
		return float(game_manager.get_lives() * 25)  # Convert lives to health-like value
	return 100.0  # Default health value

# Particle Effects System
func create_movement_splash_effects(delta: float, movement_velocity: Vector2):
	# Create splash effects based on player movement
	splash_timer += delta
	
	# Only create splash if moving fast enough and enough time has passed
	var speed = movement_velocity.length()
	var min_speed_for_splash = 100.0  # Minimum speed to create splash
	
	if speed > min_speed_for_splash and splash_timer >= splash_interval:
		# Check if we've moved far enough from last splash
		var distance_moved = global_position.distance_to(last_splash_position)
		
		if distance_moved > 30.0:  # Minimum distance between splashes
			# Get particle effects manager from game
			var game_node = get_tree().get_first_node_in_group("game")
			if game_node and game_node.particle_effects:
				# Calculate splash intensity based on speed
				var intensity = clamp(speed / 400.0, 0.3, 2.0)
				
				# Adjust intensity for power-ups
				if is_speed_dash_active:
					intensity *= 1.5
				if is_frenzy_mode:
					intensity *= 1.2
				
				# Create splash at player position
				game_node.particle_effects.play_splash_effect(global_position, movement_velocity, intensity)
				
				# For very fast movement, create a water trail
				if speed > 300.0:
					game_node.particle_effects.create_water_trail(last_splash_position, global_position)
			
			# Update tracking variables
			last_splash_position = global_position
			splash_timer = 0.0

# Animation Functions
func play_eating_animation():
	# Play the attack/eating animation
	if $AnimationPlayer:
		$AnimationPlayer.play("attack")
		
		# Return to swimming after a short duration
		var timer = get_tree().create_timer(0.5)
		timer.timeout.connect(func(): $AnimationPlayer.play("swim_idle"))
		
		# Also trigger a small scale effect for emphasis
		var original_scale = scale
		var tween = create_tween()
		tween.tween_property(self, "scale", original_scale * 1.2, 0.1)
		tween.tween_property(self, "scale", original_scale, 0.2)

# Shark Skin System
func set_skin_properties(skin_data: Dictionary):
	# Apply shark skin visual properties
	if not is_frenzy_mode and not is_speed_dash_active and not is_shield_active and not is_size_growth_active:
		# Only apply skin if not in a power-up state
		modulate = skin_data.get("color", Color.WHITE)
		scale = skin_data.get("scale", Vector2(1.0, 1.0))
		
		# Apply special effects if needed
		var special_effect = skin_data.get("special_effect", "none")
		apply_skin_special_effect(special_effect)
		
		print("Applied skin properties: ", skin_data.get("name", "Unknown"))

func apply_skin_special_effect(effect_type: String):
	# Apply special visual effects for certain skins
	match effect_type:
		"metallic_glow":
			# Add subtle metallic shimmer
			var tween = create_tween()
			tween.set_loops()
			tween.tween_property(self, "modulate:a", 0.9, 1.0)
			tween.tween_property(self, "modulate:a", 1.0, 1.0)
		
		"shimmer":
			# Add shimmer effect
			var tween = create_tween()
			tween.set_loops()
			tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.8), 0.5)
			tween.tween_property(self, "modulate", Color(0.9, 0.9, 0.95, 1.0), 0.5)
		
		"bioluminescence":
			# Add glowing effect for deep sea skin
			var tween = create_tween()
			tween.set_loops()
			tween.tween_property(self, "modulate", Color(0.4, 0.5, 1.0), 0.8)
			tween.tween_property(self, "modulate", Color(0.2, 0.3, 0.6), 0.8)
		
		"golden_trail", "flame_aura", "lightning_aura":
			# These would need particle systems - placeholder for now
			print("Special effect applied: ", effect_type)
		
		_:
			# No special effect or unknown effect
			pass
