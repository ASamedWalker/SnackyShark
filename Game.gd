extends Node2D

# Main game script for Snacky Shark
# This serves as the primary game controller and entry point

# Load scripts for programmatic scene creation
const OBSTACLE_SCRIPT = preload("res://Obstacle.gd")
const COLLECTIBLE_SCRIPT = preload("res://Collectible.gd") 
const POWERUP_SCRIPT = preload("res://PowerUp.gd")
const DOLPHIN_SCRIPT = preload("res://DolphinEnemy.gd")
const ORCA_SCRIPT = preload("res://OrcaEnemy.gd")
const PUFFER_SCRIPT = preload("res://PufferEnemy.gd")
const FISH_SCHOOL_SCRIPT = preload("res://FishSchool.gd")
const POWERUP_AI_SCRIPT = preload("res://PowerUpAI.gd")
const ENVIRONMENTAL_OBSTACLE_SCRIPT = preload("res://EnvironmentalObstacle.gd")
const ACHIEVEMENT_SYSTEM_SCRIPT = preload("res://AchievementSystem.gd")
const ACHIEVEMENT_UI_SCRIPT = preload("res://AchievementUI.gd")
const PARTICLE_EFFECTS_SCRIPT = preload("res://ParticleEffectsManager.gd")

# Score tracking variable
var score = 0

# Progressive difficulty system variables
var difficulty_level = 1.0
var base_obstacle_spawn_rate = 1.5
var base_collectible_spawn_rate = 3.0
var base_powerup_spawn_rate = 15.0
var base_fish_school_spawn_rate = 8.0
var base_environmental_spawn_rate = 12.0
var last_difficulty_update_score = 0

# Combo multiplier system variables
var combo_count = 0
var combo_multiplier = 1.0
var combo_timeout_timer: Timer
var max_combo_multiplier = 5.0
var combo_timeout_duration = 3.0

# AI Smart Spawning System variables
var player_position_history: Array[float] = []
var player_preferred_heights: Array[float] = []
var spawn_analysis_samples = 20  # Number of positions to track
var last_spawn_positions: Array[float] = []
var spawn_difficulty_zones = {"safe": 0.3, "medium": 0.5, "danger": 0.2}
var ai_spawn_strategy = "balanced"  # balanced, aggressive, defensive

# Adaptive Difficulty AI variables
var performance_metrics = {
	"survival_time": 0.0,
	"deaths": 0,
	"fish_collected": 0,
	"fish_missed": 0,
	"obstacles_hit": 0,
	"combo_breaks": 0,
	"max_combo": 0,
	"total_score": 0,
	"power_ups_used": 0
}
var adaptive_difficulty_modifier = 1.0
var skill_level = "beginner"  # beginner, intermediate, advanced, expert
var last_performance_analysis_time = 0.0
var analysis_interval = 10.0  # Analyze performance every 10 seconds

# Power-Up AI System
var power_up_ai: Node

# Achievement System
var achievement_system: Node
var achievement_ui: Control

# Particle Effects System
var particle_effects: Node2D

# Dynamic Music System
var dynamic_music: Node

# AI Companion System
var companion_fish: Node2D

# Stage System
var stage_manager: Node
var enemy_spawn_rate_multiplier: float = 0.2  # Start easy
var obstacle_spawn_rate_multiplier: float = 0.1  # Start easy
var power_up_frequency_multiplier: float = 0.8  # Start with lots of help
var stage_update_timer: float = 0.0  # Prevent excessive stage updates

# Performance optimization - cache expensive lookups
var cached_player: Node2D = null
var cache_update_timer: float = 0.0
var music_update_timer: float = 0.0
var cached_enemies_nearby: int = 0
var cached_enemies: Array = []

# Boss Battle System
var boss_battle_active: bool = false
var current_boss: Node2D = null
var boss_spawn_scores: Array[int] = [1000, 2500, 5000, 10000, 20000]  # Score milestones
var last_boss_score: int = 0

# Boss Types - Epic encounters at score milestones!
var boss_types = [
	{
		"name": "Kraken Tentacle", 
		"health": 300, 
		"score_requirement": 1000,
		"reward_points": 500,
		"size": Vector2(3.0, 3.0),
		"color": Color.DARK_GREEN,
		"behavior": "tentacle_slam"
	},
	{
		"name": "Giant Angler", 
		"health": 500, 
		"score_requirement": 2500,
		"reward_points": 800,
		"size": Vector2(2.5, 2.5),
		"color": Color.PURPLE,
		"behavior": "light_lure"
	},
	{
		"name": "Leviathan", 
		"health": 800, 
		"score_requirement": 5000,
		"reward_points": 1200,
		"size": Vector2(4.0, 4.0),
		"color": Color.DARK_BLUE,
		"behavior": "ramming_charge"
	},
	{
		"name": "Ancient Shark", 
		"health": 1200, 
		"score_requirement": 10000,
		"reward_points": 2000,
		"size": Vector2(3.5, 3.5),
		"color": Color.MAROON,
		"behavior": "territorial_patrol"
	},
	{
		"name": "Sea Dragon", 
		"health": 2000, 
		"score_requirement": 20000,
		"reward_points": 5000,
		"size": Vector2(5.0, 5.0),
		"color": Color.ORANGE_RED,
		"behavior": "fire_breath"
	}
]

# Amazing new enemy types with varied difficulty
var enemy_types = [
	{"script": PUFFER_SCRIPT, "name": "pufferfish", "rarity": 0.4, "danger": "low"},
	{"script": DOLPHIN_SCRIPT, "name": "dolphin", "rarity": 0.35, "danger": "medium"}, 
	{"script": ORCA_SCRIPT, "name": "orca", "rarity": 0.25, "danger": "high"}
]

# Kenney Fish Pack - Your Prey!
var collectible_types = [
	# Small common fish - easy prey, low points
	{"type": "blue_fish", "sprite": "fish_blue.png", "points": 25, "rarity": 0.25},
	{"type": "green_fish", "sprite": "fish_green.png", "points": 30, "rarity": 0.2},
	{"type": "brown_fish", "sprite": "fish_brown.png", "points": 20, "rarity": 0.2},
	{"type": "grey_fish", "sprite": "fish_grey.png", "points": 15, "rarity": 0.15},
	
	# Medium fish - good prey, medium points  
	{"type": "orange_fish", "sprite": "fish_orange.png", "points": 50, "rarity": 0.1},
	{"type": "pink_fish", "sprite": "fish_pink.png", "points": 60, "rarity": 0.08},
	{"type": "red_fish", "sprite": "fish_red.png", "points": 75, "rarity": 0.06},
	
	# Large rare fish - valuable prey, high points
	{"type": "grey_long_a", "sprite": "fish_grey_long_a.png", "points": 100, "rarity": 0.06},
	{"type": "grey_long_b", "sprite": "fish_grey_long_b.png", "points": 120, "rarity": 0.04}
]

func _ready():
	# Called when the node enters the scene tree for the first time
	print("Snacky Shark game initialized!")
	
	# Add this node to the "game" group so player can find it
	add_to_group("game")
	add_to_group("game_controller")
	
	# Apply upgrades from save file
	apply_player_upgrades()
	
	# Set up pause menu
	setup_pause_menu()
	
	# Set up parallax background
	setup_parallax_background()
	
	# Set up power-up AI system
	setup_power_up_ai()
	
	# Set up achievement system
	setup_achievement_system()
	
	# Set up particle effects system
	setup_particle_effects()
	
	# Set up dynamic music system
	setup_dynamic_music()
	
	# Set up AI companion fish
	setup_companion_fish()
	
	# Set up stage system
	setup_stage_system()
	
	# Set a subtle underwater blue tint (will be enhanced by parallax layers)
	RenderingServer.set_default_clear_color(Color("#1a3a5c"))
	
	# Connect timer signals to spawning functions
	$ObstacleTimer.timeout.connect(_on_obstacle_timer_timeout)
	$CollectibleTimer.timeout.connect(_on_collectible_timer_timeout)
	$PowerUpTimer.timeout.connect(_on_powerup_timer_timeout)
	
	# Create fish school timer programmatically
	var fish_school_timer = Timer.new()
	fish_school_timer.name = "FishSchoolTimer"
	fish_school_timer.wait_time = base_fish_school_spawn_rate
	fish_school_timer.autostart = true
	fish_school_timer.timeout.connect(_on_fish_school_timer_timeout)
	add_child(fish_school_timer)
	
	# Create environmental obstacle timer programmatically
	var env_obstacle_timer = Timer.new()
	env_obstacle_timer.name = "EnvironmentalTimer"
	env_obstacle_timer.wait_time = base_environmental_spawn_rate
	env_obstacle_timer.autostart = true
	env_obstacle_timer.timeout.connect(_on_environmental_timer_timeout)
	add_child(env_obstacle_timer)
	
	# Initialize spawn timers with base rates
	update_spawn_rates()
	
	# Set up combo timeout timer
	combo_timeout_timer = Timer.new()
	combo_timeout_timer.wait_time = combo_timeout_duration
	combo_timeout_timer.one_shot = true
	combo_timeout_timer.timeout.connect(_on_combo_timeout)
	add_child(combo_timeout_timer)
	
	# Initialize the score display
	update_score_label()

