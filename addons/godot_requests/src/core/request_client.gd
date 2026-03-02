extends Object
class_name RequestClient

## Gestiona las peticiones HTTP - Cola, reintentos y estado
## @internal

const RequestSender = preload("res://addons/godot_requests/src/core/request_sender.gd")

# --- SEÑALES ---

signal request_started(opts)
signal request_finished(res)
signal unauthorized(res)

# Señal interna para coordinar la cola
signal _slot_freed

# --- VARIABLES ---

## Timeout por defecto en segundos
var timeout_val : float

## Base para exponential backoff
var backoff_base : float

## Máximo de peticiones simultáneas
var max_concurrent : int

## Contador de peticiones activas
var _active_requests: int = 0

## Headers base para todas las peticiones
var base_headers := {
	"Accept": "application/json"
}

# --- INICIALIZACIÓN ---

func _init(p_timeout: float, p_backoff: float, p_max_conn: int):
	self.timeout_val = p_timeout
	self.backoff_base = p_backoff
	self.max_concurrent = p_max_conn

# --- CONFIGURACIÓN ---

## Configura el token de autorización Bearer
## [param token] Token JWT o de acceso
func set_auth_token(token: String):
	base_headers["Authorization"] = "Bearer " + token

## Limpia el token de autorización
func clear_auth_token():
	base_headers.erase("Authorization")

# --- PETICIONES ---

## Ejecuta una petición HTTP con soporte para cola y reintentos
## [param parent] Nodo padre para crear el HTTPRequest como hijo
## [param opts] Diccionario con opciones de la petición
## @returns APIResponse
func request(parent: Node, opts: Dictionary):
	# --- INICIO DEL SEMÁFORO ---
	# Si ya estamos al límite, esperamos a que alguien termine.
	while _active_requests >= max_concurrent:
		await _slot_freed
	
	_active_requests += 1
	# ---------------------------

	emit_signal("request_started", opts)

	var retries: int = opts.get("retries", 0)
	var final_res = null

	for attempt in range(retries + 1):
		var res = await RequestSender.send(parent, opts, base_headers)

		if res.success or attempt == retries:
			if res.code == 401:
				emit_signal("unauthorized", res)
			
			final_res = res
			break # Salimos del loop de reintentos

		# Lógica de espera para reintento (Backoff)
		var wait_time := backoff_base * pow(2, attempt)
		await parent.get_tree().create_timer(wait_time).timeout

	# --- FIN DEL SEMÁFORO ---
	_active_requests -= 1
	_slot_freed.emit() # Avisamos a los que están esperando en el 'while'
	# ------------------------

	emit_signal("request_finished", final_res)
	return final_res
