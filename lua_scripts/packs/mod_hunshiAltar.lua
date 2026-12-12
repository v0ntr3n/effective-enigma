local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/hunshiAltar/HunshiAltarPanel",function(...)module(...,_SU"BasePanel",_PS)
HunshiAltarProgress=_RM"hunshiAltar.item.HunshiAltarProgress"HunshiAltarCell=_RM"hunshiAltar.cell.HunshiAltarCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HunshiAltarProxy=_RM"hunshiAltar.HunshiAltarProxy"HunshiAltarItem
=_RM"hunshiAltar.item.HunshiAltarItem"HunshiAltarTechItem=_RM"hunshiAltar.hunshiTech.item.HunshiAltarTechItem"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"TabButtonList=_RU"TabButtonList"function ctor(a)super.ctor(a)a.
proxy=HunshiAltarProxy:ins()a:initLayout()a:setBlackBg()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_hunshi_altar_main")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(a.
panel)a.Label_hunshi_trade=a.panel:getUIByName("Label_hunshi_trade")a.Label_hunshi_keji=a.panel:getUIByName(
"Label_hunshi_keji")a.Image_trade_red=a.panel:getUIByName("Image_trade_red")a.Image_keji_red=a.panel:getUIByName(
"Image_keji_red")a.Button_hunshi_trade=a.panel:getUIByName("Button_hunshi_trade")a.Button_hunshi_keji=a.panel:getUIByName(
"Button_hunshi_keji")a.Panel_altar_content=a.panel:getUIByName("Panel_altar_content")a.Panel_tech_content=a.panel:
getUIByName("Panel_tech_content")a.tabButtons=TabButtonList:new()local b={}b[a.Button_hunshi_trade]=function()a:tabsHandler(1
)end b[a.Button_hunshi_keji]=function()a:tabsHandler(2)end local c={}c[a.Button_hunshi_trade]=g.soundConst.
SOUND_UI_NORMAL_TABBUTTON c[a.Button_hunshi_keji]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON a.tabButtons:setTouchBeginSoundMap(c
)a.hunshiAltarItem=HunshiAltarItem:new()a.hunshiAltarTechItem=HunshiAltarTechItem:new()a.Panel_altar_content:addChild(a.
hunshiAltarItem)a.Panel_tech_content:addChild(a.hunshiAltarTechItem)a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xdf,0xbf,
0xa6),nil,ccc3(0x59,0x26,0x0c),nil)a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.Button_hunshi_trade)a:
tabsHandler(1)a.hunshiAltarItem:setRedResetFun(function()a:setTradeRed()end)a.hunshiAltarTechItem:setRedResetFun(function()a:
setTechRed()end)a:setTradeRed()a:setTechRed()a:_initResources()end function tabsHandler(a,b)a.Panel_altar_content:setVisible(
false)a.Panel_tech_content:setVisible(false)if b==1 then a.Panel_altar_content:setVisible(true)a.Label_hunshi_trade:setColor(
ccc3(0x59,0x26,0x0c))a.Label_hunshi_keji:setColor(ccc3(0xdf,0xbf,0xa6))else if g.mainData.equipmentStoreData:
isFunctionOpenTime()then a.Panel_tech_content:setVisible(true)else a.Panel_altar_content:setVisible(true)end a.
Label_hunshi_trade:setColor(ccc3(0xdf,0xbf,0xa6))a.Label_hunshi_keji:setColor(ccc3(0x59,0x26,0x0c))if g.mainData.configData:
getConfig("hunshiTechRed")then g.mainData.configData:setConfig("hunshiTechRed",false)end a:setTechRed()end end function
setTradeRed(a)local b=g.mainData.legionCrossServerData:checkCanGetBuildBox()local c=g.mainData.legionCrossServerData:
checkHunshiAltarRp()a.Image_trade_red:setVisible(b or c)end function setTechRed(a)if not g.mainData.equipmentStoreData:
isFunctionOpenTime(true)then a.Image_keji_red:setVisible(false)return end local b=g.mainData.hunshiTechData:getTechRedPoint()
a.Image_keji_red:setVisible(b)end _B(_M,"createEventTable",2599,"createTabSound",1920)function _initResources(a)a.
_resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.CROSSTECH_COIN,g.
priceTypeConst.CROSS_GUILD_COIN})end function dispose(a)a.hunshiAltarItem:dispose()a.hunshiAltarTechItem:dispose()if a.
_resourcesUI then a._resourcesUI:dispose()end super.dispose(a)end _B(_M,"getName",433)end)_R(
"game/modules/hunshiAltar/HunshiAltarPopPanel",function(...)module(...,_SU"BasePanel",_PS)UIEffectUtil=require
"ui.UIEffectUtil"_B(_M,"dispose",996)function ctor(a,b,c)super.ctor(a,b,c)a.data=c a:initLayout()a:updateValue()a:
playPanelEffect()a:loadRes()end _B(_M,"removeRes",1086,"loadRes",1083)function initLayout(a)a._panel=g.baseJsonUI:new
"UI_hunshi_altar_pop"a:addWidget(a._panel)a:setBlackBg()a._lb_att1_name=a._panel:getUIByName"Label_add_name_1"a._lb_att1=a.
_panel:getUIByName"Label_add_1"a._lb_att1_name:setVisible(false)a._lb_att1:setVisible(false)end function updateValue(a)a.
_lb_att1:setText(string.format(lang"translate_3593",a.data))end function playPanelEffect(a)a._panel:setVisible(true)a._panel:
setScale(1)a._panel:setOpacity(255)a._lb_att1_name:setVisible(true)a._lb_att1:setVisible(true)a:setOutSideClose(true,true)if
true then return end end function playLabelEffect(a)a:playSignalLabelAction(a._lb_att1_name)a:playSignalLabelAction(a.
_lb_att1,function()a:setOutSideClose(true,true)end)end _B(_M,"playSignalLabelAction",7811)function getName(a)return g.
panelNameConst.hunshiAltarPopPanel end end)_R("game/modules/hunshiAltar/HunshiAltarProxy",function(...)module(...,_SC
"BaseProxy",_PS)_B(_M,"ins",951)function ctor(a)super.ctor(a)a.assignUserList={}a.cur_progress=1 end function receiveBox(a,b,
c)if not g.mainData.legionCrossServerData:getGuildID()then g.tipsManager:showTextTips(lang("legion_have_quit_legion"))return
end local d=function(a)if"progress not enough"==a then g.alertSuspend:showAlert(lang("translate_3740"))g.moduleManager.close(
g.panelNameConst.hunshiAltarPanel)g.moduleManager.close(g.panelNameConst.hunshiAltarRewardPanel)return end g.mainData.
legionCrossServerData.box_status[tostring(b)]=true g.mainData.legionCrossServerData:updateRedState()c()end g.network:sendMsg(
"crossGuild.receiveBox",d,{b})end function receiveTask(a,b,c)if not g.mainData.legionCrossServerData:getGuildID()then g.
tipsManager:showTextTips(lang("legion_have_quit_legion"))return end local d=function()g.mainData.legionCrossServerData.
box_task[tostring(b)]=true g.mainData.legionCrossServerData:updateRedState()c()end g.network:sendMsg("crossGuild.receiveTask"
,d,{b})end function getTreasuryInfo(a,b)local c=function(c)if c.ret=="close"then g.alertSuspend:showAlert(lang(
"translate_925"))return end if c.ret=="not_In_Guild"then g.alertSuspend:showAlert(lang("translate_4090"))return end a.
treasuryInfo=c.treasuryInfo g.mainData.hunshiTreasuryData:setTreasuryInfo(a.treasuryInfo)g.mainData.hunshiTreasuryData:
updateRedState()b(c)end g.network:sendMsg("crossGuild.getTreasuryInfo",c)end function getAssignList(a,b)local c=function(c)if
c.ret=="close"then g.alertSuspend:showAlert(lang("translate_925"))return end if c.ret=="not_In_Guild"then g.alertSuspend:
showAlert(lang("translate_4090"))return end a.canAssignList=c["canAssignList"]b(c)end g.network:sendMsg(
"crossGuild.getAssignList",c)end function assignReward(a,b,c)local d=function(d)if d.ret=="close"then g.alertSuspend:
showAlert(lang("translate_925"))elseif d.ret=="ok"then g.alertSuspend:showAlert(lang("translate_4091"))local e={}for f,h in
ipairs(c[2])do for i,j in ipairs(a.canAssignList)do if h==j.crossGuildUid then table.insert(e,j.name)break end end end g.
mainData.hunshiTreasuryData:getTreasuryInfo().rewardInfo[tostring(c[1])]=e g.mainData.hunshiTreasuryData:updateRedState(
)sendNotification("HunshiAltarTreasuryItem")b(d)elseif d.ret=="not_In_Guild"then g.alertSuspend:showAlert(lang(
"translate_4090"))elseif d.ret=="no privilege"then g.alertSuspend:showAlert(lang("translate_4092"))elseif d.ret=="out"then g.
alertSuspend:showAlert(lang("translate_4093"))elseif d.ret=="try again"then g.alertSuspend:showAlert(lang("translate_4094"))
elseif d.ret=="condition not met"then g.alertSuspend:showAlert(lang("translate_4095"))elseif d.ret=="reward assigned"then g.
alertSuspend:showAlert(lang("translate_4096"))elseif d.ret=="player assigned"then g.alertSuspend:showAlert(lang(
"translate_4097"))end end g.network:sendMsg("crossGuild.assignReward",d,c)end function getssignRewardlList(a)local b={}for c,
d in pairs(a.assignUserList)do table.insert(b,c)end return b end end)_R("game/modules/hunshiAltar/HunshiAltarRewardPanel",
function(...)module(...,_SU"BasePanel",_PS)HunshiAltarRewardCell=_RM"hunshiAltar.cell.HunshiAltarRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HunshiAltarProxy=_RM"hunshiAltar.HunshiAltarProxy"function ctor(a
,b,c)super.ctor(a)a._proxy=HunshiAltarProxy:ins()a:initLayout()a:setData(c)a:setOutSideClose(true)end function initLayout(a)a
.panel=g.baseJsonUI:new("UI_hunshi_altar_box_reward")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:addWidget(a.panel)a.Button_confirm=a.panel:getUIByName("Button_confirm")a.ListView_show=a.panel:
getUIByName("ListView_show")a.Panel_des2=a.panel:getUIByName("Panel_des2")a.Image_des1_dui=a.panel:getUIByName(
"Image_des1_dui")a.Image_des2_dui=a.panel:getUIByName("Image_des2_dui")a.Label_des1=a.panel:getUIByName("Label_des1")a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_show,HunshiAltarRewardCell,100,5,1,100,
0)end function setData(a,b)b=b or 1 a.boxId=b local c=g.databaseManager.hunshiAltarConfigReader:getRowById(1)local d=c["box_active"][b
]a.Label_des1:setText(string.format(lang("translate_3739"),d))a._listViewAdapter:resetData(c["box_reward_"..b])a.Panel_des2:
setVisible(c["if_join"][b]==1)a.reward=c["box_reward_"..b]local e=#c["box_reward_"..b]if e>0 and e<4 then a.ListView_show:
setPositionX(-(e*105/2))end local f=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_gou")local h=string
.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_cha")a.Image_des1_dui:loadTexture(h)a.Image_des2_dui:
loadTexture(h)if g.mainData.legionCrossServerData.box_progress>=d then a.Image_des1_dui:loadTexture(f)end if g.mainData.
legionCrossServerData.join_cross_guild_war then a.Image_des2_dui:loadTexture(f)end if g.mainData.legionCrossServerData.
box_progress>=d and not g.mainData.legionCrossServerData.box_status[tostring(b)]then if c["if_join"][b]==1 and not g.mainData
.legionCrossServerData.join_cross_guild_war then a.Button_confirm:setTouchEnabled(false)g.util:shader(a.Button_confirm,1,true
)else a.Button_confirm:setTouchEnabled(true)g.util:shader(a.Button_confirm,0,true)end else a.Button_confirm:setTouchEnabled(
false)g.util:shader(a.Button_confirm,1,true)end end _B(_M,"createEventTable",2616)function getReward(a)local b=function()g.
rewardManager:addRewardsByFixTb(a.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)a:close(
)sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_COPY_GET_BOX_REWARD)end a._proxy:receiveBox(a.boxId,b)end _B(_M,
"createTabSound",1933,"dispose",959)function getName(a)return g.panelNameConst.hunshiAltarRewardPanel end end)_R(
"game/modules/hunshiAltar/HunshiAltarTreasuryMemberPanel",function(...)module(...,_SU"BasePanel",_PS)
HunshiAltarTreasuryMemberCell=_RM"hunshiAltar.cell.HunshiAltarTreasuryMemberCell"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"HunshiAltarProxy=_RM"hunshiAltar.HunshiAltarProxy"function ctor(a,b,c)super.ctor(a,b,c)a.
cellData=c a:initLayout()a.proxy=HunshiAltarProxy:ins()a.proxy.assignUserList={}local d=function(b)a:setData(b)end a.proxy:
getAssignList(d)a:setOutSideClose(true)a:addNoter()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_hunshi_altar_treasury_member")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:
createTabSound())a.ListView_show=a.panel:getUIByName("ListView_show")a.Label_now=a.panel:getUIByName("Label_now")a.
Label_limit=a.panel:getUIByName("Label_limit")a.Label_des=a.panel:getUIByName("Label_des")a.Button_grant=a.panel:getUIByName("Button_grant")a.Label_grant=a.panel:
getUIByName("Label_grant")g.util.addLabelStrokeHex(a.Label_grant,"823d0f")a._listViewAdapter=ListViewWithBaseCellAdapter:new(
)a._listViewAdapter:regUI(a.ListView_show,HunshiAltarTreasuryMemberCell,130,5,1,710,0)if a.Label_des and a.Label_now then local lx=a.Label_des:getPositionX()local lw=a.Label_des:getContentSize().width local ax=a.Label_des:getAnchorPoint().x local rx=lx+lw*(1-ax)+8 a.Label_now:setAnchorPoint(ccp(0,a.Label_now:getAnchorPoint().y))if a.Label_now:getPositionX()<rx then a.Label_now:setPositionX(rx)end if a.Label_limit then local nx=a.Label_now:getPositionX()+a.Label_now:getContentSize().width+2 a.Label_limit:setAnchorPoint(ccp(0,a.Label_limit:getAnchorPoint().y))if a.Label_limit:getPositionX()<nx then a.Label_limit:setPositionX(nx)end end end end function addNoter(a
)regNotification("HunshiAltarTreasuryMemberCell",a.resetData,a)end function removeNoter(a)removeNotification(
"HunshiAltarTreasuryMemberCell",a)end function setData(a,b)local c={}for d,e in ipairs(b["canAssignList"])do e["people_num"]=
a.cellData.db["people_num"]c[d]=e end table.sort(c,function(a,b)if a["activePoint"]~=b["activePoint"]then return a[
"activePoint"]>b["activePoint"]end if a["crossGuildWarScore"]~=b["crossGuildWarScore"]then return a["crossGuildWarScore"]>b[
"crossGuildWarScore"]end if a["fightForce"]~=b["fightForce"]then return a["fightForce"]>b["fightForce"]end end)a.
_listViewAdapter:resetData(c)a.Label_limit:setText(string.format("/%s",a.cellData.db["people_num"]))a:resetData()end function
resetData(a)local b=#a.proxy:getssignRewardlList()if a.cellData.rewardInfo and#a.cellData.rewardInfo>0 then a.Label_now:
setText(#a.cellData.rewardInfo)else a.Label_now:setText(b)end if b>=a.cellData.db["people_num"]then a.Button_grant:
setTouchEnabled(true)g.util:shader(a.Button_grant,0,true)else a.Button_grant:setTouchEnabled(false)g.util:shader(a.
Button_grant,1,true)end end function createEventTable(a)local b={}b["Button_grant"]=function()a:assignReward()end return b
end function assignReward(a)local b=a.proxy:getssignRewardlList()if#b==0 then return end if#b>a.cellData.db["people_num"]then
g.alertSuspend:showAlert(lang("translate_4086"))return end local c=function()a:close()end local d={a.cellData.db["id"],b}a.
proxy:assignReward(c,d)end function createTabSound(a)local b={}b["Button_grant"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b
end _B(_M,"dispose",994)function getName(a)return g.panelNameConst.hunshiAltarTreasuryMemberPanel end end)_R(
"game/modules/hunshiAltar/cell/HunshiAltarCell",function(...)module(...,_SU"BaseListViewCell",_PS)HunshiAltarProxy=_RM
"hunshiAltar.HunshiAltarProxy"function ctor(a)super.ctor(a)a._proxy=HunshiAltarProxy:ins()a:initLayout()end function
initLayout(a)a.panel=g.baseJsonUI:new("UI_hunshi_altar_main_cell")a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:addChild(a.panel)a.Image_task_icon=a.panel:getUIByName("Image_task_icon")a.
Label_now=a.panel:getUIByName("Label_now")a.Label_limit=a.panel:getUIByName("Label_limit")a.Button_goto=a.panel:getUIByName(
"Button_goto")a.Button_get=a.panel:getUIByName("Button_get")a.Image_get_fulfil=a.panel:getUIByName("Image_get_fulfil")a.
Label_task_title=a.panel:getUIByName("Label_task_title")a.Label_des=a.panel:getUIByName("Label_des")a.Label_add_num=a.panel:
getUIByName("Label_add_num")end function setData(a,b,c)a.dbData=b["db"]a.Label_task_title:setText(a.dbData["name"])a.
Label_des:setText(a.dbData["desc"])a.Label_add_num:setText(lang("translate_3741")..a.dbData["reward_point"])a.Label_limit:
setText("/"..a.dbData["num"])local d=a.Label_des:getSize()a.Label_add_num:setPositionX(d.width+5)local e=string.format(
"%s%s.png",g.resPathConst.PublicSourceIcon,a.dbData["icon"])a.Image_task_icon:loadTexture(e)a.stateFun={}a.stateFun[1]=a.
daySign a.stateFun[2]=a.dayScore a:setBtnState()end function daySign(a)local mi=g.mainData.legionCrossServerData and g.mainData.legionCrossServerData._member_info if mi and not mi.can_sign then return true,1 else return false,0 end end function dayScore(a)local b=g.mainData.dayTaskData:getScore()if b>=a.
dbData["num"]then return true,b else return false,b end end function setBtnState(a)a.Button_goto:setVisible(false)a.
Button_get:setVisible(false)a.Image_get_fulfil:setVisible(false)local b=g.mainData.legionCrossServerData.box_task local c,d=a
.stateFun[a.dbData["id"]](a)a.Label_now:setText(d)if b[tostring(a.dbData["id"])]==true then a.Image_get_fulfil:setVisible(
true)elseif c then a.Button_get:setVisible(true)else a.Button_goto:setVisible(true)end end function getReward(a)local b=
function()g.moduleManager.open(g.panelNameConst.hunshiAltarPopPanel,a.dbData["reward_point"])a:setBtnState()end a._proxy:
receiveTask(a.dbData["id"],b)end function createEventTable(a)local b={}b["Button_goto"]=function()g.moduleManager.close(g.
panelNameConst.hunshiAltarPanel)g.linkTargetManager:linkById(a.dbData["go"])end b["Button_get"]=function()a:getReward()end
return b end _B(_M,"createTabSound",3363,"dispose",224)end)_R("game/modules/hunshiAltar/cell/HunshiAltarRewardCell",function(
...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",223)function setData(a,b,c)a:createIcon(b)end function createIcon(a,b)
if a._icon==nil then local c=b.icon_type or g.priceTypeConst.TYPE_5 a._icon=g.priceIconFactory:createIconByTable(b,c,true,g.
priceTypeConst.TIPS_TYPE_CLICK,true,true)a:addChild(a._icon)a._icon:setPosition(ccp(0,5))else a._icon:
removeFromParentAndCleanup(true)a._icon=nil a:createIcon(b)end end end)_R(
"game/modules/hunshiAltar/cell/HunshiAltarTreasuryMemberCell",function(...)module(...,_SU"BaseListViewCell",_PS)HeadIcon=_RU
"headIcon.headIcon"HunshiAltarProxy=_RM"hunshiAltar.HunshiAltarProxy"function ctor(a)super.ctor(a)a.proxy=HunshiAltarProxy:
ins()a:initLayout()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_hunshi_altar_treasury_member_cell")a:addChild(a.
panel)a.CheckBox_selected=a.panel:getUIByName("CheckBox_selected")a.Label_task1_num=a.panel:getUIByName("Label_task1_num")a.
Label_task2_num=a.panel:getUIByName("Label_task2_num")a.Label_task1=a.panel:getUIByName("Label_task1")a.Label_task2=a.panel:
getUIByName("Label_task2")a.Label_zhanli=a.panel:getUIByName("Label_zhanli")a.Label_hero_name=a.panel:getUIByName(
"Label_hero_name")a.Label_level_num=a.panel:getUIByName("Label_level_num")a.Image_hero_icon=a.panel:getUIByName(
"Image_hero_icon")local function b(b,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end if c==CHECKBOX_STATE_EVENT_SELECTED then local d=a.proxy:getssignRewardlList()if#d>=a.data["people_num"]then a.
CheckBox_selected:setSelectedState(false)g.alertSuspend:showAlert(lang("translate_4098"))else a.proxy.assignUserList[a.data[
"crossGuildUid"]]=true end elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then a.proxy.assignUserList[a.data["crossGuildUid"]]=nil
end sendNotification("HunshiAltarTreasuryMemberCell")end a.CheckBox_selected:addEventListenerCheckBox(b)end function setData(
a,b,c)super.setData(a,b,c)a.CheckBox_selected:setSelectedState(a.proxy.assignUserList[b["crossGuildUid"]])a.Label_hero_name:
setText(b["name"])a.Label_zhanli:setText(b["fightForce"])a.Label_task1_num:setText(b["activePoint"])a.Label_task2_num:
setText(b["crossGuildWarScore"])a.Label_level_num:setText(b["level"])if a.headImage then a.headImage:
removeFromParentAndCleanup(true)a.headImage=nil end a.headImage=HeadIcon:new()local d={utid=b["htid"],size=80,quality=b[
"quality"],fashionId=b["dressId"],frameId=b["avatarId"],title_id=0,}a.headImage:setData(d)a.Image_hero_icon:addChild(a.
headImage)end _B(_M,"dispose",224)end)_R("game/modules/hunshiAltar/hunshiTech/HunshiTechProxy",function(...)module(...,_SC
"BaseProxy",_PS)FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"ins",951,"ctor",223,"essentialData",2)function
sendUpgrade(a,b,c)g.network:sendMsg(g.netConst.CS_SOULTECH_LEVELUP,function(d,e)local f=b.curLevel local h=d.level local i=b.
curExp b.curLevel=d.level b.curExp=d.curExp b.sub=d.sub for j,k in pairs(b.sub)do g.costManager:spend(k)end sendNotification(
g.noteConst.HUNSHI_TECH_REFRESH)g.mainData.hunshiTechData:setCalculateFlag()local l={}local m=h>f if m then l=a:
getAttrListByLevel(b,tonumber(b.curLevel))end c(l,not m,d.curExp-i)g.mainData.hunshiTechData:updateRedState()end,{b.id})end
function getCurCostNum(a)local b=g.databaseManager.currentConfigReader:getRowById(1)local c=b.technology_item local d,e=g.
spendManager:checkIsEnoughByInfo(c[1][1],0,false)local f,h=g.spendManager:checkIsEnoughByInfo(c[2][1],0,false)return e,h end
_B(_M,"getAttrValue",4230,"getAttrListByLevel",2051,"getStarChangeListData",8291,"getMaxStarChangeListData",7157,
"getUnLockListData",7516)end)_R("game/modules/hunshiAltar/hunshiTech/cell/BaseGiftItemCell",function(...)module(...,_SU
"BaseUI",_PS)_B(_M,"ctor",1015)function initLayout(a)a.panel=g.baseJsonUI:new("UI_hunshi_technology_gift_cell")a:
initWidgetVariables(a.panel)a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b)if b.isActivate then a.
Label_gift:setColor(g.util.getColorByString("2FF135"))else a.Label_gift:setColor(g.util.getColorByString("FFF8D0"))end local
c=g.databaseManager.hunshiAltarTechGiftReader:getRowById(b.giftId)a.Label_gift:setText(c.des)end _B(_M,"createInstance",239)
end)_R("game/modules/hunshiAltar/hunshiTech/cell/ChangeAttrCell",function(...)module(...,_SU"BaseListViewCell",_PS)
HunshiTechProxy=_RM"hunshiAltar.hunshiTech.HunshiTechProxy"_B(_M,"ctor",2417)function getProxy(a)return HunshiTechProxy:ins()
end function initLayout(a)a.panel=g.baseJsonUI:new("UI_hunshi_technology_attr_cell")a:initWidgetVariables(a.panel)a:addChild(
a.panel)end function setData(a,b,c)super.setData(a,b)a.data=b a.isMax=c local d=g.databaseManager.affixReader:getName(b.id)
local e=b.curValue if(g.databaseManager.affixReader:getRowById(b.id)["type"]==2)then e=e.."%"end if b.id~=176 and b.id~=177
then d=lang("translate_1060")..d end a.Label_expDes:setText(d)a.Label_original:setText(e)if a.isMax then a.Label_add:
setVisible(false)a.Image_jiantou:setVisible(false)else a.Label_add:setVisible(true)local f=b.addValue if f and(g.
databaseManager.affixReader:getRowById(b.id)["type"]==2)then f=f.."%"end if b.addValue then if b.addValue==0 then a.Label_add
:setColor(g.util.getColorByString("FFF8D0"))else a.Label_add:setColor(g.util.getColorByString("2FF135"))end a.Label_add:
setText("+"..f)else a.Label_add:setVisible(false)end end end _B(_M,"dispose",224)end)_R(
"game/modules/hunshiAltar/hunshiTech/cell/HunshiTechCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HunshiTechProxy=_RM"hunshiAltar.hunshiTech.HunshiTechProxy"
function ctor(a,b)super.ctor(a)a.techDto=b a:addNoter()a:initLayout()a:initCell()end function addNoter(a)regNotification(g.
noteConst.HUNSHI_TECH_REFRESH,a.refreshCell,a)end _B(_M,"removeNoter",2826)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_hunshi_technology_spot_cell")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:
addChild(a.panel)a:initWidgetVariables(a.panel)end function createEventTable(a)local b={}b["Panel_63"]=function()g.
moduleManager.open(g.panelNameConst.hunshiTechUpgradePanel,a.techDto)end return b end function createTabSound(a)local b={}b[
"Panel_63"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end function initCell(a)local b=string.format("%s/hunshiSkill/%s.png",
g.resPathConst.Icon,a.techDto.dbData["skill_icon"])a.Image_skill_icon:loadTexture(b)a.Label_skill_lv:setText(string.format(
"%s/%s",a.techDto.curLevel,a.techDto.dbData["skill_lvSkill"]))a.Label_skill_name:setText(a.techDto.dbData.skill_name)a:
refreshShader()end function refreshCell(a)a.Label_skill_lv:setText(string.format("%s/%s",a.techDto.curLevel,a.techDto.dbData[
"skill_lvSkill"]))a:refreshShader()end function refreshShader(a)local b=0 local c=g.mainData.hunshiTechData:unLockUpgradeArr(
a.techDto)for d,e in ipairs(c)do if e==0 then b=1 break end end g.util:shader(a,b,true)end _B(_M,"dispose",994)end)_R(
"game/modules/hunshiAltar/hunshiTech/cell/HunshiTechOpenCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"function ctor(a,b)super.ctor(a)a:initLayout()end function
initLayout(a)a.panel=g.baseJsonUI:new("UI_hunshi_technology_open_cell")a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:addChild(a.panel)a:initWidgetVariables(a.panel)end function createEventTable(a)
local b={}b["Button_go"]=function()local b=a.unLockTechDto.dbData.skill_group local c=g.mainData.hunshiTechData:getMaxGroup()
local d=0 if b==1 then d=0 else d=((b-1)/c)*100 end sendNotification(g.noteConst.HUNSHI_TECH_GO,d)end return b end _B(_M,
"createTabSound",1950)function setData(a,b,c)super.setData(a,b,c)a.isUnLock=b.isUnLock a.unLockTechDto=b.unLockTechInfo a:
initCell()end function initCell(a)local b=string.format("%s/hunshiSkill/%s.png",g.resPathConst.Icon,a.unLockTechDto.dbData[
"skill_icon"])a.Image_skill_open:loadTexture(b)a.Label_lv:setText("Lv."..a.data.needLv)a.Label_skill_name:setText(a.
unLockTechDto.dbData.skill_name)end _B(_M,"dispose",224)end)_R("game/modules/hunshiAltar/hunshiTech/item/BaseAttrItem",
function(...)module(...,_SU"BaseUI",_PS)ChangeAttrCell=_RM"hunshiAltar.hunshiTech.cell.ChangeAttrCell"_B(_M,"createInstance",
239,"ctor",722)function initLayout(a)a.panel=g.baseJsonUI:new("UI_hunshi_technology_title_cell1")a:initWidgetVariables(a.
panel)a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b,c)local d=a.panel:getSize().height for e,f in
ipairs(b)do local g=0 local h=ChangeAttrCell:new()h:setData(f,c)h:setPosition(ccp(0,-(e*h.panel:getSize().height+g)))a.panel:
addChild(h)d=d+h.panel:getSize().height+g end a.panel:setPosition(ccp(0,d-a.panel:getSize().height))a:setSize(CCSize(a.panel:
getSize().width,d))end _B(_M,"dispose",224)end)_R("game/modules/hunshiAltar/hunshiTech/item/GiftAttrItem",function(...
)module(...,_SU"BaseUI",_PS)BaseGiftItemCell=_RM"hunshiAltar.hunshiTech.cell.BaseGiftItemCell"_B(_M,"createInstance",239,
"ctor",722)function initLayout(a)a.panel=g.baseJsonUI:new("UI_hunshi_technology_title_cell2")a:initWidgetVariables(a.panel)a:
addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b)local c=a.panel:getSize().height for d,e in ipairs(b)do
local f=0 local g=BaseGiftItemCell:new()g:setData(e)g:setPosition(ccp(0,-(d*g.panel:getSize().height+f)))a.panel:addChild(g)c
=c+g.panel:getSize().height+f end a.panel:setPosition(ccp(0,c-a.panel:getSize().height))a:setSize(CCSize(a.panel:getSize().
width,c))end _B(_M,"dispose",224)end)_R("game/modules/hunshiAltar/hunshiTech/item/HunshiAltarTechItem",function(...)module(
...,_SU"BaseUI",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HunshiTechProxy=_RM
"hunshiAltar.hunshiTech.HunshiTechProxy"HunshiAltarTechListItem=_RM"hunshiAltar.hunshiTech.item.HunshiAltarTechListItem"_B(_M
,"addNoter",3459)function removeNoter(a)if hasNotification(g.noteConst.HUNSHI_TECH_REFRESH,a)then removeNotification(g.
noteConst.HUNSHI_TECH_REFRESH,a)end if hasNotification(g.noteConst.HUNSHI_TECH_GO,a)then removeNotification(g.noteConst.
HUNSHI_TECH_GO,a)end end _B(_M,"ctor",2549)function initLayout(a)a.panel=g.baseJsonUI:new("UI_hunshi_technology")a:addChild(a
.panel)a:initWidgetVariables(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a
._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_show,HunshiAltarTechListItem,6800,5,1,
730,0)a._listViewAdapter:resetData({1})end _B(_M,"onButtonGo",2494,"initData",2,"setRedResetFun",584)function regRedFunc(a)if
a.redFun then a.redFun()end end _B(_M,"dispose",2809)function createEventTable(a)local b={}b["Button_explain"]=function(...)g
.moduleManager.open(g.panelNameConst.introductionPanel,122)end return b end _B(_M,"createTabSound",1940,"createInstance",239)
end)_R("game/modules/hunshiAltar/hunshiTech/item/HunshiAltarTechListItem",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HunshiTechProxy=_RM"hunshiAltar.hunshiTech.HunshiTechProxy"
HunshiTechCell=_RM"hunshiAltar.hunshiTech.cell.HunshiTechCell"_B(_M,"ctor",1758,"addNoter",1440,"removeNoter",2826)function
initLayout(a)a.panel=g.baseJsonUI:new("UI_hunshi_technology_cell")a:addChild(a.panel)a:initWidgetVariables(a.panel)local b=a.
panel:getContentSize()a:setSize(b)a:initData()a:initPanel()end _B(_M,"initData",2)function initPanel(a)a:refreshItems()a:
refreshLines()end _B(_M,"refreshItems",7293,"refreshLines",6680,"setRedResetFun",584,"dispose",4750,"createInstance",239)end
)_R("game/modules/hunshiAltar/hunshiTech/panel/HunshiTechUpgradePanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HunshiTechProxy=_RM"hunshiAltar.hunshiTech.HunshiTechProxy"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"HunshiTechOpenCell=_RM"hunshiAltar.hunshiTech.cell.HunshiTechOpenCell"
BaseAttrItem=_RM"hunshiAltar.hunshiTech.item.BaseAttrItem"GiftAttrItem=_RM"hunshiAltar.hunshiTech.item.GiftAttrItem"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"getName",434,"addNoter",5150,"removeNoter",6150,"ctor",3633,
"dataReady",2357,"loadRes",2,"removeRes",2,"_initLayout",6776)function createTabEvent(a)local b={}b["Button_upgrade"]=
function()if a.techDto:isUpgradeMaxLv()then return end if not g.mainData.hunshiTechData:isUnLockUpgrade(a.techDto)then g.
alertSuspend:showAlert(lang("translate_4087"))return end local b,c=a._proxy:getCurCostNum()if b==0 and c==0 then g.
alertSuspend:showAlert(lang("translate_1595"))return end local d=function(b,c,d)a:playLvUpEffect(1,b,c,d)end a._proxy:
sendUpgrade(a.techDto,d)end b["Button_confirm"]=function()a:close()end b["Button_add1"]=function()local a=g.databaseManager.
currentConfigReader:getRowById(1)local b=a.technology_item g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="res",
data=b[1][1]})end b["Button_add2"]=function()local a=g.databaseManager.currentConfigReader:getRowById(1)local b=a.
technology_item g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="res",data=b[2][1]})end return b end function
createTabSound(a)local b={}b["Button_upgrade"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_confirm"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_add1"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_add2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end _B(_M,"initPanel",7047,"refreshPanel",2363,"updateInfo",3429,"updatePanel",7672,"isMaxLevel",4590,
"updateLockUpgrade",1631,"updateUnLockUpgrade",1630,"updateProgress",5049)function updateItem(a)local b=g.databaseManager.
currentConfigReader:getRowById(1)local c=b.technology_item local d,e=g.spendManager:checkIsEnoughByInfo(c[1][1],0,false)local
f,h=g.spendManager:checkIsEnoughByInfo(c[2][1],0,false)if a.icon1 then a.icon1:removeFromParentAndCleanup(true)a.icon1=nil
end a.icon1=g.priceIconFactory:createIconById(c[1][1],c[1][2],e,g.priceTypeConst.TYPE_7,true,g.priceTypeConst.TIPS_TYPE_CLICK
)a.icon1:setPosition(ccp(-a.Panel_item1:getSize().width/2,-a.Panel_item1:getSize().height/2))a.Panel_item1:addChild(a.icon1)
if a.icon2 then a.icon2:removeFromParentAndCleanup(true)a.icon2=nil end a.icon2=g.priceIconFactory:createIconById(c[2][1],c[2
][2],h,g.priceTypeConst.TYPE_7,true,g.priceTypeConst.TIPS_TYPE_CLICK)a.icon2:setPosition(ccp(-a.Panel_item2:getSize().width/2
,-a.Panel_item2:getSize().height/2))a.Panel_item2:addChild(a.icon2)if e<=0 then a.Button_add1:setVisible(true)a.
Panel_grey_item1:setVisible(true)else a.Button_add1:setVisible(false)a.Panel_grey_item1:setVisible(false)end if h<=0 then a.
Button_add2:setVisible(true)a.Panel_grey_item2:setVisible(true)else a.Button_add2:setVisible(false)a.Panel_grey_item2:
setVisible(false)end end _B(_M,"updateListView",7247,"removeNode",1296,"pushBackItem",2459,"refreshOpenList",6050,
"regBagDataChange",1783,"playLvUpEffect",8354,"dispose",5370)end)_R("game/modules/hunshiAltar/item/HunshiAltarItem",function(
...)module(...,_SU"BaseUI",_PS)HunshiAltarProgress=_RM"hunshiAltar.item.HunshiAltarProgress"HunshiAltarCell=_RM
"hunshiAltar.cell.HunshiAltarCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HunshiAltarProxy=_RM
"hunshiAltar.HunshiAltarProxy"function ctor(a)super.ctor(a)a._build_progress_layer=nil a:initLayout()a:initData()a:updateBox(
)a:addBindable()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_hunshi_altar_content")a:addChild(a.panel)a.
ListView_task_show=a.panel:getUIByName("ListView_task_show")a.Label_num=a.panel:getUIByName("Label_num")a.Label_des_1=a.panel
:getUIByName("Label_des_1")a.Label_des_2=a.panel:getUIByName("Label_des_2")a.Label_des_3=a.panel:getUIByName("Label_des_3")a.
Image_des1=a.panel:getUIByName("Image_des1")a.Image_des2=a.panel:getUIByName("Image_des2")a.Image_des3=a.panel:getUIByName(
"Image_des3")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_task_show,
HunshiAltarCell,127,5,1,635,0)end function initData(a)a.dbConfigData=g.databaseManager.hunshiAltarConfigReader:getRowById(1)
for b=1,3 do a["Label_des_"..b]:setText(a.dbConfigData["des"..b])a["Image_des"..b]:setVisible(a.dbConfigData["des"..b]~="")
end local c=g.databaseManager.hunshiAltarTaskReader:getAllIds()local d={}for e,f in ipairs(c)do local h={}h["db"]=g.
databaseManager.hunshiAltarTaskReader:getRowById(e)d[e]=h end a._listViewAdapter:resetData(d)a:updateProgress()end function
updateBox(a)if not a._build_progress_layer then a._scrollView=a.panel:getUIByName("ScrollView_progress")a.
_build_progress_layer=HunshiAltarProgress:new()a._build_progress_layer:regProgressBar(a.panel:getUIByName("ProgressBar_build"
))a._build_progress_layer:regProgressBarBg(a.panel:getUIByName("Image_progress_bg"))a._build_progress_layer:regBoxContainer(a
.panel:getUIByName("Panel_box"))a._build_progress_layer:init()a._scrollView:setInnerContainerSize(CCSize(a.
_build_progress_layer:getWidth(),90))else a._build_progress_layer:updateProgress()end end function addBindable(a)g.mainData.
legionCrossServerData:bindSetter("box_progress",a.updateProgress,a)g.mainData.legionCrossServerData:bindSetter(
"join_cross_guild_war",a.updateProgress,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_COPY_GET_BOX_REWARD,a.
updateProgress,a)end function removeBindable(a)g.mainData.legionCrossServerData:unbindSetter("box_progress",a)g.mainData.
legionCrossServerData:unbindSetter("join_cross_guild_war",a)removeNotification(g.noteConst.
NOTE_LEGION_CROSS_SERVER_COPY_GET_BOX_REWARD,a)end function updateProgress(a)a.Label_num:setText(g.mainData.
legionCrossServerData.box_progress)a:updateBox()if a.redFun then a.redFun()end end _B(_M,"setRedResetFun",584)function
updateBox(a)if not a._build_progress_layer then a._scrollView=a.panel:getUIByName("ScrollView_progress")a.
_build_progress_layer=HunshiAltarProgress:new()a._build_progress_layer:regProgressBar(a.panel:getUIByName("ProgressBar_build"
))a._build_progress_layer:regProgressBarBg(a.panel:getUIByName("Image_progress_bg"))a._build_progress_layer:regBoxContainer(a
.panel:getUIByName("Panel_box"))a._build_progress_layer:init()a._scrollView:setInnerContainerSize(CCSize(a.
_build_progress_layer:getWidth(),90))else a._build_progress_layer:updateProgress()end end function dispose(a)a:
removeBindable()end _B(_M,"createInstance",239)end)_R("game/modules/hunshiAltar/item/HunshiAltarProgress",function(...
)module(...,seeall("lib.Class"),_PS)HunshiAltarProgressBox=_RM"hunshiAltar.item.HunshiAltarProgressBox"HunshiAltarProxy=_RM
"hunshiAltar.HunshiAltarProxy"function ctor(a)super.ctor(a)a._per_distance=nil a._proxy=HunshiAltarProxy:ins()end function
regProgressBar(a,b)a._bar=b end _B(_M,"regProgressBarBg",547,"regBoxContainer",548)function init(a)local b=g.databaseManager.
hunshiAltarConfigReader:getRowById(1)a._data=b["box_active"]local c=#a._data local d=a._boxContainer:getSize().width a.
_per_distance=d/(c+1)local e=b["box_active"]local f=b["box_active"][#e]local h=#e a._box_items={}local i=(c+1)*a.
_per_distance local j=a._boxContainer:getContentSize().width if j<i then local k=(c+1)*a._per_distance a._boxContainer:
setSize(CCSize(k,a._boxContainer:getSize().height))a._barBg:setSize(CCSize(k,a._barBg:getSize().height))a._bar:setSize(
CCSize(k-40,a._bar:getSize().height))local l=k*0.5 a._bar:setPositionX(l)end local m=a._per_distance local n=5 for o,p in
ipairs(a._data)do local q=HunshiAltarProgressBox:new()local r={}r["type"]=o r["progress"]=p q:setData(r)a._box_items[o]=q
local s=q:getContentSize()q:setAnchorPoint(ccp(0.5,0))q:setPosition(ccp(m,n))a._boxContainer:addChild(q)m=m+a._per_distance
end a:updatePercent()end _B(_M,"updateProgress",3583)function updatePercent(a)a._cur_progress=g.mainData.
legionCrossServerData.box_progress local b=a._boxContainer:getSize().width local c=a._per_distance/b local d=a._data[#a._data
]if a._cur_progress>0 then local e=1 local f=0 while(a._data[e]and f<=0)do local h=tonumber(a._data[e])if a._cur_progress>h
then e=e+1 elseif a._cur_progress<=h then local i=(e-1)*a._per_distance/b local j=a._data[e-1]or 0 local k=(a._cur_progress-j
)/(h-j)f=i+c*k end end local l=#a._data if e>=l and a._cur_progress>=tonumber(a._data[l])then f=f+1 end f=f*100 f=math.min(f,
100)a._bar:setPercent(f)else a._bar:setPercent(0)end end function getWidth(a)return a._barBg:getSize().width end end)_R(
"game/modules/hunshiAltar/item/HunshiAltarProgressBox",function(...)module(...,_SU"BaseUI",_PS)HunshiAltarProxy=_RM
"hunshiAltar.HunshiAltarProxy"UIEffectUtil=require"ui.UIEffectUtil"function dispose(a)a._normal_paths=nil a._reward_paths=nil
a._opened_paths=nil a._data=nil a:removeRes()super.dispose(a)end function loadRes(a)g.assetManager:loadRes
"common/baoxiangTX_A_1"end function removeRes(a)g.assetManager:removeRes"common/baoxiangTX_A_1"end function ctor(a)a._proxy=
HunshiAltarProxy:ins()a._panel=g.baseJsonUI:new"UI_hunshi_altar_box"a._panel:addEvent(a:_createEvents())a._panel:
addTouchBeginSoundMap(a:createTabSound())a:setSize(a._panel:getSize())a:addChild(a._panel)a._rewardBtn=a._panel:getUIByName
"Button_box"a._rewardBtn:setScale(.8)a._scoreLbl=a._panel:getUIByName"Label_progress"g.util.addLabelStroke(a._scoreLbl)a.
_img_note=a._panel:getUIByName"Image_progress"a._normal_paths={"public_box_1_close.png","public_box_2_close.png",
"public_box_3_close.png","public_box_4_close.png"}a._reward_paths={"public_box_1_full.png","public_box_2_full.png",
"public_box_3_full.png","public_box_4_full.png"}a._openen_paths={"public_box_1_open.png","public_box_2_open.png",
"public_box_3_open.png","public_box_4_open.png"}a:loadRes()end function setData(a,b)a._data=b a:update()end function update(a
)a._cur_progress=g.mainData.legionCrossServerData.box_progress a._type=a._data.type a._progress=a._data.progress a._scoreLbl:
setText(tostring(a._progress))local b=g.resPathConst.PublicSourceBox a._have_geted=g.mainData.legionCrossServerData.
box_status[tostring(a._type)]local c=true if a._have_geted then local d=a._openen_paths[a._type]or a._openen_paths[4]d=b..d a
._rewardBtn:loadTextureNormal(d)else if a._cur_progress<a._progress then local e=a._normal_paths[a._type]or a._normal_paths[4
]e=b..e a._rewardBtn:loadTextureNormal(e)else c=nil local f=a._reward_paths[a._type]or a._reward_paths[4]f=b..f a._rewardBtn:
loadTextureNormal(f)end end if c then if a._box_armature then a._box_armature:removeFromParentAndCleanup(true)a._box_armature
=nil end end end function boxHandler(a)g.moduleManager.open(g.panelNameConst.hunshiAltarRewardPanel,a._type)end function
_createEvents(a)local b={}b.Button_box=function()a:boxHandler()end return b end function createTabSound(a)local b={}b.
Button_box=g.soundConst.SOUND_UI_DIANJIBAOXIANG return b end _B(_M,"createInstance",239)end)_R(
"game/modules/hunshiAltar/item/HunshiAltarTreasuryItem",function()return function(...)module(...,seeall("ui.BaseUI"),package.
seeall)HunshiAltarTreasuryCell=require("game.modules.hunshiAltar.cell.HunshiAltarTreasuryCell")ListViewWithBaseCellAdapter=
require("ui.ListViewWithBaseCellAdapter")HunshiAltarProxy=require("game.modules.hunshiAltar.HunshiAltarProxy")function ctor(
self)super.ctor(self)self.proxy=HunshiAltarProxy:ins()local cbFun=function(ret)self:initLayout()self:initData()end self.proxy
:getTreasuryInfo(cbFun)self:addNoter()end function addNoter(self)regNotification("HunshiAltarTreasuryItem",self.resetListData
,self)g.mainData.legionCrossServerData:bindSetter("box_progress",self.resetListData,self)end function removeNoter(self
)removeNotification("HunshiAltarTreasuryItem",self)g.mainData.legionCrossServerData:unbindSetter("box_progress",self)end
function setRedResetFun(self,func)self.redFunc=func end function initLayout(self)self.panel=g.baseJsonUI:new(
"UI_hunshi_altar_treasury_content")self:addChild(self.panel)self.ListView_task_show=self.panel:getUIByName(
"ListView_task_show")self.Label_des_1=self.panel:getUIByName("ListView_task_show")for i=1,4 do self["Label_des_"..i]=self.
panel:getUIByName("Label_des_"..i)self["Image_des"..i]=self.panel:getUIByName("Image_des"..i)end self._listViewAdapter=
ListViewWithBaseCellAdapter:new()self._listViewAdapter:regUI(self.ListView_task_show,HunshiAltarTreasuryCell,127,5,1,635,0)
end function initData(self)self.dbConfigData=g.databaseManager.hunshiAltarTreasuryReader:getRowById(1)if self.dbConfigData
then for i=1,4 do self["Label_des_"..i]:setText(self.dbConfigData["des"..i])self["Image_des"..i]:setVisible(self.dbConfigData
["des"..i]~="")end else for i=1,4 do self["Label_des_"..i]:setText("")self["Image_des"..i]:setVisible(false)end end self:
resetListData()end function resetListData(self)local ids=g.databaseManager.hunshiAltarTreasuryReader:getAllIds()local
listDatas={}for k,v in ipairs(ids)do local row=g.databaseManager.hunshiAltarTreasuryReader:getRowById(v)if row then local
data={}data["rewardInfo"]=g.mainData.hunshiTreasuryData:getTreasuryInfo().rewardInfo[tostring(v)]data["rank"]=tonumber(g.
mainData.hunshiTreasuryData:getTreasuryInfo().rank)data["db"]=row listDatas[#listDatas+1]=data end end self:sortByPriority(
listDatas)self._listViewAdapter:resetData(listDatas)end function sortByPriority(self,list)local isGet=function(targetData)if
targetData["rewardInfo"]then return#targetData["rewardInfo"]>=targetData.db["people_num"]else return false end end table.
sort(list,function(target1,target2)local isGet1,isGet2=isGet(target1),isGet(target2)if isGet1~=isGet2 then if isGet2 then
return true end if isGet1 then return false end end if target1.db["id"]~=target2.db["id"]then return target1.db["id"]<target2
.db["id"]end end)end function dispose(self)self:removeNoter()self._listViewAdapter:dispose()end function createInstance(
options)return Layout:create()end end end,true)
