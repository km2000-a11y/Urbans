class_name CarController
extends CharacterBody3D
var wall_recovery_timer := 0.0
var engine_type: EngineType = EngineType.V8_LUXURY
var wall_hit := false
var launch_boost := 1.0
enum TorqueCharacter {
	HIGH_REV,
	SPORTS,
	NORMAL,
	TORQUEY,
	SUPERCHARGED,
	DIESEL
}
var body_kit := 0
var shift_timer := 0.0
var shift_delay := 0.25
var shifting := false

var torque_character_values := {

	# 4x4 SUV
	"Colossus Titan Max": TorqueCharacter.TORQUEY,
	"Colossus Behemoth": TorqueCharacter.TORQUEY,
	"Strandberg Colosso": TorqueCharacter.NORMAL,
	"Mir Cars Nightwolf": TorqueCharacter.NORMAL,

	# Muscle
	"Brutus Viper": TorqueCharacter.TORQUEY,
	"Mir Cars Hutch": TorqueCharacter.TORQUEY,

	# Compact
	"Straeda Volant": TorqueCharacter.TORQUEY,
	"Eisenach Bengal": TorqueCharacter.HIGH_REV,
	"Schroder Atrix Q32": TorqueCharacter.TORQUEY,
	"Zenith Horizon": TorqueCharacter.HIGH_REV,

	# Torque Monsters
	"Kronstadt Regent": TorqueCharacter.DIESEL,
	"Schroder Suppressor": TorqueCharacter.DIESEL,
	"Eisenach Monarch": TorqueCharacter.DIESEL,
	"Berkshire Mocha": TorqueCharacter.DIESEL,

	# Executive
	"Mir Cars Goblin": TorqueCharacter.NORMAL,
	"Berkshire Madman": TorqueCharacter.TORQUEY,
	"Kuro Vault": TorqueCharacter.NORMAL,
	"Schroder Prince": TorqueCharacter.NORMAL,
	"Zenith Touring": TorqueCharacter.NORMAL,

	# Urban Performance
	"Kronstadt Atrocity": TorqueCharacter.SUPERCHARGED,
	"Brutus Stingray": TorqueCharacter.SUPERCHARGED,
	"Kestrel Seabird": TorqueCharacter.HIGH_REV,
	"Kestrel Speedster": TorqueCharacter.SPORTS,
	"Berkshire Blunt": TorqueCharacter.SUPERCHARGED,

	# Sport Coupe
	"Bartoli Cruiser": TorqueCharacter.SPORTS,
	"Brutus Dragster": TorqueCharacter.TORQUEY,
	"Berkshire V12-S": TorqueCharacter.HIGH_REV,
	"Strandberg Predator": TorqueCharacter.TORQUEY,

	# Sport Racing
	"Brutus Venom": TorqueCharacter.SPORTS,
	"Berkshire Tempest": TorqueCharacter.HIGH_REV,
	"Kestrel Battleaxe": TorqueCharacter.HIGH_REV,
	"Linetti Shepherd": TorqueCharacter.HIGH_REV,

	# Supercars
	"Kestrel Guillotine": TorqueCharacter.HIGH_REV,
	"Linetti Firestorm": TorqueCharacter.HIGH_REV,
	"Mir Cars Raptor": TorqueCharacter.SPORTS,
	"Linetti Terror": TorqueCharacter.HIGH_REV,

	# Track Cars
	"Bartoli Track Cruiser": TorqueCharacter.HIGH_REV,
	"Brutus Thunderbolt": TorqueCharacter.TORQUEY,
	"Mir Cars Athletic C70": TorqueCharacter.HIGH_REV,

	# Special
	"Brutus Sheriff": TorqueCharacter.TORQUEY
}
var stability_values := {

	"Kestrel Battleaxe": 0.02,
	"Kestrel Guillotine": 0.05,
	"Kestrel Speedster": 0.08,
	"Kestrel Seabird": 0.15,
	"Kronstadt Atrocity": 0.20,

	"Brutus Venom": 0.30,
	"Mir Cars Raptor": 0.40,
	"Brutus Thunderbolt": 0.50,

	"Brutus Stingray": 0.75,
	"Zenith Horizon": 0.85,

	"Eisenach Bengal": 1.00,
	"Berkshire Madman": 1.00,
	"Mir Cars Goblin": 1.00,

	"Berkshire Blunt": 1.40,
	"Brutus Dragster": 1.60,
	"Berkshire V12-S": 1.80,
	"Berkshire Tempest": 1.80,
	"Brutus Sheriff": 5.60,

	"Strandberg Predator": 2.20,

	"Linetti Shepherd": 3.20,
	"Linetti Terror": 3.80,

	"Kuro Vault": 5.00,
	"Strandberg Colosso": 5.00,

	"Mir Cars Nightwolf": 6.00,

	"Colossus Behemoth": 8.00,
	"Colossus Titan Max": 12.00
}
var oversteer_values := {

	"Strandberg Colosso": 0.00,
	"Mir Cars Nightwolf": 0.00,
	"Colossus Behemoth": 0.00,
	"Colossus Titan Max": 0.00,

	"Kuro Vault": 0.01,
	"Brutus Sheriff": 0.02,

	"Linetti Terror": 0.03,

	"Linetti Shepherd": 0.08,

	"Brutus Dragster": 0.25,

	"Berkshire Tempest": 0.30,
	"Berkshire V12-S": 0.30,

	"Berkshire Blunt": 0.40,

	"Berkshire Madman": 4.80,

	"Eisenach Bengal": 1.00,
	"Bartoli Cruiser": 1.00,

	"Zenith Horizon": 2.00,

	"Brutus Stingray": 3.50,

	"Mir Cars Raptor": 5.00,

	"Brutus Thunderbolt": 7.00,

	"Kestrel Seabird": 10.00,
	"Brutus Venom": 10.00,

	"Kestrel Speedster": 18.00,

	"Kestrel Guillotine": 24.00,

	"Kestrel Battleaxe": 30.00
}
enum Layout {
	FF_T, # Front engine, front wheel drive, transverse
	FF_L, # Front engine, front wheel drive, longitudinal

	FR,   # Front engine, rear wheel drive

	FA_T, # Front engine, AWD, transverse
	FA_L, # Front engine, AWD, longitudinal

	MR,   # Mid engine, rear wheel drive
	MA,   # Mid engine, AWD

	RR    # Rear engine, rear wheel drive
}
var stability_factor:=1.0
const GRAVITY := 30.0
const ENGINE_BRAKE := 0.5
const DRAG := 0.035
const HARD_LIMIT_KMH := 400.0
const HARD_LIMIT := HARD_LIMIT_KMH / 3.6
var display_hp := 0.0
var display_weight := 0.0
var accel_rate :float = (
			100.0
			/ max(zero_to_hundred, 0.1)
		)
var ai_dodge_timer:=0.0
var ai_dodge_dir:=0.0
var stuck_time := 0.0
var race_finished := false
var clean_drive_timer := 0.0
var oversteer_factor := 1.0
const CLEAN_DRIVE_TIME := 15.0
var unstuck_time := 0.0
var unstucking := false
var nitro_bottles := 4
var max_nitro_bottles := 5


var drift_charge_timer := 0.0
var nitro_burn_timer := 0.0
enum EngineType {
	I4_NA,
	I4_TURBO,

	I5_TURBO,

	I6_NA,
	I6_TURBO,

	V6_NA,
	V6_SUPERCHARGED,

	V8_LUXURY,
	V8_MUSCLE,
	V8_EXOTIC,
	V8_SUPERCHARGED,

	V10_EXOTIC,
	V10_MUSCLE,

	V12_GT,
	V12_EXOTIC,

	DIESEL_I6,
	DIESEL_V6,
	DIESEL_V8
}
const NITRO_CHARGE_TIME := 5.0    # 5 sec drift = 1 bottle
const NITRO_BURN_TIME := 4.0      # 1 bottle lasts 4 sec
var position_label: Label3D = null
var engine_pitch_smoothed := 1.0
var engine_volume_smoothed := -24.0
var engine_time := 0.0
var race_position: int = 1
# --- ROLE FLAGS ---
var is_ai: bool = false
var waypoint_root: Node3D = null
var waypoints: Array[Node] = []
var current_wp: int = 0
var hard_frozen := false
static var used_ai_names: Array[String] = []

func get_unique_ai_name() -> String:
	if used_ai_names.is_empty():
		used_ai_names = ai_names.duplicate()

	var idx := randi() % used_ai_names.size()
	var name := used_ai_names[idx]
	used_ai_names.remove_at(idx)

	return name
var speed_samples := []
var avg_speed := 0.0
var distance_travelled:=0.0
var finished_time: int = -1
var reversing: bool = false
var reverse_speed_limit := 40.0 / 3.6  # 40 km/h in m/s
var has_turbo := false
# --- ENGINE AUDIO PROFILE VARIABLES ---
@export_category("Engine Audio Profile")
@export var audio_base_pitch: float = 1.0       # Starting pitch scale for the engine
@export var audio_pitch_range: float = 1.8      # How much the pitch climbs across RPM range
@export var audio_volume_offset: float = 0.0    # Fine-tunes individual car loudness (in dB)
	  # 0 = Normal/Standard, 1 = Deep V8/Diesel Growl, 2 = High-Rev VTEC/Exotic
