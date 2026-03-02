extends Control

@onready var email: LineEdit = $Form/Email/Email
@onready var password: LineEdit = $Form/Password/Password
@onready var errors_label: Label = $Form/ErrorsLabel

@export var env: EnviromentVars

signal login_success

func _on_send_button_pressed() -> void:
	errors_label.text = "Sending request..."
	_send_request()

func _send_request():
	var full_url: String = env.api_url + "/auth/login"
	
	var response: APIResponse = await Request.rq_post(
		full_url, _set_user_data()
	)
	
	if response.success:
		var token: String = response.body["access_token"]
		Request.set_auth_token(token)
		print(token)

		errors_label.text = "Login successful!"

		await get_tree().create_timer(2.0).timeout
		login_success.emit()

	elif response.is_network_error():
		errors_label.text = "❌ Network Error\nCheck your internet connection."
	else:
		# Aquí manejas los errores 400, 409 (Usuario ya existe) o 422 de tu API
		errors_label.text = "❌ Error %d: %s" % [response.code, response.error_msg]

func _set_user_data() -> Dictionary:
	var data: Dictionary
	data = {
		"email": email.text as String,
		"password": password.text as String,
	}
	return data
