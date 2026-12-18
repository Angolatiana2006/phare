extends Node2D
## Décor céleste discret au-dessus du voile nocturne.
var temps := 0.0

func _draw() -> void:
	# Lune avec halo doux, en haut à droite.
	draw_circle(Vector2(1130, 105), 78, Color(0.78, 0.86, 1.0, 0.055))
	draw_circle(Vector2(1130, 105), 55, Color(0.82, 0.88, 1.0, 0.10))
	draw_circle(Vector2(1130, 105), 36, Color("F5EAC8"))
	draw_circle(Vector2(1144, 91), 34, Color("19294A"))
	# Petites étoiles scintillantes, réparties dans le ciel.
	for i in 42:
		var x := fposmod(float(i * 173 + 47), 1260.0) + 10.0
		var y := fposmod(float(i * 97 + 29), 360.0) + 8.0
		var scintille := 0.45 + 0.45 * absf(sin(temps * (0.8 + float(i % 5) * 0.17) + i))
		var r := 1.2 + float(i % 3) * 0.45
		draw_circle(Vector2(x, y), r, Color(0.86, 0.91, 1.0, scintille))
		if i % 9 == 0:
			draw_line(Vector2(x - 4, y), Vector2(x + 4, y), Color(0.86, 0.91, 1.0, scintille * 0.65), 1.0)
			draw_line(Vector2(x, y - 4), Vector2(x, y + 4), Color(0.86, 0.91, 1.0, scintille * 0.65), 1.0)
