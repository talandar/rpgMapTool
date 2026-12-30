class_name MapMarkerData extends Resource

var label: String
var description: String 
var linkDest: String
var linkText: String
var minZoomVisible: float
var maxZoomVisible: float
var position_x: float
var position_y: float
var type: String


func from_dict(data:Dictionary) -> void:
	label = data.get("label","UNKNOWN")
	description = data.get("description","")
	linkDest = data.get("link_dest","")
	linkText = data.get("link_text","")
	minZoomVisible = data.get("min_zoom", 0)
	maxZoomVisible = data.get("max_zoom",99999999)
	position_x = data.get("position_x", 0)
	position_y = data.get("position_y",0)
	type = data.get("type")
	
func to_dict() -> Dictionary:
	var data: Dictionary = {}
	data["label"] = label
	data["description"] = description
	data["link_dest"] = linkDest
	data["link_text"] = linkText
	data["min_zoom"] =  minZoomVisible
	data["max_zoom"] = maxZoomVisible
	data["position_x"] = position_x
	data["position_y"] = position_y
	data["type"] = type
	return data
