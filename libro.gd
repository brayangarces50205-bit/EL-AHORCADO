extends Control

const Fotos = preload("res://fotos_modos.gd")
const Modos = preload("res://modos_palabras.gd")
const Retos = preload("res://retos_libro.gd")

signal perfil_listo(ronda: Dictionary)

var carpeta_guardado := "user://"
var ruta_guardado := ""
var usuario := ""
var ronda_guardada: Dictionary = {}
var nombre_libro := ""
var ids_visibles: Array[String] = []
var fichas: Dictionary = {}
var recuperadas: Array[String] = []
var sincronizacion_activa := false
var _guardando_nube := false
var _envio_pendiente := false
var _autenticando := false
var retos := Retos.new()
var pagina := -1
var giro: Tween
var vista_libro := ""
var id_reto := ""
var fecha_reto := ""
var reto_resuelto := false

@onready var conexion = $ConexionNube
@onready var panel_nube: Panel = $Cortina/Nube
@onready var correo_nube: LineEdit = $Cortina/Nube/Correo
@onready var codigo_nube: LineEdit = $Cortina/Nube/Codigo
@onready var importar_nube: CheckBox = $Cortina/Nube/Importar
@onready var estado_nube: Label = $Cortina/Nube/Estado
@onready var boton_nube: Button = $Sincronizar

@onready var campana = $Cortina/Campana
@onready var boton_campana: Button = $BotonCampana

@onready var abrir: Button = $Abrir
@onready var cortina: ColorRect = $Cortina
@onready var portada: ColorRect = $Cortina/Portada
@onready var color_cortina: Color = cortina.color
@onready var empezar: Button = $Cortina/Portada/Empezar
@onready var acceso: Panel = $Cortina/Acceso
@onready var entrada_usuario: LineEdit = $Cortina/Acceso/Usuario
@onready var continuar: Button = $Cortina/Acceso/Continuar
@onready var aviso: Label = $Cortina/Acceso/Aviso
@onready var inicio: Panel = $Cortina/Inicio
@onready var entrada: LineEdit = $Cortina/Inicio/Nombre
@onready var crear: Button = $Cortina/Inicio/Crear
@onready var album: Panel = $Cortina/Album
@onready var titulo: Label = $Cortina/Album/Titulo
@onready var logro: Label = $Cortina/Album/Logro
@onready var filtro: OptionButton = $Cortina/Album/FiltroModo
@onready var indice: ItemList = $Cortina/Album/Indice
@onready var palabra: Label = $Cortina/Album/Palabra
@onready var foto: TextureRect = $Cortina/Album/Foto
@onready var detalle: Label = $Cortina/Album/Lectura/Detalle
@onready var vacio: Label = $Cortina/Album/Vacio


@onready var lectura: ScrollContainer = $Cortina/Album/Lectura
@onready var anterior: Button = $Cortina/Album/Anterior
@onready var siguiente: Button = $Cortina/Album/Siguiente
@onready var numero: Label = $Cortina/Album/Numero
@onready var hoja: ColorRect = $Cortina/Album/Hoja
@onready var separador: Label = $Cortina/Album/Separador
@onready var actividades: Button = $Cortina/Album/Actividades
@onready var menu_retos: VBoxContainer = $Cortina/Album/ActividadesLista
@onready var notas: VBoxContainer = $Cortina/Album/Notas
@onready var actividad: Control = $Cortina/Album/Actividad
@onready var consigna: Label = $Cortina/Album/Actividad/Consigna
@onready var respuesta: LineEdit = $Cortina/Album/Actividad/Respuesta
@onready var estado_reto: Label = $Cortina/Album/Actividad/Estado
@onready var comprobar: Button = $Cortina/Album/Actividad/Comprobar
@onready var pista_reto: Button = $Cortina/Album/Actividad/Pista
@onready var otra: Button = $Cortina/Album/Actividad/Otra


