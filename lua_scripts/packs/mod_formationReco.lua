local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/formationReco/FormationRecoComp",function(...) module(...,_SU"BaseUI",_PS)
TabButtonList=_RU"TabButtonList"
FormationRecoProxy=_RM("formationReco.FormationRecoProxy"):ins()
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
FormationRecoItem=_RM"formationReco.FormationRecoItem"
FormationRecoIllustrationItem=_RM"formationReco.FormationRecoIllustrationItem"
UIEffectUtil=_RU"UIEffectUtil"
ARM_PATH="heroDetail/"
DIRECT_ARM="shouzhizhiyinTX"
function ctor(a,b,c)
super.ctor(a,b)
FormationRecoProxy:checkDataAvialable(function(...)a:initUI()end)
end
function initUI(a)
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,DIRECT_ARM))
a.panel=g.baseJsonUI:new("UI_fightingUp_formationMain")
a:addChild(a.panel)
a:initComp()
end
function initComp(a)
a.weiBtn=a.panel:getUIByName("Button_wei")
a.shuBtn=a.panel:getUIByName("Button_shu")
a.wuBtn=a.panel:getUIByName("Button_wu")
a.qunBtn=a.panel:getUIByName("Button_qun")
a.leftBtn=a.panel:getUIByName("Button_left")
a.rightBtn=a.panel:getUIByName("Button_right")
local b=a.panel:getUIByName("ListView_formation")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.formationLVA=ListViewWithTitleLineAdapter:new()
a.formationLVA:regUI(b,FormationRecoIllustrationItem,210,FormationRecoItem,493,10,1,920,0)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local c={}
c[a.weiBtn]=function()a:tabsBtnHandler(1)end
c[a.shuBtn]=function()a:tabsBtnHandler(2)end
c[a.wuBtn]=function()a:tabsBtnHandler(3)end
c[a.qunBtn]=function()a:tabsBtnHandler(4)end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.weiBtn)
a:tabsBtnHandler(1)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
if FormationRecoProxy.firstEnter then
FormationRecoProxy.firstEnter=false
UIEffectUtil:playArmatureOnce(DIRECT_ARM,nil,ccp(750,300),1,a.panel,nil,nil)
end
end
function createTabEvent(a)
local b={}
local c=function(b)
a:resetLVAData(b)
end
b["Button_left"]=
function()
local b=FormationRecoProxy.countryId
local d=FormationRecoProxy.formationId-1
FormationRecoProxy:changeCountryAndIndex(b,d,c)
a:refreshArrowBtn(b,d)
end
b["Button_right"]=
function()
local b=FormationRecoProxy.countryId
local d=FormationRecoProxy.formationId+1
FormationRecoProxy:changeCountryAndIndex(b,d,c)
a:refreshArrowBtn(b,d)
end
return b
end
function createTabSound(a)
local b={}
b["Button_left"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_right"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function tabsBtnHandler(a,b)
local c=function(b)
a:resetLVAData(b)
end
FormationRecoProxy:changeCountryAndIndex(b,1,c)
a:refreshArrowBtn(b,1)
end
function refreshArrowBtn(a,b,c)
if c>1 then
a.leftBtn:setVisible(true)
else
a.leftBtn:setVisible(false)
end
if c<#FormationRecoProxy.formationIDs[b]then
a.rightBtn:setVisible(true)
else
a.rightBtn:setVisible(false)
end
end
function resetLVAData(a,b)a.formationLVA:resetData(b)end
_B(_M,"createInstance",239)
function clear(a)
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,DIRECT_ARM))
if a.formationLVA then
a.formationLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/formationReco/FormationRecoIllustrationItem",function(...) module(...,_SU"BaseListViewCell",_PS)
FormationRecoProxy=_RM("formationReco.FormationRecoProxy"):ins()
HEROPOSCONST={
x=-480,y=2,offset=110
}
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_fightingUp_illustrationItem")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.desLab=a.panel:getUIByName("Label_des")
a.bgImg=a.panel:getUIByName("Image_illustrationBg")
a.heroIcons={}
end
function setData(a,b)
for c=1,6 do
if a.heroIcons[c]then
a.heroIcons[c]:removeFromParentAndCleanup(true)
a.heroIcons[c]=nil
end
end
local d=g.databaseManager.illustrationReader:getRowById(b)
a.nameLab:setText(d.name)
a.desLab:setText(d.des)
local e,f,h,i,j
for k,l in ipairs(d.hero)do
if l==1 then
j=true
l=g.mainData.herosData:getMajorHeroInfo().htid
e=g.priceTypeConst.TIPS_TYPE_NONE
h=g.mainData.herosData:getMajorHeroInfo():getQuality()
i=false
else
j=false
e=g.priceTypeConst.TIPS_TYPE_CLICK
local m=g.databaseManager.heroReader:getInfoById(l)
h=m.init_quality
if g.mainData.herosData:getHtidNum(l)==0 then
i=true
else
i=false
end
end
a.heroIcons[k]=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,l,1,g.priceTypeConst.TYPE_5,false,e,true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
f=ccc3(g.qualityColourConst.getColourByQualityId(h))
if a.heroIcons[k].labelName then
if j then
a.heroIcons[k].labelName:setText(g.mainData.userdata.uname)
end
a.heroIcons[k].labelName:setColor(f)
end
a.bgImg:addChild(a.heroIcons[k])
local n=HEROPOSCONST.x+HEROPOSCONST.offset*k
local o=HEROPOSCONST.y
a.heroIcons[k]:setPosition(ccp(n-50,o-60))
end
end end)
_R("game/modules/formationReco/FormationRecoItem",function(...) module(...,_SU"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)
FormationRecoProxy=_RM("formationReco.FormationRecoProxy"):ins()
HEROPOSCONST={
{-280,90},
{0,90},
{280,90},
{-280,-90},
{0,-90},
{280,-90},
}
HEROSIZECONST={180,200}
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_fightingUp_formationItem")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.explainLab=a.panel:getUIByName("Label_explain")
a.bgImg=a.panel:getUIByName("Image_formationBg")
a.heroSprites={}
a.heroSpriteBgs={}
a.heroName={}
for c=1,6 do
local d=g.baseJsonUI:new("UI_fightingUp_heroItem")
d:setTouchEnabled(true)
d:setSize(CCSizeMake(HEROSIZECONST[1],HEROSIZECONST[2]))
local e,f=HEROPOSCONST[c][1],HEROPOSCONST[c][2]
d:setPosition(ccp(e-HEROSIZECONST[1]/2,f-HEROSIZECONST[2]/2))
a.heroSpriteBgs[c]=d
a.heroName[c]=d:getUIByName("Label_name")
a.heroName[c]:setZOrder(2)
a.bgImg:addChild(a.heroSpriteBgs[c])
end
g.util.addLabelStrokeHex(a.nameLab,"000000",1)
g.util.addLabelStrokeHex(a.explainLab,"000000",1)
end
function setData(a,b)
if a.heroSprites[1]then
for c=1,6 do
a.heroSprites[c]:removeFromParentAndCleanup(true)
a.heroSprites[c]=nil
end
end
a.nameLab:setText(b.formation_name)
a.explainLab:setText(b.des)
local d,e,f,h,i
for j,k in ipairs(b.hero)do
if k==1 then
i=true
k=g.mainData.herosData:getMajorHeroInfo().htid
else
i=false
end
local l=g.databaseManager.heroReader:getRowById(k)
a.heroName[j]:setColor(ccc3(g.qualityColourConst.getColourByQualityId(l.init_quality)))
local m=l["lh_id"]
local n=l["motion_id"]
local o={type=g.modelConst.MT_NPC,motion_id=n,npcData={}}
a.heroSprites[j]=g.actionDisplayManager:getActionSprite(o)
a.heroSprites[j]:setScale(0.8)
a.heroSprites[j]:setPosition(ccp(HEROSIZECONST[1]/2,0))
a.heroSpriteBgs[j]:addNode(a.heroSprites[j])
local p
if i then
a.heroName[j]:setText(g.mainData.userdata.uname)
p=function(a,b)
end
else
a.heroName[j]:setText(l.name)
p=function(a,b)
if b==TOUCH_EVENT_BEGAN then
elseif b==TOUCH_EVENT_ENDED then
g.moduleManager.open(g.panelNameConst.heroInfoTips,{hid=k})
end
end
end
a.heroSpriteBgs[j]:addTouchEventListener(p)
end
end
function dispose(a)
if a.heroSprites[1]then
for b=1,5 do
a.heroSprites[b]:removeFromParentAndCleanup(true)
a.heroSprites[b]=nil
end
end
super.dispose(a)
end end)
_R("game/modules/formationReco/FormationRecoProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil;
_B(_M,"ins",1057)
function ctor(a,...)
super.ctor(a,...)
a.formationIDs={}
for b=1,4 do
local c=g.databaseManager.formationRecoReader:getIdsByConditionStr(string.format('country = "%d"',b))
table.sort(c)
a.formationIDs[b]=c
end
a.firstEnter=true
end
function essentialData(a)return{g.mainData.heroFormationData}end
function changeCountryAndIndex(a,b,c,d)
a.countryId=b
a.formationId=c
local e=g.databaseManager.formationRecoReader:getRowById(a.formationIDs[b][c])
e.IsTitleData=true
local f=clone(e.illustration_id,true)
table.insert(f,1,e)
d(f)
end end)