@onready var front_left := $ModelRoot/WheelHolder
@onready var rear_left := $ModelRoot/WheelHolder3
var engine_type_values = {

	# 4x4

	"Colossus Titan Max": EngineType.V8_MUSCLE,
	"Colossus Behemoth": EngineType.V8_MUSCLE,
	"Strandberg Colosso": EngineType.V8_EXOTIC,
	"Mir Cars Nightwolf": EngineType.V8_LUXURY,

	# Muscle

	"Brutus Viper": EngineType.V8_MUSCLE,
	"Mir Cars Hutch": EngineType.V8_MUSCLE,

	# Compact

	"Straeda Volant": EngineType.I4_TURBO,
	"Eisenach Bengal": EngineType.I6_NA,
	"Schroder Atrix Q32": EngineType.V6_NA,
	"Zenith Horizon": EngineType.V6_NA,

	# Torque Monster

	"Kronstadt Regent": EngineType.DIESEL_I6,
	"Schroder Suppressor": EngineType.DIESEL_V6,
	"Eisenach Monarch": EngineType.DIESEL_V8,
	"Berkshire Mocha": EngineType.DIESEL_V6,

	# Executive

	"Mir Cars Goblin": EngineType.V8_LUXURY,
	"Berkshire Madman": EngineType.V8_MUSCLE,
	"Kuro Vault": EngineType.V8_LUXURY,
	"Schroder Prince": EngineType.V8_EXOTIC,
	"Zenith Touring": EngineType.V6_NA,

	# Urban Performance

	"Brutus Stingray": EngineType.V8_MUSCLE,
	"Kestrel Seabird": EngineType.I4_TURBO,
	"Kestrel Speedster": EngineType.V8_MUSCLE,
	"Kronstadt Atrocity": EngineType.V6_SUPERCHARGED,
	"Berkshire Blunt": EngineType.V8_SUPERCHARGED,

	# Sport Coupe

	"Bartoli Cruiser": EngineType.V8_EXOTIC,
	"Brutus Dragster": EngineType.V8_MUSCLE,
	"Berkshire V12-S": EngineType.V12_GT,
	"Strandberg Predator": EngineType.I5_TURBO,

	# Sport Racing

	"Brutus Venom": EngineType.V8_MUSCLE,
	"Berkshire Tempest": EngineType.V12_GT,
	"Kestrel Battleaxe": EngineType.I6_NA,
	"Linetti Shepherd": EngineType.V10_EXOTIC,

	# Supercars

	"Kestrel Guillotine": EngineType.I6_NA,
	"Linetti Firestorm": EngineType.V12_EXOTIC,
	"Mir Cars Raptor": EngineType.V8_SUPERCHARGED,
	"Linetti Terror": EngineType.V12_EXOTIC,

	# Track

	"Bartoli Track Cruiser": EngineType.V12_EXOTIC,
	"Brutus Thunderbolt": EngineType.V10_MUSCLE,
	"Mir Cars Athletic C70": EngineType.V12_EXOTIC,

	# Special

	"Brutus Sheriff": EngineType.V6_NA
}

var wheelbase := 2.5
@export var sync_velocity: Vector3
@export var sync_transform: Transform3D
# --- AUDIO NODES ---
@onready var RevPlayer = $RevPlayer
@onready var BrakePlayer = $BrakePlayer
@onready var CrashPlayer = $CrashPlayer
@onready var SkidPlayer = $SkidPlayer
var TurboPlayer: AudioStreamPlayer


# --- SFX PRELOADS ---
const PETROL_AUDIO = preload("res://SFX/petrol.mp3")
const DIESEL_AUDIO = preload("res://SFX/diesel.mp3")
const TURBO_AUDIO = preload("res://SFX/turbo.mp3")
const CRASH_AUDIO = preload("res://SFX/crash.mp3")

# Assign preloads to streams automatically
var petrol_stream: AudioStream = PETROL_AUDIO
var diesel_stream: AudioStream = DIESEL_AUDIO
var turbo_stream: AudioStream = TURBO_AUDIO
var crash_stream: AudioStream = CRASH_AUDIO


# --- AI INPUT ---
var ai_throttle: float = 0.0
var ai_brake: float = 0.0
var ai_steer: float = 0.0
static var ai_names := [
	"David", "Takashi", "Ricco", "Chris", "Petar", "Nina",
	"Steve", "Linus", "Chris", "Jesse", "Dimitri", "Mirko","Jared","Kyle","Victor","Vincent",
	"Abdullah", "Will", "Jimmy M.", "Gandi", "Tiffany", "Hoff", "Jake", "Britney","Laura","Francesca","Looping","Alex","Math","Sam","Gordon"
]

# --- PLAYER INPUT ---
var throttle_input: float = 0.0
var brake_input: float = 0.0
var steer_input: float = 0.0
# --- CAR STATS ---
var mass := 1200.0
var zero_to_hundred := 7.0
var top_speed_kmh := 200.0
var top_speed := 60.0
var turn_speed := 2.5
var brake_strength := 20.0
var lateral_friction := 1.8
var driver_name: String = "Unknown"
var car_name: String = ""
var has_supercharger :=false



var layout_values := {

	# 4x4 SUV

	"Colossus Titan Max": Layout.FA_L,
	"Colossus Behemoth": Layout.FA_L,
	"Strandberg Colosso": Layout.FA_T,
	"Mir Cars Nightwolf": Layout.FA_L,

	# Muscle

	"Brutus Viper": Layout.FR,
	"Mir Cars Hutch": Layout.FR,

	# Compact

	"Straeda Volant": Layout.FF_T,
	"Eisenach Bengal": Layout.FR,
	"Schroder Atrix Q32": Layout.FA_T,
	"Zenith Horizon": Layout.FR,

	# Torque Monsters

	"Kronstadt Regent": Layout.FR,
	"Schroder Suppressor": Layout.FA_L,
	"Eisenach Monarch": Layout.FR,
	"Berkshire Mocha": Layout.FR,

	# Executive

	"Mir Cars Goblin": Layout.FF_L,
	"Berkshire Madman": Layout.FR,
	"Kuro Vault": Layout.FF_L,
	"Schroder Prince": Layout.FA_L,
	"Zenith Touring": Layout.FF_L,

	# Urban Performance

	"Kronstadt Atrocity": Layout.FR,
	"Brutus Stingray": Layout.FR,
	"Kestrel Seabird": Layout.RR,
	"Kestrel Speedster": Layout.FR,
	"Berkshire Blunt": Layout.FR,

	# Sport Coupe

	"Bartoli Cruiser": Layout.FR,
	"Brutus Dragster": Layout.FR,
	"Berkshire V12-S": Layout.FR,
	"Strandberg Predator": Layout.FA_L,

	# Sport Racing

	"Brutus Venom": Layout.FR,
	"Berkshire Tempest": Layout.FR,
	"Kestrel Battleaxe": Layout.FR,
	"Linetti Shepherd": Layout.MR,

	# Supercars

	"Kestrel Guillotine": Layout.FR,
	"Linetti Firestorm": Layout.MR,
	"Mir Cars Raptor": Layout.MR,
	"Linetti Terror": Layout.MA,

	# Track Cars

	"Bartoli Track Cruiser": Layout.MR,
	"Brutus Thunderbolt": Layout.FR,
	"Mir Cars Athletic C70": Layout.MR,

	# Special

	"Brutus Sheriff": Layout.FA_L
}

var transmission := "Front wheel drive" # "Front wheel drive", "Rear wheel drive", "Four wheel drive"
var is_diesel := false
var nitro_time: float = 0.0
var nitro_cooldown: float = 0.0
var nitro_active: bool = false
var ai_dodge_bias: float = 1.0

var horsepower := 150.0
var max_rpm := 6500.0
var idle_rpm := 900.0
var rpm := 900.0
var torque := 0.0

var gear_count := 6
var gear_ratios := [3.5, 2.1, 1.5, 1.2, 1.0, 0.82]
var current_speed: float = 0.0
var current_gear := 1
var shift_up_rpm := 6200
var shift_down_rpm := 2000
var total_race_time: int = 0
var traffic_dodge := 0.0
var traffic_detect_distance := 30.0


var acceleration_calc := 0.0
var steering := 0.0

var drifting := false
var drift_factor := 0.0
var boost := false
var nitro_top_speed_multiplier := 1.07

var performance_points := 0
var debug_enabled := true
var handling_type := "balanced"

var controls_enabled: bool = true

@export var spawn_yaw_deg: float = 0.0

@onready var car_model := $ModelRoot
@onready var forward_ref := $ForwardRef
@onready var nitro := $Exhaust/GPUParticles3D

# --- OVERTAKING ---
var ai_overtake_offset: float = 0.0
var ai_overtake_side: float = 0.0 # -1 left, +1 right

func apply_stats() -> void:
	# --- RESET TO RAW STOCK DEFAULTS FIRST ---
	# (Ensure you store or reference raw base values if needed, or rely on inspector values)
	
	# --- CHECK IF WE SHOULD APPLY UPGRADES ---
	# If we are in the Dealership, DO NOT apply upgrades. Use pristine stock values.
	if Cars.dealership_mode:
		# Keep original stock inspector values
		pass
	elif GameMode.game_mode == "Club Cups" and Cars.upgrades.has(car_name):
		Cars.load_upgrades()
		var u = Cars.upgrades[car_name]

		# Weight Reduction → improves acceleration + top speed slightly
		if u["weight"] > 0:
			var w = u["weight"]
			mass *= (1.0 - 0.05 * w)              # lighter car
			zero_to_hundred *= (1.0 - 0.04 * w)     # faster 0–100
			
		# Engine Tune → improves HP + top speed
		if u["engine"] > 0:
			var e = u["engine"]
			horsepower *= (1.0 + 0.06 * e)          # more HP
			top_speed_kmh *= (1.0 + 0.03 * e)       # bigger top speed gain

		# Steering Upgrade → improves handling only
		if u["steering"] > 0:
			var s = u["steering"]
			turn_speed *= (1.0 + 0.08 * s)
			lateral_friction *= (1.0 + 0.05 * s)

		# Brake Upgrade → improves braking only
		if u["brakes"] > 0:
			var b = u["brakes"]
			brake_strength *= (1.0 + 0.10 * b)

	# --- ORIGINAL STATS CALC ---
	acceleration_calc = pow(27.78 / zero_to_hundred, 0.875) * 2.8
	torque = (horsepower * 5252.0) / max_rpm



	top_speed = top_speed_kmh / 3.6

	performance_points = round(
		(top_speed_kmh * 1.5)
		+ (100.0 / zero_to_hundred)
		+ ((horsepower / mass) * 700.0)
	)
