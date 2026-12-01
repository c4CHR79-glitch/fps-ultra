extends CharacterBody3D

signal stats_changed(health: float, stamina: float, magazine: int, reserve: int, weapon_name: String)
signal died

const GRAVITY := 22.0
const WALK_SPEED := 5.2
const SPRINT_SPEED := 8.0
const CROUCH_SPEED := 2.8
const MOUSE_SENSITIVITY := 0.0018
const AUDIO_FACTORY = preload("res://scripts/audio_factory.gd")

var camera: Camera3D
var collision: CollisionShape3D
var weapon_model: Node3D
var shot_audio: AudioStreamPlayer3D
var reload_audio: AudioStreamPlayer3D
var health := 100.0
var stamina := 100.0
var is_dead := false
var is_crouching := false
var pitch := 0.0
var fire_cooldown := 0.0
var reload_time := 0.0
var bob_time := 0.0
var recoil_offset := 0.0
var network_sync_timer := 0.0
var magazine := 30
var reserve_ammo := 120
var weapon_index := 0
var weapons := [
	{"name": "Fusil", "damage": 34.0, "rate": 0.105, "capacity": 30, "reload": 1.8, "spread": 0.014, "kick": 0.035},
	{"name": "Pistolet", "damage": 48.0, "rate": 0.28, "capacity": 12, "reload": 1.35, "spread": 0.009, "kick": 0.055}
]

