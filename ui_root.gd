extends Node2D

@onready var mapTextureRect: TextureRect = %MapTextureRect
@onready var uiContainer: Control = %UIMarginContainer
@onready var mapScaleBar: MapScaleBar = %ScaleBar
@onready var camera: ZoomScrollCamera = $Camera2D


var map_x: int
var map_y: int

var mapSizeMiles:int = 500


func _ready() -> void:
	map_x = int(mapTextureRect.size.x)
	map_y = int(mapTextureRect.size.y)
	camera.scale_changed.connect(rescale)
	rescale(camera.zoom_level)
	
func rescale(newScale: float):
	mapScaleBar.setScale(map_x,mapSizeMiles, newScale)
	#set inverse scale for all icons
	#$MapTextureRect/TextureButton.scale = Vector2(1/newScale, 1/newScale)