func apply_handling_profile() -> void:
	match handling_type:
		"light_sport":
			turn_speed *= 1.25
			lateral_friction *= 1.15
			brake_strength *= 1.1
			mass *= 0.95
		"heavy_muscle":
			turn_speed *= 0.75
			lateral_friction *= 0.85
			brake_strength *= 0.9
			mass *= 1.15
		"luxury_boat":
			turn_speed *= 0.65
			lateral_friction *= 0.8
			brake_strength *= 0.85
			mass *= 1.2
		"awd_grip":
			turn_speed *= 1.05
			lateral_friction *= 1.2
			brake_strength *= 1.1
		"fwd_hot_hatch":
			turn_speed *= 1.15
			lateral_friction *= 1.05
		"supercar":
			turn_speed *= 1.2
			lateral_friction *= 1.3
			brake_strength *= 1.25
			mass *= 0.9
		"balanced":
			pass
var generator_playback: AudioStreamGeneratorPlayback = null
var procedural_generator: AudioStreamGenerator = null
var phase: float = 0.0
# Change this at the top if your old RevPlayer was a node variable, 
# we will now override it safely as a standard AudioStreamPlayer object:

func _ready() -> void:
	var bus_index := AudioServer.get_bus_index("Engine")

	if bus_index != -1:
		RevPlayer.bus = "Engine"
	# Add this so cars don't block each other via Godot's rigid physics walls
	# --- CAR-TO-CAR COLLISION EXCEPTION ---
	# Automatically tell Godot's physics engine to ignore default solid-wall blocking 
	# between all CarControllers so our custom script can handle the speed math instead
	apply_material_recursive($ModelRoot/Body)
	if Modes.mode != "Cop Chase":

		var root := get_tree().current_scene

		if root:
			_find_and_add_car_exceptions(root)
	wheelbase = front_left.global_position.distance_to(
	rear_left.global_position
)
	oversteer_factor = oversteer_values.get(
		car_name,
		1.0
	)
	# SUVs
	
	# --- REV PLAYER SETUP ---
	# --- REV PLAYER SETUP ---
	if RevPlayer:
		# Choose the correct bus for this car's engine type.
		# Set the engine recording.
		RevPlayer.stream = diesel_stream if is_diesel else petrol_stream

		# Start the engine.
		RevPlayer.play()

	# --- TURBO PLAYER SETUP ---
	if turbo_stream:
		TurboPlayer = AudioStreamPlayer.new()
		TurboPlayer.name = "TurboPlayer"
		TurboPlayer.stream = turbo_stream
		TurboPlayer.bus = "Master"
		add_child(TurboPlayer)

	# --- CRASH SETUP ---
	if crash_stream and CrashPlayer: 
		CrashPlayer.stream = crash_stream

	apply_stats()
	apply_handling_profile()

	nitro.hide()
	floor_stop_on_slope = false

	if is_ai:
		if used_ai_names.is_empty():
			used_ai_names = ai_names.duplicate()
		var idx := randi() % used_ai_names.size()
		driver_name = used_ai_names[idx]
		used_ai_names.remove_at(idx)
	else:
		driver_name = "Player"
		if Modes.mode != "Cop Chase":
			add_child(position_label)
			position_label.hide()
				
# --- BULLETPROOF RESTART HANDLER ---
func _on_rev_finished() -> void:
	if RevPlayer and RevPlayer.stream:
		RevPlayer.play()	
func update_gears(speed_kmh: float) -> void:

	if shifting:
		return

	if rpm > shift_up_rpm and current_gear < gear_count:

		shifting = true
		shift_timer = shift_delay

		current_gear += 1
		rpm *= 0.60

	elif rpm < shift_down_rpm and current_gear > 1:

		shifting = true
		shift_timer = shift_delay

		current_gear -= 1
		rpm *= 1.30

	current_gear = clamp(current_gear, 1, gear_count)
func _physics_process(delta: float) -> void:
	if shift_timer > 0.0:
		shift_timer -= delta

	if shift_timer <= 0.0:
		shifting = false
	if is_ai:
		update_position_label()
	if race_finished:

	# Disable throttle but allow natural rolling
		throttle_input = 0.0
		brake_input = 0.0

		var flat := Vector3(
			velocity.x,
			0.0,
			velocity.z
		)

		var speed_kmh := flat.length() * 3.6

		var finish_drag := 0.15

		if speed_kmh < 120.0:
			finish_drag = 0.35

		if speed_kmh < 60.0:
			finish_drag = 0.75

		flat = flat.move_toward(
			Vector3.ZERO,
			finish_drag * delta * speed_kmh
		)

		velocity.x = flat.x
		velocity.z = flat.z

		move_and_slide()

		if flat.length() < 1.0:
			velocity = Vector3.ZERO

		return
	if is_multiplayer_authority():
		sync_velocity = velocity
		sync_transform = global_transform
	if not is_multiplayer_authority():
		velocity = sync_velocity
		global_transform = sync_transform
		return
	speed_samples.append(current_speed)
	if speed_samples.size() > 60: # last 1 second
		speed_samples.pop_front()

	var sum := 0.0
	for s in speed_samples:
		sum += s
	avg_speed = sum / speed_samples.size()

	if not controls_enabled:
		throttle_input = 0.0
		brake_input = 0.0

		var fake_throttle := 0.0

		if not is_ai:
			fake_throttle = Input.get_action_strength("accelerate")

		if fake_throttle > 0.05:
			rpm = lerp(
				rpm,
				idle_rpm + 5000.0 * fake_throttle,
				delta * 8.0
			)

			if rpm > 5000.0:
				launch_boost = 1.25
			elif rpm > 3500.0:
				launch_boost = 1.10
			else:
				launch_boost = 1.0
		else:
			rpm = lerp(
				rpm,
				idle_rpm,
				delta * 6.0
			)

			launch_boost = 1.0

		if not is_ai:
			Global.speed = 0
			Global.gear = 1
			Global.speed_unit = SpeedSettings.get_unit_label()
			Global.tachometer = rpm
			Global.nitro_bottles = nitro_bottles
			Global.nitro_active = false

		if not is_on_floor():
			velocity.y -= GRAVITY * delta

		move_and_slide()
		velocity.y = -0.01
		return
	# --- UPDATE WAYPOINT FIRST ---
	# --- UPDATE WAYPOINT FIRST ---
	update_waypoint()
	# Smooth the distance to prevent jitter


	if is_ai:
		_update_ai_inputs(delta)
		throttle_input = ai_throttle
		brake_input = ai_brake
		steer_input = ai_steer
	else:
		throttle_input = Input.get_action_strength("accelerate")
		brake_input = Input.get_action_strength("brake")
		steer_input = Input.get_action_strength("turn_left") - Input.get_action_strength("turn_right")
	# --- REVERSE TOGGLE ---
		if not is_ai:
			if Input.is_action_just_pressed("reverse"):
				reversing = not reversing
				if reversing:
					current_gear = -1
				else:
					current_gear = 1

	_drive(delta, throttle_input, brake_input, steer_input)
	total_race_time += int(delta * 1000)
	
	if hard_frozen:
		velocity = Vector3.ZERO
		return
	# Track distance travelled
	distance_travelled += velocity.length() * delta







