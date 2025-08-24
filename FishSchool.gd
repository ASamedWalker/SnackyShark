extends Node2D

# Fish School - AI system for realistic group fish movement using boids algorithm
# Creates natural underwater ecosystems with flocking behavior

class_name FishSchool

# Boids algorithm parameters
@export var separation_radius: float = 40.0
@export var alignment_radius: float = 60.0  
@export var cohesion_radius: float = 80.0
@export var separation_strength: float = 2.0
@export var alignment_strength: float = 1.0
@export var cohesion_strength: float = 1.5
@export var max_speed: float = 100.0
@export var max_force: float = 150.0

# School properties
@export var school_size: int = 8
@export var fish_type: String = "small"
@export var base_swim_speed: float = 80.0
@export var panic_speed_multiplier: float = 2.5
@export var shark_detection_range: float = 150.0

# School state
var fish_nodes: Array[Node2D] = []
var school_center: Vector2 = Vector2.ZERO
var is_panicked: bool = false
var panic_timer: float = 0.0
var panic_duration: float = 3.0

# Fish types configuration
var fish_types = {
	"small": {
		"sprite": "fish_blue.png",
		"size": Vector2(0.8, 0.8),
		"points": 25,
		"speed": 80.0,
		"color": Color.LIGHT_BLUE
	},
	"medium": {
		"sprite": "fish_orange.png", 
		"size": Vector2(1.0, 1.0),
		"points": 50,
		"speed": 70.0,
		"color": Color.ORANGE
	},
	"large": {
		"sprite": "fish_grey_long_a.png",
		"size": Vector2(1.2, 1.2),
		"points": 100,
		"speed": 60.0,
		"color": Color.GRAY
	}
}

signal fish_collected(fish_node: Node2D, points: int)

func _ready():
	# Initialize the fish school
	setup_school()
	add_to_group("fish_schools")
	print("Fish school created with ", school_size, " ", fish_type, " fish")

func _process(delta):
	if fish_nodes.size() == 0:
		# School is empty, remove it
		queue_free()
		return
	
	# Update panic state
	update_panic_state(delta)
	
	# Update each fish's movement using boids algorithm
	update_fish_movement(delta)
	
	# Update school center for external reference
	calculate_school_center()
	
	# Remove fish that have gone too far off-screen
	cleanup_distant_fish()

func setup_school():
	# Create individual fish in the school
	var spawn_area = Vector2(100, 100)  # Area to distribute initial fish positions
	
	for i in range(school_size):
		var fish = create_school_fish()
		
		# Random position within spawn area
		fish.position = position + Vector2(
			randf_range(-spawn_area.x/2, spawn_area.x/2),
			randf_range(-spawn_area.y/2, spawn_area.y/2)
		)
		
		# Random initial velocity
		fish.set_meta("velocity", Vector2(randf_range(-50, 50), randf_range(-20, 20)))
		fish.set_meta("fish_index", i)
		
		add_child(fish)
		fish_nodes.append(fish)

func create_school_fish() -> Area2D:
	# Create an individual fish with collectible behavior
	var fish = Area2D.new()
	
	# Add collision detection
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 15.0
	collision.shape = shape
	fish.add_child(collision)
	
	# Add visual sprite
	var sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	var fish_config = fish_types[fish_type]
	sprite.scale = fish_config["size"]
	sprite.modulate = fish_config["color"]
	fish.add_child(sprite)
	
	# Set fish properties
	fish.set_meta("points", fish_config["points"])
	fish.set_meta("type", fish_type)
	fish.set_meta("speed", fish_config["speed"])
	
	# Add to collectibles group
	fish.add_to_group("collectibles")
	
	# Connect collection signal
	fish.area_entered.connect(_on_fish_collected.bind(fish))
	
	return fish

func update_fish_movement(delta: float):
	# Apply boids algorithm to each fish
	var difficulty_multiplier = get_difficulty_multiplier()
	
	for i in range(fish_nodes.size()):
		var fish = fish_nodes[i]
		if not is_instance_valid(fish):
			continue
			
		var velocity = fish.get_meta("velocity", Vector2.ZERO)
		var current_speed = fish.get_meta("speed", base_swim_speed)
		
		# Apply panic speed if needed
		if is_panicked:
			current_speed *= panic_speed_multiplier
		
		# Apply difficulty speed multiplier
		current_speed *= min(difficulty_multiplier, 2.0)
		
		# Calculate boids forces
		var separation_force = calculate_separation(fish, i)
		var alignment_force = calculate_alignment(fish, i)
		var cohesion_force = calculate_cohesion(fish, i)
		var avoidance_force = calculate_shark_avoidance(fish)
		
		# Combine all forces
		var total_force = Vector2.ZERO
		total_force += separation_force * separation_strength
		total_force += alignment_force * alignment_strength
		total_force += cohesion_force * cohesion_strength
		total_force += avoidance_force * 3.0  # Shark avoidance is strongest
		
		# Apply force limits
		total_force = total_force.limit_length(max_force)
		
		# Update velocity
		velocity += total_force * delta
		velocity = velocity.limit_length(current_speed)
		
		# Add some randomness for natural movement
		velocity += Vector2(randf_range(-10, 10), randf_range(-5, 5))
		
		# Update fish position
		fish.position += velocity * delta
		fish.set_meta("velocity", velocity)
		
		# Face movement direction
		if velocity.length() > 10:
			fish.rotation = velocity.angle()

