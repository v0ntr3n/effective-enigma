local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/twinsBattle/TwinsBattleComepletePanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
LihuiSprite=_RU"lihui.LihuiSprite"
_B(_M,"ctor",2787)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_complete")
a:addWidget(a.panel)
a.rewardLV=a.panel:getUIByName("ListView_show")
a.spinePnl=a.panel:getUIByName("Panel_lihui")
a:initComp()
a:setOutSideClose(true)
a:regNote()
end
function initComp(a)
for b,c in ipairs(a.data)do
rewardIcon=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local d=g.priceIconFactory:getNameByTable(c)
local e=g.priceIconFactory:getPriceQualityByTypeAndID(c[1],c[2])
a.rewardLV:pushBackCustomItem(rewardIcon)
end
a:addMajorArm()
end
function addMajorArm(a)
if not a.majorArm then
local b=g.mainData.herosData:getMajorHeroInfo()
a.majorArm=LihuiSprite:new()
a.majorArm:setId(b:getLihuiId())
a.spinePnl:addChild(a.majorArm)
a.majorArm:setScale(0.7)
else
a.majorArm:setVisible(true)
end
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.twinsBattleComepletePanel end
function clear(a)
if a.majorArm then
a.majorArm:dispose()
end
a.rewardLV:removeAllItems()
super.clear(a)
end
_B(_M,"regNote",2,"removeNote",2) end)
_R("game/modules/twinsBattle/TwinsBattleFormationPanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
TwinsBattleFormationWorktop=_RM"twinsBattle.worktop.TwinsBattleFormationWorktop"
function ctor(a,b,c)
super.ctor(a,b)
a:_initLayout()
a:_resetData()
a:setOutSideClose(true)
a._layout:getUIByName("Panel_1"):setTouchEnabled(false)
end
function _resetData(a)a._formationWorktop:refreshLayout(twinsBattleProxy:getFormationList())end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_twinsBattle_lineUp")
a:addWidget(a._layout)
a._formationWorktop=TwinsBattleFormationWorktop:new()
a._formationWorktop:regUIAndInterface(
a._layout,
function(b,c)
twinsBattleProxy:updatePosList(b,c)
a._formationWorktop:updateAttackSep(twinsBattleProxy:getFormationList())
end,
function(a)
return twinsBattleProxy:getHeroInfoByIndex(a)
end
)
end
_B(_M,"clear",2112)
function close(a)
if twinsBattleProxy:checkTime()then
twinsBattleProxy:changeFormation()
else
g.moduleManager.close(g.panelNameConst.twinsBattleFormationPanel)
end
end
function getName(a)return g.panelNameConst.twinsBattleFormationPanel end end)
_R("game/modules/twinsBattle/TwinsBattleInvitePanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TwinsBattleInviteItem=_RM"twinsBattle.component.TwinsBattleInviteItem"
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_invite")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
a:regNote()
end
function initComp(a)
local b=a.panel:getUIByName("ListView_report")
b:setTouchEnabled(true)
a.playerLVA=ListViewWithBaseCellAdapter:new()
a.playerLVA:regUI(b,TwinsBattleInviteItem,130,0,1,580,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function setDataToUI(a)a.playerLVA:resetData(twinsBattleProxy.inviteList)end
function getName(a)return g.panelNameConst.twinsBattleInvitePanel end
function clear(a)
a:removeNote()
twinsBattleProxy.inviteList=nil
super.clear(a)
end
function regNote(a)regNotification(g.noteConst.NOTE_TWINS_BATTLE_INVITE_CHG,a.setDataToUI,a)end
function removeNote(a)removeNotification(g.noteConst.NOTE_TWINS_BATTLE_INVITE_CHG,a)end end)
_R("game/modules/twinsBattle/TwinsBattleInvitedPanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TwinsBattleInvitedItem=_RM"twinsBattle.component.TwinsBattleInvitedItem"
_B(_M,"ctor",2049,"initPanel",4685)
function initComp(a)
local b=a.panel:getUIByName("ListView_list")
b:setTouchEnabled(true)
a.playerLVA=ListViewWithBaseCellAdapter:new()
a.playerLVA:regUI(b,TwinsBattleInvitedItem,130,0,1,580,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function setDataToUI(a)a.playerLVA:resetData(twinsBattleData.invitedTb)end
function getName(a)return g.panelNameConst.twinsBattleInvitedPanel end
_B(_M,"clear",992)
function regNote(a)
regNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_INVITED_LIST,a.setDataToUI,a)
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_INVITED_LIST,a)
end end)
_R("game/modules/twinsBattle/TwinsBattleItemHeroChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TwinsBattleItemHeroChooseItem=_RM"twinsBattle.component.TwinsBattleItemHeroChooseItem"
_B(_M,"ctor",2787)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_itemChooseHero")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
a:regNote()
end
function initComp(a)
a.confirmBtn=a.panel:getUIByName("Button_sure")
local b=a.panel:getUIByName("ListView_hero")
b:setTouchEnabled(true)
a.heroLVA=ListViewWithBaseCellAdapter:new()
a.heroLVA:regUI(b,TwinsBattleItemHeroChooseItem,100,0,1,130,0)
a.heroLV=b
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_sure"]=
function()
if a.lastIndex then
twinsBattleProxy:useItem(a.data,a.heroTb[a.lastIndex].heroInfo.index,function(...)a:close()end)
else
g.alertSuspend:showAlert(lang("translate_2139"))
end
end
return b
end
_B(_M,"createTabSound",1975)
function setDataToUI(a)
local b={}
for c,d in ipairs(twinsBattleProxy.heroes)do
if d.hpPer==-1 then
local e={}
e.parent=a
e.heroInfo=d
e.selected=false
table.insert(b,e)
end
end
a.heroTb=b
local f=#b
local g=100
local h=130
if f<6 then
a.heroLV:setSize(CCSizeMake(g*f,h))
a.heroLV:setPosition(ccp(-g*f/2,-h/2))
end
a.heroLVA:resetData(b)
end
function selectCell(a,b)
if a.lastIndex then
a.heroTb[a.lastIndex].selected=false
local c=a.heroLVA:getCellByIndex(a.lastIndex)
if c then
c:setSelect(false)
end
end
a.heroTb[b].selected=true
local d=a.heroLVA:getCellByIndex(b)
d:setSelect(true)
a.lastIndex=b
end
function getName(a)return g.panelNameConst.twinsBattleItemHeroChoosePanel end
_B(_M,"clear",992,"regNote",2,"removeNote",2) end)
_R("game/modules/twinsBattle/TwinsBattleItemPanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TwinsBattleItemItem=_RM"twinsBattle.component.TwinsBattleItemItem"
twinsBattleData=g.mainData.twinsBattleData
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_itemPanel")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
local b=a.panel:getUIByName("ListView_report")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(b,TwinsBattleItemItem,133,4,1,459,0)
a:onRefreshItemPanel()
a:regNote()
end
function onRefreshItemPanel(a)a.rewardLVA:resetData(twinsBattleProxy.itemData)end
function getName(a)return g.panelNameConst.twinsBattleItemPanel end
_B(_M,"clear",2961)
function regNote(a)
regNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_ITEM_PANEL,a.onRefreshItemPanel,a)
end
function removeNote(a)removeNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_ITEM_PANEL,a)end end)
_R("game/modules/twinsBattle/TwinsBattleItemTipsInfoPanel",function(...) module(...,_SU"BasePanel",_PS)_closeCb=nil _closeCbParam=nil
function ctor(a,b,c)
super.ctor(a,b)
a._closeCb=c.closeCb
a._closeCbParam=c.closeCbParam
a:_initLayout(c.item)
a:setOutSideClose(true)
end
function _initLayout(a,b)
a.panel=g.baseJsonUI:new("UI_Tips_Item")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_own=a.panel:getUIByName("Label_own")
a.lb_num=a.panel:getUIByName("Label_ownNum")
a.lb_info=a.panel:getUIByName("Label_describe")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_own:setVisible(false)
a.lb_num:setVisible(false)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setItemInfo(b)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function setItemInfo(a,b)
a.lb_name:setText(b.dbItem.name)
a.lb_info:setText(b.dbItem.des)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a:addItemIcon(b)
end
_B(_M,"addItemIcon",6288)
function getName(a)return g.panelNameConst.twinsBattleItemTipsInfoPanel end
_B(_M,"dispose",224) end)
_R("game/modules/twinsBattle/TwinsBattleMatchPanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
TwinsBattleMatchPlayerItem=_RM"twinsBattle.component.TwinsBattleMatchPlayerItem"
TwinsBattleMatchHeroChooseItem=_RM"twinsBattle.component.TwinsBattleMatchHeroChooseItem"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LihuiSprite=_RU"lihui.LihuiSprite"
UIEffectUtil=_RU"UIEffectUtil"
ID_TO_POS={3,1,2}
_B(_M,"ctor",2788)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_match")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:regNote()
end
function initComp(a)
a.closeBtn=a.panel:getUIByName("Button_close")
a.rankList=a.panel:getUIByName("Button_rankList")
a.formationBtn=a.panel:getUIByName("Button_buzhen")
a.taskBtn=a.panel:getUIByName("Button_task")
a.itemBtn=a.panel:getUIByName("Button_item")
a.sweepBtn=a.panel:getUIByName("Button_sweep")
a.leftBtn=a.panel:getUIByName("Button_left")
a.rightBtn=a.panel:getUIByName("Button_right")
a.taskRedP=a.panel:getUIByName("Image_taskRedP")
a.layerLab=a.panel:getUIByName("Label_layer")
a.bgArm=a.panel:getUIByName("Panel_arma2")
UIEffectUtil:playArmature("BG_wushuangzhanchangTX",nil,ccp(0,0),1,a.bgArm)
local b={}
for c=1,3 do
local d={}
d.bg=a.panel:getUIByName("Panel_order"..ID_TO_POS[c])
d.item=TwinsBattleMatchPlayerItem:new()
d.bg:addChild(d.item)
d.item:setPosition(ccp(-100,0))
table.insert(b,d)
end
a.teamMembers=b
local e=a.panel:getUIByName("ListView_heroes")
e:setTouchEnabled(true)
a.heroLVA=ListViewWithBaseCellAdapter:new()
a.heroLVA:regUI(e,TwinsBattleMatchHeroChooseItem,120,0,1,140,0)
a.panel:addEvent(a:createEventTab())
a.panel:addTouchBeginSoundMap(a:createSoundTab())
g.util.addLabelStroke(a.layerLab,ccc3(0x18,0x0c,0x00))
end
function createEventTab(a)
local b
local c={}
c["Button_close"]=function()
if a.extraData then
a:close()
else
twinsBattleProxy:closeAllPanel()
end
end
c["Button_rankList"]=function()
twinsBattleProxy:getRankList()
end
c["Button_buzhen"]=function()
g.moduleManager.open(g.panelNameConst.twinsBattleFormationPanel,nil,true)
end
c["Button_task"]=function()
g.moduleManager.open(g.panelNameConst.twinsBattleTaskPanel,nil,true)
end
c["Button_item"]=function()
g.moduleManager.open(g.panelNameConst.twinsBattleItemPanel,nil,true)
end
c["Button_sweep"]=function()
local a=twinsBattleProxy.va_team
local b=20
for c,d in ipairs(a)do
if not d.isRobot and d.max_layer<b then
b=d.max_layer
end
end
local e=b-g.databaseManager.twinsBattleConfigRD:getRowById(1).sweep_limit
if e>0 then
if twinsBattleProxy.layer<=e then
g.alertManager:showAlert(
string.format(lang("translate_2140"),e),
function()
twinsBattleProxy:sweep(e)
end
)
else
g.alertSuspend:showAlert(lang("translate_2141"))
end
else
g.alertSuspend:showAlert(lang("translate_2142"))
end
end
c["Button_left"]=function()
twinsBattleProxy.tmpData.panelLayer=twinsBattleProxy.tmpData.panelLayer-1
a:refreshData()
end
c["Button_right"]=function()
twinsBattleProxy.tmpData.panelLayer=twinsBattleProxy.tmpData.panelLayer+1
a:refreshData()
end
return c
end
function createSoundTab(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_rankList"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buzhen"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_task"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_item"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sweep"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_left"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_right"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setDataToUI(a)
twinsBattleProxy.tmpData.panelLayer=twinsBattleProxy.layer
if twinsBattleProxy.tmpData.panelLayer>twinsBattleData.LAYER_MAX then
twinsBattleProxy.tmpData.panelLayer=twinsBattleData.LAYER_MAX
end
a:refreshData()
end
function refreshData(a)
a.layerLab:setText(string.format(lang("qw_38"),twinsBattleProxy.tmpData.panelLayer))
a:refreshEnemy(twinsBattleProxy.enemy[twinsBattleProxy.tmpData.panelLayer])
a:refreshHeroes()
local b=twinsBattleProxy.layer
if twinsBattleProxy.tmpData.panelLayer>b then
a.leftBtn:setVisible(true)
else
a.leftBtn:setVisible(false)
end
if twinsBattleProxy.tmpData.panelLayer<twinsBattleData.LAYER_MAX and twinsBattleProxy.tmpData.panelLayer<b+twinsBattleData.BEFORE_LAYER then
a.rightBtn:setVisible(true)
else
a.rightBtn:setVisible(false)
end
a:refreshTaskRedP()
end
function refreshTaskRedP(a)
a.taskRedP:setVisible(twinsBattleData.redPoint.taskRedP:getState())
end
function refreshHeroes(a)
local b={}
for c,d in ipairs(twinsBattleProxy.heroes)do
b[c]=d
end
table.sort(b,function(b,c)
return a:sortHero(b,c)
end)
a.heroLVA:resetData(b)
end
function sortHero(a,b,c)
if(b.hpPer==-1 and c.hpPer==-1)or(b.hpPer~=-1 and c.hpPer~=-1)then
if b.hero_fight_force==c.hero_fight_force then
return b.index<c.index
else
return b.hero_fight_force>c.hero_fight_force
end
else
if b.hpPer==-1 then
return false
else
return true
end
end
end
function refreshEnemy(a,b)
for c=1,3 do
local d=b[c]
local e=a.teamMembers[c]
if d then
e.item:setVisible(true)
else
e.item:setVisible(false)
end
e.item:setData(d,c,a)
end
end
function getName(a)return g.panelNameConst.twinsBattleMatchPanel end
_B(_M,"backPanel",219)
function clear(a)
if a.extraData then
twinsBattleProxy:leave()
end
a:removeNote()
super.clear(a)
end
function regNote(a)
regNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_MATCH_PANEL,a.setDataToUI,a)
regNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_MATCH_HEROES,a.refreshHeroes,a)
regNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_TASK_REDP,a.refreshTaskRedP,a)
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_MATCH_PANEL,a)
removeNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_MATCH_HEROES,a)
removeNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_TASK_REDP,a)
end end)
_R("game/modules/twinsBattle/TwinsBattlePanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
TwinsBattleTeamPlayerItem=_RM"twinsBattle.component.TwinsBattleTeamPlayerItem"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
LihuiSprite=_RU"lihui.LihuiSprite"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",2788)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_main")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:regNote()
end
function initComp(a)
a.closeBtn=a.panel:getUIByName("Button_close")
a.introBtn=a.panel:getUIByName("Button_intro")
a.rankList=a.panel:getUIByName("Button_rankList")
a.chatBtn=a.panel:getUIByName("Button_chat")
a.formationBtn=a.panel:getUIByName("Button_zhenrong")
a.teamListBtn=a.panel:getUIByName("Button_teamList")
a.teamListRedP=a.panel:getUIByName("Image_teamListRedP")
a.oneBtnInviteBtn=a.panel:getUIByName("Button_oneBtnInvite")
a.reportBtn=a.panel:getUIByName("Button_report")
a.shopBtn=a.panel:getUIByName("Button_shop")
a.bg1=a.panel:getUIByName("Image_bg1_back_1")
a.bgArm1=a.panel:getUIByName("Panel_arma1")
a.bg2=a.panel:getUIByName("Image_bg2_back_1")
a.bgArm2=a.panel:getUIByName("Panel_arma2")
a.createBtn=a.panel:getUIByName("Button_create")
a.readyBtn=a.panel:getUIByName("Button_ready")
a.regTeamBtn=a.panel:getUIByName("Button_regTeam")
a.refreshBtn=a.panel:getUIByName("Button_refresh")
a.heroPanel=a.panel:getUIByName("Panel_hero")
a.normalComp=a.panel:getUIByName("Panel_normal")
a.teamComp=a.panel:getUIByName("Panel_team")
a.teamDownComp=a.panel:getUIByName("Panel_bottom_team")
a.endComp=a.panel:getUIByName("Panel_end")
a.exitBtn=a.panel:getUIByName("Button_member_exit")
UIEffectUtil:playArmature("BG_wushuangzhanchangTX_yuanjing",nil,ccp(0,0),1,a.bgArm1)
UIEffectUtil:playArmature("BG_wushuangzhanchangTX",nil,ccp(0,0),1,a.bgArm2)
local b={}
for c=1,2 do
local d={}
d.bg=a.panel:getUIByName("Image_order"..c)
d.add=a.panel:getUIByName("Image_add"..c)
d.item=TwinsBattleTeamPlayerItem:new()
d.bg:addChild(d.item)
d.item:setPosition(ccp(-100,0))
table.insert(b,d)
end
a.teamMembers=b
a.panel:addEvent(a:createEventTab())
a.panel:addTouchBeginSoundMap(a:createSoundTab())
a.createBtn:enableTitleStroke(ccc3(0x9c,0x31,0x01),1,true)
a.readyBtn:enableTitleStroke(ccc3(0x9c,0x31,0x01),1,true)
a.regTeamBtn:enableTitleStroke(ccc3(0x9c,0x31,0x01),1,true)
a.refreshBtn:enableTitleStroke(ccc3(0x9c,0x31,0x01),1,true)
a.label_des1=a.panel:getUIByName("Label_description_time")
a.label_30miao=a.panel:getUIByName("Label_thirtySeconds")
a.label_des1:setVisible(false)
a.label_30miao:setVisible(false)
end
function hideLeaderCountdown(a)
a.flagRegButton=nil
if a.label_des1 then
a.label_des1:setVisible(false)
end
if a.label_30miao then
a.label_30miao:setVisible(false)
end
if a.closeTimer then
a:closeTimer()
end
end
function showLeaderCountdown(a)
local b=true
a.label_des1:setVisible(b)
a.label_30miao:setVisible(b)
a:closeTimer()
if(b)then
a:startTimer()
end
end
function startTimer(a)
a.second=g.databaseManager.twinsBattleConfigRD:getRowById(1).auto_time
a.label_30miao:setText(g.timeUtil:getTimeStringBySecond(a.second,true))
local b=function()a:onTime()end
a.timeId=g.timerManager:addTimer(1,b)
end
function onTime(a)
a.second=a.second-1
a.label_30miao:setText(g.timeUtil:getTimeStringBySecond(a.second,true))
if(a.second<1)then
local b=twinsBattleProxy:getMyData()
if b and b.isLeader==1 then
a.flagRegButton=1
local c=function()
a.flagRegButton=nil
end
g.util:performWithDelay(a,c,1)
local d=0
for e,f in ipairs(twinsBattleProxy.va_team)do
if f.isLeader==1 or f.isReady==1 then
d=d+1
end
end
if d<1 then
g.alertSuspend:showAlert(lang("translate_1971"))
else
twinsBattleProxy:regTeam()
end
end
a:closeTimer()
end
end
_B(_M,"closeTimer",3594)
function createEventTab(a)
local b
local c={}
c["Button_close"]=function()
if a.flagRegButton then
return
end
a:hideLeaderCountdown()
if twinsBattleProxy.va_team then
if twinsBattleProxy.isReg==1 then
a:close()
else
local b=twinsBattleProxy:getMyData()
if b and b.isLeader~=1 and b.isReady==1 then
a:close()
return
end
if not twinsBattleData:checkWeekDay()then
a:close()
return
end
twinsBattleProxy:leaveTeam(function()a:close()end)
end
else
a:close()
end
end
c["Button_intro"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,52)
end
c["Button_rankList"]=function()
twinsBattleProxy:getRankList()
end
c["Button_chat"]=function()
g.moduleManager.open(g.panelNameConst.twinsBattleSendMsgPanel)
end
c["Button_zhenrong"]=function()
g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)
end
c["Button_teamList"]=function()
g.moduleManager.open(g.panelNameConst.twinsBattleInvitedPanel)
end
c["Button_oneBtnInvite"]=function()
twinsBattleProxy:oneBtnInvite()
end
c["Button_report"]=function()
twinsBattleProxy:getReport()
end
c["Button_create"]=function()
twinsBattleProxy:createTeam()
end
c["Button_ready"]=function()
twinsBattleProxy:ready()
end
c["Button_regTeam"]=function()
if a.flagRegButton then
return
end
a:hideLeaderCountdown()
local b=0
for c,d in ipairs(twinsBattleProxy.va_team)do
if d.isLeader==1 or d.isReady==1 then
b=b+1
end
end
if b<1 then
g.alertSuspend:showAlert(lang("translate_1971"))
else
twinsBattleProxy:regTeam()
end
end
c["Image_add1"]=function()
twinsBattleProxy:getInviteList()
end
c["Image_add2"]=function()
twinsBattleProxy:getInviteList()
end
c["Button_shop"]=function()
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_BINGFU)
end
c["Button_refresh"]=function()
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_REFRESH_BATTLE_INFO,function(b,c)
a:refreshBattleInfo(b)
end,{})
end
c["Button_member_exit"]=function()
a:openTipPanel()
end
return c
end
function openTipPanel(a)
g.alertManager:showAlert(lang("translate_3053"),function(...)
twinsBattleProxy:exitMember()
end,lang("friend_18"),nil,lang("friend_19"),lang("friend_20"),true)
end
function refreshBattleInfo(a,b)
g.alertSuspend:showAlert(lang("translate_2711"))
local c=twinsBattleProxy.va_team
local d,e=c[1],c[2]
if d and d.isLeader==1 then
if b.leader~=0 then
a.teamMembers[1].item.fcLab:setText(b.leader)
end
if b.member~=0 then
a.teamMembers[2].item.fcLab:setText(b.member)
end
end
if e and e.isLeader==1 then
if b.member~=0 then
a.teamMembers[1].item.fcLab:setText(b.member)
end
if b.leader~=0 then
a.teamMembers[2].item.fcLab:setText(b.leader)
end
end
end
function createSoundTab(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_intro"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rankList"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhenrong"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_teamList"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_oneBtnInvite"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_report"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_create"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_ready"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_regTeam"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shop"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_member_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setDataToUI(a)a:refreshData()end
function refreshData(a)
if not twinsBattleData:checkWeekDay()then
a:addEndArm()
a.bg1:setVisible(true)
a.bg2:setVisible(false)
a.endComp:setVisible(true)
a.normalComp:setVisible(false)
a.teamComp:setVisible(false)
a.teamDownComp:setVisible(false)
else
a.endComp:setVisible(false)
if twinsBattleProxy.va_team then
a.bg1:setVisible(false)
a.bg2:setVisible(true)
a.normalComp:setVisible(false)
a.teamComp:setVisible(true)
a.teamDownComp:setVisible(true)
if twinsBattleProxy.isReg==1 then
a.readyBtn:setVisible(false)
a.regTeamBtn:setVisible(false)
a.refreshBtn:setVisible(false)
a.oneBtnInviteBtn:setVisible(false)
a.teamListBtn:setVisible(false)
else
a.teamListBtn:setVisible(true)
local b=twinsBattleProxy:getMyData()
if b.isLeader==1 then
a.readyBtn:setVisible(false)
a.regTeamBtn:setVisible(true)
a.refreshBtn:setVisible(true)
else
a.readyBtn:setVisible(true)
a.regTeamBtn:setVisible(false)
a.refreshBtn:setVisible(true)
if b.isReady==1 then
a.readyBtn:setTitleText(lang("ui_3293"))
else
a.readyBtn:setTitleText(lang("ui_1548"))
end
end
end
a:refreshTeamMem(twinsBattleProxy.va_team)
else
a.bg1:setVisible(true)
a.bg2:setVisible(false)
a.normalComp:setVisible(true)
a.teamComp:setVisible(false)
a.teamDownComp:setVisible(false)
a:addMajorArm()
end
end
a:refreshTeamListRedP()
a.exitBtn:setVisible(twinsBattleProxy.can_leave)
end
function refreshTeamListRedP(a)a.teamListRedP:setVisible(twinsBattleData:getInviteNotice())end
function refreshTeamMem(a,b)
for c=1,2 do
local d=b[c]
local e=a.teamMembers[c]
if d then
e.add:setVisible(false)
e.item:setVisible(true)
else
e.add:setVisible(true)
e.item:setVisible(false)
end
e.item:setData(d,c,a)
end
local f,g=b[1],b[2]
if twinsBattleProxy.isReg~=1 then
if f and g then
if(f.isLeader==1 and g.isReady==1)or(g.isLeader==1 and f.isReady==1)then
a:showLeaderCountdown()
else
a:hideLeaderCountdown()
end
else
a:hideLeaderCountdown()
end
else
a:hideLeaderCountdown()
end
end
_B(_M,"addMajorArm",6059)
function addEndArm(a)
if not a.endArm then
local b=g.mainData.herosData:getMajorHeroInfo()
a.endArm=LihuiSprite:new()
a.endArm:setId(b:getLihuiId())
a.endComp:addChild(a.endArm)
a.endArm:setScale(0.7)
else
a.endArm:setVisible(true)
end
end
_B(_M,"chooseAutoNum",4397)
function getName(a)return g.panelNameConst.twinsBattlePanel end
_B(_M,"backPanel",219)
function clear(a)
a:removeNote()
a:closeTimer()
if a.majorArm then
a.majorArm:dispose()
end
if a.endArm then
a.endArm:dispose()
end
twinsBattleProxy:leave()
super.clear(a)
end
_B(_M,"playChat",3121)
function regNote(a)
regNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL,a.refreshData,a)
regNotification(g.noteConst.NOTE_TWINS_BATTLE_CHAT,a.playChat,a)
regNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_INVITED_LIST,a.refreshTeamListRedP,a)
if not hasNotification(g.noteConst.NOTE_TWINS_BATTLE_KICK_OUT_CANCEL,a)then
regNotification(g.noteConst.NOTE_TWINS_BATTLE_KICK_OUT_CANCEL,a.hideLeaderCountdown,a)
end
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL,a)
removeNotification(g.noteConst.NOTE_TWINS_BATTLE_CHAT,a)
removeNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_INVITED_LIST,a)
removeNotification(g.noteConst.NOTE_TWINS_BATTLE_KICK_OUT_CANCEL,a.hideLeaderCountdown,a)
end end)
_R("game/modules/twinsBattle/TwinsBattleProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
fightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
FormationProxy=_RM("formation.FormationProxy"):ins()
twinsBattleData=g.mainData.twinsBattleData
HeroFormationInfo=_RS"heroOther.HeroFormationInfo"
HeroInfo=_RM"twinsBattle.component.TwinsBattleHeroInfo"
ITEM_CONDITION_TIPS={}
ITEM_CONDITION_TIPS[1]=lang("translate_2115")
ITEM_CONDITION_TIPS[2]=lang("translate_2116")
ITEM_CONDITION_TIPS[3]=lang("translate_2117")
RES_CONST={
ARM_PATH="common/",
}
CHAT_CD=3
POS_LIST={3,6,9,2,5,8}
D_POS_LIST={}
for k,v in ipairs(POS_LIST)do
D_POS_LIST[v]=k
end
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.tmpData={}
a.msgCDEnd=0
a.myPos=1
a.isInModule=false
g.network:regPushCallback(g.netConst.SC_TWINSBATTLE_ON_KICKOUT,function(b)a:onMemKickOut(b)end)
g.network:regPushCallback(g.netConst.SC_TWINSBATTLE_ON_REG_TEAM,function(b)a:receiveRegTeam(b)end)
g.network:regPushCallback(g.netConst.SC_TWINSBATTLE_ON_RECEIVE_CHAT,function(b)a:onReceiveChat(b)end)
g.network:regPushCallback(g.netConst.SC_TWINSBATTLE_TEAM_REFRESH,function(b)a:onRefreshTeam(b)end)
g.network:regPushCallback(g.netConst.SC_TWINSBATTLE_ON_COMPLETE_TASK,function(b)a:onCompleteTask(b)end)
end
function essentialData(a)return{g.mainData.userdata,twinsBattleData}end
function _moduleRequestMethodName(a)return g.netConst.CS_TWINSBATTLE_GET_ENTERINFO end
_B(_M,"_moduleRequestArgs",37)
function parseData(a,b)
a.tid=b.tid
a.isReg=b.isReg
a.point=b.point
a.can_leave=b.can_leave
a.va_team=nil
if b.va_team then
a.va_team={}
local c=g.mainData.userdata.uid
for d,e in pairs(b.va_team)do
local f=tonumber(d)
e.index=f
a.va_team[f]=e
if c==e.uid then
a.myPos=f
end
end
if a.isReg==1 then
a.heroes={}
for h,i in ipairs(b.heroes)do
local j=HeroInfo:new()
j:init(i)
if(j.isProtagonist)then
j.userInfo=a.va_team[j.owner]
end
j.index=h
a.heroes[h]=j
end
a.formation={}
a.formationCheckTb={}
for k,l in pairs(b.formation)do
local m=tonumber(k)
a.formation[m]=l
local n=a.heroes[l]
n.pos=m
local o=g.databaseManager.heroReader:getRowById(n.htid)
local p
if o.isProtagonist then
p=1
else
p=o.prototype
end
a.formationCheckTb[p]=true
end
a.enemy={}
for q,r in pairs(b.enemy)do
local s={}
for t,u in pairs(r)do
u.layer=tonumber(q)
s[tonumber(t)]=u
end
a.enemy[tonumber(q)]=s
end
a.itemData={}
local v=g.databaseManager.twinsBattleConfigRD:getRowById(1).item_data
for w=1,#v do
a.itemData[w]={id=w,num=0,sData=g.databaseManager.normalInfoReader:getRowById(v[w][2])}
end
for x,y in pairs(b.localItem)do
local z=tonumber(x)do
a.itemData[z].num=y
end
end
end
end
a.layer=b.layer
a.isInModule=true
a.timeBlock=false
twinsBattleData.proxyListener=a
end
function fixedTimeCallBack(a)
a.timeBlock=true
g.alertSuspend:showAlert(lang("translate_2118"))
end
function checkTime(a)
if a.timeBlock then
g.alertSuspend:showAlert(lang("translate_2118"))
return false
else
return true
end
end
function onCompleteTask(a,b)
for c,d in pairs(b.tasks)do
local e=tonumber(c)
local f=twinsBattleData.taskData[e]
f.progress=d.progress
f.gotten=d.gotten
end
twinsBattleData.redPoint.taskRedP:refreshState()
end
function onRefreshTeam(a,b)
a.va_team={}
local c=g.mainData.userdata.uid
for d,e in pairs(b.va_team)do
local f=tonumber(d)
e.index=f
a.va_team[f]=e
if c==e.uid then
a.myPos=f
end
end
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
end
function onMemKickOut(a,b)
a.va_team=nil
twinsBattleData:setHaveTeam(false)
g.alertSuspend:showAlert(lang("translate_1973"))
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
end
function receiveRegTeam(a,b)
a.tid=b.tid
a.isReg=1
a.layer=1
twinsBattleData:setHaveTeam(true)
g.alertSuspend:showAlert(lang("translate_2119"))
AudioEngine.playEffectByID(428)
twinsBattleData:clearInvitedTb()
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
end
function onReceiveChat(a,b)sendNotification(g.noteConst.NOTE_TWINS_BATTLE_CHAT,b)end
function createTeam(a,b)
if not a:checkTime()then
return
end
if not g.mainData.twinsBattleData.isOpen then
g.alertSuspend:showAlert(lang("translate_3524"))
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_CREATE_TEAM,function(c,d)a:onCreateTeam(c,b)end,{})
end
function onCreateTeam(a,b,c)
a.va_team={}
local d=g.mainData.userdata.uid
for e,f in pairs(b.va_team)do
local h=tonumber(e)
a.va_team[h]=f
if d==f.uid then
a.myPos=h
end
end
a.tid=b.tid
a.isReg=0
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
end
function regTeam(a,b)
if not a:checkTime()then
return
end
local c=0
local d=0
for e,f in pairs(a.va_team)do
c=c+1
if f.isLeader~=1 and f.isReady==1 then
d=d+1
end
end
if c~=2 then
g.alertSuspend:showAlert(lang("translate_2001"))
elseif d~=1 then
g.alertSuspend:showAlert(lang("translate_2120"))
else
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_REG_TEAM,function(c,d)a:onRegTeam(c,b)end,{})
end
end
function onRegTeam(a,b,c)
if b.ret=="not_enough_enemy"then
g.alertSuspend:showAlert(lang("translate_4491"))
return
end
if b.ret=="ok"then
a.heroes={}
for d,e in ipairs(b.heroes)do
local f=HeroInfo:new()
f:init(e)
if(f.isProtagonist)then
f.userInfo=a.va_team[f.owner]
end
f.index=d
a.heroes[d]=f
end
a.formation={}
a.formationCheckTb={}
for h,i in pairs(b.formation)do
local j=tonumber(h)
a.formation[j]=i
local k=a.heroes[i]
k.pos=j
local l=g.databaseManager.heroReader:getRowById(k.htid)
local m
if l.isProtagonist then
m=1
else
m=l.prototype
end
a.formationCheckTb[m]=true
end
a.enemy={}
for n,o in pairs(b.enemy)do
local p={}
for q,r in pairs(o)do
r.layer=tonumber(n)
p[tonumber(q)]=r
end
a.enemy[tonumber(n)]=p
end
a.itemData={}
local s=g.databaseManager.twinsBattleConfigRD:getRowById(1).item_data
for t=1,#s do
a.itemData[t]={id=t,num=0,sData=g.databaseManager.normalInfoReader:getRowById(s[t][2])}
end
a.tid=b.tid
a.isReg=1
a.layer=1
twinsBattleData:setHaveTeam(true)
twinsBattleData:clearInvitedTb()
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
g.moduleManager.open(g.panelNameConst.twinsBattleMatchPanel)
elseif b.ret=="not_ready"then
g.alertSuspend:showAlert(lang("translate_2120"))
else
g.alertSuspend:showAlert(lang("translate_2121"))
end
end
function getMyData(a)
if a.va_team then
return a.va_team[a.myPos]
end
end
function sendMsg(a,b)
if not a:checkTime()then
return
end
local c=g.timeManager:getServerTime()
if c<=a.msgCDEnd then
g.alertSuspend:showAlert(lang("translate_1974"))
else
b=g.stringUtil.chatStringFilter(b)
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_TEAM_CHAT,function(c,d)a:onSendMsg(c,b)end,{b})
end
end
function onSendMsg(a,b,c)
local d=g.timeManager:getServerTime()
a.msgCDEnd=d+CHAT_CD
g.moduleManager.close(g.panelNameConst.twinsBattleSendMsgPanel)
a:onReceiveChat({pos=a.myPos,msg=c})
end
function getRankList(a,b)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_GET_RANKLIST,function(c,d)a:onGetRankList(c,b)end,{})
end
function onGetRankList(a,b,c)
for d,e in ipairs(b.rankList)do
e.rank_num=d
end
a.rankList=b.rankList
a.myRank=b.myRank
g.moduleManager.open(g.panelNameConst.twinsBattleRankListPanel)
end
function getInviteList(a,b)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_GET_INVITELIST,function(c,d)a:onGetInviteList(c,b)end,{})
end
function onGetInviteList(a,b,c)
a.inviteList=b or{}
g.moduleManager.open(g.panelNameConst.twinsBattleInvitePanel)
end
function invitePlayer(a,b,c)
if not a:checkTime()then
return
end
local d=a:getMyData()
if d.isLeader~=1 then
g.alertSuspend:showAlert(lang("translate_2122"))
else
local e=0
for f,h in pairs(a.va_team)do
e=e+1
end
if e>=2 then
g.alertSuspend:showAlert(lang("translate_956"))
else
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_INVITE,function(b,d)a:onInvitePlayer(b,c)end,{b})
end
end
end
function onInvitePlayer(a,b,c)
if b=="ok"then
g.alertSuspend:showAlert(lang("translate_1993"))
elseif b=="signed_up"then
g.alertSuspend:showAlert(lang("translate_1994"))
else
g.alertSuspend:showAlert(lang("translate_1995"))
end
table.remove(a.inviteList,c)
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_INVITE_CHG)
end
function leaveAndEnterTeam(a,b)
g.loadingManager:showDataLoading("leaveAndEnterTeam")
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_LEAVE_TEAM,function(c,d)a:onLeaveAndEnterTeam(c,b)end,{})
end
function onLeaveAndEnterTeam(a,b,c)
if b=="ok"or b=="not_in_team"then
a.tid=nil
a.isReg=0
a.va_team=nil
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
c()
else
g.alertSuspend:showAlert(lang("translate_2004"))
g.loadingManager:hideDataLoading("leaveAndEnterTeam")
end
end
function enterTeam(a,b,c)
if a.isInModule and not a:checkTime()then
g.loadingManager:hideDataLoading("leaveAndEnterTeam")
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_ENTER_TEAM,function(d,e)a:onEnterTeam(d,b,c)end,{c})
end
function onEnterTeam(a,b,c,d)
table.remove(twinsBattleData.invitedTb,c)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_TWINS_BATTLE_INVITE})
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_INVITED_LIST)
if b.ret=="ok"then
g.moduleManager.close(g.panelNameConst.twinsBattleInvitedPanel)
if a.isInModule then
a.tid=b.tid
a.isReg=0
a.va_team={}
local e=g.mainData.userdata.uid
for f,h in pairs(b.va_team)do
local i=tonumber(f)
h.index=i
a.va_team[i]=h
if e==h.uid then
a.myPos=i
end
end
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
else
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TWINS_BATTLE)
end
elseif b.ret=="team_full"then
g.alertSuspend:showAlert(lang("translate_956"))
elseif b.ret=="team_dismiss"then
g.alertSuspend:showAlert(lang("translate_2123"))
elseif b.ret=="fail"then
g.alertSuspend:showAlert(lang("translate_2005"))
end
g.loadingManager:hideDataLoading("leaveAndEnterTeam")
end
function oneBtnInvite(a,b)
if not a:checkTime()then
return
end
local c=a:getMyData()
if c.isLeader~=1 then
g.alertSuspend:showAlert(lang("translate_2124"))
else
local d=0
for e,f in pairs(a.va_team)do
d=d+1
end
if d>=2 then
g.alertSuspend:showAlert(lang("translate_956"))
else
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_AUTO_INVITE_ROBO,function(b,c)a:onOneBtnInvite(b)end,{})
end
end
end
function onOneBtnInvite(a,b,c,d)
if b.ret=="fail"then
g.alertSuspend:showAlert(lang("translate_2003"))
else
a.tid=b.tid
a.va_team={}
local e=g.mainData.userdata.uid
for f,h in pairs(b.va_team)do
local i=tonumber(f)
h.index=i
a.va_team[i]=h
if e==h.uid then
a.myPos=i
end
end
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
AudioEngine.playEffectByID(708)
end
end
function kickOut(a,b,c)
if not a:checkTime()then
return
end
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_KICK_OUT_CANCEL)
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_KICK,function(d,e)a:onKickOut(d,b,c)end,{b})
end
function onKickOut(a,b,c,d)
if b=="ok"then
a.va_team[c]=nil
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
g.alertSuspend:showAlert(lang("translate_2125"))
elseif b=="no_user"then
g.alertSuspend:showAlert(lang("translate_2126"))
else
g.alertSuspend:showAlert(lang("translate_2127"))
end
end
function ready(a)
if not a:checkTime()then
return
end
local b=a:getMyData()
local c
if b.isReady==1 then
c=0
else
c=1
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_READY,function(d,e)a:onReady(d,b,c)end,{c})
end
function onReady(a,b,c,d)
if b=="ok"then
c.isReady=d
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
else
g.alertSuspend:showAlert(lang("translate_2128"))
end
end
function claimReward(a,b,c)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_FETCH_TASKREWARD,function(d,e)a:onClaimReward(d,b,c)end,{b.id})
end
function claimAllReward(a)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_FETCH_TASKREWARD_ONE_KEY,function(a,b)
if a=="ok"then
local c=twinsBattleData:getAllRewardDto()
local d=c.ids
local e=c.rewards
twinsBattleData:tasksCompleted(d)
g.rewardManager:addRewardsByFixTb(e,false)
if#e>0 then
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
end
twinsBattleData.redPoint.taskRedP:refreshState()
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_TASK_PANEL)
end
end,{})
end
function onClaimReward(a,b,c,d)
c.gotten=1
g.rewardManager:addRewardsByFixTb(c.sData.task_reward,false)
twinsBattleData.redPoint.taskRedP:refreshState()
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_TASK_PANEL)
g.rewardListInfoManager:showInfo(c.sData.task_reward)
end
function checkHasTaskReward(a)
if twinsBattleData.taskData then
for b,c in pairs(twinsBattleData.taskData)do
if c.gotten~=1 then
local d=c.progress
local e=c.sData.num
if d>=e then
return true
end
end
end
end
return false
end
function getReport(a,b)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_GET_REPORTS,function(c,d)a:onGetReport(c,b)end,{})
end
function onGetReport(a,b,c)
a.reportList={}
local d=#b
for e=d,1,-1 do
a.reportList[e]=b[d+1-e]
end
g.moduleManager.open(g.panelNameConst.twinsBattleReportPanel)
end
function attack(a,b)
if not a:checkTime()then
return
end
if not next(a.formation)then
g.alertSuspend:showAlert(lang("translate_2129"))
else
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_ATTACK,function(c,d)a:onAttack(c,b)end,{b,a.formation})
end
end
function onAttack(a,b,c)
if b=="team_not_reg"then
g.alertSuspend:showAlert(lang("translate_3054"))
return
end
local d=a:getMyData()
local e=a.enemy[a.layer][c]
if b.enemy then
for f,h in pairs(b.enemy)do
local i={}
for j,k in pairs(h)do
k.layer=tonumber(f)
i[tonumber(j)]=k
end
a.enemy[tonumber(f)]=i
end
end
local l={
myInfo={
name=d.uname,
quality=d.quality,
fc=d.fight_force,
htid=d.utid
},
oppoInfo={
name=e.uname,
quality=e.quality,
fc=e.fight_force,
htid=e.utid
},
}
a.tmpData.formationInfo={
myInfo=l.myInfo,
oppoInfo=l.oppoInfo,
formation=b.formation,
}
for m,n in pairs(b.heroes)do
local o=tonumber(m)
local p=a.heroes[o]
p.hpPer=n.hpPer
p.spPer=n.spPer
if p.hpPer==-1 and p.pos then
local q=p.pos
a.formation[q]=nil
p.pos=nil
local r=g.databaseManager.heroReader:getRowById(p.htid)
local s
if r.isProtagonist then
s=1
else
s=r.prototype
end
a.formationCheckTb[s]=nil
end
end
local t=false
if b.result==1 then
local u=g.databaseManager.twinsBattleCopyRD:getRowById(a.layer)
local v=u.score[c]
a.point=a.point+v
a.tmpData.point=v
local w=u[string.format("reward"..c)]
local x=g.util:parseDropsToTable(b.drop)
e.isDefeated=1
local y=0
for z,A in ipairs(a.enemy[a.layer])do
if A.isDefeated==1 then
y=y+1
end
end
if y==3 then
a.layer=a.layer+1
if a.layer==twinsBattleData.LAYER_MAX+1 then
t=true
end
end
for B,C in pairs(b.localItem)do
local D=tonumber(B)do
a.itemData[D].num=a.itemData[D].num+C
end
end
a.tmpData.rewards=a:combineRewards(w,x,b.localItem)
g.rewardManager:addRewardsByFixTb(a.tmpData.rewards,false)
end
a.tmpData.passAll=t
a.tmpData.result=b.result
fightProxy:clearData()
fightProxy:decodeFightReport(b.battleRecord)
local E=fightProxy:getUserInfo()
l.myInfo.fc=E["1"].fight_force
fightProxy:setFightBaseData({bgPic=g.databaseManager.twinsBattleConfigRD:getRowById(1).bg_id,isJump=true})
g.battleManager:creatFight(g.fightConst.TWINS_BATTLE,{myFightData=l,formationInfo=formationInfo})
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_MATCH_PANEL)
end
function battleCB(a,b)
if a.tmpData.result==1 then
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_TWINS_BATTLE
c.resource={{g.priceTypeConst.INTEGRAL,0,a.tmpData.point}}
c.drop=a.tmpData.rewards
if a.tmpData.passAll then
c.backCb=function()
g.moduleManager.backScene()
local a=g.databaseManager.twinsBattleConfigRD:getRowById(1).pass_reward
g.rewardManager:addRewardsByFixTb(a,false)
g.moduleManager.open(g.panelNameConst.twinsBattleComepletePanel,a)
end
end
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})
else
local d=CopyAccountDto:new()
d.type=CopyAccountDto.TYPE_TWINS_BATTLE
d.formationInfo=a.tmpData.formationInfo
d.resource={}
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=d})
end
end
function getReportByBrid(a,b)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_GET_REPORT_BY_BRID,function(b,c)a:onGetReportByBrid(b)end,{b})
end
_B(_M,"onGetReportByBrid",36)
function rawUseItem(a,b)
if b.num==0 then
g.alertSuspend:showAlert(lang("dzj_str_11"))
elseif b.id==1 then
local c=false
for d,e in ipairs(a.heroes)do
if e.hpPer==-1 then
c=true
break
end
end
if c then
g.moduleManager.open(g.panelNameConst.twinsBattleItemHeroChoosePanel,b)
else
g.alertSuspend:showAlert(lang("translate_2130"))
end
else
a:useItem(b,heroListId)
end
end
function useItem(a,b,c,d)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_USE_ITEM,function(e,f)a:onUseItem(e,b,c,d)end,{b.id,c})
end
function onUseItem(a,b,c,d,e)
if b.ret=="ok"then
for f,h in pairs(b.heroes)do
local i=tonumber(f)
myData=a.heroes[i]
myData.hpPer=h.hpPer
myData.spPer=h.spPer
end
c.num=c.num-1
if e then
e()
end
if c.id==1 then
g.alertSuspend:showAlert(lang("translate_2131"))
else
g.alertSuspend:showAlert(lang("translate_2132"))
end
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_ITEM_PANEL)
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_MATCH_HEROES)
elseif b.ret=="wrong_condition"then
g.alertSuspend:showAlert(ITEM_CONDITION_TIPS[c.id])
elseif b.ret=="all_dead"then
g.alertSuspend:showAlert(lang("translate_2133"))
else
g.alertSuspend:showAlert(lang("translate_2134"))
end
end
function getPlayerFormation(a,b,c)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_GET_PLAYER_FORMATION,function(b,c)a:onGetPlayerFormation(b)end,{c})
end
_B(_M,"onGetPlayerFormation",4401)
function getEnemyFormation(a,b)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_GET_ENEMY_FORMATION,function(b,c)a:onGetEnemyFormation(b)end,{a.tmpData.panelLayer,b})
end
_B(_M,"onGetEnemyFormation",4401)
function sweep(a,b)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_SWEEP,function(c,d)a:onSweep(c,b)end,{})
end
function onSweep(a,b,c)
if b=="team_not_reg"then
g.alertSuspend:showAlert(lang("translate_3054"))
return
end
a.layer=c+1
a.point=a.point+b.point
local d=b.reward
local e=g.util:parseDropsToTable(b.drop)
for f,h in ipairs(a.heroes)do
h.hpPer=100
h.spPer=100
end
for i,j in pairs(b.localItem)do
local k=tonumber(i)do
a.itemData[k].num=a.itemData[k].num+j
end
end
local l=a:combineRewards(d,e,b.localItem)
if b.enemy then
for m,n in pairs(b.enemy)do
local o={}
for p,q in pairs(n)do
q.layer=tonumber(m)
o[tonumber(p)]=q
end
a.enemy[tonumber(m)]=o
end
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,l)
g.rewardManager:addRewardsByFixTb(l,false)
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_MATCH_PANEL)
end
function leaveTeam(a,b)
if not a:checkTime()then
b()
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_LEAVE_TEAM,function(c,d)a:onLeaveTeam(c,b)end,nil)
end
function onLeaveTeam(a,b,c)
if c then
c()
end
end
function changeFormation(a)
if not a:checkTime()then
return
end
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_CHANGE_FORMATION,function(b,c)a:onChangeFormation(b)end,{a.formation})
end
function onChangeFormation(a,b)
g.alertSuspend:showAlert(lang("translate_2135"))
g.moduleManager.close(g.panelNameConst.twinsBattleFormationPanel)
end
function enterModule(a)
a:loadRes()
if a.isReg==1 and a:getMyData().isLeader==1 then
g.moduleManager.open(g.panelNameConst.twinsBattleMatchPanel,{isEnterModule=true},true)
else
g.moduleManager.open(g.panelNameConst.twinsBattlePanel,{isEnterModule=true},true)
end
end
function touchHero(a,b)
if b.pos then
a.formation[b.pos]=nil
local c=g.databaseManager.heroReader:getRowById(b.htid)
local d
if c.isProtagonist then
d=1
else
d=c.prototype
end
a.formationCheckTb[d]=nil
b.pos=nil
else
local e
local f=g.databaseManager.heroReader:getRowById(b.htid)
local h
if f.isProtagonist then
h=1
else
h=f.prototype
end
if a.formationCheckTb[h]then
if h==1 then
g.alertSuspend:showAlert(lang("translate_2136"))
else
g.alertSuspend:showAlert(lang("translate_2137"))
end
else
if not a.formation[b.oldPos]then
e=b.oldPos
end
for i=1,6 do
if not a.formation[POS_LIST[i]]then
e=POS_LIST[i]
break
end
end
if e then
a.formation[e]=b.index
b.pos=e
a.formationCheckTb[h]=true
else
g.alertSuspend:showAlert(lang("translate_2138"))
end
end
end
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_MATCH_HEROES)
end
function getFormationList(a)return a.formation end
function getHeroInfoByIndex(a,b)return a.heroes[b]end
function updatePosList(a,b,c)
a.formation[b]=c
if c then
local d=a.heroes[c]
d.pos=b
end
end
function leave(a)
a.va_team=nil
a.isInModule=false
twinsBattleData.proxyListener=nil
a:removeRes()
end
function loadRes(a)
local b=RES_CONST.ARM_PATH
g.assetManager:loadRes(string.format("%s%s",b,"BG_wushuangzhanchangTX"))
g.assetManager:loadRes(string.format("%s%s",b,"BG_wushuangzhanchangTX_yuanjing"))
end
function removeRes(a)
local b=RES_CONST.ARM_PATH
g.assetManager:removeRes(string.format("%s%s",b,"BG_wushuangzhanchangTX"))
g.assetManager:removeRes(string.format("%s%s",b,"BG_wushuangzhanchangTX_yuanjing"))
end
function combineRewards(a,b,c,d)
local e={}
for f,h in pairs(d)do
local i=tonumber(f)do
local j=a.itemData[i].sData.id
table.insert(e,{54,j,h})
end
end
local k=g.util:mergeTable(b,c)
local l=g.util:mergeTable(k,e)
return g.util:mergeRewards(l)
end
function closeAllPanel(a)
g.moduleManager.close(g.panelNameConst.twinsBattleMatchPanel)
g.moduleManager.close(g.panelNameConst.twinsBattlePanel)
end
function exitMember(a)
g.network:sendMsg(g.netConst.CS_TWINSBATTLE_LEAVE_TEAM_AFTER,function(b,c)
if b=="can_not_leave"then
g.alertSuspend:showAlert(lang("translate_3055"))
return
end
a:parseData(b)
sendNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_PANEL)
end,{})
end end end,true)
_R("game/modules/twinsBattle/TwinsBattleRankListPanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
twinsBattleData=g.mainData.twinsBattleData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TwinsBattleRankListItem=_RM"twinsBattle.component.TwinsBattleRankListItem"
TwinsBattleRewardShowItem=_RM"twinsBattle.component.TwinsBattleRewardShowItem"
TabButtonList=_RU"TabButtonList"
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_rankList")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
end
function initComp(a)
a.rankBtn=a.panel:getUIByName("Button_rankList")
a.scoreRewardBtn=a.panel:getUIByName("Button_scoreReward")
a.scoreLab=a.panel:getUIByName("Label_jifenNum")
a.rankLab=a.panel:getUIByName("Label_rankNum")
a.ranktargetLab=a.panel:getUIByName("Label_rankNum_target")
local b=a.panel:getUIByName("ListView_show")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.rewardLV=b
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local c={}
c[a.rankBtn]=function()a:tabsBtnHandler(1)end
c[a.scoreRewardBtn]=function()a:tabsBtnHandler(2)end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.rankBtn)
a:tabsBtnHandler(1)
end
function setDataToUI(a)
local b=twinsBattleProxy.myRank
if b and b.rank_num~=0 then
a.scoreLab:setText(b.point)
a.rankLab:setText(b.rank_num)
local c
local d=g.databaseManager.twinsBattleRewardRD:getAllIds()
local e=#d
local f=e+1
for h=1,e do
local i=g.databaseManager.twinsBattleRewardRD:getRowById(h)
if b.rank_num<=i.rank[2]then
f=h
break
end
end
if f>1 then
c=f-1
else
c=1
end
a.ranktargetLab:setText(g.databaseManager.twinsBattleRewardRD:getRowById(c).rank[2])
else
a.scoreLab:setText(0)
a.rankLab:setText(lang("armRecuit_9"))
a.ranktargetLab:setText("-")
end
end
function tabsBtnHandler(a,b)
local c,d,e
if b==1 then
d=TwinsBattleRankListItem
e={750,140}
c=twinsBattleProxy.rankList
elseif b==2 then
d=TwinsBattleRewardShowItem
e={750,168}
c=g.databaseManager.twinsBattleRewardRD:getAllIds()
end
a.rewardLVA:regUI(a.rewardLV,d,e[2],0,1,e[1],0)
a.rewardLVA:resetData(c)
end
function getName(a)return g.panelNameConst.twinsBattleRankListPanel end
_B(_M,"clear",2254) end)
_R("game/modules/twinsBattle/TwinsBattleReportPanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TwinsBattleReportItem=_RM"twinsBattle.component.TwinsBattleReportItem"
_B(_M,"ctor",2787)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_zhanji")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
a:regNote()
end
function initComp(a)
local b=a.panel:getUIByName("ListView_zhanji")
b:setTouchEnabled(true)
a.reportLVA=ListViewWithBaseCellAdapter:new()
a.reportLVA:regUI(b,TwinsBattleReportItem,80,0,1,840,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function setDataToUI(a)a.reportLVA:resetData(twinsBattleProxy.reportList)end
function getName(a)return g.panelNameConst.twinsBattleReportPanel end
_B(_M,"clear",992,"regNote",2,"removeNote",2) end)
_R("game/modules/twinsBattle/TwinsBattleSendMsgPanel",function(...) module(...,_SU"BasePanel",_PS)
EditBox=_RU"EditBox"
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
MAX_LENGTH=30
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_chat")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
a:regNote()
end
_B(_M,"createInputBox",7667,"initComp",5786)
function onButtonSend(a)
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
twinsBattleProxy:sendMsg(a.inputBox:getText())
end
_B(_M,"createTabEvent",2638,"createTabSound",1969,"setDataToUI",5559)
function getName(a)return g.panelNameConst.twinsBattleSendMsgPanel end
_B(_M,"setTouchPriorityForSelf",3734,"clear",992,"regNote",2,"removeNote",2) end)
_R("game/modules/twinsBattle/TwinsBattleTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TwinsBattleTaskItem=_RM"twinsBattle.component.TwinsBattleTaskItem"
twinsBattleData=g.mainData.twinsBattleData
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_task")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
a.rewardProcess=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_reward"))
a.rewardProLab=a.panel:getUIByName("Label_progress")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._button_get_all=a.panel:getUIByName("Button_recieve")
local b=a.panel:getUIByName("ListView_reward")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(b,TwinsBattleTaskItem,134,10,1,760,0)
a:onRefreshRewardPanel()
a:regNote()
end
_B(_M,"onRefreshRewardPanel",156)
function onGetReward(a,b)
local c=twinsBattleData.taskData
local d={}
for e,f in pairs(c)do
table.insert(d,f)
end
local g=function(b,c)
return a:taskDataSort(b,c)
end
table.sort(d,g)
local h=0
for i=#d,1,-1 do
if d[i].gotten==0 then
break
end
h=h+1
end
a.rewardProcess:setPercent(h/#d*100)
a.rewardProLab:setText(string.format("%d/%d",h,#d))
a.rewardLVA:resetData(d)
a._button_get_all:setVisible(twinsBattleProxy:checkHasTaskReward())
end
function taskDataSort(a,b,c)
local d,e
d=a:taskDataState(b)
e=a:taskDataState(c)
if d==e then
return b.id<c.id
else
return d<e
end
end
function taskDataState(a,b)
if b.progress>=b.sData.num and b.gotten==0 then
return 1
elseif b.gotten==1 then
return 3
else
return 2
end
end
function getName(a)return g.panelNameConst.twinsBattleTaskPanel end
_B(_M,"clear",2961)
function createEventTable(a)
local b={}
b["Button_recieve"]=function()twinsBattleProxy:claimAllReward()end
return b
end
function createTabSound(a)
local b={}
b["Button_recieve"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function regNote(a)
regNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_TASK_PANEL,a.onGetReward,a)
end
function removeNote(a)removeNotification(g.noteConst.NOTE_TWINS_BATTLE_REFRESH_TASK_PANEL,a)end end)
_R("game/modules/twinsBattle/component/TwinsBattleHeroInfo",function(...) module(...,seeall("game.struct.heroOther.HeroInfo"),_PS)
function init(a,b)
a.hid=b["hid"]
a:_setHtid(b["htid"])
a.dress_id=b["dress_id"]or 0
a.title_id=b["title_id"]
a.level=b["level"]
a.exp=b["exp"]
a.evolve_level=b["evolve_level"]
a.upgrade_level=b["upgrade_level"]or 0
a.va_use_wash=b["va_use_wash"]or{}
a.va_last_wash=b["va_last_wash"]or{}
a.va_wash_count=b["va_wash_count"]or{}
a.is_lock=b["is_lock"]or 0
a:initSkill(b["arrSkill"])
a:setStarLevel(0,1)
a:_initProtagonist()
a:initUnionInfo()
a:setStarLevel(b["hero_star_pos"]or 0,b["hero_star_level"]or 1)
a:setAwakeRankAndLevel(b["awake_rank"]or 0,b["awake_level"]or 0)
a:setGoldRankAndLevel(b["gold_rank"]or 0,b["gold_level"]or 0)
a:setPillRankAndLevel(b["hero_pill_rank"]or 0,b["hero_pill_level"]or 0)
a.hero_fight_force=b.hero_fight_force
a.owner=b.owner
a.oldPos=b.oldPos
a.hpPer=b.hpPer
a.spPer=b.spPer
end end)
_R("game/modules/twinsBattle/component/TwinsBattleInviteItem",function(...) module(...,_SU"BaseListViewCell",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
HeadIcon=_RU"headIcon.headIcon"
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_twinsBattle_invite_item")
a:addChild(a.panel)
a.headPnl=a.panel:getUIByName("Panel_icon")
a.lvLab=a.panel:getUIByName("Label_level")
a.nameLab=a.panel:getUIByName("Label_name")
a.fcLab=a.panel:getUIByName("Label_ZhanDouLiNum")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",7453,"addUserHead",4298,"removeUserHead",3476)
function createTabEvent(a)
local b={}
b["Button_invite"]=
function()
twinsBattleProxy:invitePlayer(a.data.uid,a.index)
end
return b
end
_B(_M,"createTabSound",1952,"clearData",1000,"dispose",224) end)
_R("game/modules/twinsBattle/component/TwinsBattleInvitedItem",function(...) module(...,_SU"BaseListViewCell",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",7034,"setData",7453,"addUserHead",4298,"removeUserHead",3476)
function createTabEvent(a)
local b={}
b["Button_joinIn"]=
function()
if twinsBattleProxy.va_team then
local b=function(...)
local b=function(...)
twinsBattleProxy:enterTeam(a.index,a.data.room_id)
end
twinsBattleProxy:leaveAndEnterTeam(b)
end
g.alertManager:showAlert(lang("translate_1925"),b,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)
else
twinsBattleProxy:enterTeam(a.index,a.data.room_id)
end
end
return b
end
_B(_M,"createTabSound",1954,"clearData",1000,"dispose",224) end)
_R("game/modules/twinsBattle/component/TwinsBattleItemHeroChooseItem",function(...) module(...,_SU"BaseListViewCell",_PS)
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"
armature=nil
index=nil
data=nil
_B(_M,"ctor",4665)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_itemChooseHeroCell")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.zhanliLab=a.panel:getUIByName("Label_zhanli")
a.headImg=a.panel:getUIByName("Image_head")
a.chooseImg=a.panel:getUIByName("Image_choose")
a.markImg=a.panel:getUIByName("Image_mark")
a.starPnl=a.panel:getUIByName("Panel_star")
a.chooseImg:setVisible(false)
g.util.addLabelStrokeHex(a.nameLab,"000000")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Panel_4"]=
function()
a.parent:selectCell(a.index)
end
return b
end
_B(_M,"createTabSound",1994)
function setSelect(a,b)a.chooseImg:setVisible(b)end
function setData(a,b,c)
a.index=c
a.data=b
a.parent=b.parent
local d=b.heroInfo
local e=g.databaseManager.heroReader:getRowById(d.htid)
local f=twinsBattleProxy.va_team[d.owner]
local h=d.awake_rank
a.zhanliLab:setText(g.util.dealNumToWanStr(math.floor(d.hero_fight_force)))
a.markImg:loadTexture(string.format("%spublic_icon_jidou_formation%d.png",g.resPathConst.PublicSourceIcon,d.owner))
local i=HeroIconInfo:new()
i:init(d)
local j=nil
if e.isProtagonist==1 then
j=f.uname
i.userInfo=f
else
j=e.name
end
local k=BaseHeroIcon:new()
k:setHeroInfo(i,80)
a.headImg:addChild(k)
k:setPosition(ccp(-40,-40))
a.nameLab:setText(j)
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,d.htid))))
a.chooseImg:setVisible(b.selected)
end
_B(_M,"dispose",2,"createInstance",239) end)
_R("game/modules/twinsBattle/component/TwinsBattleItemItem",function(...) module(...,_SU"BaseListViewCell",_PS)
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_itemCell")
a.bt=a.panel:getUIByName("Button_use")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_info=a.panel:getUIByName("Label_describe")
a.img_icon=a.panel:getUIByName("Image_icon")
a.numLab=a.panel:getUIByName("Label_num")
a.bt:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
a.bt:setTitleOffsetY(1)
end
function createTabEvent(a)
local b={}
b["Button_use"]=function()twinsBattleProxy:rawUseItem(a.data)end
return b
end
_B(_M,"createTabSound",1980)
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
local d=b.sData
a.lb_name:setText(d.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
a.lb_info:setText(d.des)
a.img_icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d.small_pic))
a.numLab:setText(b.num)
end end)
_R("game/modules/twinsBattle/component/TwinsBattleMatchHeroChooseItem",function(...) module(...,_SU"BaseListViewCell",_PS)
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroIconInfo=_RS"heroIcon.HeroIconInfo"
armature=nil
index=nil
data=nil
_B(_M,"ctor",4665)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_prepareItem")
a:addChild(a.panel)
a.zhanliLab=a.panel:getUIByName("Label_zhanli")
a.headImg=a.panel:getUIByName("Image_item")
a.isPlayerImg=a.panel:getUIByName("Image_16")
a.hpBar=a.panel:getUIByName("ProgressBar_hp")
a.spBar=a.panel:getUIByName("ProgressBar_anger")
a.chooseImg=a.panel:getUIByName("Image_gou")
a.markImg=a.panel:getUIByName("Image_mark")
a.deadImg=a.panel:getUIByName("Image_black")
a.touchPnl=a.panel:getUIByName("Panel_5")
a.chooseImg:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Panel_5"]=
function()
twinsBattleProxy:touchHero(a.data)
end
return b
end
function createTabSound(a)
local b={}
b["Panel_5"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setSelect(a,b)a.chooseImg:setVisible(b)end
function setData(a,b,c)
a.index=c
a.data=b
local d=g.databaseManager.heroReader:getRowById(b.htid)
local e=twinsBattleProxy.va_team[b.owner]
local f=b.awake_rank
a.zhanliLab:setText(g.util.dealNumToWanStr(math.floor(b.hero_fight_force)))
a.markImg:loadTexture(string.format("%spublic_icon_jidou_formation%d.png",g.resPathConst.PublicSourceIcon,b.owner))
local h=HeroIconInfo:new()
h:init(b)
local i=nil
if d.isProtagonist==1 then
i=e.uname
h.userInfo=e
a.isPlayerImg:setVisible(true)
else
i=d.name
a.isPlayerImg:setVisible(false)
end
local j=BaseHeroIcon:new()
j:setHeroInfo(h,100)
a.headImg:addChild(j)
j:setPosition(ccp(0,0))
a.hpBar:setPercent(b.hpPer)
a.spBar:setPercent(b.spPer)
if b.hpPer==-1 then
a.deadImg:setVisible(true)
a.touchPnl:setTouchEnabled(false)
else
a.deadImg:setVisible(false)
a.touchPnl:setTouchEnabled(true)
end
if b.pos then
a.chooseImg:setVisible(true)
else
a.chooseImg:setVisible(false)
end
end
_B(_M,"dispose",2,"createInstance",239) end)
_R("game/modules/twinsBattle/component/TwinsBattleMatchPlayerItem",function(...) module(...,_SU"BaseUI",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
FRAME_RATE=UIEffectUtil.FrameRate
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_twinsBattle_matchItem")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.fcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.fcPnl=a.panel:getUIByName("Panel_zhanli")
a.fcPnl:addChild(a.fcLab)
a.checkBtn=a.panel:getUIByName("Button_check")
a.touchPnl=a.panel:getUIByName("Panel_touch")
a.heroPnl=a.panel:getUIByName("Panel_hero")
a.defeatImg=a.panel:getUIByName("Image_defeated")
a.scoreLab=a.panel:getUIByName("Label_score")
g.util.addLabelStroke(a.nameLab,ccc3(0x26,0x17,0x17))
g.util.addLabelStroke(a.scoreLab,ccc3(0x18,0x0c,0x00))
g.util.addLabelStroke(a.panel:getUIByName("Label_scoreName"),ccc3(0x18,0x0c,0x00))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c,d)
a:clearData()
a.data=b
a.index=c
if b then
local e=g.databaseManager.twinsBattleCopyRD:getRowById(twinsBattleProxy.tmpData.panelLayer)
a.index=c
a.parent=d
a.scoreLab:setText(e.score[c])
a:addLihuiSprite()
a.nameLab:setText(string.format("%s.S%d",b.uname,b.server_id%10000))
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.fcLab:setText(b.fight_force_max)
if b.isDefeated==1 then
a.defeatImg:setVisible(true)
a.touchPnl:setTouchEnabled(false)
a.playerLihui:setGray(1)
else
a.defeatImg:setVisible(false)
a.touchPnl:setTouchEnabled(true)
a.playerLihui:setGray(0)
end
end
end
_B(_M,"addLihuiSprite",7595,"clearData",3201)
function createTabEvent(a)
local b={}
b["Button_check"]=
function()
twinsBattleProxy:getEnemyFormation(a.index)
end
b["Panel_touch"]=
function()
if a.data.layer==twinsBattleProxy.layer then
twinsBattleProxy:attack(a.index)
else
g.alertSuspend:showAlert(lang("translate_2112"))
end
end
return b
end
function createTabSound(a)
local b={}
b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_touch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",199,"dispose",976) end)
_R("game/modules/twinsBattle/component/TwinsBattleRankListItem",function(...) module(...,_SM"ranklist.components.RanklistBaseContentCell",_PS)
teamBattleCSProxy=_RM("teamBattleCS.TeamBattleCSProxy"):ins()
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",6569)
function refreshContent(a)
local b=HeadIcon:new()
local c={
utid=a.data.utid,
size=80,
quality=a.data.quality,
fashionId=a.data.dress_id,
}
b:setData(c)
a:addUserHead(b)
a.nameLab:setText(string.format("%s.S%d",a.data.uname,a.data.server_id%10000))
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.data.quality)))
a.scoreLab:setText(a.data.point)
a.fcLab:setText(a.data.fight_force_max)
end
function addUserHead(a,b)
a.profile=b
if a.profile then
a.profile:setPosition(ccp(0,0))
a.groupImg:addChild(a.profile)
end
end
_B(_M,"removeUserHead",3476)
function getContentPanel(a)return g.baseJsonUI:new("UI_twinsBattle_rankListCell_people")end
_B(_M,"clearData",1000,"dispose",1001) end)
_R("game/modules/twinsBattle/component/TwinsBattleReportItem",function(...) module(...,_SU"BaseListViewCell",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_twinsBattle_zhanjiCell")
a:addChild(a.panel)
a.layer=a.panel:getUIByName("Label_battleName")
a.uname=a.panel:getUIByName("Label_rival_name")
a.fcLab=a.panel:getUIByName("Label_score")
a.resultImg=a.panel:getUIByName("Image_state")
a.checkBtn=a.panel:getUIByName("Button_check")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c,d)
a.data=b
a.index=c
local e,f
e="word/public_word_sheng"
f="word/public_word_bai"
if b.result==1 then
a.resultImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,e))
else
a.resultImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,f))
end
a.layer:setText(string.format(lang("qw_38"),b.layer))
a.uname:setText(b.uname)
a.fcLab:setText(b.fight_force)
end
function createTabEvent(a)
local b={}
b["Button_check"]=
function()
local b={fightReportId=a.data.brid}
g.battleManager:playFightReport(b)
end
return b
end
_B(_M,"createTabSound",1927,"clearData",222,"dispose",224) end)
_R("game/modules/twinsBattle/component/TwinsBattleRewardShowItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_twinsBattle_rankListCell_reward")
a:addChild(a.panel)
a.rankLab=a.panel:getUIByName("Label_rank")
a.rewardLV=a.panel:getUIByName("ListView_rewards")
end
function setData(a,b,c)
super.setData(a,b,c)
local d=g.databaseManager.twinsBattleRewardRD:getRowById(b)
local e=d.rank_reward
for f,h in ipairs(e)do
rewardIcon=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local i=g.priceIconFactory:getNameByTable(h)
local j=g.priceIconFactory:getPriceQualityByTypeAndID(h[1],h[2])
a.rewardLV:pushBackCustomItem(rewardIcon)
end
local k=nil
if d.rank[1]==d.rank[2]then
k=string.format(lang("translate_2113"),d.rank[1])
else
k=string.format(lang("translate_2114"),d.rank[1],d.rank[2])
end
a.rankLab:setText(k)
end
_B(_M,"clearData",1284,"dispose",224) end)
_R("game/modules/twinsBattle/component/TwinsBattleTaskItem",function(...) module(...,_SU"BaseListViewCell",_PS)
HuntDeerConst=_RC"HuntDeerConst"
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
TopKingIcon=_RM"topKing.item.TopKingIcon"
function dispose(a)
a._panel=nil
a:removeItems()
super.dispose(a)
end
_B(_M,"removeItems",4689,"ctor",775)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_twinsBattle_taskCell")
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
a.data=b
a._lb_name:setText(b.sData.name)
if b.sData.icon then
a:createIcon(b.sData.icon[1])
end
a:dealRewards()
a:dataChange()
end
function dealRewards(a)
a:removeItems()
a._items={}
local b=0
local c=1
for d,e in ipairs(a.data.sData.task_reward)do
local f=a:getRewardIcon(e)
a:addChild(f)
local g=160+c*125
f:setPosition(ccp(g,20))
c=c+1
table.insert(a._items,f)
end
end
function dataChange(a)
local b=a.data.progress
local c=a.data.sData.num
if c~=nil then
if b>c then
b=c
end
a._lb_progress_num:setText(string.format("(%d/",b))
a._lb_progress:setText(string.format("%d)",c))
else
a._lb_progress:setText(" ")
a._lb_progress_num:setText(" ")
end
a._btn_gain:setVisible(true)
a._img_have_gotten:setVisible(false)
if a.data.gotten==1 then
a._btn_gain:setVisible(false)
a._img_have_gotten:setVisible(true)
g.util:shader(a._panel,1,true)
else
g.util:shader(a._panel,0,true)
if b>=c then
g.util:shader(a._btn_gain,0,true)
a._btn_gain:setTouchEnabled(true)
else
g.util:shader(a._btn_gain,1,true)
a._btn_gain:setTouchEnabled(false)
end
end
end
_B(_M,"createIcon",7311,"getRewardIcon",7789)
function getRewardHandler(a)twinsBattleProxy:claimReward(a.data,function()end)end
_B(_M,"createTabEvent",2625,"createTabSound",1945) end)
_R("game/modules/twinsBattle/component/TwinsBattleTeamPlayerItem",function(...) module(...,_SU"BaseUI",_PS)
twinsBattleData=g.mainData.twinsBattleData
twinsBattleProxy=_RM("twinsBattle.TwinsBattleProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
FRAME_RATE=UIEffectUtil.FrameRate
READY_IMG_CONST={
"2","","1"
}
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_twinsBattle_roomItem")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.fcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.fcPnl=a.panel:getUIByName("Panel_zhanli")
a.fcPnl:addChild(a.fcLab)
a.dialogImg=a.panel:getUIByName("Image_chat")
a.dialogLab=a.panel:getUIByName("Label_chat")
a.checkBtn=a.panel:getUIByName("Button_check")
a.readyImg=a.panel:getUIByName("Image_ready")
a.leaderImg=a.panel:getUIByName("Image_leader")
a.kickBtn=a.panel:getUIByName("Button_delete")
a.heroPnl=a.panel:getUIByName("Panel_hero")
a.maxLayer=a.panel:getUIByName("Label_maxLayer")
g.util.addLabelStroke(a.nameLab,ccc3(0x00,0x00,0x00))
g.util.addLabelStroke(a.maxLayer,ccc3(0x5a,0x20,0x00))
g.util.addLabelStroke(a.panel:getUIByName("Label_orderDes"),ccc3(0x5a,0x20,0x00))
a.dialogImg:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c,d)
a:clearData()
a.data=b
if b then
a.index=c
a.parent=d
a.readyImg:loadTexture(string.format("%spublic_icon_ready%s.png",g.resPathConst.PublicSourceIcon,READY_IMG_CONST[c]))
a:addLihuiSprite()
a.nameLab:setText(b.uname)
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.fcLab:setText(b.fight_force)
if b.isRobot then
a.maxLayer:setText(lang("ui_2017"))
else
a.maxLayer:setText(b.max_layer)
end
if b.isLeader==1 then
a.leaderImg:setVisible(true)
else
a.leaderImg:setVisible(false)
end
if b.isReady==1 then
a.readyImg:setVisible(true)
else
a.readyImg:setVisible(false)
end
if twinsBattleProxy:getMyData().isLeader==1 and b.isLeader==0 and twinsBattleProxy.isReg==0 then
a.kickBtn:setVisible(true)
else
a.kickBtn:setVisible(false)
end
end
end
_B(_M,"addLihuiSprite",7595,"clearData",3201)
function createTabEvent(a)
local b={}
b["Button_check"]=
function()
twinsBattleProxy:getPlayerFormation(a.data,a.index)
end
b["Button_delete"]=
function()
twinsBattleProxy:kickOut(a.index)
end
return b
end
_B(_M,"playDialog",7420,"createTabSound",3344,"createInstance",199,"dispose",976) end)
_R("game/modules/twinsBattle/worktop/FormationSlot",function(...) module(...,_SU"DragSlot",_PS)
DragFormationItem=_RM"passCity.passCityFormation.worktop.DragFormationItem"
index=nil
heroInfo=nil
_B(_M,"setIndex",578,"regUpdateDataInterface",571)
function onTouchOver(a,b)a.image_frame:setVisible(b)end
function onTouchOverEnd(a,b,c)
a.image_frame:setVisible(false)
local d=b["heroInfo"]
if(c)then
if(a.item)then
if(d==a.item["heroInfo"])then
return
end
local e=a.item
c:addItem(a.item["heroInfo"])
a._updateDataFunc(c.index,a.item["heroInfo"]["index"])
a:addItem(d)
a._updateDataFunc(a.index,d["index"])
else
a:addItem(d)
a._updateDataFunc(a.index,d["index"])
c:removeItem()
a._updateDataFunc(c.index,nil)
end
else
if(a.heroInfo and a.heroInfo["isProtagonist"])then return end
a:addItem(d)
a._updateDataFunc(a.index,d["index"])
end
end
_B(_M,"addItem",5001,"removeItem",3155,"_creatItem",2995) end)
_R("game/modules/twinsBattle/worktop/TwinsBattleFormationWorktop",function(...) module(...,seeall("lib.Class"),_PS)
PassCityFormationProxy=_RM"passCity.passCityFormation.PassCityFormationProxy"
DragManager=require("game.manager.DragManager")
FormationSlot=_RM"twinsBattle.worktop.FormationSlot"
pos_list={2,3,5,6,8,9}
_B(_M,"regUIAndInterface",3284,"_initFormationSlot",5349,"_creatFormationSlot",5584,"refreshLayout",1501,"_refreshFormation",5942)
attack_sep_list={3,6,9,2,5,8}
attack_sep_str={lang("qw_4"),lang("qw_5"),lang("qw_6"),lang("qw_7"),lang("qw_8"),lang("qw_9")}
_B(_M,"updateAttackSep",5943,"dispose",2) end)
