class_name MapIcon extends TextureButton

static var _scene: PackedScene = preload("res://map_icon.tscn")

var sourceDef: MapMarkerData

@export var type: String:
	set(value):
		type = value
		var markerType: MarkerDefinition = MapConfig.mapMarkerNameTypeDict[value]
		_buttonTex = markerType.icon
		updateDropdownItem()

var _buttonTex: Texture2D:
	set(value):
		_buttonTex = value
		texture_normal = value
		texture_pressed = value
		texture_hover = value
		texture_disabled = value
		texture_focused = value
		
@export var markerName: String:
	set(value):
		markerName = value
		if is_node_ready():
			titleLabel.text = markerName
			var oldCaretPos: int = titleLabelEditLine.caret_column
			titleLabelEditLine.text = markerName
			titleLabelEditLine.caret_column = oldCaretPos

@export var description: String:
	set(value):
		description = value
		if is_node_ready():
			descriptionTextBox.text = description
			var oldCaretCol: int = descriptionEditText.get_caret_column()
			var oldCaretLine: int = descriptionEditText.get_caret_line()
			descriptionEditText.text = description
			descriptionEditText.set_caret_line(oldCaretLine)
			descriptionEditText.set_caret_column(oldCaretCol)

@export var linkText: String = "View in Wiki":
	set(value):
		linkText=value
		if is_node_ready():
			linkButton.text = linkText
			var oldCaretPos = linkTextEditLine.caret_column
			linkTextEditLine.text = linkText
			linkTextEditLine.caret_column = oldCaretPos
	
	
@export var linkDest: String:
	set(value):
		linkDest=value
		if is_node_ready():
			linkButton.uri = linkDest
			var oldCaretPos = linkTextEditLine.caret_column
			linkDestEditLine.text = linkDest
			linkDestEditLine.caret_column = oldCaretPos

@export var minZoomVisible: float:
	set(value):
		minZoomVisible = value
		if is_node_ready():
			minZoomSpin.value = value

@export var maxZoomVisible: float:
	set(value):
		maxZoomVisible = value
		if is_node_ready():
			maxZoomSpin.value = value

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

@onready var maxZoomSpin: SpinBox = %MaxZoomEdit
@onready var minZoomSpin: SpinBox = %MinZoomEdit

@onready var deleteEnableToggle: CheckButton = %EnableDeleteToggle
@onready var deleteButton: Button = %DeleteButton
#end controls

signal popupOpened(mapIcon: MapIcon)
signal deleteMe(mapIcon: MapIcon)

const icon_center: Vector2 = Vector2(15, 15)

static func fromDef(definition:MapMarkerData)->MapIcon:
	var marker: MapIcon = _scene.instantiate()
	marker.sourceDef = definition
	marker.type = definition.type
	marker.markerName = definition.label
	marker.description = definition.description
	marker.linkDest = definition.linkDest
	marker.linkText = definition.linkText
	marker.minZoomVisible = definition.minZoomVisible
	marker.maxZoomVisible = definition.maxZoomVisible
	marker.position = Vector2(definition.position_x, definition.position_y)
	return marker
	
func updateDefinition():
	if not sourceDef:
		sourceDef = MapMarkerData.new()
		MapConfig.currentMap.markers.append(sourceDef)
	sourceDef.type = type
	sourceDef.label = markerName
	sourceDef.description = description
	sourceDef.linkText = linkText
	sourceDef.linkDest = linkDest
	sourceDef.minZoomVisible = minZoomVisible
	sourceDef.maxZoomVisible = maxZoomVisible
	sourceDef.position_x = position.x
	sourceDef.position_y = position.y

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tooltip_text = markerName
	titleLabel.text = markerName
	titleLabelEditLine.text = markerName
	
	descriptionTextBox.text = description
	descriptionEditText.text = description
	
	linkButton.uri = linkDest
	linkDestEditLine.text = linkDest
	
	linkButton.text = linkText
	linkTextEditLine.text = linkText
	detailsPanel.visible=false
	editPanel.visible=false
	MapConfig.changeEditMode.connect(_changeEditMode)
	
	titleLabelEditLine.text_changed.connect(func(newVal): markerName = newVal)
	descriptionEditText.text_changed.connect(func(): description = descriptionEditText.text)
	linkTextEditLine.text_changed.connect(func(newVal): linkButton.text = newVal; linkText = newVal)
	linkDestEditLine.text_changed.connect(func(newVal): linkButton.uri = newVal; linkDest = newVal)
	
	maxZoomSpin.max_value = MapConfig.getMaxZoom()
	maxZoomSpin.min_value = MapConfig.getMinZoom()
	maxZoomSpin.value = maxZoomVisible
	maxZoomSpin.value_changed.connect(func(newMax): maxZoomVisible = newMax)
	
	minZoomSpin.max_value = MapConfig.getMaxZoom()
	minZoomSpin.min_value = MapConfig.getMinZoom()
	minZoomSpin.value = minZoomVisible
	minZoomSpin.value_changed.connect(func(newMin): minZoomVisible = newMin)
	
	for inputType: MarkerDefinition in MapConfig.mapMarkerTypes:
		typeDropdown.add_icon_item(inputType.icon, inputType.typeName)
	updateDropdownItem()
	
	deleteEnableToggle.toggled.connect(func(enable: bool): deleteButton.disabled = !enable)
	deleteButton.pressed.connect(func(): deleteMe.emit(self))
	MapConfig.changeTravelRadiusSettings.connect(queue_redraw)
	
func updateDropdownItem():
	if is_node_ready():
		for idx:int in range(typeDropdown.item_count):
			if typeDropdown.get_item_text(idx) == type:
				typeDropdown.select(idx)
				return

func _on_pressed() -> void:
	linkButton.visible = linkDest.length()>0
	descriptionTextBox.visible = description.length()>0
	popupOpened.emit(self)
	if MapConfig.editMode:
		editPanel.visible = true
	else:
		detailsPanel.visible = true
	

func _on_close_button_pressed() -> void:
	detailsPanel.visible = false
	editPanel.visible = false
	
func _changeEditMode(canEdit: bool):
	if canEdit and detailsPanel.visible:
		detailsPanel.visible = false
		editPanel.visible = true
	elif  (not canEdit) and editPanel.visible:
		editPanel.visible=false
		detailsPanel.visible=true

	
const COMPARE_EPSILON = 0.000001
func zoom_changed(newZoom: float):
	visible = editPanel.visible or MapConfig.ignoreIconZoomRestrictions or ((newZoom >= minZoomVisible - COMPARE_EPSILON) and (newZoom <= maxZoomVisible + COMPARE_EPSILON))


func _on_type_option_item_selected(index: int) -> void:
	type = typeDropdown.get_item_text(index)
	
func _draw() -> void:
	if MapConfig.enableDrawTravelRadius:
		var milesPerPixelUnscaled: float = float(MapConfig.getMapDistanceX())/float(MapConfig.getMapPixelsX())
		var milesPerPixelScaled = milesPerPixelUnscaled * scale.x
		draw_circle(icon_center,MapConfig.drawTravelRadiusMiles / milesPerPixelScaled, Color.BLACK,false,1,true)
