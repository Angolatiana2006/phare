class_name Pnj
extends Interactif
## Personnage non joueur. Une pression sur E lance son dialogue.
##
## dialogue_id           : dialogue joué par défaut (identifiant dans dialogues.json)
## dialogues_progression : { "drapeau": "dialogue" } ; le dernier drapeau posé
##                         dans l'ordre de la liste l'emporte.

@export var nom_affiche := "PNJ"
@export var dialogue_id := ""
@export var dialogues_progression: Dictionary = {}
@export var couleur := Color("E4572E")


func interagir() -> void:
	var id := dialogue_id
	for drapeau in dialogues_progression:
		if GameState.a_drapeau(drapeau):
			id = dialogues_progression[drapeau]
	if id != "":
		await Dialogue.jouer(id)


func _draw() -> void:
	draw_circle(Vector2.ZERO, 22, couleur)
	draw_arc(Vector2.ZERO, 22, 0, TAU, 32, Color("101830"), 3.0)
	draw_circle(Vector2(-7, -5), 3, Color("101830"))
	draw_circle(Vector2(7, -5), 3, Color("101830"))
	_dessiner_texte(nom_affiche, Vector2(0, -34))
	_dessiner_invite()
