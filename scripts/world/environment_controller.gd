class_name EnvironmentController
extends Node3D
## Manages stylized Orient Express interior lighting moods, exterior countryside
## sunlight/fog atmosphere, subtle sunlight modulation, and passing tree window shadows.

@export var sun_light: DirectionalLight3D
@export var fill_light: DirectionalLight3D
@export var world_env: WorldEnvironment
@export var island_container: Node3D
@export var countryside: CountrysideScroller
@export var hover_amplitude: float = 0.0
@export var hover_speed: float = 0.9

var _env: Environment
var _sky_mat: ProceduralSkyMaterial
var _exterior_sun: DirectionalLight3D
var _exterior_fill: DirectionalLight3D
var _window_shaft_light: DirectionalLight3D

var _current_mood: String = "luxury_warm"
var _base_ext_sun_energy: float = 1.18
var _base_shaft_energy: float = 0.24
var _elapsed: float = 0.0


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
	_sky_mat.sky_top_color = Color(0.28, 0.60, 0.92)
	_sky_mat.sky_horizon_color = Color(0.70, 0.86, 0.98)
	_sky_mat.ground_bottom_color = Color(0.32, 0.52, 0.34)
	_sky_mat.ground_horizon_color = Color(0.64, 0.82, 0.95)
	_sky_mat.sun_angle_max = 14.0
	sky.sky_material = _sky_mat
	_env.sky = sky

	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.38, 0.30, 0.22)
	_env.ambient_light_energy = 0.58
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.06

	# Atmospheric depth fog starting strictly past the carriage interior (depth ~32)
	_env.fog_enabled = true
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_light_color = Color(0.68, 0.85, 0.98)
	_env.fog_light_energy = 0.90
	_env.fog_density = 0.36
	_env.fog_depth_begin = 38.0
	_env.fog_depth_end = 78.0

	if world_env != null:
		world_env.environment = _env


func _configure_exterior_lights() -> void:
	# Keep existing interior lights strictly on Layer 1 so interior gameplay lighting is untouched
	if sun_light != null:
		sun_light.light_cull_mask = 1
	if fill_light != null:
		fill_light.light_cull_mask = 1

	# Primary sunlit exterior key light (Layer 2 only)
	_exterior_sun = DirectionalLight3D.new()
	_exterior_sun.name = "ExteriorSunLight"
	_exterior_sun.light_cull_mask = 2
	_exterior_sun.light_color = Color(1.0, 0.96, 0.86)
	_exterior_sun.light_energy = _base_ext_sun_energy
	_exterior_sun.shadow_enabled = false
	_exterior_sun.rotation_degrees = Vector3(-42.0, 28.0, 0.0)
	add_child(_exterior_sun)

	# Soft cool sky-blue fill light for exterior shadowed facets (Layer 2 only)
	_exterior_fill = DirectionalLight3D.new()
	_exterior_fill.name = "ExteriorFillLight"
	_exterior_fill.light_cull_mask = 2
	_exterior_fill.light_color = Color(0.62, 0.80, 1.0)
	_exterior_fill.light_energy = 0.42
	_exterior_fill.shadow_enabled = false
	_exterior_fill.rotation_degrees = Vector3(-28.0, -145.0, 0.0)
	add_child(_exterior_fill)

	# Window sun-shaft light shining from -Z/+Y through carriage windows onto floor & carpet
	# Casts real moving shadows from passing foreground trees & telegraph poles!
	_window_shaft_light = DirectionalLight3D.new()
	_window_shaft_light.name = "WindowSunShaftLight"
	_window_shaft_light.light_cull_mask = 3
	_window_shaft_light.light_color = Color(1.0, 0.94, 0.78)
	_window_shaft_light.light_energy = _base_shaft_energy
	_window_shaft_light.shadow_enabled = true
	_window_shaft_light.shadow_bias = 0.03
	_window_shaft_light.shadow_blur = 2.0
	_window_shaft_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_window_shaft_light.directional_shadow_max_distance = 36.0
	# Light shines along -Z_basis: pitch -27 deg around X, yaw 170 deg around Y -> from (-Z, +Y) toward (+Z, -Y)
	_window_shaft_light.rotation_degrees = Vector3(-27.0, 168.0, 0.0)
	add_child(_window_shaft_light)


