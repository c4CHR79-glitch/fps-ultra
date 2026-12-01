extends StaticBody3D

var durability := 90.0

func take_damage(amount: float) -> void:
	durability -= amount
	if durability <= 0.0:
		queue_free()
