/**************************************************************************/
/*  lovable_ai_dock.h                                                     */
/**************************************************************************/

#pragma once

#ifdef TOOLS_ENABLED

#include "core/io/json.h"
#include "core/object/callable_mp.h"
#include "core/os/os.h"
#include "scene/gui/box_container.h"
#include "scene/gui/button.h"
#include "scene/gui/label.h"
#include "scene/gui/line_edit.h"
#include "scene/gui/option_button.h"
#include "scene/gui/rich_text_label.h"
#include "scene/gui/separator.h"
#include "scene/main/http_request.h"

class LovableAIDock : public VBoxContainer {
	GDCLASS(LovableAIDock, VBoxContainer);

private:
	OptionButton *model_selector = nullptr;
	LineEdit *api_key_input = nullptr;
	Button *save_key_btn = nullptr;
	RichTextLabel *chat_log = nullptr;
	LineEdit *input_line = nullptr;
	Button *send_btn = nullptr;
	Label *status_label = nullptr;
	HTTPRequest *http_request = nullptr;

	bool is_requesting = false;
	Array conversation_history;

	void _on_input_submitted(const String &p_text);
	void _on_send_pressed();
	void _on_save_key_pressed();
	void _on_clear_pressed();
	void _on_quick_prompt_player();
	void _on_quick_prompt_scene();
	void _on_request_completed(int p_status, int p_code, const PackedStringArray &p_headers, const PackedByteArray &p_data);

	String _get_active_api_key() const;
	void _send_prompt();

protected:
	static void _bind_methods();

public:
	LovableAIDock();
	~LovableAIDock();
};

#endif // TOOLS_ENABLED