func _drive(delta: float, accel: float, brake: float, steer: float) -> void:
	
	var drift_input := false
	var nitrous := false

	if not is_ai:
		if Input.is_action_pressed("drift"):
			drift_input = true

	# BOTTLE-BASED NITRO

	if not is_ai:

		if Input.is_action_just_pressed("nos"):

			# Turn OFF nitro and keep remaining bottle time
			if nitro_active:

				nitro_active = false

			# Turn ON nitro if we have bottles
			elif nitro_bottles > 0:

				nitro_active = true

				# Only start a fresh bottle if not already partially used
				if nitro_burn_timer <= 0.0:
					nitro_burn_timer = NITRO_BURN_TIME

		if nitro_active:

			nitro_burn_timer -= delta

			if nitro_burn_timer <= 0.0:
				nitro_active = false
				nitro_bottles -= 1


	var target_drift := 0.0
	if drift_input:
		target_drift = 1.0
	if not nitro_active and not drifting and accel > 0.1:
		clean_drive_timer += delta

		if clean_drive_timer >= CLEAN_DRIVE_TIME:
			clean_drive_timer = 0.0

			if nitro_bottles < max_nitro_bottles:
				nitro_bottles += 1
	else:
			clean_drive_timer = 0.0
	drift_factor = lerp(drift_factor, target_drift, delta * 6.0)
	drifting = drift_factor > 0.1
	# DRIFT TO CHARGE NITRO
	if drifting and current_speed > 40.0:
		drift_charge_timer += delta

		if drift_charge_timer >= NITRO_CHARGE_TIME:
			drift_charge_timer = 0.0

			if nitro_bottles < max_nitro_bottles:
				nitro_bottles += 1
	else:
		# Optional: keep progress between drifts
		pass
	if drifting:
		if not SkidPlayer.playing:
			SkidPlayer.play()
		else:
			if SkidPlayer.playing:
				SkidPlayer.stop()
	steering = lerp(
	steering,
	steer,
	delta * 2.5
)

	var forward := -transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var right := transform.basis.x.normalized()

	var sideways_speed := velocity.dot(right)
	sideways_speed = lerp(sideways_speed, 0.0, delta * 8.0)

	var speed := velocity.length()
	var speed_kmh := speed * 3.6
	
	var throttle_steer := 0.0
	var wheelbase_stability :float= clamp(
	wheelbase / 2.7,
	0.80,
	1.35
)

	var wheelbase_agility :float= clamp(
		2.7 / wheelbase,
		0.75,
		1.40
	)
	# --- CAR ORIENTATION ---
	if not drifting:

		var steering_factor := wheelbase_agility
		if nitro_active:
			steering_factor *= 0.45

		steering_factor *= lerp(
			1.0,
			0.45,
			clamp(
				speed_kmh / 250.0,
				0.0,
				1.0
			)
		)

		if car_name == "Kestrel Battleaxe":
			if speed_kmh > 180.0:
				rotation.y += randf_range(
					-0.0015,
					0.0015
				)

		elif car_name == "Kestrel Guillotine":
			if speed_kmh > 200.0:
				rotation.y += randf_range(
					-0.0010,
					0.0010
				)

		if car_name == "Kestrel Speedster":
			if abs(steering) > 0.6:
				lateral_friction *= 0.75

		if car_name == "Kestrel Seabird":
			steering_factor *= 1.4

		rotate_y(
			steering
			* turn_speed
			* steering_factor
			* delta
		)

		lateral_friction = 1.2

	else:

		# Arcade drift mode
		var drift_power :float= clamp(
			oversteer_factor / 10.0,
			0.25,
			3.0
		)

		# Car rotates aggressively
		rotation.y += (
			steering
			* turn_speed
			* drift_power
			* 1.4
			* delta
		)

		# Preserve sideways momentum
		var drift_sideways := velocity.dot(right)

		drift_sideways = lerp(
			drift_sideways,
			drift_sideways * 1.15,
			delta * 3.0
		)

		var drift_forward := velocity.dot(forward)

		velocity = (
			forward * drift_forward
			+ right * drift_sideways
		)

		# Keep speed during drift
		if accel > 0.3:
			velocity += (
				forward
				* acceleration_calc
				* 0.65
				* delta
			)

		# Allow dramatic slip angles
		lateral_friction = lerp(
			1.2,
			0.35,
			drift_factor
		)

		# Push rear outward
		velocity = velocity.rotated(
			Vector3.UP,
			steering
			* drift_power
			* 0.015
			* delta
	)
		lateral_friction = lerp(1.2, 0.12, drift_factor)

	car_model.rotation_degrees.z = lerp(
	car_model.rotation_degrees.z,
	-steering * 12.0,
	delta * 8.0
)

	forward = -transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	right = transform.basis.x.normalized()
	var forward_speed := velocity.dot(forward)
	if is_on_floor():

		if drifting:

			sideways_speed *= 0.995

		else:

			sideways_speed = lerp(
				sideways_speed,
				0.0,
				delta * lateral_friction * 8.0
			)

		velocity = (
			forward * forward_speed
			+ right * sideways_speed
		)
	var wall_block := false
	var wall_scrape := false

	# --- UNIFIED COLLISION HANDLING ---
	# --- UNIFIED COLLISION HANDLING ---
	# --- UNIFIED COLLISION HANDLING ---
	# --- UNIFIED COLLISION HANDLING ---
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var other := col.get_collider()
		
		# Check purely by node type
		if other is CarController:
			var other_car := other as CarController

			var my_forward := -transform.basis.z
			my_forward.y = 0.0
			my_forward = my_forward.normalized()

			var other_forward := -other_car.transform.basis.z
			other_forward.y = 0.0
			other_forward = other_forward.normalized()

			var to_other := (other_car.global_position - global_position).normalized()

			var behind_them := other_forward.dot(-to_other) > 0.5
			var same_direction := my_forward.dot(other_forward) > 0.7
			var rear_end := behind_them and same_direction

			if rear_end:
				# 1. Hitter keeps 65% speed (loses exactly 35%)
				var flat := Vector3(velocity.x, 0.0, velocity.z)
				if flat.length() > 0.0:
					flat *= 0.65
					velocity.x = flat.x
					velocity.z = flat.z
					sync_velocity = velocity

				# 2. Dynamically ignore the blocking collision for a split second 
				#    so Godot doesn't dead-stop your 65% velocity, then reset it.
				add_collision_exception_with(other_car)
				other_car.add_collision_exception_with(self)
				
				get_tree().create_timer(0.2).timeout.connect(func():
					if is_instance_valid(self) and is_instance_valid(other_car):
						remove_collision_exception_with(other_car)
						other_car.remove_collision_exception_with(self)
				)

				# Car being rear-ended is scot-free (no speed penalty, no push)
				continue
			else:
				# Side-swipes / head-ons (normal collision physics & bouncing)
				var hit_dir := (other_car.global_position - global_position).normalized()
				hit_dir.y = 0.0
				var mass_ratio :float= mass / max(other_car.mass, 1.0)

				if mass_ratio < 0.8:
					var bounce_dir := (global_position - other_car.global_position).normalized()
					bounce_dir.y = 0.0
					velocity = bounce_dir * (velocity.length() * 0.5)
				else:
					var speed_retention :float = clamp(
	0.85 + (mass_ratio - 1.0) * 0.08,
	0.75,
	0.98
)
					velocity *= speed_retention
					var shove_force := velocity.length() * mass_ratio * 0.2
					other_car.velocity += hit_dir * shove_force
				
				continue
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var other := col.get_collider()
		
		# Raw normal
		var n := col.get_normal()
		n.y = 0.0
		n = n.normalized()

		# --- PROP PUSH (RigidBody3D) ---
		if other is RigidBody3D:
			var flat_n := Vector3(n.x, 0.0, n.z).normalized()
			var mass_factor :float= clamp(1200.0 / mass, 0.4, 1.0)
			var push_force :float= clamp(velocity.length() * 0.10, 1.0, 5.0) * mass_factor

			var impulse_pos := global_position
			impulse_pos.y -= 0.45

			# Ignore upward normals (ramps)
			if col.get_normal().y <= 0.25:
				other.apply_impulse(-flat_n * push_force, impulse_pos)

			# Stabilize car
			velocity.y = min(velocity.y, 0.0)
			rotation_degrees.x = lerp(rotation_degrees.x, 0.0, delta * 8.0)
			rotation_degrees.z = lerp(rotation_degrees.z, 0.0, delta * 8.0)

			continue

		# --- SEAM FILTER (IGNORE MICRO NORMALS) ---
		if n.length() < 0.45:
			continue

		# Ignore normals pointing upward (floor seams)
		if n.dot(Vector3.UP) > 0.55:
			continue

		# Use the forward/right already computed earlier in _drive()
		var front_dot := forward.dot(n)
		var side_dot := right.dot(n)

		# Ignore normals not facing the car
		if front_dot > -0.45:
			continue

		# Ignore normals not strongly sideways
		if abs(side_dot) < 0.35:
			continue

		# --- REAL WALL DETECTED ---
		if front_dot < -0.85:
			wall_block = true

		if abs(side_dot) > 0.55:
			wall_scrape = true

	# --- RPM & GEARS ---
	#Good
	if speed_kmh < 2.0:
		if accel > 0.1:
			rpm = lerp(rpm, idle_rpm + 2500.0, delta * 2.5)
		else:
			rpm = lerp(rpm, idle_rpm, delta * 3.0)
	else:
		var gear_index: int = clamp(current_gear - 1, 0, gear_ratios.size() - 1)
		var wheel_rpm: float = speed_kmh * gear_ratios[gear_index] * 35.0
		rpm = lerp(rpm, wheel_rpm, delta * 4.0)

	rpm = clamp(rpm, idle_rpm, max_rpm)
	update_gears(speed_kmh)
	var rpm_ratio := rpm / max_rpm
	# --- RPM & GEARS ---
	# --- RPM & GEARS ---
	if reversing:

		rpm = lerp(
			rpm,
			idle_rpm + (speed_kmh * 60.0),
			delta * 4.0
		)

		rpm = clamp(rpm, idle_rpm, 3500.0)

	elif speed_kmh < 2.0:

		if accel > 0.1:
			rpm = lerp(rpm, idle_rpm + 2500.0, delta * 2.5)
		else:
			rpm = lerp(rpm, idle_rpm, delta * 3.0)

	else:

		var gear_index: int = clamp(current_gear - 1, 0, gear_ratios.size() - 1)
		var wheel_rpm: float = speed_kmh * gear_ratios[gear_index] * 35.0
		rpm = lerp(rpm, wheel_rpm, delta * 4.0)
	rpm = clamp(rpm, idle_rpm, max_rpm)
	update_gears(speed_kmh)

	# UPDATE ENGINE AUDIO HERE
	update_engine_audio(delta, accel, speed_kmh)

	# --- CODE REV PLAYER UPDATE ---
	# --- CODE REV PLAYER UPDATE ---
	# --- REV PLAYER UPDATE ---
	# --- REV PLAYER & TURBO BLEND UPDATE ---
	# --- DYNAMIC VOLUME SCALING (RPM, Gearing, Nitro) ---
	# --- REVPLAYER AUDIO UPDATE (RPM, Gearing, Nitro, Turbo, Supercharger) ---
	# --- REVPLAYER AUDIO UPDATE (Music-Friendly Balance) ---
	# --- REVPLAYER AUDIO UPDATE (Realistic Cruise & Hum) ---
	# --- REVPLAYER AUDIO UPDATE (With Idle Rumble) ---
	# --- REVPLAYER AUDIO UPDATE (Crackling Fixed & True Highway Cruise) ---
	# --- REVPLAYER AUDIO UPDATE (For Idle-to-Rev Audio Files) ---
	# --- REVPLAYER AUDIO UPDATE (Handling Full Throttle at Top Speed) ---
	var torque_factor := (
		0.5
		+ sin(rpm_ratio * PI * 0.5) * 0.5
	)

	# --- DRIVETRAIN ---
	# --- DRIVETRAIN ---

	# --- DRIVETRAIN ---

	var traction_factor := 1.0
	var launch_grip := 1.0

	var twitch_factor := 1.0 / (
	stability_factor * stability_factor
)
	if transmission == "Front wheel drive":

		lateral_friction = lerp(
			lateral_friction,
			1.35,
			delta * 4.0
		)

		# Strong launch grip
		if speed_kmh < 60.0:
			accel_rate *= 1.12

		# Mild torque steer
		if accel > 0.90 and speed_kmh < 100.0:

			var steer_strength: float = clamp(
				horsepower / 500.0,
				0.0,
				1.0
			)

			rotation.y += sin(
				Time.get_ticks_msec() * 0.0015
			) * steer_strength * 0.004

		# Gentle understeer
		if accel > 0.70 and speed_kmh > 40.0:

			var understeer: float = lerp(
				0.0,
				0.12,
				accel
			)

			velocity = velocity.lerp(
				forward * velocity.dot(forward),
				understeer * delta
			)

			lateral_friction *= 0.97

		# FWD stability bonus
		if speed_kmh > 100.0:

			velocity = velocity.lerp(
				forward * velocity.dot(forward),
				0.20 * delta
			)
	if transmission == "Rear wheel drive":

		lateral_friction = lerp(
			lateral_friction,
			0.90,
			delta * 3.0
		)

		# LS400 special case
		if car_name == "Kuro Vault":

			lateral_friction *= 1.30

			velocity = velocity.lerp(
				forward * velocity.dot(forward),
				0.80 * delta
			)

		# Launch wheelspin
		if accel > 0.75 and speed_kmh < 50.0:

			var launch_ratio := 1.0 - (speed_kmh / 50.0)

			lateral_friction *= lerp(
				1.0,
				0.45,
				launch_ratio
			)

			accel_rate *= lerp(
				1.0,
				0.65,
				launch_ratio
			)

		# Power oversteer
		if accel > 0.55 and speed_kmh > 20.0:

			var slide_strength :float = (
				accel
				* oversteer_factor
				/ max(stability_factor, 0.5)
			)

			velocity = velocity.rotated(
				Vector3.UP,
				steering
				* slide_strength
				* 0.060
				* delta
			)

			lateral_friction *= lerp(
				1.0,
				0.55,
				accel
			)

		# High-speed stability from stability_factor
		if speed_kmh > 120.0:

			var stability_assist :float= clamp(
				stability_factor * 0.04,
				0.0,
				0.35
			)

			velocity = velocity.lerp(
				forward * velocity.dot(forward),
				stability_assist * delta
			)
		if accel > 0.75 and speed_kmh < 50.0:
			
			var launch_ratio := 1.0 - (speed_kmh / 50.0)
			rotation.y += (
				steering
				* launch_ratio
				* 0.12
				* delta
			)

			var wheelspin_factor :float= clamp(
				horsepower / 500.0,
				0.0,
				1.0
			)

			lateral_friction *= lerp(
				1.0,
				1.0 - (0.60 * wheelspin_factor),
				launch_ratio
			)

			accel_rate *= lerp(
				1.0,
				1.0 - (0.40 * wheelspin_factor),
				launch_ratio
			)
	if transmission == "Four wheel drive":

		lateral_friction = lerp(
			lateral_friction,
			1.50,
			delta * 5.0
		)

		# AWD launch bite
		if speed_kmh < 60.0:
			accel_rate *= 1.15

		# Pull vehicle straight under power
		if accel > 0.30:

			var forward_velocity := (
				forward
				* velocity.dot(forward)
			)

			velocity = velocity.lerp(
				forward_velocity,
				0.80 * delta
			)

		# High-speed stability
		if speed_kmh > 100.0:

			velocity = velocity.lerp(
				forward * velocity.dot(forward),
				0.40 * delta
			)

		# Extra corner exit grip
		if accel > 0.60:
			lateral_friction *= 1.20


	if speed_kmh > 140.0:

		var stability_strength :float= clamp(
			(wheelbase - 2.4) * 0.15,
			0.0,
			0.25
		)

		velocity = velocity.lerp(
			forward * velocity.dot(forward),
			stability_strength * delta
		)
	wall_recovery_timer = max(
	0.0,
	wall_recovery_timer - delta
)
	if accel > 0.0:

		if wall_block:
			velocity *= 0.9

		if wall_scrape:
			velocity *= 0.95
		if wall_block or wall_scrape:

				var recovery_time := 0.75

				if wall_block:
					recovery_time = 1.50

				if speed_kmh > 120.0:
					recovery_time += 0.50

				wall_recovery_timer = max(
					wall_recovery_timer,
					recovery_time
				)

		if nitro_active:

			nitro.show()
			nitro_top_speed_multiplier = 1.10

		else:

			nitro.hide()
			nitro_top_speed_multiplier = 1.0

		var target_speed := top_speed_kmh

		if nitro_active:
			target_speed *= nitro_top_speed_multiplier

		# Base acceleration from 0-100

		

		# Turbo

		

		# Drivetrain

		if transmission == "Four wheel drive":
			accel_rate *= 1.06

		elif transmission == "Rear wheel drive":
			accel_rate *= 0.99

		# Diesel

		# =========================
