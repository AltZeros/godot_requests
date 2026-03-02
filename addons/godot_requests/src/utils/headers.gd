extends Object
class_name HeadersUtil

## Utilidades para manipulación de headers HTTP
## @internal

## Combina headers base con headers personalizados
## Los headers personalizados sobrescriben los base si hay conflictos
## [param base] Headers base
## [param custom] Headers personalizados
## @returns Diccionario con los headers combinados
static func merge(base: Dictionary, custom: Dictionary) -> Dictionary:
	var result := base.duplicate()
	for k in custom:
		result[k] = custom[k]
	return result

## Convierte diccionario de headers a PackedStringArray
## Formato: "Key: Value"
## [param headers] Diccionario de headers
## @returns PackedStringArray para HTTPRequest
static func to_array(headers: Dictionary) -> PackedStringArray:
	var arr := PackedStringArray()
	for k in headers:
		arr.append("%s: %s" % [k, headers[k]])
	return arr
