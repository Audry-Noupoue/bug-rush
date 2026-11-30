extends Control

signal closed

@onready var back_button: Button = %BackButton


func _ready() -> void:
    back_button.pressed.connect(_on_back_pressed)


func _unhandled_input(event: InputEvent) -> void:
    if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
        get_viewport().set_input_as_handled()
        _on_back_pressed()


func open() -> void:
    show()
    back_button.grab_focus()


func _on_back_pressed() -> void:
    hide()
    closed.emit()