# ENGINE PERSONALITY
# =========================

		var engine_multiplier := 1.0

	# DIESEL
		# =========================
# ENGINE PERSONALITY
# =========================


# -------------------------
# DIESEL
# -------------------------
		
				



		# Desired acceleration from 0-100 stat

		
		var accel_kmh_per_sec : float = (
	100.0 / max(zero_to_hundred, 0.1)
) * torque_factor * 1.6

		var torque_character = torque_character_values.get(
	car_name,
	TorqueCharacter.NORMAL
)

	
		match torque_character:

			TorqueCharacter.HIGH_REV:

				if rpm_ratio < 0.40:
					accel_kmh_per_sec *= 0.80
				elif rpm_ratio < 0.75:
					accel_kmh_per_sec *= 1.00
				else:
					accel_kmh_per_sec *= 1.15

				shift_delay = 0.08
				shift_up_rpm = int(max_rpm * 0.95)

			TorqueCharacter.SPORTS:

				if rpm_ratio < 0.35:
					accel_kmh_per_sec *= 0.90
				elif rpm_ratio < 0.80:
					accel_kmh_per_sec *= 1.05
				else:
					accel_kmh_per_sec *= 1.05

				shift_delay = 0.12
				shift_up_rpm = int(max_rpm * 0.90)

			TorqueCharacter.NORMAL:

				accel_kmh_per_sec *= 1.00

				shift_delay = 0.18
				shift_up_rpm = int(max_rpm * 0.88)

			TorqueCharacter.TORQUEY:

				if rpm_ratio < 0.30:
					accel_kmh_per_sec *= 1.15
				elif rpm_ratio < 0.65:
					accel_kmh_per_sec *= 1.05
				else:
					accel_kmh_per_sec *= 0.85

				shift_delay = 0.25
				shift_up_rpm = int(max_rpm * 0.80)

			TorqueCharacter.SUPERCHARGED:

				if rpm_ratio < 0.80:
					accel_kmh_per_sec *= 1.02
				else:
					accel_kmh_per_sec *= 0.93

				shift_delay = 0.15
				shift_up_rpm = int(max_rpm * 0.87)

			TorqueCharacter.DIESEL:

				if speed_kmh < 30.0:
					accel_kmh_per_sec *= 1.10

				elif speed_kmh < 70.0:
					accel_kmh_per_sec *= 1.25

				elif speed_kmh < 130.0:
					accel_kmh_per_sec *= 1.85

				elif speed_kmh < 180.0:
					accel_kmh_per_sec *= 1.55

				elif speed_kmh < 220.0:
					accel_kmh_per_sec *= 0.95

				else:
					accel_kmh_per_sec *= 0.70

				shift_delay = 0.35
				shift_up_rpm = int(max_rpm * 0.65)
		# Engine personality modifies WHERE power happens
		accel_kmh_per_sec *= engine_multiplier
		if reversing:
			forward_speed = -current_speed
		else:
			forward_speed = current_speed
		# Near top speed power falls away
		var speed_ratio :float= clamp(
	speed_kmh / target_speed,
	0.0,
	1.0
)

		if speed_ratio > 0.85:

			accel_kmh_per_sec *= lerp(
				1.0,
				0.20,
				(speed_ratio - 0.85) / 0.15
			)


		# Convert kmh acceleration to m/s acceleration
		var accel_ms := accel_kmh_per_sec / 3.6
		if shifting:
			accel_ms *= 0.15

		# Apply acceleration directly
		const REVERSE_LIMIT := 48.0 # 30 mph ≈ 48 km/h

		if reversing:

			var reverse_velocity := velocity.dot(forward)

			if reverse_velocity > -REVERSE_LIMIT / 3.6:
				velocity -= forward * accel_ms * delta

		else:

			velocity += forward * accel_ms  * launch_boost * delta

			if speed_kmh > 30.0:
				launch_boost = 1.0
		if nitro_active and not reversing:
			forward_speed += 4.0 * delta

		var desired_speed := forward_speed / 3.6

		var current_forward_speed := velocity.dot(forward)

		var speed_difference := (
			desired_speed
			- current_forward_speed
		)

		var recovery_factor := 0.08

		if wall_recovery_timer > 0.0:

			recovery_factor *= 0.45

		velocity += forward * speed_difference * recovery_factor

	else:

		var flat := Vector3(
			velocity.x,
			0.0,
			velocity.z
		)

		var brake_power := ENGINE_BRAKE

		if drifting:
			brake_power *= 0.05

		flat = flat.move_toward(
			Vector3.ZERO,
			brake_power * delta
		)

		velocity.x = flat.x
		velocity.z = flat.z
	if brake > 0.1:
		# --- WALL COLLISION RESPONSE ---

		if wall_block:

			velocity.x *= 0.95
			velocity.z *= 0.95

		if wall_scrape:

			velocity.x *= 0.99
			velocity.z *= 0.99
		var brake_force := brake_strength * (mass / 1200.0) * 1.4
		velocity = velocity.move_toward(Vector3.ZERO, brake_force * delta)
		if not BrakePlayer.playing:
			BrakePlayer.play()

	if wall_scrape:

		velocity += forward * 10.0 * delta


	var flat2 := Vector3(velocity.x, 0, velocity.z)
	var current_top_speed := top_speed
	if nitro_active:
		current_top_speed = top_speed * nitro_top_speed_multiplier

	if flat2.length() > current_top_speed:
		flat2 = flat2.normalized() * current_top_speed

	velocity.x = flat2.x
	velocity.z = flat2.z

	if not is_ai and controls_enabled:
			Global.speed = SpeedSettings.convert_speed(speed_kmh)
			Global.gear = current_gear
			Global.speed_unit = SpeedSettings.get_unit_label()
			Global.tachometer = rpm # Added digital tachometer tracking
			Global.nitro_bottles = nitro_bottles
			Global.nitro_active = nitro_active
			Global.nitro_timer = nitro_burn_timer

			if reversing:
				Global.gear = -1
			else:
				Global.gear = current_gear

	current_speed = speed_kmh

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.01

	var flat_safe := Vector3(velocity.x, 0, velocity.z)
	if flat_safe.length() > HARD_LIMIT:
		flat_safe = flat_safe.normalized() * HARD_LIMIT
		velocity.x = flat_safe.x
		velocity.z = flat_safe.z

	velocity.y = clamp(velocity.y, -HARD_LIMIT, HARD_LIMIT)
	

	move_and_slide()
	if wall_block:

		var speed_restore :float= max(
			speed_kmh * 0.9,
			top_speed_kmh * 0.5
		)

		velocity = forward * (speed_restore / 3.6)
