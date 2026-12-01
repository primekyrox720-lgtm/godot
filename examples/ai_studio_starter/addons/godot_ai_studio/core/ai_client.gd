@tool
class_name AIApiClient
extends Node

signal response_received(thought: String, actions: Array, raw_text: String)
signal request_failed(error_message: String)

const GATEWAY_URL := "https://ai.gateway.lovable.dev/v1/chat/completions"

var http_request: HTTPRequest

func _ready() -> void:
	http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.request_completed.connect(_on_request_completed)

func send_prompt(user_prompt: String, context_3d: String, conversation_history: Array = []) -> void:
	var settings := EditorInterface.get_editor_settings()
	var api_key: String = settings.get_setting("ai_studio/lovable_api_key", "")
	var model: String = settings.get_setting("ai_studio/model", "google/gemini-2.5-flash")

	if api_key.is_empty():
		request_failed.emit("Clé d'API manquante. Rendez-vous dans Paramètres de l'éditeur > ai_studio/lovable_api_key.")
		return

	if http_request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		http_request.cancel_request()

	var system_prompt := """Tu es l'architecte 3D et développeur Godot 4.
Tu réponds TOUJOURS au format JSON strict avec la structure suivante :
{
  "thought": "Courte explication en français de l'agencement ou de la modification.",
  "actions": [
    {
      "type": "spawn_asset",
      "path": "res://dossier/modele.glb",
      "name": "NomNode",
      "position": [0.0, 0.0, 0.0],
      "rotation": [0.0, 0.0, 0.0],
      "scale": [1.0, 1.0, 1.0]
    },
    {
      "type": "create_node",
      "class": "DirectionalLight3D",
      "name": "SunLight",
      "position": [0.0, 10.0, 0.0],
      "rotation": [-45.0, 30.0, 0.0]
    },
    {
      "type": "run_gdscript",
      "code": "print('Scene ready')"
    }
  ]
}
Règles cruciales :
1. Les positions sont en coordonnées locales/globales [X, Y, Z].
2. Utilise les dimensions réelles fournies dans les métadonnées pour aligner les objets au sol sans interpénétration.
3. Ne fournis aucun texte avant ou après le JSON."""

	var messages: Array = [{"role": "system", "content": system_prompt}]
	if not context_3d.is_empty():
		messages.append({"role": "system", "content": context_3d})

	for msg in conversation_history:
		messages.append(msg)

	messages.append({"role": "user", "content": user_prompt})

	var body := JSON.stringify({
		"model": model,
		"messages": messages,
		"temperature": 0.2
	})

	var headers := PackedStringArray([
		"Content-Type: application/json",
		"Authorization: Bearer %s" % api_key
	])

	var err := http_request.request(GATEWAY_URL, headers, HTTPClient.METHOD_POST, body)
	if err != OK:
		request_failed.emit("Impossible d'initier la requête HTTP (code %d)." % err)

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		request_failed.emit("Échec de connexion réseau (code HTTPRequest %d)." % result)
		return

	var body_text := body.get_string_from_utf8()

	if response_code < 200 or response_code >= 300:
		request_failed.emit("Erreur HTTP %d reçue de Lovable Gateway : %s" % [response_code, body_text])
		return

	var json_res = JSON.parse_string(body_text)
	if not (json_res is Dictionary) or not json_res.has("choices") or json_res["choices"].is_empty():
		request_failed.emit("Réponse invalide reçue de l'API Gateway.")
		return

	var raw_content: String = json_res["choices"][0]["message"]["content"]
	
	var clean_json := raw_content.strip_edges()
	if clean_json.begins_with("```json"):
		clean_json = clean_json.trim_prefix("```json")
	elif clean_json.begins_with("```"):
		clean_json = clean_json.trim_prefix("```")
	if clean_json.ends_with("```"):
		clean_json = clean_json.trim_suffix("```")
	clean_json = clean_json.strip_edges()

	var first_brace := clean_json.find("{")
	var last_brace := clean_json.rfind("}")
	if first_brace != -1 and last_brace != -1 and last_brace > first_brace:
		clean_json = clean_json.substr(first_brace, last_brace - first_brace + 1)

	var parsed_ai = JSON.parse_string(clean_json)
	if not (parsed_ai is Dictionary):
		request_failed.emit("Format JSON invalide dans la réponse IA :\n" + raw_content)
		return

	var thought: String = parsed_ai.get("thought", "")
	var actions: Array = parsed_ai.get("actions", [])

	response_received.emit(thought, actions, raw_content)
