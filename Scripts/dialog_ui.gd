extends CanvasLayer

@export var lines: Array[String] = [
	"Hello!",
	"This is a very simple VN dialog.",
    "Press E to continue."
]

var index := -1

@onready var text_label = $TextLabel
@onready var portrait = $Portrait
@onready var window = $Window

func _process(delta):
	if Input.is_action_just_pressed("interact"):
		next_line()

func start_dialogue():
	index = 0
	text_label.text = lines[index]
	self.show()

func next_line():
	if index == -1:
		return

	index += 1

	if index >= lines.size():
		self.hide()
		index = -1
		return

	text_label.text = lines[index]
