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


var _marche := false
var _face := 1.0


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	Art.perso(self, Vector2.ZERO, nom_affiche, _marche, _face)
	_dessiner_texte(nom_affiche, Vector2(0, -66))
	_dessiner_invite()
