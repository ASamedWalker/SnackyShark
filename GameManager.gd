extends Node

# GameManager - Handles lives, game over, and restart logic
# Centralized management for game state

signal lives_changed(new_lives)
signal game_over()
signal level_restarted()

# Game state variables
var max_lives: int = 3
var current_lives: int = 3
var is_game_over: bool = false
var game_over_timer: Timer
var restart_timer: SceneTreeTimer
var is_restart_pending: bool = false

func _ready():
	# Add to group for easy finding
	add_to_group("game_manager")
	
	# Create game over timer for delayed restart
	game_over_timer = Timer.new()
	game_over_timer.one_shot = true
	game_over_timer.wait_time = 2.0  # 2 second delay
	game_over_timer.timeout.connect(_on_game_over_timer_timeout)
	add_child(game_over_timer)
	
	print("GameManager: Game started with ", max_lives, " lives")
	print("GameManager: Added to game_manager group")

func lose_life(reason: String = "unknown"):
	if is_game_over:
		print("GameManager: Already game over, ignoring life loss")
		return
	
	current_lives -= 1
	lives_changed.emit(current_lives)
	
	print("GameManager: Lost a life! Reason: ", reason)
	print("GameManager: Lives remaining: ", current_lives)
	
	if current_lives <= 0:
		# Game over - no more lives
		print("GameManager: Triggering game over...")
		trigger_game_over()
	else:
		# Still have lives - restart level
		print("GameManager: Restarting level...")
		restart_level()

func trigger_game_over():
	if is_game_over:
		print("GameManager: Already in game over state")
		return
		
	is_game_over = true
	print("GameManager: GAME OVER! No lives remaining.")
	
	# Stop all game timers
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node:
		if game_node.has_node("ObstacleTimer"):
			game_node.get_node("ObstacleTimer").paused = true
		if game_node.has_node("CollectibleTimer"):
			game_node.get_node("CollectibleTimer").paused = true
		if game_node.has_node("PowerUpTimer"):
			game_node.get_node("PowerUpTimer").paused = true
		print("GameManager: Paused all game timers")
	
	# Play game over sound
	if game_node and game_node.has_node("SoundManager"):
		game_node.get_node("SoundManager").play_game_over()
	
	# Stop music
	if game_node and game_node.has_node("SoundManager"):
		game_node.get_node("SoundManager").stop_music()
	
	# Only emit game over signal for UI updates - let the signal handle the display
	print("GameManager: Emitting game_over signal")
	game_over.emit()
	
	print("GameManager: Game over screen should be shown via signal. Waiting for user input.")

func restart_level():
	if is_game_over:
		print("GameManager: Cannot restart level - game is over. Use restart_game() instead.")
		return
		
	if is_restart_pending:
		print("GameManager: Restart already pending, ignoring duplicate call")
		return
		
	is_restart_pending = true
	print("GameManager: Restarting level...")
	
	# Play restart sound
	var game_node = get_tree().get_first_node_in_group("game")
	if game_node and game_node.has_node("SoundManager"):
		game_node.get_node("SoundManager").play_shark_hit()
	
	# Emit signal for any UI updates
	level_restarted.emit()
	
	# Small delay before restart
	restart_timer = get_tree().create_timer(1.0)
	await restart_timer.timeout
	
	# Check again if game is over (might have changed during the delay)
	if is_game_over:
		print("GameManager: Game over occurred during restart delay, canceling restart")
		is_restart_pending = false
		return
		
	print("GameManager: About to reload scene...")
	get_tree().call_deferred("reload_current_scene")

func restart_game():
	# Full game restart - reset lives
	current_lives = max_lives
	is_game_over = false
	is_restart_pending = false
	lives_changed.emit(current_lives)
	get_tree().call_deferred("reload_current_scene")

func _on_game_over_timer_timeout():
	# No longer auto-restart - this function is now unused
	print("GameManager: Game over timer triggered but auto-restart is disabled")

func check_boundary_collision(player_position: Vector2):
	# Don't check boundaries if game is over
	if is_game_over:
		return false
		
	# Check if player has fallen below the screen or gone too high
	var screen_height = get_viewport().get_visible_rect().size.y
	var boundary_buffer = 50  # Allow some buffer beyond screen edge
	
	if player_position.y > screen_height + boundary_buffer:
		# Player fell below screen
		lose_life("fell below screen")
		return true
	elif player_position.y < -boundary_buffer:
		# Player went too high above screen
		lose_life("flew too high")
		return true
	
	return false

func get_lives_remaining() -> int:
	return current_lives

func is_game_over_state() -> bool:
	return is_game_over