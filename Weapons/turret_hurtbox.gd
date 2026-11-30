extends "res://goats/level_item.gd"


func apply_damage(amount: int, _hit_direction := Vector2.ZERO) -> void:
	get_parent().take_damage(amount)
