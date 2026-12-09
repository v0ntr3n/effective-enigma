#pragma once

struct lua_State;

namespace gclient::bindings {

void InstallNetworkResilienceHookImpl(lua_State* L);

}
