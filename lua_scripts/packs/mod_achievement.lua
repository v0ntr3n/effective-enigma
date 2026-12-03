local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/achievement/AchievementListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
Dialog=_RM("dialog.EnDialogProxy"):ins()
AchievementProxy=_RM"achievement.AchievementProxy"
TaskConsts=_RM"task.TaskConsts"
LinkTargetTypeConst=_RC"LinkTargetTypeConst"
TaskNote=_RC"TaskNote"
AchievementLinkManager=require("game.manager.AchievementLinkManager")
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListItem=_RM"achievement.AchievementRewardListItem"
_proxy=nil
_dto=nil
_template=nil
_imgBg=nil
_imgIcon=nil
_lblTitle=nil
_lblDesc=nil
_lblProgress=nil
_btnLink=nil
_removeItemCb=nil
_scoreLbl=nil
_lblProgress_num=nil
function ctor(a,b,...)
a.items={}
a._proxy=AchievementProxy:ins()
a._template=nil
a._dto=nil
a._removeItemCb=nil
a._imgBg=nil
a._imgIcon=nil
a._lblTitle=nil
a._lblDesc=nil
a._lblProgress=nil
a._progressTitleLbl=nil
a._btnLink=nil
a._scoreLbl=nil
a._lblProgress_num=nil
super.ctor(a,b,...)
a:setSize(CCSize(490,95));
end
function dataChange(a)
local b=g.mainData.achievementData:getCompleteNum(a._dto.id)
if a._dto.targetNum~=0 and a._dto.targetNum~=nil then
if b>a._dto.targetNum then
b=a._dto.targetNum
end
a._lblProgress_num:setText(string.format("(%d/",b))
a._lblProgress:setText(string.format("%d)",a._dto.targetNum))
else
a._lblProgress:setText(" ")
a._lblProgress_num:setText(" ")
end
local c=nil
if b>=a._dto.targetNum then
a._btnLink:setVisible(false)
a._btnGain:setVisible(true);
else
a._btnLink:setVisible(a:_isShowLinkBtn())
a._btnGain:setVisible(false);
end
if a._gotImg then
a._gotImg:setVisible(false)
end
if a._proxy:getDtoStatus(a._dto)==TaskConsts.STATUS_COMPLETE then
a._btnLink:setVisible(false)
a._btnGain:setVisible(false)
if a._gotImg then
a._gotImg:setVisible(true)
else
a._gotImg=ImageView:create()
a._gotImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
a._gotImg:setScale(0.75)
a._btnGain:getParent():addChild(a._gotImg)
a._gotImg:setPosition(ccp(a._btnGain:getPositionX(),a._btnGain:getPositionY()))
end
g.util:shader(a._template,1,true)
else
g.util:shader(a._template,0,true)
end
end
function setData(a,b,c)
super.setData(a,b,c)
a:_initTemplate(b)
a.rewards={}
a._dto=a._proxy:getAchievementDto(b)
a._lblTitle:setText(a._dto.name)
if a._dto.icon then a:createIcon(a._dto.icon[1])end
a._scoreLbl:setText(a._dto.score)
a._listViewAdapter:resetData(a._dto.rewards)
a:_dealRewardLbl()
a:dataChange()
end
_B(_M,"createIcon",6788)
function _dealRewardLbl(a)
a:removeItems()
local b=a._template:getUIByName("Label_reward")
local c=lang("shen_6")
local d="，   "
local e=a:getRewardIcon({25,0,a._dto.score})
a:addChild(e)
e:setPosition(ccp(230,20))
table.insert(a.items,e)
table.insert(a.rewards,{25,0,a._dto.score})
for f,g in ipairs(a._dto.rewards)do
local h=a:getRewardIcon(g)
a:addChild(h)
table.insert(a.items,h)
table.insert(a.rewards,g)
h:setPosition(ccp(230+f*100,20))
end
b:setText(c)
end
_B(_M,"removeItems",4763)
function getRewardIcon(a,b)
local c=a:createLayer()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_6,false)
c:addChild(d)
d:setBgVisible(false)
local e=Label:create()
e:setAnchorPoint(CCPoint(0,0));
e:setFontSize(22)
e:setColor(ccc3(0xec,0xd7,0xb7));
e:setText(b[3])
e:setPosition(ccp(42,5))
c:addChild(e)
return c
end
_B(_M,"createLayer",1857)
function _isShowLinkBtn(a)
local b=AchievementLinkManager.getLinkType(a._dto.linkId)
if b then return true end
return false
end
function _initTemplate(a)
if a._template then return end
a._template=g.baseJsonUI:new("UI_task_listItem")
a._lblTitle=a._template:getUIByName("Label_title")
a._lblProgress=a._template:getUIByName("Label_progress")
a._progressPanel=a._template:getUIByName("Panel_progress")
a._imgBg=a._template:getUIByName("Image_bg")
a._imgIcon=a._template:getUIByName("Panel_position")
a._scoreLbl=a._template:getUIByName("Label_score")
a._lblProgress_num=a._template:getUIByName("Label_progress_num")
a._imgScore=a._template:getUIByName("Image_score")
a._imgScore:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_achievement"))
a._btnLink=a._template:getUIByName("Button_link")
a._btnGain=a._template:getUIByName("Button_gain")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._template:getUIByName("ListView_reward"),ListItem,60,27)
a._template:addEvent(a:createTabEvent())
a._template:addTouchBeginSoundMap(a:createTabSound())
a:addChild(a._template)
end
function _dialogCb(a)sendNotification(TaskNote.ACHIEVEMENT_UPDATE_NOTE)end
function _achievementComplete(a)
a._proxy:completeAchievement(a._dto,function()a:_completeCb()end)
end
function _completeCb(a)
g.rewardListInfoManager:showInfo(a.rewards)
if a._dto.openCopyChapters~=nil then
g.mainData.copyData:openChapters(a._dto.openCopyChapters)
end
if a._dto.openDialogId~=nil then
Dialog:showDialog(a._dto.openDialogId,function()a:_dialogCb()end)
else
a:_dialogCb()
end
end
function dispose(a)
a:removeItems()
a._proxy=nil
a._template=nil
a._dto=nil
a._removeItemCb=nil
a._imgBg=nil
a._imgIcon=nil
a._lblTitle=nil
a._lblDesc=nil
a._lblProgress=nil
a._btnLink=nil
super.dispose(a)
end
_B(_M,"createInstance",239)
function createTabEvent(a)
local b={}
b["Button_link"]=function(...)AchievementLinkManager.link(a._dto.linkId,a._dto.linkData)end
b["Button_gain"]=function(...)a:_achievementComplete()end
return b
end
_B(_M,"createTabSound",3367) end)
_R("game/modules/achievement/AchievementProxy",function(...) module(...,_SC"BaseProxy",_PS)AchievementDto=_RS"achievement.AchievementDto"TaskConsts=_RM"task.TaskConsts"TaskNote=_RC"TaskNote"
function essentialData(a)return{g.mainData.userdata,g.mainData.achievementData}end
function getAchievementDto(a,b)local c,d=a:_getAllDtos()local e=d[b]return e end
function _getAllDtos(a)if a._allDtos then return a._allDtos,a._dtoMap,a._allShowDtos end local b=g.databaseManager.achievementReader:getAllIds()a._allDtos={}a._dtoMap={}a._allShowDtos={}local c=1 for d,e in ipairs(b)do local f=AchievementDto:new(e)if f.isShow then a._allShowDtos[c]=f c=c+1 end a._allDtos[d]=f a._dtoMap[e]=f end return a._allDtos,a._dtoMap,a._allShowDtos end
function getDtoStatus(a,b)local c=g.mainData.achievementData:getCompleteNum(b.id)if c>=b.targetNum then if g.mainData.achievementData:isGotReward(b.id)then return TaskConsts.STATUS_COMPLETE else return TaskConsts.STATUS_CAN_SUBMIT end else return TaskConsts.STATUS_ACCEPT end end
function isBoxGotRewards(a,b)return g.mainData.achievementData:isBoxGotReward(b)end
function checkIsReachScore(a,b)return b<=a:getScore()end
function _isAchievementCanShow(a,b)if not b.isShow then return false end if b.foreId then if not g.mainData.achievementData:isGotReward(b.foreId)then return false end end return true end
function _completeCb(a,b,c,d)g.rewardManager:addRewardsByFixTb(c.rewards,false)g.mainData.achievementData:addScore(c.score)g.mainData.achievementData:rewardGot(c.id)AudioEngine.playEffectByID(428)if d then d()end sendNotification(TaskNote.ACHIEVEMENT_UPDATE_NOTE)end
function canQuickFetch(a)local b,c,d=a:_getAllDtos()for e,f in ipairs(d)do if a:_isAchievementCanShow(f)and a:getDtoStatus(f)==TaskConsts.STATUS_CAN_SUBMIT then return true end end local h=a:getScore()or 0 local i=g.databaseManager.achievementPointReader if i then local j=g.mainData.userdata.level for k,l in ipairs(i:getAllIds())do local m=i:getInfoById(l,j)if m and m.reward and#m.reward>0 and not a:isBoxGotRewards(m.id)and h>=(m.score or m.point or 0)then return true end end end return false end
_ins=nil
_B(_M,"ins",951)
if not _patchedDeepAudit3V1_scripts_game_modules_achievement_AchievementProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_achievement_AchievementProxy_lua=true function checkScoreInfo(a,b)local c=g.mainData and g.mainData.achievementData local d=c and((c.getBoxInfo and c:getBoxInfo())or c._boxInfo)if(d and next(d)~=nil)or(c and c._isInited)then a._isScoreBack=true end if a._isScoreBack then if b then b()end return end g.network:sendMsg(g.netConst.CS_ACHIEVEMENT_BOX_INFO,function(d)if d~="err"and d~="fail"and d~=false then a._isScoreBack=true if c then c:parseAchievementBoxInfo(d)end end if b then b()end end,{})end function getBoxReward(a,b,c,d)if not b or a:isBoxGotRewards(b.id)then if d then d()end return false end local e=tonumber(b.score or b.point)or 0 if e>a:getScore()then g.alertSuspend:showAlert(string.format(lang"shen_7",e))if d then d()end return false end if g.util:checkBagsFullByRewards(b.reward)then if d then d()end return false end g.network:sendMsg(g.netConst.CS_GET_ACHIEVEMENT_BOX_REWARD,function(a)if a=="fail"or a=="err"or a==false or(type(a)=="table"and(a.err=="fail"or a.err=="err"))then if d then d()end return end g.rewardManager:addRewardsByFixTb(b.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=b.reward,noTouch=true})g.mainData.achievementData:setBoxRewardGot(b.id)if c then c()end sendNotification(TaskNote.ACHIEVEMENT_UPDATE_NOTE)end,{b.id})return true end function completeAchievement(a,b,c)if b==nil then return end a._completingAchMap=a._completingAchMap or{}local d=os.time()if a._completingAchMap[b.id]and d<a._completingAchMap[b.id]then return end if g.mainData.achievementData:getCompleteNum(b.id)<b.targetNum then g.alertSuspend:showAlert(lang"shen_8")return end if g.util:checkBagsFullByRewards(b.rewards)then return end if g.mainData.achievementData:isGotReward(b.id)then return end a._completingAchMap[b.id]=d+3 g.network:sendMsg(g.netConst.CS_GET_ACHIEVEMENT_REWARD,function(d)a._completingAchMap[b.id]=nil if d=="fail"or d=="err"or d==false or(type(d)=="table"and(d.err=="fail"or d.err=="err"))then return end a:_completeCb(d,b,c)end,{b.id})end function quickFetch(a)local b=os.time()if a._quickFetchLockUntil and b<a._quickFetchLockUntil then return end local c={}local d={}local e=0 local f=a:getAchievementIds()for h,i in ipairs(f)do local j=a:getAchievementDto(i)if j and a:getDtoStatus(j)==TaskConsts.STATUS_CAN_SUBMIT then table.insert(c,j)e=e+(j.score or 0)table.insert(d,{25,0,j.score or 0})for k,l in ipairs(j.rewards or{})do table.insert(d,l)end end end local m={}local n=(a:getScore()or 0)+e local o=g.databaseManager.achievementPointReader if o then local p=g.mainData.userdata.level for q,r in ipairs(o:getAllIds())do local s=o:getInfoById(r,p)if s and s.reward and#s.reward>0 and not a:isBoxGotRewards(s.id)and n>=(s.score or s.point or 0)then table.insert(m,s)d=g.util:mergeTable(d,s.reward)end end end if#c==0 and#m==0 then return end d=g.util:mergeRewards(d)if g.util:checkBagsFullByRewards(d)then g.alertSuspend:showAlert(lang"translate_1714")return end a._quickFetchLockUntil=b+5 local t={}local u=1 local v=1 local function w()a._quickFetchLockUntil=nil if#t>0 then local b=g.util:mergeRewards(t)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{items=b,noTouch=true})AudioEngine.playEffectByID(428)end sendNotification(TaskNote.ACHIEVEMENT_UPDATE_NOTE)end local function x()if v>#m then w()return end local b=m[v]v=v+1 if a:isBoxGotRewards(b.id)or a:getScore()<(b.score or b.point or 0)then x()return end g.network:sendMsg(g.netConst.CS_GET_ACHIEVEMENT_BOX_REWARD,function(a)if a~="fail"and a~="err"and a~=false and not(type(a)=="table"and(a.err=="fail"or a.err=="err"))then g.rewardManager:addRewardsByFixTb(b.reward,false)g.mainData.achievementData:setBoxRewardGot(b.id)t=g.util:mergeTable(t,b.reward)end x()end,{b.id})end local function y()if u>#c then x()return end local a=c[u]u=u+1 if g.mainData.achievementData:isGotReward(a.id)then y()return end g.network:sendMsg(g.netConst.CS_GET_ACHIEVEMENT_REWARD,function(b)if b~="fail"and b~="err"and b~=false and not(type(b)=="table"and(b.err=="fail"or b.err=="err"))then g.rewardManager:addRewardsByFixTb(a.rewards,false)g.mainData.achievementData:addScore(a.score)g.mainData.achievementData:rewardGot(a.id)table.insert(t,{25,0,a.score or 0})for c,d in ipairs(a.rewards or{})do table.insert(t,d)end if a.openCopyChapters~=nil then g.mainData.copyData:openChapters(a.openCopyChapters)end end y()end,{a.id})end y()end end if not _patchedRecheck5AchievementProxyV1 then _patchedRecheck5AchievementProxyV1=true function getScore(a)return tonumber(g and g.mainData and g.mainData.achievementData and g.mainData.achievementData.score)or 0 end function getAchievementIds(a)local b,c,d=a:_getAllDtos()local e,f={},{}local h=g.mainData.achievementData for i,j in ipairs(d or{})do local k=j and j.id local l=j and(j.protoId or j.id)if k and l~=nil then local m=f[l]if m then if not m.isLock then m.id=k m.isLock=not h:isGotReward(k)end else f[l]={id=k,isLock=(not h:isGotReward(k))}end end end for n,o in pairs(f)do e[#e+1]=o.id end local p,q,r={},{},{}for s,t in ipairs(e)do local u=c and c[t]if u and a:_isAchievementCanShow(u)then p[#p+1]=t local v=a:getDtoStatus(u)if v==TaskConsts.STATUS_COMPLETE then v=0 end q[t]=v or 0 r[t]=tonumber(u.priority)or 0 end end table.sort(p,function(a,b)if q[a]==q[b]then return r[a]<r[b]end return q[a]>q[b]end)return p end end end)
_R("game/modules/achievement/AchievementReachTip",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListItem=_RM"achievement.AchievementReachTipsListItem"
_B(_M,"ctor",129)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_task_achievement")
a:addChild(a._layout)
a._nameLbl=a._layout:getUIByName("Label_des")
g.util.addLabelStroke(a._nameLbl,ccc3(0x42,0x1f,0x1b))
a._nameLbl:setText("")
a._imgIcon=a._layout:getUIByName("Image_icon")
local b=a._layout:getUIByName("Label_tips")
b:setText(lang("shen_6"))
g.util.addLabelStroke(b,ccc3(0x42,0x1f,0x1b))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._layout:getUIByName("ListView_reward"),ListItem,115)
g.layerManager.tipsLayer:addChild(a)
a:_startTimer()
end
function _startTimer(a)
a:_clearTimer()
local function b()
a:dispose()
end
a._timerId=g.timerManager:addTimer(2,nil,b,1)
end
_B(_M,"_clearTimer",3074)
function setData(a,b)
a._dto=b
if not a._dto then return end
a._nameLbl:setText(a._dto.name)
if a._dto.icon~=""then a._imgIcon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a._dto.icon))end
a._listViewAdapter:resetData(a._dto.rewards)
end
function dispose(a)
a:_clearTimer()
if a:getParent()then
a:removeFromParentAndCleanup(true)
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/achievement/AchievementReachTipsListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function setData(a,b,c)
a:initLayout()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_2,false,g.priceTypeConst.TIPS_TYPE_NONE)
a:addChild(d)
super.setData(a,b,c)
a._label=Label:create()
a._label:setAnchorPoint(ccp(0,0.5))
a._label:setFontSize(20)
g.util.addLabelStroke(a._label,ccc3(0x42,0x1f,0x1b))
a:addChild(a._label)
a._label:setPosition(ccp(60,27))
a._label:setText("X"..g.util.dealNumToWanStr(b[3]))
end
_B(_M,"initLayout",212) end)
_R("game/modules/achievement/AchievementRewardListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function setData(a,b,c)
a:initLayout()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_2,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a:addChild(d)
super.setData(a,b,c)
end
_B(_M,"initLayout",212) end)
_R("game/modules/achievement/EnAchievementProxy",function(...) module(...,seeall("lib.Class"),_PS)
AchievementReachTip=_RM"achievement.AchievementReachTip"
AchievementDto=_RS"achievement.AchievementDto"
_ins=nil
_B(_M,"ins",951)
function showAchievementReachTipsById(a,b)a:showAchievementReachTips(AchievementDto:new(b))end
function showAchievementReachTips(a,b)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_18,false)then return end
local c=AchievementReachTip:new()
c:setData(b)
end end)
