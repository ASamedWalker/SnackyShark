extends Node

# Predictive Power-Up AI System
# Analyzes player behavior and strategically places power-ups where they're most needed

class_name PowerUpAI

# Player behavior tracking
var player_health_history: Array[float] = []
var player_speed_usage: Array[float] = []
var player_struggle_areas: Array[Vector2] = []
var power_up_effectiveness: Dictionary = {}
var last_power_up_positions: Array[Vector2] = []

# AI decision making
var analysis_window_size: int = 50  # Number of samples to analyze
var prediction_accuracy: float = 0.75
var strategic_placement_chance: float = 0.6

# Power-up type analysis
var power_up_usage_stats = {
	"frenzy_chomp": {"used": 0, "effective": 0, "situations": []},
	"speed_dash": {"used": 0, "effective": 0, "situations": []},
	"magnet": {"used": 0, "effective": 0, "situations": []},
	"size_growth": {"used": 0, "effective": 0, "situations": []},
	"shield": {"used": 0, "effective": 0, "situations": []}
}

# Game state analysis
var current_threat_level: String = "low"
var player_performance_trend: String = "stable"
var optimal_power_up_zones: Array[Dictionary] = []

signal power_up_recommendation(type: String, position: Vector2, urgency: String)

func _ready():
	# Initialize power-up AI system
	add_to_group("power_up_ai")
	setup_optimal_zones()
	print("Predictive Power-Up AI system initialized")

func setup_optimal_zones():
	# Define strategic zones for power-up placement
	optimal_power_up_zones = [
		{
			"name": "safe_zone",
			"area": Rect2(Vector2(0, 200), Vector2(600, 200)),
			"preferred_types": ["magnet", "frenzy_chomp"],
			"urgency": "low"
		},
		{
			"name": "danger_zone", 
			"area": Rect2(Vector2(0, 500), Vector2(600, 200)),
			"preferred_types": ["shield", "speed_dash", "forward_boost"],
			"urgency": "high"
		},
		{
			"name": "middle_zone",
			"area": Rect2(Vector2(0, 350), Vector2(600, 150)),
			"preferred_types": ["size_growth", "speed_dash", "forward_boost"],
			"urgency": "medium"
		}
	]

func analyze_player_behavior(player_node: Node2D):
	# Analyze current player state and behavior patterns
	if not player_node:
		return
	
	var player_pos = player_node.global_position
	var player_health = get_player_health(player_node)
	var player_speed = get_player_speed(player_node)
	
	# NEW: Track player velocity for backward movement detection
	if player_node.has_method("get_velocity") or "velocity" in player_node:
		var velocity = player_node.velocity if "velocity" in player_node else Vector2.ZERO
		if velocity.x < -50:  # Moving backward significantly
			player_struggle_areas.append(player_pos)
			print("PowerUpAI: Detected backward movement at velocity.x = ", velocity.x)
	
	# Track player health over time
	player_health_history.append(player_health)
	if player_health_history.size() > analysis_window_size:
		player_health_history.pop_front()
	
	# Track speed usage patterns
	player_speed_usage.append(player_speed)
	if player_speed_usage.size() > analysis_window_size:
		player_speed_usage.pop_front()
	
	# Identify struggle areas (where player takes damage or moves erratically)
	if is_player_struggling(player_node):
		player_struggle_areas.append(player_pos)
		if player_struggle_areas.size() > 20:
			player_struggle_areas.pop_front()
	
	# Update performance trend
	update_performance_trend()
	
	# Assess current threat level
	assess_threat_level()

func is_player_struggling(player_node: Node2D) -> bool:
	# Determine if player is currently in a difficult situation
	var enemies_nearby = get_enemies_in_radius(player_node.global_position, 100.0)
	var health_declining = is_health_declining()
	var erratic_movement = is_movement_erratic()
	
	return enemies_nearby.size() > 2 or health_declining or erratic_movement

func get_enemies_in_radius(position: Vector2, radius: float) -> Array:
	# Count enemies near the given position
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearby_enemies = []
	
	for enemy in enemies:
		if is_instance_valid(enemy) and position.distance_to(enemy.global_position) < radius:
			nearby_enemies.append(enemy)
	
	return nearby_enemies

func is_health_declining() -> bool:
	# Check if player health is in a declining trend
	if player_health_history.size() < 5:
		return false
	
	var recent_health = player_health_history.slice(-5)
	var declining_count = 0
	
	for i in range(1, recent_health.size()):
		if recent_health[i] < recent_health[i-1]:
			declining_count += 1
	
	return declining_count >= 3

func is_movement_erratic() -> bool:
	# Analyze if player movement is erratic (indicating panic or difficulty)
	if player_speed_usage.size() < 10:
		return false
	
	var recent_speeds = player_speed_usage.slice(-10)
	var speed_variance = calculate_variance(recent_speeds)
	
	return speed_variance > 50.0  # High variance indicates erratic movement

