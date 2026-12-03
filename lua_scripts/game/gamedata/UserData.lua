module(...,seeall("core.BindableData"),package.seeall)
FormationTipUtil=require("game.modules.heroFormation.FormationTipUtil")
_isTM=false
function _db(a)
return a._isTM and(g.databaseManager_TM or g.databaseManager)or g.databaseManager
end
function _mainData(a)
return a._isTM and(g.mainData_TM or g.mainData)or g.mainData
end
function _rewardMgr(a)
return a._isTM and(g.rewardManager_TM or g.rewardManager)or g.rewardManager
end
function toString(a)
return"UserData"
end
gold_recharge_monthCard=nil
server_id=nil
group_id=nil
uid=nil
uname=nil
level=nil
utid=nil
camp=nil
guild_id=nil
dress_id=nil
execution=nil
execution_time=nil
buy_execution_accum=nil
buy_execution_time=nil
awakeArm_coin=nil
lordwar_coin=nil
stone=nil
destiny_star=nil
energy=nil
energy_time=nil
boss_coin=nil
hero_bag_used=nil
hero_bag_buy_times=nil
arena_coin=nil
pid=nil
godarm_coin=nil
tower_coin=nil
business_coin=nil
vip=nil
vip_exp=nil
copper=nil
gold_bind=nil
gold=nil
prestige=nil
ban_chat_time=nil
town_id=nil
visible_type=nil
online_accum_time=nil
login_time=nil
is_recharge=nil
gold_recharge_accum_all=nil
last_login_time=nil
post=nil
country=nil
hero_soul=nil
guild_rejoin_cd=nil
rebel_coin=nil
uname_change_num=nil
destiny=nil
reinforceMax_arm=nil
reinforceMax_treasure=nil
hero_levelMax=nil
hero_destiny_levelMax=nil
progressMax_arm=nil
progressMax_treasure=nil
progressMax_awake=nil
reinforceMax_spirit=nil
reinforceMax_pet=nil
levelMax=nil
server_open_time=nil
exp=nil
fc=nil
oldFc=nil
avatar_id=nil
va_avatar=nil
buy_copper_time=nil
buy_copper_accum=nil
platform=nil
dress_id=nil
dress_info=nil
dress_attrMap=nil
dress_new=nil
dress_new_fashionBook=nil
guild_point=nil
boss_close=nil
fiend_close=nil
spirit_close=nil
yanwu_close=nil
swap_close=nil
guildwar_close=nil
guildmanwar_close=nil
pet_coin=nil
pet_close=nil
passcity_close=nil
swap_country_close=nil
open_carnival2_close=nil
open_carnival3_info=nil
world_team_coin=nil
world_team_close=nil
activity_login_give_gold_open_time=nil
world_person_score=nil
godanimal_coin=nil
world_mine_close=nil
currentConfig=nil
godArm_close=nil
awake_close=nil
awake_copy_close=nil
fight_force_max=nil
grain=nil
hero_legend_coin=nil
legend_book_coin=nil
brochure_coin=nil
activity_answer_close=nil
worldtrinity_close=nil
strategy=nil
mergeServerTime=nil
halidom_close=nil
huntdeer_close=nil
cross_clan_battle_close=nil
spirit_coin=nil
chat_barrage_close=nil
contest_close=nil
trialRoad_close=nil
search_name_close=nil
classic_war_close=nil
classic_war_coin=nil
bingshu_coin=nil
activity_forward_furchase_close=nil
devil_coin=nil
god_animal_explore_coin=nil
country_war_coin=nil
unify_coin=nil
first_ride_coin=nil
soaring_coin=nil
country_war_close=nil
unify_close=nil
first_ride_close=nil
cavern_explore_close=nil
activity_csrank_close=nil
famous_hero_map=nil
famous_raffle_close=nil
activity_weekly_close=nil
activity_monthly_close=nil
activity_beauty_close=nil
daily_discount_close=nil
soaring_copy_close=nil
cross_guild_close=nil
cross_guild_war_close=nil
cross_guild_war_dev_close=nil
fodder_battle_close=nil
cg_clan_battle_close=nil
devil_copy_shop_close_time=nil
skincoin_purple=nil
skincoin_orange=nil
skincoin_red=nil
skincoin_gold=nil
skincoin_darkgold=nil
qushuiyan_coin=nil
cross_guild_coin=nil
voucher_coin=nil
hunshixilian_coin=nil
cross_guild_id=nil
cross_guild_tech_coin=nil
secret_pass_score=nil
activity_8years_score=nil
activity_8years_exchange=nil
can_send=nil
can_receive=nil
time_machine_voucher_coin=nil
iron_gold_coin=nil
function getTimeMachineGuildID(a)
if a.tm_cross_guild_id and tonumber(a.tm_cross_guild_id)>0 then
return a.tm_cross_guild_id
end
end
function getCrossTech(a)
return a.cross_guild_tech_coin or 0
end
function delCrosstech_coin(a,b)
a.cross_guild_tech_coin=a.cross_guild_tech_coin-b
end
function addCrosstech_coin(a,b)
a.cross_guild_tech_coin=a.cross_guild_tech_coin or 0
a.cross_guild_tech_coin=a.cross_guild_tech_coin+b
end
function addQushuiyan_coin(a,b)
a.qushuiyan_coin=a.qushuiyan_coin or 0
a.qushuiyan_coin=a.qushuiyan_coin+b
end
function addSkincoin_purple(a,b)
a.skincoin_purple=a.skincoin_purple or 0
a.skincoin_purple=a.skincoin_purple+b
end
function addSkincoin_orange(a,b)
a.skincoin_orange=a.skincoin_orange or 0
a.skincoin_orange=a.skincoin_orange+b
end
function addSkincoin_red(a,b)
a.skincoin_red=a.skincoin_red or 0
a.skincoin_red=a.skincoin_red+b
end
function addSkincoin_gold(a,b)
a.skincoin_gold=a.skincoin_gold or 0
a.skincoin_gold=a.skincoin_gold+b
end
function addSkincoin_darkgold(a,b)
a.skincoin_darkgold=a.skincoin_darkgold or 0
a.skincoin_darkgold=a.skincoin_darkgold+b
end
function delSkincoin_purple(a,b)
a.skincoin_purple=a.skincoin_purple-b
end
function delSkincoin_orange(a,b)
a.skincoin_orange=a.skincoin_orange-b
end
function delSkincoin_red(a,b)
a.skincoin_red=a.skincoin_red-b
end
function delSkincoin_gold(a,b)
a.skincoin_gold=a.skincoin_gold-b
end
function delSkincoin_darkgold(a,b)
a.skincoin_darkgold=a.skincoin_darkgold-b
end
function delQushuiyan_gold(a,b)
a.qushuiyan_coin=a.qushuiyan_coin-b
end
function getSkincoin_purplen(a)
return a.skincoin_purple or 0
end
function getSkincoin_orange(a)
return a.skincoin_orange or 0
end
function getSkincoin_red(a)
return a.skincoin_red or 0
end
function getSkincoin_gold(a)
return a.skincoin_gold or 0
end
function getSkincoin_darkgold(a)
return a.skincoin_darkgold or 0
end
function isOpenHeroAwake(a)
return a.level>=a.currentConfig["awake_open_lv"]and(not a.awake_close)
end
function isOpenHeroGold(a)
return a:_mainData().openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_121)
end
function setAttrDressId(a,b)
a.attr_dress_id=tonumber(b)or 0
a.dress_attrMap={}
a.dress_attrList_giftAddAll={}
if a.attr_dress_id<=0 then return end
local c=g.databaseManager.fashionReader:getRowById(a.attr_dress_id)
if not c then return end
for d,e in ipairs(c["base_attr"])do
local f,h=e[1],e[2]
a.dress_attrMap[f]=a.dress_attrMap[f]or 0
a.dress_attrMap[f]=a.dress_attrMap[f]+h
end
for i,j in ipairs(c["grow_attr"])do
local k,l=j[1],j[2]
a.dress_attrMap[k]=a.dress_attrMap[k]or 0
a.dress_attrMap[k]=a.dress_attrMap[k]+l*(a.dress_info[a.attr_dress_id]-1)
end
local m=a.dress_info[a.attr_dress_id]
for n,o in ipairs(c["strength_gift"])do
if(m>=o[1])then
local p=g.databaseManager.herogiftReader:getRowById(o[2])
for q,r in ipairs(p["attri_ids"])do
local s=r[1]
local t=r[2]
a.dress_attrMap[s]=a.dress_attrMap[s]or 0
a.dress_attrMap[s]=a.dress_attrMap[s]+t
end
if(p["add_all_attri_type"]and p["add_all_attri"])then
local u={}
for v,w in ipairs(p["add_all_attri"])do
u[w[1]]=w[2]
end
local x={["type"]=p["add_all_attri_type"],["attrs"]=u}
table.insert(a.dress_attrList_giftAddAll,x)
end
end
end
end
function setDressId(a,b)
a.dress_id=b
end
function getButtonShowPreLevel(a)
return a.level+(a.currentConfig["button_show_pre_level"]or 3)
end
function getVoucherCoin(a)
return a.voucher_coin or 0
end
function delVoucherCoin(a,b)
a.voucher_coin=a.voucher_coin-b
end
function delTimeMachineVoucherCoin(a,b)
a.time_machine_voucher_coin=a.time_machine_voucher_coin-b
end
function getIronGoldCoin(a)
return a.iron_gold_coin or 0
end
function addIronGoldCoin(a,b)
a.iron_gold_coin=a:getIronGoldCoin()+b
end
function delIronGoldCoin(a,b)
a.iron_gold_coin=a:getIronGoldCoin()-b
end
function getDevilCoin(a)
return a.devil_coin
end
function addDevilCoin(a,b)
a.devil_coin=a.devil_coin or 0
a.devil_coin=a.devil_coin+b
end
function delDevilCoin(a,b)
a.devil_coin=a.devil_coin-b
end
function getSoaringCoin(a)
return a.soaring_coin
end
function getQushuiyanCoin(a)
return a.qushuiyan_coin
end
function addSoaringCoin(a,b)
a.soaring_coin=a.soaring_coin or 0
a.soaring_coin=a.soaring_coin+b
end
function delSoaringCoin(a,b)
a.soaring_coin=a.soaring_coin-b
end
function delQushuiyanCoin(a,b)
a.qushuiyan_coin=a.qushuiyan_coin-b
end
function getNationalWarCoin(a)
return tonumber(a.country_war_coin)
end
function addNationalWarCoin(a,b)
a.country_war_coin=a.country_war_coin or 0
a.country_war_coin=a.country_war_coin+b
end
function delNationalWarCoin(a,b)
a.country_war_coin=a.country_war_coin-b
end
function getUnifyWorldCoin(a)
return tonumber(a.unify_coin)
end
function getFirstRideCoin(a)
return tonumber(a.first_ride_coin)
end
function addUnifyWorldCoin(a,b)
a.unify_coin=a.unify_coin or 0
a.unify_coin=a.unify_coin+b
end
function addFirstRideCoin(a,b)
a.first_ride_coin=a.first_ride_coin or 0
a.first_ride_coin=a.first_ride_coin+b
end
function delUnifyWorldCoin(a,b)
a.unify_coin=a.unify_coin-b
end
function delFirstRideCoin(a,b)
a.first_ride_coin=a.first_ride_coin-b
end
function addSpiritCoin(a,b)
a.spirit_coin=a.spirit_coin or 0
a.spirit_coin=a.spirit_coin+b
end
function getSpiritCoin(a)
return a.spirit_coin
end
function delSpiritCoin(a,b)
a.spirit_coin=a.spirit_coin-b
end
function addDarkGoldCoin(a,b)
a.darkgold_coin=a.darkgold_coin or 0
a.darkgold_coin=a.darkgold_coin+b
end
function getDarkGoldCoin(a)
return a.darkgold_coin
end
function delDarkGoldCoin(a,b)
a.darkgold_coin=a.darkgold_coin-b
end
function addCrossGuildCoin(a,b)
a.cross_guild_coin=a.cross_guild_coin or 0
a.cross_guild_coin=a.cross_guild_coin+b
end
function getCrossGuildCoin(a)
return a.cross_guild_coin
end
function delCrossGuildCoin(a,b)
a.cross_guild_coin=a.cross_guild_coin-b
end
function setFc(a,b)
a.oldFc=a.fc
a.fc=b
a.fight_force_max=tonumber(a.fight_force_max)or 0
if(a.fc>a.fight_force_max)then
a.fight_force_max=a.fc
end
end
function updateFc(a)
a:setFc(a:_mainData().heroFormationData:getFc())
end
function setExp(a,b)
a.exp=b
end
function getVipExp(a)
return a.vip_exp
end
function addVipExp(a,b)
a.vip_exp=a.vip_exp+b
a:calculateVip()
end
function delVipExp(a,b)
a.vip_exp=a.vip_exp-b
a:calculateVip()
end
function calculateVip(a)
a.vip=g.databaseManager.vipReader:getVipLevelByExp(a.vip_exp)
end
function getNextVipLevel(a)
return math.min(a.vip+1,g.databaseManager.vipReader:getMaxVipLevel())
end
function initConfig(a)
a.heroWashConfig=g.databaseManager.heroWashConfigReader:getRowById(1)
a.levelMax=g.databaseManager.currentConfigReader:currentVersionlvLimit()
local b=g.databaseManager.currentConfigReader:getConfig()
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
for l,m in ipairs(g.databaseManager.currentConfigReader:getConfig()["spirit_equip"])do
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
a.godArm_realwash_config=g.databaseManager.godarmRealwashConfigReader and g.databaseManager.godarmRealwashConfigReader:getRowById(1)or{}
a.godArm_realwash_map={}
local v=type(a.godArm_realwash_config)=="table"and a.godArm_realwash_config["godarm_quality_limit"]or nil
local w=type(a.godArm_realwash_config)=="table"and a.godArm_realwash_config["godarm_upgrade_limit"]or nil
if type(v)=="table"and type(w)=="table"then
for x,y in ipairs(v)do
a.godArm_realwash_map[y]=w[x]
end
end
a.gold_recharge_monthCard=0
end
function checkActRewardIsChange(a)
if a.currentConfig and a.currentConfig["activity_decollate_time"]then
local b=string.sub(tostring(a.currentConfig["activity_decollate_time"]),3,14)
local c=g.timeUtil:getSecondByString(b)
local d=g.timeUtil:getSecondByString(g.openServerTime)
if c<d then
return"_after"
end
end
return""
end
function setUtid(a,b)
a.utid=b
a.sex=a:_db().currentConfigReader:getHeroTypeByUtid(a.utid)
local c=a:_db().heroReader:getRowById(a.utid)
a.default_fashion_id=a.default_fashion_map[c["init_quality"]]
a.dress_info[a.default_fashion_id]=1
if(not a.dress_id or a.dress_id==0 or a.default_fashion_ids[a.dress_id])then
a:setDressId(a.default_fashion_id)
end
if(not a.attr_dress_id or a.attr_dress_id==0 or a.default_fashion_ids[a.attr_dress_id])then
a:setAttrDressId(a.default_fashion_id)
end
end
function setLevel(a,b)
a.level=math.min(b,a.levelMax)
a:_setLevelLimit()
a:_setHeroNumLimit()
end
function setUname(a,b)
a.uname=b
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
a.reinforceMax_topAnimal=a:getLevelLimit(b["topAnimal_enhance_lv_factor"])
a.starMax_topAnimal=b["topAnimal_star_lv"]
end
function getProgressMaxArmRed(a,b)
for c=#b,1,-1 do
local d=b[c]
if(a.level>d[1])then
return d[2]
end
end
return 0
end
function _setHeroNumLimit(a)
if(a.hero_partner_num<6)then
a.hero_partner_num=0
for b=1,6 do
local c=a.hero_partner_map[b]
if(a.level>=c)then
a.hero_partner_num=a.hero_partner_num+1
end
end
end
if(a.hero_position_num<6)then
a.hero_position_num=0
for d=1,6 do
local e=a.hero_position_map[d]
if(a.level>=e)then
a.hero_position_num=a.hero_position_num+1
end
end
end
end
function getLevelLimit(a,b)
return math.min(math.floor(b[1]/10000*a.level+b[2]),b[3])
end
function setDestiny(a,b)
a.destiny=b or-1
end
function getFame(a)
return a.fame
end
function addFame(a,b)
a.fame=a.fame+b
end
function delFame(a,b)
a.fame=a.fame-b
end
function getGodArmCoin(a)
return a.godarm_coin
end
function addGodArmCoin(a,b)
a.godarm_coin=a.godarm_coin+b
end
function delGodArmCoin(a,b)
a.godarm_coin=a.godarm_coin-b
end
function getLordwarCoin(a)
return a.lordwar_coin
end
function addLordwarCoin(a,b)
a.lordwar_coin=a.lordwar_coin+b
end
function delLordwarCoin(a,b)
a.lordwar_coin=a.lordwar_coin-b
end
function getPetCoin(a)
return a.pet_coin
end
function addPetCoin(a,b)
a.pet_coin=a.pet_coin+b
end
function delPetCoin(a,b)
a.pet_coin=a.pet_coin-b
end
function getWroldTeamCoin(a)
return a.world_team_coin
end
function addWroldTeamCoin(a,b)
a.world_team_coin=a.world_team_coin+b
end
function delWroldTeamCoin(a,b)
a.world_team_coin=a.world_team_coin-b
end
function getCrossBattleCoin(a)
return a.world_person_score
end
function addCrossBattleCoin(a,b)
a.world_person_score=a.world_person_score+b
end
function delCrossBattleCoin(a,b)
a.world_person_score=a.world_person_score-b
end
function getAwakeArmCoin(a)
return a.awakeArm_coin
end
function addAwakeArmCoin(a,b)
a.awakeArm_coin=a.awakeArm_coin+b
end
function delAwakeArmCoin(a,b)
a.awakeArm_coin=a.awakeArm_coin-b
end
function getBossCoin(a)
return a.boss_coin
end
function addBossCoin(a,b)
a.boss_coin=a.boss_coin+b
end
function delBossCoin(a,b)
a.boss_coin=a.boss_coin-b
end
function getEnergy(a)
return a.energy
end
function addEnergy(a,b)
a.energy=a.energy+b
end
function delEnergy(a,b)
if a.energy-b<0 then
a.energy=0
return
end
a.energy=a.energy-b
end
function setEnergy(a,b)
a.energy=b
end
function getBusinessCoin(a)
return a.business_coin
end
function addBusinessCoin(a,b)
a.business_coin=a.business_coin+b
end
function delBusinessCoin(a,b)
a.business_coin=a.business_coin-b
end
function getHeroSoul(a)
return a.hero_soul
end
function addHeroSoul(a,b)
a.hero_soul=a.hero_soul+b
end
function delHeroSoul(a,b)
a.hero_soul=a.hero_soul-b
end
function getAllGold(a)
if true then return a:getGoldRecharge()end
return a.gold_bind+a.gold
end
function delAllGold(a,b)
a:delGoldRecharge(b)
end
function addRebelCoin(a,b)
a.rebel_coin=a.rebel_coin+b
end
function delRebelCoin(a,b)
a.rebel_coin=a.rebel_coin-b
end
function getRebelCoin(a)
return a.rebel_coin
end
function addCopper(a,b)
a.copper=a.copper+b
end
function delCopper(a,b)
a.copper=a.copper-b
end
function getCopper(a)
return a.copper
end
function addGoldBind(a,b)
a.gold_bind=a.gold_bind+b
end
function delGoldBind(a,b)
a.gold_bind=a.gold_bind-b
end
function getGoldBind(a)
return a.gold_bind
end
function addGoldRecharge(a,b)
a.gold=a.gold+b
end
function delGoldRecharge(a,b)
a.gold=a.gold-b
end
function getGoldRecharge(a)
return a.gold
end
function getPrestige(a)
return a.prestige
end
function addPrestige(a,b)
a.prestige=a.prestige+b
end
function delPrestige(a,b)
a.prestige=a.prestige-b
end
function getArenaCoin(a)
return a.arena_coin
end
function addArenaCoin(a,b)
a.arena_coin=a.arena_coin+b
end
function delArenaCoin(a,b)
a.arena_coin=a.arena_coin-b
end
function getTowerCoin(a)
return a.tower_coin
end
function addTowerCoin(a,b)
a.tower_coin=a.tower_coin+b
end
function delTowerCoin(a,b)
a.tower_coin=a.tower_coin-b
end
function addExecution(a,b)
a.execution=a.execution+b
end
function delExecution(a,b)
a.execution=a.execution-b
end
function getExecution(a)
return a.execution
end
function addStone(a,b)
a.stone=a.stone+b
end
function delStone(a,b)
a.stone=a.stone-b
end
function getStone(a)
return a.stone
end
function addDestinyStar(a,b)
a.destiny_star=a.destiny_star+b
end
function delDestinyStar(a,b)
a.destiny_star=a.destiny_star-b
end
function getDestinyStar(a)
return tonumber(a.destiny_star)
end
function addGodAnimalCoin(a,b)
a.godanimal_coin=a.godanimal_coin+b
end
function delGodAnimalCoin(a,b)
a.godanimal_coin=a.godanimal_coin-b
end
function getGodAnimalCoin(a)
return a.godanimal_coin
end
function getGodAnimalExploreCoin(a)
return a.god_animal_explore_coin or 0
end
function addGodAnimalExploreCoin(a,b)
a.god_animal_explore_coin=a.god_animal_explore_coin+b
end
function delGodAnimalExploreCoin(a,b)
a.god_animal_explore_coin=a.god_animal_explore_coin-b
end
function getGrain(a)
return a.grain
end
function addGrain(a,b)
a.grain=a.grain+b
end
function delGrain(a,b)
a.grain=a.grain-b
end
function getHeroLegendCoin(a)
return a.hero_legend_coin
end
function addHeroLegendCoin(a,b)
a.hero_legend_coin=a.hero_legend_coin+b
end
function delHeroLegendCoin(a,b)
a.hero_legend_coin=a.hero_legend_coin-b
end
function getLegendBookCoin(a)
return a.legend_book_coin
end
function addLegendBookCoin(a,b)
a.legend_book_coin=a.legend_book_coin+b
end
function delLegendBookCoin(a,b)
a.legend_book_coin=a.legend_book_coin-b
end
function getClassicWarCoin(a)
return a.classic_war_coin
end
function getBingshurCoin(a)
return a.bingshu_coin or 0
end
function addBingshurCoin(a,b)
a.bingshu_coin=a.bingshu_coin+b
end
function delBingshurCoin(a,b)
a.bingshu_coin=a.bingshu_coin-b
end
function addClassicWarCoin(a,b)
a.classic_war_coin=a.classic_war_coin+b
end
function delClassicWarCoin(a,b)
a.classic_war_coin=a.classic_war_coin-b
end
function getBrochureCoin(a)
return a.brochure_coin
end
function addBrochureCoin(a,b)
a.brochure_coin=a.brochure_coin+b
end
function delBrochureCoin(a,b)
a.brochure_coin=a.brochure_coin-b
end
function getBrochurePoint(a)
return a.strategy or 0
end
function addBrochurePoint(a,b)
a.strategy=a.strategy+b
end
function delBrochurePoint(a,b)
a.strategy=a.strategy-b
end
function addStarSoulCoin(a,b)
a.star_soul=a.star_soul+b
end
function delStarSoulCoin(a,b)
a.star_soul=a.star_soul-b
end
function getStarSoulCoin(a)
return a.star_soul or 0
end
function getPost(a)
return a.post
end
function setPost(a,b)
a.post=b
end
function getGuildPoint(a)
return a.guild_point or 0
end
function addGuildPoint(a,b)
if not a.guild_point then
a.guild_point=0
end
a.guild_point=a.guild_point+b
end
function delGuildPoint(a,b)
if not a.guild_point then
a.guild_point=0
end
a.guild_point=a.guild_point-b
end
function addHuntDeerCoin(a,b)
a.huntdeer_coin=a.huntdeer_coin+b
end
function delHuntDeerCoin(a,b)
a.huntdeer_coin=a.huntdeer_coin-b
end
function getHuntDeerCoin(a)
return a.huntdeer_coin or 0
end
function addBingFuCoin(a,b)
a.bingfu_coin=a.bingfu_coin+b
end
function delBingFuCoin(a,b)
a.bingfu_coin=a.bingfu_coin-b
end
function getBingFuCoin(a)
return a.bingfu_coin or 0
end
function getFirstCharge(a)
if a.va_recharge then
return a.va_recharge["first_recharge"]
end
end
function getFirstChargeById(a,b)
if b and a.va_recharge and a.va_recharge["first_recharge"]then
return a.va_recharge["first_recharge"][tostring(b)]
end
end
function resetFirstRecharge(a)
if a.va_recharge then
a.va_recharge["first_recharge"]={}
end
end
function setHeadFrameId(a,b)
a.avatar_id=b
end
function getHeadFrameId(a)
return a.avatar_id
end
function addActHeadFrameId(a,b)
if not a.va_avatar then
a.va_avatar={}
end
for c,d in ipairs(a.va_avatar)do
if d==b then
local e=a:_db().headFrameReader:getRowById(d)
local f=e["avatar_box_name"]
local h=e["recycle_item"]
local i=a:_rewardMgr():groupRewardInfoByTb(h)
if i then
g.alertSuspend:showAlert(string.format(lang("translate_1167"),f,i))
a:_rewardMgr():addRewardsByFixTb(h,false)
end
return
end
end
table.insert(a.va_avatar,b)
end
function getRecommendCharge(a)
if a.va_recharge then
return a.va_recharge["recommend_recharge"]
end
end
function addHunshixilian_coin(a,b)
a.hunshixilian_coin=a.hunshixilian_coin or 0
a.hunshixilian_coin=a.hunshixilian_coin+b
end
function delHunshixilian_coin(a,b)
a.hunshixilian_coin=a.hunshixilian_coin-b
end
function getHunshixilian_coin(a)
return a.hunshixilian_coin or 0
end
function addSecret_pass_score(a,b)
a.secret_pass_score=a.secret_pass_score or 0
a.secret_pass_score=a.secret_pass_score+b
end
function delSecret_pass_score(a,b)
a.secret_pass_score=a.secret_pass_score or 0
a.secret_pass_score=a.secret_pass_score-b
end
function getSecret_pass_score(a,b)
return a.secret_pass_score or 0
end
function addActivity_8years_score(a,b)
a.activity_8years_score=a.activity_8years_score or 0
a.activity_8years_score=a.activity_8years_score+b
end
function delActivity_8years_score(a,b)
a.activity_8years_score=a.activity_8years_score or 0
a.activity_8years_score=a.activity_8years_score-b
end
function getActivity_8years_score(a)
return a.activity_8years_score or 0
end
function addActivity_8years_exchange(a,b)
a.activity_8years_exchange=a.activity_8years_exchange or 0
a.activity_8years_exchange=a.activity_8years_exchange+b
end
function delActivity_8years_exchange(a,b)
a.activity_8years_exchange=a.activity_8years_exchange or 0
a.activity_8years_exchange=a.activity_8years_exchange-b
end
function getActivity_8years_exchange(a)
return a.activity_8years_exchange or 0
end
function getRecommendChargeById(a,b)
if b and a.va_recharge and a.va_recharge["recommend_recharge"]then
local c=a.currentConfig["recharge_double_begin_time"]
if c then
local d=g.timeManager:getServerTime()
local e=0
local f=0
for h,i in ipairs(c)do
local j=tonumber(string.sub(i,1,4))
local k=tonumber(string.sub(i,5,6))
local l=tonumber(string.sub(i,7,8))
local m=tonumber(string.sub(i,9,10))
local n=tonumber(string.sub(i,11,12))
local o=tonumber(string.sub(i,13,14))
local p=g.timeUtil:getTimeByDate({year=j,month=k,day=l,hour=m,min=n,sec=o})
if h==1 then
f=i
end
if d>=p then
e=p
else
break
end
end
if e==0 then
e=f
end
local q=a.va_recharge["recommend_recharge"]
local r=a.va_recharge["recommend_recharge"][tostring(b)]
local s=g.databaseManager.payReader:getRowById(b)
local t=s["Stall"]
for u,v in pairs(q)do
local w=g.databaseManager.payReader:getRowById(tonumber(u))
local x=w["Stall"]
if v and t==x then
if tonumber(r)and tonumber(r)>=e then
return true
end
r=v
end
end
if tonumber(r)and tonumber(r)>0 then
if d<e then
return true
else
if tonumber(r)>=e then
return true
else
return false
end
end
else
if d>e then
return false
else
return r
end
end
end
end
end
function getGoldRechargeNoMonthCard(a)
return(tonumber(a.gold_recharge_accum_all)or 0)-(tonumber(a.gold_recharge_monthCard)or 0)
end
function methodName(a)
return g.netConst.CS_GET_USER
end
function parseData(a,b)
a:initConfig()
if type(b)=="table"then
for c,d in pairs(b)do
if c~="hero_position_map"and c~="hero_partner_map"then
a[c]=d
end
end
a:setLevel(a.level)
a:setDestiny(a.destiny)
end
a.copper=tonumber(a.copper)
g.levelRewardManager:run()
g.mainData.openSwitchData:addBindable()
g.mainData.discoverData:addBindable()
g.mainData.discoverData:updateEnergy()
a:regScUpdateUser()
a:initExecutionTime()
a:initEnergyTime()
if not a._pushedFixedRefresh then a._pushedFixedRefresh=true;a:push2FixedTimeRefreshData()end
if type(a.server_open_time)=="string"and#a.server_open_time>=14 then
g.openServerTime=string.sub(a.server_open_time,3,14)
end
if(a.mergeServerTime)then
g.mergeServerTime=a.mergeServerTime
end
a.dress_info=toarray(a.dress_info)
a.dress_expire=toarray(a.dress_expire)
g.mainData.fashionData:init()
a:setDressId(a.dress_id)
a:setAttrDressId(a.attr_dress_id)
a:regDressAddDress()
a:setUtid(a.utid)
g.mainData.heroDressData:parseData(b["dress_hero_info"]or{})
a:refreshFishionTimer()
end
function refreshFishionTimer(a)
if a.fashionShowTimer then
a.fashionShowTimer=g.timerManager:removeTimer(a.fashionShowTimer)
a.fashionShowTimer=nil
end
local b=function()
for b,c in pairs(a.dress_expire)do
if g.timeManager:getServerTime()>c and a.dress_info[b]then
a.dress_info[b]=nil
if a.attr_dress_id==b then
a:setAttrDressId(a.default_fashion_id)
a.FormationTipUtil:showFcTip()
end
if a.dress_id==b then
a:setDressId(a.default_fashion_id)
sendNotification(g.noteConst.NOTE_FASHION_CHANGE,1)
a.FormationTipUtil:showFcTip()
end
end
end
end
a.fashionShowTimer=g.timerManager:addTimer(1,b)
end
function fixedTimeRefreshData(a)
Logger.showTrace("UserData.fixedTimeRefreshData")
a.buy_copper_accum=0
end
function regDressAddDress(a)
a.dress_new={}
a.dress_new_fashionBook=false
local b=function(b)
if(a.dress_info[tonumber(b[1])])then
g.alertSuspend:showAlert(lang("translate_49"))
else
local c=g.databaseManager.fashionReader:getRowById(tonumber(b[1]))
a.dress_info[tonumber(b[1])]=1
a.dress_new[tonumber(b[1])]=true
if c.is_infinite==0 then
a.dress_expire[tonumber(b[1])]=g.timeManager:getServerTime()+c.time
end
g.mainData.heroFormationData.rpNode_arm:clearState()
g.mainData.fashionData:setCalculateFlag()
a.dress_new_fashionBook=true
g.mainData.fashionData:showAddAttr(tonumber(b[1]))
AudioEngine.playEffectByID(428)
end
end
g.network:ins():regPushCallback("re.dress.addDress",b,true)
end
function regScUpdateUser(a)
local b=function(b)a:onUpdateUser(b)end
g.network:ins():regPushCallback(g.netConst.SC_USER_UPDATEUSER,b,true)
end
function onUpdateUser(a,b)
if b~=nil then
local c=b["gold_recharge_accum_all"]
local d
if c then
d=a["gold_recharge_accum_all"]
sendNotification(g.noteConst.USER_DATA_RECHARGE,{old=d,add=c-d})
end
for e,f in pairs(b)do
a[e]=f
end
end
sendNotification(g.noteConst.USER_DATA_CHANGE)
end
function initExecutionTime(a)
a.e_timeId=-1
a.e_interval=nil
local b=a:_db().currentConfigReader:getConfig()
a.stamia_recover_limit=b["stamia_recover_limit"]or{}
a.stamia_recovertime=b["stamia_recovertime"]
a.e_curTime=g.timeManager:getServerTime()
a.e_lastTime=tonumber(a.execution_time)or a.e_curTime
a.e_nextTime=nil
local c=math.floor((a.e_curTime-a.e_lastTime)/a:recExecutionTime())
if a:getExecution()<a:excuLimit()then
if(a:getExecution()+c)>a:excuLimit()then
a.execution=a:excuLimit()
else
a:addExecution(c)
end
end
a.e_lastTime=a.e_lastTime+a:recExecutionTime()*c
a.e_nextTime=a.e_lastTime+a:recExecutionTime()
a.e_interval=(math.floor(a.e_nextTime-a.e_curTime))
a:startExecutionTime()
end
function excuLimit(a)
local b=0
for c,d in ipairs(a.stamia_recover_limit)do
b=d[2]
if d[1]>=a.level then
return b
end
end
return b
end
function recExecutionTime(a)
return a.stamia_recovertime
end
function startExecutionTime(a)
a:stopExecutionTime()
local b=function()a:executionRestoreHandler()end
a.e_timeId=g.timerManager:addTimer(a.e_interval,b)
end
function stopExecutionTime(a)
if a.e_timeId==-1 then return end
a.e_timeId=g.timerManager:removeTimer(a.e_timeId)
a.e_timeId=-1
end
function executionRestoreHandler(a)
local b=math.floor((g.timeManager:getServerTime()-a.e_lastTime)/a:recExecutionTime())
if a:getExecution()<a:excuLimit()then
local c=a:getExecution()+b
if c>a:excuLimit()then
a.execution=a:excuLimit()
else
a.execution=c
end
end
a.e_lastTime=a.e_lastTime+b*a:recExecutionTime()
if a.e_interval~=a:recExecutionTime()then
a.e_interval=a:recExecutionTime()
a:startExecutionTime()
end
end
function initEnergyTime(a)
local b=a:_db().currentConfigReader:getConfig()
a.energy_limit=b["energy_recover_limit"]
a.energy_recovertime=b["energy_recovertime"]
a.energy_timeId=-1
a.energy_interval=nil
a.energy_lastTime=a.energy_time
a.energy_curTime=g.timeManager:getServerTime()
a.energy_nextTime=nil
local c=math.floor((a.energy_curTime-a.energy_lastTime)/a.energy_recovertime)
if a.energy<a:energyLimit()then
if(a.energy+c)>a:energyLimit()then
a.energy=a:energyLimit()
else
a.energy=a.energy+c
end
end
a.energy_lastTime=a.energy_lastTime+a.energy_recovertime*c
a.energy_nextTime=a.energy_lastTime+a.energy_recovertime
a.energy_interval=(math.floor(a.energy_nextTime-a.energy_curTime))
a:startEnergyTime()
end
function energyLimit(a)
local b=0
for c,d in ipairs(a.energy_limit)do
b=d[2]
if d[1]>=a.level then
return b
end
end
return b
end
function startEnergyTime(a)
a:stopEnergyTime()
local b=function()a:energyRestoreHandler()end
a.energy_timeId=g.timerManager:addTimer(a.energy_interval,b)
end
function stopEnergyTime(a)
if a.energy_timeId==-1 then return end
a.energy_timeId=g.timerManager:removeTimer(a.energy_timeId)
end
function energyRestoreHandler(a)
local b=math.floor((g.timeManager:getServerTime()-a.energy_lastTime)/a.energy_recovertime)
if a.energy<a:energyLimit()then
local c=a.energy+b
if c>a:excuLimit()then
a.energy=a:energyLimit()
else
a.energy=c
end
end
a.energy_lastTime=a.energy_lastTime+b*a.energy_recovertime
if a.energy_interval~=a.energy_recovertime then
a.energy_interval=a.energy_recovertime
a:startEnergyTime()
end
end
function getAllExecutionFullTime(a)
local b=a.execution
local c=a:excuLimit()
local d=c<=b
if d then
return 0
end
a.nextPowerNum=a:getNextPowerNum()
return g.timeManager:getServerTime()+(c-(b+1))*a:recExecutionTime()+a.nextPowerNum
end
function getAllEnergyFullTime(a)
local b=a.energy
local c=a:energyLimit()
local d=c<=b
if d then
return 0
end
a.nextEnergyNum=a:getNextEnergyNum()
return g.timeManager:getServerTime()+(c-(b+1))*a.energy_recovertime+a.nextEnergyNum
end
function getNextPowerNum(a)
local b=a:_mainData().userdata.e_lastTime
local c=b+a:recExecutionTime()
local d=g.timeManager:getServerTime()
local e=(math.floor(c-d))
return e
end
function getNextEnergyNum(a)
local b=a:_mainData().userdata.energy_lastTime
local c=b+a.energy_recovertime
local d=g.timeManager:getServerTime()
local e=(math.floor(c-d))
return e
end
function getPriceNumByType(a,b)
if b then
if g.priceTypeConst.COPPER==b then
return a:getCopper()
end
if g.priceTypeConst.FAME==b then
return a:getFame()
end
if g.priceTypeConst.PET_COIN==b then
return a:getPetCoin()
end
if g.priceTypeConst.TEAM_COIN==b then
return a:getWroldTeamCoin()
end
if g.priceTypeConst.GOLD==b then
return a:getGoldRecharge()
end
if g.priceTypeConst.GOLD_BIND==b then
return a:getGoldBind()
end
if g.priceTypeConst.GODANIMAL_COIN==b then
return a:getGodAnimalCoin()
end
end
return 0
end
function checkIsFirstLogin(a)
return not g.timeUtil:checkTimeIsToday(a.last_login_time)
end
function checkIsTodayFirstLogin(a)
local b=g.mainData.configData:getConfig("initSignInStamp")
if not g.timeUtil:checkTimeIsToday(b)then
g.mainData.configData:setConfig("initSignInStamp",g.timeManager:getServerTime())
return true
end
return false
end
function spendVoucherCoin(a,b)
local c=function(c,d)
if c=="ok"then
a:delVoucherCoin(b[3]*10)
g.alertSuspend:showAlert(lang("qw_33"))
else
g.alertSuspend:showAlert(lang("translate_3595"))
end
end
g.network:sendMsg((a._isTM and"tmUser.forwardPurchaseByVoucherCoin"or"user.forwardPurchaseByVoucherCoin"),c,b)
end
function rechargeByVoucherCoin(a,b)
local c=function(c,d)
if c=="ok"then
a:delVoucherCoin(b[2])
g.alertSuspend:showAlert(lang("qw_33"))
else
g.alertSuspend:showAlert(lang("translate_3595"))
end
end
g.network:sendMsg((a._isTM and"tmUser.rechargeByVoucherCoin"or"user.rechargeByVoucherCoin"),c,b)
end
function goldBagByVoucherCoin(a,b)
local c=function(c,d)
if c=="ok"then
a:delVoucherCoin(b[3])
g.alertSuspend:showAlert(lang("qw_33"))
else
g.alertSuspend:showAlert(lang("translate_3595"))
end
end
g.network:sendMsg((a._isTM and"tmUser.goldBagByVoucherCoin"or"user.goldBagByVoucherCoin"),c,b)
end
function spendTimeMachineVoucherCoin(a,b)
local c=function(c,d)
if c=="ok"then
a:delTimeMachineVoucherCoin(b[3]*10)
g.alertSuspend:showAlert(lang("qw_33"))
else
g.alertSuspend:showAlert(lang("translate_3595"))
end
end
g.network:sendMsg("user.forwardPurchaseByTimeMachineVoucherCoin",c,b)
end
function rechargeByTimeMachineVoucherCoin(a,b)
local c=function(c,d)
if c=="ok"then
a:delTimeMachineVoucherCoin(b[2])
g.alertSuspend:showAlert(lang("qw_33"))
else
g.alertSuspend:showAlert(lang("translate_3595"))
end
end
g.network:sendMsg("user.rechargeByTimeMachineVoucherCoin",c,b)
end
function goldBagByTimeMachineVoucherCoin(a,b)
local c=function(c,d)
if c=="ok"then
a:delTimeMachineVoucherCoin(b[3])
g.alertSuspend:showAlert(lang("qw_33"))
else
g.alertSuspend:showAlert(lang("translate_3595"))
end
end
g.network:sendMsg("user.goldBagByTimeMachineVoucherCoin",c,b)
end
