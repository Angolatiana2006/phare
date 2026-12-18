class_name Interactif
extends Area2D
## Objet avec lequel le joueur interagit en appuyant sur E.
## Le signal « active » permet de brancher n'importe quelle action
## (porte, mécanisme de la lampe...).

signal active

@export var libelle := "Borne"

## Vrai quand le joueur est à portée (mis à jour par le joueur).
var proche := false


func interagir() -> void:
	active.emit()


func set_proche(valeur: bool) -> void:
	proche = valeur
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-14, -14, 28, 28), Color("F5B700"))
	draw_rect(Rect2(-14, -14, 28, 28), Color("101830"), false, 3.0)
	_dessiner_texte(libelle, Vector2(0, -26))
	_dessiner_invite()


func _dessiner_texte(texte: String, position_texte: Vector2) -> void:
	var police := ThemeDB.fallback_font
	var origine := position_texte - Vector2(100, 0)
	draw_string_outline(police, origine, texte, HORIZONTAL_ALIGNMENT_CENTER, 200, 18, 6, Color("101830"))
	draw_string(police, origine, texte, HORIZONTAL_ALIGNMENT_CENTER, 200, 18, Color.WHITE)


func _dessiner_invite() -> void:
	if proche:
		draw_circle(Vector2(0, -66), 14, Color("101830"))
		draw_string(ThemeDB.fallback_font, Vector2(-14, -60), "E",
				HORIZONTAL_ALIGNMENT_CENTER, 28, 18, Color.WHITE)
