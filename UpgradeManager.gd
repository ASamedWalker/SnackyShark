extends Node

# Upgrade Manager - Handles permanent player upgrades and save system
# This is an autoload singleton that persists between game sessions

signal upgrades_loaded
signal upgrade_purchased(upgrade_name: String, new_level: int)

# Save file path
const SAVE_FILE_PATH = "user://snacky_shark_save.dat"

# Upgrade definitions
var upgrade_definitions = {
	"shark_speed": {
		"name": "Shark Speed",
		"description": "Increases vertical movement speed",
		"max_level": 5,
		"base_cost": 100,
		"cost_multiplier": 1.5,
		"effects": [1.0, 1.15, 1.3, 1.5, 1.75, 2.0]  # Speed multipliers
	},
	"magnet_range": {
		"name": "Magnet Range", 
		"description": "Attracts nearby fish automatically",
		"max_level": 4,
		"base_cost": 150,
		"cost_multiplier": 2.0,
		"effects": [0, 50, 80, 120, 180]  # Magnet range in pixels
	},
	"frenzy_duration": {
		"name": "Frenzy Duration",
		"description": "Extends power-up duration",
		"max_level": 4,
		"base_cost": 200,
		"cost_multiplier": 1.8,
		"effects": [5.0, 6.5, 8.0, 10.0, 12.5]  # Duration in seconds
	},
	"extra_life": {
		"name": "Extra Life",
		"description": "Start with additional lives",
		"max_level": 3,
		"base_cost": 300,
		"cost_multiplier": 2.5,
		"effects": [3, 4, 5, 6]  # Starting lives count
	},
	"score_multiplier": {
		"name": "Score Multiplier",
		"description": "Permanent bonus to all points",
		"max_level": 5,
		"base_cost": 250,
		"cost_multiplier": 2.2,
		"effects": [1.0, 1.1, 1.25, 1.4, 1.6, 2.0]  # Score multipliers
	},
	"combo_keeper": {
		"name": "Combo Keeper",
		"description": "Keeps combo longer after hits",
		"max_level": 3,
		"base_cost": 180,
		"cost_multiplier": 1.7,
		"effects": [3.0, 4.0, 5.5, 8.0]  # Combo timeout in seconds
	},
	"companion_loyalty": {
		"name": "AI Companion Loyalty",
		"description": "Helper fish earns more points for you",
		"max_level": 4,
		"base_cost": 150,
		"cost_multiplier": 1.6,
		"effects": [1.0, 1.2, 1.4, 1.6, 2.0]  # Point multipliers
	},
	"companion_speed": {
		"name": "AI Companion Speed",
		"description": "Helper fish moves faster to collect items",
		"max_level": 3,
		"base_cost": 120,
		"cost_multiplier": 1.4,
		"effects": [250, 300, 375, 450]  # Movement speed
	},
	"companion_range": {
		"name": "AI Companion Range",
		"description": "Helper fish sees items from farther away",
		"max_level": 3,
		"base_cost": 180,
		"cost_multiplier": 1.8,
		"effects": [200, 275, 350, 450]  # Detection range
	}
}

# Player save data
var save_data = {
	"total_points_earned": 0,
	"current_points": 0,
	"games_played": 0,
	"best_score": 0,
	"total_fish_collected": 0,
	"upgrades": {
		"shark_speed": 0,
		"magnet_range": 0,
		"frenzy_duration": 0,
		"extra_life": 0,
		"score_multiplier": 0,
		"combo_keeper": 0,
		"companion_loyalty": 0,
		"companion_speed": 0,
		"companion_range": 0
	},
	"statistics": {
		"total_survival_time": 0.0,
		"best_combo": 0,
		"enemies_destroyed": 0,
		"power_ups_collected": 0
	}
}

func _ready():
	# Load save data when manager starts
	load_save_data()

