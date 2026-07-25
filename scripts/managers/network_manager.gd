class_name NetworkManager
extends Node

## Network Manager - Handles multiplayer networking

# Network mode
@export enum NetworkMode { NONE, CLIENT, SERVER, PEER }
@export var network_mode: NetworkMode = NetworkMode.NONE

# Network settings
@export var server_port: int = 9050
@export var max_players: int = 4
@export var server_name: String = "Zombie Survival Server"
@export var server_password: String = ""

# Network references
var multiplayer: MultiplayerAPI = null
var enet: ENetMultiplayerPeer = null
var peer: MultiplayerPeer = null

# Player data
@export var players: Dictionary = {}
@export var local_player_id: int = 1

# Connection state
@export var is_connected: bool = false
@export var is_server: bool = false

# Network statistics
@export var ping: int = 0
@export var packet_loss: float = 0.0

# Signals
signal connection_established()
signal connection_failed(error: String)
signal connection_lost()
signal player_connected(player_id: int, player_data: Dictionary)
signal player_disconnected(player_id: int)
signal server_started()
signal server_stopped()
signal client_connected()
signal client_disconnected()
signal data_received(from_id: int, data: Dictionary)
signal rpc_received(from_id: int, method: String, args: Array)


func _ready() -> void:
	multiplayer = get_multiplayer()
	
	# Connect to multiplayer signals
	if multiplayer != null:
		multiplayer.connected_to_server.connect(_on_connected_to_server)
		multiplayer.connection_failed.connect(_on_connection_failed)
		multiplayer.server_disconnected.connect(_on_server_disconnected)
		multiplayer.peer_connected.connect(_on_peer_connected)
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)


## Start as server
func start_server(port: int = -1, max_players_param: int = -1) -> bool:
	if network_mode != NetworkMode.NONE:
		return false
	
	if port == -1:
		port = server_port
	if max_players_param == -1:
		max_players_param = max_players
	
	# Create ENet peer
	enet = ENetMultiplayerPeer.new()
	
	# Configure peer
	var error = enet.create_server(port, max_players_param)
	
	if error != OK:
		push_error("Failed to create server: %s" % error)
		return false
	
	# Initialize multiplayer
	multiplayer.multiplayer_peer = enet
	
	# Set network mode
	network_mode = NetworkMode.SERVER
	is_server = true
	is_connected = true
	
	# Add local player
	add_local_player()
	
	server_started.emit()
	return true


## Connect to server
func connect_to_server(ip: String, port: int = -1, password: String = "") -> bool:
	if network_mode != NetworkMode.NONE:
		return false
	
	if port == -1:
		port = server_port
	
	# Create ENet peer
	enet = ENetMultiplayerPeer.new()
	
	# Configure peer
	var error = enet.create_client(ip, port)
	
	if error != OK:
		push_error("Failed to connect to server: %s" % error)
		connection_failed.emit(error)
		return false
	
	# Initialize multiplayer
	multiplayer.multiplayer_peer = enet
	
	# Set network mode
	network_mode = NetworkMode.CLIENT
	is_server = false
	
	# Will be set to true when connected
	
	return true


## Disconnect
func disconnect() -> void:
	if network_mode == NetworkMode.NONE:
		return
	
	if enet != null:
		if is_server:
			enet.close()
		else:
			multiplayer.multiplayer_peer = null
			enet.close()
	
	# Reset state
	network_mode = NetworkMode.NONE
	is_connected = false
	is_server = false
	players.clear()
	
	if is_server:
		server_stopped.emit()
	else:
		client_disconnected.emit()
	connection_lost.emit()


## Add local player
func add_local_player() -> void:
	var player_data: Dictionary = {
		"id": local_player_id,
		"name": "Player %d" % local_player_id,
		"is_local": true,
		"team": "players",
		"entity_id": -1
	}
	
	players[local_player_id] = player_data
	
	# Create entity for local player
	create_player_entity(local_player_id, player_data)


