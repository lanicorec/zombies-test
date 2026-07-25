class_name GOAPAction
extends RefCounted

## GOAP Action - Represents an action that an agent can perform

# Action name
@export var action_name: String = ""

# Action cost (lower = cheaper)
@export var cost: float = 1.0

# Preconditions (world state conditions that must be true)
@export var preconditions: Dictionary = {}

# Effects (world state changes after executing the action)
@export var effects: Dictionary = {}

# Whether the action is currently available
@export var is_available: bool = true

# Whether the action is currently executing
@export var is_executing: bool = false

# Execution time
@export var execution_time: float = 0.0
var time_elapsed: float = 0.0

# Cooldown time
@export var cooldown_time: float = 0.0
var cooldown_elapsed: float = 0.0

# Action result constants
const ACTION_RUNNING: int = 0
const ACTION_SUCCESS: int = 1
const ACTION_FAILURE: int = 2

# Signals
signal action_started()
signal action_completed()
signal action_failed()
signal action_interrupted()


func _init(name: String = "") -> void:
	action_name = name


## Update the action
func update(delta: float) -> void:
	if not is_executing:
		# Update cooldown
		if cooldown_elapsed < cooldown_time:
			cooldown_elapsed += delta
		return
	
	# Update execution timer
	time_elapsed += delta
	
	if execution_time > 0 and time_elapsed >= execution_time:
		is_executing = false
		time_elapsed = 0.0
		cooldown_elapsed = 0.0
		action_completed.emit()


## Execute the action
func execute(delta: float) -> int:
	if not is_available:
		return ACTION_FAILURE
	
	if cooldown_elapsed < cooldown_time:
		return ACTION_FAILURE
	
	if not is_executing:
		is_executing = true
		time_elapsed = 0.0
		action_started.emit()
	
	# Call the actual execute function
	var result = _execute(delta)
	
	if result != ACTION_RUNNING:
		is_executing = false
		if result == ACTION_SUCCESS:
			cooldown_elapsed = 0.0
			action_completed.emit()
		else:
			action_failed.emit()
	
	return result


## Virtual execute function - override in derived classes
func _execute(delta: float) -> int:
	return ACTION_SUCCESS


## Interrupt the action
func interrupt() -> void:
	if is_executing:
		is_executing = false
		time_elapsed = 0.0
		cooldown_elapsed = 0.0
		action_interrupted.emit()


## Reset the action
func reset() -> void:
	is_executing = false
	time_elapsed = 0.0
	cooldown_elapsed = 0.0


## Check if preconditions are satisfied
func check_preconditions(world_state: Dictionary) -> bool:
	for key in preconditions:
		if world_state.get(key, null) != preconditions[key]:
			return false
	return true


## Set preconditions
func set_preconditions(conditions: Dictionary) -> void:
	preconditions = conditions.duplicate()


## Set effects
func set_effects(effects_dict: Dictionary) -> void:
	effects = effects_dict.duplicate()
