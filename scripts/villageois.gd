extends Pnj
## Habitant qui fait lentement des allers-retours. Il ne bloque pas le joueur
## et s'arrête quand on est près de lui.

@export var trajet := Vector2(120, 0)
@export var allure := 35.0

var _origine := Vector2.ZERO
var _distance := 0.0


func _ready() -> void:
	_origine = position


func _process(delta: float) -> void:
	queue_redraw()
	_marche = not (proche or Dialogue.actif or trajet == Vector2.ZERO)
	if not _marche:
		return
	var avant := position.x
	_distance += delta * allure
	position = _origine + trajet.normalized() * pingpong(_distance, trajet.length())
	if absf(position.x - avant) > 0.01:
		_face = signf(position.x - avant)
