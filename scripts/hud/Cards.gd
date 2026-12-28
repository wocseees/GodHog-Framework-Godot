extends CanvasLayer

var ItemCardsContainer = null
var ActiveCards: Array = []

func _ready() -> void:
	add_to_group("ItemCardUI")
	ItemCardsContainer = get_node_or_null("Control/MarginContainer/ItemCards")
	if ItemCardsContainer:
		ItemCardsContainer.visible = false
	process_mode = PROCESS_MODE_ALWAYS

func Cardpositions() -> Array:
	var Vp := get_viewport().get_visible_rect().size
	var ScaleFactor: float = scale.x if scale.x > 0.0 else 1.0
	var BaseX := (Vp.x * 0.48) / ScaleFactor
	var BaseY := (Vp.y * 0.79) / ScaleFactor
	var CardOffset := (Vp.x * 0.08) / ScaleFactor
	return [BaseX, BaseY, CardOffset]

func Updatecard(Card) -> void:
	if not is_instance_valid(Card):
		return
	var Positions = Cardpositions()
	Card.position = Vector2(Positions[0], Positions[1])

func Shiftallcards() -> void:
	var Positions = Cardpositions()
	var BaseX: float = Positions[0]
	var BaseY: float = Positions[1]
	var CardOffset: float = Positions[2]
	var ValidCards: Array = []
	for Card in ActiveCards:
		if is_instance_valid(Card):
			ValidCards.append(Card)
	ActiveCards = ValidCards
	for I in range(ActiveCards.size()):
		var Card = ActiveCards[I]
		var TargetPos = Vector2(BaseX - (CardOffset * (I + 1)), BaseY)
		var LocalTween = create_tween()
		LocalTween.tween_property(Card, "position", TargetPos, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func Smoothtweencard(Obj, TargetScale) -> void:
	if not is_instance_valid(Obj):
		return
	var LocalTween = create_tween()
	LocalTween.tween_property(Obj, "scale", TargetScale, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func Showcard(Value) -> void:
	if not is_instance_valid(ItemCardsContainer) or not is_inside_tree():
		return
	Shiftallcards()
	var Clone = ItemCardsContainer.duplicate()
	add_child(Clone)
	ActiveCards.insert(0, Clone)
	Clone.visible = true
	Clone.frame = Value
	Clone.position = Vector2(0, 0)
	Updatecard(Clone)
	var Vp := get_viewport().get_visible_rect().size
	var ScaleFactor: float = scale.x if scale.x > 0.0 else 1.0
	Clone.scale = Vector2(1, 1) * 0.00001
	var TargetScale := Vector2(Vp.y * 0.001 / ScaleFactor, Vp.y * 0.001 / ScaleFactor) * 2.0
	Smoothtweencard(Clone, TargetScale)
	await get_tree().create_timer(1.8).timeout
	if not is_inside_tree() or not is_instance_valid(Clone):
		ActiveCards.erase(Clone)
		return
	Smoothtweencard(Clone, Vector2(Vp.y * 0.00005 / ScaleFactor, Vp.y * 0.00005 / ScaleFactor))
	await get_tree().create_timer(0.2).timeout
	ActiveCards.erase(Clone)
	if is_inside_tree():
		Shiftallcards()
	if is_instance_valid(Clone):
		Clone.queue_free()