func _process(delta):
	# Main game loop - called every frame
	# Delta represents the time elapsed since the last frame
	
	# Update survival time for performance tracking
	performance_metrics["survival_time"] += delta
	
	# Update cached player reference periodically (not every frame)
	cache_update_timer += delta
	if cache_update_timer >= 0.5:  # Update every 0.5 seconds
		cached_player = get_tree().get_first_node_in_group("player")
		cache_update_timer = 0.0
	
	# Update stage progress for survival time (only once per second)
	stage_update_timer += delta
	if stage_update_timer >= 1.0 and stage_manager:
		stage_manager.update_stage_progress("survival_time", performance_metrics["survival_time"])
		stage_update_timer = 0.0
	
	# Update dynamic music system (less frequently for performance)
	music_update_timer += delta
	if music_update_timer >= 0.2 and dynamic_music and cached_player:  # Update every 0.2 seconds
		# Count nearby enemies (cached)
		var enemies_nearby = get_cached_enemies_near_player()
		
		# Get player lives/health
		var player_health = 3  # Default
		if cached_player.has_method("get_lives"):
			player_health = cached_player.get_lives()
		elif cached_player.has_method("get") and cached_player.get("lives"):
			player_health = cached_player.get("lives")
		
		# Update music intensity
		dynamic_music.update_intensity_factors(
			combo_count,
			enemies_nearby,
			player_health,
			score,
			boss_battle_active
		)
		music_update_timer = 0.0
	
	# Track player position for AI analysis (less frequently)
	if cache_update_timer == 0.0:  # Only when cache updates
		track_player_behavior()
	
	# Analyze performance periodically
	if performance_metrics["survival_time"] - last_performance_analysis_time >= analysis_interval:
		analyze_player_performance()
		last_performance_analysis_time = performance_metrics["survival_time"]

func _unhandled_input(event):
	# Handle input events that haven't been consumed by other nodes
	# Pause menu will handle ESC key for pausing
	if event is InputEventKey and event.pressed:
		# Open achievements with A key
		if event.keycode == KEY_A:
			show_achievements_ui()

func update_score_label():
	# Update the HUD score display with stylized numbers
	$HUDScore.update_score_display(score)
	
	# Update combo display
	if $HUDScore.has_method("update_combo_display"):
		$HUDScore.update_combo_display(combo_count, combo_multiplier)

func _on_obstacle_scored():
	# Called when player successfully passes through an obstacle
	score += 1
	update_score_label()

func add_collectible_points(points):
	# Called when player collects a collectible item
	
	# Track performance metrics
	if points > 0:
		performance_metrics["fish_collected"] += 1
		performance_metrics["total_score"] += points
	
	# Apply combo multiplier to points if positive
	var final_points = points
	if points > 0:
		# Increase combo and calculate multiplier
		combo_count += 1
		combo_multiplier = min(1.0 + (combo_count - 1) * 0.5, max_combo_multiplier)
		final_points = int(points * combo_multiplier)
		
		# Track max combo for performance metrics
		if combo_count > performance_metrics["max_combo"]:
			performance_metrics["max_combo"] = combo_count
		
		# Update stage progress for combo achievements
		if stage_manager:
			stage_manager.update_stage_progress("combo_achieved", combo_count)
		
		# Restart combo timeout
		combo_timeout_timer.start()
		
		print("Combo x", combo_count, " (", combo_multiplier, "x multiplier) - ", points, " -> ", final_points, " points!")
	else:
		# Negative points (dangerous fish) break combo
		reset_combo()
	
	# Apply score multiplier upgrade
	var score_multiplier = 1.0
	if UpgradeManager:
		score_multiplier = UpgradeManager.get_upgrade_effect("score_multiplier")
	final_points = int(final_points * score_multiplier)
	
	score += final_points
	update_score_label()
	
	# Check for boss spawn milestones
	check_boss_spawn()
	
	# Check if we need to increase difficulty
	update_difficulty()
	
	# Play sound effect and particle effects
	if points > 0:
		$SoundManager.play_goal()  # Positive collection sound
		
		# Play eating particle effect
		if particle_effects:
			var player = get_cached_player()
			if player:
				var fish_size = clamp(points / 50.0, 0.5, 2.0)  # Scale effect based on fish value
				particle_effects.play_eating_effect(player.global_position, fish_size)
				
				# Special combo celebration effect for high combos
				if combo_count >= 5:
					particle_effects.create_combo_celebration_effect(player.global_position, combo_count)
		
		# Trigger music event
		if dynamic_music:
			dynamic_music.trigger_event("fish_collected")
		
		# Update stage progress
		if stage_manager:
			stage_manager.update_stage_progress("fish_collected", performance_metrics.get("fish_collected", 0))
			stage_manager.update_stage_progress("score_reached", score)
	else:
		$SoundManager.play_shark_hit()  # Negative collection sound

func track_power_up_collected(power_up_type: String):
	# Track when player collects a power-up for AI learning
	performance_metrics["power_ups_used"] += 1
	
	# Calculate effectiveness based on current game state
	var effectiveness = calculate_power_up_effectiveness(power_up_type)
	
	# Feed data to AI for learning
	if power_up_ai:
		power_up_ai.track_power_up_usage(power_up_type, effectiveness)
	
	# Play power-up activation particle effect
	if particle_effects:
		var player = get_cached_player()
		if player:
			particle_effects.play_power_activation_effect(player.global_position, power_up_type)
	
	# Trigger music event
	if dynamic_music:
		dynamic_music.trigger_event("power_up_activated")
	
	print("Power-up collected: ", power_up_type, " (effectiveness: ", effectiveness, ")")

func track_obstacle_destroyed(obstacle_position = null):
	# Track when player destroys an obstacle in frenzy mode
	performance_metrics["obstacles_destroyed"] = performance_metrics.get("obstacles_destroyed", 0) + 1
	
	# Play destruction particle effect
	if particle_effects and obstacle_position != null and obstacle_position is Vector2:
		particle_effects.play_destruction_effect(obstacle_position, "obstacle", 1.0)
	
	# Trigger music event
	if dynamic_music:
		dynamic_music.trigger_event("enemy_destroyed")
	
	print("Obstacle destroyed! Total: ", performance_metrics["obstacles_destroyed"])

func track_school_fish_collected():
	# Track when player collects fish from schools
	performance_metrics["school_fish_collected"] = performance_metrics.get("school_fish_collected", 0) + 1

