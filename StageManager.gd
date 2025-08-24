extends Node

# Stage Manager for SnackyShark
# Creates progressive stages with clear goals and balanced difficulty

signal stage_completed(stage_number, rewards)
signal stage_started(stage_info)
signal game_completed(final_score)

# Current stage info
var current_stage: int = 1
var max_stage_reached: int = 1
var stage_progress: float = 0.0
var stage_goal_progress: int = 0

# Stage definitions - each stage has clear objectives and balanced difficulty
var stage_definitions = {
	1: {
		"name": "Shallow Waters",
		"description": "Learn the basics of underwater survival",
		"goal": "Collect 20 fish",
		"goal_count": 20,
		"duration": 60.0,  # 1 minute
		"enemy_spawn_rate": 0.2,  # Very low
		"obstacle_spawn_rate": 0.1,
		"power_up_frequency": 0.8,  # High power-up chance
		"background_color": Color("#4a90e2"),
		"rewards": {"points": 200, "unlock": "speed_upgrade"}
	},
	2: {
		"name": "Coral Gardens",
		"description": "Navigate through beautiful coral reefs",
		"goal": "Reach 500 points",
		"goal_count": 500,
		"duration": 90.0,
		"enemy_spawn_rate": 0.3,
		"obstacle_spawn_rate": 0.2,
		"power_up_frequency": 0.6,
		"background_color": Color("#e67e22"),
		"rewards": {"points": 400, "unlock": "magnet_upgrade"}
	},
	3: {
		"name": "Kelp Forest",
		"description": "Swim through dense underwater forests",
		"goal": "Survive for 2 minutes",
		"goal_count": 120,  # 2 minutes in seconds
		"duration": 120.0,
		"enemy_spawn_rate": 0.4,
		"obstacle_spawn_rate": 0.3,
		"power_up_frequency": 0.5,
		"background_color": Color("#27ae60"),
		"rewards": {"points": 600, "unlock": "frenzy_upgrade"}
	},
	4: {
		"name": "Deep Ocean",
		"description": "Venture into the mysterious deep waters",
		"goal": "Defeat first boss (Kraken Tentacle)",
		"goal_count": 1000,  # Boss appears at 1000 points
		"duration": 150.0,
		"enemy_spawn_rate": 0.5,
		"obstacle_spawn_rate": 0.4,
		"power_up_frequency": 0.4,
		"background_color": Color("#2c3e50"),
		"rewards": {"points": 1000, "unlock": "companion_fish"}
	},
	5: {
		"name": "Abyssal Plains",
		"description": "Face the challenges of the ocean floor",
		"goal": "Achieve 5x combo multiplier",
		"goal_count": 5,
		"duration": 180.0,
		"enemy_spawn_rate": 0.6,
		"obstacle_spawn_rate": 0.5,
		"power_up_frequency": 0.3,
		"background_color": Color("#1a252f"),
		"rewards": {"points": 1500, "unlock": "extra_life"}
	},
	6: {
		"name": "Volcanic Vents",
		"description": "Navigate dangerous underwater volcanoes",
		"goal": "Collect 100 fish in one run",
		"goal_count": 100,
		"duration": 240.0,
		"enemy_spawn_rate": 0.7,
		"obstacle_spawn_rate": 0.6,
		"power_up_frequency": 0.25,
		"background_color": Color("#e74c3c"),
		"rewards": {"points": 2000, "unlock": "shield_upgrade"}
	},
	7: {
		"name": "Arctic Waters",
		"description": "Survive the freezing polar seas",
		"goal": "Defeat Sea Dragon boss",
		"goal_count": 20000,  # Boss appears at 20k points
		"duration": 300.0,  # 5 minutes
		"enemy_spawn_rate": 0.8,
		"obstacle_spawn_rate": 0.7,
		"power_up_frequency": 0.2,
		"background_color": Color("#3498db"),
		"rewards": {"points": 5000, "unlock": "master_shark_skin"}
	},
	8: {
		"name": "Legendary Depths",
		"description": "The ultimate challenge for master sharks",
		"goal": "Survive endless mode",
		"goal_count": 999999,  # Endless
		"duration": -1,  # Infinite
		"enemy_spawn_rate": 1.0,
		"obstacle_spawn_rate": 0.8,
		"power_up_frequency": 0.15,
		"background_color": Color("#8e44ad"),
		"rewards": {"points": 10000, "unlock": "legendary_status"}
	}
}

# Stage tracking
var stage_start_time: float = 0.0
var stage_timer: float = 0.0
var updating_progress: bool = false  # Prevent recursion

# References
var game_manager: Node
var hud_manager: Node

func _ready():
	# Find game manager
	game_manager = get_tree().get_first_node_in_group("game")
	
	# Start first stage
	start_stage(1)

func _process(delta):
	if current_stage == 0:
		return
		
	stage_timer += delta
	var current_stage_data = stage_definitions.get(current_stage, {})
	
	# Update stage progress
	if current_stage_data.get("duration", -1) > 0:
		stage_progress = stage_timer / current_stage_data["duration"]
		
		# Auto-complete stage if time limit reached
		if stage_timer >= current_stage_data["duration"]:
			complete_stage("Time completed!")

