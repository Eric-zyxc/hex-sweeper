extends Control
class_name HandUI

@export var card_scene: PackedScene = preload("res://scenes/CardView.tscn")
@export var spacing := 160.0
@export var bottom_margin := 150.0

var hand_cards: Array[CardView] = []

func _ready() -> void:
	get_viewport().size_changed.connect(layout_hand)
	# testing only:
	draw_cards(3)

func draw_cards(n: int) -> void:
	for i in range(n):
		draw_card()

func draw_card() -> void:
	var card: CardView = card_scene.instantiate()
	add_child(card)
	hand_cards.append(card)
	layout_hand()

func play_card(card: CardView) -> void:
	# remove from array + free node
	hand_cards.erase(card)
	card.queue_free()
	layout_hand()

func layout_hand() -> void:
	var r := get_viewport().get_visible_rect()
	var y := r.position.y + r.size.y - bottom_margin

	var count := hand_cards.size()
	if count == 0:
		return

	# Get card size (use the first card)
	var card_size: Vector2 = hand_cards[0].size

	# Center line in visible rect
	var center_x := r.position.x + r.size.x * 0.5

	# Position based on card centers, not top-left
	var start_center_x := center_x - spacing * (count - 1) * 0.5

	for i in range(count):
		var card_center := Vector2(start_center_x + spacing * i, y)
		var top_left := card_center - card_size * 0.5
		hand_cards[i].set_home_position(top_left)
