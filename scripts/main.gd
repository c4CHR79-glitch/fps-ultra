extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const DESTRUCTIBLE_SCRIPT = preload("res://scripts/destructible.gd")
const NET_PORT := 2456
const MAX_PLAYERS := 8

var player: CharacterBody3D
var score := 0
var map_index := 0
var score_label: Label
var health_label: Label
var stamina_label: Label
var ammo_label: Label
var map_label: Label
var message_label: Label
var network_status: Label
var ip_input: LineEdit
var avatars: Dictionary = {}
var last_peer_positions: Dictionary = {}
var last_shot_times: Dictionary = {}
var map_names := ["Zone industrielle", "Village en ruines", "Base militaire"]
var enemy_positions := [Vector3(-7, 0, -8), Vector3(7, 0, -13), Vector3(-3, 0, -20), Vector3(10, 0, -25)]
var enemy_sync_timer := 0.0

func _ready() -> void:
	_setup_world()
	_build_map()
	_spawn_player()
	_spawn_enemies()
	_setup_hud()
	_setup_network_ui()
	_update_hud(100.0, 100.0, 30, 120, "Fusil")
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		if multiplayer.is_server() or not multiplayer.has_multiplayer_peer():
			_next_map()
		else:
			_request_next_map.rpc_id(1)

func _process(delta: float) -> void:
	if not multiplayer.has_multiplayer_peer() or not is_instance_valid(player):
		return
	player.network_sync_timer += delta
	if player.network_sync_timer >= 0.08:
		player.network_sync_timer = 0.0
		_submit_position(multiplayer.get_unique_id(), player.global_position, player.rotation.y, player.is_crouching)
	if multiplayer.is_server():
		enemy_sync_timer += delta
		if enemy_sync_timer >= 0.1:
			enemy_sync_timer = 0.0
			_broadcast_enemy_states()

func _setup_world() -> void:
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.055, 0.075, 0.095)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.56, 0.68)
	environment.ambient_light_energy = 0.65
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.32, 0.39, 0.46)
	environment.fog_density = 0.006
	environment_node.environment = environment
	add_child(environment_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_color = Color(0.88, 0.91, 1.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _build_map() -> void:
	for old_piece in get_tree().get_nodes_in_group("map_geometry"):
		old_piece.queue_free()
	_add_box("Sol", Vector3(36, 0.4, 44), Vector3(0, -0.2, -8), Color(0.20, 0.23, 0.24))
	_add_box("Mur arrière", Vector3(36, 5, 0.5), Vector3(0, 2.5, -30), Color(0.24, 0.27, 0.28))
	_add_box("Mur gauche", Vector3(0.5, 5, 44), Vector3(-18, 2.5, -8), Color(0.24, 0.27, 0.28))
	_add_box("Mur droit", Vector3(0.5, 5, 44), Vector3(18, 2.5, -8), Color(0.24, 0.27, 0.28))
	_add_box("Mur avant", Vector3(36, 5, 0.5), Vector3(0, 2.5, 14), Color(0.24, 0.27, 0.28))
	match map_index:
		0:
			_add_box("Couverture béton A", Vector3(4, 1.15, 1), Vector3(-5, 0.575, -4), Color(0.36, 0.37, 0.34))
			_add_box("Couverture béton B", Vector3(1, 1.15, 4), Vector3(5, 0.575, -8), Color(0.36, 0.37, 0.34))
			_add_box("Caisse destructible A", Vector3(1.6, 1.6, 1.6), Vector3(-9, 0.8, -12), Color(0.42, 0.29, 0.16), true)
			_add_box("Caisse destructible B", Vector3(1.6, 1.6, 1.6), Vector3(9, 0.8, -18), Color(0.42, 0.29, 0.16), true)
			_add_box("Barricade", Vector3(5, 0.8, 0.7), Vector3(0, 0.4, -22), Color(0.38, 0.35, 0.27))
		1:
			_add_box("Mur effondré A", Vector3(5, 1.1, 0.7), Vector3(-5, 0.55, -5), Color(0.40, 0.32, 0.27))
			_add_box("Maison éventrée", Vector3(3.2, 2.5, 2.5), Vector3(6, 1.25, -13), Color(0.32, 0.29, 0.27))
			_add_box("Débris destructibles", Vector3(2, 1, 1.4), Vector3(-8, 0.5, -17), Color(0.43, 0.35, 0.29), true)
			_add_box("Mur effondré B", Vector3(4, 1.0, 0.7), Vector3(1, 0.5, -24), Color(0.40, 0.32, 0.27))
		2:
			_add_box("Conteneur A", Vector3(3, 2.5, 7), Vector3(-7, 1.25, -12), Color(0.17, 0.27, 0.27))
			_add_box("Conteneur B", Vector3(3, 2.5, 7), Vector3(7, 1.25, -21), Color(0.22, 0.29, 0.34))
			_add_box("Barrière", Vector3(5, 1, 0.8), Vector3(0, 0.5, -5), Color(0.34, 0.36, 0.32))
			_add_box("Caisse destructible C", Vector3(1.5, 1.5, 1.5), Vector3(2, 0.75, -16), Color(0.42, 0.29, 0.16), true)
	
func _add_box(object_name: String, size: Vector3, pos: Vector3, tint: Color, destructible := false) -> void:
	var body := StaticBody3D.new()
	body.name = object_name
	body.position = pos
	body.add_to_group("map_geometry")
	if destructible:
		body.set_script(DESTRUCTIBLE_SCRIPT)
	add_child(body)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.88
	mesh.material = material
	mesh_instance.mesh = mesh
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 0, 8)
	add_child(player)
	player.stats_changed.connect(_update_hud)
	player.died.connect(_on_player_died)
	player.shot_requested.connect(_on_local_shot_requested)

func _spawn_enemies() -> void:
	for i in range(enemy_positions.size()):
		var enemy := CharacterBody3D.new()
		enemy.name = "Enemy_%d" % i
		enemy.set_script(ENEMY_SCRIPT)
		enemy.position = enemy_positions[i]
		enemy.add_to_group("enemies")
		add_child(enemy)
		enemy.setup(player)
		enemy.died.connect(_on_enemy_died)

func _setup_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	score_label = _make_label(hud, "Hostiles neutralisés : 0 / 4", Vector2(24, 18), 20)
	health_label = _make_label(hud, "Santé : 100", Vector2(24, 48), 18)
	stamina_label = _make_label(hud, "Endurance : 100%", Vector2(24, 76), 16)
	ammo_label = _make_label(hud, "Fusil   30 / 120", Vector2(24, 108), 18)
	map_label = _make_label(hud, "Carte : " + map_names[map_index] + " (M pour changer)", Vector2(24, 138), 16)
	var controls := _make_label(hud, "ZQSD déplacer | Maj sprinter | Ctrl s'accroupir | Espace sauter | M changer de carte", Vector2(24, -40), 15)
	controls.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	controls.position = Vector2(24, -40)
	var controls2 := _make_label(hud, "Clic gauche tirer | Clic droit viser | R recharger | 1/2 arme | Échap souris", Vector2(24, -18), 14)
	controls2.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	controls2.position = Vector2(24, -18)
	var crosshair := _make_label(hud, "+", Vector2.ZERO, 30)
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-7, -19)
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label = _make_label(hud, "", Vector2.ZERO, 25)
	message_label.set_anchors_preset(Control.PRESET_CENTER)
	message_label.position = Vector2(-210, 45)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.35))

