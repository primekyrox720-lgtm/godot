@tool
extends Control

var plugin: EditorPlugin
var api_client: AIApiClient
var attached_assets: Array[Dictionary] = []

@onready var chat_history: RichTextLabel = $VBox/ChatHistory
@onready var prompt_input: TextEdit = $VBox/HBoxInput/PromptInput
@onready var send_button: Button = $VBox/HBoxInput/SendButton
@onready var asset_container: HFlowContainer = $VBox/AssetContainer
@onready var status_label: Label = $VBox/StatusLabel

func _ready() -> void:
	api_client = AIApiClient.new()
	add_child(api_client)
	api_client.response_received.connect(_on_ai_response)
	api_client.request_failed.connect(_on_ai_error)

	send_button.pressed.connect(_on_send_pressed)

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if typeof(data) == TYPE_DICTIONARY and data.has("type") and data["type"] == "files":
		return true
	return false

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var files: PackedStringArray = data.get("files", [])
	for file in files:
		var ext := file.get_extension().to_lower()
		if ext in ["glb", "gltf", "tscn", "scn", "obj"]:
			var meta := AIAssetAnalyzer.analyze_asset(file)
			attached_assets.append(meta)
			_add_asset_badge(file.get_file())

func _add_asset_badge(filename: String) -> void:
	var btn := Button.new()
	btn.text = "📦 " + filename
	btn.tooltip_text = "Cliquer pour retirer cet asset du contexte"
	btn.pressed.connect(func():
		attached_assets = attached_assets.filter(func(a): return a.get("filename") != filename)
		btn.queue_free()
	)
	asset_container.add_child(btn)

func _on_send_pressed() -> void:
	var text := prompt_input.text.strip_edges()
	if text.is_empty():
		return

	_append_chat("Vous", text, Color.SKY_BLUE)
	prompt_input.clear()
	send_button.disabled = true
	status_label.text = "Génération avec Lovable AI Gateway..."

	var context := ""
	if not attached_assets.is_empty():
		context = "Assets 3D déposés et métadonnées physiques :\n"
		for a in attached_assets:
			context += AIAssetAnalyzer.format_for_prompt(a) + "\n"

	api_client.send_prompt(text, context)

func _on_ai_response(thought: String, actions: Array, _raw: String) -> void:
	send_button.disabled = false
	status_label.text = "Prêt"
	_append_chat("Lovable AI", thought, Color.LIGHT_GREEN)

	if not actions.is_empty():
		var res := AIActionExecutor.execute_actions(actions, plugin)
		if res["success"]:
			_append_chat("Système", "✓ %d objet(s) généré(s) (Annulable avec Ctrl+Z)." % res["count"], Color.CORAL)
		else:
			_append_chat("Erreur", res.get("error", "Échec d'exécution"), Color.CRIMSON)

func _on_ai_error(err: String) -> void:
	send_button.disabled = false
	status_label.text = "Erreur"
	_append_chat("Erreur", err, Color.CRIMSON)

func _append_chat(sender: String, message: String, color: Color) -> void:
	chat_history.append_text("[color=#%s][b]%s :[/b][/color] %s\n\n" % [color.to_html(false), sender, message])