func _ready() -> void:
	abrir.pressed.connect(mostrar_libro)
	empezar.pressed.connect(mostrar_acceso)
	boton_campana.pressed.connect(mostrar_campana)
	campana.continuar.pressed.connect(cerrar_libro)
	boton_nube.pressed.connect(mostrar_acceso_nube)
	$Cortina/Acceso/EntrarNube.pressed.connect(mostrar_acceso_nube)
	$Cortina/Nube/Enviar.pressed.connect(enviar_codigo_nube)
	$Cortina/Nube/Entrar.pressed.connect(entrar_nube)
	$Cortina/Nube/Volver.pressed.connect(volver_de_nube)
	continuar.pressed.connect(abrir_perfil)
	entrada_usuario.text_submitted.connect(func(_texto): abrir_perfil())
	entrada_usuario.text_changed.connect(func(texto): continuar.disabled = texto.strip_edges().is_empty())
	crear.pressed.connect(nombrar_libro)
	entrada.text_submitted.connect(func(_texto): nombrar_libro())
	entrada.text_changed.connect(func(texto): crear.disabled = texto.strip_edges().is_empty())
	indice.item_selected.connect(hojear)
	anterior.pressed.connect(func(): hojear(pagina - 1))
	siguiente.pressed.connect(func(): hojear(pagina + 1))
	actividades.pressed.connect(alternar_actividades)
	$Cortina/Album/ActividadesLista/Foto.pressed.connect(iniciar_reto.bind("foto"))
	$Cortina/Album/ActividadesLista/Diario.pressed.connect(iniciar_reto.bind("diario"))
	$Cortina/Album/ActividadesLista/Repaso.pressed.connect(iniciar_reto.bind("repaso"))
	$Cortina/Album/ActividadesLista/Coleccion.pressed.connect(mostrar_colecciones)
	comprobar.pressed.connect(comprobar_respuesta)
	respuesta.text_submitted.connect(func(_texto): comprobar_respuesta())
	pista_reto.pressed.connect(mostrar_pista_reto)
	otra.pressed.connect(func(): iniciar_reto(vista_libro))
	for modo in Modos.NOMBRES:
		filtro.add_item(Modos.NOMBRES[modo])
		filtro.set_item_metadata(filtro.item_count - 1, modo)
	filtro.item_selected.connect(func(_posicion): actualizar_indice())
	$Cortina/Album/Cerrar.pressed.connect(cerrar_libro)


func configurar(palabras: Array[Dictionary]) -> void:
	for ficha in palabras:
		fichas[ficha.get("id", ficha.palabra)] = ficha
	actualizar_boton()
	abrir.disabled = true
	cortina.color = portada.color
	cortina.show()
	acceso.hide()
	inicio.hide()
	album.hide()
	portada.show()
	empezar.grab_focus()


func mostrar_acceso() -> void:
	cortina.color = color_cortina
	portada.hide()
	acceso.show()
	continuar.disabled = entrada_usuario.text.strip_edges().is_empty()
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
		retos.cargar({}, fichas)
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
	retos.cargar(archivo.get_value("libro", "retos", {}), fichas)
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
	boton_campana.disabled = false
	mostrar_campana()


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
	var estaba_dificil := retos.marcar_dificil(id, false)
	if not recuperadas.has(id):
		recuperadas.append(id)
		guardar()
		actualizar_boton()
	elif estaba_dificil:
		guardar_ronda(ronda_guardada)
	if abrir_ficha:
		mostrar_libro(id)


func registrar_fallo(id: String) -> void:
	if fichas.has(id) and retos.marcar_dificil(id, true):
		guardar_ronda(ronda_guardada)


func mostrar_logro(texto: String) -> void:
	logro.text = texto


func mostrar_campana() -> void:
	cortina.show()
	acceso.hide()
	inicio.hide()
	panel_nube.hide()
	album.hide()
	campana.show()
	campana.continuar.grab_focus()


