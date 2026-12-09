extends Control

signal perfil_listo(ronda: Dictionary)

var carpeta_guardado := "user://"
var ruta_guardado := ""
var usuario := ""
var ronda_guardada: Dictionary = {}
var nombre_libro := ""
var fichas: Dictionary = {}
var recuperadas: Array[String] = []

@onready var abrir: Button = $Abrir
@onready var cortina: ColorRect = $Cortina
@onready var acceso: Panel = $Cortina/Acceso
@onready var entrada_usuario: LineEdit = $Cortina/Acceso/Usuario
@onready var continuar: Button = $Cortina/Acceso/Continuar
@onready var aviso: Label = $Cortina/Acceso/Aviso
@onready var inicio: Panel = $Cortina/Inicio
@onready var entrada: LineEdit = $Cortina/Inicio/Nombre
@onready var crear: Button = $Cortina/Inicio/Crear
@onready var album: Panel = $Cortina/Album
@onready var titulo: Label = $Cortina/Album/Titulo
@onready var indice: ItemList = $Cortina/Album/Indice
@onready var palabra: Label = $Cortina/Album/Palabra
@onready var foto: TextureRect = $Cortina/Album/Foto
@onready var detalle: Label = $Cortina/Album/Detalle
@onready var vacio: Label = $Cortina/Album/Vacio


func _ready() -> void:
	abrir.pressed.connect(mostrar_libro)
	continuar.pressed.connect(abrir_perfil)
	entrada_usuario.text_submitted.connect(func(_texto): abrir_perfil())
	entrada_usuario.text_changed.connect(func(texto): continuar.disabled = texto.strip_edges().is_empty())
	crear.pressed.connect(nombrar_libro)
	entrada.text_submitted.connect(func(_texto): nombrar_libro())
	entrada.text_changed.connect(func(texto): crear.disabled = texto.strip_edges().is_empty())
	indice.item_selected.connect(mostrar_ficha)
	$Cortina/Album/Cerrar.pressed.connect(cerrar_libro)


func configurar(palabras: Array[Dictionary]) -> void:
	for ficha in palabras:
		fichas[ficha.palabra] = ficha
	actualizar_boton()
	abrir.disabled = true
	cortina.show()
	acceso.show()
	inicio.hide()
	album.hide()
	continuar.disabled = true
	entrada_usuario.grab_focus()


func abrir_perfil() -> void:
	var elegido := entrada_usuario.text.strip_edges().left(35)
	if elegido.is_empty():
		return
	usuario = elegido
	# La clave evita que espacios, tildes o signos se vuelvan parte de la ruta.
	var clave := usuario.to_lower().sha256_text()
	ruta_guardado = carpeta_guardado.path_join("perfil_%s.cfg" % clave)
	var archivo := ConfigFile.new()
	var error := archivo.load(ruta_guardado)
	if error == OK:
		cargar_libro(archivo)
		var ronda: Variant = archivo.get_value("partida", "ronda", {})
		ronda_guardada = ronda if ronda is Dictionary else {}
	elif error == ERR_FILE_NOT_FOUND:
		importar_libro_anterior()
	else:
		aviso.text = "No se pudo leer el perfil. Intenta con otro nombre."
		return

	actualizar_boton()
	acceso.hide()
	if nombre_libro.is_empty():
		inicio.show()
		crear.disabled = true
		entrada.grab_focus()
	else:
		entrar_al_juego()


func cargar_libro(archivo: ConfigFile) -> void:
	nombre_libro = str(archivo.get_value("libro", "nombre", "")).strip_edges().left(35)
	recuperadas.clear()
	var guardadas: Variant = archivo.get_value("libro", "recuperadas", [])
	if guardadas is Array and not nombre_libro.is_empty():
		for id in guardadas:
			if id is String and fichas.has(id) and not recuperadas.has(id):
				recuperadas.append(id)


func importar_libro_anterior() -> void:
	var anterior := ConfigFile.new()
	var ruta_anterior := carpeta_guardado.path_join("libro.cfg")
	if anterior.load(ruta_anterior) != OK or anterior.has_section_key("libro", "perfil_importado"):
		return
	cargar_libro(anterior)
	if not nombre_libro.is_empty() and guardar():
		anterior.set_value("libro", "perfil_importado", usuario)
		if anterior.save(ruta_anterior) != OK:
			push_warning("No se pudo registrar la importación del libro anterior.")


func entrar_al_juego() -> void:
	abrir.disabled = false
	cerrar_libro()
	perfil_listo.emit(ronda_guardada)


func nombrar_libro() -> void:
	var nombre := entrada.text.strip_edges()
	if nombre.is_empty():
		return
	nombre_libro = nombre.left(35)
	guardar()
	actualizar_boton()
	entrar_al_juego()


func registrar(id: String, abrir_ficha := true) -> void:
	if not fichas.has(id):
		return
	if not recuperadas.has(id):
		recuperadas.append(id)
		guardar()
		actualizar_boton()
	if abrir_ficha:
		mostrar_libro(id)


func mostrar_libro(id: String = "") -> void:
	if nombre_libro.is_empty():
		return
	cortina.show()
	inicio.hide()
	acceso.hide()
	album.show()
	titulo.text = nombre_libro
	indice.clear()
	for ficha in recuperadas:
		indice.add_item(ficha.capitalize())
	vacio.visible = recuperadas.is_empty()
	palabra.visible = not vacio.visible
	foto.visible = not vacio.visible
	detalle.visible = not vacio.visible
	if not vacio.visible:
		var posicion := recuperadas.find(id)
		if posicion < 0:
			posicion = recuperadas.size() - 1
		indice.select(posicion)
		mostrar_ficha(posicion)
	$Cortina/Album/Cerrar.grab_focus()


func mostrar_ficha(posicion: int) -> void:
	var ficha: Dictionary = fichas[recuperadas[posicion]]
	palabra.text = ficha.palabra.capitalize()
	foto.texture = ficha.get("imagen") as Texture2D
	detalle.text = "DESCRIPCIÓN\n%s\n\nHISTORIA Y CONTEXTO\n%s" % [
		ficha.get("descripcion", ficha.pista),
		ficha.get("historia", "")
	]


func cerrar_libro() -> void:
	cortina.hide()
	abrir.release_focus()


func esta_abierto() -> bool:
	return cortina.visible


func actualizar_boton() -> void:
	abrir.text = "Mi libro · %d/%d" % [recuperadas.size(), fichas.size()]


func guardar_ronda(ronda: Dictionary) -> void:
	ronda_guardada = ronda
	guardar()


func guardar() -> bool:
	if ruta_guardado.is_empty() or nombre_libro.is_empty():
		return false
	var archivo := ConfigFile.new()
	archivo.set_value("perfil", "usuario", usuario)
	archivo.set_value("libro", "nombre", nombre_libro)
	archivo.set_value("libro", "recuperadas", recuperadas)
	archivo.set_value("partida", "ronda", ronda_guardada)
	if archivo.save(ruta_guardado) != OK:
		push_warning("No se pudo guardar el progreso del perfil.")
		return false
	return true
