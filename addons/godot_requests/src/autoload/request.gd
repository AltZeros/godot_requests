extends Node
class_name GodotRequests

## Godot Requests - HTTP Client Facade
## Una librería HTTP estilo Python requests para Godot 4.x
## @docs https://github.com/tu-repo/godot-requests

const SETTINGS_PREFIX = "godot_requests/"
const URL = preload("res://addons/godot_requests/src/utils/url.gd")
const RequestClient = preload("res://addons/godot_requests/src/core/request_client.gd")

# --- SEÑALES ---

## Se emite cuando una petición inicia
## [param opts] Diccionario con las opciones de la petición
signal request_started(opts)

## Se emite cuando una petición termina
## [param res] Objeto APIResponse con el resultado
signal request_finished(res)

## Se emite cuando el servidor responde con 401 Unauthorized
## [param res] Objeto APIResponse con el resultado
signal unauthorized(res)

# --- VARIABLES ---

var _client : RequestClient

# --- INICIALIZACIÓN ---

func _enter_tree() -> void:
	# Leer configuración de Project Settings con fallback a plugin.cfg
	var timeout = _get_setting("default_timeout", 8.0)
	var backoff = _get_setting("backoff_base", 0.4)
	var max_conn = _get_setting("max_concurrent", 8)
	
	# Inicializamos el cliente con la configuración leída
	_client = RequestClient.new(timeout, backoff, max_conn)
	_setup_signals()

func _get_setting(key: String, default):
	# Primero intentar leer de Project Settings
	if ProjectSettings.has_setting(SETTINGS_PREFIX + key):
		return ProjectSettings.get_setting(SETTINGS_PREFIX + key)
	
	# Si no existe, intentar leer de plugin.cfg (backwards compatibility)
	var config = ConfigFile.new()
	var err = config.load("res://addons/godot_requests/plugin.cfg")
	if err == OK:
		return config.get_value("settings", key.replace("_", "-"), default)
	
	return default

func _setup_signals():
	# Conectamos las señales internas hacia afuera
	_client.request_started.connect(func(o): request_started.emit(o))
	_client.request_finished.connect(func(r): request_finished.emit(r))
	_client.unauthorized.connect(func(r): unauthorized.emit(r))

# --- PETICIONES HTTP ---

## Realiza una petición GET
## [param url] URL del endpoint
## [param params] Parámetros de query string (diccionario)
## [param options] Opciones adicionales: headers, timeout, retries
## @returns APIResponse
func rq_get(url: String, params := {}, options := {}):
	return await _call(HTTPClient.METHOD_GET, url, params, null, options)

## Realiza una petición POST con body JSON
## [param url] URL del endpoint
## [param json] Datos a enviar en formato JSON (diccionario)
## [param options] Opciones adicionales: headers, timeout, retries
## @returns APIResponse
func rq_post(url: String, json := {}, options := {}):
	return await _call(HTTPClient.METHOD_POST, url, {}, json, options)

## Realiza una petición PUT con body JSON
## [param url] URL del endpoint
## [param json] Datos a enviar en formato JSON (diccionario)
## [param options] Opciones adicionales: headers, timeout, retries
## @returns APIResponse
func rq_put(url: String, json := {}, options := {}):
	return await _call(HTTPClient.METHOD_PUT, url, {}, json, options)

## Realiza una petición PATCH con body JSON
## [param url] URL del endpoint
## [param json] Datos a enviar en formato JSON (diccionario)
## [param options] Opciones adicionales: headers, timeout, retries
## @returns APIResponse
func rq_patch(url: String, json := {}, options := {}):
	return await _call(HTTPClient.METHOD_PATCH, url, {}, json, options)

## Realiza una petición DELETE
## [param url] URL del endpoint
## [param params] Parámetros de query string (diccionario)
## [param options] Opciones adicionales: headers, timeout, retries
## @returns APIResponse
func rq_delete(url: String, params := {}, options := {}):
	return await _call(HTTPClient.METHOD_DELETE, url, params, null, options)

## Realiza una petición HEAD
## Útil para comprobar si un recurso existe sin descargar el body
## [param url] URL del endpoint
## [param params] Parámetros de query string (diccionario)
## [param options] Opciones adicionales: headers, timeout
## @returns APIResponse
func rq_head(url: String, params := {}, options := {}):
	return await _call(HTTPClient.METHOD_HEAD, url, params, null, options)

## Realiza una petición OPTIONS
## Útil para consultas CORS y descubrir métodos disponibles
## [param url] URL del endpoint
## [param options] Opciones adicionales: headers, timeout
## @returns APIResponse
func rq_options(url: String, options := {}):
	return await _call(HTTPClient.METHOD_OPTIONS, url, {}, null, options)

## Realiza una petición TRACE
## Útil para diagnóstico (loopback test)
## [param url] URL del endpoint
## [param options] Opciones adicionales: headers, timeout
## @returns APIResponse
func rq_trace(url: String, options := {}):
	return await _call(HTTPClient.METHOD_TRACE, url, {}, null, options)

# --- FUNCIONES DE UTILIDAD ---

## Realiza una petición personalizada con opciones avanzadas
## [param opts] Diccionario con: method, url, headers, timeout, retries, body
## @returns APIResponse
func request(opts: Dictionary):
	return await _client.request(self, opts)

## Configura el token de autorización Bearer
## Se añadirá automáticamente a todas las peticiones futuras
## [param token] Token de autenticación
func set_auth_token(token: String):
	_client.set_auth_token(token)

## Limpia el token de autorización
## Todas las peticiones futuras no tendrán header Authorization
func clear_auth_token():
	_client.clear_auth_token()

# --- INTERNAS ---

## @ignore
func _call(method: int, url: String, params: Dictionary, json, options: Dictionary):
	var headers := options.get("headers", {})
	var body: Variant = ""

	if json != null:
		headers["Content-Type"] = "application/json"
		body = JSON.stringify(json)

	var opts := {
		"method": method,
		"url": URL.with_params(url, params),
		"headers": headers,
		"timeout": options.get("timeout", 10.0),
		"retries": options.get("retries", 0),
		"body": body
	}

	return await _client.request(self, opts)
