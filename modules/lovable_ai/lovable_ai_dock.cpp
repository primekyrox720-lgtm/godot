/**************************************************************************/
/*  lovable_ai_dock.cpp                                                   */
/**************************************************************************/

#include "lovable_ai_dock.h"

#ifdef TOOLS_ENABLED

#include "core/io/http_client.h"
#include "editor/editor_node.h"
#include "editor/settings/editor_settings.h"

void LovableAIDock::_bind_methods() {
}

LovableAIDock::LovableAIDock() {
	set_name("Lovable AI");
	set_custom_minimum_size(Size2(280, 400));
	set_h_size_flags(Control::SIZE_EXPAND_FILL);
	set_v_size_flags(Control::SIZE_EXPAND_FILL);

	// Header Container
	HBoxContainer *header_hb = memnew(HBoxContainer);
	header_hb->set_h_size_flags(Control::SIZE_EXPAND_FILL);
	add_child(header_hb);

	Label *title_lbl = memnew(Label);
	title_lbl->set_text(U"🤖 Lovable AI Studio");
	title_lbl->set_h_size_flags(Control::SIZE_EXPAND_FILL);
	header_hb->add_child(title_lbl);

	model_selector = memnew(OptionButton);
	model_selector->add_item("google/gemini-2.5-flash");
	model_selector->add_item("openai/gpt-4o");
	model_selector->add_item("anthropic/claude-3-5-sonnet");
	model_selector->select(0);
	header_hb->add_child(model_selector);

	add_child(memnew(HSeparator));

	// API Key row
	HBoxContainer *key_hb = memnew(HBoxContainer);
	key_hb->set_h_size_flags(Control::SIZE_EXPAND_FILL);
	add_child(key_hb);

	Label *key_lbl = memnew(Label);
	key_lbl->set_text(U"Clé API :");
	key_hb->add_child(key_lbl);

	api_key_input = memnew(LineEdit);
	api_key_input->set_secret(true);
	api_key_input->set_placeholder(U"Coller la clé Lovable API...");
	api_key_input->set_h_size_flags(Control::SIZE_EXPAND_FILL);
	key_hb->add_child(api_key_input);

	save_key_btn = memnew(Button);
	save_key_btn->set_text(U"Sauvegarder");
	save_key_btn->connect("pressed", callable_mp(this, &LovableAIDock::_on_save_key_pressed));
	key_hb->add_child(save_key_btn);

	// Load existing key from EditorSettings
	if (EditorSettings::get_singleton()) {
		String saved = EditorSettings::get_singleton()->get_project_metadata("lovable_ai", "api_key", "");
		if (saved.is_empty()) {
			saved = EditorSettings::get_singleton()->get_setting("ai_studio/lovable_api_key");
		}
		if (!saved.is_empty()) {
			api_key_input->set_text(saved);
		}
	}

	add_child(memnew(HSeparator));

	// Chat display
	chat_log = memnew(RichTextLabel);
	chat_log->set_use_bbcode(true);
	chat_log->set_selection_enabled(true);
	chat_log->set_scroll_follow(true);
	chat_log->set_v_size_flags(Control::SIZE_EXPAND_FILL);
	chat_log->set_h_size_flags(Control::SIZE_EXPAND_FILL);
	add_child(chat_log);

	chat_log->append_text(U"[b][color=#60a5fa]Bienvenue dans Lovable AI Studio ![/color][/b]\n");
	chat_log->append_text(U"Module C++ natif prêt. Posez vos questions, demandez du code GDScript ou créez des scènes.\n\n");

	// Quick action bar
	HBoxContainer *quick_hb = memnew(HBoxContainer);
	quick_hb->set_h_size_flags(Control::SIZE_EXPAND_FILL);
	add_child(quick_hb);

	Button *quick_player = memnew(Button);
	quick_player->set_text(U"🎮 Contrôleur 2D");
	quick_player->connect("pressed", callable_mp(this, &LovableAIDock::_on_quick_prompt_player));
	quick_hb->add_child(quick_player);

	Button *quick_scene = memnew(Button);
	quick_scene->set_text(U"🧱 Arborescence 2D");
	quick_scene->connect("pressed", callable_mp(this, &LovableAIDock::_on_quick_prompt_scene));
	quick_hb->add_child(quick_scene);

	Button *clear_btn = memnew(Button);
	clear_btn->set_text(U"🧹 Effacer");
	clear_btn->connect("pressed", callable_mp(this, &LovableAIDock::_on_clear_pressed));
	quick_hb->add_child(clear_btn);

	// Input row
	HBoxContainer *input_hb = memnew(HBoxContainer);
	input_hb->set_h_size_flags(Control::SIZE_EXPAND_FILL);
	add_child(input_hb);

	input_line = memnew(LineEdit);
	input_line->set_placeholder(U"Décrivez ce que vous souhaitez créer...");
	input_line->set_h_size_flags(Control::SIZE_EXPAND_FILL);
	input_line->connect("text_submitted", callable_mp(this, &LovableAIDock::_on_input_submitted));
	input_hb->add_child(input_line);

	send_btn = memnew(Button);
	send_btn->set_text(U"Envoyer");
	send_btn->connect("pressed", callable_mp(this, &LovableAIDock::_on_send_pressed));
	input_hb->add_child(send_btn);

	// Status line
	status_label = memnew(Label);
	status_label->set_text(U"Prêt");
	add_child(status_label);

	// HTTPRequest
	http_request = memnew(HTTPRequest);
	add_child(http_request);
	http_request->connect("request_completed", callable_mp(this, &LovableAIDock::_on_request_completed));
}

