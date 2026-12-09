@tool
extends Control

const MAX_ERRORES = 6
const UVAS = Color("#6049ad")
const MENTA = Color("#58dab0")
@export_range(0, 6) var errores := 0:
	set(valor):
		errores = valor
		queue_redraw()


func actualizar(cantidad: int) -> void:
	errores = cantidad


func panel(color: Color, radio: int) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = color
	estilo.set_corner_radius_all(radio)
	return estilo


func _draw() -> void:
	for i in range(MAX_ERRORES):
		draw_circle(Vector2(75 + i * 26, 424), 5, UVAS if i < MAX_ERRORES - errores else Color("#a396ba"), true, -1, true)
	draw_set_transform(Vector2(-60, -158))
	dibujar_personaje()


# Una pieza del robot aparece con cada error.
func dibujar_personaje() -> void:
	draw_line(Vector2(94, 476), Vector2(302, 476), UVAS, 4, true)
	if errores >= 1:
		draw_style_box(panel(UVAS, 22), Rect2(147, 207, 106, 87))
		draw_circle(Vector2(178, 249), 7, MENTA, true, -1, true)
		draw_circle(Vector2(223, 249), 7, MENTA, true, -1, true)
	if errores >= 2:
		draw_style_box(panel(Color("#9c7bd7"), 14), Rect2(157, 307, 86, 88))
		draw_circle(Vector2(200, 346), 12, MENTA, true, -1, true)
	if errores >= 3:
		draw_line(Vector2(159, 326), Vector2(109, 359), UVAS, 13, true)
	if errores >= 4:
		draw_line(Vector2(241, 326), Vector2(291, 359), UVAS, 13, true)
	if errores >= 5:
		draw_line(Vector2(180, 393), Vector2(162, 453), UVAS, 13, true)
	if errores >= 6:
		draw_line(Vector2(220, 393), Vector2(238, 453), UVAS, 13, true)
