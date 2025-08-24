extends Control

# Pause Menu - Essential quality-of-life feature for mid-game pausing

# UI References
@onready var pause_overlay: ColorRect
@onready var main_container: VBoxContainer
@onready var resume_button: Button
@onready var restart_button: Button
@onready var settings_button: Button
@onready var quit_button: Button

# Settings UI
@onready var settings_panel: Control
@onready var master_volume_slider: HSlider
@onready var sfx_volume_slider: HSlider
@onready var music_volume_slider: HSlider

# Audio buses
var master_bus_index: int
var sfx_bus_index: int  
var music_bus_index: int

# Game state
var is_paused: bool = false

signal resume_requested
signal restart_requested
signal quit_requested

func _ready():
	# Set up the pause menu UI
	setup_ui()
	
	# Get audio bus indices
	master_bus_index = AudioServer.get_bus_index("Master")
	sfx_bus_index = AudioServer.get_bus_index("SFX") if AudioServer.get_bus_index("SFX") != -1 else master_bus_index
	music_bus_index = AudioServer.get_bus_index("Music") if AudioServer.get_bus_index("Music") != -1 else master_bus_index
	
	# Load saved settings
	load_audio_settings()
	
	# Start hidden
	visible = false

func setup_ui():
	# Main overlay background
	pause_overlay = ColorRect.new()
	pause_overlay.color = Color(0, 0, 0, 0.8)  # Semi-transparent black
	pause_overlay.anchors_preset = Control.PRESET_FULL_RECT
	add_child(pause_overlay)
	
	# Main container
	main_container = VBoxContainer.new()
	main_container.anchors_preset = Control.PRESET_CENTER
	main_container.position = Vector2(get_viewport().size.x / 2 - 150, get_viewport().size.y / 2 - 200)
	main_container.custom_minimum_size = Vector2(300, 400)
	add_child(main_container)
	
	# Title
	var title = Label.new()
	title.text = "GAME PAUSED"
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color.CYAN)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_container.add_child(title)
	
	# Spacer
	var spacer = Control.new()
	spacer.custom_minimum_size.y = 30
	main_container.add_child(spacer)
	
	# Resume button
	resume_button = create_menu_button("RESUME")
	resume_button.pressed.connect(_on_resume_pressed)
	main_container.add_child(resume_button)
	
	# Settings button
	settings_button = create_menu_button("SETTINGS")
	settings_button.pressed.connect(_on_settings_pressed)
	main_container.add_child(settings_button)
	
	# Restart button
	restart_button = create_menu_button("RESTART")
	restart_button.pressed.connect(_on_restart_pressed)
	main_container.add_child(restart_button)
	
	# Quit button
	quit_button = create_menu_button("QUIT TO MENU")
	quit_button.pressed.connect(_on_quit_pressed)
	main_container.add_child(quit_button)
	
	# Create settings panel
	setup_settings_panel()

func create_menu_button(text: String) -> Button:
	var button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(250, 50)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color.WHITE)
	return button

func setup_settings_panel():
	# Settings panel (hidden by default)
	settings_panel = Control.new()
	settings_panel.anchors_preset = Control.PRESET_FULL_RECT
	settings_panel.visible = false
	add_child(settings_panel)
	
	# Settings background
	var settings_bg = ColorRect.new()
	settings_bg.color = Color(0.1, 0.1, 0.2, 0.95)
	settings_bg.anchors_preset = Control.PRESET_FULL_RECT
	settings_panel.add_child(settings_bg)
	
	# Settings container
	var settings_container = VBoxContainer.new()
	settings_container.anchors_preset = Control.PRESET_CENTER
	settings_container.position = Vector2(get_viewport().size.x / 2 - 200, get_viewport().size.y / 2 - 150)
	settings_container.custom_minimum_size = Vector2(400, 300)
	settings_panel.add_child(settings_container)
	
	# Settings title
	var settings_title = Label.new()
	settings_title.text = "SETTINGS"
	settings_title.add_theme_font_size_override("font_size", 30)
	settings_title.add_theme_color_override("font_color", Color.YELLOW)
	settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_container.add_child(settings_title)
	
	# Volume controls
	create_volume_controls(settings_container)
	
	# Back button
	var back_button = create_menu_button("BACK")
	back_button.pressed.connect(_on_settings_back_pressed)
	settings_container.add_child(back_button)

