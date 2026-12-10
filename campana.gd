extends Panel

signal modo_elegido(modo: String)
const Modos = preload("res://modos_palabras.gd")

const COLORES = [
	Color("#e9a16a"), Color("#cbd8f4"), Color("#ffdb76"),
	Color("#89e2ca"), Color("#ffb3f1"),
]

@onready var selector: OptionButton = $SelectorModo
@onready var resumen: Label = $Resumen
@onready var capitulos: VBoxContainer = $Capitulos
@onready var continuar: Button = $Continuar


func _ready() -> void:
	for id in Modos.NOMBRES:
		selector.add_item(Modos.NOMBRES[id])
		selector.set_item_metadata(selector.item_count - 1, id)
	selector.item_selected.connect(func(posicion): modo_elegido.emit(selector.get_item_metadata(posicion)))


func seleccionar_modo(modo: String) -> void:
	for i in selector.item_count:
		if selector.get_item_metadata(i) == modo:
			selector.select(i)
			return


func actualizar(nombre_libro: String, niveles: Array[Dictionary], nivel_actual: int, medallas: int) -> void:
	resumen.text = "%s  ·  %d de %d medallas" % [nombre_libro, medallas, niveles.size()]
	for i in niveles.size():
		var datos := niveles[i]
		var fila := capitulos.get_child(i)
		var nombre: Label = fila.get_node("Capitulo")
		var fichas: Label = fila.get_node("Fichas")
		var medalla: Label = fila.get_node("Medalla")
		nombre.text = "%02d   %s" % [i + 1, datos.nombre]
		fichas.text = "%d/%d fichas" % [datos.recuperadas, datos.total]
		var ganada: bool = datos.recuperadas == datos.total
		var activo := i + 1 == nivel_actual
		fila.modulate = Color.WHITE if ganada or activo else Color(0.77, 0.77, 0.82)
		medalla.add_theme_color_override("font_color", COLORES[i] if ganada else Color("#ded1f7"))
		if ganada:
			medalla.text = "Medalla de %s" % datos.medalla if i < 4 else "Medalla Maestro"
		else:
			medalla.text = "En progreso" if activo else "Bloqueado"
