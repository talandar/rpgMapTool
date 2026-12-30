class_name MapScaleBar extends MarginContainer

@onready var labelZero: Label = %LabelZero
@onready var labelOne: Label = %FirstLabel
@onready var labelTwo: Label = %SecondLabel
@onready var labelThree: Label = %ThirdLabel
@onready var labelFour: Label = %FourthLabel

@onready var zoomLabel: Label = %CurrentZoomLabel

var currentZoom: float = 1

const PIXELS_PER_BAR = 50

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	MapConfig.changeEditMode.connect(func(inEditMode): zoomLabel.visible = inEditMode)
	pass # Replace with function body.


func setScale(zoomFactor: float):
	currentZoom = zoomFactor
	var milesPerPixelUnscaled: float = float(MapConfig.getMapDistanceX())/float(MapConfig.getMapPixelsX())
	var milesPerPixelScaled = milesPerPixelUnscaled / zoomFactor
	
	var scaleDividerMiles = PIXELS_PER_BAR * milesPerPixelScaled
	labelOne.text = "%d" % scaleDividerMiles
	labelTwo.text = "%d" % (2*scaleDividerMiles)
	labelThree.text = "%d" % (3*scaleDividerMiles)
	labelFour.text = "%d" % (4*scaleDividerMiles)
	
	zoomLabel.text = "Current Zoom: %s" % zoomFactor
	
func getScaledDistance(measurement: float)->float:
	var milesPerPixelUnscaled: float = float(MapConfig.getMapDistanceX())/float(MapConfig.getMapPixelsX())
	var milesPerPixelScaled = milesPerPixelUnscaled / currentZoom
	return measurement * milesPerPixelScaled
	
