local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SC=_P.sc local _RT=_P.rt local _RC=_P.rc
_R("game/game_TM/modules_TM/hero/HeroProxy",function(...) module(...,_SC"BaseProxy",_PS)HeroConst=_RC"HeroConst"ItemFactory=require"game.game_TM.struct_TM.item.ItemFactory":ins()FormationTipUtil=_RT"heroFormation.FormationTipUtil"expItemList=nil heroAttrUI_effect_count=nil _ins=nil
_B(_M,"ins",951,"ctor",1759)
function initConfig(a)a.expItemList=g.databaseManager:ins().currentConfigReader:getExpItem()local b=g.databaseManager_TM.currentConfigReader:getConfig()a.upgrade_limit={}a.upgrade_limit[5]=b.upgrade_limit1 a.upgrade_limit[6]=b.upgrade_limit2 a.upgrade_limit[7]=b.upgrade_limit3 a.upgrade_limit[8]=b.upgrade_limit4 a.upgrade_limit[9]=b.upgrade_limit4 a.upgrade_open_lv=b.upgrade_open_lv a.hero_wash_open=b.hero_wash_open a.heroWashConfig=g.databaseManager.heroWashConfigReader:getRowById(1)end
function essentialData(a)return{g.mainData.achievementData,g.mainData_TM.copyData,g.mainData_TM.dotaData,g.mainData.godArmCopyData}end
function isHeroCanLevelUp(a,b)if b.level>=b:levelLimit()then return false,"level_limit"end local c,d,e=b:getExpInfo()local f=e-d local h=0 for i=1,4 do local j=a.expItemList[i]local k=g.mainData_TM.bagData:getNumByTempId(j)local l=ItemFactory:getRecord(j)h=h+l.hero_provide_exp*k end if f>h then return false,"item_limit"end return true end
function isHeroCanProgress(a,b,c)if b:isProgressMax()then if c then g.alertSuspend:showAlert(lang"hero_progress_alert_1")end return false end local d=g.databaseManager_TM.heroProgressReader:getRowById(b:getProgressId())if b.level<d.require_hero_lv then if c then g.alertSuspend:showAlert(lang"hero_progress_alert_2")end return false end if d.require_red_upgrade_level then if b.quality<6 or(b.upgrade_level<d.require_red_upgrade_level)then if c then g.alertSuspend:showAlert(string.format(lang"translate_1424",d.require_red_upgrade_level))end return false end end if d.require_gold_rank then if b.gold_rank<d.require_gold_rank then if c then g.alertSuspend:showAlert(string.format(lang"translate_2182",d.require_gold_rank))end return false end end if d.require_awake_rank then if b.awake_rank<d.require_awake_rank then if c then g.alertSuspend:showAlert(string.format(lang"translate_2183",d.require_awake_rank))end return false end end local e,f=d.progress_item_cost[1][1],d.progress_item_cost[1][2]local h=d.progress_hero_cost[1]local i=d.progress_copper_cost if f>g.mainData_TM.bagData:getNumByTempId(e)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=e})end return false end if h and(h[2]>g.mainData_TM.herosData:getProgressHeroNum(h[1]))then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="hero",data=h[1],fixNum=-1})end return false end if d.progress_new_item_id and#d.progress_new_item_id>0 then local j,k=d.progress_new_item_id[1][1],d.progress_new_item_id[1][2]if k>g.mainData_TM.bagData:getNumByTempId(j)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=j})end return false end end if b.isProtagonist and d.progress_item_cost[2]then local l,m=d.progress_item_cost[2][1],d.progress_item_cost[2][2]if m>g.mainData_TM.bagData:getNumByTempId(l)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=l})end return false end end if g.spendManager_TM:checkIsEnoughByFixTb({{g.priceTypeConst.COPPER,i}},c)==false then return false end return true end
function sendHeroLevelUpRequest(a,b,c)g.network:sendMsg(g.netConst_TM.CS_HERO_LEVELUP,function(c,d)a:onHeroLevelUpResponse(c,d,b)end,{b.hid,c})end
function onHeroLevelUpResponse(a,b,c,d)g.guideManager:register(a)local e,f,h,i=b.oldLv,b.newlv,b.exp,b.itemCost d:updateLevel(f,h)local j=f-e sendNotification(g.noteConst_TM.HERO_LV_UP_OK,{level_up=j,itemCost=i})g.mainData.jointSkillData:updateJointSkillState()end
function sendEvolveRequest(a,b,c,d,e,f)g.network:sendMsg(g.netConst_TM.CS_EVOLVE_DOEVOLVE,function(g,h)a:onEvolveResponse(g,h,b,c,d,e,f)end,{b.hid})end
function onEvolveResponse(a,b,c,d,e,f,h,i)g.guideManager:register(a)i()d:setEvolveLevel(b.newEvolvelv,e)g.mainData_TM.herosData:delHeroInfo(b.delHeroHids)g.mainData_TM.userdata:delCopper(f)h()sendNotification(g.noteConst_TM.HERO_PROGRESS_OK)end
function sendEvolveRequestQuick(a,b,c,d,e,f)g.network:sendMsg(g.netConst_TM.CS_EVOLVE_DOEVOLVE_QUICK,function(g,h)a:onEvolveResponseQuick(g,h,b,c,d,e,f)end,{b.hid})end
function onEvolveResponseQuick(a,b,c,d,e,f,h,i)i(b.newEvolvelv)d:setEvolveLevel(b.newEvolvelv,e)g.mainData_TM.herosData:delHeroInfo(b.delHeroHids)g.mainData_TM.userdata:delCopper(f)h()sendNotification(g.noteConst_TM.HERO_PROGRESS_OK)end
function getStarIdByHeroAndPos(a,b,c)local d=b.record.hero_destiny_ids local e=g.databaseManager.heroDestintyReader:getHeroDestinyDataByIds(d)for f,h in ipairs(e)do local i=h.id if f==c then return i end end end
_B(_M,"getStarUpCost",4667)
function isHeroCanUpStar(a,b,c)local d=b.record.hero_destiny_ids local e=g.databaseManager.heroDestintyReader:getHeroDestinyDataByIds(d)local f=b.hero_star_pos or 0 local h=b.hero_star_level or 0 local i=0 local j=f+1 local k=0 if j>g.heroConst.HERO_STAR_MAX then j=1 i=h else i=math.max(h-1,0)end for l,m in ipairs(e)do local n=m.id if j==l then k=n break end end return a:checkHeroCanUpStar(b,k,i,c)end
function checkHeroCanUpStar(a,b,c,d,e,f)if b and c and d then local h=b.hero_star_pos or 0 local i=b.hero_star_level or 0 local j=g.databaseManager.heroDestintyReader:getHeroDestinyPosById(c)if j-h~=1 and j~=1 then if e then g.alertSuspend:showAlert(lang"hero_star_nostrength_tips")end return end local k=g.databaseManager_TM.levelLimitReader:getConfig()local l=g.mainData_TM.userdata.hero_destiny_levelMax local m=g.databaseManager_TM.levelLimitReader:getConfig()if l>=m.hero_destiny_lv_factor[3]then l=b.record.hero_destiny_lv_limit or g.mainData_TM.userdata.hero_destiny_levelMax end if d>=l then if e then g.alertSuspend:showAlert(lang"hero_star_max_level")end return end local n=a:getStarUpCost(c,d)local o=tonumber(n[1][2])local p=tonumber(n[1][3])local q=g.mainData_TM.bagData:getNumByTempId(o)if p>q then if e then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=o})end return end if f then local r=g.databaseManager_TM.currentConfigReader:getConfig()local s=r.star_ten_limit local t=r.star_ten_vip_limit if g.mainData_TM.userdata.level<s and g.mainData_TM.userdata.vip<t then g.alertSuspend:showAlert(string.format(lang"translate_971",s,t))return end end return true end end
function sendStarLevelUpRequest(a,b,c,d,e)if not a:checkHeroCanUpStar(b,c,d,true)then return end g.network:sendMsg(g.netConst_TM.CS_HERO_STAR_LEVELUP,function(d,f)a:onStarLevelUpResponse(d,f,b,c,e)end,{b.hid})end
function onStarLevelUpResponse(a,b,c,d,e,f)local h=d.hero_star_level or 0 local i=d.hero_star_pos or 0 if b==true then local j=g.databaseManager.heroDestintyReader:getHeroDestinyPosById(e)if g.heroConst.HERO_STAR_MAX==i and 1==j then h=h+1 end d:setStarLevel(j,h)if f then local k={}k.add_ji=1 f(k)end else local l=d.star_level AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_STAR_FAILED)g.alertSuspend:showAlert(lang"hero_star_light_fail")local m=a:getStarUpCost(e,l)d:addStarFailReward(m)end end
function sendAutoStarLevelUpRequest(a,b,c,d,e)if a._inStarLoop then return end if not a:checkHeroCanUpStar(b,c,d,true,true)then return end if tonumber(g.mainData_TM.userdata.level or 0)>=55 or tonumber(g.mainData_TM.userdata.vip or 0)>=4 then g.network:sendMsg(g.netConst_TM.CS_HERO_STAR_AUTO_LEVELUP,function(d,f)a:onAutoStarLevelUpResponse(d,f,b,c,e)end,{b.hid,10})return end if a._inStarLoop then return end a._inStarLoop=true a._origSendNote=a._origSendNote or _G.sendNotification local f=a._origSendNote _G.sendNotification=function(b,c)if a._inStarLoop and(b==g.noteConst_TM.BAG_DATA_CHANGE or b==g.noteConst.BAG_DATA_CHANGE)then return end return f(b,c)end local h=0 local i=0 local j=0 local function k()j=j+1 local c=(b.hero_star_pos or 0)+1 local d=b.hero_star_level or 0 if c>g.heroConst.HERO_STAR_MAX then c=1 else d=math.max(d-1,0)end local l=a:getStarIdByHeroAndPos(b,c)if j>10 or not a:checkHeroCanUpStar(b,l,d,false,false)then a._inStarLoop=false _G.sendNotification=f f(g.noteConst_TM.BAG_DATA_CHANGE)if h<=0 then AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_STAR_FAILED)g.alertSuspend:showAlert(lang"hero_star_light_fail")elseif e then e{add_ji=h,fail_times=i}end return end g.network:sendMsg(g.netConst_TM.CS_HERO_STAR_LEVELUP,function(c,e)local f=b.hero_star_level or 0 local j=b.hero_star_pos or 0 if c==true then local m=g.databaseManager.heroDestintyReader:getHeroDestinyPosById(l)if g.heroConst.HERO_STAR_MAX==j and 1==m then f=f+1 end b:setStarLevel(m,f)h=h+1 else local n=a:getStarUpCost(l,d)b:addStarFailReward(n)i=i+1 end k()end,{b.hid},true)end k()end
function onAutoStarLevelUpResponse(a,b,c,d,e,f)if b then local h=d.hero_star_level or 0 local i=d.hero_star_pos or 0 local j=b.curPos local k=b.curLevel local l=0 d:setStarLevel(j,k)local m=0 if k>h then m=(k*g.heroConst.HERO_STAR_MAX+j)-(h*g.heroConst.HERO_STAR_MAX+i)else m=j-i end local n=b.failPos or{}for o,p in pairs(n)do local q=p[1]local r=p[2]local s=a:getStarIdByHeroAndPos(d,q)local t=a:getStarUpCost(s,r-1)d:addStarFailReward(t)l=l+1 end if m<=0 then AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_STAR_FAILED)g.alertSuspend:showAlert(lang"hero_star_light_fail")else if f then local u={}u.add_ji=m u.fail_times=l f(u)end end else AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_STAR_FAILED)g.alertSuspend:showAlert(lang"hero_star_light_fail")end end
function sendStarlevelUpToMaxRequest(a,b,c,d,e,f,h)if a._inStarLoop then return end local i=g.databaseManager_TM.currentConfigReader:getConfig()local j=i.heroDetail_star_level local k=i.heroDetail_star_viplevel if g.mainData_TM.userdata.level<j and g.mainData_TM.userdata.vip<k then g.alertSuspend:showAlert(string.format(lang"translate_256",j,k))return end if not a:checkHeroCanUpStar(b,c,d,true)then return end if f then f()end if tonumber(g.mainData_TM.userdata.level or 0)>=75 or tonumber(g.mainData_TM.userdata.vip or 0)>=7 then g.network:sendMsg("tmHerostar.levelUpToMax",function(d,f)a:onStarlevelUpToMaxRequest(d,f,b,c,e,h)end,{b.hid})return end if a._inStarLoop then return end a._inStarLoop=true a._origSendNote=a._origSendNote or _G.sendNotification local l=a._origSendNote _G.sendNotification=function(b,c)if a._inStarLoop and(b==g.noteConst_TM.BAG_DATA_CHANGE or b==g.noteConst.BAG_DATA_CHANGE)then return end return l(b,c)end local m=0 local n=0 local o=0 local p=b.hero_star_level or 0 local function q()o=o+1 local c=(b.hero_star_pos or 0)+1 local d=b.hero_star_level or 0 if c>g.heroConst.HERO_STAR_MAX then c=1 else d=math.max(d-1,0)end local f=a:getStarIdByHeroAndPos(b,c)local i=(m>0 and(b.hero_star_pos or 0)==g.heroConst.HERO_STAR_MAX and(b.hero_star_level or 0)>p)if o>50 or i or not a:checkHeroCanUpStar(b,f,d,false,false)then a._inStarLoop=false _G.sendNotification=l l(g.noteConst_TM.BAG_DATA_CHANGE)if h then h()end if m<=0 then AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_STAR_FAILED)g.alertSuspend:showAlert(lang"hero_star_light_fail")elseif e then e{add_ji=m,fail_times=n}end return end g.network:sendMsg(g.netConst_TM.CS_HERO_STAR_LEVELUP,function(c,e)local h=b.hero_star_level or 0 local i=b.hero_star_pos or 0 if c==true then local j=g.databaseManager.heroDestintyReader:getHeroDestinyPosById(f)if g.heroConst.HERO_STAR_MAX==i and 1==j then h=h+1 end b:setStarLevel(j,h)m=m+1 else local k=a:getStarUpCost(f,d)b:addStarFailReward(k)n=n+1 end q()end,{b.hid},true)end q()end
function onStarlevelUpToMaxRequest(a,b,c,d,e,f,g)if g then g()end a:onAutoStarLevelUpResponse(b,c,d,e,f)end
function sendGetHeroEvaluate(a,b,c)g.network:sendMsg("tmEvaluate.getHeroEvaluate",function(b,d)a:onGetHeroEvaluate(b,d,c)end,{b})end
_B(_M,"onGetHeroEvaluate",1531)
function sendDoEvaluate(a,b,c,d)g.network:sendMsg("tmEvaluate.doEvaluate",function(b,e)a:onDoEvaluate(b,e,d,c)end,{b,c})end
function onDoEvaluate(a,b,c,d,e)local f=b local h={message=e,sender_uid=g.mainData_TM.userdata.uid,sender_uname=g.mainData_TM.userdata.uname,sender_utid=g.mainData_TM.userdata.utid}local i={eid=f,praise=0,negative=0,va_message=h}if d then d(i)end end
function sendEvaluatePraise(a,b,c)g.network:sendMsg("tmEvaluate.praise",function(b,d)a:onEvaluatePraise(b,d,c)end,{b})end
_B(_M,"onEvaluatePraise",2330)
function sendEvaluateNegative(a,b,c)g.network:sendMsg("tmEvaluate.negative",function(b,d)a:onEvaluateNegative(b,d,c)end,{b})end
_B(_M,"onEvaluateNegative",2330)
function isHeroCanUpgrade(a,b,c)if a:checkHeroUpgradeLevelLimit(b,c)==false then return false end local d=#b.record.hero_upgrade_ids local e=b.upgrade_level local f=e+1 local h=b.record.hero_upgrade_ids[f]if e>=d then return false end local i=g.databaseManager_TM.heroUpgradeReader:getRowById(h)for j,k in ipairs(i.upgrade_item_cost)do local l,m=k[1],k[2]if m>g.mainData_TM.bagData:getNumByTempId(l)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=l})end return false end end for n,o in ipairs(i.upgrade_new_item_id)do local p,q=o[1],o[2]if q>g.mainData_TM.bagData:getNumByTempId(p)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=p})end return false end end if#i.upgrade_hero_cost>0 then local r,s=i.upgrade_hero_cost[1][1],i.upgrade_hero_cost[1][2]if s>g.mainData_TM.herosData:getProgressHeroNum(r)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="hero",data=r})end return false end end return true end
function sendHeroUpgrade(a,b,c)g.network:sendMsg("tmHero.upgrade",function(d,e)a:onHeroUpgrade(d,e,b,c)end,{b.hid})end
function onHeroUpgrade(a,b,c,d,e)local f=#d.record.hero_upgrade_ids local h=d.upgrade_level local i=h+1 local j=d.record.hero_upgrade_ids[i]local k=g.databaseManager_TM.heroUpgradeReader:getRowById(j)d:setUpgradeLevel(h+1)local l if h+1>=f then l=d.record.upgrade_new_hero_id end if l then d:upgradeChangeHtid(l)end g.mainData_TM.herosData:delHeroInfo(b.delHeroHids)if e then e(l)end sendNotification(g.noteConst_TM.HERO_UPGRADE_OK)end
function isCanEnterHeroUpgrade(a,b,c)if b==nil then return false end if b.isProtagonist then end if g.mainData_TM.userdata.level<a.upgrade_open_lv then if c then g.alertSuspend:showAlert(string.format(lang"translate_876",a.upgrade_open_lv))end return false end return true end
function checkHeroUpgradeLevelLimit(a,b,c)local d=a.upgrade_limit local e=b.quality if d and d[e]then if g.mainData_TM.userdata.level<a.upgrade_open_lv then if c then g.alertSuspend:showAlert(string.format(lang"translate_876",a.upgrade_open_lv))end return false end local f=(b.upgrade_level+1)local h=d[e][f]if h then if b.level<h[1]then if c then g.alertSuspend:showAlert(string.format(lang"translate_877",h[1]))end return false end if b.evolve_level<h[2]then if c then g.alertSuspend:showAlert(string.format(lang"translate_878",h[2]))end return false end end return true end return false end
function checkOpenWash(a,b)return b.upgrade_level>=a.hero_wash_open[1]and b:getQuality()>=6 end
function checkWashCost(a,b,c,d)local e local f if c==1 then if b==1 then e=a.heroWashConfig.wash_use[1]f=a.heroWashConfig.use_item[1]else e=a.heroWashConfig.wash_use2[1]f=a.heroWashConfig["use_item"..b][1]end else if b==1 then e=a.heroWashConfig.use_gold[1]else e=a.heroWashConfig["use_gold"..b][1]end end if c==1 then if g.mainData_TM.bagData:getNumByTempId(f[2])>=f[3]then return true,"use_item"else if b>2 or g.spendManager_TM:checkIsEnoughByInfo(e[1],e[3],d)==false then if b>2 and d then g.alertSuspend:showAlert(lang"arm_advance_less_items")end return false else return true,"use_res"end end else if b>2 then local h=g.mainData.heroWashData:getHeroWashWashTime(b)local i=tonumber(g.mainData_TM.userdata.vip or 0)local j=g.databaseManager.vipReader:getHeroHighWashGoldTimes(i)if j[b-2]<=h then if i<g.databaseManager.vipReader:getMaxVipLevel()then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"translate_2836",tip2=lang"translate_2837"})return false elseif d then g.alertSuspend:showAlert(lang"translate_2838")end return false end end if g.spendManager_TM:checkIsEnoughByInfo(e[1],e[3],d)==false then return false else return true,"use_res"end end end
is_close_heroWashAutoAlert=true
function sendOneKeyWash(a,b,c,d,e,f)local h,i=a:checkWashCost(c,e,true)if h==false then return end g.network:sendMsg("tmWash.oneKeyWash",function(d,h)if c>2 then local i=a.heroWashConfig.get_lucky_value[c-2]g.mainData.heroWashData:addHeroWashLuckyNum(c,i*d.washNum)if e==2 then g.mainData.heroWashData:addHeroWashTime(c,d.washNum)end end a:onOneKeyWash(d,h,b,c,f)end,{b.hid,c-1,d,e-1})end
function onOneKeyWash(a,b,c,d,e,f)local h=b.lastWashId local i=b.washNum local j={}for k,l in pairs(b.cost)do local m,n=next(l)local o={tonumber(k),tonumber(m),tonumber(n)}table.insert(j,o)if o[1]~=4 then g.spendManager_TM:spendByInfo(o[1],o[3])end end b.cost=j d:setLastWashId(e,h)d:addWashCount(e)if f then f(b)end end
function sendDoWash(a,b,c,d,e)local f,h=a:checkWashCost(c,d,true)if f==false then return end g.network:sendMsg("tmWash.doWash",function(f,g)a:onDoWash(f,g,b,c,e,h,d)end,{b.hid,c-1,d-1})end
function onDoWash(a,b,c,d,e,f,h,i)if h=="use_res"then local j local k if i==1 then k="wash_use"else k="use_gold"if e>2 then g.mainData.heroWashData:addHeroWashTime(e)end end if e==1 then j=a.heroWashConfig[k][1]else j=a.heroWashConfig[k..e][1]end g.spendManager_TM:spendByInfo(j[1],j[3])end if e>2 then local l=a.heroWashConfig.get_lucky_value[e-2]g.mainData.heroWashData:addHeroWashLuckyNum(e,l)end d:setLastWashId(e,b)d:addWashCount(e)if f then f()end end
function sendWashSave(a,b,c,d)g.network:sendMsg("tmWash.save",function(e,f)a:onWashSave(e,f,b,c,d)end,{b.hid,c-1})end
function onWashSave(a,b,c,d,e,f)d:saveWashId(e)if f then f()end end
function sendWashCancel(a,b,c,d)g.network:sendMsg("tmWash.cancel",function(e,f)a:onWashCancel(e,f,b,c,d)end,{b.hid,c-1})end
function onWashCancel(a,b,c,d,e,f)d:setLastWashId(e,nil)if f then f()end end
function isCanTransferWash(a,b,c)for d=1,4 do local e=b:getLastWashId(d)if e then if c then g.alertSuspend:showAlert(lang"translate_905")end return false end end return true end
function checkWashToHeroInfo(a,b,c)if not b then if c then g.alertSuspend:showAlert(lang"translate_881")end return false end for d=1,4 do local e=b:getLastWashId(d)if e then if c then g.alertSuspend:showAlert(lang"translate_905")end return false end end return true end
wash_toHeroInfo_temp=nil wash_toHeroInfo=nil
function sendTransferWash(a,b,c,d,e)if a:isCanTransferWash(b,true)==false then return end if a:checkWashToHeroInfo(c,true)==false then return end if#d==0 then g.alertSuspend:showAlert(lang"translate_882")return end for f,h in ipairs(d)do local i=b:getWashId(h)if not b:getWashId(h)and not c:getWashId(h)then g.alertSuspend:showAlert(string.format(lang"translate_906",h))return end end local j=a.heroWashConfig.translate_use[1]if g.spendManager_TM:checkIsEnoughByInfo(j[1],j[3]*#d,true)==false then return end local k={}for l,m in ipairs(d)do k[l]=m-1 end g.network:sendMsg("tmWash.transferWash",function(f,g)a:onTransferWash(f,g,b,c,d,e)end,{b.hid,c.hid,k})end
function onTransferWash(a,b,c,d,e,f,h)local i=a.heroWashConfig.translate_use[1]g.spendManager_TM:spendByInfo(i[1],i[3]*#f)for j,k in ipairs(f)do local l=d:getWashId(k)local m=e:getWashId(k)d:setWashId(k,m)e:setWashId(k,l)end if h then h()end sendNotification(g.noteConst_TM.HERO_WASH_TRANSFER_OK)end
_B(_M,"isLuckyEnough",4228)
function heroWashGetBox(a,b,c,d,e)local f=a.heroWashConfig["lucky_reward_limit"..c][d]local h=g.mainData.heroWashData:getHeroWashLuckyNum(c)local i=g.mainData.heroWashData:getHeroWashBoxStatus(c)[d]if i then g.alertSuspend:showAlert(lang"translate_2839")return false elseif h<f then g.alertSuspend:showAlert(lang"translate_2840")return false elseif b:getLastWashId(c)then g.alertSuspend:showAlert(lang"translate_860")return false end g.network:sendMsg(g.netConst_TM.CS_HERO_WASH_GETBOX,function(f,g)a:onHeroWashGetBox(f,g,b,c,d,e)end,{c-1,d-1,b.hid})end
_B(_M,"onHeroWashGetBox",6993)
function sendLock(a,b,c)g.network:sendMsg("tmHero.lock",function(d,e)a:onLock(d,e,b,c)end,{b.hid})end
function onLock(a,b,c,d,e)d.is_lock=1 g.alertSuspend:showAlert(lang"zyl_3")if e then e()end end
function sendUnLock(a,b,c)g.network:sendMsg("tmHero.unLock",function(d,e)a:onUnLock(d,e,b,c)end,{b.hid})end
function onUnLock(a,b,c,d,e)d.is_lock=0 g.alertSuspend:showAlert(lang"zyl_4")if e then e()end end
function isCanAwake(a,b,c)if b.quality<6 then return false end if b:isAwakeMax()then if c then g.alertSuspend:showAlert(lang"translate_972")end return false end local d=b:getAwakeLimit()if d then if d[1]>b.evolve_level then if c then g.alertSuspend:showAlert(string.format(lang"translate_973",d[1]))end return false end if d[2]>b.level then if c then g.alertSuspend:showAlert(string.format(lang"translate_974",d[2]))end return false end end local e=b.awake_level_index+1 local f=b.record.awake_item_cost[e]local h,i=f[1],f[2]if i>g.mainData_TM.bagData:getNumByTempId(h)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=h})end return false end if b.record.awake_new_item_id and#b.record.awake_new_item_id>0 then local j=b.record.awake_new_item_id[e]local k,l=j[1],j[2]if l>g.mainData_TM.bagData:getNumByTempId(k)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=k})end return false end end if#b.record.awake_hero_cost>0 then local m=b.record.awake_hero_cost[e]local n,o=m[1],m[2]if o>g.mainData_TM.herosData:getProgressHeroNum(n)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="hero",data=n})end return false end end return true end
function sendAwake(a,b,c)g.network:sendMsg("tmHero.awake",function(d,e)a:onHeroAwake(d,e,b,c)end,{b.hid})end
function onHeroAwake(a,b,c,d,e)g.mainData_TM.herosData:delHeroInfo(b.delHeroHids)d:awakeLevelUp()if e then e()end end
function onAcceptUpGold(a,b,c)if not b:isCanUpGold()then g.alertSuspend:showAlert(lang"translate_1743")return end local d=g.mainData_TM.userdata.currentConfig.hero_gold_limit if b.awake_rank<d[1]then g.alertSuspend:showAlert(string.format(lang"translate_1794",d[1]))return end if b.upgrade_level<d[2]then g.alertSuspend:showAlert(string.format(lang"translate_1745",5))return end g.network:sendMsg("tmHeroGold.activateTask",function(a,d)AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)g.alertSuspend:showAlert(lang"translate_1746")b.gold_status=1 if c then c()end end,{b.hid})end
function isCanUpGold(a,b,c)if not b:isCanUpGold()then if c then g.alertSuspend:showAlert(lang"translate_1743")end return false end if b:isGoldMax()then if c then g.alertSuspend:showAlert(lang"translate_1747")end return false end local d=g.mainData_TM.userdata.currentConfig.hero_gold_limit if b.awake_rank<d[1]then if c then g.alertSuspend:showAlert(string.format(lang"translate_1795",d[1]))end return false end if b.upgrade_level<d[2]then if c then g.alertSuspend:showAlert(string.format(lang"translate_1749",d[2]))end return false end local e=b.gold_level_index+1 local f=b.record.gold_data_id[e]if f then local h=g.databaseManager_TM.heroGoldUpReader:getRowById(f)local i=h.cost1 or{}for j,k in pairs(i)do if k[1]==g.priceTypeConst.ITEM then if k[3]>g.mainData_TM.bagData:getNumByTempId(k[2])then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=k[2]})end return false end else if not g.costManager:isCostEnough(k,c)then return false end end end local l=h.cost2 or{}for m,n in pairs(l)do if n[3]>g.mainData_TM.bagData:getNumByTempId(n[2])then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=n[2]})end return false end end local o=h.progress_level local p=h.break_level local q=h.jewel_star if o then if b.evolve_level<o then if c then g.alertSuspend:showAlert(string.format(lang"translate_1754",o))end return false end end if p then if b.upgrade_level<p then if c then g.alertSuspend:showAlert(string.format(lang"translate_1755",p))end return false end end if q then if not b.formationPos then if c then g.alertSuspend:showAlert(lang"translate_1756")end return false end local r=b.record.awake_arm if r then local s=g.mainData_TM.heroFormationData:getArmInfo(b.formationPos)local t=s:getArm(7)if not t then if c then g.alertSuspend:showAlert(lang"translate_1757")end return false end local u=false for v,w in pairs(r)do if t.dbItem.id==w then u=true break end end if not u then if c then g.alertSuspend:showAlert(lang"translate_1758")end return false end if t.star_level<q then if c then g.alertSuspend:showAlert(string.format(lang"translate_1759",q))end return false end end end end return true end
function isCanUpDarkGold(a,b,c)if not b:isCanUpDarkGold()then if c then g.alertSuspend:showAlert(lang"translate_2322")end return false end if not b:isGoldMax()then if c then g.alertSuspend:showAlert(lang"translate_2323")end return false end if b:isDarkGoldMax()then if c then g.alertSuspend:showAlert(lang"translate_2324")end return false end local d if b.isProtagonist then d=g.databaseManager_TM.protagonistDarkGoldUpReader else d=g.databaseManager_TM.heroDarkGoldUpReader end local e=d:getRowById(b.darkGold_level_index+1).progress_level if e>b.evolve_level then if c then g.alertSuspend:showAlert(string.format(lang"translate_2325",e))end return false end local f=b.darkGold_level_index+1 local h=f if h then local i if b.isProtagonist then i=g.databaseManager_TM.protagonistDarkGoldUpReader:getRowById(h)else i=g.databaseManager_TM.heroDarkGoldUpReader:getRowById(h)end local j=i.cost1 or{}for k,l in pairs(j)do if l[1]==g.priceTypeConst.ITEM then if l[3]>g.mainData_TM.bagData:getNumByTempId(l[2])then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=l[2]})end return false end else if not g.costManager:isCostEnough(l,c)then return false end end end local m=i.cost2 or{}for n,o in pairs(m)do if o[3]>g.mainData_TM.bagData:getNumByTempId(o[2])then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=o[2]})end return false end end end return true end
function isCanUpPurpleGold(a,b,c)if not b:isCanUpPurpleGold()then if c then g.alertSuspend:showAlert(lang"translate_2697")end return false end if not b:isDarkGoldMax()then if c then g.alertSuspend:showAlert(lang"translate_2698")end return false end if b:isPurpleGoldMax()then if c then g.alertSuspend:showAlert(lang"translate_2699")end return false end local d=g.databaseManager_TM.heroPurpleGoldUpReader local e=d:getRowById(b.purpleGold_level_index+1).progress_level if e>b.evolve_level then if c then g.alertSuspend:showAlert(string.format(lang"translate_2700",e))end return false end local f=b.purpleGold_level_index+1 local h=f if h then local i=g.databaseManager_TM.heroPurpleGoldUpReader:getRowById(h)local j=i.cost1 or{}for k,l in pairs(j)do if l[1]==g.priceTypeConst.ITEM then if l[3]>g.mainData_TM.bagData:getNumByTempId(l[2])then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=l[2]})end return false end else if not g.costManager:isCostEnough(l,c)then return false end end end local m=i.cost2 or{}for n,o in pairs(m)do if o[3]>g.mainData_TM.bagData:getNumByTempId(o[2])then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=o[2]})end return false end end end return true end
function sendUpGold(a,b,c)if a:isCanUpGold(b,true)then g.network:sendMsg("tmHeroGold.receiveTask",function(d,e)a:onHeroUpGold(d,b,c)end,{b.hid})return true end end
function sendUpGoldQuick(a,b,c)if a:isCanUpGold(b,true)then g.network:sendMsg("tmHeroGold.oneKeyGold",function(d,e)a:onHeroUpGoldQuick(d,b,c)end,{b.hid})return true end end
function sendUpDarkGold(a,b,c)if a:isCanUpDarkGold(b,true)then g.network:sendMsg("tmDarkGold.promote",function(d,e)a:onHeroUpDarkGold(d,b,c)end,{b.hid})return true end end
function sendUpDarkGoldQuick(a,b,c)if a:isCanUpDarkGold(b,true)then g.network:sendMsg("tmDarkGold.oneKeyDarkGold",function(d,e)a:onHeroUpDarkGoldQuick(d,b,c)end,{b.hid})return true end end
function sendUpPurpleGold(a,b,c)if a:isCanUpPurpleGold(b,true)then g.network:sendMsg("tmPurpleGold.promote",function(d,e)a:onHeroUpPurpleGold(d,b,c)end,{b.hid})return true end end
function sendUpPurpleGoldQuick(a,b,c)if a:isCanUpPurpleGold(b,true)then g.network:sendMsg("tmPurpleGold.oneKeyPurpleGold",function(d,e)a:onHeroUpPurpleGoldQuick(d,b,c)end,{b.hid})return true end end
function onHeroUpGold(a,b,c,d)if b=="ok"then c:goldLevelUp()if d then d()end end end
function onHeroUpGoldQuick(a,b,c,d)if b then c:goldLevelUpQuick(b.hero_gold_rank,b.hero_gold_level)if d then d()end end end
function onHeroUpDarkGold(a,b,c,d)if b=="ok"then c:darkGoldLevelUp()if d then d()end end end
function onHeroUpDarkGoldQuick(a,b,c,d)if b then c:darkGoldLevelUpQuick(b.hero_dark_gold_rank,b.hero_dark_gold_level)if d then d()end end end
function onHeroUpPurpleGold(a,b,c,d)if b=="ok"then c:purpleGoldLevelUp()if d then d()end end end
function onHeroUpPurpleGoldQuick(a,b,c,d)if b then c:purpleGoldLevelUpQuick(b.hero_purple_gold_rank,b.hero_purple_gold_level)if d then d()end end end
function sendToColorGold(a,b,c)if a:isCanToColorGold(b,true)==false then return end local d=function()g.network:sendMsg("tmColorGold.promote",function(d,e)a:onToColorGold(d,e,b,c)end,{b.hid})end local e=g.mainData_TM.userdata.currentConfig.hero_colorGold_number local f=b:getNextColorGoldRankAndLevel()d()return true end
function sendToColorGoldQuick(a,b,c)if a:isCanToColorGold(b,true)==false then return end local d=function()g.network:sendMsg("tmColorGold.oneKeyPromote",function(d,e)a:onToColorGoldQuick(d,e,b,c)end,{b.hid})end d()return true end
function isCanToColorGold(a,b,c)local d=b.record.hero_colorGold_open if not d or d~=1 then if c then g.alertSuspend:showAlert(lang"translate_3157")end return false end if b:isColorGoldMax()then if c then g.alertSuspend:showAlert(lang"translate_3158")end return false end if not b:isPurpleGoldMax()then if c then g.alertSuspend:showAlert(string.format(lang"translate_3159"))end return false end local e=b.colorGold_level_attr_index+1 local f=g.databaseManager_TM.heroColorGoldUpReader:getRowById(e)local h=f.progress_level if b.evolve_level<h then if c then g.alertSuspend:showAlert(string.format(lang"translate_3160",h))end return false end if b.record.hero_colorGold_open2==1 and b.record.hero_colorGold_open3<e then if c then g.alertSuspend:showAlert(lang"translate_2673")end return false end local i=f.cost1[1]or{}local j=i[2]local k=i[3]i=f.cost2[1]or{}local l=i[2]local m=i[3]if j then local n=j local o=k if o>0 and o>g.mainData_TM.bagData:getNumByTempId(n)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=n})end return false end end if l then local p=l local q=m if q>0 and q>g.mainData_TM.bagData:getNumByTempId(p)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=p})end return false end end return true end
function isCanEnterColorGold(a,b,c)local d=b.dbItem.colorGold_open if not d or d~=1 then if c then g.alertSuspend:showAlert(lang"translate_3157")end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then if c then g.alertSuspend:showAlert(string.format(lang"translate_3161"))end return false end return true end
function onToColorGold(a,b,c,d,e)if b=="ok"then d:colorGoldLevelUp()if e then e()end end end
function onToColorGoldQuick(a,b,c,d,e)if b then d:colorGoldLevelUpQuick(b.color_gold_rank,b.color_gold_level)if e then e()end end end
function resetColorGoldGift(a,b,c)local d=g.mainData_TM.userdata.currentConfig.colorgold_reset if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.COPPER,d or 0,true)then return false end g.network:sendMsg("tmColorGold.resetHeroColorGoldGift",function(d,e)a:onResetColorGoldGift(b,c)end,{b.hid})end
function onResetColorGoldGift(a,b,c)local d=g.mainData_TM.userdata.currentConfig.colorgold_reset g.spendManager_TM:spendByInfo(g.priceTypeConst.COPPER,d)b.colorGoldRoute=0 b.colorGoldGifts={}b._colorGoldGiftPointUsed=0 b.heroAttrInfo:updateColorGoldGiftMap()b.heroAttrInfo:setCalculateFlag()b.heroAttrInfo:_calculateAttr()g.mainData_TM.heroFormationData:calculateAttrGiftAddAll()sendNotification(g.noteConst_TM.COLOR_GOLD_GIFT_CHANGE)if c then c()end end
function addColorGoldGift(a,b,c,d)if a:isCanAddColorGoldGift(b,c)==false then return end g.network:sendMsg("tmColorGold.addHeroColorGoldGift",function(e,f)a:onAddColorGoldGift(b,c,d)end,{b.hid,c})end
_BT(_M,"onAddColorGoldGift",7041)
function isCanAddColorGoldGift(a,b,c,d)local e=g.databaseManager_TM.heroColorGoldGiftReader:getRowById(c)if b.colorGoldGifts[c]and b.colorGoldGifts[c]>=e.level then return false,lang"translate_3140"end if b.colorGold_rank<e.limit then return false,lang"translate_3141"..e.limit end local f=false for h,i in ipairs(e.gift_limit)do if b.colorGoldGifts[i]and b.colorGoldGifts[i]>0 then f=true end end if not f and next(e.gift_limit)then return false,lang"translate_3142"end if b._colorGoldGiftPointUsed<(e.gift_point_limit or 0)then return false,lang"translate_3143"..e.gift_point_limit end for j,k in ipairs(e.limitgift)do if b.colorGoldGifts[k]and b.colorGoldGifts[k]>0 then return false,lang"translate_3144"end end local l=e.cost[(b.colorGoldGifts[c]or 0)+1]if l+b._colorGoldGiftPointUsed>(b._colorGoldGiftPoint or 0)then return false,lang"translate_3126"end return true end
_B(_M,"isColorGoldGiftRedPoint",3951)
_BT(_M,"getFormationColorGoldGiftNum",5667)
function sendToTrayGold(a,b,c)if a:isCanToTrayGold(b,true)==false then return end local d=function()g.network:sendMsg("tmNirvanaGold.promote",function(d,e)a:onToTrayGold(d,e,b,c)end,{b.hid})end local e=g.mainData_TM.userdata.currentConfig.hero_trayGold_number local f=b:getNextTrayGoldRankAndLevel()if b.isProtagonist and e[1]==f then g.alertManager:showAlert(lang"translate_4215",d,lang"friend_18")return else d()end return true end
function isCanToTrayGold(a,b,c)local d=b.record.hero_trayGold_open if not d or d~=1 then if c then g.alertSuspend:showAlert(lang"translate_3744")end return false end if b:isTrayGoldMax()then if c then g.alertSuspend:showAlert(lang"translate_3745")end return false end if not b:isColorGoldMax()then if c then g.alertSuspend:showAlert(string.format(lang"translate_3746"))end return false end local e=b.trayGold_level_attr_index+1 local f=g.databaseManager_TM.heroTrayGoldUpReader:getRowById(e)local h=f.progress_level if b.evolve_level<h then if c then g.alertSuspend:showAlert(string.format(lang"translate_3747",h))end return false end if b.record.hero_trayGold_open2==1 and b.record.hero_trayGold_open3<e then if c then g.alertSuspend:showAlert(lang"translate_2673")end return false end local i=f.cost1[1]or{}local j=i[2]local k=i[3]i=f.cost2[1]or{}local l=i[2]local m=i[3]if j then local n=j local o=k if o>0 and o>g.mainData_TM.bagData:getNumByTempId(n)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=n})end return false end end if l then local p=l local q=m if q>0 and q>g.mainData_TM.bagData:getNumByTempId(p)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=p})end return false end end return true end
function isCanEnterTrayGold(a,b,c)local d=b.dbItem.trayGold_open if not d or d~=1 then if c then g.alertSuspend:showAlert(lang"translate_3744")end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then if c then g.alertSuspend:showAlert(string.format(lang"translate_3748"))end return false end return true end
function onToTrayGold(a,b,c,d,e)if b=="ok"then d:trayGoldLevelUp()if e then e()end d.heroAttrInfo:_caculateTrayGoldAttrAllMap()end end
function resetTrayGoldGift(a,b,c)local d=g.mainData_TM.userdata.currentConfig.trayGold_reset if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then return false end g.network:sendMsg("tmNirvanaGold.resetHeroNirvanaGoldGift",function(d,e)a:onResetTrayGoldGift(b,c)end,{b.hid})end
_BT(_M,"onResetTrayGoldGift",6769)
function addTrayGoldGift(a,b,c,d)if a:isCanAddTrayGoldGift(b,c)==false then return end g.network:sendMsg("tmNirvanaGold.addHeroNirvanaGoldGift",function(e,f)a:onAddTrayGoldGift(b,c,d)end,{b.hid,c})end
_BT(_M,"onAddTrayGoldGift",7043)
function isCanAddTrayGoldGift(a,b,c,d)local e=g.databaseManager_TM.heroTrayGoldGiftReader:getRowById(c)if b.trayGoldGifts[c]and b.trayGoldGifts[c]>=e.level then return false,lang"translate_3140"end if b.trayGold_rank<e.limit then return false,lang"translate_3749"..e.limit end local f=false for h,i in ipairs(e.gift_limit)do if b.trayGoldGifts[i]and b.trayGoldGifts[i]>0 then f=true end end if not f and next(e.gift_limit)then return false,lang"translate_3142"end if b._trayGoldGiftPointUsed<(e.gift_point_limit or 0)then return false,lang"translate_3143"..e.gift_point_limit end for j,k in ipairs(e.limitgift)do if b.trayGoldGifts[k]and b.trayGoldGifts[k]>0 then return false,lang"translate_3144"end end local l=e.cost[(b.trayGoldGifts[c]or 0)+1]if l+b._trayGoldGiftPointUsed>(b._trayGoldGiftPoint or 0)then return false,lang"translate_3126"end return true end
_B(_M,"isTrayGoldGiftRedPoint",3953)
_BT(_M,"getFormationTrayGoldGiftNum",5669)
function sendToGildGold(a,b,c)if a:isCanToGildGold(b,true)==false then return end local d=function()g.network:sendMsg("tmGildGold.promote",function(d,e)a:onToGildGold(d,e,b,c)end,{b.hid})end local e=g.mainData_TM.userdata.currentConfig.hero_gildGold_number local f=b:getNextGildGoldRankAndLevel()if b.isProtagonist and e[1]==f then g.alertManager:showAlert(lang"translate_4252",d,lang"friend_18")return else d()end return true end
function isCanToGildGold(a,b,c)local d=b.record.hero_gildGold_open if not d or d~=1 then if c then g.alertSuspend:showAlert(lang"translate_4253")end return false end if b:isGildGoldMax()then if c then g.alertSuspend:showAlert(lang"translate_4254")end return false end if not b:isTrayGoldMax()then if c then g.alertSuspend:showAlert(string.format(lang"translate_4255"))end return false end local e=b.gildGold_level_attr_index+1 local f=g.databaseManager_TM.heroGildGoldUpReader:getRowById(e)local h=f.progress_level if b.evolve_level<h then if c then g.alertSuspend:showAlert(string.format(lang"translate_4256",h))end return false end if b.record.hero_gildGold_open2==1 and b.record.hero_gildGold_open3<e then if c then g.alertSuspend:showAlert(lang"translate_2673")end return false end local i=f.cost1[1]or{}local j=i[2]local k=i[3]i=f.cost2[1]or{}local l=i[2]local m=i[3]if j then local n=j local o=k if o>0 and o>g.mainData_TM.bagData:getNumByTempId(n)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=n})end return false end end if l then local p=l local q=m if q>0 and q>g.mainData_TM.bagData:getNumByTempId(p)then if c then g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=p})end return false end end return true end
function isCanEnterGildGold(a,b,c)local d=b.dbItem.gildGold_open if not d or d~=1 then if c then g.alertSuspend:showAlert(lang"translate_4253")end return false end if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then if c then g.alertSuspend:showAlert(string.format(lang"translate_4257"))end return false end return true end
function onToGildGold(a,b,c,d,e)if b=="ok"then d:gildGoldLevelUp()if e then e()end d.heroAttrInfo:_caculateGildGoldAttrAllMap()end end
function resetGildGoldGift(a,b,c)local d=g.mainData_TM.userdata.currentConfig.gildGold_reset if not g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d or 0,true)then return false end g.network:sendMsg("tmGildGold.resetHeroGildGoldGift",function(d,e)a:onResetGildGoldGift(b,c)end,{b.hid})end
_BT(_M,"onResetGildGoldGift",6768)
function addGildGoldGift(a,b,c,d)if a:isCanAddGildGoldGift(b,c)==false then return end g.network:sendMsg("tmGildGold.addHeroGildGoldGift",function(e,f)a:onAddGildGoldGift(b,c,d)end,{b.hid,c})end
_BT(_M,"onAddGildGoldGift",7042)
function isCanAddGildGoldGift(a,b,c,d)local e=g.databaseManager_TM.heroGildGoldGiftReader:getRowById(c)if b.gildGoldGifts[c]and b.gildGoldGifts[c]>=e.level then return false,lang"translate_3140"end if b.gildGold_rank<e.limit then return false,lang"translate_4258"..e.limit end local f=false for h,i in ipairs(e.gift_limit)do if b.gildGoldGifts[i]and b.gildGoldGifts[i]>0 then f=true end end if not f and next(e.gift_limit)then return false,lang"translate_3142"end if b._gildGoldGiftPointUsed<(e.gift_point_limit or 0)then return false,lang"translate_3143"..e.gift_point_limit end for j,k in ipairs(e.limitgift)do if b.gildGoldGifts[k]and b.gildGoldGifts[k]>0 then return false,lang"translate_3144"end end local l=e.cost[(b.gildGoldGifts[c]or 0)+1]if l+b._gildGoldGiftPointUsed>(b._gildGoldGiftPoint or 0)then return false,lang"translate_3126"end return true end
_B(_M,"isGildGoldGiftRedPoint",3952)
_BT(_M,"getFormationGildGoldGiftNum",5668)
function getGuideName(a)return"HeroProxy"end
_B(_M,"guideProcess",1592,"guideClear",2226) end)
_R("game/game_TM/modules_TM/hero/HeroUtil",function(...) module(...,seeall("lib.Class"),_PS)
function sortHeroInfo(a,b)
local c=a[1]
local d=b[1]
local e=a[2]
local f=b[2]
if(e==f)then
if(c["record"]["init_quality"]==d["record"]["init_quality"])then
if(c["evolve_level"]==d["evolve_level"])then
if(c["level"]==d["level"])then
if(c["hid"]>d["hid"])then
return true
else
return false
end
else return c["level"]>d["level"]end
else return c["evolve_level"]>d["evolve_level"]end
else return c["record"]["init_quality"]>d["record"]["init_quality"]end
else return e>f end
end
function getFormationAddUnionNum(a,b,c,d,e)
local f=0
local h={}
for i,j in pairs(b)do
h[j]=true
end
for k,l in pairs(c)do
h[l]=true
end
for m,n in pairs(e)do
local o=g.databaseManager_TM.heroReader:getRowById(n)
for p,q in ipairs(o["union_hero_id"])do
local r=true
local s={}
local t=g.databaseManager_TM.heroUnionReader:getRowById(q)
if t["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then
local u=0
for v,w in ipairs(t["condition_ids"])do
s[w]=true
if h[w]then
u=u+1
end
end
if u>=t["condition_num"]then
if s[d]or t["group_user_id"]==d then
f=f+1
end
end
else
for x,y in ipairs(t["use_ids"])do
local z=h[y]or false
s[y]=true
if(z==false)then
r=false
break
end
end
if(r==true)then
if(s[d])then
f=f+1
end
end
end
end
end
return f
end
function getParinerAddUnionNum(a,b,c,d,e)return a:getFormationAddUnionNum(b,c,d,e)end
function getHeroUnionState(a,b,c)
c=c or g.mainData_TM.heroFormationData.unionMap
if b["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then
if not c[b["group_user_id"]]then
return false
end
local d=0
for e,f in ipairs(b["condition_ids"])do
if c[f]then
d=d+1
end
end
if d<b["condition_num"]then
return false
end
else
for h,i in ipairs(b["use_ids"])do
local j=c[i]or false
if(j==false)then
return false
end
end
end
return true
end
function getArmUnionState(a,b,c)
if(c==nil)then
return false
end
for d,e in ipairs(b["use_ids"])do
local f,h=g.mainData_TM.heroFormationData:isFormationPosHaveArm(c,e)
if(f==true)then
if(h["type"]==9)then
local i=g.mainData_TM.heroFormationData:getHeroInfo(c)
local j=i:getArmUnionIndex(b["id"])
if(h:isCanActivateUnion(j))then
return true
end
else
return true
end
end
end
return false
end
function getGodAnimalUnionState(a,b,c)
if not c then
return false
end
local d=true
local e=g.mainData_TM.heroFormationData:getProtectionUnionMap()
for f,h in ipairs(b["use_ids"])do
if not e[h]and not g.mainData_TM.bagData:checkGodAnimalByTempId(h)then
d=false
break
end
end
return d
end
function getHasHero(a,b)
if not b then
return false
end
local c=g.databaseManager_TM.heroReader:getRowById(b)
if c["hero_ids"]then
for d,e in ipairs(c["hero_ids"])do
local f=g.mainData_TM.herosData:getHtidNum(e)
if f>0 then
return true
end
if g.mainData_TM.heroFormationData:isHtidOnFormation(e)then
return true
end
end
end
return false
end
function getConditionHasNum(a,b)
local c=g.databaseManager_TM.heroUnionReader:getRowById(b)
local d=0
if c["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then
for e,f in ipairs(c["condition_ids"])do
if a:getHasHero(f)then
d=d+1
end
if d>=c["condition_num"]then
break
end
end
end
return d
end
function getAuraAddNumByHtid(a,b)
local c=g.mainData_TM.heroFormationData:updateAuraState()
local d=g.databaseManager_TM.heroReader:getRowById(b)
local e=#c
local f={}
for h,i in ipairs(c)do
f[i]=true
end
if#d["aura_id"]>0 then
for j,k in ipairs(d["aura_id"])do
f[k]=true
end
end
for l,m in pairs(g.mainData_TM.heroFormationData["position"])do
local n=g.mainData_TM.herosData:getHeroInfo(m)
if#n["record"]["aura_id"]>0 then
for o,p in ipairs(n["record"]["aura_id"])do
f[p]=true
end
end
end
local q=0
for r,s in pairs(f)do
local t=g.databaseManager.heroAuraReader:getRowById(r)
local u=0
for v,w in ipairs(t["condition_ids"])do
if g.mainData_TM.heroFormationData:isHtidOnFormation(w)or d["prototype"]==w then
u=u+1
end
if u>=t["condition_num"]then
q=q+1
break
end
end
end
return q-e
end end)
