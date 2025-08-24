extends Control

# Lives HUD - Shows remaining lives as shark icons

var life_icon_scene: PackedScene
var max_lives: int = 3
var current_lives: int = 3
var life_icons: Array[Sprite2D] = []

func _ready():
	# Connect to GameManager signals
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager:
		game_manager.lives_changed.connect(_on_lives_changed)
	
	# Create initial life display
	create_life_icons()

func create_life_icons():
	# Clear existing icons
	for icon in life_icons:
		if icon and is_instance_valid(icon):
			icon.queue_free()
	life_icons.clear()
	
	# Create new life icons using shark.png
	for i in range(max_lives):
		var life_icon = Sprite2D.new()
		life_icon.texture = load("res://assets/shark.png")
		life_icon.scale = Vector2(0.3, 0.3)  # Small icon size
		life_icon.position = Vector2(30 + (i * 40), 30)  # Space them out
		
		add_child(life_icon)
		life_icons.append(life_icon)
	
	# Update display for current lives
	update_lives_display()

func update_lives_display():
	# Show/hide life icons based on current lives
	for i in range(life_icons.size()):
		if i < current_lives:
			life_icons[i].modulate = Color.WHITE  # Full color for active lives
		else:
			life_icons[i].modulate = Color(0.3, 0.3, 0.3, 0.5)  # Dimmed for lost lives

func _on_lives_changed(new_lives: int):
	current_lives = new_lives
	update_lives_display()
	
	if new_lives <= 0:
		# Flash remaining icons red when game over
		for icon in life_icons:
			var tween = create_tween()
			tween.tween_property(icon, "modulate", Color.RED, 0.2)
			tween.tween_property(icon, "modulate", Color(0.3, 0.3, 0.3, 0.5), 0.2)