extends RefCounted

const COLECCIONES := {
	"clasica": ["Primer tomo", 10],
	"ciencia": ["Observatorio", 5],
	"cultura": ["Sala de arte", 10],
	"juegos": ["Mesa de juegos", 10],
	"aventura": ["Cuaderno de viaje", 10],
	"accion": ["Podio", 10],
}
const ASTROS := ["ciencia:SOL", "ciencia:LUNA", "ciencia:PLANETA", "ciencia:COMETA",
	"ciencia:SATURNO", "ciencia:ECLIPSE", "ciencia:ÓRBITA", "ciencia:TERMÓSFERA"]

var dificiles: Array[String] = []
var diarios := {}


func cargar(datos: Variant, fichas: Dictionary) -> void:
	dificiles.clear()
	diarios.clear()
	if not datos is Dictionary:
		return
	var pendientes: Variant = datos.get("dificiles", [])
	if pendientes is Array:
		for id in pendientes:
			if id is String and fichas.has(id) and not dificiles.has(id):
				dificiles.append(id)
	var dias: Variant = datos.get("diarios", {})
	if dias is Dictionary:
		for fecha in dias:
			if fecha is String and fecha.length() == 10:
				var aciertos: Variant = dias[fecha]
				if aciertos is Array:
					var validas: Array[String] = []
					for id in aciertos:
						if id is String and fichas.has(id) and not validas.has(id) and validas.size() < 3:
							validas.append(id)
					diarios[fecha] = validas


func datos_guardados() -> Dictionary:
	return {"dificiles": dificiles.duplicate(), "diarios": diarios.duplicate(true)}


func marcar_dificil(id: String, fallada: bool) -> bool:
	if fallada == dificiles.has(id):
		return false
	if fallada:
		dificiles.append(id)
	else:
		dificiles.erase(id)
	return true


func palabras_del_dia(fecha: String, fichas: Dictionary) -> Array[String]:
	var grupos := {}
	for id in fichas:
		var modo: String = fichas[id].get("modo", "clasica")
		if not grupos.has(modo):
			grupos[modo] = []
		grupos[modo].append(id)
	var modos := grupos.keys()
	modos.sort()
	var resultado: Array[String] = []
	var semilla := fecha.hash()
	for i in mini(3, modos.size()):
		var ids: Array = grupos[modos[(semilla + i) % modos.size()]]
		ids.sort()
		resultado.append(ids[("%s/%d" % [fecha, i]).hash() % ids.size()])
	return resultado


func aciertos_del_dia(fecha: String) -> Array:
	return diarios.get(fecha, [])


func contar_coleccion(modo: String, recuperadas: Array[String], fichas: Dictionary) -> int:
	var total := 0
	for id in recuperadas:
		if modo == "ciencia":
			total += int(ASTROS.has(id))
		else:
			total += int(fichas[id].get("modo", "clasica") == modo)
	return total
