#pragma once

#include <cstddef>

struct lua_State;

namespace gclient::bindings {

void registerSpineBindings(lua_State* L);
std::size_t purgeUnusedSpineCache();
void clearSpineCache();

}
