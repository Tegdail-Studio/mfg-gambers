extends CanvasLayer


signal round_finished(result: Result)

enum Result { WIN, LOSE, PUSH }

const CARD_SHEET: Texture2D = preload("res://entities/gambling/ss_cards.png")
const SHEET_CARD_SIZE := Vector2(64, 96)
const CARD_DISPLAY_SIZE := Vector2(128, 192)
const DEAL_DELAY: float = 0.35
const DEALER_STANDS_ON: int = 17

var _deck: Array[int] = []
var _player_cards: Array[int] = []
var _dealer_cards: Array[int] = []
var _hole_card_hidden: bool = true
var _busy: bool = false

@onready var _dealer_hand: HBoxContainer = %DealerHand
@onready var _player_hand: HBoxContainer = %PlayerHand
@onready var _dealer_label: Label = %DealerLabel
@onready var _player_label: Label = %PlayerLabel
@onready var _result_label: Label = %ResultLabel
@onready var _deal_button: Button = %DealButton
@onready var _hit_button: Button = %HitButton
@onready var _stand_button: Button = %StandButton
@onready var _leave_button: Button = %LeaveButton


func _ready() -> void:
	hide()
	_deal_button.pressed.connect(_deal)
	_hit_button.pressed.connect(_hit)
	_stand_button.pressed.connect(_stand)
	_leave_button.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("gamble") and not visible:
		open()
		get_viewport().set_input_as_handled()


func open() -> void:
	_clear_table()
	var town: Town = TownManager.current_town
	if not town:
		_result_label.text = "No tables out here. Stop at a town to gamble."
	elif town.gambled_today():
		_result_label.text = (
				"You've already played in %s today. Come back tomorrow or try the next town."
				% town.display_name
		)
	else:
		_result_label.text = (
				"One hand per town each day. Win, and win a powerup. Lose, and lose one."
		)
	_set_buttons(_can_deal(), false, false, true)
	show()
	get_tree().paused = true


func close() -> void:
	if _busy:
		return
	hide()
	get_tree().paused = false


func _deal() -> void:
	if not _can_deal():
		return
	TownManager.current_town.gambled_day = DayManager.day
	_busy = true
	_clear_table()
	_result_label.text = ""
	_set_buttons(false, false, false, false)
	_build_deck()

	_hole_card_hidden = true
	await _draw_to(_player_cards)
	await _draw_to(_dealer_cards)
	await _draw_to(_player_cards)
	await _draw_to(_dealer_cards)

	var player_natural := _is_blackjack(_player_cards)
	var dealer_natural := _is_blackjack(_dealer_cards)
	if player_natural or dealer_natural:
		_reveal_hole_card()
		if player_natural and dealer_natural:
			_finish_tie("Both blackjack.")
		elif player_natural:
			_finish(Result.WIN, "Blackjack! You win.")
		else:
			_finish(Result.LOSE, "Dealer has blackjack. You lose.")
		return

	_busy = false
	_set_buttons(false, true, true, false)


func _hit() -> void:
	_busy = true
	_set_buttons(false, false, false, false)
	await _draw_to(_player_cards)
	var total := _hand_value(_player_cards)
	if total > 21:
		_reveal_hole_card()
		_finish(Result.LOSE, "Bust! You lose.")
	elif total == 21:
		_stand()
	else:
		_busy = false
		_set_buttons(false, true, true, false)


func _stand() -> void:
	_busy = true
	_set_buttons(false, false, false, false)
	_reveal_hole_card()
	await get_tree().create_timer(DEAL_DELAY).timeout

	while _hand_value(_dealer_cards) < DEALER_STANDS_ON:
		await _draw_to(_dealer_cards)

	var player_total := _hand_value(_player_cards)
	var dealer_total := _hand_value(_dealer_cards)
	if dealer_total > 21:
		_finish(Result.WIN, "Dealer busts! You win.")
	elif player_total > dealer_total:
		_finish(Result.WIN, "%d beats %d. You win." % [player_total, dealer_total])
	elif player_total < dealer_total:
		_finish(Result.LOSE, "%d beats %d. You lose." % [dealer_total, player_total])
	else:
		_finish_tie("Both %d." % player_total)


func _finish(result: Result, message: String) -> void:
	_result_label.text = message + _apply_stakes(result)
	_update_labels()
	_busy = false
	_set_buttons(false, false, false, true)
	round_finished.emit(result)


