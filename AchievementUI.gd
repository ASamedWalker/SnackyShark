extends Control

# Achievement UI - Display achievements, progress, and skin selection
# Provides visual interface for achievement system and shark customization

class_name AchievementUI

# UI References
@onready var main_panel: Panel
@onready var tab_container: TabContainer
@onready var achievements_tab: ScrollContainer
@onready var skins_tab: ScrollContainer
@onready var stats_tab: VBoxContainer

# Achievement display
@onready var achievements_list: VBoxContainer
@onready var completion_label: Label
@onready var next_milestone_label: Label

# Skin selection
@onready var skins_grid: GridContainer
@onready var skin_preview: Control
@onready var skin_name_label: Label
@onready var skin_description_label: Label

# Statistics display
@onready var stats_container: VBoxContainer

# Reference to achievement system
var achievement_system: Node
var selected_skin: String = ""

signal ui_closed
signal skin_changed(skin_id: String)

func _ready():
	# Set up the achievement UI
	setup_ui()
	
	# Find achievement system
	achievement_system = get_tree().get_first_node_in_group("achievement_system")
	if achievement_system:
		# Connect to achievement signals
		achievement_system.achievement_unlocked.connect(_on_achievement_unlocked)
		achievement_system.skin_unlocked.connect(_on_skin_unlocked)
	
	# Start hidden
	visible = false
	
	print("Achievement UI initialized")

func setup_ui():
	# Create main panel background
	main_panel = Panel.new()
	main_panel.anchors_preset = Control.PRESET_FULL_RECT
	
	# Create background style
	var style_box = StyleBoxFlat.new()
	style_box.bg_color = Color(0.1, 0.1, 0.2, 0.95)
	main_panel.add_theme_stylebox_override("panel", style_box)
	
	add_child(main_panel)
	
	# Create close button
	var close_button = Button.new()
	close_button.text = "✕"
	close_button.size = Vector2(40, 40)
	close_button.position = Vector2(get_viewport().size.x - 60, 20)
	close_button.pressed.connect(_on_close_pressed)
	add_child(close_button)
	
	# Create title
	var title = Label.new()
	title.text = "ACHIEVEMENTS & CUSTOMIZATION"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color.CYAN)
	title.position = Vector2(50, 30)
	add_child(title)
	
	# Create tab container
	tab_container = TabContainer.new()
	tab_container.position = Vector2(50, 80)
	tab_container.size = Vector2(get_viewport().size.x - 100, get_viewport().size.y - 150)
	add_child(tab_container)
	
	# Create achievements tab
	setup_achievements_tab()
	
	# Create skins tab
	setup_skins_tab()
	
	# Create statistics tab
	setup_stats_tab()

func setup_achievements_tab():
	# Create achievements tab
	achievements_tab = ScrollContainer.new()
	achievements_tab.name = "Achievements"
	tab_container.add_child(achievements_tab)
	
	var achievements_content = VBoxContainer.new()
	achievements_tab.add_child(achievements_content)
	
	# Completion summary
	completion_label = Label.new()
	completion_label.add_theme_font_size_override("font_size", 18)
	completion_label.add_theme_color_override("font_color", Color.YELLOW)
	achievements_content.add_child(completion_label)
	
	# Next milestone
	next_milestone_label = Label.new()
	next_milestone_label.add_theme_font_size_override("font_size", 14)
	next_milestone_label.add_theme_color_override("font_color", Color.LIGHT_BLUE)
	achievements_content.add_child(next_milestone_label)
	
	# Spacer
	var spacer = Control.new()
	spacer.custom_minimum_size.y = 20
	achievements_content.add_child(spacer)
	
	# Achievements list
	achievements_list = VBoxContainer.new()
	achievements_content.add_child(achievements_list)

func setup_skins_tab():
	# Create skins tab
	skins_tab = ScrollContainer.new()
	skins_tab.name = "Shark Skins"
	tab_container.add_child(skins_tab)
	
	var skins_content = VBoxContainer.new()
	skins_tab.add_child(skins_content)
	
	# Skin selection instruction
	var instruction = Label.new()
	instruction.text = "Select a shark skin to customize your appearance:"
	instruction.add_theme_font_size_override("font_size", 16)
	instruction.add_theme_color_override("font_color", Color.WHITE)
	skins_content.add_child(instruction)
	
	# Skin preview area
	var preview_container = HBoxContainer.new()
	skins_content.add_child(preview_container)
	
	# Skin grid
	skins_grid = GridContainer.new()
	skins_grid.columns = 3
	skins_grid.custom_minimum_size = Vector2(400, 300)
	preview_container.add_child(skins_grid)
	
	# Skin info panel
	var info_panel = VBoxContainer.new()
	info_panel.custom_minimum_size = Vector2(300, 300)
	preview_container.add_child(info_panel)
	
	skin_name_label = Label.new()
	skin_name_label.add_theme_font_size_override("font_size", 20)
	skin_name_label.add_theme_color_override("font_color", Color.CYAN)
	info_panel.add_child(skin_name_label)
	
	skin_description_label = Label.new()
	skin_description_label.add_theme_font_size_override("font_size", 14)
	skin_description_label.add_theme_color_override("font_color", Color.WHITE)
	skin_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_panel.add_child(skin_description_label)
	
	# Apply skin button
	var apply_button = Button.new()
	apply_button.text = "Apply Skin"
	apply_button.custom_minimum_size = Vector2(150, 40)
	apply_button.pressed.connect(_on_apply_skin_pressed)
	info_panel.add_child(apply_button)

