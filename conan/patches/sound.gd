class_name CaseSound
extends Node
var music: AudioStreamPlayer
var ambience: AudioStreamPlayer
var narration: AudioStreamPlayer
var narration_id := ""
var narration_cache: Dictionary = {}
var police: AudioStreamPlayer
var police_remaining := 0.0
var police_duration := 0.0
var police_peak_db := -12.0
var effects: Array[AudioStreamPlayer] = []
var enabled := true
func _ready() -> void:
	narration = AudioStreamPlayer.new()
	narration.volume_db = -3.0
	add_child(narration)
	narration.finished.connect(stop_narration)
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/music.wav")
	music.volume_db = -22
	add_child(music)
	music.finished.connect(func(): music.play())
	ambience = AudioStreamPlayer.new()
	ambience.stream = load("res://assets/ambience.wav")
	ambience.volume_db = -18
	add_child(ambience)
	ambience.finished.connect(func(): ambience.play())
	police = AudioStreamPlayer.new()
	police.stream = load("res://assets/siren.wav")
	add_child(police)
	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.volume_db = -9
		add_child(p)
		effects.append(p)
func start() -> void:
	if enabled:
		music.play()
		ambience.play()
func play(id: String, volume: float = -9.0) -> void:
	if not enabled:
		return
	for p in effects:
		if not p.playing:
			p.stream = load("res://assets/" + id + ".wav")
			p.volume_db = volume
			p.play()
			return
func toggle() -> void:
	enabled = not enabled
	if enabled:
		start()
	else:
		music.stop()
		ambience.stop()
		stop_police()
		stop_narration()
		for p in effects:
			p.stop()

func police_arrival(duration: float = 4.0, peak_db: float = -12.0) -> void:
	stop_police()
	if not enabled: return
	police_duration = clampf(duration,0.5,police.stream.get_length())
	police_remaining = police_duration
	police_peak_db = peak_db
	police.volume_db = -40.0
	police.play()

func stop_police() -> void:
	police_remaining = 0.0
	if police: police.stop()

func _process(delta: float) -> void:
	if police_remaining <= 0.0: return
	police_remaining = maxf(0.0,police_remaining-delta)
	var elapsed := police_duration-police_remaining
	var approach := clampf(elapsed/(police_duration*0.45),0.0,1.0)
	var departure := clampf(police_remaining/minf(1.0,police_duration*0.3),0.0,1.0)
	police.volume_db = lerpf(-40.0,police_peak_db,approach*departure)
	if police_remaining <= 0.0: police.stop()

func narrate(id: String) -> bool:
	stop_narration()
	if not enabled: return false
	if not narration_cache.has(id):
		var path := "res://assets/narration/"+id+".mp3"
		if not FileAccess.file_exists(path): return false
		var stream := AudioStreamMP3.load_from_buffer(FileAccess.get_file_as_bytes(path))
		if stream == null: return false
		narration_cache[id] = stream
	narration_id = id
	narration.stream = narration_cache[id]
	music.volume_db = -34.0
	ambience.volume_db = -30.0
	narration.play()
	return true

func stop_narration() -> void:
	if narration: narration.stop()
	narration_id = ""
	if music: music.volume_db = -22.0
	if ambience: ambience.volume_db = -18.0
