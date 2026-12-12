module(...,seeall("game.gamedata.UserData"),package.seeall)_isTM=true tm_treasure_shop_coin=nil
function initConfig(self)self.levelMax=g.databaseManager_TM.currentConfigReader:currentVersionlvLimit()
local config=g.databaseManager_TM.currentConfigReader:getConfig()self.currentConfig=config self.hero_partner_map={}
self.hero_position_map={}self.hero_partner_num=0 self.hero_position_num=0 self.hero_partner_num_max=#config["union_open_lv"]
self.union_open_num=config["union_open_num"]or 10 for _,v in ipairs(config["union_open_lv"])do self.hero_partner_map[v[2]]=v[1]
end for _,v in ipairs(config["battle_number_limit"])do self.hero_position_map[v[2]]=v[1]end self.hero_spirit_map={}
if(config["spirit_open_lv"])then for _,v in ipairs(config["spirit_open_lv"])do self.hero_spirit_map[v[2]]=v[1]
end end self.hero_yanWu_map={}if(config["yanwu_open_lv"])then for _,v in ipairs(config["yanwu_open_lv"])do
self.hero_yanWu_map[v[2]]=v[1]end end self.slot2Spirit={}for index,type_list in ipairs(g.databaseManager_TM.currentConfigReader:getConfig()["spirit_equip"])do
self.slot2Spirit[index]={}for _,type in ipairs(type_list)do if(type>0)then self.slot2Spirit[index][type]=true
end end end self.hero_partner_gold={}if(config["union_open_gold"])then for _,v in ipairs(config["union_open_gold"])do
self.hero_partner_gold[v[2]]=v[1]end end self.default_fashion_map={}for _,v in ipairs(config["default_fashion_map"])do
self.default_fashion_map[v[1]]=v[2]end self.default_fashion_ids={}for _,id in ipairs(config["default_fashion_ids"])do
self.default_fashion_ids[id]=true end self.hero_wash_open=config["hero_wash_open"]end
function _setLevelLimit(self)local config=g.databaseManager.levelLimitReader:getConfig()self.hero_levelMax=self:getLevelLimit(config["hero_lv_factor"])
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
self.counsellor_arm_starMax=config["equip_star_lv"]end
function delTimeMachineTreasureCoin(self,num)self.tm_treasure_shop_coin=self.tm_treasure_shop_coin or 0
self.tm_treasure_shop_coin=self.tm_treasure_shop_coin-num end
function getRecommendChargeById(self,id)if id and self.va_recharge and self.va_recharge["recommend_recharge"]then
local value=self.va_recharge["recommend_recharge"][tostring(id)]local recharge_double_begin_time=self.currentConfig["recharge_double_begin_time"]
if recharge_double_begin_time then local cur_time=g.timeManager:getServerTime()local cur_reset_time=0
local first_time=0 for _,time in ipairs(recharge_double_begin_time)do local year=tonumber(string.sub(time,1,4))
local mon=tonumber(string.sub(time,5,6))local day=tonumber(string.sub(time,7,8))local hour=tonumber(string.sub(time,9,10))
local min=tonumber(string.sub(time,11,12))local sec=tonumber(string.sub(time,13,14))local reset_time=g.timeUtil:getTimeByDate({year=year,month=mon,day=day,hour=hour,min=min,sec=sec})
if _==1 then first_time=time end if cur_time>=reset_time then cur_reset_time=reset_time else break end
end if cur_reset_time==0 then cur_reset_time=first_time end if value and tonumber(value)and tonumber(value)>0 then
if cur_time<cur_reset_time then return true else if tonumber(value)>=cur_reset_time then return true else
return false end end else if cur_time>cur_reset_time then return false else return value end end else
return value end end end function methodName(self)return g.netConst_TM.CS_USER_ENTER end
function parseData(self,data)local _tmc=require("core.TMContext")local _md=_tmc.getMain("mainData")local _mu=_md and _md.userdata or nil self.pid=(_mu and _mu.pid)or g.pid or""self.server_id=(_mu and _mu.server_id)or g.serverId or""
self:initConfig()if data~=nil then for k,v in pairs(data)do self[k]=v end self:setLevel(self.level)self:setDestiny(self.destiny)
end self.copper=tonumber(self.copper)g.mainData_TM.openSwitchData:addBindable()self:regScUpdateUser()self:initExecutionTime()
self:initEnergyTime()if not self._pushedFixedRefresh then self._pushedFixedRefresh=true;self:push2FixedTimeRefreshData()end self.dress_info=toarray(self.dress_info)g.mainData_TM.fashionData:init()self:setDressId(self.dress_id)
self:setAttrDressId(self.attr_dress_id)self:regDressAddDress()self:setUtid(self.utid)g.mainData_TM.heroDressData:parseData(data["dress_hero_info"]or{})
end function regDressAddDress(self)self.dress_new={}self.dress_new_fashionBook=false local fun=function(ret)
if(self.dress_info[tonumber(ret[1])])then g.alertSuspend:showAlert(lang("translate_49"))else local fid=tonumber(ret[1])self.dress_info[fid]=1 self.dress_new=self.dress_new or{}self.dress_new[fid]=true local fp=package.loaded["game/game_TM/modules_TM/fashion/FashionProxy"]or package.loaded["game.game_TM.modules_TM.fashion.FashionProxy"]if type(fp)=="table"and fp.ins then local inst=fp:ins()if type(inst.dress_info)=="table"then inst.dress_info[fid]=1 end end g.mainData_TM.heroFormationData.rpNode_arm:clearState()g.mainData_TM.fashionData:setCalculateFlag()if g.mainData_TM.fashionData.showAddAttr then g.mainData_TM.fashionData:showAddAttr(fid)end sendNotification(g.noteConst_TM.NOTE_FASHION_CHANGE)self.dress_new_fashionBook=true AudioEngine.playEffectByID(428)end end (g.network_TM or g.network):ins():regPushCallback("re.tmDress.addDress",fun,true)
end function regScUpdateUser(self)local fun=function(ret)self:onUpdateUser(ret)end local cbKey=(g.netConst_TM and g.netConst_TM.SC_USER_UPDATEUSER)or"tmUser.updateUser"if cbKey=="user.updateUser"then cbKey="tmUser.updateUser"end if g.network:ins().mContext[cbKey]then
g.network:ins():removePushCallback(cbKey)end g.network:ins():regPushCallback(cbKey,fun,true)
end function onUpdateUser(self,ret)if ret~=nil then local newRecharge=ret["gold_recharge_accum_all"]local oldRecharge
if newRecharge then oldRecharge=tonumber(self["gold_recharge_accum_all"])or 0 sendNotification(g.noteConst_TM.USER_DATA_RECHARGE,{old=oldRecharge,add=(tonumber(newRecharge)or 0)-oldRecharge})
end local prevLv=tonumber(self.level)or 1 local nextLv=nil
for k,v in pairs(ret)do if k=="fc"then elseif k=="level"then nextLv=tonumber(v)or prevLv;self.level=nextLv elseif k=="fight_force_max"then local curMax=tonumber(self.fight_force_max)or 0 local newMax=tonumber(v)or 0 if newMax>curMax then self.fight_force_max=newMax end elseif k=="va_avatar"then self.va_avatar=toarray(v)else self[k]=v end end
if nextLv and nextLv~=prevLv then self:setLevel(nextLv)local md=g.mainData_TM local hd=md and md.herosData local major=hd and hd.getMajorHeroInfo and hd:getMajorHeroInfo()if major then major.level=self.level;if ret["exp"]or ret["exp_num"]then major.exp=tonumber(ret["exp"]or ret["exp_num"])or major.exp end;if major.heroAttrInfo and major.heroAttrInfo.setCalculateFlag then pcall(major.heroAttrInfo.setCalculateFlag,major.heroAttrInfo)end;if major.starInfo and major.starInfo.setCalculateFlag then pcall(major.starInfo.setCalculateFlag,major.starInfo)end;if major.updateRecommendFc then pcall(major.updateRecommendFc,major)end end;local hfd=md and md.heroFormationData;if hfd then if hfd.setCalculateFlag then pcall(hfd.setCalculateFlag,hfd)end;if hfd.updateState then pcall(hfd.updateState,hfd)end end;if self.updateFc then pcall(self.updateFc,self)end end
if ret["energy_time"]then self:initEnergyTime()end if ret["execution_time"]then self:initExecutionTime()end end sendNotification(g.noteConst_TM.USER_DATA_CHANGE)
end
