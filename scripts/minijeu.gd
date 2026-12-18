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
const _Art = preload("res://scripts/art.gd")
const RAYONS = preload("res://assets/images/effects/rayons.png")

## Vrai pendant que la partie est en cours.
var en_jeu := false
var _termine := false


## Écran de règles : la partie ne commence qu'après « Commencer ».
func presenter(titre: String, regles: String) -> void:
	AudioManager.jouer("ui")
	AudioManager.jouer("carte")
	var couche := _creer_ecran(Color(0.02, 0.03, 0.08, 0.88))
	var boite: VBoxContainer = couche.get_meta("boite")
	_texte(boite, titre, 46)
	_separateur(boite)
	_texte(boite, regles, 23)
	var bouton := _bouton(boite, "Commencer", func():
		couche.queue_free()
		AudioManager.jouer("ui")
		en_jeu = true
		_demarrer())
	bouton.grab_focus()
	_respirer(bouton)


func _demarrer() -> void:
	pass


func terminer(reussi: bool, score: int, raison := "") -> void:
	if _termine:
		return
	_termine = true
	en_jeu = false
	AudioManager.jouer("win" if reussi else "lose")
	var nom := GameState.minijeu_en_cours
	if nom == "":
		nom = nom_minijeu
	GameState.enregistrer_minijeu(nom, reussi, score)
	if reussi and drapeau_reussite != "":
		GameState.poser_drapeau(drapeau_reussite)
	fini.emit(reussi, score)

	# --- Mise en scène du résultat (purement visuelle).
	var couche := _creer_ecran(Color(0.04, 0.06, 0.03, 0.82) if reussi else Color(0.12, 0.02, 0.02, 0.86), reussi)
	var boite: VBoxContainer = couche.get_meta("boite")
	var titre := _texte(boite, "Défi réussi !" if reussi else "Défi raté…", 58)
	titre.add_theme_color_override("font_color", Color("7A5A12") if reussi else Color("8E1F17"))
	_separateur(boite)
	if raison != "":
		_texte(boite, raison, 22)
	var label_score := _texte(boite, "Score : 0", 40)
	label_score.add_theme_font_override("font", _Art.POLICE_CHIFFRES)
	_compter(label_score, score)
	if reussi:
		Effets.flash(Color(1.0, 0.86, 0.45), 0.5, 0.45)
		AudioManager.jouer("eclat_victoire")
		Effets.particules("confettis", Vector2(320, 720), -1, true)
		Effets.particules("confettis", Vector2(960, 720), -1, true)
		get_tree().create_timer(0.5).timeout.connect(func():
			Effets.particules("confettis", Vector2(640, 760), 70, true))
		await get_tree().create_timer(2.6).timeout
		retour()
		return
	Effets.secousse(1.0)
	Effets.douleur(0.9)
	Effets.flash(Color(0.6, 0.0, 0.0), 0.5, 0.35)
	AudioManager.jouer("game_over")
	var recommencer := _bouton(boite, "Recommencer", func(): get_tree().reload_current_scene())
	_bouton(boite, "Quitter le défi", abandonner)
	# Petit délai : évite de valider par réflexe en sautant ou en triant.
	await get_tree().create_timer(0.6).timeout
	recommencer.grab_focus()
	_respirer(recommencer)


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


func _creer_ecran(fond_couleur: Color, rayons := false) -> CanvasLayer:
	var couche := CanvasLayer.new()
	couche.layer = 20
	add_child(couche)
	var fond := ColorRect.new()
	fond.color = Color(fond_couleur, 0.0)
	couche.add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fond.create_tween().tween_property(fond, "color:a", fond_couleur.a, 0.3)
	if rayons:
		var r := TextureRect.new()
		r.texture = RAYONS
		r.size = Vector2(1100, 1100)
		r.position = Vector2(640, 360) - r.size / 2.0
		r.pivot_offset = r.size / 2.0
		r.modulate = Color(1.0, 0.85, 0.4, 0.0)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		couche.add_child(r)
		var tr := r.create_tween().set_loops()
		tr.tween_property(r, "rotation", TAU, 14.0).from(0.0)
		r.create_tween().tween_property(r, "modulate:a", 0.55, 0.6)
	var centre := CenterContainer.new()
	couche.add_child(centre)
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var carte := PanelContainer.new()
	carte.add_theme_stylebox_override("panel", _Art.panneau(_Art.UI_PAPIER, 24.0, 44.0))
	carte.custom_minimum_size = Vector2(760, 0)
	centre.add_child(carte)
	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 18)
	carte.add_child(boite)
	couche.set_meta("boite", boite)
	couche.set_meta("carte", carte)
	_entree_carte(carte, rayons or fond_couleur.r < 0.1)
	return couche


## Apparition de la carte : surgit avec un rebond (règles, victoire) ou tombe lourdement (échec).
func _entree_carte(carte: Control, douce: bool) -> void:
	carte.modulate.a = 0.0
	await get_tree().process_frame
	if not is_instance_valid(carte):
		return
	carte.pivot_offset = carte.size / 2.0
	var t := carte.create_tween().set_parallel(true)
	if douce:
		carte.scale = Vector2(0.55, 0.55)
		carte.rotation = -0.05
		t.tween_property(carte, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(carte, "rotation", 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		var y := carte.position.y
		carte.position.y = y - 420.0
		carte.rotation = 0.06
		t.tween_property(carte, "position:y", y, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t.tween_property(carte, "rotation", -0.015, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_property(carte, "modulate:a", 1.0, 0.25)


## Le score défile de 0 à sa valeur, avec un cliquetis et un rebond final.
func _compter(label: Label, score: int) -> void:
	if score <= 0:
		label.text = "Score : 0"
		return
	await get_tree().create_timer(0.45).timeout
	if not is_instance_valid(label):
		return
	var dernier := [0]
	var t := label.create_tween()
	t.tween_method(func(v: float):
		var n := int(round(v))
		if n != dernier[0]:
			dernier[0] = n
			AudioManager.jouer("tic")
		label.text = "Score : %d" % n, 0.0, float(score), minf(1.1, 0.12 * score + 0.2)).set_ease(Tween.EASE_OUT)
	t.tween_callback(func(): Effets.rebond(label, 0.3, 0.5))


func _respirer(bouton: Control) -> void:
	await get_tree().process_frame
	if not is_instance_valid(bouton):
		return
	bouton.pivot_offset = bouton.size / 2.0
	var t := bouton.create_tween().set_loops()
	t.tween_property(bouton, "scale", Vector2(1.05, 1.05), 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(bouton, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)


func _separateur(parent: Node) -> void:
	var r := TextureRect.new()
	r.texture = _Art.UI_SEPARATEUR
	r.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)


func _texte(parent: Node, texte: String, taille: int) -> Label:
	var label := Label.new()
	label.text = texte
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(680, 0)
	label.add_theme_font_size_override("font_size", taille)
	label.add_theme_color_override("font_color", _Art.BRUN)
	if taille >= 44:
		label.add_theme_font_override("font", _Art.POLICE_TITRE)
	parent.add_child(label)
	return label


func _bouton(parent: Node, texte: String, action: Callable) -> Button:
	var bouton := Button.new()
	bouton.text = texte
	bouton.custom_minimum_size = Vector2(340, 64)
	bouton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bouton.add_theme_font_size_override("font_size", 27)
	bouton.pressed.connect(action)
	bouton.mouse_entered.connect(func(): AudioManager.jouer("ui", -12.0))
	parent.add_child(bouton)
	return bouton
