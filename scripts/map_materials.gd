extends RefCounted

const TEXTURE_ROOT := "res://assets/textures/"

static func make_map_material(object_name: String, tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.88

	var category := _category_for_name(object_name)
	var folder := TEXTURE_ROOT + category + "/"
	var albedo := _load_texture(folder + "albedo.jpg")
	if albedo == null:
		albedo = _load_texture(folder + "albedo.png")
	if albedo != null:
		material.albedo_texture = albedo
		material.albedo_color = Color.WHITE

	var normal := _load_texture(folder + "normal.jpg")
	if normal == null:
		normal = _load_texture(folder + "normal.png")
	if normal != null:
		material.normal_enabled = true
		material.normal_texture = normal

	var roughness_map := _load_texture(folder + "roughness.jpg")
	if roughness_map == null:
		roughness_map = _load_texture(folder + "roughness.png")
	if roughness_map != null:
		material.roughness_texture = roughness_map

	return material

static func _load_texture(path: String) -> Texture2D:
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
