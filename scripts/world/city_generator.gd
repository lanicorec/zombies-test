class_name CityGenerator
extends Node

## Procedural City Generator
## Creates a city with buildings, streets, and spawn points

# City parameters
@export var city_size: Vector2 = Vector2(1000, 1000)
@export var block_size: Vector2 = Vector2(100, 100)
@export var street_width: float = 20.0
@export var building_min_size: Vector2 = Vector2(20, 20)
@export var building_max_size: Vector2 = Vector2(50, 50)
@export var building_min_height: float = 5.0
@export var building_max_height: float = 20.0

# Spawn parameters
@export var zombie_spawn_points: Array = []
@export var survivor_spawn_points: Array = []
@export var player_spawn_point: Vector3 = Vector3.ZERO
@export var supply_drop_points: Array = []

# Navigation
@export var navigation_mesh: NavigationServer3D = null

# Generated city data
var buildings: Array = []
var streets: Array = []
var spawn_zones: Array = []

# Scene instances
var city_root: Node3D = null

# Signals
signal city_generated()
signal building_created(building_data: Dictionary)
signal spawn_point_created(point_type: String, position: Vector3)


func _ready() -> void:
	navigation_mesh = NavigationServer3D
	city_root = Node3D.new()
	city_root.name = "City"
	add_child(city_root)
	
	# Generate the city
	generate_city()


## Generate the entire city
func generate_city() -> void:
	# Clear existing city
	clear_city()
	
	# Generate grid-based city
	generate_grid_city()
	
	# Generate spawn points
	generate_spawn_points()
	
	# Generate navigation mesh
	generate_navigation()
	
	city_generated.emit()


## Clear the existing city
func clear_city() -> void:
	if city_root != null:
		for child in city_root.get_children():
			child.queue_free()
	
	buildings.clear()
	streets.clear()
	spawn_zones.clear()
	zombie_spawn_points.clear()
	survivor_spawn_points.clear()
	supply_drop_points.clear()


## Generate a grid-based city layout
func generate_grid_city() -> void:
	var num_blocks_x: int = int(city_size.x / block_size.x)
	var num_blocks_y: int = int(city_size.y / block_size.y)
	
	# Generate buildings in each block
	for x in range(num_blocks_x):
		for y in range(num_blocks_y):
			# Calculate block position
			var block_pos_x: float = x * block_size.x
			var block_pos_y: float = y * block_size.y
			
			# Randomly decide to place a building
			if randf() > 0.3:  # 70% chance of building
				# Generate building size
				var building_width: float = randf_range(building_min_size.x, building_max_size.x)
				var building_depth: float = randf_range(building_min_size.y, building_max_size.y)
				var building_height: float = randf_range(building_min_height, building_max_height)
				
				# Position building within block
				var building_pos_x: float = block_pos_x + (block_size.x - building_width) / 2
				var building_pos_y: float = block_pos_y + (block_size.y - building_depth) / 2
				
				# Create building
				var building_data: Dictionary = {
					"position": Vector3(building_pos_x, 0, building_pos_y),
					"size": Vector3(building_width, building_height, building_depth),
					"type": get_random_building_type(),
					"has_doors": randi() % 2 == 0,
					"has_windows": randi() % 2 == 0,
					"num_floors": int(building_height / 3.0)
				}
				
				var building_node = create_building(building_data)
				if building_node != null:
					city_root.add_child(building_node)
					buildings.append(building_data)
					building_created.emit(building_data)
			
			# Create streets around buildings
			create_streets(x, y, num_blocks_x, num_blocks_y)


## Create streets between blocks
func create_streets(x: int, y: int, num_blocks_x: int, num_blocks_y: int) -> void:
	# Horizontal streets
	if y < num_blocks_y - 1:
		var street_pos_x: float = x * block_size.x
		var street_pos_y: float = (y + 1) * block_size.y - street_width / 2
		var street_size: Vector3 = Vector3(block_size.x, 0.1, street_width)
		
		var street_data: Dictionary = {
			"position": Vector3(street_pos_x, 0, street_pos_y),
			"size": street_size,
			"direction": "horizontal"
		}
		streets.append(street_data)
		
		# Create street mesh
		var street_node = create_street(street_data)
		if street_node != null:
			city_root.add_child(street_node)
	
	# Vertical streets
	if x < num_blocks_x - 1:
		var street_pos_x: float = (x + 1) * block_size.x - street_width / 2
		var street_pos_y: float = y * block_size.y
		var street_size: Vector3 = Vector3(street_width, 0.1, block_size.y)
		
		var street_data: Dictionary = {
			"position": Vector3(street_pos_x, 0, street_pos_y),
			"size": street_size,
			"direction": "vertical"
		}
		streets.append(street_data)
		
		# Create street mesh
		var street_node = create_street(street_data)
		if street_node != null:
			city_root.add_child(street_node)


