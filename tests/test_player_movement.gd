class_name TestPlayerMovement
extends RefCounted
## Verifies camera-relative velocity calculation and island boundary clamping.


static func run(t: TestAssert) -> void:
	var fwd: Vector3 = Vector3(0.0, 0.0, -1.0)
	var right: Vector3 = Vector3(1.0, 0.0, 0.0)

	# Pressing UP (input.y = -1) moves along +forward (0, -1 in XZ)
	var vel_up: Vector2 = PlayerController.compute_next_horizontal_velocity(
		Vector2.ZERO,
		Vector2(0.0, -1.0),
		fwd,
		right,
		5.0,
		50.0,
		20.0,
		0.1
	)
	t.near(vel_up.x, 0.0, 0.001, "Forward input has zero X velocity")
	t.near(vel_up.y, -5.0, 0.001, "Forward input accelerates along -Z")

	# Deceleration toward zero when input is zero
	var vel_dec: Vector2 = PlayerController.compute_next_horizontal_velocity(
		Vector2(4.0, 0.0),
		Vector2.ZERO,
		fwd,
		right,
		5.0,
		24.0,
		20.0,
		0.1
	)
	t.near(vel_dec.x, 2.0, 0.001, "Zero input decelerates horizontally")

	# Boundary clamp prevents leaving island and removes outward velocity
	var clamped: Dictionary = PlayerController.clamp_to_island_radius(
		Vector2(10.0, 0.0),
		Vector2(3.0, 2.0),
		8.8
	)
	var c_pos: Vector2 = clamped["pos"]
	var c_vel: Vector2 = clamped["vel"]
	t.near(c_pos.length(), 8.8, 0.001, "Position clamped to island walk radius")
	t.near(c_vel.x, 0.0, 0.001, "Outward velocity stripped at edge")
	t.near(c_vel.y, 2.0, 0.001, "Tangential velocity preserved for smooth edge sliding")