func mostrar_libro(id: String = "") -> void:
	if nombre_libro.is_empty():
		return
	cortina.show()
	inicio.hide()
	acceso.hide()
	panel_nube.hide()
	campana.hide()
	album.show()
	titulo.text = nombre_libro
	logro.text = ""
	if fichas.has(id):
		seleccionar_filtro(fichas[id].get("modo", "clasica"))
	actualizar_indice(id)
	$Cortina/Album/Cerrar.grab_focus()


func seleccionar_filtro(modo: String) -> void:
	for i in filtro.item_count:
		if filtro.get_item_metadata(i) == modo:
			filtro.select(i)
			return


func actualizar_indice(id: String = "") -> void:
	detener_giro()
	vista_libro = ""
	actividades.text = "Actividades"
	menu_retos.hide()
	notas.hide()
	actividad.hide()
	filtro.show()
	separador.show()
	indice.show()
	indice.clear()
	ids_visibles.clear()
	var modo = filtro.get_selected_metadata()
	for recuperada in recuperadas:
		var ficha: Dictionary = fichas[recuperada]
		if ficha.get("modo", "clasica") == modo:
			ids_visibles.append(recuperada)
			indice.add_item(ficha.palabra.capitalize())
	var hay_fichas := not ids_visibles.is_empty()
	vacio.visible = not hay_fichas
	vacio.text = "Todavía no hay fichas en esta sección. Acierta una palabra de este modo para añadir la primera."
	palabra.visible = hay_fichas
	if not hay_fichas:
		foto.texture = null
	foto.visible = hay_fichas
	$Cortina/Album/MarcoFoto.visible = hay_fichas
	lectura.visible = hay_fichas
	anterior.visible = hay_fichas
	siguiente.visible = hay_fichas
	numero.visible = hay_fichas
	logro.show()
	var meta: Array = Retos.COLECCIONES[modo]
	separador.text = meta[0] if retos.contar_coleccion(modo, recuperadas, fichas) >= meta[1] else ""
	if hay_fichas:
		var posicion := ids_visibles.find(id)
		if posicion < 0:
			posicion = ids_visibles.size() - 1
		mostrar_ficha(posicion)
	else:
		pagina = -1


func mostrar_ficha(posicion: int) -> void:
	pagina = posicion
	indice.select(posicion)
	indice.ensure_current_is_visible()
	anterior.disabled = posicion == 0
	siguiente.disabled = posicion == ids_visibles.size() - 1
	numero.text = "Ficha %d de %d" % [posicion + 1, ids_visibles.size()]
	var ficha: Dictionary = fichas[ids_visibles[posicion]]
	palabra.text = ficha.palabra.capitalize()
	foto.texture = Fotos.textura(ficha)
	var historia: String = ficha.get("historia", "")
	detalle.text = "Descripción\n%s" % ficha.get("descripcion", ficha.pista)
	if not historia.is_empty():
		detalle.text += "\n\nHistoria y contexto\n" + historia
	lectura.scroll_vertical = 0


func hojear(posicion: int) -> void:
	if posicion < 0 or posicion >= ids_visibles.size() or posicion == pagina:
		return
	if giro and giro.is_running():
		indice.select(pagina)
		return
	hoja.pivot_offset.x = 0.0 if posicion > pagina else hoja.size.x
	hoja.scale.x = 0.02
	hoja.show()
	giro = create_tween()
	giro.tween_property(hoja, "scale:x", 1.0, 0.16).set_trans(Tween.TRANS_SINE)
	giro.tween_callback(mostrar_ficha.bind(posicion))
	giro.tween_property(hoja, "scale:x", 0.02, 0.16).set_trans(Tween.TRANS_SINE)
	giro.tween_callback(hoja.hide)


func detener_giro() -> void:
	if giro and giro.is_running():
		giro.kill()
	hoja.hide()


func alternar_actividades() -> void:
	if vista_libro == "menu":
		var id := ids_visibles[pagina] if pagina >= 0 else ""
		actualizar_indice(id)
	else:
		mostrar_menu_retos()


