extends Node

# Achievement System - Track player progress and unlock rewards
# Provides long-term goals and unlockable shark skins for visual customization

class_name AchievementSystem

# Achievement categories and their requirements
var achievements = {
	# Score-based achievements
	"first_bite": {
		"name": "First Bite",
		"description": "Score your first 100 points",
		"requirement": 100,
		"type": "score",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "bronze_shark",
		"icon": "🦈"
	},
	"feeding_frenzy": {
		"name": "Feeding Frenzy", 
		"description": "Score 1000 points in a single game",
		"requirement": 1000,
		"type": "score",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "silver_shark",
		"icon": "🔥"
	},
	"ocean_master": {
		"name": "Ocean Master",
		"description": "Score 5000 points in a single game",
		"requirement": 5000,
		"type": "score",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "gold_shark",
		"icon": "👑"
	},
	
	# Survival achievements
	"survivor": {
		"name": "Survivor",
		"description": "Survive for 60 seconds",
		"requirement": 60.0,
		"type": "survival_time",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "veteran_shark",
		"icon": "⏱️"
	},
	"endurance_swimmer": {
		"name": "Endurance Swimmer",
		"description": "Survive for 300 seconds",
		"requirement": 300.0,
		"type": "survival_time",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "deep_sea_shark",
		"icon": "🏊"
	},
	
	# Combat achievements
	"destroyer": {
		"name": "Destroyer",
		"description": "Destroy 50 obstacles while in frenzy mode",
		"requirement": 50,
		"type": "obstacles_destroyed",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "warrior_shark",
		"icon": "💥"
	},
	"unstoppable": {
		"name": "Unstoppable",
		"description": "Destroy 200 obstacles while in frenzy mode",
		"requirement": 200,
		"type": "obstacles_destroyed",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "legendary_shark",
		"icon": "⚡"
	},
	
	# Collection achievements
	"fish_hunter": {
		"name": "Fish Hunter",
		"description": "Collect 500 fish total",
		"requirement": 500,
		"type": "fish_collected",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "hunter_shark",
		"icon": "🎯"
	},
	"school_master": {
		"name": "School Master",
		"description": "Collect 100 fish from schools",
		"requirement": 100,
		"type": "school_fish_collected",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "pack_leader_shark",
		"icon": "🐟"
	},
	
	# Combo achievements
	"combo_starter": {
		"name": "Combo Starter",
		"description": "Achieve a 10x combo",
		"requirement": 10,
		"type": "max_combo",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "swift_shark",
		"icon": "⚡"
	},
	"combo_master": {
		"name": "Combo Master",
		"description": "Achieve a 25x combo",
		"requirement": 25,
		"type": "max_combo",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "precision_shark",
		"icon": "🎯"
	},
	
	# Power-up achievements
	"power_user": {
		"name": "Power User",
		"description": "Use 100 power-ups",
		"requirement": 100,
		"type": "power_ups_used",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "enhanced_shark",
		"icon": "⚡"
	},
	
	# Special achievements
	"perfectionist": {
		"name": "Perfectionist",
		"description": "Complete a game without taking damage",
		"requirement": 1,
		"type": "perfect_games",
		"completed": false,
		"reward_type": "skin",
		"reward_id": "crystal_shark",
		"icon": "💎"
	}
}

# Player statistics for achievement tracking
var player_stats = {
	"total_score": 0,
	"best_score": 0,
	"total_survival_time": 0.0,
	"best_survival_time": 0.0,
	"fish_collected": 0,
	"school_fish_collected": 0,
	"obstacles_destroyed": 0,
	"power_ups_used": 0,
	"games_played": 0,
	"perfect_games": 0,
	"max_combo_achieved": 0,
	"total_deaths": 0
}

# Unlocked content
var unlocked_skins: Array[String] = ["default_shark"]  # Default skin always unlocked
var current_skin: String = "default_shark"

# Achievement notification system
signal achievement_unlocked(achievement_id: String, achievement_data: Dictionary)
signal skin_unlocked(skin_id: String, skin_data: Dictionary)

func _ready():
	# Initialize achievement system
	add_to_group("achievement_system")
	load_achievement_data()
	print("Achievement System initialized with ", achievements.size(), " achievements")

