extends Node2D

@onready var mapTextureRect: TextureRect = %MapTextureRect
@onready var uiContainer: Control = %UIMarginContainer
@onready var mapScaleBar: MapScaleBar = %ScaleBar
@onready var camera: ZoomScrollCamera = $Camera2D


#TODO read from image
const map_x = 2048
const map_y = 2048

var mapSizeMiles = 500


func _ready() -> void:
	camera.scale_changed.connect(rescale)
	
func rescale(newScale: float):
	mapScaleBar.setScale(map_x,mapSizeMiles, newScale)
