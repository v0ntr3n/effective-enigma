#pragma once

struct lua_State;

namespace gclient::bindings {

void registerSpineBindings(lua_State* L);
void clearSpineCache();

}