func track_game_session(session_stats: Dictionary):
	# Track statistics from a completed game session
	print("Tracking game session: ", session_stats)
	
	# Update cumulative stats
	player_stats["games_played"] += 1
	player_stats["total_score"] += session_stats.get("score", 0)
	player_stats["fish_collected"] += session_stats.get("fish_collected", 0)
	player_stats["school_fish_collected"] += session_stats.get("school_fish_collected", 0)
	player_stats["obstacles_destroyed"] += session_stats.get("obstacles_destroyed", 0)
	player_stats["power_ups_used"] += session_stats.get("power_ups_used", 0)
	player_stats["total_survival_time"] += session_stats.get("survival_time", 0.0)
	player_stats["total_deaths"] += session_stats.get("deaths", 1)
	
	# Update best records
	var current_score = session_stats.get("score", 0)
	if current_score > player_stats["best_score"]:
		player_stats["best_score"] = current_score
	
	var current_survival = session_stats.get("survival_time", 0.0)
	if current_survival > player_stats["best_survival_time"]:
		player_stats["best_survival_time"] = current_survival
	
	var current_combo = session_stats.get("best_combo", 0)
	if current_combo > player_stats["max_combo_achieved"]:
		player_stats["max_combo_achieved"] = current_combo
	
	# Check for perfect game (no damage taken)
	if session_stats.get("deaths", 1) == 0:
		player_stats["perfect_games"] += 1
	
	# Check all achievements for completion
	check_achievements(session_stats)
	
	# Save progress
	save_achievement_data()

func check_achievements(session_stats: Dictionary = {}):
	# Check all achievements against current progress
	var newly_completed = []
	
	for achievement_id in achievements:
		var achievement = achievements[achievement_id]
		
		if achievement["completed"]:
			continue  # Already completed
		
		var current_value = get_stat_value(achievement["type"], session_stats)
		
		if current_value >= achievement["requirement"]:
			# Achievement completed!
			achievement["completed"] = true
			newly_completed.append(achievement_id)
			
			# Process reward
			process_achievement_reward(achievement_id, achievement)
			
			print("🏆 Achievement Unlocked: ", achievement["name"])
			
			# Emit signal for UI notification
			achievement_unlocked.emit(achievement_id, achievement)
	
	return newly_completed

func get_stat_value(stat_type: String, session_stats: Dictionary = {}) -> float:
	# Get the current value for a specific stat type
	match stat_type:
		"score":
			return float(player_stats["best_score"])
		"survival_time":
			return player_stats["best_survival_time"]
		"fish_collected":
			return float(player_stats["fish_collected"])
		"school_fish_collected":
			return float(player_stats["school_fish_collected"])
		"obstacles_destroyed":
			return float(player_stats["obstacles_destroyed"])
		"power_ups_used":
			return float(player_stats["power_ups_used"])
		"max_combo":
			return float(player_stats["max_combo_achieved"])
		"perfect_games":
			return float(player_stats["perfect_games"])
		_:
			return 0.0

func process_achievement_reward(achievement_id: String, achievement: Dictionary):
	# Process the reward for completing an achievement
	if achievement["reward_type"] == "skin":
		var skin_id = achievement["reward_id"]
		unlock_skin(skin_id)

func unlock_skin(skin_id: String):
	# Unlock a new shark skin
	if skin_id not in unlocked_skins:
		unlocked_skins.append(skin_id)
		print("🎨 New Shark Skin Unlocked: ", skin_id)
		
		# Get skin data and emit signal
		var skin_data = get_skin_data(skin_id)
		skin_unlocked.emit(skin_id, skin_data)