## Create player entity
func create_player_entity(player_id: int, player_data: Dictionary) -> int:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return -1
	
	# Create entity
	var entity_id = ecs.create_entity()
	
	# Add components
	ecs.add_component(entity_id, "Transform")
	ecs.add_component(entity_id, "Health")
	ecs.add_component(entity_id, "Movement")
	ecs.add_component(entity_id, "Collision")
	ecs.add_component(entity_id, "Render")
	ecs.add_component(entity_id, "Animation")
	ecs.add_component(entity_id, "Team")
	ecs.add_component(entity_id, "Weapon")
	ecs.add_component(entity_id, "Ammo")
	ecs.add_component(entity_id, "Inventory")
	ecs.add_component(entity_id, "Network")
	
	# Configure team
	var team = ecs.get_component(entity_id, "Team")
	if team != null:
		team.team_name = player_data.get("team", "players")
		team.is_player = true
	
	# Configure network component
	var network = ecs.get_component(entity_id, "Network")
	if network != null:
		network.player_id = player_id
		network.is_local = player_data.get("is_local", false)
	
	# Store entity ID in player data
	player_data["entity_id"] = entity_id
	
	return entity_id


## Send data to all players
func send_data_to_all(data: Dictionary, reliable: bool = true) -> void:
	if network_mode == NetworkMode.NONE:
		return
	
	if network_mode == NetworkMode.SERVER:
		# Server sends to all peers
		for peer_id in multiplayer.get_peers():
			multiplayer.send(peer_id, data, reliable)
	elif network_mode == NetworkMode.CLIENT:
		# Client sends to server
		multiplayer.send(1, data, reliable)


## Send data to specific player
func send_data_to_player(player_id: int, data: Dictionary, reliable: bool = true) -> void:
	if network_mode == NetworkMode.NONE:
		return
	
	if network_mode == NetworkMode.SERVER:
		# Server can send directly to peer
		multiplayer.send(player_id, data, reliable)
	elif network_mode == NetworkMode.CLIENT and player_id == 1:
		# Client can send to server
		multiplayer.send(1, data, reliable)


## Send RPC to all
func rpc_all(method: String, ...args) -> void:
	if network_mode == NetworkMode.NONE:
		return
	
	var data: Dictionary = {
		"type": "rpc",
		"method": method,
		"args": args
	}
	
	send_data_to_all(data)


## Send RPC to specific player
func rpc_player(player_id: int, method: String, ...args) -> void:
	if network_mode == NetworkMode.NONE:
		return
	
	var data: Dictionary = {
		"type": "rpc",
		"method": method,
		"args": args
	}
	
	send_data_to_player(player_id, data)


## Call RPC on local player
func call_rpc(method: String, ...args) -> void:
	# This would be called when receiving an RPC
	var target = get_node_or_null("/root")
	if target != null and target.has_method(method):
		target.call(method, args)


## Sync entity to network
func sync_entity(entity_id: int, force: bool = false) -> void:
	if network_mode == NetworkMode.NONE:
		return
	
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	# Get entity data
	var entity_data = ecs.save_entity(entity_id)
	
	# Add sync type
	entity_data["type"] = "entity_sync"
	entity_data["entity_id"] = entity_id
	
	# Send to all
	send_data_to_all(entity_data)


## Sync all entities
func sync_all_entities() -> void:
	if network_mode == NetworkMode.NONE:
		return
	
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	# Get all entities
	for entity_id in ecs.entities:
		sync_entity(entity_id)


## Get player by ID
func get_player(player_id: int) -> Dictionary:
	if players.has(player_id):
		return players[player_id]
	return {}


## Get local player
func get_local_player() -> Dictionary:
	return get_player(local_player_id)


## Get all players
func get_all_players() -> Array:
	return players.values()


## Get player count
func get_player_count() -> int:
	return players.size()


## Check if player exists
func has_player(player_id: int) -> bool:
	return players.has(player_id)


