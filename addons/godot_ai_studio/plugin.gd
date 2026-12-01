@tool
extends EditorPlugin

const CHAT_DOCK_SCENE := preload("res://addons/godot_ai_studio/ui/ai_chat_dock.tscn")
const SETTING_API_KEY := "ai_studio/lovable_api_key"
const SETTING_MODEL := "ai_studio/model"

var chat_dock_instance: Control

func _enter_tree() -> void:
	_init_editor_settings()
	
	chat_dock_instance = CHAT_DOCK_SCENE.instantiate()
	chat_dock_instance.set("plugin", self)
	add_control_to_dock(EditorPlugin.DOCK_SLOT_RIGHT_UL, chat_dock_instance)

func _exit_tree() -> void:
	if chat_dock_instance:
		remove_control_from_docks(chat_dock_instance)
		chat_dock_instance.queue_free()

func _init_editor_settings() -> void:
	var settings := EditorInterface.get_editor_settings()
	if not settings.has_setting(SETTING_API_KEY):
		settings.set_setting(SETTING_API_KEY, "")
		settings.set_initial_value(SETTING_API_KEY, "", false)
	if not settings.has_setting(SETTING_MODEL):
		settings.set_setting(SETTING_MODEL, "google/gemini-2.5-flash")
		settings.set_initial_value(SETTING_MODEL, "google/gemini-2.5-flash", false)
