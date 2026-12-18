extends Node
## Bande-son (autoload « AudioManager ») : musique, ambiance propre à chaque lieu, bruitages et pas.
##
## API publique inchangée : jouer(nom, volume_db) et pas(). Les scripts de jeu n'ont pas changé.
## Ce script ne fait qu'écouter (scène courante, transitions, dialogues, signaux de GameState) :
## il ne modifie jamais l'état du jeu.

# Réglages rapides : mettre à false pour retrouver le silence de la version précédente.
const PAS_ACTIFS := true
const ERREURS_SONORES := true
const CLICS_INTERFACE := true

const VOLUME_MUSIQUE := -17.0
const VOLUME_AMBIANCE := -9.0
const VOLUME_PAS := -13.0

const MUSIQUE = preload("res://assets/audio/music/theme_nuit.ogg")

## Ambiance de chaque scène : [fichier, correction de volume en dB].
const AMBIANCES := {
	"tempete": [preload("res://assets/audio/ambience/tempete.ogg"), 0.0],
	"mer_nuit": [preload("res://assets/audio/ambience/mer_nuit.ogg"), 0.0],
	"riviere": [preload("res://assets/audio/ambience/riviere.ogg"), 0.0],
	"village_nuit": [preload("res://assets/audio/ambience/village_nuit.ogg"), 6.0],
	"foret_nuit": [preload("res://assets/audio/ambience/foret_nuit.ogg"), 0.0],
	"phare_vent": [preload("res://assets/audio/ambience/phare_vent.ogg"), -1.0],
	"phare_interieur": [preload("res://assets/audio/ambience/phare_interieur.ogg"), 0.0],
	"atelier": [preload("res://assets/audio/ambience/atelier.ogg"), 6.0],
}
const AMBIANCE_PAR_SCENE := {
	"res://scenes/ouverture.tscn": "tempete",
	"res://scenes/lieux/bord_de_mer.tscn": "mer_nuit",
	"res://scenes/carte.tscn": "mer_nuit",
	"res://scenes/lieux/pont.tscn": "riviere",
	"res://scenes/lieux/village.tscn": "village_nuit",
	"res://scenes/lieux/foret.tscn": "foret_nuit",
	"res://scenes/lieux/phare.tscn": "phare_vent",
	"res://scenes/lieux/fin.tscn": "mer_nuit",
	"res://scenes/minijeux/minijeu_tri_materiaux.tscn": "atelier",
	"res://scenes/minijeux/minijeu_tri_ampoules.tscn": "atelier",
	"res://scenes/minijeux/minijeu_runner.tscn": "foret_nuit",
}

## Bruitages : [fichier, volume relatif en dB].
const SONS := {
	"collect": [preload("res://assets/audio/sfx/collecte.wav"), 0.0],
	"objet": [preload("res://assets/audio/sfx/collecte.wav"), -2.0],
	"correct": [preload("res://assets/audio/sfx/correct.wav"), 0.0],
	"lamp": [preload("res://assets/audio/sfx/ampoule.wav"), 0.0],
	"jump": [preload("res://assets/audio/sfx/saut.wav"), 0.0],
	"win": [preload("res://assets/audio/sfx/victoire.wav"), 0.0],
	"success": [preload("res://assets/audio/sfx/victoire.wav"), 0.0],
	"lose": [preload("res://assets/audio/sfx/defaite.wav"), -2.0],
	"error": [preload("res://assets/audio/sfx/erreur.wav"), -4.0],
	"lumiere": [preload("res://assets/audio/sfx/lumiere.wav"), 0.0],
	"transition": [preload("res://assets/audio/sfx/transition.wav"), -4.0],
	"ui": [preload("res://assets/audio/ui/clic.wav"), -2.0],
	"page": [preload("res://assets/audio/ui/page.wav"), -6.0],
	"choc": [preload("res://assets/audio/sfx/choc.wav"), 2.0],
	"atterrissage": [preload("res://assets/audio/sfx/atterrissage.wav"), 0.0],
	"verre_casse": [preload("res://assets/audio/sfx/verre_casse.wav"), 0.0],
	"pop": [preload("res://assets/audio/sfx/pop.wav"), -2.0],
	"game_over": [preload("res://assets/audio/sfx/game_over.wav"), 1.0],
	"eclat_victoire": [preload("res://assets/audio/sfx/eclat_victoire.wav"), -1.0],
	"tic": [preload("res://assets/audio/ui/tic.wav"), -2.0],
	"chrono": [preload("res://assets/audio/ui/chrono.wav"), 0.0],
	"carte": [preload("res://assets/audio/ui/carte.wav"), 0.0],
}

## Bruit de pas réel (Kenney, CC0) : varié à chaque pas par la hauteur et le volume.
const PAS_KENNEY = preload("res://assets/audio/characters/pas_kenney.wav")
const PAS := {
	"sable": [PAS_KENNEY],
	"terre": [PAS_KENNEY],
	"herbe": [PAS_KENNEY],
	"pierre": [PAS_KENNEY],
}
## Hauteur du son de pas selon le sol (plus grave sur le sable, plus sec sur la pierre).
const HAUTEUR_PAS := {"sable": 0.82, "terre": 0.95, "herbe": 0.9, "pierre": 1.12}
const SOL_PAR_SCENE := {
	"res://scenes/lieux/bord_de_mer.tscn": "sable",
	"res://scenes/lieux/pont.tscn": "herbe",
	"res://scenes/lieux/village.tscn": "terre",
	"res://scenes/lieux/foret.tscn": "terre",
	"res://scenes/lieux/phare.tscn": "herbe",
	"res://scenes/minijeux/minijeu_runner.tscn": "terre",
}

