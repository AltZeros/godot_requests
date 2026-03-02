extends Object
class_name RequestSender

## Ejecuta la petición HTTP real usando HTTPRequest
## @internal

const Headers = preload("res://addons/godot_requests/src/utils/headers.gd")
const Errors  = preload("res://addons/godot_requests/src/utils/errors.gd")
const APIResponse = preload("res://addons/godot_requests/src/core/request_response.gd")

## Envía una petición HTTP y retorna el resultado
## [param parent] Nodo padre para crear el HTTPRequest
## [param opts] Opciones de la petición (method, url, timeout, headers, body)
## [param base_headers] Headers base del cliente
## @returns APIResponse con el resultado
static func send(
	parent: Node,
	opts: Dictionary,
	base_headers: Dictionary
) -> APIResponse:

	var res := APIResponse.new()

	var method: int = opts.method
	var url: String = opts.url
	var timeout: float = opts.timeout
	var headers: Dictionary = Headers.merge(base_headers, opts.headers)
	var body: String = ""
	if opts.has("body") and opts.body != null:
		body = opts.body

	var http := HTTPRequest.new()
	parent.add_child(http)
	http.timeout = timeout

	var err := http.request(url, Headers.to_array(headers), method, body)
	if err != OK:
		http.queue_free()
		res.error_msg = "Error interno al crear la petición"
		return res

	var result = await http.request_completed
	http.queue_free()

	if result[0] != HTTPRequest.RESULT_SUCCESS:
		res.error_msg = Errors.network(result[0])
		return res

	res.code = result[1]
	res.headers = result[2]

	var raw: String = result[3].get_string_from_utf8()
	if raw.is_empty():
		res.body = null
	else:
		var json := JSON.new()
		if json.parse(raw) == OK:
			res.body = json.data
		else:
			res.body = raw

	res.success = res.code >= 200 and res.code < 300
	return res
