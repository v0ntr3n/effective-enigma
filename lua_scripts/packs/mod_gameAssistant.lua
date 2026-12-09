local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/gameAssistant/GameAssistantConsts",function(...)module(...,const)
CELL_LEFT=1 CELL_RIGHT=2 ASSISTANT_TASK_TYPE=1 ASSISTANT_PUTONG_FUBEN_TYPE=3 ASSISTANT_JIAOFEI_TYPE=2
ASSISTANT_LIANYU_FUBEN_TYPE=5 ASSISTANT_EMENG_FUBEN_TYPE=4 WORH_GAP={{134,10},{552,10},{390,0},{552,0},{552,0}}function
getCellWorhAndGap(a)return WORH_GAP[a][1],WORH_GAP[a][2]end ID_TYPE={[ASSISTANT_TASK_TYPE]=1,[ASSISTANT_JIAOFEI_TYPE]=7,[
ASSISTANT_LIANYU_FUBEN_TYPE]=3,[ASSISTANT_EMENG_FUBEN_TYPE]=4,[ASSISTANT_PUTONG_FUBEN_TYPE]=2}function getIdByType(a)return
ID_TYPE[a]end LOCAL_RESOURCE_FUNC_1=1 LOCAL_RESOURCE_FUNC_5=5 LOCAL_RESOURCE_FUNC_6=6 LOCAL_RESOURCE_FUNC_9=9
LOCAL_RESOURCE_FUNC_10=10 LOCAL_RESOURCE_FUNC_11=11 LOCAL_RESOURCE_FUNC_12=12 LOCAL_RESOURCE_FUNC_13=13 LOCAL_RESOURCE_FUNC_7
=7 LOCAL_RESOURCE_FUNC_8=8 LOCAL_RESOURCE_FUNC_3=3 LOCAL_RESOURCE_FUNC_4=4 end)_R(
"game/modules/gameAssistant/GameAssistantLogPanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=
require"ui.ListViewWithBaseCellAdapter"GameAssistantLogCell=_RM"gameAssistant.cell.GameAssistantLogCell"function getName(a)
return g.panelNameConst.GameAssistantLogPanel end function ctor(a,b,c)super.ctor(a,b)a:initPanel()a:setOutSideClose(true)end
function initPanel(a)a.panel=g.baseJsonUI:new"UI_game_assistant_log"a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:addWidget(a.panel)a.confirmBut=a.panel:getUIByName"Button_tab2"a.confirmBut:
enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a._listView=a.panel:getUIByName"ListView_reward"a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,134,5)a._listViewAdapter:regCellCreater(a.
_cellCreater,a)local b=g.mainData.gameAssistantData:getLogData()local c={}for d,e in pairs(b)do table.insert(c,e)end table.
sort(c,function(a,b)return(tonumber(a.id)or 0)<(tonumber(b.id)or 0)end)a._listViewAdapter:resetData(c)end function
_cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool"GameAssistantLogPanelCellType"if d~=nil then return d
end d=GameAssistantLogCell:new()d:setCellType"GameAssistantLogPanelCellType"return d end _B(_M,"createTabEvent",2449,
"createTabSound",533,"dispose",2941)end)_R("game/modules/gameAssistant/GameAssistantPanel",function(...)module(...,_SU
"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"TabButtonList=require"ui.TabButtonList"
EditBox=require"ui.EditBox"GameAssistantConsts=_RM"gameAssistant.GameAssistantConsts"TaskListItem=_RM
"gameAssistant.cell.GameAssistantTaskCell"JiaoFeiListItem=_RM"gameAssistant.cell.GameAssistantJiaoFeiCell"PuTongListItem=_RM
"gameAssistant.cell.GameAssistantPuTongCell"LianYuListItem=_RM"gameAssistant.cell.GameAssistantLianYuCell"EMengListItem=_RM
"gameAssistant.cell.GameAssistantEMengCell"GameAssistantProxy=_RM"gameAssistant.GameAssistantProxy"SoulGeneralProxy=_RM(
"soulGeneral.SoulGeneralProxy"):ins()proxy=_RM("copy.dailyCopy.DailyCopyProxy"):ins()function getName(a)return g.
panelNameConst.GameAssistantPanel end function ctor(a,b,c)super.ctor(a,b)a._proxy=GameAssistantProxy:ins()SoulGeneralProxy:
checkDataAvialable(function()a._proxy:checkDataAvialable(function()a._selectedType=nil a:initPanel()g.mainData.dailyCopyData:
checkAllDailyCopyData(function()local a=proxy:getAllDailyCopyDto()proxy:checkDataAvialable(function()g.mainData.dailyCopyData
:getDataFromServer(a[1].id)end)end)end)end)end function initPanel(a)a.panel=g.baseJsonUI:new"UI_game_assistant_main"a.panel:
addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(a.panel)a.runBut=a.panel:getUIByName
"Button_zhixing"a.allRunBut=a.panel:getUIByName"Button_quanbuzhixing"a.logBut=a.panel:getUIByName"Button_log"a.runBut:
enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a.allRunBut:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a.logBut:
enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.Image_Choose={}a.Image_Choose[GameAssistantConsts.ASSISTANT_TASK_TYPE]=a.
panel:getUIByName"Image_task"a.Image_Choose[GameAssistantConsts.ASSISTANT_PUTONG_FUBEN_TYPE]=a.panel:getUIByName
"Image_putongfuben"a.Image_Choose[GameAssistantConsts.ASSISTANT_JIAOFEI_TYPE]=a.panel:getUIByName"Image_explain"a.
Image_Choose[GameAssistantConsts.ASSISTANT_LIANYU_FUBEN_TYPE]=a.panel:getUIByName"Image_lianyu"a.Image_Choose[
GameAssistantConsts.ASSISTANT_EMENG_FUBEN_TYPE]=a.panel:getUIByName"Image_emeng"for b=1,#a.Image_Choose do a.Image_Choose[b]:
setVisible(false)end a.Button_Choose={}a.Button_Choose[GameAssistantConsts.ASSISTANT_TASK_TYPE]=a.panel:getUIByName
"Button_task"a.Button_Choose[GameAssistantConsts.ASSISTANT_PUTONG_FUBEN_TYPE]=a.panel:getUIByName"Button_putongfuben"a.
Button_Choose[GameAssistantConsts.ASSISTANT_JIAOFEI_TYPE]=a.panel:getUIByName"Button_jiaofei"a.Button_Choose[
GameAssistantConsts.ASSISTANT_LIANYU_FUBEN_TYPE]=a.panel:getUIByName"Button_lianyu"a.Button_Choose[GameAssistantConsts.
ASSISTANT_EMENG_FUBEN_TYPE]=a.panel:getUIByName"Button_emeng"a.Button_Choose[GameAssistantConsts.ASSISTANT_PUTONG_FUBEN_TYPE]
:setTouchEnabled(false)for c,d in pairs(a.Button_Choose)do local e=GameAssistantConsts.getIdByType(c)local f=g.
databaseManager.gameAssistantReader and g.databaseManager.gameAssistantReader:getRowById(e)if false and f and g.mainData.
userdata.level<f.lv_require then d:setVisible(false)end end a.Button_Choose[GameAssistantConsts.ASSISTANT_PUTONG_FUBEN_TYPE]:
setVisible(false)a._listView=a.panel:getUIByName"ListView_show"a._listViewAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewAdapter:regUI(a._listView,nil,134,10)a._selectedType=GameAssistantConsts.ASSISTANT_TASK_TYPE a.Image_Choose[a.
_selectedType]:setVisible(true)a._listViewAdapter:regCellCreater(a._cellCreater,a)a:resetListData()end function getListData(a
,b)local c=g.mainData.gameAssistantData:getAllInfoByIndex(b)if GameAssistantConsts.ASSISTANT_TASK_TYPE==b or
GameAssistantConsts.ASSISTANT_JIAOFEI_TYPE==b then local d=0 local e={}for f=1,#c do if d<f then local h={}if c[f]then table.
insert(h,c[f])d=f end if c[f+1]then table.insert(h,c[f+1])d=f+1 end table.insert(e,h)end end return e else return c end end
function _cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool"GameAssistantPanelCellType"if d~=nil then d:
dispose()d=nil end if a._selectedType==GameAssistantConsts.ASSISTANT_TASK_TYPE then d=TaskListItem:new()elseif a.
_selectedType==GameAssistantConsts.ASSISTANT_PUTONG_FUBEN_TYPE then d=PuTongListItem:new()elseif a._selectedType==
GameAssistantConsts.ASSISTANT_JIAOFEI_TYPE then d=JiaoFeiListItem:new()elseif a._selectedType==GameAssistantConsts.
ASSISTANT_LIANYU_FUBEN_TYPE then d=LianYuListItem:new()elseif a._selectedType==GameAssistantConsts.ASSISTANT_EMENG_FUBEN_TYPE
then d=EMengListItem:new()end d:setCellType"GameAssistantPanelCellType"return d end function changeType(a,b)if a.
_selectedType==b then return end local c=GameAssistantConsts.getIdByType(b)local d=g.databaseManager.gameAssistantReader and
g.databaseManager.gameAssistantReader:getRowById(c)if false and d and g.mainData.userdata.level<d.lv_require then local e=
lang"translate_2308"g.alertSuspend:showAlert(e)return end a.Image_Choose[a._selectedType]:setVisible(false)a.Image_Choose[b]:
setVisible(true)a._selectedType=b a:resetListData()end function resetListData(a)local b=a:getListData(a._selectedType)local c
,d=GameAssistantConsts.getCellWorhAndGap(a._selectedType)if a._listViewAdapter then a._listViewAdapter:dispose()end a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,c,d)a._listViewAdapter:
regCellCreater(a._cellCreater,a)a._listViewAdapter:resetData(b)end function createTabEvent(a)local b={}b.Button_close=
function()g.mainData.gameAssistantData:resetMoneyCost()a:close()end b.Button_task=function()a:changeType(GameAssistantConsts.
ASSISTANT_TASK_TYPE)end b.Button_jiaofei=function()a:changeType(GameAssistantConsts.ASSISTANT_JIAOFEI_TYPE)end b.
Button_putongfuben=function()a:changeType(GameAssistantConsts.ASSISTANT_PUTONG_FUBEN_TYPE)end b.Button_lianyu=function()a:
changeType(GameAssistantConsts.ASSISTANT_LIANYU_FUBEN_TYPE)end b.Button_emeng=function()a:changeType(GameAssistantConsts.
ASSISTANT_EMENG_FUBEN_TYPE)end b.Button_log=function()g.moduleManager.open(g.panelNameConst.GameAssistantLogPanel)end b.
Button_zhixing=function()if g.mainData.bagData:checkBagIsFull()then g.alertSuspend:showAlert(lang"translate_1569")end a.
_proxy:clickZhiXing(a._selectedType)end b.Button_quanbuzhixing=function()if g.mainData.bagData:checkBagIsFull()then g.
alertSuspend:showAlert(lang"translate_1569")return end a._proxy:clickQuanBuZhiXing()end b.Button_explain=function()g.
moduleManager.open(g.panelNameConst.introductionPanel,57)end return b end _B(_M,"createTabSound",533,"clear",221,"dispose",
2941)end)_R("game/modules/gameAssistant/GameAssistantProxy",function(...)module(...,_SC"BaseProxy",_PS)GameAssistantConsts=
_RM"gameAssistant.GameAssistantConsts"ManPVPProxy=_RM("legionBattle.map.man.ManPVPProxy"):ins()DailyCopyProxy=_RM(
"copy.dailyCopy.DailyCopyProxy"):ins()PillCopyProxy=_RM("pillCopy.PillCopyProxy"):ins()JointSkillCopyProxy=_RM(
"jointSkillCopy.JointSkillCopyProxy"):ins()goldShopProxy=_RM("shop.goldShop.GoldShopProxy"):ins()DiscoverProxy=_RM(
"discover.DiscoverProxy"):ins()GameAssistantData=g.mainData.gameAssistantData pillCopyData=g.mainData.pillCopyData
jointSkillCopyData=g.mainData.jointSkillCopyData _B(_M,"ins",951)function toString(a)return"GameAssistantProxy"end function
ctor(a)super.ctor(a)a.canSend=true end function essentialData(a)return{g.mainData.gameAssistantData}end _B(_M,"parseData",2)
function sendSetOpen(a,b,c,d)c=c and 1 or 0 g.network:sendMsg(g.netConst.CS_ASSISTANT_SETOPEN,function(e,f)a:receiveSetOpen(e
,b,c,d)end,{b,c},true)end function receiveSetOpen(a,b,c,d,e)if b=="ok"then d=d==1 and true or false GameAssistantData:
setCheckKaiInfo(c,d)if e then e()end end end function sendSetAuto(a,b,c,d)c=c and 1 or 0 g.network:sendMsg(g.netConst.
CS_ASSISTANT_SETAUTOUSE,function(e,f)a:receiveSetAuto(e,b,c,d)end,{b,c},true)end function receiveSetAuto(a,b,c,d,e)if b=="ok"
then d=d==1 and true or false GameAssistantData:setCheckAutoInfo(c,d)if e then e()end end end function clickZhiXing(a,b,c)
local d=GameAssistantData:getMoneyCostByType(b)if d and d.num and d.num>0 then local e=function()a:clickZhiXingButton(b,c)end
local f,h=d.num,d.cost if d.cost>g.mainData.userdata.gold then f,h=a:getNewData(f,b)end if f>0 then if b==GameAssistantConsts
.ASSISTANT_JIAOFEI_TYPE then DiscoverProxy:buyDiscoverTimes_Assistant(f,h,e)elseif b==GameAssistantConsts.
ASSISTANT_LIANYU_FUBEN_TYPE then PillCopyProxy:buyAttackTimes_Assistant(f,h,e)elseif b==GameAssistantConsts.
ASSISTANT_EMENG_FUBEN_TYPE then JointSkillCopyProxy:buyAttackTimes_Assistant(f,h,e)end else e()end else a:clickZhiXingButton(
b,c)end end function clickZhiXingButton(a,b,c)a.resetLog=true a.batch=GameAssistantData:getBatchNum()+1 local d={}local e=
GameAssistantData:getCheckForKaiInfo(b,c)local f=GameAssistantData:getFinishInfo()or{}for h,i in pairs(e)do local j=false for
k=1,#f do local l=f[k]if h==l then j=true break end end if not j then i.id=h table.insert(d,i)end end a._data=d local m=1 if
next(a._data)then a:sendRunData(m)else local n=lang"translate_2309"g.alertSuspend:showAlert(n)end end function sendRunData(a,
b)local c=#a._data local d=a._data[b]if b<=c then local e=a:getOtherParam(d.id)a.param=e if not e then a:sendRunData(b+1)else
a:sendCircleData(d,b,1)end else if not a.resetLog then g.moduleManager.open(g.panelNameConst.GameAssistantLogPanel)else local
f=lang"translate_2309"g.alertSuspend:showAlert(f)end end end function sendCircleData(a,b,c,d)local e=#a.param if d<=e then
local f=a.param[d]if a.param.cost and a.param.cost[2]>0 then goldShopProxy:shopUse(a.param.cost[1],a.param.cost[2],function()
g.network:sendMsg(g.netConst.CS_ASSISTANT_RUNASSIST,function(e,g)a:onReceiveZhiXingData(e,b,f,c,d+1)end,{b.id,a.batch,f},true
)end)else g.network:sendMsg(g.netConst.CS_ASSISTANT_RUNASSIST,function(e,g)a:onReceiveZhiXingData(e,b,f,c,d+1)end,{b.id,a.
batch,f},true)end else a:sendRunData(c+1)end end function onReceiveZhiXingData(a,b,c,d,e,f)if not next(c)then return end if a
.resetLog then a.resetLog=false GameAssistantData:setLogData{}local h=GameAssistantData:getBatchNum()GameAssistantData:
setBatchNum(h+1)end b.log.last_num=b.log.num local i={[c.id]=b.log}GameAssistantData:handleDataCopy(i)local j=
GameAssistantData:getLogData()GameAssistantData:addLogData(i)j=GameAssistantData:getLogData()GameAssistantData:
addAssistInfoTotalNumById(c.id,b.log.num)local k=(i and i[c.id])or(b and b.log)if k and k.va_reward and k.va_reward.
totalreward then g.rewardManager:addRewardsByFixTb(k.va_reward.totalreward,false)end if b.cost and b.cost.reward_type then
for l,m in pairs(b.cost.reward_type)do g.costManager:spend(m)end end a:handleLocalResource(c.id,b,d)a:sendCircleData(c,e,f)
end function handleLocalResource(a,b,c,d)g.gameAssistantManager:run(b,c,d)end function getOtherParam(a,b)local c=g.
databaseManager.gameAssistantReader:getRowById(b)local d if b==13 then local e={}local f=g.mainData.friendData:
getPresentData()for h,i in ipairs(g.mainData.friendData:getFriendDataList())do if i.isPresent~=1 then local j=1 for k=1,#f do
if f[k]==i.uid then j=0 break end end if j==1 then table.insert(e,i.uid)end end end local l if next(e)then l={uidArr=e}end
return{l}elseif b==12 then local m=g.mainData.raffleData:getPrimaryFreeNum()return m>0 and{{}}or nil elseif b==11 then local
n=g.mainData.preySpiritData:getLessFreeNum()return n>0 and{{exploreNums=n}}or nil elseif b==10 then local o=ManPVPProxy:
getQuickSweepGroup()if not o then return nil end local p={}for q,r in pairs(o)do local s={}s.pidserverid=r table.insert(p,s)
end return p elseif b==9 then local t=g.mainData.soulGeneralData:getLastfreeAttackNum()return t>0 and{{id=g.mainData.
soulGeneralData.current_id}}or nil elseif b==6 then return{{num=c.complete_data}}elseif b==5 then return{{num=c.complete_data
}}elseif b==1 then local u=DailyCopyProxy:checkIsSweep()return u and{{}}or nil elseif b==8 then local v=g.mainData.
discoverData:getEliteAttackTimes()local w=GameAssistantData:getConfigById(b)if v>0 and(w.layer~="layer")then w.num=v return{w
}else return nil end elseif b==7 then local x=g.databaseManager.discoverConfigReader:getDiscoverConfig()local y=x.min_cost if
not next(GameAssistantData:getConfigById(b))then return nil else local z=GameAssistantData:getConfigById(b)local A=
GameAssistantData:getCheckAutoInfo(b)if A then local B=a:getItemById(22202)local C=g.mainData.bagData:getNumByTempId(B.
itemData.templateId)if C==0 and g.mainData.userdata:getEnergy()<=y then return nil else return{z,cost={B.itemData.templateId,
C}}end else if g.mainData.userdata:getEnergy()<=y then return nil else return{z}end end end elseif b==4 then local D=
GameAssistantData:getConfigById(b).strongh local E=JointSkillCopyProxy:getLeftAttackTimes()local F=g.databaseManager.
copyReader:getCopyInfoById(D)local G=GameAssistantData:getConfigById(b)local H=a:getItemById(22102)local I=g.mainData.bagData
:getNumByTempId(H.itemData.templateId)local J=H.itemData.dbItem.count local K=GameAssistantData:getCheckAutoInfo(b)local L,M=
a:totalCostNum(K,E,F.executionSpendSuccess,g.mainData.userdata:getExecution(),I,J)G.num=L return G.num>0 and{G,cost={H.
itemData.templateId,M}}or nil elseif b==3 then local N=GameAssistantData:getConfigById(b).strongh local O=PillCopyProxy:
getLeftAttackTimes()local P=g.databaseManager.copyReader:getCopyInfoById(N)local Q=GameAssistantData:getConfigById(b)local R=
a:getItemById(22102)local S=g.mainData.bagData:getNumByTempId(R.itemData.templateId)local T=R.itemData.dbItem.count local U=
GameAssistantData:getCheckAutoInfo(b)local V,W=a:totalCostNum(U,O,P.executionSpendSuccess,g.mainData.userdata:getExecution(),
S,T)Q.num=V return Q.num>0 and{Q,cost={R.itemData.templateId,W}}or nil end end function getItemById(a,b)local c for d,e in
pairs(g.mainData.shopGoldData.shopItemsMap)do if e.itemData.templateId==b then c=e break end end return c end function
totalCostNum(a,b,c,d,e,f,g)local h=c*d if not b then if e>=h then return c,0 else return math.floor(e/d),0 end else if e>=h
then return c,0 else for i=1,f do local j=e+i*g if j>=h then return c,i end if i==f then local k=math.floor(j/d)return k,f
end end end end end function clickQuanBuZhiXingButton(a)a:clickZhiXingButton(nil,true)end function clickQuanBuZhiXing(a)a:
clickQuanBuZhiXingButton()end function getCostHandler(a,b,c)if c==GameAssistantConsts.ASSISTANT_LIANYU_FUBEN_TYPE then local
d=g.mainData.userdata.currentConfig.pillCopy_buyCost local e=pillCopyData.buy_num local f=0 for h=1,b do f=f+g.util.getYByX(d
,e+h)[2]end return f elseif c==GameAssistantConsts.ASSISTANT_EMENG_FUBEN_TYPE then local i=g.mainData.userdata.currentConfig.
jointSkillCopy_buyCost local j=jointSkillCopyData.buy_num local k=0 for l=1,b do k=k+g.util.getYByX(i,j+l)[2]end return k
elseif c==GameAssistantConsts.ASSISTANT_JIAOFEI_TYPE then local m=0 m=DiscoverProxy:getCurrentBuyPrice(b)return m end end
function getNewData(a,b,c)for d=b,0,-1 do if d==0 then return 0,0 end if a:getCostHandler(d,c)<g.mainData.userdata.gold then
return d,a:getCostHandler(d,c)end end end end)_R("game/modules/gameAssistant/cell/DropItemCell_Assistant",function(...
)module(...,_SU"BaseListViewCell",_PS)function setData(a,b,c)a:initLayout()local d=g.priceIconFactory:createIconByTable(b,g.
priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a:addChild(d)
super.setData(a,b,c)end _B(_M,"initLayout",212)end)_R("game/modules/gameAssistant/cell/GameAssistantEMengCell",function(...
)module(...,_SU"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"GameAssistantHeadCell=_RM"gameAssistant.cell.GameAssistantHeadCell"
JointSkillCopyProxy=_RM"jointSkillCopy.JointSkillCopyProxy"jointSkillCopyStronghProxy=_RM(
"jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()DropItemCell=_RM"copy.common.DropItemCell_noName"GameAssistantProxy
=_RM"gameAssistant.GameAssistantProxy"GameAssistantConsts=_RM"gameAssistant.GameAssistantConsts"jointSkillCopyData=g.mainData
.jointSkillCopyData function ctor(a,b)super.ctor(a,b)a.proxy=JointSkillCopyProxy:ins()a._proxy=GameAssistantProxy:ins()a.
panel=g.baseJsonUI:new"UI_game_assistant_lianyu"a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:addChild(a.panel)a.checkImage=a.panel:getUIByName"Image_selection1"a.img_set_l=a.panel:getUIByName
"Image_set_left"a.img_set_r=a.panel:getUIByName"Image_set_right"a._chapterLbl=a.panel:getUIByName"Label_filtrateDes"a.title_1
=a.panel:getUIByName"Label_title1"a.label_noShow=a.panel:getUIByName"Label_noShow"a._moneylabel=a.panel:getUIByName
"Label_num"a._labelCostNum=a.panel:getUIByName"Label_costNum"local c=g.mainData.gameAssistantData:getMoneyCostByType(
GameAssistantConsts.ASSISTANT_EMENG_FUBEN_TYPE)if c and c.num then a._money=c.num else a._money=0 end a:setCostNum()a.
_listView=a.panel:getUIByName"ListView_show"a._drop_adapter=ListViewWithBaseCellAdapter:new()a._drop_adapter:regUI(a.panel:
getUIByName"ListView_reward",DropItemCell,90,5)end function addNoter(a)if not hasNotification(g.noteConst.
NOTE_GAME_ASSISTANT_FILT_EM,a)then regNotification(g.noteConst.NOTE_GAME_ASSISTANT_FILT_EM,a.updateCopyList,a)end if not
hasNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_EM,a)then regNotification(g.noteConst.
NOTE_GAME_ASSISTANT_RESET_COST_EM,a.resetCostNum,a)end end function removeNoter(a)if hasNotification(g.noteConst.
NOTE_GAME_ASSISTANT_FILT_EM,a)then removeNotification(g.noteConst.NOTE_GAME_ASSISTANT_FILT_EM,a)end if hasNotification(g.
noteConst.NOTE_GAME_ASSISTANT_RESET_COST_EM,a)then removeNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_EM,a)end end
_B(_M,"resetCostNum",784,"clearData",167)function updateCopyList(a,b)local c=b.data.data a.chapterId=c local d=b.data.
selectedIndex if d then a._selectedIndex=b.data.selectedIndex else for e,f in pairs(a.arr)do if c==f:getData().id then a.
_selectedIndex=e end end end a._chapterDto=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(c)if a.
_chapterDto then a._chapterLbl:setText(a._chapterDto.chapterName)end jointSkillCopyStronghProxy:setChapterId(c)local h=
function()local b=jointSkillCopyStronghProxy:getAllShowStronghIds(c)or{}a._listViewAdapter=ListViewWithBaseCellAdapter:new()a
._listViewAdapter:regUI(a._listView,nil,82,5)a._listViewAdapter:regCellCreater(a._cellCreater,a)local d={}for e,f in pairs(b)
do local h=jointSkillCopyStronghProxy:getStarNumByStronghId(c,f)if h>=3 then local i={}i.chapterId=c i.copyId=f table.insert(
d,i)end end if not next(d)then a.label_noShow:setVisible(true)a._listViewAdapter:resetData{}a._drop_adapter:resetData{}return
end a.label_noShow:setVisible(false)a._listViewAdapter:resetData(d)local j=g.mainData.gameAssistantData:getConfigById(a.
__data.id)or{}local k=1 if j.copyId==a.chapterId then for l=1,#d do if d[l].copyId==j.strongh then k=l end end end a.
_listViewAdapter:selectedIndex(k)a._copyId=d[k].copyId g.mainData.gameAssistantData:setConfigById(a.__data.id,{copyId=a.
chapterId,strongh=a._copyId})a:setRewardList()end if jointSkillCopyStronghProxy:getStronghInfoByChapter(c)then h()else
jointSkillCopyStronghProxy:checkDataAvialable(function()h()end)end end function setData(a,b)a:addNoter()a.__data=b a:
updateKaiButton()a:updateCheckButton()local c=a.proxy:getChapterIds()local d=1 a.arr={}local e=#c for f,h in ipairs(c)do
local i=ListViewUnfixedWidthDto:new()i:setData{id=h.id,isLast=(f==e)}a.arr[f]=i if a.proxy:checkChapterCanAttack(h.id)then d=
f end end local j=g.mainData.gameAssistantData:getConfigById(a.__data.id)or{}local k if j.copyId then k=j.copyId elseif a.arr
[d]then k=tonumber(a.arr[d]:getData().id)end if k then a:updateCopyList{data={data=k,selectedIndex=d}}end end _B(_M,
"setRewardList",4702,"groupDropTb",4807)function _cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool
"GameAssistantHeadEmCellType"if d~=nil then return d end d=GameAssistantHeadCell:new()d:setCellType
"GameAssistantHeadEmCellType"d.onButtonCallback=function(b,c)a:refreshCopyData(b,c)end return d end _B(_M,"refreshCopyData",
5401,"clickKaiButton",6201)function updateKaiButton(a,b)a.img_set_l:setVisible(g.mainData.gameAssistantData:getCheckKaiInfo(a
.__data.id))a.img_set_r:setVisible(not g.mainData.gameAssistantData:getCheckKaiInfo(a.__data.id))if g.mainData.
gameAssistantData:getCheckKaiInfo(a.__data.id)then a.title_1:setText(lang"translate_2313")else a.title_1:setText(lang
"translate_2314")end end _B(_M,"clickCheckButton",5056,"updateCheckButton",2857,"reduceBut",3327)function addBut(a)local b=a.
_money+1 local c=g.databaseManager.vipReader local d=g.mainData.userdata.vip local e=c:getValueByVipAndKey(d,
"jointSkillCopy_times_buy_max")local f=c:getMaxVipLevel()local h=e-jointSkillCopyData.buy_num if h<=0 then else local i=g.
mainData.userdata.currentConfig.jointSkillCopy_limitNum-jointSkillCopyData:getLeftAttackTimes()if i>0 then if i>h then i=h
end if b<=i then if a:getCostHandler(b)<=g.mainData.userdata.gold then a._money=b else g.moduleManager.open(g.panelNameConst.
vipPanel)end else end else end end a:setCostNum()end function getCostHandler(a,b)local c=a._proxy:getCostHandler(b,
GameAssistantConsts.ASSISTANT_EMENG_FUBEN_TYPE)return c end function setCostNum(a)local b=a:getCostHandler(a._money)a.
_moneylabel:setText(a._money)a._labelCostNum:setText(b)g.mainData.gameAssistantData:setMoneyCostByType(GameAssistantConsts.
ASSISTANT_EMENG_FUBEN_TYPE,a._money,b)end function createTabEvent(a)local b={}b.Button_filtrate=function()local b=4 local c=g
.mainData.gameAssistantData:getConfigById(b)if c and c.copyId then g.moduleManager.open(g.panelNameConst.
GameAssistantFiltrateEmPanel,{selectIndex=a._selectedIndex})else local d=lang"translate_2316"g.alertSuspend:showAlert(d)end
end b.Panel_touch=function()a:clickKaiButton()end b.Button_option2=function()a:clickCheckButton()end b.Button_reduce=function
()a:reduceBut()end b.Button_add=function()a:addBut()end return b end _B(_M,"createTabSound",533,"dispose",167)end)_R(
"game/modules/gameAssistant/cell/GameAssistantHeadCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(a,b)
super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_game_assistant_head")a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:addChild(a.panel)a._labelName=a.panel:getUIByName("Label_name")a.img_icon=a.panel:
getUIByName("Image_kuang")a.Image_selection=a.panel:getUIByName("Image_selection")a.img_icon:setTouchEnabled(true)end
function setData(a,b,c)a.Image_selection:setVisible(false)a._index=c a._data=b local d=b.copyId a._dto=g.databaseManager.
copyReader:getCopyInfoById(d)a._labelName:setText(a._dto.name)a:clearIcon()a.icon=ImageView:create()a.icon:
ignoreContentAdaptWithSize(false)a.icon:setSize(CCSize(80,80))a.img_icon:addChild(a.icon)local e=string.format("%s%s.png",g.
resPathConst.Icon,a._dto["stronghHead"])a.icon:loadTexture(e)end _B(_M,"clearIcon",2246,"createTabEvent",3498,
"createTabSound",533)function setSelected(a)a.Image_selection:setVisible(true)a.img_icon:setTouchEnabled(false)end function
cancelSelected(a)a.Image_selection:setVisible(false)a.img_icon:setTouchEnabled(true)end end)_R(
"game/modules/gameAssistant/cell/GameAssistantJiaoFeiCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"GameAssistantHeadCell=_RM
"gameAssistant.cell.GameAssistantHeadCell"GameAssistantJiaoFeiSlCell=_RM"gameAssistant.cell.GameAssistantJiaoFeiSlCell"
DiscoverEliteRewardCell=_RM"discover.elite.DiscoverEliteRewardCell"ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
DiscoverProxy=_RM"discover.DiscoverProxy"GameAssistantProxy=_RM"gameAssistant.GameAssistantProxy"GameAssistantConsts=_RM
"gameAssistant.GameAssistantConsts"function ctor(a,b)super.ctor(a,b)a:addNoter()a.proxy=DiscoverProxy:ins()a._proxy=
GameAssistantProxy:ins()a.panel=g.baseJsonUI:new"UI_game_assistant_jiaofei"a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:addChild(a.panel)a.img_set_l=a.panel:getUIByName"Image_set_left"a.img_set_r=a.
panel:getUIByName"Image_set_right"a.checkImage=a.panel:getUIByName"Image_selection1"a.reduceBtn=a.panel:getUIByName
"Button_reduce"a.addBtn=a.panel:getUIByName"Button_add"a._listView=a.panel:getUIByName"ListView_show"a.listview_reward=a.
panel:getUIByName"ListView_reward"a._chapterLbl=a.panel:getUIByName"Label_filtrateDes"a._label_title=a.panel:getUIByName
"Label_title1"a._moneylabel=a.panel:getUIByName"Label_num"a._labelCostNum=a.panel:getUIByName"Label_costNum"local c=g.
mainData.gameAssistantData:getMoneyCostByType(GameAssistantConsts.ASSISTANT_JIAOFEI_TYPE)if c and c.num then a._money=c.num
else a._money=0 end a:setCostNum()a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()a._listViewRewardAdapter:regUI(a.
listview_reward,DiscoverEliteRewardCell,70,0,0,70,0)end function addNoter(a)if not hasNotification(g.noteConst.
NOTE_GAME_ASSISTANT_FILT_JF,a)then regNotification(g.noteConst.NOTE_GAME_ASSISTANT_FILT_JF,a.updateCopyList,a)end if not
hasNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_JF,a)then regNotification(g.noteConst.
NOTE_GAME_ASSISTANT_RESET_COST_JF,a.resetCostNum,a)end end function removeNoter(a)if hasNotification(g.noteConst.
NOTE_GAME_ASSISTANT_FILT_JF,a)then removeNotification(g.noteConst.NOTE_GAME_ASSISTANT_FILT_JF,a)end if hasNotification(g.
noteConst.NOTE_GAME_ASSISTANT_RESET_COST_JF,a)then removeNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_JF,a)end end
_B(_M,"resetCostNum",784,"clearData",167)function setData(a,b)a:addNoter()a.__data=b[1]a.__data2=b[2]a:updateKaiButton()a:
updateCheckButton()local c=a.proxy:getCanDiscoverId()a.arr={}local d=#c local e=1 for f,h in ipairs(c)do local i=a.proxy:
checkCanAttackById(h)local j=g.mainData.discoverData:getIsPassById(h)if i and j then local k=ListViewUnfixedWidthDto:new()k:
setData{id=h,isLast=(f==d)}a.arr[f]=k e=f end end local l=a.arr[e]local m=g.mainData.gameAssistantData:getConfigById(a.__data
.id)local n=require"game.modules.discover.attack.DiscoverAttackProxy":ins()local o=n._discover_id or a.proxy:getDiscoverId()
local p if o and a.proxy:checkCanAttackById(o)and g.mainData.discoverData:getIsPassById(o)then p=o elseif m.cityId then p=m.
cityId elseif l then p=tonumber(l:getData().id)else p=c[1]or g.databaseManager.discoverChooseReader:getFisrtChapterId()end a:
updateCopyList{data={data=p,selectedIndex=e}}end function updateCopyList(a,b)local c=b.data.data local d=b.data.selectedIndex
if d then a._selectedIndex=b.data.selectedIndex else for e,f in pairs(a.arr)do if c==f:getData().id then a._selectedIndex=e
end end end local h={cityId=c}g.mainData.gameAssistantData:setConfigById(a.__data.id,h)local i=c and g.databaseManager.
discoverChooseReader:getChooseDisoverByID(c)if i then a._chapterLbl:setText(i.chapter.." "..i.name)end a._listViewHeroAdapter
=ListViewWithBaseCellAdapter:new()a._listViewHeroAdapter:regUI(a._listView,nil,100,5,0,110,0)a._listViewHeroAdapter:
regCellCreater(a._cellCreater,a)local j=a.proxy:getEliteData()for k=#j,1,-1 do if not j[k].isActivate or not j[k].isOpen then
table.remove(j,k)else if not j[k].isPass and not j[k].isCurrent then table.remove(j,k)end end end table.remove(j,#j)local l={
}if next(j)then for m=#j,1,-1 do table.insert(l,j[m])end else g.mainData.gameAssistantData:setConfigById(a.__data2.id,{layer=
"layer"})a._listViewHeroAdapter:resetData{}a._listViewRewardAdapter:resetData{}return end a._listViewHeroAdapter:resetData(l)
local n=g.mainData.gameAssistantData:getConfigById(a.__data2.id)local o=1 for p,q in pairs(l)do if q.dbItem.id==n.layer then
o=p break end end a:refreshCopyData(o,l[o])end function _cellCreater(a,b,c)local d=a._listViewHeroAdapter:
getCellByCellTypeFromPool"GameAssistantJiaoFeiSlCellType"if d~=nil then return d end d=GameAssistantJiaoFeiSlCell:new()d:
setCellType"GameAssistantJiaoFeiSlCellType"d.onButtonCallback=function(b,c)a:refreshCopyData(b,c)end return d end function
refreshCopyData(a,b,c)a._listViewHeroAdapter:selectedIndex(b)a._listViewHeroAdapter:jumpToIndex(b)a:setRewardList(c)end
function setRewardList(a,b)g.mainData.gameAssistantData:setConfigById(a.__data2.id,{layer=b.dbItem.id})a.
_listViewRewardAdapter:resetData(b.dbItem.reward)end function clickKaiButton(a)local b=g.mainData.gameAssistantData:
getCheckKaiInfo(a.__data.id)local c=function()a:updateKaiButton()local b=function()end local c=g.mainData.gameAssistantData:
getCheckKaiInfo(a.__data.id)a._proxy:sendSetOpen(a.__data2.id,c,b)end a._proxy:sendSetOpen(a.__data.id,not b,c)end function
updateKaiButton(a)a.img_set_l:setVisible(g.mainData.gameAssistantData:getCheckKaiInfo(a.__data.id))a.img_set_r:setVisible(not
g.mainData.gameAssistantData:getCheckKaiInfo(a.__data.id))if g.mainData.gameAssistantData:getCheckKaiInfo(a.__data.id)then a.
_label_title:setText(lang"translate_2313")else a._label_title:setText(lang"translate_2314")end end _B(_M,"clickCheckButton",
5056,"updateCheckButton",2857,"reduceBut",3327)function addBut(a)local b=a._money+1 if b<=a.proxy:getCanBuyTimes()then if a:
getCostHandler(b)<=g.mainData.userdata.gold then a._money=b else g.moduleManager.open(g.panelNameConst.vipPanel)end else
local c=lang"translate_2317"end a:setCostNum()end function setCostNum(a)local b=a.proxy:getCurrentBuyPrice(a._money)a.
_moneylabel:setText(a._money)a._labelCostNum:setText(b)g.mainData.gameAssistantData:setMoneyCostByType(GameAssistantConsts.
ASSISTANT_JIAOFEI_TYPE,a._money,b)end function getCostHandler(a,b)local c=a._proxy:getCostHandler(b,GameAssistantConsts.
ASSISTANT_JIAOFEI_TYPE)return c end function createTabEvent(a)local b={}b.Button_filtrate=function()local b=7 local c=g.
mainData.gameAssistantData:getConfigById(b)if c and c.cityId then g.moduleManager.open(g.panelNameConst.
GameAssistantFiltrateJfPanel,{selectIndex=a._selectedIndex})else local d=lang"translate_2316"g.alertSuspend:showAlert(d)end
end b.Panel_touch=function()a:clickKaiButton()end b.Button_option2=function()a:clickCheckButton()end b.Button_reduce=function
()a:reduceBut()end b.Button_add=function()a:addBut()end return b end _B(_M,"createTabSound",533,"dispose",167)end)_R(
"game/modules/gameAssistant/cell/GameAssistantJiaoFeiSlCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(
a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_game_assistant_head")a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:addChild(a.panel)a.img_choose=a.panel:getUIByName("Image_selection")a.img_choose:
setZOrder(1)a.lb_name=a.panel:getUIByName("Label_name")a.img_icon=a.panel:getUIByName("Image_kuang")a:setSize(a.panel:
getSize())a.img_icon:setTouchEnabled(true)end _B(_M,"setData",3635)function setStatus(a)a.img_choose:setVisible(false)a.
lb_name:setText(a._data.name)a.lb_name:setColor(ccc3(0xfe,0xe5,0xb7))a:addItemIcon(a._data.dbItem.hero_id)g.util:shader(a.
img_icon,0,true)if a._data.isActivate==true then if a._data.isOpen==true then else a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))g.
util:shader(a.img_icon,1,true)end else a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))g.util:shader(a.img_icon,1,true)end end
function addItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b,1,g.
priceTypeConst.TYPE_5)a.itemIcon:setAnchorPoint(ccp(0.5,0.5))a.itemIcon:setScale(0.8)a.img_icon:addChild(a.itemIcon)else a.
itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil a:addItemIcon(b)end end _B(_M,"createTabEvent",3498,"createTabSound",
533)function setSelected(a)a.img_choose:setVisible(true)a.img_icon:setTouchEnabled(false)end function cancelSelected(a)a.
img_choose:setVisible(false)a.img_icon:setTouchEnabled(true)end _B(_M,"dispose",224)end)_R(
"game/modules/gameAssistant/cell/GameAssistantLianYuCell",function(...)module(...,_SU"BaseListViewCell",_PS)PillCopyProxy=_RM
"pillCopy.PillCopyProxy"pillCopyStronghProxy=_RM("pillCopy.strongh.PillCopyStronghProxy"):ins()GameAssistantProxy=_RM
"gameAssistant.GameAssistantProxy"ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"GameAssistantHeadCell=_RM"gameAssistant.cell.GameAssistantHeadCell"DropItemCell=_RM
"copy.common.DropItemCell_noName"GameAssistantConsts=_RM"gameAssistant.GameAssistantConsts"pillCopyData=g.mainData.
pillCopyData function ctor(a,b)super.ctor(a,b)a._proxy=GameAssistantProxy:ins()a.pillProxy=PillCopyProxy:ins()a.panel=g.
baseJsonUI:new"UI_game_assistant_lianyu"a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addChild(a.panel)a.checkImage=a.panel:getUIByName"Image_selection1"a.img_set_l=a.panel:getUIByName"Image_set_left"a.
img_set_r=a.panel:getUIByName"Image_set_right"a._chapterLbl=a.panel:getUIByName"Label_filtrateDes"a._label_title=a.panel:
getUIByName"Label_title1"a.label_noShow=a.panel:getUIByName"Label_noShow"a._moneylabel=a.panel:getUIByName"Label_num"a.
_labelCostNum=a.panel:getUIByName"Label_costNum"local c=g.mainData.gameAssistantData:getMoneyCostByType(GameAssistantConsts.
ASSISTANT_LIANYU_FUBEN_TYPE)if c and c.num then a._money=c.num else a._money=0 end a:setCostNum()a._drop_adapter=
ListViewWithBaseCellAdapter:new()a._drop_adapter:regUI(a.panel:getUIByName"ListView_reward",DropItemCell,90,5)end function
addNoter(a)if not hasNotification(g.noteConst.NOTE_GAME_ASSISTANT_FILT_LY,a)then regNotification(g.noteConst.
NOTE_GAME_ASSISTANT_FILT_LY,a.updateCopyList,a)end if not hasNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_LY,a)
then regNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_LY,a.resetCostNum,a)end end function removeNoter(a)if
hasNotification(g.noteConst.NOTE_GAME_ASSISTANT_FILT_LY,a)then removeNotification(g.noteConst.NOTE_GAME_ASSISTANT_FILT_LY,a)
end if hasNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_LY,a)then removeNotification(g.noteConst.
NOTE_GAME_ASSISTANT_RESET_COST_LY,a)end end _B(_M,"resetCostNum",784,"clearData",167)function updateCopyList(a,b)local c=b.
data.data a.chapterId=c local d=b.data.selectedIndex if d then a._selectedIndex=b.data.selectedIndex else for e,f in pairs(a.
arr)do if c==f:getData().id then a._selectedIndex=e end end end a._chapterDto=g.databaseManager.pillCopyChapterReader:
getCopyChapterInfoById(c)if a._chapterDto then a._chapterLbl:setText(a._chapterDto.chapterName)end pillCopyStronghProxy:
setChapterId(c)local h=function()local b=pillCopyStronghProxy:getAllShowStronghIds(c)or{}a._listView=a.panel:getUIByName
"ListView_show"a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,82,5)a.
_listViewAdapter:regCellCreater(a._cellCreater,a)local d={}for e,f in pairs(b)do local h=pillCopyStronghProxy:
getStarNumByStronghId(c,f)if h>=3 then local i={}i.chapterId=c i.copyId=f table.insert(d,i)end end if not next(d)then a.
label_noShow:setVisible(true)a._listViewAdapter:resetData{}a._drop_adapter:resetData{}return end a.label_noShow:setVisible(
false)a._listViewAdapter:resetData(d)local j=g.mainData.gameAssistantData:getConfigById(a.__data.id)local k=1 if j.copyId==a.
chapterId then for l=1,#d do if d[l].copyId==j.strongh then k=l end end end a._listViewAdapter:selectedIndex(k)a._copyId=d[k]
.copyId g.mainData.gameAssistantData:setConfigById(a.__data.id,{copyId=a.chapterId,strongh=a._copyId})a:setRewardList()end if
pillCopyStronghProxy:getStronghInfoByChapter(c)then h()else pillCopyStronghProxy:checkDataAvialable(function()h()end)end end
function setData(a,b)a:addNoter()a.__data=b a:updateKaiButton()a:updateCheckButton()local c=a.pillProxy:getChapterIds()local
d=1 a.arr={}local e=#c for f,h in ipairs(c)do local i=ListViewUnfixedWidthDto:new()i:setData{id=h.id,isLast=(f==e)}a.arr[f]=i
if a.pillProxy:checkChapterCanAttack(h.id)then d=f end end local j=g.mainData.gameAssistantData:getConfigById(a.__data.id)or{
}local k if j.copyId then k=j.copyId elseif a.arr[d]then local l=a.arr[d]k=tonumber(l:getData().id)end if k then a:
updateCopyList{data={data=k,selectedIndex=d}}end end _B(_M,"setRewardList",4702,"groupDropTb",4807)function _cellCreater(a,b,
c)local d=a._listViewAdapter:getCellByCellTypeFromPool"GameAssistantHeadLyCellType"if d~=nil then return d end d=
GameAssistantHeadCell:new()d:setCellType"GameAssistantHeadLyCellType"d.onButtonCallback=function(b,c)a:refreshCopyData(b,c)
end return d end _B(_M,"refreshCopyData",5401,"clickKaiButton",6201)function updateKaiButton(a,b)a.img_set_l:setVisible(g.
mainData.gameAssistantData:getCheckKaiInfo(a.__data.id))a.img_set_r:setVisible(not g.mainData.gameAssistantData:
getCheckKaiInfo(a.__data.id))if g.mainData.gameAssistantData:getCheckKaiInfo(a.__data.id)then a._label_title:setText(lang
"translate_2313")else a._label_title:setText(lang"translate_2314")end end _B(_M,"clickCheckButton",5056,"updateCheckButton",
2857,"reduceBut",3327)function addBut(a)local b=a._money+1 local c=g.databaseManager.vipReader local d=g.mainData.userdata.
vip local e=c:getValueByVipAndKey(d,"pillCopy_times_buy_max")local f=c:getMaxVipLevel()local h=e-pillCopyData.buy_num if h<=0
then else local i=g.mainData.userdata.currentConfig.pillCopy_limitNum-pillCopyData:getLeftAttackTimes()if i>0 then if i>h
then i=h end if b<=i then if a:getCostHandler(b)<=g.mainData.userdata.gold then a._money=b else g.moduleManager.open(g.
panelNameConst.vipPanel)end else end else end end a:setCostNum()end function getCostHandler(a,b)local c=a._proxy:
getCostHandler(b,GameAssistantConsts.ASSISTANT_LIANYU_FUBEN_TYPE)return c end function setCostNum(a)local b=a:getCostHandler(
a._money)a._moneylabel:setText(a._money)a._labelCostNum:setText(b)g.mainData.gameAssistantData:setMoneyCostByType(
GameAssistantConsts.ASSISTANT_LIANYU_FUBEN_TYPE,a._money,b)end function createTabEvent(a)local b={}b.Button_filtrate=function
()local b=3 local c=g.mainData.gameAssistantData:getConfigById(b)if c and c.copyId then g.moduleManager.open(g.panelNameConst
.GameAssistantFiltrateLyPanel,{selectIndex=a._selectedIndex})else local d=lang"translate_2316"g.alertSuspend:showAlert(d)end
end b.Panel_touch=function()a:clickKaiButton()end b.Button_option2=function()a:clickCheckButton()end b.Button_reduce=function
()a:reduceBut()end b.Button_add=function()a:addBut()end return b end _B(_M,"createTabSound",533)function dispose(a)if a.
_drop_adapter then a._drop_adapter:dispose()end a._drop_adapter=nil a:removeNoter()end end)_R(
"game/modules/gameAssistant/cell/GameAssistantLogCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DropItemCell=_RM"gameAssistant.cell.DropItemCell_Assistant"
function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_game_assistant_logCell")a:addChild(a.panel)a._noRewardLabel=a.
panel:getUIByName("Label_noReward")a._titleLabel=a.panel:getUIByName("Label_title")a._desLabel=a.panel:getUIByName(
"Label_des")a._drop_adapter=ListViewWithBaseCellAdapter:new()a._drop_adapter:regUI(a.panel:getUIByName("ListView_show"),
DropItemCell,70,5)end function setData(a,b,c)print("GameAssistantLogCell",g.util:tableToString(b))a._noRewardLabel:
setVisible(false)if b.va_reward.totalreward then a._drop_adapter:resetData(b.va_reward.totalreward)else a._drop_adapter:
resetData({})a._noRewardLabel:setVisible(true)end local d=g.databaseManager.gameAssistantReader:getRowById(b.id)a._titleLabel
:setText(string.format(d.description,b.last_num))a._desLabel:setText(d.name)end function dispose(a)a._drop_adapter:dispose()
super.dispose(a)end end)_R("game/modules/gameAssistant/cell/GameAssistantPuTongCell",function(...)module(...,_SU
"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"GameAssistantPuTongItem=_RM
"gameAssistant.puTongCell.GameAssistantPuTongItem"BagSoulProxy=_RM"bag.bagSoul.BagSoulProxy"function ctor(a,b)super.ctor(a,b)
a.proxy=BagSoulProxy:ins()a:initUi()end function initUi(a)a.panel=g.baseJsonUI:new("UI_game_assistant_copy")a.panel:addEvent(
a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:addChild(a.panel)a._listView=a.panel:getUIByName(
"ListView_fragment")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,114,5)a.
_listViewAdapter:regCellCreater(a._cellCreater,a)local b=a.proxy:getItemTbByBagType(BagConsts.BAG_SOUL_FRAGMENT)local c={}for
d,e in ipairs(b)do if(#e["dbItem"]["strongh_link"]>0)then table.insert(c,e)end end local f=0 local h={}for i=1,#c do if f<i
then local j={}if c[i]then table.insert(j,c[i])f=i end if c[i+1]then table.insert(j,c[i+1])f=i+1 end table.insert(h,j)end end
a._listViewAdapter:resetData(h)a._listViewAdapter:selectedIndex(0)end function _cellCreater(a,b,c)local d=a._listViewAdapter:
getCellByCellTypeFromPool("GameAssistantPuTongItemType")if d~=nil then return d end d=GameAssistantPuTongItem:new()d:
setCellType("GameAssistantPuTongItemType")return d end function setData(a,b)print("GameAssistantPuTongCell",g.util:
tableToString(b))end _B(_M,"createTabEvent",533,"createTabSound",533)end)_R(
"game/modules/gameAssistant/cell/GameAssistantTaskCell",function(...)module(...,_SU"BaseListViewCell",_PS)GameAssistantConsts
=_RM"gameAssistant.GameAssistantConsts"BuyCoinProxy=_RM"buyCoin.BuyCoinProxy"GameAssistantProxy=_RM
"gameAssistant.GameAssistantProxy"function ctor(a,b)super.ctor(a,b)a._proxy=GameAssistantProxy:ins()a.BCproxy=BuyCoinProxy:
ins()a.panel=g.baseJsonUI:new"UI_game_assistant_mainCell"a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:addChild(a.panel)end function setData(a,b)a:setUiName()a.dataLeft=b[1]a.dataRight=b[2]a:setLeftView()if
not a.dataRight then a.cellRight:setVisible(false)return end a:setRightView()end function setLeftView(a)a.titleLeft:setText(a
.dataLeft.name)if false and a.dataLeft.lv_require>g.mainData.userdata.level then a.panel_open_l:setVisible(false)a.
panel_unopen_l:setVisible(true)a.panel:getUIByName"Label_unopened2":setText(string.format(lang"translate_2312",a.dataLeft.
lv_require))else a.panel_open_l:setVisible(true)a.panel_unopen_l:setVisible(false)end a.checkImageLeft:setVisible(g.mainData.
gameAssistantData:getCheckAutoInfo(a.dataLeft.id))local b=false if a.dataLeft.option then b=true end a.label_des_l:
setVisible(b)a:setTextValue(GameAssistantConsts.CELL_LEFT)a.button_opt_l:setVisible(b)a.panel:getUIByName"Label_unopened1":
setVisible(not b)a:updateKaiButton(GameAssistantConsts.CELL_LEFT)end function setRightView(a)a.titleRight:setText(a.dataRight
.name)if false and a.dataRight.lv_require>g.mainData.userdata.level then a.panel_open_r:setVisible(false)a.panel_unopen_r:
setVisible(true)a.panel:getUIByName"Label_unopened4":setText(string.format(lang"translate_2312",a.dataRight.lv_require))else
a.panel_open_r:setVisible(true)a.panel_unopen_r:setVisible(false)end a.checkImageRight:setVisible(g.mainData.
gameAssistantData:getCheckAutoInfo(a.dataRight.id))local b=false if a.dataRight.option then b=true end a.label_des_r:
setVisible(b)a:setTextValue(GameAssistantConsts.CELL_RIGHT)a.button_opt_r:setVisible(b)a.panel:getUIByName"Label_unopened4":
setVisible(not b)a:updateKaiButton(GameAssistantConsts.CELL_RIGHT)end function setTextValue(a,b)local c,d if b==
GameAssistantConsts.CELL_LEFT then c=a.dataLeft if c.text then d=c.text if c.id==13 then local e=a:getCoinNum()d=string.
format(c.text,e)end a.label_des_l:setText(d)end else c=a.dataRight if c.text then d=c.text if c.id==13 then local f=a:
getCoinNum()d=string.format(c.text,f)end a.label_des_r:setText(d)end end end function getCoinNum(a)local b=g.mainData.
userdata.buy_copper_accum local c=a.BCproxy:getBuyCoinPriceByTimes(b)return c end function setUiName(a)a.cellLeft=a.panel:
getUIByName"Image_bg_left"a.cellRight=a.panel:getUIByName"Image_bg_right"a.titleLeft=a.panel:getUIByName"Label_title1"a.
titleRight=a.panel:getUIByName"Label_title2"a.checkImageLeft=a.panel:getUIByName"Image_selection1"a.checkImageRight=a.panel:
getUIByName"Image_selection"a.img_set_l_1=a.panel:getUIByName"Image_set_left1"a.img_set_r_1=a.panel:getUIByName
"Image_set_right1"a.img_set_l_2=a.panel:getUIByName"Image_set_left2"a.img_set_r_2=a.panel:getUIByName"Image_set_right2"a.
label_des_l=a.panel:getUIByName"Label_des1"a.button_opt_l=a.panel:getUIByName"Button_option1"a.label_des_r=a.panel:
getUIByName"Label_des3"a.button_opt_r=a.panel:getUIByName"Button_option2"a.panel_unopen_l=a.panel:getUIByName
"Panel_unopenedLeft"a.panel_open_l=a.panel:getUIByName"Panel_openLeft"a.panel_unopen_r=a.panel:getUIByName
"Panel_unopenedRight"a.panel_open_r=a.panel:getUIByName"Panel_openRight"a.label_des_l_2=a.panel:getUIByName"Label_des2"a.
label_des_r_4=a.panel:getUIByName"Label_des4"a.checkImageLeft:setVisible(false)a.checkImageRight:setVisible(false)a.
img_set_r_1:setVisible(false)a.img_set_r_2:setVisible(false)end function clickCheckButton(a,b)local c if b==
GameAssistantConsts.CELL_LEFT then c=a.dataLeft else c=a.dataRight end local d=g.mainData.gameAssistantData:getCheckAutoInfo(
c.id)local e=function()a:updateCheckButton(b)end a._proxy:sendSetAuto(c.id,not d,e)end function updateCheckButton(a,b)if b==
GameAssistantConsts.CELL_LEFT then a.checkImageLeft:setVisible(g.mainData.gameAssistantData:getCheckAutoInfo(a.dataLeft.id))
else a.checkImageRight:setVisible(g.mainData.gameAssistantData:getCheckAutoInfo(a.dataRight.id))end end function
createTabEvent(a)local b={}b.Button_option1=function()a:clickCheckButton(GameAssistantConsts.CELL_LEFT)end b.Button_option2=
function()a:clickCheckButton(GameAssistantConsts.CELL_RIGHT)end b.Panel_touch1=function()a:clickKaiButton(GameAssistantConsts
.CELL_LEFT)end b.Panel_touch2=function()a:clickKaiButton(GameAssistantConsts.CELL_RIGHT)end return b end function
clickKaiButton(a,b)local c if b==GameAssistantConsts.CELL_LEFT then c=a.dataLeft else c=a.dataRight end local d=g.mainData.
gameAssistantData:getCheckKaiInfo(c.id)local e=function()a:updateKaiButton(b)end a._proxy:sendSetOpen(c.id,not d,e)end
function updateKaiButton(a,b)if b==GameAssistantConsts.CELL_LEFT then a:setImageLeft()else a:setImageRight()end end function
setImageLeft(a)a.img_set_l_1:setVisible(g.mainData.gameAssistantData:getCheckKaiInfo(a.dataLeft.id))a.img_set_r_1:setVisible(
not g.mainData.gameAssistantData:getCheckKaiInfo(a.dataLeft.id))if g.mainData.gameAssistantData:getCheckKaiInfo(a.dataLeft.id
)then a.label_des_l_2:setText(lang"translate_2313")else a.label_des_l_2:setText(lang"translate_2314")end end function
setImageRight(a)a.img_set_l_2:setVisible(g.mainData.gameAssistantData:getCheckKaiInfo(a.dataRight.id))a.img_set_r_2:
setVisible(not g.mainData.gameAssistantData:getCheckKaiInfo(a.dataRight.id))if g.mainData.gameAssistantData:getCheckKaiInfo(a
.dataRight.id)then a.label_des_r_4:setText(lang"translate_2313")else a.label_des_r_4:setText(lang"translate_2314")end end _B(
_M,"createTabSound",533)end)_R("game/modules/gameAssistant/filtrateCell/GameAssistantFiltrateEmCell",function(...)module(...,
_SU"BaseListViewCell",_PS)_B(_M,"ctor",6948)function setData(a,b,c)a._data=b a._index=c a.Image_select:setVisible(false)local
d=tonumber(b:getData().id)a._chapterDto=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(d)a._chapterLbl:
setText(a._chapterDto.chapterName)end function createTabEvent(a)local b={}b["Image_bgSelect"]=function()print("点击")a.
onButtonCallback(a._index,a._data)end return b end _B(_M,"createTabSound",533,"setSelected",1629,"cancelSelected",1628)end
)_R("game/modules/gameAssistant/filtrateCell/GameAssistantFiltrateEmPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"FiltrateListLyItem=_RM
"gameAssistant.filtrateCell.GameAssistantFiltrateEmCell"JointSkillCopyProxy=_RM"jointSkillCopy.JointSkillCopyProxy"
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"_Id=4 function getName(a)return g.panelNameConst.
GameAssistantFiltrateEmPanel end function ctor(a,b,c)super.ctor(a,b)a.skillProxy=JointSkillCopyProxy:ins()a:initPanel()a:
setOutSideClose(true)end function initPanel(a)a.panel=g.baseJsonUI:new("UI_game_assistant_filtrate")a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(a.panel)a.label_title=a.panel:getUIByName(
"Label_title")a.label_title:setText(lang("translate_2311"))a.getBtn=a.panel:getUIByName("Button_select")g.util.
addLabelStrokeHex(a.label_title,"4f2000",1)a.getBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._listView=a.panel:
getUIByName("ListView_show")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,75,5
)a._listViewAdapter:regCellCreater(a._cellCreater,a)local b=a.skillProxy:getChapterIds()local c=1 local d={}local e=#b for f,
h in ipairs(b)do if a.skillProxy:checkChapterCanAttack(h.id)then local i=ListViewUnfixedWidthDto:new()i:setData({id=h.id,
isLast=(f==e)})d[f]=i c=f end end local j=g.mainData.gameAssistantData:getConfigById(_Id)or{}a._chapterId=j.copyId local k={}for l=#d,1,-1 do if d[l]then table.insert(k,d[l])end end local m=1 for n,o in pairs(k)do if o:getData().id==a._chapterId then m=n break end end a._listViewAdapter:resetData(k)if#k>0 then a._listViewAdapter:selectedIndex(m)a._listViewAdapter:jumpToIndex(m)end end _B(_M,"refreshData",
3863)function _cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool("GameAssistantFiltrateEmCellType")if d
~=nil then return d end d=FiltrateListLyItem:new()d:setCellType("GameAssistantFiltrateEmCellType")d.onButtonCallback=function
(b,c)a:refreshData(b,c)end return d end function createTabEvent(a)local b={}b["Button_select"]=function()sendNotification(g.
noteConst.NOTE_GAME_ASSISTANT_FILT_EM,{["data"]=a._chapterId,["selectedIndex"]=a._selectIndex})a:close()end return b end _B(
_M,"createTabSound",533)end)_R("game/modules/gameAssistant/filtrateCell/GameAssistantFiltrateJfCell",function(...)module(...,
_SU"BaseListViewCell",_PS)function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_game_assistant_filtrateCell")a.panel:
addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:addChild(a.panel)a._chapterLbl=a.panel:
getUIByName("Label_name")a._chapterLbl=a.panel:getUIByName("Label_name")a.Image_select=a.panel:getUIByName("Image_select")a.
Image_bgSelect=a.panel:getUIByName("Image_bgSelect")a.Image_bgSelect:setTouchEnabled(true)end function setData(a,b,c)a._data=
b a._index=c a.Image_select:setVisible(false)local d=tonumber(b:getData().id)local e=g.databaseManager.discoverChooseReader:
getChooseDisoverByID(d)a._chapterLbl:setText(e.chapter.." "..e.name)end _B(_M,"createTabEvent",3496,"createTabSound",533,
"setSelected",1629,"cancelSelected",1628)end)_R("game/modules/gameAssistant/filtrateCell/GameAssistantFiltrateJfPanel",
function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"FiltrateListItem=_RM
"gameAssistant.filtrateCell.GameAssistantFiltrateJfCell"DiscoverProxy=_RM"discover.DiscoverProxy"ListViewUnfixedWidthDto=_RS
"ListViewUnfixedWidthDto"_Id=7 function getName(a)return g.panelNameConst.GameAssistantFiltrateJfPanel end function ctor(a,b,
c)super.ctor(a,b)a.proxy=DiscoverProxy:ins()a:initPanel()a:setOutSideClose(true)end function initPanel(a)a.panel=g.baseJsonUI
:new("UI_game_assistant_filtrate")a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:
addWidget(a.panel)a.label_title=a.panel:getUIByName("Label_title")a.getBtn=a.panel:getUIByName("Button_select")g.util.
addLabelStrokeHex(a.label_title,"4f2000",1)a.getBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._listView=a.panel:
getUIByName("ListView_show")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,75,5
)a._listViewAdapter:regCellCreater(a._cellCreater,a)local b=a.proxy:getCanDiscoverId()local c={}local d=#b local e=1 for f,h
in ipairs(b)do local i=a.proxy:checkCanAttackById(h)local j=g.mainData.discoverData:getIsPassById(h)if i and j then local k=
ListViewUnfixedWidthDto:new()k:setData({id=h,isLast=(f==d)})c[f]=k e=f end end local l=g.mainData.gameAssistantData:getConfigById(_Id)or{}a._chapterId=l.cityId local m={}for n=#c,1,-1 do if c[n]then table.insert(m,c[n])end end local __selIndex=1 for o,p in pairs(m)do if p:getData().id==a._chapterId then __selIndex=o break end end a._listViewAdapter:resetData(m)if#m>0 then a._listViewAdapter:selectedIndex(__selIndex)a._listViewAdapter:jumpToIndex(__selIndex)end end _B(_M,"refreshData",3863)function _cellCreater(a,b,c)local d=a.
_listViewAdapter:getCellByCellTypeFromPool("GameAssistantFiltrateJfCellType")if d then return d end d=FiltrateListItem:new()d
:setCellType("GameAssistantFiltrateJfCellType")d.onButtonCallback=function(b,c)a:refreshData(b,c)end return d end function
createTabEvent(a)local b={}b["Button_select"]=function()sendNotification(g.noteConst.NOTE_GAME_ASSISTANT_FILT_JF,{["data"]=a.
_chapterId,["selectedIndex"]=a._selectIndex})a:close()end return b end _B(_M,"createTabSound",533)end)_R(
"game/modules/gameAssistant/filtrateCell/GameAssistantFiltrateLyCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M
,"ctor",6948)function setData(a,b,c)a._data=b a._index=c a.Image_select:setVisible(false)local d=tonumber(b:getData().id)a.
_chapterDto=g.databaseManager.pillCopyChapterReader:getCopyChapterInfoById(d)a._chapterLbl:setText(a._chapterDto.chapterName)
end _B(_M,"createTabEvent",3496,"createTabSound",533,"setSelected",1629,"cancelSelected",1628)end)_R(
"game/modules/gameAssistant/filtrateCell/GameAssistantFiltrateLyPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"FiltrateListLyItem=_RM
"gameAssistant.filtrateCell.GameAssistantFiltrateLyCell"PillCopyProxy=_RM"pillCopy.PillCopyProxy"ListViewUnfixedWidthDto=_RS
"ListViewUnfixedWidthDto"_Id=3 function getName(a)return g.panelNameConst.GameAssistantFiltrateLyPanel end function ctor(a,b,
c)super.ctor(a,b)a.pillProxy=PillCopyProxy:ins()a:initPanel()a:setOutSideClose(true)end function initPanel(a)a.panel=g.
baseJsonUI:new("UI_game_assistant_filtrate")a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:addWidget(a.panel)a.label_title=a.panel:getUIByName("Label_title")a.label_title:setText(lang(
"translate_2310"))a.getBtn=a.panel:getUIByName("Button_select")g.util.addLabelStrokeHex(a.label_title,"4f2000",1)a.getBtn:
enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._listView=a.panel:getUIByName("ListView_show")a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,75,5)a._listViewAdapter:regCellCreater(a.
_cellCreater,a)local b=a.pillProxy:getChapterIds()local c=1 local d={}local e=#b for f,h in ipairs(b)do if a.pillProxy:
checkChapterCanAttack(h.id)then local i=ListViewUnfixedWidthDto:new()i:setData({id=h.id,isLast=(f==e)})d[f]=i c=f end end
local j=g.mainData.gameAssistantData:getConfigById(_Id)or{}a._chapterId=j.copyId local k={}for l=#d,1,-1 do if d[l]then table.insert(k,d[l])end end local m=1 for n,o in pairs(k)do if o:getData().id==a._chapterId then m=n break end end a._listViewAdapter:resetData(k)if#k>0 then a._listViewAdapter:selectedIndex(m)a._listViewAdapter:jumpToIndex(m)end end _B(_M,"refreshData",3863
)function _cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool("GameAssistantFiltrateLyCellType")if d then
return d end d=FiltrateListLyItem:new()d:setCellType("GameAssistantFiltrateLyCellType")d.onButtonCallback=function(b,c)a:
refreshData(b,c)end return d end function createTabEvent(a)local b={}b["Button_select"]=function()sendNotification(g.
noteConst.NOTE_GAME_ASSISTANT_FILT_LY,{["data"]=a._chapterId,["selectedIndex"]=a._selectIndex})a:close()end return b end _B(
_M,"createTabSound",533)end)_R("game/modules/gameAssistant/puTongCell/GameAssistantPuTongItem",function(...)module(...,_SU
"BaseListViewCell",_PS)function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_game_assistant_copyCell")a.img_icon=a.
panel:getUIByName("Image_icon")a.lb_name=a.panel:getUIByName("Label_name")a.lb_num=a.panel:getUIByName("Label_numEnough")a.
img_status=a.panel:getUIByName("Image_inTeam")a.lb_count=a.panel:getUIByName("Label_num")a.img_icon_1=a.panel:getUIByName(
"Image_icon1")a.lb_name_1=a.panel:getUIByName("Label_name1")a.lb_num_1=a.panel:getUIByName("Label_numEnough1")a.img_status_1=
a.panel:getUIByName("Image_inTeam1")a.lb_count_1=a.panel:getUIByName("Label_num1")a.cellRight=a.panel:getUIByName("Image_bg1"
)a:addChild(a.panel)end function setData(a,b)super.setData(a,b,index)a.dataLeft=b[1]a.dataRight=b[2]a:setLeftData()a.
cellRight:setVisible(true)if not a.dataRight then a.cellRight:setVisible(false)return end a:setRightData()end function
setLeftData(a)a.lb_name:setText(a.dataLeft.dbItem.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.
dataLeft.dbItem.quality)))local b=a.dataLeft:getFormationPos()and true or false local c=a.dataLeft:getPartnerPos()and true or
false local d=a.dataLeft:getJiBan()and true or false a.img_status:setVisible(true)if b then a.img_status:loadTexture(g.
resPathConst.UI_BAG_HERO.."yishangzhen.png")elseif c then a.img_status:loadTexture(g.resPathConst.UI_BAG_HERO..
"xiaohuoban.png")else if d then a.img_status:loadTexture(g.resPathConst.UI_BAG_HERO.."jiban.png")else a.img_status:
setVisible(false)end end a:composeLeftStatus()a:addLeftItemIcon(a.dataLeft)end function setRightData(a)a.lb_name_1:setText(a.
dataRight.dbItem.name)a.lb_name_1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.dataRight.dbItem.quality)))local
b=a.dataRight:getFormationPos()and true or false local c=a.dataRight:getPartnerPos()and true or false local d=a.dataRight:
getJiBan()and true or false a.img_status_1:setVisible(true)if b then a.img_status_1:loadTexture(g.resPathConst.UI_BAG_HERO..
"yishangzhen.png")elseif c then a.img_status_1:loadTexture(g.resPathConst.UI_BAG_HERO.."xiaohuoban.png")else if d then a.
img_status_1:loadTexture(g.resPathConst.UI_BAG_HERO.."jiban.png")else a.img_status_1:setVisible(false)end end a:
composeRightStatus()a:addRightItemIcon(a.dataRight)end function addLeftItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=g.
priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.templateId,1,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.
TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)a.img_icon:addChild(a.itemIcon)else a.itemIcon:
removeFromParentAndCleanup(true)a.itemIcon=nil a:addLeftItemIcon(b)end end function addRightItemIcon(a,b)if a.itemIcon_1==nil
then a.itemIcon_1=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.templateId,1,g.priceTypeConst.TYPE_5,false,g.
priceTypeConst.TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)a.img_icon_1:addChild(a.itemIcon_1)else a.
itemIcon_1:removeFromParentAndCleanup(true)a.itemIcon_1=nil a:addRightItemIcon(b)end end function composeLeftStatus(a)local b
=a.dataLeft.frag_count local c=a.dataLeft.num if b==nil then Logger.showFatal("没有配置合成数量")end a.lb_num:
setText(string.format("%s/%s",c,b))end function composeRightStatus(a)local b=a.dataRight.frag_count local c=a.dataRight.num
if b==nil then Logger.showFatal("没有配置合成数量")end a.lb_num_1:setText(string.format("%s/%s",c,b))end end)_R(
"game/modules/gameAssistant/puTongCell/GameAssistantSweepConfirmPanel",function(...)module(...,_SU"BasePanel",_PS)function
getName(a)return g.panelNameConst.GameAssistantSweepConfirmPanel end function ctor(a,b,c)super.ctor(a,b)end end)