var _musique: AudioStreamPlayer
var _ambiances: Array[AudioStreamPlayer] = []
var _ambiance_active := 0
var _nom_ambiance := ""
var _scene_vue := ""
var _dernier_son := 0.0
var _dernier_nom := ""
var _dernier_pas := 0.0
var _transition_avant := false
var _dialogue_avant := false
var _ligne_avant := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_musique = AudioStreamPlayer.new()
	var theme_musical: AudioStreamOggVorbis = MUSIQUE.duplicate()
	theme_musical.loop = true
	_musique.stream = theme_musical
	_musique.volume_db = VOLUME_MUSIQUE
	add_child(_musique)
	_musique.play()
	for i in 2:
		var lecteur := AudioStreamPlayer.new()
		lecteur.volume_db = -80.0
		add_child(lecteur)
		_ambiances.append(lecteur)
	GameState.objet_ajoute.connect(func(_nom: String): jouer("objet"))
	GameState.drapeau_pose.connect(func(nom: String):
		if nom == "phare_allume":
			jouer("lumiere", -3.0))


func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	var chemin := scene.scene_file_path if scene != null else ""
	if chemin != "":
		var voulue: String = AMBIANCE_PAR_SCENE.get(chemin, _nom_ambiance)
		if chemin == "res://scenes/lieux/phare.tscn" and scene.get("_dedans") == true:
			voulue = "phare_interieur"
		if voulue != _nom_ambiance:
			_changer_ambiance(voulue)
		_scene_vue = chemin
	# Écoute des transitions et des dialogues (aucune action sur le jeu).
	if Transition.occupe and not _transition_avant:
		jouer("transition")
	_transition_avant = Transition.occupe
	if Dialogue.actif and (not _dialogue_avant or Dialogue._index != _ligne_avant):
		if CLICS_INTERFACE:
			jouer("page")
	_dialogue_avant = Dialogue.actif
	_ligne_avant = Dialogue._index if Dialogue.actif else -1


func _changer_ambiance(nom: String) -> void:
	_nom_ambiance = nom
	if not AMBIANCES.has(nom):
		return
	var ancien := _ambiances[_ambiance_active]
	_ambiance_active = 1 - _ambiance_active
	var nouveau := _ambiances[_ambiance_active]
	var flux: AudioStreamOggVorbis = AMBIANCES[nom][0].duplicate()
	flux.loop = true
	nouveau.stream = flux
	nouveau.volume_db = -50.0
	nouveau.play()
	var fondu := create_tween().set_parallel(true)
	fondu.tween_property(nouveau, "volume_db", VOLUME_AMBIANCE + float(AMBIANCES[nom][1]), 1.4)
	fondu.tween_property(ancien, "volume_db", -60.0, 1.4)
	fondu.chain().tween_callback(ancien.stop)


func _relancer_ambiance() -> void:
	# Conservé pour compatibilité : les ambiances bouclent désormais d'elles-mêmes.
	pass


func jouer(nom: String, volume_db := -5.0) -> void:
	if not SONS.has(nom):
		return
	if nom == "error" and not ERREURS_SONORES:
		return
	if nom == "ui" and not CLICS_INTERFACE:
		return
	var maintenant := Time.get_ticks_msec() / 1000.0
	if nom == _dernier_nom and maintenant - _dernier_son < (0.03 if nom == "tic" else 0.12):
		return
	_dernier_nom = nom
	_dernier_son = maintenant
	var lecteur := AudioStreamPlayer.new()
	lecteur.stream = SONS[nom][0]
	lecteur.volume_db = volume_db + float(SONS[nom][1])
	lecteur.pitch_scale = randf_range(0.97, 1.03)
	add_child(lecteur)
	lecteur.finished.connect(lecteur.queue_free)
	lecteur.play()


## Appelé à chaque image où le personnage avance : un pas toutes les ~0,33 s, selon le sol.
func pas() -> void:
	if not PAS_ACTIFS:
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	var chemin := scene.scene_file_path
	var maintenant := Time.get_ticks_msec() / 1000.0
	var cadence := 0.2 if chemin.ends_with("minijeu_runner.tscn") else 0.33
	if maintenant - _dernier_pas < cadence:
		return
	_dernier_pas = maintenant
	var sol: String = SOL_PAR_SCENE.get(chemin, "terre")
	if chemin == "res://scenes/lieux/phare.tscn" and scene.get("_dedans") == true:
		sol = "pierre"
	var lecteur := AudioStreamPlayer.new()
	lecteur.stream = PAS[sol].pick_random()
	lecteur.volume_db = VOLUME_PAS + randf_range(-1.5, 1.0)
	lecteur.pitch_scale = float(HAUTEUR_PAS.get(sol, 1.0)) * randf_range(0.92, 1.08)
	add_child(lecteur)
	lecteur.finished.connect(lecteur.queue_free)
	lecteur.play()
