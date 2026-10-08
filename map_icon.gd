class_name MapIcon extends TextureButton

@export var type: String:
	set(value):
		type = value
		var markerType: MarkerDefinition = MapConfig.mapTypeDict[value]
		_buttonTex = markerType.icon
		

var _buttonTex: Texture2D:
	set(value):
		_buttonTex = value
		texture_normal = value
		texture_pressed = value
		texture_hover = value
		texture_disabled = value
		texture_focused = value
		
@export var markerName: String

@export var description: String

@export var linkText: String = "View in Wiki"
@export var linkDest: String

@export var minZoomVisizble: float = 0
@export var maxZoomVisible: float = 10000000

#Display Panel Controls
@onready var detailsPanel: PanelContainer = %DetailsPanel

@onready var titleLabel: Label = %TitleLabel
@onready var descriptionTextBox: RichTextLabel = %DescriptionText
@onready var linkButton: LinkButton = %LinkButton

#Edit Panel Controls
@onready var editPanel: PanelContainer = %EditPanel

@onready var typeDropdown: OptionButton = %TypeOption
@onready var titleLabelEditLine: LineEdit = %TitleLineEdit
@onready var descriptionEditText: TextEdit = %DescriptionTextEdit
@onready var linkTextEditLine: LineEdit = %LinkLabelEdit
@onready var linkDestEditLine: LineEdit = %LinkDestEdit
#and so on


var _inEditMode: bool

signal popupOpened(mapIcon: MapIcon)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tooltip_text = markerName
	titleLabel.text = markerName
	descriptionTextBox.text = description
	descriptionTextBox.visible = description.length()>0
	linkButton.uri = linkDest
	linkButton.text = linkText
	linkButton.visible = linkDest.length()>0
	detailsPanel.visible=false
	editPanel.visible=false
	MapConfig.changeEditMode.connect(_changeEditMode)
	
	for type: MarkerDefinition in MapConfig.mapMarkerTypes:
		print(type)
		
	

func from_dict(data: Dictionary, editMode: bool):
	markerName = data.get("label","UNKNOWN")
	description = data.get("description","")
	linkDest = data.get("link_dest","")
	linkText = data.get("link_text","")
	minZoomVisizble = data.get("min_zoom", 0)
	maxZoomVisible = data.get("max_zoom",99999999)
	position = Vector2(data.get("location_x", 0), data.get("location_y", 0))
	type = data.get("type")
	_inEditMode = editMode
	
func to_dict() -> Dictionary:
	var dict: Dictionary = {
		"type": type,
		"location_x": position.x,
		"location_y": position.y,
		"label": markerName,
		"description": description,
		"link_text": linkText,
		"link_dest": linkDest,
		"min_zoom": minZoomVisizble,
		"max_zoom": maxZoomVisible,
	}
	return dict

func _on_pressed() -> void:
	popupOpened.emit(self)
	if _inEditMode:
		editPanel.visible = true
	else:
		detailsPanel.visible = true
	

func _on_close_button_pressed() -> void:
	detailsPanel.visible = false
	
func _changeEditMode(canEdit: bool):
	_inEditMode = canEdit
	if canEdit and detailsPanel.visible:
		detailsPanel.visible = false
		editPanel.visible = true
	elif  (not canEdit) and editPanel.visible:
		editPanel.visible=false
		detailsPanel.visible=true

	
func zoom_changed(newZoom: float):
	print(newZoom)