LovableAIDock::~LovableAIDock() {
}

String LovableAIDock::_get_active_api_key() const {
	String key = api_key_input->get_text().strip_edges();
	if (!key.is_empty()) {
		return key;
	}
	if (EditorSettings::get_singleton()) {
		key = EditorSettings::get_singleton()->get_project_metadata("lovable_ai", "api_key", "");
		if (!key.is_empty()) {
			return key;
		}
		key = EditorSettings::get_singleton()->get_setting("ai_studio/lovable_api_key");
		if (!key.is_empty()) {
			return key;
		}
	}
	if (OS::get_singleton()) {
		key = OS::get_singleton()->get_environment("LOVABLE_API_KEY");
	}
	return key.strip_edges();
}

void LovableAIDock::_on_save_key_pressed() {
	String key = api_key_input->get_text().strip_edges();
	if (key.is_empty()) {
		status_label->set_text(U"Clé vide.");
		return;
	}
	if (EditorSettings::get_singleton()) {
		EditorSettings::get_singleton()->set_project_metadata("lovable_ai", "api_key", key);
		EditorSettings::get_singleton()->set_setting("ai_studio/lovable_api_key", key);
	}
	status_label->set_text(U"Clé API sauvegardée !");
}

void LovableAIDock::_on_clear_pressed() {
	chat_log->clear();
	chat_log->append_text(U"[b][color=#60a5fa]Lovable AI Studio[/color][/b] (Historique réinitialisé)\n\n");
	conversation_history.clear();
}

void LovableAIDock::_on_input_submitted(const String &p_text) {
	_send_prompt();
}

void LovableAIDock::_on_send_pressed() {
	_send_prompt();
}

void LovableAIDock::_on_quick_prompt_player() {
	input_line->set_text(U"Crée un script GDScript CharacterBody2D complet pour un joueur avec mouvements, saut et gravité.");
	_send_prompt();
}

void LovableAIDock::_on_quick_prompt_scene() {
	input_line->set_text(U"Comment structurer une scène 2D avec caméra et arrière-plan dans Godot 4 ? Donne un exemple GDScript.");
	_send_prompt();
}

