class_name EnvironmentController
extends Node3D
## Manages stylized Orient Express interior lighting moods across all 6 Acts
## and subtle cool moonlight for the exterior railway tracks without altering interior reflections.

@export var sun_light: DirectionalLight3D
@export var fill_light: DirectionalLight3D
@export var world_env: WorldEnvironment
@export var island_container: Node3D
@export var countryside: CountrysideScroller
@export var hover_amplitude: float = 0.0
@export var hover_speed: float = 0.9

const MOOD_PRESETS: Dictionary = {
	"luxury_warm": {
		"amb_col": Color(0.38, 0.28, 0.18), "amb_e": 0.58, "exp": 1.06,
		"sun_col": Color(1.0, 0.92, 0.76), "sun_e": 0.68,
		"fill_col": Color(0.66, 0.78, 0.95), "fill_e": 0.22,
		"sky_top": Color(0.05, 0.08, 0.16), "sky_hor": Color(0.14, 0.19, 0.30),
	},
	"dark_suspense": {
		"amb_col": Color(0.05, 0.07, 0.13), "amb_e": 0.18, "exp": 0.92,
		"sun_col": Color(0.45, 0.58, 0.88), "sun_e": 0.14,
		"fill_col": Color(0.28, 0.36, 0.62), "fill_e": 0.08,
		"sky_top": Color(0.02, 0.03, 0.08), "sky_hor": Color(0.06, 0.09, 0.18),
	},
	"baggage_industrial": {
		"amb_col": Color(0.28, 0.24, 0.20), "amb_e": 0.52, "exp": 1.02,
		"sun_col": Color(1.0, 0.88, 0.70), "sun_e": 0.62,
		"fill_col": Color(0.62, 0.72, 0.86), "fill_e": 0.22,
		"sky_top": Color(0.05, 0.07, 0.14), "sky_hor": Color(0.13, 0.17, 0.26),
	},
	"greenhouse_botanical": {
		"amb_col": Color(0.22, 0.34, 0.24), "amb_e": 0.56, "exp": 1.05,
		"sun_col": Color(0.84, 1.0, 0.84), "sun_e": 0.72,
		"fill_col": Color(0.50, 0.78, 0.82), "fill_e": 0.26,
		"sky_top": Color(0.04, 0.10, 0.16), "sky_hor": Color(0.12, 0.24, 0.28),
	},
	"workshop_brass": {
		"amb_col": Color(0.36, 0.25, 0.16), "amb_e": 0.54, "exp": 1.04,
		"sun_col": Color(1.0, 0.84, 0.58), "sun_e": 0.70,
		"fill_col": Color(0.60, 0.70, 0.88), "fill_e": 0.22,
		"sky_top": Color(0.06, 0.07, 0.14), "sky_hor": Color(0.16, 0.16, 0.24),
	},
	"aquatic_cyan": {
		"amb_col": Color(0.14, 0.30, 0.38), "amb_e": 0.54, "exp": 1.04,
		"sun_col": Color(0.72, 0.94, 1.0), "sun_e": 0.60,
		"fill_col": Color(0.36, 0.78, 0.92), "fill_e": 0.32,
		"sky_top": Color(0.02, 0.08, 0.18), "sky_hor": Color(0.08, 0.22, 0.34),
	},
	"observatory_starlight": {
		"amb_col": Color(0.16, 0.16, 0.30), "amb_e": 0.46, "exp": 1.02,
		"sun_col": Color(0.82, 0.86, 1.0), "sun_e": 0.52,
		"fill_col": Color(0.58, 0.52, 0.90), "fill_e": 0.28,
		"sky_top": Color(0.02, 0.03, 0.12), "sky_hor": Color(0.10, 0.10, 0.28),
	},
	"security_alert": {
		"amb_col": Color(0.18, 0.22, 0.28), "amb_e": 0.48, "exp": 1.02,
		"sun_col": Color(0.86, 0.92, 1.0), "sun_e": 0.56,
		"fill_col": Color(0.92, 0.52, 0.38), "fill_e": 0.22,
		"sky_top": Color(0.03, 0.05, 0.12), "sky_hor": Color(0.12, 0.14, 0.24),
	},
	"cold_frost": {
		"amb_col": Color(0.24, 0.36, 0.46), "amb_e": 0.62, "exp": 1.04,
		"sun_col": Color(0.84, 0.96, 1.0), "sun_e": 0.74,
		"fill_col": Color(0.58, 0.84, 1.0), "fill_e": 0.32,
		"sky_top": Color(0.05, 0.12, 0.24), "sky_hor": Color(0.18, 0.30, 0.44),
	},
	"lab_alchemical": {
		"amb_col": Color(0.20, 0.28, 0.26), "amb_e": 0.52, "exp": 1.03,
		"sun_col": Color(0.88, 0.98, 0.88), "sun_e": 0.60,
		"fill_col": Color(0.62, 0.48, 0.88), "fill_e": 0.26,
		"sky_top": Color(0.04, 0.06, 0.14), "sky_hor": Color(0.12, 0.18, 0.26),
	},
	"finale_royal": {
		"amb_col": Color(0.36, 0.24, 0.20), "amb_e": 0.60, "exp": 1.08,
		"sun_col": Color(1.0, 0.90, 0.68), "sun_e": 0.76,
		"fill_col": Color(0.72, 0.64, 0.96), "fill_e": 0.28,
		"sky_top": Color(0.04, 0.04, 0.14), "sky_hor": Color(0.18, 0.14, 0.30),
	},
	"library_amber": {
		"amb_col": Color(0.34, 0.26, 0.16), "amb_e": 0.54, "exp": 1.04,
		"sun_col": Color(1.0, 0.88, 0.66), "sun_e": 0.64,
		"fill_col": Color(0.56, 0.74, 0.68), "fill_e": 0.24,
		"sky_top": Color(0.04, 0.07, 0.14), "sky_hor": Color(0.12, 0.18, 0.24),
	},
	"gallery_warm": {
		"amb_col": Color(0.40, 0.36, 0.30), "amb_e": 0.62, "exp": 1.06,
		"sun_col": Color(1.0, 0.96, 0.88), "sun_e": 0.74,
		"fill_col": Color(0.78, 0.84, 0.96), "fill_e": 0.26,
		"sky_top": Color(0.06, 0.08, 0.16), "sky_hor": Color(0.16, 0.18, 0.28),
	},
	"boiler_ember": {
		"amb_col": Color(0.34, 0.20, 0.12), "amb_e": 0.50, "exp": 1.03,
		"sun_col": Color(1.0, 0.76, 0.48), "sun_e": 0.66,
		"fill_col": Color(0.52, 0.62, 0.82), "fill_e": 0.22,
		"sky_top": Color(0.05, 0.05, 0.10), "sky_hor": Color(0.18, 0.12, 0.16),
	},
}

