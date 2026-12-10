extends Control

# Cada ficha del banco tiene palabra, categoría, pista e imagen.
const BancoPalabras = preload("res://palabras.gd")
const Fotos = preload("res://fotos_modos.gd")
const Modos = preload("res://modos_palabras.gd")
@export var palabras: Array[Dictionary] = BancoPalabras.PALABRAS

const NOMBRES_NIVELES = ["Explorador", "Descubridor", "Investigador", "Especialista", "Maestro del Libro"]
const MEDALLAS = ["Bronce", "Plata", "Oro", "Platino", "Maestro"]
const MAX_ERRORES = 6
const TINTA = Color("#1e1933")
const UVAS = Color("#6049ad")
const MENTA = Color("#58dab0")
const ROSA = Color("#a63764")

var bancos: Dictionary = {}
var rondas: Dictionary = {}
var modo_actual := "clasica"
var id_actual := ""
var bolsa: Array[int] = []
var seleccionadas: Dictionary = {}
var botones: Dictionary = {}
var palabra := ""
var errores := 0
var terminada := false
@onready var categoria: Label = $Ficha/Categoria
@onready var pista: Label = $Ficha/Pista
@onready var letras: Label = $Ficha/Palabra
@onready var estado: Label = $Ficha/Estado
@onready var intentos: Label = $PanelRobot/Intentos
@onready var nueva: Button = $Ficha/OtraPalabra


@onready var progreso: Label = $ProgresoNivel
@onready var libro = $Libro
@onready var teclado: GridContainer = $Ficha/Teclado
@onready var robot: Control = $PanelRobot/Robot
@onready var imagen_resultado: TextureRect = $PanelRobot/ImagenPalabra


func _ready() -> void:
	for boton: Button in teclado.get_children():
		var letra := boton.text
		botones[letra] = boton
		boton.pressed.connect(elegir_letra.bind(letra))
	nueva.pressed.connect(nueva_ronda)
	nueva.disabled = true
	bancos = Modos.crear(palabras)
	var catalogo: Array[Dictionary] = []
	for banco in bancos.values():
		catalogo.append_array(banco)
	libro.perfil_listo.connect(cargar_perfil)
	libro.campana.modo_elegido.connect(cambiar_modo)
	libro.configurar(catalogo)


func nivel_actual() -> int:
	for nivel in range(1, NOMBRES_NIVELES.size() + 1):
		if not nivel_completo(nivel):
			return nivel
	return 0


func nivel_completo(nivel: int) -> bool:
	for ficha in palabras:
		if int(ficha.get("nivel", 1)) == nivel and not libro.recuperadas.has(ficha.get("id", ficha.palabra)):
			return false
	return true


func actualizar_progreso() -> void:
	var nivel := nivel_actual()
	var medallas := 0
	var capitulos: Array[Dictionary] = []
	for i in range(1, MEDALLAS.size() + 1):
		var total := 0
		var recuperadas := 0
		for ficha in palabras:
			if int(ficha.get("nivel", 1)) == i:
				total += 1
				if libro.recuperadas.has(ficha.get("id", ficha.palabra)):
					recuperadas += 1
		if recuperadas == total:
			medallas += 1
		capitulos.append({
			"nombre": NOMBRES_NIVELES[i - 1],
			"medalla": MEDALLAS[i - 1],
			"total": total,
			"recuperadas": recuperadas,
		})

	libro.campana.actualizar(libro.nombre_libro, capitulos, nivel, medallas)
	if nivel == 0:
		progreso.text = "%s completo · 5 de 5 medallas" % Modos.NOMBRES[modo_actual]
		return
	var actual := capitulos[nivel - 1]
	progreso.text = "%s · Nivel %d · %d/%d fichas · %d/5 medallas" % [
		Modos.NOMBRES[modo_actual], nivel, actual.recuperadas, actual.total, medallas
	]


func nueva_ronda() -> void:
	var nivel := nivel_actual()
	# Se conservan las palabras pendientes de este nivel y se quitan las ya ganadas.
	bolsa = bolsa.filter(func(i):
		return nivel == 0 or (
			int(palabras[i].get("nivel", 1)) == nivel
			and not libro.recuperadas.has(palabras[i].get("id", palabras[i].palabra))
		))
	if bolsa.is_empty():
		for i in palabras.size():
			if nivel == 0 or (
				int(palabras[i].get("nivel", 1)) == nivel
				and not libro.recuperadas.has(palabras[i].get("id", palabras[i].palabra))
			):
				bolsa.append(i)
		bolsa.shuffle()
	if bolsa.size() > 1 and palabras[bolsa.back()].palabra == palabra:
		bolsa.push_front(bolsa.pop_back())

	preparar_ronda(palabras[bolsa.pop_back()])
	actualizar_progreso()
	actualizar_palabra()
	guardar_ronda()


func preparar_ronda(ficha: Dictionary) -> void:
	palabra = ficha.palabra
	id_actual = ficha.get("id", palabra)
	imagen_resultado.hide()
	imagen_resultado.texture = null
	robot.show()
	categoria.text = ficha.categoria.to_upper()
	pista.text = ficha.pista
	seleccionadas.clear()
	errores = 0
	terminada = false
	for boton in botones.values():
		boton.disabled = false
		boton.modulate = Color.WHITE
	nueva.disabled = true
	nueva.text = "Otra palabra"
	mostrar_estado("Elige una letra.", TINTA)


