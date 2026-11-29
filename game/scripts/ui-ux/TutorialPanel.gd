class_name TutorialPanel
extends PanelContainer

signal page_changed(index: int)
signal finished

@export var pages: Array[TutorialPage] = []
@export var title_label: Label
@export var body_label: RichTextLabel
@export var image_rect: TextureRect
@export var prev_button: Button
@export var next_button: Button
@export var page_label: Label
@export var separator: Control

var _index: int = 0
var _image_max_x: float

func _ready() -> void:
	prev_button.pressed.connect(go_previous)
	next_button.pressed.connect(go_next)
	_image_max_x = image_rect.custom_maximum_size.x
	show_page(0)

func show_page(index: int) -> void:
	if pages.is_empty():
		return
	_index = clampi(index, 0, pages.size() - 1)
	var page := pages[_index]
	title_label.text = page.title
	body_label.text = page.body
	var has_text := not page.body.strip_edges().is_empty()
	body_label.visible = has_text
	separator.visible = has_text
	image_rect.custom_maximum_size.x = _image_max_x if has_text else -1.0
	image_rect.texture = page.image
	image_rect.visible = page.image != null
	page_label.text = "%d / %d" % [_index + 1, pages.size()]
	prev_button.disabled = _index == 0
	next_button.text = "Done" if _index == pages.size() - 1 else "->"
	page_changed.emit(_index)

func go_next() -> void:
	if _index >= pages.size() - 1:
		finished.emit()
		return
	show_page(_index + 1)

func go_previous() -> void:
	show_page(_index - 1)

func restart() -> void:
	show_page(0)