func setup_stats_tab():
	# Create statistics tab
	stats_tab = VBoxContainer.new()
	stats_tab.name = "Statistics"
	tab_container.add_child(stats_tab)
	
	var stats_title = Label.new()
	stats_title.text = "Player Statistics"
	stats_title.add_theme_font_size_override("font_size", 20)
	stats_title.add_theme_color_override("font_color", Color.YELLOW)
	stats_tab.add_child(stats_title)
	
	stats_container = VBoxContainer.new()
	stats_tab.add_child(stats_container)

func show_achievements():
	# Display the achievements UI
	visible = true
	refresh_achievements_display()
	refresh_skins_display()
	refresh_stats_display()

func hide_achievements():
	# Hide the achievements UI
	visible = false

func refresh_achievements_display():
	# Update the achievements display with current progress
	if not achievement_system:
		return
	
	# Clear existing achievement items
	for child in achievements_list.get_children():
		child.queue_free()
	
	# Update completion percentage
	var completion = achievement_system.get_completion_percentage()
	completion_label.text = "Achievement Completion: " + str(int(completion)) + "%"
	
	# Update next milestone
	var next_milestone = achievement_system.get_next_milestone()
	if next_milestone.size() > 0:
		next_milestone_label.text = "Next Goal: " + next_milestone["name"] + " (" + str(int(next_milestone["progress"])) + "%)"
	else:
		next_milestone_label.text = "All achievements completed! 🎉"
	
	# Display each achievement
	var progress_data = achievement_system.get_achievement_progress()
	
	for achievement_id in progress_data:
		var achievement = progress_data[achievement_id]
		create_achievement_item(achievement_id, achievement)

func create_achievement_item(achievement_id: String, achievement: Dictionary):
	# Create a visual item for an achievement
	var item_container = HBoxContainer.new()
	item_container.custom_minimum_size.y = 60
	achievements_list.add_child(item_container)
	
	# Achievement icon
	var icon_label = Label.new()
	icon_label.text = achievement["icon"]
	icon_label.add_theme_font_size_override("font_size", 24)
	icon_label.custom_minimum_size = Vector2(40, 40)
	item_container.add_child(icon_label)
	
	# Achievement info
	var info_container = VBoxContainer.new()
	item_container.add_child(info_container)
	
	# Achievement name
	var name_label = Label.new()
	name_label.text = achievement["name"]
	name_label.add_theme_font_size_override("font_size", 16)
	if achievement["completed"]:
		name_label.add_theme_color_override("font_color", Color.GOLD)
	else:
		name_label.add_theme_color_override("font_color", Color.WHITE)
	info_container.add_child(name_label)
	
	# Achievement description and progress
	var desc_label = Label.new()
	if achievement["completed"]:
		desc_label.text = achievement["description"] + " ✓ COMPLETED"
		desc_label.add_theme_color_override("font_color", Color.LIGHT_GREEN)
	else:
		var progress_text = str(int(achievement["current_value"])) + "/" + str(int(achievement["requirement"]))
		desc_label.text = achievement["description"] + " (" + progress_text + ")"
		desc_label.add_theme_color_override("font_color", Color.LIGHT_GRAY)
	desc_label.add_theme_font_size_override("font_size", 12)
	info_container.add_child(desc_label)
	
	# Progress bar
	if not achievement["completed"]:
		var progress_bar = ProgressBar.new()
		progress_bar.min_value = 0
		progress_bar.max_value = 100
		progress_bar.value = achievement["progress_percent"]
		progress_bar.custom_minimum_size = Vector2(200, 10)
		info_container.add_child(progress_bar)

