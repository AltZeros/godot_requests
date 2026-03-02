@tool
extends EditorPlugin

## Godot Requests Plugin
## HTTP client estilo Python requests para Godot 4.x
## @docs https://github.com/tu-repo/godot-requests

## Prefix para settings en Project Settings
const SETTINGS_PREFIX = "godot_requests/"

## Nombre del autoload singleton
const AUTOLOAD_NAME = "Request"

## Nombre del singleton
## @constant "Request"
## No modificar - puede causar errores
signal no_signal

func _enter_tree():
	_register_settings()
	
	add_autoload_singleton(AUTOLOAD_NAME, "res://addons/godot_requests/src/autoload/request.gd")

func _exit_tree():
	remove_autoload_singleton(AUTOLOAD_NAME)

## Registra las configuraciones en Project Settings
## Las configuraciones aparecen en Project -> Project Settings -> Godot Requests
func _register_settings():
	# Registrar valores iniciales para que aparezcan en Project Settings
	
	# Default timeout
	if not ProjectSettings.has_setting(SETTINGS_PREFIX + "default_timeout"):
		ProjectSettings.set_setting(SETTINGS_PREFIX + "default_timeout", 8.0)
		ProjectSettings.set_initial_value(SETTINGS_PREFIX + "default_timeout", 8.0)
	
	var timeout_info = {
		"name": SETTINGS_PREFIX + "default_timeout",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0.1,60,0.1",
		"usage": PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_STORAGE
	}
	ProjectSettings.add_property_info(timeout_info)
	
	# Backoff base
	if not ProjectSettings.has_setting(SETTINGS_PREFIX + "backoff_base"):
		ProjectSettings.set_setting(SETTINGS_PREFIX + "backoff_base", 0.4)
		ProjectSettings.set_initial_value(SETTINGS_PREFIX + "backoff_base", 0.4)
	
	var backoff_info = {
		"name": SETTINGS_PREFIX + "backoff_base",
		"type": TYPE_FLOAT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "0.1,10,0.1",
		"usage": PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_STORAGE
	}
	ProjectSettings.add_property_info(backoff_info)
	
	# Max concurrent
	if not ProjectSettings.has_setting(SETTINGS_PREFIX + "max_concurrent"):
		ProjectSettings.set_setting(SETTINGS_PREFIX + "max_concurrent", 8)
		ProjectSettings.set_initial_value(SETTINGS_PREFIX + "max_concurrent", 8)
	
	var max_concurrent_info = {
		"name": SETTINGS_PREFIX + "max_concurrent",
		"type": TYPE_INT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "1,32,1",
		"usage": PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_STORAGE
	}
	ProjectSettings.add_property_info(max_concurrent_info)
