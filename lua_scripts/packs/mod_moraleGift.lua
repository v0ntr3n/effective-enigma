local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/moraleGift/AttrItemMoraleGiftNew",function(...) module(...,_SM"heroFormation.component.attr.AttrItemMoraleGift",_PS)
function ctor(a,b)a._listViewSize=b super.ctor(a)end
function initLayout(a)
a.panel=Layout:create()
a.panel:setSize(a._listViewSize)
a:addChild(a.panel)
a._container=a.panel
end
function updateGift(a)a:_initGift()end
function _initGift(a)
local b=moraleCalculateData:getGiftTb()
local c=moraleCalculateData.allGiftTb
local d=moraleCalculateData._morale
a._container:removeAllChildrenWithCleanup(true)
local e=#c
if(e==0)then
a:setSize(CCSize(0,0))
a:setVisible(false)
return
end
a:setVisible(true)
local f=0
local h=150
a.yPos={}
for i=e,1,-1 do
local j=c[i]
local k,l=j[1],j[2]
local m,n=a:_getColor(b[i])
local o=g.databaseManager.herogiftReader:getRowById(c[i].gift)
local p=a:_creatLabelName(n,o["name"])
a._container:addChild(p)
local q=nil
if(c[i].type==1)then
q=ImageView:create()
q:loadTexture("jsonUI/publicSource/word/public_word_yazhi.png")
a._container:addChild(q)
q:setAnchorPoint(ccp(0,1))
end
local r=o.des or lang("heroFormation_2")
if b[i]and c[i].darkGold_id==24 then
r=r..c[i].interface_des
end
local s=string.format("<tp=1,c=%s,fs=22,>%s@|",m,r)
if not b[i]then
s=string.format("<tp=1,c=ffc85c,fs=22,>"..c[i].interface_des2 .."@|",c[i].morale)..s
if c[i].darkGold_id==24 then
s=s..string.format("<tp=1,c=ffc85c,fs=22,>%s@|",c[i].interface_des)
end
end
s="<>"..s
local t=a:_creatLabelDes(s)
a._container:addChild(t)
f=f+t:getTextHeight()+7
p:setPosition(ccp(45,f))
t:setPosition(ccp(h,f))
if(q)then
q:setPosition(ccp(0,f+5))
end
a.yPos[i]=f+3
end
f=f+3
a.yPos[0]=f
local u=0
a:setSize(CCSize(a.panel:getSize().width,f+u))
end
function getNextY(a)local b=#moraleCalculateData:getGiftTb()return a.yPos[b]end
function getNextMorale(a)
local b=#moraleCalculateData:getGiftTb()
local c=#moraleCalculateData.allGiftTb
local d=b==c and c or b+1
return moraleCalculateData.allGiftTb[d].morale
end end)
_R("game/modules/moraleGift/AttrItemPurpleGoldMoraleGift",function(...) module(...,_SM"moraleGift.AttrItemMoraleGiftNew",_PS)
function updateGift(a)a:_initGift()end
function _initGift(a)
local b=moraleCalculateData:getPurpleGoldGiftTb()
local c=moraleCalculateData.allPurpleGoldGiftTb
local d=moraleCalculateData._purpleGoldMorale
a._container:removeAllChildrenWithCleanup(true)
local e=#c
if(e==0)then
a:setSize(CCSize(0,0))
a:setVisible(false)
return
end
a:setVisible(true)
local f=0
local h=150
a.yPos={}
for i=e,1,-1 do
local j=c[i]
local k,l=j[1],j[2]
local m,n=a:_getColor(b[i])
local o=g.databaseManager.herogiftReader:getRowById(c[i].gift)
local p=a:_creatLabelName(n,o["name"])
a._container:addChild(p)
local q=nil
if(c[i].type==1)then
q=ImageView:create()
q:loadTexture("jsonUI/publicSource/word/public_word_yazhi.png")
a._container:addChild(q)
q:setAnchorPoint(ccp(0,1))
end
local r=o.des or lang("heroFormation_2")
if b[i]and c[i].purpleGold_id==24 then
r=r..c[i].interface_des
end
local s=string.format("<tp=1,c=%s,fs=22,>%s@|",m,r)
if not b[i]then
s=string.format("<tp=1,c=ffc85c,fs=22,>"..c[i].interface_des2 .."@|",c[i].morale)..s
if c[i].purpleGold_id==24 then
s=s..string.format("<tp=1,c=ffc85c,fs=22,>%s@|",c[i].interface_des)
end
end
s="<>"..s
local t=a:_creatLabelDes(s)
a._container:addChild(t)
f=f+t:getTextHeight()+7
p:setPosition(ccp(45,f))
t:setPosition(ccp(h,f))
if(q)then
q:setPosition(ccp(0,f+5))
end
a.yPos[i]=f+3
end
f=f+3
a.yPos[0]=f
local u=0
a:setSize(CCSize(a.panel:getSize().width,f+u))
end
function getNextY(a)local b=#moraleCalculateData:getPurpleGoldGiftTb()return a.yPos[b]end
function getNextMorale(a)
local b=#moraleCalculateData:getPurpleGoldGiftTb()
local c=#moraleCalculateData.allPurpleGoldGiftTb
local d=b==c and c or b+1
return moraleCalculateData.allPurpleGoldGiftTb[d].morale
end end)
_R("game/modules/moraleGift/MoraleFormationCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
ArmIcon=_RM"heroFormation.component.ArmIcon"
BrochureItemIcon=_RS"itemIcon.BrochureItemIcon"
GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_hero_darkGold_moraleGift_cell")
a:addChild(a._panel)
a._name=a._panel:getUIByName("Label_name")
a._owner=a._panel:getUIByName("Label_equip_with")
a._exp=a._panel:getUIByName("Label_exp")
a._progressBar=a._panel:getUIByName("ProgressBar_6")
a._icon=a._panel:getUIByName("Image_frame")
end
function setData(a,b,c)
super.setData(a,b,c)
a._icon:removeAllChildren()
if b.type=="hero"then
a:onHero(b.info)
elseif b.type=="heroPurpleGold"then
a:onHeroPurpleGold(b.info)
elseif b.type=="jewel"then
a:onJewel(b.info)
elseif b.type=="jewelPurpleGold"then
a:onJewelPurpleGold(b.info)
elseif b.type=="treasure"then
a:onTreasure(b.info)
elseif b.type=="treasurePurpleGold"then
a:onTreasurePurpleGold(b.info)
elseif b.type=="godArm"then
a:onGodArm(b.info)
elseif b.type=="godArmPurpleGold"then
a:onGodArmPurpleGold(b.info)
elseif b.type=="pet"then
a:onPet(b.info)
elseif b.type=="purplePet"then
a:onPurplePet(b.info)
elseif b.type=="arm"then
a:onArm(b.info)
elseif b.type=="armPurpleGold"then
a:onArmPurpleGold(b.info)
elseif b.type=="brochure"then
a:onBrochure(b.info)
elseif b.type=="brochurePurpleGold"then
a:onBrochurePurpleGold(b.info)
elseif b.type=="godAnimal"then
a:onGodAnimal(b.info)
elseif b.type=="godAnimalPurpleGold"then
a:onGodAnimalPurpleGold(b.info)
end
end
function onHero(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getName())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
local c,d=b:getDarkGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2307"),c,d))
local e=b:getMaxMorale()
a._exp:setText(b:getMorale().."/"..e)
a._progressBar:setPercent(b:getMorale()/e*100)
local f=BaseHeroIcon:new()
f:setHeroInfo(b)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
g.moduleManager.open(g.panelNameConst.heroDarkGoldPanel,b)
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onHeroPurpleGold(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getName())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
local c,d=b:getPurpleGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2704"),c,d))
local e=b:getMaxPurpleGoldMorale()
a._exp:setText(b:getPurpleGoldMorale().."/"..e)
a._progressBar:setPercent(b:getPurpleGoldMorale()/e*100)
local f=BaseHeroIcon:new()
f:setHeroInfo(b)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
if b:isDarkGoldMax()then
g.moduleManager.open(g.panelNameConst.heroPurpleGoldPanel,b)
else
g.alertSuspend:showAlert(lang("translate_2882"))
end
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onJewel(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getNameWithProgressLevel())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getDarkGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2307"),c,d))
local e=b:getMaxMorale()
a._exp:setText(b:getMorale().."/"..e)
a._progressBar:setPercent(b:getMorale()/e*100)
local f=ArmIcon:new()
f:setItemInfo(b,100)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
g.moduleManager.open(g.panelNameConst.awakeDarkGoldPanel,{b})
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onJewelPurpleGold(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getNameWithProgressLevel())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getPurpleGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2704"),c,d))
local e=b:getMaxPurpleGoldMorale()
a._exp:setText(b:getPurpleGoldMorale().."/"..e)
a._progressBar:setPercent(b:getPurpleGoldMorale()/e*100)
local f=ArmIcon:new()
f:setItemInfo(b,100)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
if b:isDarkGoldMax()then
if b.route>0 then
g.moduleManager.open(g.panelNameConst.awakePurpleGoldPanel,{b})
else
g.moduleManager.open(g.panelNameConst.awakePurpleGoldRoutePanel,{b})
end
else
g.alertSuspend:showAlert(lang("translate_2883"))
end
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onTreasure(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getNameWithProgressLevel())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getDarkGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2307"),c,d))
local e=b:getMaxMorale()
a._exp:setText(b:getMorale().."/"..e)
a._progressBar:setPercent(b:getMorale()/e*100)
local f=ArmIcon:new()
f:setItemInfo(b,100)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
g.moduleManager.open(g.panelNameConst.treasureDarkGoldPanel,{b})
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onTreasurePurpleGold(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getNameWithProgressLevel())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getPurpleGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2704"),c,d))
local e=b:getMaxPurpleGoldMorale()
a._exp:setText(b:getPurpleGoldMorale().."/"..e)
a._progressBar:setPercent(b:getPurpleGoldMorale()/e*100)
local f=ArmIcon:new()
f:setItemInfo(b,100)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
if b:isDarkGoldMax()then
if b.route>0 then
g.moduleManager.open(g.panelNameConst.treasurePurpleGoldPanel,{b})
else
g.moduleManager.open(g.panelNameConst.treasurePurpleGoldRoutePanel,{b})
end
else
g.alertSuspend:showAlert(lang("translate_3265"))
end
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onGodArm(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getNameWithProgressLevel())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getDarkGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2307"),c,d))
local e=b:getMaxMorale()
a._exp:setText(b:getMorale().."/"..e)
a._progressBar:setPercent(b:getMorale()/e*100)
local f=ArmIcon:new()
f:setItemInfo(b,100)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
g.moduleManager.open(g.panelNameConst.godArmDarkGoldPanel,{b})
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onGodArmPurpleGold(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getNameWithProgressLevel())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getPurpleGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2704"),c,d))
local e=b:getMaxPurpleGoldMorale()
a._exp:setText(b:getPurpleGoldMorale().."/"..e)
a._progressBar:setPercent(b:getPurpleGoldMorale()/e*100)
local f=ArmIcon:new()
f:setItemInfo(b,100)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
if b:isDarkGoldMax()then
g.moduleManager.open(g.panelNameConst.godArmPurpleGoldPanel,{b})
else
g.alertSuspend:showAlert(lang("translate_3111"))
end
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onPet(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getNameWithProgressLevel())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getDarkGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2307"),c,d))
local e=b:getMaxMorale()
a._exp:setText(b:getMorale().."/"..e)
a._progressBar:setPercent(b:getMorale()/e*100)
local f=ArmIcon:new()
f:setItemInfo(b,100)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
g.moduleManager.open(g.panelNameConst.petDarkGoldPanel,{b})
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onPurplePet(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getNameWithProgressLevel())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getPurpleGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2704"),c,d))
local e=b:getMaxPurpleGoldMorale()
a._exp:setText(b:getPurpleGoldMorale().."/"..e)
a._progressBar:setPercent(b:getPurpleGoldMorale()/e*100)
local f=ArmIcon:new()
f:setItemInfo(b,100)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
if not b:isDarkGoldMax()then
g.alertSuspend:showAlert(lang("translate_3266"))
elseif b.route>0 then
g.moduleManager.open(g.panelNameConst.petPurpleGoldPanel,{b})
else
g.moduleManager.open(g.panelNameConst.petPurpleGoldRoutePanel,{b})
end
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onArm(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getNameWithProgressLevel())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getDarkGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2307"),c,d))
local e=b:getMaxMorale()
a._exp:setText(b:getMorale().."/"..e)
a._progressBar:setPercent(b:getMorale()/e*100)
local f=ArmIcon:new()
f:setItemInfo(b,100)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
g.moduleManager.open(g.panelNameConst.armDarkGoldPanel,{b})
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onArmPurpleGold(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b:getNameWithProgressLevel())
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getPurpleGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2704"),c,d))
local e=b:getMaxPurpleGoldMorale()
a._exp:setText(b:getPurpleGoldMorale().."/"..e)
a._progressBar:setPercent(b:getPurpleGoldMorale()/e*100)
local f=ArmIcon:new()
f:setItemInfo(b,100)
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
if b:isDarkGoldMax()then
g.moduleManager.open(g.panelNameConst.armPurpleGoldPanel,{b})
else
g.alertSuspend:showAlert(lang("translate_2884"))
end
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onBrochure(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b.dbItem.name)
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getDarkGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2307"),c,d))
local e=b:getMaxMorale()
a._exp:setText(b:getMorale().."/"..e)
a._progressBar:setPercent(b:getMorale()/e*100)
local f=BrochureItemIcon:new()
f:setItemInfo(b,100)
f:showStar()
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
g.moduleManager.open(g.panelNameConst.brochureDarkGoldPanel,{b})
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onBrochurePurpleGold(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b.dbItem.name)
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getPurpleGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2704"),c,d))
local e=b:getMaxPurpleGoldMorale()
a._exp:setText(b:getPurpleGoldMorale().."/"..e)
a._progressBar:setPercent(b:getPurpleGoldMorale()/e*100)
local f=BrochureItemIcon:new()
f:setItemInfo(b,100)
f:showStar()
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
if not b:isDarkGoldMax()then
g.alertSuspend:showAlert(lang("translate_3267"))
elseif b.route>0 then
g.moduleManager.open(g.panelNameConst.brochurePurpleGoldPanel,{b})
else
g.moduleManager.open(g.panelNameConst.brochurePurpleGoldRoutePanel,{b})
end
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onGodAnimal(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b.dbItem.name)
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getDarkGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2307"),c,d))
local e=b:getMaxMorale()
a._exp:setText(b:getMorale().."/"..e)
a._progressBar:setPercent(b:getMorale()/e*100)
local f=GodAnimalItemIcon:new()
f:setItemInfo(b,100)
f:showStar()
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
g.moduleManager.open(g.panelNameConst.godAnimalDarkGoldPanel,{b})
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end
function onGodAnimalPurpleGold(a,b)
a._owner:setVisible(true)
a._name:setVisible(true)
a._name:setText(b.dbItem.name)
a._name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local c,d=b:getPurpleGoldRankAndLevel()
a._owner:setText(string.format(lang("translate_2704"),c,d))
local e=b:getMaxPurpleGoldMorale()
a._exp:setText(b:getPurpleGoldMorale().."/"..e)
a._progressBar:setPercent(b:getPurpleGoldMorale()/e*100)
local f=GodAnimalItemIcon:new()
f:setItemInfo(b,100)
f:showStar()
a._icon:addChild(f)
a._panel:addEvent({Panel_28=function()
if not b:isDarkGoldMax()then
g.alertSuspend:showAlert(lang("translate_3112"))
elseif b.route>0 then
g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldPanel,{b})
else
g.moduleManager.open(g.panelNameConst.godAnimalPurpleGoldRoutePanel,{b})
end
end})
a._panel:addTouchBeginSoundMap({Panel_28=58})
end end)
_R("game/modules/moraleGift/MoraleGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
MoraleFormationCell=_RM"moraleGift.MoraleFormationCell"
AttrItemMoraleGift=_RM"moraleGift.AttrItemMoraleGiftNew"
AttrItemPurpleGoldMoraleGift=_RM"moraleGift.AttrItemPurpleGoldMoraleGift"
function ctor(a,b,c)
super.ctor(a,b,c)
a:initLayout()
a.cb=c
end
function getName(a)return g.panelNameConst.moraleGiftPanel end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_hero_darkGold_moraleGift_main")
a:addWidget(a._panel)
a._listViewButtons=a._panel:getUIByName("ListView_19")
a._listViewPurpleGoldButtons=a._panel:getUIByName("ListView_20")
a._listViewFormation=a._panel:getUIByName("ListView_hero")
a._btnDarkGold=a._panel:getUIByName("Button_dark")
a._btnPurpleGold=a._panel:getUIByName("Button_purple")
a:createCell()
a._red1=a._panel:getUIByName("Image_red")
a._red2=a._panel:getUIByName("Image_red1")
a._progessBar=a._panel:getUIByName("ProgressBar_6")
a._labelExp=a._panel:getUIByName("Label_exp")
a._labelMorale=a._panel:getUIByName("Label_morale")
a._labelMoraleDes=a._panel:getUIByName("Label_moraleDes")
a._labelTips=a._panel:getUIByName("Label_tips")
a._listViewGift=a._panel:getUIByName("ListView_moraleGift")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listViewFormation,nil,115,7,2,378,17)
a._listViewAdapter:regCellCreater(a._cellCreater,a)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:setOpacity(0)
a:_initButtons()
a:_initLeft()
g.uiEffectUtil:delayDoCallback(a._panel,0,function()
a:_giftsReady()
end)
end
_B(_M,"createEventTable",2621,"createTabSound",1938)
function createCell(a)
local b=g.baseJsonUI:new("UI_hero_darkGold_moraleGift_cell3")
a.buttonsCell=b
a._listViewButtons:pushBackCustomItem(b)
a._btnHero=a.buttonsCell:getUIByName("Button_hero")
a._btnJewel=a.buttonsCell:getUIByName("Button_hero_0")
a._btnTreasure=a.buttonsCell:getUIByName("Button_treasure")
a._btnGodArm=a.buttonsCell:getUIByName("Button_godarm")
a._btnPet=a.buttonsCell:getUIByName("Button_pet")
a._btnArm=a.buttonsCell:getUIByName("Button_arm")
a._btnBrochure=a.buttonsCell:getUIByName("Button_brochure")
a._btnGodAnimal=a.buttonsCell:getUIByName("Button_godAnimal")
local c=g.baseJsonUI:new("UI_hero_purpleGold_moraleGift_cell3")
a.buttonsCellPurpleGold=c
a._listViewPurpleGoldButtons:pushBackCustomItem(c)
a._btnHeroPurpleGold=a.buttonsCellPurpleGold:getUIByName("Button_hero")
a._btnJewelPurpleGold=a.buttonsCellPurpleGold:getUIByName("Button_hero_0")
a._btnTreasurePurpleGold=a.buttonsCellPurpleGold:getUIByName("Button_treasure")
a._btnGodArmPurpleGold=a.buttonsCellPurpleGold:getUIByName("Button_godarm")
a._btnPetPurpleGold=a.buttonsCellPurpleGold:getUIByName("Button_pet")
a._btnArmPurpleGold=a.buttonsCellPurpleGold:getUIByName("Button_arm")
a._btnBrochurePurpleGold=a.buttonsCellPurpleGold:getUIByName("Button_brochure")
a._btnGodAnimalPurpleGold=a.buttonsCellPurpleGold:getUIByName("Button_godAnimal")
end
function _initLeft(a)
a.tabButtonsMenu=TabButtonList:new()
a.tabButtonsMenu:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={[a._btnDarkGold]=5,[a._btnPurpleGold]=5}
a.tabButtonsMenu:setTouchBeginSoundMap(b)
local c={}
c[a._btnDarkGold]=function()a:_onDarkGold()end
c[a._btnPurpleGold]=function()a:_onPurpleGold()end
a.tabButtonsMenu:setButtons(c)
a.tabButtonsMenu:setDefaultSelect(a._btnDarkGold)
a:_onDarkGold()
end
function _onDarkGold(a)
a._listViewButtons:setVisible(true)
a._listViewPurpleGoldButtons:setVisible(false)
a._currentMenu=1
a._listViewGift:removeAllItems()
local b=a.banButtons[a._currentIndex or 1]and 1 or(a._currentIndex or 1)
a:_initGifts(INIT_TAB[1][b])
a.tabButtons:setDefaultSelect(a.btnList[b])
a._labelMoraleDes:setText(lang("ui_3070"))
g.mainData.heroFormationData:getMoraleCalculateData():resetRed(1)
a:updateRed()
end
function _onPurpleGold(a)
a._listViewButtons:setVisible(false)
a._listViewPurpleGoldButtons:setVisible(true)
a._currentMenu=2
a._listViewGift:removeAllItems()
local b=a.banPurpleGoldButtons[a._currentIndex or 1]and 1 or(a._currentIndex or 1)
a:_initGiftsPurpleGold(INIT_TAB[2][b])
a.tabButtonsPurpleGold:setDefaultSelect(a.btnListPurpleGold[b])
a._labelMoraleDes:setText(lang("translate_2878"))
g.mainData.heroFormationData:getMoraleCalculateData():resetRed(2)
a:updateRed()
end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={[a._btnHero]=5,[a._btnJewel]=5,[a._btnTreasure]=5,[a._btnGodArm]=5,[a._btnPet]=5,[a._btnArm]=5,[a._btnBrochure]=5,[a._btnGodAnimal]=5}
a.tabButtons:setTouchBeginSoundMap(b)
local c={}
c[a._btnHero]=function()a:_onHero()end
c[a._btnJewel]=function()a:_onJewel()end
c[a._btnTreasure]=function()a:_onTreasure()end
c[a._btnGodArm]=function()a:_onGodArm()end
c[a._btnPet]=function()a:_onPet()end
c[a._btnArm]=function()a:_onArm()end
c[a._btnBrochure]=function()a:_onBrochure()end
c[a._btnGodAnimal]=function()a:_onGodAnimal()end
local d=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_140)
local e=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_143)
local f=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_145)
local h=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_147)
local i=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_150)
local j=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_153)
local k=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_159)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a._btnHero)
a.btnList={a._btnHero,a._btnJewel,a._btnTreasure,a._btnGodArm,a._btnPet,a._btnPet,a._btnArm,a._btnBrochure,a._btnGodAnimal}
a.tabButtons:setBtnList(a.btnList)
a.banButtons={false,d,e,f,h,i,j,k}
a.tabButtons:setBtnVisible(a.banButtons)
a.tabButtonsPurpleGold=TabButtonList:new()
a.tabButtonsPurpleGold:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local l={[a._btnHeroPurpleGold]=5,[a._btnJewelPurpleGold]=5,[a._btnTreasurePurpleGold]=5,[a._btnGodArmPurpleGold]=5,[a._btnPetPurpleGold]=5,[a._btnArmPurpleGold]=5,[a._btnBrochurePurpleGold]=5,[a._btnGodAnimalPurpleGold]=5}
a.tabButtonsPurpleGold:setTouchBeginSoundMap(l)
local m={}
m[a._btnHeroPurpleGold]=function()a:_onHeroPurpleGold()end
m[a._btnJewelPurpleGold]=function()a:_onJewelPurpleGold()end
m[a._btnTreasurePurpleGold]=function()a:_onTreasurePurpleGold()end
m[a._btnGodArmPurpleGold]=function()a:_onGodArmPurpleGold()end
m[a._btnPetPurpleGold]=function()a:_onPurplePet()end
m[a._btnArmPurpleGold]=function()a:_onArmPurpleGold()end
m[a._btnBrochurePurpleGold]=function()a:_onBrochurePurpleGold()end
m[a._btnGodAnimalPurpleGold]=function()a:_onGodAnimalPurpleGold()end
local n=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_164)
local o=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_170)
local p=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_173)
local q=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_177)
local r=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_166)
local s=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_179)
local t=not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_182)
a.tabButtonsPurpleGold:setButtons(m)
a.tabButtonsPurpleGold:setDefaultSelect(a._btnHeroPurpleGold)
a.btnListPurpleGold={a._btnHeroPurpleGold,a._btnJewelPurpleGold,a._btnTreasurePurpleGold,a._btnGodArmPurpleGold,a._btnPetPurpleGold,a._btnArmPurpleGold,a._btnBrochurePurpleGold,a._btnGodAnimalPurpleGold}
a.tabButtonsPurpleGold:setBtnList(a.btnListPurpleGold)
a.banPurpleGoldButtons={false,n,o,p,q,r,s,t}
a.tabButtonsPurpleGold:setBtnVisible(a.banPurpleGoldButtons)
end
function _cellCreater(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("MoraleFormationCell")
if b~=nil then
return b
end
b=MoraleFormationCell:new()
b:setCellType("MoraleFormationCell")
return b
end
function _onHero(a)
a._currentIndex=1
a._labelTips:setText(lang("translate_2321"))
local b=g.mainData.heroFormationData:getAllHeroInfo()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpDarkGold()then
table.insert(c,{type="hero",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onHeroPurpleGold(a)
a._currentIndex=1
a._labelTips:setText(lang("translate_2879"))
local b=g.mainData.heroFormationData:getAllHeroInfo()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpDarkGold()then
local f=g.databaseManager.heroReader:getRowById(e.record.darkGold_id)
if f["hero_purpleGold_open"]==1 then
table.insert(c,{type="heroPurpleGold",info=e})
end
end
end
a._listViewAdapter:resetData(c)
end
function _onJewel(a)
a._currentIndex=2
a._labelTips:setText(lang("translate_2398"))
local b=g.mainData.heroFormationData:getAllAwakes()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpDarkGold()then
table.insert(c,{type="jewel",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onJewelPurpleGold(a)
a._currentIndex=2
a._labelTips:setText(lang("translate_2880"))
local b=g.mainData.heroFormationData:getAllAwakes()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpPurpleGold()then
table.insert(c,{type="jewelPurpleGold",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onTreasure(a)
a._currentIndex=3
a._labelTips:setText(lang("translate_2480"))
local b=g.mainData.heroFormationData:getAllTreasures()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpDarkGold()then
table.insert(c,{type="treasure",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onTreasurePurpleGold(a)
a._currentIndex=3
a._labelTips:setText(lang("translate_2924"))
local b=g.mainData.heroFormationData:getAllTreasures()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpPurpleGold()then
table.insert(c,{type="treasurePurpleGold",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onGodArm(a)
a._currentIndex=4
a._labelTips:setText(lang("translate_2500"))
local b=g.mainData.heroFormationData:getAllGodArms()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpDarkGold()then
table.insert(c,{type="godArm",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onGodArmPurpleGold(a)
a._currentIndex=4
a._labelTips:setText(lang("translate_2932"))
local b=g.mainData.heroFormationData:getAllGodArms()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpDarkGold()then
local f=g.itemFactory:getRecord(e.dbItem.darkGold_id)
if f["purpleGold_open"]==1 then
table.insert(c,{type="godArmPurpleGold",info=e})
end
end
end
a._listViewAdapter:resetData(c)
end
function _onPet(a)
a._currentIndex=5
a._labelTips:setText(lang("translate_2541"))
local b=g.mainData.heroFormationData:getAllPets()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpDarkGold()then
table.insert(c,{type="pet",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onPurplePet(a)
a._currentIndex=5
a._labelTips:setText(lang("translate_3017"))
local b=g.mainData.heroFormationData:getAllPets()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpPurpleGold()then
table.insert(c,{type="purplePet",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onArm(a)
a._currentIndex=6
a._labelTips:setText(lang("translate_2557"))
local b=clone(g.mainData.heroFormationData:getAllArms()or{})
table.sort(b,function(a,b)
return a.darkGold_level_attr_index>b.darkGold_level_attr_index
end)
local c={}
for d,e in ipairs(b)do
if e:isCanUpDarkGold()then
table.insert(c,{type="arm",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onArmPurpleGold(a)
a._currentIndex=6
a._labelTips:setText(lang("translate_2881"))
local b=clone(g.mainData.heroFormationData:getAllArms()or{})
table.sort(b,function(a,b)
return a.purpleGold_level_attr_index>b.purpleGold_level_attr_index
end)
local c={}
for d,e in ipairs(b)do
if e:isCanUpPurpleGold()then
table.insert(c,{type="armPurpleGold",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onBrochure(a)
a._currentIndex=7
a._labelTips:setText(lang("translate_2634"))
local b=g.mainData.heroFormationData:getAllBrochures()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpDarkGold()then
table.insert(c,{type="brochure",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onBrochurePurpleGold(a)
a._currentIndex=7
a._labelTips:setText(lang("translate_3048"))
local b=g.mainData.heroFormationData:getAllBrochures()or{}
local c={}
for d,e in ipairs(b)do
if e:isCanUpPurpleGold()then
table.insert(c,{type="brochurePurpleGold",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onGodAnimal(a)
a._currentIndex=8
a._labelTips:setText(lang("translate_2712"))
local b=g.mainData.heroFormationData:getGodAnimalData()or{}
local c={}
for d,e in pairs(b)do
if e:isCanUpDarkGold()then
table.insert(c,{type="godAnimal",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _onGodAnimalPurpleGold(a)
a._currentIndex=8
a._labelTips:setText(lang("translate_3113"))
local b=g.mainData.heroFormationData:getGodAnimalData()or{}
local c={}
for d,e in pairs(b)do
if e.dbItem.purpleGold_open==1 then
table.insert(c,{type="godAnimalPurpleGold",info=e})
end
end
a._listViewAdapter:resetData(c)
end
function _initGifts(a,b)
local c=AttrItemMoraleGift:new(a._listViewGift:getSize())
c:updateGift()
c:setOpacity(0)
a._listViewGift:pushBackCustomItem(c)
local d=function()
if not(c and c.getNextY)then return end
local d=c:getNextY()
if d<a._listViewGift:getSize().height then
a._listViewGift:jumpToBottom()
else
local e=a._listViewGift:getSize().height
local f=c:getSize().height
local g=(f-d)/(f-e)*100
a._listViewGift:jumpToPercentVertical(g)
end
c:setOpacity(255)
if b then b(a)end
end
g.uiEffectUtil:delayDoCallback(a._panel,0,d)
local e=g.mainData.heroFormationData:getMoraleCalculateData()._morale
a._labelMorale:setText(e)
local f=c:getNextMorale()
a._progessBar:setPercent(e/f*100)
a._labelExp:setText(e.."/"..f)
g.util.addLabelStroke(a._labelExp,ccc3(0x42,0x1f,0x1b),2)
end
function _initGiftsPurpleGold(a,b)
local c=AttrItemPurpleGoldMoraleGift:new(a._listViewGift:getSize())
c:updateGift()
c:setOpacity(0)
a._listViewGift:pushBackCustomItem(c)
local d=function()
if not(c and c.getNextY)then return end
local d=c:getNextY()
if d<a._listViewGift:getSize().height then
a._listViewGift:jumpToBottom()
else
local e=a._listViewGift:getSize().height
local f=c:getSize().height
local g=(f-d)/(f-e)*100
a._listViewGift:jumpToPercentVertical(g)
end
c:setOpacity(255)
if b then b(a)end
end
g.uiEffectUtil:delayDoCallback(a._panel,0,d)
local e=g.mainData.heroFormationData:getMoraleCalculateData()._purpleGoldMorale
a._labelMorale:setText(e)
local f=c:getNextMorale()
a._progessBar:setPercent(e/f*100)
a._labelExp:setText(e.."/"..f)
g.util.addLabelStroke(a._labelExp,ccc3(0x42,0x1f,0x1b),2)
end
INIT_TAB={{_onHero,_onJewel,_onTreasure,_onGodArm,_onPet,_onArm,_onBrochure,_onGodAnimal},
{_onHeroPurpleGold,_onJewelPurpleGold,_onTreasurePurpleGold,_onGodArmPurpleGold,_onPurplePet,_onArmPurpleGold,_onBrochurePurpleGold,_onGodAnimalPurpleGold}
}
function _giftsReady(a)a._panel:setOpacity(255)end
function upToTopLayer(a)
a._listViewGift:removeAllItems()
if a._currentMenu==2 then
a:_initGiftsPurpleGold(INIT_TAB[2][a._currentIndex or 1])
else
a:_initGifts(INIT_TAB[1][a._currentIndex or 1])
end
g.mainData.heroFormationData:getMoraleCalculateData():resetRed(a._currentMenu or 1)
end
_B(_M,"dispose",224)
function updateRed(a)
local b,c=g.mainData.heroFormationData:getMoraleCalculateData():getRed()
b=b or g.mainData.configData:getConfig("showMoraleGiftRed")or false
c=c or g.mainData.configData:getConfig("showPurpleGoldMoraleGiftRed")or false
a._red1:setVisible(b)
a._red2:setVisible(c)
if a.cb then
a.cb()
end
end end)