## Generate spawn points for zombies, survivors, and supplies
func generate_spawn_points() -> void:
	# Player spawn point (center of city)
	player_spawn_point = Vector3(city_size.x / 2, 0, city_size.y / 2)
	spawn_point_created.emit("player", player_spawn_point)
	
	# Zombie spawn points (around edges of city)
	for i in range(20):
		var angle: float = randf() * TAU
		var radius: float = randf_range(city_size.x * 0.3, city_size.x * 0.5)
		var spawn_pos: Vector3 = Vector3(
			city_size.x / 2 + cos(angle) * radius,
			0,
			city_size.y / 2 + sin(angle) * radius
		)
		
		# Check if spawn point is on a street or in a building
		if not is_position_in_building(spawn_pos) and is_position_on_street(spawn_pos):
			zombie_spawn_points.append(spawn_pos)
			spawn_point_created.emit("zombie", spawn_pos)
	
	# Survivor spawn points (near buildings)
	for i in range(5):
		if buildings.size() > 0:
			var building_index: int = randi() % buildings.size()
			var building: Dictionary = buildings[building_index]
			
			# Spawn near building entrance
			var spawn_offset: Vector3 = Vector3(
				randf_range(-10, 10),
				0,
				randf_range(-10, 10)
			)
			var spawn_pos: Vector3 = building["position"] + spawn_offset
			
			survivor_spawn_points.append(spawn_pos)
			spawn_point_created.emit("survivor", spawn_pos)
	
	# Supply drop points (open areas)
	for i in range(3):
		var spawn_pos: Vector3 = Vector3(
			randf_range(city_size.x * 0.2, city_size.x * 0.8),
			0,
			randf_range(city_size.y * 0.2, city_size.y * 0.8)
		)
		
		if not is_position_in_building(spawn_pos) and not is_position_on_street(spawn_pos):
			supply_drop_points.append(spawn_pos)
			spawn_point_created.emit("supply", spawn_pos)


## Generate navigation mesh for AI pathfinding
func generate_navigation() -> void:
	if navigation_mesh == null:
		return
	
	# Create navigation mesh from city geometry
	# This is a simplified version - in a real implementation, this would
	# use the actual NavigationServer3D API
	
	var nav_mesh_rid = navigation_mesh.map_create()
	
	# Add walkable areas (streets and open spaces)
	for street in streets:
		var nav_polygon = PackedVector3Array()
		var half_size = street["size"] / 2
		
		# Create a simple rectangle polygon for the street
		nav_polygon.append(Vector3(-half_size.x, 0, -half_size.z))
		nav_polygon.append(Vector3(half_size.x, 0, -half_size.z))
		nav_polygon.append(Vector3(half_size.x, 0, half_size.z))
		nav_polygon.append(Vector3(-half_size.x, 0, half_size.z))
		
		# Add polygon to navigation mesh
		# navigation_mesh.polygon_add(nav_mesh_rid, nav_polygon)
	
	# Set navigation mesh active
	# navigation_mesh.active_set(nav_mesh_rid, true)


## Create a building mesh
func create_building(building_data: Dictionary) -> Node3D:
	var building_node = Node3D.new()
	building_node.name = "Building_%d" % buildings.size()
	
	# Create building mesh
	var mesh_instance = MeshInstance3D.new()
	mesh_instance.name = "Mesh"
	
	# Create a box mesh for the building
	var box_mesh = BoxMesh3D.new()
	box_mesh.size = building_data["size"]
	mesh_instance.mesh = box_mesh
	
	# Create material
	var material = StandardMaterial3D.new()
	material.albedo_color = get_building_color(building_data["type"])
	mesh_instance.material_override = material
	
	building_node.add_child(mesh_instance)
	
	# Position the building
	building_node.position = building_data["position"]
	
	# Add collision
	var collision = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = building_data["size"]
	collision.shape = box_shape
	building_node.add_child(collision)
	
	# Add doors if needed
	if building_data.get("has_doors", false):
		add_doors(building_node, building_data)
	
	# Add windows if needed
	if building_data.get("has_windows", false):
		add_windows(building_node, building_data)
	
	return building_node


## Create a street mesh
func create_street(street_data: Dictionary) -> Node3D:
	var street_node = Node3D.new()
	street_node.name = "Street_%d" % streets.size()
	
	# Create street mesh
	var mesh_instance = MeshInstance3D.new()
	mesh_instance.name = "Mesh"
	
	# Create a box mesh for the street
	var box_mesh = BoxMesh3D.new()
	box_mesh.size = street_data["size"]
	mesh_instance.mesh = box_mesh
	
	# Create material (dark gray for asphalt)
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.2, 0.2, 0.2)
	mesh_instance.material_override = material
	
	street_node.add_child(mesh_instance)
	
	# Position the street
	street_node.position = street_data["position"]
	
	# Add collision
	var collision = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = street_data["size"]
	collision.shape = box_shape
	street_node.add_child(collision)
	
	return street_node


## Add doors to a building
func add_doors(building_node: Node3D, building_data: Dictionary) -> void:
	# Add doors on each side based on building size
	var size = building_data["size"]
	
	# Front door
	if size.z > 10:
		var door_node = Node3D.new()
		door_node.name = "Door_Front"
		door_node.position = Vector3(0, 0, size.z / 2 + 0.1)
		
		var door_mesh = BoxMesh3D.new()
		door_mesh.size = Vector3(2, 3, 0.2)
		var door_instance = MeshInstance3D.new()
		door_instance.mesh = door_mesh
		
		var door_material = StandardMaterial3D.new()
		door_material.albedo_color = Color(0.5, 0.3, 0.1)  # Wood color
		door_instance.material_override = door_material
		
		door_node.add_child(door_instance)
		building_node.add_child(door_node)


