extends CharacterBody3D

signal died

const GRAVITY := 22.0
const MAX_HEALTH := 100.0

var target: CharacterBody3D
var health := MAX_HEALTH
var attack_cooldown := 0.0
var alive := true
var strafe_direction := 1.0
var strafe_timer := 0.0

var visuals: Node3D
var torso: Node3D
var head: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var gun: Node3D
var muzzle_flash: OmniLight3D
var walk_phase := 0.0
var previous_position := Vector3.ZERO
var visual_move_speed := 0.0

func setup(player: CharacterBody3D) -> void:
	target = player

func _ready() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	_build_block_character()
	previous_position = global_position

func _build_block_character() -> void:
	visuals = Node3D.new()
	visuals.name = "BlockCharacter"
	add_child(visuals)

	# Voxel/block-style soldier body, assembled from sharp-edged boxes.
	var uniform := Color(0.24, 0.34, 0.27)
	var dark_uniform := Color(0.13, 0.19, 0.16)
	var skin := Color(0.67, 0.48, 0.34)
	var helmet_color := Color(0.18, 0.25, 0.20)

	_add_block(visuals, Vector3(0.72, 0.72, 0.38), Vector3(0, 1.25, 0), uniform)
	_add_block(visuals, Vector3(0.76, 0.13, 0.40), Vector3(0, 0.92, 0), dark_uniform)

	head = Node3D.new()
	head.position = Vector3(0, 1.78, 0)
	visuals.add_child(head)
	_add_block(head, Vector3(0.52, 0.52, 0.48), Vector3.ZERO, skin)
	_add_block(head, Vector3(0.58, 0.18, 0.54), Vector3(0, 0.29, 0), helmet_color)
	_add_block(head, Vector3(0.64, 0.08, 0.58), Vector3(0, 0.18, -0.02), helmet_color)
	# Pixel-like eyes face forward (-Z).
	_add_block(head, Vector3(0.10, 0.08, 0.035), Vector3(-0.13, 0.02, -0.249), Color(0.92, 0.91, 0.78))
	_add_block(head, Vector3(0.10, 0.08, 0.035), Vector3(0.13, 0.02, -0.249), Color(0.92, 0.91, 0.78))
	_add_block(head, Vector3(0.045, 0.07, 0.02), Vector3(-0.13, 0.02, -0.272), Color(0.08, 0.10, 0.09))
	_add_block(head, Vector3(0.045, 0.07, 0.02), Vector3(0.13, 0.02, -0.272), Color(0.08, 0.10, 0.09))

	left_arm = Node3D.new()
	left_arm.position = Vector3(-0.43, 1.56, 0)
	visuals.add_child(left_arm)
	_add_block(left_arm, Vector3(0.27, 0.68, 0.30), Vector3(0, -0.31, 0), uniform)
	_add_block(left_arm, Vector3(0.28, 0.18, 0.31), Vector3(0, -0.62, 0), skin)

	right_arm = Node3D.new()
	right_arm.position = Vector3(0.43, 1.56, 0)
	visuals.add_child(right_arm)
	_add_block(right_arm, Vector3(0.27, 0.68, 0.30), Vector3(0, -0.31, 0), uniform)
	_add_block(right_arm, Vector3(0.28, 0.18, 0.31), Vector3(0, -0.62, 0), skin)

	left_leg = Node3D.new()
	left_leg.position = Vector3(-0.19, 0.89, 0)
	visuals.add_child(left_leg)
	_add_block(left_leg, Vector3(0.31, 0.72, 0.34), Vector3(0, -0.36, 0), dark_uniform)
	_add_block(left_leg, Vector3(0.34, 0.16, 0.42), Vector3(0, -0.73, -0.025), Color(0.10, 0.11, 0.10))

	right_leg = Node3D.new()
	right_leg.position = Vector3(0.19, 0.89, 0)
	visuals.add_child(right_leg)
	_add_block(right_leg, Vector3(0.31, 0.72, 0.34), Vector3(0, -0.36, 0), dark_uniform)
	_add_block(right_leg, Vector3(0.34, 0.16, 0.42), Vector3(0, -0.73, -0.025), Color(0.10, 0.11, 0.10))

	# Clearly visible blocky rifle held in front of the chest, pointing along -Z.
	gun = Node3D.new()
	gun.name = "VisibleRifle"
	gun.position = Vector3(0.22, -0.24, -0.28)
	right_arm.add_child(gun)
	_add_block(gun, Vector3(0.16, 0.15, 0.48), Vector3(0, 0, -0.15), Color(0.075, 0.085, 0.08))
	_add_block(gun, Vector3(0.07, 0.07, 0.48), Vector3(0, 0.025, -0.58), Color(0.12, 0.13, 0.12))
	_add_block(gun, Vector3(0.08, 0.20, 0.14), Vector3(0, -0.15, -0.17), Color(0.055, 0.06, 0.055))
	_add_block(gun, Vector3(0.08, 0.09, 0.14), Vector3(0, 0.12, -0.12), Color(0.04, 0.045, 0.04))
	_add_block(gun, Vector3(0.12, 0.12, 0.22), Vector3(0, 0, 0.23), Color(0.10, 0.07, 0.05))

	muzzle_flash = OmniLight3D.new()
	muzzle_flash.name = "MuzzleFlash"
	muzzle_flash.position = Vector3(0, 0, -0.84)
	muzzle_flash.light_color = Color(1.0, 0.62, 0.18)
	muzzle_flash.light_energy = 0.0
	muzzle_flash.omni_range = 2.4
	muzzle_flash.visible = false
	gun.add_child(muzzle_flash)

