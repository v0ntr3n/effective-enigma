local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RB=_P.rb
_R("game/dbReader/AchievementPointReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getAllIds(a)
if a._achievementPointReaderAllIds then
return a._achievementPointReaderAllIds
end
a._achievementPointReaderAllIds=super.getAllIds(a)
return a._achievementPointReaderAllIds
end
_B(_M,"getScoreById",1607)
function getInfoById(a,b)
local c=a:getRowById(b)
return{id=c.id,score=c.point,reward=c.reward}
end
function getIndexByScore(a,b)
local c=a:getAllIds()
for d,e in ipairs(c)do
local f=a:getRowById(e)
if b<f.point then
return d,e
end
end
return#c,c[#c]
end
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="achievement",tableName="achievement_point"}end end)
_R("game/dbReader/ActWheelRankConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"ctor",950)
function getDBNameConfig(a)
return{databaseName="activity_power_wheel",tableName="activity_power_wheel_config"}
end
_B(_M,"isCacheData",6)
function getBaseGoldById(a,b)local c=a:getRowById(b)return c["base_gold"]end
function getSignalAddGoldById(a,b)local c=a:getRowById(b)return c["gold_count"]end
function getMultiAddGoldById(a,b)
local c=a:getSignalAddGoldById(b)
return c*a:getMultiNumById(b)
end
function getFreeNumById(a,b)local c=a:getRowById(b)return c["free_num"]end
function getMultiNumById(a,b)local c=a:getRowById(b)return c["multi_number"]end
function getCostByTimes(a,b,c)
local d=a:getRowById(b)
local e=d["times"]
local f=d["cost_num"]
local g=0
for h,i in pairs(e)do
if c<=i then
return f[h]
end
g=math.max(i,g)
end
if c>=g then
return f[#f]
end
end
function getSignalIntergralById(a,b)local c=a:getRowById(b)return c["intergral"]end
function getMultiIntergralById(a,b)
local c=a:getSignalIntergralById(b)
return c*a:getMultiNumById(b)
end
function getGoldCostBuyItem(a)local b=a:getRowById(1)return b["gold_cost"]end
function getAllIntergral(a)local b=a:getRowById(1)return b and b["integral_box"] or {}end
function getBoxRewardByNum(a,b)
local c=a:getRowById(1)
local d="box_reward"..b
return c[d]
end
function getBoxRewardTypeByNum(a,b)
local c=a:getRowById(1)
local d=c["gift_type"]
return d[b]
end
function getRankNumberByType(a,b)
local c=a:getRowById(1)
local d=c["rank_max"]
return d[b]
end
function getCanLotteryNumByRank(a,b,c)
local d=a:getRowById(b)
local e=d["limit_vip"]
local f=d["limit_num"]
for g,h in pairs(e)do
if c<=h then
local i=f[g]
return true,i
end
end
return false
end end)
_R("game/dbReader/ActWheelRankRankReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"ctor",950)
function getDBNameConfig(a)
return{databaseName="activity_power_wheel",tableName="activity_power_wheel_ranklist"}
end
_B(_M,"isCacheData",6)
function getRankDataById(a,b)
local c=a:getAllIds()
local d={}
for e,f in pairs(c)do
local g=a:getRowById(f)
if g["wheel_id"]==b then
table.insert(d,g)
end
end
local h=function(a,b)
return a["id"]<b["id"]
end
table.sort(d,h)
return d
end end)
_R("game/dbReader/ActWheelRankReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"ctor",950)
function getDBNameConfig(a)
return{databaseName="activity_power_wheel",tableName="activity_power_wheel"}
end
_B(_M,"isCacheData",6)
function getDataByType(a,b)
local c=a:getAllIds()
local d={}
for e,f in pairs(c)do
local g=a:getRowById(f)
if g["wheel_id"]==b then
table.insert(d,f)
end
end
local h=function(a,b)
return a<b
end
table.sort(d,h)
return d
end end)
_R("game/dbReader/ActivityReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"ctor",950)
function getDBNameConfig(a)return{databaseName="activity",tableName="activity"}end
_B(_M,"getInfoById",1351)
function getNodeIdById(a,b)
local c=b and a:getInfoById(b)or nil
return c and c["function_node_id"]or nil
end
_B(_M,"isCacheData",6) end)
_R("game/dbReader/ActivityYuanxiaoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
rechargeConfig=require("game.dbReader.CommonDbReader"):new("activity_yuanxiao","activity_yuanxiao_recharge",true)
function getAllRechargeIds(a)return rechargeConfig:getAllIds()end
function getRechargeConfigById(a,b)
local c=rechargeConfig:getRowById(b)
local d={}
d.id=c.id
d.exchangeLimit=c.exchange_limit
d.rewards=c.reward
d.gold=c.gold
return d
end
function getDBNameConfig(a)
return{databaseName="activity_yuanxiao",tableName="activity_yuanxiao_big"}
end
function getConfig(a)
local b=g.festivalManager and g.festivalManager:getDb(g.festivalConst.ACTIVITY_FESTIVAL_YUANXIAO)or nil
return b and b:getRowById(1)or nil
end
function getBoxRewardByIndex(a,b)return a:getConfig()[string.format("box_reward%d",b)]end
_B(_M,"getInfoById",1351)
function _getYuanxiaoLimits(a)
if a._yuanxiaoLimits then return a._yuanxiaoLimits end
a._yuanxiaoLimits={}
local b=a:getConfig().yuanxiao_limit
for c,d in pairs(b)do
a._yuanxiaoLimits[d[1]]=d[2]
end
return a._yuanxiaoLimits
end
function getYuanxiaoMakeLimit(a,b)return a:_getYuanxiaoLimits()[b]or 0 end
function getMakeOnceScore(a)local b=a:getConfig()return b and b.points_per_time or 0;end
function getBoxPoints(a)
local b=a:getConfig()
return(b and type(b.points_box)=="table")and b.points_box or{};
end
_B(_M,"getYuanxiaoTypeArr",265)
function getYuanxiaoConfigById(a,b)
local c=a:getInfoById(b)
local d={}
d.id=c.id
d.name=c.name
d.quality=c.quality or 1
d.pic=c.pic
d.itemIds=c.item_id
return d
end end)
_R("game/dbReader/AffixReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)_nameMap=nil
function getAffixNameById(a,b)local c=a:getRowById(b)return c["display_name"]end
function getShowValue(a,b,c)
local d=a:getRowById(b)
if(d["type"]==2)then
return c/100 .."%"
else
return c
end
end
function getName(a,b)
if(a._nameMap==nil)then
a._nameMap={}
end
if(a._nameMap[b]==nil)then
a._nameMap[b]=a:getRowById(b)["display_name"]
end
return a._nameMap[b]
end
function getSortRecordList(a,b)
local c={}
for d,e in ipairs(b)do
local f=a:getRowById(e)
table.insert(c,f)
end
table.sort(c,a.sortFun)
return c
end
function sortFun(a,b)
if(a["sort_id"]<b["sort_id"])then
return true
end
return false
end
function getDBNameConfig(a)return{databaseName="affix",tableName="affix"}end end)
_R("game/dbReader/AllDbDataBaseReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"ctor",1617,"initData",148,"initAllDbData",4845,"getAllDbData",1785) end)
_R("game/dbReader/ArenaConfigReader",function()return function(...)
module(...,seeall("game.dbReader.BaseDBReader"),package.seeall)
function isCacheData(self)return true end
function getDBNameConfig(self)return{databaseName="arena",tableName="arena_config"}end
function getOffsetPicture(self,htid)local offset=self:getRowById(1).arena_offset for i,v in ipairs(offset)do
if tonumber(htid)==tonumber(v[1])then return v[2]end end return offset and offset[1]and offset[1][2]or nil
end
end end,true)
_R("game/dbReader/ArenaDialogReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
RANGE_CONST={3,21}
_dialogData=nil
function readAndCache(a)
a._dialogData={}
local b=a:getAllIds()
for c,d in ipairs(b)do
a._dialogData[d]=a:getRowById(d).arena_dialog
end
end
function getDialog(a,b)return a._dialogData[b]end
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="arena",tableName="arena_string"}end end)
_R("game/dbReader/ArenaNPCReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)_posRangeCache=nil
function readAndCache(a)
a._NPCData={}
local b=a:getAllIds()
for c,d in ipairs(b)do
a._NPCData[d]=a:getRowById(d)
a._NPCData[d].rand_name=nil
end
end
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="arena",tableName="arena_npc"}end
function getDataByPosition(a,b)
if a._posRangeCache then
local c=a._NPCData[a._posRangeCache]
if b<c.rank_area[1]then
return a:getDataByPosRange(b,1,a._posRangeCache-1)
elseif b<=c.rank_area[2]then
return c
else
return a:getDataByPosRange(b,a._posRangeCache+1,(#a._NPCData)-1)
end
else
return a:getDataByPosRange(b,1,(#a._NPCData)-1)
end
end
function getDataByPosRange(a,b,c,d)
for e=c,d do
local f=a._NPCData[e]
if b<=f.rank_area[2]then
a._posRangeCache=e
return f
end
end
return a._NPCData[#a._NPCData]
end end)
_R("game/dbReader/ArmInfoReader",function(...) return _RB"DbSchemaRegistry".get("game.dbReader.ArmInfoReader") end)
_R("game/dbReader/ArmWashConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
ArmConst=_RC"ArmConst"
function getDBNameConfig(a)
return{databaseName="euquipment_wash",tableName="equipment_wash_config"}
end
_B(_M,"getConfig",2968)
function getWashUse(a)return a:getConfig()["wash_use"]end
function getTranslateUse(a)return a:getConfig()["translate_use"]end
function getWashItemUse(a)return a:getConfig()["use_item"]end
function getWashGoldUse(a)return a:getConfig()["use_gold"]end
function getLevelRequire(a)return a:getConfig()["level_require"]end
function getWeapon(a)return a:getConfig()["weapon_1"]end
function getWeaponTimes(a)return a:getConfig()["weapon_times"]end
function getWeaponDataByTimes(a,b)
for c,d in ipairs(a:getWeaponTimes())do
if b<=d then
return a:getWeapon()[c]
end
end
end
function getHelmet(a)return a:getConfig()["helmet_1"]end
function getHelmetTimes(a)return a:getConfig()["helmet_times"]end
function getHelmetDataByTimes(a,b)
for c,d in ipairs(a:getHelmetTimes())do
if b<=d then
return a:getHelmet()[c]
end
end
end
function getCloth(a)return a:getConfig()["cloth_1"]end
function getClothTimes(a)return a:getConfig()["cloth_times"]end
function getClothDataByTimes(a,b)
for c,d in ipairs(a:getClothTimes())do
if b<=d then
return a:getCloth()[c]
end
end
end
function getNeckLace(a)return a:getConfig()["necklace_1"]end
function getNeckLaceTimes(a)return a:getConfig()["necklace_times"]end
function getNeckLaceDataByTimes(a,b)
for c,d in ipairs(a:getNeckLaceTimes())do
if b<=d then
return a:getNeckLace()[c]
end
end
end
function getWashMindLevel(a)return a:getConfig()["wash_mind_level"]end
function getNoteByType(a,b)
if b==ArmConst.ARM_TYPE_1 then
return a:getConfig()["weapon_attr"]
elseif b==ArmConst.ARM_TYPE_2 then
return a:getConfig()["helmet_attr"]
elseif b==ArmConst.ARM_TYPE_3 then
return a:getConfig()["cloth_attr"]
elseif b==ArmConst.ARM_TYPE_4 then
return a:getConfig()["necklace_attr"]
end
end end)
_R("game/dbReader/AstrolabePageReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
AstrolabePageDto=_RS"astrolabe.AstrolabePageDto"
function getAstrolabeDto(a,b)
local c=a:getRowById(b)
local d=AstrolabePageDto:new()
d:parseDbTable(c)
return d
end
function getAllIds(a)
if a._pageAllIds then
return a._pageAllIds
end
a._pageAllIds=super.getAllIds(a)
table.sort(a._pageAllIds)
return a._pageAllIds
end
function getAllAstrolabePageDto(a)
if a._allPages then
return a._allPages
end
a._allPages={}
local b=a:getAllIds()
for c,d in ipairs(b)do
a._allPages[#a._allPages+1]=a:getAstrolabeDto(d)
end
return a._allPages
end
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="destiny",tableName="destiny_page"}end end)
_R("game/dbReader/AstrolabeReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
AstrolabeDto=_RS"astrolabe.AstrolabeDto"
function getAstrolabeDto(a,b)
local c=a:getRowById(b)
local d=AstrolabeDto:new()
d:parseDbTable(c)
return d
end
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="destiny",tableName="destiny"}end end)
_R("game/dbReader/AttrMapBaseReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)recordMap=nil
function getRowById(a,b)
if a.recordMap==nil then
a.recordMap={}
end
local c=a.recordMap[b]
if c==nil then
c=super.getRowById(a,b)
if c==nil then return nil end
local d=a._attrMaps
if d then
for e=1,#d do
local f=d[e]
local g,h=f[1],f[2]
local i={}
local j=c[h]
if type(j)=="table"then
for k,l in ipairs(j)do
if type(l)=="table"and l[1]~=nil then
i[l[1]]=l[2]
end
end
end
c[g]=i
end
end
local m=a._emptyMaps
if m then
for n=1,#m do
c[m[n]]={}
end
end
a.recordMap[b]=c
end
return c
end
function _getSpiritExpGoodsTbImpl(a)
local b={}
local c=a:getIdsByConditionStr(string.format('if_exp = "%d"',1))
local d=a._spiritExpPositiveOnly
for e,f in ipairs(c)do
local g=a:getRowById(f)
if not d or g.enhance_provide_exp>0 then
table.insert(b,g)
end
end
table.sort(b,function(a,b)
return a.enhance_provide_exp>b.enhance_provide_exp
end)
return b
end end)
_R("game/dbReader/AwakeCopyConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)_id=1
function getDBNameConfig(a)return{databaseName="awakeCopy",tableName="awakeCopy_config"}end
_B(_M,"getCopyConfig",729)
function getCopyOpenGuildLevel(a)local b=a:getCopyConfig()return b["clan_level"]end
function getCopyOpenLevel(a)local b=a:getCopyConfig()return b["copy_open_lv"]end
function getAttackTimes(a)local b=a:getCopyConfig()return b["challenge_times"]end
function getAssitTimes(a)local b=a:getCopyConfig()return b["help_times"]end
function getBuyCost(a)local b=a:getCopyConfig()return b["buy_cost"]end
function getFightThrice(a)local b=a:getCopyConfig()return b["fight_thrice"]end
function getFightNum(a)local b=a:getCopyConfig()return b["fight_num"]end end)
_R("game/dbReader/AwakeInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="item",tableName="item_jewel"}end
_B(_M,"getRowById",7632,"getAwakeAdvanceTotalCostItem",7372) end)
_R("game/dbReader/BackgroundReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"isCacheData",8)
function getInfoById(a,b)
local c=a:getRowById(b)
local d={}
d.id=c.id
d.name=c.name
d.nextId=c.next_background_id
d.pic=c.pic
d.effectIds={}
local e=1
while(true)do
local f=c[string.format("bg_effect_%d",e)]
if f and#f>0 then
local g=f[2][1]+math.random(-1,1)*f[2][2]
local h=f[3][1]+math.random(-1,1)*f[3][2]
d.effectIds[#d.effectIds+1]={id=f[1],x=g,y=h}
else
break
end
e=e+1
end
return d
end
function getIdArrById(a,b)
local c={}
local d=b
while true do
c[#c+1]=d
local e=a:getInfoById(d)
d=e.nextId
if not d then
break
end
end
return c
end
function getDBNameConfig(a)return{databaseName="background",tableName="background"}end end)
_R("game/dbReader/BagDBReader",function(...) return _RB"DbSchemaRegistry".get("game.dbReader.BagDBReader") end)
_R("game/dbReader/BeautySkillReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="beauty",tableName="beauty"}end
function getRowById(a,b)return super.getRowById(a,b)end
function getBaseSkill(a,b)if not a.skillIds then a:_init()end return a.skillIds[b][1]or 1 end
function getSkillRecord(a,b,c)
if not a.skillIds then a:_init()end
if c<=0 then return nil end
local d=a.skillIds[b][c]
return d and a:getRowById(d)or nil
end
function getSkillTypeByQuality(a,b)
if not a.skillQuality then a:_init()end
local c={}
for d,e in ipairsByKey(a.skillQuality)do
if e==b then
table.insert(c,d)
end
end
return c
end
function getAllSkillTypes(a)if not a.skillTypes then a:_init()end return a.skillTypes end
function _init(a)
a.skillIds={}
a.skillQuality={}
a.skillTypes={}
local b=a:getAllIds()
for c,d in ipairs(b)do
local e=a:getRowById(d)
local f=e.type
local g=e.level
if not a.skillIds[f]then a.skillIds[f]={}end
a.skillIds[f][g]=d
if g==1 then
table.insert(a.skillTypes,f)
a.skillQuality[f]=e.quality
end
end
end end)
_R("game/dbReader/BingShuInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getRowById(a,b)
if(a.recordMap==nil)then
a.recordMap={}
end
local c=a.recordMap[b]
if(c==nil)then
c=super.getRowById(a,b)
local d={}
local e={}
local f={}
local h={}
for i,j in ipairs(c["base_ids"])do
d[j[1]]=j[2]
end
for k,l in ipairs(c["grow_ids"])do
e[l[1]]=l[2]
end
f[0]={}
h[0]={}
local m=c.bingshu_data_id
m[0]=0
for n,o in ipairs(m)do
local p=g.databaseManager.bingShuDataReader:getRowById(o)
f[n]=a:addAttrMap(f[n-1],p.bingshu_attrs)
h[n]=a:addAttrMap(h[n-1],p.bingshu_attrs_all)
end
c["attrBaseMap"]=d
c["attrGrowMap"]=e
c["attrProgressAddMap"]=f
c["attrProgressAddAllMap"]=h
a.recordMap[b]=c
end
return c
end
_B(_M,"addAttrMap",5344)
function getDBNameConfig(a)return{databaseName="bingShu",tableName="bingshu"}end end)
_R("game/dbReader/BookBaseReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"isCacheData",8)
function getOutputData(a,b)
local c={}
local d=a:getRowById(b)
for e,f in ipairs(g.bookBonusConst.OUTPUT_CONST)do
local h=d[f]
if(a._bookAllowNil or h)and h~=0 then
table.insert(c,{e,h})
end
end
return c
end end)
_R("game/dbReader/BrochureStrengthenConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getConfig",2968)
function getBaseIds(a)return a:getConfig()["base_ids"]end
function getUpgradeIds(a)return a:getConfig()["upgrade_ids"]end
function getPreUpgradeIds(a)return a:getConfig()["upgrade_percent_ids"]end
function getUpgradeAddByLevelAndIndex(a,b,c)
local d=a:getConfig()["upgrade_add"]
return d[b][c]
end
function getPreUpgradeAddByLevelAndIndex(a,b,c)
local d=a:getConfig()["upgrade_percent_add"]
return d[b][c]
end
function getStrengthenAddByLevelAndIndex(a,b,c)
local d=a:getConfig()["strengthen_add"]
return d[b][c]
end
function getStrengthenMaxAddByLevelAndIndex(a,b,c)
local d=a:getConfig()["strengthen_max_value"]
return d[b][c]
end
function getStrengthenCostByLevel(a,b)local c=a:getConfig()["strengthen_cost"]return c[b]end
function getUpgradeCostByLevel(a,b)local c=a:getConfig()["upgrade_cost"]return c[b]end
function getOpenQuickNeed(a)
local b=a:getConfig()
local c=b["fast_strengthen"][1]
local d=b["fast_strengthen"][2]
return c,d
end
function getAddPointNeedLevel(a,b)
local c=a:getConfig()
local d=c["get_strategy"]
for e,f in pairs(d)do
if f[1]==b then
return f[2]
end
end
end
function getNoteByType(a,b)local c=a:getConfig()return c["intro"][b][2]end
function getDBNameConfig(a)return{databaseName="brochure",tableName="brochure_strategy"}end end)
_R("game/dbReader/BrochureStrengthenReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="brochure",tableName="brochure_getStrategy"}end
function getIdsByType(a,b)
if not b then
return
end
local c={}
local d=a:getAllIds()
for e,f in ipairs(d)do
local g=a:getRowById(f)
if g["type"]==b then
table.insert(c,f)
end
end
return c
end
function getNextIdByTypeAndValue(a,b,c)
local d=a:getIdsByType(b)
for e,f in ipairs(d)do
local g=a:getRowById(f)
if g["need"]>c then
return f,g["need"]
end
end
end
function getAddValueById(a,b)local c=a:getRowById(b)return c["strategy"]end end)
_R("game/dbReader/BufferReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getInfoById",1351)
function script(a,b)
if not a or a==""then return nil end
local c="function fun(owner,caster,counter,attacker,defender,info) local data = 0 %s return data end return fun"
c=string.format(c,a)
local d=loadstring(c)
LuaAssert(d,"lua buffer表填写错误:",b,a)
return d()
end
function getDBNameConfig(a)return{databaseName="fightBaseData",tableName="buffer"}end end)
_R("game/dbReader/CelebrityReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getInfoById",764)
function getCostByTimes(a,b,c)
local d=a:getInfoById(b);
if next(d["meet_item_cost"])then
for e,f in pairs(d["meet_item_cost"])do
return f[1],f[2]
end
return lang("translate_820")
end
end
function getDataIdsBycountryId(a,b)
local c=a:getIdsByConditionStr(string.format('contry == "%d"',b))
return c
end
function getDBNameConfig(a)return{databaseName="celebrity",tableName="celebrity"}end end)
_R("game/dbReader/ClanBattleCityReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="clan",tableName="clanBattle_city"}end
_B(_M,"getClanBattleCityByID",764)
function getEnterReward(a,b)
if not b then
return
end
local c=a:getRowById(b)
return c["enter_contribute"]
end
function getKillReward(a,b)
if not b then
return
end
local c=a:getRowById(b)
return c["kill_contribute"]
end
function getMoreKillReward(a,b,c)
if not b then
return
end
local d=a:getRowById(b)
if d then
local e=d["more_kill_contribute"]
for f,g in pairs(e)do
local h=g[1]
local i=g[2]
if c<=h then
return i
end
end
end
end
function getMaxBattlePeople(a,b)
if not b then
return
end
local c=a:getRowById(b)
return c["battle_people"]
end
function getSignLimitRank(a,b)
if not b then
return
end
local c=a:getRowById(b)
return c["contribute_rank"]
end
function getSignLimitLv(a,b)
if not b then
return
end
local c=a:getRowById(b)
return c["baoming_level"]
end end)
_R("game/dbReader/ClanBattleConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)_id=1
function getDBNameConfig(a)return{databaseName="clan",tableName="clanBattle_config"}end
_B(_M,"getClanBattleConfig",729)
function getClanBattleOpenLevel(a)
local b=a:getRowById(a._id)
if b then
return b["clan_level"]
end
end
function getClanBattleDes(a)
local b=a:getRowById(a._id)
if b then
return b["signup_time"],b["battle_time"],b["signup_time_out"],b["battle_time_out"]
end
end
function getClanBattleDesCount(a)
local b=a:getRowById(a._id)
if b then
return b["countdown"]
end
end
function getClanBattlePrepareTime(a)
local b=a:getRowById(a._id)
if b then
return b["prepare_time"]
end
end
function getClanBattleJijieTime(a)
local b=a:getRowById(a._id)
if b then
return b["invite_time"]
end
end
function getClanBattleJijieLimit(a)
local b=a:getRowById(a._id)
if b then
return b["invite_limit"]
end
end
function getSignUpBeginTime(a)
local b=a:getRowById(a._id)
if b then
return b["sign_up_begin"]
end
end
function getSignUpLastTime(a)
local b=a:getRowById(a._id)
if b then
return b["sign_up_time"]
end
end
function getKillLimit(a)
local b=a:getRowById(a._id)
if b then
return b["kill_limit"]
end
end
function getSecondBattleBeginTimeOffset(a)
local b=a:getRowById(a._id)
if b then
return b["second_battle_begin_time"]
end
end
function getFirstBattleBeginTime(a)
local b=a:getRowById(a._id)
local c={}
local d=0
if b then
local e=a:getSignUpBeginTime()
local f=a:getSignUpLastTime()
local g=b["first_battle_begin_time"]
if type(g)=="table"then
if next(g)==nil then
c[1]=g
else
for h,i in pairs(g)do
c[h]=e+f+i
end
end
return c
else
return{g,g}
end
end
end
function getBattleLastTime(a)
local b=a:getRowById(a._id)
if b then
return b["battle_last"]
end
end
function getClanBattleSelectCityTime(a)
local b=a:getRowById(a._id)
if b then
return b["choose_city_time"]
end
end
function getClanBattleJoinReward(a)
local b=a:getRowById(a._id)
if b then
return b["join_reward"]
end
end
function getClanBattleJoinRewardNum(a)
local b=a:getRowById(a._id)
if b then
return b["join_reward"][1][2]
end
end
function getBattleWeek(a)
local b=a:getRowById(a._id)
if b then
local c=b["battle_afew_weeks"]
local d={}
for e,f in ipairs(c)do
local g=f+1
if g>7 then
g=g-7
end
table.insert(d,g)
end
return d
end
end end)
_R("game/dbReader/ClanBuildReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="clan",tableName="clan_build"}end
_B(_M,"getClanBuildById",1350,"getNameById",2492,"getOpenLevel",2874,"getMaxLevel",2873,"getUpScore",4896,"getAddEffect",2491) end)
_R("game/dbReader/ClanCopyReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="clan",tableName="clan_copy"}end
_B(_M,"getAllChaptersID",873)
function getChapterById(a,b)
if b then
local c=a:getRowById(b)
return c
end
end
function getFisrtChapterId(a)
local b=a:getAllIds()
for c,d in pairs(b)do
local e=a:getRowById(d)
if not e["preposition_copy_id"]then
return d
end
end
end end)
_R("game/dbReader/ClanIconReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="clan",tableName="clan_image"}end
_B(_M,"getInfoById",1351)
function getIconPathById(a,b)
local c=a:getRowById(b)
if c then
return string.format("%s%s",g.resPathConst.GameImage,c["pic"])
end
end end)
_R("game/dbReader/ClanPrivilegeReader",function()return function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
local _M_CLS=getfenv(1)
_viceLeaderCol="appointerpost_1"
_eldersCol="appointerpost_2"
function getDBNameConfig(a)return{databaseName="clan",tableName="clan_privilege"}end
_B(_M,"getAllPostID",265,"getInfoByPost",1350,"getNameByPost",2493)
local BOOL_COLS={
canAddmember="clan_addmember",
canSubmember="clan_submember",
refuseMember="reject",
canAppointMember="appointerpost_3",
canEditSlogan="compile_manifesto",
canEditPost="compile_announcement",
canBuildingUp="building_up",
canResetCopy="clan_copy",
canLegionTuji="assault",
canRename="change_name",
canChangeIcon="change_icon",
canChangePassword="password",
canSetQQ="set_qq",
canClanBattle="is_clan_battle",
}
for fnName,colName in pairs(BOOL_COLS)do
_M_CLS[fnName]=function(a,b)
local c=a:getRowById(b)
if c then return tonumber(c[colName]or 0)>0 end
end
end
function canAppointViceLeader(a,b)
local c=a:getRowById(b)
if c then return tonumber(c[a._viceLeaderCol]or 0)>0 end
end
function canAppointElders(a,b)
local c=a:getRowById(b)
if c then return tonumber(c[a._eldersCol]or 0)>0 end
end
_B(_M,"getConvokeNumber",3120,"canChooseCity",3119) end end,true)
_R("game/dbReader/ClanReader",function()return function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)local _M_CLS=getfenv(1)_id=1
function getDBNameConfig(a)return{databaseName="clan",tableName="clan"}end
local ROW_GETTERS={
getBuildLevel="build_lv",
getJoinLevel="add_lv",
getBuildCost="build_cost",
getCD="caln_cd",
getAllBuildCost="donate_reward",
getGainAllBuild="donate_calnreward",
getAllGainContribute="personal_reward",
getAllGainSchedule="donate_schedule",
getAllSchedule="schedule",
getClanCopyTujiCost="assault_cost",
getClanCopyTujiAddTimes="assault_addnum",
getClanCopyAttackTimes="clan_copy_fight_num",
getBuyTimesCost="buy_num_cost",
getRenameCost="rename_cost",
getMaxResetNumber="reset_num",
getMaxClanMember="num_limit",
getMaxRemoveMember="remove_num_limit",
getFightCd="fight_cd",
getImpeachLimit="impeach",
getSweepLevel="sweep_level",
}
for fnName,colName in pairs(ROW_GETTERS)do
_M_CLS[fnName]=function(a)
local b=a:getRowById(a._id)
if b then return b[colName]end
end
end
local INDEXED_GETTERS={
getBuildCostByType="getAllBuildCost",
getClanBuildByBuildType="getGainAllBuild",
getContributeByBuildType="getAllGainContribute",
getProgressByBuildType="getAllGainSchedule",
}
for fnName,baseGetter in pairs(INDEXED_GETTERS)do
_M_CLS[fnName]=function(a,b)
if b then
local c=a[baseGetter](a)
if c then return c[b]end
end
end
end
function getRewardBySchedule(a,b,c)
if b and c then
local d=a:getRowById(a._id)
if d then
local e=nil
local f=d["schedule_level"]
if f and#f>0 then
for g,h in ipairs(f)do
if c<h then
e=g
break
end
end
if not e then e=#f+1 end
else
e=1
end
return d[string.format("schedule%d_reward_%d",e,b)]
end
end
end end end,true)
_R("game/dbReader/ClassicsWarConfigReader",function(...) module(...,seeall("game.dbReader.SingletonConfigBaseReader"),_PS)
getDbByKey=_getDbByKeyImpl
function getDBNameConfig(a)
return{databaseName="classicsWar",tableName="classics_war_config"}
end
function getCostByNum(a,b,c)
local d=0
for e=b+1,b+c do
d=d+a:_getPriceByTims(e)
end
return{g.priceTypeConst.GOLD,0,d}
end
function _getPriceByTims(a,b)
local c=a:getDbByKey("costNum")
for d=#c,1,-1 do
local e=c[d]
if b>=e[1]then
return e[2]
end
end
return 0
end end)
_R("game/dbReader/CommonDbNewReader",function(...) module(...,seeall("game.dbReader.CommonDbReader"),_PS)
function array(a)
local b=loadstring or load
a=string.gsub(a,"%[","{")
a=string.gsub(a,"%]","}")
return b(string.format("return %s",a))()
end end)
_R("game/dbReader/CommonDbReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)_dBNameConfig=nil _isCache=nil
function new(a,b,c,d)
if b==nil or c==nil then
Logger.showFatal("databaseName "..b.." or tableName "..c.." 不能为nil")
return nil
end
local e=super.new(a)
e._dBNameConfig={databaseName=b,tableName=c}
e._isCache=d or false
return e
end
function isCacheData(a)return a._isCache end
function getDBNameConfig(a)return a._dBNameConfig end end)
_R("game/dbReader/CopyChapterBaseReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"ctor",950,"isCacheData",8)
function initData(a)
if a._normalChapterIds then return end
a._normalChapterIds=a:getAllIds()
a._normalChapterTb={}
for b,c in ipairs(a._normalChapterIds)do
a._normalChapterTb[c]=true
end
a._dtoTb={}
end
function getCopyChapterInfoById(a,b)
a:initData()
if a._dtoTb[b]then return a._dtoTb[b]end
local c=nil
if a._normalChapterTb[b]then
c=a:getRowById(b)
end
local d=a._dtoCls
if not d and a._dtoMod then
d=require(a._dtoMod)
a._dtoCls=d
end
local e=d:new()
e:parseDB2Dto(c)
a._dtoTb[b]=e
return e
end
function getLastStronghId(a)
local b=a:getAllIds()
local c=b[#b]
local d=a:getRowById(c)
local e=d["strongh_number"]
return d["strongh_"..e]
end
function _getNotRequiredChapterImpl(a)
local b=a:getAllIds()
local c={}
for d,e in pairs(b)do
local f=a:getRowById(e)
if not f["require_copy_id"]or#f["require_copy_id"]<=0 then
table.insert(c,e)
end
end
return c
end end)
_R("game/dbReader/CopyChapterReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
CopyChapterDto=_RS"copy.CopyChapterDto"
CommonDbReader=_RB"CommonDbReader"
_B(_M,"ctor",7226)
function getCopyChapterInfoById(a,b)
if a._dtoTb[b]then return a._dtoTb[b]end
local c=nil
if a._normalChapterTb[b]then
c=a:getRowById(b)
if c and c.copy_type~=1 then
Logger.showWarning("普通副本表copy中含有非普通副本的数据，ID是"..b)
end
elseif a._eliteChapterTb and a._eliteChapterTb[b]then
c=a._eliteDbReader:getRowById(b)
if c and c.copy_type~=2 then
Logger.showWarning("精英副本表copy_elite中含有非普通副本的数据，ID是"..b)
end
end
if not c then
return nil
end
local d=CopyChapterDto:new()
d:parseDB2Dto(c)
a._dtoTb[b]=d
return d
end
_B(_M,"getAllChaptersByType",3110,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="copy",tableName="copy"}end end)
_R("game/dbReader/CopyDefeatLinkReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getInfoById",4404,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="copy_small",tableName="defeat"}end end)
_R("game/dbReader/CopyReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
CopyDto=_RS"copy.CopyDto"
function ctor(a,...)super.ctor(a,...)a._dtoTb={}end
_B(_M,"getCopyInfoById",5330,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="copy",tableName="strongh"}end end)
_R("game/dbReader/CopyStarConditionReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getConditionDesById",1606,"getConditionInfoById",4886,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="copy_small",tableName="get_star"}end end)
_R("game/dbReader/CounsellorArmInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="counsellor",tableName="item_counsellor_equip"}
end
function getLevelAttr(a,b,c)
if not a.levelData or not a.levelData[b]then
a.levelData=a.levelData or{}
local d=g.databaseManager.counsellorArmLevelReader:getAllIds()
a.levelData[b]={}
a.levelData[b][0]={}
for e,f in ipairs(d)do
local h=g.databaseManager.counsellorArmLevelReader:getRowById(f)
a.levelData[b][f]={}
for i,j in ipairs(h["attr_"..b])do
a.levelData[b][f][j[1]]=(a.levelData[b][f-1][j[1]]or 0)+j[2]
end
end
end
return a.levelData[b][c]
end
function getStarAttr(a,b,c)
if not a.starData or not a.starData[b]then
a.starData=a.starData or{}
local d=g.databaseManager.counsellorArmStarReader:getAllIds()
a.starData[b]={}
a.starData[b][0]={}
for e,f in ipairs(d)do
local h=g.databaseManager.counsellorArmStarReader:getRowById(f)
a.starData[b][f]={}
for i,j in ipairs(h["attr_"..b])do
a.starData[b][f][j[1]]=(a.starData[b][f-1][j[1]]or 0)+j[2]
end
end
end
return a.starData[b][c]
end
function getMaxStar(a)local b=g.databaseManager.counsellorArmStarReader:getAllIds()return#b end end)
_R("game/dbReader/CounsellorArmResonReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="counsellor",tableName="counsellor_starMaster"}
end
function getIndexByLevel(a,b)
local c=a:getRowById(1)
for d=#c.star_master_attr,1,-1 do
if b>=c.star_master_attr[d][1]then
return d
end
end
end
function getMaxLevel(a)local b=a:getRowById(1)return#b.star_master_attr end
function getCurLv(a,b)local c=a:getIndexByLevel(b)return c or 0 end
function getCurUnLockLevel(a,b)
local c=a:getRowById(1)
local d=a:getIndexByLevel(b)
if d then
return c.star_master_attr[d][1]
end
end
function getGiftByLevel(a,b,c)
local d=a:getRowById(1)
local e={}
for f=c,1,-1 do
local g={}
g.isUnlock=b>=f
g.giftId=d.star_master_attr[f][2]
table.insert(e,g)
end
return e
end
function getGiftIdByLevel(a,b)
if b==0 then return{}end
local c=a:getRowById(1)
for d,e in ipairs(c.star_master_attr)do
if b==d then
return e
end
end
end end)
_R("game/dbReader/CounsellorInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="counsellor",tableName="counsellor_hero"}end
function getLevelAttr(a,b,c)
if not a.levelData or not a.levelData[b]then
a.levelData=a.levelData or{}
local d=g.databaseManager.counsellorLevelReader:getAllIds()
a.levelData[b]={}
a.levelData[b][0]={}
a.levelData[b][1]={}
for e,f in ipairs(d)do
local h=g.databaseManager.counsellorLevelReader:getRowById(f)
a.levelData[b][f+1]={}
for i,j in ipairs(h["level_att"..b])do
a.levelData[b][f+1][j[1]]=(a.levelData[b][f][j[1]]or 0)+j[2]
end
end
end
return a.levelData[b][c]
end
function getStarAttr(a,b,c)
if not a.starData or not a.starData[b]then
a.starData=a.starData or{}
local d=g.databaseManager.counsellorStarReader:getAllIds()
a.starData[b]={}
a.starData[b][0]={}
for e,f in ipairs(d)do
local h=g.databaseManager.counsellorStarReader:getRowById(f)
a.starData[b][f]={}
for i,j in ipairs(h["star_"..b])do
a.starData[b][f][j[1]]=(a.starData[b][f-1][j[1]]or 0)+j[2]
end
end
end
return a.starData[b][c]
end
function getAwakeAttr(a,b,c)
if not a.awakeData or not a.awakeData[b]then
a.awakeData=a.awakeData or{}
local d=a:getRowById(b).awake_level_up
a.awakeData[b]={}
a.awakeData[b][d[1]-1]={}
for e,f in ipairs(d)do
local h=g.databaseManager.counsellorAwakeReader:getRowById(f)
a.awakeData[b][f]={}
for i,j in ipairs(h["level_att"])do
a.awakeData[b][f][j[1]]=(a.awakeData[b][f-1][j[1]]or 0)+j[2]
end
end
end
return a.awakeData[b][c]
end
function getNextGift(a,b,c)
if not a.giftData or not a.giftData[b]then
a.giftData=a.giftData or{}
local d=g.databaseManager.counsellorAwakeReader:getAllIds()
a.giftData[b]={}
a.giftData[b][0]={}
local e=0
local f=0
for h=d[#d],1,-1 do
local i=g.databaseManager.counsellorAwakeReader:getRowById(h)
a.giftData[b][h]={}
if i["level_gift1"]or i["level_gift2"]then
a.giftData[b][h]["giftId"]=i["level_gift1"]or i["level_gift2"]
a.giftData[b][h]["id"]=h
e=a.giftData[b][h]["giftId"]
f=a.giftData[b][h]["id"]
else
a.giftData[b][h]["giftId"]=e
a.giftData[b][h]["id"]=f
end
end
end
return a.giftData[b][c]
end end)
_R("game/dbReader/CrossClanBattleConfigReader",function(...) module(...,seeall("game.dbReader.SoloConfigReader"),_PS)_id=1
function getDBNameConfig(a)return{databaseName="cross_clan",tableName="cross_clan_battle"}end
_B(_M,"getConfig",729)
function getNeedLegionLevel(a)return a:getConfig()["need_level"]end
function getNeedMemberNum(a)return a:getConfig()["need_number"]end end)
_R("game/dbReader/CurrentConfigReader",function()return function(...)
module(...,seeall("game.dbReader.BaseDBReader"),package.seeall)_config=nil _protagonistMap=nil
function getDBNameConfig(self)return{databaseName="current_config",tableName="current_config"}end
function getConfig(self)if(self._config==nil)then self._config=self:getRowById(1)or{}self:_initProtagonistMap()
end return self._config end function getDbByKey(self,key)local config=self:getConfig()return config[key]
end function _initProtagonistMap(self)self._protagonistMap={}local hero_protagonist=self:getConfig()["hero_protagonist"]or{}
for k,v in ipairs(hero_protagonist)do self._protagonistMap[v]=true end end
function getSweepNotEffectLevel(self)local config=self:getConfig()return config["sweep_no_effect_level"]or 0
end function getCopyFightCd(self)local config=self:getConfig()return config["shrongh_click_cd"]or{{10,0}}
end function getNormalCopyResetAtkNumPriceConfig(self)local config=self:getConfig()return config["buy_normal_price"]
end function getEliteCopyResetAtkNumPriceConfig(self)local config=self:getConfig()return config["buy_elite_price"]
end function getSweepItemId(self)local config=self:getConfig()return config["sweep_item"]end
function getDialogPlotSkip(self)local config=self:getConfig()return config["plot_skip"]end
function getLimitRaffleOpenKey(self)local config=self:getConfig()return config["limit_raffle_open"]end
function getCopyGuideLead(self)local config=self:getConfig()return config["copy_lead_fresh"]end
function getNormalCopyChapterPriority(self,chapterId)local config=self:getConfig()local tb=config["current_version_copy"]
for index,var in ipairs(tb)do if var==chapterId then return index end end Logger.showFatal("打弘博，current_config表中的current_version_copy字段没有找到副本章节"..chapterId)
return 9999999 end function isProtagonist(self,heroId)heroId=tonumber(heroId)if(self._protagonistMap[heroId])then
return true else return false end end
function getExpItem(self)local config=self:getConfig()return config["exp_item"]end
function getLvUpCost(self)local config=self:getConfig()return config["lv_up_cost"]end
function isCacheData(self)return false end
function getCelebrityCopyBuyAtkNumPriceConfig(self)local config=self:getConfig()return config["buy_challenge_cost"]
end function getFirstPayReward(self)local config=self:getConfig()return config["first_pay_reward"]end
function getMaxDailyTaskScore(self)local config=self:getConfig()return config["mission_daily_limit"]end
function getCurrentVersionLvLimit(self)local config=self:getConfig()return config["mission_daily_limit"]
end function getNameChangeCost(self)local config=self:getConfig()return config["name_change_cost"]end
function getEnergyGiftNum(self)local config=self:getConfig()return config["energy_gift_num"]end
function getFriendEnergyLimit(self)local config=self:getConfig()return config["friend_energy_limit"]end
function friendLimit(self)local config=self:getConfig()return config["friend_limit"]end
function currentVersionlvLimit(self)local config=self:getConfig()return config["current_version_lv_limit"]
end function getUserHeadByUtid(self,utid)local config=self:getConfig()for k,v in pairs(config["default_hero_head"])do
if v[1]==utid then return v[2]end end Logger.showFatal("，current_config表中的default_hero_head字段没有找到utid:"..utid)
return nil end function getHeroTypeByUtid(self,utid)local config=self:getConfig()local tb=config.male_hero_protagonist
for key,id in ipairs(tb)do if id==utid then return 1 end end return 2 end
function getHeroUtidMap(self)local config=self:getConfig()local map1={}local map2={}local tb={}for index,uitd in ipairs(config.male_hero_protagonist)do
map1[uitd]=config.female_hero_protagonist[index]end for index,uitd in ipairs(config.female_hero_protagonist)do
map2[uitd]=config.male_hero_protagonist[index]end table.insert(tb,map1)table.insert(tb,map2)return tb end
function getBuyTowerPrice(self)local config=self:getConfig()return config["buy_tower_attack_price"]end
function getWorldBossEliteLimit(self)local config=self:getConfig()return config["world_boss_elite_limit"]
end function getWorldBossEliteBuy(self)local config=self:getConfig()return config["world_boss_elite_buy"]
end function activityOpenOnlineTime(self)local config=self:getConfig()return config["activity_open_online_time"]
end function activityStarPlayTime(self)local config=self:getConfig()return config["starPlay_exist_time"]
end function mainHeroLocation(self)local config=self:getConfig()return config["main_hero_location"]end
function mainDialogLocation(self)local config=self:getConfig()return config["main_dialog_location"]end
function sweep10LevelLimit(self)local config=self:getConfig()return config["sweep_ten_level"]end
function sweep1LevelLimit(self)local config=self:getConfig()return config["sweep_one_level"]end
function getCopyJumpLevelGuide(self)local config=self:getConfig()return config["guide_copy_jump_level"]
end function getSevenRewardHero(self)local config=self:getConfig()return config["seven_reward_hero"]end
function getCreateUserManSound(self)local config=self:getConfig()return config["man_sound"]end
function getCreateUserWoMenSound(self)local config=self:getConfig()return config["women_sound"]end
function getComposeLimit(self)local config=self:getConfig()return config["compose_limit"]end
function getRecycleLevelLimit(self)local config=self:getConfig()return config["recycle_level_limit"]end
function getArmAdvanceOnce(self)local config=self:getConfig()return config["open_refine_one"]end
function getShopBuyLimit(self)local config=self:getConfig()return config["shop_buy_limit"]end
function getGoldShopBuyLimit(self)local config=self:getConfig()return config["shop_gold_buy_limit"]end
function getDiscoverFightJump(self)local config=self:getConfig()return config["explore_jump"]end
function getRaffleLimitShow(self)local config=self:getConfig()return config["limit_recuit_view"]end
function getRebirthItemLimit(self)local config=self:getConfig()return config["rebirth_item_limit"]end
function getShopRewardTipsLevel(self)local config=self:getConfig()return config["shop_reward_tips_level"]
end function getMainBtnFormationLv(self)local config=self:getConfig()return config["formation_lv"]end
function getVipRaffleRefreshLv(self)local config=self:getConfig()return config["limit_recuit_refresh_level"]
end function getAddUpSignInJoyPrice(self)local config=self:getConfig()return config["sign_in_joy_price"]
end function getAutoPreySpiritLevelLimit(self)local config=self:getConfig()return config["auto_spirit"]
end function getPreySpiritCallSpend(self)local config=self:getConfig()return config["spirit_call_expend"]
end function getPreySpiritCallSpendGold(self)local config=self:getConfig()return config["spirit_call_gold_expend"]
end function getFastPreySpiritLimitConfigByNum(self,num)local config=self:getConfig()return config[string.format("spirit_%d_openLv",num)]or{6,90}
end function getFastPreySpiritCopperLimitByNum(self,num)local config=self:getConfig()return config[string.format("fast_spirit_%d",num)]or 5000000
end function getFastPreySpiritLvLimit(self)local config=self:getConfig()return config["fast_spirit_openLV"]or 80
end function getPreySpiritMulCopperLimit(self)local config=self:getConfig()return config["spirit_copper_limit"]or 500000
end function getPreySpiritCallLevelLimit(self)local config=self:getConfig()return config["level_call_limit"]
end function getPreySpiritMulNumLevelLimit(self)local config=self:getConfig()return config["spirit10_lv"]or 50
end function getPreySpiritMulNumVipLimit(self)local config=self:getConfig()return config["spirit10_vip_lv"]or 3
end function getPreySpiritCallVipLimit(self)local config=self:getConfig()return config["vip_call_limit"]
end function getPreySpiritFreeNum(self)local config=self:getConfig()return config["spirit_free_num"]end
function getVipVisitantVipLimit(self)local config=self:getConfig()return config["vip_guest"]end
function getClanBattleNoTips(self)local config=self:getConfig()return config["clan_battle_no_tips"]end
function getTowerOpenMaxId(self)local config=self:getConfig()return config["tower_open"]or 110 end
function getTowerSpeedUp(self)local config=self:getConfig()return config["tower_speed_up"]end
function getPassCitySpeedUp(self)local config=self:getConfig()return config["speed_up_lv"]end
function getOneKeySweepLevelLimit(self)local config=self:getConfig()return config["cleanUp_lv_limit"]or 70
end function getBuyGodArmCopyNumCost(self,boughtNum,num)local config=self:getConfig()["godarm_attack_times_cost"]or{{1,23},{2,50},{7,100}}
local totalCost=0 local cost=0 for i=1,num do for _,tb in ipairs(config)do cost=tb[2]if boughtNum<tb[1]then
totalCost=totalCost+cost break end end boughtNum=boughtNum+1 end return totalCost end
function getOneKeyGodVipLimit(self)local config=self:getConfig()return config["wash_vip_limit"]or 6 end
function getRefieryLimitLv(self)local config=self:getConfig()return config["recover_ten_limit_lv"]end
function getBuddyLevelLimit(self)local config=self:getConfig()return config["buddy_level_limit"]end
function getJossFragmentNum(self)local config=self:getConfig()return config["joss_fragment_num"]end
function getJossQualityLimit(self)local config=self:getConfig()return config["joss_quality_limit"]end
function getJossArmNum(self)local config=self:getConfig()return config["joss_arm_num"]end
function getJossItemsNum(self)local config=self:getConfig()return config["joss_item_num"]end
function getJossExpItems(self)local config=self:getConfig()return config["joss_exp_item"]end
function getJossItemClassLimit(self)local config=self:getConfig()return config["joss_item_class_limit"]
end function getBuyTokenCost(self)local config=self:getConfig()local cost=config["buy_token_cost"]return cost[1],cost[2]
end function getSwapRedHeroAwakeLimit(self)local config=self:getConfig()local awake_info=config["awake_redHero_swap"]
return awake_info[1],awake_info[2]end
function getCopyJumpCondition(self)local config=self:getConfig()return config["copy_jump2"]or{2,80,3}end
function getCopyDircetJumpVipLimit(self)local config=self:getConfig()return config["copy_jump1"]or{1,999,9}
end function getCopyShowJumpBtnLimit(self)local config=self:getConfig()return config["copy_jump_lv"]or{9999,28,0}
end function getKingRoadDailyNum(self)local config=self:getConfig()return config["kingRoad_daily_num"]end
function getHeroLegendCopyAttackTimes(self)local config=self:getConfig()return config["heroLegend_attack_times_free"]
end function getShopMultiRefresh(self)local config=self:getConfig()return config["shop_multi_refresh"]end
function getShopMultiRefreshLevel(self)local config=self:getConfig()return config["shop_multi_refresh_level"]
end function getSlowSpeed(self)local config=self:getConfig()return config["slow_speed"]end
function getPeiShiMultiSwapCondition(self)local config=self:getConfig()return config["peishi_swap_limit"]
end function getPeiShiMultiSwapLimit(self)local config=self:getConfig()return config["swap_limit_num"]end
function getPeiShiMultiSwapCostLimit(self)local config=self:getConfig()return config["swap_limit_cost"]
end function getGemOpenLevel(self)local config=self:getConfig()return config["gem_open_level"]end
function getShopShortCutBuyVip(self)local config=self:getConfig()return config["shop_shortcutBuy_vip"]end
function getShopShortCutBuyLevel(self)local config=self:getConfig()return config["shop_shortcutBuy_lv"]
end function getShopLowerLimit(self)local config=self:getConfig()return config["shop_lower_limit"]end
function getShopDefaultNum(self)local config=self:getConfig()return config["shop_default_num"]end
function getShowEarly(self)local config=self:getConfig()return config["show_early"]end
function getGodAnimalTowerSweepLimit(self)local config=self:getConfig()return config["godAnimalTower_sweep"]
end function getBabelTowerNumCost(self)local config=self:getConfig()return config["babel_tower_number_cost"]
end function getBabelTowerNum(self)local config=self:getConfig()return config["babel_tower_number"]end
function getYanWuSoulComposeMultiOpenLv(self)local config=self:getConfig()return config["yanwu_soul_compose_multi_openLv"]
end function getYanWuSoulLimit(self)local config=self:getConfig()return config["yanwu_soul_limit"]end
function getGemComposeMultiOpenLv(self)local config=self:getConfig()return config["gem_compose_multi_openLv"]
end function getHalidomGemLimit(self)local config=self:getConfig()return config["halidom_gem_limit"]end
function getAllRankLevel(self)local config=self:getConfig()return config["all_rank_level"]end
function getAllRankNum(self)local config=self:getConfig()return config["all_rank_num"]end
function getAllRankShowLimit(self)local config=self:getConfig()return config["all_rank_rankingNum"]end
function getReplacePillNumByTid(self,tid)local pill_replace_number=self:getConfig()["pill_replace_number"]
for _,info in ipairs(pill_replace_number)do if tid==info[1]then return info[2],info[3]end end end
function getPillOpenLevel(self)local config=self:getConfig()return config["pill_open_level"]end
function getBingFuSelectData(self)local config=self:getConfig()return config["bingfu_select"]end
function getActTimeLimitGiftDays(self)local config=self:getConfig()return config["time_limit_gift_limit"]
end function getActTimeLimitGiftOpen(self)local config=self:getConfig()return config["activity_time_limit_gift_open"]
end function getActSingleRechargeNewDays(self)local config=self:getConfig()return config["activity_recharge_reward_new_time"]
end function getActSingleRechargeNewOpen(self)local config=self:getConfig()return config["activity_recharge_reward_new_open"]
end function getQuickenMultipleMax(self)local config=self:getConfig()return math.max(tonumber(config and config["quicken_multiple_max"])or 0,10)
end function getQuickenGearNum(self)local config=self:getConfig()return math.max(tonumber(config and config["quicken_gear_num"])or 0,10)
end function getQuickenLevelLimit(self)return 1 end
function getSellItemLimit(self)local config=self:getConfig()return config["sell_item_limit"]end
function getFirstRechargeTime(self)local config=self:getConfig()return config["first_deposit_Reset_begin_time"]
end function getCrossRankLevel(self)local config=self:getConfig()return config["cross_rank_level"]end
function getCompatGuideTimeStamp(self)local config=self:getConfig()return config["new_guide_time"]end
function getRaffleEvaluate(self)local config=self:getConfig()return config["raffle_evaluate"]end
function getBoxEvaluate(self)local config=self:getConfig()return config["box_evaluate"]end
function getActDailyFundCost(self)local config=self:getConfig()return config.dailyFundDraw_buyCost,config.dailyFundDraw_dailyBuyLimit
end
end end,true)
_R("game/dbReader/DailyCopyReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
dailyCopyPointReader=require("game.dbReader.CommonDbReader"):new("copy_small","daily_strongh",true)
DailyCopyDto=_RS"copy.DailyCopyDto"
DailyCopyPointDto=_RS"copy.DailyCopyPointDto"
_B(_M,"getDailyCopyDto",3408,"getDailyCopyPointDto",3410,"getAllCopyIDs",873,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="copy_small",tableName="daily_copy"}end end)
_R("game/dbReader/DayTaskPointReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getScoreById",1607)
function getInfoById(a,b,c)
c=tonumber(c)or(g.mainData and g.mainData.userdata and tonumber(g.mainData.userdata.level))or 1
local d=a:getRowById(b)
local e={}
local f=d.level_range
for h=1,#f do
if c<f[h]then break end
e=d[string.format("reward%d",h)]
end
return{id=d.id,score=d.point,reward=e}
end
function getIndexByScore(a,b)
b=tonumber(b)
local c=a:getAllIds()
for d,e in ipairs(c)do
local f=a:getRowById(e)
if b<f.point then
return d,e
end
end
return#c+1,0
end
function getIdByScore(a,b)
b=tonumber(b)
local c=a:getIdsByConditionStr(string.format('point = "%d"',b))
if next(c)then
return c[1]
end
return 0
end
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="mission",tableName="active_point"}end end)
_R("game/dbReader/DayTaskReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getTaskInfoById",1351,"isCacheData",6)
function getDBNameConfig(a)return{databaseName="mission",tableName="mission_daily"}end
function getMaxScore(a)
local b=a:getAllIds()
local c=0
for d,e in ipairs(b)do
local f=a:getTaskInfoById(e)
c=c+f.mission_active_point
end
return c
end end)
_R("game/dbReader/DiscoverAventureReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="discover",tableName="discover_aventure"}end
_B(_M,"getDiscoverAventureById",764)
function getAventureBoxNumber(a,b)
if not b then
return
end
local c=a:getRowById(b)
if c then
local d=c["reward_price"]or{}
return#d
end
end end)
_R("game/dbReader/DiscoverChooseReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="discover",tableName="discover_choose"}end
_B(_M,"getAllCanChooseDiscover",265,"getChooseDisoverByID",764)
function getMonsteBossById(a,b)
local c=a:getRowById(b)
if c then
local d="monster_id"
local e=c[d]
local f={}
for g,h in pairs(e)do
local i=h[2]
if i and i==1 then
table.insert(f,g)
end
end
return f
end
end
function getMonsterNumberById(a,b)
local c=a:getRowById(b)
if c then
local d="need_num"
return c[d]
end
end
function getFisrtChapterId(a)
local b=a:getAllCanChooseDiscover()
for c,d in pairs(b)do
local e=a:getRowById(d)
if not e["discover_id"]then
return d
end
end
end end)
_R("game/dbReader/DiscoverConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)CONFIG_ID=1
function getDBNameConfig(a)return{databaseName="discover",tableName="discover_config"}end
function getDiscoverConfig(a)return a:getRowById(a.CONFIG_ID)end
function getMinEnergy(a)local b=a:getDiscoverConfig()return b.min_cost or 1 end
function getFreeEliteTimes(a)return a:getDiscoverConfig().free_elite_times end
function getEliteOpenLv(a)return a:getDiscoverConfig().elite_open_lv end
function getEliteTimesPrice(a)return a:getDiscoverConfig().elite_times_price end end)
_R("game/dbReader/DotaConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="dota",tableName="dota_config"}end
function getDefeatTimes(a)return a:getData().defeat_times end
function getResetGold(a)return a:getData().reset_gold end
function getSweepSecondTime(a)return a:getData().sweep_time end
function getQuickGold(a)return a:getData().quick_complete end
_B(_M,"getData",539)
function getSweepOpenLevel(a)return a:getData().sweep_open_level end
function getFreeEliteTimes(a)return a:getData().free_elite_times end
function getEliteTimesPrice(a)return a:getData().elite_times_price end
function getNormalTimesPrice(a)return a:getData().fight_num_price end
function getOpenBoxPrice(a)return a:getData().open_box_price end
function getResetTimesLevel(a)return a:getData().reset_time_level end
function getQuickSweepOpenLevel(a)return a:getData().sweep_quick end
function getPurgatoryTimesPrice(a)return a:getData().purgatory_times_price end
function getFreePurgatoryTimes(a)return a:getData().free_purgatory_times end
function getPurgatoryOpenLv(a)return a:getData().purgatory_open_lv end end)
_R("game/dbReader/DotaMonsterReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="dota",tableName="dota_monster"}end
_B(_M,"getChapterById",5393)
function checkNextChapter(a,b)return a:checkHasId(b)end end)
_R("game/dbReader/EquipLvUpReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getCopper(a,b,c)
local d=a:getRowById(b)
local e=c
local f="en_lv_"..e
local g=d[f][1]
return g
end
function getTotalCopper(a,b,c,d)
local e=a:getRowById(b)
local f=0
local g=d-1
for h=c,g do
local i=string.format("en_lv_%s",h)
f=f+e[i][1]
end
return f
end
function getDBNameConfig(a)return{databaseName="equip_lv_up",tableName="equip_lv_up"}end end)
_R("game/dbReader/ForgeReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)_sortedData=nil
function ctor(a)a._sortedData=nil end
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="castle",tableName="forge"}end
function _initSortedData(a)
local b=a:getAllIds()
a._sortedData={}
for c,d in ipairs(b)do
local e=a:getRowById(d)
if e.lv_require~=nil then
a._sortedData[#a._sortedData+1]=d
end
end
local function f(b,c)
local d=a:getRowById(b)
local e=a:getRowById(c)
return d.lv_require<e.lv_require
end
table.sort(a._sortedData,f)
end
function _getAllSortedData(a)
if a._sortedData==nil then
a:_initSortedData()
end
return a._sortedData
end
function getIdsByProduceLevel(a,b)
local c={}
local d=a:_getAllSortedData()
local e=-1
for f,g in ipairs(d)do
local h=a:getRowById(g)
local i=h.lv_require
if i<=b then
c[#c+1]=g
else
if e==-1 then
e=i
end
if i<=e then
c[#c+1]=g
else
break
end
end
end
return c
end end)
_R("game/dbReader/FragmentBaseReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getIdsByCompositId",2486) end)
_R("game/dbReader/FragmentInfoReader",function(...) module(...,seeall("game.dbReader.FragmentBaseReader"),_PS)
_B(_M,"getFragmentInfoById",764)
function getDBNameConfig(a)return{databaseName="item",tableName="item_fragment"}end
function getIdsByType(a,b)
if b then
return a:getIdsByConditionStr(string.format('type = "%d"',b))
end
end end)
_R("game/dbReader/GeneralBookInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="general",tableName="general_book"}end
function getLevelAttr(a,b,c)
if not a.levelData or not a.levelData[b]then
a.levelData=a.levelData or{}
local d=g.databaseManager.generalBookLevelReader:getAllIds()
a.levelData[b]={}
a.levelData[b][0]={}
for e,f in ipairs(d)do
local h=g.databaseManager.generalBookLevelReader:getRowById(f)
a.levelData[b][f]=clone(a.levelData[b][f-1])
for i,j in ipairs(h["level_att"..b])do
a.levelData[b][f][j[1]]=(a.levelData[b][f-1][j[1]]or 0)+j[2]
end
end
end
return a.levelData[b][c]
end end)
_R("game/dbReader/GodAnimalTowerChapterReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="godAnimal_tower",tableName="godAnimal_tower_chapter"}
end
function getOpenBoxTimes(a,b)return a:getRowById(b)["times"]end
function getGoldNum(a,b)return a:getRowById(b)["gold_num"]end end)
_R("game/dbReader/GodAnimalTowerConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="godAnimal_tower",tableName="godAnimal_tower"}
end
_B(_M,"getConfig",539)
function getRoundTimes(a)return a:getConfig()["round_times"]end
function getResetTimes(a)return a:getConfig()["reset_times"]end
function getResetCost(a)return a:getConfig()["cost"]end
function getAttackCost(a)return a:getConfig()["attack_cost"]end
function getMaxAttackBuyTimes(a)return a:getConfig()["max_attack_buy_times"]end
function getMaxLayer(a)return a:getConfig()["layer_limit"]end end)
_R("game/dbReader/GodAnimalTowerLayerReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="godAnimal_tower",tableName="godAnimal_tower_layer"}
end
function getLayerByChapter(a,b)
local c=a:getAllIds()
local d={}
for e,f in ipairs(c)do
local g=a:getRowById(f)
if g["floor"]==b then
table.insert(d,g)
end
end
return d
end
function getIdByLayerAndPos(a,b,c)
if b and c then
return a:getIdsByConditionStr(string.format('floor = "%d" and pos_num = "%d" ',tonumber(b),tonumber(c)))[1]
end
end end)
_R("game/dbReader/GodArmCopyReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getInfoById(a,b)
local c=a:getRowById(b)
local d={}
d.id=c.id
d.heroId=c.hero_id
d.copyId=c.strongh_id
d.firstRewards=c.first_reward
d.normalRewards=c.reward
d.spineOffsetId=c.spine_offset_id
return d
end
function getMaxLayer(a)local b=a:getAllIds()return b[#b]end
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="common",tableName="godarm_monster"}end end)
_R("game/dbReader/GodArmReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="godarm",tableName="godarm"}end
function getMultiRaffleNumber(a,b)
if b then
local c=a:getRowById(b)
return c["multi_raffle_number"]
end
end
_B(_M,"getCountdrop",6648) end)
_R("game/dbReader/GreatSealInfoReader",function(...) module(...,seeall("game.dbReader.AttrMapBaseReader"),_PS)
_attrMaps={
{"attrBaseMap","base_ids",false},
{"attrGrowMap","grow_ids",false},
{"attrProgressAddMap","progress_add",false},
}
_B(_M,"addAttrMap",5344)
function getDBNameConfig(a)return{databaseName="great_seal",tableName="great_seal"}end end)
_R("game/dbReader/HalidomUnionReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="halidom",tableName="halidom_union"}end
function getUnionRowMapByQuality(a,b)
if not a._qualityDataMap then
a:_initQualityDataMap()
end
return a._qualityDataMap[b]or{}
end
function _initQualityDataMap(a)
a._qualityDataMap={}
local b=a:getAllIds()
for c,d in pairs(b)do
local e=a:getRowById(d)
if not a._qualityDataMap[e.quality]then
a._qualityDataMap[e.quality]={}
end
a._qualityDataMap[e.quality][e.id]=e
end
end end)
_R("game/dbReader/HeroDestinyReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="hero_destiny",tableName="hero_destiny"}end
function getHeroDestinyDataByIds(a,b)
if not b then
return
end
local c=a:getIdsByConditionStr(string.format('ids = "%d"',b))
local function d(b,c)
return a:getHeroDestinyPosById(b)<a:getHeroDestinyPosById(c)
end
table.sort(c,d)
local e={}
for f,g in ipairs(c)do
local h=a:getRowById(g)
e[f]=h
end
return e
end
function getHeroDestinyName(a,b)
if not b then
return
end
local c=a:getRowById(b)
if c then
return c["name"]
end
end
function getHeroDestinyPosById(a,b)
if not b then
return
end
local c=a:getRowById(b)
if c then
return c["position"]
end
end
function getHeroDestinyMaxLevel(a,b)
if not b then
return
end
local c=a:getRowById(b)
if c then
return c["lv_max"]
end
end
function getHeroDestinyUpCostId(a,b)
if not b then
return
end
local c=a:getRowById(b)
if c then
return c["level_up_cost_id"]
end
end
function getHeroDestinyGrowAtt(a,b)
if not b then
return
end
local c=a:getRowById(b)
if c then
return c["grow_attrs"]
end
end
function getHeroDestinyGrowSkill(a,b)
if not b then
return
end
local c=a:getRowById(b)
if c then
return c["grow_skill"]
end
end end)
_R("game/dbReader/HeroEquipLinkReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="hero_equip_link",tableName="hero_equip_link"}
end
function getRecordByLevel(a,b)
local c=a:getAllIds()
local d=nil
for e,f in ipairs(c)do
local g=a:getRowById(f)
if(b>=g["level_limit"])then
d=g
f=f+1
else
break
end
end
return d
end end)
_R("game/dbReader/HeroFragmentInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getDirectInfoById",764)
function getDBNameConfig(a)return{databaseName="item",tableName="item_soul"}end
_B(_M,"getTidByHeroId",5286,"getFragmentRowByHeroId",4023,"getIdsByCompositId",2485) end)
_R("game/dbReader/HeroInterfaceReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_countryMap=nil
_careerMap=nil
_characterMap=nil
_ethicMap=nil
function getDBNameConfig(a)return{databaseName="hero_interface",tableName="hero_interface"}end
_B(_M,"getConfig",539)
function getCountryName(a,b)
if(a._countryMap==nil)then
a._countryMap={}
local c=a:getConfig()["country_name"]
for d,e in ipairs(c)do
a._countryMap[e[1]]=e[2]
end
end
return a._countryMap[b]
end
function getCareerName(a,b)
if(a._careerMap==nil)then
a._careerMap={}
local c=a:getConfig()["career"]
for d,e in ipairs(c)do
a._careerMap[e[1]]=e[2]
end
end
return a._careerMap[b]
end
function getCharacterName(a,b)
if(a._characterMap==nil)then
a._characterMap={}
local c=a:getConfig()["character"]
for d,e in ipairs(c)do
a._characterMap[e[1]]=e[2]
end
end
return a._characterMap[b]
end
function getEthicName(a,b)
if(a._ethicMap==nil)then
a._ethicMap={}
local c=a:getConfig()["ethic"]
for d,e in ipairs(c)do
a._ethicMap[e[1]]=e[2]
end
end
return a._ethicMap[b]
end
function getCombatMultiValue(a,b)
if(a.combat_multi_map==nil)then
a.combat_multi_map={}
local c=a:getConfig()["combat_multi"]
for d,e in ipairs(c)do
a.combat_multi_map[e[1]]=e[2]
end
end
return a.combat_multi_map[b]
end
_B(_M,"isCacheData",8) end)
_R("game/dbReader/HeroLegendMasterReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="heroLegend",tableName="heroLegend_master"}end
function getAllAttr(a,b)
local c=a:getRowById(1)
if(b>0)then
local d={}
local e=g.attrUtil
for f=1,b do
local h="attr_"..f
e:addAttrs(d,c[h])
end
return d
else
return{}
end
end
function getMasterLevel(a,b)
local c=a:getRowById(1)
local d=0
for e,f in ipairs(c["open_lv"])do
if(b>=f)then
d=e
end
end
return d
end
function getMinLevel(a,b)
b=math.min(a:getMasterLevelMaxLimit(id),b)
local c=a:getRowById(1)
return c["open_lv"][b]
end
function getMasterLevelMaxLimit(a)local b=a:getRowById(1)return#b["open_lv"]end end)
_R("game/dbReader/HeroUnionEncourageReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="morepower",tableName="morepower"}end
function heroEncourageInit(a)a.maxId=#(a:getAllIds())end end)
_R("game/dbReader/HunShiInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getRowById(a,b)
if(a.recordMap==nil)then
a.recordMap={}
end
local c=a.recordMap[b]
if(c==nil)then
c=super.getRowById(a,b)
local d={}
local e={}
local f={}
local h={}
for i,j in ipairs(c["base_ids"])do
d[j[1]]=j[2]
end
for k,l in ipairs(c["grow_ids"])do
e[l[1]]=l[2]
end
for m,n in ipairs(c["yanghun_affix"])do
if not h[m]then
h[m]={}
end
if(type(n)=="table")then
for o,p in ipairs(n)do
if p~=0 then
local q=g.databaseManager.herogiftReader:getRowById(p).attri_ids
for r,s in ipairs(q)do
table.insert(h[m],{s[1],s[2]})
end
end
end
else
if n~=0 then
local t=g.databaseManager.herogiftReader:getRowById(n).attri_ids
for u,v in ipairs(t)do
table.insert(h[m],{v[1],v[2]})
end
end
end
end
c["attrBaseMap"]=d
c["attrGrowMap"]=e
c["attrProgressMap"]=f
c["attrProgressGiftMap"]=h
a.recordMap[b]=c
end
return c
end
function getAdvanceProgressItems(a,b,c)
if b and c then
c=c+1
local d=a:getRowById(b)
local e=d["yanghun_cost"]
local f=d["yanghun_costnum"]
if e and f and e[c]and f[c]then
local g=e[c]
local h=f[c]
local i={}
if(type(g)=="table")then
for j,k in ipairs(g)do
local l=h[j]
if l and l>0 then
local m={}
m["id"]=k
m["num"]=l
table.insert(i,m)
end
end
else
local n=h
if n and n>0 then
local o={}
o["id"]=g
o["num"]=n
table.insert(i,o)
end
end
return i
end
end
return{}
end
function getAdvanceProgressCoin(a,b,c)return 0 end
function getAdvanceCoin(a,b,c)
if b and c then
local d=a:getRowById(b)
local e=d["progress_copper_cost"]
if e and e[c]then
return e[c]
end
return 0
end
return 0
end
function getAdvanceItems(a,b,c)
if b and c then
local d=a:getRowById(b)
local e=d["progress_item_cost"]
local f=d["progress_item_cost_number"]
if e and f and e[c]and f[c]then
local g=e[c]
local h=f[c]
local i={}
if(type(g)=="table")then
for j,k in ipairs(g)do
local l=h[j]
if l and l>0 then
local m={}
m["id"]=k
m["num"]=l
table.insert(i,m)
end
end
else
local n=h
if n and n>0 then
local o={}
o["id"]=g
o["num"]=n
table.insert(i,o)
end
end
return i
end
end
return{}
end
function getSuccinctCost(a,b)
local c=a:getRowById(b)
local d={}
table.insert(d,c.xilian_cost)
local e={}
table.insert(e,c.suo_cost)
return d,e
end
function getNurseCost(a,b,c)
local d=a:getRowById(b)
local e={}
local f={}
f.itemId=d.yanghun_cost[c]
f.costNum=d.yanghun_costnum[c]
table.insert(e,f)
return e
end
function getNurseGiftData(a,b,c)local d=a:getRowById(b)return d["yanghun_affix"][c]or nil end
function getNextLevelGift(a,b,c,d)
local e=a:getRowById(b)
local f=e.yanghun_num
if c>=f+1 then
if d then
return e["yanghun_affix"][f+1]
else
return{}
end
else
return e["yanghun_affix"][c+1]
end
end
function getMaxLevel(a,b)local c=a:getRowById(b)return c.yanghun_num end
function getXiLianValue(a,b)local c=a:getRowById(b)return c.xilian_value end
function getMaxFieldAndLockArr(a,b)
local c=a:getRowById(b)
return c.xilian_num,c.xilian_num_unlock
end
function getSameTypeAllGiftIds(a,b)
local c={}
local d=a:getAllIds()
local e=a:getRowById(b)
for f,h in ipairs(e["yanghun_affix"])do
if(type(h)=="table")then
for i,j in ipairs(h)do
if j~=0 then
local k=g.databaseManager.herogiftReader:getRowById(j)
local l=f
local m=e.quality
local n=e.color
local o=k.name
local p=k.des
local q=false
if not q then
table.insert(c,{gift_id=j,id=b,pro_level=l,quality=m,gift_name=o,gift_des=p,color=n})
end
end
end
else
if h~=0 then
local r=g.databaseManager.herogiftReader:getRowById(h)
local s=h
local t=f
local u=e.quality
local v=e.color
local w=r.name
local x=r.des
local y=false
if not y then
table.insert(c,{gift_id=s,id=b,pro_level=t,quality=u,gift_name=w,gift_des=x,color=v})
end
end
end
end
return c
end
function getDBNameConfig(a)return{databaseName="hunshi",tableName="item_hunshi"}end end)
_R("game/dbReader/HuntDeerCityReader",function(...) HuntDeerCityDto=_RM"huntDeer.item.HuntDeerCityDto"
module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="huntDeer",tableName="huntDeer_city"}end
function getAllCityDtos(a)
local b=a:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=HuntDeerCityDto:new()
local g=a:getRowById(e)
f:parseDB2Dto(g)
table.insert(c,f)
end
return c
end end)