func calculate_power_up_effectiveness(power_up_type: String) -> float:
	# Calculate how effective a power-up is based on context
	var base_effectiveness = 0.5
	
	# Context-based effectiveness calculation
	match power_up_type:
		"shield":
			# More effective when there are nearby enemies
			var player = get_cached_player()
			if player:
				var enemies_nearby = get_enemies_near_player(player.global_position, 150.0)
				base_effectiveness = 0.3 + (enemies_nearby.size() * 0.2)
		
		"speed_dash":
			# More effective when player is moving slowly or in danger
			base_effectiveness = 0.4 + (get_difficulty_multiplier() * 0.1)
		
		"magnet":
			# More effective when there are collectibles nearby
			var collectibles = get_tree().get_nodes_in_group("collectibles")
			base_effectiveness = 0.3 + min(collectibles.size() * 0.1, 0.4)
		
		"frenzy_chomp":
			# More effective when there are many fish or fish schools
			var fish_schools = get_tree().get_nodes_in_group("fish_schools")
			var collectibles = get_tree().get_nodes_in_group("collectibles")
			base_effectiveness = 0.4 + min((fish_schools.size() + collectibles.size()) * 0.05, 0.4)
		
		"size_growth":
			# Generally useful, effectiveness based on combo state
			base_effectiveness = 0.5 + (combo_count * 0.05)
		
		"forward_boost":
			# More effective when player is being pushed backward by environmental forces
			var player = get_cached_player()
			if player:
				# Check if player velocity is negative (being pushed back)
				var velocity_x = 0.0
				if "velocity" in player:
					velocity_x = player.velocity.x
				
				# More effective if being pushed backward
				if velocity_x < -50:
					base_effectiveness = 0.8
				elif velocity_x < 0:
					base_effectiveness = 0.6
				else:
					base_effectiveness = 0.3
			else:
				base_effectiveness = 0.4
	
	return clamp(base_effectiveness, 0.1, 1.0)

func get_enemies_near_player(player_pos: Vector2, radius: float) -> Array:
	# Get enemies within radius of player position
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearby_enemies = []
	
	for enemy in enemies:
		if is_instance_valid(enemy) and player_pos.distance_to(enemy.global_position) < radius:
			nearby_enemies.append(enemy)
	
	return nearby_enemies

func _on_obstacle_timer_timeout():
	# Called to spawn a new AI-positioned enemy
	# Choose a random enemy type
	var chosen_enemy = choose_enemy_type()
	
	# Create a new instance of the chosen enemy
	var enemy_instance = create_enemy_node(chosen_enemy)
	
	# Use AI to determine strategic spawn position
	var ai_spawn_y = calculate_ai_spawn_position(chosen_enemy)
	
	# Position the enemy off-screen to the right
	enemy_instance.position = Vector2(580, ai_spawn_y)
	
	# Track this spawn position for future AI analysis
	last_spawn_positions.append(ai_spawn_y)
	if last_spawn_positions.size() > 10:
		last_spawn_positions.pop_front()
	
	# Add the enemy to the Obstacles node for organization
	$Obstacles.add_child(enemy_instance)
	
	print("AI Spawned ", chosen_enemy["name"], " at Y:", ai_spawn_y, " (Strategy: ", ai_spawn_strategy, ")")

func choose_enemy_type():
	# Choose an enemy type based on rarity weights
	var total_weight = 0.0
	for enemy in enemy_types:
		total_weight += enemy["rarity"]
	
	var random_value = randf() * total_weight
	var current_weight = 0.0
	
	for enemy in enemy_types:
		current_weight += enemy["rarity"]
		if random_value <= current_weight:
			return enemy
	
	# Fallback to first enemy
	return enemy_types[0]

func _on_collectible_timer_timeout():
	# Called every 3 seconds to spawn a new fish prey
	print("Game: CollectibleTimer timeout - spawning fish...")
	
	# Pick a random fish type based on rarity
	var chosen_fish = choose_collectible_type()
	print("Game: Chosen fish type: ", chosen_fish)
	
	# Create a new instance of the collectible
	var fish_instance = create_collectible_node()
	print("Game: Created fish instance with collision_layer=", fish_instance.collision_layer, " collision_mask=", fish_instance.collision_mask)
	
	# Set the fish's properties
	fish_instance.type = chosen_fish["type"]
	fish_instance.points = chosen_fish["points"]
	
	# Add the fish to the collectibles group for player detection
	fish_instance.add_to_group("collectibles")
	print("Game: Added fish to collectibles group. Groups: ", fish_instance.get_groups())
	
	# Randomize the vertical position (avoid dangerous areas)
	var random_y = randf_range(250, 650)
	
	# Position the fish off-screen to the right
	fish_instance.position = Vector2(600, random_y)
	
	print("Game: Spawned ", chosen_fish["type"], " fish at position ", fish_instance.position, " with ", chosen_fish["points"], " points")
	
	# Set the fish sprite after it's ready
	fish_instance.call_deferred("set_fish_sprite", chosen_fish["sprite"])
	
	# Add the fish to the main game scene
	add_child(fish_instance)
	
	print("Game: Fish added to scene successfully")

func choose_collectible_type():
	# Choose a collectible type based on rarity weights
	var total_weight = 0.0
	for collectible in collectible_types:
		total_weight += collectible["rarity"]
	
	var random_value = randf() * total_weight
	var current_weight = 0.0
	
	for collectible in collectible_types:
		current_weight += collectible["rarity"]
		if random_value <= current_weight:
			return collectible
	
	# Fallback to first collectible
	return collectible_types[0]

func _on_powerup_timer_timeout():
	# Called to spawn an AI-recommended power-up
	print("Game: PowerUpTimer timeout - spawning power-up...")
	var powerup_instance = create_powerup_node()
	
	# Use AI to determine best power-up type and position
	var chosen_type = "frenzy_chomp"  # Default fallback
	var spawn_position = Vector2(600, randf_range(200, 650))  # Default position
	
	if power_up_ai:
		chosen_type = power_up_ai.recommend_power_up_type()
		spawn_position = power_up_ai.recommend_power_up_position(chosen_type)
	else:
		# Fallback to original weighted system if AI unavailable
		var power_up_types = [
			{"type": "forward_boost", "weight": 0.35},  # Increased priority for survival
			{"type": "frenzy_chomp", "weight": 0.15},
			{"type": "speed_dash", "weight": 0.15},
			{"type": "magnet", "weight": 0.1},
			{"type": "size_growth", "weight": 0.1},
			{"type": "shield", "weight": 0.15}
		]
		chosen_type = choose_weighted_power_up(power_up_types)
	
	# Configure the power-up
	powerup_instance.power_type = chosen_type
	powerup_instance.set_power_type(chosen_type)  # Apply visual style
	
	# Position the power-up using AI recommendation
	powerup_instance.position = spawn_position
	
	# Add the power-up to the main game scene
	add_child(powerup_instance)
	
	# Debug collision setup
	print("AI Power-up spawned: ", chosen_type, " at ", spawn_position)
	print("Power-up collision_layer: ", powerup_instance.collision_layer, " collision_mask: ", powerup_instance.collision_mask)
	print("Power-up groups: ", powerup_instance.get_groups())

func _on_fish_school_timer_timeout():
	# Called to spawn a new fish school
	var school_instance = create_fish_school()
	
	# Choose school type based on difficulty
	var school_types = ["small", "medium", "large"]
	var type_weights = [0.5, 0.3, 0.2]  # Favor smaller schools initially
	
	# Adjust weights based on difficulty
	var difficulty_multiplier = get_difficulty_multiplier()
	if difficulty_multiplier > 1.5:
		type_weights = [0.3, 0.4, 0.3]  # More medium/large schools at higher difficulty
	elif difficulty_multiplier > 2.0:
		type_weights = [0.2, 0.3, 0.5]  # Favor large schools at high difficulty
	
	var chosen_type = choose_weighted_school_type(school_types, type_weights)
	school_instance.set_fish_type(chosen_type)
	
	# Set school size based on type
	match chosen_type:
		"small":
			school_instance.school_size = randi_range(4, 6)
		"medium":
			school_instance.school_size = randi_range(6, 8)
		"large":
			school_instance.school_size = randi_range(8, 12)
	
	# Position the school off-screen to the right
	var spawn_y = randf_range(300, 600)
	school_instance.position = Vector2(650, spawn_y)
	
	# Connect fish collection signal
	school_instance.fish_collected.connect(_on_school_fish_collected)
	
	# Add to main game scene
	add_child(school_instance)
	
	print("Fish school spawned: ", chosen_type, " with ", school_instance.school_size, " fish at Y:", spawn_y)

func update_difficulty():
	# Update difficulty every 50 points, capped at 3.0x for playability
	var score_threshold = 50
	var new_difficulty_level = 1.0 + (score / score_threshold) * 0.2
	new_difficulty_level = min(new_difficulty_level, 3.0)  # Cap at 3x difficulty
	
	if new_difficulty_level > difficulty_level:
		difficulty_level = new_difficulty_level
		update_spawn_rates()
		print("Difficulty increased to ", difficulty_level, "x at score ", score)

