local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/reward/RewardPanel",function(...) module(...,_SU"BasePanel",_PS)RewardProxy=_RM"reward.RewardProxy"ListItem=_RM"reward.cell.RewardCell"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"BagConsts=_RM"bag.BagConst.BagConsts"
function ctor(a,b)a.proxy=RewardProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)super.ctor(a,b)end
function addNoter(a)regNotification(g.noteConst.REWARD_DEL_REWARD,a.delRewardHandler,a)regNotification(g.noteConst.REWARD_RESET_REWARD,a.resetRewardHandler,a)end
function removeNoter(a)removeNotification(g.noteConst.REWARD_DEL_REWARD,a)removeNotification(g.noteConst.REWARD_RESET_REWARD,a)end
function dataReady(a)g.stat.sendStat(g.pointConst.POINT_REWARD)a.proxy:resetShow20Rewards()a:addNoter()a:initLayout()a:initListView()a:setOutSideClose(true)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_rewardCenter_main"a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.ListView_list=a.panel:getUIByName"ListView_1"a.Label_rewardSave=a.panel:getUIByName"Label_remind"a.Label_rewardNow=a.panel:getUIByName"Label_rewardNum"a.Label_rewardTitle=a.panel:getUIByName"Label_title"a.Button_all=a.panel:getUIByName"Button_all"a.Button_all:setTitleOffsetPosition(ccp(0,2))g.util.addLabelStrokeHex(a.Label_rewardTitle,"4f2000")a.Button_all:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)end
function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_list,ListItem,168,5,1,185,0)local b=a.proxy:getShow20Rewards()a._listViewAdapter:resetData(b)a:resetData(b)a:_startMotion()end
_B(_M,"_startMotion",605)
function resetData(a,b)local c=a.proxy:getRewards()local d=#c if d>90 then d=99 end a.Label_rewardNow:setText(d.."/"..#b)a.Label_rewardSave:setText(lang"reward_4")end
function createTabEvent(a)local b={}b.Button_all=function(...)a:getAllReward()end return b end
function createTabSound(a)local b={}b.Button_all=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getAllReward(a)local b=a:getAllRewardsTab()if#b==0 then g.alertSuspend:showAlert(lang"reward_5")sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_JIANGLIZHONGXIN,isShow=false})return end local c={}local d={}for e,f in ipairs(b)do table.insert(c,f.rid)if f.va_reward and f.va_reward[1]then d=g.util:mergeTable(d,f.va_reward[1])end end if g.util:checkBagsFullByRewards(d)then return end if a:checkSoulSkillBagsFullByRewards(d)then g.alertSuspend:showAlert(lang"translate_3813")return end a.proxy:receiveByRidArr(c)end
function checkSoulSkillBagsFullByRewards(a,b)local c=0 local d=BagConsts.BAG_SOUL_SKILL for e,f in ipairs(b or{})do if f[1]==g.priceTypeConst.ITEM and g.itemConsts.ITEM_TYPE_SOUL_SKILL==g.itemFactory:getItemTypeByTid(f[2])then c=c+f[3]end end if c<=0 then return false end if g.mainData.bagData:getGridMaxNum(d)<=g.mainData.bagData:getItemNumByBagType(d)+c then return true end return false end
function getAllRewardsTab(a)local b=a.proxy:getShow20Rewards()or{}local c={}local d={}local e=g.timeManager:getServerTime()for f,h in ipairs(b)do if h.expire_time and h.expire_time<e then table.insert(d,h)else table.insert(c,h)end end if#d>0 then g.alertSuspend:showAlert(string.format(lang"reward_6",#d))for i=#d,1,-1 do local j=d[i]g.mainData.rewardData:delRewardByRid(j.rid)a.proxy:delShow20RewardsByRid(j.rid)a._listViewAdapter:removeData(j)end a:resetData(a.proxy:getShow20Rewards()or{})end return c end
function resetRewardHandler(a)a.proxy:resetShow20Rewards()local b=a.proxy:getRewards()if b==nil or#b==0 then a:close()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_JIANGLIZHONGXIN,isShow=false})return end local c=a.proxy:getShow20Rewards()a._listViewAdapter:resetData(c)a:resetData(c)end
function delRewardHandler(a,b)local c=(b and b.data)or{}for d,e in ipairs(c)do a._listViewAdapter:removeData(e)end local f=a.proxy:getShow20Rewards()or{}if#f<20 then a.proxy:setShow20Rewards(a:addNewLitsData(f))end f=a.proxy:getShow20Rewards()or{}a:resetData(f)local h=a.proxy:getRewards()if h==nil or#h==0 then sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_JIANGLIZHONGXIN,isShow=false})end end
function cloneRewards(a,b)local c={}for d,e in pairs(b)do c[e.rid]=e end return c end
function addNewLitsData(a,b)b=b or a.proxy:getShow20Rewards()or{}local c=a:cloneRewards(b)local d=a.proxy:getRewards()or{}for e=1,#d do if#b>=20 then return b end if c[d[e].rid]==nil then table.insert(b,d[e])a._listViewAdapter:addData(d[e])end end return b end
function getName(a)return g.panelNameConst.rewardPanel end
function dispose(a)a:removeNoter()a.panel=nil a.proxy=nil a._listViewAdapter:dispose()a._listViewAdapter=nil end
pcall(function()if ListItem then function ListItem:checkSoulSkillBagsFullByRewards(a)local b=0 local c=BagConsts.BAG_SOUL_SKILL for d,e in ipairs(a or{})do if e[1]==g.priceTypeConst.ITEM and g.itemConsts.ITEM_TYPE_SOUL_SKILL==g.itemFactory:getItemTypeByTid(e[2])then b=b+e[3]end end if b<=0 then return false end if g.mainData.bagData:getGridMaxNum(c)<=g.mainData.bagData:getItemNumByBagType(c)+b then return true end return false end end end)if not _patchedDeepAudit3V1_scripts_game_modules_reward_RewardPanel_lua then _patchedDeepAudit3V1_scripts_game_modules_reward_RewardPanel_lua=true function dispose(a)a:removeNoter()a.panel=nil a.proxy=nil if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end super.dispose(a)end function reOpen(a)if a.proxy and a._listViewAdapter then a.proxy:resetShow20Rewards()local b=a.proxy:getShow20Rewards()or{}a._listViewAdapter:resetData(b)a:resetData(b)end end end end)
_R("game/modules/reward/RewardProxy",function(...) module(...,_SC"BaseProxy",_PS)CONST_PAYBACK=1 SYSTEM_GENERAL=2 CONST_ARENA_RANK=3 ARENA_NEWMINPOS=4 CONST_BOSS_RANK=10 CONST_BOSS_KILLER=11 ANIMAL_KILL=20 BUSINESS_END=30 MINE_CAPTURE_REWARD=40 DAILY_TASK=50 OPEN_FIGHTFORCE_COMPETE=60 FIEND_TOTAL_DAMAGE=70 FIEND_MAX_DAMAGE=71 FIEND_KILL=72 REBEL_DAMAGE_RANK=73 REBEL_MAX_DAMAGE_RANK=74 REBEL_FIND_REWARD=75 REBEL_KILL_REWARD=76 REBEL_THANK_REWARD=77 DOTA_PASS_NORMAL_LAYER=80 GIFT_CODE=81 GUILD_COPY_BASE_REWARD=82 FIRST_RECHARGE_REWARD=83 RECHARGE_EXTRA=90 RECHARGE_GIFT=91 RECHARGE_GIFT_OPEN=92
function ctor(a)super.ctor(a)a.show20Rewards=nil a.desTab={}a.desDataTab={}a.sourceTab={}a.titleNameTab={}local b=g.databaseManager.rewardCenterReader:getAllIds()for c,d in ipairs(b)do local e=g.databaseManager.rewardCenterReader:getRowById(d)a.sourceTab[d]=e.name a.desTab[d]=e.intro a.desDataTab[d]=e.data a.titleNameTab[d]=e.title_name or""end a.desTab[CONST_PAYBACK]=function(a)if a and a.description then return a.description end return""end a.desTab[SYSTEM_GENERAL]=function(a)if a and a.description then return a.description end return""end a.desTab[MINE_CAPTURE_REWARD]=function(a)return string.format(lang"reward_7",g.timeUtil:getTimeStringBySecond(a.time,false))end a.desTab[225]=function(a)return string.format(lang"translate_867",g.timeUtil:getTimeStringBySecond(a.time,false))end local f=g.databaseManager.huntDeerCityReader:getAllCityDtos()a.desTab[164]=function(a)local b if a.cityId then b=f[a.cityId].city_name else b=a.cityName end return string.format(lang"translate_1702",b)end end
function getRewardDesBySourceAndReward(a,b,c)return a.sourceTab[b]end
function getTitleNameBySource(a,b)return a.titleNameTab[b]end
function getDesBySourceAndReward(a,b,c)if not a.desTab[b]then return" "end if type(a.desTab[b])=="string"then local d=a.desTab[b]local e=c[2]for f,g in ipairs(a.desDataTab[b])do d=string.format(d,e[g])end return d end return a.desTab[b](c[2])end
_ins=nil
_B(_M,"ins",951)
function getRewards(a)return g.mainData.rewardData.rewards end
function getShow20Rewards(a)return a.show20Rewards end
function setShow20Rewards(a,b)a.show20Rewards=b end
function resetShow20Rewards(a)local b={}local c=a:getRewards()or{}for d=1,20 do if c[d]then b[d]=c[d]end end a.show20Rewards=b if#a.show20Rewards>1 then table.sort(a.show20Rewards,function(a,b)if not a or not b then return false end if a.send_time~=b.send_time then return a.send_time>b.send_time end return false end)end end
function getRewardList(a)local b=function(b,c)a:onGetRewardList(b,c)end g.network:sendMsg(g.netConst.CS_REWARD_GETREWARDLIST,b,{0,100})end
function onGetRewardList(a,b,c)g.mainData.rewardData.isLock=false if b=="err"or b=="fail"or b==false or type(b)~="table"then return end local d={}for e,f in pairs(b)do local h=(type(f)=="table")and f.rid or f if not g.mainData.rewardData.getRewardIds[h]and not g.mainData.rewardData.getRewardIds[f]then table.insert(d,f)end end g.mainData.rewardData:setRewards(d)sendNotification(g.noteConst.REWARD_RESET_REWARD)end
function onReceiveByRidArr(a,b,c,d,e)g.mainData.rewardData.isLock=false if b=="err"or b=="fail"or b==false then return end d=d or(type(c)=="table"and c[1])or{}local f={}local h=#d local i={}for j,k in ipairs(d)do local l=g.mainData.rewardData:getRewardDataByRid(k)if l then f[h]=l local m=l.va_reward and l.va_reward[1]if m then g.rewardManager:addRewardsByFixTb(m,false)i=g.util:mergeTable(i,m)end g.mainData.rewardData:delRewardByRid(k)end a:delShow20RewardsByRid(k)g.mainData.rewardData.getRewardIds[k]=true h=h-1 end if#i>0 then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,i)end sendNotification(g.noteConst.REWARD_DEL_REWARD,f)if a:getRewards()==nil or#a:getRewards()==0 then a:getRewardList()end end
function delShow20RewardsByRid(a,b)for c,d in pairs(a.show20Rewards)do if d.rid==b then table.remove(a.show20Rewards,c)return true end end return false end
function rewardItem(a,b)local c={}for d,e in pairs(b[1])do table.insert(c,e)end return c end
if not _patchedDeepAudit3V1_scripts_game_modules_reward_RewardProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_reward_RewardProxy_lua=true pcall(function()local a,b=pcall(require,"game.gamedata.RewardData")if a and type(b)=="table"and not b._patchedAudit3RewardData then b._patchedAudit3RewardData=true function b.onRewardNew(a,b)if a.isLock then if not a._lockUntil or os.time()>=a._lockUntil then a.isLock=false a._lockUntil=nil else return end end if type(b)~="table"then return end for c,d in pairs(b)do if type(d)=="table"and d.rid then if not a.getRewardIds[d.rid]and not a.rewardIds[d.rid]then table.insert(a.rewards,1,d)a.rewardIds[d.rid]=true end end end a:setMainMenuState()end function b.setRewards(a,b)if type(b)~="table"then return end for c,d in pairs(b)do if type(d)=="table"and d.rid then if not a.getRewardIds[d.rid]and not a.rewardIds[d.rid]then table.insert(a.rewards,1,d)a.rewardIds[d.rid]=true end end end if#a.rewards>1 then table.sort(a.rewards,function(a,b)if not a or not b then return false end if a.send_time~=b.send_time then return(a.send_time or 0)>(b.send_time or 0)end return false end)end a:setMainMenuState()end end end)function essentialData(a)return{g.mainData.userdata,g.mainData.rewardData}end function receiveByRidArr(a,b,c)if type(b)~="table"or#b==0 then return end local d=os.time()if a._receivingUntil and d<a._receivingUntil then return end a._receivingUntil=d+4 if g.mainData and g.mainData.rewardData then g.mainData.rewardData.isLock=true g.mainData.rewardData._lockUntil=d+5 if g.mainData.rewardData._patchedAudit3RewardData==nil then pcall(function()local a=getmetatable(g.mainData.rewardData)if a and a.__index then local b=a.__index b._patchedAudit3RewardData=true end end)end end g.network:sendMsg(g.netConst.CS_REWARD_RECEIVEBYRIDARR,function(d,e)a._receivingUntil=nil if g.mainData and g.mainData.rewardData then g.mainData.rewardData.isLock=false g.mainData.rewardData._lockUntil=nil end a:onReceiveByRidArr(d,e,b,c)end,{b})end end end)
_R("game/modules/reward/cell/RewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
rid=nil
source=nil
va_reward=nil
send_time=nil
expire_time=nil
ListItem=_RM"reward.cell.RewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
RewardProxy=_RM"reward.RewardProxy"
BagConsts=_RM"bag.BagConst.BagConsts"
function ctor(a)
a.proxy=RewardProxy:ins()
a:initLayout()
super.ctor(a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_rewardCenter_item")
a:addChild(a.panel)
a._img_name=a.panel:getUIByName("Image_name")
a._lb_titlename=a.panel:getUIByName("Label_titlename")
a._label_time=a.panel:getUIByName("Label_time")
a._label_intro=a.panel:getUIByName("Label_intro")
a._listView_item=a.panel:getUIByName("ListView_list")
a._button_get=a.panel:getUIByName("Button_get")
g.util.addLabelStrokeHex(a._lb_titlename,"963800")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initListView()
end
_B(_M,"initListView",3778,"createTabEvent",2754,"createTabSound",1945)
function getReward(a)
if a.expire_time<g.timeManager:getServerTime()then
g.alertSuspend:showAlert(lang("reward_1"))
return
end
if g.util:checkBagsFullByRewards(a.proxy:rewardItem(a.va_reward))then
return
end
if a:checkSoulSkillBagsFullByRewards(a.proxy:rewardItem(a.va_reward))then
g.alertSuspend:showAlert(lang("translate_3813"))
return
end
a.proxy:receiveByRidArr({a.data.rid},true)
end
function checkSoulSkillBagsFullByRewards(a,b)
local c=0
local d=BagConsts.BAG_SOUL_SKILL
for e,f in ipairs(b)do
if f[1]==g.priceTypeConst.ITEM and g.itemConsts.ITEM_TYPE_SOUL_SKILL==g.itemFactory:getItemTypeByTid(f[2])then
c=c+f[3]
end
end
if g.mainData.bagData:getGridMaxNum(d)<=g.mainData.bagData:getItemNumByBagType(d)+c then
return true
end
return false
end
function setData(a,b)
super.setData(a,b)
a.rid=b.rid
a.source=b.source
a.va_reward=b.va_reward
a.send_time=b.send_time
a.expire_time=b.expire_time
local c=g.timeUtil:getFormatPassDay(g.timeManager:getServerTime()-a.send_time)
if c<=1 then
a._label_time:setText(lang("reward_2"))
else
a._label_time:setText(string.format(lang("reward_3"),c))
end
local d=a.proxy:getRewardDesBySourceAndReward(tonumber(a.source),a.va_reward)
if d then
local e=string.format("%srewardWord/%s.png",g.resPathConst.GameImage,d)
a._img_name:loadTexture(e)
a._img_name:setVisible(true)
else
a._img_name:setVisible(false)
end
a._label_intro:setText(a.proxy:getDesBySourceAndReward(tonumber(a.source),a.va_reward))
a._lb_titlename:setText(a.proxy:getTitleNameBySource(tonumber(a.source)))
a._listViewAdapter:resetData(a.proxy:rewardItem(a.va_reward))
end
_B(_M,"dispose",2804) end)
_R("game/modules/reward/cell/RewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",982,"initlayout",2)
function setData(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b)
end
end
_B(_M,"dispose",224) end)
_R("game/modules/reward/cell/RewardItem2",function(...) module(...,_SU"BaseListViewCell",_PS)SIZE={50,60,70,80,100,35,90}
function ctor(a,b,c,d,e)super.ctor(a)a._icon=nil a._sizeType=tonumber(b)or g.priceTypeConst.TYPE_5 local f=SIZE[a._sizeType]a:setSize(CCSize(f,f))if c then a._hasMark=true a._markRes=d or(g.resPathConst.PublicSourceIcon.."public_icon_gou.png")a._markFunc=e end end
function setData(a,b,c)super.setData(a,b,c)if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end a._icon=g.priceIconFactory:createIconByTable(b,a._sizeType,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(a._icon)if a._markImg then a._markImg:removeFromParentAndCleanup(true)a._markImg=nil end if a._hasMark and a._markFunc()then a._markImg=ImageView:create()a._markImg:setAnchorPoint(CCPoint(.5,.5))a._markImg:loadTexture(a._markRes)local d=SIZE[a._sizeType]a._markImg:setPosition(ccp(d/2,d/2))a:addChild(a._markImg)end end
function dispose(a)if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end if a._markImg then a._markImg:removeFromParentAndCleanup(true)a._markImg=nil end super.dispose(a)end end)
