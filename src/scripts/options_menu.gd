extends Control

signal closed

@onready var slider_musique: HSlider = %SliderMusique
@onready var slider_effets: HSlider = %SliderEffets
@onready var fullscreen_check: CheckBox = %FullscreenCheck
@onready var back_button: Button = %BackButton

@onready var panneau: PanelContainer = $PanelContainer
@onready var colonne: VBoxContainer = $PanelContainer/VBoxContainer
@onready var titre: Label = $PanelContainer/VBoxContainer/Title

var music_bus: int = AudioServer.get_bus_index("Music")
var sfx_bus: int = AudioServer.get_bus_index("SFX")


func _ready() -> void:
	configurer_apparence()

	slider_musique.value = db_to_linear(AudioServer.get_bus_volume_db(music_bus))
	slider_effets.value = db_to_linear(AudioServer.get_bus_volume_db(sfx_bus))

	slider_musique.value_changed.connect(_on_musique_changed)
	slider_effets.value_changed.connect(_on_effets_changed)

	_synchroniser_plein_ecran()

	if not fullscreen_check.toggled.is_connected(_on_fullscreen_toggled):
		fullscreen_check.toggled.connect(_on_fullscreen_toggled)

	back_button.pressed.connect(_on_back_pressed)


func configurer_apparence() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Apparence du panneau
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#274833")
	style.border_color = Color("#91b76c")
	style.set_border_width_all(3)
	style.set_corner_radius_all(20)

	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 25
	style.content_margin_bottom = 25

	panneau.add_theme_stylebox_override("panel", style)

	# Dimensions et centrage
	panneau.custom_minimum_size = Vector2(500, 0)
	colonne.custom_minimum_size = Vector2.ZERO

	panneau.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panneau.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panneau.grow_vertical = Control.GROW_DIRECTION_BOTH
	panneau.reset_size()

	colonne.add_theme_constant_override("separation", 20)

	# Titre
	titre.text = "PARAMÈTRES"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 36)
	titre.add_theme_color_override("font_color", Color("#ffda70"))

	# Textes
	$PanelContainer/VBoxContainer/LabelMusique.text = "Volume de la musique"
	$PanelContainer/VBoxContainer/LabelEffets.text = "Volume des effets sonores"

	$PanelContainer/VBoxContainer/LabelMusique.add_theme_font_size_override("font_size", 20)
	$PanelContainer/VBoxContainer/LabelEffets.add_theme_font_size_override("font_size", 20)

	# Sliders
	slider_musique.custom_minimum_size.y = 25
	slider_effets.custom_minimum_size.y = 25

	# Plein écran
	fullscreen_check.text = "Plein écran"
	fullscreen_check.add_theme_font_size_override("font_size", 20)

	# Bouton Retour
	var style_bouton = StyleBoxFlat.new()
	style_bouton.bg_color = Color("#c5a04b")
	style_bouton.set_corner_radius_all(10)

	var style_hover = style_bouton.duplicate()
	style_hover.bg_color = Color("#dfba65")

	back_button.text = "Retour"
	back_button.custom_minimum_size.y = 50
	back_button.add_theme_font_size_override("font_size", 22)
	back_button.add_theme_stylebox_override("normal", style_bouton)
	back_button.add_theme_stylebox_override("hover", style_hover)
	back_button.add_theme_stylebox_override("pressed", style_bouton)


func open() -> void:
	_synchroniser_plein_ecran()
	show()
	slider_musique.grab_focus()


func _on_musique_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(music_bus, linear_to_db(value))


func _on_effets_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(value))


func _synchroniser_plein_ecran() -> void:
	var mode = get_window().mode

	fullscreen_check.set_pressed_no_signal(
		mode == Window.MODE_FULLSCREEN or
		mode == Window.MODE_EXCLUSIVE_FULLSCREEN
	)

func _on_back_pressed() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()

func _on_fullscreen_toggled(toggled_on: bool) -> void:
	if toggled_on:
		get_window().mode = Window.MODE_FULLSCREEN
	else:
		get_window().mode = Window.MODE_WINDOWED