func preparar_actividad(vista: String) -> void:
	detener_giro()
	vista_libro = vista
	actividades.text = "Volver al libro" if vista == "menu" else "‹ Actividades"
	filtro.hide()
	separador.hide()
	indice.hide()
	lectura.hide()
	vacio.hide()
	foto.hide()
	$Cortina/Album/MarcoFoto.hide()
	anterior.hide()
	siguiente.hide()
	numero.hide()
	logro.hide()
	palabra.show()
	menu_retos.visible = vista == "menu"
	notas.visible = vista == "menu" or vista == "coleccion"
	actividad.visible = vista != "menu"
	consigna.add_theme_font_size_override("font_size", 18 if vista == "coleccion" else 20)


func mostrar_menu_retos() -> void:
	preparar_actividad("menu")
	palabra.text = "Actividades del libro"
	var hoy := Time.get_date_string_from_system()
	var sellos: Array = []
	for dia in retos.diarios:
		if retos.aciertos_del_dia(dia).size() == 3:
			sellos.append(dia)
	sellos.sort()
	var resumen := "%d palabras por repasar\nReto de hoy: %d de 3\nSellos diarios: %d" % [
		retos.dificiles.size(), retos.aciertos_del_dia(hoy).size(), sellos.size()]
	if not sellos.is_empty():
		resumen += "\n\nSellos recientes"
		for i in range(sellos.size() - 1, maxi(-1, sellos.size() - 6), -1):
			resumen += "\n• %s" % sellos[i]
	$Cortina/Album/Notas/Titulo.text = "Registro de actividades"
	$Cortina/Album/Notas/Texto.text = resumen
	$Cortina/Album/ActividadesLista/Foto.grab_focus()


func mostrar_colecciones() -> void:
	preparar_actividad("coleccion")
	palabra.text = "Retos de colección"
	consigna.text = ""
	respuesta.hide()
	comprobar.hide()
	pista_reto.hide()
	otra.hide()
	var lineas: PackedStringArray = []
	for modo in Retos.COLECCIONES:
		var meta: Array = Retos.COLECCIONES[modo]
		var cantidad := retos.contar_coleccion(modo, recuperadas, fichas)
		var tema: String = "palabras del espacio" if modo == "ciencia" else Modos.NOMBRES[modo]
		var marca := " · Separador ganado" if cantidad >= meta[1] else ""
		lineas.append("%s — %s (%d/%d)%s" % [meta[0], tema, mini(cantidad, meta[1]), meta[1], marca])
	consigna.text = "\n".join(lineas)
	$Cortina/Album/Notas/Titulo.text = "Separadores del libro"
	$Cortina/Album/Notas/Texto.text = "Completa una colección al descubrir palabras en la campaña. Su separador aparecerá junto al selector de sección."
	estado_reto.text = ""


func iniciar_reto(vista: String) -> void:
	var anterior_id := id_reto if vista_libro == vista else ""
	preparar_actividad(vista)
	var nombres := {"foto": "Adivina por la foto", "diario": "Reto del día", "repaso": "Mis palabras difíciles"}
	palabra.text = nombres[vista]
	id_reto = ""
	reto_resuelto = false
	respuesta.clear()
	respuesta.hide()
	comprobar.hide()
	pista_reto.hide()
	otra.hide()
	estado_reto.text = ""
	match vista:
		"foto":
			var opciones := recuperadas.duplicate()
			if opciones.size() > 1:
				opciones.erase(anterior_id)
			if not opciones.is_empty():
				id_reto = opciones.pick_random()
			consigna.text = "¿Qué palabra del libro corresponde a esta imagen?" if not id_reto.is_empty() else "Descubre una palabra en la campaña para practicar con su foto."
		"diario":
			fecha_reto = Time.get_date_string_from_system()
			var aciertos: Array = retos.aciertos_del_dia(fecha_reto)
			for id in retos.palabras_del_dia(fecha_reto, fichas):
				if not aciertos.has(id):
					id_reto = id
					break
			if id_reto.is_empty():
				consigna.text = "¡Sello del %s ganado! Acertaste las tres palabras. Mañana habrá un reto nuevo." % fecha_reto
			else:
				consigna.text = "Palabra %d de 3 · %s\n%s" % [aciertos.size() + 1, fichas[id_reto].categoria, fichas[id_reto].pista]
		"repaso":
			if not retos.dificiles.is_empty():
				id_reto = retos.dificiles.front()
			consigna.text = "Cuando falles una palabra, aparecerá aquí para practicar." if id_reto.is_empty() else fichas[id_reto].pista
	if id_reto.is_empty():
		actividades.grab_focus()
		return
	if vista == "foto":
		foto.texture = Fotos.textura(fichas[id_reto])
		foto.show()
		$Cortina/Album/MarcoFoto.show()
	respuesta.editable = true
	respuesta.show()
	comprobar.show()
	pista_reto.show()
	otra.visible = vista == "foto" and recuperadas.size() > 1
	otra.text = "Otra foto" if vista == "foto" else "Siguiente"
	respuesta.grab_focus()


