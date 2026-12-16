local _P=require("packs.init")local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SC=_P.sc local _RT=
_P.rt local _RC=_P.rc _R("game/game_TM/modules_TM/hero/HeroProxy",function()return function(...)module(...,seeall(
"core.BaseProxy"),package.seeall)HeroConst=require("game.consts.HeroConst")ItemFactory=require(
"game.game_TM.struct_TM.item.ItemFactory"):ins()FormationTipUtil=require(
"game.game_TM.modules_TM.heroFormation.FormationTipUtil")function ins(self)_ins=_ins or self:new()return _ins end function
ctor(self)super.ctor(self)self:initConfig()self.heroAttrUI_effect_count=0 end function initConfig(self)self.expItemList=g.
databaseManager:ins().currentConfigReader:getExpItem()local record=g.databaseManager_TM.currentConfigReader:getConfig()self.
upgrade_limit={}self.upgrade_limit[5]=record["upgrade_limit1"]self.upgrade_limit[6]=record["upgrade_limit2"]self.
upgrade_limit[7]=record["upgrade_limit3"]self.upgrade_limit[8]=record["upgrade_limit4"]self.upgrade_limit[9]=record[
"upgrade_limit4"]self.upgrade_open_lv=record["upgrade_open_lv"]self.hero_wash_open=record["hero_wash_open"]self.
heroWashConfig=g.databaseManager.heroWashConfigReader:getRowById(1)end function essentialData(self)return{g.mainData.
achievementData,g.mainData.copyData,g.mainData.dotaData,g.mainData.godArmCopyData}end function isHeroCanLevelUp(self,heroInfo
)if(heroInfo["level"]>=heroInfo:levelLimit())then return false,"level_limit"end local exp_have=0 for i=1,4 do local id=self.
expItemList[i]local num=g.mainData_TM.bagData:getNumByTempId(id)local record=ItemFactory:getRecord(id)if record and record["hero_provide_exp"]then exp_have=exp_have+
record["hero_provide_exp"]*num end end if(exp_have<=0)then return false,"item_limit"end return true end function
isHeroCanProgress(self,heroInfo,isShowAlert)if(heroInfo:isProgressMax())then if(isShowAlert)then g.alertSuspend:showAlert(
lang("hero_progress_alert_1"))end return false end local progress_record=g.databaseManager_TM.heroProgressReader:getRowById(
heroInfo:getProgressId())if(heroInfo["level"]<progress_record["require_hero_lv"])then if(isShowAlert)then g.alertSuspend:
showAlert(lang("hero_progress_alert_2"))end return false end if(progress_record["require_red_upgrade_level"])then if heroInfo
["quality"]<6 or(heroInfo["upgrade_level"]<progress_record["require_red_upgrade_level"])then if(isShowAlert)then g.
alertSuspend:showAlert(string.format(lang("translate_1424"),progress_record["require_red_upgrade_level"]))end return false
end end if(progress_record["require_gold_rank"])then if heroInfo["gold_rank"]<progress_record["require_gold_rank"]then if(
isShowAlert)then g.alertSuspend:showAlert(string.format(lang("translate_2182"),progress_record["require_gold_rank"]))end
return false end end if(progress_record["require_awake_rank"])then if heroInfo["awake_rank"]<progress_record[
"require_awake_rank"]then if(isShowAlert)then g.alertSuspend:showAlert(string.format(lang("translate_2183"),progress_record[
"require_awake_rank"]))end return false end end local item_id,item_num=progress_record["progress_item_cost"][1][1],
progress_record["progress_item_cost"][1][2]local hero_cost=progress_record["progress_hero_cost"][1]local copper=
progress_record["progress_copper_cost"]if(item_num>g.mainData_TM.bagData:getNumByTempId(item_id))then if(isShowAlert)then g.
moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=item_id})end return false end if(hero_cost and(
hero_cost[2]>g.mainData_TM.herosData:getProgressHeroNum(hero_cost[1])))then if(isShowAlert)then g.moduleManager.open(g.
panelNameConst_TM.bagGuidePanel,{type="hero",data=hero_cost[1],fixNum=-1})end return false end if progress_record[
"progress_new_item_id"]and#progress_record["progress_new_item_id"]>0 then local item_id,item_num=progress_record[
"progress_new_item_id"][1][1],progress_record["progress_new_item_id"][1][2]if(item_num>g.mainData_TM.bagData:getNumByTempId(
item_id))then if(isShowAlert)then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=item_id})end
return false end end if(heroInfo.isProtagonist and progress_record["progress_item_cost"][2])then local item_id,item_num=
progress_record["progress_item_cost"][2][1],progress_record["progress_item_cost"][2][2]if(item_num>g.mainData_TM.bagData:
getNumByTempId(item_id))then if(isShowAlert)then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=
item_id})end return false end end if(g.spendManager_TM:checkIsEnoughByFixTb({{g.priceTypeConst.COPPER,copper}},isShowAlert)==
false)then return false end return true end function sendHeroLevelUpRequest(self,heroInfo,num)g.network:sendMsg(g.netConst_TM
.CS_HERO_LEVELUP,function(ret,args)self:onHeroLevelUpResponse(ret,args,heroInfo)end,{heroInfo["hid"],num})end function
onHeroLevelUpResponse(self,ret,args,heroInfo)g.guideManager:register(self)local oldLv,newlv,exp,itemCost=ret["oldLv"],ret[
"newlv"],ret["exp"],ret["itemCost"]heroInfo:updateLevel(newlv,exp)local level_up=newlv-oldLv sendNotification(g.noteConst_TM.
HERO_LV_UP_OK,{["level_up"]=level_up,["itemCost"]=itemCost})if g.mainData and g.mainData.jointSkillData then g.mainData.
jointSkillData:updateJointSkillState()end end function sendEvolveRequest(self,heroInfo,new_htid,cost,callback,callback_effect
)g.network:sendMsg(g.netConst_TM.CS_EVOLVE_DOEVOLVE,function(ret,args)self:onEvolveResponse(ret,args,heroInfo,new_htid,cost,
callback,callback_effect)end,{heroInfo["hid"]})end function onEvolveResponse(self,ret,args,heroInfo,new_htid,cost,callback,
callback_effect)g.guideManager:register(self)if callback_effect then pcall(callback_effect)end heroInfo:setEvolveLevel(ret["newEvolvelv"],new_htid)g.
mainData_TM.herosData:delHeroInfo(ret["delHeroHids"])g.mainData_TM.userdata:delCopper(tonumber(cost)or 0)if callback then callback()end sendNotification(g.
noteConst_TM.HERO_PROGRESS_OK)end function sendEvolveRequestQuick(self,heroInfo,new_htid,cost,callback,callback_effect)g.
network:sendMsg(g.netConst_TM.CS_EVOLVE_DOEVOLVE_QUICK,function(ret,args)self:onEvolveResponseQuick(ret,args,heroInfo,
new_htid,cost,callback,callback_effect)end,{heroInfo["hid"]})end function onEvolveResponseQuick(self,ret,args,heroInfo,
new_htid,cost,callback,callback_effect)if callback_effect then pcall(callback_effect,ret["newEvolvelv"])end heroInfo:setEvolveLevel(ret["newEvolvelv"],new_htid
)g.mainData_TM.herosData:delHeroInfo(ret["delHeroHids"])g.mainData_TM.userdata:delCopper(tonumber(cost)or 0)if callback then callback()end sendNotification(g.
noteConst_TM.HERO_PROGRESS_OK)end function getStarIdByHeroAndPos(self,hero_info,pos)local destiny_ids=hero_info["record"][
"hero_destiny_ids"]local hero_destiny_data=g.databaseManager.heroDestintyReader:getHeroDestinyDataByIds(destiny_ids)for k,v
in ipairs(hero_destiny_data)do local star_id=v["id"]if k==pos then return star_id end end end function getStarUpCost(self,
star_id,level)if star_id and level then g.util.dump({star_id,level})local cost_id=g.databaseManager.heroDestintyReader:
getHeroDestinyUpCostId(star_id)local cost=g.databaseManager.levelUpCostReader:getDataByIdAndLevel(cost_id,level)return cost
end end function isHeroCanUpStar(self,heroInfo,isShowAlert)local destiny_ids=heroInfo["record"]["hero_destiny_ids"]local
hero_destiny_data=g.databaseManager.heroDestintyReader:getHeroDestinyDataByIds(destiny_ids)local hero_star_pos=heroInfo[
"hero_star_pos"]or 0 local hero_star_level=heroInfo["hero_star_level"]or 0 local cur_level=0 local cur_pos=hero_star_pos+1
local cur_star_id=0 if cur_pos>g.heroConst.HERO_STAR_MAX then cur_pos=1 cur_level=hero_star_level else cur_level=math.max(
hero_star_level-1,0)end for k,v in ipairs(hero_destiny_data)do local star_id=v["id"]if cur_pos==k then cur_star_id=star_id
break end end return self:checkHeroCanUpStar(heroInfo,cur_star_id,cur_level,isShowAlert)end function checkHeroCanUpStar(self,
heroInfo,star_id,star_level,isShowAlert,is_auto)if heroInfo and star_id and star_level then local hero_star_pos=heroInfo[
"hero_star_pos"]or 0 local hero_star_level=heroInfo["hero_star_level"]or 0 local cur_pos=g.databaseManager.heroDestintyReader
:getHeroDestinyPosById(star_id)if cur_pos-hero_star_pos~=1 and cur_pos~=1 then if isShowAlert then g.alertSuspend:showAlert(
lang("hero_star_nostrength_tips"))end return end local config=g.databaseManager.levelLimitReader:getConfig()local limit_level
=g.mainData_TM.userdata.hero_destiny_levelMax local config=g.databaseManager.levelLimitReader:getConfig()if limit_level>=
config["hero_destiny_lv_factor"][3]then limit_level=heroInfo.record.hero_destiny_lv_limit or g.mainData_TM.userdata.
hero_destiny_levelMax end if star_level>=limit_level then if isShowAlert then g.alertSuspend:showAlert(lang(
"hero_star_max_level"))end return end local cost_items=self:getStarUpCost(star_id,star_level)local temp_id=tonumber(
cost_items[1][2])local num=tonumber(cost_items[1][3])local have_num=g.mainData_TM.bagData:getNumByTempId(temp_id)if num>
have_num then if isShowAlert then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=temp_id})end
return end if is_auto then local config=g.databaseManager_TM.currentConfigReader:getConfig()local star_ten_limit=config[
"star_ten_limit"]local vip_limit=config["star_ten_vip_limit"]if g.mainData_TM.userdata.level<star_ten_limit and g.mainData_TM
.userdata.vip<vip_limit then g.alertSuspend:showAlert(string.format(lang("translate_971"),star_ten_limit,vip_limit))return
end end return true end end function sendStarLevelUpRequest(self,heroInfo,star_id,star_level,callback)if not self:
checkHeroCanUpStar(heroInfo,star_id,star_level,true)then return end g.network:sendMsg(g.netConst_TM.CS_HERO_STAR_LEVELUP,
function(ret,args)self:onStarLevelUpResponse(ret,args,heroInfo,star_id,callback)end,{heroInfo["hid"]})end function
onStarLevelUpResponse(self,ret,args,heroInfo,star_id,callback)local hero_star_level=heroInfo["hero_star_level"]or 0 local
hero_star_pos=heroInfo["hero_star_pos"]or 0 if ret==true then local cur_pos=g.databaseManager.heroDestintyReader:
getHeroDestinyPosById(star_id)if g.heroConst.HERO_STAR_MAX==hero_star_pos and 1==cur_pos then hero_star_level=hero_star_level
+1 end heroInfo:setStarLevel(cur_pos,hero_star_level)if callback then local back_data={}back_data["add_ji"]=1 callback(
back_data)end else local cur_level=heroInfo["star_level"]AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_STAR_FAILED)g.
alertSuspend:showAlert(lang("hero_star_light_fail"))local cost=self:getStarUpCost(star_id,cur_level)heroInfo:
addStarFailReward(cost)end end function sendAutoStarLevelUpRequest(self,heroInfo,star_id,star_level,callback)if not self:
checkHeroCanUpStar(heroInfo,star_id,star_level,true,true)then return end g.network:sendMsg(g.netConst_TM.
CS_HERO_STAR_AUTO_LEVELUP,function(ret,args)self:onAutoStarLevelUpResponse(ret,args,heroInfo,star_id,callback)end,{heroInfo[
"hid"],10})end function onAutoStarLevelUpResponse(self,ret,args,heroInfo,star_id,callback)if ret then local lst_level=
heroInfo["hero_star_level"]or 0 local lst_pos=heroInfo["hero_star_pos"]or 0 local cur_pos=ret["curPos"]local cur_level=ret[
"curLevel"]local fail_num=0 heroInfo:setStarLevel(cur_pos,cur_level)local add_ji=0 if cur_level>lst_level then add_ji=(
cur_level*g.heroConst.HERO_STAR_MAX+cur_pos)-(lst_level*g.heroConst.HERO_STAR_MAX+lst_pos)else add_ji=cur_pos-lst_pos end
local fail_pos=ret["failPos"]or{}for k,tab in pairs(fail_pos)do local pos=tab[1]local level=tab[2]local star_id=self:
getStarIdByHeroAndPos(heroInfo,pos)local cost=self:getStarUpCost(star_id,level-1)heroInfo:addStarFailReward(cost)fail_num=
fail_num+1 end if add_ji<=0 then AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_STAR_FAILED)g.alertSuspend:showAlert(
lang("hero_star_light_fail"))else if callback then local back_data={}back_data["add_ji"]=add_ji back_data["fail_times"]=
fail_num callback(back_data)end end else AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_STAR_FAILED)g.alertSuspend:
showAlert(lang("hero_star_light_fail"))end end function sendStarlevelUpToMaxRequest(self,heroInfo,star_id,star_level,callback
,callback_waiting,callback_hide_waiting)local config=g.databaseManager_TM.currentConfigReader:getConfig()local star_ten_limit
=config["heroDetail_star_level"]local vip_limit=config["heroDetail_star_viplevel"]if g.mainData_TM.userdata.level<
star_ten_limit and g.mainData_TM.userdata.vip<vip_limit then g.alertSuspend:showAlert(string.format(lang("translate_256"),
star_ten_limit,vip_limit))return end if not self:checkHeroCanUpStar(heroInfo,star_id,star_level,true)then return end if(
callback_waiting)then callback_waiting()end g.network:sendMsg("tmHerostar.levelUpToMax",function(ret,args)self:
onStarlevelUpToMaxRequest(ret,args,heroInfo,star_id,callback,callback_hide_waiting)end,{heroInfo["hid"]})end function
onStarlevelUpToMaxRequest(self,ret,args,heroInfo,star_id,callback,callback_hide_waiting)if(callback_hide_waiting)then
callback_hide_waiting()end self:onAutoStarLevelUpResponse(ret,args,heroInfo,star_id,callback)end function
sendGetHeroEvaluate(self,htid,callback)g.network:sendMsg("tmEvaluate.getHeroEvaluate",function(ret,args)self:
onGetHeroEvaluate(ret,args,callback)end,{htid})end function onGetHeroEvaluate(self,ret,args,callback)if(callback)then
callback(ret)end end function sendDoEvaluate(self,htid,msg,callback)g.network:sendMsg("tmEvaluate.doEvaluate",function(ret,
args)self:onDoEvaluate(ret,args,callback,msg)end,{htid,msg})end function onDoEvaluate(self,ret,args,callback,msg)local eid=
ret local va_message={["message"]=msg,["sender_uid"]=g.mainData_TM.userdata.uid,["sender_uname"]=g.mainData_TM.userdata.uname
,["sender_utid"]=g.mainData_TM.userdata.utid}local info={["eid"]=eid,["praise"]=0,["negative"]=0,["va_message"]=va_message}if
(callback)then callback(info)end end function sendEvaluatePraise(self,eid,callback)g.network:sendMsg("tmEvaluate.praise",
function(ret,args)self:onEvaluatePraise(ret,args,callback)end,{eid})end function onEvaluatePraise(self,ret,args,callback)if(
ret=="ok")then if(callback)then callback()end end end function sendEvaluateNegative(self,eid,callback)g.network:sendMsg(
"tmEvaluate.negative",function(ret,args)self:onEvaluateNegative(ret,args,callback)end,{eid})end function onEvaluateNegative(
self,ret,args,callback)if(ret=="ok")then if(callback)then callback()end end end function isHeroCanUpgrade(self,heroInfo,
isShowAlert)if(self:checkHeroUpgradeLevelLimit(heroInfo,isShowAlert)==false)then return false end local level_max=#heroInfo[
"record"]["hero_upgrade_ids"]local level=heroInfo["upgrade_level"]local index=level+1 local id=heroInfo["record"][
"hero_upgrade_ids"][index]if(level>=level_max)then return false end local record=g.databaseManager_TM.heroUpgradeReader:
getRowById(id)for _,item_cost in ipairs(record["upgrade_item_cost"])do local item_id,item_num=item_cost[1],item_cost[2]if(
item_num>g.mainData_TM.bagData:getNumByTempId(item_id))then if(isShowAlert)then g.moduleManager.open(g.panelNameConst_TM.
bagGuidePanel,{type="item",data=item_id})end return false end end for _,item_cost in ipairs(record["upgrade_new_item_id"])do
local item_id,item_num=item_cost[1],item_cost[2]if(item_num>g.mainData_TM.bagData:getNumByTempId(item_id))then if(isShowAlert
)then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=item_id})end return false end end if(#record[
"upgrade_hero_cost"]>0)then local hero_id,hero_num=record["upgrade_hero_cost"][1][1],record["upgrade_hero_cost"][1][2]if(
hero_num>g.mainData_TM.herosData:getProgressHeroNum(hero_id))then if(isShowAlert)then g.moduleManager.open(g.
panelNameConst_TM.bagGuidePanel,{type="hero",data=hero_id})end return false end end return true end function sendHeroUpgrade(
self,heroInfo,callback)g.network:sendMsg("tmHero.upgrade",function(ret,args)self:onHeroUpgrade(ret,args,heroInfo,callback)end
,{heroInfo["hid"]})end function onHeroUpgrade(self,ret,args,heroInfo,callback)local level_max=#heroInfo["record"][
"hero_upgrade_ids"]local level=heroInfo["upgrade_level"]local index=level+1 local id=heroInfo["record"]["hero_upgrade_ids"][
index]local record=g.databaseManager_TM.heroUpgradeReader:getRowById(id)heroInfo:setUpgradeLevel(level+1)local
upgrade_new_hero_id=nil if(level+1>=level_max)then upgrade_new_hero_id=heroInfo["record"]["upgrade_new_hero_id"]end if(
upgrade_new_hero_id)then heroInfo:upgradeChangeHtid(upgrade_new_hero_id)end g.mainData_TM.herosData:delHeroInfo(ret[
"delHeroHids"])if(callback)then callback(upgrade_new_hero_id)end sendNotification(g.noteConst_TM.HERO_UPGRADE_OK)end function
isCanEnterHeroUpgrade(self,heroInfo,isShowAlert)if(heroInfo==nil)then return false end if(heroInfo.isProtagonist)then end if(
g.mainData_TM.userdata.level<self.upgrade_open_lv)then if(isShowAlert)then g.alertSuspend:showAlert(string.format(lang(
"translate_876"),self.upgrade_open_lv))end return false end return true end function checkHeroUpgradeLevelLimit(self,heroInfo
,isShowAlert)local map=self.upgrade_limit local quality=heroInfo["quality"]if(map and map[quality])then if(g.mainData_TM.
userdata.level<self.upgrade_open_lv)then if(isShowAlert)then g.alertSuspend:showAlert(string.format(lang("translate_876"),
self.upgrade_open_lv))end return false end local level_limit_index=(heroInfo["upgrade_level"]+1)local level_limit=map[quality
][level_limit_index]if(level_limit)then if(heroInfo["level"]<level_limit[1])then if(isShowAlert)then g.alertSuspend:
showAlert(string.format(lang("translate_877"),level_limit[1]))end return false end if(heroInfo["evolve_level"]<level_limit[2]
)then if(isShowAlert)then g.alertSuspend:showAlert(string.format(lang("translate_878"),level_limit[2]))end return false end
end return true end return false end function checkOpenWash(self,heroInfo)return heroInfo["upgrade_level"]>=self.
hero_wash_open[1]and heroInfo:getQuality()>=6 end function checkWashCost(self,index,cost_type,isShowAlert)local wash_use=nil
local use_item=nil if cost_type==1 then if(index==1)then wash_use=self.heroWashConfig["wash_use"][1]use_item=self.
heroWashConfig["use_item"][1]else wash_use=self.heroWashConfig["wash_use2"][1]use_item=self.heroWashConfig["use_item"..index]
[1]end else if index==1 then wash_use=self.heroWashConfig["use_gold"][1]else wash_use=self.heroWashConfig["use_gold"..index][
1]end end if cost_type==1 then if(g.mainData_TM.bagData:getNumByTempId(use_item[2])>=use_item[3])then return true,"use_item"
else if(index>2 or g.spendManager_TM:checkIsEnoughByInfo(wash_use[1],wash_use[3],isShowAlert)==false)then if index>2 and
isShowAlert then g.alertSuspend:showAlert(lang("arm_advance_less_items"))end return false else return true,"use_res"end end
else if index>2 then local time=g.mainData.heroWashData:getHeroWashWashTime(index)local currentVipLevel=tonumber(g.
mainData_TM.userdata.vip or 0)local limit=g.databaseManager.vipReader:getHeroHighWashGoldTimes(currentVipLevel)if limit[index
-2]<=time then if currentVipLevel<g.databaseManager.vipReader:getMaxVipLevel()then g.moduleManager.open(g.panelNameConst.
vipNotEnoughPanel,{tip1=lang("translate_2836"),tip2=lang("translate_2837")})return false elseif isShowAlert then g.
alertSuspend:showAlert(lang("translate_2838"))end return false end end if(g.spendManager_TM:checkIsEnoughByInfo(wash_use[1],
wash_use[3],isShowAlert)==false)then return false else return true,"use_res"end end end function sendOneKeyWash(self,heroInfo
,index,endQuality,cost_type,callback)local b,type=self:checkWashCost(index,cost_type,true)if(b==false)then return end g.
network:sendMsg("tmWash.oneKeyWash",function(ret,args)if index>2 then local luckyEachTime=self.heroWashConfig.get_lucky_value
[index-2]g.mainData.heroWashData:addHeroWashLuckyNum(index,luckyEachTime*ret["washNum"])if cost_type==2 then g.mainData.
heroWashData:addHeroWashTime(index,ret["washNum"])end end self:onOneKeyWash(ret,args,heroInfo,index,callback)end,{heroInfo[
"hid"],index-1,endQuality,cost_type-1})end function onOneKeyWash(self,ret,args,heroInfo,index,callback)local lastWashId=ret[
"lastWashId"]local washNum=ret["washNum"]local cost={}for type,info in pairs(ret["cost"])do local id,num=next(info)local t={
tonumber(type),tonumber(id),tonumber(num)}table.insert(cost,t)if(t[1]~=4)then g.spendManager_TM:spendByInfo(t[1],t[3])end end
ret["cost"]=cost heroInfo:setLastWashId(index,lastWashId)heroInfo:addWashCount(index)if(callback)then callback(ret)end end
function sendDoWash(self,heroInfo,index,cost_type,callback)local b,type=self:checkWashCost(index,cost_type,true)if(b==false)
then return end g.network:sendMsg("tmWash.doWash",function(ret,args)self:onDoWash(ret,args,heroInfo,index,callback,type,
cost_type)end,{heroInfo["hid"],index-1,cost_type-1})end function onDoWash(self,ret,args,heroInfo,index,callback,type,
cost_type)if(type=="use_res")then local wash_use=nil local key=nil if cost_type==1 then key="wash_use"else key="use_gold"if
index>2 then g.mainData.heroWashData:addHeroWashTime(index)end end if(index==1)then wash_use=self.heroWashConfig[key][1]else
wash_use=self.heroWashConfig[key..index][1]end g.spendManager_TM:spendByInfo(wash_use[1],wash_use[3])end if index>2 then
local luckyEachTime=self.heroWashConfig.get_lucky_value[index-2]g.mainData.heroWashData:addHeroWashLuckyNum(index,
luckyEachTime)end heroInfo:setLastWashId(index,ret)heroInfo:addWashCount(index)if(callback)then callback()end end function
sendWashSave(self,heroInfo,index,callback)g.network:sendMsg("tmWash.save",function(ret,args)self:onWashSave(ret,args,heroInfo
,index,callback)end,{heroInfo["hid"],index-1})end function onWashSave(self,ret,args,heroInfo,index,callback)heroInfo:
saveWashId(index)if(callback)then callback()end end function sendWashCancel(self,heroInfo,index,callback)g.network:sendMsg(
"tmWash.cancel",function(ret,args)self:onWashCancel(ret,args,heroInfo,index,callback)end,{heroInfo["hid"],index-1})end
function onWashCancel(self,ret,args,heroInfo,index,callback)heroInfo:setLastWashId(index,nil)if(callback)then callback()end
end function isCanTransferWash(self,heroInfo,isShowAlert)for i=1,4 do local last_wash_id=heroInfo:getLastWashId(i)if(
last_wash_id)then if(isShowAlert)then g.alertSuspend:showAlert(lang("translate_905"))end return false end end return true end
function checkWashToHeroInfo(self,toHeroInfo,isShowAlert)if(not toHeroInfo)then if(isShowAlert)then g.alertSuspend:showAlert(
lang("translate_881"))end return false end for i=1,4 do local last_wash_id=toHeroInfo:getLastWashId(i)if(last_wash_id)then if
(isShowAlert)then g.alertSuspend:showAlert(lang("translate_905"))end return false end end return true end function
sendTransferWash(self,heroInfo,toheroInfo,index_list,callback)if(self:isCanTransferWash(heroInfo,true)==false)then return end
if(self:checkWashToHeroInfo(toheroInfo,true)==false)then return end if(#index_list==0)then g.alertSuspend:showAlert(lang(
"translate_882"))return end for _,index in ipairs(index_list)do local wash_id=heroInfo:getWashId(index)if(not heroInfo:
getWashId(index)and not toheroInfo:getWashId(index))then g.alertSuspend:showAlert(string.format(lang("translate_906"),index))
return end end local res=self.heroWashConfig["translate_use"][1]if(g.spendManager_TM:checkIsEnoughByInfo(res[1],res[3]*#
index_list,true)==false)then return end local index_list_temp={}for k,v in ipairs(index_list)do index_list_temp[k]=v-1 end g.
network:sendMsg("tmWash.transferWash",function(ret,args)self:onTransferWash(ret,args,heroInfo,toheroInfo,index_list,callback)
end,{heroInfo["hid"],toheroInfo["hid"],index_list_temp})end function onTransferWash(self,ret,args,heroInfo,toheroInfo,
index_list,callback)local res=self.heroWashConfig["translate_use"][1]g.spendManager_TM:spendByInfo(res[1],res[3]*#index_list)
for _,index in ipairs(index_list)do local wash_id=heroInfo:getWashId(index)local to_wash_id=toheroInfo:getWashId(index)
heroInfo:setWashId(index,to_wash_id)toheroInfo:setWashId(index,wash_id)end if(callback)then callback()end sendNotification(g.
noteConst_TM.HERO_WASH_TRANSFER_OK)end function isLuckyEnough(self,index,boxId)local need=self.heroWashConfig[
"lucky_reward_limit"..index][boxId]local current=g.mainData.heroWashData:getHeroWashLuckyNum(index)return current>=need end
function heroWashGetBox(self,heroInfo,index,boxId,cb)local need=self.heroWashConfig["lucky_reward_limit"..index][boxId]local
current=g.mainData.heroWashData:getHeroWashLuckyNum(index)local boxStatus=g.mainData.heroWashData:getHeroWashBoxStatus(index)
[boxId]if boxStatus then g.alertSuspend:showAlert(lang("translate_2839"))return false elseif current<need then g.alertSuspend
:showAlert(lang("translate_2840"))return false elseif heroInfo:getLastWashId(index)then g.alertSuspend:showAlert(lang(
"translate_860"))return false end g.network:sendMsg(g.netConst_TM.CS_HERO_WASH_GETBOX,function(ret,args)self:
onHeroWashGetBox(ret,args,heroInfo,index,boxId,cb)end,{index-1,boxId-1,heroInfo["hid"]})end function onHeroWashGetBox(self,
ret,args,heroInfo,index,boxId,cb)g.mainData.heroWashData:setHeroWashBoxStatus(index,boxId)if g.mainData.heroWashData:
checkHeroWashBoxStatus(index)then g.mainData.heroWashData:resetHeroWashBoxesStatus(index)local boxNum=#self.heroWashConfig[
"lucky_reward_limit"..index]local need=self.heroWashConfig["lucky_reward_limit"..index][boxNum]g.mainData.heroWashData:
decHeroWashLuckyNum(index,need)end heroInfo:setLastWashId(index,ret)if cb then cb()end end function sendLock(self,heroInfo,
callback)g.network:sendMsg("tmHero.lock",function(ret,args)self:onLock(ret,args,heroInfo,callback)end,{heroInfo["hid"]})end
function onLock(self,ret,args,heroInfo,callback)heroInfo["is_lock"]=1 g.alertSuspend:showAlert(lang("zyl_3"))if(callback)then
callback()end end function sendUnLock(self,heroInfo,callback)g.network:sendMsg("tmHero.unLock",function(ret,args)self:
onUnLock(ret,args,heroInfo,callback)end,{heroInfo["hid"]})end function onUnLock(self,ret,args,heroInfo,callback)heroInfo[
"is_lock"]=0 g.alertSuspend:showAlert(lang("zyl_4"))if(callback)then callback()end end function isCanAwake(self,heroInfo,
isShowAlert)if(heroInfo["quality"]<6)then return false end if(heroInfo:isAwakeMax())then if(isShowAlert)then g.alertSuspend:
showAlert(lang("translate_972"))end return false end local awakeLimit=heroInfo:getAwakeLimit()if(awakeLimit)then if(
awakeLimit[1]>heroInfo.evolve_level)then if(isShowAlert)then g.alertSuspend:showAlert(string.format(lang("translate_973"),
awakeLimit[1]))end return false end if(awakeLimit[2]>heroInfo.level)then if(isShowAlert)then g.alertSuspend:showAlert(string.
format(lang("translate_974"),awakeLimit[2]))end return false end end local index=(heroInfo.awake_level_index or 0)+1 local
awake_item_cost=(heroInfo["record"]["awake_item_cost"]or{})[index]if type(awake_item_cost)~="table"then return false end
local item_id,item_num=awake_item_cost[1],awake_item_cost[2]if(item_num>g.mainData_TM.bagData:getNumByTempId(item_id))then if
(isShowAlert)then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=item_id})end return false end if
heroInfo["record"]["awake_new_item_id"]and#heroInfo["record"]["awake_new_item_id"]>=index then local awake_new_item_cost=
heroInfo["record"]["awake_new_item_id"][index]local item_id,item_num=awake_new_item_cost[1],awake_new_item_cost[2]if(item_num
>g.mainData_TM.bagData:getNumByTempId(item_id))then if(isShowAlert)then g.moduleManager.open(g.panelNameConst_TM.
bagGuidePanel,{type="item",data=item_id})end return false end end if(heroInfo["record"]["awake_hero_cost"]and#heroInfo[
"record"]["awake_hero_cost"]>=index)then local awake_hero_cost=heroInfo["record"]["awake_hero_cost"][index]local hero_id,
hero_num=awake_hero_cost[1],awake_hero_cost[2]if(hero_num>g.mainData_TM.herosData:getProgressHeroNum(hero_id))then if(
isShowAlert)then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="hero",data=hero_id})end return false end end
return true end function sendAwake(self,heroInfo,callback)g.network:sendMsg("tmHero.awake",function(ret,args)self:
onHeroAwake(ret,args,heroInfo,callback)end,{heroInfo["hid"]})end function onHeroAwake(self,ret,args,heroInfo,callback)g.
mainData_TM.herosData:delHeroInfo(ret["delHeroHids"])heroInfo:awakeLevelUp()if(callback)then callback()end end function
onAcceptUpGold(self,heroInfo,callback)if not heroInfo:isCanUpGold()then g.alertSuspend:showAlert(lang("translate_1743"))
return end local hero_gold_limit=g.mainData_TM.userdata.currentConfig["hero_gold_limit"]if heroInfo["awake_rank"]<
hero_gold_limit[1]then g.alertSuspend:showAlert(string.format(lang("translate_1794"),hero_gold_limit[1]))return end if
heroInfo["upgrade_level"]<hero_gold_limit[2]then g.alertSuspend:showAlert(string.format(lang("translate_1745"),5))return end
g.network:sendMsg("tmHeroGold.activateTask",function(ret,args)AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)g.
alertSuspend:showAlert(lang("translate_1746"))heroInfo["gold_status"]=1 if callback then callback()end end,{heroInfo["hid"]})
end function isCanUpGold(self,heroInfo,isShowAlert)if not heroInfo:isCanUpGold()then if isShowAlert then g.alertSuspend:
showAlert(lang("translate_1743"))end return false end if heroInfo:isGoldMax()then if(isShowAlert)then g.alertSuspend:
showAlert(lang("translate_1747"))end return false end local hero_gold_limit=g.mainData_TM.userdata.currentConfig[
"hero_gold_limit"]if heroInfo.awake_rank<hero_gold_limit[1]then if(isShowAlert)then g.alertSuspend:showAlert(string.format(
lang("translate_1795"),hero_gold_limit[1]))end return false end if heroInfo["upgrade_level"]<hero_gold_limit[2]then if(
isShowAlert)then g.alertSuspend:showAlert(string.format(lang("translate_1749"),hero_gold_limit[2]))end return false end local
index=heroInfo.gold_level_index+1 local cur_id=heroInfo["record"]["gold_data_id"][index]if cur_id then local reader=g.
databaseManager_TM.heroGoldUpReader:getRowById(cur_id)local cost1=reader["cost1"]or{}for _,info in pairs(cost1)do if info[1]
==g.priceTypeConst.ITEM then if info[3]>g.mainData_TM.bagData:getNumByTempId(info[2])then if isShowAlert then g.moduleManager
.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=info[2]})end return false end else if not g.costManager:
isCostEnough(info,isShowAlert)then return false end end end local cost2=reader["cost2"]or{}for _,info in pairs(cost2)do if
info[3]>g.mainData_TM.bagData:getNumByTempId(info[2])then if isShowAlert then g.moduleManager.open(g.panelNameConst_TM.
bagGuidePanel,{type="item",data=info[2]})end return false end end local progress_level=reader["progress_level"]local
break_level=reader["break_level"]local jewel_star=reader["jewel_star"]if progress_level then if heroInfo["evolve_level"]<
progress_level then if isShowAlert then g.alertSuspend:showAlert(string.format(lang("translate_1754"),progress_level))end
return false end end if break_level then if heroInfo["upgrade_level"]<break_level then if isShowAlert then g.alertSuspend:
showAlert(string.format(lang("translate_1755"),break_level))end return false end end if jewel_star then if not heroInfo[
"formationPos"]then if isShowAlert then g.alertSuspend:showAlert(lang("translate_1756"))end return false end local awake_arm=
heroInfo["record"]["awake_arm"]if awake_arm then local armInfo=g.mainData_TM.heroFormationData:getArmInfo(heroInfo[
"formationPos"])local item_awake=armInfo:getArm(7)if not item_awake then if isShowAlert then g.alertSuspend:showAlert(lang(
"translate_1757"))end return false end local is_awake=false for _,id in pairs(awake_arm)do if item_awake["dbItem"]["id"]==id
then is_awake=true break end end if not is_awake then if isShowAlert then g.alertSuspend:showAlert(lang("translate_1758"))end
return false end if item_awake["star_level"]<jewel_star then if isShowAlert then g.alertSuspend:showAlert(string.format(lang(
"translate_1759"),jewel_star))end return false end end end end return true end function isCanUpDarkGold(self,heroInfo,
isShowAlert)if not heroInfo:isCanUpDarkGold()then if isShowAlert then g.alertSuspend:showAlert(lang("translate_2322"))end
return false end if not heroInfo:isGoldMax()then if isShowAlert then g.alertSuspend:showAlert(lang("translate_2323"))end
return false end if heroInfo:isDarkGoldMax()then if(isShowAlert)then g.alertSuspend:showAlert(lang("translate_2324"))end
return false end local reader if heroInfo.isProtagonist then reader=g.databaseManager_TM.protagonistDarkGoldUpReader else
reader=g.databaseManager_TM.heroDarkGoldUpReader end local darkGoldLimit=reader:getRowById(heroInfo.darkGold_level_index+1).
progress_level if darkGoldLimit>heroInfo.evolve_level then if(isShowAlert)then g.alertSuspend:showAlert(string.format(lang(
"translate_2325"),darkGoldLimit))end return false end local index=heroInfo.darkGold_level_index+1 local cur_id=index if
cur_id then local reader if heroInfo.isProtagonist then reader=g.databaseManager_TM.protagonistDarkGoldUpReader:getRowById(
cur_id)else reader=g.databaseManager_TM.heroDarkGoldUpReader:getRowById(cur_id)end local cost1=reader["cost1"]or{}for _,info
in pairs(cost1)do if info[1]==g.priceTypeConst.ITEM then if info[3]>g.mainData_TM.bagData:getNumByTempId(info[2])then if
isShowAlert then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=info[2]})end return false end else
if not g.costManager:isCostEnough(info,isShowAlert)then return false end end end local cost2=reader["cost2"]or{}for _,info in
pairs(cost2)do if info[3]>g.mainData_TM.bagData:getNumByTempId(info[2])then if isShowAlert then g.moduleManager.open(g.
panelNameConst_TM.bagGuidePanel,{type="item",data=info[2]})end return false end end end return true end function
isCanUpPurpleGold(self,heroInfo,isShowAlert)if not heroInfo:isCanUpPurpleGold()then if isShowAlert then g.alertSuspend:
showAlert(lang("translate_2697"))end return false end if not heroInfo:isDarkGoldMax()then if isShowAlert then g.alertSuspend:
showAlert(lang("translate_2698"))end return false end if heroInfo:isPurpleGoldMax()then if(isShowAlert)then g.alertSuspend:
showAlert(lang("translate_2699"))end return false end local reader=g.databaseManager_TM.heroPurpleGoldUpReader local
purpleGoldLimit=reader:getRowById(heroInfo.purpleGold_level_index+1).progress_level if purpleGoldLimit>heroInfo.evolve_level
then if(isShowAlert)then g.alertSuspend:showAlert(string.format(lang("translate_2700"),purpleGoldLimit))end return false end
local index=heroInfo.purpleGold_level_index+1 local cur_id=index if cur_id then local reader=g.databaseManager_TM.
heroPurpleGoldUpReader:getRowById(cur_id)local cost1=reader["cost1"]or{}for _,info in pairs(cost1)do if info[1]==g.
priceTypeConst.ITEM then if info[3]>g.mainData_TM.bagData:getNumByTempId(info[2])then if isShowAlert then g.moduleManager.
open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=info[2]})end return false end else if not g.costManager:
isCostEnough(info,isShowAlert)then return false end end end local cost2=reader["cost2"]or{}for _,info in pairs(cost2)do if
info[3]>g.mainData_TM.bagData:getNumByTempId(info[2])then if isShowAlert then g.moduleManager.open(g.panelNameConst_TM.
bagGuidePanel,{type="item",data=info[2]})end return false end end end return true end function sendUpGold(self,heroInfo,
callback)if self:isCanUpGold(heroInfo,true)then g.network:sendMsg("tmHeroGold.receiveTask",function(ret,args)self:
onHeroUpGold(ret,heroInfo,callback)end,{heroInfo["hid"]})return true end end function sendUpGoldQuick(self,heroInfo,callback)
if self:isCanUpGold(heroInfo,true)then g.network:sendMsg("tmHeroGold.oneKeyGold",function(ret,args)self:onHeroUpGoldQuick(ret
,heroInfo,callback)end,{heroInfo["hid"]})return true end end function sendUpDarkGold(self,heroInfo,callback)if self:
isCanUpDarkGold(heroInfo,true)then g.network:sendMsg("tmDarkGold.promote",function(ret,args)self:onHeroUpDarkGold(ret,
heroInfo,callback)end,{heroInfo["hid"]})return true end end function sendUpDarkGoldQuick(self,heroInfo,callback)if self:
isCanUpDarkGold(heroInfo,true)then g.network:sendMsg("tmDarkGold.oneKeyDarkGold",function(ret,args)self:
onHeroUpDarkGoldQuick(ret,heroInfo,callback)end,{heroInfo["hid"]})return true end end function sendUpPurpleGold(self,heroInfo
,callback)if self:isCanUpPurpleGold(heroInfo,true)then g.network:sendMsg("tmPurpleGold.promote",function(ret,args)self:
onHeroUpPurpleGold(ret,heroInfo,callback)end,{heroInfo["hid"]})return true end end function sendUpPurpleGoldQuick(self,
heroInfo,callback)if self:isCanUpPurpleGold(heroInfo,true)then g.network:sendMsg("tmPurpleGold.oneKeyPurpleGold",function(ret
,args)self:onHeroUpPurpleGoldQuick(ret,heroInfo,callback)end,{heroInfo["hid"]})return true end end function onHeroUpGold(self
,ret,heroInfo,callback)if ret=="ok"then heroInfo:goldLevelUp()if(callback)then callback()end end end function
onHeroUpGoldQuick(self,ret,heroInfo,callback)if ret then heroInfo:goldLevelUpQuick(ret.hero_gold_rank,ret.hero_gold_level)if(
callback)then callback()end end end function onHeroUpDarkGold(self,ret,heroInfo,callback)if ret=="ok"then heroInfo:
darkGoldLevelUp()if(callback)then callback()end end end function onHeroUpDarkGoldQuick(self,ret,heroInfo,callback)if ret then
heroInfo:darkGoldLevelUpQuick(ret.hero_dark_gold_rank,ret.hero_dark_gold_level)if(callback)then callback()end end end
function onHeroUpPurpleGold(self,ret,heroInfo,callback)if ret=="ok"then heroInfo:purpleGoldLevelUp()if(callback)then
callback()end end end function onHeroUpPurpleGoldQuick(self,ret,heroInfo,callback)if ret then heroInfo:
purpleGoldLevelUpQuick(ret.hero_purple_gold_rank,ret.hero_purple_gold_level)if(callback)then callback()end end end function
sendToColorGold(self,heroInfo,callback)if(self:isCanToColorGold(heroInfo,true)==false)then return end local fun=function()g.
network:sendMsg("tmColorGold.promote",function(ret,args)self:onToColorGold(ret,args,heroInfo,callback)end,{heroInfo.hid})end
local color_gold_rank_level=g.mainData_TM.userdata.currentConfig["hero_colorGold_number"]local rank=heroInfo:
getNextColorGoldRankAndLevel()fun()return true end function sendToColorGoldQuick(self,heroInfo,callback)if(self:
isCanToColorGold(heroInfo,true)==false)then return end local fun=function()g.network:sendMsg("tmColorGold.oneKeyPromote",
function(ret,args)self:onToColorGoldQuick(ret,args,heroInfo,callback)end,{heroInfo.hid})end fun()return true end function
isCanToColorGold(self,heroInfo,show_alert)local colorGold_open=heroInfo["record"]["hero_colorGold_open"]if not colorGold_open
or colorGold_open~=1 then if(show_alert)then g.alertSuspend:showAlert(lang("translate_3157"))end return false end if heroInfo
:isColorGoldMax()then if(show_alert)then g.alertSuspend:showAlert(lang("translate_3158"))end return false end if not heroInfo
:isPurpleGoldMax()then if(show_alert)then g.alertSuspend:showAlert(string.format(lang("translate_3159")))end return false end
local colorGold_index=heroInfo.colorGold_level_attr_index+1 local reader=g.databaseManager_TM.heroColorGoldUpReader:
getRowById(colorGold_index)local limit=reader.progress_level if(heroInfo.evolve_level<limit)then if(show_alert)then g.
alertSuspend:showAlert(string.format(lang("translate_3160"),limit))end return false end if heroInfo.record.
hero_colorGold_open2==1 and heroInfo.record.hero_colorGold_open3<colorGold_index then if(show_alert)then g.alertSuspend:
showAlert(lang("translate_2673"))end return false end local cost=reader["cost1"][1]or{}local cost1Id=cost[2]local cost1Num=
cost[3]cost=reader["cost2"][1]or{}local cost2Id=cost[2]local cost2Num=cost[3]if cost1Id then local item_id=cost1Id local
item_num=cost1Num if item_num>0 and item_num>g.mainData_TM.bagData:getNumByTempId(item_id)then if show_alert then g.
moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=item_id})end return false end end if cost2Id then
local item_id=cost2Id local item_num=cost2Num if item_num>0 and item_num>g.mainData_TM.bagData:getNumByTempId(item_id)then if
show_alert then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=item_id})end return false end end
return true end function isCanEnterColorGold(self,arm,show_alert)local colorGold_open=arm["dbItem"]["colorGold_open"]if not
colorGold_open or colorGold_open~=1 then if(show_alert)then g.alertSuspend:showAlert(lang("translate_3157"))end return false
end if arm.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then if(show_alert)then g.alertSuspend:showAlert(string
.format(lang("translate_3161")))end return false end return true end function onToColorGold(self,ret,args,heroInfo,callback)
if(ret=="ok")then heroInfo:colorGoldLevelUp()if(callback)then callback()end end end function onToColorGoldQuick(self,ret,args
,heroInfo,callback)if(ret)then heroInfo:colorGoldLevelUpQuick(ret.color_gold_rank,ret.color_gold_level)if(callback)then
callback()end end end function resetColorGoldGift(self,heroInfo,cb)local cost=g.mainData_TM.userdata.currentConfig.
colorgold_reset if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,cost or 0,true)then return false end g.
network:sendMsg("tmColorGold.resetHeroColorGoldGift",function(ret,args)self:onResetColorGoldGift(heroInfo,cb)end,{heroInfo.
hid})end function onResetColorGoldGift(self,heroInfo,cb)local cost=g.mainData_TM.userdata.currentConfig.colorgold_reset g.
spendManager_TM:spendByInfo(g.priceTypeConst.COPPER,cost)heroInfo.colorGoldRoute=0 heroInfo.colorGoldGifts={}heroInfo.
_colorGoldGiftPointUsed=0 heroInfo.heroAttrInfo:updateColorGoldGiftMap()heroInfo.heroAttrInfo:setCalculateFlag()heroInfo.
heroAttrInfo:_calculateAttr()g.mainData_TM.heroFormationData:calculateAttrGiftAddAll()sendNotification(g.noteConst_TM.
COLOR_GOLD_GIFT_CHANGE)if cb then cb()end end function addColorGoldGift(self,heroInfo,gift,cb)if(self:isCanAddColorGoldGift(
heroInfo,gift)==false)then return end g.network:sendMsg("tmColorGold.addHeroColorGoldGift",function(ret,args)self:
onAddColorGoldGift(heroInfo,gift,cb)end,{heroInfo.hid,gift})end function onAddColorGoldGift(self,heroInfo,gift,cb)heroInfo.
colorGoldGifts[gift]=(heroInfo.colorGoldGifts[gift]or 0)+1 local record=g.databaseManager_TM.heroColorGoldGiftReader:
getRowById(gift)heroInfo._colorGoldGiftPointUsed=heroInfo._colorGoldGiftPointUsed+record.cost[heroInfo.colorGoldGifts[gift]]
heroInfo.heroAttrInfo:updateColorGoldGiftMap()heroInfo.heroAttrInfo:setCalculateFlag()heroInfo.heroAttrInfo:_calculateAttr()g
.mainData_TM.heroFormationData:calculateAttrGiftAddAll()sendNotification(g.noteConst_TM.COLOR_GOLD_GIFT_CHANGE)if cb then cb(
)end end function isCanAddColorGoldGift(self,heroInfo,gift,isAlert)local record=g.databaseManager_TM.heroColorGoldGiftReader:
getRowById(gift)if heroInfo.colorGoldGifts[gift]and heroInfo.colorGoldGifts[gift]>=record.level then return false,lang(
"translate_3140")end if heroInfo.colorGold_rank<record.limit then return false,lang("translate_3141")..record.limit end local
limitFlag=false for k,v in ipairs(record.gift_limit)do if heroInfo.colorGoldGifts[v]and heroInfo.colorGoldGifts[v]>0 then
limitFlag=true end end if not limitFlag and next(record.gift_limit)then return false,lang("translate_3142")end if heroInfo.
_colorGoldGiftPointUsed<(record.gift_point_limit or 0)then return false,lang("translate_3143")..record.gift_point_limit end
for k,v in ipairs(record.limitgift)do if heroInfo.colorGoldGifts[v]and heroInfo.colorGoldGifts[v]>0 then return false,lang(
"translate_3144")end end local cost=record.cost[(heroInfo.colorGoldGifts[gift]or 0)+1]if cost+heroInfo.
_colorGoldGiftPointUsed>(heroInfo._colorGoldGiftPoint or 0)then return false,lang("translate_3126")end return true end
function isColorGoldGiftRedPoint(self,heroInfo)for k,v in ipairs(heroInfo.record.colorGold_gift)do if self:
isCanAddColorGoldGift(heroInfo,v)then return true end end return false end function getFormationColorGoldGiftNum(self,gift)
local allHeroes=g.mainData_TM.heroFormationData:getAllHeroInfo()local result=0 for k,v in ipairs(allHeroes)do if v.
colorGoldGifts and v.colorGoldGifts[gift]and v.colorGoldGifts[gift]>0 then result=result+1 end end return result end function
sendToTrayGold(self,heroInfo,callback)if(self:isCanToTrayGold(heroInfo,true)==false)then return end local fun=function()g.
network:sendMsg("tmNirvanaGold.promote",function(ret,args)self:onToTrayGold(ret,args,heroInfo,callback)end,{heroInfo.hid})end
local tray_gold_rank_level=g.mainData_TM.userdata.currentConfig["hero_trayGold_number"]local rank=heroInfo:
getNextTrayGoldRankAndLevel()if heroInfo.isProtagonist and tray_gold_rank_level[1]==rank then g.alertManager:showAlert(lang(
"translate_4215"),fun,lang("friend_18"))return else fun()end return true end function isCanToTrayGold(self,heroInfo,
show_alert)local trayGold_open=heroInfo["record"]["hero_trayGold_open"]if not trayGold_open or trayGold_open~=1 then if(
show_alert)then g.alertSuspend:showAlert(lang("translate_3744"))end return false end if heroInfo:isTrayGoldMax()then if(
show_alert)then g.alertSuspend:showAlert(lang("translate_3745"))end return false end if not heroInfo:isColorGoldMax()then if(
show_alert)then g.alertSuspend:showAlert(string.format(lang("translate_3746")))end return false end local trayGold_index=
heroInfo.trayGold_level_attr_index+1 local reader=g.databaseManager_TM.heroTrayGoldUpReader:getRowById(trayGold_index)local
limit=reader.progress_level if(heroInfo.evolve_level<limit)then if(show_alert)then g.alertSuspend:showAlert(string.format(
lang("translate_3747"),limit))end return false end if heroInfo.record.hero_trayGold_open2==1 and heroInfo.record.
hero_trayGold_open3<trayGold_index then if(show_alert)then g.alertSuspend:showAlert(lang("translate_2673"))end return false
end local cost=reader["cost1"][1]or{}local cost1Id=cost[2]local cost1Num=cost[3]cost=reader["cost2"][1]or{}local cost2Id=cost
[2]local cost2Num=cost[3]if cost1Id then local item_id=cost1Id local item_num=cost1Num if item_num>0 and item_num>g.
mainData_TM.bagData:getNumByTempId(item_id)then if show_alert then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{
type="item",data=item_id})end return false end end if cost2Id then local item_id=cost2Id local item_num=cost2Num if item_num>
0 and item_num>g.mainData_TM.bagData:getNumByTempId(item_id)then if show_alert then g.moduleManager.open(g.panelNameConst_TM.
bagGuidePanel,{type="item",data=item_id})end return false end end return true end function isCanEnterTrayGold(self,arm,
show_alert)local trayGold_open=arm["dbItem"]["trayGold_open"]if not trayGold_open or trayGold_open~=1 then if(show_alert)then
g.alertSuspend:showAlert(lang("translate_3744"))end return false end if arm.dbItem.quality<g.itemQualityConst.
ITEN_QUALITY_COLOR_GOLD then if(show_alert)then g.alertSuspend:showAlert(string.format(lang("translate_3748")))end return
false end return true end function onToTrayGold(self,ret,args,heroInfo,callback)if(ret=="ok")then heroInfo:trayGoldLevelUp()
if(callback)then callback()end heroInfo.heroAttrInfo:_caculateTrayGoldAttrAllMap()end end function resetTrayGoldGift(self,
heroInfo,cb)local cost=g.mainData_TM.userdata.currentConfig.trayGold_reset if not g.spendManager_TM:checkIsEnoughByInfo(g.
priceTypeConst.GOLD,cost or 0,true)then return false end g.network:sendMsg("tmNirvanaGold.resetHeroNirvanaGoldGift",function(
ret,args)self:onResetTrayGoldGift(heroInfo,cb)end,{heroInfo.hid})end function onResetTrayGoldGift(self,heroInfo,cb)local cost
=g.mainData_TM.userdata.currentConfig.trayGold_reset g.spendManager_TM:spendByInfo(g.priceTypeConst.GOLD,cost)heroInfo.
trayGoldRoute=0 heroInfo.trayGoldGifts={}heroInfo._trayGoldGiftPointUsed=0 heroInfo.heroAttrInfo:updateTrayGoldGiftMap()
heroInfo.heroAttrInfo:setCalculateFlag()heroInfo.heroAttrInfo:_calculateAttr()g.mainData_TM.heroFormationData:
calculateAttrGiftAddAll()sendNotification(g.noteConst_TM.TRAY_GOLD_GIFT_CHANGE)if cb then cb()end end function
addTrayGoldGift(self,heroInfo,gift,cb)if(self:isCanAddTrayGoldGift(heroInfo,gift)==false)then return end g.network:sendMsg(
"tmNirvanaGold.addHeroNirvanaGoldGift",function(ret,args)self:onAddTrayGoldGift(heroInfo,gift,cb)end,{heroInfo.hid,gift})end
function onAddTrayGoldGift(self,heroInfo,gift,cb)heroInfo.trayGoldGifts[gift]=(heroInfo.trayGoldGifts[gift]or 0)+1 local
record=g.databaseManager_TM.heroTrayGoldGiftReader:getRowById(gift)heroInfo._trayGoldGiftPointUsed=heroInfo.
_trayGoldGiftPointUsed+record.cost[heroInfo.trayGoldGifts[gift]]heroInfo.heroAttrInfo:updateTrayGoldGiftMap()heroInfo.
heroAttrInfo:setCalculateFlag()heroInfo.heroAttrInfo:_calculateAttr()g.mainData_TM.heroFormationData:calculateAttrGiftAddAll(
)sendNotification(g.noteConst_TM.TRAY_GOLD_GIFT_CHANGE)if cb then cb()end end function isCanAddTrayGoldGift(self,heroInfo,
gift,isAlert)local record=g.databaseManager_TM.heroTrayGoldGiftReader:getRowById(gift)if heroInfo.trayGoldGifts[gift]and
heroInfo.trayGoldGifts[gift]>=record.level then return false,lang("translate_3140")end if heroInfo.trayGold_rank<record.limit
then return false,lang("translate_3749")..record.limit end local limitFlag=false for k,v in ipairs(record.gift_limit)do if
heroInfo.trayGoldGifts[v]and heroInfo.trayGoldGifts[v]>0 then limitFlag=true end end if not limitFlag and next(record.
gift_limit)then return false,lang("translate_3142")end if heroInfo._trayGoldGiftPointUsed<(record.gift_point_limit or 0)then
return false,lang("translate_3143")..record.gift_point_limit end for k,v in ipairs(record.limitgift)do if heroInfo.
trayGoldGifts[v]and heroInfo.trayGoldGifts[v]>0 then return false,lang("translate_3144")end end local cost=record.cost[(
heroInfo.trayGoldGifts[gift]or 0)+1]if cost+heroInfo._trayGoldGiftPointUsed>(heroInfo._trayGoldGiftPoint or 0)then return
false,lang("translate_3126")end return true end function isTrayGoldGiftRedPoint(self,heroInfo)for k,v in ipairs(heroInfo.
record.trayGold_gift)do if self:isCanAddTrayGoldGift(heroInfo,v)then return true end end return false end function
getFormationTrayGoldGiftNum(self,gift)local allHeroes=g.mainData_TM.heroFormationData:getAllHeroInfo()local result=0 for k,v
in ipairs(allHeroes)do if v.trayGoldGifts and v.trayGoldGifts[gift]and v.trayGoldGifts[gift]>0 then result=result+1 end end
return result end function sendToGildGold(self,heroInfo,callback)if(self:isCanToGildGold(heroInfo,true)==false)then return
end local fun=function()g.network:sendMsg("tmGildGold.promote",function(ret,args)self:onToGildGold(ret,args,heroInfo,callback
)end,{heroInfo.hid})end local gild_gold_rank_level=g.mainData_TM.userdata.currentConfig["hero_gildGold_number"]local rank=
heroInfo:getNextGildGoldRankAndLevel()if heroInfo.isProtagonist and gild_gold_rank_level[1]==rank then g.alertManager:
showAlert(lang("translate_4252"),fun,lang("friend_18"))return else fun()end return true end function isCanToGildGold(self,
heroInfo,show_alert)local gildGold_open=heroInfo["record"]["hero_gildGold_open"]if not gildGold_open or gildGold_open~=1 then
if(show_alert)then g.alertSuspend:showAlert(lang("translate_4253"))end return false end if heroInfo:isGildGoldMax()then if(
show_alert)then g.alertSuspend:showAlert(lang("translate_4254"))end return false end if not heroInfo:isTrayGoldMax()then if(
show_alert)then g.alertSuspend:showAlert(string.format(lang("translate_4255")))end return false end local gildGold_index=
heroInfo.gildGold_level_attr_index+1 local reader=g.databaseManager_TM.heroGildGoldUpReader:getRowById(gildGold_index)local
limit=reader.progress_level if(heroInfo.evolve_level<limit)then if(show_alert)then g.alertSuspend:showAlert(string.format(
lang("translate_4256"),limit))end return false end if heroInfo.record.hero_gildGold_open2==1 and heroInfo.record.
hero_gildGold_open3<gildGold_index then if(show_alert)then g.alertSuspend:showAlert(lang("translate_2673"))end return false
end local cost=reader["cost1"][1]or{}local cost1Id=cost[2]local cost1Num=cost[3]cost=reader["cost2"][1]or{}local cost2Id=cost
[2]local cost2Num=cost[3]if cost1Id then local item_id=cost1Id local item_num=cost1Num if item_num>0 and item_num>g.
mainData_TM.bagData:getNumByTempId(item_id)then if show_alert then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{
type="item",data=item_id})end return false end end if cost2Id then local item_id=cost2Id local item_num=cost2Num if item_num>
0 and item_num>g.mainData_TM.bagData:getNumByTempId(item_id)then if show_alert then g.moduleManager.open(g.panelNameConst_TM.
bagGuidePanel,{type="item",data=item_id})end return false end end return true end function isCanEnterGildGold(self,arm,
show_alert)local gildGold_open=arm["dbItem"]["gildGold_open"]if not gildGold_open or gildGold_open~=1 then if(show_alert)then
g.alertSuspend:showAlert(lang("translate_4253"))end return false end if arm.dbItem.quality<g.itemQualityConst.
ITEN_QUALITY_TRAY_GOLD then if(show_alert)then g.alertSuspend:showAlert(string.format(lang("translate_4257")))end return
false end return true end function onToGildGold(self,ret,args,heroInfo,callback)if(ret=="ok")then heroInfo:gildGoldLevelUp()
if(callback)then callback()end heroInfo.heroAttrInfo:_caculateGildGoldAttrAllMap()end end function resetGildGoldGift(self,
heroInfo,cb)local cost=g.mainData_TM.userdata.currentConfig.gildGold_reset if not g.spendManager_TM:checkIsEnoughByInfo(g.
priceTypeConst.GOLD,cost or 0,true)then return false end g.network:sendMsg("tmGildGold.resetHeroGildGoldGift",function(ret,
args)self:onResetGildGoldGift(heroInfo,cb)end,{heroInfo.hid})end function onResetGildGoldGift(self,heroInfo,cb)local cost=g.
mainData_TM.userdata.currentConfig.gildGold_reset g.spendManager_TM:spendByInfo(g.priceTypeConst.GOLD,cost)heroInfo.
gildGoldRoute=0 heroInfo.gildGoldGifts={}heroInfo._gildGoldGiftPointUsed=0 heroInfo.heroAttrInfo:updateGildGoldGiftMap()
heroInfo.heroAttrInfo:setCalculateFlag()heroInfo.heroAttrInfo:_calculateAttr()g.mainData_TM.heroFormationData:
calculateAttrGiftAddAll()sendNotification(g.noteConst_TM.GILD_GOLD_GIFT_CHANGE)if cb then cb()end end function
addGildGoldGift(self,heroInfo,gift,cb)if(self:isCanAddGildGoldGift(heroInfo,gift)==false)then return end g.network:sendMsg(
"tmGildGold.addHeroGildGoldGift",function(ret,args)self:onAddGildGoldGift(heroInfo,gift,cb)end,{heroInfo.hid,gift})end
function onAddGildGoldGift(self,heroInfo,gift,cb)heroInfo.gildGoldGifts[gift]=(heroInfo.gildGoldGifts[gift]or 0)+1 local
record=g.databaseManager_TM.heroGildGoldGiftReader:getRowById(gift)heroInfo._gildGoldGiftPointUsed=heroInfo.
_gildGoldGiftPointUsed+record.cost[heroInfo.gildGoldGifts[gift]]heroInfo.heroAttrInfo:updateGildGoldGiftMap()heroInfo.
heroAttrInfo:setCalculateFlag()heroInfo.heroAttrInfo:_calculateAttr()g.mainData_TM.heroFormationData:calculateAttrGiftAddAll(
)sendNotification(g.noteConst_TM.GILD_GOLD_GIFT_CHANGE)if cb then cb()end end function isCanAddGildGoldGift(self,heroInfo,
gift,isAlert)local record=g.databaseManager_TM.heroGildGoldGiftReader:getRowById(gift)if heroInfo.gildGoldGifts[gift]and
heroInfo.gildGoldGifts[gift]>=record.level then return false,lang("translate_3140")end if heroInfo.gildGold_rank<record.limit
then return false,lang("translate_4258")..record.limit end local limitFlag=false for k,v in ipairs(record.gift_limit)do if
heroInfo.gildGoldGifts[v]and heroInfo.gildGoldGifts[v]>0 then limitFlag=true end end if not limitFlag and next(record.
gift_limit)then return false,lang("translate_3142")end if heroInfo._gildGoldGiftPointUsed<(record.gift_point_limit or 0)then
return false,lang("translate_3143")..record.gift_point_limit end for k,v in ipairs(record.limitgift)do if heroInfo.
gildGoldGifts[v]and heroInfo.gildGoldGifts[v]>0 then return false,lang("translate_3144")end end local cost=record.cost[(
heroInfo.gildGoldGifts[gift]or 0)+1]if cost+heroInfo._gildGoldGiftPointUsed>(heroInfo._gildGoldGiftPoint or 0)then return
false,lang("translate_3126")end return true end function isGildGoldGiftRedPoint(self,heroInfo)for k,v in ipairs(heroInfo.
record.gildGold_gift)do if self:isCanAddGildGoldGift(heroInfo,v)then return true end end return false end function
getFormationGildGoldGiftNum(self,gift)local allHeroes=g.mainData_TM.heroFormationData:getAllHeroInfo()local result=0 for k,v
in ipairs(allHeroes)do if v.gildGoldGifts and v.gildGoldGifts[gift]and v.gildGoldGifts[gift]>0 then result=result+1 end end
return result end function getGuideName(self)return"HeroProxy"end function guideProcess(self,guideDto)self._guideDto=guideDto
g.guideManager:nextStep(guideDto)end function guideClear(self)if self._guideDto then self._guideDto=nil g.guideManager:
unregister(self)end end end end,true)_R("game/game_TM/modules_TM/hero/HeroUtil",function(...)module(...,seeall("lib.Class"),
_PS)function sortHeroInfo(a,b)local c=a[1]local d=b[1]local e=a[2]local f=b[2]if(e==f)then if(c["record"]["init_quality"]==d[
"record"]["init_quality"])then if(c["evolve_level"]==d["evolve_level"])then if(c["level"]==d["level"])then if(c["hid"]>d[
"hid"])then return true else return false end else return c["level"]>d["level"]end else return c["evolve_level"]>d[
"evolve_level"]end else return c["record"]["init_quality"]>d["record"]["init_quality"]end else return e>f end end function
getFormationAddUnionNum(a,b,c,d,e)local f=0 local h={}for i,j in pairs(b)do h[j]=true end for k,l in pairs(c)do h[l]=true end
for m,n in pairs(e)do local o=g.databaseManager_TM.heroReader:getRowById(n)for p,q in ipairs(o["union_hero_id"])do local r=
true local s={}local t=g.databaseManager_TM.heroUnionReader:getRowById(q)if t["type"]==g.heroUnionConst.
UNION_TYPE_HERO_CONDITION then local u=0 for v,w in ipairs(t["condition_ids"])do s[w]=true if h[w]then u=u+1 end end if u>=t[
"condition_num"]then if s[d]or t["group_user_id"]==d then f=f+1 end end else for x,y in ipairs(t["use_ids"])do local z=h[y]or
false s[y]=true if(z==false)then r=false break end end if(r==true)then if(s[d])then f=f+1 end end end end end return f end
function getParinerAddUnionNum(a,b,c,d,e)return a:getFormationAddUnionNum(b,c,d,e)end function getHeroUnionState(a,b,c)c=c or
g.mainData_TM.heroFormationData.unionMap if b["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then if not c[b[
"group_user_id"]]then return false end local d=0 for e,f in ipairs(b["condition_ids"])do if c[f]then d=d+1 end end if d<b[
"condition_num"]then return false end else for h,i in ipairs(b["use_ids"])do local j=c[i]or false if(j==false)then return
false end end end return true end function getArmUnionState(a,b,c)if(c==nil)then return false end for d,e in ipairs(b[
"use_ids"])do local f,h=g.mainData_TM.heroFormationData:isFormationPosHaveArm(c,e)if(f==true)then if(h["type"]==9)then local
i=g.mainData_TM.heroFormationData:getHeroInfo(c)local j=i:getArmUnionIndex(b["id"])if(h:isCanActivateUnion(j))then return
true end else return true end end end return false end function getGodAnimalUnionState(a,b,c)if not c then return false end
local d=true local e=g.mainData_TM.heroFormationData:getProtectionUnionMap()for f,h in ipairs(b["use_ids"])do if not e[h]and
not g.mainData_TM.bagData:checkGodAnimalByTempId(h)then d=false break end end return d end function getHasHero(a,b)if not b
then return false end local c=g.databaseManager_TM.heroReader:getRowById(b)if c["hero_ids"]then for d,e in ipairs(c[
"hero_ids"])do local f=g.mainData_TM.herosData:getHtidNum(e)if f>0 then return true end if g.mainData_TM.heroFormationData:
isHtidOnFormation(e)then return true end end end return false end function getConditionHasNum(a,b)local c=g.
databaseManager_TM.heroUnionReader:getRowById(b)local d=0 if c["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then for e
,f in ipairs(c["condition_ids"])do if a:getHasHero(f)then d=d+1 end if d>=c["condition_num"]then break end end end return d
end function getAuraAddNumByHtid(a,b)local c=g.mainData_TM.heroFormationData:updateAuraState()local d=g.databaseManager_TM.
heroReader:getRowById(b)local e=#c local f={}for h,i in ipairs(c)do f[i]=true end if#d["aura_id"]>0 then for j,k in ipairs(d[
"aura_id"])do f[k]=true end end for l,m in pairs(g.mainData_TM.heroFormationData["position"])do local n=g.mainData_TM.
herosData:getHeroInfo(m)if#n["record"]["aura_id"]>0 then for o,p in ipairs(n["record"]["aura_id"])do f[p]=true end end end
local q=0 for r,s in pairs(f)do local t=g.databaseManager.heroAuraReader:getRowById(r)local u=0 for v,w in ipairs(t[
"condition_ids"])do if g.mainData_TM.heroFormationData:isHtidOnFormation(w)or d["prototype"]==w then u=u+1 end if u>=t[
"condition_num"]then q=q+1 break end end end return q-e end end)
