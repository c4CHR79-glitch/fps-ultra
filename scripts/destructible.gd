extends StaticBody3D

var durability := 90.0

func _ready() -> void:
	add_to_group("destructible")

func take_damage(amount: float) -> void:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		return
	durability -= amount
	if durability <= 0.0:
		queue_free()
