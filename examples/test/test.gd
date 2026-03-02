extends Control

@onready var label: Label = $HBoxContainer/HBoxContainer/Control/Label


var url1 = "https://jsonplaceholder.typicode.com/posts/1"
var url2 = "https://catfact.ninja/fact"

func _on_button_one_pressed() -> void:
	label.text = "Cargando..."

	# Llamada a API pública (GET)
	var response: APIResponse = await Request.rq_get(url1 as String)
	#print(response.body)

	if response.success:
		# La API devuelve un Dictionary
		var title = response.body["title"]
		var body = response.body["body"]

		#label.text = "Título:\n%s\n\nTexto:\n%s" % [title, body]
		print("Título:\n%s\n\nTexto:\n%s" % [title, body])

	elif response.is_network_error():
		label.text = "❌ Error de red\n¿Sin internet?"

	else:
		label.text = "❌ Error HTTP %d\n%s" % [
			response.code,
			response.error_msg
		]


func _on_button_two_pressed() -> void:
	label.text = "Cargando..."

	# Llamada a API pública (GET)
	var response = await Request.rq_get(url2 as String)
	#print(response.body)

	if response.success:
		# La API devuelve un Dictionary
		var fact = response.body["fact"]
		var length = response.body["length"]

		#label.text = "Fact:\n%s\n\nLength:\n%s" % [fact, length]
		print("Fact:\n%s\n\nLength:\n%s" % [fact, length])

	elif response.is_network_error():
		label.text = "❌ Error de red\n¿Sin internet?"

	else:
		label.text = "❌ Error HTTP %d\n%s" % [
			response.code,
			response.error_msg
		]
