extends Object
class_name ErrorsUtil

## Utilidades de manejo de errores de red
## @internal

## Convierte código de error de HTTPRequest a mensaje legible
## [param result_code] Código de resultado de HTTPRequest
## @returns String con el mensaje de error
static func network(result_code: int) -> String:
	match result_code:
		HTTPRequest.RESULT_TIMEOUT:
			return "Timeout de conexión"
		HTTPRequest.RESULT_CANT_CONNECT:
			return "No se pudo conectar al servidor"
		HTTPRequest.RESULT_CANT_RESOLVE:
			return "No se pudo resolver el dominio"
		_:
			return "Error de red desconocido"