func set_waypoints(root: Node3D) -> void:
	waypoint_root = root
	waypoints = root.get_children()
	waypoints.sort_custom(_ai_sort_wp)
	current_wp = 0
	current_wp = _find_closest_waypoint()

	

func _ai_sort_wp(a: Node, b: Node) -> bool:
	var na_str := a.name.strip_edges().to_upper()
	var nb_str := b.name.strip_edges().to_upper()

	if na_str.begins_with("WP"):
		na_str = na_str.substr(2)
	if nb_str.begins_with("WP"):
		nb_str = nb_str.substr(2)

	var na := int(na_str) if na_str.is_valid_int() else 99999
	var nb := int(nb_str) if nb_str.is_valid_int() else 99999

	return na < nb
var _ai_smooth_steer := 0.0
var _ai_overtake_hold_timer := 0.0


func _update_ai_inputs(delta: float) -> void:
	var forward := -transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.0001:
		forward = Vector3.FORWARD
	else:
		forward = forward.normalized()

	var right := transform.basis.x
	right.y = 0.0
	if right.length_squared() < 0.0001:
		right = Vector3.RIGHT
	else:
		right = right.normalized()

	var target_pos := global_position + forward * 25.0

	# 1. Waypoint navigation with anti-U-turn check
	if not waypoints.is_empty():
		current_wp = clampi(current_wp, 0, waypoints.size() - 1)
		var wp_node := waypoints[current_wp] as Node3D
		if wp_node != null:
			var to_wp := wp_node.global_position - global_position
			to_wp.y = 0.0
			var dist := to_wp.length()

			# Advance past waypoints behind the car so it never turns around
			if dist > 0.01:
				var dir := to_wp / dist
				if forward.dot(dir) < -0.25 and waypoints.size() > 1:
					current_wp = (current_wp + 1) % waypoints.size()
					wp_node = waypoints[current_wp] as Node3D
					if wp_node != null:
						to_wp = wp_node.global_position - global_position
						to_wp.y = 0.0
						dist = to_wp.length()

			# Look slightly ahead along the path segment for smoother cornering
			if waypoints.size() > 1:
				var next_idx := (current_wp + 1) % waypoints.size()
				var next_node := waypoints[next_idx] as Node3D
				if next_node != null:
					var seg := next_node.global_position - wp_node.global_position
					seg.y = 0.0
					if seg.length() > 0.01:
						target_pos = wp_node.global_position + seg.normalized() * minf(8.0, seg.length() * 0.5)
					else:
						target_pos = wp_node.global_position
				else:
					target_pos = wp_node.global_position
			else:
				target_pos = wp_node.global_position

			if dist < 12.0 and waypoints.size() > 1:
				current_wp = (current_wp + 1) % waypoints.size()

	# 2. Distance-scaled traffic following & single-car overtake
	var desired_throttle := 0.85
	var desired_brake := 0.0
	var desired_overtake_offset := 0.0

	if _ai_overtake_hold_timer > 0.0:
		_ai_overtake_hold_timer -= delta
	else:
		ai_overtake_side = 0.0

	var traffic_blocker := _find_car_ahead(forward, right, traffic_detect_distance)
	if traffic_blocker != null:
		var rel := traffic_blocker.global_position - global_position
		rel.y = 0.0
		var gap := rel.length()

		# Scale throttle down smoothly as gap shrinks so cars queue without piling up
		var speed_scale := clampf((gap - 10.0) / maxf(traffic_detect_distance - 10.0, 1.0), 0.0, 1.0)
		desired_throttle = lerpf(0.05, 0.85, speed_scale)

		if gap < 10.0:
			desired_throttle = 0.0
			desired_brake = clampf((10.0 - gap) / 8.0, 0.25, 0.85)
		elif gap < 18.0:
			desired_brake = 0.15

		# Only start an overtake if no other car is already closer behind this blocker
		var can_pass := gap < 28.0 and not _another_car_closer_to_blocker(traffic_blocker, gap)
		if _ai_overtake_hold_timer <= 0.0 and can_pass:
			var lateral := right.dot(rel)
			ai_overtake_side = -1.0 if lateral >= 0.0 else 1.0
			_ai_overtake_hold_timer = 3.2

	if _ai_overtake_hold_timer > 0.0:
		desired_overtake_offset = ai_overtake_side * 3.0

	ai_overtake_offset = lerpf(ai_overtake_offset, desired_overtake_offset, delta * 2.5)
	target_pos += right * ai_overtake_offset

	# 3. Smoothed steering and throttle
	var to_target := target_pos - global_position
	to_target.y = 0.0
	if to_target.length() > 0.2:
		var desired_dir := to_target.normalized()
		if forward.dot(desired_dir) < 0.0:
			desired_dir = (forward + right * signf(right.dot(desired_dir))).normalized()

		var signed_yaw := forward.signed_angle_to(desired_dir, Vector3.UP)
		var raw_steer := clampf(signed_yaw * 1.15, -0.65, 0.65)
		_ai_smooth_steer = lerpf(_ai_smooth_steer, raw_steer, delta * 4.5)
	else:
		_ai_smooth_steer = lerpf(_ai_smooth_steer, 0.0, delta * 5.0)

	var turn_factor := 1.0 - clampf(absf(_ai_smooth_steer) * 0.45, 0.0, 0.45)
	ai_throttle = clampf(desired_throttle * turn_factor, 0.0, 1.0)
	ai_brake = clampf(desired_brake, 0.0, 1.0)
	ai_steer = clampf(_ai_smooth_steer, -1.0, 1.0)


func _find_car_ahead(forward: Vector3, right: Vector3, max_dist: float) -> CarController:
	var best_car: CarController = null
	var best_dist := max_dist

	for node in get_tree().get_nodes_in_group("cars"):
		if node == self or not (node is CarController):
			continue
		var other := node as CarController
		if not is_instance_valid(other):
			continue
		var delta_pos := other.global_position - global_position
		delta_pos.y = 0.0
		var dist := delta_pos.length()
		if dist < 0.5 or dist > best_dist:
			continue
		var dir := delta_pos / dist
		if forward.dot(dir) > 0.75 and absf(right.dot(delta_pos)) < 4.5:
			best_dist = dist
			best_car = other

	return best_car


