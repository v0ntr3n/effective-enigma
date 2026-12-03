local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/fcStrengthen/FcStrengthenItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BagConsts=_RM"bag.BagConst.BagConsts"
ArmConst=_RC"ArmConst"
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(450,132))
a:initLayout()
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_fightingUp_cell")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.labelName=b:getUIByName("Label_name")
a.labelNum=b:getUIByName("Label_recommendNum")
a.progressBar=b:getUIByName("ProgressBar_up")
a.labelProgress=b:getUIByName("Label_progress")
end
function createEventTable(a)
local b={}
b["Button_go"]=function()a:onButton()end
return b
end
function createTabSound(a)
local b={}
b["Button_go"]=58
return b
end
function onButton(a)
local b=a.record["id"]
local c=g.mainData.heroFormationData["position"][a.pos]
local d=g.mainData.heroFormationData:getArmInfo(a.pos)
local e=d:getArmsTemp()
local f=d:getTreasureTemp()
local h=d:getArm(7)
if(b==1)then
if(a.pos~=1)then
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{c,nil,2})
return
end
elseif(b==2)then
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{c,nil,3})
return
elseif(b==3)then
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{c,nil,4})
return
elseif(b==4 or b==5)then
if(#e>0)then
g.moduleManager.open(g.panelNameConst.armExtMain,{e[1],["show_page_armMaster"]=true})
return
end
elseif(b==6 or b==7)then
if(#f>0)then
g.moduleManager.open(g.panelNameConst.armExtMain,{f[1],["show_page_armMaster"]=true})
return
end
elseif(b==8)then
if(h)then
g.moduleManager.open(g.panelNameConst.armExtMain,{h})
return
end
end
g.moduleManager.open(g.sceneNameConst.formationScene,a.pos,true)
end
function setData(a,b)
a.record=b["record"]
a.pos=b["pos"]
a.value=b["value"]
a.labelName:setText(a.record["name"])
a.labelNum:setText(a.value["num"])
a.progressBar:setPercent(a.value["per"]*100)
a.labelProgress:setText(string.format("%s/%s",a.value["per_cur"],a.value["per_max"]))
if(a.icon==nil)then
a.icon=ImageView:create()
a.icon:setPosition(ccp(60,60))
a:addChild(a.icon)
end
local c=string.format("%sicon/%s.png",g.resPathConst.GameImage,a.record["icon"])
a.icon:loadTexture(c)
end
_B(_M,"dispose",2,"createInstance",239) end)
_R("game/modules/fcStrengthen/FcStrengthenPanel",function(...) module(...,_SU"BaseUI",_PS)
FormationSlotItem=_RM"fcStrengthen.FormationSlotItem"
FcStrengthenItem=_RM"fcStrengthen.FcStrengthenItem"
FcStrengthenTitleItem=_RM"fcStrengthen.FcStrengthenTitleItem"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
cellHeight=135
titleCellHeight=30
node_map=nil
index=nil
function ctor(a,b)
super.ctor(a,b)
a:initNodeMap()
a:initLayout()
a:setIndex(1)
end
function initNodeMap(a)
a.node_map={}
a.node_map[1]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_1)
a.node_map[2]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_6)
a.node_map[3]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_29)
a.node_map[4]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_3)
a.node_map[5]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_22)
a.node_map[6]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_24)
a.node_map[7]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_23)
a.node_map[8]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_55)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fightingUp_main")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView_head=a.panel:getUIByName("ListView_head")
a.listView_module=a.panel:getUIByName("ListView_module")
a.image_slot=a.panel:getUIByName("Image_slot")
a.label_name=a.panel:getUIByName("Label_name")
a.label_recommendNum=a.panel:getUIByName("Label_recommendNum")
a.progressBar_progress=a.panel:getUIByName("ProgressBar_progress")
a.image_fighting=a.panel:getUIByName("Image_fighting")
local b=FormationSlotItem:new()
a.formationSlotItem=b
b.onTouchPosition=function(b)a:setIndex(b)end
a.listView_head:pushBackCustomItem(b)
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.listView_module,FcStrengthenItem,cellHeight,FcStrengthenTitleItem,titleCellHeight,0,2,455)
a.heroInfo_list={}
for c=1,6 do
local d=g.mainData.heroFormationData:getHeroInfo(c)
if(d)then
table.insert(a.heroInfo_list,d)
end
end
end
_B(_M,"createEventTable",533)
function updateData(a,b)
a.heroInfo=a.heroInfo_list[b]
a.armInfo=a.heroInfo:getArmInfo()
if(a.heroInfo==nil)then return end
local c={}
for d=1,8 do
if(a.node_map[d])then
local e=g.databaseManager.fightUpReader:getRowById(d)
local f={["record"]=e,["pos"]=a.heroInfo["formationPos"],["value"]=a:getValue(d,e)}
table.insert(c,f)
end
end
table.sort(c,a.sort)
local h,i,j={},{},{}
for k,l in ipairs(c)do
if(l["value"]["per"]>=100)then
table.insert(h,l)
elseif(l["value"]["per"]>=50)then
table.insert(i,l)
else
table.insert(j,l)
end
end
if(#h>0)then table.insert(h,1,a:creatListViewTitleDto(lang("fcStrengthen_1")))end
if(#i>0)then table.insert(i,1,a:creatListViewTitleDto(lang("fcStrengthen_2")))end
if(#j>0)then table.insert(j,1,a:creatListViewTitleDto(lang("fcStrengthen_3")))end
local m={}
for n,o in ipairs(j)do
table.insert(m,o)
end
for p,q in ipairs(i)do
table.insert(m,q)
end
for r,s in ipairs(h)do
table.insert(m,s)
end
a.listView:resetData(m)
end
function creatListViewTitleDto(a,b)
local c=ListViewTitleDto:new()
c:setData(b)
return c
end
_B(_M,"sort",5819)
function getValue(a,b,c)
local d={}
d["per_cur"]=0
d["per_max"]=100
if(b==1)then
d["per_cur"]=a.heroInfo["level"]
d["per_max"]=g.mainData.userdata.hero_levelMax
elseif(b==2)then
d["per_cur"]=a.heroInfo["evolve_level"]
d["per_max"]=#a.heroInfo["record"]["progress_id"]
elseif(b==3)then
d["per_cur"]=a.heroInfo["star_pos"]+a.heroInfo["star_level"]*8
local e=g.mainData.userdata.hero_destiny_levelMax
local f=g.databaseManager.levelLimitReader:getConfig()
if e>=f["hero_destiny_lv_factor"][3]then
e=a.heroInfo["record"].hero_destiny_lv_limit or g.mainData.userdata.hero_destiny_levelMax
end
d["per_max"]=(e+1)*8
elseif(b==4)then
d["per_cur"],d["per_max"]=a.armInfo:getArmReinforceTotalLevel()
elseif(b==5)then
d["per_cur"],d["per_max"]=a.armInfo:getArmProgressTotalLevel()
elseif(b==6)then
d["per_cur"],d["per_max"]=a.armInfo:getTreasureReinforceTotalLevel()
elseif(b==7)then
d["per_cur"],d["per_max"]=a.armInfo:getTreasureProgressTotalLevel()
elseif(b==8)then
d["per_cur"],d["per_max"]=a.armInfo:getAwakeProgressTotalLevel()
end
d["per"]=math.min(d["per_cur"]/d["per_max"],1)
d["num"]=c["up_sum"]*(1-d["per"])
d["num"]=math.floor(d["num"])
return d
end
function updateHero(a)
a.label_name:setText(a.heroInfo:getNameWitheEvolveLevel())
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())))
local b=a.heroInfo:getFc()
local c=g.mainData.herosData:getMajorHeroInfo():getRecommendFc()
a.label_recommendNum:setText(c)
a.progressBar_progress:setPercent(b/c*100)
if(a.heroIcon)then
a.heroIcon:removeFromParentAndCleanup(true)
a.heroIcon=nil
end
a.heroIcon=BaseHeroIcon:new()
a.heroIcon:setHeroInfo(a.heroInfo,76)
a.image_slot:addChild(a.heroIcon)
if(a.num_image)then
a.num_image:removeFromParentAndCleanup(true)
a.num_image=nil
end
a.num_image=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.num_image:setText(b)
a.num_image:setPosition(ccp(30,-10))
a.image_fighting:addChild(a.num_image)
end
function setIndex(a,b)
a.index=b
a.listView_module:jumpToTop()
a.formationSlotItem:setSelect(b)
a:updateData(b)
a:updateHero()
end
function backPanel(a)a:setIndex(a.index)end
_B(_M,"createTabSound",533,"createInstance",239) end)
_R("game/modules/fcStrengthen/FcStrengthenTitleItem",function(...) module(...,_SU"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)
_data=nil
_label=nil
_B(_M,"dispose",1633)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_fightingUp_title")
a:addChild(a._panel)
a._label=a._panel:getUIByName("Label_name")
g.util.addLabelStrokeHex(a._label,"421f1b",1)
end
_B(_M,"setData",1849,"updateCell",2425) end)
_R("game/modules/fcStrengthen/FcStrengthenUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getInfoList(a,b)
local c={}
c[1]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_1)
c[2]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_6)
c[3]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_29)
c[4]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_3)
c[5]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_22)
c[6]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_24)
c[7]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_23)
c[8]=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_55)
local d={}
for e=1,8 do
if(c[e])then
local f=g.databaseManager.fightUpReader:getRowById(e)
local h={["record"]=f,["pos"]=b["formationPos"],["value"]=a:getValue(e,f,b)}
table.insert(d,h)
end
end
table.sort(d,a.sort)
return d
end
function getValue(a,b,c,d)
local e=d:getArmInfo()
local f={}
f["per_cur"]=0
f["per_max"]=100
if(b==1)then
f["per_cur"]=d["level"]
f["per_max"]=g.mainData.userdata.hero_levelMax
elseif(b==2)then
f["per_cur"]=d["evolve_level"]
f["per_max"]=#d["record"]["progress_id"]
elseif(b==3)then
f["per_cur"]=d["star_pos"]+d["star_level"]*8
local h=g.mainData.userdata.hero_destiny_levelMax
local i=g.databaseManager.levelLimitReader:getConfig()
if h>=i["hero_destiny_lv_factor"][3]then
h=d["record"].hero_destiny_lv_limit or g.mainData.userdata.hero_destiny_levelMax
end
f["per_max"]=(h+1)*8
elseif(b==4)then
f["per_cur"],f["per_max"]=e:getArmReinforceTotalLevel()
elseif(b==5)then
f["per_cur"],f["per_max"]=e:getArmProgressTotalLevel()
elseif(b==6)then
f["per_cur"],f["per_max"]=e:getTreasureReinforceTotalLevel()
elseif(b==7)then
f["per_cur"],f["per_max"]=e:getTreasureProgressTotalLevel()
elseif(b==8)then
f["per_cur"],f["per_max"]=e:getAwakeProgressTotalLevel()
end
f["per"]=math.min(f["per_cur"]/f["per_max"],1)
f["num"]=c["up_sum"]*(1-f["per"])
f["num"]=math.floor(f["num"])
return f
end
_B(_M,"sort",5819) end)
_R("game/modules/fcStrengthen/FormationSlotItem",function(...) module(...,_SU"BaseListViewCell",_PS)
HeroSlot=_RM"heroFormation.component.HeroSlot"
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(650,125))
a:init()
end
function init(a)
a.heroFormationData=g.mainData.heroFormationData
a.panel=g.baseJsonUI:new("UI_fightingUp_mainItem")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initSlot()
a:initSelectImage()
a:updateHero()
end
_B(_M,"createEventTable",6928,"createTabSound",4878,"onTouchPos",3959,"initSlot",3186,"_creatSlot",4799,"_creatHeroSlot",872,"initSelectImage",4163,"setSelect",3955,"cancelSelect",3472)
function updateHero(a)
local b=1
for c=1,6 do
local d=a.heroFormationData:getHeroInfo(c)
if(d)then
local e=a[string.format("slot_%s",b)]
e:addHero(d)
b=b+1
end
end
for f=b,6 do
local g=a.panel:getUIByName(string.format("Image_slot%s",f))
g:setVisible(false)
end
end end)
