extends CharacterBody3D

signal target_hit(target: Node3D)

const MOVE_SPEED := 5.0
const JUMP_SPEED := 4.5
const MOUSE_SENSITIVITY := 0.002
const GRAVITY := 9.8

var camera: Camera3D
var pitch := 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	camera = Camera3D.new()
	camera.position = Vector3(0, 0.6, 0)
	camera.current = true
	add_child(camera)

	var gun := MeshInstance3D.new()
	var gun_mesh := BoxMesh.new()
	gun_mesh.size = Vector3(0.12, 0.14, 0.45)
	gun.mesh = gun_mesh
	gun.position = Vector3(0.25, -0.23, -0.45)
	camera.add_child(gun)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		pitch = clamp(pitch - event.relative.y * MOUSE_SENSITIVITY, deg_to_rad(-85), deg_to_rad(85))
		camera.rotation.x = pitch

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				_shoot()
			else:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	var input_x := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_Q))
	var input_z := float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_Z))
	var input_dir := Vector2(input_x, input_z).limit_length()

	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	velocity.x = direction.x * MOVE_SPEED
	velocity.z = direction.z * MOVE_SPEED

	if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
		velocity.y = JUMP_SPEED

	move_and_slide()

func _shoot() -> void:
	var origin := camera.global_position
	var end := origin + (-camera.global_transform.basis.z * 100.0)
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	var result := get_world_3d().direct_space_state.intersect_ray(query)

	if result and result.collider is Node3D:
		var hit_object := result.collider as Node3D
		if hit_object.has_meta("is_target"):
			target_hit.emit(hit_object)
