extends RefCounted
class_name APIResponse

## Representa el resultado de una petición HTTP

## Indica si la petición fue exitosa (código 2xx)
var success: bool = false

## Código de estado HTTP (0 si hay error de red)
var code: int = 0

## Body parseado (diccionario si es JSON, string si no)
var body: Variant = null

## Mensaje de error si la petición falló
var error_msg: String = ""

## Headers de respuesta
var headers: PackedStringArray = []

# --- UTILIDADES ---

## Verifica si el código es 401 Unauthorized
## @returns true si code == 401
func is_unauthorized() -> bool:
	return code == 401

## Verifica si hay error de red (código 0)
## @returns true si es error de red
func is_network_error() -> bool:
	return code == 0
