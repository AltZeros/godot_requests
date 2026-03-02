extends HBoxContainer

@onready var register: Control = $"../Control/Register"
@onready var login: Control = $"../Control/Login"
@onready var control: Control = $"../Control"

func _on_login_pressed() -> void:
	# Mostramos Login y ocultamos Register
	login.show()
	register.hide()

func _on_register_pressed() -> void:
	# Mostramos Register y ocultamos Login
	register.show()
	login.hide()

func _on_register_register_success() -> void:
	# Mostramos Login y ocultamos Register
	await get_tree().create_timer(2.0).timeout
	login.show()
	register.hide()


func _on_login_login_success() -> void:
	get_tree().change_scene_to_file("res://examples/login_register/hello_user.tscn")
