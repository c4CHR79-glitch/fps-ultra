extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")

var player: CharacterBody3D
var score := 0
var score_label: Label
var health_label: Label
var stamina_label: Label
var ammo_label: Label
var message_label: Label

func _ready() -> void:
	_setup_world()
	_build_arena()
	_spawn_player()
	_spawn_enemies()
	_setup_hud()
	_update_hud(100.0, 100.0, 30, 120, "Fusil")

func _setup_world() -> void:
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.055, 0.075, 0.095)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.56, 0.68)
	environment.ambient_light_energy = 0.65
	environment_node.environment = environment
	add_child(environment_node)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_color = Color(0.88, 0.91, 1.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _build_arena() -> void:
	_add_box("Ground", Vector3(36, 0.4, 44), Vector3(0, -0.2, -8), Color(0.20, 0.23, 0.24))
	_add_box("Back wall", Vector3(36, 5, 0.5), Vector3(0, 2.5, -30), Color(0.24, 0.27, 0.28))
	_add_box("Left wall", Vector3(0.5, 5, 44), Vector3(-18, 2.5, -8), Color(0.24, 0.27, 0.28))
	_add_box("Right wall", Vector3(0.5, 5, 44), Vector3(18, 2.5, -8), Color(0.24, 0.27, 0.28))
	_add_box("Front wall", Vector3(36, 5, 0.5), Vector3(0, 2.5, 14), Color(0.24, 0.27, 0.28))

	# Low cover and simple industrial blockout props.
	_add_box("Concrete cover A", Vector3(4.0, 1.15, 1.0), Vector3(-5.0, 0.575, -4.0), Color(0.36, 0.37, 0.34))
	_add_box("Concrete cover B", Vector3(1.0, 1.15, 4.0), Vector3(5.0, 0.575, -8.0), Color(0.36, 0.37, 0.34))
	_add_box("Crate A", Vector3(1.6, 1.6, 1.6), Vector3(-9.0, 0.8, -12.0), Color(0.30, 0.25, 0.18))
	_add_box("Crate B", Vector3(1.6, 1.6, 1.6), Vector3(9.0, 0.8, -18.0), Color(0.30, 0.25, 0.18))
	_add_box("Barrier", Vector3(5.0, 0.8, 0.7), Vector3(0, 0.4, -22.0), Color(0.38, 0.35, 0.27))

func _add_box(object_name: String, size: Vector3, pos: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.name = object_name
	body.position = pos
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

func _spawn_enemies() -> void:
	var positions := [Vector3(-7, 0, -8), Vector3(7, 0, -13), Vector3(-3, 0, -20), Vector3(10, 0, -25)]
	for spawn_position in positions:
		var enemy := CharacterBody3D.new()
		enemy.name = "Hostile"
		enemy.set_script(ENEMY_SCRIPT)
		enemy.position = spawn_position
		add_child(enemy)
		enemy.setup(player)
		enemy.died.connect(_on_enemy_died)

func _setup_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)

	score_label = _make_label(hud, "Cibles neutralisées : 0", Vector2(24, 18), 20)
	health_label = _make_label(hud, "Santé : 100", Vector2(24, 48), 18)
	stamina_label = _make_label(hud, "Endurance : 100%", Vector2(24, 76), 16)
	ammo_label = _make_label(hud, "Fusil   30 / 120", Vector2(24, 108), 18)
	_make_label(hud, "ZQSD déplacer  |  Maj sprinter  |  Ctrl s'accroupir  |  Espace sauter", Vector2(24, 0), 15).set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	var controls := hud.get_child(hud.get_child_count() - 1) as Label
	controls.position = Vector2(24, -34)
	_make_label(hud, "Clic gauche tirer  |  Clic droit viser  |  R recharger  |  1/2 changer d'arme  |  Échap souris", Vector2(24, -14), 14).set_anchors_preset(Control.PRESET_BOTTOM_LEFT)

	var crosshair := _make_label(hud, "+", Vector2.ZERO, 30)
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-7, -19)
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	message_label = _make_label(hud, "", Vector2.ZERO, 30)
	message_label.set_anchors_preset(Control.PRESET_CENTER)
	message_label.position = Vector2(-170, 45)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.35))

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

func _on_enemy_died() -> void:
	score += 1
	score_label.text = "Cibles neutralisées : %d" % score
	if score == 4:
		message_label.text = "ZONE SÉCURISÉE — R pour rejouer"

func _on_player_died() -> void:
	message_label.text = "MISSION ÉCHOUÉE — R pour recommencer"