func _setup_network_ui() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.position = Vector2(-300, 18)
	panel.custom_minimum_size = Vector2(280, 0)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "COOP LAN — bots contre joueurs"
	column.add_child(title)
	ip_input = LineEdit.new()
	ip_input.placeholder_text = "IP locale de l'hôte"
	ip_input.text = "127.0.0.1"
	column.add_child(ip_input)
	var host_button := Button.new()
	host_button.text = "Héberger (UDP 2456)"
	host_button.pressed.connect(_host_game)
	column.add_child(host_button)
	var join_button := Button.new()
	join_button.text = "Rejoindre"
	join_button.pressed.connect(_join_game)
	column.add_child(join_button)
	var leave_button := Button.new()
	leave_button.text = "Quitter la partie"
	leave_button.pressed.connect(_leave_game)
	column.add_child(leave_button)
	network_status = Label.new()
	network_status.text = "Solo — ou crée/rejoins une partie LAN"
	column.add_child(network_status)
	add_child(panel)

func _make_label(parent: Node, text: String, pos: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.92, 0.94, 0.95))
	parent.add_child(label)
	return label

func _update_hud(health: float, stamina: float, magazine: int, reserve: int, weapon_name: String) -> void:
	if is_instance_valid(health_label):
		health_label.text = "Santé : %d" % roundi(health)
		stamina_label.text = "Endurance : %d%%" % roundi(stamina)
		ammo_label.text = "%s   %d / %d" % [weapon_name, magazine, reserve]

func _on_local_shot_requested(origin: Vector3, direction: Vector3, damage: float, weapon_index: int) -> void:
	if not multiplayer.has_multiplayer_peer():
		_process_server_shot(multiplayer.get_unique_id(), origin, direction, damage, weapon_index)
	elif multiplayer.is_server():
		_process_server_shot(multiplayer.get_unique_id(), origin, direction, damage, weapon_index)
	else:
		_request_shot.rpc_id(1, origin, direction, weapon_index)
	_emit_shot_effect.rpc(multiplayer.get_unique_id())

