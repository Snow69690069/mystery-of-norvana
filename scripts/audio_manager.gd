extends Node
## Autoload: procedural calm menu music + SFX (no audio files needed).
## All sounds are generated as AudioStreamWAV samples at startup and played
## on the "Music" / "SFX" buses created by SettingsManager, so the volume
## sliders in Settings control them.

const SAMPLE_RATE := 16000 # lower rate: faster generation on mobile
const MUSIC_VOLUME_DB := -14.0

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0
var _streams: Dictionary = {}
var _fade_tween: Tween
var _music_wanted: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_audio_buses()
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	_music_player.volume_db = MUSIC_VOLUME_DB
	add_child(_music_player)
	for i in 8:
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx_players.append(player)
	# Generate samples AFTER the first frames so the main menu can
	# appear first; generating in _ready blocked startup on mobile.
	call_deferred("_generate_streams")


func _generate_streams() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_streams["click"] = _make_click()
	_streams["swing"] = _make_swing()
	_streams["hit"] = _make_hit()
	_streams["level_up"] = _make_level_up()
	_streams["monster_death"] = _make_monster_death()
	_streams["player_hurt"] = _make_player_hurt()
	_streams["point_collect"] = _make_point_collect()
	await get_tree().process_frame
	_streams["music"] = _make_menu_music()
	if _music_wanted:
		start_menu_music()


func _ensure_audio_buses() -> void:
	# SettingsManager normally creates these first; keep a fallback so this
	# autoload also works if autoload order ever changes.
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")


# ---------------------------------------------------------------- public API

func start_menu_music() -> void:
	_music_wanted = true
	# Guards: called before _ready / before deferred generation must
	# never error (an error here aborted menu loading = black screen).
	if _music_player == null or not _streams.has("music"):
		return
	if _music_player.playing:
		return
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_music_player.stream = _streams["music"]
	_music_player.volume_db = MUSIC_VOLUME_DB
	_music_player.play()


func stop_menu_music() -> void:
	_music_wanted = false
	if _music_player == null or not _music_player.playing:
		return
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_music_player, "volume_db", -40.0, 0.8)
	_fade_tween.tween_callback(_music_player.stop)


func play_click() -> void:
	_play_sfx("click", -6.0)


func play_swing() -> void:
	_play_sfx("swing", -10.0)


func play_hit() -> void:
	_play_sfx("hit", -6.0)


func play_level_up() -> void:
	_play_sfx("level_up", -6.0)


func play_monster_death() -> void:
	_play_sfx("monster_death", -8.0)


func play_player_hurt() -> void:
	_play_sfx("player_hurt", -8.0)


func play_point_collect() -> void:
	_play_sfx("point_collect", -10.0)


func _play_sfx(sound_name: String, volume_db: float) -> void:
	if _sfx_players.is_empty() or not _streams.has(sound_name):
		return
	var player := _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	player.stream = _streams[sound_name]
	player.volume_db = volume_db
	player.play()


# ------------------------------------------------------------- sample helpers

func _midi_freq(midi_note: int) -> float:
	return 440.0 * pow(2.0, float(midi_note - 69) / 12.0)


