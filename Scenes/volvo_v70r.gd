extends CarController

# COSMETIC INFO (UI only)
var def_car_name := "Berkshire Sovereign"
var country := "United Kingdom"
var engine := "V8 4.6L"
var weight_kg := 1680
var zero_to_hundred_display := 6.3

func _ready():

	# GAMEPLAY STATS
	mass = 1680.0
	horsepower = 260
	max_rpm = 6200.0

	zero_to_hundred = 5.8
	top_speed_kmh = 246

	turn_speed = 2.35
	brake_strength = 12.5
	lateral_friction = 1.04

	transmission = "Rear wheel drive"

	# Ford Mustang V8 + manual gearbox
	gear_count = 5

	gear_ratios = [
		3.35, # 1st
		1.99, # 2nd
		1.33, # 3rd
		1.00, # 4th
		0.67  # 5th
	]

	shift_up_rpm = 5800
	shift_down_rpm = 1800

	has_turbo = false
	is_diesel = false

	apply_stats()

	print("Child READY loaded:", def_car_name)
