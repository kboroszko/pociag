class_name EnvironmentController
extends Node3D
## Manages stylized Orient Express lighting moods (warm luxury, dark suspense, industrial)
## and sky atmosphere outside the train windows.

@export var sun_light: DirectionalLight3D
@export var fill_light: DirectionalLight3D
@export var world_env: WorldEnvironment
@export var island_container: Node3D
@export var hover_amplitude: float = 0.0
@export var hover_speed: float = 0.9

var _env: Environment
var _sky_mat: ProceduralSkyMaterial


func _ready() -> void:
	_configure_environment()


func _configure_environment() -> void:
	if world_env != null and world_env.environment != null:
		_env = world_env.environment
		return

	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY

	var sky: Sky = Sky.new()
	_sky_mat = ProceduralSkyMaterial.new()
	# Deep twilight / night sky outside train windows
	_sky_mat.sky_top_color = Color(0.05, 0.08, 0.16)
	_sky_mat.sky_horizon_color = Color(0.14, 0.19, 0.30)
	_sky_mat.ground_bottom_color = Color(0.04, 0.05, 0.08)
	_sky_mat.ground_horizon_color = Color(0.10, 0.13, 0.22)
	_sky_mat.sun_angle_max = 12.0
	sky.sky_material = _sky_mat
	_env.sky = sky

	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.32, 0.26, 0.20)
	_env.ambient_light_energy = 0.55
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.05

	if world_env != null:
		world_env.environment = _env


func apply_mood(mood: String) -> void:
	if _env == null:
		_configure_environment()

	match mood:
		"dark_suspense":
			_env.ambient_light_color = Color(0.05, 0.07, 0.13)
			_env.ambient_light_energy = 0.18
			_env.tonemap_exposure = 0.92
			if sun_light != null:
				sun_light.light_color = Color(0.45, 0.58, 0.88)
				sun_light.light_energy = 0.14
			if fill_light != null:
				fill_light.light_color = Color(0.28, 0.36, 0.62)
				fill_light.light_energy = 0.08
		"baggage_industrial":
			_env.ambient_light_color = Color(0.28, 0.24, 0.20)
			_env.ambient_light_energy = 0.50
			_env.tonemap_exposure = 1.02
			if sun_light != null:
				sun_light.light_color = Color(1.0, 0.88, 0.70)
				sun_light.light_energy = 0.62
			if fill_light != null:
				fill_light.light_color = Color(0.62, 0.72, 0.86)
				fill_light.light_energy = 0.22
		_:
			# "luxury_warm"
			_env.ambient_light_color = Color(0.38, 0.28, 0.18)
			_env.ambient_light_energy = 0.58
			_env.tonemap_exposure = 1.06
			if sun_light != null:
				sun_light.light_color = Color(1.0, 0.92, 0.76)
				sun_light.light_energy = 0.68
			if fill_light != null:
				fill_light.light_color = Color(0.66, 0.78, 0.95)
				fill_light.light_energy = 0.22
