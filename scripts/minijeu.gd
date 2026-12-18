class_name Minijeu
extends Node2D
## Classe de base de tous les minijeux.
##
## Contrat : la scène hérite de cette classe, appelle presenter(titre, règles)
## au début, commence à jouer dans _demarrer(), puis appelle
## terminer(reussi, score). L'enregistrement, l'écran de résultat, le
## recommencement et le retour au lieu sont gérés ici.
##
## Pour tester un minijeu seul : ouvrez sa scène et lancez-la avec F6.

signal fini(reussi: bool, score: int)

## Nom utilisé si aucun lieu n'a fixé GameState.minijeu_en_cours (test seul).
@export var nom_minijeu := "minijeu"
## Drapeau posé dans GameState en cas de réussite.
@export var drapeau_reussite := ""

const ENCRE := Color("3A2E28")

## Vrai pendant que la partie est en cours.
var en_jeu := false
var _termine := false


## Écran de règles : la partie ne commence qu'après « Commencer ».
func presenter(titre: String, regles: String) -> void:
	var couche := _creer_ecran(Color(0.06, 0.09, 0.19, 0.95))
	var boite: VBoxContainer = couche.get_meta("boite")
	_texte(boite, titre, 44)
	_texte(boite, regles, 24)
	_bouton(boite, "Commencer", func():
		couche.queue_free()
		en_jeu = true
		_demarrer()).grab_focus()


func _demarrer() -> void:
	pass


func terminer(reussi: bool, score: int, raison := "") -> void:
	if _termine:
		return
	_termine = true
	en_jeu = false
	var nom := GameState.minijeu_en_cours
	if nom == "":
		nom = nom_minijeu
	GameState.enregistrer_minijeu(nom, reussi, score)
	if reussi and drapeau_reussite != "":
		GameState.poser_drapeau(drapeau_reussite)
	fini.emit(reussi, score)

	var fond := Color("5CB85C").darkened(0.45) if reussi else Color("D9534F").darkened(0.45)
	var boite: VBoxContainer = _creer_ecran(fond).get_meta("boite")
	_texte(boite, "Défi réussi !" if reussi else "Défi raté…", 56)
	_texte(boite, (raison + "\n" if raison != "" else "") + "Score : " + str(score), 28)
	if reussi:
		await get_tree().create_timer(1.8).timeout
		retour()
		return
	var recommencer := _bouton(boite, "Recommencer", func(): get_tree().reload_current_scene())
	_bouton(boite, "Quitter le défi", abandonner)
	# Petit délai : évite de valider par réflexe en sautant ou en triant.
	await get_tree().create_timer(0.6).timeout
	recommencer.grab_focus()


## Après un échec : retour au lieu d'où le défi a été lancé, jamais à la suite.
func abandonner() -> void:
	GameState.lieu_retour = GameState.lieu_abandon
	retour()


func retour() -> void:
	GameState.minijeu_en_cours = ""
	if GameState.lieu_retour != "":
		Transition.aller_vers(GameState.lieu_retour)
	else:
		get_tree().reload_current_scene()


func ecrire(texte: String, centre: Vector2, taille := 24, couleur := Color.WHITE) -> void:
	var police := ThemeDB.fallback_font
	var origine := centre - Vector2(400, 0)
	draw_string_outline(police, origine, texte, HORIZONTAL_ALIGNMENT_CENTER, 800, taille, 6, ENCRE)
	draw_string(police, origine, texte, HORIZONTAL_ALIGNMENT_CENTER, 800, taille, couleur)


func barre(rect: Rect2, ratio: float, couleur: Color) -> void:
	draw_rect(rect, ENCRE)
	draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(ratio, 0.0, 1.0), rect.size.y)), couleur)
	draw_rect(rect, Color.WHITE, false, 2.0)


func _creer_ecran(fond_couleur: Color) -> CanvasLayer:
	var couche := CanvasLayer.new()
	couche.layer = 20
	add_child(couche)
	var fond := ColorRect.new()
	fond.color = fond_couleur
	couche.add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centre := CenterContainer.new()
	couche.add_child(centre)
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 24)
	centre.add_child(boite)
	couche.set_meta("boite", boite)
	return couche


func _texte(parent: Node, texte: String, taille: int) -> void:
	var label := Label.new()
	label.text = texte
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", taille)
	parent.add_child(label)


func _bouton(parent: Node, texte: String, action: Callable) -> Button:
	var bouton := Button.new()
	bouton.text = texte
	bouton.custom_minimum_size = Vector2(320, 60)
	bouton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bouton.add_theme_font_size_override("font_size", 26)
	bouton.pressed.connect(action)
	parent.add_child(bouton)
	return bouton