func update_spawn_rates():
	# Use stage-controlled spawn rates for balanced difficulty progression
	
	# Enemy obstacles use stage-controlled enemy spawn rate
	var obstacle_rate = base_obstacle_spawn_rate / max(enemy_spawn_rate_multiplier, 0.1)
	
	# Keep fish spawning reasonable for progression
	var collectible_rate = base_collectible_spawn_rate / max(0.8, 0.4)
	
	# Power-ups controlled by stage frequency
	var powerup_rate = base_powerup_spawn_rate / max(power_up_frequency_multiplier, 0.1)
	
	# Fish schools fairly frequent to help progression
	var fish_school_rate = base_fish_school_spawn_rate / max(0.6, 0.3)
	
	# Environmental obstacles use stage obstacle rate
	var environmental_rate = base_environmental_spawn_rate / max(obstacle_spawn_rate_multiplier, 0.1)
	
	# Apply the new rates to timers
	$ObstacleTimer.wait_time = obstacle_rate
	$CollectibleTimer.wait_time = collectible_rate
	$PowerUpTimer.wait_time = powerup_rate
	
	# Update fish school timer (created programmatically)
	var fish_school_timer = get_node("FishSchoolTimer")
	if fish_school_timer:
		fish_school_timer.wait_time = fish_school_rate
	
	# Update environmental timer (created programmatically)
	var env_timer = get_node("EnvironmentalTimer")
	if env_timer:
		env_timer.wait_time = environmental_rate
	
	print("Spawn rates updated - Stage Multipliers: Enemy=", enemy_spawn_rate_multiplier, ", Obstacle=", obstacle_spawn_rate_multiplier, ", PowerUp=", power_up_frequency_multiplier)
	print("  Obstacles: ", obstacle_rate, "s, Fish: ", collectible_rate, "s, PowerUps: ", powerup_rate, "s, Schools: ", fish_school_rate, "s, Environmental: ", environmental_rate, "s")

func get_difficulty_multiplier():
	# Return combined difficulty level for other systems to use (enemy speed, etc.)
	return difficulty_level * adaptive_difficulty_modifier

func reset_combo():
	# Reset combo system when player hits obstacle or collects negative fish
	if combo_count > 0:
		print("Combo broken! Was at x", combo_count)
		performance_metrics["combo_breaks"] += 1
	combo_count = 0
	combo_multiplier = 1.0
	combo_timeout_timer.stop()
	
	# Update HUD to hide combo display
	if $HUDScore.has_method("update_combo_display"):
		$HUDScore.update_combo_display(combo_count, combo_multiplier)

func _on_combo_timeout():
	# Called when combo timer expires (player took too long between fish)
	if combo_count > 0:
		print("Combo timeout! Lost x", combo_count, " combo")
		reset_combo()

func get_current_combo():
	# Return current combo count for UI display
	return combo_count

func get_combo_multiplier():
	# Return current combo multiplier for UI display
	return combo_multiplier

func player_hit_obstacle():
	# Called when player hits an obstacle - breaks combo
	performance_metrics["obstacles_hit"] += 1
	reset_combo()

func track_player_behavior():
	# Track player position and behavior for AI analysis (optimized)
	if not cached_player:
		return
	
	var player_y = cached_player.global_position.y
	
	# Add to position history
	player_position_history.append(player_y)
	if player_position_history.size() > spawn_analysis_samples:
		player_position_history.pop_front()
	
	# Analyze preferred heights every few samples
	if player_position_history.size() >= spawn_analysis_samples:
		analyze_player_preferences()

func analyze_player_preferences():
	# Analyze player movement patterns to inform AI spawning
	player_preferred_heights.clear()
	
	# Calculate most common height zones
	var height_zones = {"top": 0, "middle": 0, "bottom": 0}
	
	for pos_y in player_position_history:
		if pos_y < 350:
			height_zones["top"] += 1
		elif pos_y < 550:
			height_zones["middle"] += 1
		else:
			height_zones["bottom"] += 1
	
	# Store preferred heights for AI use
	var total_samples = player_position_history.size()
	var top_preference = float(height_zones["top"]) / total_samples
	var middle_preference = float(height_zones["middle"]) / total_samples
	var bottom_preference = float(height_zones["bottom"]) / total_samples
	
	player_preferred_heights = [top_preference, middle_preference, bottom_preference]
	
	# Adjust AI strategy based on player behavior
	update_ai_strategy()

func update_ai_strategy():
	# Update AI spawning strategy based on player performance
	var recent_combo_success = combo_count > 3
	var player_struggling = combo_count == 0 and score > 50
	
	if recent_combo_success and randf() < 0.3:
		ai_spawn_strategy = "aggressive"  # Challenge good players
	elif player_struggling and randf() < 0.4:
		ai_spawn_strategy = "defensive"   # Give struggling players a break
	else:
		ai_spawn_strategy = "balanced"    # Normal difficulty
	
	print("AI Strategy updated to: ", ai_spawn_strategy, " (Combo: ", combo_count, ", Score: ", score, ")")

func calculate_ai_spawn_position(enemy_data: Dictionary) -> float:
	# AI-powered spawn positioning based on player behavior
	var spawn_y = 400.0  # Default middle position
	
	# Get enemy constraints first
	var min_y = 200.0
	var max_y = 650.0
	
	match enemy_data["name"]:
		"orca":
			min_y = 300.0
			max_y = 500.0
		"dolphin":
			min_y = 200.0
			max_y = 600.0
		"pufferfish":
			min_y = 400.0
			max_y = 700.0
	
	# Apply AI strategy
	match ai_spawn_strategy:
		"aggressive":
			# Target player's preferred areas
			spawn_y = get_strategic_spawn_position("challenge", min_y, max_y)
		"defensive":
			# Avoid player's preferred areas
			spawn_y = get_strategic_spawn_position("avoid", min_y, max_y)
		"balanced":
			# Mix of strategic and random positioning
			if randf() < 0.6:
				spawn_y = get_strategic_spawn_position("mixed", min_y, max_y)
			else:
				spawn_y = randf_range(min_y, max_y)
	
	return spawn_y

func get_strategic_spawn_position(strategy: String, min_y: float, max_y: float) -> float:
	# Calculate strategic spawn position based on player preferences
	if player_preferred_heights.size() < 3:
		return randf_range(min_y, max_y)  # Fallback to random
	
	var top_pref = player_preferred_heights[0]
	var middle_pref = player_preferred_heights[1] 
	var bottom_pref = player_preferred_heights[2]
	
	var spawn_y = randf_range(min_y, max_y)
	
	match strategy:
		"challenge":
			# Spawn where player spends most time
			if top_pref > middle_pref and top_pref > bottom_pref:
				spawn_y = randf_range(max(min_y, 250), min(max_y, 400))  # Top zone
			elif middle_pref > bottom_pref:
				spawn_y = randf_range(max(min_y, 350), min(max_y, 550))  # Middle zone  
			else:
				spawn_y = randf_range(max(min_y, 500), max_y)  # Bottom zone
		
		"avoid":
			# Spawn where player spends least time
			if top_pref < middle_pref and top_pref < bottom_pref:
				spawn_y = randf_range(max(min_y, 250), min(max_y, 400))  # Top zone
			elif middle_pref < bottom_pref:
				spawn_y = randf_range(max(min_y, 350), min(max_y, 550))  # Middle zone
			else:
				spawn_y = randf_range(max(min_y, 500), max_y)  # Bottom zone
		
		"mixed":
			# Balanced approach - slight bias toward challenging player
			var challenge_weight = 0.7
			var avoid_weight = 0.3
			
			if randf() < challenge_weight:
				return get_strategic_spawn_position("challenge", min_y, max_y)
			else:
				return get_strategic_spawn_position("avoid", min_y, max_y)
	
	return spawn_y

