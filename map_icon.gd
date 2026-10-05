class_name MapIcon extends TextureButton

@export var buttonTex: Texture2D:
	set(value):
		buttonTex = value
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


func _on_pressed() -> void:
	if description or linkDest:
		popupOpened.emit(self)
		detailsPanel.visible=true
	

func _on_close_button_pressed() -> void:
	detailsPanel.visible = false
	
