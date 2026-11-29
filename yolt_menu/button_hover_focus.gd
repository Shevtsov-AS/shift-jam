extends Control

## Attach to Screen/SafeArea in the main menu scene.
var _last_hovered: Button


func _process(_delta: float) -> void:
	var hovered := get_viewport().gui_get_hovered_control() as Button
	if not is_instance_valid(hovered) or not is_ancestor_of(hovered):
		_last_hovered = null
		return

	if hovered == _last_hovered:
		return

	_last_hovered = hovered
	if not hovered.disabled and hovered.focus_mode != Control.FOCUS_NONE:
		hovered.grab_focus()
