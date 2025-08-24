extends Control

# Custom HUD Score Display using Kenney Fish Pack HUD Numbers
# Replaces text-based score with stylized number sprites

# Preload HUD number textures
var hud_numbers = [
	preload("res://assets/hud_number_0.png"),
	preload("res://assets/hud_number_1.png"),
	preload("res://assets/hud_number_2.png"),
	preload("res://assets/hud_number_3.png"),
	preload("res://assets/hud_number_4.png"),
	preload("res://assets/hud_number_5.png"),
	preload("res://assets/hud_number_6.png"),
	preload("res://assets/hud_number_7.png"),
	preload("res://assets/hud_number_8.png"),
	preload("res://assets/hud_number_9.png")
]

var current_score: int = 0
var score_sprites: Array[Sprite2D] = []

# Combo display variables
var combo_label: Label
var combo_container: Control
var combo_tween: Tween

func _ready():
	# Set up combo display
	setup_combo_display()
	
	# Initialize with score 0
	update_score_display(0)

func update_score_display(new_score: int):
	current_score = new_score
	
	# Clear existing score sprites
	for sprite in score_sprites:
		sprite.queue_free()
	score_sprites.clear()
	
	# Convert score to string to get individual digits
	var score_string = str(current_score)
	
	# Create sprite for each digit
	for i in range(score_string.length()):
		var digit = int(score_string[i])
		var sprite = Sprite2D.new()
		sprite.texture = hud_numbers[digit]
		
		# Position sprites horizontally with spacing
		sprite.position = Vector2(i * 40, 0)  # 40 pixel spacing between digits
		sprite.scale = Vector2(0.8, 0.8)  # Slightly smaller for UI
		
		add_child(sprite)
		score_sprites.append(sprite)

func add_points(points: int):
	update_score_display(current_score + points)

func setup_combo_display():
	# Create combo display container
	combo_container = Control.new()
	combo_container.position = Vector2(20, 80)  # Position below score
	add_child(combo_container)
	
	# Create combo label
	combo_label = Label.new()
	combo_label.text = ""
	combo_label.add_theme_font_size_override("font_size", 20)  # Reduced from 32
	combo_label.add_theme_color_override("font_color", Color.GOLD)
	combo_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	combo_label.add_theme_constant_override("shadow_offset_x", 1)  # Reduced shadow
	combo_label.add_theme_constant_override("shadow_offset_y", 1)
	combo_container.add_child(combo_label)
	
	# Start hidden
	combo_container.modulate.a = 0.0

func update_combo_display(combo_count: int, multiplier: float):
	if combo_count <= 1:
		# Hide combo display for no combo or single fish
		if combo_tween:
			combo_tween.kill()
		combo_tween = create_tween()
		combo_tween.tween_property(combo_container, "modulate:a", 0.0, 0.3)
	else:
		# Show combo display
		combo_label.text = "COMBO x" + str(combo_count) + "\n" + str(multiplier) + "x Points!"
		
		# Animate combo appearance (reduced scale effect)
		if combo_tween:
			combo_tween.kill()
		combo_tween = create_tween()
		combo_tween.parallel().tween_property(combo_container, "modulate:a", 1.0, 0.2)
		combo_tween.parallel().tween_property(combo_container, "scale", Vector2(1.1, 1.1), 0.1)  # Reduced from 1.2
		combo_tween.tween_property(combo_container, "scale", Vector2(1.0, 1.0), 0.1)

# Boss Health Bar System
var boss_health_container: Control
var boss_health_bg: ColorRect
var boss_health_bar: ColorRect
var boss_name_label: Label

func show_boss_health_bar(boss_name: String, health: int, max_health: int):
	# Create boss health display if it doesn't exist
	if boss_health_container == null:
		setup_boss_health_display()
	
	# Update boss name and health
	boss_name_label.text = "🔥 " + boss_name + " 🔥"
	update_boss_health(health, max_health)
	
	# Show the health bar with animation
	var tween = create_tween()
	tween.tween_property(boss_health_container, "modulate:a", 1.0, 0.5)