func _add_block(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.84
	box.material = material
	mesh_instance.mesh = box
	mesh_instance.position = pos
	parent.add_child(mesh_instance)
	return mesh_instance

func _process(delta: float) -> void:
	# Estimate motion from authoritative/interpolated transforms so animation also plays on clients.
	var frame_speed := Vector2(global_position.x - previous_position.x, global_position.z - previous_position.z).length() / maxf(delta, 0.001)
	previous_position = global_position
	visual_move_speed = move_toward(visual_move_speed, clampf(frame_speed, 0.0, 3.5), delta * 10.0)
	if visual_move_speed > 0.12 and alive:
		walk_phase += delta * (8.5 + visual_move_speed * 2.0)
		var swing := sin(walk_phase) * 0.48 * clampf(visual_move_speed / 2.4, 0.0, 1.0)
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
		left_arm.rotation.x = -swing * 0.45
		right_arm.rotation.x = 0.18 - swing * 0.24
		visuals.position.y = absf(sin(walk_phase * 2.0)) * 0.035
	else:
		left_leg.rotation.x = move_toward(left_leg.rotation.x, 0.0, delta * 3.5)
		right_leg.rotation.x = move_toward(right_leg.rotation.x, 0.0, delta * 3.5)
		left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 3.5)
		right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.18, delta * 3.5)
		visuals.position.y = move_toward(visuals.position.y, 0.0, delta * 0.2)
	if muzzle_flash.visible:
		muzzle_flash.light_energy = move_toward(muzzle_flash.light_energy, 0.0, delta * 18.0)
		if muzzle_flash.light_energy <= 0.1:
			muzzle_flash.visible = false

func _physics_process(delta: float) -> void:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		return
	if not alive or not is_instance_valid(target) or target.is_dead:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	strafe_timer -= delta
	if strafe_timer <= 0.0:
		strafe_timer = randf_range(1.4, 3.2)
		strafe_direction *= -1.0 if randf() < 0.4 else 1.0
	var offset := target.global_position - global_position
	var distance := Vector2(offset.x, offset.z).length()
	var direction := Vector3(offset.x, 0.0, offset.z).normalized()
	var can_see := _has_line_of_sight()
	var move_direction := Vector3.ZERO
	if distance > 9.0 or not can_see:
		move_direction = direction
	elif distance < 5.0:
		move_direction = -direction
	else:
		move_direction = Vector3(-direction.z, 0.0, direction.x) * strafe_direction
	velocity.x = move_direction.x * 2.4
	velocity.z = move_direction.z * 2.4
	if direction.length() > 0.05:
		look_at(global_position + direction, Vector3.UP)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	move_and_slide()
	if distance < 18.0 and can_see and attack_cooldown <= 0.0:
		attack_cooldown = randf_range(0.9, 1.5)
		target.take_damage(7.0)
		if muzzle_flash:
			muzzle_flash.visible = true
			muzzle_flash.light_energy = 2.4

func _has_line_of_sight() -> bool:
	var origin := global_position + Vector3.UP * 1.35
	var destination := target.global_position + Vector3.UP * 1.45
	var query := PhysicsRayQueryParameters3D.create(origin, destination)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == target

func take_damage(amount: float) -> void:
	if not alive or (multiplayer.has_multiplayer_peer() and not multiplayer.is_server()):
		return
	health -= amount
	if health <= 0.0:
		alive = false
		died.emit()
		queue_free()