func load_save_data():
	if FileAccess.file_exists(SAVE_FILE_PATH):
		var file = FileAccess.open(SAVE_FILE_PATH, FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			var parse_result = json.parse(json_string)
			
			if parse_result == OK:
				var loaded_data = json.get_data()
				# Merge loaded data with defaults to handle new fields
				merge_save_data(loaded_data)
				print("Save data loaded successfully")
			else:
				print("Error parsing save file: ", json.get_error_message())
	else:
		print("No save file found, using default data")
	
	upgrades_loaded.emit()

func merge_save_data(loaded_data: Dictionary):
	# Safely merge loaded data with default structure
	for key in loaded_data:
		if key in save_data:
			if key == "upgrades":
				# Merge upgrade levels
				for upgrade_name in loaded_data[key]:
					if upgrade_name in save_data[key]:
						save_data[key][upgrade_name] = loaded_data[key][upgrade_name]
			elif key == "statistics":
				# Merge statistics
				for stat_name in loaded_data[key]:
					if stat_name in save_data[key]:
						save_data[key][stat_name] = loaded_data[key][stat_name]
			else:
				save_data[key] = loaded_data[key]

func save_data_to_file():
	var file = FileAccess.open(SAVE_FILE_PATH, FileAccess.WRITE)
	if file:
		var json_string = JSON.stringify(save_data)
		file.store_string(json_string)
		file.close()
		print("Save data written successfully")
	else:
		print("Error: Could not open save file for writing")

func add_points(points: int):
	save_data["current_points"] += points
	save_data["total_points_earned"] += points
	save_data_to_file()

func can_afford_upgrade(upgrade_name: String) -> bool:
	var current_level = save_data["upgrades"][upgrade_name]
	var cost = get_upgrade_cost(upgrade_name, current_level)
	return save_data["current_points"] >= cost

func get_upgrade_cost(upgrade_name: String, current_level: int) -> int:
	if not upgrade_name in upgrade_definitions:
		return 0
	
	var def = upgrade_definitions[upgrade_name]
	if current_level >= def["max_level"]:
		return -1  # Max level reached
	
	return int(def["base_cost"] * pow(def["cost_multiplier"], current_level))

func purchase_upgrade(upgrade_name: String) -> bool:
	if not can_afford_upgrade(upgrade_name):
		return false
	
	var current_level = save_data["upgrades"][upgrade_name]
	var cost = get_upgrade_cost(upgrade_name, current_level)
	
	if current_level >= upgrade_definitions[upgrade_name]["max_level"]:
		return false
	
	# Deduct points and increase level
	save_data["current_points"] -= cost
	save_data["upgrades"][upgrade_name] += 1
	
	save_data_to_file()
	
	print("Purchased ", upgrade_name, " level ", save_data["upgrades"][upgrade_name])
	upgrade_purchased.emit(upgrade_name, save_data["upgrades"][upgrade_name])
	
	return true

func get_upgrade_level(upgrade_name: String) -> int:
	if upgrade_name in save_data["upgrades"]:
		return save_data["upgrades"][upgrade_name]
	return 0

func get_upgrade_effect(upgrade_name: String) -> float:
	var level = get_upgrade_level(upgrade_name)
	if upgrade_name in upgrade_definitions:
		var effects = upgrade_definitions[upgrade_name]["effects"]
		if level < effects.size():
			return effects[level]
	return 0.0

func get_current_points() -> int:
	return save_data["current_points"]

func update_statistics(stats: Dictionary):
	# Update statistics from game session
	for stat_name in stats:
		if stat_name in save_data["statistics"]:
			if stat_name == "total_survival_time":
				save_data["statistics"][stat_name] += stats[stat_name]
			elif stat_name in ["best_combo", "best_score"]:
				save_data["statistics"][stat_name] = max(save_data["statistics"][stat_name], stats[stat_name])
			else:
				save_data["statistics"][stat_name] += stats[stat_name]
	
	# Update other save data
	if "score" in stats:
		save_data["best_score"] = max(save_data["best_score"], stats["score"])
	if "fish_collected" in stats:
		save_data["total_fish_collected"] += stats["fish_collected"]
	
	save_data["games_played"] += 1
	save_data_to_file()

func get_save_summary() -> Dictionary:
	return {
		"current_points": save_data["current_points"],
		"total_points": save_data["total_points_earned"],
		"games_played": save_data["games_played"],
		"best_score": save_data["best_score"],
		"upgrades": save_data["upgrades"].duplicate()
	}