func hide_boss_health_bar():
	if boss_health_container != null:
		var tween = create_tween()
		tween.tween_property(boss_health_container, "modulate:a", 0.0, 0.5)

func update_boss_health(health: int, max_health: int):
	if boss_health_bar == null:
		return
	
	var health_percentage = float(health) / float(max_health)
	boss_health_bar.size.x = boss_health_bg.size.x * health_percentage
	
	# Color based on health
	if health_percentage > 0.6:
		boss_health_bar.color = Color.GREEN
	elif health_percentage > 0.3:
		boss_health_bar.color = Color.YELLOW
	else:
		boss_health_bar.color = Color.RED

func setup_boss_health_display():
	# Create boss health container (positioned at top-center)
	boss_health_container = Control.new()
	boss_health_container.position = Vector2(get_viewport().size.x / 2 - 150, 20)
	boss_health_container.size = Vector2(300, 60)
	boss_health_container.modulate.a = 0.0  # Start hidden
	add_child(boss_health_container)
	
	# Boss name label
	boss_name_label = Label.new()
	boss_name_label.text = "🔥 BOSS 🔥"
	boss_name_label.position = Vector2(0, 0)
	boss_name_label.size = Vector2(300, 25)
	boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_label.add_theme_font_size_override("font_size", 18)
	boss_name_label.add_theme_color_override("font_color", Color.RED)
	boss_name_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	boss_name_label.add_theme_constant_override("shadow_offset_x", 1)
	boss_name_label.add_theme_constant_override("shadow_offset_y", 1)
	boss_health_container.add_child(boss_name_label)
	
	# Health bar background
	boss_health_bg = ColorRect.new()
	boss_health_bg.position = Vector2(0, 30)
	boss_health_bg.size = Vector2(300, 20)
	boss_health_bg.color = Color(0.2, 0.2, 0.2, 0.8)
	boss_health_container.add_child(boss_health_bg)
	
	# Health bar foreground
	boss_health_bar = ColorRect.new()
	boss_health_bar.position = Vector2(0, 30)
	boss_health_bar.size = Vector2(300, 20)
	boss_health_bar.color = Color.GREEN
	boss_health_container.add_child(boss_health_bar)

# Stage Display System
var stage_container: Control
var stage_name_label: Label
var stage_goal_label: Label

func update_stage_info(stage_info: Dictionary):
	# Create stage display if it doesn't exist
	if stage_container == null:
		setup_stage_display()
	
	# Update stage information
	stage_name_label.text = "🌊 " + stage_info.get("name", "Unknown Stage")
	stage_goal_label.text = "Goal: " + stage_info.get("goal", "Unknown Goal")

func setup_stage_display():
	# Create stage info container (positioned at top-left)
	stage_container = Control.new()
	stage_container.position = Vector2(20, 120)  # Below lives display
	stage_container.size = Vector2(300, 60)
	add_child(stage_container)
	
	# Stage name label
	stage_name_label = Label.new()
	stage_name_label.text = "🌊 Stage 1"
	stage_name_label.position = Vector2(0, 0)
	stage_name_label.size = Vector2(300, 25)
	stage_name_label.add_theme_font_size_override("font_size", 16)
	stage_name_label.add_theme_color_override("font_color", Color.CYAN)
	stage_name_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	stage_name_label.add_theme_constant_override("shadow_offset_x", 1)
	stage_name_label.add_theme_constant_override("shadow_offset_y", 1)
	stage_container.add_child(stage_name_label)
	
	# Stage goal label
	stage_goal_label = Label.new()
	stage_goal_label.text = "Goal: Collect 20 fish"
	stage_goal_label.position = Vector2(0, 25)
	stage_goal_label.size = Vector2(300, 20)
	stage_goal_label.add_theme_font_size_override("font_size", 14)
	stage_goal_label.add_theme_color_override("font_color", Color.YELLOW)
	stage_goal_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	stage_goal_label.add_theme_constant_override("shadow_offset_x", 1)
	stage_goal_label.add_theme_constant_override("shadow_offset_y", 1)
	stage_container.add_child(stage_goal_label)

func update_stage_progress_display(progress_text: String):
	if stage_goal_label:
		stage_goal_label.text = progress_text