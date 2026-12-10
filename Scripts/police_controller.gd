class_name PoliceController
extends CarController

@export var target_car: CarController

var pursuit_distance: float = 25.0
var attack_distance: float = 12.0
var intercept_strength: float = 0.75

func _update_ai_inputs(delta: float) -> void:

	if not is_instance_valid(target_car):
		ai_throttle = 0.0
		ai_brake = 1.0
		ai_steer = 0.0
		return

	var to_target: Vector3 = target_car.global_position - global_position
	to_target.y = 0.0

	var distance: float = to_target.length()

	if distance < 0.1:
		ai_throttle = 0.0
		ai_brake = 1.0
		ai_steer = 0.0
		return

	var player_velocity: Vector3 = target_car.velocity

	var prediction_time: float = clamp(
		distance / 50.0,
		0.2,
		1.0
	)

	var predicted_position: Vector3 = target_car.global_position + player_velocity * prediction_time

	var pursuit_target: Vector3 = predicted_position

	if distance < attack_distance:

		pursuit_target = target_car.global_position

	elif distance < pursuit_distance:

		pursuit_target = target_car.global_position + player_velocity * intercept_strength

	var desired_direction: Vector3 = pursuit_target - global_position
	desired_direction.y = 0.0
	desired_direction = desired_direction.normalized()

	var forward: Vector3 = -transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var angle: float = forward.signed_angle_to(
		desired_direction,
		Vector3.UP
	)

	ai_steer = clamp(
		angle * 2.5,
		-1.0,
		1.0
	)

	ai_throttle = 1.0
	ai_brake = 0.0

	if abs(angle) > 1.5:
		ai_brake = 0.25

	if distance < 8.0:

		var attack_direction: Vector3 = to_target.normalized()

		var attack_angle: float = forward.signed_angle_to(
			attack_direction,
			Vector3.UP
		)

		ai_steer = clamp(
			attack_angle * 5.0,
			-1.0,
			1.0
		)

		ai_throttle = 1.0
		ai_brake = 0.0

	if avg_speed < 5.0:

		stuck_time += delta

	else:

		stuck_time = 0.0

	if stuck_time > 2.0 and not unstucking:

		unstucking = true
		unstuck_time = 1.5
		reversing = true
		stuck_time = 0.0

	if unstucking:

		unstuck_time -= delta

		ai_throttle = 1.0
		ai_brake = 0.0
		ai_steer = randf_range(-1.0, 1.0)

		if unstuck_time <= 0.0:

			unstucking = false
			reversing = false

		return
