extends Control

# Game Over Screen - Shows when player runs out of lives

var game_over_label: Label
var restart_label: Label
var score_label: Label

func _ready():
	# Make sure this screen is initially hidden and doesn't block input
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Add to group for easy finding
	add_to_group("game_over_screen")
	
	# Create UI elements
	create_game_over_ui()
	
	# Connect to GameManager after a frame delay to ensure it's ready
	call_deferred("connect_to_game_manager")
	print("GameOverScreen: Initialized and ready")

func connect_to_game_manager():
	# Connect to GameManager signals with delay
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager:
		print("GameOverScreen: Found GameManager, connecting signal")
		game_manager.game_over.connect(_on_game_over)
	else:
		print("GameOverScreen: ERROR - GameManager not found even after delay!")

func create_game_over_ui():
	# Set this control to fill the screen
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Create background overlay
	var background = ColorRect.new()
	background.color = Color(0, 0, 0, 0.8)  # Dark overlay
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	
	# Create centered container for proper alignment
	var center_container = CenterContainer.new()
	center_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center_container)
	
	# Create main content panel with margin
	var content_panel = MarginContainer.new()
	content_panel.add_theme_constant_override("margin_left", 50)
	content_panel.add_theme_constant_override("margin_right", 50)
	content_panel.add_theme_constant_override("margin_top", 50)
	content_panel.add_theme_constant_override("margin_bottom", 50)
	center_container.add_child(content_panel)
	
	# Create main layout container
	var main_container = VBoxContainer.new()
	main_container.add_theme_constant_override("separation", 25)
	main_container.alignment = BoxContainer.ALIGNMENT_CENTER
	content_panel.add_child(main_container)
	
	# Create title section with proper structure
	var title_section = VBoxContainer.new()
	title_section.add_theme_constant_override("separation", 10)
	title_section.alignment = BoxContainer.ALIGNMENT_CENTER
	main_container.add_child(title_section)
	
	# GAME OVER text container
	var game_over_container = Control.new()
	game_over_container.custom_minimum_size = Vector2(350, 70)
	title_section.add_child(game_over_container)
	
	# Create multiple layered labels for artistic 3D effect
	var colors = [
		Color(0.0, 0.0, 0.0, 0.9),        # Deep black shadow
		Color(0.2, 0.0, 0.4, 0.8),        # Dark purple shadow
		Color(0.6, 0.0, 0.2, 0.9),        # Dark red layer
		Color(0.9, 0.2, 0.1, 0.95),       # Orange-red layer
		Color(1.0, 0.4, 0.0, 1.0),        # Bright orange layer
		Color(1.0, 0.8, 0.2, 1.0)         # Golden front layer
	]
	
	var offsets = [
		Vector2(6, 6),    # Deep shadow
		Vector2(5, 5),    # Purple shadow
		Vector2(3, 3),    # Dark red
		Vector2(2, 2),    # Orange-red
		Vector2(1, 1),    # Bright orange
		Vector2(0, 0)     # Golden front
	]
	
	# Create the layered artistic effect
	for i in range(colors.size()):
		var layer_label = Label.new()
		layer_label.text = "GAME OVER"
		layer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		layer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		layer_label.add_theme_font_size_override("font_size", 48)  # Optimized size for better fit
		layer_label.add_theme_color_override("font_color", colors[i])
		layer_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		layer_label.position = offsets[i]
		
		# Add progressive styling effects
		if i == colors.size() - 1:  # Front golden layer
			layer_label.add_theme_color_override("font_outline_color", Color(1.0, 0.0, 0.0, 1.0))
			layer_label.add_theme_constant_override("outline_size", 4)
		elif i == colors.size() - 2:  # Bright orange layer  
			layer_label.add_theme_color_override("font_outline_color", Color(0.8, 0.0, 0.0, 0.8))
			layer_label.add_theme_constant_override("outline_size", 2)
		
		game_over_container.add_child(layer_label)
	
	# Store reference to the front label for animation
	game_over_label = game_over_container.get_child(colors.size() - 1)
	
	# Final Score - add to title section for better grouping
	score_label = Label.new()
	score_label.text = "Final Score: 0"
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 32)
	score_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.2, 1.0))
	score_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	score_label.add_theme_constant_override("shadow_offset_x", 3)
	score_label.add_theme_constant_override("shadow_offset_y", 3)
	score_label.add_theme_color_override("font_outline_color", Color(0.8, 0.4, 0.0, 1.0))
	score_label.add_theme_constant_override("outline_size", 2)
	title_section.add_child(score_label)
	
	# Add some space before buttons
	var spacer = Control.new()
	spacer.custom_minimum_size.y = 20
	main_container.add_child(spacer)
	
	# Button container
	var button_container = HBoxContainer.new()
	button_container.alignment = BoxContainer.ALIGNMENT_CENTER
	button_container.add_theme_constant_override("separation", 30)
	main_container.add_child(button_container)
	
	# Play Again Button
	var play_again_btn = Button.new()
	play_again_btn.text = "PLAY AGAIN"
	play_again_btn.custom_minimum_size = Vector2(120, 40)
	style_game_button(play_again_btn, Color(0.2, 0.8, 0.2, 1.0))  # Green
	play_again_btn.pressed.connect(_on_play_again_pressed)
	button_container.add_child(play_again_btn)
	
	# Exit Button
	var exit_btn = Button.new()
	exit_btn.text = "EXIT"
	exit_btn.custom_minimum_size = Vector2(120, 40)
	style_game_button(exit_btn, Color(0.8, 0.2, 0.2, 1.0))  # Red
	exit_btn.pressed.connect(_on_exit_pressed)
	button_container.add_child(exit_btn)
	
	# Bottom message
	var message_container = CenterContainer.new()
	message_container.custom_minimum_size.y = 40
	main_container.add_child(message_container)
	
	restart_label = Label.new()
	restart_label.text = "Choose your next move, brave shark!"
	restart_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	restart_label.add_theme_font_size_override("font_size", 16)
	restart_label.add_theme_color_override("font_color", Color(0.9, 1.0, 1.0, 1.0))
	restart_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	restart_label.add_theme_constant_override("shadow_offset_x", 2)
	restart_label.add_theme_constant_override("shadow_offset_y", 2)
	message_container.add_child(restart_label)

