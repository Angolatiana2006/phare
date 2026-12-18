extends CanvasLayer
## Ambiance nocturne persistante : léger voile bleu nuit et vignettage.
## Les décors peints contiennent déjà leur ciel (lune, étoiles) : le ciel dessiné par
## ciel_nocturne.gd n'est plus superposé, il faisait doublon et apparaissait sur les vues de dessus.
## Placé sous les HUD et les fenêtres de dialogue pour garder les textes lisibles.

var ciel: Node2D
var voile: ColorRect
var temps := 0.0

func _ready() -> void:
	layer = 5
	voile = ColorRect.new()
	voile.name = "VoileBleuNuit"
	voile.color = Color(0.015, 0.035, 0.10, 0.10)
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(voile)

	var bords := TextureRect.new()
	bords.name = "Vignettage"
	bords.texture = load("res://assets/images/effects/vignette.png")
	bords.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bords.stretch_mode = TextureRect.STRETCH_SCALE
	bords.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bords.modulate.a = 0.55
	add_child(bords)

func _process(delta: float) -> void:
	temps += delta
	if is_instance_valid(ciel):
		ciel.temps = temps
		ciel.queue_redraw()
