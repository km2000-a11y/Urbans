extends Node

var player_car_path: String = ""

var player_car: CarController = null
var cop_cars: Array[CarController] = []

var chase_active := false

var total_time := 150.0
var time_left := 150.0

var hud: Node = null
var main_scene: Node = null

const COP_COUNT := 30
const COP_SCENE := preload("res://Scenes/police_caprice.tscn")

signal chase_failed()
signal chase_completed()
signal time_left_updated(time_left)

func spawn_chase(scene: Node) -> void:

	chase_active = false

	if player_car and player_car.is_inside_tree():
		player_car.queue_free()

	for cop in cop_cars:
		if cop and cop.is_inside_tree():
			cop.queue_free()

	cop_cars.clear()

	await get_tree().process_frame

	main_scene = scene

	var root := scene.get_node(
		TrackName.track_name
	)

	var wp_root := scene.find_child(
		"Waypoints",
		true,
		false
	)

	var wp_list := []

	if wp_root:
		wp_list = wp_root.get_children()

	# PLAYER

	var player_scene := load(
		player_car_path
	)

	player_car = player_scene.instantiate() as CarController

	player_car.is_ai = false
	player_car.controls_enabled = false
	player_car.driver_name = "Fugitive"
	player_car.car_name = Cars.selected_car_name

	player_car.global_transform = root.get_node(
		"SpawnPoint"
	).global_transform

	scene.add_child(player_car)

	player_car.apply_stats()

	_apply_player_color(
		player_car
	)

	# COPS

	for i in range(COP_COUNT):
		var cop := COP_SCENE.instantiate() as CarController
		cop.target_car = player_car
		if wp_list.is_empty():
			break

		
		if i < 8:
			cop.police_role = 0 # Chasers

		elif i < 14:
			cop.police_role = 1 # Interceptors

		else:
			cop.police_role = 2 # Roadblocks
		scene.add_child(cop)

		cop.add_to_group("cars")

		cop.is_ai = true
		cop.controls_enabled = false

		cop.driver_name = "Police"
		cop.car_name = "Brutus Sheriff"

		var wp := wp_list[
			i % wp_list.size()
		] as Node3D

		var offset := Vector3(
			randf_range(-8.0, 8.0),
			0.0,
			randf_range(-8.0, 8.0)
		)

		cop.global_position = (
			wp.global_position
			+ offset
		)

		cop.look_at(
			player_car.global_position,
			Vector3.UP
		)

		cop.top_speed_kmh *= 1.25
		cop.zero_to_hundred *= 0.60

		cop.apply_stats()

		cop_cars.append(cop)

	await get_tree().process_frame
	await get_tree().process_frame

	# PLAYER CAMERA ONLY

	for cam in scene.find_children(
		"*",
		"Camera3D",
		true,
		false
	):
		cam.current = false

	if player_car.has_node("Camera3D"):
		player_car.get_node(
			"Camera3D"
		).current = true

	if wp_root:

		player_car.set_waypoints(
			wp_root
		)

		for cop in cop_cars:
			cop.set_waypoints(
				wp_root
			)

	time_left = total_time

	hud = scene.get_node_or_null(
		"CopChaseHud"
	)

	if hud:
		hud.update_time_left(
			time_left
		)

	RaceResults.clear()

	scene.get_node(
		"Start"
	).start_countdown(
		get_all_race_cars()
	)
func on_countdown_finished():

	chase_active = true

	if player_car:
		player_car.controls_enabled = true

	for cop in cop_cars:

		if is_instance_valid(cop):
			cop.controls_enabled = true

	MusicManager.play_race_music()
func update_chase(delta: float) -> void:

	if not chase_active:
		return

	if not is_instance_valid(player_car):
		return

	time_left -= delta

	if hud:
		hud.update_time_left(
			time_left
		)

	emit_signal(
		"time_left_updated",
		time_left
	)

	# LOSE IF TIME RUNS OUT

	if time_left <= 0.0:
		chase_active = false
		player_car.controls_enabled = false
		player_car.race_finished = true
		emit_signal("chase_completed")

func player_completed_lap():

	if not chase_active:
		return

	chase_active = false

	if player_car:
		player_car.controls_enabled = false
		player_car.race_finished = true

	emit_signal(
		"chase_completed"
	)

func get_all_race_cars() -> Array:

	var arr := []

	if player_car:
		arr.append(
			player_car
		)

	for cop in cop_cars:
		arr.append(
			cop
		)

	return arr

func _apply_player_color(
	car: CarController
) -> void:

	if car.car_name == "Brutus Sheriff":
		return

	var color := Cars.selected_color

	if car.has_node(
		"ModelRoot/Body"
	):

		var body := car.get_node(
			"ModelRoot/Body"
		)

		for child in body.get_children():

			if child is MeshInstance3D:

				var mat :BaseMaterial3D= child.get_active_material(
					0
				)

				if mat is BaseMaterial3D:
					mat.albedo_color = color
