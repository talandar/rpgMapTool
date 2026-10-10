extends Node


#ADJUST THESE VALUES

# Preload the image file here
const mapPicture: Texture2D = preload("res://data/mapFullRivers_trimmed.png")

# The width of the entire map in miles.  Include the entire image when deciding this value,
# not just the landmass.  
const mapMilesX: int = 500
#MapMilesY is calculated from the other values

# Min and Max Zoom will have to be decided by testing values, based on map resolution
const minZoom: float = 0.25
const maxZoom: float = 4


# Pick one of the icon names from MarkerDefs to act as a default.
const defaultIconType: String = "Cross/X"





# These values are calculated or used internally.  Should not need to change below here.
var mapPixelsX: int
var mapPixelsY: int

var mapMilesY: int

var mapMarkerTypes: Array[MarkerDefinition] = []
var mapTypeDict: Dictionary[String, MarkerDefinition] = {}

var editMode: bool = false:
	set(value):
		editMode = value
		changeEditMode.emit(value)
		
var ignoreIconZoomRestrictions: bool = false

var enableDrawTravelRadius: bool = false:
	set(value):
		enableDrawTravelRadius = value
		changeTravelRadiusSettings.emit()
var drawTravelRadiusMiles: float = 24:
	set(value):
		drawTravelRadiusMiles = value
		changeTravelRadiusSettings.emit()


signal changeEditMode(newMode: bool)
signal changeTravelRadiusSettings()

func _ready() -> void:
	mapPixelsX = int(mapPicture.get_size().x)
	mapPixelsY = int(mapPicture.get_size().y)
	
	mapMilesY = int(mapMilesX * float(mapPixelsY)/float(mapPixelsX))
	
	var markerData = preload("res://data/MarkerDefs.csv")
	
	for markerRecord in markerData.records:
		if markerRecord["Marker Type Name"]:
			var def: MarkerDefinition = MarkerDefinition.new()
			def.icon = load("res://assets/map_icons/%s" % markerRecord["marker icon"])
			def.typeName = markerRecord["Marker Type Name"]
			mapMarkerTypes.append(def)
			mapTypeDict[def.typeName] = def
			
