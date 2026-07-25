class_name GOAPAgent
extends ECSComponent

## GOAP (Goal-Oriented Action Planning) Agent Component
## Used for zombie AI decision making

# Current goal
@export var current_goal: GOAPGoal = null

# Available actions
@export var available_actions: Array = []

# Current plan
@export var current_plan: Array = []

# Plan execution state
@export var is_planning: bool = false
@export var is_executing: bool = false
@export var current_action_index: int = 0

# World state knowledge
@export var world_state: Dictionary = {}

# Desired world state (goal conditions)
@export var desired_state: Dictionary = {}

# Planning parameters
@export var planning_interval: float = 1.0
@export var max_plan_length: int = 5
var planning_timer: float = 0.0

# Action costs and preconditions
@export var action_costs: Dictionary = {}
@export var action_preconditions: Dictionary = {}
@export var action_effects: Dictionary = {}

# Target entity (for zombies, this would be the player or survivor)
@export var target_entity_id: int = -1

# Perception range
@export var perception_range: float = 20.0
@export var attack_range: float = 2.0
@export var flee_range: float = 5.0

# AI personality
@export enum AIBehavior { AGGRESSIVE, PASSIVE, COWARDLY, HUNTING }
@export var behavior: AIBehavior = AIBehavior.AGGRESSIVE

# Signals
signal plan_created(plan: Array)
signal plan_failed()
signal action_started(action_name: String)
signal action_completed(action_name: String)
signal action_failed(action_name: String)
signal goal_changed(old_goal: GOAPGoal, new_goal: GOAPGoal)


func _init() -> void:
	# Initialize default world state
	world_state = {
		"has_target": false,
		"target_in_range": false,
		"target_in_attack_range": false,
		"health_low": false,
		"ammo_low": false,
		"is_crouching": false,
		"is_reloading": false,
		"can_see_target": false,
		"can_hear_target": false
	}


## Update the agent
func update(delta: float) -> void:
	# Update planning timer
	planning_timer += delta
	
	# Update world state
	update_world_state()
	
	# Replan if needed
	if planning_timer >= planning_interval or current_plan.size() == 0:
		planning_timer = 0.0
		create_plan()
	
	# Execute current plan
	if current_plan.size() > 0 and not is_planning:
		execute_plan(delta)


## Update world state based on current conditions
func update_world_state() -> void:
	if ecs_manager == null:
		return
	
	# Check if we have a target
	var has_target = target_entity_id != -1
	world_state["has_target"] = has_target
	
	if has_target:
		var target_transform = ecs_manager.get_component(target_entity_id, "Transform")
		var my_transform = ecs_manager.get_component(_get_entity_id(), "Transform")
		
		if target_transform != null and my_transform != null:
			var distance = my_transform.position.distance_to(target_transform.position)
			world_state["target_distance"] = distance
			world_state["target_in_range"] = distance <= perception_range
			world_state["target_in_attack_range"] = distance <= attack_range
			world_state["target_in_flee_range"] = distance <= flee_range
			
			# Simple line of sight check
			world_state["can_see_target"] = has_line_of_sight(target_entity_id)
		
		# Check health
		var health = ecs_manager.get_component(_get_entity_id(), "Health")
		if health != null:
			world_state["health_low"] = health.current_health < health.max_health * 0.3
			world_state["health_critical"] = health.current_health < health.max_health * 0.1


## Create a new plan based on current goal
func create_plan() -> void:
	is_planning = true
	
	# Clear current plan
	current_plan.clear()
	current_action_index = 0
	
	# Get all available actions that can satisfy the goal
	var possible_actions = get_available_actions()
	
	# Sort actions by cost (cheapest first)
	possible_actions.sort_custom(func(a, b):
		var cost_a = action_costs.get(a.action_name, 1.0)
		var cost_b = action_costs.get(b.action_name, 1.0)
		return cost_a < cost_b
	)
	
	# Build plan using A* search
	current_plan = a_star_plan(possible_actions)
	
	if current_plan.size() > 0:
		plan_created.emit(current_plan)
		is_executing = true
	else:
		plan_failed.emit()
		is_executing = false
	
	is_planning = false


