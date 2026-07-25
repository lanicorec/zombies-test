class_name GOAPGoal
extends RefCounted

## GOAP Goal - Represents a goal that an agent wants to achieve

# Goal name
@export var goal_name: String = ""

# Desired world state conditions
@export var desired_state: Dictionary = {}

# Priority of this goal (higher = more important)
@export var priority: int = 0

# Whether this goal is active
@export var is_active: bool = true

# Time limit for achieving this goal
@export var time_limit: float = 0.0
var time_elapsed: float = 0.0

# Whether the goal has been achieved
@export var is_achieved: bool = false

# Signals
signal goal_activated()
signal goal_deactivated()
signal goal_achieved()
signal goal_failed()


func _init(name: String = "", state: Dictionary = {}) -> void:
	goal_name = name
	desired_state = state.duplicate()


## Update the goal
func update(delta: float) -> void:
	if not is_active:
		return
	
	time_elapsed += delta
	
	if time_limit > 0 and time_elapsed >= time_limit:
		is_active = false
		goal_failed.emit()


## Activate the goal
func activate() -> void:
	is_active = true
	time_elapsed = 0.0
	is_achieved = false
	goal_activated.emit()


## Deactivate the goal
func deactivate() -> void:
	is_active = false
	goal_deactivated.emit()


## Check if the goal is satisfied by the current world state
func is_satisfied(world_state: Dictionary) -> bool:
	for key in desired_state:
		if world_state.get(key, null) != desired_state[key]:
			return false
	return true


## Mark the goal as achieved
func set_achieved() -> void:
	is_achieved = true
	is_active = false
	goal_achieved.emit()