func _to_stream(buffer: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(buffer.size() * 2)
	for i in buffer.size():
		var sample := clampf(buffer[i], -1.0, 1.0)
		data.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = buffer.size()
	return stream


func _add_tone(buffer: PackedFloat32Array, start: float, duration: float,
		freq_from: float, freq_to: float, volume: float,
		attack: float = 0.01, harmonic: float = 0.25) -> void:
	var start_sample := int(start * SAMPLE_RATE)
	var count := int(duration * SAMPLE_RATE)
	var phase := 0.0
	for i in count:
		var idx := start_sample + i
		if idx < 0 or idx >= buffer.size():
			continue
		var t := float(i) / SAMPLE_RATE
		var frac := float(i) / float(maxi(count - 1, 1))
		var freq := lerpf(freq_from, freq_to, frac)
		phase += TAU * freq / SAMPLE_RATE
		var env := clampf(t / attack, 0.0, 1.0) * pow(1.0 - frac, 1.6)
		var wave := sin(phase) + harmonic * sin(phase * 2.0)
		buffer[idx] += wave * env * volume


func _add_noise(buffer: PackedFloat32Array, start: float, duration: float,
		volume: float, seed_value: int = 12345, smooth: float = 0.35) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var start_sample := int(start * SAMPLE_RATE)
	var count := int(duration * SAMPLE_RATE)
	var last := 0.0
	for i in count:
		var idx := start_sample + i
		if idx < 0 or idx >= buffer.size():
			continue
		var frac := float(i) / float(maxi(count - 1, 1))
		var white := rng.randf_range(-1.0, 1.0)
		last = lerpf(last, white, smooth)
		var env := sin(PI * frac)
		buffer[idx] += last * env * volume


# ------------------------------------------------------------------- sounds

func _make_menu_music() -> AudioStreamWAV:
	# Calm Am - F - C - G arpeggio, 4 seconds per chord, seamless 16s loop.
	var chord_seconds := 4.0
	var total_seconds := chord_seconds * 4.0
	var buffer := PackedFloat32Array()
	buffer.resize(int(total_seconds * SAMPLE_RATE))
	var chords: Array = [
		[57, 60, 64, 69], # Am
		[53, 57, 60, 65], # F
		[48, 55, 60, 64], # C
		[55, 59, 62, 67], # G
	]
	var pattern: Array[int] = [0, 1, 2, 3, 2, 1, 2, 3]
	for chord_index in chords.size():
		var chord: Array = chords[chord_index]
		var chord_start := chord_index * chord_seconds
		# Soft pad: root + fifth, swelling in and out with the chord.
		for pad_note in [chord[0] - 12, chord[0] + 7]:
			var freq := _midi_freq(pad_note)
			var start_sample := int(chord_start * SAMPLE_RATE)
			var count := int(chord_seconds * SAMPLE_RATE)
			for i in count:
				var frac := float(i) / float(count)
				var env := sin(PI * frac)
				buffer[start_sample + i] += sin(TAU * freq * float(i) / SAMPLE_RATE) * env * 0.045
		# Arpeggio notes with a gentle decaying tail.
		for step in pattern.size():
			var note: int = chord[pattern[step]]
			var note_start := chord_start + step * 0.5
			_add_tone(buffer, note_start, 1.4, _midi_freq(note), _midi_freq(note),
					0.16, 0.02, 0.18)
			# Notes near the end wrap their tail into the loop start.
			if note_start + 1.4 > total_seconds:
				_add_tone(buffer, note_start - total_seconds, 1.4,
						_midi_freq(note), _midi_freq(note), 0.16, 0.02, 0.18)
	return _to_stream(buffer, true)


func _make_click() -> AudioStreamWAV:
	var buffer := PackedFloat32Array()
	buffer.resize(int(0.08 * SAMPLE_RATE))
	_add_tone(buffer, 0.0, 0.08, 880.0, 660.0, 0.35, 0.004, 0.1)
	return _to_stream(buffer)


func _make_swing() -> AudioStreamWAV:
	var buffer := PackedFloat32Array()
	buffer.resize(int(0.18 * SAMPLE_RATE))
	_add_noise(buffer, 0.0, 0.18, 0.30, 777, 0.18)
	_add_tone(buffer, 0.0, 0.18, 620.0, 210.0, 0.08, 0.01, 0.0)
	return _to_stream(buffer)


func _make_hit() -> AudioStreamWAV:
	var buffer := PackedFloat32Array()
	buffer.resize(int(0.16 * SAMPLE_RATE))
	_add_noise(buffer, 0.0, 0.12, 0.45, 4242, 0.55)
	_add_tone(buffer, 0.0, 0.16, 160.0, 70.0, 0.45, 0.004, 0.3)
	return _to_stream(buffer)


func _make_level_up() -> AudioStreamWAV:
	var buffer := PackedFloat32Array()
	buffer.resize(int(0.75 * SAMPLE_RATE))
	var notes: Array[int] = [60, 64, 67, 72] # C E G C
	for i in notes.size():
		_add_tone(buffer, i * 0.12, 0.45, _midi_freq(notes[i]),
				_midi_freq(notes[i]), 0.28, 0.01, 0.2)
	return _to_stream(buffer)


func _make_monster_death() -> AudioStreamWAV:
	var buffer := PackedFloat32Array()
	buffer.resize(int(0.55 * SAMPLE_RATE))
	_add_tone(buffer, 0.0, 0.55, 320.0, 55.0, 0.32, 0.01, 0.45)
	_add_noise(buffer, 0.0, 0.35, 0.20, 999, 0.3)
	return _to_stream(buffer)


func _make_player_hurt() -> AudioStreamWAV:
	var buffer := PackedFloat32Array()
	buffer.resize(int(0.22 * SAMPLE_RATE))
	_add_tone(buffer, 0.0, 0.22, 240.0, 150.0, 0.32, 0.005, 0.5)
	return _to_stream(buffer)


func _make_point_collect() -> AudioStreamWAV:
	var buffer := PackedFloat32Array()
	buffer.resize(int(0.22 * SAMPLE_RATE))
	_add_tone(buffer, 0.0, 0.14, 988.0, 988.0, 0.26, 0.004, 0.15)
	_add_tone(buffer, 0.07, 0.15, 1319.0, 1319.0, 0.26, 0.004, 0.15)
	return _to_stream(buffer)
