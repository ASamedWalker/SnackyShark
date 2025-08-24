extends Control

# Upgrade Shop UI - Displayed between game over and restart
# Allows players to spend points on permanent improvements

# UI References
@onready var points_label: Label
@onready var upgrade_container: VBoxContainer
@onready var close_button: Button
@onready var background: ColorRect

# Upgrade UI components
var upgrade_buttons: Dictionary = {}

signal shop_closed

func _ready():
	# Set up the shop UI
	setup_ui()
	
	# Connect to upgrade manager
	if UpgradeManager:
		UpgradeManager.upgrade_purchased.connect(_on_upgrade_purchased)
	
	# Update display
	refresh_shop()

func setup_ui():
	# Create main background
	background = ColorRect.new()
	background.color = Color(0, 0.2, 0.4, 0.9)  # Dark blue overlay
	background.anchors_preset = Control.PRESET_FULL_RECT
	add_child(background)
	
	# Main container
	var main_container = VBoxContainer.new()
	main_container.anchors_preset = Control.PRESET_CENTER
	main_container.position = Vector2(get_viewport().size.x / 2 - 200, get_viewport().size.y / 2 - 250)
	main_container.custom_minimum_size = Vector2(400, 500)
	add_child(main_container)
	
	# Title
	var title = Label.new()
	title.text = "UPGRADE SHOP"
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color.CYAN)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_container.add_child(title)
	
	# Points display
	points_label = Label.new()
	points_label.add_theme_font_size_override("font_size", 20)
	points_label.add_theme_color_override("font_color", Color.YELLOW)
	points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_container.add_child(points_label)
	
	# Spacer
	var spacer = Control.new()
	spacer.custom_minimum_size.y = 20
	main_container.add_child(spacer)
	
	# Scroll container for upgrades
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(380, 350)
	main_container.add_child(scroll)
	
	upgrade_container = VBoxContainer.new()
	upgrade_container.custom_minimum_size.x = 360
	scroll.add_child(upgrade_container)
	
	# Close button
	close_button = Button.new()
	close_button.text = "CONTINUE PLAYING"
	close_button.custom_minimum_size = Vector2(200, 40)
	close_button.add_theme_font_size_override("font_size", 18)
	main_container.add_child(close_button)
	
	close_button.pressed.connect(_on_close_button_pressed)

func create_upgrade_buttons():
	# Clear existing buttons
	for child in upgrade_container.get_children():
		child.queue_free()
	upgrade_buttons.clear()
	
	# Create button for each upgrade
	for upgrade_name in UpgradeManager.upgrade_definitions:
		var upgrade_def = UpgradeManager.upgrade_definitions[upgrade_name]
		var current_level = UpgradeManager.get_upgrade_level(upgrade_name)
		
		# Main upgrade container
		var upgrade_box = VBoxContainer.new()
		upgrade_box.add_theme_constant_override("separation", 5)
		upgrade_container.add_child(upgrade_box)
		
		# Upgrade header
		var header = HBoxContainer.new()
		upgrade_box.add_child(header)
		
		# Upgrade name and level
		var name_label = Label.new()
		name_label.text = upgrade_def["name"] + " (Level " + str(current_level) + "/" + str(upgrade_def["max_level"]) + ")"
		name_label.add_theme_font_size_override("font_size", 16)
		name_label.add_theme_color_override("font_color", Color.WHITE)
		header.add_child(name_label)
		
		# Description
		var desc_label = Label.new()
		desc_label.text = upgrade_def["description"]
		desc_label.add_theme_font_size_override("font_size", 12)
		desc_label.add_theme_color_override("font_color", Color.LIGHT_GRAY)
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		upgrade_box.add_child(desc_label)
		
		# Current effect display
		var effect_label = Label.new()
		effect_label.text = get_effect_description(upgrade_name, current_level)
		effect_label.add_theme_font_size_override("font_size", 12)
		effect_label.add_theme_color_override("font_color", Color.CYAN)
		upgrade_box.add_child(effect_label)
		
		# Purchase button
		var buy_button = Button.new()
		buy_button.custom_minimum_size = Vector2(150, 30)
		
		if current_level >= upgrade_def["max_level"]:
			buy_button.text = "MAX LEVEL"
			buy_button.disabled = true
		else:
			var cost = UpgradeManager.get_upgrade_cost(upgrade_name, current_level)
			buy_button.text = "UPGRADE - " + str(cost) + " pts"
			buy_button.disabled = not UpgradeManager.can_afford_upgrade(upgrade_name)
		
		# Color coding for affordability
		if buy_button.disabled:
			buy_button.add_theme_color_override("font_color", Color.GRAY)
		else:
			buy_button.add_theme_color_override("font_color", Color.GREEN)
		
		upgrade_box.add_child(buy_button)
		
		# Connect button signal
		buy_button.pressed.connect(_on_upgrade_button_pressed.bind(upgrade_name))
		upgrade_buttons[upgrade_name] = buy_button
		
		# Separator
		var separator = HSeparator.new()
		separator.add_theme_constant_override("separation", 10)
		upgrade_container.add_child(separator)

func get_effect_description(upgrade_name: String, level: int) -> String:
	match upgrade_name:
		"shark_speed":
			var multiplier = UpgradeManager.get_upgrade_effect(upgrade_name)
			return "Current: " + str(int((multiplier - 1.0) * 100)) + "% faster movement"
		"magnet_range":
			var range_val = UpgradeManager.get_upgrade_effect(upgrade_name)
			if range_val == 0:
				return "Current: No magnet effect"
			else:
				return "Current: " + str(int(range_val)) + "px attraction range"
		"frenzy_duration":
			var duration = UpgradeManager.get_upgrade_effect(upgrade_name)
			return "Current: " + str(duration) + " seconds frenzy time"
		"extra_life":
			var lives = int(UpgradeManager.get_upgrade_effect(upgrade_name))
			return "Current: Start with " + str(lives) + " lives"
		"score_multiplier":
			var multiplier = UpgradeManager.get_upgrade_effect(upgrade_name)
			return "Current: " + str(int((multiplier - 1.0) * 100)) + "% bonus points"
		"combo_keeper":
			var timeout = UpgradeManager.get_upgrade_effect(upgrade_name)
			return "Current: " + str(timeout) + "s combo timeout"
		_:
			return "Current effect unknown"

func refresh_shop():
	# Update points display
	if points_label:
		var points = UpgradeManager.get_current_points()
		points_label.text = "Available Points: " + str(points)
	
	# Create/update upgrade buttons
	create_upgrade_buttons()

func _on_upgrade_button_pressed(upgrade_name: String):
	# Attempt to purchase upgrade
	if UpgradeManager.purchase_upgrade(upgrade_name):
		# Play purchase sound effect
		play_purchase_sound()
		
		# Refresh the shop display
		refresh_shop()
	else:
		# Play error sound
		play_error_sound()

func _on_upgrade_purchased(upgrade_name: String, new_level: int):
	print("Upgrade purchased: ", upgrade_name, " -> Level ", new_level)

func _on_close_button_pressed():
	shop_closed.emit()

func play_purchase_sound():
	# Play a satisfying purchase sound
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_node("SoundManager"):
		game_node.get_node("SoundManager").play_goal()

func play_error_sound():
	# Play error sound for failed purchases
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_node("SoundManager"):
		game_node.get_node("SoundManager").play_shark_hit()

func show_shop():
	visible = true
	refresh_shop()

func hide_shop():
	visible = false