var _env: Environment
var _sky_mat: ProceduralSkyMaterial
var _exterior_moon: DirectionalLight3D
var _exterior_fill: DirectionalLight3D
var _mood_tween: Tween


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
	# Deep gloomy midnight sky outside train windows (preserves interior glass/mirror reflections)
	_sky_mat.sky_top_color = Color(0.025, 0.04, 0.09)
	_sky_mat.sky_horizon_color = Color(0.075, 0.105, 0.19)
	_sky_mat.ground_bottom_color = Color(0.02, 0.03, 0.06)
	_sky_mat.ground_horizon_color = Color(0.055, 0.075, 0.135)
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

	# Dim gloomy moonlit key light for exterior tracks, props & next carriage (Layer 2 only)
	_exterior_moon = DirectionalLight3D.new()
	_exterior_moon.name = "ExteriorMoonLight"
	_exterior_moon.light_cull_mask = 2
	_exterior_moon.light_color = Color(0.50, 0.64, 0.90)
	_exterior_moon.light_energy = 0.44
	_exterior_moon.shadow_enabled = false
	_exterior_moon.rotation_degrees = Vector3(-40.0, 28.0, 0.0)
	add_child(_exterior_moon)

	# Subtle dark blue night ambient fill for exterior (Layer 2 only)
	_exterior_fill = DirectionalLight3D.new()
	_exterior_fill.name = "ExteriorFillLight"
	_exterior_fill.light_cull_mask = 2
	_exterior_fill.light_color = Color(0.24, 0.34, 0.56)
	_exterior_fill.light_energy = 0.20
	_exterior_fill.shadow_enabled = false
	_exterior_fill.rotation_degrees = Vector3(-25.0, -145.0, 0.0)
	add_child(_exterior_fill)


