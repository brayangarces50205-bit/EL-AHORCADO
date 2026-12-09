extends Control

# Cada ficha del banco tiene palabra, categoría, pista e imagen.
const BancoPalabras = preload("res://palabras.gd")
@export var palabras: Array[Dictionary] = BancoPalabras.PALABRAS

const MAX_ERRORES = 6
const TINTA = Color("#1e1933")
const UVAS = Color("#6049ad")
const MENTA = Color("#58dab0")
const ROSA = Color("#a63764")

var bolsa: Array[int] = []
var seleccionadas: Dictionary = {}
var botones: Dictionary = {}
var palabra := ""
var errores := 0
var terminada := false
var imagen_actual: Texture2D
@onready var categoria: Label = $Ficha/Categoria
@onready var pista: Label = $Ficha/Pista
@onready var letras: Label = $Ficha/Palabra
@onready var estado: Label = $Ficha/Estado
@onready var intentos: Label = $PanelRobot/Intentos
@onready var nueva: Button = $Ficha/OtraPalabra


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
	libro.perfil_listo.connect(cargar_ronda)
	libro.configurar(palabras)


func nueva_ronda() -> void:
	if bolsa.is_empty():
		for i in palabras.size():
			bolsa.append(i)
		bolsa.shuffle()
		if palabras[bolsa.back()].palabra == palabra:
			bolsa.push_front(bolsa.pop_back())

	preparar_ronda(palabras[bolsa.pop_back()])
	actualizar_palabra()
	guardar_ronda()


func preparar_ronda(ficha: Dictionary) -> void:
	palabra = ficha.palabra
	imagen_actual = ficha.get("imagen") as Texture2D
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
	mostrar_estado("Elige una letra.", TINTA)


func cargar_ronda(ronda: Dictionary) -> void:
	var guardada: String = str(ronda.get("palabra", ""))
	var ficha: Dictionary = libro.fichas.get(guardada, {})
	if ficha.is_empty():
		nueva_ronda()
		return

	preparar_ronda(ficha)
	var pendientes: Variant = ronda.get("pendientes", [])
	if pendientes is Array:
		for index in pendientes:
			if index is int and index >= 0 and index < palabras.size() and not bolsa.has(index):
				bolsa.append(index)
	var usadas: Variant = ronda.get("letras", [])
	if usadas is Array:
		for letra in usadas:
			if letra is String and botones.has(letra) and not seleccionadas.has(letra):
				marcar_letra(letra)
	mostrar_estado("Retomaste tu partida.", TINTA)
	actualizar_palabra(false)


func guardar_ronda() -> void:
	libro.guardar_ronda({
		"palabra": palabra,
		"letras": seleccionadas.keys(),
		"pendientes": bolsa.duplicate()
	})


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

	letras.text = "  ".join(resultado)
	intentos.text = "%d de %d intentos restantes" % [MAX_ERRORES - errores, MAX_ERRORES]
	robot.actualizar(errores)
	if completa:
		if imagen_actual:
			imagen_resultado.texture = imagen_actual
			robot.hide()
			imagen_resultado.show()
		cerrar_ronda("¡Acertaste! La palabra era %s." % palabra, UVAS)
		libro.registrar(palabra, abrir_ficha)
	elif errores == MAX_ERRORES:
		cerrar_ronda("La palabra era %s. ¡Prueba otra!" % palabra, ROSA)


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
