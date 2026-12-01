/**************************************************************************/
/*  lovable_ai_editor_plugin.cpp                                          */
/**************************************************************************/

#include "lovable_ai_editor_plugin.h"

#ifdef TOOLS_ENABLED
#include "lovable_ai_dock.h"

void LovableAIEditorPlugin::_bind_methods() {
}

LovableAIEditorPlugin::LovableAIEditorPlugin() {
	dock = memnew(LovableAIDock);
	dock->set_name("Lovable AI");
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock);
}

LovableAIEditorPlugin::~LovableAIEditorPlugin() {
	if (dock) {
		remove_control_from_docks(dock);
		memdelete(dock);
		dock = nullptr;
	}
}

#endif // TOOLS_ENABLED