func cargar_perfil(dato: Dictionary) -> void:
	var guardadas: Variant = dato.get("modos", {})
	rondas = guardadas.duplicate(true) if guardadas is Dictionary else {}
	if not dato.has("modos") and dato.has("palabra"):
		rondas["clasica"] = dato
	var modo: String = str(dato.get("modo_activo", "clasica"))
	cambiar_modo(modo if bancos.has(modo) else "clasica")


func cambiar_modo(modo: String) -> void:
	if not bancos.has(modo):
		return
	modo_actual = modo
	palabras = bancos[modo]
	libro.campana.seleccionar_modo(modo)
	libro.seleccionar_filtro(modo)
	var guardada: Variant = rondas.get(modo, {})
	cargar_ronda(guardada if guardada is Dictionary else {})
	guardar_ronda()


func cargar_ronda(ronda: Dictionary) -> void:
	bolsa.clear()
	var guardada: String = str(ronda.get("id", ronda.get("palabra", "")))
	var ficha: Dictionary = libro.fichas.get(guardada, {})
	if ficha.is_empty() or ficha.get("modo", "clasica") != modo_actual:
		nueva_ronda()
		return

	preparar_ronda(ficha)
	var pendientes: Variant = ronda.get("pendientes", [])
	if pendientes is Array:
		for index in pendientes:
			if index is int or (index is float and index == floor(index)):
				var indice := int(index)
				if indice >= 0 and indice < palabras.size() and not bolsa.has(indice):
					bolsa.append(indice)
	var usadas: Variant = ronda.get("letras", [])
	if usadas is Array:
		for letra in usadas:
			if letra is String and botones.has(letra) and not seleccionadas.has(letra):
				marcar_letra(letra)
	mostrar_estado("Retomaste tu partida.", TINTA)
	actualizar_progreso()
	actualizar_palabra(false)


func guardar_ronda() -> void:
	rondas[modo_actual] = {
		"id": id_actual,
		"palabra": palabra,
		"letras": seleccionadas.keys(),
		"pendientes": bolsa.duplicate()
	}
	libro.guardar_ronda({"modo_activo": modo_actual, "modos": rondas.duplicate(true)})


func letra_base(letra: String) -> String:
	return letra.replace("Á", "A").replace("É", "E").replace("Í", "I").replace("Ó", "O").replace("Ú", "U").replace("Ü", "U")


func elegir_letra(letra: String) -> void:
	if libro.esta_abierto() or terminada or not botones.has(letra) or seleccionadas.has(letra):
		return
	var acierto := marcar_letra(letra)
	if acierto:
		mostrar_estado("¡Bien! La %s está en la palabra." % letra, UVAS)
	else:
		mostrar_estado("La %s no aparece. Prueba otra." % letra, ROSA)
	actualizar_palabra()
	guardar_ronda()


func marcar_letra(letra: String) -> bool:
	seleccionadas[letra] = true
	var acierto := letra_base(palabra).contains(letra)
	var boton: Button = botones[letra]
	boton.disabled = true
	boton.modulate = MENTA if acierto else Color("#e885a9")
	if not acierto:
		errores += 1
	return acierto


func actualizar_palabra(abrir_ficha := true) -> void:
	var resultado: PackedStringArray = []
	var completa := true
	for letra in palabra:
		var descubierta := seleccionadas.has(letra_base(letra))
		completa = completa and descubierta
		resultado.append(letra if descubierta or errores == MAX_ERRORES else "_")

	letras.text = (" " if palabra.length() > 11 else "  ").join(resultado)
	letras.add_theme_font_size_override("font_size", 26 if palabra.length() > 11 else 33)
	intentos.text = "%d de %d intentos restantes" % [MAX_ERRORES - errores, MAX_ERRORES]
	robot.actualizar(errores)
	if completa:
		var imagen_actual := Fotos.textura(libro.fichas[id_actual]) if id_actual != "" else null
		if imagen_actual:
			imagen_resultado.texture = imagen_actual
			robot.hide()
			imagen_resultado.show()
		cerrar_ronda("¡Acertaste! La palabra era %s." % palabra, UVAS)
		var nivel := int(libro.fichas[id_actual].get("nivel", 1))
		var ya_completo := nivel_completo(nivel)
		libro.registrar(id_actual, abrir_ficha)
		actualizar_progreso()
		if not ya_completo and nivel_completo(nivel):
			if nivel_actual() == 0:
				libro.mostrar_logro("¡Completaste tu libro! · 5 medallas" if modo_actual == "clasica" else "¡Completaste %s! · 5 medallas" % Modos.NOMBRES[modo_actual])
				nueva.text = "Practicar otra vez"
			else:
				libro.mostrar_logro("Medalla de %s · Nivel %d completado" % [MEDALLAS[nivel - 1], nivel])
				nueva.text = "Jugar nivel %d" % nivel_actual()
	elif errores == MAX_ERRORES:
		if abrir_ficha:
			libro.registrar_fallo(id_actual)
		cerrar_ronda("La palabra era %s. ¡Prueba otra!" % palabra, ROSA)
		var indice := palabras.find(libro.fichas[id_actual])
		if indice >= 0 and not bolsa.has(indice):
			bolsa.push_front(indice)


func cerrar_ronda(mensaje: String, color: Color) -> void:
	terminada = true
	mostrar_estado(mensaje, color)
	for boton in botones.values():
		boton.disabled = true
	nueva.disabled = false


func mostrar_estado(mensaje: String, color: Color) -> void:
	estado.text = mensaje
	estado.add_theme_color_override("font_color", color)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.unicode > 0:
		var letra := letra_base(String.chr(event.unicode).to_upper())
		if botones.has(letra):
			elegir_letra(letra)
			get_viewport().set_input_as_handled()