func _finish_tie(message: String) -> void:
	var wins_ties: bool = PowerupManager.has_effect(&"wins_ties")
	var loses_ties: bool = PowerupManager.has_effect(&"loses_ties")
	if wins_ties and not loses_ties:
		_finish(Result.WIN, message + " Loaded dice! You win.")
	elif loses_ties and not wins_ties:
		_finish(Result.LOSE, message + " Black cat! Dealer wins.")
	else:
		_finish(Result.PUSH, message + " Push.")


func _can_deal() -> bool:
	var town: Town = TownManager.current_town
	return town != null and not town.gambled_today()


func _apply_stakes(result: Result) -> String:
	match result:
		Result.WIN:
			return "\nGained %s." % PowerupManager.grant_powerup().display_name
		Result.LOSE:
			if PowerupManager.powerups.is_empty():
				return "\nNo powerups to lose. Cursed with %s." % PowerupManager.grant_debuff().display_name
			return "\nLost %s." % PowerupManager.lose_random_powerup().display_name
	return ""


func _build_deck() -> void:
	_deck.clear()
	for card in 52:
		_deck.append(card)
	_deck.shuffle()


func _draw_to(hand: Array[int]) -> void:
	var card: int = _deck.pop_back()
	hand.append(card)
	var is_dealer := is_same(hand, _dealer_cards)
	var is_hole_card := is_dealer and hand.size() == 2 and _hole_card_hidden
	var container := _dealer_hand if is_dealer else _player_hand
	container.add_child(_make_card_view(card, not is_hole_card))
	_update_labels()
	await get_tree().create_timer(DEAL_DELAY).timeout


func _reveal_hole_card() -> void:
	if not _hole_card_hidden:
		return
	_hole_card_hidden = false
	var back := _dealer_hand.get_child(1)
	var face := _make_card_view(_dealer_cards[1], true)
	_dealer_hand.add_child(face)
	_dealer_hand.move_child(face, 1)
	back.queue_free()
	_update_labels()


func _update_labels() -> void:
	_player_label.text = "You: %d" % _hand_value(_player_cards) if not _player_cards.is_empty() else "You"
	if _dealer_cards.is_empty():
		_dealer_label.text = "Dealer"
	elif _hole_card_hidden:
		_dealer_label.text = "Dealer: %d + ?" % _hand_value(_dealer_cards.slice(0, 1))
	else:
		_dealer_label.text = "Dealer: %d" % _hand_value(_dealer_cards)


func _clear_table() -> void:
	_player_cards.clear()
	_dealer_cards.clear()
	for child in _dealer_hand.get_children() + _player_hand.get_children():
		child.queue_free()
	_update_labels()


func _set_buttons(deal: bool, hit: bool, stand: bool, leave: bool) -> void:
	_deal_button.disabled = not deal
	_hit_button.disabled = not hit
	_stand_button.disabled = not stand
	_leave_button.disabled = not leave


func _make_card_view(card: int, face_up: bool) -> Control:
	var view: Control
	if face_up:
		var atlas := AtlasTexture.new()
		atlas.atlas = CARD_SHEET
		atlas.region = Rect2(Vector2(_rank(card), _suit(card)) * SHEET_CARD_SIZE, SHEET_CARD_SIZE)
		var rect := TextureRect.new()
		rect.texture = atlas
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_SCALE
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		view = rect
	else:
		var back := Panel.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color("8b1e2d")
		style.border_color = Color.WHITE
		style.set_border_width_all(6)
		style.set_corner_radius_all(8)
		back.add_theme_stylebox_override(&"panel", style)
		view = back
	view.custom_minimum_size = CARD_DISPLAY_SIZE
	view.modulate.a = 0.0
	view.create_tween().tween_property(view, ^"modulate:a", 1.0, 0.15)
	return view


func _rank(card: int) -> int:
	return card % 13


@warning_ignore("integer_division")
func _suit(card: int) -> int:
	return card / 13


func _hand_value(cards: Array[int]) -> int:
	var total := 0
	var aces := 0
	for card in cards:
		var rank := _rank(card)
		if rank == 0:
			aces += 1
			total += 11
		else:
			total += mini(rank + 1, 10)
	while total > 21 and aces > 0:
		total -= 10
		aces -= 1
	return total


func _is_blackjack(cards: Array[int]) -> bool:
	return cards.size() == 2 and _hand_value(cards) == 21