func create_enemy_node(enemy_data: Dictionary) -> Node2D:
	# Create enemy node with appropriate script attached
	var enemy_instance = Node2D.new()
	enemy_instance.set_script(enemy_data["script"])
	
	# Add to enemies group for proper categorization
	enemy_instance.add_to_group("enemies")
	enemy_instance.add_to_group("obstacles")  # Also obstacles for collision detection
	
	# Add basic collision detection (Area2D with CollisionShape2D)
	var area = Area2D.new()
	area.name = "Area2D"
	# Set collision layers for obstacle detection (Player DetectionArea mask = 12, layers 3&4)
	area.collision_layer = 4  # Layer 3 (2^2 = 4) - obstacles  
	area.collision_mask = 2   # Layer 2 - can detect player
	
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 30.0  # Basic collision radius
	collision.shape = shape
	area.add_child(collision)
	enemy_instance.add_child(area)
	
	# Add visual sprite for the enemy
	var sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	
	# Load appropriate sprite based on enemy type
	var sprite_path = get_enemy_sprite_path(enemy_data["name"])
	var texture = load(sprite_path)
	sprite.texture = texture
	sprite.scale = Vector2(1.0, 1.0)
	enemy_instance.add_child(sprite)
	
	print("Created ", enemy_data["name"], " enemy node with collision layer ", area.collision_layer, " and sprite")
	return enemy_instance

func get_enemy_sprite_path(enemy_name: String) -> String:
	# Return sprite path based on enemy type
	match enemy_name:
		"pufferfish":
			return "res://assets/fish_orange.png"  # Use orange fish as pufferfish
		"dolphin":
			return "res://assets/fish_blue.png"    # Use blue fish as dolphin (temporary)
		"orca":
			return "res://assets/fish_red.png"     # Use red fish as orca (temporary)
		_:
			return "res://assets/fish_grey.png"    # Default fallback

func create_collectible_node() -> Area2D:
	# Create collectible node with script
	var collectible_instance = Area2D.new()
	collectible_instance.set_script(COLLECTIBLE_SCRIPT)
	
	# Set collision layers to match Player's CollectionArea
	# Player CollectionArea mask = 96 (looks for layers 6&7)
	# Set this collectible to layer 32 (layer 6) to match
	collectible_instance.collision_layer = 32  # Layer 6
	collectible_instance.collision_mask = 16   # Layer 5 (for player detection)
	
	# Add collision detection
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 20.0
	collision.shape = shape
	collectible_instance.add_child(collision)
	
	# Add sprite node for visuals
	var sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	collectible_instance.add_child(sprite)
	
	return collectible_instance

func create_powerup_node() -> Area2D:
	# Create power-up node with script
	var powerup_instance = Area2D.new()
	powerup_instance.set_script(POWERUP_SCRIPT)
	
	# Collision layers and group are set by PowerUp script's _ready() function
	
	# Add collision detection
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 25.0
	collision.shape = shape
	powerup_instance.add_child(collision)
	
	# Add sprite node for visuals
	var sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	# Use plus symbol for clear power-up indication
	var texture = load("res://assets/hud_plus.png")
	sprite.texture = texture
	sprite.scale = Vector2(2.0, 2.0)  # Make it clearly visible as a power-up
	powerup_instance.add_child(sprite)
	
	# Add glowing outline effect for better visibility
	var outline_sprite = Sprite2D.new()
	outline_sprite.name = "OutlineSprite"
	outline_sprite.texture = texture
	outline_sprite.scale = Vector2(2.2, 2.2)  # Slightly larger for outline effect
	outline_sprite.modulate = Color.WHITE
	outline_sprite.z_index = -1  # Behind main sprite
	powerup_instance.add_child(outline_sprite)
	
	return powerup_instance

func create_fish_school() -> Node2D:
	# Create fish school node with script
	var school_instance = Node2D.new()
	school_instance.set_script(FISH_SCHOOL_SCRIPT)
	
	return school_instance

func create_environmental_obstacle() -> Area2D:
	# Create environmental obstacle node with script
	var obstacle_instance = Area2D.new()
	obstacle_instance.set_script(ENVIRONMENTAL_OBSTACLE_SCRIPT)
	
	return obstacle_instance

func choose_weighted_power_up(power_up_options: Array) -> String:
	# Choose a power-up type based on weighted probabilities
	var total_weight = 0.0
	for power_up in power_up_options:
		total_weight += power_up["weight"]
	
	var random_value = randf() * total_weight
	var current_weight = 0.0
	
	for power_up in power_up_options:
		current_weight += power_up["weight"]
		if random_value <= current_weight:
			return power_up["type"]
	
	# Fallback to first power-up
	return power_up_options[0]["type"]

func choose_weighted_school_type(school_types: Array, weights: Array) -> String:
	# Choose a school type based on weighted probabilities
	var total_weight = 0.0
	for weight in weights:
		total_weight += weight
	
	var random_value = randf() * total_weight
	var current_weight = 0.0
	
	for i in range(school_types.size()):
		current_weight += weights[i]
		if random_value <= current_weight:
			return school_types[i]
	
	# Fallback to first type
	return school_types[0]

func _on_school_fish_collected(fish_node: Node2D, points: int):
	# Called when a fish from a school is collected
	add_collectible_points(points)
	
	# Remove the fish node
	fish_node.queue_free()
	
	print("School fish collected for ", points, " points!")

func choose_weighted_environmental_obstacle(obstacle_types: Array) -> Dictionary:
	# Choose environmental obstacle type based on weighted probabilities
	var total_weight = 0.0
	for obstacle in obstacle_types:
		total_weight += obstacle["weight"]
	
	var random_value = randf() * total_weight
	var current_weight = 0.0
	
	for obstacle in obstacle_types:
		current_weight += obstacle["weight"]
		if random_value <= current_weight:
			return obstacle
	
	# Fallback to first obstacle
	return obstacle_types[0]

func calculate_environmental_spawn_position(obstacle_name: String) -> float:
	# Calculate strategic spawn position for environmental obstacles
	var spawn_y = randf_range(250, 650)  # Default range
	
	match obstacle_name:
		"current":
			# Currents can appear anywhere but favor middle areas
			spawn_y = randf_range(300, 600)
		
		"whirlpool":
			# Whirlpools are more dangerous, place strategically
			if randf() > 0.5:
				# Sometimes place near player's preferred areas for challenge
				var player = get_tree().get_first_node_in_group("player")
				if player:
					spawn_y = player.global_position.y + randf_range(-100, 100)
			else:
				# Sometimes place randomly
				spawn_y = randf_range(350, 550)
		
		"seaweed":
			# Moving seaweed near the bottom where it would naturally grow
			spawn_y = randf_range(500, 700)
	
	# Clamp to valid screen bounds
	return clamp(spawn_y, 200, 750)

func _on_environmental_timer_timeout():
	# Called to spawn environmental obstacles
	var obstacle_instance = create_environmental_obstacle()
	
	# Choose obstacle type based on difficulty and randomness
	var obstacle_types = [
		{"type": 0, "name": "current", "weight": 0.4},      # CURRENT
		{"type": 1, "name": "whirlpool", "weight": 0.35},   # WHIRLPOOL  
		{"type": 2, "name": "seaweed", "weight": 0.25}      # MOVING_SEAWEED
	]
	
	# Adjust weights based on difficulty
	var difficulty_multiplier = get_difficulty_multiplier()
	if difficulty_multiplier > 1.5:
		# More dangerous obstacles at higher difficulty
		obstacle_types[1]["weight"] = 0.45  # More whirlpools
		obstacle_types[0]["weight"] = 0.35  # Fewer currents
	
	var chosen_obstacle = choose_weighted_environmental_obstacle(obstacle_types)
	
	# Configure the obstacle
	obstacle_instance.set_obstacle_properties(
		chosen_obstacle["type"],
		min(difficulty_multiplier * 0.8, 2.0),  # Strength scales with difficulty
		100.0 + (difficulty_multiplier * 20)    # Radius scales slightly with difficulty
	)
	
	# Position the obstacle strategically
	var spawn_y = calculate_environmental_spawn_position(chosen_obstacle["name"])
	obstacle_instance.position = Vector2(700, spawn_y)
	
	# Add to main game scene
	add_child(obstacle_instance)
	
	print("Environmental obstacle spawned: ", chosen_obstacle["name"], " at Y:", spawn_y)

