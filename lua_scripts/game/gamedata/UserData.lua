module(...,seeall("core.BindableData"),package.seeall)FormationTipUtil=require("game.modules.heroFormation.FormationTipUtil")
_isTM=false function _db(self)return self._isTM and(g.databaseManager_TM or g.databaseManager)or g.databaseManager
end function _mainData(self)return self._isTM and(g.mainData_TM or g.mainData)or g.mainData end
function _rewardMgr(self)return self._isTM and(g.rewardManager_TM or g.rewardManager)or g.rewardManager
end function toString(self)return"UserData"end gold_recharge_monthCard=nil server_id=nil group_id=nil uid=nil
uname=nil level=nil utid=nil camp=nil guild_id=nil dress_id=nil execution=nil execution_time=nil
buy_execution_accum=nil buy_execution_time=nil awakeArm_coin=nil lordwar_coin=nil stone=nil destiny_star=nil
energy=nil energy_time=nil boss_coin=nil hero_bag_used=nil hero_bag_buy_times=nil arena_coin=nil pid=nil
godarm_coin=nil tower_coin=nil business_coin=nil vip=nil vip_exp=nil copper=nil gold_bind=nil gold=nil
prestige=nil ban_chat_time=nil town_id=nil visible_type=nil online_accum_time=nil login_time=nil
is_recharge=nil gold_recharge_accum_all=nil last_login_time=nil post=nil country=nil hero_soul=nil
guild_rejoin_cd=nil rebel_coin=nil uname_change_num=nil destiny=nil reinforceMax_arm=nil
reinforceMax_treasure=nil hero_levelMax=nil hero_destiny_levelMax=nil progressMax_arm=nil
progressMax_treasure=nil progressMax_awake=nil reinforceMax_spirit=nil reinforceMax_pet=nil levelMax=nil
server_open_time=nil exp=nil fc=nil oldFc=nil avatar_id=nil va_avatar=nil buy_copper_time=nil
buy_copper_accum=nil platform=nil dress_id=nil dress_info=nil dress_attrMap=nil dress_new=nil
dress_new_fashionBook=nil guild_point=nil boss_close=nil fiend_close=nil spirit_close=nil yanwu_close=nil
swap_close=nil guildwar_close=nil guildmanwar_close=nil pet_coin=nil pet_close=nil passcity_close=nil
swap_country_close=nil open_carnival2_close=nil open_carnival3_info=nil world_team_coin=nil
world_team_close=nil activity_login_give_gold_open_time=nil world_person_score=nil godanimal_coin=nil
world_mine_close=nil currentConfig=nil godArm_close=nil awake_close=nil awake_copy_close=nil
fight_force_max=nil grain=nil hero_legend_coin=nil legend_book_coin=nil brochure_coin=nil
activity_answer_close=nil worldtrinity_close=nil strategy=nil mergeServerTime=nil halidom_close=nil
huntdeer_close=nil cross_clan_battle_close=nil spirit_coin=nil chat_barrage_close=nil contest_close=nil
trialRoad_close=nil search_name_close=nil classic_war_close=nil classic_war_coin=nil bingshu_coin=nil
activity_forward_furchase_close=nil devil_coin=nil god_animal_explore_coin=nil country_war_coin=nil
unify_coin=nil first_ride_coin=nil soaring_coin=nil country_war_close=nil unify_close=nil
first_ride_close=nil cavern_explore_close=nil activity_csrank_close=nil famous_hero_map=nil
famous_raffle_close=nil activity_weekly_close=nil activity_monthly_close=nil activity_beauty_close=nil
daily_discount_close=nil soaring_copy_close=nil cross_guild_close=nil cross_guild_war_close=nil
cross_guild_war_dev_close=nil fodder_battle_close=nil cg_clan_battle_close=nil devil_copy_shop_close_time=nil
skincoin_purple=nil skincoin_orange=nil skincoin_red=nil skincoin_gold=nil skincoin_darkgold=nil
qushuiyan_coin=nil cross_guild_coin=nil voucher_coin=nil hunshixilian_coin=nil cross_guild_id=nil
cross_guild_tech_coin=nil secret_pass_score=nil activity_8years_score=nil activity_8years_exchange=nil
can_send=nil can_receive=nil time_machine_voucher_coin=nil iron_gold_coin=nil
function ctor(self)super.ctor(self)self.level=1 self.vip=0 self.vip_exp=0 self.copper=0 self.gold=0 self.gold_bind=0 self.prestige=0 self.execution=0 self.energy=0 self.fc=0 self.oldFc=0 self.fight_force_max=0 self.dress_info={}self.dress_expire={}self.dress_attrMap={}self.dress_attrList_giftAddAll={}self:initConfig()self:_setLevelLimit()self:_setHeroNumLimit()end
function getTimeMachineGuildID(self)if self.tm_cross_guild_id and tonumber(self.tm_cross_guild_id)>0 then
return self.tm_cross_guild_id end end
function getCrossTech(self)return self.cross_guild_tech_coin or 0 end
function delCrosstech_coin(self,num)self.cross_guild_tech_coin=self.cross_guild_tech_coin-num end
function addCrosstech_coin(self,num)self.cross_guild_tech_coin=self.cross_guild_tech_coin or 0 self.cross_guild_tech_coin=self.cross_guild_tech_coin+num
end function addQushuiyan_coin(self,num)self.qushuiyan_coin=self.qushuiyan_coin or 0 self.qushuiyan_coin=self.qushuiyan_coin+num
end function addSkincoin_purple(self,num)self.skincoin_purple=self.skincoin_purple or 0 self.skincoin_purple=self.skincoin_purple+num
end function addSkincoin_orange(self,num)self.skincoin_orange=self.skincoin_orange or 0 self.skincoin_orange=self.skincoin_orange+num
end function addSkincoin_red(self,num)self.skincoin_red=self.skincoin_red or 0 self.skincoin_red=self.skincoin_red+num
end function addSkincoin_gold(self,num)self.skincoin_gold=self.skincoin_gold or 0 self.skincoin_gold=self.skincoin_gold+num
end function addSkincoin_darkgold(self,num)self.skincoin_darkgold=self.skincoin_darkgold or 0 self.skincoin_darkgold=self.skincoin_darkgold+num
end function delSkincoin_purple(self,num)self.skincoin_purple=self.skincoin_purple-num end
function delSkincoin_orange(self,num)self.skincoin_orange=self.skincoin_orange-num end
function delSkincoin_red(self,num)self.skincoin_red=self.skincoin_red-num end
function delSkincoin_gold(self,num)self.skincoin_gold=self.skincoin_gold-num end
function delSkincoin_darkgold(self,num)self.skincoin_darkgold=self.skincoin_darkgold-num end
function delQushuiyan_gold(self,num)self.qushuiyan_coin=self.qushuiyan_coin-num end
function getSkincoin_purplen(self)return self.skincoin_purple or 0 end
function getSkincoin_orange(self)return self.skincoin_orange or 0 end
function getSkincoin_red(self)return self.skincoin_red or 0 end
function getSkincoin_gold(self)return self.skincoin_gold or 0 end
function getSkincoin_darkgold(self)return self.skincoin_darkgold or 0 end
function isOpenHeroAwake(self)if not self.currentConfig then self:initConfig()end return(tonumber(self.level)or 0)>=((self.currentConfig and self.currentConfig["awake_open_lv"])or 999)and(not self.awake_close)
end function isOpenHeroGold(self)return self:_mainData().openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_121)
end function setAttrDressId(self,id)self.attr_dress_id=tonumber(id)or 0 self.dress_attrMap={}self.dress_attrList_giftAddAll={}
if self.attr_dress_id<=0 then return end local record=g.databaseManager.fashionReader:getRowById(self.attr_dress_id)
if not record then return end for _,info in ipairs(record["base_attr"])do local key,value=info[1],info[2]
self.dress_attrMap[key]=self.dress_attrMap[key]or 0 self.dress_attrMap[key]=self.dress_attrMap[key]+value
end for _,info in ipairs(record["grow_attr"])do local key,value=info[1],info[2]self.dress_attrMap[key]=self.dress_attrMap[key]or 0
self.dress_attrMap[key]=self.dress_attrMap[key]+value*(self.dress_info[self.attr_dress_id]-1)end local level=self.dress_info[self.attr_dress_id]
for index,info in ipairs(record["strength_gift"])do if(level>=info[1])then local gift=g.databaseManager.herogiftReader:getRowById(info[2])
for _,v in ipairs(gift["attri_ids"])do local key=v[1]local value=v[2]self.dress_attrMap[key]=self.dress_attrMap[key]or 0
self.dress_attrMap[key]=self.dress_attrMap[key]+value end if(gift["add_all_attri_type"]and gift["add_all_attri"])then
local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]=v[2]end local t={["type"]=gift["add_all_attri_type"],["attrs"]=attrs}
table.insert(self.dress_attrList_giftAddAll,t)end end end end
function setDressId(self,id)self.dress_id=id end
function getButtonShowPreLevel(self)if not self.currentConfig then self:initConfig()end return(tonumber(self.level)or 0)+((self.currentConfig and self.currentConfig["button_show_pre_level"])or 3)
end function getVoucherCoin(self)return self.voucher_coin or 0 end
function delVoucherCoin(self,num)self.voucher_coin=self.voucher_coin-num end
function delTimeMachineVoucherCoin(self,num)self.time_machine_voucher_coin=self.time_machine_voucher_coin-num
end function getIronGoldCoin(self)return self.iron_gold_coin or 0 end
function addIronGoldCoin(self,num)self.iron_gold_coin=self:getIronGoldCoin()+num end
function delIronGoldCoin(self,num)self.iron_gold_coin=self:getIronGoldCoin()-num end
function getDevilCoin(self)return self.devil_coin end
function addDevilCoin(self,num)self.devil_coin=self.devil_coin or 0 self.devil_coin=self.devil_coin+num
end function delDevilCoin(self,num)self.devil_coin=self.devil_coin-num end
function getSoaringCoin(self)return self.soaring_coin end
function getQushuiyanCoin(self)return self.qushuiyan_coin end
function addSoaringCoin(self,num)self.soaring_coin=self.soaring_coin or 0 self.soaring_coin=self.soaring_coin+num
end function delSoaringCoin(self,num)self.soaring_coin=self.soaring_coin-num end
function delQushuiyanCoin(self,num)self.qushuiyan_coin=self.qushuiyan_coin-num end
function getNationalWarCoin(self)return tonumber(self.country_war_coin)end
function addNationalWarCoin(self,num)self.country_war_coin=self.country_war_coin or 0 self.country_war_coin=self.country_war_coin+num
end function delNationalWarCoin(self,num)self.country_war_coin=self.country_war_coin-num end
function getUnifyWorldCoin(self)return tonumber(self.unify_coin)end
function getFirstRideCoin(self)return tonumber(self.first_ride_coin)end
function addUnifyWorldCoin(self,num)self.unify_coin=self.unify_coin or 0 self.unify_coin=self.unify_coin+num
end function addFirstRideCoin(self,num)self.first_ride_coin=self.first_ride_coin or 0 self.first_ride_coin=self.first_ride_coin+num
end function delUnifyWorldCoin(self,num)self.unify_coin=self.unify_coin-num end
function delFirstRideCoin(self,num)self.first_ride_coin=self.first_ride_coin-num end
function addSpiritCoin(self,num)self.spirit_coin=self.spirit_coin or 0 self.spirit_coin=self.spirit_coin+num
end function getSpiritCoin(self)return self.spirit_coin end
function delSpiritCoin(self,num)self.spirit_coin=self.spirit_coin-num end
function addDarkGoldCoin(self,num)self.darkgold_coin=self.darkgold_coin or 0 self.darkgold_coin=self.darkgold_coin+num
end function getDarkGoldCoin(self)return self.darkgold_coin end
function delDarkGoldCoin(self,num)self.darkgold_coin=self.darkgold_coin-num end
function addCrossGuildCoin(self,num)self.cross_guild_coin=self.cross_guild_coin or 0 self.cross_guild_coin=self.cross_guild_coin+num
end function getCrossGuildCoin(self)return self.cross_guild_coin end
function delCrossGuildCoin(self,num)self.cross_guild_coin=self.cross_guild_coin-num end
function setFc(self,fc)self.oldFc=self.fc self.fc=fc self.fight_force_max=tonumber(self.fight_force_max)or 0
if(self.fc>self.fight_force_max)then self.fight_force_max=self.fc end end
function updateFc(self)self:setFc(self:_mainData().heroFormationData:getFc())end
function setExp(self,exp)self.exp=exp end
function getVipExp(self)return self.vip_exp end
function addVipExp(self,value)self.vip_exp=(tonumber(self.vip_exp)or 0)+(tonumber(value)or 0)self:calculateVip()end
function delVipExp(self,value)self.vip_exp=math.max(0,(tonumber(self.vip_exp)or 0)-(tonumber(value)or 0))self:calculateVip()end
function calculateVip(self)local cur=tonumber(self.vip)or 0 local calc=tonumber(g.databaseManager.vipReader:getVipLevelByExp(self.vip_exp))or 0 if calc>cur then self.vip=calc end end
function getNextVipLevel(self)return math.min(self.vip+1,g.databaseManager.vipReader:getMaxVipLevel())end
function initConfig(self)local db=self:_db()if not db or not db.currentConfigReader then return end self.heroWashConfig=db.heroWashConfigReader and db.heroWashConfigReader:getRowById(1)or{}self.levelMax=db.currentConfigReader:currentVersionlvLimit()
local config=db.currentConfigReader:getConfig()self.currentConfig=config self.hero_partner_map={}
self.hero_position_map={}self.hero_partner_num=0 self.hero_position_num=0 self.hero_partner_num_max=#config["union_open_lv"]
self.union_open_num=config["union_open_num"]or 10 for _,v in ipairs(config["union_open_lv"])do self.hero_partner_map[v[2]]=v[1]
end for _,v in ipairs(config["battle_number_limit"])do self.hero_position_map[v[2]]=v[1]end self.hero_spirit_map={}
if(config["spirit_open_lv"])then for _,v in ipairs(config["spirit_open_lv"])do self.hero_spirit_map[v[2]]=v[1]
end end self.hero_yanWu_map={}if(config["yanwu_open_lv"])then for _,v in ipairs(config["yanwu_open_lv"])do
self.hero_yanWu_map[v[2]]=v[1]end end self.slot2Spirit={}for index,type_list in ipairs(config["spirit_equip"]or{})do
self.slot2Spirit[index]={}for _,type in ipairs(type_list)do if(type>0)then self.slot2Spirit[index][type]=true
end end end self.hero_partner_gold={}if(config["union_open_gold"])then for _,v in ipairs(config["union_open_gold"])do
self.hero_partner_gold[v[2]]=v[1]end end self.default_fashion_map={}for _,v in ipairs(config["default_fashion_map"])do
self.default_fashion_map[v[1]]=v[2]end self.default_fashion_ids={}for _,id in ipairs(config["default_fashion_ids"])do
self.default_fashion_ids[id]=true end self.hero_wash_open=config["hero_wash_open"]self.godArm_realwash_config=db.godarmRealwashConfigReader and db.godarmRealwashConfigReader:getRowById(1)or{}
self.godArm_realwash_map={}local qLimits=type(self.godArm_realwash_config)=="table"and self.godArm_realwash_config["godarm_quality_limit"]or nil
local uLimits=type(self.godArm_realwash_config)=="table"and self.godArm_realwash_config["godarm_upgrade_limit"]or nil
if type(qLimits)=="table"and type(uLimits)=="table"then for index,quality in ipairs(qLimits)do self.godArm_realwash_map[quality]=uLimits[index]
end end self.gold_recharge_monthCard=0 end
function checkActRewardIsChange(self)if self.currentConfig and self.currentConfig["activity_decollate_time"]then
local checkTime=string.sub(tostring(self.currentConfig["activity_decollate_time"]),3,14)local time=g.timeUtil:getSecondByString(checkTime)
local second=g.timeUtil:getSecondByString(g.openServerTime)if time<second then return"_after"end end
return""end function setUtid(self,id)self.utid=id self.sex=self:_db().currentConfigReader:getHeroTypeByUtid(self.utid)
local record=self:_db().heroReader:getRowById(self.utid)self.default_fashion_id=self.default_fashion_map[record["init_quality"]]
self.dress_info[self.default_fashion_id]=1 if(not self.dress_id or self.dress_id==0 or self.default_fashion_ids[self.dress_id])then
self:setDressId(self.default_fashion_id)end if(not self.attr_dress_id or self.attr_dress_id==0 or self.default_fashion_ids[self.attr_dress_id])then
self:setAttrDressId(self.default_fashion_id)end end
function setLevel(self,level)self.level=math.min(level,self.levelMax)self:_setLevelLimit()self:_setHeroNumLimit()
end function setUname(self,uname)self.uname=uname end
function _setLevelLimit(self)local db=self:_db()if not db or not db.levelLimitReader then return end local config=db.levelLimitReader:getConfig()self.hero_levelMax=self:getLevelLimit(config["hero_lv_factor"])
self.hero_destiny_levelMax=self:getLevelLimit(config["hero_destiny_lv_factor"])self.reinforceMax_arm=self:getLevelLimit(config["item_enhance_lv_factor"])
self.reinforceMax_treasure=self:getLevelLimit(config["treasure_enhance_lv_factor"])self.progressMax_arm=self:getLevelLimit(config["item_progress_lv_factor"])
self.progressMax_treasure=self:getLevelLimit(config["treasure_progress_lv_factor"])self.progressMax_awake=self:getLevelLimit(config["jewel_progress_lv_factor"])
if(config["spirit_enhance_lv_factor"])then self.reinforceMax_spirit=self:getLevelLimit(config["spirit_enhance_lv_factor"])
end self.reinforceMax_pet=self:getLevelLimit(config["pet_enhance_lv_factor"])self.reinforceMax_fashion=self:getLevelLimit(config["fashion_enhance_lv_factor"])
self.reinforceMax_godAnimal=self:getLevelLimit(config["godAnimal_enhance_lv_factor"])self.progressMax_arm_red=self:getProgressMaxArmRed(config["red_arm_progress_lv"])
self.reinforceMax_treasure_red=config["red_treasure_enhance_lv"]self.progressMax_treasure_red=self:getProgressMaxArmRed(config["red_treasure_progress_lv"])
self.progressMax_awake_red=self:getProgressMaxArmRed(config["red_jewel_progress_lv"])self.progressMax_godAnimal=config["godAnimal_progress_lv"]
self.starMax_godAnimal=config["godAnimal_star_lv"]self.reinforceMax_brochure=self:getLevelLimit(config["brochure_enhance_lv_factor"])
self.progressMax_brochure=config["brochure_progress_lv_factor"]self.counsellor_levelMax=self:getLevelLimit(config["counsellor_enhance_lv_factor"])
self.counsellor_starMax=config["counsellor_star_lv"]self.counsellor_arm_levelMax=self:getLevelLimit(config["equip_enhance_lv_factor"])
self.counsellor_arm_starMax=config["equip_star_lv"]self.reinforceMax_topAnimal=self:getLevelLimit(config["topAnimal_enhance_lv_factor"])
self.starMax_topAnimal=config["topAnimal_star_lv"]end
function getProgressMaxArmRed(self,list)for i=#list,1,-1 do local info=list[i]if(self.level>info[1])then
return info[2]end end return 0 end
function _setHeroNumLimit(self)if(self.hero_partner_num<6)then self.hero_partner_num=0 for index=1,6 do
local openLevel=self.hero_partner_map[index]if(self.level>=openLevel)then self.hero_partner_num=self.hero_partner_num+1
end end end if(self.hero_position_num<6)then self.hero_position_num=0 for index=1,6 do local openLevel=self.hero_position_map[index]
if(self.level>=openLevel)then self.hero_position_num=self.hero_position_num+1 end end end end
function getLevelLimit(self,args)return math.min(math.floor(args[1]/10000*self.level+args[2]),args[3])end
function setDestiny(self,value)self.destiny=value or-1 end
function getFame(self)return self.fame end
function addFame(self,value)self.fame=self.fame+value end
function delFame(self,value)self.fame=self.fame-value end
function getGodArmCoin(self)return self.godarm_coin end
function addGodArmCoin(self,value)self.godarm_coin=self.godarm_coin+value end
function delGodArmCoin(self,value)self.godarm_coin=self.godarm_coin-value end
function getLordwarCoin(self)return self.lordwar_coin end
function addLordwarCoin(self,value)self.lordwar_coin=self.lordwar_coin+value end
function delLordwarCoin(self,value)self.lordwar_coin=self.lordwar_coin-value end
function getPetCoin(self)return self.pet_coin end
function addPetCoin(self,value)self.pet_coin=self.pet_coin+value end
function delPetCoin(self,value)self.pet_coin=self.pet_coin-value end
function getWroldTeamCoin(self)return self.world_team_coin end
function addWroldTeamCoin(self,value)self.world_team_coin=self.world_team_coin+value end
function delWroldTeamCoin(self,value)self.world_team_coin=self.world_team_coin-value end
function getCrossBattleCoin(self)return self.world_person_score end
function addCrossBattleCoin(self,value)self.world_person_score=self.world_person_score+value end
function delCrossBattleCoin(self,value)self.world_person_score=self.world_person_score-value end
function getAwakeArmCoin(self)return self.awakeArm_coin end
function addAwakeArmCoin(self,value)self.awakeArm_coin=self.awakeArm_coin+value end
function delAwakeArmCoin(self,value)self.awakeArm_coin=self.awakeArm_coin-value end
function getBossCoin(self)return self.boss_coin end
function addBossCoin(self,value)self.boss_coin=self.boss_coin+value end
function delBossCoin(self,value)self.boss_coin=self.boss_coin-value end
function getEnergy(self)return self.energy end
function addEnergy(self,value)self.energy=self.energy+value end
function delEnergy(self,value)if self.energy-value<0 then self.energy=0 return end self.energy=self.energy-value
end function setEnergy(self,value)self.energy=value end
function getBusinessCoin(self)return self.business_coin end
function addBusinessCoin(self,value)self.business_coin=self.business_coin+value end
function delBusinessCoin(self,value)self.business_coin=self.business_coin-value end
function getHeroSoul(self)return self.hero_soul end
function addHeroSoul(self,value)self.hero_soul=self.hero_soul+value end
function delHeroSoul(self,value)self.hero_soul=self.hero_soul-value end
function getAllGold(self)if true then return self:getGoldRecharge()end return self.gold_bind+self.gold
end function delAllGold(self,delVal)self:delGoldRecharge(delVal)end
function addRebelCoin(self,value)self.rebel_coin=self.rebel_coin+value end
function delRebelCoin(self,value)self.rebel_coin=self.rebel_coin-value end
function getRebelCoin(self)return self.rebel_coin end
function addCopper(self,value)self.copper=self.copper+value end
function delCopper(self,value)self.copper=self.copper-value end
function getCopper(self)return self.copper end
function addGoldBind(self,addVal)self.gold_bind=self.gold_bind+addVal end
function delGoldBind(self,delVal)self.gold_bind=self.gold_bind-delVal end
function getGoldBind(self)return self.gold_bind end
function addGoldRecharge(self,addVal)self.gold=self.gold+addVal end
function delGoldRecharge(self,delVal)self.gold=self.gold-delVal end
function getGoldRecharge(self)return self.gold end
function getPrestige(self)return self.prestige end
function addPrestige(self,value)self.prestige=self.prestige+value end
function delPrestige(self,value)self.prestige=self.prestige-value end
function getArenaCoin(self)return self.arena_coin end
function addArenaCoin(self,value)self.arena_coin=self.arena_coin+value end
function delArenaCoin(self,value)self.arena_coin=self.arena_coin-value end
function getTowerCoin(self)return self.tower_coin end
function addTowerCoin(self,value)self.tower_coin=self.tower_coin+value end
function delTowerCoin(self,value)self.tower_coin=self.tower_coin-value end
function addExecution(self,addVal)self.execution=self.execution+addVal end
function delExecution(self,delVal)self.execution=self.execution-delVal end
function getExecution(self)return self.execution end
function addStone(self,value)self.stone=self.stone+value end
function delStone(self,value)self.stone=self.stone-value end
function getStone(self)return self.stone end
function addDestinyStar(self,value)self.destiny_star=self.destiny_star+value end
function delDestinyStar(self,value)self.destiny_star=self.destiny_star-value end
function getDestinyStar(self)return tonumber(self.destiny_star)end
function addGodAnimalCoin(self,value)self.godanimal_coin=self.godanimal_coin+value end
function delGodAnimalCoin(self,value)self.godanimal_coin=self.godanimal_coin-value end
function getGodAnimalCoin(self)return self.godanimal_coin end
function getGodAnimalExploreCoin(self)return self.god_animal_explore_coin or 0 end
function addGodAnimalExploreCoin(self,num)self.god_animal_explore_coin=self.god_animal_explore_coin+num
end function delGodAnimalExploreCoin(self,num)self.god_animal_explore_coin=self.god_animal_explore_coin-num
end function getGrain(self)return self.grain end
function addGrain(self,num)self.grain=self.grain+num end
function delGrain(self,num)self.grain=self.grain-num end
function getHeroLegendCoin(self)return self.hero_legend_coin end
function addHeroLegendCoin(self,num)self.hero_legend_coin=self.hero_legend_coin+num end
function delHeroLegendCoin(self,num)self.hero_legend_coin=self.hero_legend_coin-num end
function getLegendBookCoin(self)return self.legend_book_coin end
function addLegendBookCoin(self,num)self.legend_book_coin=self.legend_book_coin+num end
function delLegendBookCoin(self,num)self.legend_book_coin=self.legend_book_coin-num end
function getClassicWarCoin(self)return self.classic_war_coin end
function getBingshurCoin(self)return self.bingshu_coin or 0 end
function addBingshurCoin(self,num)self.bingshu_coin=self.bingshu_coin+num end
function delBingshurCoin(self,num)self.bingshu_coin=self.bingshu_coin-num end
function addClassicWarCoin(self,num)self.classic_war_coin=self.classic_war_coin+num end
function delClassicWarCoin(self,num)self.classic_war_coin=self.classic_war_coin-num end
function getBrochureCoin(self)return self.brochure_coin end
function addBrochureCoin(self,num)self.brochure_coin=self.brochure_coin+num end
function delBrochureCoin(self,num)self.brochure_coin=self.brochure_coin-num end
function getBrochurePoint(self)return self.strategy or 0 end
function addBrochurePoint(self,num)self.strategy=self.strategy+num end
function delBrochurePoint(self,num)self.strategy=self.strategy-num end
function addStarSoulCoin(self,value)self.star_soul=self.star_soul+value end
function delStarSoulCoin(self,value)self.star_soul=self.star_soul-value end
function getStarSoulCoin(self)return self.star_soul or 0 end
function getPost(self)return self.post end
function setPost(self,value)self.post=value end
function getGuildPoint(self)return self.guild_point or 0 end
function addGuildPoint(self,value)if not self.guild_point then self.guild_point=0 end self.guild_point=self.guild_point+value
end function delGuildPoint(self,value)if not self.guild_point then self.guild_point=0 end self.guild_point=self.guild_point-value
end function addHuntDeerCoin(self,value)self.huntdeer_coin=self.huntdeer_coin+value end
function delHuntDeerCoin(self,value)self.huntdeer_coin=self.huntdeer_coin-value end
function getHuntDeerCoin(self)return self.huntdeer_coin or 0 end
function addBingFuCoin(self,value)self.bingfu_coin=self.bingfu_coin+value end
function delBingFuCoin(self,value)self.bingfu_coin=self.bingfu_coin-value end
function getBingFuCoin(self)return self.bingfu_coin or 0 end
function getFirstCharge(self)if self.va_recharge then return self.va_recharge["first_recharge"]end end
function getFirstChargeById(self,id)if id and self.va_recharge and self.va_recharge["first_recharge"]then
return self.va_recharge["first_recharge"][tostring(id)]end end
function resetFirstRecharge(self)if self.va_recharge then self.va_recharge["first_recharge"]={}end end
function setHeadFrameId(self,headFrameId)self.avatar_id=headFrameId end
function getHeadFrameId(self)return self.avatar_id end
function addActHeadFrameId(self,headFrameId)if not self.va_avatar then self.va_avatar={}end for _,id in ipairs(self.va_avatar)do
if id==headFrameId then local headFrameInfo=self:_db().headFrameReader:getRowById(id)local name=headFrameInfo["avatar_box_name"]
local recycleItem=headFrameInfo["recycle_item"]local itemInfo=self:_rewardMgr():groupRewardInfoByTb(recycleItem)
if itemInfo then g.alertSuspend:showAlert(string.format(lang("translate_1167"),name,itemInfo))self:_rewardMgr():addRewardsByFixTb(recycleItem,false)
end return end end table.insert(self.va_avatar,headFrameId)end
function getRecommendCharge(self)if self.va_recharge then return self.va_recharge["recommend_recharge"]
end end function addHunshixilian_coin(self,num)self.hunshixilian_coin=self.hunshixilian_coin or 0 self.hunshixilian_coin=self.hunshixilian_coin+num
end function delHunshixilian_coin(self,num)self.hunshixilian_coin=self.hunshixilian_coin-num end
function getHunshixilian_coin(self)return self.hunshixilian_coin or 0 end
function addSecret_pass_score(self,num)self.secret_pass_score=self.secret_pass_score or 0 self.secret_pass_score=self.secret_pass_score+num
end function delSecret_pass_score(self,num)self.secret_pass_score=self.secret_pass_score or 0 self.secret_pass_score=self.secret_pass_score-num
end function getSecret_pass_score(self,num)return self.secret_pass_score or 0 end
function addActivity_8years_score(self,num)self.activity_8years_score=self.activity_8years_score or 0
self.activity_8years_score=self.activity_8years_score+num end
function delActivity_8years_score(self,num)self.activity_8years_score=self.activity_8years_score or 0
self.activity_8years_score=self.activity_8years_score-num end
function getActivity_8years_score(self)return self.activity_8years_score or 0 end
function addActivity_8years_exchange(self,num)self.activity_8years_exchange=self.activity_8years_exchange or 0
self.activity_8years_exchange=self.activity_8years_exchange+num end
function delActivity_8years_exchange(self,num)self.activity_8years_exchange=self.activity_8years_exchange or 0
self.activity_8years_exchange=self.activity_8years_exchange-num end
function getActivity_8years_exchange(self)return self.activity_8years_exchange or 0 end
function getRecommendChargeById(self,id)if id and self.va_recharge and self.va_recharge["recommend_recharge"]then
local recharge_double_begin_time=self.currentConfig["recharge_double_begin_time"]if recharge_double_begin_time then
local cur_time=g.timeManager:getServerTime()local cur_reset_time=0 local first_time=0 for _,time in ipairs(recharge_double_begin_time)do
local year=tonumber(string.sub(time,1,4))local mon=tonumber(string.sub(time,5,6))local day=tonumber(string.sub(time,7,8))
local hour=tonumber(string.sub(time,9,10))local min=tonumber(string.sub(time,11,12))local sec=tonumber(string.sub(time,13,14))
local reset_time=g.timeUtil:getTimeByDate({year=year,month=mon,day=day,hour=hour,min=min,sec=sec})if _==1 then
first_time=time end if cur_time>=reset_time then cur_reset_time=reset_time else break end end if cur_reset_time==0 then
cur_reset_time=first_time end local charge_data=self.va_recharge["recommend_recharge"]local value=self.va_recharge["recommend_recharge"][tostring(id)]
local db_reader=g.databaseManager.payReader:getRowById(id)local stall=db_reader["Stall"]for cur_id,state in pairs(charge_data)do
local cur_reader=g.databaseManager.payReader:getRowById(tonumber(cur_id))local cur_stall=cur_reader["Stall"]
if state and stall==cur_stall then if tonumber(value)and tonumber(value)>=cur_reset_time then return true
end value=state end end if tonumber(value)and tonumber(value)>0 then if cur_time<cur_reset_time then
return true else if tonumber(value)>=cur_reset_time then return true else return false end end else if cur_time>cur_reset_time then
return false else return value end end end end end
function getGoldRechargeNoMonthCard(self)return(tonumber(self.gold_recharge_accum_all)or 0)-(tonumber(self.gold_recharge_monthCard)or 0)
end function methodName(self)return g.netConst.CS_GET_USER end
function parseData(self,data)self:initConfig()if type(data)=="table"then for k,v in pairs(data)do if k~="hero_position_map"and k~="hero_partner_map"then
self[k]=v end end self:setLevel(self.level)self:setDestiny(self.destiny)end self.copper=tonumber(self.copper)
g.levelRewardManager:run()g.mainData.openSwitchData:addBindable()g.mainData.discoverData:addBindable()g.mainData.discoverData:updateEnergy()
self:regScUpdateUser()self:initExecutionTime()self:initEnergyTime()if not self._pushedFixedRefresh then self._pushedFixedRefresh=true;self:push2FixedTimeRefreshData()end
if type(self.server_open_time)=="string"and#self.server_open_time>=14 then g.openServerTime=string.sub(self.server_open_time,3,14)
end if(self.mergeServerTime)then g.mergeServerTime=self.mergeServerTime end self.dress_info=toarray(self.dress_info)
self.dress_expire=toarray(self.dress_expire)g.mainData.fashionData:init()self:setDressId(self.dress_id)
self:setAttrDressId(self.attr_dress_id)self:regDressAddDress()self:setUtid(self.utid)g.mainData.heroDressData:parseData(data["dress_hero_info"]or{})
self:refreshFishionTimer()end
function refreshFishionTimer(self)if self.fashionShowTimer then self.fashionShowTimer=g.timerManager:removeTimer(self.fashionShowTimer)
self.fashionShowTimer=nil end local callback=function()for k,time in pairs(self.dress_expire)do if g.timeManager:getServerTime()>time and self.dress_info[k]then
self.dress_info[k]=nil if self.attr_dress_id==k then self:setAttrDressId(self.default_fashion_id)self.FormationTipUtil:showFcTip()
end if self.dress_id==k then self:setDressId(self.default_fashion_id)sendNotification(g.noteConst.NOTE_FASHION_CHANGE,1)
self.FormationTipUtil:showFcTip()end end end end self.fashionShowTimer=g.timerManager:addTimer(1,callback)
end function fixedTimeRefreshData(self)Logger.showTrace("UserData.fixedTimeRefreshData")self.buy_copper_accum=0
end function regDressAddDress(self)self.dress_new={}self.dress_new_fashionBook=false local fun=function(ret)
if(self.dress_info[tonumber(ret[1])])then g.alertSuspend:showAlert(lang("translate_49"))else local record=g.databaseManager.fashionReader:getRowById(tonumber(ret[1]))
local fid=tonumber(ret[1])self.dress_info[fid]=1 self.dress_new=self.dress_new or{}self.dress_new[fid]=true local fp=package.loaded["game/modules/fashion/FashionProxy"]or package.loaded["game.modules.fashion.FashionProxy"]if type(fp)=="table"and fp.ins then local inst=fp:ins()if type(inst.dress_info)=="table"then inst.dress_info[fid]=1 end end sendNotification(g.noteConst.NOTE_FASHION_CHANGE)if record and record.is_infinite==0 then
self.dress_expire[tonumber(ret[1])]=g.timeManager:getServerTime()+record.time end g.mainData.heroFormationData.rpNode_arm:clearState()
g.mainData.fashionData:setCalculateFlag()self.dress_new_fashionBook=true g.mainData.fashionData:showAddAttr(tonumber(ret[1]))
AudioEngine.playEffectByID(428)end end g.network:ins():regPushCallback("re.dress.addDress",fun,true)end
function regScUpdateUser(self)local fun=function(ret)local tc=rawget(_G,"TMContext")if tc and tc.isActive and tc.isActive()then return tc.withMainGlobals(self.onUpdateUser,self,ret)end self:onUpdateUser(ret)end g.network:ins():regPushCallback(g.netConst.SC_USER_UPDATEUSER,fun,true)
end function onUpdateUser(self,ret)if ret~=nil then local newRecharge=ret["gold_recharge_accum_all"]local oldRecharge
if newRecharge then oldRecharge=self["gold_recharge_accum_all"]sendNotification(g.noteConst.USER_DATA_RECHARGE,{old=oldRecharge,add=newRecharge-oldRecharge})
end local prevLv=tonumber(self.level)or 1 local nextLv=nil
for k,v in pairs(ret)do if k=="fc"then elseif k=="level"then nextLv=tonumber(v)or prevLv;self.level=nextLv elseif k=="fight_force_max"then local curMax=tonumber(self.fight_force_max)or 0 local newMax=tonumber(v)or 0 if newMax>curMax then self.fight_force_max=newMax end elseif k=="va_avatar"then self.va_avatar=toarray(v)else self[k]=v end end
if nextLv and nextLv~=prevLv then self:setLevel(nextLv)local md=self:_mainData()local hd=md and md.herosData local major=hd and hd.getMajorHeroInfo and hd:getMajorHeroInfo()if major then major.level=self.level;if ret["exp"]or ret["exp_num"]then major.exp=tonumber(ret["exp"]or ret["exp_num"])or major.exp end;if major.heroAttrInfo and major.heroAttrInfo.setCalculateFlag then pcall(major.heroAttrInfo.setCalculateFlag,major.heroAttrInfo)end;if major.starInfo and major.starInfo.setCalculateFlag then pcall(major.starInfo.setCalculateFlag,major.starInfo)end;if major.updateRecommendFc then pcall(major.updateRecommendFc,major)end end;local hfd=md and md.heroFormationData;if hfd then if hfd.setCalculateFlag then pcall(hfd.setCalculateFlag,hfd)end;if hfd.updateState then pcall(hfd.updateState,hfd)end end;self:updateFc()end
end sendNotification(g.noteConst.USER_DATA_CHANGE)end
function initExecutionTime(self)self.e_timeId=-1 self.e_interval=nil local record=self:_db().currentConfigReader:getConfig()
self.stamia_recover_limit=record["stamia_recover_limit"]or{}self.stamia_recovertime=record["stamia_recovertime"]
self.e_curTime=g.timeManager:getServerTime()self.e_lastTime=tonumber(self.execution_time)or self.e_curTime
self.e_nextTime=nil local curNum=math.floor((self.e_curTime-self.e_lastTime)/self:recExecutionTime())if self:getExecution()<self:excuLimit()then
if(self:getExecution()+curNum)>self:excuLimit()then self.execution=self:excuLimit()else self:addExecution(curNum)
end end self.e_lastTime=self.e_lastTime+self:recExecutionTime()*curNum self.e_nextTime=self.e_lastTime+self:recExecutionTime()
self.e_interval=(math.floor(self.e_nextTime-self.e_curTime))self:startExecutionTime()end
function excuLimit(self)local limit=0 for k,v in ipairs(self.stamia_recover_limit)do limit=v[2]if v[1]>=self.level then
return limit end end return limit end
function recExecutionTime(self)return self.stamia_recovertime end
function startExecutionTime(self)self:stopExecutionTime()local onETime=function()self:executionRestoreHandler()end
self.e_timeId=g.timerManager:addTimer(self.e_interval,onETime)end
function stopExecutionTime(self)if self.e_timeId==-1 then return end self.e_timeId=g.timerManager:removeTimer(self.e_timeId)
self.e_timeId=-1 end function executionRestoreHandler(self)local curNum=math.floor((g.timeManager:getServerTime()-self.e_lastTime)/self:recExecutionTime())
if self:getExecution()<self:excuLimit()then local curExec=self:getExecution()+curNum if curExec>self:excuLimit()then
self.execution=self:excuLimit()else self.execution=curExec end end self.e_lastTime=self.e_lastTime+curNum*self:recExecutionTime()
if self.e_interval~=self:recExecutionTime()then self.e_interval=self:recExecutionTime()self:startExecutionTime()
end end function initEnergyTime(self)local record=self:_db().currentConfigReader:getConfig()self.energy_limit=record["energy_recover_limit"]
self.energy_recovertime=record["energy_recovertime"]self.energy_timeId=-1 self.energy_interval=nil self.energy_lastTime=self.energy_time
self.energy_curTime=g.timeManager:getServerTime()self.energy_nextTime=nil local curNum=math.floor((self.energy_curTime-self.energy_lastTime)/self.energy_recovertime)
if self.energy<self:energyLimit()then if(self.energy+curNum)>self:energyLimit()then self.energy=self:energyLimit()
else self.energy=self.energy+curNum end end self.energy_lastTime=self.energy_lastTime+self.energy_recovertime*curNum
self.energy_nextTime=self.energy_lastTime+self.energy_recovertime self.energy_interval=(math.floor(self.energy_nextTime-self.energy_curTime))
self:startEnergyTime()end function energyLimit(self)local limit=0 for k,v in ipairs(self.energy_limit)do
limit=v[2]if v[1]>=self.level then return limit end end return limit end
function startEnergyTime(self)self:stopEnergyTime()local onETime=function()self:energyRestoreHandler()end
self.energy_timeId=g.timerManager:addTimer(self.energy_interval,onETime)end
function stopEnergyTime(self)if self.energy_timeId==-1 then return end self.energy_timeId=g.timerManager:removeTimer(self.energy_timeId)
end function energyRestoreHandler(self)local curNum=math.floor((g.timeManager:getServerTime()-self.energy_lastTime)/self.energy_recovertime)
if self.energy<self:energyLimit()then local curEnergy=self.energy+curNum if curEnergy>self:excuLimit()then
self.energy=self:energyLimit()else self.energy=curEnergy end end self.energy_lastTime=self.energy_lastTime+curNum*self.energy_recovertime
if self.energy_interval~=self.energy_recovertime then self.energy_interval=self.energy_recovertime self:startEnergyTime()
end end function getAllExecutionFullTime(self)local execution=self.execution local excuLimit=self:excuLimit()
local isPowerFull=excuLimit<=execution if isPowerFull then return 0 end self.nextPowerNum=self:getNextPowerNum()
return g.timeManager:getServerTime()+(excuLimit-(execution+1))*self:recExecutionTime()+self.nextPowerNum
end function getAllEnergyFullTime(self)local energy=self.energy local energyLimit=self:energyLimit()local isEnergyFull=energyLimit<=energy
if isEnergyFull then return 0 end self.nextEnergyNum=self:getNextEnergyNum()return g.timeManager:getServerTime()+(energyLimit-(energy+1))*self.energy_recovertime+self.nextEnergyNum
end function getNextPowerNum(self)local lastTime=self:_mainData().userdata.e_lastTime local nextTime=lastTime+self:recExecutionTime()
local curTime=g.timeManager:getServerTime()local interval=(math.floor(nextTime-curTime))return interval
end function getNextEnergyNum(self)local lastTime=self:_mainData().userdata.energy_lastTime local nextTime=lastTime+self.energy_recovertime
local curTime=g.timeManager:getServerTime()local interval=(math.floor(nextTime-curTime))return interval
end function getPriceNumByType(self,type)if type then if g.priceTypeConst.COPPER==type then return self:getCopper()
end if g.priceTypeConst.FAME==type then return self:getFame()end if g.priceTypeConst.PET_COIN==type then
return self:getPetCoin()end if g.priceTypeConst.TEAM_COIN==type then return self:getWroldTeamCoin()end if g.priceTypeConst.GOLD==type then
return self:getGoldRecharge()end if g.priceTypeConst.GOLD_BIND==type then return self:getGoldBind()end if g.priceTypeConst.GODANIMAL_COIN==type then
return self:getGodAnimalCoin()end end return 0 end
function checkIsFirstLogin(self)return not g.timeUtil:checkTimeIsToday(self.last_login_time)end
function checkIsTodayFirstLogin(self)local initSignInStamp=g.mainData.configData:getConfig("initSignInStamp")
if not g.timeUtil:checkTimeIsToday(initSignInStamp)then g.mainData.configData:setConfig("initSignInStamp",g.timeManager:getServerTime())
return true end return false end
function spendVoucherCoin(self,data)local callBackFun=function(ret,args)if ret=="ok"then self:delVoucherCoin(data[3]*10)
g.alertSuspend:showAlert(lang("qw_33"))else g.alertSuspend:showAlert(lang("translate_3595"))end end g.network:sendMsg((self._isTM and"tmUser.forwardPurchaseByVoucherCoin"or"user.forwardPurchaseByVoucherCoin"),callBackFun,data)
end function rechargeByVoucherCoin(self,data)local callBackFun=function(ret,args)if ret=="ok"then self:delVoucherCoin(data[2])
g.alertSuspend:showAlert(lang("qw_33"))else g.alertSuspend:showAlert(lang("translate_3595"))end end g.network:sendMsg((self._isTM and"tmUser.rechargeByVoucherCoin"or"user.rechargeByVoucherCoin"),callBackFun,data)
end function goldBagByVoucherCoin(self,data)local callBackFun=function(ret,args)if ret=="ok"then self:delVoucherCoin(data[3])
g.alertSuspend:showAlert(lang("qw_33"))else g.alertSuspend:showAlert(lang("translate_3595"))end end g.network:sendMsg((self._isTM and"tmUser.goldBagByVoucherCoin"or"user.goldBagByVoucherCoin"),callBackFun,data)
end function spendTimeMachineVoucherCoin(self,data)local callBackFun=function(ret,args)if ret=="ok"then
self:delTimeMachineVoucherCoin(data[3]*10)g.alertSuspend:showAlert(lang("qw_33"))else g.alertSuspend:showAlert(lang("translate_3595"))
end end g.network:sendMsg("user.forwardPurchaseByTimeMachineVoucherCoin",callBackFun,data)end
function rechargeByTimeMachineVoucherCoin(self,data)local callBackFun=function(ret,args)if ret=="ok"then
self:delTimeMachineVoucherCoin(data[2])g.alertSuspend:showAlert(lang("qw_33"))else g.alertSuspend:showAlert(lang("translate_3595"))
end end g.network:sendMsg("user.rechargeByTimeMachineVoucherCoin",callBackFun,data)end
function goldBagByTimeMachineVoucherCoin(self,data)local callBackFun=function(ret,args)if ret=="ok"then
self:delTimeMachineVoucherCoin(data[3])g.alertSuspend:showAlert(lang("qw_33"))else g.alertSuspend:showAlert(lang("translate_3595"))
end end g.network:sendMsg("user.goldBagByTimeMachineVoucherCoin",callBackFun,data)end