func mostrar_pista_reto() -> void:
	if id_reto.is_empty() or reto_resuelto:
		return
	var ficha: Dictionary = fichas[id_reto]
	if vista_libro == "foto":
		estado_reto.text = ficha.pista
	else:
		estado_reto.text = "Empieza por %s y tiene %d letras." % [ficha.palabra[0], ficha.palabra.length()]
	respuesta.grab_focus()


func normalizar_respuesta(texto: String) -> String:
	return texto.strip_edges().to_upper().replace("Á", "A").replace("É", "E").replace("Í", "I").replace("Ó", "O").replace("Ú", "U").replace("Ü", "U")


func comprobar_respuesta() -> void:
	if id_reto.is_empty() or reto_resuelto or respuesta.text.strip_edges().is_empty():
		return
	if vista_libro == "diario" and fecha_reto != Time.get_date_string_from_system():
		iniciar_reto("diario")
		return
	var solucion: String = fichas[id_reto].palabra
	if normalizar_respuesta(respuesta.text) != normalizar_respuesta(solucion):
		registrar_fallo(id_reto)
		estado_reto.text = "Esa no es la palabra. Intenta de nuevo o abre la pista."
		respuesta.select_all()
		respuesta.grab_focus()
		return
	reto_resuelto = true
	retos.marcar_dificil(id_reto, false)
	estado_reto.text = "¡Correcto! La palabra es %s." % solucion
	if vista_libro == "diario":
		var aciertos := retos.aciertos_del_dia(fecha_reto).duplicate()
		aciertos.append(id_reto)
		retos.diarios[fecha_reto] = aciertos
		if aciertos.size() == 3:
			estado_reto.text += "\nGanaste el sello del %s." % fecha_reto
	guardar_ronda(ronda_guardada)
	respuesta.editable = false
	comprobar.hide()
	pista_reto.hide()
	otra.visible = vista_libro != "foto" or recuperadas.size() > 1
	if otra.visible:
		otra.grab_focus()
	else:
		actividades.grab_focus()


func cerrar_libro() -> void:
	detener_giro()
	campana.hide()
	cortina.hide()
	abrir.release_focus()


func esta_abierto() -> bool:
	return cortina.visible


func actualizar_boton() -> void:
	abrir.text = "Mi libro · %d/%d" % [recuperadas.size(), fichas.size()]


func guardar_ronda(ronda: Dictionary) -> void:
	ronda_guardada = ronda
	guardar()
	if sincronizacion_activa:
		_envio_pendiente = true
		sincronizar()


func guardar() -> bool:
	if ruta_guardado.is_empty() or nombre_libro.is_empty():
		return false
	var archivo := ConfigFile.new()
	archivo.set_value("perfil", "usuario", usuario)
	archivo.set_value("libro", "nombre", nombre_libro)
	archivo.set_value("libro", "recuperadas", recuperadas)
	archivo.set_value("libro", "retos", retos.datos_guardados())
	archivo.set_value("partida", "ronda", ronda_guardada)
	if archivo.save(ruta_guardado) != OK:
		push_warning("No se pudo guardar el progreso del perfil.")
		return false
	return true

