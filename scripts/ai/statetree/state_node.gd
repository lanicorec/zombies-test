class_name StateNode
extends RefCounted

## StateNode - Base class for all states in the StateTree

# State name
@export var name: String = ""

# Parent state (for hierarchical states)
@export var parent_state: StateNode = null

# Child states
@export var child_states: Array = []

# Transitions from this state
@export var transitions: Array = []

# Whether this is a composite state (has children)
@export var is_composite: bool = false

# Whether this is a parallel state
@export var is_parallel: bool = false

# State priority
@export var priority: int = 0

# Whether the state is active
@export var is_active: bool = false

# Entry and exit actions
@export var on_enter: Callable = null
@export var on_exit: Callable = null
@export var on_update: Callable = null


func _init(state_name: String = "") -> void:
	name = state_name


## Enter the state
func enter() -> void:
	is_active = true
	if on_enter != null:
		on_enter.call()
	
	# Enter child states if composite
	if is_composite and child_states.size() > 0:
		for child in child_states:
			child.enter()


## Exit the state
func exit() -> void:
	is_active = false
	
	# Exit child states if composite
	if is_composite and child_states.size() > 0:
		for child in child_states:
			child.exit()
	
	if on_exit != null:
		on_exit.call()


## Update the state
func update(delta: float) -> void:
	if not is_active:
		return
	
	if on_update != null:
		on_update.call(delta)
	
	# Update child states if composite
	if is_composite and child_states.size() > 0:
		for child in child_states:
			child.update(delta)


## Add a child state
func add_child_state(child: StateNode) -> void:
	child.parent_state = self
	child_states.append(child)
	is_composite = true


## Remove a child state
func remove_child_state(child: StateNode) -> void:
	child.parent_state = null
	child_states.erase(child)
	
	if child_states.size() == 0:
		is_composite = false


## Add a transition
func add_transition(transition: StateTransition) -> void:
	transitions.append(transition)


## Remove a transition
func remove_transition(transition: StateTransition) -> void:
	transitions.erase(transition)


## Get active child states
func get_active_children() -> Array:
	var active_children: Array = []
	for child in child_states:
		if child.is_active:
			active_children.append(child)
	return active_children
