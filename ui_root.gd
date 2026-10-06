extends Node2D

@onready var mapTextureRect: TextureRect = %MapTextureRect
@onready var uiContainer: Control = %UIMarginContainer
@onready var mapScaleBar: MapScaleBar = %ScaleBar
@onready var camera: ZoomScrollCamera = $Camera2D


var mapIconScene: PackedScene = preload("res://map_icon.tscn")
var markers: Array[MapIcon] = []


func _ready() -> void:
	load_data()
	camera.scale_changed.connect(rescale)
	rescale(camera.zoom_level)
	
func rescale(newScale: float):
	mapScaleBar.setScale(newScale)
	#set inverse scale for all icons
	for icon: MapIcon in markers:
		icon.scale = Vector2(1/newScale, 1/newScale)

func load_data():
	var data_dict: Dictionary = {}
	var data_file: FileAccess = FileAccess.open("res://data/map_data.json", FileAccess.READ)
	if data_file:
		var raw_data = data_file.get_as_text()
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
	
func save_data():
	pass
