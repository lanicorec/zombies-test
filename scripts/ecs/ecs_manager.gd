extends Node
## ECS Manager - Entity Component System Framework
## Manages all entities, components, and systems in the game

class_name ECSManager

# Component registry: maps component names to their types
var component_registry: Dictionary = {}

# Entity registry: maps entity IDs to their component containers
var entities: Dictionary = {}

# System registry: ordered list of systems to process
var systems: Array = []

# Next available entity ID
var next_entity_id: int = 1

# Entity ID counter for debugging
var entity_count: int = 0

# Signal for when entities are added/removed
signal entity_created(entity_id: int)
signal entity_destroyed(entity_id: int)
signal component_added(entity_id: int, component_name: String)
signal component_removed(entity_id: int, component_name: String)


func _ready() -> void:
	# Initialize core components
	register_component("Transform", TransformComponent)
	register_component("Health", HealthComponent)
	register_component("Movement", MovementComponent)
	register_component("Collision", CollisionComponent)
	register_component("Render", RenderComponent)
	register_component("Animation", AnimationComponent)
	register_component("AIController", AIControllerComponent)
	register_component("Weapon", WeaponComponent)
	register_component("Ammo", AmmoComponent)
	register_component("Team", TeamComponent)
	register_component("Damage", DamageComponent)
	register_component("NavAgent", NavAgentComponent)
	register_component("StateMachine", StateMachineComponent)
	register_component("GOAPAgent", GOAPAgentComponent)
	register_component("Inventory", InventoryComponent)
	
	# Initialize core systems
	add_system(TransformSystem.new())
	add_system(MovementSystem.new())
	add_system(CollisionSystem.new())
	add_system(HealthSystem.new())
	add_system(CombatSystem.new())
	add_system(AISystem.new())
	add_system(AnimationSystem.new())


## Register a component type with the ECS
func register_component(component_name: String, component_class: Script) -> void:
	component_registry[component_name] = component_class


## Create a new entity and return its ID
func create_entity() -> int:
	var entity_id: int = next_entity_id
	next_entity_id += 1
	entity_count += 1
	
	entities[entity_id] = {
		"id": entity_id,
		"components": {},
		"active": true,
		"tags": []
	}
	
	entity_created.emit(entity_id)
	return entity_id


## Destroy an entity and all its components
func destroy_entity(entity_id: int) -> void:
	if not entities.has(entity_id):
		return
	
	# Emit removal signals for all components
	for component_name in entities[entity_id]["components"]:
		component_removed.emit(entity_id, component_name)
	
	# Clean up component instances
	for component_name in entities[entity_id]["components"]:
		var component = entities[entity_id]["components"][component_name]
		if component != null:
			component.queue_free()
	
	entities.erase(entity_id)
	entity_count -= 1
	entity_destroyed.emit(entity_id)


## Add a component to an entity
func add_component(entity_id: int, component_name: String, ...args) -> bool:
	if not entities.has(entity_id):
		return false
	
	if not component_registry.has(component_name):
		push_error("Component '%s' not registered!" % component_name)
		return false
	
	if entities[entity_id]["components"].has(component_name):
		# Component already exists, optionally replace it
		remove_component(entity_id, component_name)
	
	var component_class = component_registry[component_name]
	var component_instance = component_class.new()
	
	# Call component's _init if it exists
	if component_instance.has_method("_init"):
		component_instance._init(*args)
	
	entities[entity_id]["components"][component_name] = component_instance
	component_added.emit(entity_id, component_name)
	
	return true


## Remove a component from an entity
func remove_component(entity_id: int, component_name: String) -> bool:
	if not entities.has(entity_id):
		return false
	
	if not entities[entity_id]["components"].has(component_name):
		return false
	
	var component = entities[entity_id]["components"][component_name]
	if component != null:
		component.queue_free()
	
	entities[entity_id]["components"].erase(component_name)
	component_removed.emit(entity_id, component_name)
	
	return true


## Get a component from an entity
func get_component(entity_id: int, component_name: String):
	if not entities.has(entity_id):
		return null
	
	if not entities[entity_id]["components"].has(component_name):
		return null
	
	return entities[entity_id]["components"][component_name]


## Check if an entity has a component
func has_component(entity_id: int, component_name: String) -> bool:
	if not entities.has(entity_id):
		return false
	return entities[entity_id]["components"].has(component_name)


## Add a system to the ECS
func add_system(system: ECSSystem) -> void:
	systems.append(system)
	system.set_ecs_manager(self)


## Remove a system from the ECS
func remove_system(system: ECSSystem) -> void:
	systems.erase(system)


## Update all systems
func update(delta: float) -> void:
	for system in systems:
		if system.enabled:
			system.update(delta)


## Get all entities with a specific component
func get_entities_with_component(component_name: String) -> Array:
	var result: Array = []
	for entity_id in entities:
		if has_component(entity_id, component_name):
			result.append(entity_id)
	return result


## Get all entities with multiple components (AND query)
func get_entities_with_components(component_names: Array) -> Array:
	var result: Array = []
	for entity_id in entities:
		var has_all: bool = true
		for component_name in component_names:
			if not has_component(entity_id, component_name):
				has_all = false
				break
		if has_all:
			result.append(entity_id)
	return result


## Get all entities with any of the components (OR query)
func get_entities_with_any_component(component_names: Array) -> Array:
	var result: Array = []
	for entity_id in entities:
		for component_name in component_names:
			if has_component(entity_id, component_name):
				result.append(entity_id)
				break
	return result


## Clear all entities and systems
func clear() -> void:
	for entity_id in entities.keys():
		destroy_entity(entity_id)
	
	systems.clear()
	next_entity_id = 1
	entity_count = 0


## Save entity state to dictionary
func save_entity(entity_id: int) -> Dictionary:
	if not entities.has(entity_id):
		return {}
	
	var data: Dictionary = {
		"id": entity_id,
		"active": entities[entity_id]["active"],
		"tags": entities[entity_id]["tags"],
		"components": {}
	}
	
	for component_name in entities[entity_id]["components"]:
		var component = entities[entity_id]["components"][component_name]
		if component.has_method("serialize"):
			data["components"][component_name] = component.serialize()
		else:
			data["components"][component_name] = null
	
	return data


## Load entity state from dictionary
func load_entity(data: Dictionary) -> int:
	var entity_id: int = create_entity()
	
	if data.has("active"):
		entities[entity_id]["active"] = data["active"]
	
	if data.has("tags"):
		entities[entity_id]["tags"] = data["tags"].duplicate()
	
	if data.has("components"):
		for component_name in data["components"]:
			add_component(entity_id, component_name)
			var component = get_component(entity_id, component_name)
			if component != null and component.has_method("deserialize"):
				component.deserialize(data["components"][component_name])
	
	return entity_id
