class_name ZoomScrollCamera extends Camera2D

@export var min_zoom := 0.25
@export var max_zoom := 4
@export var zoom_factor := 0.1
@export var zoom_duration := 0.2
var zoom_level: float = 1
var position_before_drag
var position_before_drag2

signal scale_changed(scale:float)

@onready var ui: Control = %UIMarginContainer
@onready var scaleBar: MapScaleBar = %ScaleBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	call_deferred("_update_ui_size")
	get_tree().root.size_changed.connect(_update_ui_size)
	#ui.size = DisplayServer.window_get_size(0)
	pass # Replace with function body.

func _update_ui_size():
	ui.size = get_viewport().get_visible_rect().size

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _unhandled_input(event):
	if event.is_action_pressed("zoom_in"):
		set_zoom_level(zoom_level + zoom_factor)
	elif event.is_action_pressed("zoom_out"):
		set_zoom_level(zoom_level - zoom_factor)
	elif event.is_action_pressed("camera_drag"):
		position_before_drag = event.global_position
		position_before_drag2 = self.global_position
	elif event.is_action_released("camera_drag"):
		position_before_drag = null
	elif event is InputEventPanGesture:
		self.global_position += event.delta * 20
	elif event is InputEventScreenDrag:
		self.global_position -= event.relative
	elif event is InputEventMagnifyGesture:
		if event.factor > 1:
			set_zoom_level(zoom_level + (zoom_factor * 0.5))
		elif event.factor < 1:
			set_zoom_level(zoom_level - (zoom_factor * 0.5))
	
	if position_before_drag and event is InputEventMouseMotion:
		self.global_position = position_before_drag2 + (position_before_drag - event.global_position) * (1/zoom_level)
		
func set_zoom_level(level: float, mouse_world_position = self.get_global_mouse_position()):
	var old_zoom_level = zoom_level
	zoom_level = clampf(level, min_zoom, max_zoom)
	var direction = (mouse_world_position - self.global_position)
	var new_position = self.global_position + direction - ((direction) / (zoom_level/old_zoom_level))
	
	self.zoom = Vector2(zoom_level, zoom_level)
	print(self.zoom)
	self.ui.scale = Vector2(1/zoom_level, 1/zoom_level)
	self.global_position = new_position
	scale_changed.emit(zoom_level)
	
	
func center_on_mouse_pos(loc: Vector2):
	print("in location:", loc)
	var tween = get_tree().create_tween()
	var center_dest = Vector2(loc.x - (0.5*ui.size.x) - ui.position.x, loc.y - (0.5*ui.size.y))/zoom + position
	tween.tween_property(self, "global_position", center_dest, zoom_duration)
