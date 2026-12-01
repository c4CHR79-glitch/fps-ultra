extends CharacterBody3D

signal died

const MOVE_SPEED := 2.2
const MAX_HEALTH := 100.0

var target: CharacterBody3D
var health := MAX_HEALTH
var attack_cooldown := 0.0
var alive := true
var body_collision: CollisionShape3D

func setup(player: CharacterBody3D) -> void:
	target = player

func _ready() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	body_collision = CollisionShape3D.new()
	body_collision.shape = capsule
	body_collision.position.y = 0.9
	add_child(body_collision)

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
	if not alive or not is_instance_valid(target):
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var offset := target.global_position - global_position
	var distance := offset.length()
	var flat_direction := Vector3(offset.x, 0.0, offset.z).normalized()

	if distance > 7.0:
		velocity.x = flat_direction.x * MOVE_SPEED
		velocity.z = flat_direction.z * MOVE_SPEED
		if flat_direction.length() > 0.01:
			look_at(global_position + flat_direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * delta)
		velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED * delta)

	if not is_on_floor():
		velocity.y -= 22.0 * delta
	move_and_slide()

	if distance < 18.0 and attack_cooldown <= 0.0 and _has_line_of_sight():
		attack_cooldown = 1.15
		target.take_damage(8.0)

func _has_line_of_sight() -> bool:
	var origin := global_position + Vector3.UP * 1.35
	var destination := target.global_position + Vector3.UP * 1.45
	var query := PhysicsRayQueryParameters3D.create(origin, destination)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == target

func take_damage(amount: float) -> void:
	if not alive:
		return
	health -= amount
	if health <= 0.0:
		alive = false
		died.emit()
		queue_free()
