extends Node
## Centralized audio manager with procedural cozy fallback tones so no audio
## references are ever broken even before external audio assets are added.

const SAMPLE_RATE: int = 22050

var _music_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _footstep_player: AudioStreamPlayer

var _footstep_stream: AudioStream
var _interact_stream: AudioStream
var _ui_click_stream: AudioStream
var _level_complete_stream: AudioStream
var _error_stream: AudioStream
var _unlock_stream: AudioStream
var _machine_stream: AudioStream
var _water_stream: AudioStream
var _music_stream: AudioStream
var _note_cache: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_player = AudioStreamPlayer.new()
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.max_polyphony = 4
	_footstep_player = AudioStreamPlayer.new()
	add_child(_music_player)
	add_child(_sfx_player)
	add_child(_footstep_player)

	_init_streams()
	_apply_audio_settings()
	SaveManager.settings_changed.connect(_on_setting_changed)


func _exit_tree() -> void:
	for p: AudioStreamPlayer in [_music_player, _sfx_player, _footstep_player]:
		if p != null and is_instance_valid(p):
			p.stop()
			p.stream = null
	_footstep_stream = null
	_interact_stream = null
	_ui_click_stream = null
	_level_complete_stream = null
	_error_stream = null
	_unlock_stream = null
	_machine_stream = null
	_water_stream = null
	_music_stream = null
	_note_cache.clear()


func _init_streams() -> void:
	_footstep_stream = _load_or_generate("res://assets/audio/footstep.wav", _build_footstep_wav())
	_interact_stream = _load_or_generate("res://assets/audio/interact.wav", _build_tone_wav([523.25, 659.25], 0.08, 0.22))
	_ui_click_stream = _load_or_generate("res://assets/audio/ui_click.wav", _build_tone_wav([660.0], 0.045, 0.16))
	_level_complete_stream = _load_or_generate(
		"res://assets/audio/level_complete.wav",
		_build_tone_wav([523.25, 659.25, 783.99, 1046.50], 0.14, 0.26)
	)
	_error_stream = _load_or_generate("res://assets/audio/error.wav", _build_tone_wav([196.0, 155.56], 0.10, 0.24))
	_unlock_stream = _load_or_generate("res://assets/audio/unlock.wav", _build_tone_wav([440.0, 554.37, 659.25], 0.08, 0.22))
	_machine_stream = _load_or_generate("res://assets/audio/machine.wav", _build_tone_wav([146.83, 185.0, 220.0], 0.09, 0.20))
	_water_stream = _load_or_generate("res://assets/audio/water.wav", _build_water_wav())
	_music_stream = _load_or_generate("res://assets/audio/ambient_music.wav", _build_ambient_loop_wav())


func _load_or_generate(path: String, fallback: AudioStreamWAV) -> AudioStream:
	if ResourceLoader.exists(path):
		var loaded: Resource = ResourceLoader.load(path)
		if loaded is AudioStream:
			return loaded as AudioStream
	return fallback


func start_music() -> void:
	if not bool(SaveManager.get_setting("music_enabled", true)):
		return
	if _music_stream == null:
		return
	if _music_player.stream != _music_stream:
		_music_player.stream = _music_stream
	if not _music_player.playing:
		_music_player.play()


func stop_music() -> void:
	_music_player.stop()


func play_footstep() -> void:
	if not bool(SaveManager.get_setting("sfx_enabled", true)):
		return
	_footstep_player.stream = _footstep_stream
	_footstep_player.pitch_scale = randf_range(0.92, 1.08)
	_footstep_player.play()


func play_interact() -> void:
	if not bool(SaveManager.get_setting("sfx_enabled", true)):
		return
	_sfx_player.stream = _interact_stream
	_sfx_player.pitch_scale = 1.0
	_sfx_player.play()


func play_ui_click() -> void:
	if not bool(SaveManager.get_setting("sfx_enabled", true)):
		return
	_sfx_player.stream = _ui_click_stream
	_sfx_player.pitch_scale = 1.0
	_sfx_player.play()


func play_level_complete() -> void:
	if not bool(SaveManager.get_setting("sfx_enabled", true)):
		return
	_sfx_player.stream = _level_complete_stream
	_sfx_player.pitch_scale = 1.0
	_sfx_player.play()


func play_error() -> void:
	if not bool(SaveManager.get_setting("sfx_enabled", true)):
		return
	_sfx_player.stream = _error_stream
	_sfx_player.pitch_scale = 1.0
	_sfx_player.play()


func play_unlock() -> void:
	if not bool(SaveManager.get_setting("sfx_enabled", true)):
		return
	_sfx_player.stream = _unlock_stream
	_sfx_player.pitch_scale = 1.0
	_sfx_player.play()


