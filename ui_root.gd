extends Node2D

@onready var mapTextureRect: TextureRect = %MapTextureRect
@onready var uiContainer: Control = %UIMarginContainer
@onready var mapScaleBar: MapScaleBar = %ScaleBar
@onready var camera: ZoomScrollCamera = $Camera2D


var mapIconScene: PackedScene = preload("res://map_icon.tscn")
var markers: Array[MapIcon] = []

enum CLICK_MODE {NONE, MOVE_ICON, NEW_ICON}
var currentClickMode: CLICK_MODE
var moveModeIcon: MapIcon


func _ready() -> void:
	load_data()
	camera.scale_changed.connect(rescale)
	rescale(camera.zoom_level)
	currentClickMode = CLICK_MODE.NONE
	
func rescale(newScale: float):
	mapScaleBar.setScale(newScale)
	for icon: MapIcon in markers:
		icon.scale = Vector2(1/newScale, 1/newScale)
		icon.zoom_changed(newScale)

func load_data():
	_clearMap()
	var data_dict: Dictionary = {}
	var data_file: FileAccess = FileAccess.open("res://data/map_data.json", FileAccess.READ)
	if data_file:
		var raw_data = data_file.get_as_text()
		data_file.close()
		var parsed = JSON.parse_string(raw_data)
		if parsed:
			data_dict = parsed
		else:
			print("Failed to parse map data!  Was file empty?")
	print(data_dict)
	var data_marker_entries: Array = data_dict.get("MARKERS",[])
	for marker_entry: Dictionary in data_marker_entries:
		print(marker_entry)
		var marker: MapIcon = mapIconScene.instantiate()
		marker.from_dict(marker_entry)
		mapTextureRect.add_child(marker)
		markers.append(marker)
	
func save_data():
	var data_dict: Dictionary = {}
	var data_marker_entries: Array = []
	for m: MapIcon in markers:
		var thisMarkerData: Dictionary = m.to_dict()
		data_marker_entries.append(thisMarkerData)
	data_dict["MARKERS"] = data_marker_entries
	
	var data_file: FileAccess = FileAccess.open("res://data/map_data.json", FileAccess.WRITE)
	var serialized = JSON.stringify(data_dict,"  ",true)
	data_file.store_string(serialized)
	data_file.close()
	
func _clearMap():
	for icon: MapIcon in markers:
		icon.queue_free()
	markers = []


func _on_save_button_pressed() -> void:
	save_data()


func _on_load_button_pressed() -> void:
	#TODO: verify load is wanted (will discard unsaved!)
	load_data()


func _on_edit_mode_toggle_button_toggled(toggled_on: bool) -> void:
	MapConfig.editMode = toggled_on
	
func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				print("Left button was clicked at ", event.position)
				var mapOffset =  (event.position / camera.zoom_level) + camera.position
				print("coords on map: ", mapOffset)