func _ready() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	collision = CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.58, 0)
	camera.current = true
	camera.fov = 78.0
	add_child(camera)

	weapon_model = Node3D.new()
	weapon_model.position = Vector3(0.27, -0.23, -0.47)
	camera.add_child(weapon_model)
	var gun := MeshInstance3D.new()
	var gun_mesh := BoxMesh.new()
	gun_mesh.size = Vector3(0.13, 0.15, 0.48)
	var gun_material := StandardMaterial3D.new()
	gun_material.albedo_color = Color(0.12, 0.14, 0.15)
	gun_material.metallic = 0.65
	gun_material.roughness = 0.36
	gun_mesh.material = gun_material
	gun.mesh = gun_mesh
	weapon_model.add_child(gun)

	shot_audio = AudioStreamPlayer3D.new()
	shot_audio.stream = AUDIO_FACTORY.make_shot()
	shot_audio.volume_db = -4.0
	shot_audio.max_distance = 55.0
	add_child(shot_audio)
	reload_audio = AudioStreamPlayer3D.new()
	reload_audio.stream = AUDIO_FACTORY.make_reload()
	reload_audio.volume_db = -8.0
	add_child(reload_audio)

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_emit_stats()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not is_dead:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		pitch = clamp(pitch - event.relative.y * MOUSE_SENSITIVITY, deg_to_rad(-82), deg_to_rad(82))
		camera.rotation.x = pitch
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_R:
			if is_dead:
				get_tree().reload_current_scene()
			else:
				_start_reload()
		elif event.keycode == KEY_1:
			_switch_weapon(0)
		elif event.keycode == KEY_2:
			_switch_weapon(1)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	if is_dead:
		return
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	if reload_time > 0.0:
		reload_time -= delta
		if reload_time <= 0.0:
			var needed := int(weapons[weapon_index].capacity) - magazine
			var loaded := mini(needed, reserve_ammo)
			magazine += loaded
			reserve_ammo -= loaded
			_emit_stats()
	var aiming := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	camera.fov = move_toward(camera.fov, 58.0 if aiming else 78.0, 100.0 * delta)
	var moving := Vector2(velocity.x, velocity.z).length() > 0.2 and is_on_floor()
	if moving:
		bob_time += delta * (13.0 if Input.is_key_pressed(KEY_SHIFT) else 8.0)
	var ads_x := 0.13 if aiming else 0.27
	var ads_y := -0.18 if aiming else -0.23
	var reload_drop := 0.2 * sin((1.8 - reload_time) * 4.0) if reload_time > 0.0 else 0.0
	weapon_model.position.x = move_toward(weapon_model.position.x, ads_x, delta * 1.7)
	weapon_model.position.y = move_toward(weapon_model.position.y, ads_y + (sin(bob_time) * 0.012 if moving else 0.0) + reload_drop, delta * 1.7)
	weapon_model.position.z = move_toward(weapon_model.position.z, -0.47 + recoil_offset + (0.08 if reload_time > 0.0 else 0.0), delta * 2.8)
	weapon_model.rotation.x = move_toward(weapon_model.rotation.x, 0.0, delta * 4.0)
	recoil_offset = move_toward(recoil_offset, 0.0, delta * 0.42)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Input.mouse_mode == MOUSE_MODE_CAPTURED:
		_try_fire(aiming)

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	is_crouching = Input.is_key_pressed(KEY_CTRL)
	var wants_sprint := Input.is_key_pressed(KEY_SHIFT) and not is_crouching and stamina > 0.5
	var input_x := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_Q))
	var input_z := float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_Z))
	var input_dir := Vector2(input_x, input_z).limit_length()
	var direction := (global_transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var speed := CROUCH_SPEED if is_crouching else (SPRINT_SPEED if wants_sprint else WALK_SPEED)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if wants_sprint and input_dir.length() > 0.1:
		stamina = maxf(0.0, stamina - 25.0 * delta)
	else:
		stamina = minf(100.0, stamina + 16.0 * delta)
	if Input.is_key_pressed(KEY_SPACE) and is_on_floor() and not is_crouching:
		velocity.y = 6.5
	move_and_slide()
	var capsule := collision.shape as CapsuleShape3D
	var target_height := 1.15 if is_crouching else 1.8
	capsule.height = move_toward(capsule.height, target_height, 3.5 * delta)
	collision.position.y = capsule.height * 0.5
	camera.position.y = move_toward(camera.position.y, 1.0 if is_crouching else 1.58, 3.5 * delta)
	_emit_stats()

func _try_fire(aiming: bool) -> void:
	if is_dead or reload_time > 0.0 or fire_cooldown > 0.0:
		return
	if magazine <= 0:
		_start_reload()
		return
	var weapon: Dictionary = weapons[weapon_index]
	magazine -= 1
	fire_cooldown = float(weapon.rate)
	var spread := float(weapon.spread) * (0.38 if aiming else 1.0)
	var direction := -camera.global_transform.basis.z
	direction += camera.global_transform.basis.x * randf_range(-spread, spread)
	direction += camera.global_transform.basis.y * randf_range(-spread, spread)
	direction = direction.normalized()
	var origin := camera.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 100.0)
	query.exclude = [get_rid()]
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if not result.is_empty():
		var hit: Object = result.collider
		if hit.has_method("take_damage"):
			hit.take_damage(float(weapon.damage))
	shot_audio.play()
	recoil_offset = minf(recoil_offset + 0.09, 0.22)
	weapon_model.rotation.x = -float(weapon.kick) * 3.0
	_emit_stats()

func _start_reload() -> void:
	if reload_time > 0.0 or magazine >= int(weapons[weapon_index].capacity) or reserve_ammo <= 0 or is_dead:
		return
	reload_time = float(weapons[weapon_index].reload)
	reload_audio.play()

func _switch_weapon(index: int) -> void:
	if index == weapon_index or index < 0 or index >= weapons.size() or is_dead:
		return
	weapon_index = index
	magazine = mini(magazine, int(weapons[weapon_index].capacity))
	reload_time = 0.0
	_emit_stats()

func take_damage(amount: float) -> void:
	if is_dead:
		return
	health = maxf(0.0, health - amount)
	_emit_stats()
	if health <= 0.0:
		is_dead = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		died.emit()

func _emit_stats() -> void:
	if is_inside_tree():
		stats_changed.emit(health, stamina, magazine, reserve_ammo, str(weapons[weapon_index].name))