func play_machine() -> void:
	if not bool(SaveManager.get_setting("sfx_enabled", true)):
		return
	_sfx_player.stream = _machine_stream
	_sfx_player.pitch_scale = 1.0
	_sfx_player.play()


func play_water() -> void:
	if not bool(SaveManager.get_setting("sfx_enabled", true)):
		return
	_sfx_player.stream = _water_stream
	_sfx_player.pitch_scale = 1.0
	_sfx_player.play()


func play_note(freq_hz: float, duration: float = 0.22) -> void:
	if not bool(SaveManager.get_setting("sfx_enabled", true)):
		return
	var key: String = "%.2f_%.2f" % [freq_hz, duration]
	if not _note_cache.has(key):
		_note_cache[key] = _build_tone_wav([freq_hz], duration, 0.26)
	_sfx_player.stream = _note_cache[key] as AudioStream
	_sfx_player.pitch_scale = 1.0
	_sfx_player.play()


func _on_setting_changed(key: String, _value: Variant) -> void:
	if key in ["master_volume", "music_volume", "sfx_volume", "music_enabled", "sfx_enabled"]:
		_apply_audio_settings()


func _apply_audio_settings() -> void:
	var master: float = float(SaveManager.get_setting("master_volume", 0.85))
	var music_vol: float = float(SaveManager.get_setting("music_volume", 0.55)) * master
	var sfx_vol: float = float(SaveManager.get_setting("sfx_volume", 0.85)) * master
	var music_on: bool = bool(SaveManager.get_setting("music_enabled", true))

	_music_player.volume_db = linear_to_db(maxf(music_vol * 0.35, 0.0001))
	_sfx_player.volume_db = linear_to_db(maxf(sfx_vol * 0.7, 0.0001))
	_footstep_player.volume_db = linear_to_db(maxf(sfx_vol * 0.45, 0.0001))

	if not music_on:
		_music_player.stop()


func _make_wav_from_samples(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples.size() * 2)
	for i: int in range(samples.size()):
		var clamped: float = clampf(samples[i], -1.0, 1.0)
		var pcm: int = int(clamped * 32767.0)
		data.encode_s16(i * 2, pcm)

	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = maxi(1, samples.size() - 8)
	return wav


func _build_footstep_wav() -> AudioStreamWAV:
	var duration: float = 0.07
	var count: int = int(SAMPLE_RATE * duration)
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(count)
	for i: int in range(count):
		var t: float = float(i) / float(SAMPLE_RATE)
		var env: float = exp(-t * 48.0)
		var thump: float = sin(TAU * 135.0 * t * exp(-t * 10.0))
		samples[i] = thump * env * 0.35
	return _make_wav_from_samples(samples)


func _build_tone_wav(freqs: Array[float], note_dur: float, amplitude: float) -> AudioStreamWAV:
	var note_samples: int = int(SAMPLE_RATE * note_dur)
	var total: int = note_samples * freqs.size()
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(total)
	for n: int in range(freqs.size()):
		var freq: float = freqs[n]
		for i: int in range(note_samples):
			var t: float = float(i) / float(SAMPLE_RATE)
			var norm: float = float(i) / float(note_samples)
			var env: float = minf(norm * 10.0, 1.0) * (1.0 - norm)
			var val: float = sin(TAU * freq * t) * 0.75 + sin(TAU * freq * 2.0 * t) * 0.25
			samples[n * note_samples + i] = val * env * amplitude
	return _make_wav_from_samples(samples)


func _build_water_wav() -> AudioStreamWAV:
	var duration: float = 0.24
	var count: int = int(SAMPLE_RATE * duration)
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(count)
	for i: int in range(count):
		var t: float = float(i) / float(SAMPLE_RATE)
		var env: float = sin(PI * (float(i) / float(count)))
		var swirl: float = sin(TAU * (320.0 + 180.0 * sin(t * 28.0)) * t)
		samples[i] = swirl * env * 0.20
	return _make_wav_from_samples(samples)


func _build_ambient_loop_wav() -> AudioStreamWAV:
	# Gentle 4-second cozy pentatonic arpeggio loop
	var notes: Array[float] = [261.63, 329.63, 392.00, 523.25, 293.66, 392.00, 440.00, 329.63]
	var note_dur: float = 0.5
	var note_samples: int = int(SAMPLE_RATE * note_dur)
	var total: int = note_samples * notes.size()
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(total)

	for n: int in range(notes.size()):
		var freq: float = notes[n]
		for i: int in range(note_samples):
			var t: float = float(i) / float(SAMPLE_RATE)
			var norm: float = float(i) / float(note_samples)
			var env: float = sin(PI * norm) * 0.85
			var val: float = sin(TAU * freq * t) * 0.8 + sin(TAU * (freq * 0.5) * t) * 0.2
			samples[n * note_samples + i] = val * env * 0.18

	return _make_wav_from_samples(samples, true)
