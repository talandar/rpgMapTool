class_name MapData extends Resource

enum MAP_TYPE {FLAT, EQUIREC} #, GLOBE

var label: String
var priority: int
var mapDistanceUnit: String
var mapDistanceX: int
var maxZoom: float
var minZoom: float
var type: MAP_TYPE

var layers: Array[MapLayerData]
var markers: Array[MapMarkerData]


func from_dict(resourceDirectory: String, data_dict: Dictionary) -> void:
	label = data_dict.get("name")
	priority = data_dict.get("priority")
	var data_marker_entries: Array = data_dict.get("markers",[])
	markers.clear()
	for marker_entry: Dictionary in data_marker_entries:
		var marker = _new_marker()
		marker.from_dict(marker_entry)
		markers.append(marker)
	mapDistanceUnit = data_dict.get("mapDistanceUnit", "Miles")
	#TODO type = data_dict.get("type")
	data_dict["type"] = "FLAT"

	mapDistanceX = data_dict.get("mapDistanceX", 500)
	minZoom = data_dict.get("minZoom", 0.25)
	maxZoom = data_dict.get("maxZoom", 4)
	_createLayers(resourceDirectory, data_dict.get("layers", []))

func _createLayers(resourceDirectory: String, layerData:Array):
	layers.clear()
	for d:Dictionary in layerData:
		if d.get("base", false):
			baseMapTexture = load("%s/%s" % [resourceDirectory, d.get("image")])
		else:
			var layer: MapLayerData = MapLayerData.new()
			layer.image = load("%s/%s" % [resourceDirectory, d.get("image")])
			layer.base = d.get("base", false)
			layer.toggleable = d.get("toggleable", false)
			layer.defaultVisible = d.get("defaultVisible", false)
			layer.text = d.get("text", layer.image)
			layers.append(layer)
			print(d)

func _new_marker() -> MapIcon:
	var marker: MapIcon = mapIconScene.instantiate()
	marker.minZoomVisizble = MapConfig.minZoom
	marker.maxZoomVisible = MapConfig.maxZoom
	return marker

#The following is not directly from JSON, but filled as part of construction
var icons: Array[MapIcon]#TODO build from markers during init
var baseMapTexture: Texture2D
var mapPixelsX: int
var mapPixelsY: int

var mapIconScene: PackedScene = preload("res://map_icon.tscn")