func analyze_player_performance():
	# Analyze player performance and adjust difficulty accordingly
	var survival_time = performance_metrics["survival_time"]
	
	# Calculate performance metrics
	var fish_efficiency = 0.0
	var obstacle_avoidance = 0.0
	var combo_skill = 0.0
	
	if survival_time > 0:
		fish_efficiency = performance_metrics["fish_collected"] / max(survival_time / 10.0, 1.0)  # Fish per 10 seconds
		
		var total_obstacles_encountered = performance_metrics["obstacles_hit"] + max(survival_time / 3.0, 1.0)  # Estimate obstacles seen
		obstacle_avoidance = 1.0 - (performance_metrics["obstacles_hit"] / total_obstacles_encountered)
		
		combo_skill = performance_metrics["max_combo"] / 10.0  # Normalize to 0-1 (combo of 10 = skill 1.0)
	
	# Determine skill level
	var overall_skill = (fish_efficiency * 0.4) + (obstacle_avoidance * 0.4) + (combo_skill * 0.2)
	
	if overall_skill < 0.3:
		skill_level = "beginner"
	elif overall_skill < 0.6:
		skill_level = "intermediate"
	elif overall_skill < 0.8:
		skill_level = "advanced"
	else:
		skill_level = "expert"
	
	# Calculate adaptive difficulty modifier
	update_adaptive_difficulty_modifier(overall_skill)
	
	print("Performance Analysis - Skill: ", skill_level, " (", overall_skill, "), Modifier: ", adaptive_difficulty_modifier)
	print("  Fish Efficiency: ", fish_efficiency, ", Obstacle Avoidance: ", obstacle_avoidance, ", Combo Skill: ", combo_skill)

func update_adaptive_difficulty_modifier(skill_score: float):
	# Adjust difficulty based on player performance
	var target_modifier = 1.0
	
	match skill_level:
		"beginner":
			# Make game easier for struggling players
			if performance_metrics["obstacles_hit"] > 3 and performance_metrics["survival_time"] < 30:
				target_modifier = 0.7  # 30% easier
			else:
				target_modifier = 0.85  # 15% easier
		
		"intermediate":
			# Balanced difficulty
			target_modifier = 1.0
		
		"advanced":
			# Slightly increase challenge
			target_modifier = 1.15
		
		"expert":
			# Significant challenge increase
			if performance_metrics["max_combo"] > 5:
				target_modifier = 1.4  # 40% harder for combo masters
			else:
				target_modifier = 1.25
	
	# Smooth transition to new difficulty
	var old_modifier = adaptive_difficulty_modifier
	adaptive_difficulty_modifier = lerp(adaptive_difficulty_modifier, target_modifier, 0.3)
	
	# Update spawn rates if modifier changed significantly
	if abs(adaptive_difficulty_modifier - old_modifier) > 0.05:
		update_spawn_rates()

func get_adaptive_difficulty_multiplier() -> float:
	# Return the adaptive difficulty modifier for use in spawn rates and enemy behavior
	return adaptive_difficulty_modifier

func get_performance_summary() -> Dictionary:
	# Return current performance metrics for UI or debugging
	var summary = performance_metrics.duplicate()
	summary["skill_level"] = skill_level
	summary["adaptive_modifier"] = adaptive_difficulty_modifier
	return summary

func apply_player_upgrades():
	# Apply upgrades when game starts
	if not UpgradeManager:
		return
	
	# Apply combo timeout upgrade
	var combo_timeout_upgrade = UpgradeManager.get_upgrade_effect("combo_keeper")
	if combo_timeout_upgrade > 0:
		combo_timeout_duration = combo_timeout_upgrade
		if combo_timeout_timer:
			combo_timeout_timer.wait_time = combo_timeout_duration
	
	print("Applied upgrades:")
	print("  Score Multiplier: ", UpgradeManager.get_upgrade_effect("score_multiplier"), "x")
	print("  Combo Timeout: ", combo_timeout_duration, "s")
	print("  Extra Lives: ", UpgradeManager.get_upgrade_effect("extra_life"))

func get_upgraded_frenzy_duration() -> float:
	# Return upgraded frenzy duration for power-ups
	if UpgradeManager:
		return UpgradeManager.get_upgrade_effect("frenzy_duration")
	return 5.0  # Default

func award_session_points():
	# Award points to player at end of session
	if UpgradeManager:
		var points_earned = score  # Base points = score achieved
		UpgradeManager.add_points(points_earned)
		
		# Update statistics
		var stats = {
			"score": score,
			"fish_collected": performance_metrics["fish_collected"],
			"best_combo": performance_metrics["max_combo"],
			"survival_time": performance_metrics["survival_time"],
			"enemies_destroyed": 0,  # Will be tracked later
			"power_ups_collected": performance_metrics["power_ups_used"]
		}
		UpgradeManager.update_statistics(stats)
		
		print("Awarded ", points_earned, " upgrade points! Total: ", UpgradeManager.get_current_points())

func show_upgrade_shop():
	# Show upgrade shop between game over and restart
	# Create shop programmatically
	var UpgradeShopScript = load("res://UpgradeShop.gd")
	var shop = UpgradeShopScript.new()
	get_tree().current_scene.add_child(shop)
	shop.shop_closed.connect(_on_shop_closed)
	shop.show_shop()

func _on_shop_closed():
	# Handle shop closing - could restart game or return to menu
	print("Upgrade shop closed - ready for next game!")

func setup_pause_menu():
	# Create and set up pause menu
	var PauseMenuScript = load("res://PauseMenu.gd")
	var pause_menu = PauseMenuScript.new()
	
	# Set process mode to always process (works even when paused)
	pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Add to scene
	add_child(pause_menu)
	
	# Connect signals
	pause_menu.resume_requested.connect(_on_pause_resume)
	pause_menu.restart_requested.connect(_on_pause_restart)
	pause_menu.quit_requested.connect(_on_pause_quit)
	
	print("Pause menu set up successfully")

func _on_pause_resume():
	print("Resuming game from pause menu")

func _on_pause_restart():
	print("Restarting game from pause menu")
	# Reset game state
	reset_game_state()

func _on_pause_quit():
	print("Quitting to menu from pause menu")
	# Could implement main menu transition here
	get_tree().quit()

func reset_game_state():
	# Reset all game variables to initial state
	score = 0
	combo_count = 0
	combo_multiplier = 1.0
	difficulty_level = 1.0
	adaptive_difficulty_modifier = 1.0
	
	# Reset performance metrics
	performance_metrics = {
		"survival_time": 0.0,
		"deaths": 0,
		"fish_collected": 0,
		"fish_missed": 0,
		"obstacles_hit": 0,
		"combo_breaks": 0,
		"max_combo": 0,
		"total_score": 0,
		"power_ups_used": 0
	}
	
	# Clear all spawned objects
	clear_spawned_objects()
	
	# Reset timers
	update_spawn_rates()
	
	# Update UI
	update_score_label()
	
	print("Game state reset for restart")

func clear_spawned_objects():
	# Remove all enemies
	if has_node("Obstacles"):
		for child in $Obstacles.get_children():
			child.queue_free()
	
	# Remove all collectibles
	var collectibles = get_tree().get_nodes_in_group("collectibles")
	for collectible in collectibles:
		collectible.queue_free()
	
	# Remove all power-ups
	var powerups = get_tree().get_nodes_in_group("powerups")
	for powerup in powerups:
		powerup.queue_free()
	
	# Remove all fish schools
	var fish_schools = get_tree().get_nodes_in_group("fish_schools")
	for school in fish_schools:
		school.queue_free()
	
	# Remove all environmental obstacles
	var env_obstacles = get_tree().get_nodes_in_group("environmental_obstacles")
	for obstacle in env_obstacles:
		obstacle.queue_free()
	
	# Remove any active boss
	var bosses = get_tree().get_nodes_in_group("bosses")
	for boss in bosses:
		boss.queue_free()
	
	# Reset boss battle state
	boss_battle_active = false
	current_boss = null
	last_boss_score = 0
	
	# Reset companion fish if it exists
	if companion_fish:
		companion_fish.current_state = companion_fish.CompanionState.FOLLOWING
	
	print("Cleared all spawned objects")