func get_skin_data(skin_id: String) -> Dictionary:
	# Return skin visual data and properties
	var skin_database = {
		"default_shark": {
			"name": "Classic Shark",
			"description": "The original fierce predator",
			"color": Color.WHITE,
			"scale": Vector2(1.0, 1.0),
			"special_effect": "none"
		},
		"bronze_shark": {
			"name": "Bronze Shark",
			"description": "A shark with a bronze metallic sheen",
			"color": Color(0.8, 0.5, 0.2),
			"scale": Vector2(1.0, 1.0),
			"special_effect": "metallic_glow"
		},
		"silver_shark": {
			"name": "Silver Shark", 
			"description": "Gleaming silver predator of the depths",
			"color": Color(0.9, 0.9, 0.95),
			"scale": Vector2(1.1, 1.0),
			"special_effect": "shimmer"
		},
		"gold_shark": {
			"name": "Golden Shark",
			"description": "Majestic golden apex predator",
			"color": Color(1.0, 0.8, 0.2),
			"scale": Vector2(1.2, 1.1),
			"special_effect": "golden_trail"
		},
		"veteran_shark": {
			"name": "Veteran Shark",
			"description": "Battle-scarred survivor of countless hunts",
			"color": Color(0.6, 0.6, 0.7),
			"scale": Vector2(1.1, 1.0),
			"special_effect": "battle_scars"
		},
		"deep_sea_shark": {
			"name": "Deep Sea Shark",
			"description": "Adapted to the crushing depths",
			"color": Color(0.2, 0.3, 0.6),
			"scale": Vector2(1.0, 1.2),
			"special_effect": "bioluminescence"
		},
		"warrior_shark": {
			"name": "Warrior Shark",
			"description": "Fierce combatant that destroys all obstacles",
			"color": Color(0.8, 0.2, 0.2),
			"scale": Vector2(1.2, 1.0),
			"special_effect": "flame_aura"
		},
		"legendary_shark": {
			"name": "Legendary Shark",
			"description": "The stuff of legends, unstoppable force",
			"color": Color(0.9, 0.1, 0.9),
			"scale": Vector2(1.3, 1.2),
			"special_effect": "lightning_aura"
		},
		"hunter_shark": {
			"name": "Hunter Shark",
			"description": "Master predator with keen hunting instincts",
			"color": Color(0.4, 0.6, 0.2),
			"scale": Vector2(1.1, 1.0),
			"special_effect": "predator_eyes"
		},
		"pack_leader_shark": {
			"name": "Pack Leader Shark",
			"description": "Commands respect from all sea creatures",
			"color": Color(0.7, 0.4, 0.8),
			"scale": Vector2(1.2, 1.1),
			"special_effect": "leadership_aura"
		},
		"swift_shark": {
			"name": "Swift Shark",
			"description": "Lightning-fast predator with incredible agility",
			"color": Color(0.3, 0.8, 0.9),
			"scale": Vector2(0.9, 1.0),
			"special_effect": "speed_lines"
		},
		"precision_shark": {
			"name": "Precision Shark",
			"description": "Master of perfect timing and accuracy",
			"color": Color(0.9, 0.7, 0.3),
			"scale": Vector2(1.0, 1.0),
			"special_effect": "targeting_reticle"
		},
		"enhanced_shark": {
			"name": "Enhanced Shark",
			"description": "Augmented with mysterious power-up energy",
			"color": Color(0.5, 0.9, 0.5),
			"scale": Vector2(1.1, 1.1),
			"special_effect": "energy_pulses"
		},
		"crystal_shark": {
			"name": "Crystal Shark",
			"description": "Perfection incarnate, flawless and pure",
			"color": Color(0.9, 0.9, 1.0),
			"scale": Vector2(1.0, 1.0),
			"special_effect": "crystal_refraction"
		}
	}
	
	return skin_database.get(skin_id, skin_database["default_shark"])

func set_active_skin(skin_id: String) -> bool:
	# Set the active skin if it's unlocked
	if skin_id in unlocked_skins:
		current_skin = skin_id
		apply_skin_to_player()
		save_achievement_data()
		print("Active skin changed to: ", skin_id)
		return true
	else:
		print("Skin not unlocked: ", skin_id)
		return false

func apply_skin_to_player():
	# Apply the current skin to the player
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return
	
	var skin_data = get_skin_data(current_skin)
	
	# Apply visual changes
	if player.has_method("set_skin_properties"):
		player.set_skin_properties(skin_data)
	else:
		# Fallback - apply basic color change
		player.modulate = skin_data["color"]
		player.scale = skin_data["scale"]