func _process(delta: float) -> void:
	if GameManager.current_state == GameManager.GameState.PAUSED:
		return
	_elapsed += delta

	# Subtle sunlight modulation as clouds drift overhead
	var sun_wave: float = 1.0 + 0.08 * sin(_elapsed * 0.35) + 0.04 * sin(_elapsed * 0.83)
	if _exterior_sun != null:
		_exterior_sun.light_energy = _base_ext_sun_energy * sun_wave
	if _window_shaft_light != null and _base_shaft_energy > 0.0:
		_window_shaft_light.light_energy = _base_shaft_energy * sun_wave


func apply_mood(mood: String) -> void:
	_current_mood = mood
	if _env == null:
		_configure_environment()
	if _exterior_sun == null:
		_configure_exterior_lights()

	match mood:
		"dark_suspense":
			_env.ambient_light_color = Color(0.05, 0.07, 0.13)
			_env.ambient_light_energy = 0.18
			_env.tonemap_exposure = 0.94
			_env.fog_light_color = Color(0.11, 0.17, 0.30)
			_env.fog_light_energy = 0.80
			if _sky_mat != null:
				_sky_mat.ground_bottom_color = Color(0.06, 0.10, 0.18)
				_sky_mat.ground_horizon_color = Color(0.14, 0.21, 0.36)
			if sun_light != null:
				sun_light.light_color = Color(0.45, 0.58, 0.88)
				sun_light.light_energy = 0.14
			if fill_light != null:
				fill_light.light_color = Color(0.28, 0.36, 0.62)
				fill_light.light_energy = 0.08
			_base_ext_sun_energy = 0.52
			_exterior_sun.light_color = Color(0.58, 0.72, 0.98)
			_exterior_fill.light_color = Color(0.32, 0.44, 0.72)
			_exterior_fill.light_energy = 0.30
			_base_shaft_energy = 0.0
			_window_shaft_light.light_energy = 0.0
		"baggage_industrial":
			_env.ambient_light_color = Color(0.28, 0.24, 0.20)
			_env.ambient_light_energy = 0.50
			_env.tonemap_exposure = 1.02
			_env.fog_light_color = Color(0.68, 0.85, 0.98)
			_env.fog_light_energy = 0.95
			if _sky_mat != null:
				_sky_mat.ground_bottom_color = Color(0.32, 0.52, 0.34)
				_sky_mat.ground_horizon_color = Color(0.64, 0.82, 0.95)
			if sun_light != null:
				sun_light.light_color = Color(1.0, 0.88, 0.70)
				sun_light.light_energy = 0.62
			if fill_light != null:
				fill_light.light_color = Color(0.62, 0.72, 0.86)
				fill_light.light_energy = 0.22
			_base_ext_sun_energy = 1.16
			_exterior_sun.light_color = Color(1.0, 0.96, 0.86)
			_exterior_fill.light_color = Color(0.62, 0.80, 1.0)
			_exterior_fill.light_energy = 0.42
			_base_shaft_energy = 0.22
			_window_shaft_light.light_energy = _base_shaft_energy
		_:
			# "luxury_warm"
			_env.ambient_light_color = Color(0.38, 0.28, 0.18)
			_env.ambient_light_energy = 0.58
			_env.tonemap_exposure = 1.06
			_env.fog_light_color = Color(0.68, 0.85, 0.98)
			_env.fog_light_energy = 0.95
			if _sky_mat != null:
				_sky_mat.ground_bottom_color = Color(0.32, 0.52, 0.34)
				_sky_mat.ground_horizon_color = Color(0.64, 0.82, 0.95)
			if sun_light != null:
				sun_light.light_color = Color(1.0, 0.92, 0.76)
				sun_light.light_energy = 0.68
			if fill_light != null:
				fill_light.light_color = Color(0.66, 0.78, 0.95)
				fill_light.light_energy = 0.22
			_base_ext_sun_energy = 1.20
			_exterior_sun.light_color = Color(1.0, 0.95, 0.84)
			_exterior_fill.light_color = Color(0.62, 0.80, 1.0)
			_exterior_fill.light_energy = 0.44
			_base_shaft_energy = 0.32
			_window_shaft_light.light_energy = _base_shaft_energy

	if countryside != null:
		countryside.set_sky_mood(mood)