@rpc("any_peer", "call_remote", "unreliable")
func _request_shot(origin: Vector3, direction: Vector3, weapon_index: int) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	var damage := 34.0 if weapon_index == 0 else 48.0
	_process_server_shot(sender, origin, direction, damage, weapon_index)
	_emit_shot_effect.rpc(sender)

func _process_server_shot(sender: int, origin: Vector3, direction: Vector3, damage: float, weapon_index: int) -> void:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		return
	if weapon_index < 0 or weapon_index > 1 or direction.length() < 0.9:
		return
	var now := Time.get_ticks_msec() / 1000.0
	var fire_rate := 0.105 if weapon_index == 0 else 0.28
	if now - float(last_shot_times.get(sender, 0.0)) < fire_rate * 0.8:
		return
	last_shot_times[sender] = now
	var shooter_position := player.global_position if sender == multiplayer.get_unique_id() else Vector3(last_peer_positions.get(sender, Vector3.ZERO))
	if origin.distance_to(shooter_position + Vector3.UP * 1.6) > 3.0:
		return
	var ray := PhysicsRayQueryParameters3D.create(origin, origin + direction.normalized() * 100.0)
	if sender == multiplayer.get_unique_id():
		ray.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		return
	var collider: Object = hit.collider
	if collider.is_in_group("enemies") and collider.has_method("take_damage"):
		collider.take_damage(damage)
	elif collider is Node3D and collider.has_method("take_damage") and collider.is_in_group("destructible"):
		collider.take_damage(damage)
		if collider.is_queued_for_deletion():
			_remove_destroyed_object.rpc(str(collider.name))

@rpc("authority", "call_remote", "unreliable")
func _emit_shot_effect(peer_id: int) -> void:
	if peer_id == multiplayer.get_unique_id():
		return
	if avatars.has(peer_id):
		var audio := avatars[peer_id].get_node_or_null("ShotAudio") as AudioStreamPlayer3D
		if audio:
			audio.play()

@rpc("authority", "call_local", "reliable")
func _remove_destroyed_object(object_name: String) -> void:
	var object := get_node_or_null(NodePath(object_name))
	if object:
		object.queue_free()

func _on_enemy_died() -> void:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		return
	score += 1
	_update_score.rpc(score)

@rpc("authority", "call_local", "reliable")
func _update_score(new_score: int) -> void:
	score = new_score
	score_label.text = "Hostiles neutralisés : %d / 4" % score
	if score >= 4:
		message_label.text = "ZONE SÉCURISÉE — R pour rejouer"

func _on_player_died() -> void:
	message_label.text = "MISSION ÉCHOUÉE — R pour recommencer"

func _next_map() -> void:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		return
	map_index = (map_index + 1) % map_names.size()
	_change_map.rpc(map_index)

@rpc("authority", "call_local", "reliable")
func _change_map(new_map: int) -> void:
	map_index = clampi(new_map, 0, map_names.size() - 1)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	for piece in get_tree().get_nodes_in_group("map_geometry"):
		piece.queue_free()
	_build_map()
	_spawn_enemies()
	score = 0
	map_label.text = "Carte : " + map_names[map_index] + " (M pour changer)"
	score_label.text = "Hostiles neutralisés : 0 / 4"
	message_label.text = ""

func _host_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_server(NET_PORT, MAX_PLAYERS)
	if error != OK:
		network_status.text = "Erreur serveur : %s" % error_string(error)
		return
	multiplayer.multiplayer_peer = peer
	network_status.text = "Hôte coop actif — port UDP %d" % NET_PORT
	add_network_player(1)

func _join_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	var address := ip_input.text.strip_edges()
	var error := peer.create_client(address, NET_PORT)
	if error != OK:
		network_status.text = "Erreur connexion : %s" % error_string(error)
		return
	multiplayer.multiplayer_peer = peer
	network_status.text = "Connexion à %s…" % address

func _leave_game() -> void:
	if multiplayer.has_multiplayer_peer():
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	for peer_id in avatars.keys():
		_remove_avatar(int(peer_id))
	network_status.text = "Mode solo"

func _on_peer_connected(peer_id: int) -> void:
	if multiplayer.is_server():
		add_network_player(peer_id)
		rpc("add_network_player", peer_id)
		for existing_id in avatars.keys():
			rpc_id(peer_id, "add_network_player", int(existing_id))

func _on_peer_disconnected(peer_id: int) -> void:
	if multiplayer.is_server():
		_remove_avatar(peer_id)
		rpc("remove_network_player", peer_id)

