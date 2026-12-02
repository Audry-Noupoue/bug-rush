extends Node

const FICHIER = "user://bug_rush_progression.json"
const NIVEAUX = ["res://scenes/main.tscn", "res://scenes/niveau_2.tscn"]

var donnees: Dictionary = {}
var transition_en_cours: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	charger()

	var boutons = {
		"ui_accept": 0,
		"ui_cancel": 1,
		"ui_left": 13,
		"ui_right": 14,
		"ui_up": 11,
		"ui_down": 12
	}

	for action in boutons:
		var event = InputEventJoypadButton.new()
		event.button_index = boutons[action]
		InputMap.action_add_event(action, event)


func sauvegarder() -> void:
	var fichier = FileAccess.open(FICHIER, FileAccess.WRITE)

	if fichier == null:
		push_error("Impossible de sauvegarder la progression.")
		return

	fichier.store_string(JSON.stringify(donnees, "\t"))
	fichier.close()


func charger() -> void:
	if not FileAccess.file_exists(FICHIER):
		return

	var fichier = FileAccess.open(FICHIER, FileAccess.READ)

	if fichier == null:
		return

	var contenu = JSON.parse_string(fichier.get_as_text())
	fichier.close()

	if contenu is Dictionary:
		donnees = contenu


func etoiles(niveau: int) -> int:
	return int(donnees.get(str(niveau), {}).get("etoiles", 0))


func accessible(niveau: int) -> bool:
	return niveau == 1 or (niveau == 2 and etoiles(1) > 0)


func meilleurs_scores(niveau: int) -> Array:
	var ancien: Dictionary = donnees.get(str(niveau), {})

	if ancien.has("scores"):
		return ancien["scores"].duplicate()

	if ancien.has("score"):
		return [int(ancien["score"])]

	return []


func enregistrer(niveau: int, nombre: int, temps: float, score: int) -> void:
	var cle = str(niveau)
	var ancien: Dictionary = donnees.get(cle, {})
	var scores: Array = meilleurs_scores(niveau)

	scores.append(score)
	scores.sort()
	scores.reverse()

	if scores.size() > 3:
		scores.resize(3)

	donnees[cle] = {
		"etoiles": maxi(nombre, etoiles(niveau)),
		"score": int(scores[0]),
		"scores": scores
	}

	# Conserver le meilleur temps précédent
	if ancien.has("temps"):
		donnees[cle]["temps"] = ancien["temps"]

	# Améliorer le meilleur temps uniquement en cas de victoire
	if nombre > 0:
		donnees[cle]["temps"] = minf(
			temps,
			float(ancien.get("temps", temps))
		)

	sauvegarder()

func jouer(niveau: int) -> void:
	if accessible(niveau):
		get_tree().change_scene_to_file(NIVEAUX[niveau - 1])


func _input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	if event.keycode != KEY_K and event.physical_keycode != KEY_K:
		return

	if transition_en_cours:
		return

	if event.is_action_pressed("plein_ecran") and not event.is_echo():
		basculer_plein_ecran()	

	get_viewport().set_input_as_handled()
	transition_en_cours = true
	_fin_test.call_deferred()


func _fin_test() -> void:
	var victoire: bool = randi_range(0, 1) == 1
	var scene = get_tree().current_scene
	var niveau: int = 1

	if scene != null and scene.has_method("scene_est_niveau_2"):
		niveau = 2 if scene.scene_est_niveau_2() else 1

		if scene.partie_terminee:
			transition_en_cours = false
			return

		scene.partie_terminee = true

		var pause_menu = scene.get_node_or_null("PauseMenu")

		if pause_menu != null and pause_menu.visible:
			pause_menu.resume()

	elif accessible(2):
		niveau = 2

	if victoire:
		niveau = 2

	var fin = load("res://scripts/game_over_menu.gd")

	fin.resultat = {
		"niveau": niveau,
		"victoire": victoire,
		"etoiles": 3 if victoire else 0,
		"temps": 0.0,
		"score": 80 if victoire else 0,
		"vies": 3 if victoire else 0,
		"medailles": 8 if victoire else 0,
		"total_medailles": 8
	}

	get_tree().paused = false
	get_tree().set_meta("victoire", victoire)

	var erreur = get_tree().change_scene_to_file(
		"res://scenes/game_over_menu.tscn"
	)

	if erreur != OK:
		push_error("Impossible d'ouvrir la scène de fin : %s" % erreur)

	transition_en_cours = false


func is_on_arcade() -> bool:
	return OS.get_executable_path().to_lower().contains("/home/prof/")


func manage_end_game() -> void:
	if is_on_arcade():
		if Input.is_action_pressed("hotkey") and Input.is_action_pressed("quit"):
			get_tree().quit()
	else:
		if Input.is_action_just_pressed("quit"):
			get_tree().quit()


func _process(_delta: float) -> void:
	manage_end_game()

func basculer_plein_ecran() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)	