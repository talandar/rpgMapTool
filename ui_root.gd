extends Node2D

@onready var mapLayersContainer: Node2D = %MapLayers
@onready var mapMarkersContainer: Node2D = %MapMarkers
@onready var layerToggleContainer: VBoxContainer = %LayerToggleVbox

@onready var baseMapRect: TextureRect = %BaseMapRect
@onready var uiContainer: Control = %UIMarginContainer
@onready var mapScaleBar: MapScaleBar = %ScaleBar
@onready var camera: ZoomScrollCamera = $Camera2D

@onready var editModeToggle: CheckButton = %EditModeToggleButton
@onready var addMarkerButton: Button = %AddMarkerButton
@onready var saveButton: Button = %SaveButton
@onready var loadButton: Button = %LoadButton
@onready var ignoreZoomToggle: CheckButton = %IgnoreZoomRestrictionsToggle
@onready var measureControlsContainer: Container = %measureControlsContainer

@onready var drawRadiusToggle: CheckButton = %RadiusDrawToggle
@onready var drawRadiusValue: SpinBox = %RadiusDrawValue
@onready var measureMarker: MeasureMarker = %MeasureMarker
@onready var measureDisplayLabel: Label = %MeasureDisplayLabel
@onready var measureToggle: CheckButton = %MeasureModeToggle

var editControls: Array[Control] = []

var toggleLayers: Dictionary[String, TextureRect]


var mapIconScene: PackedScene = preload("res://map_icon.tscn")
var markers: Array[MapIcon] = []

enum CLICK_MODE {NONE, MOVE_ICON, NEW_ICON, MEASURE}
var currentClickMode: CLICK_MODE:
	set(value):
		currentClickMode = value
		_setupClickMode()
var moveModeIcon: MapIcon


func _ready() -> void:
	load_data(true)
	camera.scale_changed.connect(rescale)
	rescale(camera.zoom_level)
	currentClickMode = CLICK_MODE.NONE
	position = Vector2.ZERO
	mapMarkersContainer.position = Vector2.ZERO
	mapLayersContainer.position = Vector2.ZERO
	
	editModeToggle.visible = OS.is_debug_build()
	
	#TODO keep this up to date!
	editControls = [addMarkerButton, saveButton, loadButton, ignoreZoomToggle]
	
	ignoreZoomToggle.toggled.connect(func(ignoreZoom): MapConfig.ignoreIconZoomRestrictions = ignoreZoom; rescale(camera.zoom_level))
	
	# run the process as if the toggle had been run to make sure everything is in
	# the correct state
	_on_edit_mode_toggle_button_toggled(MapConfig.editMode)
	
	drawRadiusToggle.button_pressed = MapConfig.enableDrawTravelRadius
	drawRadiusToggle.toggled.connect(func(newVal): MapConfig.enableDrawTravelRadius = newVal)
	
	drawRadiusValue.value = MapConfig.drawTravelRadiusMiles
	drawRadiusValue.value_changed.connect(func(newVal): MapConfig.drawTravelRadiusMiles = newVal)
	
	measureMarker.distanceChange.connect(_update_measurement)
	
func rescale(newScale: float):
	mapScaleBar.setScale(newScale)
	for icon: MapIcon in markers:
		icon.scale = Vector2(1/newScale, 1/newScale)
		icon.zoom_changed(newScale)

func load_data(initial: bool = false):
	_clearMap()
	baseMapRect.texture = MapConfig.baseMapTexture
	
	if initial:
		for layerData:MapLayerData in MapConfig.mapLayers:
			var texRect: TextureRect = TextureRect.new()
			texRect.texture = layerData.image
			texRect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
			texRect.custom_minimum_size = Vector2(MapConfig.mapPixelsX, MapConfig.mapPixelsY)
			texRect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			texRect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			texRect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			mapLayersContainer.add_child(texRect)
			
			if layerData.toggleable:
				toggleLayers.set(layerData.text, texRect)
				var checkButton: CheckButton = CheckButton.new()
				checkButton.text = layerData.text
				checkButton.alignment = HORIZONTAL_ALIGNMENT_RIGHT
				checkButton.set_pressed_no_signal(layerData.defaultVisible)
				checkButton.toggled.connect(func(toggle): texRect.visible = toggle)
				layerToggleContainer.add_child(checkButton)
			texRect.visible = layerData.defaultVisible
	
	var data_dict: Dictionary = {}
	var data_file: FileAccess = FileAccess.open("res://data/map_data.json", FileAccess.READ)
	if data_file:
		var raw_data = data_file.get_as_text()
		data_file.close()
		var parsed = JSON.parse_string(raw_data)
		if parsed:
			data_dict = parsed
		else:
			print("Failed to parse map data!  Was file empty?")
	var data_marker_entries: Array = data_dict.get("markers",[])
	for marker_entry: Dictionary in data_marker_entries:
		var marker = _new_marker()
		marker.from_dict(marker_entry)
	#load map settings?
	MapConfig.mapDistanceUnit = data_dict.get("mapDistanceUnit", "Miles")
	#data_dict["type"] = "FLAT"
	
	MapConfig.mapDistanceX = data_dict.get("mapDistanceX", 500)
	MapConfig.minZoom = data_dict.get("minZoom", 0.25)
	MapConfig.maxZoom = data_dict.get("maxZoom", 4)

