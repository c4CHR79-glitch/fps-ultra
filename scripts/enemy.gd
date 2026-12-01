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
	var body_mesh := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.38
	mesh.height = 1.8
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.28, 0.34, 0.29)
	material.roughness = 0.92
	mesh.material = material
	body_mesh.mesh = mesh
	body_mesh.position.y = 0.9
	add_child(body_mesh)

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
	if move_direction.length() > 0.05:
		look_at(global_position + move_direction, Vector3.UP)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	move_and_slide()
	if distance < 18.0 and can_see and attack_cooldown <= 0.0:
		attack_cooldown = randf_range(0.9, 1.5)
		target.take_damage(7.0)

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
