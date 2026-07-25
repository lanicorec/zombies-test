class_name StateTransition
extends RefCounted

## StateTransition - Defines a transition between states

# Transition name
@export var transition_name: String = ""

# Source state
@export var from_state: StateNode = null

# Target state
@export var to_state: StateNode = null

# Transition condition (callable that returns bool)
@export var condition: Callable = null

# Transition priority
@export var priority: int = 0

# Whether this transition is enabled
@export var is_enabled: bool = true

# Transition timeout
@export var timeout: float = 0.0
var time_elapsed: float = 0.0

# Whether to exit the source state's parent on transition
@export var exit_parent: bool = false


func _init(name: String = "") -> void:
	transition_name = name


## Check if the transition can occur
func can_transition(blackboard: Dictionary) -> bool:
	if not is_enabled:
		return false
	
	if timeout > 0:
		time_elapsed += get_process_delta_time()
		if time_elapsed < timeout:
			return false
	
	if condition != null:
		return condition.call(blackboard)
	
	return true


## Reset the transition timer
func reset_timer() -> void:
	time_elapsed = 0.0


## Set condition from a function
func set_condition(func: Callable) -> void:
	condition = func
