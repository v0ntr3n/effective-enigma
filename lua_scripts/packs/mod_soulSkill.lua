local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/soulSkill/SoulSkillAttrDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
AttrSoulSkillCheckCellDetail=_RM"soulSkill.component.AttrSoulSkillCheckCellDetail"
AttrSoulSkillCheckCellSuit=_RM"soulSkill.component.AttrSoulSkillCheckCellSuit"
_B(_M,"ctor",3528)
function getName(a)return g.panelNameConst.soulSkillAttrDetailPanel end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_soul_skill_check_attrs")
a:addWidget(a._panel)
a.listView=a._panel:getUIByName("ListView_check_attr")
a:initListView()
end
function initListView(a)
local b=a.info.attrMapBase
local c=a.info.baseAttrMapLv1
local d=a.info.attrMapProgress
local e=a.info.attrMapAwake
local f=a.info.attrMapAwakePercent
local g=a.info.starAttrMapLv1
local h=a.info.attrMapStarSpecial
local i=a.info.attrMapStarSpecial2
local j=true
for k,l in pairs(b)do
local m=AttrSoulSkillCheckCellDetail:new()
m:setData({title=j and lang("ui_814"),key=k,base=c[k]or 0,add=l-(c[k]or 0)})
a.listView:pushBackCustomItem(m)
j=nil
end
local n=true
for o,p in pairs(d)do
local q=AttrSoulSkillCheckCellDetail:new()
q:setData({title=n and lang("ui_3319"),key=o,base=p or 0})
a.listView:pushBackCustomItem(q)
n=nil
end
local r=true
for s,t in pairs(e)do
local u=AttrSoulSkillCheckCellDetail:new()
u:setData({title=r and lang("translate_2632"),key=s,base=t or 0})
a.listView:pushBackCustomItem(u)
r=nil
end
for v,w in pairs(f)do
local x=AttrSoulSkillCheckCellDetail:new()
x:setData({title=r and lang("translate_2632"),key=v,base=w or 0})
a.listView:pushBackCustomItem(x)
r=nil
end
local y=true
for z,A in pairs(h)do
local B=AttrSoulSkillCheckCellDetail:new()
B:setData({title=y and lang("translate_2602"),key=z,base=A or 0})
a.listView:pushBackCustomItem(B)
y=nil
end
for C,D in pairs(i)do
local E=AttrSoulSkillCheckCellDetail:new()
E:setData({title=y and lang("translate_2602"),key=C,base=D or 0})
a.listView:pushBackCustomItem(E)
y=nil
end
local F=AttrSoulSkillCheckCellSuit:new()
F:setData2(a.info)
a.listView:pushBackCustomItem(F)
end
_B(_M,"dispose",224) end)
_R("game/modules/soulSkill/SoulSkillPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SoulSkillMainItem=_RM"soulSkill.soulSkillMain.SoulSkillMainItem"
SoulSkillComposeItem=_RM"soulSkill.soulSkillCompose.SoulSkillComposeCompnent"
SoulSkillResolveCompnent=_RM"soulSkill.soulSkillResolve.SoulSkillResolveCompnent"
SoulSkillRebornCompnent=_RM"soulSkill.soulSkillReborn.SoulSkillRebornCompnent"
TAB_SOUL_SKILL=1
TAB_COMPOUND=2
TAB_RECYCLE=3
TAB_REBORN=4
function getName(a)return g.panelNameConst.soulSkillPanel end
function dispose(a)
for b,c in pairs(a.spriteMap)do
if c.dispose then
c:dispose()
c=nil
end
end
a.current=nil
a.spriteMap=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a:_initLayout()
a:_initButtons()
a.pos=c
a:_initPanel()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_bg")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.btnSoulSkill=a.panel:getUIByName("Button_soul_skill")
a.btnCompound=a.panel:getUIByName("Button_compound")
a.btnRecycle=a.panel:getUIByName("Button_recycle")
a.panelBase=a.panel:getUIByName("Panel_base")
a.Button_rebirth=a.panel:getUIByName("Button_rebirth")
a.spriteClasses={
[TAB_SOUL_SKILL]=SoulSkillMainItem,
[TAB_COMPOUND]=SoulSkillComposeItem,
[TAB_RECYCLE]=SoulSkillResolveCompnent,
[TAB_REBORN]=SoulSkillRebornCompnent
}
a.spriteMap={}
end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={[a.btnSoulSkill]=5,[a.btnCompound]=5,[a.btnRecycle]=5,[a.Button_rebirth]=5}
a.tabButtons:setTouchBeginSoundMap(b)
local c={}
c[a.btnSoulSkill]=function()a:onTab(TAB_SOUL_SKILL)end
c[a.btnCompound]=function()a:onTab(TAB_COMPOUND)end
c[a.btnRecycle]=function()a:onTab(TAB_RECYCLE)end
c[a.Button_rebirth]=function()a:onTab(TAB_REBORN)end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.btnSoulSkill)
end
function _initPanel(a)
local b
if a.pos then
b=0
for c=1,a.pos do
if g.mainData.heroFormationData:getHeroInfo(c)then
b=b+1
end
end
end
a:onTab(TAB_SOUL_SKILL,b)
end
function onTab(a,b,c)
if a.current and a.current==b then return end
a.current=b
for d,e in pairs(a.spriteMap)do
if d~=b then
e:setVisible(false)
e:beHiden()
end
end
if not a.spriteMap[b]then
local f=a.spriteClasses[b]:new(b==TAB_SOUL_SKILL and c)
a.spriteMap[b]=f
a.panelBase:addChild(f)
end
a.spriteMap[b]:setVisible(true)
a.spriteMap[b]:beShowed()
end
function _creatEventTb(a)
local b={}
b.Button_exit=function()a:close()end
b["Button_help"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,69)end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_exit=4
b.Button_help=2
return b
end end)
_R("game/modules/soulSkill/SoulSkillPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SoulSkillProxy=_RM"soulSkill.SoulSkillProxy"
AttrSoulSkillCheckCellDetail=_RM"soulSkill.component.AttrSoulSkillCheckCellDetail"
AttrSoulSkillCheckCellSuit=_RM"soulSkill.component.AttrSoulSkillCheckCellSuit"
AttrSoulSkillCheckCellSuitSkill=_RM"soulSkill.component.AttrSoulSkillCheckCellSuitSkill"
SoulSkillItemIcon=_RS"itemIcon.SoulSkillItemIcon"
function getName(a)return g.panelNameConst.soulSkillPreviewPanel end
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b)
a.item=c
a.proxy=SoulSkillProxy:ins()
a:_initLayout()
a:_initUp()
a:_initInfo()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_check_soul_skill")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_check_soul_skill")
a.imgIcon=a.panel:getUIByName("Image_icon")
a.lblName=a.panel:getUIByName("Label_name")
a.lblSeat=a.panel:getUIByName("Label_seat")
end
function _initUp(a)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
end
a._icon=SoulSkillItemIcon:new()
a._icon:setItemInfo(a.item,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a._icon:showStar()
a.imgIcon:addChild(a._icon)
a.lblName:setText(a.item.dbItem.name)
a.lblName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))
a.lblSeat:setText(g.util:getChineseByNum(a.item.dbItem.field)..lang("translate_2605"))
a:showStar(a.item.star_level)
end
_B(_M,"showStar",5969)
function _initInfo(a)
local b={}
local c={}
for d,e in ipairs(a.item.dbItem.base_ids or{})do
c[e[1]]=e[2]
end
local f=a.item.attrMap
if not f then
local h=true
for i,j in pairs(c)do
local k=AttrSoulSkillCheckCellDetail:new()
k:setData({title=h and lang("ui_814"),key=i,base=j})
a.listView:pushBackCustomItem(k)
h=nil
end
else
for l,m in ipairs(f)do
b[m[1]]=(b[m[1]]or 0)+m[2]
end
local n=true
for o,p in pairs(b)do
local q=AttrSoulSkillCheckCellDetail:new()
q:setData({title=n and lang("ui_814"),key=o,base=c[o]or 0,add=p-(c[o]or 0)})
a.listView:pushBackCustomItem(q)
n=nil
end
end
local r=a.item.progressAttrMap or{}
local s=true
for t,u in ipairs(r)do
local v=AttrSoulSkillCheckCellDetail:new()
v:setData({title=s and lang("ui_3319"),key=u[1],base=u[2]})
a.listView:pushBackCustomItem(v)
s=nil
end
local w=a.item.attrSpecial or{}
local x=true
for y,z in pairs(w)do
local A=AttrSoulSkillCheckCellDetail:new()
A:setData({title=x and lang("translate_2602"),key=y,base=z})
a.listView:pushBackCustomItem(A)
x=nil
end
local B=AttrSoulSkillCheckCellSuit:new()
B:setData(a.item)
a.listView:pushBackCustomItem(B)
local C=g.databaseManager.soulSkillSuitReader:getRowById(a.item.dbItem.realSuitId)
for D,E in ipairs(C.suit_skill)do
local F=AttrSoulSkillCheckCellSuitSkill:new()
F:setData(a.item,D)
a.listView:pushBackCustomItem(F)
end
end
_B(_M,"onTab",7108) end)
_R("game/modules/soulSkill/SoulSkillProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function toString()return"SoulSkillProxy"end
function addSoulSkill(a,b,c,d)
g.network:sendMsg(g.netConst.CS_SOULSKILL_ADD,function(a)
local e=g.mainData.heroFormationData.soulSkill[b]
e:addItem(c)
g.mainData.heroFormationData:setAttrSoulSkillGiftAddAllCalculateFlag()
FormationTipUtil:showFcTip()
if e.skill then
g.tipsManager:showAttributeChangeTips({sSSuit={102,2}})
end
if d then d()end
end,{b,c.id})
end
function removeSoulSkill(a,b,c,d)
g.network:sendMsg(g.netConst.CS_SOULSKILL_REMOVE,function(a)
local e=g.mainData.heroFormationData.soulSkill[b]
e:removeItem(c.type)
g.mainData.heroFormationData:setAttrSoulSkillGiftAddAllCalculateFlag()
FormationTipUtil:showFcTip()
if d then d()end
end,{b,c.type})
end
function changeSoulSkill(a,b,c)
g.network:sendMsg(g.netConst.CS_SOULSKILL_ADD,function(a)
local d=g.mainData.heroFormationData.soulSkill[pos]
d:addItem(b)
g.mainData.heroFormationData:setAttrSoulSkillGiftAddAllCalculateFlag()
FormationTipUtil:showFcTip()
if c then c()end
end,{pos,b.id})
end
function isCanLevelUp(a,b,c)
local d,e,f=b:getReinforceExp()
local h=g.soulSkillConst.REINFORCE_ITEM1
local i=g.soulSkillConst.REINFORCE_ITEM2
local j=g.mainData.bagData:getNumByTempId(h)
local k=g.mainData.bagData:getNumByTempId(i)
local l=g.itemFactory:getRecord(h)
local m=g.itemFactory:getRecord(i)
if l.enhance_provide_exp*j+m.enhance_provide_exp*k<f-e then
return false,0
end
if b:isReinforceLimit()then
if c then
g.alertSuspend:showAlert(lang("translate_2615"))
end
return false,-1
end
return true,1
end
function levelUp(a,b,c,d)
local e,f=a:isCanLevelUp(b,true)
if not e then
if f==0 then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=g.soulSkillConst.REINFORCE_ITEM1})
end
return
end
local h
if c then
h=5
else
h=1
end
g.network:sendMsg(g.netConst.CS_SOULSKILL_LEVEL_UP,function(a)
b:setReinforceLevel(a.level,a.exp)
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_SOUL_SKILL_UPDATE)
if d then d()end
end,{b.id,h})
end
function starUp(a,b,c,d)
local e=c[1]
local f=c[2]
local h=c[3]
local i
for j,k in ipairs(b.dbItem.star_attrs)do
if k[1]==b.progress_level+1 then
i=g.databaseManager.soulSkillStarReader:getRowById(k[2])
end
end
if b:isCanProgressUp(true)then
if not i then return end
if i.star_itself_cost and i.star_itself_cost>0 then
if i.star_itself_cost~=#e then
g.alertSuspend:showAlert(lang("translate_4277"))
return
end
if i.star_others_cost and i.star_others_cost[1]then
if i.star_others_cost[1][2]~=#f then
g.alertSuspend:showAlert(lang("translate_4277"))
return
end
if i.star_others_cost[2]and i.star_others_cost[2][2]~=#h then
g.alertSuspend:showAlert(lang("translate_4277"))
return
end
end
elseif i.star_others_cost and i.star_others_cost[1]then
if i.star_others_cost[1]and i.star_others_cost[1][2]~=#e then
g.alertSuspend:showAlert(lang("translate_4277"))
return
end
if i.star_others_cost[2]and i.star_others_cost[2][2]~=#f then
g.alertSuspend:showAlert(lang("translate_4277"))
return
end
end
g.network:sendMsg(g.netConst.CS_SOULSKILL_STAR_UP,function(a)
b:setProgressLevel(b.progress_level+1)
g.mainData.heroFormationData:setAttrSoulSkillGiftAddAllCalculateFlag()
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_SOUL_SKILL_UPDATE)
if d then d()end
end,{b.id,g.util:mergeTable(g.util:mergeTable(e,f),h)})
end
end
function awakeUp(a,b,c,d)
local e=c[1]
local f=c[2]
local h=c[3]
local i
for j,k in ipairs(b.dbItem.awake_attrs)do
if k[1]==b.awake_level+1 then
i=g.databaseManager.soulSkillAwakeReader:getRowById(k[2])
end
end
if b:isCanAwakeUp(true)then
if not i then return end
if i.awake_itself_cost and i.awake_itself_cost>0 then
if i.awake_itself_cost~=#e then
g.alertSuspend:showAlert(lang("translate_4277"))
return
end
if i.awake_others_cost and i.awake_others_cost[1]then
if i.awake_others_cost[1][2]~=#f then
g.alertSuspend:showAlert(lang("translate_4277"))
return
end
if i.awake_others_cost[2]and i.awake_others_cost[2][2]~=#h then
g.alertSuspend:showAlert(lang("translate_4277"))
return
end
end
elseif i.awake_others_cost and i.awake_others_cost[1]then
if i.awake_others_cost[1]and i.awake_others_cost[1][2]~=#e then
g.alertSuspend:showAlert(lang("translate_4277"))
return
end
if i.awake_others_cost[2]and i.awake_others_cost[2][2]~=#f then
g.alertSuspend:showAlert(lang("translate_4277"))
return
end
end
g.network:sendMsg(g.netConst.CS_SOULSKILL_AWAKE_UP,function(a)
b:setAwakeLevel(b.awake_level+1)
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_SOUL_SKILL_UPDATE)
if d then d()end
end,{b.id,g.util:mergeTable(g.util:mergeTable(e,f),h)})
end
end
function calculateRed(a)
local b={}
local c={}
local d=g.mainData.bagData:getItemsByType(28)
local e={{0,0,0},{0,0,0},{0,0,0},{0,0,0}}
local f=function(a,b)
if b[1]==0 and b[2]==0 and b[3]==0 then return true end
if not a then return false end
if a.dbItem.quality>b[1]then return true end
if a.dbItem.quality<b[1]then return false end
if a.progress_level>b[2]then return true end
if a.progress_level<b[2]then return false end
if a.reinforce_level>b[2]then return true end
if a.reinforce_level<b[2]then return false end
end
for h,i in ipairs(d)do
if f(i,e[i.type])then
e[i.type]={i.dbItem.quality,i.progress_level,i.reinforce_level}
end
end
for j=1,6 do
local k=g.mainData.heroFormationData:getHeroInfo(j)
if k then table.insert(c,k)end
end
for l,m in ipairs(c)do
local n=m:getSoulSkillInfo()
for o=1,4 do
if f(n:getItem(o),e[o])==false or(n:getItem(o)and a:isCanLevelUp(n:getItem(o)))then
b[l]=b[l]or{}
b[l][o]=true
end
end
end
g.util.dump(e)
return b
end end)
_R("game/modules/soulSkill/SoulSkillSelectCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SoulSkillItemIcon=_RS"itemIcon.SoulSkillItemIcon"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_soul_skill_bag_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a.imageIcon=a._panel:getUIByName("Image_icon")
a._imageChoose=a._panel:getUIByName("Image_chose")
end
function setData(a,b,c)
super.setData(a,b,c)
a.data=b
a.data.index=c
a.index=c
a.id=b.id
a._item=b.item
a:_update()
g.fullScreenTipsManager:regTouchListener(a._panel,
function()sendNotification(g.noteConst.NOTE_SOUL_SKILL_CELL_SELECT,{index=c})end,
function()g.moduleManager.open(g.panelNameConst.soulSkillPreviewPanel,a._item)end)
end
function _update(a)
a._imageChoose:setVisible(a.id==true or a.id==a.index)
a:createIcon(a._item)
end
function createIcon(a,b)
if a._icon==nil then
a._icon=SoulSkillItemIcon:new()
a._icon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)
a.imageIcon:addChild(a._icon)
a._icon:showLevelStarAwake()
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
_B(_M,"setChosen",929,"dispose",3070,"_creatIconPlus",5158) end)
_R("game/modules/soulSkill/SoulSkillSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoulSkillSelectCell=_RM"soulSkill.SoulSkillSelectCell"
function ctor(a,b,c)
super.ctor(a,b)
a.need=c.need or{}
a.ban=c.ban
a.isMustNew=c.isMustNew
a.need.num=a.need.num or 1
a._cb=c.cb
a:initLayout()
a:setOutSideClose(true)
a.chosenNum=0
a:regNoter()
end
function regNoter(a)regNotification(g.noteConst.NOTE_SOUL_SKILL_CELL_SELECT,a.onSelect,a)end
function unregNoter(a)removeNotification(g.noteConst.NOTE_SOUL_SKILL_CELL_SELECT,a)end
function getName(a)return g.panelNameConst.soulSkillSelectPanel end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_soul_skill_bag")
a:addWidget(a._panel)
a._listView=a._panel:getUIByName("ListView_bag")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,nil,80,5,6,80,5)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
a:initListView()
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
end
function initListView(a)
local b={}
local c=g.mainData.bagData:getItemsByType(28)
for d,e in ipairs(c)do
if a.isMustNew and not a:checkNew(e)then
elseif a.ban and a:checkBan(e.id)then
elseif a.need.type and a.need.type==e.type then
table.insert(b,{item=e})
elseif a.need.tid and a.need.tid==e.templateId then
table.insert(b,{item=e})
elseif a.need.quality and a.need.quality==e.dbItem.quality then
table.insert(b,{item=e})
end
end
table.sort(b,function(a,b)
if a.item.dbItem.quality>b.item.dbItem.quality then return true end
if a.item.dbItem.quality<b.item.dbItem.quality then return false end
if a.item.progress_level>b.item.progress_level then return true end
if a.item.progress_level<b.item.progress_level then return false end
if a.item.reinforce_level>b.item.reinforce_level then return true end
if a.item.reinforce_level<b.item.reinforce_level then return false end
return a.item.dbItem.id>b.item.dbItem.id
end)
a._listViewAdapter:resetData(b)
end
function checkBan(a,b)
for c,d in pairs(a.ban)do
if b==d then
return true
end
end
return false
end
function checkNew(a,b)
return b.progress_level==0 and b.reinforce_level==1 and b.reinforce_exp==0
end
function onSelect(a,b)a:_onCellSelected(b.data)end
function _onCellSelected(a,b)
if a.need.num==1 then
if a._chosenId then
local c=a._listViewAdapter._datas[a._chosenId]
c.id=b.index
if a._listViewAdapter:getCellByIndex(a._chosenId)then
a._listViewAdapter:getCellByIndex(a._chosenId):setChosen(false)
end
end
a._chosenId=b.index
local d=a._listViewAdapter._datas[b.index]
d.id=b.index
a._listViewAdapter:getCellByIndex(b.index):setChosen(true)
a._chosenItem={d.item}
else
local e=a._listViewAdapter._datas[b.index]
if e.id==true then
e.id=false
a._listViewAdapter:getCellByIndex(b.index):setChosen(false)
a.chosenNum=a.chosenNum-1
elseif a.chosenNum<a.need.num then
e.id=true
a._listViewAdapter:getCellByIndex(b.index):setChosen(true)
a.chosenNum=a.chosenNum+1
end
end
end
function _createEventTab(a)
local b={}
b["Button_sure"]=function()
local b
local c
if a.need.num==1 then
b=a._chosenItem or{}
if a._chosenItem then
c={a._chosenItem[1].id}
else
c={}
end
else
local d=a._listViewAdapter._datas
b={}
c={}
for e,f in ipairs(d)do
if f.id==true then
table.insert(b,f.item)
table.insert(c,f.item.id)
end
end
end
print("!!!!!!!!!!!!",#b,g.util:tableToString(c))
if a._cb then
a._cb(b,c)
end
a:close()
end
return b
end
_B(_M,"_createTabSound",1975)
function _cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("SoulSkillSelectCell")
if d~=nil then
return d
end
d=SoulSkillSelectCell:new()
d:setCellType("SoulSkillSelectCell")
return d
end
function dispose(a)
a._listViewAdapter:dispose()
a._listViewAdapter=nil
a:unregNoter()
super.dispose(a)
end end)
_R("game/modules/soulSkill/SoulSkillSuitDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
AttrSoulSkillSuitDetailCell=_RM"soulSkill.component.AttrSoulSkillSuitDetailCell"
_B(_M,"ctor",3528)
function getName(a)return g.panelNameConst.soulSkillSuitDetailPanel end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_soul_skill_check_suit_skill")
a:addWidget(a._panel)
a.labelName=a._panel:getUIByName("Label_name")
a.labelSuitName=a._panel:getUIByName("Label_suit_name")
a.imageIcon=a._panel:getUIByName("Image_icon")
a.imageIconFrame=a._panel:getUIByName("Image_icon_bg")
a.listView=a._panel:getUIByName("ListView_check_skill")
a:initListView()
end
function initListView(a)
local b=a.info:getItem(1)and a.info:getItem(1).dbItem.suit_id
baseRecord=g.databaseManager.soulSkillSuitBaseReader:getRowById(b)
local c=g.resPathConst.Icon..baseRecord.small_pic..".png"
a.labelName:setText(baseRecord.name)
a.labelSuitName:setText(baseRecord.name)
a.imageIcon:loadTexture(c)
a.imageIcon:setSize(CCSize(96,96))
local d=a.info.skill
local e=a.info.skillQuality
a.labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(e)))
a.imageIconFrame:loadTexture(string.format("gameImage/frame/frame_%s.png",e))
local f=a.info.skillStar
local h={}
for i,j in ipairs(baseRecord.quality)do
local k=j[2]
local l=g.databaseManager.soulSkillSuitReader:getRowById(k)
table.insert(h,l)
end
for m,n in ipairs(h)do
for o,p in ipairs(n.suit_skill)do
local q=AttrSoulSkillSuitDetailCell:new()
q:setData(n,o,e,f)
a.listView:pushBackCustomItem(q)
end
end
end
_B(_M,"dispose",224) end)
_R("game/modules/soulSkill/component/AttrSoulSkillAttrs",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_attrs")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.labelAttr1=a.panel:getUIByName("Label_attrs1")
a.labelAttr2=a.panel:getUIByName("Label_attrs2")
a.labelAttr3=a.panel:getUIByName("Label_attrs3")
a.labelAttr4=a.panel:getUIByName("Label_attrs4")
a.labelAttrSuit2=a.panel:getUIByName("Label_star_attrs1")
a.labelAttrSuit4=a.panel:getUIByName("Label_star_attrs2")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:creatEventSoundTb())
end
function createEventTable(a)
local b={}
b["Button_check"]=function()
g.moduleManager.open(g.panelNameConst.soulSkillAttrDetailPanel,a.info)
end
return b
end
_B(_M,"creatEventSoundTb",1318)
function setData(a,b)
a.info=b
local c=b.attrMapShow
local d=0
for e,f in pairs(c)do
d=d+1
a["labelAttr"..d]:setText(g.databaseManager.affixReader:getAffixNameById(e)..":"..g.databaseManager.affixReader:getShowValue(e,f))
end
for h=1,4 do
a["labelAttr"..h]:setVisible(h<=d)
end
local i=b._suit2
local j=lang("translate_2610")
if next(i)then
for k,l in ipairs(i)do
j=j..g.databaseManager.affixReader:getAffixNameById(l[1])..":"..g.databaseManager.affixReader:getShowValue(l[1],l[2].." ")
end
else
j=j..lang("ui_2017")
end
local m=b._suit4
local n=lang("translate_2611")
if next(m)then
for o,p in ipairs(m)do
n=n..g.databaseManager.affixReader:getAffixNameById(p[1])..":"..g.databaseManager.affixReader:getShowValue(p[1],p[2].." ")
end
else
n=n..lang("ui_2017")
end
a.labelAttrSuit2:setText(j)
a.labelAttrSuit4:setText(n)
end
_B(_M,"createInstance",239) end)
_R("game/modules/soulSkill/component/AttrSoulSkillCheckCellDetail",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_base_check_cell_base_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.labelTitle=a.panel:getUIByName("Label_1")
a.labelName=a.panel:getUIByName("Label_attr_name")
a.labelBase=a.panel:getUIByName("Label_base")
a.labelAdd=a.panel:getUIByName("Label_level_add")
end
function setData(a,b)
local c=b.title
local d=b.key
local e=b.base
local f=b.add
a.labelTitle:setText(c or"")
a.labelName:setText(g.databaseManager.affixReader:getAffixNameById(d)..":")
a.labelBase:setText(g.databaseManager.affixReader:getShowValue(d,e))
if f then
a.labelAdd:setText(string.format(lang("translate_2606"),g.databaseManager.affixReader:getShowValue(d,f)))
else
a.labelAdd:setVisible(false)
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/soulSkill/component/AttrSoulSkillCheckCellSuit",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_base_check_cell_suit_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.label1=a.panel:getUIByName("Label_suit_attr_name1")
a.label2=a.panel:getUIByName("Label_suit_attr_base1")
a.label3=a.panel:getUIByName("Label_suit_attr_name2")
a.label4=a.panel:getUIByName("Label_suit_attr_base2")
a.label5=a.panel:getUIByName("Label_suit_attr_limit1")
a.label6=a.panel:getUIByName("Label_suit_attr_limit2")
end
function setData(a,b)
a.data=b
local c=b.dbItem.realSuitId
local d=g.databaseManager.soulSkillSuitReader:getRowById(c)
local e={}
e[1]=d.suit_attrs1[1]
e[2]=d.suit_attrs1[2]
e[3]=d.suit_attrs2[1]
e[4]=d.suit_attrs2[2]
for f=1,4 do
local h=e[f][1]
local i=e[f][2]
a["label"..f]:setText(g.databaseManager.affixReader:getAffixNameById(h)..":"..g.databaseManager.affixReader:getShowValue(h,i))
end
local j=b.getSoulSkillInfo and b:getSoulSkillInfo()
local k=0
if j then
k=j.suitNumMap[c]or 0
end
a.label1:setColor(a:_getColor(k>=2))
a.label2:setColor(a:_getColor(k>=2))
a.label3:setColor(a:_getColor(k>=4))
a.label4:setColor(a:_getColor(k>=4))
a.label5:setColor(a:_getColor(k>=2))
a.label6:setColor(a:_getColor(k>=4))
end
function setData2(a,b)
local c=b._suit2
local d=b._suit4
if next(c)then
local e=1
for f,h in pairs(c)do
a["label"..e]:setText(g.databaseManager.affixReader:getAffixNameById(h[1])..":"..g.databaseManager.affixReader:getShowValue(h[1],h[2]))
e=e+1
end
else
a["label".. 1]:setText(lang("ui_2017"))
a["label".. 2]:setText("")
end
if next(d)then
local i=3
for j,k in pairs(d)do
a["label"..i]:setText(g.databaseManager.affixReader:getAffixNameById(k[1])..":"..g.databaseManager.affixReader:getShowValue(k[1],k[2]))
i=i+1
end
else
a["label".. 3]:setText(lang("ui_2017"))
a["label".. 4]:setText("")
end
end
_B(_M,"createInstance",239,"_getColor",4131) end)
_R("game/modules/soulSkill/component/AttrSoulSkillCheckCellSuitSkill",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_base_check_cell_suit_skill")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.labelName=a.panel:getUIByName("Label_suit_skill")
a.imageIcon=a.panel:getUIByName("Image_suit_icon")
a.imageIconFrame=a.panel:getUIByName("Image_suit_icon_bg")
end
function setData(a,b,c)
a.data=b
a.item=b
local d=a.item.dbItem.realSuitId
local e=g.databaseManager.soulSkillSuitReader:getRowById(d)
local f=e.suit_skill
local h
local i=-1
local j=a.item.getSoulSkillInfo and a.item:getSoulSkillInfo()
if j then
h=j.skill
i=j.skillStar or i
end
local k=g.databaseManager.herogiftReader:getRowById(f[c][1])
local l=k.des
if c>i+1 then
l=lang("translate_2607")..(c-1)..lang("translate_2608")..l
end
a.labelName:setText(l)
a.labelName:setFontSize(14)
local m=g.databaseManager.soulSkillSuitBaseReader:getRowById(a.item.dbItem.suit_id)
local n=g.resPathConst.Icon..m.small_pic..".png"
a.imageIcon:loadTexture(n)
a.imageIcon:setScale(0.8)
a.labelName:setColor(a:_getColor(h==f[c][1]))
a.imageIconFrame:loadTexture(string.format("gameImage/frame/frame_%s.png",e.quality))
end
_B(_M,"createInstance",239,"_getColor",4131) end)
_R("game/modules/soulSkill/component/AttrSoulSkillSuitDetailCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_check_suit_skill_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.labelName=a.panel:getUIByName("Label_15")
a.imageIcon=a.panel:getUIByName("Image_suit_icon")
a.imageIconFrame=a.panel:getUIByName("Image_suit_icon_bg")
end
_B(_M,"createInstance",239,"_getColor",4131)
function setData(a,b,c,d,e)
a.data=data
local f=b.suit_skill
local h=g.databaseManager.herogiftReader:getRowById(f[c][1])
local i=h.des
if c>e+1 or b.quality>d then
i=lang("quality")..b.quality..lang("translate_2609")..(c-1)..lang("translate_2608")..i
end
a.labelName:setFontSize(13)
a.labelName:setText(i)
local j=g.resPathConst.Icon..b.small_pic..".png"
a.imageIcon:loadTexture(j)
a.imageIcon:setScale(0.8)
a.labelName:setColor(a:_getColor(c==e+1 and d==b.quality))
a.imageIconFrame:loadTexture(string.format("gameImage/frame/frame_%s.png",b.quality))
end end)
_R("game/modules/soulSkill/component/AttrSoulSkillSuitSkill",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_suit_skill")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.labelDes=a.panel:getUIByName("Label_suit_skill")
a.btnCheck=a.panel:getUIByName("Button_check")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:creatEventSoundTb())
end
function setData(a,b)
a.info=b
local c=b.skill
if c then
local d=g.databaseManager.herogiftReader:getRowById(c).des
a.labelDes:setFontSize(12)
a.labelDes:setText(d)
a.btnCheck:setTouchEnabled(true)
else
a.labelDes:setText(lang("ui_2017"))
a.btnCheck:setTouchEnabled(false)
end
end
_B(_M,"createInstance",239)
function _creatEventTb(a)
local b={}
b["Button_check"]=function()
g.moduleManager.open(g.panelNameConst.soulSkillSuitDetailPanel,a.info)
end
return b
end
_B(_M,"creatEventSoundTb",1318) end)
_R("game/modules/soulSkill/component/SoulSkillBaseCompnent",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"beHiden",2,"beShowed",2) end)
_R("game/modules/soulSkill/soulSkillBag/SoulSkillBagAlertCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_bag_cell")
a:addChild(a.panel)
a.Image_icon=a.panel:getUIByName("Image_icon")
a.Image_quality=a.panel:getUIByName("Image_quality")
a.Image_chose=a.panel:getUIByName("Image_chose")
a:setSize(CCSize(80,80))
end
function setData(a,b,c)
super.setData(a,b,c)
a.bagItemData=b
a.index=c
a.Image_icon:removeAllChildrenWithCleanup(true)
a._icon=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,a.bagItemData.dbItem.id,0},g.priceTypeConst.TYPE_4,false)
a.Image_icon:addChild(a._icon)
g.fullScreenTipsManager:regTouchListener(a._icon,function()a:_clickHandlr()end,
function()g.moduleManager.open(g.panelNameConst.soulSkillPreviewPanel,a.bagItemData)end)
end
function _clickHandlr(a)
Logger.showTrace("-======点击事件")
if a.clickTouchHandler then
a.clickTouchHandler(a,a.bagItemData)
end
end
function setSelected(a)a.Image_chose:setVisible(true)end
_B(_M,"cancelSelected",600) end)
_R("game/modules/soulSkill/soulSkillBag/SoulSkillBagAlertPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoulSkillBagAlertCell=_RM"soulSkill.soulSkillBag.SoulSkillBagAlertCell"
function getName(a)return g.panelNameConst.soulSkillBagAlertPanel end
_B(_M,"dispose",224,"_addNote",1427,"_removeNote",841)
function ctor(a,b,c)
super.ctor(a,b)
local d=c or{}
a._getDataListFun=d.getDataFun
a._itemSelectCallBack=d.itemSelectCallBack
a:_initLayout()
a:_freshPanel()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_bag")
a:addWidget(a.panel)
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
a.ListView_bag=a.panel:getUIByName("ListView_bag")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_bag,nil,80,5,6,80,5)
a._listView:regCellCreater(a._cellCreater,a)
end
function _freshPanel(a)
local b={}
if a._getDataListFun then
b=a._getDataListFun()
else
local c=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_SOUL_SKILL)
for d,e in pairs(c)do
table.insert(b,e)
end
end
table.sort(b,function(a,b)
if a.dbItem.quality>b.dbItem.quality then return true end
if a.dbItem.quality<b.dbItem.quality then return false end
if a.progress_level>b.progress_level then return true end
if a.progress_level<b.progress_level then return false end
if a.reinforce_level>b.reinforce_level then return true end
if a.reinforce_level<b.reinforce_level then return false end
return a.dbItem.id>b.dbItem.id
end)
a._listView:resetData(b)
end
function _suitIconCellSelectHandler(a,b,c)
Logger.showTrace("============怎么回事 = _suitIconCellSelectHandler")
if a._selectCell then
a._selectCell:cancelSelected()
end
a._selectCell=b
a._selectCell:setSelected()
a._selectData=c
end
function _cellCreater(a)
local b=a._listView:getCellByCellTypeFromPool("SoulSkillBagAlertCell")
if b~=nil then
return b
end
b=SoulSkillBagAlertCell:new()
b.clickTouchHandler=function(b,c)a:_suitIconCellSelectHandler(b,c)end
b:setCellType("SoulSkillBagAlertCell")
return b
end
function _noteBagChangeHandler(a)a:_freshPanel()end
function _btnSureHandler(a)
if a._itemSelectCallBack and a._selectData then
a._itemSelectCallBack(a._selectData)
end
a:close()
end
function _createTabEvent(a)
local b={}
b.Button_sure=function()a:_btnSureHandler()end
return b
end
function _createTabSound(a)
local b={}
b.Button_sure=2
return b
end end)
_R("game/modules/soulSkill/soulSkillCheck/SoulSkillAwakeAttrCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1017)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_star_attrs")
a:addChild(a.panel)
a.labelTitle=a.panel:getUIByName("Label_star_attr_title")
a.labelName=a.panel:getUIByName("Label_attrs_name")
a.labelNum=a.panel:getUIByName("Label_star_attr")
a.labelDes=a.panel:getUIByName("Label_star_attr_limit")
end
function setData(a,b)
a.labelTitle:setText(b.title or"")
a.labelName:setText(g.databaseManager.affixReader:getAffixNameById(b.key)..":")
a.labelNum:setText(g.databaseManager.affixReader:getShowValue(b.key,b.value))
a.labelDes:setText(b.des or"")
end
_B(_M,"dispose",224) end)
_R("game/modules/soulSkill/soulSkillCheck/SoulSkillAwakeItem",function(...) module(...,_SU"BaseUI",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoulSkillAwakeAttrCell=_RM"soulSkill.soulSkillCheck.SoulSkillAwakeAttrCell"
SoulSkillItemIcon=_RS"itemIcon.SoulSkillItemIcon"
SoulSkillProxy=_RM"soulSkill.SoulSkillProxy"
function ctor(a,b)
super.ctor(a)
a.item=b
a.proxy=SoulSkillProxy:ins()
a:initPanel()
a.banId1={}
a.banId2={}
a.banId3={}
a.costIds1={}
a.costIds2={}
a.costIds3={}
a:updateValue()
regNotification(g.noteConst.BAG_DATA_CHANGE,a.resetAll,a)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_awake")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.listView=a.panel:getUIByName("ListView_attrs")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView,SoulSkillAwakeAttrCell,30,0,1,400,0)
a.imageIcon1=a.panel:getUIByName("Image_exp1")
a.imageIcon2=a.panel:getUIByName("Image_exp2")
a.imageIcon3=a.panel:getUIByName("Image_exp3")
a.imagePlus1=a.panel:getUIByName("Image_plus1")
a.imagePlus2=a.panel:getUIByName("Image_plus2")
a.imagePlus3=a.panel:getUIByName("Image_plus3")
a.imagePlus1:setVisible(false)
a.imagePlus2:setVisible(false)
a.imagePlus3:setVisible(false)
a.icon1=SoulSkillItemIcon:new()
a.icon2=SoulSkillItemIcon:new()
a.icon3=SoulSkillItemIcon:new()
a.imageIcon1:addChild(a.icon1)
a.imageIcon2:addChild(a.icon2)
a.imageIcon3:addChild(a.icon3)
a.buttonUp=a.panel:getUIByName("Button_levelUp")
a.labelAwake1=a.panel:getUIByName("Label_awake")
a.labelAwake2=a.panel:getUIByName("Label_awake_next")
end
function updateValue(a)
local b=a.item.dbItem.awake_limit
local c=a.item.awake_level
local d=math.min(c+1,b)
a.labelAwake1:setText(c)
a.labelAwake2:setText(d)
local e={}
for f,g in pairs(a.item.dbItem.attrAwakeBaseMap[d])do
table.insert(e,{title=lang("ui_814"),key=f,value=g})
end
for h,i in pairs(a.item.dbItem.attrAwakePercentMap[d])do
table.insert(e,{title=lang("translate_2632"),key=h,value=i})
end
a._listViewAdapter:resetData(e)
a:updateItem(d)
end
function updateItem(a,b)
local c=a.item.dbItem.awake_attrs or{}
local d
a.need={}
for e,f in ipairs(c)do
if f[1]==b then
d=g.databaseManager.soulSkillAwakeReader:getRowById(f[2])
break
end
end
if not d or a.item.awake_level==b then
for h=1,3 do
a["imageIcon"..h]:setVisible(false)
end
a.buttonUp:setVisible(false)
return
else
a.buttonUp:setVisible(true)
end
if d.awake_itself_cost and d.awake_itself_cost>0 then
a.need[1]={tid=a.item.templateId,num=d.awake_itself_cost}
a.icon1:setTempId(a.item.templateId,80)
local i=#a.costIds1>=d.awake_itself_cost
a.icon1:setLableText(#a.costIds1 .."/"..d.awake_itself_cost,i and ccc3(255,255,255)or ccc3(255,0,0))
if d.awake_others_cost and d.awake_others_cost[1]then
local j=d.awake_others_cost[1][1]
local k=d.awake_others_cost[1][2]
a.need[2]={quality=j,num=k}
a.icon2:setToken(j,80)
local l=#a.costIds2>=k
a.icon2:setLableText(#a.costIds2 .."/"..k,l and ccc3(255,255,255)or ccc3(255,0,0))
if d.awake_others_cost[2]then
local m=d.awake_others_cost[2][1]
local n=d.awake_others_cost[2][2]
a.need[3]={quality=m,num=n}
a.icon3:setToken(m,80)
local o=#a.costIds3>=n
a.icon3:setLableText(#a.costIds3 .."/"..n,o and ccc3(255,255,255)or ccc3(255,0,0))
end
end
elseif d.awake_others_cost and d.awake_others_cost[1]then
local p=d.awake_others_cost[1][1]
local q=d.awake_others_cost[1][2]
a.need[1]={quality=p,num=q}
a.icon1:setToken(p,80)
local r=#a.costIds1>=q
a.icon1:setLableText(#a.costIds1 .."/"..q,r and ccc3(255,255,255)or ccc3(255,0,0))
if d.awake_others_cost[2]then
local s=d.awake_others_cost[2][1]
local t=d.awake_others_cost[2][2]
a.need[2]={quality=s,num=t}
a.icon2:setToken(s,80)
local u=#a.costIds2>=t
a.icon2:setLableText(#a.costIds2 .."/"..t,u and ccc3(255,255,255)or ccc3(255,0,0))
end
end
for v=1,3 do
if not a.need[v]or a.item.awake_level>=a.item:getAwakeMax()then
a["imageIcon"..v]:setVisible(false)
else
a["imageIcon"..v]:setVisible(true)
end
end
end
_B(_M,"onExit",2,"dispose",2716,"createInstance",239)
function _creatEventTb(a)
local function b(a,b)
local c={}
local d={}
for e,f in pairs(a)do
if not c[f]then
table.insert(d,f)
c[f]=true
end
end
for g,h in pairs(b)do
if not c[h]then
table.insert(d,h)
c[h]=true
end
end
return d
end
local c={}
local d=function(b,c)
a.costIds1=c
a.banId2=c
a.banId3=c
local d=#c>=a.need[1].num and ccc3(255,255,255)or ccc3(255,0,0)
local e=#c.."/"..a.need[1].num
a.icon1:setLableText(e,d)
end
local e=function(c,d)
a.costIds2=d
a.banId1=b(a.banId1,d)
local e=#d>=a.need[2].num and ccc3(255,255,255)or ccc3(255,0,0)
local f=#d.."/"..a.need[2].num
a.icon2:setLableText(f,e)
end
local f=function(c,d)
a.costIds3=d
a.banId1=b(a.banId1,d)
local e=#d>=a.need[3].num and ccc3(255,255,255)or ccc3(255,0,0)
local f=#d.."/"..a.need[3].num
a.icon3:setLableText(f,e)
end
local h=function()
a.costIds1={}
a.costIds2={}
a.costIds3={}
a.banId1={}
a.banId2={}
a.banId3={}
a:updateValue()
end
c["Image_exp1"]=function()
d({},{})
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need=a.need[1],ban=a.banId1,cb=d,isMustNew=true})
end
c["Image_exp2"]=function()
e({},{})
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need=a.need[2],ban=a.banId2,cb=e,isMustNew=true})
end
c["Image_exp3"]=function()
f({},{})
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need=a.need[3],ban=a.banId3,cb=f,isMustNew=true})
end
c["Button_levelUp"]=function()
a.proxy:awakeUp(a.item,{a.costIds1,a.costIds2,a.costIds3},h)
end
return c
end
_B(_M,"_creatEventSoundTb",3836)
function resetAll(a)
a.costIds1={}
a.costIds2={}
a.costIds3={}
a.banId1={}
a.banId2={}
a.banId3={}
a:updateValue()
end end)
_R("game/modules/soulSkill/soulSkillCheck/SoulSkillCheckPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
SoulSkillProxy=_RM"soulSkill.SoulSkillProxy"
SoulSkillLevelItem=_RM"soulSkill.soulSkillCheck.SoulSkillLevelItem"
SoulSkillStarItem=_RM"soulSkill.soulSkillCheck.SoulSkillStarItem"
SoulSkillAwakeItem=_RM"soulSkill.soulSkillCheck.SoulSkillAwakeItem"
AttrSoulSkillCheckCellDetail=_RM"soulSkill.component.AttrSoulSkillCheckCellDetail"
AttrSoulSkillCheckCellSuit=_RM"soulSkill.component.AttrSoulSkillCheckCellSuit"
AttrSoulSkillCheckCellSuitSkill=_RM"soulSkill.component.AttrSoulSkillCheckCellSuitSkill"
SoulSkillItemIcon=_RS"itemIcon.SoulSkillItemIcon"
TAB_INFO=1
TAB_LEVEL=2
TAB_STAR=3
TAB_AWAKE=4
function getName(a)return g.panelNameConst.soulSkillCheckPanel end
function dispose(a)
a:unregNoter()
for b=TAB_LEVEL,TAB_AWAKE do
if a.spriteMap[b]then
a.spriteMap[b]:dispose()
end
end
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b)
a.item=c
a.proxy=SoulSkillProxy:ins()
a:_initLayout()
a:_initButtons()
a:_initUp()
a:_initInfo()
a:setOutSideClose(true)
a:regNoter()
end
function regNoter(a)regNotification(g.noteConst.NOTE_SOUL_SKILL_UPDATE,a.onUpdate,a)end
function unregNoter(a)removeNotification(g.noteConst.NOTE_SOUL_SKILL_UPDATE,a)end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_base_check")
a:addWidget(a.panel)
a.panel:setTouchEnabled(false)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.btnInfo=a.panel:getUIByName("Button_main")
a.btnLevel=a.panel:getUIByName("Button_level")
a.btnStar=a.panel:getUIByName("Button_star")
a.btnAwake=a.panel:getUIByName("Button_awake")
a.btnBagInfo=a.panel:getUIByName("Button_bag_main")
a.listView=a.panel:getUIByName("ListView_attrs")
a.imgIcon=a.panel:getUIByName("Image_icon")
a.lblName=a.panel:getUIByName("Label_name")
a.lblSeat=a.panel:getUIByName("Label_seat")
a.panelFormation=a.panel:getUIByName("Panel_button")
a.panelBag=a.panel:getUIByName("Panel_button_bag")
a.panelStar=a.panel:getUIByName("Panel_star")
a.spriteClasses={
[TAB_LEVEL]=SoulSkillLevelItem,
[TAB_STAR]=SoulSkillStarItem,
[TAB_AWAKE]=SoulSkillAwakeItem
}
a.spriteMap={}
a.pos=ccp(a.listView:getPosition())
end
function _initButtons(a)
if a.item.formationPos then
a.panelFormation:setVisible(true)
a.panelBag:setVisible(false)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={[a.btnInfo]=5,[a.btnLevel]=5,[a.btnStar]=5,[a.btnAwake]=5}
a.tabButtons:setTouchBeginSoundMap(b)
local c={}
c[a.btnInfo]=function()a:onTab(TAB_INFO)end
c[a.btnLevel]=function()a:onTab(TAB_LEVEL)end
c[a.btnStar]=function()a:onTab(TAB_STAR)end
c[a.btnAwake]=function()a:onTab(TAB_AWAKE)end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.btnInfo)
if not a.item.dbItem.star_limit or a.item.dbItem.star_limit and a.item.dbItem.star_limit<=0 then
a.btnStar:setVisible(false)
else
a.btnStar:setVisible(true)
end
if not a.item.dbItem.awake_limit or a.item.dbItem.awake_limit and a.item.dbItem.awake_limit<=0 then
a.btnAwake:setVisible(false)
else
a.btnAwake:setVisible(true)
end
local d=g.mainData.userdata.currentConfig["soul_skill_awake_level"]
if g.mainData.userdata.level<d then
a.tabButtons:setDefaultBan({[a.btnAwake]=function()
g.alertSuspend:showAlert(string.format(lang("translate_2633"),d))
end})
end
else
a.panelFormation:setVisible(false)
a.panelBag:setVisible(true)
a.tabButtons2=TabButtonList:new()
a.tabButtons2:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons2:setDefaultSelect(a.btnBagInfo)
end
end
function _initUp(a)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
end
a._icon=SoulSkillItemIcon:new()
a._icon:setItemInfo(a.item,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a._icon:showStar()
a.imgIcon:addChild(a._icon)
a.lblName:setText(a.item.dbItem.name)
a.lblName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))
a.lblSeat:setText(g.util:getChineseByNum(a.item.type)..lang("translate_2605"))
a:showStar(a.item.star_level)
end
_B(_M,"showStar",5969)
function _initInfo(a)
a.spriteMap[TAB_INFO]=a.listView
local b={}
for c,d in ipairs(a.item.attrMap)do
b[d[1]]=(b[d[1]]or 0)+d[2]
end
local e={}
for f,h in ipairs(a.item.dbItem.base_ids)do
e[h[1]]=h[2]
end
local i=true
for j,k in pairs(b)do
local l=AttrSoulSkillCheckCellDetail:new()
l:setData({title=i and lang("ui_814"),key=j,base=e[j]or 0,add=k-(e[j]or 0)})
a.listView:pushBackCustomItem(l)
i=nil
end
local m=a.item.progressAttrMap
local n=true
for o,p in ipairs(m)do
local q=AttrSoulSkillCheckCellDetail:new()
q:setData({title=n and lang("ui_3319"),key=p[1],base=p[2]})
a.listView:pushBackCustomItem(q)
n=nil
end
local r=a.item.attrSpecial
local s=true
for t,u in pairs(r)do
local v=AttrSoulSkillCheckCellDetail:new()
v:setData({title=s and lang("translate_2602"),key=t,base=u})
a.listView:pushBackCustomItem(v)
s=nil
end
local w=a.item.awakeAttrMap
local x=a.item.awakeAttrPercentMap
local y=true
for z,A in ipairs(w)do
local B=AttrSoulSkillCheckCellDetail:new()
B:setData({title=y and lang("translate_2632"),key=A[1],base=A[2]})
a.listView:pushBackCustomItem(B)
y=nil
end
for C,D in ipairs(x)do
local E=AttrSoulSkillCheckCellDetail:new()
E:setData({title=y and lang("translate_2632"),key=D[1],base=D[2]})
a.listView:pushBackCustomItem(E)
y=nil
end
local F=AttrSoulSkillCheckCellSuit:new()
F:setData(a.item)
a.listView:pushBackCustomItem(F)
local G=g.databaseManager.soulSkillSuitReader:getRowById(a.item.dbItem.realSuitId)
for H,I in ipairs(G.suit_skill)do
local J=AttrSoulSkillCheckCellSuitSkill:new()
J:setData(a.item,H)
a.listView:pushBackCustomItem(J)
end
end
_B(_M,"onTab",7108)
function _creatEventTb(a)
local b={}
b.Button_change=function()
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need={type=a.item.type},cb=function(b,c)
if b[1]then
sendNotification(g.noteConst.NOTE_SOUL_SKILL_ADD,{item=b[1]})
a:close()
end
end})
end
b.Button_bag_change=function()sendNotification(g.noteConst.NOTE_SOUL_SKILL_ADD,{item=a.item})a:close()end
b.Button_take_off=function()sendNotification(g.noteConst.NOTE_SOUL_SKILL_REMOVE,{item=a.item})a:close()end
return b
end
function _creatEventSoundTb(a)
local b={}
b.Button_change=2
b.Button_bag_change=2
b.Button_take_off=2
return b
end
function onUpdate(a)
a:_initUp()
a.listView:removeAllItems()
a:_initInfo()
for b,c in ipairs({TAB_LEVEL,TAB_STAR})do
if a.spriteMap[c]then
a.spriteMap[c]:updateValue()
end
end
end end)
_R("game/modules/soulSkill/soulSkillCheck/SoulSkillLevelAttrCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1017)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_level_attrs")
a:addChild(a.panel)
a.labelName=a.panel:getUIByName("Label_attrs_name")
a.labelNum1=a.panel:getUIByName("Label_now")
a.labelNum2=a.panel:getUIByName("Label_next")
end
_B(_M,"setData",6728,"dispose",224) end)
_R("game/modules/soulSkill/soulSkillCheck/SoulSkillLevelItem",function(...) module(...,_SU"BaseUI",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoulSkillLevelAttrCell=_RM"soulSkill.soulSkillCheck.SoulSkillLevelAttrCell"
BaseItemIcon=_RS"itemIcon.MaterialIcon"
SoulSkillProxy=_RM"soulSkill.SoulSkillProxy"
function ctor(a,b)
super.ctor(a)
a.item=b
a.proxy=SoulSkillProxy:ins()
a:initPanel()
a:updateValue()
regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateItem,a)
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_level")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.listView=a.panel:getUIByName("ListView_attrs")
a.labelLevel=a.panel:getUIByName("Label_level")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView,SoulSkillLevelAttrCell,30,0,1,400,0)
a.imageIcon1=a.panel:getUIByName("Image_exp1")
a.imageIcon2=a.panel:getUIByName("Image_exp2")
a.imagePlus1=a.panel:getUIByName("Image_plus1")
a.imagePlus2=a.panel:getUIByName("Image_plus2")
a.imagePlus1:setVisible(false)
a.imagePlus2:setVisible(false)
a.icon1=BaseItemIcon:new()
a.icon2=BaseItemIcon:new()
a.imageIcon1:addChild(a.icon1)
a.imageIcon2:addChild(a.icon2)
a.bar=a.panel:getUIByName("ProgressBar_7")
a.labelExp=a.panel:getUIByName("Label_exp")
a:updateItem()
end
function updateValue(a)
local b,c,d=a.item:getReinforceExp()
a.labelLevel:setText(b)
a.labelExp:setText(c.."/"..d)
a.bar:setPercent(c/d*100)
local e=a.item.attrMap
if a.item:isReinforceLimit()then
a.labelExp:setText("Max")
end
a._listViewAdapter:resetData(e)
end
function updateItem(a)
local b=g.soulSkillConst.REINFORCE_ITEM1
local c=g.soulSkillConst.REINFORCE_ITEM2
local d=g.mainData.bagData:getNumByTempId(b)
local e=g.mainData.bagData:getNumByTempId(c)
a.icon1:setTemplateId(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80,d)
a.icon2:setTemplateId(c,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80,e)
if d<=0 then
g.util:shader(a.icon1,1,true)
else
g.util:shader(a.icon1,0,true)
end
if e<=0 then
g.util:shader(a.icon2,1,true)
else
g.util:shader(a.icon2,0,true)
end
end
_B(_M,"onExit",2,"dispose",2716,"createInstance",239)
function _creatEventTb(a)
local b={}
local c=function()
a:updateValue()
end
b["Button_levelUpFive"]=function()
a.proxy:levelUp(a.item,true,c)
end
b["Button_levelUp"]=function()
a.proxy:levelUp(a.item,false,c)
end
b.Image_exp1=function()
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=g.soulSkillConst.REINFORCE_ITEM1})
end
b.Image_exp2=function()
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=g.soulSkillConst.REINFORCE_ITEM2})
end
return b
end
function _creatEventSoundTb(a)
local b={}
b["Button_levelUpFive"]=2
b["Button_levelUp"]=2
b["Image_exp1"]=58
b["Image_exp2"]=58
return b
end end)
_A("game/modules/soulSkill/soulSkillCheck/SoulSkillStarAttrCell","game/modules/soulSkill/soulSkillCheck/SoulSkillAwakeAttrCell")
_R("game/modules/soulSkill/soulSkillCheck/SoulSkillStarItem",function(...) module(...,_SU"BaseUI",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoulSkillStarAttrCell=_RM"soulSkill.soulSkillCheck.SoulSkillStarAttrCell"
SoulSkillItemIcon=_RS"itemIcon.SoulSkillItemIcon"
SoulSkillProxy=_RM"soulSkill.SoulSkillProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
function ctor(a,b)
super.ctor(a)
a.item=b
a.proxy=SoulSkillProxy:ins()
a:initPanel()
a.banId1={}
a.banId2={}
a.banId3={}
a.costIds1={}
a.costIds2={}
a.costIds3={}
a:updateValue()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_star")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.listView=a.panel:getUIByName("ListView_attrs")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView,SoulSkillStarAttrCell,30,0,1,400,0)
a.imageIcon1=a.panel:getUIByName("Image_exp1")
a.imageIcon2=a.panel:getUIByName("Image_exp2")
a.imageIcon3=a.panel:getUIByName("Image_exp3")
a.imagePlus1=a.panel:getUIByName("Image_plus1")
a.imagePlus2=a.panel:getUIByName("Image_plus2")
a.imagePlus3=a.panel:getUIByName("Image_plus3")
a.imagePlus1:setVisible(false)
a.imagePlus2:setVisible(false)
a.imagePlus3:setVisible(false)
a.icon1=SoulSkillItemIcon:new()
a.icon2=SoulSkillItemIcon:new()
a.icon3=SoulSkillItemIcon:new()
a.imageIcon1:addChild(a.icon1)
a.imageIcon2:addChild(a.icon2)
a.imageIcon3:addChild(a.icon3)
a.buttonUp=a.panel:getUIByName("Button_levelUp")
a.panelStar1=a.panel:getUIByName("Panel_star_now")
a.panelStar2=a.panel:getUIByName("Panel_star_next")
a.star1=PetAdvanceStarView:new()
a.star2=PetAdvanceStarView:new()
a.star1:regUI(a.panelStar1,a.panelStar1:getSize().width,2)
a.star2:regUI(a.panelStar2,a.panelStar2:getSize().width,2)
end
function updateValue(a)
local b=a.item.dbItem.star_limit
local c=a.item.progress_level
local d=math.min(c+1,b)
a.star1:setStarNum(c)
a.star2:setStarNum(d)
local e={}
for f,h in pairs(a.item.dbItem.attrStarBaseMap[d])do
table.insert(e,{title=lang("ui_814"),key=f,value=h})
end
for i,j in pairs(a.item.dbItem.attrStarGrowMap[d])do
table.insert(e,{title=lang("translate_2603"),key=i,value=j})
end
for k,l in pairs(a.item.dbItem.star_attrs or{})do
if l[1]==d then
local m=g.databaseManager.soulSkillStarReader:getRowById(l[2])
if m.star_attrs and next(m.star_attrs)then
for n,o in ipairs(m.star_attrs)do
table.insert(e,{title=n==1 and lang("translate_2602"),key=o[1],value=o[2],des=d>c and d..lang("translate_2604")})
end
end
end
end
a._listViewAdapter:resetData(e)
a:updateItem(d)
end
function updateItem(a,b)
local c=a.item.dbItem.star_attrs or{}
local d
a.need={}
for e,f in ipairs(c)do
if f[1]==b then
d=g.databaseManager.soulSkillStarReader:getRowById(f[2])
break
end
end
if not d or a.item.progress_level==b then
for h=1,3 do
a["imageIcon"..h]:setVisible(false)
end
a.buttonUp:setVisible(false)
return
else
a.buttonUp:setVisible(true)
end
if d.star_itself_cost and d.star_itself_cost>0 then
a.need[1]={tid=a.item.templateId,num=d.star_itself_cost}
a.icon1:setTempId(a.item.templateId,80)
local i=#a.costIds1>=d.star_itself_cost
a.icon1:setLableText(#a.costIds1 .."/"..d.star_itself_cost,i and ccc3(255,255,255)or ccc3(255,0,0))
if d.star_others_cost and d.star_others_cost[1]then
local j=d.star_others_cost[1][1]
local k=d.star_others_cost[1][2]
a.need[2]={quality=j,num=k}
a.icon2:setToken(j,80)
local l=#a.costIds2>=k
a.icon2:setLableText(#a.costIds2 .."/"..k,l and ccc3(255,255,255)or ccc3(255,0,0))
if d.star_others_cost[2]then
local m=d.star_others_cost[2][1]
local n=d.star_others_cost[2][2]
a.need[3]={quality=m,num=n}
a.icon3:setToken(m,80)
local o=#a.costIds3>=n
a.icon3:setLableText(#a.costIds3 .."/"..n,o and ccc3(255,255,255)or ccc3(255,0,0))
end
end
elseif d.star_others_cost and d.star_others_cost[1]then
local p=d.star_others_cost[1][1]
local q=d.star_others_cost[1][2]
a.need[1]={quality=p,num=q}
a.icon1:setToken(p,80)
local r=#a.costIds1>=q
a.icon1:setLableText(#a.costIds1 .."/"..q,r and ccc3(255,255,255)or ccc3(255,0,0))
if d.star_others_cost[2]then
local s=d.star_others_cost[2][1]
local t=d.star_others_cost[2][2]
a.need[2]={quality=s,num=t}
a.icon2:setToken(s,80)
local u=#a.costIds2>=t
a.icon2:setLableText(#a.costIds2 .."/"..t,u and ccc3(255,255,255)or ccc3(255,0,0))
end
end
for v=1,3 do
if not a.need[v]or a.item.progress_level>=a.item:getProgressMax()then
a["imageIcon"..v]:setVisible(false)
else
a["imageIcon"..v]:setVisible(true)
end
end
end
_B(_M,"onExit",2)
function dispose(a)a._listViewAdapter:dispose()a._listViewAdapter=nil end
_B(_M,"createInstance",239)
function _creatEventTb(a)
local function b(a,b)
local c={}
local d={}
for e,f in pairs(a)do
if not c[f]then
table.insert(d,f)
c[f]=true
end
end
for g,h in pairs(b)do
if not c[h]then
table.insert(d,h)
c[h]=true
end
end
return d
end
local c={}
local d=function(b,c)
a.costIds1=c
a.banId2=c
a.banId3=c
local d=#c>=a.need[1].num and ccc3(255,255,255)or ccc3(255,0,0)
local e=#c.."/"..a.need[1].num
a.icon1:setLableText(e,d)
end
local e=function(c,d)
a.costIds2=d
a.banId1=b(a.banId1,d)
local e=#d>=a.need[2].num and ccc3(255,255,255)or ccc3(255,0,0)
local f=#d.."/"..a.need[2].num
a.icon2:setLableText(f,e)
end
local f=function(c,d)
a.costIds3=d
a.banId1=b(a.banId1,d)
local e=#d>=a.need[3].num and ccc3(255,255,255)or ccc3(255,0,0)
local f=#d.."/"..a.need[3].num
a.icon3:setLableText(f,e)
end
local h=function()
a.costIds1={}
a.costIds2={}
a.costIds3={}
a.banId1={}
a.banId2={}
a.banId3={}
a:updateValue()
end
c["Image_exp1"]=function()
d({},{})
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need=a.need[1],ban=a.banId1,cb=d,isMustNew=true})
end
c["Image_exp2"]=function()
e({},{})
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need=a.need[2],ban=a.banId2,cb=e,isMustNew=true})
end
c["Image_exp3"]=function()
f({},{})
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need=a.need[3],ban=a.banId3,cb=f,isMustNew=true})
end
c["Button_levelUp"]=function()
a.proxy:starUp(a.item,{a.costIds1,a.costIds2,a.costIds3},h)
end
return c
end
_B(_M,"_creatEventSoundTb",3836) end)
_R("game/modules/soulSkill/soulSkillCompose/SoulSkillComposeBtn",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",224)
function ctor(a,b)
super.ctor(a)
a.btnEndCallBack=b.btnEndCallBack
a.btnText=b.btnText
a:_initLayout()
a:_initBtn()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_compound_quality_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
a.Label_quality=a.panel:getUIByName("Label_quality")
end
function _initBtn(a)
if a.btnText then
a.Label_quality:setText(a.btnText)
end
end
function _btnQualtiyHandler(a)if a.btnEndCallBack then a.btnEndCallBack()end end
function _createTabEvent(a)
local b={}
b.Button_quality=function()a:_btnQualtiyHandler()end
return b
end
function _createTabSound(a)
local b={}
b.Button_quality=2
return b
end end)
_R("game/modules/soulSkill/soulSkillCompose/SoulSkillComposeCompnent",function(...) module(...,_SM"soulSkill.component.SoulSkillBaseCompnent",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoulSkillComposeProxy=_RM"soulSkill.soulSkillCompose.SoulSkillComposeProxy"
SoulSkillSuitIconCell=_RM"soulSkill.soulSkillCompose.SoulSkillSuitIconCell"
SoulSkillSuitItem=_RM"soulSkill.soulSkillCompose.SoulSkillSuitItem"
SoulSkillComposeBtn=_RM"soulSkill.soulSkillCompose.SoulSkillComposeBtn"
_B(_M,"createInstance",239)
function dispose(a)
a:_removeNote()
a:_cleanSuitTypeItem()
super.dispose(a)
end
_B(_M,"_addNote",1427,"_removeNote",841)
function ctor(a)
super.ctor(a)
a._proxy=SoulSkillComposeProxy:ins()
a:_initLayout()
a:_initCompnent()
a:_addNote()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_compound")
a:addChild(a.panel)
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
a.Label_chose_star=a.panel:getUIByName("Label_chose_star")
a.Image_chose_star=a.panel:getUIByName("Image_chose_star")
a.Panel_quality=a.panel:getUIByName("Panel_quality")
a.Image_quality_bg=a.panel:getUIByName("Image_quality_bg")
a.Panel_quality:setVisible(false)
local b=a.Image_quality_bg:getSize()
local c,d=a.Image_quality_bg:getPosition()
a.Image_quality_bg:setAnchorPoint(ccp(0,1))
a.Image_quality_bg:setPositionY(d+b.height)
a.Panel_soul_skill=a.panel:getUIByName("Panel_soul_skill")
a.ListView_icon=a.panel:getUIByName("ListView_icon")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_icon,SoulSkillSuitIconCell,80,1,1,80,0)
a._listView:regCellSelectedCallBack(a._suitIconCellSelectHandler,a)
a._listView:regCellTouchCallBack(a._suitIconCellTouchHandler,a)
a.Panel_target_icon=a.panel:getUIByName("Panel_target_icon")
a.Label_coin_cost=a.panel:getUIByName("Label_coin_cost")
end
function _initCompnent(a)a:_freshSuitDataList()a._listView:selectedIndex(1)end
function _freshSuitDataList(a)local b=a._proxy:getSoulSuitListData()a._listView:resetData(b)end
function _suitIconCellTouchHandler(a,b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(58)
end
end
function _suitIconCellSelectHandler(a,b)
a._selectCellData=b
a:_freshQualityView()
a:_freshSuitTypeList()
local c=a._suitItemSelectIndex or 1
a._suitItemSelectIndex=nil
a:_suitItemSelectHandler(c)
end
function _qualitySelectHandler(a,b)
if a._selectQuality==b then return end
a._selectQuality=b
a.Label_chose_star:setText(g.qualityColourConst.colorQualityNameTable[a._selectQuality])
a.Panel_quality:setVisible(false)
a:_freshSuitTypeList()
if a._suitItemSelectIndex then
local c=a._suitItems[a._suitItemSelectIndex]
c:selected()
end
a:_cleanAddPosItem()
a:_freshTargetInfo()
end
function _suitItemSelectHandler(a,b)
if a._suitItemSelectIndex and a._suitItemSelectIndex==b then return end
if a._suitItemSelectIndex then
local c=a._suitItems[a._suitItemSelectIndex]
c:unselected()
end
a._suitItemSelectIndex=b
local d=a._suitItems[a._suitItemSelectIndex]
d:selected()
a:_freshAddPosItem()
end
function _freshQualityView(a)
local b=a._selectCellData.record.quality
a.Image_quality_bg:removeAllChildrenWithCleanup(true)
a._qualityBtns={}
local c=40
local d=10
local e=0-c-10
local f=2
for h,i in pairs(b)do
local j=i[1]
local k={
btnText=g.qualityColourConst.colorQualityNameTable[j],
btnEndCallBack=function()a:_qualitySelectHandler(j)end
}
local l=SoulSkillComposeBtn:new(k)
a._qualityBtns[j]=l
a.Image_quality_bg:addChild(l)
l:setPosition(ccp(d,e))
e=e-f-c
end
if a._selectQuality==nil then
a._selectQuality=a._selectCellData.record.quality[1][1]
a.Label_chose_star:setText(g.qualityColourConst.colorQualityNameTable[a._selectQuality])
return
end
local m=a._selectCellData:getSuitTypeMap()
if m[a._selectQuality]then return end
a:_cleanAddPosItem()
a._selectQuality=a._selectCellData.record.quality[1][1]
a.Label_chose_star:setText(g.qualityColourConst.colorQualityNameTable[a._selectQuality])
end
function _freshSuitTypeList(a)
local b=a._selectCellData:getSuitTypeMap()
local c=b[a._selectQuality]
if c==nil then return end
a:_cleanSuitTypeItem()
a._suitItems={}
local d=100
local e=0
local f=0-d
local h=1
for i=1,g.soulSkillConst.SOUL_SKIL_POS_NUM do
local j=SoulSkillSuitItem:new()
a.Panel_soul_skill:addChild(j)
local k=c.record.soul_skill_id[i]
j:setDataById(k)
j:regSelectCallBack(function()a:_suitItemSelectHandler(i)end)
j:setPosition(ccp(e,f))
f=f-h-d
table.insert(a._suitItems,j)
end
end
function _cleanSuitTypeItem(a)
if a._suitItems==nil then return end
for b,c in pairs(a._suitItems)do
c:dispose()
end
a.Panel_soul_skill:removeAllChildrenWithCleanup(true)
a._suitItems=nil
end
function _freshAddPosItem(a)a:_freshTargetInfo()end
function _freshTargetInfo(a)
a.Panel_target_icon:removeAllChildrenWithCleanup(true)
local b=a._suitItems[a._suitItemSelectIndex]
local c=b.itemSoulSkillId
local d=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,c,0},g.priceTypeConst.TYPE_5,false)
a.Panel_target_icon:addChild(d)
local e=g.databaseManager.itemSoulSkillReader:getRowById(c)
a.Label_coin_cost:setText(e.coin_cost)
end
function _addItemByInfoPos(a,b,c)
if a._posItems==nil then a._posItems={}end
a._posItems[c]=b
local d=a.panel:getUIByName("Panel_add"..c)
d:removeAllChildrenWithCleanup(true)
local e=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,b.dbItem.id,0},g.priceTypeConst.TYPE_4,false)
d:addChild(e)
end
function _getHasAddNum(a)
if a._posItems==nil then return 0 end
local b=0
for c,d in pairs(a._posItems)do
b=b+1
end
return b
end
function _cleanAddPosItem(a)
if a._posItems==nil then return end
a._posItems=nil
for b=1,3 do
local c=a.panel:getUIByName("Panel_add"..b)
c:removeAllChildrenWithCleanup(true)
end
end
function _noteBagChangeHandler(a)a:_freshSuitTypeList()end
function _btnChoseHandler(a)
local b=a.Panel_quality:isVisible()
a.Panel_quality:setVisible(not b)
end
function _btnAddIndexHandler(a,b)
Logger.showTrace("========怎么回事 = %s",a._posItems)
local c={}
c.getDataFun=function()
local b=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_SOUL_SKILL)
local c={}
for d,e in pairs(b)do
if e.progress_level==0 and e.reinforce_level==1 and e.dbItem.quality==a._selectQuality then
if a._posItems then
local f=true
for h,i in pairs(a._posItems)do
if e.id==i.id then
Logger.showTrace("==========没天理")
f=false
break
end
end
if f then table.insert(c,e)end
else
table.insert(c,e)
end
end
end
return c
end
c.itemSelectCallBack=function(c)
Logger.showTrace("=========选中 = %s",c)
a:_addItemByInfoPos(c,b)
end
g.moduleManager.open(g.panelNameConst.soulSkillBagAlertPanel,c)
end
function _btnOneKeyAddHandler(a)
Logger.showTrace("=======一键添加")
if a:_getHasAddNum()==3 then return end
local b=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_SOUL_SKILL)
for c,d in pairs(b)do
if d.progress_level==0 and d.reinforce_level==1 and d.dbItem.quality==a._selectQuality then
if a._posItems then
local e=true
for f,h in pairs(a._posItems)do
if d.id==h.id then
e=false
break
end
end
if e then
for i=1,g.soulSkillConst.SOUL_SKIL_POS_NUM do
if a._posItems[i]==nil then
a:_addItemByInfoPos(d,i)
break
end
end
end
else
a:_addItemByInfoPos(d,1)
end
end
if a:_getHasAddNum()==3 then break end
end
if a:_getHasAddNum()~=3 then
g.alertSuspend:showAlert(lang("translate_2613"))
end
end
function _btnCompoundHandler(a)
if a:_getHasAddNum()~=3 then
g.alertSuspend:showAlert(lang("translate_2614"))
return
end
local b=a._suitItems[a._suitItemSelectIndex]
local c=b.itemSoulSkillId
local d={}
for e,f in pairs(a._posItems)do
table.insert(d,f.id)
end
a._proxy:csComposeSoulSkill(c,d,function()
a:_cleanAddPosItem()
end)
end
function _btnPanelQuality(a)a.Panel_quality:setVisible(false)end
function _createTabEvent(a)
local b={}
b.Panel_quality=function()a:_btnPanelQuality()end
b.Image_chose_star=function()a:_btnChoseHandler()end
b.Image_add1=function()a:_btnAddIndexHandler(1)end
b.Image_add2=function()a:_btnAddIndexHandler(2)end
b.Image_add3=function()a:_btnAddIndexHandler(3)end
b.Button_add=function()a:_btnOneKeyAddHandler()end
b.Button_compound=function()a:_btnCompoundHandler()end
return b
end
function _createTabSound(a)
local b={}
b.Panel_quality=2
b.Image_chose_star=2
b.Image_add1=58
b.Image_add2=58
b.Image_add3=58
b.Button_add=2
b.Button_compound=2
return b
end end)
_R("game/modules/soulSkill/soulSkillCompose/SoulSkillComposeProxy",function(...) module(...,_SC"BaseProxy",_PS)
SoulSkillSuitDto=_RS"soulSkill.SoulSkillSuitDto"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function getSoulSuitListData(a)
if a.soulSkillSuitData then return a.soulSkillSuitData end
a.soulSkillSuitData={}
local b=g.databaseManager.soulSkillSuitBaseReader:getAllIds()
for c,d in pairs(b)do
local e=SoulSkillSuitDto:new()
e:setDataById(d)
table.insert(a.soulSkillSuitData,e)
end
return a.soulSkillSuitData
end
function csComposeSoulSkill(a,b,c,d)
local e=g.databaseManager.itemSoulSkillReader:getRowById(b)
if e.coin_cost>g.mainData.userdata:getCopper()then
g.alertSuspend:showAlert(lang("translate_2797"))
return
end
g.network:sendMsg(g.netConst.CS_SOULSKILL_COMPOSE,function(a,c)
Logger.showTrace("===武技合成=======%s",a)
local e=g.databaseManager.itemSoulSkillReader:getRowById(b)
g.spendManager:spendByInfo(g.priceTypeConst.COPPER,e.coin_cost)
g.alertSuspend:showAlert(lang("translate_2612"),nil,2)
if d then d()end
end,{b,c})
end end)
_R("game/modules/soulSkill/soulSkillCompose/SoulSkillSuitIconCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_icon")
a:addChild(a.panel)
a.Image_icon=a.panel:getUIByName("Image_icon")
a.Image_icon_chose=a.panel:getUIByName("Image_icon_chose")
a.Image_icon_chose:setVisible(false)
a:setSize(CCSize(80,80))
end
function setData(a,b,c)
super.setData(a,b,c)
a.data=b
a.index=c
a.Image_icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.data.record.small_pic))
end
function setSelected(a)a.Image_icon_chose:setVisible(true)end
function cancelSelected(a)a.Image_icon_chose:setVisible(false)end end)
_R("game/modules/soulSkill/soulSkillCompose/SoulSkillSuitItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"dispose",224,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_compound_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
a.Label_name=a.panel:getUIByName("Label_name")
a.Label_have=a.panel:getUIByName("Label_have")
a.Image_soul_skill=a.panel:getUIByName("Image_soul_skill")
a.Image_soul_skill_chose=a.panel:getUIByName("Image_soul_skill_chose")
a.Image_soul_skill_chose:setVisible(false)
end
function setDataById(a,b)
a.itemSoulSkillId=b
local c=g.databaseManager.itemSoulSkillReader:getRowById(b)
a.Label_name:setText(c.name)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))
local d=g.mainData.bagData:getNumByTempId(b)
a.Label_have:setText(d)
a.Image_soul_skill:removeAllChildrenWithCleanup(true)
local e=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,a.itemSoulSkillId,0},g.priceTypeConst.TYPE_4,false)
a.Image_soul_skill:addChild(e)
e:setPosition(ccp(-40,-40))
end
function regSelectCallBack(a,b)a._selectCallBack=b end
function unselected(a)a.Image_soul_skill_chose:setVisible(false)end
function selected(a)a.Image_soul_skill_chose:setVisible(true)end
function _btnSelectHandler(a)if a._selectCallBack then a._selectCallBack()end end
function _createTabEvent(a)
local b={}
b.Panel_76=function()a:_btnSelectHandler()end
return b
end
function _createTabSound(a)
local b={}
b.Panel_76=58
return b
end end)
_R("game/modules/soulSkill/soulSkillMain/FormationSlotItem",function(...) module(...,_SU"BaseListViewCell",_PS)
HeroSlot=_RM"heroFormation.component.HeroSlot"
function ctor(a,b)super.ctor(a,b)a:init()end
function init(a)
a.heroFormationData=g.mainData.heroFormationData
a.panel=g.baseJsonUI:new("UI_soul_skill_hero")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initSlot()
a:initSelectImage()
a:initRed()
a:updateHero()
end
_B(_M,"createEventTable",6928,"createTabSound",4878,"onTouchPos",3959,"initSlot",3186,"_creatSlot",4799,"_creatHeroSlot",872,"initSelectImage",4163)
function initRed(a)
for b=1,6 do
a[string.format("red_%s",b)]=a.panel:getUIByName(string.format("Image_red%s",b))
end
end
_B(_M,"setSelect",3955,"cancelSelect",3472)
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
a.count=b-1
end
function setReds(a,b)
for c=1,6 do
a["red_"..c]:setVisible(b[c])
end
end end)
_R("game/modules/soulSkill/soulSkillMain/SoulSkillMainCell",function(...) module(...,_SU"BaseListViewCell",_PS)SoulSkillItemIcon=_RS"itemIcon.SoulSkillItemIcon"
_B(_M,"ctor",223)
function setData(a,b)a:createIcon(b)a:initTapEvent(b)end
function createIcon(a,b)if a._icon==nil then a._icon=SoulSkillItemIcon:new()a._icon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)a:addChild(a._icon)a._icon:showLevelStarAwake()else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:createIcon(b)end end
_B(_M,"dispose",3070)
function initTapEvent(a,b)a._icon:setTouchEnabled(true)a._icon:addTouchEventListener(function(c,d)callback=function()if a.press then a.press=false end end if d==TOUCH_EVENT_BEGAN then callback()a.press=true elseif d==TOUCH_EVENT_ENDED then if a.press then AudioEngine.playEffectByID(58)g.moduleManager.open(g.panelNameConst.soulSkillCheckPanel,b)a.press=false end elseif d==TOUCH_EVENT_CANCELED then a.press=false end end)end end)
_R("game/modules/soulSkill/soulSkillMain/SoulSkillMainItem",function(...) module(...,_SM"soulSkill.component.SoulSkillBaseCompnent",_PS)
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FormationSlotItem=_RM"soulSkill.soulSkillMain.FormationSlotItem"
SoulSkillMainCell=_RM"soulSkill.soulSkillMain.SoulSkillMainCell"
SoulSkillItemIcon=_RS"itemIcon.SoulSkillItemIcon"
SoulSkillProxy=_RM"soulSkill.SoulSkillProxy"
AttrSoulSkillAttrs=_RM"soulSkill.component.AttrSoulSkillAttrs"
AttrSoulSkillSuitSkill=_RM"soulSkill.component.AttrSoulSkillSuitSkill"
function ctor(a,b)
super.ctor(a)
a.proxy=SoulSkillProxy:ins()
a:initPanel()
a:initButtons()
a:initAttrs()
a:initHeroSlot()
a:setIndex(b or 1)
a:regNoter()
end
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_main")
a:addChild(a.panel)
a.panel:setTouchEnabled(false)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.listView_head=a.panel:getUIByName("ListView_head")
for b=1,4 do
a["image_equip"..b]=a.panel:getUIByName("Image_soul_skill"..b)
a["panel_equip"..b]=a.panel:getUIByName("Panel_soul_skill"..b)
a["btn_seat"..b]=a.panel:getUIByName("Button_seat"..b)
a["icon_equip"..b]=SoulSkillItemIcon:new()
a["icon_equip"..b]:hideSquare()
a["panel_equip"..b]:addChild(a["icon_equip"..b])
a["red_"..b]=a.panel:getUIByName("Image_red"..b)
end
a.btn_equip=a.panel:getUIByName("Button_equipment")
a.btn_equip:setTouchEnabled(false)
a.btn_all=a.panel:getUIByName("Button_all")
a.listView_attrs=a.panel:getUIByName("ListView_attrs")
a.listView_bag=a.panel:getUIByName("ListView_bgRight")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_bag,SoulSkillMainCell,90,0,5,90,0)
end
function initAttrs(a)
a.attrsItem=AttrSoulSkillAttrs:new()
a.listView_attrs:pushBackCustomItem(a.attrsItem)
a.suitItem=AttrSoulSkillSuitSkill:new()
a.listView_attrs:pushBackCustomItem(a.suitItem)
end
function initButtons(a)
a.tabButtons=TabButtonList:new()
local b={[a.btn_all]=5,[a.btn_seat1]=5,[a.btn_seat2]=5,[a.btn_seat3]=5,[a.btn_seat4]=5,}
a.tabButtons:setTouchBeginSoundMap(b)
local c={}
c[a.btn_all]=function()a:onTabSeat(0)end
c[a.btn_seat1]=function()a:onTabSeat(1)end
c[a.btn_seat2]=function()a:onTabSeat(2)end
c[a.btn_seat3]=function()a:onTabSeat(3)end
c[a.btn_seat4]=function()a:onTabSeat(4)end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.btn_all)
a:onTabSeat(0)
end
function initHeroSlot(a)
a.heroInfo_list={}
for b=1,6 do
local c=g.mainData.heroFormationData:getHeroInfo(b)
if(c)then
table.insert(a.heroInfo_list,c)
end
end
local d=FormationSlotItem:new()
a.formationSlotItem=d
d.panel:setPositionY(-110*(6-d.count)*0.72)
d.panel:setScale(0.72)
d:setSize(CCSize(125*0.72,d.count*110*0.72))
d.onTouchPosition=function(b)a:setIndex(b)end
a.listView_head:pushBackCustomItem(d)
a.listView_head:jumpToTop()
end
function setIndex(a,b)
a.index=b
a.formationSlotItem:setSelect(b)
a.heroInfo=a.heroInfo_list[b]
a:setHero(a.heroInfo)
end
function setHero(a,b)
a.soulSkillInfo=a.heroInfo:getSoulSkillInfo()
for c=1,4 do
local d=a.soulSkillInfo:getItem(c)
a:setEquip(c,d)
end
a.attrsItem:setData(b:getSoulSkillInfo())
a.suitItem:setData(b:getSoulSkillInfo())
a:refreshRed()
end
function setEquip(a,b,c)
if c then
a["icon_equip"..b]:setVisible(true)
a["icon_equip"..b]:setItemInfo(c,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a["icon_equip"..b]:showLevelStarAwake()
a["image_equip"..b]:setOpacity(0)
else
a["icon_equip"..b]:setVisible(false)
a["image_equip"..b]:setOpacity(255)
end
end
function onUpdate(a)a:setHero(a.heroInfo)end
function refreshRed(a)
local b=a.proxy:calculateRed()
a:resetEquipReds()
local c={false,false,false,false,false,false}
for d=1,6 do
if b[d]then
c[d]=true
else
c[d]=false
end
end
a.formationSlotItem:setReds(c)
if b[a.index]then
a:setEquipReds(b[a.index])
end
end
function resetEquipReds(a)
for b=1,4 do
a["red_"..b]:setVisible(false)
end
end
function setEquipReds(a,b)
for c=1,4 do
a["red_"..c]:setVisible(b[c]or false)
end
end
function onTabSeat(a,b)
a.seatFilter=b
local c={}
local d=g.mainData.bagData:getItemsByType(28)
if b==0 then
c=clone(d)
else
local e=g.mainData.bagData:getItemsByType(28)
for f,h in pairs(e)do
if h.type==b then
table.insert(c,h)
end
end
end
table.sort(c,function(a,b)
if a.dbItem.quality>b.dbItem.quality then return true end
if a.dbItem.quality<b.dbItem.quality then return false end
if a.progress_level>b.progress_level then return true end
if a.progress_level<b.progress_level then return false end
if a.reinforce_level>b.reinforce_level then return true end
if a.reinforce_level<b.reinforce_level then return false end
return a.dbItem.id>b.dbItem.id
end)
a._listViewAdapter:resetData(c)
end
_B(_M,"onExit",2)
function dispose(a)
a:unregNoter()
a._listViewAdapter:dispose()
a._listViewAdapter=nil
a.formationSlotItem:dispose()
a.formationSlotItem=nil
super.dispose(a)
end
_B(_M,"createInstance",239)
function regNoter(a)
regNotification(g.noteConst.NOTE_SOUL_SKILL_ADD,a.addSoulSkill,a)
regNotification(g.noteConst.NOTE_SOUL_SKILL_REMOVE,a.removeSoulSkill,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.dealBagChange,a)
regNotification(g.noteConst.NOTE_SOUL_SKILL_UPDATE,a.onUpdate,a)
regNotification(g.noteConst.NOTE_SOUL_SKILL_REBORN_SUCCESS,a.onBagChange,a)
end
function unregNoter(a)
removeNotification(g.noteConst.NOTE_SOUL_SKILL_ADD,a)
removeNotification(g.noteConst.NOTE_SOUL_SKILL_REMOVE,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.NOTE_SOUL_SKILL_UPDATE,a)
removeNotification(g.noteConst.NOTE_SOUL_SKILL_REBORN_SUCCESS,a)
end
function onBagChange(a)a:onTabSeat(a.seatFilter or 0)end
function dealBagChange(a,b)
data=b.data.send_data or{}
local c=false
for d,e in pairs(data.changeBagTypes)do
if d==g.bagConsts.BAG_SOUL_SKILL then
c=true
end
end
if c then
a:onBagChange()
end
a:refreshRed()
end
function addSoulSkill(a,b)
local c=b.data.item
local d=a.heroInfo.formationPos
a.proxy:addSoulSkill(d,c,function()
a:setHero(a.heroInfo)
end)
end
function removeSoulSkill(a,b)
local c=b.data.item
local d=a.heroInfo.formationPos
a.proxy:removeSoulSkill(d,c,function()
a:setHero(a.heroInfo)
end)
end
function _creatEventTb(a)
local b={}
b["Image_soul_skill".. 1]=function()
if a.soulSkillInfo:getItem(1)then
g.moduleManager.open(g.panelNameConst.soulSkillCheckPanel,a.soulSkillInfo:getItem(1))
else
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need={type=1},cb=function(a,b)
if a[1]then sendNotification(g.noteConst.NOTE_SOUL_SKILL_ADD,{item=a[1]})end
end})
end
end
b["Image_soul_skill".. 2]=function()
if a.soulSkillInfo:getItem(2)then
g.moduleManager.open(g.panelNameConst.soulSkillCheckPanel,a.soulSkillInfo:getItem(2))
else
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need={type=2},cb=function(a,b)
if a[1]then sendNotification(g.noteConst.NOTE_SOUL_SKILL_ADD,{item=a[1]})end
end})
end
end
b["Image_soul_skill".. 3]=function()
if a.soulSkillInfo:getItem(3)then
g.moduleManager.open(g.panelNameConst.soulSkillCheckPanel,a.soulSkillInfo:getItem(3))
else
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need={type=3},cb=function(a,b)
if a[1]then sendNotification(g.noteConst.NOTE_SOUL_SKILL_ADD,{item=a[1]})end
end})
end
end
b["Image_soul_skill".. 4]=function()
if a.soulSkillInfo:getItem(4)then
g.moduleManager.open(g.panelNameConst.soulSkillCheckPanel,a.soulSkillInfo:getItem(4))
else
g.moduleManager.open(g.panelNameConst.soulSkillSelectPanel,{need={type=4},cb=function(a,b)
if a[1]then sendNotification(g.noteConst.NOTE_SOUL_SKILL_ADD,{item=a[1]})end
end})
end
end
return b
end
function _creatEventSoundTb(a)
local b={}
b["Image_soul_skill".. 1]=58
b["Image_soul_skill".. 2]=58
b["Image_soul_skill".. 3]=58
b["Image_soul_skill".. 4]=58
b["Button_equipment"]=2
return b
end end)
_R("game/modules/soulSkill/soulSkillReborn/SoulSkillRebornCompnent",function(...) module(...,_SM"soulSkill.component.SoulSkillBaseCompnent",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoulSkillRebornProxy=_RM"soulSkill.soulSkillReborn.SoulSkillRebornProxy"
SoulSkillRebornIconCell=_RM"soulSkill.soulSkillReborn.SoulSkillRebornIconCell"
_B(_M,"createInstance",239)
function dispose(a)
a:_removeNote()
a._proxy:cleanSelectDataList()
super.dispose(a)
end
_B(_M,"_addNote",1427,"_removeNote",841)
function beHiden(a)
a._proxy:cleanSelectDataList()
a:_freshDataList()
a:_freshTargetIcon()
a:_freshRebornCost()
end
function ctor(a)
super.ctor(a)
a._proxy=SoulSkillRebornProxy:ins()
a:_initLayout()
a:_initCompnent()
a:_addNote()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_rebirth")
a:addChild(a.panel)
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
a.Panel_peiyang=a.panel:getUIByName("Panel_peiyang")
a.Label_quality=a.panel:getUIByName("Label_quality")
a.Image_quality=a.panel:getUIByName("Image_quality")
a.Label_cost=a.panel:getUIByName("Label_cost")
a.Label_cost:setText("0")
a.ListView_bgRight=a.panel:getUIByName("ListView_bgRight")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_bgRight,nil,80,7,5,80,7)
a._listView:regCellCreater(a._cellCreater,a)
end
function _cellCreater(a)
local b=a._listView:getCellByCellTypeFromPool("SoulSkillRebornIconCell")
if b~=nil then
return b
end
b=SoulSkillRebornIconCell:new()
b.touchHandler=function(b,c)a:_cellSelectHandler(b,c)end
b:setCellType("SoulSkillRebornIconCell")
return b
end
_B(_M,"_initCompnent",126,"_freshDataList",7605)
function _cellSelectHandler(a,b,c)
if b=="select"then
a._proxy:addSelectItemData(c)
elseif b=="unselect"then
a._proxy:delSelectItemData(c)
end
a:_freshTargetIcon()
a:_freshRebornCost()
end
function _freshTargetIcon(a)
local b=a._proxy:getSelectDataList()
a.Panel_peiyang:removeAllChildrenWithCleanup(true)
if next(b)==nil then return end
local c
for d,e in pairs(b)do
if next(e)~=nil then
if c==nil then
c=d
elseif c<d then
c=d
end
end
end
if c==nil then return end
local f=b[c]
local h=nil
for i,j in pairs(f)do
h=j
break
end
a._icon=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,h.dbItem.id,0},g.priceTypeConst.TYPE_8,false)
a.Panel_peiyang:addChild(a._icon)
end
function _freshRebornCost(a)local b=a._proxy:getRebornCost()a.Label_cost:setText(b)end
_B(_M,"_noteBagChangeHandler",126)
function _btnRebornHandler(a)
a._proxy:csReborn(function()
a:_freshTargetIcon()
a:_freshRebornCost()
end)
end
function _createTabEvent(a)
local b={}
b.Button_add=function()a:_btnRebornHandler()end
return b
end
function _createTabSound(a)
local b={}
b.Button_add=2
return b
end end)
_R("game/modules/soulSkill/soulSkillReborn/SoulSkillRebornIconCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SoulSkillRebornProxy=_RM"soulSkill.soulSkillReborn.SoulSkillRebornProxy"
SoulSkillItemIcon=_RS"itemIcon.SoulSkillItemIcon"
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a._proxy=SoulSkillRebornProxy:ins()
a:_initLayout()
end
_B(_M,"_initLayout",6491)
function setData(a,b,c)
super.setData(a,b,c)
a.bagItemData=b
a.index=c
a.Image_icon:removeAllChildrenWithCleanup(true)
a._icon=SoulSkillItemIcon:new()
a._icon:setItemInfo(a.bagItemData,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)
a.Image_icon:addChild(a._icon)
g.fullScreenTipsManager:regTouchListener(a._icon,function()
a:_btnTouchHandler()
end,function()g.moduleManager.open(g.panelNameConst.soulSkillPreviewPanel,a.bagItemData)end)
a.Image_chose:setVisible(a._proxy:isSelectByItemData(a.bagItemData))
a._icon:showStar()
a._icon:addLevel()
a._icon:addAwake()
end
_B(_M,"setSelected",2059,"cancelSelected",2058,"_btnTouchHandler",3084,"_createTabEvent",533,"_createTabSound",533) end)
_R("game/modules/soulSkill/soulSkillReborn/SoulSkillRebornProxy",function(...) module(...,_SC"BaseProxy",_PS)
DecomposeConst=_RM"decompose.decomposeConst.DecomposeConst"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function getAllDataList(a)
local b={}
local c=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_SOUL_SKILL)
for d,e in pairs(c)do
if e:isCanReborn()then
b[d]=e
end
end
return b
end
function cleanSelectDataList(a)a._selectDataList=nil end
_B(_M,"getSelectDataList",1396,"addSelectItemData",5815,"delSelectItemData",2290,"isSelectByItemData",5422)
function getRebornCost(a)
if a._selectDataList==nil then return 0 end
local b=0
for c,d in pairs(a._selectDataList)do
for e,f in pairs(d)do
b=b+f.dbItem.rebirth_cost
end
end
return b
end
function getRebornRewardByItem(a,b)
local c={}
local d=b.reinforce_exp
Logger.showTrace("===========这里是怎么回事 = %s",d)
local e=g.databaseManager.normalInfoReader:getRowById(g.soulSkillConst.REINFORCE_ITEM1)
local f=g.databaseManager.normalInfoReader:getRowById(g.soulSkillConst.REINFORCE_ITEM2)
local h=0
while(d>=e.enhance_provide_exp)do
h=h+1
d=d-e.enhance_provide_exp
end
if h>0 then
table.insert(c,{g.priceTypeConst.ITEM,g.soulSkillConst.REINFORCE_ITEM1,h})
end
h=0
while(d>=f.enhance_provide_exp)do
h=h+1
d=d-f.enhance_provide_exp
end
if h>0 then
table.insert(c,{g.priceTypeConst.ITEM,g.soulSkillConst.REINFORCE_ITEM2,h})
end
local i=b.progress_level or 0
local j=b.dbItem.star_attrs or{}
for k=1,i do
local l=g.databaseManager.soulSkillStarReader:getRowById(j[k][2])
if l.star_itself_cost>0 then
table.insert(c,{g.priceTypeConst.ITEM,b.dbItem.id,l.star_itself_cost})
end
for m,n in pairs(l.star_others_cost)do
local o=n[1]
local p=true
for q,r in pairs(c)do
if g.itemFactory:getItemTypeByTid(r[2])==g.itemConsts.ITEM_TYPE_VIRTUAL and r[2]==g.soulSkillConst.SOULSKILL_QUALITY_DELEGATE[o]then
r[3]=r[3]+n[2]
p=false
break
end
end
if p then
table.insert(c,{g.priceTypeConst.ITEM,g.soulSkillConst.SOULSKILL_QUALITY_DELEGATE[o],n[2]})
end
end
end
local s=b.awake_level or 0
local t=b.dbItem.awake_attrs or{}
for u=1,s do
local v=t[u]
local w=g.databaseManager.soulSkillAwakeReader:getRowById(v[2])
if w.awake_itself_cost>0 then
table.insert(c,{g.priceTypeConst.ITEM,b.dbItem.id,w.awake_itself_cost})
end
for x,y in pairs(w.awake_others_cost)do
local z=y[1]
local A=true
for B,C in pairs(c)do
if g.itemFactory:getItemTypeByTid(C[2])==g.itemConsts.ITEM_TYPE_VIRTUAL and C[2]==g.soulSkillConst.SOULSKILL_QUALITY_DELEGATE[z]then
C[3]=C[3]+y[2]
A=false
break
end
end
if A then
table.insert(c,{g.priceTypeConst.ITEM,g.soulSkillConst.SOULSKILL_QUALITY_DELEGATE[z],y[2]})
end
end
end
return c
end
function _unionData(a,b,c)
for d,e in pairs(c)do
local f=true
for g,h in pairs(b)do
if e[1]==h[1]and e[2]==h[2]then
h[3]=h[3]+e[3]
f=false
break
end
end
if f then
table.insert(b,e)
end
end
return b
end
function getRebornRewardDataList(a)
local b={}
for c,d in pairs(a._selectDataList)do
for e,f in pairs(d)do
local g=a:getRebornRewardByItem(f)
Logger.showTrace("=========这里是对的么 = %s",g)
b=a:_unionData(b,g)
end
end
return b
end
function csReborn(a,b)
if a._selectDataList==nil then return end
local c=a:getRebornCost()
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,c,true)then return end
local d={}
for e,f in pairs(a._selectDataList)do
for h,i in pairs(f)do
table.insert(d,i.id)
end
end
if next(d)==nil then return end
g.network:sendMsg(g.netConst.CS_SOULSKILL_REBORN,function(e,f)
Logger.showTrace("===武技重生预览=======%s",e)
local h=function()
a:_goReborn(d,c,b)
end
local i={type=DecomposeConst.BUTTON_REBORN_SOULSKILL}
g.moduleManager.open(g.panelNameConst.getRewardTip,{e,h,i})
end,{d,0})
end
function _goReborn(a,b,c,d)
g.network:sendMsg(g.netConst.CS_SOULSKILL_REBORN,function(b,e)
Logger.showTrace("===重生=======%s",b)
g.rewardManager:addRewardsByFixTb(b,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,c)
for f,h in pairs(a._selectDataList)do
for i,j in pairs(h)do
j:reborn()
end
end
a:cleanSelectDataList()
if d then d()end
sendNotification(g.noteConst.NOTE_SOUL_SKILL_REBORN_SUCCESS)
end,{b,1})
end end)
_R("game/modules/soulSkill/soulSkillResolve/SoulSkillResolveBtn",function(...) module(...,_SU"BaseUI",_PS)
SoulSkillResolveProxy=_RM"soulSkill.soulSkillResolve.SoulSkillResolveProxy"
_B(_M,"createInstance",239,"dispose",224)
function ctor(a,b)
super.ctor(a)
a.quality=b.quality
a.btnText=b.btnText
a.btnCallBack=b.btnCallBack
a._proxy=SoulSkillResolveProxy:ins()
a:_initLayout()
a:_initBtn()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_resolve_quality_cell")
a:addChild(a.panel)
a.Label_quality=a.panel:getUIByName("Label_quality")
a.CheckBox_choose=a.panel:getUIByName("CheckBox_choose")
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
end
if c==CHECKBOX_STATE_EVENT_SELECTED then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
a.btnCallBack("select",a.quality)
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
a.btnCallBack("unselect",a.quality)
end
end
a.CheckBox_choose:addEventListenerCheckBox(b)
end
function _initBtn(a)
if a.btnText then
a.Label_quality:setText(a.btnText)
end
a:checkState()
end
function checkState(a)
a.CheckBox_choose:setSelectedState(a._proxy:isAllSelectByQuality(a.quality))
end end)
_R("game/modules/soulSkill/soulSkillResolve/SoulSkillResolveCompnent",function(...) module(...,_SM"soulSkill.component.SoulSkillBaseCompnent",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoulSkillResolveProxy=_RM"soulSkill.soulSkillResolve.SoulSkillResolveProxy"
SoulSkillResolveIconCell=_RM"soulSkill.soulSkillResolve.SoulSkillResolveIconCell"
SoulSkillResolveBtn=_RM"soulSkill.soulSkillResolve.SoulSkillResolveBtn"
_B(_M,"createInstance",239)
function dispose(a)
a:_removeNote()
a._proxy:cleanSelectDataList()
a._listView:dispose()
super.dispose(a)
end
_B(_M,"_addNote",1427,"_removeNote",841)
function beHiden(a)
a._proxy:cleanSelectDataList()
a:_freshDataList()
a:_freshTargetIcon()
end
_B(_M,"beShowed",2)
function ctor(a)
super.ctor(a)
a._proxy=SoulSkillResolveProxy:ins()
a:_initLayout()
a:_initCompnent()
a:_addNote()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_resolve")
a:addChild(a.panel)
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
a.Panel_peiyang=a.panel:getUIByName("Panel_peiyang")
a.Label_quality=a.panel:getUIByName("Label_quality")
a.Image_quality=a.panel:getUIByName("Image_quality")
a.Image_quality_bg=a.panel:getUIByName("Image_quality_bg")
a.Panel_quality=a.panel:getUIByName("Panel_quality")
a.Panel_quality:setVisible(false)
a.ListView_bgRight=a.panel:getUIByName("ListView_bgRight")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.ListView_bgRight,nil,80,7,5,80,7)
a._listView:regCellCreater(a._cellCreater,a)
a:_initQualityBtn()
end
function _cellCreater(a)
local b=a._listView:getCellByCellTypeFromPool("SoulSkillResolveIconCell")
if b~=nil then
return b
end
b=SoulSkillResolveIconCell:new()
b.touchHandler=function(b,c)a:_cellSelectHandler(b,c)end
b:setCellType("SoulSkillResolveIconCell")
return b
end
_B(_M,"_initCompnent",126)
function _initQualityBtn(a)
local b={3,4,5}
a.Image_quality_bg:removeAllChildrenWithCleanup(true)
a._qualityBtns={}
local c=40
local d=10
local e=10
local f=2
for h,i in pairs(b)do
local j={
quality=i,
btnText=g.qualityColourConst.colorQualityNameTable[i],
btnCallBack=function(b,c)a:_qualityBtnCallBack(b,c)end
}
local k=SoulSkillResolveBtn:new(j)
a._qualityBtns[i]=k
a.Image_quality_bg:addChild(k)
k:setPosition(ccp(d,e))
e=e+f+c
end
end
_B(_M,"_freshDataList",7605)
function _cellSelectHandler(a,b,c)
if b=="select"then
a._proxy:addSelectItemData(c)
elseif b=="unselect"then
a._proxy:delSelectItemData(c)
end
a:_freshTargetIcon()
end
function _qualityBtnCallBack(a,b,c)
if b=="select"then
a._proxy:addSelectDataByQuality(c)
elseif b=="unselect"then
a._proxy:delSelectDataByQuality(c)
end
a:_freshDataList()
a:_freshTargetIcon()
end
function _freshTargetIcon(a)
local b=a._proxy:getSelectDataList()
a.Panel_peiyang:removeAllChildrenWithCleanup(true)
Logger.showTrace("========有问题 = %s",b)
if next(b)==nil then return end
local c
for d,e in pairs(b)do
if next(e)~=nil then
if c==nil then
c=d
elseif c<d then
c=d
end
end
end
if c==nil then return end
local f=b[c]
local h=nil
for i,j in pairs(f)do
h=j
break
end
a._icon=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,h.dbItem.id,0},g.priceTypeConst.TYPE_8,false)
a.Panel_peiyang:addChild(a._icon)
end
_B(_M,"_noteBagChangeHandler",126)
function _btnQualityHandler(a)
local b=a.Panel_quality:isVisible()
a.Panel_quality:setVisible(not b)
for c,d in pairs(a._qualityBtns)do
d:checkState()
end
end
function _btnResolveHandler(a)
a._proxy:csResolve(function()
a:_freshTargetIcon()
end)
end
function _createTabEvent(a)
local b={}
b.Panel_quality=function()a:_btnQualityHandler()end
b.Button_quality=function()a:_btnQualityHandler()end
b.Button_add=function()a:_btnResolveHandler()end
return b
end
function _createTabSound(a)
local b={}
b.Panel_quality=2
b.Button_quality=2
b.Button_add=2
return b
end end)
_R("game/modules/soulSkill/soulSkillResolve/SoulSkillResolveIconCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SoulSkillResolveProxy=_RM"soulSkill.soulSkillResolve.SoulSkillResolveProxy"
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a._proxy=SoulSkillResolveProxy:ins()
a:_initLayout()
end
_B(_M,"_initLayout",6491)
function setData(a,b,c)
super.setData(a,b,c)
a.bagItemData=b
a.index=c
a.Image_icon:removeAllChildrenWithCleanup(true)
a._icon=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,a.bagItemData.dbItem.id,0},g.priceTypeConst.TYPE_4,false)
a.Image_icon:addChild(a._icon)
g.fullScreenTipsManager:regTouchListener(a._icon,function()
a:_btnTouchHandler()
end,function()g.moduleManager.open(g.panelNameConst.soulSkillPreviewPanel,a.bagItemData)end)
a.Image_chose:setVisible(a._proxy:isSelectByItemData(a.bagItemData))
end
_B(_M,"setSelected",2059,"cancelSelected",2058,"_btnTouchHandler",3084,"_createTabEvent",533,"_createTabSound",533) end)
_R("game/modules/soulSkill/soulSkillResolve/SoulSkillResolveProxy",function(...) module(...,_SC"BaseProxy",_PS)
DecomposeConst=_RM"decompose.decomposeConst.DecomposeConst"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function getAllDataList(a)
local b={}
local c=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_SOUL_SKILL)
for d,e in pairs(c)do
if e.progress_level==0 and e.reinforce_level==1 then
b[d]=e
end
end
return b
end
function cleanSelectDataList(a)a._selectDataList=nil end
_B(_M,"getSelectDataList",1396,"addSelectItemData",5815,"delSelectItemData",2290)
function addSelectDataByQuality(a,b)
if a._selectDataList==nil then a._selectDataList={}end
if a._selectDataList[b]==nil then
a._selectDataList[b]={}
end
local c=a:getAllDataList()
local d=0
for e,f in pairs(a._selectDataList[b])do
d=d+1
end
for g,h in pairs(c)do
if h.dbItem.quality==b then
if d>=100 then
break
end
if not a._selectDataList[b][h.id]then
d=d+1
end
a._selectDataList[b][h.id]=h
end
end
end
function delSelectDataByQuality(a,b)a._selectDataList[b]=nil end
function isAllSelectByQuality(a,b)
if a._selectDataList==nil then return false end
if a._selectDataList[b]==nil then return false end
local c=a._selectDataList[b]
local d=a:getAllDataList()
for e,f in pairs(d)do
if b==f.dbItem.quality then
if c[f.id]==nil then return false end
end
end
return true
end
_B(_M,"isSelectByItemData",5422)
function csResolve(a,b)
if a._selectDataList==nil then return end
local c={}
for d,e in pairs(a._selectDataList)do
for f,h in pairs(e)do
table.insert(c,h.id)
end
end
if next(c)==nil then return end
g.network:sendMsg(g.netConst.CS_SOULSKILL_REFINERY,function(d,e)
Logger.showTrace("===武技回收预览=======%s",d)
local f=function()
a:_csGoResolve(c,b)
end
local h={type=DecomposeConst.BUTTON_REFINERY_SOULSKILL}
g.moduleManager.open(g.panelNameConst.getRewardTip,{d,f,h})
end,{c,0})
end
function _csGoResolve(a,b,c)
g.network:sendMsg(g.netConst.CS_SOULSKILL_REFINERY,function(b,d)
Logger.showTrace("===武技回收=======%s",b)
g.rewardManager:addRewardsByFixTb(b,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
a:cleanSelectDataList()
if c then c()end
end,{b,1})
end end)
