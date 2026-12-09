local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/activityValentine/ActValentineBoxRewardPanel",function(...)module(...,
_SU"BasePanel",_PS)ActValentineProxy=_RM"activityValentine.ActValentineProxy"DropItemCell=_RM
"activityValentine.cell.ActValentineRewardItemCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"function ctor(
a,b,c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._data=c["data"]a._proxy=ActValentineProxy:ins()Logger.showInfo("self._data---%s",a._data)a:_initLayout()
a:setOutSideClose(true)a:addNoter()end function _initLayout(a)a._panel=g.baseJsonUI:new("UI_activity_valentine_reward")a:
addWidget(a._panel)a._panel:addEvent(a:_createEventTab())a._panel:addTouchBeginSoundMap(a:_createTabSound())a.
_listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName(
"ListView_show"),DropItemCell,100,27)local b=a._data.reward local c=a:_getrewardData(b)Logger.showInfo("temp---%s",c)a:
_initItemContainer(a._panel:getUIByName("Panel_mid"))if#b>4 then a._listViewWithBaseCellAdapter:resetData(c)else a:
_setItemContainerData(c)a._listViewWithBaseCellAdapter:resetData({})end local d=a._data.need_luck a._numLbl=a._panel:
getUIByName("Label_score")a._numLbl:setText(d)local e=a._panel:getUIByName("Button_gain")e:enableTitleStroke(ccc3(0x5c,0x33,
0x20),2,true)if a._data.state==-1 then local f=ImageView:create()f:loadTexture(string.format("%s%s.png",g.resPathConst.
PublicSourceIcon,"public_icon_lingqu"))f:setScale(0.75)e:setVisible(false)e:getParent():addChild(f)f:setPosition(ccp(e:
getPositionX(),e:getPositionY()))a._numLbl:setColor(ccc3(0,255,0))else if a._data.state==1 then e:setTouchEnabled(true)a.
_numLbl:setColor(ccc3(0,255,0))g.util:shader(e,0)else e:setTouchEnabled(false)a._numLbl:setColor(ccc3(255,0,0))g.util:shader(
e,1)end end end function _getrewardData(a,b)local c={}for d,e in ipairs(b)do local f={reward=e,max=#b~=d,_type=a._data._type}
c[d]=f end return c end _B(_M,"_setItemContainerData",7517,"_initItemContainer",2289,"_createEventTab",2623,"_createTabSound"
,1943)function _getReward(a)local b=function()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a._data.reward)a:
close()end if a._data._type==2 then g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a._data.reward,sureCb=
function(b)a:onChooseCall({data=b})end})else a._proxy:openBox(a._data.need_luck,b,a._data.reward)end end function
onChooseCall(a,b)local c=b.data local d=c.index local e=function(b)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,{a._data.reward[d]})a:close()end Logger.showInfo("onChooseCall--%s--%s",a._data.reward[d],a._data.
reward)a._proxy:openBox(a._data.need_luck,e,{a._data.reward[d]},d)end function getName(a)return g.panelNameConst.
actValentineBoxRewardPanel end _B(_M,"dispose",1025)end)_R("game/modules/activityValentine/ActValentinePanel",function(...
)module(...,_SU"BasePanel",_PS)ActValentineProxy=_RM"activityValentine.ActValentineProxy"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"ActivityItemCell=_RM"activity.cell.ActivityItemCell"RaffleTipsItem=_RM"raffle.RaffleTipsItem"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"TemplateItem=_RS"item.TemplateItem"UIEffectUtil=require
"ui.UIEffectUtil"DropItemCell=_RM"activityValentine.cell.ActValentineDropItemCell"function ctor(a,b)super.ctor(a,b)a._proxy=
ActValentineProxy:ins()a._armature={}a._armature_down={}a._proxy:checkDataAvialable(function(...)a:dataReady()end)end
function dataReady(a)a.isopen,a.sec=g.mainData.actValentineData:isopen()a.dbItem=g.mainData.actValentineData.dbItem a.
_lastSpeakIndex="DAZHAOHU"a.resourse_id=g.mainData.actValentineData.resourse_id a.reward_pos={100,420}a.sound_tb={{DAZHAOHU={
325,328},BIXIN={325,326,327}},{DAZHAOHU={325,328},LIAOTOUFA={328,326},HAIXIU={329,330},BIXIN={325,326,327}},{DAZHAOHU={325,
328},LIAOTOUFA={328,326,332},HAIXIU={329,330,331},MAIMENG={333,326},WEIXUN={335,334},BIXIN={325,326,327}},{DAZHAOHU={325,328}
,LIAOTOUFA={328,326,332},HAIXIU={329,330,331},MAIMENG={333,326},WEIXUN={335,334},BIXIN={325,326,327}}}a.items={}a:loadRes()a:
initlayout()a:initResources()a:initTimer()a:addNoter()a:addBindable()end function addNoter(a)regNotification(g.noteConst.
NOTE_VALENTINE_BOX_SUCESS,a.receiveBoxSuc,a)end function removeNoter(a)removeNotification(g.noteConst.
NOTE_VALENTINE_BOX_SUCESS,a)end _B(_M,"addBindable",2,"removeBindable",2)function loadRes(a)g.assetManager:loadRes
"common/qingrenjieTX_dianji_10"g.assetManager:loadRes"common/qingrenjieTX_dianji_1"g.assetManager:loadRes
"common/qingrenjieTX_renwu"g.assetManager:loadRes"common/qingrenjieTX_cj_huaban"g.assetManager:loadRes
"common/qingrenjieTX_baoxiang_down"g.assetManager:loadRes"common/qingrenjieTX_baoxiang_up"g.assetManager:loadRes
"common/qingrenjieTX_huodewupin"g.assetManager:loadRes"common/BG_qingrenjieTX"end function removeRes(a)g.assetManager:
removeRes"common/qingrenjieTX_dianji_10"g.assetManager:removeRes"common/qingrenjieTX_dianji_1"g.assetManager:removeRes
"common/qingrenjieTX_renwu"g.assetManager:removeRes"common/qingrenjieTX_cj_huaban"g.assetManager:removeRes
"common/qingrenjieTX_baoxiang_down"g.assetManager:removeRes"common/qingrenjieTX_baoxiang_up"g.assetManager:removeRes
"common/qingrenjieTX_huodewupin"g.assetManager:removeRes"common/BG_qingrenjieTX"end function initlayout(a)a.touch_flag=false
a.panel=g.baseJsonUI:new"UI_activity_valentine"a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.tfd_time=a.panel:getUIByName"Label_deadline"a.img_title=a.panel:getUIByName
"Image_begin"a.img_bg=a.panel:getUIByName"Image_bg"a.pl_lihui=a.panel:getUIByName"Panel_lihui"a.tfd_jifen=a.panel:getUIByName
"Label_jifen"a.progress_goal=a.panel:getUIByName"ProgressBar"a.panel_sha=a.panel:getUIByName"Panel_sha"a.panel_bottom=a.panel
:getUIByName"Panel_bottom"a.panel_mianban=a.panel:getUIByName"Image_14"a.panel_word=a.panel:getUIByName"Image_love_reward"a.
tfd_time:setVisible(false)g.util.addLabelStrokeHex(a.tfd_time,"000000")g.util.addLabelStrokeHex(a.tfd_jifen,"660066")a.
listview=a.panel:getUIByName"ListView_reward"a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.
listview,DropItemCell,110,10,3,110)a._listViewAdapter:setTouchMovedEnabled(true)a.armature=g.spineSpriteManager:
getEffectSprite("xiaotaolh","xiaotaolh")a.armature:playAnimation(a._lastSpeakIndex,false)a.pl_lihui:addChild(a.armature)a.
armature:setPosition(ccp(270,-270))a.armature:addEventListener(g.spineEventConst.COMPLETE_EVENT,function()a.armature:
playAnimation("DAIJI",true)a.touch_arm_flag=true end)a.armature:setScale(.9)a.sound_id=AudioEngine.playEffectByID(a:
randomASoundId(a._lastSpeakIndex))a.armature_sha=g.spineSpriteManager:getEffectSprite("sha","sha")a.armature_sha:
playAnimation("NORMAL",true)a.panel_mianban:addChild(a.armature_sha)a.armature_sha:setPosition(ccp(-820,230))a.armature_hehua
=g.spineSpriteManager:getEffectSprite("qing_hehua","qing_hehua")a.armature_hehua:playAnimation("qing_hehua_donghua",true)a.
panel_sha:addChild(a.armature_hehua)a.armature_hehua:setPosition(ccp(200,80))a.btn_one=a.panel:getUIByName"Button_one"a.
btn_ten=a.panel:getUIByName"Button_ten"a._boxBtn1=a.panel:getUIByName"Button_box1"a._boxBtn2=a.panel:getUIByName"Button_box2"
a._boxBtn3=a.panel:getUIByName"Button_box3"a._boxBtn4=a.panel:getUIByName"Button_box4"a.tb_boxbtn={a._boxBtn1,a._boxBtn2,a.
_boxBtn3,a._boxBtn4}a:initBtns()a._cur_luck=g.mainData.actValentineData:getCurLuckNum()a._max_luck=g.mainData.
actValentineData.dbItem.number[#(g.mainData.actValentineData.dbItem.number)]a.armature_hehua:setZOrder(2)a.panel_bottom:
setZOrder(10)a.panel_mianban:setZOrder(4)a.armature_sha:setZOrder(6)a.pl_lihui:setZOrder(8)a.panel_word:setZOrder(12)a.
progress_goal:setZOrder(14)a:updateLayer()a:updateLuckItems()a:updateReward()end function initResources(a)a._resourcesUI=
ResourcesFreeCombineUI:new()a._resourcesUI:regInfo{{g.priceTypeConst.ITEM,g.mainData.actValentineData.resourse_id},g.
priceTypeConst.COPPER,g.priceTypeConst.GOLD}a:addChild(a._resourcesUI)end function updateLayer(a)a.img_title:loadTexture(
string.format("%s%s.png",g.resPathConst.PublicWordSource,a.dbItem.title))local b=a.progress_goal:getSize()end function
updateReward(a)local b=g.mainData.actValentineData:getTotalReward()a._listViewAdapter:resetData(b)a._listViewAdapter:
jumpToPercent(100)end function addRewardStep(a,b,c)for d,e in ipairs(b or{})do a._listViewAdapter:addData(e)end a.
_listViewAdapter:jumpToPercent(100)a.touch_flag=false if true then return end end function updateLuckItems(a)a.tfd_jifen:
setText(lang"qw_37"..g.mainData.actValentineData:getCurLuckNum())a:_updateProgress()a.luck_info=a._proxy:getLuckInfo()a:
resetBtn()end function _updateProgress(a)local b=g.mainData.actValentineData:getCurLuckNum()if b>a._max_luck then b=a.
_max_luck end local c=g.mainData.actValentineData.dbItem.number local d=#c local e=0 for f,h in ipairs(c)do if b>h then e=e+1
end end local i=0 if e==0 then i=b/c[e+1]/d*100 else i=(e+(b-c[e])/(c[e+1]-c[e]))/d*100 end a.progress_goal:setPercent(i)end
function receiveBoxSuc(a)a:updateLuckItems()end function initBtns(a)local b=a.dbItem.number for c,d in pairs(b)do a.panel:
getUIByName("Label_box"..c):setText(d)g.util.addLabelStrokeHex(a.panel:getUIByName("Label_box"..c),"421f1b")end end function
createTabEvent(a)local b={}b.Button_back=function()a:close()end b.Button_one=function()a:oneHanlder()end b.Button_ten=
function()a:tenHanlder()end b.Button_box1=function()a:openBox(1)end b.Button_box2=function()a:openBox(2)end b.Button_box3=
function()a:openBox(3)end b.Button_box4=function()a:openBox(4)end b.Panel_lihui=function()a:touchLihui()end b.
Button_introduction=function()g.moduleManager.open(g.panelNameConst.introductionPanel,130)end return b end function
createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_one=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_ten=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_box1=g.soundConst.SOUND_VALENTINE_BOX b.Button_box2=g.soundConst.
SOUND_VALENTINE_BOX b.Button_box3=g.soundConst.SOUND_VALENTINE_BOX b.Button_box4=g.soundConst.SOUND_VALENTINE_BOX b.
Button_introduction=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function openBox(a,b)if type(a.luck_info)~="table"or not
a.luck_info[b]then return end local c=a.luck_info[b]local d=function(a)end g.moduleManager.open(g.panelNameConst.
actValentineBoxRewardPanel,{data=c,cb=d})end function oneHanlder(a)if a.touch_flag==true then return end local b=g.mainData.
bagData:getNumByTempId(a.resourse_id)local c=TemplateItem:new(a.resourse_id)local d=c:getDBTable()local e=d.name if b<1 then
g.alertSuspend:showAlert(e..lang"qw_29")return end a.touch_flag=true local f=function(b,c,d)a:playLuckTip(d,c)a:
addRewardStep(b,1)end a._proxy:sigleBuy(f)end function tenHanlder(a)if a.touch_flag==true then return end local b=g.mainData.
bagData:getNumByTempId(a.resourse_id)local c=TemplateItem:new(a.resourse_id)local d=c:getDBTable()local e=d.name if b<10 then
g.alertSuspend:showAlert(e..lang"qw_29")return end a.touch_flag=true a:playLihuiAnimationBuy()local f=function(b,c,d)a:
playLuckTip(d,c)a:addRewardStep(b,2)end a._proxy:tenBuy(f)end function touchLihui(a)if a.touch_arm_flag==false then return
end a.touch_arm_flag=false if a.bixin_arm~=nil then a.bixin_arm:removeFromParentAndCleanup(true)a.bixin_arm=nil end local b=g
.mainData.actValentineData.tb_action local c=#b if c==1 then a._lastSpeakIndex=b[1]else local d=math.random(1,c)if b[d]==a.
_lastSpeakIndex then d=1 end a._lastSpeakIndex=b[d]end if a._lastSpeakIndex=="BIXIN"then a:playLihuiAnimationBuy()else if a.
sound_id~=nil then AudioEngine.stopEffect(a.sound_id)end a.sound_id=AudioEngine.playEffectByID(a:randomASoundId(a.
_lastSpeakIndex))a.armature:playAnimation(a._lastSpeakIndex,false)a.armature:addEventListener(g.spineEventConst.
COMPLETE_EVENT,function()a.armature:playAnimation("DAIJI",true)a.touch_arm_flag=true end)end end function randomASoundId(a,b)
local c=a.sound_tb[g.mainData.actValentineData.tb_action_flag]if c==nil or c[b]==nil then return 325 end local d=c[b]local e=
#d if e==1 then return d[1]else local f=math.random(1,e)return d[f]end end function playLihuiAnimationBuy(a)AudioEngine.
playEffectByID(g.soundConst.SOUND_VALENTINE_BIXIN)a._lastSpeakIndex="BIXIN"if a.sound_id~=nil then AudioEngine.stopEffect(a.
sound_id)end a.sound_id=AudioEngine.playEffectByID(a:randomASoundId(a._lastSpeakIndex))if a.bixin_arm~=nil then a.bixin_arm:
removeFromParentAndCleanup(true)a.bixin_arm=nil end a.armature:playAnimation("BIXIN",false)a.bixin_arm=g.uiEffectUtil:
playArmature("qingrenjieTX_renwu",nil,ccp(260,-240),18,a.pl_lihui,30)a.armature:addEventListener(g.spineEventConst.
COMPLETE_EVENT,function()a.armature:playAnimation("DAIJI",true)a.touch_arm_flag=true end)end function playLuckTip(a,b,c)a:
updateLuckItems()if true then return end end function getName(a)return g.panelNameConst.actValentinePanel end function
initTimer(a)if a.sec<=0 then return end if not a._cd_timer then a._cd_timer=g.timerManager:addTimer(1,function()a.tfd_time:
setVisible(true)a:cdTimeUpdate()end,function()a:cdTimerClose()end,a.sec,nil,nil,0)end end function cdTimeUpdate(a)a.tfd_time:
setText(lang"act_star_daojishi"..string.format("%s",g.timeUtil:getDayTimeStringBySecond(a.sec)))a.sec=a.sec-1 end _B(_M,
"cdTimerClose",143)function blackBg(a)a.lay_bg=CCLayerColor:create(ccc4(0,0,0,.6*225),g.config.designSize.width+1500,g.config
.designSize.height+1000)a.lay_bg:setColor(ccc3(0,0,0))a.lay_bg:setPosition(ccp(-1500,-1000))a.lay_bg:setAnchorPoint(ccp(0,0))
a.panel:addNode(a.lay_bg)a.lay_bg:setZOrder(-1)end function resetBtn(a)for b=1,4 do local c=b if a.luck_info[b].state==1 then
picName="public_icon_box1_open"disPicName="public_icon_box1_empty"a.tb_boxbtn[b]:loadTextureNormal(string.format(
"%sicon/%s.png",g.resPathConst.PublicSource,picName))a.tb_boxbtn[b]:loadTextureDisabled(string.format("%sicon/%s.png",g.
resPathConst.PublicSource,disPicName))if not a._armature[b]then a._armature[b]=UIEffectUtil:playArmature(
"qingrenjieTX_baoxiang_up",nil,ccp(0,0),1,a.tb_boxbtn[b])a._armature_down[b]=UIEffectUtil:playArmature(
"qingrenjieTX_baoxiang_down",nil,ccp(0,0),1,a.tb_boxbtn[b],-999)a._armature[b]:setScale(.7)a._armature_down[b]:setScale(.7)
end a.tb_boxbtn[b]:setBright(true)elseif a.luck_info[b].state==0 then if a._armature[b]~=nil then a._armature[b]:
removeFromParentAndCleanup(true)a._armature[b]=nil end if a._armature_down[b]~=nil then a._armature_down[b]:
removeFromParentAndCleanup(true)a._armature_down[b]=nil end a.tb_boxbtn[b]:loadTextureNormal(string.format("%sicon/%s.png",g.
resPathConst.PublicSource,"public_icon_box1_empty"))elseif a.luck_info[b].state==-1 then if a._armature[b]~=nil then a.
_armature[b]:removeFromParentAndCleanup(true)a._armature[b]=nil end if a._armature_down[b]~=nil then a._armature_down[b]:
removeFromParentAndCleanup(true)a._armature_down[b]=nil end a.tb_boxbtn[b]:loadTextureNormal(string.format("%sicon/%s.png",g.
resPathConst.PublicSource,"public_icon_box1_empty"))end end end function dispose(a)if a._quickCTimer then g.timerManager:
removeTimer(a._quickCTimer)end if a._cd_timer then g.timerManager:removeTimer(a._cd_timer)end if a.sound_id~=nil then
AudioEngine.stopEffect(a.sound_id)end for b=1,4 do if a._armature[b]then a._armature[b]:removeFromParentAndCleanup(true)a.
_armature[b]=nil end if a._armature_down[b]then a._armature_down[b]:removeFromParentAndCleanup(true)a._armature_down[b]=nil
end end a:removeNoter()a:removeBindable()a:removeRes()a.panel=nil a._proxy=nil super.dispose(a)end if not
_patchedDeepAudit3V1_scripts_game_modules_activityValentine_ActValentinePanel_lua then
_patchedDeepAudit3V1_scripts_game_modules_activityValentine_ActValentinePanel_lua=true pcall(function()if ActValentineProxy
and not ActValentineProxy._patchedAudit3Valentine then ActValentineProxy._patchedAudit3Valentine=true function
ActValentineProxy:onReceiveReward(a,b,c,d,e,f)if type(a)=="table"and a.ret=="ok"then g.mainData.actValentineData:receive(f)if
d then d(e)end end end function ActValentineProxy.sigleBuy(a,b,c)g.network:sendMsg(g.netConst.CS_ACTIVITY_VALENTINE_ONE,
function(d,e)if type(d)~="table"or d.reward_id==nil then if c then c()end return end a:onSigleBuy(d,e,b)end,{day})end
function ActValentineProxy.tenBuy(a,b,c)g.network:sendMsg(g.netConst.CS_ACTIVITY_VALENTINE_TEN,function(d,e)if type(d)~=
"table"or d.reward_id==nil then if c then c()end return end a:onTenBuy(d,e,b)end,{day})end function ActValentineProxy.
openBox(a,b,c,d,e)g.network:sendMsg(g.netConst.CS_ACTIVITY_VALENTINE_BOX,function(e,f)if e=="err"or e=="fail"or e==false or(
type(e)=="table"and(e.err=="err"or e.err=="fail"))then return end if type(d)=="table"then g.rewardManager:addRewardsByFixTb(d
,false)end a:onOpenBox(e,f,c,b)end,{b,e})end end end)function oneHanlder(a)if a.touch_flag==true then return end local b=g.
mainData.bagData:getNumByTempId(a.resourse_id)local c=TemplateItem:new(a.resourse_id)local d=c:getDBTable()local e=d.name if
b<1 then g.alertSuspend:showAlert(e..lang"qw_29")return end a.touch_flag=true local f=function(b,c,d)a:playLuckTip(d,c)a:
addRewardStep(b,1)end local h=function()a.touch_flag=false end a._proxy:sigleBuy(f,h)end function tenHanlder(a)if a.
touch_flag==true then return end local b=g.mainData.bagData:getNumByTempId(a.resourse_id)local c=TemplateItem:new(a.
resourse_id)local d=c:getDBTable()local e=d.name if b<10 then g.alertSuspend:showAlert(e..lang"qw_29")return end a.touch_flag
=true a:playLihuiAnimationBuy()local f=function(b,c,d)a:playLuckTip(d,c)a:addRewardStep(b,2)end local h=function()a.
touch_flag=false end a._proxy:tenBuy(f,h)end end end)_R("game/modules/activityValentine/ActValentineProxy",function(...
)module(...,_SC"BaseProxy",_PS)RpNode=_RS"redPoint.RpNode"_B(_M,"ins",951,"ctor",1205)function toString()return
"ActValentineProxy"end function essentialData(a)return{g.mainData.actValentineData}end function enterActValentine(a)if g.
mainData.actValentineData:isopen()==true then g.moduleManager.open(g.panelNameConst.actValentinePanel)else g.alertSuspend:
showAlert(lang("discover_not_open"))end end function getRewardByDay(a,b)return g.mainData.actValentineData:getGift(b)end
function receiveReward(a,b,c,d,e)if g.mainData.actValentineData:isopen()==false then g.alertSuspend:showAlert(lang("shen_118"
))return end local f=function(e,f)a:onReceiveReward(e,f,data,c,d,b)end if e==nil then g.network:sendMsg(g.netConst.
CS_ACTIVITY_Valentine_RECEIVE,f,{b})else g.network:sendMsg(g.netConst.CS_ACTIVITY_Valentine_RECEIVE,f,{b,e-1})end end
function onReceiveReward(a,b,c,d,e,f,h)if b.ret=="ok"then g.mainData.actValentineData:receive(h)if e then e(f)end end end
function sigleBuy(a,b)local c=function(c,d)a:onSigleBuy(c,d,b)end g.network:sendMsg(g.netConst.CS_ACTIVITY_VALENTINE_ONE,c,{
day})end function onSigleBuy(a,b,c,d)Logger.showInfo("ret-sef--%s",b)local e={}local f=b.love_num-g.mainData.actValentineData
:getCurLuckNum()e=g.mainData.actValentineData:getRewardsByIds(b.reward_id)g.mainData.actValentineData:addRewardsToTotal(e)g.
rewardManager:addRewardsByFixTb(e,false)g.mainData.actValentineData:setLuckNum(b.love_num)g.mainData.actValentineData:
setTotalLuckNum(b.love_num_total)g.mainData.actValentineData:resetLuckInfo()if d then d(e,f,b.crit_num)end g.mainData.
actValentineData:resetRedPoint()end function tenBuy(a,b)local c=function(c,d)a:onTenBuy(c,d,b)end g.network:sendMsg(g.
netConst.CS_ACTIVITY_VALENTINE_TEN,c,{day})end function onTenBuy(a,b,c,d)Logger.showInfo("ret-sef--%s",b)local e={}local f=b.
love_num-g.mainData.actValentineData:getCurLuckNum()e=g.mainData.actValentineData:getRewardsByIds(b.reward_id)Logger.
showInfo("rewardldoo--%s",e)g.mainData.actValentineData:addRewardsToTotal(e)g.rewardManager:addRewardsByFixTb(e,false)g.
mainData.actValentineData:setLuckNum(b.love_num)g.mainData.actValentineData:setTotalLuckNum(b.love_num_total)g.mainData.
actValentineData:resetLuckInfo()if d then d(e,f,b.crit_num)end g.mainData.actValentineData:resetRedPoint()end function
openBox(a,b,c,d,e)local f=function(d,e)a:onOpenBox(d,e,c,b)end g.rewardManager:addRewardsByFixTb(d,false)g.network:sendMsg(g.
netConst.CS_ACTIVITY_VALENTINE_BOX,f,{b,e})end function onOpenBox(a,b,c,d,e)Logger.showInfo("ret-sef--%s",b)g.mainData.
actValentineData:receiveBox(e)g.mainData.actValentineData:resetLuckInfo()g.mainData.actValentineData:resetLuckNum(
)sendNotification(g.noteConst.NOTE_VALENTINE_BOX_SUCESS)g.mainData.actValentineData:resetRedPoint()if d then d()end end
function getLuckInfo(a)return g.mainData.actValentineData:getLuckInfo()end end)_R(
"game/modules/activityValentine/EnActValentineProxy",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ins",951)function
enter(a)ActValentineProxy=require("game.modules.activityValentine.ActValentineProxy")ActValentineProxy:ins():
checkDataAvialable(function(...)ActValentineProxy:ins():enterActValentine()end)end end)_R(
"game/modules/activityValentine/cell/ActValentineDropItemCell",function(...)module(...,_SU"BaseListViewCell",_PS)function
setData(a,b,c)a:initLayout()local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.
TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a:addChild(d)super.setData(a,b,c)end _B(_M,"initLayout",212,
"ctor",223)end)_R("game/modules/activityValentine/cell/ActValentineRewardItemCell",function(...)module(...,_SU
"BaseListViewCell",_PS)function setData(a,b,c)a:initLayout()local d=g.priceIconFactory:createIconByTable(b.reward,g.
priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a:addChild(d)
super.setData(a,b.reward,c)a._text:setVisible(false)if b.max then if b._type~=1 and b.max==true then a._text:setVisible(true)
end end end function initLayout(a)a:removeAllChildrenWithCleanup(true)a._text=Label:create()a._text:setFontSize(20)a._text:
setColor(ccc3(0xff,0xc8,0x5c))a._text:setAnchorPoint(CCPoint(0,0))a._text:setText(lang("actSevenDay_8"))a._text:setPosition(
ccp(95,30))a:addChild(a._text)a:setSize(CCSize(140,100))end _B(_M,"ctor",223)end)