## Update network statistics
func update_stats() -> void:
	if network_mode == NetworkMode.NONE:
		return
	
	if multiplayer != null:
		ping = multiplayer.get_ping()
		packet_loss = multiplayer.get_packet_loss()


## Connection callbacks
func _on_connected_to_server() -> void:
	network_mode = NetworkMode.CLIENT
	is_connected = true
	connection_established.emit()


func _on_connection_failed(error: int) -> void:
	var error_msg = "Unknown error"
	match error:
		MultiplayerPeer.CONNECTION_ERROR_CANT_RESOLVE_HOST:
			error_msg = "Cannot resolve host"
		MultiplayerPeer.CONNECTION_ERROR_CANT_CONNECT:
			error_msg = "Cannot connect to host"
		MultiplayerPeer.CONNECTION_ERROR_CONNECTION_REFUSED:
			error_msg = "Connection refused"
		MultiplayerPeer.CONNECTION_ERROR_TIMEOUT:
			error_msg = "Connection timeout"
		_:
			error_msg = "Connection failed with code: %d" % error
	
	connection_failed.emit(error_msg)


func _on_server_disconnected() -> void:
	network_mode = NetworkMode.NONE
	is_connected = false
	is_server = false
	players.clear()
	connection_lost.emit()
	client_disconnected.emit()


func _on_peer_connected(peer_id: int) -> void:
	# Add player
	var player_data: Dictionary = {
		"id": peer_id,
		"name": "Player %d" % peer_id,
		"is_local": false,
		"team": "players",
		"entity_id": -1
	}
	
	players[peer_id] = player_data
	
	# Create entity for this player
	create_player_entity(peer_id, player_data)
	
	# Notify
	player_connected.emit(peer_id, player_data)
	
	# Send current game state to new player
	sync_all_entities()


func _on_peer_disconnected(peer_id: int) -> void:
	# Remove player
	if players.has(peer_id):
		var player_data = players[peer_id]
		
		# Remove player entity
		var ecs = get_node_or_null("/root/ECS")
		if ecs != null and player_data.has("entity_id"):
			ecs.destroy_entity(player_data["entity_id"])
		
		players.erase(peer_id)
		player_disconnected.emit(peer_id)


## Process incoming data
func _process_incoming_data(from_id: int, data: Dictionary) -> void:
	if not data.has("type"):
		return
	
	match data["type"]:
		"entity_sync":
			process_entity_sync(data)
			
		"rpc":
			process_rpc(from_id, data)
			
		_:
			data_received.emit(from_id, data)


## Process entity sync
func process_entity_sync(data: Dictionary) -> void:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	var entity_id = data.get("entity_id", -1)
	
	# Check if entity exists
	if ecs.entities.has(entity_id):
		# Update existing entity
		apply_entity_data(entity_id, data)
	else:
		# Create new entity
		entity_id = ecs.create_entity()
		apply_entity_data(entity_id, data)


## Apply entity data
func apply_entity_data(entity_id: int, data: Dictionary) -> void:
	var ecs = get_node_or_null("/root/ECS")
	if ecs == null:
		return
	
	# Remove type and entity_id from data
	var entity_data = data.duplicate()
	entity_data.erase("type")
	entity_data.erase("entity_id")
	
	# Load or update entity
	if ecs.entities.has(entity_id):
		# Update existing entity components
		for component_name in entity_data.get("components", {}):
			var component_data = entity_data["components"][component_name]
			var component = ecs.get_component(entity_id, component_name)
			if component != null and component.has_method("deserialize"):
				component.deserialize(component_data)
	else:
		# Create new entity from data
		ecs.load_entity(entity_data)


## Process RPC
func process_rpc(from_id: int, data: Dictionary) -> void:
	var method = data.get("method", "")
	var args = data.get("args", [])
	
	# Call the method
	var target = get_node_or_null("/root")
	if target != null and target.has_method(method):
		target.call(method, args)
	
	rpc_received.emit(from_id, method, args)
