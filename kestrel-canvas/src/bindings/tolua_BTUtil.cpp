#include "tolua_BTUtil.h"
#include "BTUtil.h"

#ifndef GCLIENT_USE_COCOS2DX
#define GCLIENT_USE_COCOS2DX 1
#endif

#include "CCLuaEngine.h"
#include "cocos2d.h"
#include "tolua_fix.h"
#include "common/LuaBindTemplates.h"

#include <string>
#include <vector>

USING_NS_CC;

namespace gclient::lua_bind {
template <> struct ToluaObjTag<CCString>     { static constexpr const char* name = "CCString"; };
template <> struct ToluaObjTag<CCArray>      { static constexpr const char* name = "CCArray"; };
template <> struct ToluaObjTag<CCDictionary> { static constexpr const char* name = "CCDictionary"; };
template <> struct ToluaObjTag<CCInteger>    { static constexpr const char* name = "CCInteger"; };
} // namespace gclient::lua_bind

namespace {

using gclient::lua_bind::FixedName;
using gclient::lua_bind::ToluaArgTraits;
using gclient::lua_bind::bindTolua;
using gclient::lua_bind::bindToluaObjRet;
using gclient::lua_bind::extractAxObject;
using gclient::lua_bind::getAxObject;
using gclient::lua_bind::pushToluaReturn;
using gclient::lua_bind::registerToluaClass;

// Preserves exact tolua++ 2-return-value convention `(ret, str)` for `std::string&` signatures.
template <FixedName FnName, auto Fn>
int bindBTUtilStrRef(lua_State* tolua_S) {
    tolua_Error err{};
    if (!tolua_isusertable(tolua_S, 1, "BTUtil", 0, &err) ||
        !tolua_iscppstring(tolua_S, 2, 0, &err) ||
        !tolua_isnoobj(tolua_S, 3, &err)) {
        const std::string msg = std::string("#ferror in function '") + FnName.c_str() + "'.";
        tolua_error(tolua_S, msg.c_str(), &err);
        return 0;
    }
    std::string input = ToluaArgTraits<std::string>::get(tolua_S, 2);
    pushToluaReturn(tolua_S, Fn(input), "CCArray");
    tolua_pushcppstring(tolua_S, input);
    return 2;
}

int tolua_BTUtil_split00(lua_State* tolua_S) {
    tolua_Error tolua_err{};
    if (!tolua_isusertable(tolua_S, 1, "BTUtil", 0, &tolua_err) ||
        !tolua_iscppstring(tolua_S, 2, 0, &tolua_err)) {
        tolua_error(tolua_S, "#ferror in function 'split'.", &tolua_err);
        return 0;
    }

    std::string str = ToluaArgTraits<std::string>::get(tolua_S, 2);
    auto* outVec = (lua_type(tolua_S, 4) == LUA_TUSERDATA &&
                    tolua_isusertype(tolua_S, 4, "vector<string>", 0, &tolua_err))
        ? static_cast<std::vector<std::string>*>(tolua_tousertype(tolua_S, 4, nullptr))
        : nullptr;
    std::vector<std::string> localOut;
    std::vector<std::string>& target = outVec ? *outVec : localOut;

    bool ok = false;
    if (tolua_isnumber(tolua_S, 3, 0, &tolua_err)) {
        ok = BTUtil::split(str, static_cast<char>(tolua_tonumber(tolua_S, 3, 0)), target);
    } else if (tolua_iscppstring(tolua_S, 3, 0, &tolua_err)) {
        ok = BTUtil::split(str, ToluaArgTraits<std::string>::get(tolua_S, 3), target);
    } else {
        tolua_error(tolua_S, "#ferror in function 'split'.", &tolua_err);
        return 0;
    }

    tolua_pushboolean(tolua_S, ok ? 1 : 0);
    tolua_pushcppstring(tolua_S, str);
    return 2;
}

int tolua_BTUtil_checkType00(lua_State* tolua_S) {
    tolua_Error tolua_err{};
    if (!tolua_isusertable(tolua_S, 1, "BTUtil", 0, &tolua_err) ||
        !tolua_iscppstring(tolua_S, 3, 0, &tolua_err) ||
        !tolua_isnoobj(tolua_S, 4, &tolua_err)) {
        tolua_error(tolua_S, "#ferror in function 'checkType'.", &tolua_err);
        return 0;
    }
    CCObject* obj = extractAxObject(tolua_S, 2);
    std::string typeName(tolua_tocppstring(tolua_S, 3, ""));
    tolua_pushboolean(tolua_S, (obj && BTUtil::checkType(obj, typeName)) ? 1 : 0);
    tolua_pushcppstring(tolua_S, typeName);
    return 2;
}

template <typename T>
bool tryPushClassDesc(lua_State* L, const char* tag, tolua_Error* err) {
    if (!tolua_isusertype(L, 2, tag, 0, err)) return false;
    tolua_pushcppstring(L, ClassInfo::description(getAxObject<T>(L, 2, tag)));
    return true;
}

int tolua_BTUtil_ClassInfo_description(lua_State* tolua_S) {
    tolua_Error err{};
    if (tolua_isusertable(tolua_S, 1, "ClassInfo", 0, &err) && tolua_isnoobj(tolua_S, 3, &err)) {
        if (tolua_isusertype(tolua_S, 2, "CCPoint", 0, &err)) {
            auto* pt = (lua_type(tolua_S, 2) == LUA_TUSERDATA)
                ? static_cast<CCPoint*>(tolua_tousertype(tolua_S, 2, nullptr))
                : nullptr;
            const std::string desc = pt ? ClassInfo::description(*pt) : "CCPoint(null)";
            lua_pushlstring(tolua_S, desc.data(), desc.size());
            return 1;
        }
        if (tryPushClassDesc<CCInteger>(tolua_S, "CCInteger", &err) ||
            tryPushClassDesc<CCString>(tolua_S, "CCString", &err) ||
            tryPushClassDesc<CCDictionary>(tolua_S, "CCDictionary", &err) ||
            tryPushClassDesc<CCArray>(tolua_S, "CCArray", &err)) {
            return 1;
        }
    }
    (void)(tolua_isusertable(tolua_S, 1, "ClassInfo", 0, &err) &&
           tolua_isusertype(tolua_S, 2, "CCArray", 0, &err) &&
           tolua_isnoobj(tolua_S, 3, &err));
    tolua_error(tolua_S, "#ferror in function 'description'.", &err);
    return 0;
}

} // namespace

