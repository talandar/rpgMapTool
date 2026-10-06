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

@onready var titleLabel: Label = %TitleLabel
@onready var descriptionTextBox: RichTextLabel = %DescriptionText
@onready var linkButton: LinkButton = %LinkButton

@onready var detailsPanel: PanelContainer = %DetailsPanel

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

func from_dict(data: Dictionary):
	"""
	"type": "Camp",
			"location_x": 100,
			"location_y": 140,
			"label": "Test Camp",
			"description": "This is a test description for a camp.  Maybe it's long-ish?",
			"link_text": "Show in Wiki",
			"link_dest": "https://docs.godotengine.org/en/stable/classes/class_fileaccess.html",
			"min_zoom": 0,
			"max_zoom": 500,
	"""
	markerName = data.get("label","UNKNOWN")
	description = data.get("description","")
	linkDest = data.get("link_dest","")
	linkText = data.get("link_text","")
	minZoomVisizble = data.get("min_zoom", 0)
	maxZoomVisible = data.get("max_zoom",99999999)
	position = Vector2(data.get("location_x", 0), data.get("location_y", 0))
	type = data.get("type")
	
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
	if description or linkDest:
		popupOpened.emit(self)
		detailsPanel.visible=true
	

func _on_close_button_pressed() -> void:
	detailsPanel.visible = false
	
