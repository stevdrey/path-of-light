extends "res://src/ui/scripts/player_setup.gd"

# Simulate the connection inventory only; events still use engine dispatch.
var connected: Array[int] = [0, 1]

func _device_connected(device: int) -> bool:
	return device in connected
