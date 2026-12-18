class_name Joueur
extends CharacterBody2D

const Art = preload("res://scripts/art.gd")
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
## Remplacez le dessin (_draw) par un AnimatedSprite2D pour habiller le personnage.

@export var vitesse := 240.0
@export var couleur := Color("5CB85C")


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)


func _physics_process(_delta: float) -> void:
	if Dialogue.actif or Transition.occupe:
		velocity = Vector2.ZERO
	else:
		velocity = Input.get_vector("gauche", "droite", "haut", "bas") * vitesse
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe:
		return
	if event.is_action_pressed("interagir"):
		# La cible la plus proche l'emporte (ex. une porte à côté d'un personnage).
		var choisie: Area2D = null
		var zone: Area2D = $ZoneInteraction
		for cible in zone.get_overlapping_areas():
			if cible.has_method("interagir") and (choisie == null
					or global_position.distance_squared_to(cible.global_position)
					< global_position.distance_squared_to(choisie.global_position)):
				choisie = cible
		if choisie != null:
			get_viewport().set_input_as_handled()
			choisie.interagir()


func _on_zone_area_entered(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(true)


func _on_zone_area_exited(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(false)


var _face := 1.0


func _process(_delta: float) -> void:
	if absf(velocity.x) > 1.0:
		_face = signf(velocity.x)
	if velocity.length() > 1.0 and not Dialogue.actif and not Transition.occupe:
		AudioManager.pas()
	queue_redraw()


func _draw() -> void:
	Art.perso(self, Vector2.ZERO, "Corentin", velocity.length() > 1.0, _face)