## A* search for plan creation
func a_star_plan(available_actions: Array) -> Array:
	# This is a simplified A* implementation for GOAP
	# In a full implementation, this would use a proper A* algorithm
	
	var plan: Array = []
	var current_state = world_state.duplicate()
	var open_set: Array = []
	var came_from: Dictionary = {}
	var g_score: Dictionary = {}
	var f_score: Dictionary = {}
	
	# Start with current state
	open_set.append(current_state)
	g_score[current_state.to_json()] = 0.0
	f_score[current_state.to_json()] = heuristic(current_state)
	
	while open_set.size() > 0:
		# Get state with lowest f_score
		var current_state_json = ""
		var lowest_f = INF
		for state in open_set:
			var state_json = state.to_json()
			if f_score[state_json] < lowest_f:
				lowest_f = f_score[state_json]
				current_state_json = state_json
				current_state = state
		
		if current_state_json == "":
			break
		
		open_set.erase(current_state)
		
		# Check if we've reached the goal
		if is_goal_state(current_state):
			# Reconstruct path
			while came_from.has(current_state_json):
				var previous_json = came_from[current_state_json]
				# Find the action that led to this state
				# This is simplified - in a real implementation, we'd track actions
				current_state_json = previous_json
				if current_state_json == "":
					break
			return plan
		
		# Generate neighbors (apply actions)
		for action in available_actions:
			if can_execute_action(action, current_state):
				var new_state = apply_action_effects(action, current_state)
				var new_state_json = new_state.to_json()
				
				var tentative_g = g_score[current_state_json] + action_costs.get(action.action_name, 1.0)
				
				if not g_score.has(new_state_json) or tentative_g < g_score[new_state_json]:
					came_from[new_state_json] = current_state_json
					g_score[new_state_json] = tentative_g
					f_score[new_state_json] = tentative_g + heuristic(new_state)
					if not open_set.has(new_state):
						open_set.append(new_state)
	
	return []  # No plan found


## Heuristic function for A*
func heuristic(state: Dictionary) -> float:
	# Simple heuristic: count unsatisfied goal conditions
	var unsatisfied = 0
	for key in desired_state:
		if state.get(key, null) != desired_state[key]:
			unsatisfied += 1
	return float(unsatisfied)


## Check if a state satisfies the goal
func is_goal_state(state: Dictionary) -> bool:
	for key in desired_state:
		if state.get(key, null) != desired_state[key]:
			return false
	return true


## Get available actions for this agent
func get_available_actions() -> Array:
	return available_actions


## Check if an action can be executed
func can_execute_action(action: GOAPAction, state: Dictionary) -> bool:
	if not action_preconditions.has(action.action_name):
		return true
	
	var preconditions = action_preconditions[action.action_name]
	for key in preconditions:
		if state.get(key, null) != preconditions[key]:
			return false
	return true


## Apply action effects to a state
func apply_action_effects(action: GOAPAction, state: Dictionary) -> Dictionary:
	var new_state = state.duplicate()
	
	if not action_effects.has(action.action_name):
		return new_state
	
	var effects = action_effects[action.action_name]
	for key in effects:
		new_state[key] = effects[key]
	
	return new_state


## Execute the current plan
func execute_plan(delta: float) -> void:
	if current_action_index >= current_plan.size():
		is_executing = false
		return
	
	var action_name = current_plan[current_action_index]
	var action = find_action(action_name)
	
	if action == null:
		action_failed.emit(action_name)
		current_action_index += 1
		return
	
	# Check if action can be executed
	if not can_execute_action(action, world_state):
		# Replan
		create_plan()
		return
	
	# Execute the action
	if not is_executing:
		action_started.emit(action_name)
		is_executing = true
	
	var action_result = action.execute(delta)
	
	if action_result == GOAPAction.ACTION_SUCCESS:
		action_completed.emit(action_name)
		current_action_index += 1
		is_executing = false
		
		# Apply action effects to world state
		if action_effects.has(action_name):
			for key in action_effects[action_name]:
				world_state[key] = action_effects[action_name][key]
			
	elif action_result == GOAPAction.ACTION_FAILURE:
		action_failed.emit(action_name)
		is_executing = false
		# Replan
		create_plan()


## Find an action by name
func find_action(action_name: String) -> GOAPAction:
	for action in available_actions:
		if action.action_name == action_name:
			return action
	return null


## Set current goal
func set_goal(goal: GOAPGoal) -> void:
	var old_goal = current_goal
	current_goal = goal
	
	if goal != null:
		desired_state = goal.desired_state.duplicate()
	
	goal_changed.emit(old_goal, current_goal)
	create_plan()


## Set target entity
func set_target(entity_id: int) -> void:
	target_entity_id = entity_id
	world_state["has_target"] = entity_id != -1


## Check line of sight to target
func has_line_of_sight(target_id: int) -> bool:
	# Simplified line of sight check
	# In a real implementation, this would use physics raycasting
	return true


## Get the entity ID this component belongs to
func _get_entity_id() -> int:
	# This would be set by the ECS manager
	# For now, return -1
	return -1


func serialize() -> Dictionary:
	return {
		"target_entity_id": target_entity_id,
		"behavior": behavior,
		"perception_range": perception_range,
		"attack_range": attack_range,
		"flee_range": flee_range,
		"world_state": world_state,
		"desired_state": desired_state
	}


func deserialize(data: Dictionary) -> void:
	if data.has("target_entity_id"):
		target_entity_id = data["target_entity_id"]
	if data.has("behavior"):
		behavior = data["behavior"]
	if data.has("perception_range"):
		perception_range = data["perception_range"]
	if data.has("attack_range"):
		attack_range = data["attack_range"]
	if data.has("flee_range"):
		flee_range = data["flee_range"]
	if data.has("world_state"):
		world_state = data["world_state"]
	if data.has("desired_state"):
		desired_state = data["desired_state"]
