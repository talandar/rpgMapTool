extends Node2D

@onready var mapTextureRect: TextureRect = %MapTextureRect
@onready var uiContainer: Control = %UIMarginContainer
@onready var mapScaleBar: MapScaleBar = %ScaleBar
@onready var camera: ZoomScrollCamera = $Camera2D


func _ready() -> void:
	camera.scale_changed.connect(rescale)
	rescale(camera.zoom_level)
	
func rescale(newScale: float):
	mapScaleBar.setScale(newScale)
	#set inverse scale for all icons
	#$MapTextureRect/TextureButton.scale = Vector2(1/newScale, 1/newScale)
