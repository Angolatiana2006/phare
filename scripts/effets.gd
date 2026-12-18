extends CanvasLayer
## « Game feel » (autoload « Effets ») : secousses d'écran, flashs, particules, textes flottants,
## arrêt sur image et rebonds. Purement visuel : rien ici ne modifie l'état du jeu.
##
##   Effets.secousse(0.6)                         # 0..1, s'additionne (modèle « trauma »)
##   Effets.flash(Color.WHITE, 0.25)
##   Effets.douleur(0.7)                          # vignette rouge
##   Effets.particules("etincelles", position)
##   Effets.texte_flottant(position, "+1", Color.GOLD)
##   Effets.ralenti(0.08)                         # arrêt sur image bref
##   Effets.rebond(controle)

const Art = preload("res://scripts/art.gd")
const DOUCE = preload("res://assets/images/effects/particule_douce.png")
const DURE = preload("res://assets/images/effects/particule_dure.png")
const CONFETTI = preload("res://assets/images/effects/confetti.png")
const ECLAT = preload("res://assets/images/effects/eclat.png")
const SCINTILLEMENT = preload("res://assets/images/effects/scintillement.png")
const VIGNETTE = preload("res://assets/images/effects/vignette.png")

const DECALAGE_MAX := 26.0
const ROTATION_MAX := 0.025

var _trauma := 0.0
var _temps := 0.0
var _bruit := FastNoiseLite.new()
var _flash: ColorRect
var _douleur: TextureRect
var _dessus: CanvasLayer


func _ready() -> void:
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bruit.frequency = 2.2
	_flash = ColorRect.new()
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color(1, 1, 1, 0)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_flash)
	_douleur = TextureRect.new()
	_douleur.texture = VIGNETTE
	_douleur.stretch_mode = TextureRect.STRETCH_SCALE
	_douleur.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_douleur.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_douleur.modulate = Color(1.0, 0.05, 0.02, 0.0)
	add_child(_douleur)
	# Couche au-dessus des écrans de résultat (confettis de victoire).
	_dessus = CanvasLayer.new()
	_dessus.layer = 40
	add_child(_dessus)
	GameState.objet_ajoute.connect(_objet_obtenu)
	GameState.drapeau_pose.connect(func(nom: String):
		if nom == "phare_allume":
			particules("etincelles", Vector2(880, 95), 60)
			particules("scintillements", Vector2(880, 95), 20)
			secousse(0.35))


func _process(delta: float) -> void:
	var dt := delta / maxf(Engine.time_scale, 0.001)
	_temps += dt
	var vp := get_viewport()
	if _trauma > 0.0:
		_trauma = maxf(0.0, _trauma - dt * 1.5)
		var k := _trauma * _trauma
		var decal := Vector2(_bruit.get_noise_2d(_temps * 60.0, 0.0), _bruit.get_noise_2d(0.0, _temps * 60.0)) * DECALAGE_MAX * k * 1.6
		var angle := _bruit.get_noise_2d(_temps * 45.0, 99.0) * ROTATION_MAX * k
		var centre := Vector2(640, 360)
		vp.canvas_transform = Transform2D(0.0, centre + decal) * Transform2D(angle, Vector2.ZERO) * Transform2D(0.0, -centre)
	elif vp.canvas_transform != Transform2D.IDENTITY:
		vp.canvas_transform = Transform2D.IDENTITY


func secousse(force := 0.5) -> void:
	_trauma = clampf(_trauma + force, 0.0, 1.0)


func flash(couleur := Color.WHITE, duree := 0.25, intensite := 0.6) -> void:
	_flash.color = Color(couleur, intensite)
	var t := create_tween()
	t.tween_property(_flash, "color:a", 0.0, duree).set_ease(Tween.EASE_OUT)