func _on_connected_to_server() -> void:
	network_status.text = "Connecté au serveur coop"
	_request_snapshot.rpc_id(1)

func _on_connection_failed() -> void:
	network_status.text = "Connexion échouée : vérifie IP/pare-feu"
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()

func _on_server_disconnected() -> void:
	_leave_game()

@rpc("any_peer", "call_remote", "reliable")
func _request_snapshot() -> void:
	if not multiplayer.is_server():
		return
	var requester := multiplayer.get_remote_sender_id()
	for peer_id in avatars.keys():
		rpc_id(requester, "add_network_player", int(peer_id))
	rpc_id(requester, "_change_map", map_index)
	rpc_id(requester, "_update_score", score)

func _create_avatar(peer_id: int) -> Node3D:
	var avatar := Node3D.new()
	avatar.name = "Remote_%d" % peer_id
	var mesh_node := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.15, 0.55, 0.72) if peer_id != 1 else Color(0.72, 0.5, 0.16)
	material.roughness = 0.8
	capsule.material = material
	mesh_node.mesh = capsule
	mesh_node.position.y = 0.9
	avatar.add_child(mesh_node)
	var audio := AudioStreamPlayer3D.new()
	audio.stream = load("res://scripts/audio_factory.gd").make_shot()
	audio.max_distance = 55.0
	audio.name = "ShotAudio"
	avatar.add_child(audio)
	add_child(avatar)
	return avatar

@rpc("authority", "call_local", "reliable")
func add_network_player(peer_id: int) -> void:
	if avatars.has(peer_id):
		return
	avatars[peer_id] = _create_avatar(peer_id)
	last_peer_positions[peer_id] = avatars[peer_id].position

@rpc("authority", "call_local", "reliable")
func remove_network_player(peer_id: int) -> void:
	_remove_avatar(peer_id)

func _remove_avatar(peer_id: int) -> void:
	if avatars.has(peer_id):
		avatars[peer_id].queue_free()
		avatars.erase(peer_id)
	last_peer_positions.erase(peer_id)
	last_shot_times.erase(peer_id)

func _submit_position(peer_id: int, pos: Vector3, yaw: float, crouched: bool) -> void:
	if multiplayer.is_server():
		_apply_and_broadcast_position(peer_id, pos, yaw, crouched)
	else:
		rpc_id(1, "_receive_player_position", pos, yaw, crouched)

@rpc("any_peer", "call_remote", "unreliable")
func _receive_player_position(pos: Vector3, yaw: float, crouched: bool) -> void:
	if not multiplayer.is_server():
		return
	var peer_id := multiplayer.get_remote_sender_id()
	if absf(pos.x) > 20.0 or absf(pos.z) > 32.0 or pos.y < -2.0 or pos.y > 8.0:
		return
	var previous: Vector3 = last_peer_positions.get(peer_id, pos)
	if previous.distance_to(pos) > 2.5:
		return
	_apply_and_broadcast_position(peer_id, pos, yaw, crouched)

func _apply_and_broadcast_position(peer_id: int, pos: Vector3, yaw: float, crouched: bool) -> void:
	if not avatars.has(peer_id):
		return
	last_peer_positions[peer_id] = pos
	avatars[peer_id].position = pos
	avatars[peer_id].rotation.y = yaw
	rpc("_broadcast_player_position", peer_id, pos, yaw, crouched)

@rpc("authority", "call_remote", "unreliable")
func _broadcast_player_position(peer_id: int, pos: Vector3, yaw: float, crouched: bool) -> void:
	if not avatars.has(peer_id):
		return
	var avatar: Node3D = avatars[peer_id]
	avatar.position = avatar.position.lerp(pos, 0.65)
	avatar.rotation.y = yaw
	avatar.scale.y = 0.72 if crouched else 1.0

func _broadcast_enemy_states() -> void:
	var states: Array[Dictionary] = []
	for enemy in get_tree().get_nodes_in_group("enemies"):
		states.append({"name": str(enemy.name), "position": enemy.global_position, "yaw": enemy.rotation.y, "health": enemy.health, "alive": enemy.alive})
	_sync_enemy_states.rpc(states)

@rpc("authority", "call_remote", "unreliable")
func _sync_enemy_states(states: Array) -> void:
	for state in states:
		var enemy := get_node_or_null(NodePath(str(state.name)))
		if enemy == null:
			continue
		enemy.global_position = enemy.global_position.lerp(state.position, 0.7)
		enemy.rotation.y = state.yaw
		enemy.health = state.health
		if not state.alive and enemy.alive:
			enemy.alive = false
			enemy.queue_free()

@rpc("any_peer", "call_remote", "reliable")
func _request_next_map() -> void:
	if multiplayer.is_server():
		_next_map()
