extends Node2D
## Décor commun à l'ouverture et à la fin : mer, côte et phare (éteint ou allumé).

var tempete := false
var allume := false
var temps := 0.0


func _process(delta: float) -> void:
	temps += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 260), Color("111A33") if tempete else Color("17264D"))
	draw_rect(Rect2(0, 260, 1280, 460), Color("123A63"))
	var ampleur := 14.0 if tempete else 5.0
	for rangee in 8:
		var y := 290.0 + rangee * 56.0
		var points := PackedVector2Array()
		for x in range(0, 1301, 20):
			points.append(Vector2(x, y + sin(x * 0.03 + temps * (2.5 if tempete else 1.0) + rangee) * ampleur))
		draw_polyline(points, Color("3F7FB5"), 4.0)
	# Île et phare au loin.
	draw_colored_polygon(PackedVector2Array([Vector2(850, 275), Vector2(940, 215), Vector2(1080, 195),
			Vector2(1210, 220), Vector2(1280, 205), Vector2(1280, 290)]), Color("2F3329"))
	if allume:
		draw_colored_polygon(PackedVector2Array([Vector2(1075, 78), Vector2(0, 10), Vector2(0, 210)]),
				Color(1.0, 0.92, 0.45, 0.35))
		draw_circle(Vector2(1090, 78), 52, Color(1.0, 0.92, 0.45, 0.35))
	draw_colored_polygon(PackedVector2Array([Vector2(1066, 200), Vector2(1074, 90), Vector2(1106, 90),
			Vector2(1114, 200)]), Color("E8E8E8") if allume else Color("77787E"))
	draw_rect(Rect2(1071, 130, 38, 18), Color("9A9CA3"))
	draw_rect(Rect2(1072, 66, 36, 24), Color("FFE45C") if allume else Color("33353C"))
	draw_colored_polygon(PackedVector2Array([Vector2(1068, 66), Vector2(1090, 46), Vector2(1112, 66)]), Color("55575E"))
	if tempete:
		for i in 90:
			var p := Vector2(fposmod(hash(i) % 1280 - temps * 260.0, 1280.0), fposmod(hash(i + 500) % 720 + temps * 620.0, 720.0))
			draw_line(p, p + Vector2(-7, 18), Color(0.8, 0.85, 1.0, 0.45), 2.0)


func bateau(centre: Vector2, coque: Color, equipage: Array) -> void:
	draw_colored_polygon(PackedVector2Array([centre + Vector2(-80, 0), centre + Vector2(80, 0),
			centre + Vector2(50, 34), centre + Vector2(-50, 34)]), coque)
	draw_line(centre, centre + Vector2(0, -70), Color("D9C9A3"), 5.0)
	draw_colored_polygon(PackedVector2Array([centre + Vector2(4, -68), centre + Vector2(46, -20),
			centre + Vector2(4, -20)]), Color("BFC3C9"))
	for i in equipage.size():
		draw_circle(centre + Vector2(-48 + i * 30, -14), 13, equipage[i])
