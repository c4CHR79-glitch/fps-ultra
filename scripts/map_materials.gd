extends RefCounted

const TEXTURE_ROOT := "res://assets/textures/"
const PAVING_STONES := "PavingStones152_4K-JPG_"

static func make_map_material(object_name: String, tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.88

	var category := _category_for_name(object_name)
	var folder := TEXTURE_ROOT + category + "/"
	var albedo: Texture2D
	var normal: Texture2D
	var roughness_map: Texture2D
	var ao_map: Texture2D
	var height_map: Texture2D

	if category == "asphalt":
		# Support the exact ambientCG PavingStones152 filenames supplied for the floor.
		albedo = _load_first(folder, [PAVING_STONES + "Color.jpg", "albedo.jpg", "albedo.png"])
		normal = _load_first(folder, [PAVING_STONES + "NormalGL.jpg", "normal.jpg", "normal.png"])
		roughness_map = _load_first(folder, [PAVING_STONES + "Roughness.jpg", "roughness.jpg", "roughness.png"])
		ao_map = _load_first(folder, [PAVING_STONES + "AmbientOcclusion.jpg", "ao.jpg", "ao.png"])
		height_map = _load_first(folder, [PAVING_STONES + "Displacement.jpg", "height.jpg", "height.png"])
	else:
		albedo = _load_first(folder, ["albedo.jpg", "albedo.png"])
		normal = _load_first(folder, ["normal.jpg", "normal.png"])
		roughness_map = _load_first(folder, ["roughness.jpg", "roughness.png"])
		ao_map = _load_first(folder, ["ao.jpg", "ao.png"])
		height_map = _load_first(folder, ["height.jpg", "height.png"])

	if albedo != null:
		material.albedo_texture = albedo
		material.albedo_color = Color.WHITE
	if normal != null:
		material.normal_enabled = true
		material.normal_texture = normal
	if roughness_map != null:
		material.roughness_texture = roughness_map
	if ao_map != null:
		material.ao_enabled = true
		material.ao_texture = ao_map
		material.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	if height_map != null:
		material.heightmap_enabled = true
		material.heightmap_texture = height_map
		material.heightmap_scale = 0.04

	# Repeat the paving texture over the large ground surface instead of stretching it.
	if category == "asphalt":
		material.uv1_scale = Vector3(12.0, 12.0, 12.0)

	return material

static func _load_first(folder: String, filenames: Array[String]) -> Texture2D:
	for filename in filenames:
		var path := folder + filename
		if ResourceLoader.exists(path):
			var resource: Resource = load(path)
			if resource is Texture2D:
				return resource as Texture2D
	return null

static func _category_for_name(object_name: String) -> String:
	var lowered := object_name.to_lower()
	if lowered.contains("sol") or lowered.contains("ground") or lowered.contains("route"):
		return "asphalt"
	if lowered.contains("caisse") or lowered.contains("crate") or lowered.contains("bois") or lowered.contains("débris"):
		return "wood"
	if lowered.contains("conteneur") or lowered.contains("metal") or lowered.contains("barrière"):
		return "metal"
	return "concrete"