TOLUA_API int tolua_BTUtil_open(lua_State* tolua_S) {
    tolua_open(tolua_S);
    for (const char* t : {"CCPoint", "CCString", "cocos2d::CCLuaValue", "ClassInfo", "BTUtil",
                          "vector<string>", "CCInteger", "cocos2d::CCArray", "CCObject", "CCDictionary", "CCArray"}) {
        tolua_usertype(tolua_S, t);
    }
    tolua_module(tolua_S, nullptr, 0);
    tolua_beginmodule(tolua_S, nullptr);

    tolua_constant(tolua_S, "kBT_PLATFORM_IOS", static_cast<lua_Number>(kBT_PLATFORM_IOS));
    tolua_constant(tolua_S, "kBT_PLATFORM_ANDROID", static_cast<lua_Number>(kBT_PLATFORM_ANDROID));

    static const luaL_Reg kBTUtilFuncs[] = {
        {"randomseed",              bindTolua<"BTUtil", "randomseed", &BTUtil::randomseed>},
        {"random",                  bindTolua<"BTUtil", "random", &BTUtil::random>},
        {"split",                   tolua_BTUtil_split00},
        {"cutString",               bindToluaObjRet<"BTUtil", "cutString", "CCArray", &BTUtil::cutString>},
        {"splitString",             bindBTUtilStrRef<"splitString", &BTUtil::splitString>},
        {"checkType",               tolua_BTUtil_checkType00},
        {"getSvrTimeInterval",      bindTolua<"BTUtil", "getSvrTimeInterval", &BTUtil::getSvrTimeInterval>},
        {"syncTime",                bindTolua<"BTUtil", "syncTime", &BTUtil::syncTime>},
        {"getPlatform",             bindTolua<"BTUtil", "getPlatform", &BTUtil::getPlatform>},
        {"setGuideState",           bindTolua<"BTUtil", "setGuideState", &BTUtil::setGuideState>},
        {"getGuideState",           bindTolua<"BTUtil", "getGuideState", &BTUtil::getGuideState>},
        {"isSimulator",             bindTolua<"BTUtil", "isSimulator", &BTUtil::isSimulator>},
        {"getDebugStatus",          bindTolua<"BTUtil", "getDebugStatus", &BTUtil::getDebugStatus>},
        {"unscheduleAll",           bindTolua<"BTUtil", "unscheduleAll", &BTUtil::unscheduleAll>},
        {"isAppStore",              bindTolua<"BTUtil", "isAppStore", &BTUtil::isAppStore>},
        {"getMd5SumByString",       bindBTUtilStrRef<"getMd5SumByString", &BTUtil::getMd5SumByString>},
        {"getLuaOrigPackagePath",   bindTolua<"BTUtil", "getLuaOrigPackagePath", &BTUtil::getLuaOrigPackagePath>},
        {"insertToSearchPathBegin", bindTolua<"BTUtil", "insertToSearchPathBegin", &BTUtil::insertToSearchPathBegin>},
        {"getBTOnlineType",         bindTolua<"BTUtil", "getBTOnlineType", &BTUtil::getBTOnlineType>},
        {"sortUrlString",           bindBTUtilStrRef<"sortUrlString", &BTUtil::sortUrlString>},
        {"exitNow",                 bindTolua<"BTUtil", "exitNow", &BTUtil::exitNow>},
        {"TimeStart",               bindTolua<"BTUtil", "TimeStart", &BTUtil::TimeStart>},
        {"TimeEnd",                 bindTolua<"BTUtil", "TimeEnd", &BTUtil::TimeEnd>},
    };
    registerToluaClass(tolua_S, "BTUtil", "", kBTUtilFuncs);

    static constexpr luaL_Reg kClassInfoFuncs[] = {{"description", tolua_BTUtil_ClassInfo_description}};
    registerToluaClass(tolua_S, "ClassInfo", "", kClassInfoFuncs);

    tolua_endmodule(tolua_S);
    return 1;
}