func create_volume_controls(parent: Control):
	# Master Volume
	var master_label = Label.new()
	master_label.text = "Master Volume"
	master_label.add_theme_font_size_override("font_size", 16)
	master_label.add_theme_color_override("font_color", Color.WHITE)
	parent.add_child(master_label)
	
	master_volume_slider = HSlider.new()
	master_volume_slider.min_value = 0.0
	master_volume_slider.max_value = 1.0
	master_volume_slider.step = 0.1
	master_volume_slider.value = 0.8
	master_volume_slider.custom_minimum_size = Vector2(300, 30)
	master_volume_slider.value_changed.connect(_on_master_volume_changed)
	parent.add_child(master_volume_slider)
	
	# SFX Volume
	var sfx_label = Label.new()
	sfx_label.text = "Sound Effects Volume"
	sfx_label.add_theme_font_size_override("font_size", 16)
	sfx_label.add_theme_color_override("font_color", Color.WHITE)
	parent.add_child(sfx_label)
	
	sfx_volume_slider = HSlider.new()
	sfx_volume_slider.min_value = 0.0
	sfx_volume_slider.max_value = 1.0
	sfx_volume_slider.step = 0.1
	sfx_volume_slider.value = 0.8
	sfx_volume_slider.custom_minimum_size = Vector2(300, 30)
	sfx_volume_slider.value_changed.connect(_on_sfx_volume_changed)
	parent.add_child(sfx_volume_slider)
	
	# Music Volume
	var music_label = Label.new()
	music_label.text = "Music Volume"
	music_label.add_theme_font_size_override("font_size", 16)
	music_label.add_theme_color_override("font_color", Color.WHITE)
	parent.add_child(music_label)
	
	music_volume_slider = HSlider.new()
	music_volume_slider.min_value = 0.0
	music_volume_slider.max_value = 1.0
	music_volume_slider.step = 0.1
	music_volume_slider.value = 0.6
	music_volume_slider.custom_minimum_size = Vector2(300, 30)
	music_volume_slider.value_changed.connect(_on_music_volume_changed)
	parent.add_child(music_volume_slider)

func show_pause_menu():
	if not is_paused:
		is_paused = true
		visible = true
		get_tree().paused = true
		settings_panel.visible = false  # Make sure we show main menu first
		print("Game paused")

func hide_pause_menu():
	if is_paused:
		is_paused = false
		visible = false
		get_tree().paused = false
		print("Game resumed")

func _on_resume_pressed():
	hide_pause_menu()
	resume_requested.emit()

func _on_settings_pressed():
	main_container.visible = false
	settings_panel.visible = true

func _on_settings_back_pressed():
	main_container.visible = true
	settings_panel.visible = false
	save_audio_settings()

func _on_restart_pressed():
	hide_pause_menu()
	restart_requested.emit()

func _on_quit_pressed():
	hide_pause_menu()
	quit_requested.emit()

# Audio settings
func _on_master_volume_changed(value: float):
	var db_value = linear_to_db(value)
	AudioServer.set_bus_volume_db(master_bus_index, db_value)
	if value == 0:
		AudioServer.set_bus_mute(master_bus_index, true)
	else:
		AudioServer.set_bus_mute(master_bus_index, false)

func _on_sfx_volume_changed(value: float):
	var db_value = linear_to_db(value)
	AudioServer.set_bus_volume_db(sfx_bus_index, db_value)
	if value == 0:
		AudioServer.set_bus_mute(sfx_bus_index, true)
	else:
		AudioServer.set_bus_mute(sfx_bus_index, false)

func _on_music_volume_changed(value: float):
	var db_value = linear_to_db(value)
	AudioServer.set_bus_volume_db(music_bus_index, db_value)
	if value == 0:
		AudioServer.set_bus_mute(music_bus_index, true)
	else:
		AudioServer.set_bus_mute(music_bus_index, false)

func save_audio_settings():
	# Save audio settings to file
	var settings = {
		"master_volume": master_volume_slider.value,
		"sfx_volume": sfx_volume_slider.value,
		"music_volume": music_volume_slider.value
	}
	
	var file = FileAccess.open("user://audio_settings.dat", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(settings))
		file.close()
		print("Audio settings saved")

func load_audio_settings():
	if FileAccess.file_exists("user://audio_settings.dat"):
		var file = FileAccess.open("user://audio_settings.dat", FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			var parse_result = json.parse(json_string)
			
			if parse_result == OK:
				var settings = json.get_data()
				
				# Apply loaded settings
				if master_volume_slider:
					master_volume_slider.value = settings.get("master_volume", 0.8)
					_on_master_volume_changed(master_volume_slider.value)
				
				if sfx_volume_slider:
					sfx_volume_slider.value = settings.get("sfx_volume", 0.8)
					_on_sfx_volume_changed(sfx_volume_slider.value)
				
				if music_volume_slider:
					music_volume_slider.value = settings.get("music_volume", 0.6)
					_on_music_volume_changed(music_volume_slider.value)
				
				print("Audio settings loaded")

func _unhandled_input(event):
	# Handle pause/unpause with ESC key
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			if not is_paused:
				show_pause_menu()
			else:
				if settings_panel.visible:
					_on_settings_back_pressed()
				else:
					hide_pause_menu()