func get_achievement_progress() -> Dictionary:
	# Return progress for all achievements
	var progress = {}
	
	for achievement_id in achievements:
		var achievement = achievements[achievement_id]
		var current_value = get_stat_value(achievement["type"])
		var progress_percent = min(current_value / achievement["requirement"], 1.0) * 100
		
		progress[achievement_id] = {
			"completed": achievement["completed"],
			"current_value": current_value,
			"requirement": achievement["requirement"],
			"progress_percent": progress_percent,
			"name": achievement["name"],
			"description": achievement["description"],
			"icon": achievement["icon"]
		}
	
	return progress

func get_unlocked_skins() -> Array[String]:
	# Return list of unlocked skins
	return unlocked_skins.duplicate()

func get_current_skin() -> String:
	# Return currently active skin
	return current_skin

func get_player_statistics() -> Dictionary:
	# Return copy of player statistics
	return player_stats.duplicate()

func reset_achievements():
	# Reset all achievement progress (for testing or new game+)
	for achievement_id in achievements:
		achievements[achievement_id]["completed"] = false
	
	player_stats = {
		"total_score": 0,
		"best_score": 0,
		"total_survival_time": 0.0,
		"best_survival_time": 0.0,
		"fish_collected": 0,
		"school_fish_collected": 0,
		"obstacles_destroyed": 0,
		"power_ups_used": 0,
		"games_played": 0,
		"perfect_games": 0,
		"max_combo_achieved": 0,
		"total_deaths": 0
	}
	
	unlocked_skins = ["default_shark"]
	current_skin = "default_shark"
	
	save_achievement_data()
	print("All achievements and progress reset!")

func save_achievement_data():
	# Save achievement progress and unlocked content to file
	var save_data = {
		"achievements": achievements,
		"player_stats": player_stats,
		"unlocked_skins": unlocked_skins,
		"current_skin": current_skin,
		"version": "1.0"
	}
	
	var file = FileAccess.open("user://achievements.dat", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()
		print("Achievement data saved")

func load_achievement_data():
	# Load achievement progress from file
	if FileAccess.file_exists("user://achievements.dat"):
		var file = FileAccess.open("user://achievements.dat", FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			var parse_result = json.parse(json_string)
			
			if parse_result == OK:
				var save_data = json.get_data()
				
				# Load achievements (merge with defaults for new achievements)
				if save_data.has("achievements"):
					var saved_achievements = save_data["achievements"]
					for achievement_id in achievements:
						if saved_achievements.has(achievement_id):
							achievements[achievement_id]["completed"] = saved_achievements[achievement_id].get("completed", false)
				
				# Load player stats
				if save_data.has("player_stats"):
					for stat_key in save_data["player_stats"]:
						if stat_key in player_stats:
							player_stats[stat_key] = save_data["player_stats"][stat_key]
				
				# Load unlocked skins
				if save_data.has("unlocked_skins"):
					unlocked_skins = save_data["unlocked_skins"]
				
				# Load current skin
				if save_data.has("current_skin"):
					current_skin = save_data["current_skin"]
				
				print("Achievement data loaded successfully")
				
				# Apply current skin
				call_deferred("apply_skin_to_player")

func get_completion_percentage() -> float:
	# Calculate overall achievement completion percentage
	var completed_count = 0
	var total_count = achievements.size()
	
	for achievement_id in achievements:
		if achievements[achievement_id]["completed"]:
			completed_count += 1
	
	return (float(completed_count) / float(total_count)) * 100.0

func get_next_milestone() -> Dictionary:
	# Get the next achievable milestone for motivation
	var closest_achievement = null
	var smallest_gap = INF
	
	for achievement_id in achievements:
		var achievement = achievements[achievement_id]
		if achievement["completed"]:
			continue
		
		var current_value = get_stat_value(achievement["type"])
		var gap = achievement["requirement"] - current_value
		
		if gap > 0 and gap < smallest_gap:
			smallest_gap = gap
			closest_achievement = {
				"id": achievement_id,
				"name": achievement["name"],
				"description": achievement["description"],
				"current": current_value,
				"required": achievement["requirement"],
				"remaining": gap,
				"progress": (current_value / achievement["requirement"]) * 100
			}
	
	return closest_achievement if closest_achievement else {}