## Add windows to a building
func add_windows(building_node: Node3D, building_data: Dictionary) -> void:
	var size = building_data["size"]
	var num_floors = building_data.get("num_floors", 1)
	
	# Add windows on each floor
	for floor in range(num_floors):
		var floor_height: float = (floor + 0.5) * 3.0
		
		# Windows on each wall
		for wall in range(4):
			var num_windows: int = int(size.x / 5) if wall % 2 == 0 else int(size.z / 5)
			
			for i in range(num_windows):
				var window_node = Node3D.new()
				window_node.name = "Window_%d_%d_%d" % [floor, wall, i]
				
				# Position window based on wall
				match wall:
					0:  # Front wall
						window_node.position = Vector3(
							-size.x / 2 + (i + 0.5) * (size.x / num_windows),
							floor_height,
							size.z / 2 + 0.1
						)
						window_node.rotation_degrees = Vector3(0, 0, 0)
					1:  # Right wall
						window_node.position = Vector3(
							size.x / 2 + 0.1,
							floor_height,
							-size.z / 2 + (i + 0.5) * (size.z / num_windows)
						)
						window_node.rotation_degrees = Vector3(0, 90, 0)
					2:  # Back wall
						window_node.position = Vector3(
							-size.x / 2 + (i + 0.5) * (size.x / num_windows),
							floor_height,
							-size.z / 2 - 0.1
						)
						window_node.rotation_degrees = Vector3(0, 180, 0)
					3:  # Left wall
						window_node.position = Vector3(
							-size.x / 2 - 0.1,
							floor_height,
							-size.z / 2 + (i + 0.5) * (size.z / num_windows)
						)
						window_node.rotation_degrees = Vector3(0, -90, 0)
				
				var window_mesh = BoxMesh3D.new()
				window_mesh.size = Vector3(1, 1, 0.1)
				var window_instance = MeshInstance3D.new()
				window_instance.mesh = window_mesh
				
				var window_material = StandardMaterial3D.new()
				window_material.albedo_color = Color(0.7, 0.8, 0.9)  # Glass color
				window_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				window_material.albedo_alpha = 0.5
				window_instance.material_override = window_material
				
				window_node.add_child(window_instance)
				building_node.add_child(window_node)


## Get a random building type
func get_random_building_type() -> String:
	var types = ["residential", "commercial", "industrial", "office", "apartment"]
	return types[randi() % types.size()]


## Get building color based on type
func get_building_color(building_type: String) -> Color:
	match building_type:
		"residential":
			return Color(0.8, 0.6, 0.5)  # Beige
		"commercial":
			return Color(0.7, 0.7, 0.7)  # Gray
		"industrial":
			return Color(0.5, 0.5, 0.5)  # Dark gray
		"office":
			return Color(0.6, 0.7, 0.8)  # Blue-gray
		"apartment":
			return Color(0.9, 0.8, 0.7)  # Light beige
		_:
			return Color(0.7, 0.7, 0.7)


## Check if a position is inside a building
func is_position_in_building(position: Vector3) -> bool:
	for building in buildings:
		var building_pos = building["position"]
		var building_size = building["size"]
		
		var half_size = building_size / 2
		
		if (position.x >= building_pos.x - half_size.x and 
		    position.x <= building_pos.x + half_size.x and
		    position.z >= building_pos.z - half_size.z and
		    position.z <= building_pos.z + half_size.z):
			return true
	
	return false


## Check if a position is on a street
func is_position_on_street(position: Vector3) -> bool:
	for street in streets:
		var street_pos = street["position"]
		var street_size = street["size"]
		
		var half_size = street_size / 2
		
		if (position.x >= street_pos.x - half_size.x and 
		    position.x <= street_pos.x + half_size.x and
		    position.z >= street_pos.z - half_size.z and
		    position.z <= street_pos.z + half_size.z):
			return true
	
	return false


## Get a random zombie spawn point
func get_random_zombie_spawn() -> Vector3:
	if zombie_spawn_points.size() > 0:
		return zombie_spawn_points[randi() % zombie_spawn_points.size()]
	return player_spawn_point + Vector3(randf_range(-20, 20), 0, randf_range(-20, 20))


## Get a random survivor spawn point
func get_random_survivor_spawn() -> Vector3:
	if survivor_spawn_points.size() > 0:
		return survivor_spawn_points[randi() % survivor_spawn_points.size()]
	return player_spawn_point + Vector3(randf_range(-10, 10), 0, randf_range(-10, 10))


## Get a random supply drop point
func get_random_supply_drop() -> Vector3:
	if supply_drop_points.size() > 0:
		return supply_drop_points[randi() % supply_drop_points.size()]
	return player_spawn_point + Vector3(randf_range(-15, 15), 0, randf_range(-15, 15))
