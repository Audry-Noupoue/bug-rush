extends AudioStreamPlayer

const MUSIQUE_JEU = preload("res://assets/audio/bug_rush_musique.wav")
const MUSIQUE_VICTOIRE = preload("res://assets/audio/victoire.wav")
const MUSIQUE_DEFAITE = preload("res://assets/audio/defaite.wav")


func _ready() -> void:
	bus = "Music"
	volume_db = 0
	process_mode = Node.PROCESS_MODE_ALWAYS

	finished.connect(_on_musique_terminee)
	jouer_musique_jeu()


func _on_musique_terminee() -> void:
	play()


func jouer_musique_jeu() -> void:
	changer_musique(MUSIQUE_JEU)


func jouer_musique_victoire() -> void:
	changer_musique(MUSIQUE_VICTOIRE)


func jouer_musique_defaite() -> void:
	changer_musique(MUSIQUE_DEFAITE)


func changer_musique(musique: AudioStream) -> void:
	if stream == musique and playing:
		return

	stop()
	stream = musique
	play()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("mute") and not event.is_echo():
		var master_bus = AudioServer.get_bus_index("Master")
		var est_muette = AudioServer.is_bus_mute(master_bus)
		AudioServer.set_bus_mute(master_bus, not est_muette)
		get_viewport().set_input_as_handled()