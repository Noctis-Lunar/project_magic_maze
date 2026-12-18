extends TextureRect

var settings_custom = {}
var set_presets = {}

### COMMUNICATION WITH GAME

func configure_settings(presets) -> void:
	$default_settings/presets.clear()
	$default_button.button_pressed = true
	show()
	$default_settings.show()
	$default_button.disabled = false
	$custom_button.disabled = false
	$start_button.disabled = false

	set_presets = presets
	for key in presets:
		$default_settings/presets.add_item(str(key))
	
func finalize() -> Dictionary:
	# hide settings screen
	$custom_settings.hide()
	$default_settings.hide()
	hide()
	
	if $custom_settings.visible:
		print("custom settings chosen")
		settings_custom = {
			"MiniMap": $custom_settings/minimap_toggle.button_pressed, 
			"Cards": $custom_settings/card_ammount.value,
			"DeadEnds": $custom_settings/dead_end_ammount.value, 
			"Allert": $custom_settings/guard_allert.value, 
			"Escape": $custom_settings/escape_time.value
		}
		pass
	else:
		print("preset settings chosen")
		var chosen = $default_settings/presets.get_item_text($default_settings/presets.selected)
		settings_custom = set_presets[int(chosen)]
	
	# dissable the buttons
	$default_button.disabled = true
	$custom_button.disabled = true
	$start_button.disabled = true
	print(settings_custom)
	return settings_custom


### THE SETTINGS PAGES ###

func _on_default_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		$custom_settings.hide()
		$custom_button.button_pressed = false
		$default_settings.show()
	pass # Replace with function body.


func _on_custom_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		$default_settings.hide()
		$default_button.button_pressed = false
		$custom_settings.show()
		
	pass # Replace with function body.