func _another_car_closer_to_blocker(blocker: CarController, my_gap: float) -> bool:
	for node in get_tree().get_nodes_in_group("cars"):
		if node == self or node == blocker or not (node is CarController):
			continue
		var other := node as CarController
		if not is_instance_valid(other):
			continue
		var to_blocker := blocker.global_position - other.global_position
		to_blocker.y = 0.0
		var other_gap := to_blocker.length()
		if other_gap < my_gap and other_gap < 30.0:
			var other_fwd := -other.transform.basis.z
			other_fwd.y = 0.0
			if other_fwd.length_squared() > 0.0001 and other_fwd.dot(to_blocker.normalized()) > 0.65:
				return true
	return false

func update_waypoint():
	if is_ai:
		_update_ai_waypoint()
	else:
		_update_player_waypoint()

func _find_nearest_car() -> CarController:
	var nearest: CarController = null
	var best_dist := 99999.0

	for body in get_tree().get_nodes_in_group("cars"):
		if body == self:
			continue
		if not (body is CarController):
			continue

		var cc := body as CarController
		var d := cc.global_position.distance_to(global_position)
		if d < best_dist:
			best_dist = d
			nearest = cc

	return nearest


func _find_closest_waypoint() -> int:
	var best := 0
	var best_dist := 999999.0
	for i in range(waypoints.size()):
		var d :int= waypoints[i].global_position.distance_to(global_position)
		if d < best_dist:
			best_dist = d
			best = i
	return best

func _update_player_waypoint():
	if waypoints.is_empty():
		return

	var wp := waypoints[current_wp] as Node3D

	var to_wp := wp.global_position - global_position
	to_wp.y = 0.0

	var dist := to_wp.length()

	# Slightly larger than before
	if dist < 25.0:
		current_wp = (current_wp + 1) % waypoints.size()
		return
		
func _update_ai_waypoint():
	if waypoints.is_empty():
		return

	var wp := waypoints[current_wp] as Node3D

	var to_wp := wp.global_position - global_position
	to_wp.y = 0.0

	var dist := to_wp.length()

	if dist < 15.0:
		current_wp = (current_wp + 1) % waypoints.size()
		return

func distance_to_finish_line(lapline: Node3D) -> float:
	return global_position.distance_to(lapline.global_position)
	
func distance_to_next_wp() -> float:
	if waypoints.is_empty():
		return 0.0

	var wp := waypoints[current_wp] as Node3D
	return global_position.distance_to(wp.global_position)
func distance_travelled_in_current_lap() -> float:
	if waypoints.is_empty():
		return 0.0

	# Compute full lap length
	var lap_dist: float = 0.0
	for i in range(waypoints.size()):
		var a: Vector3 = waypoints[i].global_position
		var b: Vector3 = waypoints[(i + 1) % waypoints.size()].global_position
		lap_dist += a.distance_to(b)

	# Distance covered so far in this lap
	var dist: float = 0.0
	for i in range(current_wp):
		var a: Vector3 = waypoints[i].global_position
		var b: Vector3 = waypoints[(i + 1) % waypoints.size()].global_position
		dist += a.distance_to(b)

	# Add partial segment from car to next waypoint
	var next_wp := waypoints[current_wp] as Node3D
	dist += global_position.distance_to(next_wp.global_position)

	# Clamp to lap length
	return clamp(dist, 0.0, lap_dist)

func _check_traffic(delta: float) -> float:
	if Modes.mode == "Cop Chase":
		return 0.0

	var forward: Vector3 = -transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var right: Vector3 = transform.basis.x.normalized()

	var best_avoid: float = 0.0

	# Traffic cars
	for body: Node in get_tree().get_nodes_in_group("traffic"):

		if not is_instance_valid(body):
			continue

		var offset: Vector3 = body.global_position - global_position
		offset.y = 0.0

		var distance: float = offset.length()

		if distance > 30.0:
			continue

		var direction: Vector3 = offset.normalized()

		var ahead: float = forward.dot(direction)

		if ahead < 0.45:
			continue

		var side: float = right.dot(direction)

		var strength: float = 1.0 - (distance / 30.0)

		if side > 0.0:
			best_avoid -= strength
		else:
			best_avoid += strength

	# AI + player cars
	for body: Node in get_tree().get_nodes_in_group("cars"):

		if body == self:
			continue

		if not (body is CarController):
			continue

		var other_car: CarController = body

		var offset: Vector3 = (
			other_car.global_position
			- global_position
		)

		offset.y = 0.0

		var distance: float = offset.length()

		if distance > 50.0:
			continue

		var direction: Vector3 = offset.normalized()

		var ahead: float = forward.dot(direction)

		if ahead < 0.45:
			continue

		var side: float = right.dot(direction)

		var strength: float = (
			1.0
			- (distance / 20.0)
		)

		if side > 0.0:
			best_avoid -= strength
		else:
			best_avoid += strength

	return clamp(
	best_avoid * 0.4,
	-0.15,
	0.15
)

func update_position_label() -> void:
	if not is_ai:
		return
	ensure_position_label()
	if position_label == null:
		return

	var show_label :bool= (
		Modes.mode == "Normal Race"
		or Modes.mode == "Duel"
		or Modes.mode == "Elimination"
	)

	position_label.visible = show_label

	if not show_label:
		return

	position_label.text = get_position_text()
func get_position_text() -> String:
	match race_position:
		1:
			return "1st"
		2:
			return "2nd"
		3:
			return "3rd"
		_:
			return str(race_position) + "th"
func ensure_position_label():
	if position_label != null:
		return

	position_label = Label3D.new()
	position_label.name = "PositionLabel"
	position_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	position_label.position = Vector3(0, 4.0, 0)
	position_label.pixel_size = 0.02
	position_label.modulate = Color.YELLOW
	position_label.text = "1st"

	add_child(position_label)


func update_engine_audio(delta: float, accel: float, speed_kmh: float) -> void:

	if not is_instance_valid(RevPlayer):
		return

	if not RevPlayer.playing:
		RevPlayer.play()

	engine_time += delta

	var p := get_engine_profile()

	var rpm_ratio: float = clamp((rpm - idle_rpm) / max(max_rpm - idle_rpm, 1.0), 0.0, 1.0)
	var load: float = clamp(accel, 0.0, 1.0)

	var target_pitch: float = audio_base_pitch * (0.55 + pow(rpm_ratio, p["curve"]) * p["pitch_range"])
	var target_db: float = lerp(p["idle_db"], p["load_db"], load)

	var idle_note: float = 0.0
	var combustion_note: float = 0.0
	var intake_note: float = 0.0
	var turbo_note: float = 0.0
	var blower_note: float = 0.0
	var flutter_note: float = 0.0

	var firing_rate: float = (rpm / 60.0) * (p["cylinders"] / 2.0)

	var fire: float = sin(engine_time * TAU * firing_rate)

	fire = sign(fire) * pow(abs(fire), 0.25)

	fire *= p["pulse_strength"]
	fire *= (1.0 - p["smoothness"] * 0.5)

	combustion_note += fire * 0.15

	match engine_type:

		EngineType.I4_NA:

			idle_note += sin(engine_time * 10.0) * 0.03
			intake_note += sin(engine_time * 35.0) * 0.04

		EngineType.I4_TURBO:

			idle_note += sin(engine_time * 12.0) * 0.04

			intake_note += sin(engine_time * 40.0) * 0.06
			intake_note += sin(engine_time * 20.0) * 0.04

		EngineType.I5_TURBO:

			idle_note += sin(engine_time * 11.0) * 0.08

			combustion_note += sin(engine_time * 43.0) * 0.18
			combustion_note += sin(engine_time * 23.0) * 0.15
			combustion_note += sin(engine_time * 11.0) * 0.12

		EngineType.I6_NA:

			idle_note += sin(engine_time * 18.0) * 0.01

			intake_note += sin(engine_time * 55.0) * 0.08
			intake_note += sin(engine_time * 90.0) * 0.04

		EngineType.I6_TURBO:

			intake_note += sin(engine_time * 60.0) * 0.10
			intake_note += sin(engine_time * 30.0) * 0.04

		EngineType.V6_NA:

			idle_note += sin(engine_time * 7.0) * 0.04

		EngineType.V6_SUPERCHARGED:

			idle_note += sin(engine_time * 8.0) * 0.05
			blower_note += rpm_ratio * 0.12

		EngineType.V8_LUXURY:

			idle_note += sin(engine_time * 4.0) * 0.01

		EngineType.V8_MUSCLE:

			idle_note += sin(engine_time * 4.0) * 0.15

			combustion_note += sin(engine_time * 6.0) * 0.25
			combustion_note += sin(engine_time * 3.0) * 0.20

		EngineType.V8_EXOTIC:

			combustion_note += sin(engine_time * 35.0) * 0.10
			combustion_note += sin(engine_time * 70.0) * 0.08

			intake_note += sin(engine_time * 120.0) * 0.05

		EngineType.V8_SUPERCHARGED:

			combustion_note += sin(engine_time * 14.0) * 0.10
			blower_note += rpm_ratio * 0.25

		EngineType.V10_EXOTIC:

			intake_note += sin(engine_time * 100.0) * 0.12
			intake_note += sin(engine_time * 180.0) * 0.08

		EngineType.V10_MUSCLE:

			idle_note += sin(engine_time * 3.5) * 0.20

			combustion_note += sin(engine_time * 5.0) * 0.22
			combustion_note += sin(engine_time * 2.5) * 0.18

		EngineType.V12_GT:

			intake_note += sin(engine_time * 120.0) * 0.02

		EngineType.V12_EXOTIC:

			intake_note += sin(engine_time * 150.0) * 0.06
			intake_note += sin(engine_time * 240.0) * 0.03

		EngineType.DIESEL_I6:

			idle_note += sin(engine_time * 2.8) * 0.12

			combustion_note += sin(engine_time * 2.8) * 0.18

		EngineType.DIESEL_V6:

			idle_note += sin(engine_time * 2.2) * 0.15

			combustion_note += sin(engine_time * 2.2) * 0.22

		EngineType.DIESEL_V8:

			idle_note += sin(engine_time * 1.7) * 0.20

			combustion_note += sin(engine_time * 1.7) * 0.30

	if has_turbo:

		var turbo_factor: float = pow(rpm_ratio, 2.0) * load

		turbo_note += turbo_factor * 0.45

		target_db += turbo_factor * 6.0

		if load < 0.05 and rpm_ratio > 0.60:
			flutter_note += sin(engine_time * 110.0) * 0.10
			flutter_note += sin(engine_time * 170.0) * 0.06

	if has_supercharger:

		var blower_factor: float = rpm_ratio

		blower_note += blower_factor * 0.60
		blower_note += sin(engine_time * 180.0) * blower_factor * 0.08

		target_db += blower_factor * 5.0

	target_pitch += load * p["throttle_response"] * (0.35 + rpm_ratio)

	target_pitch += combustion_note
	target_pitch += idle_note
	target_pitch += intake_note
	target_pitch += turbo_note
	target_pitch += blower_note
	target_pitch += flutter_note

	target_db += abs(combustion_note) * 4.0
	target_db += abs(idle_note) * 2.0
	target_db += abs(intake_note) * 2.0
	target_db += abs(turbo_note) * 2.0
	target_db += abs(blower_note) * 2.0

	if load > 0.90:
		target_pitch += pow(rpm_ratio, 1.5) * 0.20

	if load < 0.05:
		target_pitch -= rpm_ratio * 0.10

	if shifting:
		target_pitch *= 0.85

	if nitro_active:
		target_pitch += 0.35
		target_db += 4.0

	target_pitch = clamp(target_pitch, 0.50, 3.50)

	engine_pitch_smoothed = lerp(engine_pitch_smoothed, target_pitch, 1.0 - exp(-delta * 5.0))
	engine_volume_smoothed = lerp(engine_volume_smoothed, target_db, 1.0 - exp(-delta * 7.0))

	RevPlayer.pitch_scale = engine_pitch_smoothed

	if engine_type == EngineType.DIESEL_I6 or engine_type == EngineType.DIESEL_V6 or engine_type == EngineType.DIESEL_V8:
		RevPlayer.volume_db = clamp(engine_volume_smoothed, -40.0, 8.0)
	else:
		RevPlayer.volume_db = clamp(engine_volume_smoothed, -40.0, 6.0)