func calculate_variance(values: Array[float]) -> float:
	# Calculate variance of an array of values
	if values.size() == 0:
		return 0.0
	
	var mean = 0.0
	for value in values:
		mean += value
	mean /= values.size()
	
	var variance = 0.0
	for value in values:
		variance += (value - mean) * (value - mean)
	variance /= values.size()
	
	return variance

func update_performance_trend():
	# Analyze overall player performance trend
	if player_health_history.size() < analysis_window_size:
		player_performance_trend = "insufficient_data"
		return
	
	var early_health = player_health_history.slice(0, analysis_window_size / 3)
	var recent_health = player_health_history.slice(-analysis_window_size / 3)
	
	var early_avg = calculate_average(early_health)
	var recent_avg = calculate_average(recent_health)
	
	if recent_avg > early_avg + 10:
		player_performance_trend = "improving"
	elif recent_avg < early_avg - 10:
		player_performance_trend = "declining"
	else:
		player_performance_trend = "stable"

func calculate_average(values: Array[float]) -> float:
	# Calculate average of an array of values
	if values.size() == 0:
		return 0.0
	
	var sum = 0.0
	for value in values:
		sum += value
	return sum / values.size()

func assess_threat_level():
	# Assess current threat level based on game state
	var game_node = get_tree().get_first_node_in_group("game")
	if not game_node:
		current_threat_level = "unknown"
		return
	
	var difficulty = game_node.get_difficulty_multiplier() if game_node.has_method("get_difficulty_multiplier") else 1.0
	var combo_count = game_node.get_current_combo() if game_node.has_method("get_current_combo") else 0
	
	if difficulty >= 2.5 or combo_count == 0:
		current_threat_level = "high"
	elif difficulty >= 1.5 or combo_count < 3:
		current_threat_level = "medium"
	else:
		current_threat_level = "low"

func recommend_power_up_type() -> String:
	# AI recommendation for which power-up type to spawn
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return choose_fallback_power_up()
	
	# Analyze current situation
	analyze_player_behavior(player)
	
	# Get contextual recommendation
	var situation_type = get_current_situation_type()
	var recommended_type = get_power_up_for_situation(situation_type)
	
	print("PowerUp AI recommends: ", recommended_type, " for situation: ", situation_type)
	return recommended_type

func get_current_situation_type() -> String:
	# Classify the current game situation
	match current_threat_level:
		"high":
			if player_performance_trend == "declining":
				return "crisis"
			else:
				return "high_pressure"
		"medium":
			if player_performance_trend == "improving":
				return "growth_opportunity"
			else:
				return "steady_challenge"
		"low":
			return "exploration"
		_:
			return "unknown"

func get_power_up_for_situation(situation: String) -> String:
	# Return optimal power-up type for the given situation
	
	# PRIORITY: Check if player has been struggling with backward movement recently
	if player_struggle_areas.size() >= 2:  # Reduced threshold for faster help
		print("PowerUpAI: Detected recent backward movement struggles - prioritizing forward_boost")
		return "forward_boost"
	
	match situation:
		"crisis":
			# Player in serious trouble - prioritize forward_boost to escape danger
			return choose_weighted(["forward_boost", "shield", "speed_dash", "size_growth"], [0.4, 0.3, 0.2, 0.1])
		
		"high_pressure":
			# High difficulty but player managing - still prioritize forward_boost
			return choose_weighted(["forward_boost", "shield", "frenzy_chomp", "speed_dash"], [0.35, 0.25, 0.2, 0.2])
		
		"growth_opportunity":
			# Player improving - offer aggressive power-ups with forward boost
			return choose_weighted(["frenzy_chomp", "forward_boost", "magnet", "size_growth"], [0.35, 0.25, 0.2, 0.2])
		
		"steady_challenge":
			# Normal gameplay - balanced selection with emphasis on forward_boost
			return choose_weighted(["forward_boost", "magnet", "speed_dash", "frenzy_chomp"], [0.3, 0.25, 0.25, 0.2])
		
		"exploration":
			# Low threat - still offer forward_boost for momentum
			return choose_weighted(["magnet", "forward_boost", "frenzy_chomp", "size_growth"], [0.35, 0.25, 0.2, 0.2])
		
		_:
			return choose_fallback_power_up()

func choose_weighted(power_ups: Array[String], weights: Array[float]) -> String:
	# Choose power-up based on weighted probabilities
	var total_weight = 0.0
	for weight in weights:
		total_weight += weight
	
	var random_value = randf() * total_weight
	var current_weight = 0.0
	
	for i in range(power_ups.size()):
		current_weight += weights[i]
		if random_value <= current_weight:
			return power_ups[i]
	
	return power_ups[0]

func choose_fallback_power_up() -> String:
	# Fallback power-up selection when AI analysis is unavailable
	var fallback_types = ["frenzy_chomp", "speed_dash", "magnet", "size_growth", "shield"]
	return fallback_types[randi() % fallback_types.size()]

func recommend_power_up_position(power_up_type: String) -> Vector2:
	# AI-powered strategic positioning for power-ups
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return Vector2(600, randf_range(200, 650))
	
	# Use strategic placement a percentage of the time
	if randf() < strategic_placement_chance:
		return get_strategic_position(power_up_type, player)
	else:
		return get_random_position()

