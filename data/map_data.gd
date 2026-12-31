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
		#TODO this isn't right, confuses MapIcon and MapMarkerData
		var markerData = MapMarkerData.new()
		markerData.from_dict(marker_entry)
		markers.append(markerData)
		var marker: MapIcon = _new_marker()
		marker.from_dict(marker_entry)
	mapDistanceUnit = data_dict.get("mapDistanceUnit", "Miles")
	type = MAP_TYPE.get(data_dict.get("type","FLAT"))

	mapDistanceX = data_dict.get("mapDistanceX", 500)
	minZoom = data_dict.get("minZoom", 0.25)
	maxZoom = data_dict.get("maxZoom", 4)
	_createLayers(resourceDirectory, data_dict.get("layers", []))
	
func to_dict() -> Dictionary:
	var data_dict: Dictionary = {}
	
	data_dict["name"] = label
	data_dict["priority"] = priority
	data_dict["mapDistanceUnit"] = mapDistanceUnit
	data_dict["type"] = MAP_TYPE.find_key(type)
	data_dict["mapDistanceX"] = mapDistanceX
	data_dict["minZoom"] = minZoom
	data_dict["maxZoom"] = maxZoom
	
	var marker_arr: Array[Dictionary] = []
	for marker: MapMarkerData in markers:
		marker_arr.append(marker.to_dict())
	data_dict["markers"] = marker_arr
	
	var layer_arr: Array[Dictionary] = _saveLayerData()
	data_dict["layers"] = layer_arr
		
	
	return data_dict

func _createLayers(resourceDirectory: String, layerData:Array):
	layers.clear()
	for d:Dictionary in layerData:
		if d.get("base", false):
			baseMapTexture = load("%s/%s" % [resourceDirectory, d.get("image")])
			baseMapTextureName = d.get("image")
		else:
			var layer: MapLayerData = MapLayerData.new()
			layer.image_name = d.get("image")
			layer.image = load("%s/%s" % [resourceDirectory, d.get("image")])
			layer.base = d.get("base", false)
			layer.toggleable = d.get("toggleable", false)
			layer.defaultVisible = d.get("defaultVisible", false)
			layer.text = d.get("text", layer.image)
			layers.append(layer)
			print(d)
			
func _saveLayerData() -> Array[Dictionary]:
	var layer_arr: Array[Dictionary] = []
	var baseLayer: Dictionary = {
		"base": true,
		"image": baseMapTextureName
	}
	layer_arr.append(baseLayer)
	for layer: MapLayerData in layers:
		var layer_dict: Dictionary = {
			"image": layer.image_name,
			"base": false,
			"toggleable": layer.toggleable,
			"defaultVisible": layer.defaultVisible,
			"text": layer.text
		}
		layer_arr.append(layer_dict)
	return layer_arr

func _new_marker() -> MapIcon:
	var marker: MapIcon = mapIconScene.instantiate()
	marker.minZoomVisizble = MapConfig.getMinZoom()
	marker.maxZoomVisible = MapConfig.getMaxZoom()
	return marker

#The following is not directly from JSON, but filled as part of construction
var baseMapTexture: Texture2D
var baseMapTextureName: String
var mapPixelsX: int
var mapPixelsY: int

var mapIconScene: PackedScene = preload("res://map_icon.tscn")
