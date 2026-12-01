/**************************************************************************/
/*  register_types.cpp                                                    */
/**************************************************************************/

#include "register_types.h"

#ifdef TOOLS_ENABLED
#include "core/object/class_db.h"
#include "editor/editor_node.h"
#include "lovable_ai_dock.h"
#include "lovable_ai_editor_plugin.h"
#endif

void initialize_lovable_ai_module(ModuleInitializationLevel p_level) {
#ifdef TOOLS_ENABLED
	if (p_level == MODULE_INITIALIZATION_LEVEL_EDITOR) {
		GDREGISTER_CLASS(LovableAIDock);
		GDREGISTER_CLASS(LovableAIEditorPlugin);
		EditorPlugins::add_by_type<LovableAIEditorPlugin>();
	}
#endif
}

void uninitialize_lovable_ai_module(ModuleInitializationLevel p_level) {
	if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
		return;
	}
}