# Boss Battle System Functions
func check_boss_spawn():
	# Check if we've reached a boss spawn milestone and haven't spawned this boss yet
	if boss_battle_active:
		return  # Boss battle already active
		
	for boss_score in boss_spawn_scores:
		if score >= boss_score and last_boss_score < boss_score:
			spawn_boss_at_score(boss_score)
			last_boss_score = boss_score
			break

func spawn_boss_at_score(target_score: int):
	# Find the appropriate boss type for this score
	var boss_data = null
	for boss_type in boss_types:
		if boss_type["score_requirement"] == target_score:
			boss_data = boss_type
			break
	
	if boss_data == null:
		print("Error: No boss found for score ", target_score)
		return
	
	print("🔥 BOSS BATTLE! ", boss_data["name"], " appears at score ", target_score, "!")
	
	# Set boss battle state
	boss_battle_active = true
	
	# Activate boss battle music
	if dynamic_music:
		dynamic_music.set_boss_battle_mode(true)
	
	# Spawn the boss
	current_boss = spawn_boss(boss_data)
	if current_boss:
		# Add boss to obstacles group so it's managed properly
		current_boss.add_to_group("bosses")
		$Obstacles.add_child(current_boss)
		
		# Connect boss defeated signal
		if current_boss.has_signal("boss_defeated"):
			current_boss.boss_defeated.connect(_on_boss_defeated)
		
		# Show boss health bar in HUD
		var hud_score = $HUDScore
		if hud_score and hud_score.has_method("show_boss_health_bar"):
			hud_score.show_boss_health_bar(boss_data["name"], boss_data["health"], boss_data["health"])
		
		print("Boss ", boss_data["name"], " spawned successfully!")

func spawn_boss(boss_data: Dictionary) -> Node2D:
	# Create boss node with appropriate sprite and behavior
	var boss = Area2D.new()
	boss.name = boss_data["name"]
	
	# Add sprite
	var sprite = Sprite2D.new()
	sprite.texture = load("res://assets/fish_red.png")  # Use red fish as boss sprite
	sprite.scale = boss_data["size"]
	boss.add_child(sprite)
	
	# Add collision shape
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 60.0 * boss_data["size"].x  # Scale collision with size
	collision.shape = shape
	boss.add_child(collision)
	
	# Set collision layers
	boss.collision_layer = 4  # Enemy layer
	boss.collision_mask = 2   # Player layer
	
	# Position boss
	boss.position = Vector2(get_viewport().size.x + 100, get_viewport().size.y / 2)
	
	# Add boss script with behavior and health
	var script_content = create_boss_script(boss_data)
	var script = GDScript.new()
	script.source_code = script_content
	script.reload()
	boss.set_script(script)
	
	# Initialize boss properties
	boss.boss_health = boss_data["health"]
	boss.max_health = boss_data["health"]
	boss.behavior_type = boss_data["behavior"]
	boss.reward_points = boss_data["reward_points"]
	boss.boss_color = boss_data["color"]
	
	return boss

func create_boss_script(boss_data: Dictionary) -> String:
	return """
extends Area2D

signal boss_defeated(points)

var boss_health: int = 300
var max_health: int = 300
var behavior_type: String = "tentacle_slam"
var reward_points: int = 500
var boss_color: Color = Color.DARK_GREEN
var movement_speed: float = 100.0
var player: Node2D = null
var time_alive: float = 0.0

func _ready():
	# Connect to player collision
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	
	# Find player
	player = get_tree().get_first_node_in_group("player")
	
	# Apply boss color
	if has_node("Sprite2D"):
		$Sprite2D.modulate = boss_color

func _process(delta):
	if player == null:
		return
	
	# Update time alive
	time_alive += delta
		
	# Execute behavior pattern
	match behavior_type:
		"tentacle_slam":
			tentacle_slam_behavior(delta)
		"light_lure":
			light_lure_behavior(delta)
		"ramming_charge":
			ramming_charge_behavior(delta)
		"whirlpool_spin":
			whirlpool_spin_behavior(delta)
		"flame_breath":
			flame_breath_behavior(delta)

func tentacle_slam_behavior(delta):
	# Move toward player with periodic slam attacks
	var distance_to_player = position.distance_to(player.position)
	if distance_to_player > 50:
		var direction = (player.position - position).normalized()
		position += direction * movement_speed * delta

func light_lure_behavior(delta):
	# Hover and occasionally dash at player
	position.y += sin(time_alive * 2) * 30 * delta
	
	# Occasional charge attack every 3 seconds
	if int(time_alive) % 3 == 0 and int(time_alive * 10) % 10 < 2:
		var direction = (player.position - position).normalized()
		position += direction * movement_speed * 2 * delta

func ramming_charge_behavior(delta):
	# Charge directly at player at high speed
	var direction = (player.position - position).normalized()
	position += direction * movement_speed * 1.5 * delta

func whirlpool_spin_behavior(delta):
	# Circle around player while slowly closing in
	var center = player.position
	var radius = position.distance_to(center)
	var angle = position.angle_to_point(center) + delta * 2
	
	# Gradually reduce radius
	radius = max(radius - 20 * delta, 100)
	position = center + Vector2(cos(angle), sin(angle)) * radius

func flame_breath_behavior(delta):
	# Stay at distance and periodically attack
	var distance_to_player = position.distance_to(player.position)
	if distance_to_player > 200:
		var direction = (player.position - position).normalized()
		position += direction * movement_speed * 0.5 * delta

func take_damage(damage: int):
	boss_health -= damage
	
	# Visual feedback - flash red
	if has_node("Sprite2D"):
		var sprite = $Sprite2D
		sprite.modulate = Color.RED
		await get_tree().create_timer(0.1).timeout
		sprite.modulate = boss_color
	
	print("Boss took ", damage, " damage! Health: ", boss_health, "/", max_health)
	
	if boss_health <= 0:
		defeat_boss()

func defeat_boss():
	print("🏆 Boss defeated! Awarding ", reward_points, " points!")
	boss_defeated.emit(reward_points)
	queue_free()

func _on_area_entered(area):
	# Handle collision with player
	if area.is_in_group("player"):
		var player_node = area.get_parent() if area.get_parent() else area
		handle_player_collision(player_node)

func _on_body_entered(body):
	# Handle collision with player body
	if body.is_in_group("player"):
		handle_player_collision(body)

func handle_player_collision(player_node):
	if player_node.has_method("get") and player_node.is_frenzy_mode:
		# Player in frenzy mode - boss takes damage!
		take_damage(100)
		print("Player in frenzy mode damaged boss!")
		
		# Update health bar in real-time
		var game = get_tree().get_first_node_in_group("game_controller")
		if game:
			var hud_score = game.get_node("HUDScore")
			if hud_score and hud_score.has_method("update_boss_health"):
				hud_score.update_boss_health(boss_health, max_health)
	else:
		# Normal collision - player should take damage
		print("Boss hit player - player should take damage!")
		# Player's collision detection will handle the damage
"""

func _on_boss_defeated(points: int):
	print("Boss defeated! Player earned ", points, " points!")
	
	# Hide boss health bar
	var hud_score = $HUDScore
	if hud_score and hud_score.has_method("hide_boss_health_bar"):
		hud_score.hide_boss_health_bar()
	
	# Award points
	add_collectible_points(points)
	
	# Clear boss state
	boss_battle_active = false
	current_boss = null
	
	# Deactivate boss battle music
	if dynamic_music:
		dynamic_music.set_boss_battle_mode(false)
	
	# Update stage progress for boss defeat
	if stage_manager:
		stage_manager.update_stage_progress("boss_defeated", score)
	
	# Celebrate with particle effects
	if particle_effects:
		particle_effects.create_combo_celebration_effect(get_viewport().size / 2, 10)

func setup_parallax_background():
	# Create and set up parallax background system
	var ParallaxScript = load("res://ParallaxBackground.gd")
	var parallax_bg = ParallaxScript.new()
	
	# Add as the first child so it renders behind everything
	add_child(parallax_bg)
	move_child(parallax_bg, 0)
	
	print("Parallax background system set up successfully")

func setup_power_up_ai():
	# Create and set up the predictive power-up AI system
	power_up_ai = POWERUP_AI_SCRIPT.new()
	add_child(power_up_ai)
	
	print("Predictive Power-Up AI system set up successfully")