func douleur(force := 0.6) -> void:
	_douleur.modulate.a = clampf(force, 0.0, 1.0)
	var t := create_tween()
	t.tween_property(_douleur, "modulate:a", 0.0, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


## Arrêt sur image : l'action se fige un court instant pour donner du poids à l'impact.
func ralenti(duree := 0.08, echelle := 0.05) -> void:
	Engine.time_scale = echelle
	await get_tree().create_timer(duree, true, false, true).timeout
	Engine.time_scale = 1.0


func rebond(noeud: CanvasItem, ampleur := 0.18, duree := 0.35) -> void:
	if not is_instance_valid(noeud):
		return
	if noeud is Control:
		(noeud as Control).pivot_offset = (noeud as Control).size / 2.0
	var t := noeud.create_tween()
	t.tween_property(noeud, "scale", Vector2.ONE * (1.0 + ampleur), duree * 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(noeud, "scale", Vector2.ONE, duree * 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func texte_flottant(pos: Vector2, texte: String, couleur := Color("FFE08A"), taille := 34) -> void:
	var l := Label.new()
	l.text = texte
	l.add_theme_font_override("font", Art.POLICE_CHIFFRES)
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02, 0.9))
	l.add_theme_constant_override("outline_size", 8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(300, 60)
	l.position = pos - Vector2(150, 40)
	l.pivot_offset = Vector2(150, 30)
	l.scale = Vector2(0.3, 0.3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	var t := l.create_tween().set_parallel(true)
	t.tween_property(l, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "position:y", l.position.y - 70.0, 0.9).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.55)
	t.chain().tween_callback(l.queue_free)


## Types : etincelles, scintillements, confettis, debris, verre, poussiere, bois, feuilles.
func particules(type: String, pos: Vector2, quantite := -1, au_dessus := false) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 0.95
	p.emitting = false
	var grad := Gradient.new()
	match type:
		"etincelles":
			_regler(p, DOUCE, 26, 0.75, Vector2.UP, 180.0, 140.0, 360.0, Vector2(0, 380), 0.12, 0.4)
			grad.colors = PackedColorArray([Color(1, 0.95, 0.7, 1), Color(1, 0.7, 0.2, 0.9), Color(1, 0.4, 0.1, 0)])
		"scintillements":
			_regler(p, SCINTILLEMENT, 9, 1.0, Vector2.UP, 180.0, 30.0, 110.0, Vector2(0, -20), 0.25, 0.6)
			p.angular_velocity_min = -180.0
			p.angular_velocity_max = 180.0
			grad.colors = PackedColorArray([Color(1, 1, 0.9, 1), Color(1, 0.85, 0.4, 0.8), Color(1, 0.8, 0.3, 0)])
		"confettis":
			_regler(p, CONFETTI, 110, 2.6, Vector2.UP, 75.0, 420.0, 900.0, Vector2(0, 620), 0.5, 1.0)
			p.explosiveness = 0.85
			p.angular_velocity_min = -540.0
			p.angular_velocity_max = 540.0
			p.damping_min = 40.0
			p.damping_max = 120.0
			var couleurs := Gradient.new()
			couleurs.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
			couleurs.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8])
			couleurs.colors = PackedColorArray([Color("F4B942"), Color("E8E1D2"), Color("4F8AC9"), Color("C0392B"), Color("5CB85C")])
			p.color_initial_ramp = couleurs
			grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
			grad.offsets = PackedFloat32Array([0.0, 0.8, 1.0])
		"debris":
			_regler(p, ECLAT, 20, 0.9, Vector2.UP, 75.0, 180.0, 420.0, Vector2(0, 1100), 0.35, 0.8)
			p.angular_velocity_min = -720.0
			p.angular_velocity_max = 720.0
			grad.colors = PackedColorArray([Color("9A958A"), Color("6B665E"), Color(0.3, 0.28, 0.25, 0)])
		"verre":
			_regler(p, ECLAT, 24, 0.8, Vector2.UP, 160.0, 150.0, 420.0, Vector2(0, 1000), 0.2, 0.55)
			p.angular_velocity_min = -900.0
			p.angular_velocity_max = 900.0
			grad.colors = PackedColorArray([Color(0.85, 0.92, 1, 1), Color(0.6, 0.66, 0.72, 0.9), Color(0.5, 0.55, 0.6, 0)])
		"poussiere":
			_regler(p, DOUCE, 14, 0.6, Vector2.UP, 80.0, 40.0, 140.0, Vector2(0, -30), 0.4, 0.9)
			p.scale_amount_curve = _courbe_croissante()
			grad.colors = PackedColorArray([Color(0.6, 0.52, 0.42, 0.55), Color(0.5, 0.44, 0.36, 0)])
		"bois":
			_regler(p, ECLAT, 16, 0.8, Vector2.UP, 70.0, 160.0, 380.0, Vector2(0, 1000), 0.25, 0.6)
			p.angular_velocity_min = -720.0
			p.angular_velocity_max = 720.0
			grad.colors = PackedColorArray([Color("C9A06A"), Color("8A6040"), Color(0.4, 0.28, 0.18, 0)])
		"feuilles":
			_regler(p, ECLAT, 18, 1.1, Vector2.UP, 120.0, 120.0, 300.0, Vector2(0, 500), 0.3, 0.6)
			p.angular_velocity_min = -500.0
			p.angular_velocity_max = 500.0
			grad.colors = PackedColorArray([Color("6F9A4A"), Color("8A4A2A"), Color(0.3, 0.2, 0.1, 0)])
		_:
			return
	p.color_ramp = grad
	if quantite > 0:
		p.amount = quantite
	(_dessus if au_dessus else self as Node).add_child(p)
	p.emitting = true
	get_tree().create_timer(p.lifetime + 0.4, true, false, true).timeout.connect(p.queue_free)


func _regler(p: CPUParticles2D, tex: Texture2D, n: int, vie: float, dir: Vector2, ecart: float, vmin: float,
		vmax: float, gravite: Vector2, emin: float, emax: float) -> void:
	p.texture = tex
	p.amount = n
	p.lifetime = vie
	p.direction = dir
	p.spread = ecart
	p.initial_velocity_min = vmin
	p.initial_velocity_max = vmax
	p.gravity = gravite
	p.scale_amount_min = emin
	p.scale_amount_max = emax
	p.angle_min = 0.0
	p.angle_max = 360.0


func _courbe_croissante() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0, 0.4))
	c.add_point(Vector2(1, 1.0))
	return c


## Un objet rejoint l'inventaire : pluie d'étincelles et nom de l'objet au-dessus du héros.
func _objet_obtenu(nom: String) -> void:
	var joueur := get_tree().get_first_node_in_group("joueur") as Node2D
	var pos := joueur.get_global_transform_with_canvas().origin if joueur else Vector2(640, 360)
	particules("scintillements", pos + Vector2(0, -30))
	particules("etincelles", pos + Vector2(0, -30), 18)
	texte_flottant(pos + Vector2(0, -80), "+ " + nom, Color("FFE08A"), 28)
	flash(Color(1, 0.9, 0.6), 0.3, 0.25)
