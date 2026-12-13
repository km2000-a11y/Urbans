extends CharacterBody3D

@export var base_speed := 18.0
@export var turn_speed := 3.0
@export var waypoint_reach_distance := 8.0
@export var front_ray_length := 25.0

const GRAVITY := 30.0

var current_speed := 18.0

var current_wp := 0
var waypoints : Array = []

var target_steer := 0.0
var current_steer := 0.0

func set_waypoints(root: Node) -> void:
	waypoints.clear()

	for child in root.get_children():
		if child is Node3D:
			waypoints.append(child)

func _physics_process(delta: float) -> void:

	if waypoints.is_empty():
		return

	var wp := waypoints[current_wp] as Node3D

	var to_wp := wp.global_position - global_position
	to_wp.y = 0.0

	if to_wp.length() < waypoint_reach_distance:
		current_wp = (current_wp + 1) % waypoints.size()
		wp = waypoints[current_wp]

	var desired_dir := (
		wp.global_position - global_position
	).normalized()

	var forward := -transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var angle := forward.signed_angle_to(
		desired_dir,
		Vector3.UP
	)

	target_steer = clamp(
		angle,
		-0.25,
		0.25
	)

	current_speed = move_toward(
		current_speed,
		base_speed,
		delta * 2.0
	)

	for body in get_tree().get_nodes_in_group("cars"):

		if not (body is CarController):
			continue

		var car := body as CarController

		var offset := car.global_position - global_position
		offset.y = 0.0

		var dist := offset.length()

		if dist > 20.0:
			continue

		var side := transform.basis.x.dot(
			offset.normalized()
		)

		var avoid_strength := (
			20.0 - dist
		) / 20.0

		if side > 0.0:
			target_steer -= avoid_strength * 0.45
		else:
			target_steer += avoid_strength * 0.45

		current_speed = move_toward(
			current_speed,
			base_speed * 1.15,
			delta * 3.0
		)

	current_steer = move_toward(
		current_steer,
		target_steer,
		turn_speed * delta
	)

	rotation.y += (
		current_steer
		* turn_speed
		* delta
	)

	var target_velocity := (
		-transform.basis.z
		* current_speed
	)

	velocity.x = lerp(
		velocity.x,
		target_velocity.x,
		delta * 4.0
	)

	velocity.z = lerp(
		velocity.z,
		target_velocity.z,
		delta * 4.0
	)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.01

	move_and_slide()