func refresh_skins_display():
	# Update the skins display with unlocked skins
	if not achievement_system:
		return
	
	# Clear existing skin items
	for child in skins_grid.get_children():
		child.queue_free()
	
	var unlocked_skins = achievement_system.get_unlocked_skins()
	var current_skin = achievement_system.get_current_skin()
	
	# Add skin selection buttons
	var all_skins = ["default_shark", "bronze_shark", "silver_shark", "gold_shark", 
					"veteran_shark", "deep_sea_shark", "warrior_shark", "legendary_shark",
					"hunter_shark", "pack_leader_shark", "swift_shark", "precision_shark",
					"enhanced_shark", "crystal_shark"]
	
	for skin_id in all_skins:
		var skin_data = achievement_system.get_skin_data(skin_id)
		create_skin_button(skin_id, skin_data, skin_id in unlocked_skins, skin_id == current_skin)

func create_skin_button(skin_id: String, skin_data: Dictionary, is_unlocked: bool, is_current: bool):
	# Create a button for skin selection
	var button = Button.new()
	button.custom_minimum_size = Vector2(120, 80)
	button.text = skin_data["name"]
	
	if not is_unlocked:
		button.text += "\n🔒 LOCKED"
		button.modulate = Color(0.5, 0.5, 0.5)
		button.disabled = true
	elif is_current:
		button.text += "\n✓ ACTIVE"
		button.modulate = Color(0.8, 1.0, 0.8)
	else:
		button.modulate = skin_data["color"]
	
	button.pressed.connect(_on_skin_selected.bind(skin_id))
	skins_grid.add_child(button)

func refresh_stats_display():
	# Update the statistics display
	if not achievement_system:
		return
	
	# Clear existing stats
	for child in stats_container.get_children():
		child.queue_free()
	
	var stats = achievement_system.get_player_statistics()
	
	# Display each statistic
	var stat_labels = {
		"games_played": "Games Played",
		"best_score": "Best Score",
		"total_score": "Total Score",
		"best_survival_time": "Best Survival Time",
		"total_survival_time": "Total Survival Time",
		"fish_collected": "Fish Collected",
		"obstacles_destroyed": "Obstacles Destroyed",
		"power_ups_used": "Power-ups Used",
		"max_combo_achieved": "Max Combo",
		"perfect_games": "Perfect Games"
	}
	
	for stat_key in stat_labels:
		if stat_key in stats:
			var stat_item = HBoxContainer.new()
			stats_container.add_child(stat_item)
			
			var label = Label.new()
			label.text = stat_labels[stat_key] + ":"
			label.custom_minimum_size.x = 200
			label.add_theme_color_override("font_color", Color.WHITE)
			stat_item.add_child(label)
			
			var value_label = Label.new()
			var value = stats[stat_key]
			if stat_key.ends_with("_time"):
				value_label.text = format_time(value)
			else:
				value_label.text = str(value)
			value_label.add_theme_color_override("font_color", Color.YELLOW)
			stat_item.add_child(value_label)

func format_time(seconds: float) -> String:
	# Format time for display
	var minutes = int(seconds) / 60
	var remaining_seconds = int(seconds) % 60
	return str(minutes) + "m " + str(remaining_seconds) + "s"

func _on_skin_selected(skin_id: String):
	# Handle skin selection
	selected_skin = skin_id
	var skin_data = achievement_system.get_skin_data(skin_id)
	
	# Update skin info display
	skin_name_label.text = skin_data["name"]
	skin_description_label.text = skin_data["description"]

func _on_apply_skin_pressed():
	# Apply the selected skin
	if selected_skin != "" and achievement_system:
		if achievement_system.set_active_skin(selected_skin):
			skin_changed.emit(selected_skin)
			refresh_skins_display()  # Refresh to show new active skin
			print("Applied skin: ", selected_skin)

func _on_close_pressed():
	# Close the achievements UI
	hide_achievements()
	ui_closed.emit()

func _on_achievement_unlocked(achievement_id: String, achievement_data: Dictionary):
	# Handle achievement unlock notification
	show_achievement_notification(achievement_data)

func _on_skin_unlocked(skin_id: String, skin_data: Dictionary):
	# Handle skin unlock notification
	show_skin_notification(skin_data)

func show_achievement_notification(achievement_data: Dictionary):
	# Show a notification for unlocked achievement
	print("🏆 Achievement Notification: ", achievement_data["name"])
	# Could create a popup notification here
	
	# Refresh display if UI is open
	if visible:
		refresh_achievements_display()

func show_skin_notification(skin_data: Dictionary):
	# Show a notification for unlocked skin
	print("🎨 Skin Notification: ", skin_data["name"])
	# Could create a popup notification here
	
	# Refresh display if UI is open
	if visible:
		refresh_skins_display()

func _unhandled_input(event):
	# Handle input for opening/closing achievements
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_A and Input.is_key_pressed(KEY_CTRL):
			if visible:
				hide_achievements()
			else:
				show_achievements()
