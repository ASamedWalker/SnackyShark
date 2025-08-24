extends ParallaxBackground

# Parallax Background System - Creates depth with multiple scrolling ocean layers
# Each layer moves at different speeds to create depth illusion

# Layer configuration
var layers_config = [
	{
		"name": "deep_ocean",
		"speed_multiplier": 0.1,
		"color": Color(0.1, 0.3, 0.6, 0.8),
		"pattern": "gradient",
		"height_offset": 0
	},
	{
		"name": "far_seaweed",
		"speed_multiplier": 0.3,
		"color": Color(0.2, 0.5, 0.3, 0.6),
		"pattern": "seaweed",
		"height_offset": 100
	},
	{
		"name": "mid_rocks",
		"speed_multiplier": 0.5,
		"color": Color(0.4, 0.3, 0.2, 0.7),
		"pattern": "rocks",
		"height_offset": 200
	},
	{
		"name": "near_coral",
		"speed_multiplier": 0.7,
		"color": Color(0.8, 0.4, 0.6, 0.5),
		"pattern": "coral",
		"height_offset": 150
	},
	{
		"name": "floating_particles",
		"speed_multiplier": 0.9,
		"color": Color(1.0, 1.0, 0.8, 0.3),
		"pattern": "particles",
		"height_offset": 50
	}
]

# Base scroll speed (affected by difficulty)
var base_scroll_speed: float = 100.0
var current_scroll_speed: float = 100.0

# Layer nodes
var parallax_layers: Array[ParallaxLayer] = []

func _ready():
	# Set up parallax background
	setup_parallax_layers()
	print("Parallax background system initialized with ", layers_config.size(), " layers")

func _process(delta):
	# Update scroll speed based on game difficulty
	update_scroll_speed()
	
	# Update parallax scrolling
	scroll_offset.x += current_scroll_speed * delta

func setup_parallax_layers():
	# Create each parallax layer
	for i in range(layers_config.size()):
		var layer_config = layers_config[i]
		var parallax_layer = create_parallax_layer(layer_config, i)
		parallax_layers.append(parallax_layer)
		add_child(parallax_layer)

func create_parallax_layer(config: Dictionary, layer_index: int) -> ParallaxLayer:
	# Create a parallax layer with specific configuration
	var parallax_layer = ParallaxLayer.new()
	parallax_layer.name = config["name"]
	
	# Set motion scale (how fast this layer moves relative to camera)
	parallax_layer.motion_scale = Vector2(config["speed_multiplier"], 1.0)
	parallax_layer.motion_mirroring = Vector2(1920, 0)  # Repeat horizontally
	
	# Create visual content for this layer
	create_layer_content(parallax_layer, config, layer_index)
	
	return parallax_layer

func create_layer_content(layer: ParallaxLayer, config: Dictionary, layer_index: int):
	# Create visual content based on layer type
	match config["pattern"]:
		"gradient":
			create_gradient_layer(layer, config)
		"seaweed":
			create_seaweed_layer(layer, config)
		"rocks":
			create_rocks_layer(layer, config)
		"coral":
			create_coral_layer(layer, config)
		"particles":
			create_particles_layer(layer, config)

func create_gradient_layer(layer: ParallaxLayer, config: Dictionary):
	# Deep ocean gradient background
	var gradient_rect = ColorRect.new()
	gradient_rect.size = Vector2(1920, 854)
	gradient_rect.color = config["color"]
	
	# Create gradient effect
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(0.05, 0.2, 0.4, 1.0))  # Deep blue at top
	gradient.add_point(1.0, Color(0.02, 0.1, 0.2, 1.0))  # Darker at bottom
	
	# Apply gradient using a simple shader simulation with multiple rects
	for i in range(10):
		var strip = ColorRect.new()
		strip.size = Vector2(1920, 85.4)
		strip.position.y = i * 85.4
		var color_point = gradient.sample(i / 9.0)
		strip.color = color_point
		layer.add_child(strip)

func create_seaweed_layer(layer: ParallaxLayer, config: Dictionary):
	# Create procedural seaweed shapes
	var seaweed_container = Node2D.new()
	layer.add_child(seaweed_container)
	
	# Generate seaweed at regular intervals
	for x in range(0, 1920, 200):
		if randf() > 0.3:  # 70% chance to spawn seaweed
			var seaweed = create_seaweed_plant(config["color"])
			seaweed.position = Vector2(x + randf_range(-50, 50), 600 + config["height_offset"])
			seaweed_container.add_child(seaweed)