func apply_mood(mood: String) -> void:
	if _mood_tween != null and _mood_tween.is_valid():
		_mood_tween.kill()
		_mood_tween = null
	if _env == null:
		_configure_environment()
	if _exterior_moon == null:
		_configure_exterior_lights()

	var preset: Dictionary = MOOD_PRESETS.get(mood, MOOD_PRESETS["luxury_warm"]) as Dictionary
	_env.ambient_light_color = preset["amb_col"]
	_env.ambient_light_energy = float(preset["amb_e"])
	_env.tonemap_exposure = float(preset["exp"])
	if _sky_mat != null:
		_sky_mat.sky_top_color = preset["sky_top"]
		_sky_mat.sky_horizon_color = preset["sky_hor"]
	if sun_light != null:
		sun_light.light_color = preset["sun_col"]
		sun_light.light_energy = float(preset["sun_e"])
	if fill_light != null:
		fill_light.light_color = preset["fill_col"]
		fill_light.light_energy = float(preset["fill_e"])
	if mood == "dark_suspense":
		_exterior_moon.light_energy = 0.34
		_exterior_fill.light_energy = 0.15
	else:
		_exterior_moon.light_energy = 0.44
		_exterior_fill.light_energy = 0.20


func transition_to_mood(mood: String, duration: float = 0.9) -> void:
	if duration <= 0.0 or DisplayServer.get_name() == "headless":
		apply_mood(mood)
		return
	if _env == null:
		_configure_environment()
	if _exterior_moon == null:
		_configure_exterior_lights()
	if _mood_tween != null and _mood_tween.is_valid():
		_mood_tween.kill()

	var preset: Dictionary = MOOD_PRESETS.get(mood, MOOD_PRESETS["luxury_warm"]) as Dictionary
	_mood_tween = create_tween()
	_mood_tween.set_parallel(true)
	_mood_tween.set_trans(Tween.TRANS_SINE)
	_mood_tween.set_ease(Tween.EASE_IN_OUT)

	_mood_tween.tween_property(_env, "ambient_light_color", preset["amb_col"], duration)
	_mood_tween.tween_property(_env, "ambient_light_energy", float(preset["amb_e"]), duration)
	_mood_tween.tween_property(_env, "tonemap_exposure", float(preset["exp"]), duration)
	if _sky_mat != null:
		_mood_tween.tween_property(_sky_mat, "sky_top_color", preset["sky_top"], duration)
		_mood_tween.tween_property(_sky_mat, "sky_horizon_color", preset["sky_hor"], duration)
	if sun_light != null:
		_mood_tween.tween_property(sun_light, "light_color", preset["sun_col"], duration)
		_mood_tween.tween_property(sun_light, "light_energy", float(preset["sun_e"]), duration)
	if fill_light != null:
		_mood_tween.tween_property(fill_light, "light_color", preset["fill_col"], duration)
		_mood_tween.tween_property(fill_light, "light_energy", float(preset["fill_e"]), duration)

	var moon_e: float = 0.34 if mood == "dark_suspense" else 0.44
	var fill_e: float = 0.15 if mood == "dark_suspense" else 0.20
	_mood_tween.tween_property(_exterior_moon, "light_energy", moon_e, duration)
	_mood_tween.tween_property(_exterior_fill, "light_energy", fill_e, duration)


func configure_for_level(level_id: String) -> void:
	if countryside != null:
		countryside.configure_for_level(level_id)


func set_coupled_transition_mode(direction: int, pitch: float, target_level_id: String) -> void:
	if countryside != null:
		countryside.set_coupled_transition_mode(direction, pitch, target_level_id)
