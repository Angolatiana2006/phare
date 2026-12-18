class_name Lieu
extends Node2D

const Art = preload("res://scripts/art.gd")
## Scène de base d'un lieu : un écran fixe de 1280 x 720.
## Chaque lieu hérite de ce script et redéfinit au besoin :
##   _construire()    : collisions et zones du décor ;
##   _apres_arrivee() : ce qui se passe une fois le dialogue d'arrivée terminé ;
##   _objectif()      : consigne affichée en haut de l'écran ;
##   _draw()          : le décor en formes géométriques.
##
## Repères attendus dans la scène : Joueur (joueur.tscn) et Depart (Marker2D).

@export var nom_lieu := "lieu"
@export var titre := "Lieu"
@export var couleur_fond := Color("F3EFE6")
@export var dialogue_arrivee := ""
@export var taille_ecran := Vector2(1280, 720)

const ENCRE := Color("3A2E28")

var _label_hud: Label
var _label_objectif: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(couleur_fond)
	_creer_murs()
	_creer_hud()
	_construire()
	_placer_joueur()
	GameState.objet_ajoute.connect(_on_progression)
	GameState.drapeau_pose.connect(_on_progression)
	_sequence_arrivee()


func _sequence_arrivee() -> void:
	# Attend la fin du fondu d'ouverture avant de commencer.
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	if dialogue_arrivee != "" and not GameState.a_drapeau("vu_" + nom_lieu):
		GameState.poser_drapeau("vu_" + nom_lieu)
		await Dialogue.jouer(dialogue_arrivee)
	_apres_arrivee()


func _construire() -> void:
	pass


func _apres_arrivee() -> void:
	pass


func _objectif() -> String:
	return ""


## Lance un minijeu. « retour » permet de revenir ailleurs que dans ce lieu.
## Un minijeu déjà réussi n'est jamais imposé une seconde fois.
func lancer_minijeu(scene: String, nom: String, retour := "", point := "") -> void:
	if Dialogue.actif or Transition.occupe or GameState.minijeu_reussi(nom):
		return
	GameState.minijeu_en_cours = nom
	GameState.lieu_retour = retour if retour != "" else scene_file_path
	GameState.lieu_abandon = scene_file_path
	GameState.point_arrivee = point
	Transition.aller_vers(scene)


## Obstacle solide (invisible : le dessin est fait par _draw).
func bloc(rect: Rect2) -> StaticBody2D:
	var corps := StaticBody2D.new()
	corps.add_child(_forme(rect.size))
	corps.position = rect.get_center()
	add_child(corps)
	return corps


## Zone qui appelle « action » quand le joueur y entre.
func zone(rect: Rect2, action: Callable) -> Area2D:
	var aire := Area2D.new()
	aire.add_child(_forme(rect.size))
	aire.position = rect.get_center()
	aire.body_entered.connect(func(corps: Node2D):
		if corps.is_in_group("joueur"):
			action.call_deferred())
	add_child(aire)
	return aire


func _forme(taille: Vector2) -> CollisionShape2D:
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = taille
	forme.shape = rectangle
	return forme


## Texte centré et lisible sur n'importe quel fond.
func ecrire(texte: String, centre: Vector2, taille := 20) -> void:
	var police := ThemeDB.fallback_font
	var origine := centre - Vector2(200, 0)
	draw_string_outline(police, origine, texte, HORIZONTAL_ALIGNMENT_CENTER, 400, taille, 6, ENCRE)
	draw_string(police, origine, texte, HORIZONTAL_ALIGNMENT_CENTER, 400, taille, Color.WHITE)


func ellipse(centre: Vector2, rayons: Vector2, couleur: Color) -> void:
	var points := PackedVector2Array()
	for i in 32:
		var angle := TAU * i / 32.0
		points.append(centre + Vector2(cos(angle), sin(angle)) * rayons)
	draw_colored_polygon(points, couleur)


func _placer_joueur() -> void:
	var joueur := get_node_or_null("Joueur")
	if joueur == null:
		return
	var repere := GameState.point_arrivee
	if repere != "" and has_node(repere):
		joueur.position = get_node(repere).position
	elif has_node("Depart"):
		joueur.position = get_node("Depart").position
	GameState.point_arrivee = ""


func _creer_murs() -> void:
	var e := 60.0
	var l := taille_ecran.x
	var h := taille_ecran.y
	bloc(Rect2(0, -e, l, e))
	bloc(Rect2(0, h, l, e))
	bloc(Rect2(-e, 0, e, h))
	bloc(Rect2(l, 0, e, h))


func _creer_hud() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)
	var panneau := PanelContainer.new()
	var style := Art.panneau(Art.UI_NUIT, 20.0, 12.0, Color(1, 1, 1, 0.92))
	panneau.add_theme_stylebox_override("panel", style)
	panneau.position = Vector2(12, 10)
	couche.add_child(panneau)
	var boite := VBoxContainer.new()
	panneau.add_child(boite)
	_label_hud = Label.new()
	_label_hud.add_theme_font_size_override("font_size", 21)
	_label_hud.add_theme_color_override("font_color", Art.CREME)
	_label_hud.add_theme_font_override("font", Art.POLICE_GRASSE)
	boite.add_child(_label_hud)
	_label_objectif = Label.new()
	_label_objectif.add_theme_font_size_override("font_size", 17)
	_label_objectif.add_theme_color_override("font_color", Art.OR)
	boite.add_child(_label_objectif)
	_maj_hud()


func _maj_hud() -> void:
	var objets := ", ".join(PackedStringArray(GameState.inventaire))
	_label_hud.text = "%s   |   Inventaire : %s" % [titre, objets if objets != "" else "vide"]
	_label_objectif.text = _objectif()
	_label_objectif.visible = _label_objectif.text != ""


func _on_progression(_nom: String) -> void:
	_maj_hud()
	Effets.rebond(_label_objectif, 0.25, 0.5)
	queue_redraw()