func _find_and_add_car_exceptions(node: Node) -> void:

	if Modes.mode == "Cop Chase":
		return

	for child in node.get_children():

		if child is CarController and child != self:
			add_collision_exception_with(child)

		if child.get_child_count() > 0:
			_find_and_add_car_exceptions(child)
func set_body_kit(kit: int) -> void:
	body_kit = kit

	var kit1 := get_node_or_null("ModelRoot/BodyKit1")
	var kit2 := get_node_or_null("ModelRoot/BodyKit2")

	if kit1:
		kit1.visible = false

	if kit2:
		kit2.visible = false

	if kit == 1 and kit1:
		kit1.visible = true

	elif kit == 2 and kit2:
		kit2.visible = true
func apply_material_recursive(node: Node) -> void:

	for child in node.get_children():

		if child is MeshInstance3D:

			if child.mesh == null:
				continue

			for i in range(child.mesh.get_surface_count()):

				var mat :BaseMaterial3D= child.mesh.surface_get_material(i)

				if mat is BaseMaterial3D:

					var new_mat := mat.duplicate()

					new_mat.metallic = 1.0
					new_mat.roughness = 0.05
					new_mat.specular = 1.0

					child.set_surface_override_material(i, new_mat)

		apply_material_recursive(child)
func get_engine_profile() -> Dictionary:

	match engine_type:

		EngineType.I4_NA:
			return {
				"curve": 1.2,
				"pitch_range": 1.2,
				"idle_db": -22.0,
				"load_db": -5.0,
				"throttle_response": 0.45,
				"cylinders": 4,
				"pulse_strength": 0.25,
				"smoothness": 0.70
			}

		EngineType.I4_TURBO:
			return {
				"curve": 1.0,
				"pitch_range": 1.6,
				"idle_db": -20.0,
				"load_db": -2.0,
				"throttle_response": 0.75,
				"cylinders": 4,
				"pulse_strength": 0.40,
				"smoothness": 0.55
			}

		EngineType.I5_TURBO:
			return {
				"curve": 0.9,
				"pitch_range": 1.8,
				"idle_db": -18.0,
				"load_db": 0.0,
				"throttle_response": 0.90,
				"cylinders": 5,
				"pulse_strength": 0.80,
				"smoothness": 0.30
			}

		EngineType.I6_NA:
			return {
				"curve": 1.5,
				"pitch_range": 1.9,
				"idle_db": -22.0,
				"load_db": -3.0,
				"throttle_response": 0.55,
				"cylinders": 6,
				"pulse_strength": 0.05,
				"smoothness": 1.00
			}

		EngineType.I6_TURBO:
			return {
				"curve": 1.3,
				"pitch_range": 2.0,
				"idle_db": -20.0,
				"load_db": -1.0,
				"throttle_response": 0.75,
				"cylinders": 6,
				"pulse_strength": 0.15,
				"smoothness": 0.90
			}

		EngineType.V6_NA:
			return {
				"curve": 1.1,
				"pitch_range": 1.5,
				"idle_db": -20.0,
				"load_db": -2.0,
				"throttle_response": 0.55,
				"cylinders": 6,
				"pulse_strength": 0.25,
				"smoothness": 0.80
			}

		EngineType.V6_SUPERCHARGED:
			return {
				"curve": 1.0,
				"pitch_range": 1.6,
				"idle_db": -18.0,
				"load_db": 1.0,
				"throttle_response": 0.90,
				"cylinders": 6,
				"pulse_strength": 0.25,
				"smoothness": 0.75
			}

		EngineType.V8_LUXURY:
			return {
				"curve": 2.0,
				"pitch_range": 0.40,
				"idle_db": -28.0,
				"load_db": -10.0,
				"throttle_response": 0.10,
				"cylinders": 8,
				"pulse_strength": 0.01,
				"smoothness": 1.00
			}

		EngineType.V8_MUSCLE:
			return {
				"curve": 0.8,
				"pitch_range": 0.9,
				"idle_db": -14.0,
				"load_db": 2.0,
				"throttle_response": 0.35,
				"cylinders": 8,
				"pulse_strength": 1.00,
				"smoothness": 0.15
			}

		EngineType.V8_EXOTIC:
			return {
				"curve": 1.5,
				"pitch_range": 2.4,
				"idle_db": -18.0,
				"load_db": 3.0,
				"throttle_response": 0.80,
				"cylinders": 8,
				"pulse_strength": 0.08,
				"smoothness": 0.95
			}

		EngineType.V8_SUPERCHARGED:
			return {
				"curve": 1.2,
				"pitch_range": 1.8,
				"idle_db": -16.0,
				"load_db": 4.0,
				"throttle_response": 0.90,
				"cylinders": 8,
				"pulse_strength": 0.20,
				"smoothness": 0.70
			}

		EngineType.V10_EXOTIC:
			return {
				"curve": 2.0,
				"pitch_range": 3.0,
				"idle_db": -16.0,
				"load_db": 6.0,
				"throttle_response": 1.00,
				"cylinders": 10,
				"pulse_strength": 0.03,
				"smoothness": 1.00
			}

		EngineType.V10_MUSCLE:
			return {
				"curve": 0.8,
				"pitch_range": 1.1,
				"idle_db": -10.0,
				"load_db": 5.0,
				"throttle_response": 0.40,
				"cylinders": 10,
				"pulse_strength": 1.20,
				"smoothness": 0.15
			}

		EngineType.V12_GT:
			return {
				"curve": 1.8,
				"pitch_range": 1.8,
				"idle_db": -22.0,
				"load_db": -1.0,
				"throttle_response": 0.30,
				"cylinders": 12,
				"pulse_strength": 0.01,
				"smoothness": 1.00
			}

		EngineType.V12_EXOTIC:
			return {
				"curve": 2.2,
				"pitch_range": 3.2,
				"idle_db": -15.0,
				"load_db": 7.0,
				"throttle_response": 0.95,
				"cylinders": 12,
				"pulse_strength": 0.02,
				"smoothness": 1.00
			}

		EngineType.DIESEL_I6:
			return {
				"curve": 0.6,
				"pitch_range": 0.50,
				"idle_db": -10.0,
				"load_db": 2.0,
				"throttle_response": 0.10,
				"cylinders": 6,
				"pulse_strength": 0.80,
				"smoothness": 0.25
			}

		EngineType.DIESEL_V6:
			return {
				"curve": 0.5,
				"pitch_range": 0.45,
				"idle_db": -9.0,
				"load_db": 3.0,
				"throttle_response": 0.10,
				"cylinders": 6,
				"pulse_strength": 1.00,
				"smoothness": 0.15
			}

		EngineType.DIESEL_V8:
			return {
				"curve": 0.4,
				"pitch_range": 0.25,
				"idle_db": -7.0,
				"load_db": 4.0,
				"throttle_response": 0.08,
				"cylinders": 8,
				"pulse_strength": 1.50,
				"smoothness": 0.05
			}

	return {}
