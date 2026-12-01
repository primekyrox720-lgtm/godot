/**************************************************************************/
/*  lovable_ai_editor_plugin.h                                            */
/**************************************************************************/

#pragma once

#ifdef TOOLS_ENABLED
#include "editor/plugins/editor_plugin.h"

class LovableAIDock;

class LovableAIEditorPlugin : public EditorPlugin {
	GDCLASS(LovableAIEditorPlugin, EditorPlugin);

	LovableAIDock *dock = nullptr;

protected:
	static void _bind_methods();

public:
	virtual String get_plugin_name() const override { return "Lovable AI"; }

	LovableAIEditorPlugin();
	~LovableAIEditorPlugin();
};

#endif // TOOLS_ENABLED
