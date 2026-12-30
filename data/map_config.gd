extends Node


#ADJUST THESE VALUES

# The width of the entire map in mapDistanceUnit units.  Include the entire image when deciding this value,
# not just the landmass.  
var mapDistanceX: int = 500
#MapMilesY is calculated from the other values

var mapDistanceUnit: String = "Miles"

# Min and Max Zoom will have to be decided by testing values, based on map resolution
var minZoom: float = 0.25
var maxZoom: float = 4


# Pick one of the icon names from MarkerDefs to act as a default.
var defaultIconType: String = "Cross/X"





# These values are calculated or used internally.  Should not need to change below here.
var mapLayers: Array[MapLayerData]

var baseMapTexture: Texture2D

var mapPixelsX: int
var mapPixelsY: int

var mapDistanceY: int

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
	var data_file: FileAccess = FileAccess.open("res://data/layers/layers.json", FileAccess.READ)
	if data_file:
		var raw_data = data_file.get_as_text()
		data_file.close()
		var parsed = JSON.parse_string(raw_data)
		if parsed:
			createLayers(parsed)
		else:
			print("Failed to parse map layer data!  Was file empty?")
			get_tree().quit(1)
	
	mapPixelsX = int(baseMapTexture.get_size().x)
	mapPixelsY = int(baseMapTexture.get_size().y)
	
	mapDistanceY = int(mapDistanceX * float(mapPixelsY)/float(mapPixelsX))
	
	var markerData = preload("res://data/MarkerDefs.csv")
	
	for markerRecord in markerData.records:
		if markerRecord["Marker Type Name"]:
			var def: MarkerDefinition = MarkerDefinition.new()
			def.icon = load("res://assets/map_icons/%s" % markerRecord["marker icon"])
			def.typeName = markerRecord["Marker Type Name"]
			mapMarkerTypes.append(def)
			mapTypeDict[def.typeName] = def

func createLayers(layerData:Array):
	for d:Dictionary in layerData:
		if d.get("base", false):
			baseMapTexture = load("res://data/layers/%s" % d.get("image"))
		else:
			var layer: MapLayerData = MapLayerData.new()
			layer.image = load("res://data/layers/%s" % d.get("image"))
			layer.base = d.get("base", false)
			layer.toggleable = d.get("toggleable", false)
			layer.defaultVisible = d.get("defaultVisible", false)
			layer.text = d.get("text", layer.image)
			mapLayers.append(layer)
			print(d)
