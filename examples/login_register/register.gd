extends Control

@onready var email: LineEdit = $Form/Email/Email
@onready var username: LineEdit = $Form/Username/Username
@onready var password: LineEdit = $Form/Password/Password
@onready var password_confirm: LineEdit = $Form/PasswordConfirm/PasswordConfirm
@onready var errors_label: Label = $Form/ErrorsLabel

@export var env: EnviromentVars

signal register_success

func _on_send_button_pressed() -> void:
	var all_ok: int = _password_verification()
	
	match all_ok:
		00:
			errors_label.text = "Password must be between 8 and 100 characters."
			return
		01:
			errors_label.text = "Passwords don't match."
			return
		11:
			errors_label.text = "Sending request..."
			_send_request()


func _password_verification() -> int:
	var psw1: String = password.text
	var psw2: String = password_confirm.text
	
	if psw1.length() <= 8 or psw1.length() >= 100:
		return 00
	elif psw1 != psw2:
		return 01
	else:
		return 11

func _send_request():
	var full_url: String = env.api_url + "/auth/register"
	
	var response: APIResponse = await Request.rq_post(
		full_url, _set_user_data()
	)
	
	if response.success:
		errors_label.text = "Registration successful!"
		await get_tree().create_timer(2.0).timeout
		register_success.emit()
	elif response.is_network_error():
		errors_label.text = "❌ Network Error\nCheck your internet connection."
	else:
		# Aquí manejas los errores 400, 409 (Usuario ya existe) o 422 de tu API
		errors_label.text = "❌ Error %d: %s" % [response.code, response.error_msg]

func _set_user_data() -> Dictionary:
	var data: Dictionary
	data = {
		"email": email.text as String,
		"username": username.text as String,
		"password": password.text as String,
		"password_confirm": password_confirm.text as String
	}
	return data