func create_seaweed_plant(color: Color) -> Node2D:
	# Create a single seaweed plant
	var plant = Node2D.new()
	
	# Create swaying seaweed segments
	var segments = randi_range(3, 6)
	var segment_height = 40.0
	
	for i in range(segments):
		var segment = ColorRect.new()
		segment.size = Vector2(12, segment_height)
		segment.position = Vector2(-6, -i * segment_height)
		segment.color = color
		
		# Add slight rotation for natural look
		segment.rotation = sin(i * 0.5) * 0.2
		
		plant.add_child(segment)
		
		# Add swaying animation
		var tween = create_tween()
		tween.set_loops()
		var sway_amount = 0.3 + i * 0.1
		tween.tween_property(segment, "rotation", sway_amount, 2.0 + randf())
		tween.tween_property(segment, "rotation", -sway_amount, 2.0 + randf())
	
	return plant

func create_rocks_layer(layer: ParallaxLayer, config: Dictionary):
	# Create rocky formations
	var rocks_container = Node2D.new()
	layer.add_child(rocks_container)
	
	# Generate rock formations
	for x in range(0, 1920, 150):
		if randf() > 0.4:  # 60% chance to spawn rocks
			var rock_formation = create_rock_formation(config["color"])
			rock_formation.position = Vector2(x + randf_range(-30, 30), 700 + config["height_offset"])
			rocks_container.add_child(rock_formation)

func create_rock_formation(color: Color) -> Node2D:
	# Create a rock formation
	var formation = Node2D.new()
	
	# Create multiple rock shapes
	var rock_count = randi_range(2, 4)
	for i in range(rock_count):
		var rock = ColorRect.new()
		var size = randf_range(20, 60)
		rock.size = Vector2(size, size * randf_range(0.6, 1.4))
		rock.position = Vector2(i * size * 0.7, randf_range(-20, 20))
		rock.color = color
		formation.add_child(rock)
	
	return formation

func create_coral_layer(layer: ParallaxLayer, config: Dictionary):
	# Create colorful coral formations
	var coral_container = Node2D.new()
	layer.add_child(coral_container)
	
	# Generate coral at intervals
	for x in range(0, 1920, 180):
		if randf() > 0.5:  # 50% chance to spawn coral
			var coral = create_coral_structure(config["color"])
			coral.position = Vector2(x + randf_range(-40, 40), 650 + config["height_offset"])
			coral_container.add_child(coral)

func create_coral_structure(base_color: Color) -> Node2D:
	# Create branching coral structure
	var coral = Node2D.new()
	
	# Create main stem
	var stem = ColorRect.new()
	stem.size = Vector2(8, 80)
	stem.position = Vector2(-4, -80)
	stem.color = base_color
	coral.add_child(stem)
	
	# Create branches
	var branch_count = randi_range(3, 5)
	for i in range(branch_count):
		var branch = ColorRect.new()
		branch.size = Vector2(6, 40)
		branch.position = Vector2(randf_range(-20, 20), -randf_range(20, 60))
		branch.rotation = randf_range(-0.5, 0.5)
		
		# Vary coral colors
		var color_variation = randf_range(0.8, 1.2)
		branch.color = Color(
			base_color.r * color_variation,
			base_color.g * color_variation,
			base_color.b * color_variation,
			base_color.a
		)
		
		coral.add_child(branch)
	
	return coral

func create_particles_layer(layer: ParallaxLayer, config: Dictionary):
	# Create floating debris and particles
	var particles_container = Node2D.new()
	layer.add_child(particles_container)
	
	# Create floating particles
	for i in range(50):
		var particle = create_floating_particle(config["color"])
		particle.position = Vector2(randf() * 1920, randf() * 854)
		particles_container.add_child(particle)

func create_floating_particle(color: Color) -> ColorRect:
	# Create small floating particles
	var particle = ColorRect.new()
	var size = randf_range(2, 8)
	particle.size = Vector2(size, size)
	particle.color = color
	
	# Add floating animation
	var tween = create_tween()
	tween.set_loops()
	var float_distance = randf_range(20, 50)
	var float_time = randf_range(3, 6)
	tween.tween_property(particle, "position:y", particle.position.y - float_distance, float_time)
	tween.tween_property(particle, "position:y", particle.position.y + float_distance, float_time)
	
	return particle

func update_scroll_speed():
	# Get difficulty multiplier from game
	var difficulty_multiplier = 1.0
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_method("get_difficulty_multiplier"):
		difficulty_multiplier = game_node.get_difficulty_multiplier()
	
	# Update scroll speed based on difficulty (capped for visual comfort)
	current_scroll_speed = base_scroll_speed * min(difficulty_multiplier, 2.0)

func set_scroll_speed(speed: float):
	# Allow external control of scroll speed
	base_scroll_speed = speed

func get_current_layer_count() -> int:
	return parallax_layers.size()

func set_layer_visibility(layer_name: String, visible: bool):
	# Toggle visibility of specific layers (for performance or aesthetic reasons)
	for layer in parallax_layers:
		if layer.name == layer_name:
			layer.visible = visible
			break