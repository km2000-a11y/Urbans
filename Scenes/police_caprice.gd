
extends PoliceController


func _ready() -> void:

	super()

	driver_name = "Police"

	top_speed_kmh = 265.0
	zero_to_hundred = 5.0
	mass = 1900.0

	apply_stats()
