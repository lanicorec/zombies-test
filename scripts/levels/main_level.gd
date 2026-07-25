extends Node3D

## Main Level Controller

# References
@onready var player: CharacterBody3D = $Player
@onready var camera: Camera3D = $Camera

# ECS reference
@onready var ecs: ECSManager = get_node_or_null("/root/ECS")

# Game manager reference
@onready var game_manager: GameManager = get_node_or_null("/root/GameManager")

# Round manager reference
@onready var round_manager: RoundManager = get_node_or_null("/root/RoundManager")

# City generator reference
@onready var city_generator: CityGenerator = get_node_or_null("/root/CityGenerator")


func _ready() -> void:
	# Initialize level
	initialize_level()


## Initialize the level
func initialize_level() -> void:
	# Create player entity using ECS
	create_player_entity()
	
	# Generate city
	if city_generator != null:
		city_generator.generate_city()
	
	# Set up camera
	setup_camera()


## Create player entity using ECS
func create_player_entity() -> void:
	if ecs == null:
		return
	
	# Create entity
	var player_id = ecs.create_entity()
	
	# Add components
	ecs.add_component(player_id, "Transform", Vector3(0, 0, 0))
	ecs.add_component(player_id, "Health", 100.0)
	ecs.add_component(player_id, "Movement")
	ecs.add_component(player_id, "Collision")
	ecs.add_component(player_id, "Render")
	ecs.add_component(player_id, "Animation")
	ecs.add_component(player_id, "Team")
	ecs.add_component(player_id, "Weapon")
	ecs.add_component(player_id, "Ammo")
	ecs.add_component(player_id, "Inventory")
	
	# Configure components
	var transform = ecs.get_component(player_id, "Transform")
	if transform != null:
		transform.position = Vector3(0, 0, 0)
	
	var health = ecs.get_component(player_id, "Health")
	if health != null:
		health.max_health = 100.0
		health.current_health = 100.0
		health.armor = 0.0
	
	var movement = ecs.get_component(player_id, "Movement")
	if movement != null:
		movement.move_speed = 5.0
		movement.sprint_speed = 8.0
		movement.crouch_speed = 2.5
		movement.jump_force = 5.0
		movement.can_jump = true
		movement.is_grounded = true
	
	var collision = ecs.get_component(player_id, "Collision")
	if collision != null:
		collision.shape_type = CollisionComponent.CollisionShapeType.CAPSULE
		collision.radius = 0.5
		collision.height = 1.8
		collision.collision_layer = 1  # Player layer
		collision.collision_mask = 2 | 4  # Collide with zombies and world
	
	var team = ecs.get_component(player_id, "Team")
	if team != null:
		team.team_name = "players"
		team.is_player = true
	
	var weapon = ecs.get_component(player_id, "Weapon")
	if weapon != null:
		weapon.weapon_type = WeaponComponent.WeaponType.PISTOL
		weapon.current_ammo = 12
		weapon.current_reserve = 100
	
	var ammo = ecs.get_component(player_id, "Ammo")
	if ammo != null:
		ammo.current_ammo["pistol"] = 12
		ammo.current_reserve["pistol"] = 100
	
	var inventory = ecs.get_component(player_id, "Inventory")
	if inventory != null:
		# Add starting weapon
		var pistol = {
			"type": "weapon",
			"name": "Pistol",
			"weapon_type": "pistol",
			"damage": 20.0,
			"fire_rate": 3.0,
			"weight": 2.0
		}
		inventory.add_item(pistol)
		inventory.equip_weapon(0)
	
	# Set player entity in game manager
	if game_manager != null:
		game_manager.set_player(player_id)


## Setup camera
func setup_camera() -> void:
	if camera != null:
		camera.make_current()


func _process(delta: float) -> void:
	# Update player movement from input
	update_player_movement(delta)
	
	# Update camera
	update_camera(delta)


## Update player movement from input
func update_player_movement(delta: float) -> void:
	if ecs == null:
		return
	
	var player_id = game_manager.get_player()
	if player_id == -1:
		return
	
	var movement = ecs.get_component(player_id, "Movement")
	var transform = ecs.get_component(player_id, "Transform")
	
	if movement == null or transform == null:
		return
	
	# Get input
	var input_dir = Vector3.ZERO
	input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.z = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	
	# Normalize input
	if input_dir.length_squared() > 0.01:
		input_dir = input_dir.normalized()
	
	# Set movement direction
	movement.set_direction(input_dir)
	
	# Handle jumping
	if Input.is_action_just_pressed("jump") and movement.is_grounded:
		movement.jump()
	
	# Handle sprinting
	movement.set_sprinting(Input.is_action_pressed("sprint"))
	
	# Handle crouching
	movement.set_crouching(Input.is_action_pressed("crouch"))
	
	# Handle firing
	if Input.is_action_pressed("shoot"):
		var weapon = ecs.get_component(player_id, "Weapon")
		if weapon != null:
			weapon.fire()
	
	# Handle reloading
	if Input.is_action_just_pressed("reload"):
		var weapon = ecs.get_component(player_id, "Weapon")
		if weapon != null:
			weapon.reload()


## Update camera
func update_camera(delta: float) -> void:
	if camera == null:
		return
	
	# Simple camera follow for now
	# In a real implementation, this would be a proper third-person or first-person camera
	var player_id = game_manager.get_player()
	if player_id == -1:
		return
	
	var transform = ecs.get_component(player_id, "Transform")
	if transform != null:
		# Camera follows player with offset
		camera.position = transform.position + Vector3(0, 2, 5)
		camera.look_at(transform.position + Vector3(0, 1, 0))
