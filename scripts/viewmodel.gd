extends Node3D

signal animation_changed(peer_id: int, state: String, weight: float)

var peer_id := 1
var current_weapon := "rifle"
var weapon_root: Node3D
var weapon_meshes: Array[Node3D] = []
var muzzle: Node3D
var muzzle_flash: OmniLight3D
var anim_state := "idle"
var state_time := 0.0
var base_position := Vector3(0.27, -0.23, -0.47)
var recoil_kick := 0.0
var reload_progress := 0.0
var is_reloading := false
var is_ads := false
var is_moving := false
var is_sprinting := false
var is_crouched := false

func setup_viewmodel(peer: int = 1) -> void:
	peer_id = peer

func _ready() -> void:
	_build_viewmodel()

func _build_viewmodel() -> void:
	weapon_root = Node3D.new()
	weapon_root.name = "Viewmodel"
	weapon_root.position = base_position
	add_child(weapon_root)

	var receiver := _create_box(Vector3(0.16, 0.16, 0.52), Vector3(0, 0, 0), Color(0.07, 0.08, 0.075))
	weapon_root.add_child(receiver)
	weapon_meshes.append(receiver)

	var barrel := _create_box(Vector3(0.055, 0.055, 0.34), Vector3(0, 0.025, -0.41), Color(0.11, 0.12, 0.11))
	weapon_root.add_child(barrel)
	weapon_meshes.append(barrel)

	var handguard := _create_box(Vector3(0.13, 0.11, 0.20), Vector3(0, -0.035, -0.20), Color(0.10, 0.11, 0.10))
	weapon_root.add_child(handguard)

	var sight := _create_box(Vector3(0.09, 0.09, 0.10), Vector3(0, 0.12, -0.02), Color(0.035, 0.04, 0.038))
	weapon_root.add_child(sight)

	var stock := _create_box(Vector3(0.11, 0.14, 0.28), Vector3(0, -0.055, 0.36), Color(0.10, 0.07, 0.05))
	weapon_root.add_child(stock)

	var magazine := _create_box(Vector3(0.10, 0.20, 0.12), Vector3(0, -0.16, -0.05), Color(0.055, 0.06, 0.055))
	weapon_root.add_child(magazine)

	var grip := _create_box(Vector3(0.09, 0.18, 0.10), Vector3(0, -0.13, 0.10), Color(0.035, 0.038, 0.035))
	weapon_root.add_child(grip)

	muzzle = Node3D.new()
	muzzle.position = Vector3(0, 0.025, -0.59)
	weapon_root.add_child(muzzle)

	muzzle_flash = OmniLight3D.new()
	muzzle_flash.light_color = Color(1.0, 0.62, 0.18)
	muzzle_flash.light_energy = 0.0
	muzzle_flash.omni_range = 3.0
	muzzle_flash.visible = false
	muzzle.add_child(muzzle_flash)

func _create_box(size: Vector3, pos: Vector3, color: Color) -> Node3D:
	var result := Node3D.new()
	result.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.45
	material.roughness = 0.38
	mesh.material = material
	mesh_instance.mesh = mesh
	result.add_child(mesh_instance)
	return result

func set_weapon(name: String) -> void:
	if current_weapon == name:
		return
	current_weapon = name
	play_equip()

func play_fire() -> void:
	if is_reloading:
		return
	anim_state = "fire"
	state_time = 0.0
	recoil_kick = 1.0
	muzzle_flash.visible = true
	muzzle_flash.light_energy = 3.0
	animation_changed.emit(peer_id, "fire", 1.0)

func play_reload() -> void:
	if is_reloading:
		return
	is_reloading = true
	reload_progress = 0.0
	anim_state = "reload"
	state_time = 0.0
	animation_changed.emit(peer_id, "reload", 1.0)

func play_equip() -> void:
	anim_state = "equip"
	state_time = 0.0
	animation_changed.emit(peer_id, "equip", 1.0)

func set_movement(moving: bool, sprinting: bool, crouched: bool, ads: bool) -> void:
	is_moving = moving
	is_sprinting = sprinting
	is_crouched = crouched
	is_ads = ads

func _process(delta: float) -> void:
	state_time += delta

	if anim_state == "fire":
		muzzle_flash.light_energy = move_toward(muzzle_flash.light_energy, 0.0, delta * 18.0)
		if muzzle_flash.light_energy <= 0.1:
			muzzle_flash.visible = false

	if is_reloading:
		reload_progress = minf(1.0, reload_progress + delta / 1.8)
		if reload_progress >= 1.0:
			is_reloading = false
			anim_state = "idle"

	if anim_state == "fire" and state_time > 0.12:
		anim_state = "idle"
	if anim_state == "equip" and state_time > 0.55:
		anim_state = "idle"

	var target_pos := base_position
	if is_ads:
		target_pos = Vector3(0.0, -0.18, -0.43)
	if is_crouched:
		target_pos.y -= 0.06
	if anim_state == "equip":
		target_pos.x -= 0.32 * (1.0 - sin(minf(state_time / 0.55, 1.0) * PI * 0.5))
		target_pos.y -= 0.18
	if anim_state == "reload":
		target_pos.y -= 0.18
		target_pos.z += 0.12
		target_pos.x += 0.12 * sin(reload_progress * PI)
		weapon_root.rotation.z = lerpf(weapon_root.rotation.z, -0.28 * sin(reload_progress * PI), delta * 8.0)
	else:
		weapon_root.rotation.z = move_toward(weapon_root.rotation.z, 0.0, delta * 8.0)

	if is_moving:
		var speed := 13.0 if is_sprinting else 8.0
		var bob := sin(Time.get_ticks_msec() * 0.001 * speed)
		target_pos.y += bob * (0.018 if not is_sprinting else 0.028)
		target_pos.x += cos(Time.get_ticks_msec() * 0.001 * speed * 0.5) * 0.012

	if anim_state == "fire":
		var fire_curve := 1.0 - minf(state_time / 0.12, 1.0)
		target_pos.z += 0.10 * fire_curve
		weapon_root.rotation.x = lerpf(weapon_root.rotation.x, -0.055 * fire_curve, delta * 18.0)
	else:
		weapon_root.rotation.x = move_toward(weapon_root.rotation.x, 0.0, delta * 10.0)

	recoil_kick = move_toward(recoil_kick, 0.0, delta * 6.0)
	weapon_root.position = weapon_root.position.lerp(target_pos, delta * 12.0)