func get_strategic_position(power_up_type: String, player: Node2D) -> Vector2:
	# Calculate strategic position based on power-up type and player behavior
	var player_pos = player.global_position
	var base_x = 600  # Standard spawn X coordinate
	
	match power_up_type:
		"shield":
			# Place shields near danger zones or player struggle areas
			return get_position_near_danger_zones(base_x)
		
		"speed_dash":
			# Place speed boosts in areas where player moves slowly
			return get_position_for_movement_assistance(base_x, player_pos)
		
		"magnet":
			# Place magnets in areas with many collectibles
			return get_position_near_collectibles(base_x)
		
		"frenzy_chomp":
			# Place frenzy near fish-rich areas
			return get_position_near_fish_schools(base_x)
		
		"size_growth":
			# Place size boosts in strategic middle areas
			return Vector2(base_x, randf_range(350, 450))
		
		_:
			return get_random_position()

func get_position_near_danger_zones(base_x: float) -> Vector2:
	# Position power-up near areas where player struggles
	if player_struggle_areas.size() > 0:
		var recent_struggle = player_struggle_areas[-1]
		return Vector2(base_x, clamp(recent_struggle.y, 200, 650))
	
	# Default to bottom area (more dangerous)
	return Vector2(base_x, randf_range(500, 650))

func get_position_for_movement_assistance(base_x: float, player_pos: Vector2) -> Vector2:
	# Position speed boost to help with player movement
	var predicted_y = predict_player_position(player_pos)
	return Vector2(base_x, clamp(predicted_y, 200, 650))

func predict_player_position(current_pos: Vector2) -> float:
	# Simple prediction of where player will be
	if player_speed_usage.size() < 5:
		return current_pos.y
	
	var recent_speeds = player_speed_usage.slice(-5)
	var avg_speed = calculate_average(recent_speeds)
	
	# Predict based on current movement trend
	if avg_speed > 100:
		return current_pos.y + randf_range(-50, 50)  # Fast movement, less predictable
	else:
		return current_pos.y + randf_range(-20, 20)  # Slow movement, more predictable

func get_position_near_collectibles(base_x: float) -> Vector2:
	# Position magnet near areas with collectibles
	var collectibles = get_tree().get_nodes_in_group("collectibles")
	if collectibles.size() > 0:
		var avg_y = 0.0
		var valid_collectibles = 0
		
		for collectible in collectibles:
			if is_instance_valid(collectible):
				avg_y += collectible.global_position.y
				valid_collectibles += 1
		
		if valid_collectibles > 0:
			return Vector2(base_x, clamp(avg_y / valid_collectibles, 200, 650))
	
	return Vector2(base_x, randf_range(300, 600))

func get_position_near_fish_schools(base_x: float) -> Vector2:
	# Position frenzy chomp near fish schools
	var fish_schools = get_tree().get_nodes_in_group("fish_schools")
	if fish_schools.size() > 0:
		var school = fish_schools[randi() % fish_schools.size()]
		if is_instance_valid(school):
			return Vector2(base_x, clamp(school.global_position.y, 200, 650))
	
	return Vector2(base_x, randf_range(300, 600))

func get_random_position() -> Vector2:
	# Random position fallback
	return Vector2(600, randf_range(200, 650))

func track_power_up_usage(power_up_type: String, effectiveness: float):
	# Track how effective power-ups are for learning
	if power_up_type in power_up_usage_stats:
		power_up_usage_stats[power_up_type]["used"] += 1
		if effectiveness > 0.7:  # Consider effective if > 70% beneficial
			power_up_usage_stats[power_up_type]["effective"] += 1
		
		# Store situation context for future learning
		var situation = {
			"threat_level": current_threat_level,
			"performance_trend": player_performance_trend,
			"effectiveness": effectiveness
		}
		power_up_usage_stats[power_up_type]["situations"].append(situation)
		
		print("Tracked ", power_up_type, " usage - effectiveness: ", effectiveness)

func get_power_up_effectiveness(power_up_type: String) -> float:
	# Return effectiveness ratio for a power-up type
	if power_up_type in power_up_usage_stats:
		var stats = power_up_usage_stats[power_up_type]
		if stats["used"] > 0:
			return float(stats["effective"]) / float(stats["used"])
	return 0.5  # Default 50% effectiveness

func get_player_health(player_node: Node2D) -> float:
	# Get player health (implement based on your player script)
	if player_node.has_method("get_health"):
		return player_node.get_health()
	return 100.0  # Default value

func get_player_speed(player_node: Node2D) -> float:
	# Get player movement speed
	if player_node.has_method("get_current_speed"):
		return player_node.get_current_speed()
	return 100.0  # Default value

func get_ai_recommendation_summary() -> Dictionary:
	# Return summary of AI recommendations for debugging
	return {
		"threat_level": current_threat_level,
		"performance_trend": player_performance_trend,
		"recommended_type": recommend_power_up_type(),
		"strategic_placement_active": strategic_placement_chance,
		"power_up_stats": power_up_usage_stats
	}