local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local
_RS=_P.rs local _RC=_P.rc local _RU=_P.ru local function _isTMActive()if rawget(_G,"IS_IN_TM")==true then return true
end if type(g)=="table"and rawget(g,"isTM")==true then return true end local okTm,tmCtx=pcall(require,"core.TMContext")
if okTm and type(tmCtx)=="table"and type(tmCtx.isActive)=="function"then local okAct,act=pcall(tmCtx.isActive)if okAct
and act==true then return true end end if type(g)=="table"and g.moduleManager and type(g.moduleManager.getCurrentSceneName)
=="function"then local okSc,sc=pcall(g.moduleManager.getCurrentSceneName,g.moduleManager)if okSc and type(sc)=="string"
and(string.find(sc,"MainScene_TM",1,true)or string.find(sc,"game_TM",1,true))then return true end end return false end
local function _getMainData()return(_isTMActive()and g.mainData_TM)or g.mainData end local function _getDbMgr()return(
_isTMActive()and g.databaseManager_TM)or g.databaseManager end local function _getPanelConst()return(_isTMActive()and g.panelNameConst_TM)
or g.panelNameConst end local function _getSceneConst()return(_isTMActive()and g.sceneNameConst_TM)or g.sceneNameConst
end local function _getSwitchConst()return(_isTMActive()and g.openSwitchConst_TM)or g.openSwitchConst end _R(
"game/modules/fcStrengthen/FcStrengthenItem",function(...)module(...,_SU"BaseListViewCell",_PS)BagConsts=_RM
"bag.BagConst.BagConsts"ArmConst=_RC"ArmConst"function ctor(a,b)super.ctor(a,b)a:setSize(CCSize(450,132))a:initLayout()
end function initLayout(a)local b=g.baseJsonUI:new("UI_fightingUp_cell")b:addEvent(a:createEventTable())b:addTouchBeginSoundMap(
a:createTabSound())a:addChild(b)a.labelName=b:getUIByName("Label_name")a.labelNum=b:getUIByName("Label_recommendNum")a.progressBar
=b:getUIByName("ProgressBar_up")a.labelProgress=b:getUIByName("Label_progress")end function createEventTable(a)local b={}
b["Button_go"]=function()a:onButton()end return b end function createTabSound(a)local b={}b["Button_go"]=58 return b end
function onButton(a)if not a or not a.record then return end local mData=_getMainData()local pConst=_getPanelConst()
local sConst=_getSceneConst()local hf=mData and mData.heroFormationData local b=a.record["id"]local posMap=hf and hf[
"position"]local c=posMap and posMap[a.pos]or nil local d=(hf and type(hf.getArmInfo)=="function")and hf:getArmInfo(a.pos)
or nil local e=(d and type(d.getArmsTemp)=="function"and d:getArmsTemp())or{}local f=(d and type(d.getTreasureTemp)==
"function"and d:getTreasureTemp())or{}local h=(d and type(d.getArm)=="function"and d:getArm(7))or nil if(b==1)then if(a.pos
~=1 and c~=nil)then g.moduleManager.open(pConst.formationHeroDetail,{c,nil,2})return end elseif(b==2)then if(c~=nil)then
g.moduleManager.open(pConst.formationHeroDetail,{c,nil,3})return end elseif(b==3)then if(c~=nil)then g.moduleManager.open(
pConst.formationHeroDetail,{c,nil,4})return end elseif(b==4 or b==5)then if(#e>0)then g.moduleManager.open(pConst.armExtMain,{
e[1],["show_page_armMaster"]=true})return end elseif(b==6 or b==7)then if(#f>0)then g.moduleManager.open(pConst.armExtMain,{
f[1],["show_page_armMaster"]=true})return end elseif(b==8)then if(h)then g.moduleManager.open(pConst.armExtMain,{h})
return end end g.moduleManager.open(sConst.formationScene,a.pos,true)end function setData(a,b)if not b or not b["record"]
or not b["value"]then return end a.record=b["record"]a.pos=b["pos"]a.value=b["value"]a.labelName:setText(a.record["name"]
or"")a.labelNum:setText(a.value["num"]or 0)a.progressBar:setPercent((tonumber(a.value["per"])or 0)*100)a.labelProgress:setText(
string.format("%s/%s",tostring(a.value["per_cur"]or 0),tostring(a.value["per_max"]or 0)))if(a.icon==nil)then a.icon=
ImageView:create()a.icon:setPosition(ccp(60,60))a:addChild(a.icon)end local c=string.format("%sicon/%s.png",g.resPathConst.GameImage,
a.record["icon"]or"")a.icon:loadTexture(c)end _B(_M,"dispose",2,"createInstance",239)end)_R(
"game/modules/fcStrengthen/FcStrengthenPanel",function(...)module(...,_SU"BasePanel",_PS)FormationSlotItem=_RM
"fcStrengthen.FormationSlotItem"FcStrengthenItem=_RM"fcStrengthen.FcStrengthenItem"FcStrengthenTitleItem=_RM
"fcStrengthen.FcStrengthenTitleItem"ListViewWithTitleLineAdapter=_RU
"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"ListViewTitleDto=_RS"ListViewTitleDto"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"cellHeight=135 titleCellHeight=30 function ctor(a,b)super.ctor(a,b)a._touchPriority
=-128 a:initNodeMap()a:initLayout()a:setIndex(1)end function setTouchPriorityForSelf(a,p)a._touchPriority=p or-128 end
function getTouchPriority(a)return a._touchPriority or-128 end function addTransparentBlock(a)end function showFinished(
a)end function reOpen(a)end function hidePanel(a)end function upToTopLayer(a)end function downToSecondLayer(a)end
function resetVisibleStatus(a,b)end function addNoter(a)end function removeNoter(a)end function clear(a)end function
fixedTimeRefreshView(a)end function getName(a)local pc=_getPanelConst()return(pc and pc.fcStrengthenPanel)or g.panelNameConst.fcStrengthenPanel
end function close(a)g.moduleManager.close(a:getName())end function initNodeMap(a)a.node_map={}local mData=_getMainData()
local sw=_getSwitchConst()or g.openSwitchConst local osd=mData and mData.openSwitchData if not osd or not sw then return
end local function _isOpen(nodeKey)local n=sw[nodeKey]or(g.openSwitchConst and g.openSwitchConst[nodeKey])return n~=nil
and osd:isAlreadyOpen(n)or false end a.node_map[1]=_isOpen("NODE_1")a.node_map[2]=_isOpen("NODE_6")a.node_map[3]=_isOpen(
"NODE_29")a.node_map[4]=_isOpen("NODE_3")a.node_map[5]=_isOpen("NODE_22")a.node_map[6]=_isOpen("NODE_24")a.node_map[7]=
_isOpen("NODE_23")a.node_map[8]=_isOpen("NODE_55")end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_fightingUp_main")a:addChild(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView_head=a.panel:getUIByName("ListView_head")a.listView_module=a.panel:getUIByName("ListView_module")a.image_slot
=a.panel:getUIByName("Image_slot")a.label_name=a.panel:getUIByName("Label_name")a.label_recommendNum=a.panel:getUIByName(
"Label_recommendNum")a.progressBar_progress=a.panel:getUIByName("ProgressBar_progress")a.image_fighting=a.panel:getUIByName(
"Image_fighting")local b=FormationSlotItem:new()a.formationSlotItem=b b.onTouchPosition=function(b)a:setIndex(b)end a.listView_head:pushBackCustomItem(
b)a.listView=ListViewWithTitleLineAdapter:new()a.listView:regUI(a.listView_module,FcStrengthenItem,cellHeight,
FcStrengthenTitleItem,titleCellHeight,0,2,455)a.heroInfo_list={}local mData=_getMainData()local hf=mData and mData.heroFormationData
if hf and type(hf.getHeroInfo)=="function"then for c=1,6 do local d=hf:getHeroInfo(c)if(d)then table.insert(a.heroInfo_list,
d)end end end end _B(_M,"createEventTable",533)function updateData(a,b)a.heroInfo=a.heroInfo_list and a.heroInfo_list[b]
or nil if(a.heroInfo==nil)then a.armInfo=nil if a.listView then a.listView:resetData({})end return end a.armInfo=(type(a.heroInfo.getArmInfo)
=="function")and a.heroInfo:getArmInfo()or nil local dbMgr=_getDbMgr()local rdr=(dbMgr and dbMgr.fightUpReader)or(g.databaseManager
and g.databaseManager.fightUpReader)local c={}for d=1,8 do if(a.node_map[d]and rdr)then local e=rdr:getRowById(d)if e
then local f={["record"]=e,["pos"]=a.heroInfo["formationPos"],["value"]=a:getValue(d,e)}table.insert(c,f)end end end
table.sort(c,a.sort)local h,i,j={},{},{}for k,l in ipairs(c)do if(l["value"]["per"]>=100)then table.insert(h,l)elseif(l[
"value"]["per"]>=50)then table.insert(i,l)else table.insert(j,l)end end if(#h>0)then table.insert(h,1,a:creatListViewTitleDto(
lang("fcStrengthen_1")))end if(#i>0)then table.insert(i,1,a:creatListViewTitleDto(lang("fcStrengthen_2")))end if(#j>0)
then table.insert(j,1,a:creatListViewTitleDto(lang("fcStrengthen_3")))end local m={}for n,o in ipairs(j)do table.insert(
m,o)end for p,q in ipairs(i)do table.insert(m,q)end for r,s in ipairs(h)do table.insert(m,s)end a.listView:resetData(m)
end function creatListViewTitleDto(a,b)local c=ListViewTitleDto:new()c:setData(b)return c end _B(_M,"sort",5819)function
getValue(a,b,c)local d={}d["per_cur"]=0 d["per_max"]=100 if not a.heroInfo then d["per"]=0 d["num"]=0 return d end local
mData=_getMainData()local dbMgr=_getDbMgr()local ud=mData and mData.userdata if(b==1)then d["per_cur"]=tonumber(a.heroInfo[
"level"])or 0 d["per_max"]=tonumber(ud and ud.hero_levelMax)or 100 elseif(b==2)then d["per_cur"]=tonumber(a.heroInfo[
"evolve_level"])or 0 d["per_max"]=(a.heroInfo["record"]and a.heroInfo["record"]["progress_id"]and#a.heroInfo["record"][
"progress_id"])or 1 elseif(b==3)then d["per_cur"]=(tonumber(a.heroInfo["star_pos"])or 0)+(tonumber(a.heroInfo[
"star_level"])or 0)*8 local e=tonumber(ud and ud.hero_destiny_levelMax)or 0 local llr=(dbMgr and dbMgr.levelLimitReader)
or(g.databaseManager and g.databaseManager.levelLimitReader)local f=llr and llr:getConfig()or nil if f and f[
"hero_destiny_lv_factor"]and e>=f["hero_destiny_lv_factor"][3]then e=(a.heroInfo["record"]and a.heroInfo["record"].hero_destiny_lv_limit)
or e end d["per_max"]=(e+1)*8 elseif(b==4)then if a.armInfo and type(a.armInfo.getArmReinforceTotalLevel)=="function"
then d["per_cur"],d["per_max"]=a.armInfo:getArmReinforceTotalLevel()end elseif(b==5)then if a.armInfo and type(a.armInfo.getArmProgressTotalLevel)
=="function"then d["per_cur"],d["per_max"]=a.armInfo:getArmProgressTotalLevel()end elseif(b==6)then if a.armInfo and
type(a.armInfo.getTreasureReinforceTotalLevel)=="function"then d["per_cur"],d["per_max"]=a.armInfo:getTreasureReinforceTotalLevel()
end elseif(b==7)then if a.armInfo and type(a.armInfo.getTreasureProgressTotalLevel)=="function"then d["per_cur"],d[
"per_max"]=a.armInfo:getTreasureProgressTotalLevel()end elseif(b==8)then if a.armInfo and type(a.armInfo.getAwakeProgressTotalLevel)
=="function"then d["per_cur"],d["per_max"]=a.armInfo:getAwakeProgressTotalLevel()end end local pCur=tonumber(d["per_cur"])
or 0 local pMax=tonumber(d["per_max"])or 0 d["per_cur"]=pCur d["per_max"]=pMax if pMax>0 then d["per"]=math.min(pCur/
pMax,1)else d["per"]=0 end d["num"]=math.floor((tonumber(c and c["up_sum"])or 0)*(1-d["per"]))return d end function
updateHero(a)if not a.heroInfo then if a.label_name then a.label_name:setText("")end if a.label_recommendNum then a.label_recommendNum:setText(
"0")end if a.progressBar_progress then a.progressBar_progress:setPercent(0)end if a.heroIcon then a.heroIcon:removeFromParentAndCleanup(
true)a.heroIcon=nil end if a.num_image then a.num_image:removeFromParentAndCleanup(true)a.num_image=nil end return end a.label_name:setText(
a.heroInfo:getNameWitheEvolveLevel())a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())))
local b=tonumber(a.heroInfo:getFc())or 0 local mData=_getMainData()local major=mData and mData.herosData and type(mData.herosData.getMajorHeroInfo)
=="function"and mData.herosData:getMajorHeroInfo()or nil local c=(major and type(major.getRecommendFc)=="function"and
tonumber(major:getRecommendFc()))or b if not c or c<=0 then c=math.max(b,1)end a.label_recommendNum:setText(c)a.progressBar_progress:setPercent(
math.min(100,b/c*100))if(a.heroIcon)then a.heroIcon:removeFromParentAndCleanup(true)a.heroIcon=nil end a.heroIcon=
BaseHeroIcon:new()a.heroIcon:setHeroInfo(a.heroInfo,76)a.image_slot:addChild(a.heroIcon)if(a.num_image)then a.num_image:removeFromParentAndCleanup(
true)a.num_image=nil end a.num_image=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)a.num_image:setText(b)a.num_image:setPosition(
ccp(30,-10))a.image_fighting:addChild(a.num_image)end function setIndex(a,b)a.index=b a.listView_module:jumpToTop()a.formationSlotItem:setSelect(
b)a:updateData(b)a:updateHero()end function backPanel(a)a:setIndex(a.index)end _B(_M,"createTabSound",533,
"createInstance",239)end)_R("game/modules/fcStrengthen/FcStrengthenTitleItem",function(...)module(...,_SU
"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)_data=nil _label=nil _B(_M,"dispose",1633)
function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new("UI_fightingUp_title")a:addChild(a._panel)a._label=a._panel:getUIByName(
"Label_name")g.util.addLabelStrokeHex(a._label,"421f1b",1)end _B(_M,"setData",1849,"updateCell",2425)end)_R(
"game/modules/fcStrengthen/FcStrengthenUtil",function(...)module(...,seeall("lib.Class"),_PS)function getInfoList(a,b)if
not b then return{}end local mData=_getMainData()local dbMgr=_getDbMgr()local sw=_getSwitchConst()or g.openSwitchConst
local osd=mData and mData.openSwitchData if not osd or not sw then return{}end local function _isOpen(nodeKey)local n=sw[
nodeKey]or(g.openSwitchConst and g.openSwitchConst[nodeKey])return n~=nil and osd:isAlreadyOpen(n)or false end local c={}
c[1]=_isOpen("NODE_1")c[2]=_isOpen("NODE_6")c[3]=_isOpen("NODE_29")c[4]=_isOpen("NODE_3")c[5]=_isOpen("NODE_22")c[6]=
_isOpen("NODE_24")c[7]=_isOpen("NODE_23")c[8]=_isOpen("NODE_55")local rdr=(dbMgr and dbMgr.fightUpReader)or(g.databaseManager
and g.databaseManager.fightUpReader)local d={}for e=1,8 do if(c[e]and rdr)then local f=rdr:getRowById(e)if f then local
h={["record"]=f,["pos"]=b["formationPos"],["value"]=a:getValue(e,f,b)}table.insert(d,h)end end end table.sort(d,a.sort)
return d end function getValue(a,b,c,d)local f={["per_cur"]=0,["per_max"]=100,["per"]=0,["num"]=0}if not d then return f
end local e=(type(d.getArmInfo)=="function")and d:getArmInfo()or nil local mData=_getMainData()local dbMgr=_getDbMgr()
local ud=mData and mData.userdata if(b==1)then f["per_cur"]=tonumber(d["level"])or 0 f["per_max"]=tonumber(ud and ud.hero_levelMax)
or 100 elseif(b==2)then f["per_cur"]=tonumber(d["evolve_level"])or 0 f["per_max"]=(d["record"]and d["record"][
"progress_id"]and#d["record"]["progress_id"])or 1 elseif(b==3)then f["per_cur"]=(tonumber(d["star_pos"])or 0)+(tonumber(
d["star_level"])or 0)*8 local h=tonumber(ud and ud.hero_destiny_levelMax)or 0 local llr=(dbMgr and dbMgr.levelLimitReader)
or(g.databaseManager and g.databaseManager.levelLimitReader)local i=llr and llr:getConfig()or nil if i and i[
"hero_destiny_lv_factor"]and h>=i["hero_destiny_lv_factor"][3]then h=(d["record"]and d["record"].hero_destiny_lv_limit)
or h end f["per_max"]=(h+1)*8 elseif(b==4)then if e and type(e.getArmReinforceTotalLevel)=="function"then f["per_cur"],f[
"per_max"]=e:getArmReinforceTotalLevel()end elseif(b==5)then if e and type(e.getArmProgressTotalLevel)=="function"then f[
"per_cur"],f["per_max"]=e:getArmProgressTotalLevel()end elseif(b==6)then if e and type(e.getTreasureReinforceTotalLevel)
=="function"then f["per_cur"],f["per_max"]=e:getTreasureReinforceTotalLevel()end elseif(b==7)then if e and type(e.getTreasureProgressTotalLevel)
=="function"then f["per_cur"],f["per_max"]=e:getTreasureProgressTotalLevel()end elseif(b==8)then if e and type(e.getAwakeProgressTotalLevel)
=="function"then f["per_cur"],f["per_max"]=e:getAwakeProgressTotalLevel()end end local pCur=tonumber(f["per_cur"])or 0
local pMax=tonumber(f["per_max"])or 0 f["per_cur"]=pCur f["per_max"]=pMax if pMax>0 then f["per"]=math.min(pCur/pMax,1)
else f["per"]=0 end f["num"]=math.floor((tonumber(c and c["up_sum"])or 0)*(1-f["per"]))return f end _B(_M,"sort",5819)
end)_R("game/modules/fcStrengthen/FormationSlotItem",function(...)module(...,_SU"BaseListViewCell",_PS)HeroSlot=_RM
"heroFormation.component.HeroSlot"function ctor(a,b)super.ctor(a,b)a:setSize(CCSize(650,125))a:init()end function init(a)
local mData=_getMainData()a.heroFormationData=mData and mData.heroFormationData a.panel=g.baseJsonUI:new(
"UI_fightingUp_mainItem")a:addChild(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initSlot()a:initSelectImage()a:updateHero()end _B(_M,"createEventTable",6928,"createTabSound",4878,"onTouchPos",3959,
"initSlot",3186,"_creatSlot",4799,"_creatHeroSlot",872,"initSelectImage",4163,"setSelect",3955,"cancelSelect",3472)
function updateHero(a)local b=1 if a.heroFormationData and type(a.heroFormationData.getHeroInfo)=="function"then for c=1,
6 do local d=a.heroFormationData:getHeroInfo(c)if(d)then local e=a[string.format("slot_%s",b)]if e then e:addHero(d)end
b=b+1 end end end for f=b,6 do local g=a.panel:getUIByName(string.format("Image_slot%s",f))if g then g:setVisible(false)
end end end end)