func setup_achievement_system():
	# Create and set up the achievement system
	achievement_system = ACHIEVEMENT_SYSTEM_SCRIPT.new()
	add_child(achievement_system)
	
	# Create achievement UI
	achievement_ui = ACHIEVEMENT_UI_SCRIPT.new()
	achievement_ui.process_mode = Node.PROCESS_MODE_ALWAYS  # Works even when paused
	get_tree().current_scene.add_child(achievement_ui)
	
	# Connect UI signals
	achievement_ui.ui_closed.connect(_on_achievement_ui_closed)
	achievement_ui.skin_changed.connect(_on_skin_changed)
	
	print("Achievement system set up successfully")

func setup_particle_effects():
	# Create and set up the particle effects system
	particle_effects = PARTICLE_EFFECTS_SCRIPT.new()
	add_child(particle_effects)
	
	print("Particle effects system set up successfully")

func setup_dynamic_music():
	# Create and set up the dynamic music system
	var DynamicMusicScript = load("res://DynamicMusicSystem.gd")
	dynamic_music = DynamicMusicScript.new()
	add_child(dynamic_music)
	
	# Connect intensity change signal for UI feedback (optional)
	dynamic_music.intensity_changed.connect(_on_music_intensity_changed)
	
	print("Dynamic music system set up successfully")

func _on_music_intensity_changed(new_intensity: int):
	print("Music intensity changed to: ", dynamic_music.get_current_intensity_name())

func setup_companion_fish():
	# Create and set up the AI companion fish
	var CompanionScript = load("res://CompanionFish.gd")
	companion_fish = CompanionScript.new()
	add_child(companion_fish)
	
	# Connect companion signals
	companion_fish.item_collected.connect(_on_companion_item_collected)
	companion_fish.danger_warning.connect(_on_companion_danger_warning)
	
	print("AI Companion Fish system set up successfully")
	
	# Apply companion upgrades
	apply_companion_upgrades()

func _on_companion_item_collected(item_type: String, points: float):
	# Handle items collected by companion
	var companion_bonus = int(points * 0.5)  # 50% bonus for companion collection
	add_collectible_points(companion_bonus)
	
	# Visual feedback
	if companion_fish and particle_effects:
		particle_effects.play_eating_effect(companion_fish.position, 0.5)
	
	# Celebrate with companion occasionally
	if combo_count >= 3 and randf() < 0.3:
		companion_fish.celebrate_with_player()
	
	print("Companion collected ", item_type, " for ", companion_bonus, " points!")

func _on_companion_danger_warning(danger_type: String, danger_position: Vector2):
	# Handle danger warnings from companion
	print("Companion warning: ", danger_type, " at ", danger_position)
	
	# Flash screen briefly as warning
	var warning_overlay = ColorRect.new()
	warning_overlay.color = Color(1, 0, 0, 0.1)
	warning_overlay.size = get_viewport().size
	add_child(warning_overlay)
	
	# Fade out warning
	var tween = create_tween()
	tween.tween_property(warning_overlay, "modulate:a", 0.0, 0.5)
	tween.tween_callback(warning_overlay.queue_free)

func apply_companion_upgrades():
	if not companion_fish or not UpgradeManager:
		return
	
	# Apply loyalty upgrade (affects point collection)
	var loyalty_level = UpgradeManager.get_upgrade_level("companion_loyalty")
	var loyalty_effect = UpgradeManager.get_upgrade_effect("companion_loyalty")
	companion_fish.loyalty_level = loyalty_effect
	
	# Apply speed upgrade
	var speed_level = UpgradeManager.get_upgrade_level("companion_speed")
	var speed_effect = UpgradeManager.get_upgrade_effect("companion_speed")
	companion_fish.movement_speed = speed_effect
	
	# Apply range upgrade
	var range_level = UpgradeManager.get_upgrade_level("companion_range")
	var range_effect = UpgradeManager.get_upgrade_effect("companion_range")
	companion_fish.collection_radius = range_effect
	companion_fish.danger_detection_radius = range_effect * 1.5
	
	print("Applied companion upgrades: Loyalty ", loyalty_level, ", Speed ", speed_level, ", Range ", range_level)

# Performance optimized functions
func get_cached_enemies_near_player() -> int:
	# Update cached enemies periodically
	if cache_update_timer == 0.0 and cached_player:
		cached_enemies = get_tree().get_nodes_in_group("enemies")
		cached_enemies_nearby = 0
		
		for enemy in cached_enemies:
			if is_instance_valid(enemy) and enemy.global_position.distance_to(cached_player.global_position) < 300:
				cached_enemies_nearby += 1
	
	return cached_enemies_nearby

func get_cached_player() -> Node2D:
	# Return cached player reference
	if not is_instance_valid(cached_player):
		cached_player = get_tree().get_first_node_in_group("player")
	return cached_player

func setup_stage_system():
	# Create and set up the stage management system
	var StageScript = load("res://StageManager.gd")
	stage_manager = StageScript.new()
	add_child(stage_manager)
	
	# Connect stage signals
	stage_manager.stage_completed.connect(_on_stage_completed)
	stage_manager.stage_started.connect(_on_stage_started)
	stage_manager.game_completed.connect(_on_game_completed)
	
	print("Stage system set up successfully")

func _on_stage_completed(stage_number: int, rewards: Dictionary):
	print("🎉 Completed Stage ", stage_number, "! Rewards: ", rewards)
	
	# Show completion celebration
	if particle_effects:
		particle_effects.create_combo_celebration_effect(get_viewport().size / 2, 20)

func _on_stage_started(stage_info: Dictionary):
	print("🌊 Started Stage: ", stage_info["name"])
	print("Goal: ", stage_info["goal"])
	
	# Update HUD with stage info if available
	update_stage_hud(stage_info)

func _on_game_completed(final_score: int):
	print("🏆 GAME COMPLETED! Final Score: ", final_score)
	# Handle game completion - maybe show special screen

func update_stage_hud(stage_info: Dictionary):
	# Update HUD with current stage information
	var hud_score = $HUDScore
	if hud_score and hud_score.has_method("update_stage_info"):
		hud_score.update_stage_info(stage_info)

# Stage-controlled difficulty methods
func set_enemy_spawn_rate(rate: float):
	if enemy_spawn_rate_multiplier != rate:  # Only update if changed
		enemy_spawn_rate_multiplier = rate
		print("Enemy spawn rate set to: ", rate)
		# Defer spawn rate update to avoid recursion
		call_deferred("update_spawn_rates")

func set_obstacle_spawn_rate(rate: float):
	if obstacle_spawn_rate_multiplier != rate:  # Only update if changed
		obstacle_spawn_rate_multiplier = rate
		print("Obstacle spawn rate set to: ", rate)

func set_power_up_frequency(frequency: float):
	if power_up_frequency_multiplier != frequency:  # Only update if changed
		power_up_frequency_multiplier = frequency
		print("Power-up frequency set to: ", frequency)

func _on_achievement_ui_closed():
	# Handle achievement UI closing
	print("Achievement UI closed")

func _on_skin_changed(skin_id: String):
	# Handle skin change
	print("Skin changed to: ", skin_id)
	
	# Apply skin to player immediately
	if achievement_system:
		achievement_system.apply_skin_to_player()

func end_game_session():
	# Called when game session ends to track achievements
	if not achievement_system:
		return
	
	# Compile session statistics
	var session_stats = {
		"score": score,
		"survival_time": performance_metrics["survival_time"],
		"fish_collected": performance_metrics["fish_collected"],
		"school_fish_collected": performance_metrics.get("school_fish_collected", 0),
		"obstacles_destroyed": performance_metrics.get("obstacles_destroyed", 0),
		"power_ups_used": performance_metrics["power_ups_used"],
		"best_combo": performance_metrics["max_combo"],
		"deaths": performance_metrics["deaths"]
	}
	
	# Track the session for achievements
	achievement_system.track_game_session(session_stats)
	
	print("Game session tracked for achievements")

func show_achievements_ui():
	# Show the achievements and customization UI
	if achievement_ui:
		achievement_ui.show_achievements()
