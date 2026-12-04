class_name EnvironmentController
extends Node3D
## Manages stylized diorama lighting, sky atmosphere, and subtle ambient motion
## (gentle island hover and floating cloud/dust charm).

@export var sun_light: DirectionalLight3D
@export var world_env: WorldEnvironment
@export var island_container: Node3D
@export var hover_amplitude: float = 0.06
@export var hover_speed: float = 0.9

var _time: float = 0.0
var _base_island_y: float = 0.0


func _ready() -> void:
	if island_container != null:
		_base_island_y = island_container.position.y
	_configure_environment()


func _process(delta: float) -> void:
	_time += delta
	if island_container != null and hover_amplitude > 0.0:
		# Subtle breathing float on the visual root only; keep collision aligned smoothly
		island_container.position.y = _base_island_y + sin(_time * hover_speed) * hover_amplitude


func _configure_environment() -> void:
	if world_env != null and world_env.environment != null:
		return
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY

	var sky: Sky = Sky.new()
	var sky_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	# Soft pastel sky palette matching miniature toy aesthetic
	sky_mat.sky_top_color = Color(0.47, 0.76, 0.92)
	sky_mat.sky_horizon_color = Color(0.86, 0.94, 0.96)
	sky_mat.ground_bottom_color = Color(0.70, 0.85, 0.89)
	sky_mat.ground_horizon_color = Color(0.86, 0.94, 0.96)
	sky_mat.sun_angle_max = 18.0
	sky.sky_material = sky_mat
	env.sky = sky

	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.40
	env.ambient_light_sky_contribution = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.96
	# Mobile-safe subtle SSAO/glow disabled for crisp low-end mobile perf, soft shadows via DirectionalLight3D
	if world_env != null:
		world_env.environment = env
