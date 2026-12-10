extends Node

const URL := "https://bjhqhmcgpifkkqrabgyx.supabase.co"
const CLAVE_PUBLICABLE := "sb_publishable_e7u6hqy6ikTDpk6cFLoEDA_Df919M9l"

var usuario_id := ""
var _token := ""
var _refresh := ""
var _vence := 0
var _revision := ""
var _peticion: HTTPRequest


func _ready() -> void:
	_peticion = HTTPRequest.new()
	_peticion.timeout = 12
	add_child(_peticion)


func enviar_codigo(correo: String) -> bool:
	var r := await pedir("/auth/v1/otp", HTTPClient.METHOD_POST, {"email": correo, "create_user": true})
	return r.ok


func iniciar(correo: String, codigo: String) -> bool:
	var r := await pedir("/auth/v1/verify", HTTPClient.METHOD_POST, {"email": correo, "token": codigo, "type": "email"})
	if not r.ok or not r.datos is Dictionary or not guardar_sesion(r.datos):
		return false
	usuario_id = str(r.datos.get("user", {}).get("id", ""))
	return not usuario_id.is_empty()


func guardar_sesion(datos: Dictionary) -> bool:
	var token := str(datos.get("access_token", ""))
	var refresh := str(datos.get("refresh_token", ""))
	if token.is_empty() or refresh.is_empty():
		return false
	_token = token
	_refresh = refresh
	_vence = int(Time.get_unix_time_from_system()) + int(datos.get("expires_in", 3600))
	return true


func renovar_si_vence() -> bool:
	if _token.is_empty():
		return false
	if Time.get_unix_time_from_system() < _vence - 30:
		return true
	var r := await pedir("/auth/v1/token?grant_type=refresh_token", HTTPClient.METHOD_POST, {"refresh_token": _refresh})
	return r.ok and r.datos is Dictionary and guardar_sesion(r.datos)


func cargar() -> Dictionary:
	if not await renovar_si_vence():
		return {"ok": false}
	var r := await pedir("/rest/v1/progreso_ahorcado?select=nombre_libro,fichas_recuperadas,ronda,actualizado_en&usuario_id=eq." + usuario_id, HTTPClient.METHOD_GET)
	if not r.ok or not r.datos is Array:
		return {"ok": false}
	var fila: Dictionary = r.datos[0] if not r.datos.is_empty() else {}
	_revision = str(fila.get("actualizado_en", ""))
	return {"ok": true, "fila": fila}


func guardar(fila: Dictionary) -> bool:
	if not await renovar_si_vence():
		return false
	var registro := fila.duplicate(true)
	var ahora := Time.get_unix_time_from_system()
	var micros := int((ahora - floorf(ahora)) * 1000000.0)
	registro["actualizado_en"] = "%s.%06dZ" % [Time.get_datetime_string_from_unix_time(int(ahora)), micros]
	var ruta := "/rest/v1/progreso_ahorcado"
	var metodo := HTTPClient.METHOD_POST
	if not _revision.is_empty():
		metodo = HTTPClient.METHOD_PATCH
		ruta += "?usuario_id=eq.%s&actualizado_en=eq.%s" % [usuario_id, _revision.uri_encode()]
	var r := await pedir(ruta, metodo, registro, ["Prefer: return=representation"])
	if not r.ok or not r.datos is Array or r.datos.is_empty():
		return false
	_revision = str(r.datos[0].get("actualizado_en", ""))
	return true


func pedir(ruta: String, metodo: HTTPClient.Method, datos: Dictionary = {}, extra: Array[String] = []) -> Dictionary:
	var cabeceras := PackedStringArray(["apikey: " + CLAVE_PUBLICABLE, "Content-Type: application/json", "Accept: application/json"])
	if ruta.begins_with("/rest/"):
		cabeceras.append("Authorization: Bearer " + _token)
	for cabecera in extra:
		cabeceras.append(cabecera)
	var cuerpo := "" if metodo == HTTPClient.METHOD_GET else JSON.stringify(datos)
	if _peticion.request(URL + ruta, cabeceras, metodo, cuerpo) != OK:
		return {"ok": false}
	var respuesta: Array = await _peticion.request_completed
	var codigo: int = respuesta[1]
	return {
		"ok": respuesta[0] == HTTPRequest.RESULT_SUCCESS and codigo >= 200 and codigo < 300,
		"datos": JSON.parse_string(respuesta[3].get_string_from_utf8())
	}
