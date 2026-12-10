class_name CaseSound
extends Node
var music: AudioStreamPlayer
var ambience: AudioStreamPlayer
var police: AudioStreamPlayer
var police_remaining := 0.0
var police_duration := 0.0
var police_peak_db := -12.0
var effects: Array[AudioStreamPlayer] = []
var enabled := true
func _ready() -> void:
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
