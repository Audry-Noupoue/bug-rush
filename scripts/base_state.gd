class_name BaseState
extends Node

@warning_ignore("unused_signal")
signal Transitioned(state, new_state_name)

func enter() -> void:
    pass

func exit() -> void:
    pass

func handle_inputs(_event: InputEvent) -> void:
    pass

func update(_delta: float) -> void:
    pass

func physics_update(_delta: float) -> void:
    pass
