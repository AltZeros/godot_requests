extends Control

@onready var label: Label = $Label

@export var env: EnviromentVars

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_send_request()

func _send_request():
	var full_url: String = env.api_url + "/users/me"
	
	var response: APIResponse = await Request.rq_get(full_url)
	
	if response.success:
		print(response.body)
		label.text = "Hello, %s \n " % [response.body["username"]]

	elif response.is_network_error():
		label.text = "❌ Network Error\nCheck your internet connection."
	else:
		# Aquí manejas los errores 400, 409 (Usuario ya existe) o 422 de tu API
		label.text = "❌ Error %d: %s" % [response.code, response.error_msg]