func calculate_separation(fish: Node2D, fish_index: int) -> Vector2:
	# Keep fish separated to avoid crowding
	var separation_force = Vector2.ZERO
	var neighbors = 0
	
	for i in range(fish_nodes.size()):
		if i == fish_index or not is_instance_valid(fish_nodes[i]):
			continue
			
		var neighbor = fish_nodes[i]
		var distance = fish.position.distance_to(neighbor.position)
		
		if distance < separation_radius and distance > 0:
			var diff = (fish.position - neighbor.position).normalized()
			diff /= distance  # Weight by distance
			separation_force += diff
			neighbors += 1
	
	if neighbors > 0:
		separation_force /= neighbors
		separation_force = separation_force.normalized() * max_speed
		separation_force -= fish.get_meta("velocity", Vector2.ZERO)
	
	return separation_force

func calculate_alignment(fish: Node2D, fish_index: int) -> Vector2:
	# Align with average velocity of nearby fish
	var alignment_force = Vector2.ZERO
	var neighbors = 0
	
	for i in range(fish_nodes.size()):
		if i == fish_index or not is_instance_valid(fish_nodes[i]):
			continue
			
		var neighbor = fish_nodes[i]
		var distance = fish.position.distance_to(neighbor.position)
		
		if distance < alignment_radius:
			alignment_force += neighbor.get_meta("velocity", Vector2.ZERO)
			neighbors += 1
	
	if neighbors > 0:
		alignment_force /= neighbors
		alignment_force = alignment_force.normalized() * max_speed
		alignment_force -= fish.get_meta("velocity", Vector2.ZERO)
	
	return alignment_force

func calculate_cohesion(fish: Node2D, fish_index: int) -> Vector2:
	# Move towards center of nearby fish
	var cohesion_force = Vector2.ZERO
	var center = Vector2.ZERO
	var neighbors = 0
	
	for i in range(fish_nodes.size()):
		if i == fish_index or not is_instance_valid(fish_nodes[i]):
			continue
			
		var neighbor = fish_nodes[i]
		var distance = fish.position.distance_to(neighbor.position)
		
		if distance < cohesion_radius:
			center += neighbor.position
			neighbors += 1
	
	if neighbors > 0:
		center /= neighbors
		cohesion_force = (center - fish.position).normalized() * max_speed
		cohesion_force -= fish.get_meta("velocity", Vector2.ZERO)
	
	return cohesion_force

func calculate_shark_avoidance(fish: Node2D) -> Vector2:
	# Flee from the player shark
	var avoidance_force = Vector2.ZERO
	var player = get_tree().get_first_node_in_group("player")
	
	if player:
		var distance = fish.position.distance_to(player.global_position)
		if distance < shark_detection_range:
			# Panic the school
			if not is_panicked:
				trigger_panic()
			
			# Strong avoidance force
			var flee_direction = (fish.position - player.global_position).normalized()
			var force_strength = (shark_detection_range - distance) / shark_detection_range
			avoidance_force = flee_direction * max_speed * force_strength * 2.0
	
	return avoidance_force

func trigger_panic():
	# Put the school into panic mode
	is_panicked = true
	panic_timer = panic_duration
	print("Fish school panicked! Scattering!")

func update_panic_state(delta: float):
	# Update panic timer
	if is_panicked:
		panic_timer -= delta
		if panic_timer <= 0:
			is_panicked = false
			print("Fish school calmed down")

func calculate_school_center():
	# Calculate the center position of all fish
	if fish_nodes.size() == 0:
		return
		
	var center = Vector2.ZERO
	var valid_fish = 0
	
	for fish in fish_nodes:
		if is_instance_valid(fish):
			center += fish.position
			valid_fish += 1
	
	if valid_fish > 0:
		school_center = center / valid_fish

func cleanup_distant_fish():
	# Remove fish that have strayed too far from the game area
	for i in range(fish_nodes.size() - 1, -1, -1):
		var fish = fish_nodes[i]
		if not is_instance_valid(fish):
			fish_nodes.remove_at(i)
			continue
			
		# Remove if too far off-screen
		if fish.position.x < -200 or fish.position.x > 800:
			fish.queue_free()
			fish_nodes.remove_at(i)

func _on_fish_collected(fish: Area2D, _area: Area2D):
	# Handle when a fish from the school is collected
	var points = fish.get_meta("points", 25)
	
	# Remove from school
	var index = fish_nodes.find(fish)
	if index != -1:
		fish_nodes.remove_at(index)
	
	# Emit signal for game scoring
	fish_collected.emit(fish, points)
	
	# Trigger panic in remaining fish
	if fish_nodes.size() > 0:
		trigger_panic()
	
	print("School fish collected for ", points, " points. ", fish_nodes.size(), " fish remaining")

func get_difficulty_multiplier() -> float:
	# Get difficulty from game manager
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_method("get_difficulty_multiplier"):
		return game_node.get_difficulty_multiplier()
	return 1.0

func get_school_size() -> int:
	return fish_nodes.size()

func get_school_center() -> Vector2:
	return school_center

func set_fish_type(new_type: String):
	# Change the type of fish in this school
	if new_type in fish_types:
		fish_type = new_type