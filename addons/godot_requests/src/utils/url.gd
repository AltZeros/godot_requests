extends Object
class_name URLUtil

## Utilidades para manipulación de URLs
## @internal

## Añade query params a una URL
## Los parámetros son URI-encodingados automáticamente
## [param url] URL base
## [param params] Diccionario de parámetros query
## @returns URL completa con query string
static func with_params(url: String, params: Dictionary) -> String:
	if params.is_empty():
		return url

	var query := []
	for k in params:
		query.append(
			"%s=%s" % [
				str(k).uri_encode(),
				str(params[k]).uri_encode()
			]
		)

	return url + "?" + "&".join(query)
