extends Node3D

var score := 0
var score_label: Label

func _ready() -> void:
	_setup_world()
	_spawn_player()
	_spawn_targets()
	_setup_hud()

func _setup_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.6, 0.68)
	env.ambient_light_energy = 0.7
	environment.environment = env
	add_child(environment)

	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-55, -25, 0)
	sunlight.light_energy = 1.3
	add_child(sunlight)

	var floor_body := StaticBody3D.new()
	floor_body.name = "Floor"
	add_child(floor_body)

	var floor_mesh := MeshInstance3D.new()
	var plane := BoxMesh.new()
	plane.size = Vector3(40, 0.2, 60)
	floor_mesh.mesh = plane
	floor_body.add_child(floor_mesh)

	var floor_shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = plane.size
	floor_shape.shape = box_shape
	floor_body.add_child(floor_shape)
	floor_body.position.y = -0.1

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(load("res://scripts/player.gd"))
	player.position = Vector3(0, 1, 6)
	add_child(player)
	player.target_hit.connect(_on_target_hit)

func _spawn_targets() -> void:
	var positions := [
		Vector3(-3, 1.1, -5),
		Vector3(0, 1.1, -8),
		Vector3(3, 1.1, -11),
		Vector3(-1.5, 1.1, -15),
		Vector3(2, 1.1, -19)
	]

	for target_position in positions:
		var target := StaticBody3D.new()
		target.position = target_position
		target.set_meta("is_target", true)
		add_child(target)

		var mesh_instance := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.5
		sphere.height = 1.0

		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.72, 0.18, 0.12)
		material.roughness = 0.7
		sphere.material = material

		mesh_instance.mesh = sphere
		target.add_child(mesh_instance)

		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = 0.5
		collision.shape = shape
		target.add_child(collision)

func _setup_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)

	score_label = Label.new()
	score_label.text = "Cibles : 0"
	score_label.position = Vector2(20, 20)
	score_label.add_theme_font_size_override("font_size", 22)
	hud.add_child(score_label)

	var instructions := Label.new()
	instructions.text = "ZQSD : bouger   Espace : sauter   Clic gauche : tirer   Échap : libérer la souris"
	instructions.position = Vector2(20, 52)
	hud.add_child(instructions)

	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-8, -16)
	crosshair.add_theme_font_size_override("font_size", 28)
	hud.add_child(crosshair)

func _on_target_hit(target: Node3D) -> void:
	score += 1
	score_label.text = "Cibles : %d" % score
	target.queue_free()
