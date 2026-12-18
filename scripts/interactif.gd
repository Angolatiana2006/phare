class_name Interactif
extends Area2D

const Art = preload("res://scripts/art.gd")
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


const PORTE = preload("res://assets/images/objects/porte.png")
const MECANISME = preload("res://assets/images/objects/mecanisme.png")
const LUEUR = preload("res://assets/images/effects/lueur.png")


func _draw() -> void:
	if libelle == "Porte":
		draw_texture(PORTE, Vector2(-17, -24))
	else:
		var t := Time.get_ticks_msec() / 1000.0
		var halo := 0.75 + 0.25 * sin(t * 2.4)
		draw_texture_rect(LUEUR, Rect2(-46, -46, 92, 92), false, Color(1.0, 0.82, 0.45, 0.45 * halo))
		draw_set_transform(Vector2.ZERO, t * 0.6, Vector2.ONE)
		draw_texture(MECANISME, Vector2(-32, -32))
		draw_set_transform(Vector2.ZERO)
	_dessiner_texte(libelle, Vector2(0, -36))
	_dessiner_invite()



func _dessiner_texte(texte: String, position_texte: Vector2) -> void:
	var police := ThemeDB.fallback_font
	var largeur := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 22.0
	draw_style_box(Art.panneau(Art.UI_ETIQUETTE, 10.0, 4.0), Rect2(position_texte + Vector2(-largeur / 2.0, -18), Vector2(largeur, 26)))
	draw_string(police, position_texte - Vector2(100, 0), texte, HORIZONTAL_ALIGNMENT_CENTER, 200, 16, Art.BRUN)


func _dessiner_invite() -> void:
	if proche:
		var t := Time.get_ticks_msec() / 1000.0
		var y := -98.0 + sin(t * 4.0) * 2.0
		draw_texture_rect(Art.UI_TOUCHE, Rect2(Vector2(-17, y - 17), Vector2(34, 34)), false)
		draw_string(Art.POLICE_GRASSE, Vector2(-14, y + 6), "E", HORIZONTAL_ALIGNMENT_CENTER, 28, 19, Art.BRUN)


## Animation continue (mécanisme qui tourne, touche « E » qui flotte). Aucune logique de jeu.
func _process(_delta: float) -> void:
	if visible and (libelle != "Porte" or proche):
		queue_redraw()
