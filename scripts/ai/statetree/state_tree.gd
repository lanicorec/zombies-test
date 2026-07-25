class_name StateTree
extends ECSComponent

## StateTree - Hierarchical state machine for survivor NPC AI
## Inspired by Godot 4.0's StateTree (simplified version)

# Root state node
@export var root_state: StateNode = null

# Current state
@export var current_state: StateNode = null

# Previous state
@export var previous_state: StateNode = null

# State stack for hierarchical states
@export var state_stack: Array = []

# Transition conditions
@export var transitions: Array = []

# Blackboard (shared data between states)
@export var blackboard: Dictionary = {}

# Update frequency
@export var update_frequency: float = 0.016  # 60 FPS
var update_timer: float = 0.0

# Signals
signal state_changed(old_state: StateNode, new_state: StateNode)
signal state_entered(state: StateNode)
signal state_exited(state: StateNode)
signal transition_triggered(transition_name: String)


func _init() -> void:
	# Initialize blackboard with common NPC data
	blackboard = {
		"target": null,
		"target_position": Vector3.ZERO,
		"target_distance": INF,
		"health": 100.0,
		"max_health": 100.0,
		"ammo": 30,
		"max_ammo": 30,
		"is_reloading": false,
		"is_crouching": false,
		"is_sprinting": false,
		"can_see_enemy": false,
		"can_hear_enemy": false,
		"enemies_in_range": 0,
		"allies_in_range": 0,
		"current_weapon": "pistol",
		"has_cover": false,
		"cover_position": Vector3.ZERO,
		"last_shot_time": 0.0,
		"firing_cooldown": 0.1,
		"movement_speed": 1.0,
		"alert_level": 0.0  # 0 = calm, 1 = alert, 2 = combat
	}


## Update the state tree
func update(delta: float) -> void:
	update_timer += delta
	
	if update_timer < update_frequency:
		return
	
	update_timer = 0.0
	
	# Update blackboard
	update_blackboard()
	
	# Update current state
	if current_state != null:
		current_state.update(delta)
		
		# Check transitions
		check_transitions()


## Update blackboard with current game state
func update_blackboard() -> void:
	if ecs_manager == null:
		return
	
	# This would be implemented to update blackboard based on entity state
	# For now, this is a placeholder
	pass


## Check for state transitions
func check_transitions() -> void:
	if current_state == null:
		return
	
	# Check all transitions from current state
	for transition in transitions:
		if transition.from_state == current_state and transition.can_transition(blackboard):
			# Perform transition
			transition_state(transition.to_state)
			transition_triggered.emit(transition.transition_name)
			return
	
	# Check transitions within hierarchical states
	for state in state_stack:
		if state is StateNode:
			for transition in state.transitions:
				if transition.can_transition(blackboard):
					transition_state(transition.to_state)
					transition_triggered.emit(transition.transition_name)
					return


## Transition to a new state
func transition_state(new_state: StateNode) -> void:
	if new_state == null:
		return
	
	if current_state != null:
		# Exit current state
		current_state.exit()
		state_exited.emit(current_state)
		previous_state = current_state
	
	# Enter new state
	current_state = new_state
	current_state.enter()
	state_entered.emit(current_state)
	
	state_changed.emit(previous_state, current_state)
	
	# Update state stack
	update_state_stack(new_state)


## Update the state stack for hierarchical states
func update_state_stack(new_state: StateNode) -> void:
	state_stack.clear()
	
	var current: StateNode = new_state
	while current != null:
		state_stack.insert(0, current)
		current = current.parent_state


## Start the state tree
func start() -> void:
	if root_state == null:
		return
	
	current_state = root_state
	current_state.enter()
	state_entered.emit(current_state)
	state_stack.append(current_state)


## Stop the state tree
func stop() -> void:
	if current_state != null:
		current_state.exit()
		state_exited.emit(current_state)
		current_state = null
	
	state_stack.clear()


## Reset the state tree
func reset() -> void:
	stop()
	start()


## Get current state name
func get_current_state_name() -> String:
	if current_state != null:
		return current_state.name
	return ""


## Get state from stack
func get_state_in_stack(index: int) -> StateNode:
	if index >= 0 and index < state_stack.size():
		return state_stack[index]
	return null


## Set blackboard value
func set_blackboard(key: String, value) -> void:
	blackboard[key] = value


## Get blackboard value
func get_blackboard(key: String, default_value = null):
	if blackboard.has(key):
		return blackboard[key]
	return default_value


func serialize() -> Dictionary:
	return {
		"blackboard": blackboard,
		"current_state_name": get_current_state_name()
	}


func deserialize(data: Dictionary) -> void:
	if data.has("blackboard"):
		blackboard = data["blackboard"]
