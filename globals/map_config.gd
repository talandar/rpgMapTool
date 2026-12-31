extends Node

const defaultIconType: String = "Cross/X"

var loadedMaps: Array[MapData]
var currentMap: MapData


func getMarkers() -> Array[MapIcon]:
	return currentMap.markers.map(MapIcon.fromDef)

func getLayers() -> Array[MapLayerData]:
	return currentMap.layers
	
func getBaseMapTexture() -> Texture2D:
	return currentMap.baseMapTexture

func getMapDistanceUnit() -> String:
	return currentMap.mapDistanceUnit
	
func getMapPixelsX() -> int:
	return currentMap.mapPixelsX

func getMapPixelsY() -> int:
	return currentMap.mapPixelsY
	
func getMapDistanceX() -> int:
	return currentMap.mapDistanceX
	
func getMinZoom() -> float: 
	return currentMap.minZoom
	
func getMaxZoom() -> float:
	return currentMap.maxZoom


#Global Config, not map-specific
var mapMarkerTypes: Array[MarkerDefinition] = []
var mapMarkerNameTypeDict: Dictionary[String, MarkerDefinition] = {}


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
	
	#Setup marker definitions (name->image mappings, etc)
	var markerData = preload("res://data/MarkerDefs.csv")
	for markerRecord in markerData.records:
		if markerRecord["Marker Type Name"]:
			var def: MarkerDefinition = MarkerDefinition.new()
			def.icon = load("res://assets/map_icons/%s" % markerRecord["marker icon"])
			def.typeName = markerRecord["Marker Type Name"]
			mapMarkerTypes.append(def)
			mapMarkerNameTypeDict[def.typeName] = def
			
	#load maps
	var maps_dir:DirAccess = DirAccess.open("res://data/maps/")
	for mapDir in maps_dir.get_directories():
		print(mapDir)
		var map: MapData = _loadMap("res://data/maps/%s" %mapDir)
		loadedMaps.append(map)
	print("loaded %s maps!" % loadedMaps.size())
	
	#get the lowest priority map to show (maps closer to 0 show earlier)
	loadedMaps.sort_custom(func(a: MapData,b: MapData): return a.priority < b.priority)
	currentMap = loadedMaps[0]
	
func _loadMap(resourceDirectory: String) -> MapData:
	var outputData: MapData = MapData.new()
	var data_file: FileAccess = FileAccess.open("%s/map_data.json" % resourceDirectory, FileAccess.READ)
	if data_file:
		var data_dict: Dictionary = {}
		var raw_data = data_file.get_as_text()
		data_file.close()
		var parsed = JSON.parse_string(raw_data)
		if parsed:
			data_dict = parsed
			outputData.from_dict(resourceDirectory, data_dict)
		else:
			print("Failed to parse map data for directory %s!" % resourceDirectory)
			get_tree().quit(1)
	
	outputData.mapPixelsX = int(outputData.baseMapTexture.get_size().x)
	outputData.mapPixelsY = int(outputData.baseMapTexture.get_size().y)
	return outputData
	
func saveCurrentMap():
	var outputDict: Dictionary = currentMap.to_dict()
	print(outputDict)
	var outputText = JSON.stringify(outputDict,"    ")
	var data_file: FileAccess = FileAccess.open("%s/map_data.json" % currentMap.sourceDirectory, FileAccess.WRITE)
	data_file.store_string(outputText)
	data_file.flush()
	data_file.close()
	print("breakpoint")
