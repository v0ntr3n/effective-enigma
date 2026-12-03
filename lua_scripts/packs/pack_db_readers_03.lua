local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall
_R("game/game_TM/dbReader_TM/HeroFragmentInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getDirectInfoById",764)
function getDBNameConfig(a)
return{databaseName="timeMachine_hero",tableName="timeMachine_item_soul"}
end
_B(_M,"getTidByHeroId",5286,"getFragmentRowByHeroId",4023,"getIdsByCompositId",2485) end)
_R("game/game_TM/dbReader_TM/HeroReader",function(...) module(...,seeall("game.dbReader.HeroReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_hero",tableName="timeMachine_hero"}
end end)
_R("game/game_TM/dbReader_TM/LevelLimitReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)_config=nil
_B(_M,"getConfig",2968)
function getDBNameConfig(a)
return{databaseName="timeMachine_level_limit",tableName="timeMachine_level_limit"}
end end)
_R("game/game_TM/dbReader_TM/LevelUpExpReader",function(...) module(...,seeall"game.dbReader.BaseDBReader",_PS)HERO_CONFIG_ID=1 PLAYER_CONFIG_ID=2
_B(_M,"_getConfigById",4013)
function getTotalExpByIdAndLevel(a,b,c)c=tonumber(c)if not c or c<=0 then return 0 end local d=tonumber(b)or b if not d then return 0 end if a._totalExpCache==nil then a._totalExpCache={}end local e=a._totalExpCache[d]if e==nil then local f=a:_getConfigById(b)local g=(f and tonumber(f.exp_0))or 0 e={[0]=g,_maxBuilt=0}a._totalExpCache[d]=e end local h=c-1 if e[h]==nil then local i=a:_getConfigById(b)local j=e._maxBuilt or 0 local k=e[j]or 0 for l=j+1,h do local m=(i and tonumber(i["exp_"..l]))or 0 k=k+m e[l]=k end if h>j then e._maxBuilt=h end end return e[h]or 0 end
_B(_M,"getNextLevelNeedExpById",4569)
function getLevelByTotalExp(a,b,c,d)c=tonumber(c)c=c or 1 local e=c+1 local f=c while b>=a:getTotalExpByIdAndLevel(d,e)do if a:checkLevelCanUp(d,f)==false then break end f=f+1 e=e+1 end return f end
function checkLevelCanUp(a,b,c)c=tonumber(c)local d=c local e="exp_"..d local f=tonumber(a:_getConfigById(b)[e])if f==nil then return false end return true end
function getDBNameConfig(a)return{databaseName="timeMachine_level_up_exp",tableName="timeMachine_level_up_exp"}end end)
_R("game/game_TM/dbReader_TM/NormalInfoReader",function(...) module(...,seeall("game.dbReader.NormalInfoReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_item",tableName="timeMachine_item_normal"}
end end)
_R("game/game_TM/dbReader_TM/OpenSwitchReader",function(...) module(...,seeall("game.dbReader.OpenSwitchReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_function_node",tableName="timeMachine_function_node"}
end end)
_R("game/game_TM/dbReader_TM/PlayerTitleReader",function(...) module(...,seeall("game.dbReader.PlayerTitleReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_player_title",tableName="timeMachine_player_title"}
end end)
_R("game/game_TM/dbReader_TM/PriceIconReader",function(...) module(...,seeall("game.dbReader.PriceIconReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_priceicon",tableName="timeMachine_resource_des"}
end end)
_R("game/game_TM/dbReader_TM/RandGiftInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getRandGiftInfoById",764)
function getDBNameConfig(a)
return{databaseName="timeMachine_item",tableName="timeMachine_item_randgift"}
end end)
_R("game/game_TM/dbReader_TM/ShopConfigReader",function(...) module(...,seeall("game.dbReader.ShopConfigReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_shop",tableName="timeMachine_shop_config"}
end end)
_R("game/game_TM/dbReader_TM/ShopTimeMachineTreasureReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getShopWareItemById",764)
function getDBNameConfig(a)
return{databaseName="timeMachine_shop",tableName="timeMachine_treasure_ware"}
end end)
_R("game/game_TM/dbReader_TM/ShopWareTowerReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getShopWareItemById",764)
function getDBNameConfig(a)
return{databaseName="timeMachine_shop",tableName="timeMachine_tower_ware"}
end end)
_R("game/game_TM/dbReader_TM/SuperMapBuilderReader",function(...) module(...,seeall("game.dbReader.CommonDbNewReader"),_PS)
_B(_M,"ctor",1617)
function getDBNameConfig(a)
return{databaseName="timeMachine_clanContend",tableName="timeMachine_clanContend_build"}
end
_B(_M,"initData",148,"initAllDbData",4845,"getAllDbData",1785) end)
_R("game/game_TM/dbReader_TM/TreasureFragmentInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getBluePrintInfoById",764)
function getDBNameConfig(a)
return{databaseName="timeMachine_item_arm",tableName="timeMachine_item_treasure_fragment"}
end
_B(_M,"getIdsByCompositId",2486) end)
_R("game/game_TM/dbReader_TM/TreasureInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getFragmentInfoById",764,"getRowById",7632)
function getDBNameConfig(a)
return{databaseName="timeMachine_item_arm",tableName="timeMachine_item_treasure"}
end
_B(_M,"getTreasureAdvanceItems",7386,"getTreasureAdvanceCoin",5019,"getTreasureExpGoodsTb",6310,"getTreasureAdvanceTotalCostItem",7372) end)
_R("game/game_TM/dbReader_TM/WorldChampionConfigReader",function(...) module(...,seeall("game.dbReader.WorldChampionConfigReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_world_champion",tableName="timeMachine_worldChampionConfig"}
end end)