func start_stage(stage_number: int):
	if stage_number > stage_definitions.size():
		# Game completed!
		emit_signal("game_completed", get_final_score())
		return
		
	current_stage = stage_number
	stage_timer = 0.0
	stage_progress = 0.0
	stage_goal_progress = 0
	stage_start_time = Time.get_unix_time_from_system()
	
	var stage_data = stage_definitions[stage_number]
	
	# Apply stage settings
	apply_stage_settings(stage_data)
	
	# Emit stage started signal
	stage_started.emit(stage_data)
	
	print("🌊 Stage ", stage_number, ": ", stage_data["name"])
	print("Goal: ", stage_data["goal"])

func apply_stage_settings(stage_data: Dictionary):
	if not game_manager:
		return
		
	# Apply difficulty settings
	if game_manager.has_method("set_enemy_spawn_rate"):
		game_manager.set_enemy_spawn_rate(stage_data["enemy_spawn_rate"])
	
	if game_manager.has_method("set_obstacle_spawn_rate"):
		game_manager.set_obstacle_spawn_rate(stage_data["obstacle_spawn_rate"])
		
	if game_manager.has_method("set_power_up_frequency"):
		game_manager.set_power_up_frequency(stage_data["power_up_frequency"])
	
	# Apply visual settings
	var bg_color = stage_data.get("background_color", Color("#1a3a5c"))
	RenderingServer.set_default_clear_color(bg_color)

func update_stage_progress(progress_type: String, value):
	# Prevent recursion during stage updates
	if updating_progress:
		return
		
	updating_progress = true
	
	var stage_data = stage_definitions.get(current_stage, {})
	var goal = stage_data.get("goal", "")
	
	# Update progress based on stage goal
	match progress_type:
		"fish_collected":
			if "fish" in goal.to_lower():
				stage_goal_progress = value
		"score_reached":
			if "points" in goal.to_lower():
				stage_goal_progress = value
		"survival_time":
			if "survive" in goal.to_lower():
				stage_goal_progress = int(value)
		"boss_defeated":
			if "boss" in goal.to_lower() or "defeat" in goal.to_lower():
				stage_goal_progress = value
		"combo_achieved":
			if "combo" in goal.to_lower():
				stage_goal_progress = value
	
	# Check if stage goal is completed
	var goal_count = stage_data.get("goal_count", 0)
	if stage_goal_progress >= goal_count:
		complete_stage("Goal achieved!")
	
	# Reset recursion guard
	updating_progress = false

func complete_stage(reason: String):
	var stage_data = stage_definitions.get(current_stage, {})
	var rewards = stage_data.get("rewards", {})
	
	print("🎉 Stage ", current_stage, " completed! ", reason)
	print("Rewards: ", rewards)
	
	# Update max stage reached
	max_stage_reached = max(max_stage_reached, current_stage)
	
	# Award rewards
	award_stage_rewards(rewards)
	
	# Emit completion signal
	stage_completed.emit(current_stage, rewards)
	
	# Move to next stage after brief delay
	await get_tree().create_timer(2.0).timeout
	start_stage(current_stage + 1)

func award_stage_rewards(rewards: Dictionary):
	if rewards.has("points") and game_manager:
		if game_manager.has_method("add_collectible_points"):
			game_manager.add_collectible_points(rewards["points"])
	
	if rewards.has("unlock"):
		unlock_feature(rewards["unlock"])

func unlock_feature(feature_name: String):
	print("🔓 Unlocked: ", feature_name)
	# Handle specific unlocks
	match feature_name:
		"companion_fish":
			if game_manager and game_manager.has_method("unlock_companion"):
				game_manager.unlock_companion()
		"master_shark_skin":
			if game_manager and game_manager.has_method("unlock_skin"):
				game_manager.unlock_skin("master")
		"legendary_status":
			if game_manager and game_manager.has_method("unlock_achievement"):
				game_manager.unlock_achievement("legendary_shark")

func get_current_stage_info() -> Dictionary:
	return stage_definitions.get(current_stage, {})

func get_stage_progress_text() -> String:
	var stage_data = get_current_stage_info()
	var goal = stage_data.get("goal", "Unknown goal")
	var goal_count = stage_data.get("goal_count", 0)
	
	return str(stage_goal_progress) + "/" + str(goal_count) + " - " + goal

func get_final_score() -> int:
	if game_manager and game_manager.has_method("get") and game_manager.get("score"):
		return game_manager.get("score")
	return 0

func reset_stage_progress():
	current_stage = 1
	stage_timer = 0.0
	stage_progress = 0.0
	stage_goal_progress = 0
	start_stage(1)

func skip_to_stage(stage_number: int):
	# Debug/cheat function
	if stage_number <= stage_definitions.size():
		start_stage(stage_number)

func get_total_stages() -> int:
	return stage_definitions.size()