func style_game_button(button: Button, base_color: Color):
	# Create stylized button appearance
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = base_color
	normal_style.border_width_left = 3
	normal_style.border_width_right = 3
	normal_style.border_width_top = 3
	normal_style.border_width_bottom = 3
	normal_style.border_color = Color.WHITE
	normal_style.corner_radius_top_left = 8
	normal_style.corner_radius_top_right = 8
	normal_style.corner_radius_bottom_left = 8
	normal_style.corner_radius_bottom_right = 8
	button.add_theme_stylebox_override("normal", normal_style)
	
	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = base_color * 1.2  # Brighter on hover
	hover_style.border_width_left = 3
	hover_style.border_width_right = 3
	hover_style.border_width_top = 3
	hover_style.border_width_bottom = 3
	hover_style.border_color = Color.YELLOW
	hover_style.corner_radius_top_left = 8
	hover_style.corner_radius_top_right = 8
	hover_style.corner_radius_bottom_left = 8
	hover_style.corner_radius_bottom_right = 8
	button.add_theme_stylebox_override("hover", hover_style)
	
	var pressed_style = StyleBoxFlat.new()
	pressed_style.bg_color = base_color * 0.8  # Darker when pressed
	pressed_style.border_width_left = 3
	pressed_style.border_width_right = 3
	pressed_style.border_width_top = 3
	pressed_style.border_width_bottom = 3
	pressed_style.border_color = Color.CYAN
	pressed_style.corner_radius_top_left = 8
	pressed_style.corner_radius_top_right = 8
	pressed_style.corner_radius_bottom_left = 8
	pressed_style.corner_radius_bottom_right = 8
	button.add_theme_stylebox_override("pressed", pressed_style)
	
	# Button text styling
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.YELLOW)
	button.add_theme_color_override("font_pressed_color", Color.CYAN)

func _on_game_over():
	# Show the game over screen
	print("GameOverScreen: _on_game_over() called!")
	visible = true
	
	# Make sure this screen consumes all input to prevent clicks going through
	mouse_filter = Control.MOUSE_FILTER_STOP
	
	# Create a dramatic white flash effect
	var flash = ColorRect.new()
	flash.color = Color(1.0, 1.0, 1.0, 0.8)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(flash)
	move_child(flash, 0)  # Put it behind everything
	
	# Animate the flash
	var flash_tween = create_tween()
	flash_tween.tween_property(flash, "modulate:a", 0.0, 0.3)
	flash_tween.tween_callback(flash.queue_free)
	
	# Get final score from game
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and "score" in game_node:
		score_label.text = "Final Score: " + str(game_node.score)
		print("GameOverScreen: Final score: ", game_node.score)
	else:
		score_label.text = "Final Score: 0"
	
	# Get the game over container for animation
	if game_over_label:
		var game_over_container = game_over_label.get_parent()
		if game_over_container:
			# Start with the container scaled down and invisible
			game_over_container.scale = Vector2(0.1, 0.1)
			game_over_container.modulate.a = 0.0
			
			# Create dramatic entrance animation
			var entrance_tween = create_tween()
			entrance_tween.set_parallel(true)
			entrance_tween.tween_property(game_over_container, "scale", Vector2(1.2, 1.2), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
			entrance_tween.tween_property(game_over_container, "modulate:a", 1.0, 0.3)
			entrance_tween.chain().tween_property(game_over_container, "scale", Vector2(1.0, 1.0), 0.2).set_ease(Tween.EASE_IN_OUT)
			
			# After entrance, start the continuous animation
			entrance_tween.chain().tween_callback(start_continuous_animation)
	
	# Also animate the score label entrance
	if score_label:
		score_label.modulate.a = 0.0
		var score_tween = create_tween()
		score_tween.tween_interval(0.3)  # Wait for game over text
		score_tween.tween_property(score_label, "modulate:a", 1.0, 0.4)
	
	print("GameOverScreen: Game over screen should now be visible")

func start_continuous_animation():
	# Create pulsing and slight rotation animation for GAME OVER text
	if game_over_label:
		var game_over_container = game_over_label.get_parent()
		if game_over_container:
			var tween = create_tween()
			tween.set_loops()
			
			# Pulsing scale
			tween.tween_property(game_over_container, "scale", Vector2(1.05, 1.05), 1.0).set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(game_over_container, "scale", Vector2(0.95, 0.95), 1.0).set_ease(Tween.EASE_IN_OUT)
		
		# Color modulation for the front label
		var color_tween = create_tween()
		color_tween.set_loops()
		color_tween.tween_property(game_over_label, "modulate", Color(1.2, 0.5, 0.5, 1.0), 0.8)
		color_tween.tween_property(game_over_label, "modulate", Color(1.0, 0.2, 0.2, 1.0), 0.8)

func _on_play_again_pressed():
	print("GameOverScreen: Play Again pressed")
	# Restart the game
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager:
		game_manager.restart_game()
	else:
		# Fallback - reload scene directly
		get_tree().call_deferred("reload_current_scene")

func _on_exit_pressed():
	print("GameOverScreen: Exit pressed")
	# Quit the game
	get_tree().quit()
