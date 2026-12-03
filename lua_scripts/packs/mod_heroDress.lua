local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/heroDress/HeroDressBookAttrPanel",function(...) module(...,_SU"BasePanel",_PS)HeroDressData=g.mainData.heroDressData
_B(_M,"ctor",3416,"initLayout",3897,"init",5236,"createItem",7815,"getName",422) end)
_R("game/modules/heroDress/HeroDressBookComp",function(...) module(...,_SU"BaseUI",_PS)
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
ListViewUnfixedWidthAdapter=_RU"listViewAdapter.listViewUnfixedWidthAdapter.ListViewUnfixedWidthAdapter"
HeroDressBookItem=_RM"heroDress.component.HeroDressBookItem"
HeroDressBookDoubleItem=_RM"heroDress.component.HeroDressBookDoubleItem"
HeroDressBookEmptyItem=_RM"heroDress.component.HeroDressBookEmptyItem"
TabButtonList=_RU"TabButtonList"
BaseCountryIcon=_RS"icon.BaseCountryIcon"
HeroDressData=g.mainData.heroDressData
function ctor(a,b,c)super.ctor(a)a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDress_handbook_comp")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bookLV=a.panel:getUIByName("ListView_heroDress")
a.left=a.panel:getUIByName("Image_left")
a.right=a.panel:getUIByName("Image_right")
a.labelHeroGift=a.panel:getUIByName("Label_hero_gift")
a.progressBarPoint=a.panel:getUIByName("ProgressBar_point")
a.labelPointDes=a.panel:getUIByName("Label_10")
a.labelPointNext=a.panel:getUIByName("Label_next")
a.labelPointProgress=a.panel:getUIByName("Label_progress")
a.labelNextGift=a.panel:getUIByName("Label_hero_gift")
a.countryBtns={}
local b={}
for c=1,4 do
local d=a.panel:getUIByName("Button_country"..c)
a:addCountryIcon(d,c)
b[d]=function()a:tabButtonHandler(c)end
a.countryBtns[c]=d
end
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtons(b)
a.tabButtons:setAllDefaultSound(g.soundConst.SOUND_UI_NORMAL_TABBUTTON)
a.tabButtons:setDefaultSelect(a.countryBtns[1])
a:tabButtonHandler(1)
a:updateBottom()
end
function updateBottom(a)
local b=g.databaseManager.heroDressBookPointReader:getAllIds()
local c
for d,e in ipairs(b)do
local f=g.databaseManager.heroDressBookPointReader:getRowById(e)
if g.mainData.heroDressData.point<f.point_need then
c=e
break
end
end
if not c then
local h=g.databaseManager.heroDressBookPointReader:getRowById(#b)
local i=h.point_need
a.labelPointProgress:setText(string.format("%s/%s",g.mainData.heroDressData.point,i))
a.labelNextGift:setText(g.databaseManager.herogiftReader:getRowById(h.hero_gift_id).des)
a.labelNextGift:setColor(ccc3(0x52,0xf9,0x1e))
a.progressBarPoint:setPercent(100)
a.labelPointNext:setText("")
a.labelPointDes:setText(lang("translate_2463"))
else
local j=g.databaseManager.heroDressBookPointReader:getRowById(c).point_need
a.labelPointProgress:setText(string.format("%s/%s",g.mainData.heroDressData.point,j))
a.progressBarPoint:setPercent(100*g.mainData.heroDressData.point/j)
a.labelPointNext:setText(string.format(lang("translate_2464"),j))
a.labelNextGift:setText(g.databaseManager.herogiftReader:getRowById(g.databaseManager.heroDressBookPointReader:getRowById(c).hero_gift_id).des)
end
end
function refreshLVA(a)
local b=20
local c=50
local d=172
a.bookLVA=ListViewUnfixedWidthAdapter:new()
a.bookLVA:regUI(a.bookLV,nil,0,1)
a.bookLVA:regCellCreater(a.unfixedCellCreater,a)
local e=function(b,c)
if c==SCROLLVIEW_EVENT_SCROLL_END then
if a.bookLVA:getPercent()<1 then
a.left:setVisible(false)
a.right:setVisible(true)
elseif a.bookLVA:getPercent()>99 then
a.left:setVisible(true)
a.right:setVisible(false)
else
a.left:setVisible(true)
a.right:setVisible(true)
end
end
end
a.bookLVA:regScorllViewEventCb(e)
local f=g.databaseManager.heroDressBookReader
local h={}
for i,j in ipairs(HeroDressData._suitData)do
if(not j.is_story)and f:getRowById(j.id).country==a.curCountry then
table.insert(h,j)
end
end
local k={}
local l={}
for m,n in ipairs(h)do
if not l[n.id]then
for o,p in ipairs(n.heroDress_multiple_id)do
l[p]=true
end
local q=ListViewUnfixedWidthDto:new()
local r=#n.heroDress_tid
if n.heroDress_multiple_id and next(n.heroDress_multiple_id)then
r=#n.heroDress_multiple_id
end
q:setData(n)
q:setCellWidth((r-1)*b+d*r+c*2)
table.insert(k,q)
end
end
local s=ListViewUnfixedWidthDto:new()
s:setData({})
s:setCellWidth(444)
table.insert(k,s)
a.bookLVA:resetData(k)
a.datalist=k
end
function unfixedCellCreater(a,b,c)
local d
if c._data.heroDress_multiple_id and next(c._data.heroDress_multiple_id)then
d=2
elseif c._data.id then
d=1
else
d=0
end
local e=a.bookLVA:getCellByCellTypeFromPool("type_"..d)
if e~=nil then
return e
end
if d==1 then
e=HeroDressBookItem:new()
elseif d==2 then
e=HeroDressBookDoubleItem:new()
else
e=HeroDressBookEmptyItem:new()
end
e:setCellType("type_"..d)
return e
end
function tabButtonHandler(a,b)a.curCountry=b a:refreshLVA()end
function createEventTable(a)
local b={}
b["Button_attr"]=function()a:onButtonAttr()end
b["Button_intro"]=function()a:onButtonIntro()end
b["Image_6"]=function()g.moduleManager.open(g.panelNameConst.heroDressBookGiftPanel)end
return b
end
function createTabSound(a)
local b={}
b["Button_attr"]=2
b["Button_intro"]=2
b["Image_6"]=2
return b
end
function onButtonAttr(a)g.moduleManager.open(g.panelNameConst.heroDressBookAttrPanel)end
_B(_M,"onButtonIntro",1415,"createInstance",239,"addCountryIcon",3009,"dispose",2071) end)
_R("game/modules/heroDress/HeroDressBookGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroDressBookGiftCell=_RM"heroDress.component.HeroDressBookGiftCell"
HeroDressData=g.mainData.heroDressData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3269,"initLayout",6357,"cellCreater",4103,"init",145,"createGiftItems",5842,"getName",423) end)
_R("game/modules/heroDress/HeroDressInfoPanel",function(...) module(...,_SU"BasePanel",_PS)LihuiSprite=_RU"lihui.LihuiSprite"
function ctor(a,b,c)a.id=c a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDress_information")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.label_intro=a.panel:getUIByName("Label_intro")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.label_name=a.panel:getUIByName("Label_name")
a.record=g.databaseManager.heroDressReader:getRowById(a.id)
a.label_intro:setText(a.record["intro"])
a.label_name:setText(a.record["name"])
local b,c,d=g.qualityColourConst.getColourByQualityId(a.record["quality"])
a.label_name:setColor(ccc3(b,c,d))
a:addLihuiSprite()
end
_B(_M,"addLihuiSprite",5935,"createEventTable",2599)
function getName(a)return g.panelNameConst.heroDressInfoPanel end end)
_R("game/modules/heroDress/HeroDressPanel",function(...) module(...,_SU"BasePanel",_PS)
BaseRotateList=_RU"rotateList.BaseRotateList"
HeroDressRotateItem=_RM"heroDress.HeroDressRotateItem"
HeroDressProxy=_RM"heroDress.HeroDressProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.heroInfo=c
a.proxy=HeroDressProxy:ins()
a.proxy.is_show_lihui=true
a.motion_id_map={}
a:initDressDataList()
a:initLayout()
end
_B(_M,"dispose",975)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDress_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.label_name=a.panel:getUIByName("Label_name")
a.button_huoqu=a.panel:getUIByName("Button_huoqu")
a.button_qiehuan=a.panel:getUIByName("Button_qiehuan")
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
end
_B(_M,"showFinished",1031,"initRotateList",7395)
function initDressDataList(a)
a.dress_data_list={}
table.insert(a.dress_data_list,a:createDressData(0))
for b,c in ipairs(a.heroInfo["record"]["dress_id"])do
table.insert(a.dress_data_list,a:createDressData(c))
g.mainData.heroDressData.dress_new[c]=nil
end
for d=1,4 do
if(a.dress_data_list[d]==nil)then
a.dress_data_list[d]={}
end
end
end
function createDressData(a,b)
local c=nil
if(b==0)then
c={id=b,name=a.heroInfo:getName(),lh_id=a:getLihuiId(),motion_id=a:getMotionId(),is_scale=a.heroInfo["record"]["is_scale"],is_have=true
,quality=a.heroInfo["quality"]}
a:loadArmatureRes(a:getMotionId())
else
local d=g.databaseManager.heroDressReader:getRowById(b)
c={id=b,name=d["name"],lh_id=d["lh_id"],motion_id=d["motion_id"],is_scale=d["is_scale"],is_have=g.mainData.heroDressData.dressMap[b]
,quality=d["quality"]}
a:loadArmatureRes(d["motion_id"])
end
return c
end
_B(_M,"getLihuiId",4985,"getMotionId",4986,"_moveEndCb",1803)
function update(a,b)
a.select_index=b
local c=a.dress_data_list[a.select_index]
if(c["id"]==nil)then
a.label_name:setText(" ")
a.button_huoqu:setVisible(false)
return
else
a.button_huoqu:setVisible(true)
end
a.label_name:setText(c["name"])
local d,e,f=g.qualityColourConst.getColourByQualityId(c["quality"])
a.label_name:setColor(ccc3(d,e,f))
local h=""
if(not c["is_have"])then
h=lang("ui_675")
elseif(a.heroInfo["dress_id"]==c["id"])then
h=lang("arm_34")
else
h=lang("ui_205")
end
a.button_huoqu:setTitleText(h)
end
_B(_M,"createEventTable",5895,"createTabSound",3835,"onButtonTujian",2101,"onButtonQiehuan",6143,"onButtonHuoqu",6825,"loadArmatureRes",3854,"clearArmatureRes",2556)
function getName(a)return g.panelNameConst.heroDressPanel end end)
_R("game/modules/heroDress/HeroDressProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function sendSetDress(a,b,c,d)
if(b["dressId"]==c)then
return
end
g.network:sendMsg("dressHero.setDress",
function(c,e)
a:onSetDress(c,e,b,d)
end,
{b["hid"],c})
end
_B(_M,"onSetDress",5684) end)
_R("game/modules/heroDress/HeroDressRotateItem",function(...) module(...,_SU"BaseListViewCell",_PS)
LihuiSprite=_RU"lihui.LihuiSprite"
HeroDressProxy=_RM"heroDress.HeroDressProxy"
function ctor(a)
super.ctor(a)
a.proxy=HeroDressProxy:ins()
a.armature=nil
end
function setData(a,b,c)
super.setData(a,b,c)
a:removeHeroView()
if(b["id"]==nil)then
return
end
if(a.proxy.is_show_lihui)then
a:addLihuiSprite(b["lh_id"])
else
a:addArmature(b["motion_id"],b["is_scale"],b["motion_effect"],b["spine_effect"])
end
end
function addLihuiSprite(a,b)
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(b)
a.armature:setScale(0.8)
a:addChild(a.armature)
end
function addArmature(a,b,c,d,e)
local f={type=g.modelConst.MT_NPC,motion_id=b,npcData={},is_scale=c,motion_effect=d,body_effect=e}
a.armature=g.actionDisplayManager:creatActionSprite(f)
a.armature:setScale(1.38)
a:addNode(a.armature)
end
_B(_M,"removeHeroView",5156) end)
_R("game/modules/heroDress/HeroStoryDressBookComp",function(...) module(...,_SU"BaseUI",_PS)
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
ListViewUnfixedWidthAdapter=_RU"listViewAdapter.listViewUnfixedWidthAdapter.ListViewUnfixedWidthAdapter"
HeroStoryDressBookItem=_RM"heroDress.component.HeroStoryDressBookItem"
HeroStoryDressBookDoubleItem=_RM"heroDress.component.HeroStoryDressBookDoubleItem"
HeroDressBookEmptyItem=_RM"heroDress.component.HeroDressBookEmptyItem"
TabButtonList=_RU"TabButtonList"
BaseCountryIcon=_RS"icon.BaseCountryIcon"
HeroDressData=g.mainData.heroDressData
function ctor(a,b,c)super.ctor(a)a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroStory_dress_handbook_comp")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bookLV=a.panel:getUIByName("ListView_heroStory_dress")
a.left=a.panel:getUIByName("Image_left")
a.right=a.panel:getUIByName("Image_right")
a.countryBtns={}
local b={}
for c=1,5 do
local d=a.panel:getUIByName("Button_country"..c)
a:addCountryIcon(d,c)
b[d]=function()a:tabButtonHandler(c)end
a.countryBtns[c]=d
end
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtons(b)
a.tabButtons:setAllDefaultSound(g.soundConst.SOUND_UI_NORMAL_TABBUTTON)
a.tabButtons:setDefaultSelect(a.countryBtns[1])
a:tabButtonHandler(1)
end
function refreshLVA(a)
local b=20
local c=50
local d=172
a.bookLVA=ListViewUnfixedWidthAdapter:new()
a.bookLVA:regUI(a.bookLV,nil,0,1)
a.bookLVA:regCellCreater(a.unfixedCellCreater,a)
local e=function(b,c)
if c==SCROLLVIEW_EVENT_SCROLL_END then
if a.bookLVA:getPercent()<1 then
a.left:setVisible(false)
a.right:setVisible(true)
elseif a.bookLVA:getPercent()>99 then
a.left:setVisible(true)
a.right:setVisible(false)
else
a.left:setVisible(true)
a.right:setVisible(true)
end
end
end
a.bookLVA:regScorllViewEventCb(e)
local f=g.databaseManager.heroStoryDressBookReader
local h={}
for i,j in ipairs(HeroDressData._suitData)do
if f:checkHasId(j.id)then
local k=f:getRowById(j.id)
if k.country==a.curCountry and j.is_story then
table.insert(h,j)
end
end
end
local l={}
local m={}
for n,o in ipairs(h)do
if not m[o.id]then
for p,q in ipairs(o.heroDress_multiple_id)do
m[q]=true
end
local r=ListViewUnfixedWidthDto:new()
local s=#o.heroDress_tid
if o.heroDress_multiple_id and next(o.heroDress_multiple_id)then
s=#o.heroDress_multiple_id
end
r:setData(o)
r:setCellWidth((s-1)*b+d*s+c*2)
table.insert(l,r)
end
end
local t=ListViewUnfixedWidthDto:new()
t:setData({})
t:setCellWidth(444)
table.insert(l,t)
a.bookLVA:resetData(l)
a.datalist=l
end
function unfixedCellCreater(a,b,c)
local d
if c._data.heroDress_multiple_id and next(c._data.heroDress_multiple_id)then
d=2
elseif c._data.id then
d=1
else
d=0
end
local e=a.bookLVA:getCellByCellTypeFromPool("type_"..d)
if e~=nil then
return e
end
if d==1 then
e=HeroStoryDressBookItem:new()
elseif d==2 then
e=HeroStoryDressBookDoubleItem:new()
else
e=HeroDressBookEmptyItem:new()
end
e:setCellType("type_"..d)
return e
end
function tabButtonHandler(a,b)a.curCountry=b a:refreshLVA()end
function createEventTable(a)
local b={}
b["Button_attr"]=function()a:onButtonAttr()end
b["Button_intro"]=function()a:onButtonIntro()end
return b
end
function createTabSound(a)
local b={}
b["Button_attr"]=2
b["Button_intro"]=2
return b
end
function onButtonAttr(a)
g.moduleManager.open(g.panelNameConst.heroDressBookAttrPanel,"is_story")
end
_B(_M,"onButtonIntro",1415,"createInstance",239,"addCountryIcon",3009,"dispose",2071) end)
_R("game/modules/heroDress/HeroStoryDressInfoPanel",function(...) module(...,_SU"BasePanel",_PS)LihuiSprite=_RU"lihui.LihuiSprite"
function ctor(a,b,c)a.id=c a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroStory_dress_information")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.label_intro=a.panel:getUIByName("Label_intro")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.label_name=a.panel:getUIByName("Label_name")
a.record=g.databaseManager.heroDressReader:getRowById(a.id)
a.label_intro:setText(a.record["intro"])
a.label_name:setText(a.record["name"])
local b,c,d=g.qualityColourConst.getColourByQualityId(a.record["quality"])
a.label_name:setColor(ccc3(b,c,d))
a:addLihuiSprite()
end
_B(_M,"addLihuiSprite",5935,"createEventTable",2599)
function getName(a)return g.panelNameConst.heroStoryDressInfoPanel end end)
_R("game/modules/heroDress/HeroStoryDressPanel",function(...) module(...,_SU"BasePanel",_PS)
BaseRotateList=_RU"rotateList.BaseRotateList"
HeroDressRotateItem=_RM"heroDress.HeroDressRotateItem"
HeroDressProxy=_RM"heroDress.HeroDressProxy"
TouchSprite=_RU"touchSprite.TouchSprite"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",5826,"dispose",975)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroStory_dress_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.image_name_bg=a.panel:getUIByName("Image_name_bg")
a.label_name=a.panel:getUIByName("Label_name")
a.image_name=a.panel:getUIByName("Image_name")
a.panel_name=a.panel:getUIByName("Panel_name")
a.button_huoqu=a.panel:getUIByName("Button_huoqu")
a.button_qiehuan=a.panel:getUIByName("Button_qiehuan")
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
a.panel_info=a.panel:getUIByName("Panel_info")
a.label_hero_story=a.panel:getUIByName("Label_hero_story")
a.list_view_hero_story=a.panel:getUIByName("ListView_hero_story")
a.list_view_hero_story:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
if a.rotateList then
a.rotateList:setTouchEnabled(false)
end
elseif c==TOUCH_EVENT_MOVED then
elseif c==TOUCH_EVENT_ENDED then
if a.rotateList then
a.rotateList:setTouchEnabled(true)
end
end
end)
for b=1,6 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_all_attr"..b]=a.panel:getUIByName("Label_all_attr"..b)
a["label_attr"..b]:setVisible(false)
a["label_all_attr"..b]:setVisible(false)
end
end
_B(_M,"showFinished",1031,"initRotateList",7395,"initDressDataList",7021)
function createDressData(a,b)
local c=nil
if(b==0)then
c={id=b,name=a.heroInfo:getName(),lh_id=a:getLihuiId(),motion_id=a:getMotionId(),is_scale=a.heroInfo["record"]["is_scale"],is_have=true
,quality=a.heroInfo["quality"],heroInfo=a.heroInfo,motion_effect=a.heroInfo["record"]["motion_effect"],body_effect=a.heroInfo["record"]["spine_effect "]}
a:loadArmatureRes(a:getMotionId())
else
local d=g.databaseManager.heroDressReader:getRowById(b)
local e=g.databaseManager.heroModelReader:getRowById(d["motion_id"])
c={id=b,name=d["name"],lh_id=d["lh_id"],motion_id=d["motion_id"],is_scale=d["is_scale"],is_have=g.mainData.heroDressData.dressMap[b]
,quality=d["quality"],heroInfo=d,motion_effect=e["motion_effect"]}
a:loadArmatureRes(d["motion_id"])
end
return c
end
_B(_M,"getLihuiId",4985,"getMotionId",4986,"_moveEndCb",1803,"setIntroduction",3729,"setAllAttr",8341,"setAttr",8121,"update",8313,"createEventTable",5895,"createTabSound",3835,"onButtonTujian",2097,"onButtonQiehuan",6143,"onButtonHuoqu",6825,"loadArmatureRes",3854,"clearArmatureRes",2556,"getName",427) end)
_R("game/modules/heroDress/component/HeroDressBookDoubleItem",function(...) module(...,_SU"BaseListViewCell",_PS)
HeroDressData=g.mainData.heroDressData
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDress_handbook_dressHero")
a:addChild(a.panel)
a.label_title=a.panel:getUIByName("Label_title")
a.panel_image=a.panel:getUIByName("Panel_image")
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_title=a.panel:getUIByName("Image_title")
a.image_zhanli1=a.panel:getUIByName("Image_zhanli")
a.image_zhanli1:setAnchorPoint(ccp(0,0.5))
a.image_zhanli2=a.panel:getUIByName("Image_zhanli2")
a.image_zhanli2:setAnchorPoint(ccp(0,0.5))
a.image_zhanli3=a.panel:getUIByName("Image_zhanli3")
a.image_zhanli3:setAnchorPoint(ccp(0,0.5))
a.image_fc1=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc1:setText(1000)
a.image_fc1:setAnchorPoint(ccp(0,0.5))
a.image_fc1:setPositionX(a.image_zhanli1:getSize().width)
a.image_zhanli1:addChild(a.image_fc1)
a.image_fc2=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc2:setText(1000)
a.image_fc2:setAnchorPoint(ccp(0,0.5))
a.image_fc2:setPositionX(a.image_zhanli2:getSize().width)
a.image_zhanli2:addChild(a.image_fc2)
a.image_fc3=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc3:setText(1000)
a.image_fc3:setAnchorPoint(ccp(0,0.5))
a.image_fc3:setPositionX(a.image_zhanli3:getSize().width)
a.image_zhanli3:addChild(a.image_fc3)
a.bookCells={}
end
function setData(a,b)
a.data=b
local c=b._data
a.logicData=c
local d=#c.heroDress_multiple_id
for e=1,3 do
a["image_zhanli"..e]:setVisible(e<=d)
end
local f=g.databaseManager.heroDressBookReader
a:addCell()
local h={}
local i={}
local j={}
local k={}
for l=1,d do
h[l]=f:getRowById(c.heroDress_multiple_id[l])
a.label_title:setText(h[1]["name"])
i[l]=h[l]["suit_attr"]
j[l]=f:getOutputData(c.heroDress_multiple_id[l])
local m=0
for n=1,4 do
local o=a["label_attr"..l..n]
local p=i[l][n]
if(p)then
local q=string.format("%s+%s",g.databaseManager.affixReader:getAffixNameById(p[1]),g.databaseManager.affixReader:getShowValue(p[1],p[2]))
o:setText(q)
m=n
else
break
end
end
local r=m
for s=1,4-r do
local t=a["label_attr"..l..(s+r)]
local u=j[l][s]
if(u)then
local v=string.format("%s+%d%%",g.bookBonusConst.OUTPUT_NAME[u[1]],u[2]/100)
t:setText(v)
m=s
else
t:setText("")
end
end
k[l]={}
for w=1,4 do
local x=i[l][w]
if(x)then
k[l][x[1]]=x[2]
end
end
a:addFc(AttrCalculateUtil:getAttrMapFc(k[l]),l)
end
end
_B(_M,"addFc",3131)
function addCell(a)
local b=20
local c=50
local d=c
local e=172
local f=a.panel:getSize().height
local h=0
local i=#a.logicData["heroDress_multiple_id"]
if i==1 then
h=60
else
h=100
end
for j,k in ipairs(a.logicData["heroDress_multiple_id"])do
local l=g.databaseManager.heroDressReader:getRowById(k)
local m=a:createCell(l,j)
local n=g.databaseManager.heroDressBookReader:getRowById(k)
m:getUIByName("Label_point"):setText(lang("translate_2465")..n.point)
g.util.addLabelStroke(m:getUIByName("Label_point"),ccc3(00,00,00))
table.insert(a.bookCells,m)
m:setPositionX(d)
a.panel_image:addChild(m)
d=d+e+b
local o=HeroDressData._heroDressData[k].isHave
if(o)then
m:setOpacity(255)
m:getUIByName("Image_jihuo"):setVisible(true)
else
m:setOpacity(150)
m:getUIByName("Image_jihuo"):setVisible(false)
end
end
local p=#a.logicData["heroDress_multiple_id"]
local q=(p-1)*b+e*p+c*2
a:setSize(CCSize(q,f))
a.image_bg:setSize(CCSize(q-10,f-18))
a.image_bg:setPositionX(5)
a.image_title:setPositionX(q/2)
end
function createCell(a,b,c)
local d=g.baseJsonUI:new("UI_heroDress_handbook_dressHero_cell")
d:getUIByName("Label_name"):setText(b["name"])
d:getUIByName("Image_icon"):loadTexture(string.format("gameImage/icon/%s.png",b["book_icon"]))
for e=1,4 do
a["label_attr"..c..e]=d:getUIByName("Label_attr"..e)
end
return d
end
_B(_M,"clearData",3818,"dispose",224) end)
_R("game/modules/heroDress/component/HeroDressBookEmptyItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDress_handbook_empty")
a:addChild(a.panel)
a:setSize(CCSize(444,470))
a.panel:getUIByName("Image_icon1"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")
a.panel:getUIByName("Image_icon2"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")
end end)
_R("game/modules/heroDress/component/HeroDressBookGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",5264)
function setData(a,b,c)
super.setData(a,b,c)
local d=g.mainData.heroDressData.point>=b.point_need
a.labelName:setText(string.format(lang("translate_2466"),b.point_need))
local e=g.databaseManager.herogiftReader:getRowById(b.hero_gift_id)
a.labelState:setText(e.des)
if d then
a.labelName:setColor(ccc3(0x52,0xf9,0x1e))
a.labelState:setColor(ccc3(0x52,0xf9,0x1e))
else
a.labelName:setColor(ccc3(0xff,0xc8,0x5c))
a.labelState:setColor(ccc3(0xff,0xc8,0x5c))
end
end end)
_R("game/modules/heroDress/component/HeroDressBookItem",function(...) module(...,_SU"BaseListViewCell",_PS)
HeroDressData=g.mainData.heroDressData
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDress_handbook_item")
a:addChild(a.panel)
a.label_title=a.panel:getUIByName("Label_title")
a.panel_image=a.panel:getUIByName("Panel_image")
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_title=a.panel:getUIByName("Image_title")
a.image_zhanli=a.panel:getUIByName("Image_zhanli")
a.image_zhanli:setAnchorPoint(ccp(0,0.5))
a.image_fc=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc:setText(1000)
a.image_fc:setAnchorPoint(ccp(0,0.5))
a.image_fc:setPositionX(a.image_zhanli:getSize().width)
a.image_zhanli:addChild(a.image_fc)
a.bookCells={}
end
function setData(a,b)
a.data=b
local c=b._data
a.logicData=c
local d=g.databaseManager.heroDressBookReader
local e=d:getRowById(c.id)
a.label_title:setText(e["name"])
local f=e["suit_attr"]
local h=d:getOutputData(c.id)
a:addCell()
local i=0
for j=1,4 do
local k=a["label_attr"..j]
local l=f[j]
if(l)then
local m=string.format("%s+%s",g.databaseManager.affixReader:getAffixNameById(l[1]),g.databaseManager.affixReader:getShowValue(l[1],l[2]))
k:setText(m)
i=j
else
break
end
end
local n=i
for o=1,4-n do
local p=a["label_attr"..(o+n)]
local q=h[o]
if(q)then
local r=string.format("%s+%d%%",g.bookBonusConst.OUTPUT_NAME[q[1]],q[2]/100)
p:setText(r)
i=o
else
p:setText("")
end
end
local s={}
for t=1,4 do
local u=f[t]
if(u)then
s[u[1]]=u[2]
end
end
a:addFc(AttrCalculateUtil:getAttrMapFc(s))
end
_B(_M,"addFc",5865)
function addCell(a)
local b=20
local c=50
local d=c
local e=172
local f=a.panel:getSize().height
local h=0
local i=#a.logicData["heroDress_tid"]
if i==1 then
h=60
else
h=100
end
for j,k in ipairs({a.logicData["heroDress_tid"][1]})do
local l=g.databaseManager.heroDressReader:getRowById(k)
local m=a:createCell(l)
local n=g.databaseManager.heroDressBookReader:getRowById(k)
m:getUIByName("Label_point"):setText(lang("translate_2465")..n.point)
g.util.addLabelStroke(m:getUIByName("Label_point"),ccc3(00,00,00))
table.insert(a.bookCells,m)
m:setPositionX(d)
a.panel_image:addChild(m)
d=d+e+b
local o=HeroDressData._heroDressData[k].isHave
if(o)then
m:setOpacity(255)
m:getUIByName("Image_jihuo"):setVisible(true)
else
m:setOpacity(150)
m:getUIByName("Image_jihuo"):setVisible(false)
end
end
local p=#a.logicData["heroDress_tid"]
local q=(p-1)*b+e*p+c*2
a:setSize(CCSize(q,f))
a.image_bg:setSize(CCSize(q-10,f-18))
a.image_bg:setPositionX(5)
a.image_bg:setPositionX(1)
a.image_title:setPositionX(q/2)
end
_B(_M,"createCell",6316,"clearData",3818,"dispose",224) end)
_R("game/modules/heroDress/component/HeroStoryDressBookDoubleItem",function(...) module(...,_SU"BaseListViewCell",_PS)
HeroDressData=g.mainData.heroDressData
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroStory_dress_handbook_dressHero")
a:addChild(a.panel)
a.label_title=a.panel:getUIByName("Label_title")
a.panel_image=a.panel:getUIByName("Panel_image")
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_title=a.panel:getUIByName("Image_title")
a.image_zhanli1=a.panel:getUIByName("Image_zhanli")
a.image_zhanli1:setAnchorPoint(ccp(0,0.5))
a.image_zhanli1:setVisible(false)
a.image_zhanli2=a.panel:getUIByName("Image_zhanli2")
a.image_zhanli2:setAnchorPoint(ccp(0,0.5))
a.image_zhanli2:setVisible(false)
a.image_zhanli3=a.panel:getUIByName("Image_zhanli3")
a.image_zhanli3:setAnchorPoint(ccp(0,0.5))
a.image_zhanli3:setVisible(false)
a.image_fc1=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc1:setText(1000)
a.image_fc1:setAnchorPoint(ccp(0,0.5))
a.image_fc1:setPositionX(a.image_zhanli1:getSize().width)
a.image_zhanli1:addChild(a.image_fc1)
a.image_zhanli1:setVisible(false)
a.image_fc2=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc2:setText(1000)
a.image_fc2:setAnchorPoint(ccp(0,0.5))
a.image_fc2:setPositionX(a.image_zhanli2:getSize().width)
a.image_zhanli2:addChild(a.image_fc2)
a.image_zhanli2:setVisible(false)
a.image_fc3=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc3:setText(1000)
a.image_fc3:setAnchorPoint(ccp(0,0.5))
a.image_fc3:setPositionX(a.image_zhanli3:getSize().width)
a.image_zhanli3:addChild(a.image_fc3)
a.image_zhanli3:setVisible(false)
a.bookCells={}
end
function setData(a,b)
a.data=b
local c=b._data
a.logicData=c
local d=#c.heroDress_multiple_id
local e=g.databaseManager.heroStoryDressBookReader
a:addCell()
local f={}
local h={}
local i={}
local j={}
for k=1,d do
f[k]=e:getRowById(c.heroDress_multiple_id[k])
a.label_title:setText(f[1]["name"])
h[k]=f[k]["book_attr"]
i[k]=e:getOutputData(c.heroDress_multiple_id[k])
local l=0
for m=1,4 do
local n=a["label_attr"..k..m]
local o=h[k][m]
if(o)then
local p=string.format("%s+%s",g.databaseManager.affixReader:getAffixNameById(o[1]),g.databaseManager.affixReader:getShowValue(o[1],o[2]))
n:setText(p)
l=m
else
break
end
end
local q=l
for r=1,4-q do
local s=a["label_attr"..k..(r+q)]
local t=i[k][r]
if(t)then
local u=string.format("%s+%d%%",g.bookBonusConst.OUTPUT_NAME[t[1]],t[2]/100)
s:setText(u)
l=r
else
s:setText("")
end
end
j[k]={}
for v=1,4 do
local w=h[k][v]
if(w)then
j[k][w[1]]=w[2]
end
end
local x=AttrCalculateUtil:getAttrMapFc(j[k])
a:addFc(x,k)
end
end
_B(_M,"addFc",3131)
function addCell(a)
local b=20
local c=50
local d=c
local e=172
local f=a.panel:getSize().height
local h=0
local i=#a.logicData["heroDress_multiple_id"]
if i==1 then
h=60
else
h=100
end
for j,k in ipairs(a.logicData["heroDress_multiple_id"])do
local l=g.databaseManager.heroStoryDressBookReader:getRowById(k)
local m=g.databaseManager.heroDressReader:getRowById(l.heroStory_dress_tid[1])
local n=a:createCell(m,j)
table.insert(a.bookCells,n)
n:setPositionX(d)
a.panel_image:addChild(n)
d=d+e+b
local o=HeroDressData._heroDressData[l.heroStory_dress_tid[1]].isHave
if(o)then
n:setOpacity(255)
n:getUIByName("Image_jihuo"):setVisible(true)
else
n:setOpacity(150)
n:getUIByName("Image_jihuo"):setVisible(false)
end
end
local p=#a.logicData["heroDress_multiple_id"]
local q=(p-1)*b+e*p+c*2
a:setSize(CCSize(q,f))
a.image_bg:setSize(CCSize(q-10,f-18))
a.image_bg:setPositionX(5)
a.image_title:setPositionX(q/2)
end
function createCell(a,b,c)
local d=g.baseJsonUI:new("UI_heroStory_dress_handbook_dressHero_cell")
d:getUIByName("Label_name"):setText(b["name"])
d:getUIByName("Image_icon"):loadTexture(string.format("gameImage/icon/%s.png",b["book_icon"]))
for e=1,4 do
a["label_attr"..c..e]=d:getUIByName("Label_attr"..e)
end
return d
end
_B(_M,"clearData",3818,"dispose",224) end)
_R("game/modules/heroDress/component/HeroStoryDressBookItem",function(...) module(...,_SU"BaseListViewCell",_PS)
HeroDressData=g.mainData.heroDressData
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroStory_dress_handbook_item")
a:addChild(a.panel)
a.label_title=a.panel:getUIByName("Label_title")
a.panel_image=a.panel:getUIByName("Panel_image")
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_title=a.panel:getUIByName("Image_title")
a.image_zhanli=a.panel:getUIByName("Image_zhanli")
a.image_zhanli:setAnchorPoint(ccp(0,0.5))
a.image_fc=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc:setText(1000)
a.image_fc:setAnchorPoint(ccp(0,0.5))
a.image_fc:setPositionX(a.image_zhanli:getSize().width)
a.image_zhanli:addChild(a.image_fc)
a.image_zhanli:setVisible(false)
a.bookCells={}
end
function setData(a,b)
a.data=b
local c=b._data
a.logicData=c
print("setData ss",g.util:tableToString(c))
local d=g.databaseManager.heroStoryDressBookReader
local e=d:getRowById(c.id)
a.label_title:setText(e["name"])
local f=e["book_attr"]
local h=d:getOutputData(c.id)
a:addCell()
local i=0
for j=1,4 do
local k=a["label_attr"..j]
local l=f[j]
if(l)then
local m=string.format("%s+%s",g.databaseManager.affixReader:getAffixNameById(l[1]),g.databaseManager.affixReader:getShowValue(l[1],l[2]))
k:setText(m)
i=j
else
break
end
end
local n=i
for o=1,4-n do
local p=a["label_attr"..(o+n)]
local q=h[o]
if(q)then
local r=string.format("%s+%d%%",g.bookBonusConst.OUTPUT_NAME[q[1]],q[2]/100)
p:setText(r)
i=o
else
p:setText("")
end
end
local s={}
for t=1,4 do
local u=f[t]
if(u)then
s[u[1]]=u[2]
end
end
a:addFc(AttrCalculateUtil:getAttrMapFc(s))
end
_B(_M,"addFc",5865)
function addCell(a)
local b=20
local c=50
local d=c
local e=172
local f=a.panel:getSize().height
local h=0
local i=#a.logicData["heroDress_tid"]
if i==1 then
h=60
else
h=100
end
g.util.dump(a.logicData,"self.logicDataself.logicDataself.logicData")
for j,k in ipairs({a.logicData["heroDress_tid"][1]})do
local l=g.databaseManager.heroDressReader:getRowById(k)
local m=a:createCell(l)
m:getUIByName("Label_point"):setVisible(false)
table.insert(a.bookCells,m)
m:setPositionX(d)
a.panel_image:addChild(m)
d=d+e+b
g.util.dump(HeroDressData._heroDressData,"lallallalal")
local n=HeroDressData._heroDressData[k].isHave
if(n)then
m:setOpacity(255)
m:getUIByName("Image_jihuo"):setVisible(true)
else
m:setOpacity(150)
m:getUIByName("Image_jihuo"):setVisible(false)
end
end
local o=#a.logicData["heroDress_tid"]
local p=(o-1)*b+e*o+c*2
a:setSize(CCSize(p,f))
a.image_bg:setSize(CCSize(p-10,f-18))
a.image_bg:setPositionX(5)
a.image_bg:setPositionX(1)
a.image_title:setPositionX(p/2)
end
_B(_M,"createCell",6316,"clearData",3818,"dispose",224) end)
