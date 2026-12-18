extends Node2D

const Art = preload("res://scripts/art.gd")
const FOND = preload("res://assets/images/backgrounds/ouverture_tempete.png")
const FOND_CALME = preload("res://assets/images/backgrounds/fin_calme.png")
const FAISCEAU = preload("res://assets/images/effects/faisceau.png")
const LUEUR = preload("res://assets/images/effects/lueur.png")
## Chaque bateau en deux couches : [arrière (voiles, intérieur), avant (coque qui masque l'équipage)].
const COQUES := {
	"8A5A33": [preload("res://assets/images/objects/bateau_bois_arriere.png"), preload("res://assets/images/objects/bateau_bois_avant.png")],
	"C0392B": [preload("res://assets/images/objects/bateau_rouge_arriere.png"), preload("res://assets/images/objects/bateau_rouge_avant.png")],
}
## Décor commun à l'ouverture et à la fin : mer, côte et phare (éteint ou allumé).

var tempete := false
var allume := false
var temps := 0.0


func _process(delta: float) -> void:
	temps += delta
	queue_redraw()


func _draw() -> void:
	draw_texture(FOND if tempete else FOND_CALME, Vector2.ZERO)
	# Houle animée : reflets qui glissent lentement sur l'eau peinte.
	var ampleur := 9.0 if tempete else 3.5
	for rangee in 7:
		var y := 330.0 + rangee * 48.0
		var points := PackedVector2Array()
		for x in range(0, 1301, 24):
			points.append(Vector2(x, y + sin(x * 0.025 + temps * (2.2 if tempete else 0.7) + rangee) * ampleur))
		draw_polyline(points, Color(0.58, 0.72, 0.86, 0.07 + rangee * 0.012), 2.0 + rangee * 0.4)
	if tempete:
		# Éclairs lointains, rares et brefs.
		var cycle := fmod(temps, 7.3)
		if cycle < 0.09 or (cycle > 0.18 and cycle < 0.24):
			draw_rect(Rect2(0, 0, 1280, 720), Color(0.75, 0.82, 1.0, 0.16))
		for i in 90:
			var p := Vector2(fposmod(float(hash(i) % 1280) - temps * 210.0, 1280.0),
					fposmod(float(hash(i + 500) % 720) + temps * 470.0, 720.0))
			draw_line(p, p + Vector2(-6, 15), Color(0.78, 0.84, 0.94, 0.28), 1.5)
	if allume:
		var angle := PI + 0.18 + sin(temps * 0.45) * 0.12
		draw_set_transform(Vector2(1090, 100), angle, Vector2(1.0, 0.8))
		draw_texture(FAISCEAU, Vector2(0, -128), Color(1.0, 0.9, 0.62, 0.38))
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(LUEUR, Rect2(1040, 50, 100, 100), false, Color(1.0, 0.9, 0.6, 0.55))


func bateau(centre: Vector2, coque: Color, equipage: Array) -> void:
	var couches: Array = COQUES.get(coque.to_html(false).to_upper(), COQUES["8A5A33"])
	# Images 240 x 160 dont le pont est au point (120, 100) ; léger roulis.
	var roulis := sin(temps * (2.0 if tempete else 1.1)) * (0.06 if tempete else 0.025)
	draw_set_transform(centre, roulis, Vector2.ONE)
	draw_texture(couches[0], Vector2(-120, -100))
	draw_set_transform(Vector2.ZERO)
	# L'équipage se tient DANS le bateau : la coque, dessinée ensuite, cache le bas du corps.
	for i in equipage.size():
		var place := Vector2(-42 + i * 34, -6).rotated(roulis)
		Art.perso(self, centre + place, equipage[i], false, 1.0, 0.8)
	draw_set_transform(centre, roulis, Vector2.ONE)
	draw_texture(couches[1], Vector2(-120, -100))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(LUEUR, Rect2(centre.x - 110, centre.y + 26, 220, 26), false, Color(0.85, 0.92, 1.0, 0.12))