void LovableAIDock::_send_prompt() {
	if (is_requesting) {
		return;
	}

	String prompt = input_line->get_text().strip_edges();
	if (prompt.is_empty()) {
		return;
	}

	String api_key = _get_active_api_key();
	if (api_key.is_empty()) {
		chat_log->append_text(U"[color=#f87171][b]Configuration requise :[/b] Veuillez renseigner votre clé API Lovable Gateway dans le champ 'Clé API' ci-dessus pour discuter avec l'IA.[/color]\n\n");
		status_label->set_text(U"Clé API manquante");
		return;
	}

	input_line->clear();

	// Show user prompt
	chat_log->append_text(String(U"[b][color=#93c5fd]Vous :[/color][/b] ") + prompt + String(U"\n\n"));
	chat_log->append_text(U"[b][color=#60a5fa]Lovable AI :[/color][/b] ");

	// Store in history
	Dictionary user_turn;
	user_turn["role"] = "user";
	user_turn["content"] = prompt;
	conversation_history.push_back(user_turn);

	// Cap history to last 10 messages
	while (conversation_history.size() > 10) {
		conversation_history.remove_at(0);
	}

	Array messages;
	Dictionary sys_turn;
	sys_turn["role"] = "system";
	sys_turn["content"] = U"Tu es Lovable AI Studio, un assistant expert Godot Engine 4 (GDScript, C++, shaders, architecture de scène 2D/3D). Réponds de façon concise, précise et pratique en français. Si tu fournis du code GDScript, entoure-le de balises ```gdscript ... ```.";
	messages.push_back(sys_turn);

	for (int i = 0; i < conversation_history.size(); i++) {
		messages.push_back(conversation_history[i]);
	}

	Dictionary req_dict;
	String sel_model = model_selector->get_item_text(model_selector->get_selected());
	req_dict["model"] = sel_model;
	req_dict["messages"] = messages;
	req_dict["temperature"] = 0.7;

	String req_str = JSON::stringify(req_dict);

	Vector<String> headers;
	headers.push_back("Content-Type: application/json");
	headers.push_back("Authorization: Bearer " + api_key);

	Error err = http_request->request("https://ai-gateway.lovable.dev/v1/chat/completions", headers, HTTPClient::METHOD_POST, req_str);
	if (err != OK) {
		is_requesting = false;
		status_label->set_text(U"Erreur envoi requête");
		chat_log->append_text(String(U"[color=#f87171]Échec de l'envoi de la requête réseau (code: ") + itos(err) + String(U")[/color]\n\n"));
	} else {
		is_requesting = true;
		status_label->set_text(U"Génération en cours...");
		send_btn->set_disabled(true);
	}
}

void LovableAIDock::_on_request_completed(int p_status, int p_code, const PackedStringArray &p_headers, const PackedByteArray &p_data) {
	is_requesting = false;
	send_btn->set_disabled(false);
	status_label->set_text(U"Prêt");

	if (p_status != HTTPRequest::RESULT_SUCCESS) {
		chat_log->append_text(String(U"[color=#f87171]Erreur réseau (code: ") + itos(p_status) + String(U")[/color]\n\n"));
		return;
	}

	String body_str;
	if (p_data.size() > 0) {
		body_str = String::utf8((const char *)p_data.ptr(), p_data.size());
	}

	if (p_code != 200) {
		chat_log->append_text(String(U"[color=#f87171]Erreur API HTTP ") + itos(p_code) + String(U" : ") + body_str + String(U"[/color]\n\n"));
		return;
	}

	Variant parsed = JSON::parse_string(body_str);
	if (parsed.get_type() == Variant::DICTIONARY) {
		Dictionary resp = parsed;
		if (resp.has("choices")) {
			Array choices = resp["choices"];
			if (choices.size() > 0) {
				Dictionary c0 = choices[0];
				if (c0.has("message")) {
					Dictionary msg = c0["message"];
					String content = msg.get("content", "");

					// Record in history
					Dictionary asst_turn;
					asst_turn["role"] = "assistant";
					asst_turn["content"] = content;
					conversation_history.push_back(asst_turn);

					chat_log->append_text(content + String(U"\n\n"));
					return;
				}
			}
		}
	}

	chat_log->append_text(U"[color=#f87171]Réponse reçue non reconnue ou vide.[/color]\n\n");
}

#endif // TOOLS_ENABLED
