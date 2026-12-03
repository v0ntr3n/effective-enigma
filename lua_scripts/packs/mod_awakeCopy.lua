local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/awakeCopy/AwakeCopyBuyAttackNumPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeCopyProxy=_RM"awakeCopy.AwakeCopyProxy"
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._sure_back=c["sureCb"]
a._proxy=AwakeCopyProxy:ins()
a._left_buy_num=a._proxy:getLeftBuyTimes()
a:initLayout()
a:updateBuyNum(1)
a:setOutSideClose(true)
end
_B(_M,"initLayout",7718,"updateBuyNum",7737,"onButtonConfirm",5502,"onButtonChangeNum",1250,"onButtonCancel",143,"createEventTable",6926,"createTabSound",4876)
function getName(a)return g.panelNameConst.awakeCopyBuyAttackNumPanel end end)
_R("game/modules/awakeCopy/AwakeCopyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
AwakeCopyProxy=_RM"awakeCopy.AwakeCopyProxy"
_copy_id=nil
function dispose(a)
a._copy_id=nil
a._proxy=nil
a:removeBindable()
a:removeNoter()
a:removeLihui()
super.dispose(a)
end
_B(_M,"removeBindable",2,"addBindable",2,"removeNoter",2,"addNoter",2,"removeLihui",3191)
function ctor(a)
super.ctor(a)
a._proxy=AwakeCopyProxy:ins()
a:initLayout()
a:addBindable()
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_copy_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_title")
a._lb_team_num=a._panel:getUIByName("Label_teamNum")
local b=a._panel:getUIByName("Label_team")
a._img_bg=a._panel:getUIByName("Image_bg3")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_team_num)
g.util.addLabelStroke(b)
end
function setData(a,b,c)
super.setData(a,b,c)
a._copy_id=b
a._index=c
a:updateLayout()
end
function updateLayout(a)
a:removeLihui()
local b=g.databaseManager.awakeCopyReader:getRowById(a._copy_id)
local c=b["strong_name"]
a._lb_name:setText(c)
local d=a._proxy:getTeamNumList()
local e=0
if d[a._copy_id]then
e=d[a._copy_id]["open_num"]
end
a._lb_team_num:setText(e)
local f=a._panel:getSize()
local h=b["strong_pic"]
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(h)
a._lihui_sprite:setScale(0.8)
a._lihui_sprite:setPosition(ccp(f.width*0.5,0))
local i=a._panel:getUIByName("Panel_hero")
i:addChild(a._lihui_sprite)
local j=b["strong_bg"]
j=string.format("%sbg/%s.png",g.resPathConst.PublicSource,j)
a._img_bg:loadTexture(j)
local k=a._panel:getUIByName("Image_bg")
local l=a._proxy:getCurCopyIsAttack(a._copy_id)
if l then
g.util:shader(k,0,true)
a._lihui_sprite:setGray(0)
else
g.util:shader(k,1,true)
a._lihui_sprite:setGray(1)
end
end
function copyHandler(a)
if a._proxy:getCurCopyCanAttack(a._copy_id,true)then
g.moduleManager.open(g.panelNameConst.awakeCopyTeamPanel,a._copy_id)
end
end
_B(_M,"rewardScanHandler",1719)
function createTabEvent(a)
local b={}
b["Image_bg"]=function()a:copyHandler()end
b["Button_reward_preview"]=function()a:rewardScanHandler()end
return b
end
function createTabSound(a)
local b={}
b["Image_bg"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_reward_preview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/awakeCopy/AwakeCopyProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_AWAKECOPY_GET_ROOMLIST end
_B(_M,"_moduleRequestArgs",37,"essentialData",1489)
function parseData(a,b)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
else
g.mainData.awakeCopyData:setTeamNumList(b)
end
end
function getShowChapterData(a)
local b=g.databaseManager.awakeCopyReader:getAllIds()
local c=g.mainData.awakeCopyData:getPassCopyData()
local d={}
local e=0
for f,h in pairs(c)do
table.insert(d,f)
e=math.max(e,f)
end
if e>0 then
local i=g.databaseManager.awakeCopyReader:getRowById(e)
local j=i["pos_id"]
e=j
table.insert(d,j)
else
local k=0
for l,m in pairs(b)do
local n=g.databaseManager.awakeCopyReader:getRowById(m)
if not n["pre_id"]then
k=m
break
end
end
table.insert(d,k)
e=k
end
local o=e
local p=3
while(p>0 and o)do
local q=g.databaseManager.awakeCopyReader:getRowById(o)
local r=q["pos_id"]
table.insert(d,r)
o=r
p=p-1
end
local s=function(a,b)
return a<b
end
table.sort(d,s)
return d
end
function getTeamNumList(a)return g.mainData.awakeCopyData:getTeamNumList()or{}end
_B(_M,"getLeftAttackTimes",889)
function getLeftAssitTimes(a)return g.mainData.awakeCopyData:getLeftAssitTimes()end
function getHaveBuyTimes(a)return g.mainData.awakeCopyData:getBuyAttackTimes()end
function getLeftBuyTimes(a)
local b=g.databaseManager.vipReader:getBuyAwakeCopyTimes(g.mainData.userdata.vip)
local c=g.mainData.awakeCopyData:getBuyAttackTimes()
return b-c
end
function getCostBuyTimes(a,b)
local c=g.databaseManager.awakeCopyConfigReader:getBuyCost()
for d,e in pairs(c)do
local f=e[1]
if b<=f then
return e[2]
end
end
end
function getCurCopyIsAttack(a,b,c)return g.mainData.awakeCopyData:checkCurCopyIsAttack(b,c)end
function getCurCopyCanAttack(a,b,c)
return g.mainData.awakeCopyData:checkCurCopyCanAttack(b,c)
end
function getRewardScanByCopyId(a,b)
local c=g.databaseManager.awakeCopyReader:getRowById(b)
local d=c["reward_view"]
return d
end
function sendBuyAttackTimes(a,b,c,d)
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,c,true)then
return
end
g.network:sendMsg(g.netConst.CS_AWAKECOPY_BUY_NUM,function(e,f)
a:onResponseBuyAttackTimes(e,b,c,d)
end,{b})
end
function onResponseBuyAttackTimes(a,b,c,d,e)
if b=="ok"then
g.mainData.awakeCopyData:addBuyAttackTimes(c)
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)
if e then
e()
end
end
end
function checkHaveInvited(a)return g.mainData.awakeCopyTeamData:checkHaveInvited()end
function getShowMainBtn(a)return g.mainData.awakeCopyTeamData:getShowMainBtn()end end)
_R("game/modules/awakeCopy/AwakeCopyRewardScanCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_template_id=nil
_item=nil
_size=nil
_B(_M,"dispose",2513,"ctor",3682,"setData",1849)
function updateCell(a)
if a._item then
a._item:removeFromParentAndCleanup(true)
a._item=nil
end
if not a._data then
return
end
a._item=g.priceIconFactory:createIconByTable(a._data,g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_CLICK,true,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a:addChild(a._item)
local b=a._item:getContentSize()
end end)
_R("game/modules/awakeCopy/AwakeCopyRewardScanPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeCopyProxy=_RM"awakeCopy.AwakeCopyProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
AwakeCopyRewardScanCell=_RM"awakeCopy.AwakeCopyRewardScanCell"
_proxy=nil
_copy_id=nil
function dispose(a)
a._proxy=nil
a._copy_id=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=AwakeCopyProxy:ins()
a._copy_id=c
a:dataReady()
end
function dataReady(a)
if not a._copy_id then
return
end
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_reward_view")
a._panel:addEvent(a:createEventTable())
a:addWidget(a._panel)
a._list_view=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,AwakeCopyRewardScanCell,130,10,4,100,25)
local b=a._proxy:getRewardScanByCopyId(a._copy_id)
a._list_adapter:resetData(b)
end
_B(_M,"createEventTable",533)
function getName(a)return g.panelNameConst.awakeCopyRewardScanPanel end end)
_R("game/modules/awakeCopy/AwakeCopyScene",function(...) module(...,_SU"BaseScene",_PS)
AwakeCopyProxy=_RM"awakeCopy.AwakeCopyProxy"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChatConst=_RC"ChatConst"
AwakeCopyCell=_RM"awakeCopy.AwakeCopyCell"
_B(_M,"dispose",5374)
function removeNoter(a)removeNotification(g.noteConst.CHAT_MSG_CHANGE,a)end
function addNoter(a)regNotification(g.noteConst.CHAT_MSG_CHANGE,a.updateChatRed,a)end
function addBindable(a)
g.mainData.awakeCopyData:bindSetter("_attack_times_change",a.updateTimes,a)
g.mainData.awakeCopyTeamData:bindSetter("_show_main_btn",a.updateInvitedRed,a)
end
function removeBindable(a)
g.mainData.awakeCopyData:unbindSetter("_attack_times_change",a)
g.mainData.awakeCopyTeamData:unbindSetter("_show_main_btn",a)
end
function ctor(a,b)
super.ctor(a,b)
a._proxy=AwakeCopyProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
if g.mainData.legionData:getGuildID()then
a._list_adapter=nil
a:initLayout()
a:initResouceUI()
a:addNoter()
a:addBindable()
a:sceneReady()
else
a:addNoter()
a:addBindable()
super.sceneReady(a)
g.moduleManager.backScene()
end
end
function sceneReady(a)
super.sceneReady(a)
a:updateList()
a:updateTimes()
a:updateInvitedRed()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_main")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._lb_attack_num=a._panel:getUIByName("Label_attackNum")
a._lb_assis_num=a._panel:getUIByName("Label_assistNum")
local b=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,AwakeCopyCell,270,15)
local c=a._panel:getUIByName("Label_attack")
local d=a._panel:getUIByName("Label_assist")
g.util.addLabelStroke(a._lb_attack_num)
g.util.addLabelStroke(a._lb_assis_num)
g.util.addLabelStroke(c)
g.util.addLabelStroke(d)
a._img_team_red=a._panel:getUIByName("Image_red")
a._img_chat_red=a._panel:getUIByName("Image_chat_red")
a._img_chat_red:setVisible(false)
end
function initResouceUI(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.GUILD_CONTRIBUTION,{g.priceTypeConst.ITEM,10031}})
a:addChild(a._resourcesUI)
end
function updateList(a)
local b=a._proxy:getShowChapterData()or{}
a._list_adapter:resetData(b)
local c=0
for d,e in pairs(b)do
if a._proxy:getCurCopyIsAttack(e)then
c=d
end
end
a._list_adapter:jumpToIndex(c)
end
function updateTimes(a)
local b=g.databaseManager.awakeCopyConfigReader:getAttackTimes()
local c=a._proxy:getLeftAttackTimes()
a._lb_attack_num:setText(c.."/"..b)
local d=a._proxy:getLeftAssitTimes()
a._lb_assis_num:setText(d)
end
function updateInvitedRed(a)local b=a._proxy:getShowMainBtn()a._img_team_red:setVisible(b)end
_B(_M,"updateChatRed",3257)
function buyHandler(a)
a._left_buy_num=a._proxy:getLeftBuyTimes()
if a._left_buy_num>0 then
g.moduleManager.open(g.panelNameConst.awakeCopyBuyAttackNumPanel)
else
local b=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
local c={
cancelCb=nil,
sureCb=b,
tip1=nil,
tip2=lang("world_team_31"),
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,c)
end
end
_B(_M,"teamHandler",1109,"formationHandler",1144,"chatHandler",3444)
function explainHandler(a)g.moduleManager.open(g.panelNameConst.imageIntroductionPanel,10)end
_B(_M,"closeHandler",531)
function createEventTable(a)
local b={}
b["Button_return"]=function()a:closeHandler()end
b["Button_buy"]=function()a:buyHandler()end
b["Button_team"]=function()a:teamHandler()end
b["Button_formation"]=function()a:formationHandler()end
b["Button_chat"]=function()a:chatHandler()end
b["Button_explain"]=function()a:explainHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_team"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_formation"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function backScene(a)
super.backScene(a)
if g.mainData.legionData:getGuildID()then
a:updateList()
a:updateTimes()
a:updateInvitedRed()
end
end end)
_R("game/modules/awakeCopy/EnAwakeCopyProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",2,"essentialData",2)
function enterAwakeCopy(a)
if g.mainData.awakeCopyData:checkIsOpen(true)then
g.moduleManager.open(g.sceneNameConst.awakeCopyScene,nil,true)
end
end end)
_R("game/modules/awakeCopy/fight/AwakeCopyFightProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil _round=1
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",3)
function _moduleRequestArgs(a)return{a._copy_id}end
function essentialData(a)return{g.mainData.awakeCopyData,g.mainData.awakeCopyFightData}end
function parseData(a,b)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
end
end
function getMyTeamData(a)return g.mainData.awakeCopyFightData:getMyTeamData()end
_B(_M,"setCopyId",553)
function getMaxFightNum(a)
local b=g.mainData.awakeCopyFightData:getAttackInfoByCity(a._copy_id,a._round)
if b then
return#b
end
end
function getFightEndData(a)
return g.mainData.awakeCopyFightData:getFightEndDataByCity(a._copy_id,a._round)
end
function getUserInfoByUid(a,b,c)
return g.mainData.awakeCopyFightData:getUserInfoByUid(a._copy_id,a._round,b,c)
end
function getUserInfoByIndex(a,b,c)
return g.mainData.awakeCopyFightData:getUserInfoByIndex(a._copy_id,a._round,b,c)
end
function getTeamNumber(a,b)
return g.mainData.awakeCopyFightData:getTeamNumber(a._copy_id,a._round,b)
end
function getTeamKey(a,b)
return g.mainData.awakeCopyFightData:getKeyDataByCityAndRound(a._copy_id,a._round,b)or{}
end
function getStreakNumberByUid(a,b)
local c=g.mainData.awakeCopyFightData:getStreakDataByUid(a._copy_id,a._round,b)
if c then
return c["streak"]
end
end
function getAttackInfoByFightNum(a,b)
if not b then
return
end
return g.mainData.awakeCopyFightData:getAttackInfoByFightNum(a._copy_id,a._round,b)
end
_B(_M,"getLeftAttackTimes",889,"getRewardAddPercent",3215,"sendLeave",3229) end)
_R("game/modules/awakeCopy/fight/AwakeCopyFightScene",function(...) module(...,_SM"legionBattle.fight.report.LegionBattleReportScene",_PS)
AwakeCopyFightProxy=_RM"awakeCopy.fight.AwakeCopyFightProxy"
AwakeCopyMonsterHeadCell=_RM"awakeCopy.fight.AwakeCopyMonsterHeadCell"
_copy_id=nil
_B(_M,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
a:clearAllState()
a._copy_id=b["copy_id"]
a._need_leave=b["need_leave"]
a._is_awake_copy=true
a._proxy=AwakeCopyFightProxy:ins()
a._proxy:setCopyId(a._copy_id)
a:dataReady()
end
function initLayout(a)
super.initLayout(a)
a._img_big_rank:setVisible(false)
a._img_small_rank:setVisible(false)
a._lb_my_vip:setVisible(false)
a._lb_enemy_vip:setVisible(false)
a._panel:getUIByName("Image_v1"):setVisible(false)
a._panel:getUIByName("Image_v2"):setVisible(false)
a._panel:getUIByName("Image_juntuandi1"):setVisible(false)
a._panel:getUIByName("Image_juntuandi2"):setVisible(false)
a._panel:getUIByName("Button_back"):setVisible(false)
a._panel:getUIByName("Button_danmu"):setVisible(false)
a._panel:getUIByName("ListView_my"):setPosition(ccp(6,40))
a._panel:getUIByName("ListView_enemy"):setPosition(ccp(807,40))
a._panel:getUIByName("Image_head1"):setVisible(false)
a._panel:getUIByName("Image_head2"):setVisible(false)
a._panel:getUIByName("Image_group_head1"):setVisible(true)
a._panel:getUIByName("Image_group_head2"):setVisible(true)
if a._list_adapter_enemy then
a._list_adapter_enemy:dispose()
end
a._list_adapter_enemy=nil
local b=a._panel:getUIByName("ListView_enemy")
a._list_adapter_enemy=ListViewWithBaseCellAdapter:new()
a._list_adapter_enemy:regUI(b,AwakeCopyMonsterHeadCell,80,5,1,100)
a._my_head_icon=nil
a._enemy_head_icon=nil
end
function initData(a)
super.initData(a)
local b=g.databaseManager.awakeCopyReader:getRowById(a._copy_id)
a._max_enter_number=math.max(b["team_num"],3)
a._base_kill_limit=3
end
_B(_M,"updateBaseLayer",2,"updateStreakLayer",2)
function updateHeadLayer(a)
if a._my_head_icon then
a._my_head_icon:removeFromParentAndCleanup(true)
end
a._my_head_icon=nil
if a._my_user_info then
a._my_head_icon=g.userHeadManager:getUserHead("",nil,80,80,a._my_user_info["utid"],nil,
a._my_user_info["quality"],a._my_user_info["dress_id"])
local b=a._panel:getUIByName("Panel_head1")
a._my_head_icon:setAnchorPoint(ccp(0,0))
b:addNode(a._my_head_icon)
end
if a._enemy_head_icon then
a._enemy_head_icon:removeFromParentAndCleanup(true)
end
a._enemy_head_icon=nil
local c=a._enemy_user_info.utid
a._enemy_head_icon=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,c,1,g.priceTypeConst.TYPE_4,false,
g.priceTypeConst.TIPS_TYPE_NONE)
local d=a._panel:getUIByName("Panel_head2")
d:addChild(a._enemy_head_icon)
end
function showFightEndPanel(a)
local b=a._proxy:getFightEndData()
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
AudioEngine.pauseMusic()
local c=function(a,b)
if g.mainData.legionData:getGuildID()then
sendNotification(g.noteConst.NOTE_AWAKECOPY_DONE_FIGHT)
if not b then
g.moduleManager.backScene()
end
else
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
g.moduleManager.openScene(g.sceneNameConst.mainScene)
end
end
local d=b["reward"]
local e=b["is_first_pass"]
local f=b["is_win"]
if not f then
local h=CopyAccountDto:new()
h.type=CopyAccountDto.TYPE_AWAKE_COPY
h.backCb=function()c(true)end
h.failLinkedCb=function()c(true,true)end
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=h})
return
end
local i=function()
CopyAccountDto=require("game.struct.copy.CopyAccountDto")
local e=CopyAccountDto:new()
e.type=CopyAccountDto.TYPE_AWAKE_COPY
local f=a._proxy:getRewardAddPercent()
local h={}
local i=g.databaseManager.awakeCopyConfigReader:getAttackTimes()
local j=a._proxy:getLeftAttackTimes()
h["attackNumTips"]=string.format(lang("translate_946"),j,i)
local k=b["cost_attack_num"]
local l=""
if k>1 then
l=string.format(lang("translate_1436"),k)
end
if f>0 and#b["resources"]>0 then
local m=f/10000
local n=b["resources"][1][3]
local o=n-math.floor(n/(m+1))
h["rewardTips"]=string.format(lang("translate_1437"),o,m*100,l)
h["itemTips"]=""
local p={}
for q,r in pairs(b["resources"])do
local s={}
for t,u in pairs(r)do
if t==3 then
s[t]=u-o
else
s[t]=u
end
end
p[q]=s
end
e.resource=p
else
h["rewardTips"]=l
h["itemTips"]=""
e.resource=b["resources"]
end
if d and#d<=0 and j<=0 then
h["assistTips"]=lang("translate_948")
h["rewardTips"]=nil
h["itemTips"]=nil
end
e.awakeCopyInfo=h
e.drop=b["items"]
e.backCb=function()c()end
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=e})
end
if e then
local j=b["first_reward"]
local k={}
k["data"]=j[1]
k["cb"]=i
g.moduleManager.open(g.panelNameConst.dotaEliteFirstRewardPanel,k)
else
i()
end
end end)
_R("game/modules/awakeCopy/fight/AwakeCopyMonsterHeadCell",function(...) module(...,_SM"legionBattle.fight.LegionBattleUserHeadCell",_PS)
_B(_M,"initLayout",7146)
function setUserHead(a)
local b=a._data.utid
local c=a._data["quality"]
local d=a._data["dress_id"]
local e=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,b,1,g.priceTypeConst.TYPE_3,false,
g.priceTypeConst.TIPS_TYPE_NONE)
a:addUserHead(e)
end
function addUserHead(a,b)
if b and a._img_icon_bg then
a:removeUserHead()
a._img_icon=b
a._img_icon:ignoreAnchorPointForPosition(false)
a._img_icon:setAnchorPoint(ccp(0.5,0.5))
a._img_icon_bg:addChild(a._img_icon)
end
end
_B(_M,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/awakeCopy/invite/AwakeCopyInviteCell",function(...) module(...,_SU"BaseListViewCell",_PS)
AwakeCopyInviteProxy=_RM"awakeCopy.invite.AwakeCopyInviteProxy"
_data=nil
function dispose(a)
a._data=nil
a._proxy=nil
a._index=nil
a:removeUserHead()
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=AwakeCopyInviteProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_inviteFriend_list_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_group_name")
a._lb_fight=a._panel:getUIByName("Label_group_fighting")
a._lb_legion=a._panel:getUIByName("Label_army_group")
a._lb_level=a._panel:getUIByName("Label_lv")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_fight)
g.util.addLabelStroke(a._lb_legion)
g.util.addLabelStroke(a._lb_level)
g.util.addLabelStroke(a._panel:getUIByName("Label_army_group_des"))
g.util.addLabelStroke(a._panel:getUIByName("Label_group_fighting_des"))
a._btn_invite=a._panel:getUIByName("Button_accept")
a._btn_invite:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._img_icon_bg=a._panel:getUIByName("Image_head")
end
_B(_M,"setData",3637)
function updateLayout(a)
a:setUserHead()
a._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data["quality"])))
local b=a._data.uname.."  VIP"..a._data.vip
a._lb_name:setText(b)
a._lb_legion:setText(a._data.guild_name)
a._lb_level:setText(a._data.level)
a._lb_fight:setText(a._data.fight_force)
local c=lang("ui_1533")
local d=a._data["is_invited"]
if d then
c=lang("translate_950")
g.util:shader(a._btn_invite,1,true)
else
g.util:shader(a._btn_invite,0,true)
end
a._btn_invite:setTouchEnabled(not d)
a._btn_invite:setTitleText(c)
end
_B(_M,"setUserHead",7445,"addUserHead",5331,"removeUserHead",4981)
function inviteHandler(a)a._proxy:sendInvite(a._data.uid,a._index)end
function createTabEvent(a)
local b={}
b["Button_accept"]=function()a:inviteHandler()end
return b
end
_B(_M,"createTabSound",1914) end)
_R("game/modules/awakeCopy/invite/AwakeCopyInviteListPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeCopyInviteProxy=_RM"awakeCopy.invite.AwakeCopyInviteProxy"
AwakeCopyInviteCell=_RM"awakeCopy.invite.AwakeCopyInviteCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_index=nil
_B(_M,"dispose",3587)
function removeNoter(a)removeNotification(g.noteConst.NOTE_AWAKECOPY_INVITE_SUCCESS,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_AWAKECOPY_INVITE_SUCCESS,a.receiveInviteSuccess,a)
end
function ctor(a,b,c)
super.ctor(a)
a._copy_id=c
a._proxy=AwakeCopyInviteProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:initLayout()
a:updateList()
a:addNoter()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_invite_list")
a:addWidget(a._panel)
local b=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,AwakeCopyInviteCell,135,10)
end
function updateList(a)local b=a._proxy:getInviteList()a._list_adapter:resetData(b)end
function receiveInviteSuccess(a,b)
local c=b["data"]
local d=c["index"]
local e=c["remove"]
if a._list_adapter then
local f=a._proxy:getInviteList()
local g=f[d]
if e then
a._list_adapter:removeDataAt(d)
else
a._list_adapter:changeDataAtIndex(d,g)
end
end
end
_B(_M,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.awakeCopyInviteListPanel end end)
_R("game/modules/awakeCopy/invite/AwakeCopyInviteProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil _friend_list=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_AWAKECOPY_INVITE_FRIEND end
_B(_M,"methodArgs",37)
function essentialData(a)return{g.mainData.awakeCopyData}end
function parseData(a,b)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
else
a._friend_list=b
table.sort(a._friend_list,a.sortFunc)
end
end
function sortFunc(a,b)
local c=function(a)
if g.mainData.friendData:checkFriendByUid(a)then
return 1
end
return 0
end
local d=function(a)
if g.mainData.legionData:getGuildID()==a then
return 1
end
return 0
end
local e=d(a["guild_id"])
local f=c(a["uid"])
local h=d(b["guild_id"])
local i=c(b["uid"])
if e==h then
if f==i then
return a["fight_force"]>b["fight_force"]
else
return f>i
end
else
return e>h
end
end
function getInviteList(a)return a._friend_list end
function sendInvite(a,b,c)
g.network:sendMsg(g.netConst.CS_AWAKECOPY_INVITE,function(b,d)
if b=="ok"then
g.alertSuspend:showAlert(lang("translate_951"))
table.remove(a._friend_list,c)
local e={}
e["index"]=c
e["remove"]=true
sendNotification(g.noteConst.NOTE_AWAKECOPY_INVITE_SUCCESS,e)
elseif b=="not_in_team"then
end
end,{b})
end end)
_R("game/modules/awakeCopy/myinvite/AwakeCopyMyInviteCell",function(...) module(...,_SU"BaseListViewCell",_PS)
AwakeCopyMyInviteProxy=_RM"awakeCopy.myinvite.AwakeCopyMyInviteProxy"
_data=nil
function dispose(a)
a._data=nil
a._proxy=nil
a:removeUserHead()
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=AwakeCopyMyInviteProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_invite_list_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_group_name")
a._lb_team_power=a._panel:getUIByName("Label_group_fighting")
a._lb_legion=a._panel:getUIByName("Label_army_group")
a._lb_copy_name=a._panel:getUIByName("Label_strongh_name_des")
a._lb_team_num=a._panel:getUIByName("Label_group_num")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_team_power)
g.util.addLabelStroke(a._lb_legion)
g.util.addLabelStroke(a._lb_copy_name)
g.util.addLabelStroke(a._lb_team_num)
g.util.addLabelStroke(a._panel:getUIByName("Label_group_des"))
g.util.addLabelStroke(a._panel:getUIByName("Label_army_group_des"))
g.util.addLabelStroke(a._panel:getUIByName("Label_group_fighting_des"))
a._panel:getUIByName("Button_accept"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._img_icon_bg=a._panel:getUIByName("Image_head")
end
_B(_M,"setData",3637)
function updateLayout(a)
a:setUserHead()
a._lb_name:setText(a._data["inviter"])
a._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data["quality"])))
a._lb_legion:setText(a._data["guild_name"])
a._lb_team_power:setText(a._data["fight_force"])
a._lb_team_num:setText(a._data["member_num"].."/3")
local b=a._data["copy_id"]
local c=g.databaseManager.awakeCopyReader:getRowById(b)
a._lb_copy_name:setText(c["strong_name"])
end
_B(_M,"setUserHead",7445,"addUserHead",5331,"removeUserHead",4981)
function acceptHandler(a)
local b=a._data["team_id"]
local c=a._data["copy_id"]
a._proxy:sendAcceptInvite(b,c,a._index)
end
function createTabEvent(a)
local b={}
b["Button_accept"]=function()a:acceptHandler()end
return b
end
_B(_M,"createTabSound",1914) end)
_R("game/modules/awakeCopy/myinvite/AwakeCopyMyInvitePanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeCopyMyInviteProxy=_RM"awakeCopy.myinvite.AwakeCopyMyInviteProxy"
AwakeCopyMyInviteCell=_RM"awakeCopy.myinvite.AwakeCopyMyInviteCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"dispose",3587)
function removeNoter(a)removeNotification(g.noteConst.NOTE_AWAKECOPY_INVITE_CHANGE,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_AWAKECOPY_INVITE_CHANGE,a.updateInvited,a)
end
function ctor(a,b,c)
super.ctor(a)
a._copy_id=c
a._proxy=AwakeCopyMyInviteProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a._list_adapter=nil
a:initLayout()
a:updateList()
a:addNoter()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_invite_list")
a:addWidget(a._panel)
local b=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,AwakeCopyMyInviteCell,135)
end
function updateList(a)
if a._list_adapter then
local b=a._proxy:getMyInviteList()or{}
a._list_adapter:resetData(b)
end
end
function updateInvited(a,b)
local c=b["data"]
local d=c["need_reset"]
if d then
a:updateList()
else
local e=c["index"]
if e and a._list_adapter then
local f=c["is_add"]
local g=c["is_remove"]
if f then
local h=a._proxy:getMyInviteList()
local i=h[e]
a._list_adapter:addDataAt(i,e)
elseif g then
a._list_adapter:removeDataAt(e)
end
end
end
end
function close(a)g.mainData.awakeCopyTeamData:setShowMainBtn(false)super.close(a)end
_B(_M,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.awakeCopyMyInvitePanel end end)
_R("game/modules/awakeCopy/myinvite/AwakeCopyMyInviteProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",2,"methodArgs",37,"essentialData",1489,"parseData",2175)
function getMyInviteList(a)return g.mainData.awakeCopyTeamData:getMyInviteData()end
function sendEnterTeam(a,b,c)
g.network:sendMsg(g.netConst.CS_AWAKECOPY_ENTER,function(d,e)
if d=="not_In_Guild"then
a:sendLeaveTeam(b)
g.mainData.legionData:quitLegion()
else
g.mainData.awakeCopyTeamData:initTeamDataById(d)
if c then
c()
end
end
end,{b})
end
function sendAcceptInvite(a,b,c,d)
local e=function()
local e=g.mainData.awakeCopyTeamData:getTeamDataByTeamId(b)
if e then
local f=e["members"]
local h=0
for i,j in pairs(f)do
h=h+1
end
if h>=3 then
g.alertSuspend:showAlert(lang("translate_959"))
a:sendLeaveTeam()
return
end
else
g.alertSuspend:showAlert(lang("translate_960"))
g.mainData.awakeCopyTeamData:removeInviteDataByIndex(d)
a:sendLeaveTeam()
return
end
local k=g.mainData.awakeCopyData:checkCurCopyCanAttack(c,true)
if not k then
a:sendLeaveTeam()
return
end
g.network:sendMsg(g.netConst.CS_AWAKECOPY_JOIN_TEAM,function(b,e)
if b=="not_In_Guild"then
a:sendLeaveTeam()
g.mainData.legionData:quitLegion()
elseif b=="ok"then
g.mainData.awakeCopyTeamData:removeInviteDataByIndex(d)
local f={}
f["copy_id"]=c
f["need_leave"]=true
g.moduleManager.open(g.panelNameConst.awakeCopyMyTeamPanel,f)
else
a:sendLeaveTeam()
g.mainData.awakeCopyTeamData:removeInviteDataByIndex(d)
end
end,{b})
end
a:sendEnterTeam(c,e)
end
_B(_M,"sendLeaveTeam",3229) end)
_R("game/modules/awakeCopy/team/AwakeCopyCheckItem",function(...) module(...,_SU"BaseUI",_PS)
AwakeCopyTeamProxy=_RM"awakeCopy.team.AwakeCopyTeamProxy"
_data=nil
function dispose(a)
a._index=nil
a._data=nil
a._proxy=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=AwakeCopyTeamProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_team_pop_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:getUIByName("Button_captain_view"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_add_friend"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_captain_kick"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_view"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_kick"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel_capatin=a._panel:getUIByName("Panel_captain")
a._panel_player=a._panel:getUIByName("Panel_player")
end
function setInfo(a,b,c)
a._data=b
a._index=c
a:updateLayout()
end
function updateLayout(a)
local b=a._proxy:getIsCaptain(g.mainData.userdata.uid)
a._panel_capatin:setVisible(b)
a._panel_player:setVisible(not b)
end
function getIndex(a)return a._index end
function checkHandler(a)
local b=a._data.uid
if b and b~=g.mainData.userdata.uid then
require("game.modules.formation.FormationProxy"):ins():sendGetOtherPositionInfo(b)
end
end
function addFriendHandler(a)
local b=a._data.uid
local c=require("game.modules.friend.EnFriendProxy"):ins()
c:requestFriend(b)
end
function removeHandler(a)a._proxy:sendKickTeam(a._data.uid,a._index)end
function createTabEvent(a)
local b={}
b["Button_view"]=function()a:checkHandler()end
b["Button_kick"]=function()a:addFriendHandler()end
b["Button_captain_view"]=function()a:checkHandler()end
b["Button_add_friend"]=function()a:addFriendHandler()end
b["Button_captain_kick"]=function()a:removeHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_view"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_kick"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_captain_view"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add_friend"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_captain_kick"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239) end)
_R("game/modules/awakeCopy/team/AwakeCopyMyTeamItem",function(...) module(...,_SU"BaseUI",_PS)
AwakeCopyTeamProxy=_RM"awakeCopy.team.AwakeCopyTeamProxy"
_data=nil
function dispose(a)
a._data=nil
a._proxy=nil
a:removeNoter()
a:removeLihui()
super.dispose(a)
end
_B(_M,"removeNoter",2,"addNoter",2,"ctor",3047)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_team_cell")
a._panel:setTouchEnabled(false)
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_power=a._panel:getUIByName("Label_fighting")
a._lb_legion=a._panel:getUIByName("Label_armyGroup")
a._img_mark=a._panel:getUIByName("Image_mark")
a._lb_number=a._panel:getUIByName("Label_shunxu2")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_legion)
g.util.addLabelStroke(a._lb_number)
g.util.addLabelStroke(a._lb_power)
g.util.addLabelStroke(a._panel:getUIByName("Label_armyGroup_des"))
g.util.addLabelStroke(a._panel:getUIByName("Label_fighting_des"))
a._panel_no=a._panel:getUIByName("Panel_nobody")
a._panel_have=a._panel:getUIByName("Panel_exist")
a._panel_have:setVisible(false)
a._img_number=a._panel:getUIByName("Image_shunxu")
a._img_lorder=a._panel:getUIByName("Image_lorder")
end
_B(_M,"setInfo",1232,"getInfo",48)
function updateLayout(a)
a:removeLihui()
if not a._data then
a._panel_have:setVisible(false)
a._panel_no:setVisible(true)
return
end
a._panel_have:setVisible(true)
a._panel_no:setVisible(false)
a._lb_name:setText(a._data["uname"])
a._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data["quality"])))
a._lb_legion:setText(a._data["guild_name"])
a._lb_power:setText(a._data["fight_force"])
local b=a._data["dress_id"]
local c=a._data["utid"]
local d=g.databaseManager.heroReader:getInfoById(c)
local e=nil
local f=d["sex"]
if b then
local h=g.databaseManager.fashionReader:getRowById(b)
e=h["lihui_id"][f]
else
e=d["lh_id"]
end
if e then
local i=a._panel:getUIByName("Panel_order")
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(e)
a._lihui_sprite:setTouchEnabled(false)
a._lihui_sprite:setScale(0.6)
i:addChild(a._lihui_sprite)
end
local j=string.format("%s%s",g.resPathConst.PublicSourceIcon,"public_icon_ready.png")
if a._proxy:getIsCaptain(a._data.uid)then
j=string.format("%s%s",g.resPathConst.PublicSourceIcon,"public_icon_captain.png")
end
a._img_mark:loadTexture(j)
a._img_mark:setVisible(a._data["is_ready"])
end
function setIndex(a,b)a._index=b a._lb_number:setText(a._index)end
function onlyShowHero(a,b)a._panel_have:setVisible(b)a._img_lorder:setVisible(not b)end
function showAllPanel(a)a._panel_have:setVisible(true)a._img_lorder:setVisible(true)end
_B(_M,"removeLihui",3191)
function inviteHandler(a)
g.moduleManager.open(g.panelNameConst.awakeCopyInviteListPanel,a._index)
end
function createTabEvent(a)
local b={}
b["Panel_nobody"]=function()a:inviteHandler()end
return b
end
function createTabSound(a)
local b={}
b["Panel_nobody"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239) end)
_R("game/modules/awakeCopy/team/AwakeCopyMyTeamPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeCopyTeamProxy=_RM"awakeCopy.team.AwakeCopyTeamProxy"
AwakeCopyMyTeamItem=_RM"awakeCopy.team.AwakeCopyMyTeamItem"
AwakeCopyCheckItem=_RM"awakeCopy.team.AwakeCopyCheckItem"
AwakeCopyProxy=_RM"awakeCopy.AwakeCopyProxy"
ChatConst=_RC"ChatConst"
_copy_id=nil
_my_team_id=nil
_my_team_data=nil
_temp_team_item=nil
_move_index=nil
_need_leave=nil
_is_auto_fight=nil
_team_number=nil
_back_from_fight=nil
function dispose(a)
a:removeNotiFi()
a:removeBindable()
a._copy_proxy=nil
a._proxy=nil
a._copy_id=nil
a._my_team_id=nil
a._my_team_data=nil
if a._check_item then
a._check_item:dispose()
end
a._check_item=nil
a._need_leave=nil
a._is_auto_fight=nil
a._ready_number=nil
a._back_from_fight=nil
a:removeTeamItem()
a:removeCdTimer()
super.dispose(a)
end
function removeTeamItem(a)
local b=function(a)
if a and not tolua.isnull(a)then
a:dispose()
a:removeFromParentAndCleanup(true)
end
end
if a._item_table then
b(a._item_table[1])
b(a._item_table[2])
b(a._item_table[3])
end
a._temp_team_item=b(a._temp_team_item)
a._item_table=nil
end
function addBindable(a)
g.mainData.awakeCopyData:bindSetter("_attack_times_change",a.updateTimes,a)
end
function removeBindable(a)g.mainData.awakeCopyData:unbindSetter("_attack_times_change",a)end
function removeNotiFi(a)
removeNotification(g.noteConst.NOTE_AWAKECOPY_TEAM_CHANGE,a)
removeNotification(g.noteConst.CHAT_MSG_CHANGE,a)
removeNotification(g.noteConst.NOTE_AWAKECOPY_START_FIGHT,a)
removeNotification(g.noteConst.NOTE_AWAKECOPY_FIGHT_ERROR,a)
removeNotification(g.noteConst.NOTE_AWAKECOPY_DONE_FIGHT,a)
removeNotification(g.noteConst.NOTE_AWAKECOPY_MULTI_ERROR,a)
end
function addNotiFi(a)
regNotification(g.noteConst.NOTE_AWAKECOPY_TEAM_CHANGE,a.receiveUpdateTeam,a)
regNotification(g.noteConst.CHAT_MSG_CHANGE,a.updateChatRed,a)
regNotification(g.noteConst.NOTE_AWAKECOPY_START_FIGHT,a.enterFight,a)
regNotification(g.noteConst.NOTE_AWAKECOPY_FIGHT_ERROR,a.receiveFightError,a)
regNotification(g.noteConst.NOTE_AWAKECOPY_DONE_FIGHT,a.receiveFightDone,a)
regNotification(g.noteConst.NOTE_AWAKECOPY_MULTI_ERROR,a.receiveMultiError,a)
end
function ctor(a,b,c)
super.ctor(a)
a._copy_id=c["copy_id"]
a._need_leave=c["need_leave"]
a._copy_proxy=AwakeCopyProxy:ins()
a._proxy=AwakeCopyTeamProxy:ins()
g.mainData.awakeCopyFightData:setCopyId(a._copy_id)
a:dataReady()
end
function dataReady(a)
a._check_item=nil
a._is_first=true
a:initLayout()
a:updateTeam()
a:updateTimes()
a:addNotiFi()
a:addBindable()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_team")
a:addWidget(a._panel)
a._lb_name=a._panel:getUIByName("Label_strongh_name")
a._lb_des=a._panel:getUIByName("Label_des")
a._lb_tips=a._panel:getUIByName("Label_tips")
g.util.addLabelStroke(a._lb_name,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a._lb_des)
a._btn_fight=a._panel:getUIByName("Button_goto_war")
a._btn_fight:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._btn_invite=a._panel:getUIByName("Button_invite")
a._btn_invite:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._btn_exit=a._panel:getUIByName("Button_exit")
a._btn_exit:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
local b=g.databaseManager.awakeCopyConfigReader:getCopyConfig()
a._lb_des:setText(b["strongh_des"])
local c=g.databaseManager.awakeCopyReader:getRowById(a._copy_id)
a._lb_name:setText(c["strong_name"])
a._img_chat_red=a._panel:getUIByName("Image_red")
a._img_chat_red:setVisible(false)
a._panel_capatin=a._panel:getUIByName("Panel_captain")
a._panel_palyer=a._panel:getUIByName("Panel_player")
a._panel_capatin:setVisible(false)
a._panel_palyer:setVisible(false)
a._panel_one=a._panel:getUIByName("Panel_one")
a._panel_two=a._panel:getUIByName("Panel_two")
a._panel_three=a._panel:getUIByName("Panel_three")
a._panel_one:addTouchEventListener(function(b,c)a:heroHandler(b,c,1)end)
a._panel_two:addTouchEventListener(function(b,c)a:heroHandler(b,c,2)end)
a._panel_three:addTouchEventListener(function(b,c)a:heroHandler(b,c,3)end)
a._panel_time=a._panel:getUIByName("Panel_count_down")
a._panel_time:setVisible(false)
a._lb_time=a._panel:getUIByName("Label_count_down")
a._lb_add_percent=a._panel:getUIByName("Label_value")
a._lb_add_percent:setText("0%")
g.util.addLabelStroke(a._lb_add_percent)
a._ready_number=0
local d=function(a)
local b=ccp(a:getPosition())
local c=a:getSize()
return CCRect(b.x,b.y,c.width,c.height)
end
a._rect_table={d(a._panel_one),d(a._panel_two),d(a._panel_three)}
a._check_box=a._panel:getUIByName("CheckBox_35")
local function e(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
if c==CHECKBOX_STATE_EVENT_SELECTED then
a._is_auto_fight=true
if a._ready_number==3 then
a._panel_hero_forbid:setVisible(true)
a._panel_hero_forbid:setTouchEnabled(true)
a._panel_time:setVisible(true)
a:initCdTimer()
end
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
a._is_auto_fight=false
a._panel_hero_forbid:setVisible(false)
a._panel_time:setVisible(false)
a:removeCdTimer()
end
end
a._check_box:setSelectedState(false)
a._check_box:addEventListenerCheckBox(e)
local function f(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
if c==CHECKBOX_STATE_EVENT_SELECTED then
a._proxy:sendOpenRoom(true)
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
a._proxy:sendOpenRoom(false)
end
end
a._check_open=a._panel:getUIByName("CheckBox_friend")
a._check_open:addEventListenerCheckBox(f)
a._check_open:setSelectedState(false)
local function h(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
if c==CHECKBOX_STATE_EVENT_SELECTED then
a._proxy:sendSetMultiAttack(true)
a._check_multi:setSelectedState(false)
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
a._proxy:sendSetMultiAttack(false)
end
end
a._check_multi=a._panel:getUIByName("CheckBox_36")
a._check_multi:addEventListenerCheckBox(h)
a._check_multi:setSelectedState(false)
local i=function(a)
local b=ccp(a:getPosition())
b.x=b.x+80
return b
end
a._pos_table={i(a._panel_one),i(a._panel_two),i(a._panel_three)}
a._panel_close_pos=a._panel:getUIByName("Panel_touch")
a._panel_close_pos:setVisible(false)
a._panel_forbid=a._panel:getUIByName("Panel_forbid")
a._panel_forbid:setVisible(false)
a._panel_hero_forbid=a._panel:getUIByName("Panel_forbid1")
a._panel_hero_forbid:setVisible(false)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_attack_times=a._panel:getUIByName("Label_attackNum")
a._lb_assit_times=a._panel:getUIByName("Label_assistNum")
a:removeTeamItem()
a._item_table={}
end
function updateTimes(a)
local b=g.databaseManager.awakeCopyConfigReader:getAttackTimes()
local c=a._copy_proxy:getLeftAttackTimes()
a._lb_attack_times:setText(c.."/"..b)
local d=a._copy_proxy:getLeftAssitTimes()
a._lb_assit_times:setText(d)
end
function updateTeam(a)
a._ready_number=0
a._my_team_id=a._proxy:getMyTeamId()
a._my_team_data=a._proxy:getMyTeamData()
local b={}
if a._my_team_data and a._my_team_data["members"]then
b=a._my_team_data["members"]
end
local c=0
local d=0
local e={"Panel_one","Panel_two","Panel_three"}
for f,h in ipairs(e)do
local i=a._item_table[f]
if not i then
i=AwakeCopyMyTeamItem:new()
i:setIndex(f)
local j=a._panel:getUIByName(h)
j:addChild(i)
a._item_table[f]=i
end
if not a._is_first then
local k=i:getInfo()
if b[f]then
if not k then
AudioEngine.playEffectByID(1000026)
elseif k["uid"]~=b[f]["uid"]then
AudioEngine.playEffectByID(1000026)
end
else
if k then
AudioEngine.playEffectByID(503)
end
end
end
if b[f]then
c=c+1
if b[f]["is_ready"]then
d=d+1
end
end
i:setInfo(b[f])
end
a._ready_number=d
if c>0 then
a._is_first=false
end
local l=a._proxy:getIsCaptain(g.mainData.userdata.uid)
a._panel_capatin:setVisible(l)
a._panel_palyer:setVisible(not l)
if a._check_item then
local m=a._check_item:getIndex()
if not b[m]then
a:closePopHandler()
else
a._check_item:setInfo(b[m])
end
end
if d==3 then
if a._is_auto_fight then
a._panel_hero_forbid:setVisible(true)
a._panel_hero_forbid:setTouchEnabled(true)
a:initCdTimer()
a._panel_time:setVisible(true)
end
else
a._panel_hero_forbid:setVisible(false)
a._panel_time:setVisible(false)
a:removeCdTimer()
end
local n=a._proxy:getRewardAddPercent()
a._lb_add_percent:setText(string.format("%s%%",n/100))
if a._temp_team_item and a._move_index then
local o=true
if b[a._move_index]then
local p=a._temp_team_item:getInfo()
if p["uid"]==b[a._move_index]["uid"]then
o=false
a._item_table[a._move_index]:onlyShowHero(false)
end
end
if o then
a:removeTempTeamItem()
end
end
if a._my_team_data then
local q=a._my_team_data["is_closed"]
a._check_open:setSelectedState(not q)
local r=a._my_team_data["is_multi"]
a._check_multi:setSelectedState(r)
else
a._check_multi:setSelectedState(false)
end
end
function initCdTimer(a)
a:removeCdTimer()
local b=function()
a._panel_time:setVisible(false)
a:removeCdTimer()
a:fightHandler()
end
if a._is_auto_fight then
a._left_cd_time=3
else
if not a._left_cd_time then
local c=g.databaseManager.awakeCopyConfigReader:getCopyConfig()
a._left_cd_time=c["auto_enter_combat"]
end
end
if a._left_cd_time>0 then
if a._left_cd_time and a._left_cd_time>0 then
local d=function()
a._left_cd_time=a._left_cd_time-1
local b=g.timeUtil:getTimeMinuteString(a._left_cd_time,true)
a._lb_time:setText(b)
end
a._cd_timer=g.timerManager:addTimer(1,d,b,a._left_cd_time)
local e=g.timeUtil:getTimeMinuteString(a._left_cd_time,true)
a._lb_time:setText(e)
end
end
end
function removeCdTimer(a)
if a._cd_timer then
g.timerManager:removeTimer(a._cd_timer)
end
a._cd_timer=nil
a._left_cd_time=nil
end
function updateCheckItem(a,b,c)
if not a._check_item then
a._check_item=AwakeCopyCheckItem:new()
a._panel:addChild(a._check_item,4)
end
a._check_item:setInfo(b,c)
a._check_item:setVisible(true)
a._panel_close_pos:setVisible(true)
local d=a._pos_table[c]
a._check_item:setPosition(d)
end
function initTempTeamItem(a,b)
a:removeTempTeamItem()
a._temp_team_item=AwakeCopyMyTeamItem:new()
a._temp_team_item:setInfo(b)
a._temp_team_item:onlyShowHero(true)
a._panel:addChild(a._temp_team_item)
end
function removeTempTeamItem(a)
if a._temp_team_item then
a._temp_team_item:dispose()
a._temp_team_item:removeFromParentAndCleanup(true)
end
a._temp_team_item=nil
a._move_index=nil
end
_B(_M,"updateChatRed",3257)
function receiveUpdateTeam(a,b)
local c=b.data
local d=c["team_id"]
local e=c["is_kick"]
local f=c["room_state"]
local h=c["multi_state"]
if not a._my_team_id then
a._my_team_id=a._proxy:getMyTeamId()
end
if a._my_team_id==d then
if e then
local i=a._proxy:getMyTeamId()
if not i then
if a._need_leave then
a._proxy:sendLeave(a._copy_id)
end
a:close()
g.moduleManager.close(g.panelNameConst.spendGoldPanel)
g.moduleManager.close(g.panelNameConst.awakeCopyBuyAttackNumPanel)
g.moduleManager.close(g.panelNameConst.awakeCopyRewardAddTipPanel)
else
a:updateTeam()
end
else
if f then
a._my_team_data=a._proxy:getMyTeamData()
a._check_open:setSelectedState(not a._my_team_data["is_closed"])
elseif h then
a._my_team_data=a._proxy:getMyTeamData()
a._check_multi:setSelectedState(a._my_team_data["is_multi"])
else
a:updateTeam()
end
end
end
end
function receiveFightError(a)
a._my_team_id=a._proxy:getMyTeamId()
if a._my_team_id then
a._check_box:setSelectedState(false)
a._is_auto_fight=false
a._panel_forbid:setVisible(false)
a._panel_time:setVisible(false)
a._panel_hero_forbid:setVisible(false)
else
if a._need_leave then
a._proxy:sendLeave(a._copy_id)
end
a:close()
end
end
function receiveMultiError(a,b)
if b and b["data"]then
local c=b["data"]
local d={}
if a._my_team_data and a._my_team_data["members"]then
d=a._my_team_data["members"]
end
local e=""
for f,h in pairs(d)do
local i=h["uid"]
local j=c[tostring(i)]
if j then
local k=h["uname"]
if string.len(e)>0 then
e=e.."、 "
end
e=e..k
end
end
if string.len(e)>0 then
e=e..lang("translate_1443")
g.alertSuspend:showAlert(e)
end
end
a:receiveFightError()
end
function receiveFightDone(a)a._back_from_fight=true end
function enterFight(a)
local b=g.moduleManager.getCurrentSceneName()
if b==g.sceneNameConst.formationSceneOther then
g.moduleManager.backScene()
end
a._check_box:setSelectedState(false)
a._is_auto_fight=false
if g.config.currentOS=="ios"then
g.moduleManager.close(g.panelNameConst.chatPanel)
end
g.moduleManager.close(g.panelNameConst.awakeCopyBuyAttackNumPanel)
g.moduleManager.close(g.panelNameConst.awakeCopyRewardAddTipPanel)
local c={}
c["copy_id"]=a._copy_id
c["need_leave"]=a._need_leave
g.moduleManager.open(g.sceneNameConst.awakeCopyFightScene,c,true)
end
function chatHandler(a)
g.moduleManager.open(g.panelNameConst.chatPanel,{channel=ChatConst.CHAT_TAB_GUILD})
a._img_chat_red:setVisible(false)
end
function heroHandler(a,b,c,d)
if not a._my_team_data then
return
end
local e=a._proxy:getIsCaptain(g.mainData.userdata.uid)
local f=a._my_team_data["members"]
if not f or not f[d]then
return
end
a._move_index=d
if c==TOUCH_EVENT_BEGAN then
a._is_moved=false
if e then
AudioEngine.playEffectByID(60)
end
elseif c==TOUCH_EVENT_MOVED then
local h=tolua.cast(b:getTouchStartPos(),"CCPoint")
local i=tolua.cast(b:getTouchMovePos(),"CCPoint")
if not a._is_moved and h then
local j=ccpDistance(i,h)
if j>=2 then
a._is_moved=true
end
end
if e and a._is_moved then
if not a._temp_team_item then
a._item_table[d]:onlyShowHero(false)
a:initTempTeamItem(f[d])
end
i=b:getParent():convertToWorldSpace(i)
i=a._panel:convertToNodeSpace(i)
local k=b:getSize()
a._temp_team_item:setPosition(ccp(i.x-k.width*0.5,i.y-k.height*0.5))
end
elseif c==TOUCH_EVENT_ENDED or c==TOUCH_EVENT_CANCELED then
a._item_table[d]:showAllPanel()
a:removeTempTeamItem()
if a._is_moved then
local l=tolua.cast(b:getTouchEndPos(),"CCPoint")
local m=nil
for n,o in pairs(a._rect_table)do
if o:containsPoint(l)then
m=n
break
end
end
if m and f[d]then
a._proxy:sendAdjustTeam(d,m)
end
else
if c==TOUCH_EVENT_ENDED then
if f[d].uid~=g.mainData.userdata.uid then
a:updateCheckItem(f[d],d)
end
AudioEngine.playEffectByID(55)
end
end
a._is_moved=false
end
end
function fightHandler(a)
a:removeCdTimer()
local b=a._proxy:getIsCaptain(g.mainData.userdata.uid)
if b then
local c=function()
a._panel_forbid:setVisible(true)
a._panel_forbid:setTouchEnabled(true)
end
a._proxy:sendFight(a._copy_id,c)
end
end
function inviteHandler(a)a._proxy:sendAutoInvite()end
_B(_M,"exitHandler",144)
function closePopHandler(a)
if a._check_item then
a._check_item:setVisible(false)
end
a._panel_close_pos:setVisible(false)
end
function explainHandler(a)g.moduleManager.open(g.panelNameConst.awakeCopyRewardAddTipPanel)end
function chatHandler(a)
g.moduleManager.open(g.panelNameConst.chatPanel,{channel=ChatConst.CHAT_TAB_GUILD})
end
function buyHandler(a)
local b=function()
local b=a._proxy:getIsCaptain(g.mainData.userdata.uid)
local c=a._proxy:getIsReady(g.mainData.userdata.uid)
if not b and a._my_team_data and not c then
local d=a._copy_proxy:getLeftAttackTimes()
local e=a._copy_proxy:getLeftAssitTimes()
if d>0 or e>0 then
a._proxy:sendReadyFight()
end
end
end
local c=a._copy_proxy:getLeftBuyTimes()
if c>0 then
g.moduleManager.open(g.panelNameConst.awakeCopyBuyAttackNumPanel,{["sureCb"]=b})
else
local d=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
local e={
cancelCb=nil,
sureCb=d,
tip1=nil,
tip2=lang("world_team_31"),
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,e)
end
end
function closeHandler(a)
local b=function()
if(not a)or tolua.isnull(a)or(not a._proxy)then
return
end
a._proxy:sendQuitTeam(function()
if a._need_leave then
a._proxy:sendLeave(a._copy_id)
end
a:close()
end)
end
local c={
cancelCb=nil,
sureCb=b,
tip1=lang("translate_1030"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok"),
isBlackBg=false
}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,c)
end
function handlerBackFromFight(a)
a._is_auto_fight=false
a._check_box:setSelectedState(false)
a._panel_forbid:setVisible(false)
a._panel_hero_forbid:setVisible(false)
if a._copy_proxy:getCurCopyCanAttack(a._copy_id,false)then
if not a._proxy:getIsCaptain(g.mainData.userdata.uid)then
a._proxy:sendReadyFight()
end
else
local b=function()
end
local c=function()
a:buyHandler()
end
local d={
cancelCb=b,
sureCb=c,
tip1=lang("translate_1031"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok"),
isBlackBg=false
}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,d)
end
end
_B(_M,"formationHandler",1144)
function resumePanel(a)
a._my_team_id=a._proxy:getMyTeamId()
if a._my_team_id then
if a._back_from_fight then
a:handlerBackFromFight()
end
a._back_from_fight=false
a:updateTeam()
a:updateTimes()
else
a:closeHandler()
end
end
_B(_M,"backPanel",219)
function upToTopLayer(a)a:resumePanel()end
function createEventTable(a)
local b={}
b["Button_goto_war"]=function()a:fightHandler()end
b["Button_invite"]=function()a:inviteHandler()end
b["Button_exit"]=function()a:exitHandler()end
b["Button_return"]=function()a:closeHandler()end
b["Panel_touch"]=function()a:closePopHandler()end
b["Button_chat"]=function()a:chatHandler()end
b["Image_explain"]=function()a:explainHandler()end
b["Button_buy"]=function()a:buyHandler()end
b["Button_formation"]=function()a:formationHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_goto_war"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_invite"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Panel_touch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chat"]=g.soundConst.SOUND_CHAT
b["Image_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_formation"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.awakeCopyMyTeamPanel end end)
_R("game/modules/awakeCopy/team/AwakeCopyRewardAddTipPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"dispose",224,"ctor",1613,"dataReady",979)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_teamBonus")
a:addWidget(a._panel)
local b=g.databaseManager.awakeCopyConfigReader:getCopyConfig()
local c=b["friend_add"]
local d=b["clan_add"]
local e=b["clan_oneself"]
local f=a._panel:getUIByName("Label_add1")
f:setText(string.format("%s%%",d/100))
local h=a._panel:getUIByName("Label_des1")
h:setText(string.format(h:getStringValue(),(d/100 .."%")))
local i=a._panel:getUIByName("Label_add2")
i:setText(string.format("%s%%",c/100))
local j=a._panel:getUIByName("Label_des2")
j:setText(string.format(j:getStringValue(),(c/100 .."%")))
local k=a._panel:getUIByName("Label_add3")
k:setText(string.format("%s%%",e/100))
local l=a._panel:getUIByName("Label_des3")
l:setText(string.format(l:getStringValue(),(e/100 .."%")))
end
function getName(a)return g.panelNameConst.awakeCopyRewardAddTipPanel end end)
_R("game/modules/awakeCopy/team/AwakeCopyTeamCell",function(...) module(...,_SU"BaseListViewCell",_PS)
AwakeCopyTeamProxy=_RM"awakeCopy.team.AwakeCopyTeamProxy"
_data=nil
function dispose(a)
a._data=nil
a._proxy=nil
a:removeNoter()
a:removeUserHead()
super.dispose(a)
end
_B(_M,"removeUserHead",4981,"removeNoter",2,"addNoter",2,"ctor",3047)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_team_list_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_team")
a._lb_team_power=a._panel:getUIByName("Label_team_fighting")
a._lb_legion=a._panel:getUIByName("Label_army_name")
a._lb_number=a._panel:getUIByName("Label_team_num")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_team_power)
g.util.addLabelStroke(a._lb_legion)
g.util.addLabelStroke(a._lb_number)
g.util.addLabelStroke(a._panel:getUIByName("Label_fighting_des"))
g.util.addLabelStroke(a._panel:getUIByName("Label_army_des"))
g.util.addLabelStroke(a._panel:getUIByName("Label_teamDes"))
a._panel:getUIByName("Button_join"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._img_icon_bg=a._panel:getUIByName("Image_head")
end
_B(_M,"setData",3008)
function updateLayout(a)
local b={}
local c=a._data["members"]
for d,e in pairs(c)do
if e["uid"]==a._data["leader_uid"]then
b["uname"]=e["uname"]
b["utid"]=e["utid"]
b["dress_id"]=e["dress_id"]
b["quality"]=e["quality"]
b["guild_id"]=e["guild_id"]
b["guild_name"]=e["guild_name"]
b["avatar_id"]=e["avatar_id"]
end
end
a._leader_info=b
a._lb_name:setText(b["uname"])
a._lb_legion:setText(b["guild_name"])
a._lb_team_power:setText(g.util.dealNumToWanStr(a._data["team_fight_force"]))
a._lb_number:setText(a._data["member_num"].."/3")
a._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["quality"])))
a:setUserHead()
end
function setUserHead(a)
local b=a._leader_info["utid"]
if a and b then
local c=a._leader_info["quality"]
local d=a._leader_info["dress_id"]
local e=g.userHeadManager:getUserHead("",nil,80,80,b,nil,c,d)
a:addUserHead(e)
local f=a._leader_info.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,f,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(f,80)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_icon_bg:addChild(a._head_frame)
end
end
_B(_M,"addUserHead",5331)
function joinHandler(a)
if a._data["member_num"]>=3 then
g.alertSuspend:showAlert(lang("translate_959"))
else
a._proxy:sendJoinTeam(a._data["team_id"])
end
end
function createTabEvent(a)
local b={}
b["Button_join"]=function()a:joinHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_join"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/awakeCopy/team/AwakeCopyTeamPanel",function(...) module(...,_SU"BasePanel",_PS)
AwakeCopyTeamProxy=_RM"awakeCopy.team.AwakeCopyTeamProxy"
AwakeCopyTeamCell=_RM"awakeCopy.team.AwakeCopyTeamCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChatConst=_RC"ChatConst"
_copy_id=nil
function dispose(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._copy_id=nil
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_AWAKECOPY_JOIN_MEMBER,a)
removeNotification(g.noteConst.NOTE_AWAKECOPY_TEAM_CHANGE,a)
removeNotification(g.noteConst.CHAT_MSG_CHANGE,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_AWAKECOPY_JOIN_MEMBER,a.successJoinTeam,a)
regNotification(g.noteConst.NOTE_AWAKECOPY_TEAM_CHANGE,a.receiveUpdateTeam,a)
regNotification(g.noteConst.CHAT_MSG_CHANGE,a.updateChatRed,a)
end
function ctor(a,b,c)
super.ctor(a)
a._copy_id=c
a._proxy=AwakeCopyTeamProxy:ins()
a._proxy:setCopyId(a._copy_id)
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
if g.mainData.legionData:getGuildID()then
a:initLayout()
a:updateList()
a:updateTipLayer()
a:addNoter()
else
a:close()
end
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_awakeCopy_team_list")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_strongh_name")
a._lb_des=a._panel:getUIByName("Label_des")
a._lb_tips=a._panel:getUIByName("Label_tips")
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_des)
g.util.addLabelStroke(a._lb_tips)
a._btn_create=a._panel:getUIByName("Button_createTeam")
a._btn_create:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._btn_auto_match=a._panel:getUIByName("Button_autoMatch")
a._btn_auto_match:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
local b=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,AwakeCopyTeamCell,200,20)
local c=g.databaseManager.awakeCopyConfigReader:getCopyConfig()
a._lb_des:setText(c["strongh_des"])
local d=g.databaseManager.awakeCopyReader:getRowById(a._copy_id)
a._lb_name:setText(d["strong_name"])
a._panel:getUIByName("Label_enemyNum"):setText(d["team_num"])
a._img_chat_red=a._panel:getUIByName("Image_red")
a._img_chat_red:setVisible(false)
end
function updateList(a)local b=a._proxy:getAllTeam()or{}a._list_adapter:resetData(b)end
function updateTipLayer(a)
local b=a._proxy:getAllTeam()or{}
local c=true
if#b>0 then
c=false
end
a._lb_tips:setVisible(c)
end
function receiveUpdateTeam(a,b)
if not a._list_adapter then
return
end
local c=b.data
local d=c["need_reset"]
if d then
a:updateList()
else
local e=c["is_remove"]
local f=c["index"]
if f then
if e then
a._list_adapter:removeDataAt(f)
else
local g=a._proxy:getAllTeam()
local h=g[f]
a._list_adapter:changeDataAtIndex(f,h)
end
end
end
a:updateTipLayer()
end
function successJoinTeam(a)
local b={}
b["copy_id"]=a._copy_id
b["need_leave"]=false
g.moduleManager.open(g.panelNameConst.awakeCopyMyTeamPanel,b)
end
_B(_M,"updateChatRed",3257)
function createTeamHandler(a)a._proxy:sendCreateTeam(a._copy_id)end
function autoMatchHandler(a)a._proxy:sendAutoMatch(a._copy_id)end
_B(_M,"rewardScanHandler",1719,"chatHandler",3444)
function closeHandler(a)a._proxy:sendLeave(a._copy_id)a:close()end
function backPanel(a)
super.backPanel(a)
a:updateList()
a:updateTipLayer()
end
function createEventTable(a)
local b={}
b["Button_createTeam"]=function()a:createTeamHandler()end
b["Button_autoMatch"]=function()a:autoMatchHandler()end
b["Button_reward_preview"]=function()a:rewardScanHandler()end
b["Button_return"]=function()a:closeHandler()end
b["Button_chat"]=function()a:chatHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_createTeam"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_autoMatch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reward_preview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_chat"]=g.soundConst.SOUND_CHAT
return b
end
function getName(a)return g.panelNameConst.awakeCopyTeamPanel end end)
_R("game/modules/awakeCopy/team/AwakeCopyTeamProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil _copy_id=nil _multi_attack=nil
_B(_M,"ins",951,"ctor",223,"setCopyId",553)
function _moduleRequestMethodName(a)return g.netConst.CS_AWAKECOPY_ENTER end
function _moduleRequestArgs(a)return{a._copy_id}end
function essentialData(a)
return{g.mainData.awakeCopyData,g.mainData.awakeCopyTeamData,g.mainData.friendData,g.mainData.awakeCopyFightData}
end
function parseData(a,b)
if"not_In_Guild"==b then
g.mainData.legionData:quitLegion()
else
g.mainData.awakeCopyTeamData:initTeamDataById(b,a._copy_id)
end
end
function getAllTeam(a)return g.mainData.awakeCopyTeamData:getShowTeamSortData()end
function getMyTeamId(a)local b=g.mainData.awakeCopyTeamData:getMyTeamId()return b end
function getMyTeamData(a)
local b=g.mainData.awakeCopyTeamData:getMyTeamId()
if b then
return g.mainData.awakeCopyTeamData:getTeamDataByTeamId(b)
end
end
function getIsCaptain(a,b)
local c=a:getMyTeamData()
if c and c["leader_uid"]==b then
return true
end
end
function getIsReady(a,b)
local c=a:getMyTeamData()
if c and c["members"]then
local d=c["members"]
for e,f in pairs(d)do
if f["uid"]==b then
return f["is_ready"]
end
end
end
end
function sendJoinTeam(a,b)
if not g.mainData.awakeCopyData:checkCurCopyCanAttack(a._copy_id,true)then
return
end
g.network:sendMsg(g.netConst.CS_AWAKECOPY_JOIN_TEAM,function(c,d)
a:successJoinTeam(c,b,a._copy_id)
end,{b})
end
function successJoinTeam(a,b,c,d)
if b=="not_In_Guild"then
g.mainData.legionData:quitLegion()
elseif b=="ok"then
sendNotification(g.noteConst.NOTE_AWAKECOPY_JOIN_MEMBER)
end
end
function sendCreateTeam(a,b)
if not g.mainData.awakeCopyData:checkCurCopyCanAttack(b,true)then
return
end
g.network:sendMsg(g.netConst.CS_AWAKECOPY_CREATE_TEAM,function(c,d)
a:successCreatTeam(c,b)
end,{})
end
function successCreatTeam(a,b)
if b=="not_In_Guild"then
g.mainData.legionData:quitLegion()
elseif b=="ok"then
sendNotification(g.noteConst.NOTE_AWAKECOPY_JOIN_MEMBER)
end
end
function sendAutoMatch(a,b)
if not g.mainData.awakeCopyData:checkCurCopyCanAttack(b,true)then
return
end
local c=a:getAllTeam()
if c and#c>0 then
g.network:sendMsg(g.netConst.CS_AWAKECOPY_AUTO_JOIN_TEAM,function(a,b)
if a=="not_In_Guild"then
g.mainData.legionData:quitLegion()
elseif a=="ok"then
sendNotification(g.noteConst.NOTE_AWAKECOPY_JOIN_MEMBER)
end
end,{})
else
g.alertSuspend:showAlert(lang("translate_952"))
end
end
function sendAdjustTeam(a,b,c)
if not a:getIsCaptain(g.mainData.userdata.uid)then
g.alertSuspend:showAlert(lang("translate_953"))
return
end
if b~=c then
g.network:sendMsg(g.netConst.CS_AWAKECOPY_TEAM_ADJUST,function(a,b)
if a=="not_In_Guild"then
g.mainData.legionData:quitLegion()
elseif a=="ok"then
end
end,{b-1,c-1})
end
end
function sendQuitTeam(a,b)
g.network:sendMsg(g.netConst.CS_AWAKECOPY_TEAM_QUIT,function(a,c)
if a=="not_In_Guild"then
g.mainData.legionData:quitLegion()
elseif a=="ok"then
if b then
b()
end
end
end,{})
end
function sendKickTeam(a,b,c)
if not a:getIsCaptain(g.mainData.userdata.uid)then
g.alertSuspend:showAlert(lang("translate_954"))
return
end
local d=false
local e=a:getMyTeamData()
if e and e["members"]then
local f=e["members"]
if f[c]and f[c].uid==b then
d=true
end
end
if d then
g.network:sendMsg(g.netConst.CS_AWAKECOPY_TEAM_KICK,function(a,b)
if a=="not_In_Guild"then
g.mainData.legionData:quitLegion()
elseif a=="ok"then
end
end,{b})
else
g.alertSuspend:showAlert(lang("translate_955"))
end
end
function sendAutoInvite(a)
local b=false
local c=a:getMyTeamData()
if c and c["members"]then
if not a:getIsCaptain(g.mainData.userdata.uid)then
g.alertSuspend:showAlert(lang("legion_no_privilege"))
return
end
local d=c["members"]
local e=0
for f,h in pairs(d)do
e=e+1
end
if e>=3 then
g.alertSuspend:showAlert(lang("translate_956"))
return
end
g.network:sendMsg(g.netConst.CS_AWAKECOPY_QUICK_INVITE,function(a,b)
if a=="not_In_Guild"then
g.mainData.legionData:quitLegion()
elseif a=="ok"then
end
end,{})
end
end
function sendFight(a,b,c)
if not g.mainData.awakeCopyData:checkCurCopyCanAttack(b,true)then
return
end
local d=a:getMyTeamData()
if d and d["members"]then
if d["is_multi"]then
local e=g.mainData.awakeCopyData:getLeftAttackTimes()
local f=g.mainData.awakeCopyData:getLeftAssitTimes()
local h=g.databaseManager.awakeCopyConfigReader:getFightNum()
if e+f<h then
g.alertSuspend:showAlert(lang("translate_1438"))
return
end
end
local i=d["members"]
local j=0
local k=0
local l=0
local m=""
for n,o in pairs(i)do
j=j+1
if o["is_ready"]then
k=k+1
end
if o["is_npc"]then
l=l+1
else
if a:checkIsOpenMultiAttack(o)then
l=l+1
else
m=m..o["uname"].."  "
end
end
end
if j<3 then
g.alertSuspend:showAlert(lang("translate_957"))
return
end
if k<3 then
g.alertSuspend:showAlert(lang("translate_1029"))
return
end
if d["is_multi"]then
if l<3 then
g.alertSuspend:showAlert(string.format(lang("translate_1439"),m))
return
end
end
g.network:sendMsg(g.netConst.CS_AWAKECOPY_START_FIGHT,function(a,b)
if a=="not_In_Guild"then
g.mainData.legionData:quitLegion()
elseif a=="lack_member"then
g.alertSuspend:showAlert(lang("translate_957"))
elseif a=="not_ready"then
g.alertSuspend:showAlert(lang("translate_1029"))
elseif a=="ok"then
if c then
c()
end
end
end,{})
return true
else
g.alertSuspend:showAlert(lang("translate_958"))
return
end
end
_B(_M,"getRewardAddPercent",3215)
function sendOpenRoom(a,b)
local c=g.netConst.CS_AWAKECOPY_ROOM_CLOSE
if b then
c=g.netConst.CS_AWAKECOPY_ROOM_OPEN
end
g.network:sendMsg(c,function(a,b)
end,{})
end
function sendReadyFight(a)
g.network:sendMsg(g.netConst.CS_AWAKECOPY_READY,function(a,b)
end,{})
end
_B(_M,"sendLeave",3229)
function checkIsOpenMultiAttack(a,b,c)
local d=g.databaseManager.awakeCopyConfigReader:getFightThrice()
if d then
if b.level>=d[1]or b.vip>=d[2]then
return true
else
if c then
g.alertSuspend:showAlert(string.format(lang("translate_1440"),d[1],d[2]))
end
end
end
end
function sendSetMultiAttack(a,b)
local c=a:getIsCaptain(g.mainData.userdata.uid)
if not c then
g.alertSuspend:showAlert(lang("translate_1441"))
return
end
if not a:checkIsOpenMultiAttack(g.mainData.userdata,true)then
return
end
local d=g.databaseManager.awakeCopyConfigReader:getFightNum()
local e=g.mainData.awakeCopyData:getLeftAttackTimes()
local f=g.mainData.awakeCopyData:getLeftAssitTimes()
if e+f<d then
g.alertSuspend:showAlert(string.format(lang("translate_1442"),d))
return
end
g.network:sendMsg(g.netConst.CS_AWAKECOPY_SET_MULTI,function(a,b)
end,{b})
end end)
