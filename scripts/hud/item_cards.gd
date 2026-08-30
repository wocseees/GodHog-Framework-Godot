extends CanvasLayer

var item_cards_container = null
var active_cards: Array = []

# ready
func _ready() -> void:
	add_to_group("ItemCardUI")
	item_cards_container = get_node_or_null("Control/MarginContainer/ItemCards")
	if item_cards_container:
		item_cards_container.visible = false
	process_mode = PROCESS_MODE_ALWAYS

# get card positions
func get_card_positions() -> Array:
	var vp := get_viewport().get_visible_rect().size
	var scale_factor: float = scale.x if scale.x > 0.0 else 1.0
	var base_x := (vp.x * 0.48) / scale_factor
	var base_y := (vp.y * 0.79) / scale_factor
	var card_offset := (vp.x * 0.08) / scale_factor
	return [base_x, base_y, card_offset]
	
# update card position
func update_card(card) -> void:
	var positions = get_card_positions()
	card.position = Vector2(positions[0], positions[1])

# shift all cards
func shift_all_cards() -> void:
	var positions = get_card_positions()
	var base_x: float = positions[0]
	var base_y: float = positions[1]
	var card_offset: float = positions[2]
	for i in range(active_cards.size()):
		var card = active_cards[i]
		var target_pos = Vector2(base_x - (card_offset * (i + 1)), base_y)
		var tween = create_tween()
		tween.tween_property(card, "position", target_pos, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

# smooth tween card
func smooth_tween_card(obj, target_scale) -> void:
	var tween = create_tween()
	tween.tween_property(obj, "scale", target_scale, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

# display card
func display_card(value) -> void:
	if not item_cards_container:
		return
	shift_all_cards()
	var clone = item_cards_container.duplicate()
	add_child(clone)
	active_cards.insert(0, clone)
	clone.visible = true
	clone.frame = value
	clone.position = Vector2(0, 0)
	update_card(clone)
	var vp := get_viewport().get_visible_rect().size
	var scale_factor: float = scale.x if scale.x > 0.0 else 1.0
	clone.scale = Vector2(vp.y * 0.001 / scale_factor, vp.y * 0.001 / scale_factor)
	var target_scale := Vector2(vp.y * 0.001 / scale_factor, vp.y * 0.001 / scale_factor) * 2.0
	var start_scale := Vector2(1, 1) * 0.00001
	clone.scale = start_scale
	smooth_tween_card(clone, target_scale)
	await get_tree().create_timer(1.8).timeout
	smooth_tween_card(clone, Vector2(vp.y * 0.00005 / scale_factor, vp.y * 0.00005 / scale_factor))
	await get_tree().create_timer(0.2).timeout
	active_cards.erase(clone)
	shift_all_cards()
	clone.queue_free()
