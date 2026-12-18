extends RefCounted
## Direction artistique : palette, personnages animés (feuilles de sprites) et thème de l'interface.
## Les signatures publiques (perso, boite, theme, rond, forme, membre) sont inchangées.

const BLEU := Color("2A527A")
const CREME := Color("F6EFE2")
const OR := Color("F4B942")
const BRUN := Color("3A2E28")
const VERT := Color("5CB85C")
const ROUGE := Color("D9534F")
const PEAU := Color("F2C29B")

# Feuilles de sprites : 12 images de 64 x 96 (4 de respiration, puis 8 de marche), face à droite.
# Les pieds sont au point (32, 90) de chaque image.
const FEUILLES := {
	"Corentin": preload("res://assets/images/characters/corentin.png"),
	"Margueritte": preload("res://assets/images/characters/margueritte.png"),
	"Robert": preload("res://assets/images/characters/robert.png"),
	"Pêcheur": preload("res://assets/images/characters/pecheur.png"),
	"Voisine": preload("res://assets/images/characters/voisine.png"),
	"Jean": preload("res://assets/images/characters/jean.png"),
	"Yves": preload("res://assets/images/characters/yves.png"),
}
const IMAGE := Vector2(64, 96)
const PIEDS := Vector2(32, 90)

const UI_BOUTON = preload("res://assets/images/ui/bouton.png")
const UI_BOUTON_SURVOL = preload("res://assets/images/ui/bouton_survol.png")
const UI_BOUTON_APPUI = preload("res://assets/images/ui/bouton_appui.png")
const UI_BOUTON_NEUTRE = preload("res://assets/images/ui/bouton_neutre.png")
const UI_PAPIER = preload("res://assets/images/ui/panneau_papier.png")
const UI_NUIT = preload("res://assets/images/ui/panneau_nuit.png")
const UI_ETIQUETTE = preload("res://assets/images/ui/etiquette.png")
const UI_TOUCHE = preload("res://assets/images/ui/touche.png")
const POLICE = preload("res://assets/fonts/Nunito-Regular.woff2")
const POLICE_GRASSE = preload("res://assets/fonts/Nunito-Bold.woff2")
const POLICE_CHIFFRES = preload("res://assets/fonts/Nunito-ExtraBold.woff2")
## Titres : serif fin et élégant (Cormorant Garamond) ; textes : Nunito, arrondie et douce.
const POLICE_TITRE = preload("res://assets/fonts/CormorantGaramond-Bold.woff2")
const UI_SEPARATEUR = preload("res://assets/images/ui/separateur.png")


static func rond(c: CanvasItem, p: Vector2, r: Vector2, col: Color, trait_l := 2.5) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(p + Vector2(cos(TAU * i / 24.0), sin(TAU * i / 24.0)) * r)
	c.draw_colored_polygon(pts, col)
	pts.append(pts[0])
	c.draw_polyline(pts, BRUN, trait_l, true)


static func forme(c: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	c.draw_colored_polygon(pts, col)
	pts.append(pts[0])
	c.draw_polyline(pts, BRUN, 2.5, true)


static func membre(c: CanvasItem, a: Vector2, b: Vector2, col: Color) -> void:
	c.draw_line(a, b, BRUN, 11.0, true)
	c.draw_circle(b, 5.5, BRUN)
	c.draw_line(a, b, col, 6.0, true)
	c.draw_circle(b, 3.0, col)


## Dessine un personnage animé. « pos » est le centre du corps ; les pieds sont 25 px plus bas (× e).
## « etirement » (facultatif) écrase ou étire le personnage depuis ses pieds (sauts, atterrissages).
static func perso(c: CanvasItem, pos: Vector2, nom: String, marche := false, face := 1.0, e := 1.0,
		etirement := Vector2.ONE) -> void:
	var feuille: Texture2D = FEUILLES.get(nom, FEUILLES["Jean"])
	var t := Time.get_ticks_msec() / 1000.0 + float(nom.length()) * 0.37
	var image := 0
	if marche:
		image = 4 + int(t * 11.0) % 8
	else:
		# Respiration lente, clignement bref de temps en temps.
		image = 3 if fmod(t, 3.4) < 0.13 else int(t * 1.6) % 3
	var pieds := pos + Vector2(0, 25.0 * e)
	# Ombre douce au sol.
	c.draw_set_transform(pieds + Vector2(-2.0 * e, 0), 0.0, Vector2(e, e * 0.32))
	c.draw_circle(Vector2.ZERO, 17.0, Color(0.02, 0.03, 0.06, 0.38))
	c.draw_circle(Vector2.ZERO, 11.0, Color(0.02, 0.03, 0.06, 0.25))
	c.draw_set_transform(pieds, 0.0, Vector2(face * e * etirement.x, e * etirement.y))
	c.draw_texture_rect_region(feuille, Rect2(-PIEDS, IMAGE), Rect2(Vector2(image * IMAGE.x, 0), IMAGE))
	c.draw_set_transform(Vector2.ZERO)


## Panneau texturé (9-patch) pour l'interface.
static func panneau(texture: Texture2D, marge := 22.0, contenu := 14.0, teinte := Color.WHITE) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = texture
	s.set_texture_margin_all(marge)
	s.set_content_margin_all(contenu)
	s.modulate_color = teinte
	return s


## Style de boîte : papier clair, ou panneau bleu nuit quand le fond demandé est sombre.
static func boite(fond: Color, bord := BRUN, rayon := 16) -> StyleBox:
	if fond.a < 0.01:
		var s := StyleBoxFlat.new()
		s.draw_center = false
		s.border_color = bord
		s.set_border_width_all(3)
		s.set_corner_radius_all(rayon)
		s.set_content_margin_all(14)
		return s
	if fond.get_luminance() < 0.4:
		return panneau(UI_NUIT, 20.0, 12.0)
	return panneau(UI_PAPIER, 24.0, 14.0)


static func theme() -> void:
	var police := POLICE.duplicate() as FontFile
	# Flèches et cœurs absents des polices : repli sur la police intégrée de Godot.
	var integree := ThemeDB.fallback_font
	police.fallbacks = [integree]
	for f in [POLICE_GRASSE, POLICE_CHIFFRES, POLICE_TITRE]:
		(f as FontFile).fallbacks = [integree]
	ThemeDB.fallback_font = police
	var th := ThemeDB.get_default_theme()
	th.default_font = police
	th.set_stylebox("normal", "Button", panneau(UI_BOUTON, 16.0, 12.0))
	th.set_stylebox("hover", "Button", panneau(UI_BOUTON_SURVOL, 16.0, 12.0))
	th.set_stylebox("pressed", "Button", panneau(UI_BOUTON_APPUI, 16.0, 12.0))
	th.set_stylebox("disabled", "Button", panneau(UI_BOUTON, 16.0, 12.0, Color(0.6, 0.6, 0.6, 0.8)))
	var f := StyleBoxFlat.new()
	f.draw_center = false
	f.border_color = OR
	f.set_border_width_all(4)
	f.set_corner_radius_all(16)
	f.set_expand_margin_all(3)
	th.set_stylebox("focus", "Button", f)
	th.set_font("font", "Button", POLICE_GRASSE)
	for n in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		th.set_color(n, "Button", BRUN)
	th.set_color("font_disabled_color", "Button", Color(BRUN, 0.6))
	th.set_color("font_color", "Label", CREME)
	th.set_color("font_outline_color", "Label", Color(0.05, 0.04, 0.03, 0.85))
	th.set_constant("outline_size", "Label", 0)
