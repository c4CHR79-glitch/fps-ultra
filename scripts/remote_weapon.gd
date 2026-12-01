extends Node3D

var muzzle_flash: OmniLight3D
var weapon_node: Node3D
var bob_phase := 0.0

func setup_remote_animation(peer_id: int) -> void:
	name = "RemoteWeapon_%d" % peer_id

func _ready() -> void:
	weapon_node = Node3D.new()
	weapon_node.position = Vector3(0.30, 1.25, -0.55)
	add_child(weapon_node)
	var weapon_mesh := MeshInstance3D.new()
	var weapon_box := BoxMesh.new()
	weapon_box.size = Vector3(0.12, 0.12, 0.48)
	var weapon_material := StandardMaterial3D.new()
	weapon_material.albedo_color = Color(0.08, 0.09, 0.085)
	weapon_material.metallic = 0.5
	weapon_material.roughness = 0.35
	weapon_box.material = weapon_material
	weapon_mesh.mesh = weapon_box
	weapon_node.add_child(weapon_mesh)
	muzzle_flash = OmniLight3D.new()
	muzzle_flash.light_color = Color(1.0, 0.62, 0.18)
	muzzle_flash.light_energy = 0.0
	muzzle_flash.omni_range = 2.5
	weapon_node.add_child(muzzle_flash)

func play_remote_fire() -> void:
	muzzle_flash.light_energy = 3.0
	weapon_node.position.z = -0.42

func play_remote_reload() -> void:
	weapon_node.rotation.z = -0.18

func _process(delta: float) -> void:
	muzzle_flash.light_energy = move_toward(muzzle_flash.light_energy, 0.0, delta * 14.0)
	weapon_node.position.z = move_toward(weapon_node.position.z, -0.55, delta * 8.0)
	weapon_node.rotation.z = move_toward(weapon_node.rotation.z, 0.0, delta * 5.0)
