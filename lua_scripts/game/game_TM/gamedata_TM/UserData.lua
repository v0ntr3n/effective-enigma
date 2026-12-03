module(...,seeall("game.gamedata.UserData"),package.seeall)
_isTM=true
tm_treasure_shop_coin=nil
function initConfig(a)
a.levelMax=g.databaseManager_TM.currentConfigReader:currentVersionlvLimit()
local b=g.databaseManager_TM.currentConfigReader:getConfig()
a.currentConfig=b
a.hero_partner_map={}
a.hero_position_map={}
a.hero_partner_num=0
a.hero_position_num=0
a.hero_partner_num_max=#b["union_open_lv"]
a.union_open_num=b["union_open_num"]or 10
for c,d in ipairs(b["union_open_lv"])do
a.hero_partner_map[d[2]]=d[1]
end
for e,f in ipairs(b["battle_number_limit"])do
a.hero_position_map[f[2]]=f[1]
end
a.hero_spirit_map={}
if(b["spirit_open_lv"])then
for h,i in ipairs(b["spirit_open_lv"])do
a.hero_spirit_map[i[2]]=i[1]
end
end
a.hero_yanWu_map={}
if(b["yanwu_open_lv"])then
for j,k in ipairs(b["yanwu_open_lv"])do
a.hero_yanWu_map[k[2]]=k[1]
end
end
a.slot2Spirit={}
for l,m in ipairs(g.databaseManager_TM.currentConfigReader:getConfig()["spirit_equip"])do
a.slot2Spirit[l]={}
for n,o in ipairs(m)do
if(o>0)then
a.slot2Spirit[l][o]=true
end
end
end
a.hero_partner_gold={}
if(b["union_open_gold"])then
for p,q in ipairs(b["union_open_gold"])do
a.hero_partner_gold[q[2]]=q[1]
end
end
a.default_fashion_map={}
for r,s in ipairs(b["default_fashion_map"])do
a.default_fashion_map[s[1]]=s[2]
end
a.default_fashion_ids={}
for t,u in ipairs(b["default_fashion_ids"])do
a.default_fashion_ids[u]=true
end
a.hero_wash_open=b["hero_wash_open"]
end
function _setLevelLimit(a)
local b=g.databaseManager.levelLimitReader:getConfig()
a.hero_levelMax=a:getLevelLimit(b["hero_lv_factor"])
a.hero_destiny_levelMax=a:getLevelLimit(b["hero_destiny_lv_factor"])
a.reinforceMax_arm=a:getLevelLimit(b["item_enhance_lv_factor"])
a.reinforceMax_treasure=a:getLevelLimit(b["treasure_enhance_lv_factor"])
a.progressMax_arm=a:getLevelLimit(b["item_progress_lv_factor"])
a.progressMax_treasure=a:getLevelLimit(b["treasure_progress_lv_factor"])
a.progressMax_awake=a:getLevelLimit(b["jewel_progress_lv_factor"])
if(b["spirit_enhance_lv_factor"])then
a.reinforceMax_spirit=a:getLevelLimit(b["spirit_enhance_lv_factor"])
end
a.reinforceMax_pet=a:getLevelLimit(b["pet_enhance_lv_factor"])
a.reinforceMax_fashion=a:getLevelLimit(b["fashion_enhance_lv_factor"])
a.reinforceMax_godAnimal=a:getLevelLimit(b["godAnimal_enhance_lv_factor"])
a.progressMax_arm_red=a:getProgressMaxArmRed(b["red_arm_progress_lv"])
a.reinforceMax_treasure_red=b["red_treasure_enhance_lv"]
a.progressMax_treasure_red=a:getProgressMaxArmRed(b["red_treasure_progress_lv"])
a.progressMax_awake_red=a:getProgressMaxArmRed(b["red_jewel_progress_lv"])
a.progressMax_godAnimal=b["godAnimal_progress_lv"]
a.starMax_godAnimal=b["godAnimal_star_lv"]
a.reinforceMax_brochure=a:getLevelLimit(b["brochure_enhance_lv_factor"])
a.progressMax_brochure=b["brochure_progress_lv_factor"]
a.counsellor_levelMax=a:getLevelLimit(b["counsellor_enhance_lv_factor"])
a.counsellor_starMax=b["counsellor_star_lv"]
a.counsellor_arm_levelMax=a:getLevelLimit(b["equip_enhance_lv_factor"])
a.counsellor_arm_starMax=b["equip_star_lv"]
end
function delTimeMachineTreasureCoin(a,b)
a.tm_treasure_shop_coin=a.tm_treasure_shop_coin or 0
a.tm_treasure_shop_coin=a.tm_treasure_shop_coin-b
end
function getRecommendChargeById(a,b)
if b and a.va_recharge and a.va_recharge["recommend_recharge"]then
local c=a.va_recharge["recommend_recharge"][tostring(b)]
local d=a.currentConfig["recharge_double_begin_time"]
if d then
local e=g.timeManager:getServerTime()
local f=0
local h=0
for i,j in ipairs(d)do
local k=tonumber(string.sub(j,1,4))
local l=tonumber(string.sub(j,5,6))
local m=tonumber(string.sub(j,7,8))
local n=tonumber(string.sub(j,9,10))
local o=tonumber(string.sub(j,11,12))
local p=tonumber(string.sub(j,13,14))
local q=g.timeUtil:getTimeByDate({year=k,month=l,day=m,hour=n,min=o,sec=p})
if i==1 then
h=j
end
if e>=q then
f=q
else
break
end
end
if f==0 then
f=h
end
if c and tonumber(c)and tonumber(c)>0 then
if e<f then
return true
else
if tonumber(c)>=f then
return true
else
return false
end
end
else
if e>f then
return false
else
return c
end
end
else
return c
end
end
end
function methodName(a)
return g.netConst_TM.CS_USER_ENTER
end
function parseData(a,b)
a.pid=g.mainData.userdata.pid
a.server_id=g.mainData.userdata.server_id
a:initConfig()
if b~=nil then
for c,d in pairs(b)do
a[c]=d
end
a:setLevel(a.level)
a:setDestiny(a.destiny)
end
a.copper=tonumber(a.copper)
g.mainData_TM.openSwitchData:addBindable()
a:regScUpdateUser()
a:initExecutionTime()
a:initEnergyTime()
a.dress_info=toarray(a.dress_info)
g.mainData_TM.fashionData:init()
a:setDressId(a.dress_id)
a:setAttrDressId(a.attr_dress_id)
a:regDressAddDress()
a:setUtid(a.utid)
g.mainData_TM.heroDressData:parseData(b["dress_hero_info"]or{})
end
function regDressAddDress(a)
a.dress_new={}
a.dress_new_fashionBook=false
local b=function(b)
if(a.dress_info[tonumber(b[1])])then
g.alertSuspend:showAlert(lang("translate_49"))
else
a.dress_info[tonumber(b[1])]=1
a.dress_new[tonumber(b[1])]=true
g.mainData_TM.heroFormationData.rpNode_arm:clearState()
g.mainData_TM.fashionData:setCalculateFlag()
a.dress_new_fashionBook=true
AudioEngine.playEffectByID(428)
end
end
if g.network:ins().mContext["re.tmDress.addDress"]then
g.network:ins():removePushCallback("re.tmDress.addDress")
end
g.network:ins():regPushCallback("re.tmDress.addDress",b)
end
function regScUpdateUser(a)
local b=function(b)a:onUpdateUser(b)end
if g.network:ins().mContext[g.netConst_TM.SC_USER_UPDATEUSER]then
g.network:ins():removePushCallback(g.netConst_TM.SC_USER_UPDATEUSER)
end
g.network:ins():regPushCallback(g.netConst_TM.SC_USER_UPDATEUSER,b,true)
end
function onUpdateUser(a,b)
if b~=nil then
local c=b["gold_recharge_accum_all"]
local d
if c then
d=a["gold_recharge_accum_all"]
sendNotification(g.noteConst_TM.USER_DATA_RECHARGE,{old=d,add=c-d})
end
for e,f in pairs(b)do
a[e]=f
end
if b["energy_time"]then
a:initExecutionTime()
end
end
sendNotification(g.noteConst_TM.USER_DATA_CHANGE)
end
