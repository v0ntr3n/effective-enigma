local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/topKing/TopKingAdsTopPanel",function(...) module(...,_SU"BasePanel",_PS)
TopKingProxy=_RM"topKing.TopKingProxy"
TopKingIntegralIcon=_RM"topKing.item.TopKingIntegralIcon"
function dispose(a)
a._proxy=nil
a._inter_icon=a:removeIntegralIcon(a._inter_icon)
if a._head_icon then
a._head_icon:dispose()
end
super.dispose(a)
end
_B(_M,"removeIntegralIcon",3401)
function ctor(a,b,c)
super.ctor(a)
a._proxy=TopKingProxy:ins()
a:dataReady()
end
function dataReady(a)
a._proxy:setAdsTag(true)
a:initLayout()
a:setOutSideClose(true)
a:updateWeiLayer()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_advertisement")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("Label_title")
a._lb_wei=a._panel:getUIByName("Label_duanwei_my")
a._lb_head_name=a._panel:getUIByName("Label_head")
a._lb_rank=a._panel:getUIByName("Label_ranking")
a._img_di=a._panel:getUIByName("Image_dan_grading")
a._lb_duan=a._panel:getUIByName("Label_dan_grading_my")
g.util.addLabelStroke(b)
g.util.addLabelStroke(a._lb_wei)
g.util.addLabelStroke(a._lb_head_name)
a._panel_star=a._panel:getUIByName("Panel_star")
a._panel_legend=a._panel:getUIByName("Panel_chuanshuo")
a._lb_star_num=a._panel:getUIByName("Label_star_num")
g.util.addLabelStroke(a._lb_star_num)
end
function updateWeiLayer(a)
local b=a._proxy:getCrossRank()
a._lb_rank:setText(b)
local c=a._proxy:getScore()
local d=g.databaseManager.topkingIntegralReader:getIdByScore(c)
local e=g.databaseManager.topkingIntegralReader:getNameNotStarById(d)
a._lb_duan:setText(e)
local f=g.databaseManager.topkingIntegralReader:getNameById(d)
a._lb_wei:setText(f)
a._inter_icon=a:removeIntegralIcon(a._inter_icon)
a._inter_icon=TopKingIntegralIcon:new()
a._inter_icon:setIntegralId(d)
local h=a._panel:getUIByName("Panel_champion")
h:addChild(a._inter_icon)
local i=g.databaseManager.topkingIntegralReader:getDiPathById(d)
if i then
a._img_di:loadTexture(i)
end
local j=g.databaseManager.topkingIntegralReader:getRowById(d)
local k=j["star_num"]
local l=j["show_class"]
if l and l>0 then
a._panel_star:setVisible(true)
a._panel_legend:setVisible(false)
for m=1,3 do
local n=a._panel:getUIByName(string.format("Image_star%s_liang",m))
local o=false
if k>=m then
o=true
end
n:setVisible(o)
end
else
a._panel_star:setVisible(false)
a._panel_legend:setVisible(true)
a._lb_star_num:setText("x"..k)
end
local p=a._proxy:getHeadImageId()
if p then
local q=g.databaseManager.headFrameReader:getRowById(p)
a._lb_head_name:setText(q["avatar_box_name"])
if a._head_icon then
a._head_icon:dispose()
a._head_icon:removeFromParentAndCleanup(true)
end
local r=a._panel:getUIByName("Panel_head")
a._head_icon=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,p,nil,g.priceTypeConst.TYPE_1)
a._head_icon:setScale(0.9)
r:addChild(a._head_icon)
end
end
function close(a)a:removeFromParentAndCleanup(true)super.close(a)end
function confirmHandler(a)
a:close()
g.moduleManager.open(g.panelNameConst.changeHeadFramePanel)
end
_B(_M,"createEventTable",2615)
function createTabSound(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function getName(a)return g.panelNameConst.topKingAdsTopPanel end end)
_R("game/modules/topKing/TopKingFuncTip",function(...) module(...,_SU"BasePanel",_PS)_proxy=nil
_B(_M,"dispose",959)
function ctor(a,b,c)
super.ctor(a,b,c)
a:initLayout()
a._panel:setScale(0.3)
a._panel:runAction(CCScaleTo:create(0.1,1))
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_gongneng_cell")
a:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true,true,true)
a._panel:setAnchorPoint(ccp(1,1))
a._panel:setPosition(ccp(1100,560))
end
_B(_M,"rankHandler",2367)
function rewardScanHandler(a)g.moduleManager.open(g.panelNameConst.topKingRewardScanPanel)end
function explainHandler(a)g.moduleManager.open(g.panelNameConst.introductionPanel,23)end
_B(_M,"close",5856)
function createTabEvent(a)
local b={}
b["Button_zhanji"]=function()a:rankHandler()end
b["Button_update"]=function()a:rewardScanHandler()end
b["Button_explain"]=function()a:explainHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_zhanji"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_update"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"clickOutSideHandler",1533)
function getName(a)return g.panelNameConst.topKingFuncTip end end)
_R("game/modules/topKing/TopKingHeadCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function dispose(a)
if a._head_icon then
a._head_icon:dispose()
a._head_icon:removeFromParentAndCleanup(true)
end
super.dispose(a)
end
_B(_M,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_reward_preview_cell2")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._lb_rank=a._panel:getUIByName("Label_rank")
g.util.addLabelStroke(a._lb_rank)
a._lb_head_name=a._panel:getUIByName("Label_name")
a._lb_des=a._panel:getUIByName("Label_des")
end
_B(_M,"setData",3008)
function updateLayout(a)
if not a._data then
return
end
local b=a._data["rank"]
if b then
local c=b[1]
local d=b[2]
if c==d then
a._lb_rank:setText(lang("ui_71")..c..lang("ui_142"))
else
a._lb_rank:setText(lang("ui_71")..c.."-"..d..lang("ui_142"))
end
end
if a._head_icon then
a._head_icon:dispose()
a._head_icon:removeFromParentAndCleanup(true)
end
a._head_icon=nil
local e=a._data["avatar_box_id"]
if e then
local f=g.databaseManager.headFrameReader:getRowById(e)
a._lb_head_name:setText(f["avatar_box_name"])
a._lb_des:setText(f["avatar_box_des"])
local h=a._panel:getUIByName("Panel_head")
a._head_icon=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,e,nil,g.priceTypeConst.TYPE_2)
a._head_icon:setScale(0.95)
h:addChild(a._head_icon)
end
end
_B(_M,"createTabEvent",533,"createTabSound",533) end)
_R("game/modules/topKing/TopKingProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)
if a:getIsOpen()then
if not a:getServerList()then
return g.netConst.CS_TOPKING_TEAM_INFO
end
end
end
_B(_M,"_moduleRequestArgs",37,"essentialData",37)
function parseData(a,b)
if b then
g.mainData.topKingData:setServerList(b)
end
end
function getRewardScanData(a,b)
local c=nil
local d=nil
if b==1 then
d=g.databaseManager.topkingBenfuRewardReader
elseif b==2 then
d=g.databaseManager.topkingZhanquRewardReader
elseif b==3 then
d=g.databaseManager.topkingZhanquRewardReader
elseif b==4 then
return g.databaseManager.topkingIntegralReader:getRewardScanData()
end
local e={}
local f=d:getAllIds()
for h,i in ipairs(f)do
local j=d:getRowById(i)
local k=false
if b==3 then
if j["avatar_box_id"]then
k=true
end
else
k=true
end
if k then
local l={}
l["rank"]=j["rank"]
l["reward"]=j["reward"]
if j["avatar_box_id"]then
l["avatar_box_id"]=j["avatar_box_id"]
end
table.insert(e,l)
end
end
return e
end
_B(_M,"getIsOpen",920,"getScore",922,"getCrossRank",921)
function getTopKingState(a)
local b=g.mainData.topKingData:checkCanGetReward()
if b then
return b
else
local c=g.mainData.topKingData:checkShowMatchRed()
if c then
return c
else
return g.mainData.topKingTaskData:checkHasTaskReward()
end
end
end
function getHeadImageId(a)return g.mainData.topKingData:getImageHeadId()end
function setAdsTag(a,b)g.mainData.topKingData:setAdsTag(b)end
function getCanShowTips(a)return not g.mainData.topKingData:getTipsTag()end
function setTipsTag(a,b)g.mainData.topKingData:setTipsTag(b)end
function getCanShowServerRed(a)return g.mainData.topKingData:checkShowServerRed()end
_B(_M,"getServerList",923) end)
_R("game/modules/topKing/TopKingRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_reward_preview_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._lb_rank=a._panel:getUIByName("Label_rank")
g.util.addLabelStroke(a._lb_rank)
a._list_view=a._panel:getUIByName("ListView_rewards")
end
_B(_M,"setData",3008,"updateLayout",7795,"createTabEvent",533,"createTabSound",533) end)
_R("game/modules/topKing/TopKingRewardScanPanel",function(...) module(...,_SU"BasePanel",_PS)
TopKingProxy=_RM"topKing.TopKingProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
TopKingRewardCell=_RM"topKing.TopKingRewardCell"
TopKingHeadCell=_RM"topKing.TopKingHeadCell"
_proxy=nil
_B(_M,"dispose",4037)
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=TopKingProxy:ins()
a:dataReady()
end
_B(_M,"dataReady",1674)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_reward_preview")
a:addWidget(a._panel)
a._list_view=a._panel:getUIByName("ListView_show")
a._list_adapter=nil
a._btn_benfu=a._panel:getUIByName("Button_reward")
a._btn_fightfu=a._panel:getUIByName("Button_title")
a._btn_head=a._panel:getUIByName("Button_head_reward")
a._btn_duanwei=a._panel:getUIByName("Button_rank")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_benfu,a._btn_fightfu,a._btn_head,a._btn_duanwei}
local c={}
c[a._btn_benfu]=function()a:updateList(1)end
c[a._btn_fightfu]=function()a:updateList(2)end
c[a._btn_head]=function()a:updateList(3)end
c[a._btn_duanwei]=function()a:updateList(4)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a._lb_des=a._panel:getUIByName("Label_des")
a._des_array={lang("translate_1005"),
lang("translate_1006"),
lang("translate_1007"),
lang("translate_1008")}
end
function updateList(a,b)
a._type=b or 1
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
if a._type==3 then
a._list_adapter:regUI(a._list_view,TopKingHeadCell,180,5)
else
a._list_adapter:regUI(a._list_view,TopKingRewardCell,170,5)
end
local c=a._proxy:getRewardScanData(a._type)or{}
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(c)
a._lb_des:setText(a._des_array[a._type]or"")
end
function getName(a)return g.panelNameConst.topKingRewardScanPanel end end)
_R("game/modules/topKing/TopKingScene",function(...) module(...,_SU"BaseScene",_PS)
TopKingProxy=_RM"topKing.TopKingProxy"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
UIEffectUtil=_RU"UIEffectUtil"
ChatConst=_RC"ChatConst"
function dispose(a)
a._left_cd_time=0
a:removeNoter()
a:removeBindable()
a:removeRes()
a:removeCdTimer()
super.dispose(a)
end
_B(_M,"removeCdTimer",2562)
function removeNoter(a)
removeNotification(g.noteConst.NOTE_TOPKING_TASK_UPDATE,a)
removeNotification(g.noteConst.NOTE_TOPKING_GET_REWARD,a)
removeNotification(g.noteConst.NOTE_TOPKING_MATCH_RED,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_TOPKING_TASK_UPDATE,a.updateRed,a)
regNotification(g.noteConst.NOTE_TOPKING_GET_REWARD,a.updateRed,a)
regNotification(g.noteConst.NOTE_TOPKING_MATCH_RED,a.updateRed,a)
end
function addBindable(a)
g.mainData.topKingTaskData:bindSetter("_fight_num_change",a.updateRed,a)
g.mainData.topKingData:bindSetter("_point",a.updateServerRed,a)
end
function removeBindable(a)
g.mainData.topKingTaskData:unbindSetter("_fight_num_change",a)
g.mainData.topKingData:unbindSetter("_point",a)
end
function loadRes(a)
g.assetManager:loadRes("common/fuwuqijinengTX")
g.assetManager:loadRes("common/wangzherongyuTX")
g.assetManager:loadRes("common/zhankuanghuiguTX")
g.assetManager:loadRes("common/wangzhezhidianTX_chenglou_U")
g.assetManager:loadRes("common/wangzhezhidianTX_chenglou_D")
end
function removeRes(a)
g.assetManager:removeRes("common/fuwuqijinengTX")
g.assetManager:removeRes("common/wangzherongyuTX")
g.assetManager:removeRes("common/zhankuanghuiguTX")
g.assetManager:removeRes("common/wangzhezhidianTX_chenglou_U")
g.assetManager:removeRes("common/wangzhezhidianTX_chenglou_D")
end
function ctor(a,b)
super.ctor(a,b)
a._proxy=TopKingProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:sceneReady()
a:loadRes()
a:initLayout()
a:addNoter()
a:addBindable()
a:initCdTimer()
a:updateTips()
a:updateRed()
a:updateServerRed()
end
_B(_M,"sceneReady",228)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_main")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._lb_time_des=a._panel:getUIByName("Label_des")
a._lb_time=a._panel:getUIByName("Label_time")
a._img_reward_red=a._panel:getUIByName("Image_red")
a._lb_end=a._panel:getUIByName("Label_end")
g.util.addLabelStroke(a._lb_time_des)
g.util.addLabelStroke(a._lb_time)
g.util.addLabelStroke(a._lb_end)
local b=a._panel:getUIByName("Button_jineng")
UIEffectUtil:playArmature("fuwuqijinengTX",nil,ccp(0,-5),1,b)
local c=a._panel:getUIByName("Button_rongyao")
UIEffectUtil:playArmature("wangzherongyuTX",nil,ccp(0,0),1,c)
local d=a._panel:getUIByName("Button_zhankuang")
UIEffectUtil:playArmature("zhankuanghuiguTX",nil,ccp(0,0),1,d)
local e=a._panel:getUIByName("Image_bg")
UIEffectUtil:playArmature("wangzhezhidianTX_chenglou_D",nil,ccp(568,0),1,e,0)
local f=a._panel:getUIByName("Button_entrance")
UIEffectUtil:playArmature("wangzhezhidianTX_chenglou_U",nil,ccp(568,0),1,e,1)
a._img_server_red=a._panel:getUIByName("Image_skill_red")
end
function updateTips(a)
local b=a._panel:getUIByName("Image_bg3")
local c=a._proxy:getCanShowTips()
b:setVisible(c)
b:stopAllActions()
if c then
local d=1
local e=15
local f=CCMoveBy:create(d,ccp(0,e))
local g=CCMoveBy:create(d,ccp(0,-e))
local h=CCArray:create()
h:addObject(f)
h:addObject(g)
b:runAction(CCRepeatForever:create(CCSequence:create(h)))
end
end
function updateRed(a)local b=a._proxy:getTopKingState()a._img_reward_red:setVisible(b)end
function updateServerRed(a)
local b=a._proxy:getCanShowServerRed()
a._img_server_red:setVisible(b)
end
function initCdTimer(a)
a._lb_end:setText("")
local b=a._proxy:getIsOpen()
local c=g.databaseManager.topkingConfigReader:getOpenTime()
local d=g.timeManager:getServerTime()
local e=0
if b then
local f=g.databaseManager.topkingConfigReader:getEndTime()
e=f-d
a._lb_time_des:setText(lang("translate_993"))
else
e=c-d
a._lb_time_des:setText(lang("translate_994"))
end
a:removeCdTimer()
if e>0 then
a._left_cd_time=e
local h=function()
a._left_cd_time=a._left_cd_time-1
local b=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)
a._lb_time:setText(b)
end
local i=function()
a:removeCdTimer()
a:initCdTimer()
end
a._cd_timer=g.timerManager:addTimer(1,h,i,a._left_cd_time)
local j=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)
a._lb_time:setText(j)
else
a._lb_time_des:setText(" ")
a._lb_time:setText("")
a._lb_end:setText(lang("ui_2055"))
end
end
function entranceHandler(a)
local b=a._proxy:getCanShowTips()
if b then
a._proxy:setTipsTag(true)
end
a:updateTips()
g.moduleManager.open(g.panelNameConst.topKingMatchPanel)
end
function jinengHandler(a)
local b=a._proxy:getIsOpen()
if b then
g.moduleManager.open(g.panelNameConst.topKingServerPanel)
else
g.alertSuspend:showAlert(lang("translate_987"))
end
end
function rongyaoHandler(a)g.moduleManager.open(g.panelNameConst.topKingReviewPanel)end
function zhangKuangHandler(a)g.moduleManager.open(g.panelNameConst.topKingReportPanel)end
function funcHandler(a)g.moduleManager.open(g.panelNameConst.topKingFuncTip)end
_B(_M,"closeHandler",531)
function createEventTable(a)
local b={}
b["Button_return"]=function()a:closeHandler()end
b["Button_jineng"]=function()a:jinengHandler()end
b["Button_rongyao"]=function()a:rongyaoHandler()end
b["Button_zhankuang"]=function()a:zhangKuangHandler()end
b["Button_22"]=function()a:funcHandler()end
b["Button_entrance"]=function()a:entranceHandler()end
b["Image_bg2"]=function()a:entranceHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_jineng"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rongyao"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhankuang"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_22"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_entrance"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_bg2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function backScene(a)
super.backScene(a)
a:updateRed()
a:updateTips()
end end)
_R("game/modules/topKing/fight/TopKingGradeChangePanel",function(...) module(...,_SU"BasePanel",_PS)TopKingIntegralIcon=_RM"topKing.item.TopKingIntegralIcon"UIEffectUtil=require"ui.UIEffectUtil"GRADE_UP_ARM="duanweishengjiTX_ui"GRADE_DOWN_ARM="duanweijiangjiTX_ui"GUANGLUN_ARM="duanweishengjiTX_guanglun"STAR_SHOW_ARM="duanweishengjiTX_zaxing"BAND_FLASH_1="jinjiechenggong_hengfuguangTX_1"BAND_FLASH_2="jinjiechenggong_hengfuguangTX_2"
function ctor(a,b,c)super.ctor(a,b)a.grade=c a:loadRes()a:initPanel()a:setDataToUI()a:startMotion()end
function initPanel(a)a:setBlackBg()a.panel=g.baseJsonUI:new"UI_topKing_upgrade"a:addWidget(a.panel)a:initComp()end
function initComp(a)a.bgImg=a.panel:getUIByName"Image_bg"a.lightImg=a.panel:getUIByName"Image_light"a.titlePnl=a.panel:getUIByName"Panel_title"a.arrowImg=a.panel:getUIByName"Image_arrow"a.bGradeLab=a.panel:getUIByName"Label_before_grade"a.aGradeLab=a.panel:getUIByName"Label_after_grade"a.bPosPnl=a.panel:getUIByName"Panel_before_position"a.b3starPnl=a.panel:getUIByName"Panel_before_3star"a.bstarNumPnl=a.panel:getUIByName"Panel_before_starNum"a.bstarNumLab=a.panel:getUIByName"Label_before_starNum"a.aPosPnl=a.panel:getUIByName"Panel_after_position"a.a3starPnl=a.panel:getUIByName"Panel_after_3star"a.astarNumPnl=a.panel:getUIByName"Panel_after_starNum"a.astarNumLab=a.panel:getUIByName"Label_after_starNum"a.bAttr1=a.panel:getUIByName"Label_before_attrUp"a.bAttr2=a.panel:getUIByName"Label_before_attrSub"a.aAttr1=a.panel:getUIByName"Label_after_attrUp"a.aAttr2=a.panel:getUIByName"Label_after_attrSub"a.bStars={}a.aStars={}for b=1,3 do a.bStars["star"..b]=a.panel:getUIByName("Image_before_star"..b)a.bStars["starBg"..b]=a.panel:getUIByName("Image_before_starBg"..b)a.aStars["star"..b]=a.panel:getUIByName("Image_after_star"..b)a.aStars["starBg"..b]=a.panel:getUIByName("Image_after_starBg"..b)end end
function setDataToUI(a)local b=g.databaseManager.topkingIntegralReader local c=a.grade[1]local d=a.grade[2]a.bConfig=b:getRowById(c)a.aConfig=b:getRowById(d)a.bGradeLab:setText(b:getNameNotStarById(c))a.aGradeLab:setText(b:getNameNotStarById(d))a.bAttr1:setText(string.format("%d%%",a.bConfig.attribute[1][2]/100))a.bAttr2:setText(string.format("%d%%",a.bConfig.attribute[2][2]/100))a.aAttr1:setText(string.format("%d%%",a.aConfig.attribute[1][2]/100))a.aAttr2:setText(string.format("%d%%",a.aConfig.attribute[2][2]/100))if a.bConfig.show_class==1 then a.b3starPnl:setVisible(true)a.bstarNumPnl:setVisible(false)for e=1,3 do if e<=a.bConfig.star_num then a.bStars["star"..e]:setVisible(true)else a.bStars["star"..e]:setVisible(false)end end else a.b3starPnl:setVisible(false)a.bstarNumPnl:setVisible(true)a.bstarNumLab:setText("X"..a.bConfig.star_num)end if a.aConfig.show_class==1 then a.a3starPnl:setVisible(true)a.astarNumPnl:setVisible(false)for f=1,3 do if f<=a.aConfig.star_num then a.aStars["star"..f]:setVisible(true)else a.aStars["star"..f]:setVisible(false)end end else a.a3starPnl:setVisible(false)a.astarNumPnl:setVisible(true)a.astarNumLab:setText("X"..a.aConfig.star_num)end a.bPosIcon=TopKingIntegralIcon:new()a.bPosIcon:setIntegralId(c)a.bPosPnl:addChild(a.bPosIcon,1)a.aPosIcon=TopKingIntegralIcon:new()a.aPosIcon:setIntegralId(d)a.aPosPnl:addChild(a.aPosIcon,1)end
function startMotion(a)a:setOutSideClose(true,true)local b=function()if a.grade[4]then g.util:performWithDelay(a.panel,function()if not tolua.isnull(a)then a:close()end end,.1)end end if a.grade[1]<a.grade[2]then a.lightImg:setVisible(true)UIEffectUtil:playArmature(GRADE_UP_ARM,nil,ccp(0,0),30,a.titlePnl)UIEffectUtil:playArmatureOnce(BAND_FLASH_1,nil,ccp(0,0),33,a.titlePnl)UIEffectUtil:playArmatureOnce(BAND_FLASH_2,nil,ccp(0,0),33,a.titlePnl)UIEffectUtil:playArmature(GUANGLUN_ARM,nil,ccp(0,0),81,a.aPosPnl)UIEffectUtil:playFadeInAndMoveByThenBack(a.bPosPnl,1,12,503,0,4,-30,0)UIEffectUtil:playFadeIn(a.arrowImg,10,24)UIEffectUtil:playFadeInAndMoveByThenBack(a.aPosPnl,69,80,-503,0,4,30,0)UIEffectUtil:delayPlaySound(a.panel,1,496)UIEffectUtil:delayPlaySound(a.panel,10,511)UIEffectUtil:delayPlaySound(a.panel,10,434)UIEffectUtil:delayPlaySound(a.panel,69,452)UIEffectUtil:delayPlaySound(a.panel,69,417)local c=function()a:setOutSideClose(true,true)b()end UIEffectUtil:delayDoCallback(a.panel,5,c)if a.bConfig.class==a.aConfig.class and a.bConfig.show_class==1 then for d=1,3 do if d<=a.bConfig.star_num then a.aStars["star"..d]:setVisible(true)elseif d<=a.aConfig.star_num then a.aStars["star"..d]:setVisible(false)UIEffectUtil:playArmatureOnce(STAR_SHOW_ARM,nil,ccp(0,0),106,a.aStars["starBg"..d])local e=function()a.aStars["star"..d]:setVisible(true)end UIEffectUtil:delayDoCallback(a.panel,5,e)else a.aStars["star"..d]:setVisible(false)end end UIEffectUtil:delayPlaySound(a.panel,106,488)end else a.lightImg:setVisible(false)UIEffectUtil:playArmature(GRADE_DOWN_ARM,nil,ccp(0,0),23,a.titlePnl)UIEffectUtil:playFadeInAndMoveBy(a.bgImg,1,11,116,0)UIEffectUtil:playFadeInAndMoveBy(a.bPosPnl,14,18,20,0)UIEffectUtil:playFadeIn(a.arrowImg,21,25)UIEffectUtil:playFadeInAndMoveBy(a.aPosPnl,23,27,20,0)UIEffectUtil:delayPlaySound(a.panel,14,496)UIEffectUtil:delayPlaySound(a.panel,23,478)UIEffectUtil:delayPlaySound(a.panel,23,417)local f=function()a:setOutSideClose(true,true)b()end UIEffectUtil:delayDoCallback(a.panel,5,f)end end
function getName(a)return g.panelNameConst.topKingGradeChangePanel end
function loadRes(a)if a.grade[1]<a.grade[2]then g.assetManager:loadRes(string.format("common/%s",GRADE_UP_ARM))g.assetManager:loadRes(string.format("common/%s",GUANGLUN_ARM))g.assetManager:loadRes(string.format("common/%s",STAR_SHOW_ARM))g.assetManager:loadRes(string.format("heroProgress/%s",BAND_FLASH_1))g.assetManager:loadRes(string.format("heroProgress/%s",BAND_FLASH_2))else g.assetManager:loadRes(string.format("common/%s",GRADE_DOWN_ARM))end end
function removeRes(a)if a.grade[1]<a.grade[2]then g.assetManager:removeRes(string.format("common/%s",GRADE_UP_ARM))g.assetManager:removeRes(string.format("common/%s",GUANGLUN_ARM))g.assetManager:removeRes(string.format("common/%s",STAR_SHOW_ARM))g.assetManager:removeRes(string.format("heroProgress/%s",BAND_FLASH_1))g.assetManager:removeRes(string.format("heroProgress/%s",BAND_FLASH_2))else g.assetManager:removeRes(string.format("common/%s",GRADE_DOWN_ARM))end end
function clear(a)local b=a.grade[3]if b then b()end if a.bPosIcon then a.bPosIcon:dispose()a.bPosIcon:removeFromParentAndCleanup(true)a.bPosIcon=nil end if a.aPosIcon then a.aPosIcon:dispose()a.aPosIcon:removeFromParentAndCleanup(true)a.aPosIcon=nil end a:removeRes()a.grade=nil super.clear(a)end end)
_R("game/modules/topKing/fight/TopKingReportCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TopKingConst=_RC"TopKingConst"
TopKingReportProxy=_RM"topKing.fight.TopKingReportProxy"
function dispose(a)
a._proxy=nil
a._panel=nil
a:removeHeadIcon(a._win_icons)
a:removeHeadIcon(a._lose_icons)
super.dispose(a)
end
function removeHeadIcon(a,b)
if b and next(b)then
for c,d in ipairs(b)do
if d then d:removeFromParentAndCleanup(true)end
end
end
b=nil
end
function ctor(a,b,...)a._proxy=TopKingReportProxy:ins()a:initLayout()end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_battle_review_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_win_name=a._panel:getUIByName("Label_success_name")
a._lb_win_fight=a._panel:getUIByName("Label_success_zhanli")
a._lb_win_score=a._panel:getUIByName("Label_success_integral")
a._lb_lose_name=a._panel:getUIByName("Label_fail_name")
a._lb_lose_fight=a._panel:getUIByName("Label_fail_zhanli")
a._lb_lose_score=a._panel:getUIByName("Label_fail_integral")
g.util.addLabelStroke(a._lb_win_name)
g.util.addLabelStroke(a._lb_win_fight)
g.util.addLabelStroke(a._lb_win_score)
g.util.addLabelStroke(a._lb_lose_name)
g.util.addLabelStroke(a._lb_lose_fight)
g.util.addLabelStroke(a._lb_lose_score)
end
_B(_M,"setData",3008)
function updateLayout(a)
local b=a._data["win_data"]
local c=string.format(".s%s",b.server_id%10000)
local d=string.format("%s %s",(b["name"]or" "),(c or""))
a._lb_win_name:setText(d)
a._lb_win_fight:setText(b["fight_force"])
a._lb_win_score:setText(b["score"])
local e=a._data["lose_data"]
c=string.format(".s%s",e.server_id%10000)
d=string.format("%s %s",(e["name"]or" "),(c or""))
a._lb_lose_name:setText(d)
a._lb_lose_fight:setText(e["fight_force"])
a._lb_lose_score:setText(e["score"])
a:removeHeadIcon(a._win_icons)
a._win_icons={}
local f=b["arr_pos"]
for g,h in pairs(f)do
local i=a._panel:getUIByName("Panel_"..g)
local j=a:createIcon(h,b)
i:addChild(j)
table.insert(a._win_icons,j)
end
a:removeHeadIcon(a._lose_icons)
a._lose_icons={}
local k=e["arr_pos"]
for l,m in pairs(k)do
local n=a._panel:getUIByName("Panel_"..l.."_fail")
local o=a:createIcon(m,e)
n:addChild(o)
table.insert(a._lose_icons,o)
end
end
function createIcon(a,b,c)
local d=g.databaseManager.heroReader:getInfoById(b)
if d["isProtagonist"]then
local e=c["quality"]
local f=c["dress_id"]
local h=c["utid"]
local i=c["avatar_id"]or 0
local j=g.userHeadManager:getUserHead(nil,nil,60,60,h,nil,e,f)
local k=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,i,
nil,g.priceTypeConst.TYPE_2)
k:setHeadFrameId(i,60)
k:setPosition(ccp(30,30))
k:addNode(j)
return k
else
local l=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b,
nil,g.priceTypeConst.TYPE_2)
return l
end
end
function checkFightHandler(a)g.battleManager:playFightReport({fightReportId=a._data.brid})end
function createTabEvent(a)
local b={}
b["Button_look_over"]=function()a:checkFightHandler()end
return b
end
_B(_M,"createTabSound",1955) end)
_R("game/modules/topKing/fight/TopKingReportDto",function(...) module(...,seeall("lib.Class"),_PS)
TopKingConst=_RC"TopKingConst"
Stand_Pos={
["2"]=1,
["3"]=2,
["5"]=3,
["6"]=4,
["8"]=5,
["9"]=6
}
function new(a,b)return super.new(a,b)end
function ctor(a,b)
super.ctor(a)
if not b then
return
end
a.brid=b["brid"]
a.win_data=a:getNeedData(b["self"])
a.lose_data=a:getNeedData(b["opp"])
end
function getNeedData(a,b)
local c={}
if b then
c["name"]=b["uname"]
c["quality"]=b["quality"]
c["score"]=b["score"]
c["server_id"]=b["server_id"]
c["utid"]=b["utid"]
c["vip"]=b["vip"]
c["dress_id"]=b["dress_id"]
c["avatar_id"]=b["avatar_id"]
c["fight_force"]=b["fight_force"]
local d={}
if b["arrPos"]then
for e,f in pairs(b["arrPos"])do
local g=Stand_Pos[e]
d[g]=f
end
end
c["arr_pos"]=d
end
return c
end end)
_R("game/modules/topKing/fight/TopKingReportPanel",function(...) module(...,_SU"BasePanel",_PS)
TopKingReportProxy=_RM"topKing.fight.TopKingReportProxy"
TopKingReportCell=_RM"topKing.fight.TopKingReportCell"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TopKingConst=_RC"TopKingConst"
_B(_M,"dispose",3544)
function ctor(a,b,c)
super.ctor(a)
a._type=c or TopKingConst.REPORT_ALLFU
a._proxy=TopKingReportProxy:ins()
a._proxy:setCurType(a._type)
local d=a._proxy:getIsSendServer(a._type)
if d then
a._proxy:resetReportData()
a._proxy:checkDataAvialable(function()a:dataReady()end)
else
a:dataReady()
end
end
function dataReady(a)a:initLayout()a:updateList(TopKingConst.REPORT_ALLFU)end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_battle_review")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_allfu=a._panel:getUIByName("Button_benfu")
a._btn_fightfu=a._panel:getUIByName("Button_zhanqu")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_allfu,a._btn_fightfu}
local c={}
c[a._btn_allfu]=function()a:updateList(TopKingConst.REPORT_ALLFU)end
c[a._btn_fightfu]=function()a:updateList(TopKingConst.REPORT_ZHANQU)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
local d=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(d,TopKingReportCell,180,10)
end
function updateList(a,b)
a._type=b
local c=a._proxy:getReportDataByType(a._type)
if c then
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(c)
else
a._proxy:sendGetReport(a._type,function()
a:updateList(a._type)
end)
end
end
_B(_M,"closeHandler",143,"createEventTable",2637,"createTabSound",1966)
function getName(a)return g.panelNameConst.topKingReportPanel end end)
_R("game/modules/topKing/fight/TopKingReportProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil _cur_type=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_TOPKING_GET_TOP_BRID end
function _moduleRequestArgs(a)return{a._cur_type}end
function essentialData(a)return{g.mainData.topKingData,g.mainData.topKingReportData}end
function parseData(a,b)g.mainData.topKingReportData:setReportDataByType(b,a._cur_type)end
function setCurType(a,b)a._cur_type=b end
function getIsSendServer(a,b)
if not a:getReportDataByType(b)then
return true
else
return a:getNeedReset()
end
end
function getNeedReset(a,b)return g.mainData.topKingReportData:getNeedReset()end
function getReportDataByType(a,b)return g.mainData.topKingReportData:getReportDataByType(b)end
function resetReportData(a)g.mainData.topKingReportData:resetReportData()end
function sendGetReport(a,b,c)
if a:getReportDataByType(b)then
if c then
c()
end
else
g.network:sendMsg(g.netConst.CS_TOPKING_GET_TOP_BRID,function(a,d)
g.mainData.topKingReportData:setReportDataByType(a,b)
if c then
c()
end
end,{b})
end
end end)
_R("game/modules/topKing/item/TopKingIcon",function(...) module(...,_SU"BaseUI",_PS)
TopKingConst=_RC"TopKingConst"
_id=nil
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png"
}
QualityMap={
[TopKingConst.JIFEN_ID]=g.itemQualityConst.ITEN_QUALITY_ORANGE
}
PathMap={
[TopKingConst.JIFEN_ID]="gameImage/priceIcon/huoyuedian.png"
}
_B(_M,"dispose",1638,"removeIcon",4445)
function ctor(a,b,...)
super.ctor(a,b,...)
a._quality_icon=ImageView:create()
a._quality_icon:ignoreAnchorPointForPosition(false)
a._quality_icon:setAnchorPoint(ccp(0,0))
a:addChild(a._quality_icon)
a._icon=ImageView:create()
a._icon:ignoreAnchorPointForPosition(false)
a._icon:setAnchorPoint(ccp(0,0))
a._icon:setScale(0.83)
a:addChild(a._icon)
end
_B(_M,"setId",1341)
function setItemInfo(a,b)
local c=QualityMap[b]
a._quality_icon:loadTexture(ColorMap[c])
a._icon:loadTexture(PathMap[b])
local d=a._quality_icon:getSize()
a:setSize(d)
end
_B(_M,"createInstance",199) end)
_R("game/modules/topKing/item/TopKingIntegralIcon",function(...) module(...,_SU"BaseUI",_PS)_id=nil
function dispose(a)
a._id=nil
a:removeEffect()
a:removeIcon()
super.dispose(a)
end
_B(_M,"removeEffect",3188)
function removeIcon(a)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
end
a._icon=nil
end
_B(_M,"ctor",1532)
function setIntegralId(a,b)
a:removeEffect()
a:removeIcon()
a._id=b
a:setItemInfo(b)
end
function setItemInfo(a,b)
local c=g.databaseManager.topkingIntegralReader:getRowById(b)
local d=c["resource_effect"]
local e=c["resource_icon"]
if d then
a:addEffect(d,a:getEffectPath())
elseif e then
a._icon=ImageView:create()
local f=string.format("%s%s.png",a:getIconPath(),e)
a._icon:loadTexture(f)
a:addChild(a._icon)
a:setSize(a._icon:getSize())
end
end
function addEffect(a,b,c)
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path=c
a._effect_sprite=g.actionDisplayManager:getActionSprite(d)
a:addNode(a._effect_sprite)
a._effect_sprite:play()
a:setSize(a._effect_sprite:getContentSize())
end
function getEffectPath(a)return"common/"end
function getIconPath(a)return g.resPathConst.GameImage.."topKing/"end
_B(_M,"createInstance",199) end)
_R("game/modules/topKing/match/TopKingGradeItem",function(...) module(...,_SU"BaseListViewCell",_PS)
TopKingData=g.mainData.topKingData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TopKingIntegralIcon=_RM"topKing.item.TopKingIntegralIcon"
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_topKing_danGrading_info_cell")
a:addChild(a.panel)
a.myInfo=a.panel:getUIByName("Image_myInfo")
a.iconBg=a.panel:getUIByName("Panel_iconBg")
a.credit=a.panel:getUIByName("Label_credit")
a.gradeName=a.panel:getUIByName("Label_gradeName")
a.gradeImg=a.panel:getUIByName("Image_grade")
a.attr1=a.panel:getUIByName("Label_attrUp")
a.attr2=a.panel:getUIByName("Label_attrSub")
end
function setData(a,b,c)
super.setData(a,b,c)
local d=b[1]
local e=g.databaseManager.topkingIntegralReader
local f=e:getRowById(d)
if b[3]then
a.gradeName:setText(e:getNameNotStarById(d))
else
a.gradeName:setText(e:getNameById(d))
end
a.credit:setText(f.integral)
a.myInfo:setVisible(b[2])
a.icon=TopKingIntegralIcon:new()
a.icon:setIntegralId(d)
a.iconBg:addChild(a.icon)
a.icon:setScale(0.4)
local h=e:getDiPathById(d)
a.gradeImg:loadTexture(h)
a.attr1:setText(string.format("%d%%",f.attribute[1][2]/100))
a.attr2:setText(string.format("%d%%",f.attribute[2][2]/100))
end
function clearData(a)
if a.icon then
a.icon:dispose()
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
super.clearData(a)
end
function dispose(a)
if a.icon then
a.icon:dispose()
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
super.dispose(a)
end end)
_R("game/modules/topKing/match/TopKingGradePanel",function(...) module(...,_SU"BasePanel",_PS)
TopKingData=g.mainData.topKingData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TopKingGradeItem=_RM"topKing.match.TopKingGradeItem"
_B(_M,"ctor",2790)
function initPanel(a)
a:setOutSideClose(true)
a.panel=g.baseJsonUI:new("UI_topKing_danGrading_info")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
a.credit=a.panel:getUIByName("Label_credit")
local b=a.panel:getUIByName("ListView_gradeInfo")
b:setDirection(1)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.gradeInfoLVA=ListViewWithBaseCellAdapter:new()
a.gradeInfoLVA:regUI(b,TopKingGradeItem,160,10,1,560,0)
local c=TopKingData:getScore()
local d=g.databaseManager.topkingIntegralReader:getIdByScore(c)
local e=g.databaseManager.topkingConfigReader:getConfig().legend_grade
local f
if d>e then
f=e
else
f=d
end
local h={}
for i=e,1,-1 do
local j=(i==f)
local k=(i==e)
table.insert(h,{i,j,k})
end
a.gradeInfoLVA:resetData(h)
a.gradeInfoLVA:jumpToIndex(e+1-f)
a.credit:setText(c)
end
function getName(a)return g.panelNameConst.topKingGradePanel end
function clear(a)
if a.gradeInfoLVA then
a.gradeInfoLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/topKing/match/TopKingInMatchingPanel",function(...) module(...,_SU"BasePanel",_PS)TopKingMatchProxy=_RM"topKing.match.TopKingMatchProxy"_max_second=0 _is_waiting=nil _is_success=nil
function dispose(a)a._proxy=nil a._is_send=nil a._lst_index=nil a._max_second=nil a._is_success=nil a._enemy_is_real=nil a._my_lihui=a:removeLiHui(a._my_lihui)a._enemy_lihui=a:removeLiHui(a._enemy_lihui)a:removeTimer()a:removeNoter()super.dispose(a)end
function removeTimer(a)if a._pipei_timer then g.timerManager:removeTimer(a._pipei_timer)end a._pipei_timer=nil end
_B(_M,"removeLiHui",2778)
function removeNoter(a)removeNotification(g.noteConst.NOTE_TOPKING_MATCH_SUCCESS,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_TOPKING_MATCH_SUCCESS,a.receiveMatchSuccess,a)end
function ctor(a,b,c)super.ctor(a)a._proxy=TopKingMatchProxy:ins()a:dataReady()end
function dataReady(a)a._is_send=nil a._lst_index=nil a._is_waiting=0 a:initLayout()a:updateMyInfo()a:updateEnemyInfo()a:initPipeiTimer()a:addNoter()a:sendMatch()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_topKing_mate"a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a._lb_wei=a._panel:getUIByName"Label_dan_grading_my"a._lb_name=a._panel:getUIByName"Label_name_my"a._lb_fight=a._panel:getUIByName"Label_zhanli_my"a._lb_enemy_wei=a._panel:getUIByName"Label_dan_grading"a._lb_enemy_name=a._panel:getUIByName"Label_name"a._lb_enemy_fight=a._panel:getUIByName"Label_zhanli"a._lb_time=a._panel:getUIByName"Label_time"a._lb_pipei=a._panel:getUIByName"Label_pipei"a._lb_time:setText""g.util.addLabelStroke(a._lb_wei)g.util.addLabelStroke(a._lb_name)g.util.addLabelStroke(a._lb_fight)g.util.addLabelStroke(a._lb_enemy_wei)g.util.addLabelStroke(a._lb_enemy_name)g.util.addLabelStroke(a._lb_enemy_fight)g.util.addLabelStroke(a._lb_time)g.util.addLabelStroke(a._lb_pipei)a._panel_my=a._panel:getUIByName"Panel_position_my"a._panel_enemy=a._panel:getUIByName"Panel_position_mate"a._btn_cancel_auto=a._panel:getUIByName"Button_cancel"a._btn_cancel_auto:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._btn_cancel_auto:setVisible(a._proxy:getIsAutoMatch())end
function updateMyInfo(a)local b=g.mainData.userdata.dress_id local c=g.mainData.userdata.sex local d=g.databaseManager.fashionReader:getRowById(b)local e=d.lihui_id[c]a._my_lihui=g.spineSpriteManager:getLihuiSprite(e)a._my_lihui:setScale(.9)a._panel_my:addChild(a._my_lihui)a._lb_name:setText(g.mainData.userdata.uname)local f=a._proxy:getScore()a._inter_id=g.databaseManager.topkingIntegralReader:getIdByScore(f)local h=g.databaseManager.topkingIntegralReader:getNameById(a._inter_id)a._lb_wei:setText(h)a._lb_fight:setText(g.mainData.userdata.fc)end
function updateEnemyInfo(a)if a._enemy_is_real then return end a._enemy_lihui=a:removeLiHui(a._enemy_lihui)local b={}local c=g.databaseManager.topkingIntegralReader:getLength()local d=math.max(1,a._inter_id-8)local e=math.min(a._inter_id+8,c)for f=d,e do table.insert(b,f)end local h=g.databaseManager.topkingConfigReader:getConfig()local i=h.robot_name local j=h.robot_fight local k=h.robot_image math.randomseed(os.clock())local l=math.random(#i)local m=math.random(#j)local n=math.random(#b)local o=math.random(#k)if a._lst_index then while a._lst_index==image_index do o=math.random(#k)end end a._lst_index=image_index local p=b[n]local q=g.databaseManager.topkingIntegralReader:getNameById(p)a._lb_enemy_wei:setText(q)local r=""local s=a._proxy:getServerList()or{}if#s>0 then local t=math.random(#s)r=string.format(".s%s",s[t]%10000)end a._lb_enemy_name:setText(i[l]..r)a._lb_enemy_fight:setText(j[m])a._enemy_lihui=g.spineSpriteManager:getLihuiSprite(k[o])a._enemy_lihui:setScale(.9)a._panel_enemy:addChild(a._enemy_lihui)local u=function()if a and not tolua.isnull(a)then a:updateEnemyInfo()end end g.util:performWithDelay(a,u,.2)end
function updateRealEnemyInfo(a)if not a._fight_data then return end local b=a._fight_data.myFightData.oppoInfo if b then a._enemy_is_real=true a._enemy_lihui=a:removeLiHui(a._enemy_lihui)local c=b.dress_id local d=b.htid local e=g.databaseManager.heroReader:getInfoById(d)local f local h=e.sex if c then local i=g.databaseManager.fashionReader:getRowById(c)f=i.lihui_id[h]else f=e.lh_id end a._enemy_lihui=g.spineSpriteManager:getLihuiSprite(f)a._enemy_lihui:setScale(.9)a._panel_enemy:addChild(a._enemy_lihui)local j=string.format(".s%s",b.server_id%10000)a._lb_enemy_name:setText(b.name..j)local k=b.score local l=g.databaseManager.topkingIntegralReader:getNameByScore(k)a._lb_enemy_wei:setText(l)a._lb_enemy_fight:setText(b.fc)end end
function initPipeiTimer(a)a._time=1 local b=1 local c={".","..","..."}math.randomseed(os.clock())local d=math.random(3)local e=function()a._time=a._time+1 a._lb_time:setText(a._time..lang"ui_2502")local b=lang"translate_998"..c[a._time%3+1]a._lb_pipei:setText(b)if a._is_waiting>0 then if a._is_success then a:updateRealEnemyInfo()a:enterFight()end a._is_waiting=a._is_waiting+1 end if not a._is_success and a._time>30 then a._proxy:setIsAutoMatch(false)a:closeHandler()end end a._lb_time:setText(a._time..lang"ui_2502")a._pipei_timer=g.timerManager:addTimer(1,e)end
function enterFight(a)if a._fight_data then a._is_waiting=0 if a._proxy:getIsSkip()then a._proxy:handlerSkipBattle(a._fight_data)else g.battleManager:creatFight(g.fightConst.TOP_KING_FIGHT,{data=a._fight_data})end a:closeHandler()end end
function sendMatch(a)if a._is_send then return end a._is_send=true a._is_waiting=1 a._proxy:sendMatch()end
function receiveMatchSuccess(a,b)a._is_success=true a._fight_data=b.data a:updateRealEnemyInfo()a:enterFight()end
_B(_M,"closeHandler",143)
function cancelAutoMatch(a)a._proxy:setIsAutoMatch(false)a._btn_cancel_auto:setVisible(false)end
function createEventTable(a)local b={}b.Button_cancel=function()a:cancelAutoMatch()end return b end
function createTabSound(a)local b={}b.Button_cancel=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getName(a)return g.panelNameConst.topKingInMatchingPanel end end)
_R("game/modules/topKing/match/TopKingMatchPanel",function(...) module(...,_SU"BasePanel",_PS)TopKingMatchProxy=_RM"topKing.match.TopKingMatchProxy"TopKingIntegralIcon=_RM"topKing.item.TopKingIntegralIcon"UIEffectUtil=require"ui.UIEffectUtil"
function dispose(a)a._proxy=nil a:removeCdTimer()a._my_lihui=a:removeLiHui(a._my_lihui)a._inter_icon=a:removeIntegralIcon(a._inter_icon)a:removeRes()a:removeNoter()super.dispose(a)end
_B(_M,"removeCdTimer",2562,"removeLiHui",2778,"removeIntegralIcon",3401)
function loadRes(a)g.assetManager:loadRes"common/BG_pipeiduishouTX"end
function removeRes(a)g.assetManager:removeRes"common/BG_pipeiduishouTX"end
function removeNoter(a)removeNotification(g.noteConst.NOTE_TOPKING_TASK_UPDATE,a)removeNotification(g.noteConst.NOTE_TOPKING_GET_REWARD,a)removeNotification(g.noteConst.NOTE_TOPKING_MATCH_RED,a)removeNotification(g.noteConst.NOTE_TOPKING_REFRESH,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_TOPKING_TASK_UPDATE,a.updateTaskRed,a)regNotification(g.noteConst.NOTE_TOPKING_GET_REWARD,a.updateRewardRed,a)regNotification(g.noteConst.NOTE_TOPKING_MATCH_RED,a.updateMatchRed,a)regNotification(g.noteConst.NOTE_TOPKING_REFRESH,a.updateLayout,a)end
function ctor(a,b,c)super.ctor(a)a._proxy=TopKingMatchProxy:ins()a._proxy:checkDataAvialable(function()a:dataReady()end)end
function dataReady(a)a:loadRes()a:initLayout()a:initCdTimer()a:updateLayout()a:updateMyInfo()a:addNoter()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_topKing_matching_main"a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a._panel_my=a._panel:getUIByName"Panel_position"a._lb_name=a._panel:getUIByName"Label_name"a._lb_fight=a._panel:getUIByName"Label_zhanli"a._lb_jifen=a._panel:getUIByName"Label_jifen"a._lb_ben_rank=a._panel:getUIByName"Label_benfu_rank"a._lb_fight_rank=a._panel:getUIByName"Label_zhanqu_rank"a._lb_all_rank=a._panel:getUIByName"Label_quanfu_rank"a._lb_next_jifen=a._panel:getUIByName"Label_next_integral"a._lb_jifen_des=a._panel:getUIByName"Label_des_integral"a._lb_time_des=a._panel:getUIByName"Label_des"a._lb_time=a._panel:getUIByName"Label_time"a._lb_end=a._panel:getUIByName"Label_end"a._lb_duanwei=a._panel:getUIByName"Label_dan_grading"g.util.addLabelStroke(a._lb_name)g.util.addLabelStroke(a._lb_fight)g.util.addLabelStroke(a._lb_time_des)g.util.addLabelStroke(a._lb_time)g.util.addLabelStroke(a._lb_end)g.util.addLabelStroke(a._lb_jifen)g.util.addLabelStroke(a._lb_ben_rank)g.util.addLabelStroke(a._lb_fight_rank)g.util.addLabelStroke(a._lb_all_rank)g.util.addLabelStroke(a._lb_next_jifen)g.util.addLabelStroke(a._lb_duanwei)g.util.addLabelStroke(a._lb_jifen_des)a._btn_match=a._panel:getUIByName"Button_matching"a._btn_match:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._btn_automatch=a._panel:getUIByName"Button_auto"a._btn_automatch:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._lb_open_level=a._panel:getUIByName"Label_open_level"local b=g.mainData.userdata.currentConfig.topKing_auto_limit if false and g.mainData.userdata.level<b[1]and g.mainData.userdata.vip<b[2]then g.util:shader(a._btn_automatch,1,false)a._lb_open_level:setVisible(true)else g.util:shader(a._btn_automatch,0,false)a._lb_open_level:setVisible(false)end g.util.addLabelStroke(a._lb_open_level)a._panel:getUIByName"Button_log":enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._btn_get=a._panel:getUIByName"Button_get"a._btn_get:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._panel_get=a._panel:getUIByName"Panel_get_reward"a._img_di=a._panel:getUIByName"Image_di"local c=g.databaseManager.topkingConfigReader:getConfig()a._lb_match_des=a._panel:getUIByName"Label_des_0"a._lb_match_des:setText(c.tips)g.util.addLabelStroke(a._lb_match_des)a._img_task_red=a._panel:getUIByName"Image_tsak_red"a._img_reward_red=a._panel:getUIByName"Image_get_red"a._img_match_red=a._panel:getUIByName"Image_red"a._img_auto_red=a._panel:getUIByName"Image_red_auto"a._panel_star=a._panel:getUIByName"Panel_star"a._panel_legend=a._panel:getUIByName"Panel_chuanshuo"a._lb_star_num=a._panel:getUIByName"Label_star_num"g.util.addLabelStroke(a._lb_star_num)UIEffectUtil:playArmature("BG_pipeiduishouTX",nil,ccp(568,320),1,a._panel,0)a._list_view=a._panel:getUIByName"ListView_show"a:initDailyReward()g.util.addLabelStroke(a._panel:getUIByName"Label_skip_des")a._check_box=a._panel:getUIByName"CheckBox_3"a._check_box:setVisible(a._proxy:checkCanJumpFight())local function d(b,c)AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)if c==CHECKBOX_STATE_EVENT_SELECTED then a._proxy:sendSetIsSkip(true)elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then a._proxy:sendSetIsSkip(false)end end a._check_box:setSelectedState(a._proxy:getIsSkip())a._check_box:addEventListenerCheckBox(d)end
function initCdTimer(a)local b=a._proxy:getIsOpen()local c=g.databaseManager.topkingConfigReader:getOpenTime()local d=g.timeManager:getServerTime()local e=0 a:updateRewardRed()if b then a._btn_match:setVisible(true)a._btn_automatch:setVisible(true)a._panel_get:setVisible(false)local f=g.databaseManager.topkingConfigReader:getEndTime()e=f-d a._lb_time_des:setText(lang"translate_993")a._check_box:setVisible(a._proxy:checkCanJumpFight())a._check_box:setSelectedState(a._proxy:getIsSkip())else a._btn_match:setVisible(false)a._btn_automatch:setVisible(false)a._panel_get:setVisible(true)e=c-d a._lb_time_des:setText(lang"translate_994")a._check_box:setVisible(false)end a:removeCdTimer()a._lb_end:setText""if e>0 then a._left_cd_time=e local h=function()a._left_cd_time=a._left_cd_time-1 local b=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)a._lb_time:setText(b)end local i=function()a:removeCdTimer()a:initCdTimer()end a._cd_timer=g.timerManager:addTimer(1,h,i,a._left_cd_time)local j=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)a._lb_time:setText(j)else a._lb_time_des:setText" "a._lb_time:setText""a._lb_end:setText(lang"ui_2055")end end
function initDailyReward(a)a._list_view:removeAllItems()a._list_view:setItemsMargin(20)local b=a._proxy:getMaxScore()local c=g.databaseManager.topkingIntegralReader:getIdByScore(b)if c then local d=g.databaseManager.topkingIntegralReader:getRowById(c)local e=d.reward for f,h in ipairs(e)do local i=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_4,true)a._list_view:pushBackCustomItem(i)end end end
function updateMyInfo(a)a._my_lihui=a:removeLiHui()local b=g.mainData.userdata.dress_id local c=g.mainData.userdata.sex local d=g.databaseManager.fashionReader:getRowById(b)local e=d.lihui_id[c]a._my_lihui=g.spineSpriteManager:getLihuiSprite(e)a._panel_my:addChild(a._my_lihui,0)local f=g.mainData.playerTitleData:getMyTitle()a._my_lihui:addTitle(f)a._lb_name:setText(g.mainData.userdata.uname)a._lb_fight:setText(g.mainData.userdata.fc)end
function updateLayout(a)a:updateBaseInfo()a:updateWeiLayer()a:updateTaskRed()a:updateRewardRed()a:updateMatchRed()end
function updateBaseInfo(a)local b=a._proxy:getScore()a._lb_jifen:setText(b)local c=a._proxy:getInnerRank()if c>0 then a._lb_ben_rank:setText(c)else a._lb_ben_rank:setText(lang"armRecuit_9")end local d=a._proxy:getCrossRank()if d>0 then a._lb_fight_rank:setText(d)else a._lb_fight_rank:setText(lang"armRecuit_9")end a._lb_all_rank:setText"0"end
function updateWeiLayer(a)local b=a._proxy:getScore()local c=g.databaseManager.topkingIntegralReader:getIdByScore(b)local d=g.databaseManager.topkingIntegralReader:getNameNotStarById(c)a._lb_duanwei:setText(d)a._inter_icon=a:removeIntegralIcon(a._inter_icon)a._inter_icon=TopKingIntegralIcon:new()a._inter_icon:setIntegralId(c)local e=a._panel:getUIByName"Panel_dan_grading_position"e:addChild(a._inter_icon)local f=g.databaseManager.topkingIntegralReader:getDiPathById(c)if f then a._img_di:loadTexture(f)end local h=g.databaseManager.topkingIntegralReader:getRowById(c)local i=h.star_num local j=h.show_class if j and j>0 then a._panel_star:setVisible(true)a._panel_legend:setVisible(false)for k=1,3 do local l=a._panel:getUIByName(string.format("Image_star%s_liang",k))local m=false if i>=k then m=true end l:setVisible(m)end else a._panel_star:setVisible(false)a._panel_legend:setVisible(true)a._lb_star_num:setText("x"..i)end local n=c+1 local o=g.databaseManager.topkingIntegralReader:getLength()if n>o then a._lb_jifen_des:setText(lang"translate_996")a._lb_next_jifen:setText" "else local p=g.databaseManager.topkingIntegralReader:getRowById(n)local q=p.integral local r=q-b a._lb_jifen_des:setText(lang"translate_997")a._lb_next_jifen:setText(r)end end
function updateRewardRed(a)local b=a._proxy:getRewardRed()local c=lang"ui_627"if b then c=lang"ui_1428"g.util:shader(a._btn_get,0,true)else g.util:shader(a._btn_get,1,true)end a._btn_get:setTitleText(c)a._img_reward_red:setVisible(b)end
function updateTaskRed(a)local b=a._proxy:getTaskRed()a._img_task_red:setVisible(b)end
function updateMatchRed(a)local b=a._proxy:getMatchRed()a._img_match_red:setVisible(b)local c=g.mainData.userdata.currentConfig.topKing_auto_limit if g.mainData.userdata.level>=c[1]or g.mainData.userdata.vip>=c[2]then a._img_auto_red:setVisible(b)else a._img_auto_red:setVisible(false)end end
_B(_M,"rankHandler",2367,"taskHandler",1180)
function matchHandler(a)local b=a._proxy:getIsAutoMatch()if a._proxy:checkCurIsMatchTime(true)and not b then g.moduleManager.open(g.panelNameConst.topKingInMatchingPanel)end end
function automatchHandler(a)local b=g.mainData.userdata.currentConfig.topKing_auto_limit if g.mainData.userdata.level<b[1]and g.mainData.userdata.vip<b[2]then g.alertSuspend:showAlert(string.format(lang"translate_1778",b[1],b[2]))return end local c=a._proxy:getIsAutoMatch()if a._proxy:checkCurIsMatchTime(true)and not c then a._proxy:setIsAutoMatch(true)g.moduleManager.open(g.panelNameConst.topKingInMatchingPanel)end end
function getRewardHandler(a)a._proxy:sendGetReward()end
function logHandler(a)g.moduleManager.open(g.panelNameConst.topKingGradePanel)end
_B(_M,"formationHandler",1144)
function closeHandler(a)a._proxy:setIsAutoMatch(false)a:close()end
function createEventTable(a)local b={}b.Button_return=function()a:closeHandler()end b.Button_rank=function()a:rankHandler()end b.Button_matching=function()a:matchHandler()end b.Button_auto=function()a:automatchHandler()end b.Button_log=function()a:logHandler()end b.Button_task=function()a:taskHandler()end b.Button_get=function()a:getRewardHandler()end b.Button_formation=function()a:formationHandler()end return b end
_B(_M,"backPanel",1007)
function createTabSound(a)local b={}b.Button_return=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_rank=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_matching=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_auto=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_log=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_task=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_get=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getName(a)return g.panelNameConst.topKingMatchPanel end end)
_R("game/modules/topKing/match/TopKingMatchProxy",function(...) module(...,_SC"BaseProxy",_PS)CopyAccountDto=_RS"copy.CopyAccountDto"_ins=nil _is_auto_match=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",331)
function _moduleRequestArgs(a)return{0}end
_B(_M,"essentialData",37,"parseData",1255,"getIsOpen",920)
function getMaxScore(a)return g.mainData.topKingData:getMaxScore()end
_B(_M,"getScore",922)
function getLstScore(a)return g.mainData.topKingData:getLstScore()end
function getInnerRank(a)return g.mainData.topKingData:getInnerRank()end
_B(_M,"getCrossRank",921,"getServerList",923)
function checkCurIsMatchTime(a,b)return g.mainData.topKingData:checkCurIsMatchTime(b)end
function getTaskRed(a)return g.mainData.topKingTaskData:checkHasTaskReward()end
function getRewardRed(a)return g.mainData.topKingData:checkCanGetReward()end
function getMatchRed(a)return g.mainData.topKingData:checkShowMatchRed()end
function getIsSkip(a)return g.mainData.topKingData:getIsSkip()end
function sendMatch(a)g.network:sendMsg(g.netConst.CS_TOPKING_MATCH,function(b,c)if b.ret=="ok"then g.mainData.topKingData:setMatchRedState(true)g.mainData.topKingData:setScore(b.score)g.mainData.topKingData:setInnerRank(b.newInnerRank)g.mainData.topKingData:setCrossRank(b.newCrossRank)g.mainData.topKingTaskData:successMatched(b.result)local d=a:getScore()local e=a:getLstScore()local f=function()if a._is_auto_match then if a:checkCurIsMatchTime()then g.moduleManager.open(g.panelNameConst.topKingInMatchingPanel)else a._is_auto_match=nil end end end local h=g.databaseManager.topkingIntegralReader:getIdByScore(d)local i=g.databaseManager.topkingIntegralReader:getIdByScore(e)local j if h~=i then j=function()g.moduleManager.open(g.panelNameConst.topKingGradeChangePanel,{i,h,f,a._is_auto_match})end else j=f end local k={}local l=b.battleRecord local m=b.player.va_extra local n=g.mainData.userdata local o={myInfo={name=g.mainData.userdata.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc(),htid=g.mainData.userdata.utid},oppoInfo={name=m.uname,quality=m.quality,fc=m.fight_force,htid=m.utid,dress_id=m.dress_id,score=b.player.score,server_id=b.player.server_id}}k.formationInfo={myInfo=o.myInfo,oppoInfo=o.oppoInfo,formation=b.formation}k.battleRecord=l local p=g.databaseManager.topkingConfigReader:getConfig()k.myFightData=o k.battle_bg=p.battle_background k.call_back=j k.fightReportId=b.brid k.result=b.result k.percentScore=b.percentScore k.auto_close=a._is_auto_match k.result=b.result sendNotification(g.noteConst.NOTE_TOPKING_MATCH_SUCCESS,k)elseif b.ret=="time_err"then g.alertSuspend:showAlert(lang"translate_988")g.moduleManager.close(g.panelNameConst.topKingInMatchingPanel)end end,{},true)end
function handlerSkipBattle(a,b)if not b then g.moduleManager.close(g.panelNameConst.topKingInMatchingPanel)return end if b.result then a:fightSuccess(b)else a:fightFailed(b)end end
function fightSuccess(a,b)local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_TOP_KING c.fightReport=b.battleRecord c.battleBg=b.battle_bg c.fightReportId=b.fightReportId c.myInfo=b.myFightData.myInfo c.friendInfo=b.myFightData.oppoInfo c.formationInfo=b.formationInfo c.auto_close=b.auto_close c.isHideShowData=true c.hideReplay=true local d=b.myFightData.oppoInfo.server_id local e=string.format(".s%s",d%10000)c.friendInfo.name=c.friendInfo.name..e local f=b.percentScore or 0 local h=g.mainData.topKingData:getLstScore()local i=g.mainData.topKingData:getScore()local j=i-h-f if j>0 then c.scoreTips=lang"translate_991"..j else c.scoreTips=lang"translate_992"..j end if f>0 then c.addScoreTips="+"..f..lang"translate_1084"end local k=b.call_back c.backCb=function()if k then k()end g.moduleManager.close(g.panelNameConst.copySuccessPanel)end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})sendNotification(g.noteConst.NOTE_TOPKING_REFRESH)end
function fightFailed(a,b)local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_TOP_KING c.fightReport=b.battleRecord c.battleBg=b.battle_bg c.fightReportId=b.fightReportId c.myInfo=b.myFightData.myInfo c.friendInfo=b.myFightData.oppoInfo c.formationInfo=b.formationInfo c.auto_close=b.auto_close c.isHideReplay=true c.isHideShowData=true c.isHideLinkListMotion=true local d=b.myFightData.oppoInfo.server_id local e=string.format(".s%s",d%10000)c.friendInfo.name=c.friendInfo.name..e c.hideReplay=true local f=b.percentScore or 0 local h=g.mainData.topKingData:getLstScore()local i=g.mainData.topKingData:getScore()local j=i-h-f if j>0 then c.scoreTips=lang"translate_991"..j else c.scoreTips=lang"translate_992"..j end if f>0 then c.addScoreTips="+"..f..lang"translate_1084"end local k=b.call_back c.backCb=function()if k then k()end g.moduleManager.close(g.panelNameConst.copyFailPanel)end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})sendNotification(g.noteConst.NOTE_TOPKING_REFRESH)end
function sendGetReward(a)if g.mainData.topKingData:checkCanGetReward(true)then g.network:sendMsg(g.netConst.CS_TOPKING_GET_DAILY_REWARD,function(b,c)if b=="ok"then local d=a:getMaxScore()local e=g.databaseManager.topkingIntegralReader:getIdByScore(d)if e then local f=g.databaseManager.topkingIntegralReader:getRowById(e)local h=f.reward g.rewardManager:addRewardsByFixTb(h,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)g.mainData.topKingData:getDailyReward()end end end,{})end end
_B(_M,"checkCanJumpFight",102)
function sendSetIsSkip(a,b,c)local d=g.databaseManager.topkingConfigReader and g.databaseManager.topkingConfigReader:getJumpFightVipLevel()or 0 if tonumber(g.mainData.userdata.vip or 0)<d then g.mainData.topKingData:setIsSkip(b)if c then c()end return true end if not a:checkCanJumpFight(true)then return end local e=0 if b then e=1 end g.network:sendMsg(g.netConst.CS_TOPKING_SET_SKIP,function(a,d)if a=="ok"then g.mainData.topKingData:setIsSkip(b)if c then c()end end end,{e})return true end
function setIsAutoMatch(a,b)a._is_auto_match=b end
function getIsAutoMatch(a)return a._is_auto_match end end)
_R("game/modules/topKing/rank/TopKingRankSelftem",function(...) module(...,_SU"BaseUI",_PS)
RanklistProxy=_RM"ranklist.RanklistProxy"
_data=nil
_type=nil
_proxy=nil
function dispose(a)
a._type=nil
a._data=nil
a._proxy=nil
a:removeHeadImage()
super.dispose(a)
end
function removeHeadImage(a)
if a._img_head then
a._img_head:removeFromParentAndCleanup(true)
a._img_head=nil
end
if a._head_frame then
a._head_frame:dispose()
a._head_frame:removeFromParentAndCleanup(true)
end
a._head_frame=nil
end
function ctor(a)
super.ctor(a)
a._proxy=RanklistProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_rank_myself")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._img_icon=a._panel:getUIByName("Image_icon")
a._lb_name=a._panel:getUIByName("Label_name")
a._panel_rank=a._panel:getUIByName("Panel_rankNumber")
a._lb_my_rank=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,-2)
a._lb_my_rank:setScale(0.6)
a._lb_my_rank:setAnchorPoint(0.5,0)
a._lb_my_rank:setPosition(ccp(50,4))
a._panel_rank:addChild(a._lb_my_rank)
a._img_ming=a._panel:getUIByName("Image_word_ming")
a._img_di=a._panel:getUIByName("Image_dan_grading")
a._img_no_rank=a._panel:getUIByName("Image_weishangbang")
a._img_force=a._panel:getUIByName("Image_zhanli")
a._lb_power=a._panel:getUIByName("Label_number")
a._lb_jifen=a._panel:getUIByName("Label_integral")
a._lb_head_name=a._panel:getUIByName("Label_dan_grading")
local b=a._panel:getUIByName("Label_integral_des")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_jifen)
g.util.addLabelStroke(a._lb_head_name)
g.util.addLabelStroke(b)
end
_B(_M,"setData",2317)
function updateView(a)
if not a._data then
return
end
local b=ccc3(0x1d,0xd7,0xfd)
local c=a._data.quality
if c==0 then
c=1
end
local d=ccc3(g.qualityColourConst.getColourByQualityId(c))
if a._data["rank_num"]>0 then
a._panel_rank:setVisible(true)
a._lb_my_rank:setText(a._data["rank_num"])
a._img_no_rank:setVisible(false)
else
a._panel_rank:setVisible(false)
a._img_no_rank:setVisible(true)
end
a._lb_name:setText(a._data["uname"]..a._data["serverName"])
a._lb_name:setColor(d)
a._lb_power:setText(a._data["fighting"])
local e=g.mainData.topKingData:getScore()
a._lb_jifen:setText(e)
local f=g.databaseManager.topkingIntegralReader:getIdByScore(e)
local h=g.databaseManager.topkingIntegralReader:getNameById(f)
a._lb_head_name:setText(h)
local i=g.databaseManager.topkingIntegralReader:getDiPathById(f)
if i then
a._img_di:loadTexture(i)
end
a:setHeadImage()
end
function setHeadImage(a)
a:removeHeadImage()
local b=g.mainData.herosData:getMajorHeroInfo():getQuality()
local c=g.mainData.userdata.dress_id
a._img_head=g.userHeadManager:getUserHead(g.pid,nil,80,80,g.mainData.userdata.utid,
g.noteConst.RANKLIST_HEAD_ICON_READY,b,c)
a:addHeadImage()
local d=g.mainData.userdata.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,d,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(d,80)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_icon:addChild(a._head_frame)
end
function addHeadImage(a)
a._img_head:ignoreAnchorPointForPosition(false)
a._img_head:setAnchorPoint(ccp(0.5,0.5))
a._img_icon:addNode(a._img_head)
end
_B(_M,"createInstance",239) end)
_R("game/modules/topKing/rank/TopKingRanklistCell",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
RanklistProxy=_RM"ranklist.RanklistProxy"
_B(_M,"dispose",976)
function ctor(a)
super.ctor(a)
a._img_choose=a.contentPanel:getUIByName("Image_choose")
a._img_choose:setVisible(false)
a._img_bg=a.contentPanel:getUIByName("Image_bg")
a._head_icon=a.contentPanel:getUIByName("Image_iconBg")
a._lb_name=a.contentPanel:getUIByName("Label_name")
a._img_di=a.contentPanel:getUIByName("Image_dan_grading")
a._img_fight=a.contentPanel:getUIByName("Image_word_zhanli")
a._panel_fight=a.contentPanel:getUIByName("Panel_zhanli")
a._lb_fight=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a._panel_fight:addChild(a._lb_fight)
a._lb_jifen=a.contentPanel:getUIByName("Label_integral")
a._lb_head_name=a.contentPanel:getUIByName("Label_dan_grading")
local b=a.contentPanel:getUIByName("Label_integral_des")
a.contentPanel:addEvent(a:createEventTable())
a.contentPanel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_jifen)
g.util.addLabelStroke(a._lb_head_name)
g.util.addLabelStroke(b)
end
function getContentPanel(a)return g.baseJsonUI:new("UI_topKing_rank_cell")end
function refreshContent(a)
a._img_fight:setVisible(true)
a:clearData()
a.note_headIcon=string.format("%s_%s_%s",g.noteConst.RANKLIST_CONTENT_READY,a.proxy.tabIndex,a.contentIndex)
if hasNotification(a.note_headIcon,a)==false then regNotification(a.note_headIcon,a._headLoaded,a)end
local b=ccc3(0x1d,0xd7,0xfd)
a._lb_name:setColor(b)
local c=a.data.quality
if c==0 then
c=1
end
local d=ccc3(g.qualityColourConst.getColourByQualityId(c))
a._lb_name:setText(a.data["uname"]..a.data["serverName"])
a._lb_name:setColor(d)
a._lb_fight:setText(a.data["fighting"])
local e=a.data["score"]
a._lb_jifen:setText(e)
local f=g.databaseManager.topkingIntegralReader:getIdByScore(e)
local h=g.databaseManager.topkingIntegralReader:getNameById(f)
a._lb_head_name:setText(h)
local i=g.databaseManager.topkingIntegralReader:getDiPathById(f)
if i then
a._img_di:loadTexture(i)
end
if a.proxy:checkHeadCanClicked(a.contentIndex)then
a._head_icon:setTouchEnabled(true)
else
a._head_icon:setTouchEnabled(false)
end
a:setHeadImage()
end
function setHeadImage(a)
local b=a.data.quality
local c=a.data.dress_id
a:_removeHeadImage()
a.headImage=g.userHeadManager:getUserHead(a.data.pid,nil,80,80,a.data.utid,a.note_headIcon,b,c)
a:_addHeadImage()
local d=a.data.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,d,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(d,80)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._head_icon:addChild(a._head_frame)
end
function _headLoaded(a,b)
a:_removeHeadImage()
a.headImage=b.data
a:_addHeadImage()
end
_B(_M,"_addHeadImage",3790,"_removeHeadImage",4984)
function clearData(a)
if a.note_headIcon and hasNotification(a.note_headIcon,a)then
removeNotification(a.note_headIcon,a)
end
a.note_headIcon=nil
a:_removeHeadImage()
end
function headHanlder(a)
if g.ranklistConst.KING_BENFU==a.proxy.tabIndex then
if a.proxy:checkHeadCanClicked(a.contentIndex)then
local b=a.proxy:getFriendMoreData(a.contentIndex)
g.moduleManager.open(g.panelNameConst.friendMorePanel,b)
end
end
end
_B(_M,"setSelected",1641,"cancelSelected",1640)
function bgHandler(a,b)
if not a.data then
return
end
local c=true
if a.data.utid then
sendNotification(g.noteConst.RANKLIST_SELECTED_USER,a.data)
end
if not b then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
end
local d={}
d["rank"]=a.contentIndex
sendNotification(g.noteConst.NOTE_RANKLIST_SELECTED,d)
end
_B(_M,"createTabSound",1987,"createEventTable",4207) end)
_R("game/modules/topKing/review/TopKingReviewItem",function(...) module(...,_SU"BaseUI",_PS)
TopKingReviewProxy=_RM"topKing.review.TopKingReviewProxy"
_proxy=nil
_info=nil
_B(_M,"dispose",2508)
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=TopKingReviewProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_show_cell")
a._con_size=a._panel:getSize()
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_title=a._panel:getUIByName("Image_dan_grading")
a._lb_name=a._panel:getUIByName("Label_name_my")
a._lb_inter_name=a._panel:getUIByName("Label_dan_grading_my")
a._lb_force=a._panel:getUIByName("Label_zhanli_my")
g.util.addLabelStroke(a._lb_inter_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_force,ccc3(0,0,0))
end
function setInfo(a,b)a._info=b a:updateLayout()end
function updateLayout(a)
if not a._info then
return
end
local b=string.format(".s%s",a._info.server_id%10000)
local c=string.format("%s %s",(a._info["uname"]or" "),(b or""))
a._lb_name:setText(c)
local d=a._info["quality"]or 0
local e=ccc3(g.qualityColourConst.getColourByQualityId(d))
a._lb_name:setColor(e)
local f=a._info["fight_force"]or 0
a._lb_force:setText(tostring(f))
local h=a._info["score"]or 0
local i=g.databaseManager.topkingIntegralReader:getIdByScore(h)
local j=g.databaseManager.topkingIntegralReader:getNameById(i)
a._lb_inter_name:setText(j)
local k=g.databaseManager.topkingIntegralReader:getDiPathById(i)
if k then
a._img_title:loadTexture(k)
end
a:removeLihui()
local l=a._info["dress_id"]
local m=a._info["utid"]
local n=g.databaseManager.heroReader:getInfoById(m)
local o=nil
local p=n["sex"]
if l then
local q=g.databaseManager.fashionReader:getRowById(l)
o=q["lihui_id"][p]
else
o=n["lh_id"]
end
if o then
local r=a._panel:getUIByName("Panel_hero_position")
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(o)
a._lihui_sprite:setAnchorPoint(ccp(0.5,0))
a._lihui_sprite:setScale(0.6)
r:addChild(a._lihui_sprite)
end
end
_B(_M,"removeLihui",3191,"createInstance",239) end)
_R("game/modules/topKing/review/TopKingReviewPanel",function(...) module(...,_SU"BasePanel",_PS)
TopKingReviewProxy=_RM"topKing.review.TopKingReviewProxy"
TopKingReviewItem=_RM"topKing.review.TopKingReviewItem"
TabButtonList=_RU"TabButtonList"
TopKingConst=_RC"TopKingConst"
_cur_season_time=nil
_type=nil
function dispose(a)
a._proxy=nil
a._cur_season_time=nil
a._type=nil
a:removeReviewItems()
a:removeNoter()
super.dispose(a)
end
function removeReviewItems(a)
if a._items then
for b,c in pairs(a._items)do
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a._items=nil
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_TOPKING_UPDATE_TOP,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_TOPKING_UPDATE_TOP,a.updateTop,a)end
function ctor(a,b,c)
super.ctor(a)
a._type=c or TopKingConst.TOP_ALLFU
a._proxy=TopKingReviewProxy:ins()
a._proxy:setCurType(a._type)
local d=a._proxy:getIsSendServer(a._type)
if d then
a._proxy:checkDataAvialable(function()a:dataReady()end)
else
a:dataReady()
end
end
function dataReady(a)
a:initLayout()
a:updateView(a._type)
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_show")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_benfu=a._panel:getUIByName("Button_benfu")
a._btn_fightfu=a._panel:getUIByName("Button_zhanqu")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_benfu,a._btn_fightfu}
local c={}
c[a._btn_benfu]=function()a:updateView(TopKingConst.TOP_ALLFU)end
c[a._btn_fightfu]=function()a:updateView(TopKingConst.TOP_ZHANQU)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a._lb_view=a._panel:getUIByName("Label_jieshu")
g.util.addLabelStroke(a._lb_view)
a._panel:getUIByName("Button_select"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function updateTop(a)
local b=a._panel:getUIByName("Panel_one")
local c=a._panel:getUIByName("Panel_two")
local d=a._panel:getUIByName("Panel_three")
a:removeReviewItems()
local e=a._proxy:getCurSelectTime()
local f=a._proxy:getTopUserByTime(a._type,e)
if f then
a._items={}
local h={b,c,d}
for i,j in ipairs(f)do
local k=h[i]
local l=TopKingReviewItem:new()
l:setInfo(j)
k:addChild(l)
table.insert(a._items,l)
end
end
if e then
local m=e+g.databaseManager.topkingConfigReader:getAllLastTime()
a._lb_view:setText(a._proxy:getShowTextByTime(e,m))
else
a._lb_view:setText("")
end
end
function updateView(a,b)
a._type=b
a._proxy:setCurType(a._type)
a:updateTop()
end
function selectHandler(a)g.moduleManager.open(g.panelNameConst.topKingSelectSeasonPanel)end
_B(_M,"closeHandler",143)
function createEventTable(a)
local b={}
b["Button_return"]=function()a:closeHandler()end
b["Button_select"]=function()a:selectHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_select"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.topKingReviewPanel end end)
_R("game/modules/topKing/review/TopKingReviewProxy",function(...) module(...,_SC"BaseProxy",_PS)
TopKingConst=_RC"TopKingConst"
_ins=nil
_cur_season_time=nil
_cur_type=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)
if a:getIsOpen()then
local b=g.databaseManager.topkingConfigReader:getLstOpenTime()
if b then
return g.netConst.CS_TOPKING_GET_HIS_TOP
end
else
return g.netConst.CS_TOPKING_GET_TOP
end
end
function _moduleRequestArgs(a)
if a:getIsOpen()then
local b=g.databaseManager.topkingConfigReader:getLstOpenTime()
if b then
return{b}
end
end
end
function essentialData(a)return{g.mainData.topKingData}end
function parseData(a,b)
if not b then
return
end
if b["pl"]then
g.mainData.topKingData:setTopUserByData(b["pl"],TopKingConst.TOP_ALLFU,a._cur_season_time)
end
if b["cross"]then
g.mainData.topKingData:setTopUserByData(b["cross"],TopKingConst.TOP_ZHANQU,a._cur_season_time)
end
end
function setCurType(a,b)a._cur_type=b end
function getIsSendServer(a,b)
local c=false
local d=nil
if a:getIsOpen()then
d=g.databaseManager.topkingConfigReader:getLstOpenTime()
else
d=g.databaseManager.topkingConfigReader:getOpenTime()
end
if d then
a._cur_season_time=d
if not a:getTopUserByTime(b,d)then
c=true
end
end
return c
end
_B(_M,"getIsOpen",920)
function getCurSelectTime(a)return a._cur_season_time end
function setCurSelectTime(a,b)a._cur_season_time=b end
function getTopUserByTime(a,b,c)return g.mainData.topKingData:getTopUserByTime(b,c)end
function sendGetHisTop(a,b,c)
if a:getTopUserByTime(a._cur_type,b)then
a._cur_season_time=b
sendNotification(g.noteConst.NOTE_TOPKING_UPDATE_TOP)
else
g.network:sendMsg(g.netConst.CS_TOPKING_GET_HIS_TOP,function(c,d)
a._cur_season_time=b
g.mainData.topKingData:setTopUserByData(c,type,b)
if c["pl"]then
g.mainData.topKingData:setTopUserByData(c["pl"],TopKingConst.TOP_ALLFU,b)
end
if c["cross"]then
g.mainData.topKingData:setTopUserByData(c["cross"],TopKingConst.TOP_ZHANQU,b)
end
sendNotification(g.noteConst.NOTE_TOPKING_UPDATE_TOP)
end,{b},true)
end
end
function getSeasonList(a)
local b=g.databaseManager.topkingConfigReader:getRecentlyOpenTime()
return b
end
function getShowTextByTime(a,b,c)
local d=""
if b and c then
local e=g.timeUtil:getDateByTime(b)
d=e.year.."."..string.format("%02d",e.month).."."..string.format("%02d",e.day)
e=g.timeUtil:getDateByTime(c)
d=d.."-"..e.year.."."..string.format("%02d",e.month).."."..
string.format("%02d",e.day)
end
return d
end end)
_R("game/modules/topKing/review/TopKingSeasonCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TopKingReviewProxy=_RM"topKing.review.TopKingReviewProxy"
_B(_M,"dispose",959)
function ctor(a)
super.ctor(a)
a._proxy=TopKingReviewProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_select_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_season=a._panel:getUIByName("Label_des")
g.util.addLabelStroke(a._lb_season)
a._img_select=a._panel:getUIByName("Image_select")
a._panel:addTouchEventListener(function(b,c)a:selected(b,c)end)
end
function selected(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(65)
a._isSelect=not a._isSelect
a:updateSelect(a._isSelect)
local d={}
d["select"]=a._isSelect
d["info"]=a._data["start_time"]
d["index"]=a._index
sendNotification(g.noteConst.NOTE_TOPKING_SELECT_SEASON,d)
end
end
_B(_M,"setData",3637)
function updateLayout(a)
if not a._data then
return
end
local b=a._data["start_time"]
local c=a._data["end_time"]
local d=a._proxy:getShowTextByTime(b,c)
a._lb_season:setText(d..lang("translate_999"))
a._isSelect=false
local e=a._proxy:getCurSelectTime()
if e and e==b then
a._isSelect=true
end
a:updateSelect(a._isSelect)
end
_B(_M,"updateSelect",2015,"createTabEvent",533,"createTabSound",533) end)
_R("game/modules/topKing/review/TopKingSelectSeasonPanel",function(...) module(...,_SU"BasePanel",_PS)
TopKingReviewProxy=_RM"topKing.review.TopKingReviewProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TopKingSeasonCell=_RM"topKing.review.TopKingSeasonCell"
_proxy=nil
_cur_select_time=nil
_lst_select_time=nil
function dispose(a)
a._proxy=nil
a._cur_select_time=nil
a._lst_select_time=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_TOPKING_SELECT_SEASON,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_TOPKING_SELECT_SEASON,a.updateSelect,a)end
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=TopKingReviewProxy:ins()
a._cur_select_time=a._proxy:getCurSelectTime()
a._lst_select_time=a._cur_select_time
a:dataReady()
end
_B(_M,"dataReady",2523)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_select")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:getUIByName("Button_select"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._list_view=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,TopKingSeasonCell,90,10)
a._panel:getUIByName("Button_select"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function updateList(a)local b=a._proxy:getSeasonList()or{}a._list_adapter:resetData(b)end
function updateSelect(a,b)
local c=b["data"]
local d=c["select"]
local e=c["info"]
if d then
a._cur_select_time=e
else
a._cur_select_time=nil
end
a._proxy:setCurSelectTime(a._cur_select_time)
a:updateList()
end
function selectHandler(a)
print("----------- self._cur_select_time = ",a._cur_select_time)
if a._cur_select_time then
a._proxy:sendGetHisTop(a._cur_select_time)
else
a._proxy:setCurSelectTime(a._lst_select_time)
end
a:close()
end
function clickOutSideHandler(a)a._proxy:setCurSelectTime(a._lst_select_time)a:close()end
function createEventTable(a)
local b={}
b["Button_select"]=function()a:selectHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_select"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.topKingSelectSeasonPanel end end)
_R("game/modules/topKing/server/TopKingServerAttrCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TopKingServerProxy=_RM"topKing.server.TopKingServerProxy"
_B(_M,"dispose",959,"ctor",2398)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_serverSkill_cell2")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_property_des")
g.util.addLabelStroke(a._lb_name)
a._lb_value=a._panel:getUIByName("Label_value")
g.util.addLabelStroke(a._lb_value)
end
_B(_M,"setData",3637)
function updateLayout(a)
if not a._data then
return
end
a._lb_name:setText(a._data["name"]..":")
a._lb_value:setText(a._data["cur_vale"]*100 .."%")
end
_B(_M,"createTabEvent",533,"createTabSound",533) end)
_R("game/modules/topKing/server/TopKingServerCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TopKingServerProxy=_RM"topKing.server.TopKingServerProxy"
_B(_M,"dispose",959,"ctor",2398)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_serverSkill_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_title")
a._lb_level=a._panel:getUIByName("Label_lv")
a._lb_add=a._panel:getUIByName("Label_value")
a._lb_des=a._panel:getUIByName("Label_property")
a._lb_next_add=a._panel:getUIByName("Label_next_value")
a._lb_next_des=a._panel:getUIByName("Label_next_des")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_level)
g.util.addLabelStroke(a._lb_add)
g.util.addLabelStroke(a._lb_des)
g.util.addLabelStroke(a._lb_next_add)
g.util.addLabelStroke(a._lb_next_des)
a._lb_exp=a._panel:getUIByName("Label_schedule")
a._progress_bar=a._panel:getUIByName("ProgressBar_68")
a._progress_bar:setPercent(0)
g.util.addLabelStroke(a._lb_exp)
local b=a._panel:getUIByName("Label_lv_des")
g.util.addLabelStroke(b)
a._panel:getUIByName("Button_upgrade"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._img_icon=a._panel:getUIByName("Image_icon")
end
_B(_M,"setData",3637)
function updateLayout(a)
if not a._data then
return
end
a._lb_name:setText(a._data["name"])
a._lb_level:setText(a._data["level"])
a._lb_des:setText(a._data["des"])
a._lb_add:setText(a._data["cur_vale"]*100 .."%")
if a._data.level>=a._data.level_limit then
a._progress_bar:setPercent(100)
a._lb_next_des:setText(lang("ui_2457"))
a._lb_next_add:setText("")
else
local b=a._data.cur_exp/a._data.next_exp*100
a._progress_bar:setPercent(b)
a._lb_next_des:setText(lang("ui_2085"))
a._lb_next_add:setText(a._data["next_value"]*100 .."%")
end
a._lb_exp:setText(a._data.cur_exp.."/"..a._data.next_exp)
local c=g.resPathConst.GameImage.."topKing/"..a._data.config["icon"]..".png"
a._img_icon:loadTexture(c)
end
function levelHandler(a)
if a._data["level"]>=a._data["level_limit"]then
g.alertSuspend:showAlert(lang("legion_build_maxlevel_tips"))
return
end
local b={}
b["id"]=a._data["id"]
g.moduleManager.open(g.panelNameConst.topKingServerLevelUpPanel,b)
end
function createTabEvent(a)
local b={}
b["Button_upgrade"]=function()a:levelHandler()end
return b
end
_B(_M,"createTabSound",1979) end)
_R("game/modules/topKing/server/TopKingServerDto",function(...) module(...,seeall("lib.Class"),_PS)TopKingConst=_RC"TopKingConst"
_B(_M,"new",2693)
function ctor(a,b,c)
c=c or{}
a.id=b
a.config=g.databaseManager.topkingServerSkilldReader:getRowById(b)
a.name=a.config.name
a.des=a.config.des
a.level_limit=a.config["lv_limit"]
a.level=c.level or 0
a.lst_level=a.level
a.exp=c.exp or 0
a.lst_exp=a.exp
a:calculateAttr()
a:calculateExp()
super.ctor(a)
end
function calculateAttr(a)
a.attr_map=nil
a.cur_vale=0
a.next_value=0
local b=a.config["attribute"]
if b then
a.attr_map={}
for c,d in pairs(b)do
local e=d[1]
local f=d[2]
a.attr_map[e]=f/10000*a.level
a.cur_vale=f/10000*a.level
a.next_value=f/10000*(a.level+1)
end
end
a.integral_add=nil
local g=a.config["integral_add"]
if g then
a.integral_add=g/10000*a.level
a.cur_vale=g/10000*a.level
a.next_value=g/10000*(a.level+1)
end
a.integral_pro=nil
local h=a.config["integral_pro"]
if h then
a.integral_pro=h/10000*a.level
a.cur_vale=h/10000*a.level
a.next_value=h/10000*(a.level+1)
end
end
function calculateExp(a)
if type(a.config)~="table"then return end
local b=a.config["exp_id"]
a.level=tonumber(a.level)or 0
a.level_limit=tonumber(a.level_limit)or 0
if not b then a.cur_exp=0;a.next_exp=0;return end
if a.level>=a.level_limit then
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(b,a.level-1)
a.cur_exp=c
a.next_exp=c
else
local d=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(b,a.level)
if a.level==0 then
a.cur_exp=a.exp
else
local e=g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(b,a.level)
a.cur_exp=a.exp-e
end
a.next_exp=d
end
end
function setLevelAndExp(a,b,c)
if b then
a.level=b
if a.level~=a.lst_level then
a:calculateAttr()
end
a.lst_level=a.level
end
if c then
a.exp=c
if a.exp~=a.lst_exp then
a:calculateExp()
end
a.lst_exp=a.exp
end
end
function getAllNeedExp(a)
if a.level>=a.level_limit then
return 0
else
local b=a.config["exp_id"]
local c=g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(b,a.level_limit)
return c-a.exp
end
end
function resetServer(a)
a.level=0
a.exp=0
a:calculateAttr()
a:calculateExp()
end end)
_R("game/modules/topKing/server/TopKingServerLevelUpPanel",function(...) module(...,_SU"BasePanel",_PS)
TopKingServerProxy=_RM"topKing.server.TopKingServerProxy"
TopKingConst=_RC"TopKingConst"
_server_id=nil
_cost_type=nil
function dispose(a)a._server_id=nil super.dispose(a)end
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._server_id=c["id"]
a._sure_back=c["sureCb"]
a._proxy=TopKingServerProxy:ins()
a:dataReady()
end
function dataReady(a)
a:initLayout()
a:updateLayout()
a._buy_num=0
local b=a._proxy:getPoint()
a._max_point_exp=a._proxy:getPointCanAddExp(b)
a:updateBuyNum(1)
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_serverSkill_upgrade")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_title=a._panel:getUIByName("Label_title")
a._lb_num=a._panel:getUIByName("Label_num")
a._lb_cost=a._panel:getUIByName("Label_huoyuedian")
a._lb_exp=a._panel:getUIByName("Label_schedule")
a._progress_exp=a._panel:getUIByName("ProgressBar_68")
a._lb_level=a._panel:getUIByName("Label_lv")
a._img_icon=a._panel:getUIByName("Image_icon")
a._lb_des=a._panel:getUIByName("Label_des")
a._img_gold=a._panel:getUIByName("Image_gold")
a._img_point=a._panel:getUIByName("Image_active_point")
g.util.addLabelStroke(a._lb_num)
g.util.addLabelStroke(a._lb_cost)
g.util.addLabelStroke(a._lb_exp)
g.util.addLabelStroke(a._lb_level)
g.util.addLabelStroke(a._lb_title)
g.util.addLabelStroke(a._lb_des)
a._panel:getUIByName("Button_use"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function updateLayout(a)
local b=a._proxy:getServerDtoById(a._server_id)
a._lb_title:setText(b["name"])
a._lb_level:setText(b["level"])
a._lb_exp:setText(b["cur_exp"].."/"..b["next_exp"])
local c=b["cur_exp"]/b["next_exp"]*100
a._progress_exp:setPercent(c)
local d=g.resPathConst.GameImage.."topKing/"..b["config"]["icon"]..".png"
a._img_icon:loadTexture(d)
a._all_need_exp=b:getAllNeedExp()
local e=g.databaseManager.topkingConfigReader:getExpByNeedPoint()
local f=a._proxy:getPoint()
if f>=e then
a._cost_type=TopKingConst.POINT_COST_TYPE
a._lb_des:setText(lang("ui_2041"))
a._img_gold:setVisible(false)
else
a._cost_type=TopKingConst.GOLD_COST_TYPE
a._lb_des:setText(lang("translate_1097"))
a._img_point:setVisible(false)
end
end
function updateBuyNum(a,b)
a._buy_num=b
if a._buy_num<0 then
a._buy_num=0
end
if a._cost_type==TopKingConst.POINT_COST_TYPE then
local c=math.min(a._all_need_exp,a._max_point_exp)
a._buy_num=math.min(a._buy_num,c)
a._all_cost=a._proxy:getCostByExpAndType(a._buy_num,a._cost_type)
a._lb_cost:setColor(ccc3(0xff,0xf8,0xd0))
else
a._buy_num=math.min(a._buy_num,a._all_need_exp)
a._all_cost=a._proxy:getCostByExpAndType(a._buy_num,a._cost_type)
local d=g.mainData.userdata:getGoldRecharge()
if a._all_cost>d then
a._lb_cost:setColor(ccc3(0xff,0x1e,0x1e))
else
a._lb_cost:setColor(ccc3(0xff,0xf8,0xd0))
end
end
a._lb_num:setText(a._buy_num)
a._lb_cost:setText(a._all_cost)
end
function onButtonConfirm(a)
if a._buy_num>0 then
a._proxy:sendLevelUpServer(a._server_id,a._cost_type,a._all_cost,function()
if a._sure_back then
a._sure_back()
end
if a and not tolua.isnull(a)then
a:close()
end
end)
end
end
_B(_M,"onButtonChangeNum",1250)
function createEventTable(a)
local b={}
b["Button_use"]=function()a:onButtonConfirm()end
b["Button_reduce"]=function()a:onButtonChangeNum(-1)end
b["Button_reduce10"]=function()a:onButtonChangeNum(-10)end
b["Button_add"]=function()a:onButtonChangeNum(1)end
b["Button_add10"]=function()a:onButtonChangeNum(50)end
return b
end
function createTabSound(a)
local b={}
b["Button_use"]=2
b["Button_reduce"]=64
b["Button_reduce10"]=64
b["Button_add"]=64
b["Button_add10"]=64
return b
end
function getName(a)return g.panelNameConst.topKingServerLevelUpPanel end end)
_R("game/modules/topKing/server/TopKingServerPanel",function(...) module(...,_SU"BasePanel",_PS)
TopKingServerProxy=_RM"topKing.server.TopKingServerProxy"
TopKingServerCell=_RM"topKing.server.TopKingServerCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TopKingServerAttrCell=_RM"topKing.server.TopKingServerAttrCell"
function dispose(a)
a._proxy=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
if a._att_adapter then
a._att_adapter:dispose()
end
a._att_adapter=nil
a:removeNoter()
a:removeBindable()
super.dispose(a)
end
function addBindable(a)g.mainData.topKingData:bindSetter("_point",a.updateBaseInfo,a)end
function removeBindable(a)g.mainData.topKingData:unbindSetter("_point",a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_TOPKING_SERVER_LEVELUP,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_TOPKING_SERVER_LEVELUP,a.updateServerCell,a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=TopKingServerProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:initLayout()
a:updateLayout()
a:addBindable()
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_serverSkill")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("Label_des")
g.util.addLabelStroke(b)
local c=a._panel:getUIByName("Label_title")
g.util.addLabelStroke(c)
a._lb_point=a._panel:getUIByName("Label_huoyuedian")
g.util.addLabelStroke(a._lb_point)
local d=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(d,TopKingServerCell,200,20)
local e=a._panel:getUIByName("ListView_value")
a._att_adapter=ListViewWithBaseCellAdapter:new()
a._att_adapter:regUI(e,TopKingServerAttrCell,30,20,2,300,50)
end
function updateLayout(a)
a:updateBaseInfo()
a:updateAttList()
a:updateServerList()
end
function updateBaseInfo(a)local b=a._proxy:getPoint()a._lb_point:setText(b)end
function updateAttList(a)
if a._att_adapter then
local b=a._proxy:getShowServerList()or{}
a._att_adapter:resetData(b)
end
end
function updateServerList(a)
if a._list_adapter then
local b=a._proxy:getShowServerList()or{}
a._list_adapter:resetData(b)
end
end
function updateServerCell(a,b)
local c=b["data"]
local d=c
local e=a._proxy:getServerDtoById(d)
if e and a._list_adapter then
a._list_adapter:changeDataAtIndex(d,e)
end
a:updateAttList()
end
_B(_M,"taskHandler",1180,"closeHandler",143)
function createEventTable(a)
local b={}
b["Button_return"]=function()a:closeHandler()end
b["Button_task"]=function()a:taskHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_task"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"backPanel",1007)
function getName(a)return g.panelNameConst.topKingServerPanel end end)
_R("game/modules/topKing/server/TopKingServerProxy",function(...) module(...,_SC"BaseProxy",_PS)
TopKingConst=_RC"TopKingConst"
_ins=nil
_server_list=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_TOPKING_GET_SERVER_SKILL end
_B(_M,"_moduleRequestArgs",37)
function essentialData(a)return{g.mainData.topKingData,g.mainData.topKingServerData}end
function parseData(a,b)g.mainData.topKingServerData:setServerList(b)end
_B(_M,"getIsOpen",920)
function getPoint(a)return g.mainData.topKingData:getPoint()end
function getServerList(a)return g.mainData.topKingServerData:getServerList()end
function getServerDtoById(a,b)return g.mainData.topKingServerData:getServerById(b)end
function getShowServerList(a)
local b={}
local c=a:getServerList()or{}
for d,e in pairs(c)do
table.insert(b,e)
end
local f=function(a,b)
return a["id"]<b["id"]
end
table.sort(b,f)
return c
end
function getPointCanAddExp(a,b)
local c=g.databaseManager.topkingConfigReader:getExpByNeedPoint()
local d=math.floor(b/c)
return d
end
function getCostByExpAndType(a,b,c)
if c==TopKingConst.POINT_COST_TYPE then
local d=g.databaseManager.topkingConfigReader:getExpByNeedPoint()
return d*b
elseif c==TopKingConst.GOLD_COST_TYPE then
local e=g.databaseManager.topkingConfigReader:getExpByNeedGold()
return e*b
end
end
function checkCostIsEnough(a,b,c)
if b==TopKingConst.POINT_COST_TYPE then
local d=a:getPoint()
if c>d then
g.alertSuspend:showAlert(lang("translate_1093"))
return
end
return true
elseif b==TopKingConst.GOLD_COST_TYPE then
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,c,true)then
return
end
return true
end
end
function sendLevelUpServer(a,b,c,d,e)
if not a:checkCostIsEnough(c,d)then
return
end
g.network:sendMsg(g.netConst.CS_TOPKING_LEVELUP_SKILL,function(f,g)
a:successLevelUp(f,b,c,d)
if e then
e()
end
end,{b,c,d})
end
function successLevelUp(a,b,c,d,e)
local f=b[tostring(c)]
if f then
local h=a:getServerDtoById(c)
h:setLevelAndExp(f["level"],f["exp"])
local i=""
if d==TopKingConst.POINT_COST_TYPE then
g.mainData.topKingData:delPoint(e)
i=string.format(lang("translate_1094"),e,h["name"])
else
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,e)
i=string.format(lang("translate_1095"),e,h["name"])
end
g.alertSuspend:showAlert(i)
sendNotification(g.noteConst.NOTE_TOPKING_SERVER_LEVELUP,c)
end
end end)
_R("game/modules/topKing/task/TopKingTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TopKingConst=_RC"TopKingConst"
TopKingTaskProxy=_RM"topKing.task.TopKingTaskProxy"
TopKingIcon=_RM"topKing.item.TopKingIcon"
PathMap={
[TopKingConst.JIFEN_ID]="jsonUI/publicSource/icon/public_icon_huoyuedian.png"
}
_B(_M,"dispose",2510,"removeItems",4689)
function ctor(a,b,...)a._proxy=TopKingTaskProxy:ins()a:initLayout()end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_task_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_progress=a._panel:getUIByName("Label_progress")
a._lb_progress_num=a._panel:getUIByName("Label_progress_num")
a._panel_icon=a._panel:getUIByName("Panel_position")
a._btn_gain=a._panel:getUIByName("Button_get")
a._img_have_gotten=a._panel:getUIByName("Image_gotten")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_progress)
g.util.addLabelStroke(a._lb_progress_num)
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a._lb_name:setText(a._data.name)
if a._data.icon and#a._data.icon>0 then
a:createIcon(a._data.icon[1])
else
a:createIcon(a._data.point_mark)
end
a:dealRewards()
a:dataChange()
end
function dealRewards(a)
a:removeItems()
a._items={}
local b=0
local c=1
if a._data.point>0 then
local d=a:getRewardIcon(TopKingConst.JIFEN_ID,a._data.point)
a:addChild(d)
local e=160+c*125
d:setPosition(ccp(e,20))
table.insert(a._items,d)
c=c+1
end
for f,g in ipairs(a._data.rewards)do
local h=a:getRewardIcon(g)
a:addChild(h)
local i=160+c*125
h:setPosition(ccp(i,20))
c=c+1
table.insert(a._items,h)
end
end
function dataChange(a)
local b=a._data:getCompleteNum()
if a._data.target_num~=nil then
if b>a._data.target_num then
b=a._data.target_num
end
a._lb_progress_num:setText(string.format("(%d/",b))
a._lb_progress:setText(string.format("%d)",a._data.target_num))
else
a._lb_progress:setText(" ")
a._lb_progress_num:setText(" ")
end
a._btn_gain:setVisible(true)
a._img_have_gotten:setVisible(false)
if a._data.status==TopKingConst.STATUS_COMPLETE then
a._btn_gain:setVisible(false)
a._img_have_gotten:setVisible(true)
g.util:shader(a._panel,1,true)
else
g.util:shader(a._panel,0,true)
if b>=a._data.target_num then
g.util:shader(a._btn_gain,0,true)
a._btn_gain:setTouchEnabled(true)
else
g.util:shader(a._btn_gain,1,true)
a._btn_gain:setTouchEnabled(false)
end
end
end
_B(_M,"createIcon",7311,"getRewardIcon",7789,"completeCall",2,"getRewardHandler",2339,"createTabEvent",2625,"createTabSound",1945) end)
_R("game/modules/topKing/task/TopKingTaskDto",function(...) module(...,seeall("lib.Class"),_PS)TopKingConst=_RC"TopKingConst"
_B(_M,"new",2030)
function ctor(a,b)
a.id=b
local c=g.databaseManager.topkingTaskReader:getRowById(b)
a.name=c.name
a.icon=c.icon
a.point_mark=c.activePoint_mark
a.rewards=c.task_reward or{}
a.point=c.task_active_point or{}
a.type=c.type
if c.reset>0 then
a.reset=true
else
a.reset=false
end
a.target_num=c.num or 0
a.status=TopKingConst.STATUS_START
super.ctor(a)
end
function getCompleteNum(a)
local b=0
if a.reset then
if a.type==TopKingConst.TASK_TYPE_1 then
b=g.mainData.topKingTaskData:getTodayAtkNum()
elseif a.type==TopKingConst.TASK_TYPE_2 then
b=g.mainData.topKingTaskData:getTodaySucNum()
end
else
if a.type==TopKingConst.TASK_TYPE_1 then
b=g.mainData.topKingTaskData:getSeasonAtkNum()
elseif a.type==TopKingConst.TASK_TYPE_2 then
b=g.mainData.topKingTaskData:getSeasonSucNum()
end
end
if a.type==TopKingConst.TASK_TYPE_3 then
b=g.mainData.topKingData:getMaxScore()
end
return b or 0
end
function updateStatus(a,b)
if b~=nil then
a.status=tonumber(b)
if a.status==TopKingConst.STATUS_COMPLETE then
a.complete_num=a.target_num
end
end
end
function resetTask(a)a.status=TopKingConst.STATUS_START a.complete_num=0 end end)
_R("game/modules/topKing/task/TopKingTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
TopKingTaskProxy=_RM"topKing.task.TopKingTaskProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TopKingTaskCell=_RM"topKing.task.TopKingTaskCell"
TabButtonList=_RU"TabButtonList"
_B(_M,"dispose",4038)
function removeNoter(a)removeNotification(g.noteConst.NOTE_TOPKING_TASK_UPDATE,a)end
function addNoter(a)regNotification(g.noteConst.NOTE_TOPKING_TASK_UPDATE,a.updateList,a)end
function ctor(a,b,c)
super.ctor(a)
a._proxy=TopKingTaskProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:initLayout()
a:setOutSideClose(true)
a:addNoter()
a._type=1
a:updateList()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_task")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_daily=a._panel:getUIByName("Button_tab1")
a._btn_season=a._panel:getUIByName("Button_tab2")
a.tabButtons=TabButtonList:new()
local b={a._btn_daily,a._btn_season}
local c={}
c[a._btn_daily]=function()a:swithHanlder(1)end
c[a._btn_season]=function()a:swithHanlder(2)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a._lb_attac_time=a._panel:getUIByName("Label_integral")
g.util.addLabelStroke(a._lb_attac_time)
a._lb_num_des=a._panel:getUIByName("Label_integralDes")
a._lb_des=a._panel:getUIByName("Label_des2")
a._list_adapter=ListViewWithBaseCellAdapter:new()
local d=a._panel:getUIByName("ListView_reward")
a._list_adapter:regUI(d,TopKingTaskCell,135,5)
a._img_daily_red=a._panel:getUIByName("Image_tab1_red")
a._img_season_red=a._panel:getUIByName("Image_tab2_red")
end
function updateList(a)
local b={}
local c=0
if 1==a._type then
b=a._proxy:getDailyTask()
c=a._proxy:getTodayAttackTimes()
else
b=a._proxy:getSeasonTask()
c=a._proxy:getSeasonSucTimes()
end
a._lb_attac_time:setText(c)
if a._list_adapter then
a._list_adapter:resetData(b)
a._list_adapter:jumpToPercent(0)
end
local d=a._proxy:checkHasDailyTaskReward()
a._img_daily_red:setVisible(d)
local e=a._proxy:checkHasSeasonTaskReward()
a._img_season_red:setVisible(e)
local f={lang("ui_509"),lang("translate_1002")}
local g={lang("translate_1003"),lang("translate_1004")}
a._lb_des:setText(g[a._type]or"")
a._lb_num_des:setText(f[a._type]or"")
end
_B(_M,"swithHanlder",1236,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.topKingTaskPanel end end)
_R("game/modules/topKing/task/TopKingTaskProxy",function(...) module(...,_SC"BaseProxy",_PS)
TopKingConst=_RC"TopKingConst"
_ins=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",2)
function _moduleRequestArgs(a)return{g.mainData.topKingTaskData}end
_B(_M,"essentialData",37,"parseData",36,"sortTaskFunc",6885)
function getDailyTask(a)
local b={}
local c=g.mainData.topKingTaskData:getAllTask()
for d,e in pairs(c)do
if e.reset then
table.insert(b,e)
end
end
table.sort(b,a.sortTaskFunc)
return b
end
function getSeasonTask(a)
local b=g.mainData.topKingTaskData:getAllTask()
local c={}
for d,e in pairs(b)do
if not e.reset then
table.insert(c,e)
end
end
table.sort(c,a.sortTaskFunc)
return c
end
function getTodayAttackTimes(a)return g.mainData.topKingTaskData:getTodayAtkNum()end
function getSeasonSucTimes(a)return g.mainData.topKingTaskData:getSeasonSucNum()end
function checkHasSeasonTaskReward(a)
return g.mainData.topKingTaskData:checkHasSeasonTaskReward()
end
function checkHasDailyTaskReward(a)
return g.mainData.topKingTaskData:checkHasDailyTaskReward()
end
function sendGetReward(a,b,c)
if b.status==TopKingConst.STATUS_COMPLETE then
g.alertSuspend:showAlert(lang("translate_1000"))
return
end
local d=b:getCompleteNum()
local e=b.target_num
if d<e then
g.alertSuspend:showAlert(lang("translate_1001"))
return
end
g.network:sendMsg(g.netConst.CS_TOPKING_GET_TASK_REWARD,function(a,d)
if a=="ok"then
g.mainData.topKingData:addPoint(b.point)
g.mainData.topKingTaskData:taskCompleted(b.id)
g.rewardManager:addRewardsByFixTb(b.rewards,false)
if#b.rewards>0 then
g.rewardListInfoManager:showInfo(b.rewards)
end
if b.point>0 then
g.alertSuspend:showAlert(string.format(lang("translate_1098"),b.point))
end
sendNotification(g.noteConst.NOTE_TOPKING_TASK_UPDATE)
if c then
c()
end
end
end,{b.id})
end end)