func mostrar_acceso_nube() -> void:
	if sincronizacion_activa:
		guardar_ronda(ronda_guardada)
		return
	cortina.show()
	acceso.hide()
	inicio.hide()
	album.hide()
	campana.hide()
	panel_nube.show()
	importar_nube.visible = not nombre_libro.is_empty() and not sincronizacion_activa
	importar_nube.button_pressed = false
	estado_nube.text = "Usa el mismo correo para recuperar tu libro en otro dispositivo."
	correo_nube.grab_focus()


func volver_de_nube() -> void:
	if _autenticando:
		return
	panel_nube.hide()
	if nombre_libro.is_empty():
		acceso.show()
		entrada_usuario.grab_focus()
	else:
		cerrar_libro()


func enviar_codigo_nube() -> void:
	var correo := correo_nube.text.strip_edges()
	if _autenticando or not correo.contains("@"):
		return
	_autenticando = true
	estado_nube.text = "Solicitando el código…"
	var enviado: bool = await conexion.enviar_codigo(correo)
	_autenticando = false
	estado_nube.text = "Revisa tu correo y escribe el código." if enviado else "No se pudo enviar el código. Revisa el correo y vuelve a intentar."
	if enviado:
		codigo_nube.grab_focus()


func entrar_nube() -> void:
	var correo := correo_nube.text.strip_edges()
	var codigo := codigo_nube.text.strip_edges()
	if _autenticando or _guardando_nube or not correo.contains("@") or codigo.is_empty():
		return
	_autenticando = true
	estado_nube.text = "Verificando y buscando tu partida…"
	var acceso_valido: bool = await conexion.iniciar(correo, codigo)
	if not acceso_valido:
		estado_nube.text = "El código no es válido o ya venció."
		_autenticando = false
		return
	var remota: Dictionary = await conexion.cargar()
	_autenticando = false
	if not remota.ok:
		estado_nube.text = "No se pudo consultar el progreso. Tu partida local sigue guardada."
		return

	var fila: Dictionary = remota.fila
	var copiar_local := fila.is_empty() and importar_nube.button_pressed and not nombre_libro.is_empty()
	usuario = correo
	ruta_guardado = carpeta_guardado.path_join("nube_%s.cfg" % conexion.usuario_id)
	if not copiar_local:
		nombre_libro = str(fila.get("nombre_libro", ""))
		ronda_guardada = fila.get("ronda", {})
		retos.cargar(ronda_guardada.get("retos_libro", {}), fichas)
		ronda_guardada.erase("retos_libro")
		recuperadas.clear()
		for id in fila.get("fichas_recuperadas", []):
			if id is String and fichas.has(id) and not recuperadas.has(id):
				recuperadas.append(id)
	sincronizacion_activa = true
	panel_nube.hide()
	actualizar_boton()
	boton_nube.text = "Nube conectada"
	if nombre_libro.is_empty():
		inicio.show()
		entrada.grab_focus()
	else:
		entrar_al_juego()
		if copiar_local:
			guardar_ronda(ronda_guardada)


func sincronizar() -> void:
	if _guardando_nube or _autenticando:
		return
	_guardando_nube = true
	while _envio_pendiente:
		_envio_pendiente = false
		boton_nube.text = "Guardando…"
		var estado_remoto := ronda_guardada.duplicate(true)
		estado_remoto["retos_libro"] = retos.datos_guardados()
		var guardado: bool = await conexion.guardar({
			"nombre_libro": nombre_libro,
			"fichas_recuperadas": recuperadas,
			"ronda": estado_remoto,
		})
		boton_nube.text = "En la nube" if guardado else "Solo local"
		if not guardado:
			break
	_guardando_nube = false
