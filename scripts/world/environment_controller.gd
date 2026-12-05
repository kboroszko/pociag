class_name EnvironmentController
extends Node3D
## Manages stylized Orient Express interior lighting moods and subtle cool
## moonlight for the exterior railway tracks without altering interior reflections.

@export var sun_light: DirectionalLight3D
@export var fill_light: DirectionalLight3D
@export var world_env: WorldEnvironment
@export var island_container: Node3D
@export var countryside: CountrysideScroller
@export var hover_amplitude: float = 0.0
@export var hover_speed: float = 0.9

var _env: Environment
var _sky_mat: ProceduralSkyMaterial
var _exterior_moon: DirectionalLight3D
var _exterior_fill: DirectionalLight3D


func _ready() -> void:
	_configure_environment()
	_configure_exterior_lights()


func _configure_environment() -> void:
	if world_env != null and world_env.environment != null:
		_env = world_env.environment
		return

	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY

	var sky: Sky = Sky.new()
	_sky_mat = ProceduralSkyMaterial.new()
	# Deep twilight / night sky outside train windows (preserves interior glass/mirror reflections)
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


func _configure_exterior_lights() -> void:
	# Keep interior lights strictly on Layer 1 so carriage interior lighting & reflections stay unchanged
	if sun_light != null:
		sun_light.light_cull_mask = 1
	if fill_light != null:
		fill_light.light_cull_mask = 1

	# Cool moonlit key light for exterior tracks & props (Layer 2 only)
	_exterior_moon = DirectionalLight3D.new()
	_exterior_moon.name = "ExteriorMoonLight"
	_exterior_moon.light_cull_mask = 2
	_exterior_moon.light_color = Color(0.60, 0.74, 0.98)
	_exterior_moon.light_energy = 0.70
	_exterior_moon.shadow_enabled = false
	_exterior_moon.rotation_degrees = Vector3(-40.0, 28.0, 0.0)
	add_child(_exterior_moon)

	# Soft night ambient fill for exterior (Layer 2 only)
	_exterior_fill = DirectionalLight3D.new()
	_exterior_fill.name = "ExteriorFillLight"
	_exterior_fill.light_cull_mask = 2
	_exterior_fill.light_color = Color(0.30, 0.42, 0.68)
	_exterior_fill.light_energy = 0.34
	_exterior_fill.shadow_enabled = false
	_exterior_fill.rotation_degrees = Vector3(-25.0, -145.0, 0.0)
	add_child(_exterior_fill)


func apply_mood(mood: String) -> void:
	if _env == null:
		_configure_environment()
	if _exterior_moon == null:
		_configure_exterior_lights()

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
			_exterior_moon.light_energy = 0.52
			_exterior_fill.light_energy = 0.24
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
			_exterior_moon.light_energy = 0.70
			_exterior_fill.light_energy = 0.34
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
			_exterior_moon.light_energy = 0.70
			_exterior_fill.light_energy = 0.34