func save_data():
	var data_dict: Dictionary = {}
	var data_marker_entries: Array = []
	for m: MapIcon in markers:
		var thisMarkerData: Dictionary = m.to_dict()
		data_marker_entries.append(thisMarkerData)
	data_dict["markers"] = data_marker_entries
	data_dict["type"] = "FLAT"
	data_dict["mapDistanceUnit"] = MapConfig.mapDistanceUnit
	data_dict["mapDistanceX"] = MapConfig.mapDistanceX
	data_dict["minZoom"] = MapConfig.minZoom
	data_dict["maxZoom"] = MapConfig.maxZoom
	
	var data_file: FileAccess = FileAccess.open("res://data/map_data.json", FileAccess.WRITE)
	var serialized = JSON.stringify(data_dict,"  ",true)
	data_file.store_string(serialized)
	data_file.close()
	
func _setupClickMode():
	var measure: bool = (currentClickMode == CLICK_MODE.MEASURE)
	measureControlsContainer.visible = (currentClickMode == CLICK_MODE.MEASURE)
	measureToggle.set_pressed_no_signal(measure)
	measureMarker.resetMeasurement()
	for marker: MapIcon in markers:
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE if measure else Control.MOUSE_FILTER_STOP
	
func _clearMap():
	for icon: MapIcon in markers:
		icon.queue_free()
	markers = []


func _on_save_button_pressed() -> void:
	save_data()


func _on_load_button_pressed() -> void:
	#TODO: verify load is wanted (will discard unsaved!)
	load_data()


func _on_edit_mode_toggle_button_toggled(toggled_on: bool) -> void:
	MapConfig.editMode = toggled_on
	for c: Control in editControls:
		c.visible = toggled_on
	
	
func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				var mapOffset =  (event.position / camera.zoom_level) + camera.position
				match currentClickMode:
					CLICK_MODE.NONE:
						_on_popup_clicked(null)
					CLICK_MODE.NEW_ICON:
						var marker: MapIcon = _new_marker()
						marker.position = Vector2(mapOffset.x - marker.size.x/2, mapOffset.y - marker.size.y/2)
						marker._on_pressed()
						marker.type = MapConfig.defaultIconType
						currentClickMode = CLICK_MODE.NONE
						addMarkerButton.set_pressed_no_signal(false)
					CLICK_MODE.MEASURE:
						measureMarker.addMeasurePoint(mapOffset)
					


func _on_add_marker_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		currentClickMode = CLICK_MODE.NEW_ICON
	else: 
		currentClickMode = CLICK_MODE.NONE

func _new_marker() -> MapIcon:
	var marker: MapIcon = mapIconScene.instantiate()
	mapMarkersContainer.add_child(marker)
	markers.append(marker)
	marker.minZoomVisizble = MapConfig.minZoom
	marker.maxZoomVisible = MapConfig.maxZoom
	marker.popupOpened.connect(_on_popup_clicked)
	marker.deleteMe.connect(_on_delete_marker)
	marker.scale = Vector2(1/camera.zoom_level, 1/camera.zoom_level)
	marker.zoom_changed(camera.zoom_level)
	return marker

func _on_popup_clicked(icon: MapIcon):
	for m:MapIcon in markers:
		if m != icon:
			m._on_close_button_pressed()
			
func _on_delete_marker(marker: MapIcon):
	markers.erase(marker)
	marker.deleteMe.disconnect(_on_delete_marker)
	marker.popupOpened.disconnect(_on_popup_clicked)
	marker.queue_free()


func _on_reset_measure_button_pressed() -> void:
	measureMarker.resetMeasurement()


func _on_measure_mode_toggle_toggled(toggled_on: bool) -> void:
	currentClickMode = CLICK_MODE.MEASURE if toggled_on else CLICK_MODE.NONE
	measureMarker.resetMeasurement()
	
func _update_measurement(rawDist: float):
	var convertedDist:float = mapScaleBar.getScaledDistance(rawDist)
	measureDisplayLabel.text = "Distance: %.02f %s" % [convertedDist, MapConfig.mapDistanceUnit]
	measureDisplayLabel.visible = rawDist>0
