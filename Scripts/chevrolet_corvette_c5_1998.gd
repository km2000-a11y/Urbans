extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Zenith Stingray"
var country := "Japan"
var engine := "V8 5.6L"
var weight_kg := 1880
var zero_to_hundred_display := 4.70

func _ready():
	# GAMEPLAY STATS
	mass = 1880.0
	horsepower = 264
	max_rpm = 7000.0
	zero_to_hundred = 5.9
	top_speed_kmh = 258
	turn_speed = 2.65
	brake_strength = 12.6
	lateral_friction = 1.08
	transmission = "Front wheel drive"

	# Infiniti M56-style handling
	# Big V8 executive sedan with surprising pace and stable high-speed cruising
	gear_count = 4

	gear_ratios = [
		2.78, # 1st
		1.54, # 2nd
		1.00, # 3rd
		0.69  # 4th overdrive
	]

	shift_up_rpm = 6200
	shift_down_rpm = 1800

	apply_stats()
	print("Child READY loaded:", def_car_name)
