local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/fashion/FashionBookAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
FashionProxy=_RM"fashion.FashionProxy"
function ctor(a,b,c)
super.ctor(a)
a.proxy=FashionProxy:ins()
a:initLayout()
a:setOutSideClose(true)
a:init()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_handbook_attr")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_attr")
end
function init(a)
local b=g.mainData.fashionData.attrMap
for c,d in pairs(b)do
local e=a:createItem(c,d)
a.listView:pushBackCustomItem(e)
end
end
_B(_M,"createItem",7815)
function getName(a)return g.panelNameConst.fashionBookAttrPanel end end)
_R("game/modules/fashion/FashionBookComp",function(...) module(...,_SU"BaseUI",_PS)
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
ListViewUnfixedWidthAdapter=_RU"listViewAdapter.listViewUnfixedWidthAdapter.ListViewUnfixedWidthAdapter"
FashionBookItem=_RM"fashion.component.FashionBookItem"
FashionBookEmptyItem=_RM"fashion.component.FashionBookEmptyItem"
FashionData=g.mainData.fashionData
_B(_M,"ctor",2504)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_handbook_comp")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bookLV=a.panel:getUIByName("ListView_fashion")
a.left=a.panel:getUIByName("Image_left")
a.right=a.panel:getUIByName("Image_right")
a.ProgressBar_point=a.panel:getUIByName("ProgressBar_point")
a.Label_point_title=a.panel:getUIByName("Label_point_title")
a.Label_next=a.panel:getUIByName("Label_next")
a.Label_progress=a.panel:getUIByName("Label_progress")
a.Label_hero_gift=a.panel:getUIByName("Label_hero_gift")
end
function init(a)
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
local f={}
for g,h in ipairs(FashionData.fashionBook_records)do
local i=ListViewUnfixedWidthDto:new()
local j=#h.fashion_id
i:setData(h)
i:setCellWidth((j-1)*b+d*j+c*2)
table.insert(f,i)
end
local k=ListViewUnfixedWidthDto:new()
k:setData({})
k:setCellWidth(444)
table.insert(f,k)
a.bookLVA:resetData(f)
a.datalist=f
a:_freshPointView()
end
function unfixedCellCreater(a,b,c)
local d
if c._data.id then
d=1
else
d=2
end
local e=a.bookLVA:getCellByCellTypeFromPool("type_"..d)
if e~=nil then
return e
end
if d==1 then
e=FashionBookItem:new()
else
e=FashionBookEmptyItem:new()
end
e:setCellType("type_"..d)
return e
end
function _freshPointView(a)
local b=g.databaseManager.fashionBookPointReader:getAllIds()
local c
local d=g.mainData.fashionData:getHavePoint()
for e,f in ipairs(b)do
local h=g.databaseManager.fashionBookPointReader:getRowById(f)
if d<h.point_need then
c=f
break
end
end
if not c then
local i=g.databaseManager.fashionBookPointReader:getRowById(#b)
local j=i.point_need
a.Label_progress:setText(string.format("%s/%s",d,j))
a.Label_hero_gift:setText(g.databaseManager.herogiftReader:getRowById(i.hero_gift_id).des)
a.Label_hero_gift:setColor(ccc3(0x52,0xf9,0x1e))
a.ProgressBar_point:setPercent(100)
a.Label_next:setText("")
a.Label_point_title:setText(lang("translate_2617"))
else
local k=g.databaseManager.fashionBookPointReader:getRowById(c)
local l=k.point_need
a.Label_progress:setText(string.format("%s/%s",d,l))
a.ProgressBar_point:setPercent(100*d/l)
a.Label_next:setText(string.format(lang("translate_2464"),l))
a.Label_hero_gift:setText(g.databaseManager.herogiftReader:getRowById(k.hero_gift_id).des)
end
end
function _btnHelpHandler(a)g.moduleManager.open(g.panelNameConst.fashionBookPointGiftPanel)end
function createEventTable(a)
local b={}
b["Button_attr"]=function()a:onButtonAttr()end
b.Image_3=function()a:_btnHelpHandler()end
return b
end
_B(_M,"createTabSound",1314,"onButtonAttr",1138,"createInstance",239,"dispose",2071) end)
_R("game/modules/fashion/FashionBookPanel",function(...) module(...,_SU"BasePanel",_PS)
FashionBookItem=_RM"fashion.component.FashionBookItem"
FashionBookEmptyItem=_RM"fashion.component.FashionBookEmptyItem"
_B(_M,"ctor",2504)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_handbook")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView=a.panel:getUIByName("ListView_fashion")
end
function init(a)
local b=g.mainData.fashionData.fashionBook_records
for c,d in ipairs(b)do
local e=FashionBookItem:new()
e:setData(d)
a.listView:pushBackCustomItem(e)
end
a.listView:pushBackCustomItem(FashionBookEmptyItem:new())
end
_B(_M,"createEventTable",4197,"createTabSound",2275,"onButtonAttr",1138)
function getName(a)return g.panelNameConst.fashionBookPanel end end)
_R("game/modules/fashion/FashionBookPointGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
FashionBookPointGiftCell=_RM"fashion.component.FashionBookPointGiftCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function dispose(a)a.listViewAdapter:dispose()super.dispose(a)end
_B(_M,"ctor",3269)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_handbook_point_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_gift_list")
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView,nil,120,0,1,460,0)
a.listViewAdapter:regCellCreater(a.cellCreater,a)
end
function cellCreater(a)
local b=a.listViewAdapter:getCellByCellTypeFromPool("FashionBookPointGiftCell")
if b~=nil then
return b
end
b=FashionBookPointGiftCell:new()
b:setCellType("FashionBookPointGiftCell")
return b
end
_B(_M,"init",145)
function createGiftItems(a)
a.data={}
local b=g.databaseManager.fashionBookPointReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.fashionBookPointReader:getRowById(d)
table.insert(a.data,e)
end
a.listViewAdapter:resetData(a.data)
end
function getName(a)return g.panelNameConst.fashionBookPointGiftPanel end end)
_R("game/modules/fashion/FashionGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",4570,"initLayout",4331,"_getColor",4515,"_creatLabelName",4894,"_creatLabelDes",5771)
function _initGift(a)
local b=a.level
local c=g.databaseManager.fashionReader:getRowById(a.id)
local d=#c["strength_gift"]
local e=150
for f=1,d do
local h=0
local i=Layout:create()
i:setSize(CCSizeMake(100,50))
local j=c["strength_gift"][f]
local k,l=j[1],j[2]
local m,n=a:_getColor(k<=b)
local o=g.databaseManager.herogiftReader:getRowById(l)
local p=a:_creatLabelName(n,o["name"])
i:addChild(p)
local q=o.des or""
local r=""
if(k>b)then
r=string.format("<><tp=1,c=ffc85c,fs=22,>"..lang("hero_fashion_8").."@|",k)..r
end
local s=nil
s=CCLabelTTF:create("","",22)
s:setAnchorPoint(CCPoint(0,0))
s:setColor(n)
s:setHorizontalAlignment(kCCTextAlignmentLeft)
s:setDimensions(CCSizeMake(380,0))
i:addNode(s)
s:setString(q)
s:setPosition(ccp(e,h+5))
h=h+s:getContentSize().height+5
local t=a:_creatLabelDes(r)
i:addChild(t)
if(k>b)then
h=h+t:getTextHeight()
end
p:setPosition(ccp(35,h))
t:setPosition(ccp(e,h))
i:setSize(CCSize(550,h))
a.listView:pushBackCustomItem(i)
end
end
_B(_M,"getName",399) end)
_R("game/modules/fashion/FashionInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
FashionInfoAttrItem=_RM"fashion.component.FashionInfoAttrItem"
FashionInfoGiftItem=_RM"fashion.component.FashionInfoGiftItem"
LihuiSprite=_RU"lihui.LihuiSprite"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b,c)
a.id=c or 2
super.ctor(a)
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_information")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView=a.panel:getUIByName("ListView_4")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.image_name=a.panel:getUIByName("Image_name")
local b=g.databaseManager.fashionReader:getRowById(a.id)
local c=FashionInfoAttrItem:new()
c:setRecord(b)
a.listView:pushBackCustomItem(c)
local d=FashionInfoGiftItem:new()
d:setRecord(b)
a.listView:pushBackCustomItem(d)
a:addLihuiSprite()
end
function addLihuiSprite(a)
local b=g.databaseManager.fashionReader:getRowById(a.id)
local c=b["lihui_id"][g.mainData.userdata.sex]
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(c)
a.panel_hero:addChild(a.armature)
a.armature:setPosition(ccp(165+12,12-60))
a.armature:setScale(0.85)
if(b["name_art"])then
a.image_name:setVisible(true)
a.image_name:loadTexture(string.format("gameImage/icon/%s.png",b["name_art"]))
else
a.image_name:setVisible(false)
end
a:addEffectName(b)
end
function addEffectName(a,b)
local c=b["name_art_effect"]
if(c)then
g.assetManager:loadRes("common/"..c)
a.armature_name=UIEffectUtil:playArmature(c,nil,ccp(339,521),0,a.panel:getUIByName("Panel_2"))
a.armature_name:setScale(b.title_scale)
end
end
_B(_M,"createEventTable",2599,"createTabSound",1315)
function getName(a)return g.panelNameConst.fashionInfoPanel end end)
_R("game/modules/fashion/FashionItem",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
FashionProxy=_RM"fashion.FashionProxy"
callback=nil
id=nil
_B(_M,"ctor",4214)
function initLayout(a)
local b=g.baseJsonUI:new("UI_fashion_item")
a:addChild(b)
a.image_bg=b:getUIByName("Image_bg")
a.image_shape=b:getUIByName("Image_shape")
a.image_attr=b:getUIByName("Image_attr")
a.image_frame=b:getUIByName("Image_frame")
a.image_bright_book=b:getUIByName("Image_bright_book")
a.image_time_left=b:getUIByName("Image_time_left")
a.image_frame:setTouchEnabled(true)
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
end
function setRecord(a,b)
a.record=b
a.id=b["id"]
local c=a.record["icon"][g.mainData.userdata.sex]
a.icon=ImageView:create()
a.icon:loadTexture(string.format("gameImage/icon/%s.png",c))
a.icon:setAnchorPoint(CCPoint(0,0))
a.icon:ignoreContentAdaptWithSize(false)
a.icon:setSize(CCSize(100,100))
local d=100
local e=nil
local f=d/100
local h=ccp(d/2,d/2)
local i=g.resPathConst.Frame..string.format("frame_%s.png",b["quality"])
a.image_frame:loadTexture(i)
if b["quality"]==9 then
e=UIEffectUtil:playArmature("frame_9",nil,h,0,a.image_frame)
elseif b["quality"]==10 then
e=UIEffectUtil:playArmature("frame_10",nil,h,0,a.image_frame)
elseif b["quality"]==11 then
e=UIEffectUtil:playArmature("frame_11",nil,h,0,a.image_frame)
elseif b["quality"]==12 then
e=UIEffectUtil:playArmature("frame_12",nil,h,0,a.image_frame)
elseif b["quality"]==13 then
e=UIEffectUtil:playArmature("xuanjinzhuangbeiTX_kuang",nil,h,0,a.image_frame,nil,nil,nil,0.83)
end
a.image_frame:addChild(a.icon)
a:addNewTip()
a:setBrightActivate()
a:setHave()
a.image_time_left:setVisible(a.record.is_infinite==0)
end
function setHave(a)
local b=a.proxy.dress_info[a.id]
if(b)then
a.icon:setOpacity(255)
else
a.icon:setOpacity(150)
end
end
_B(_M,"createEventTable",2655,"createTabSound",1326,"setSelect",935,"setEquip",7594)
function setBrightActivate(a)
a.brightActivate=g.mainData.fashionBrightBookData:getSlotIsActivateById(a.id)
a.image_bright_book:setVisible(a.brightActivate)
end
_B(_M,"onTouch",5317,"addNewTip",5417) end)
_R("game/modules/fashion/FashionPanel",function(...) module(...,_SU"BasePanel",_PS)
FashionItem=_RM"fashion.FashionItem"
FashionProxy=_RM"fashion.FashionProxy"
LihuiSprite=_RU"lihui.LihuiSprite"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
UIEffectUtil=_RU"UIEffectUtil"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
DEFAULT_ID=1
hero_isLihui=nil
_B(_M,"ctor",5403)
function addNoter(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst.FASHIONBRIGHTBOOK_REFRESH_RP,a.refreshBrightBookRP,a)
regNotification(g.noteConst.NOTE_FASHION_CHANGE,a.refreshIten,a)
end
function removeNoter(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.FASHIONBRIGHTBOOK_REFRESH_RP,a)
removeNotification(g.noteConst.NOTE_FASHION_CHANGE,a)
end
_B(_M,"loadRes",621,"removeRes",630)
function bagUpdate(a)a:updateStrengthAttr()end
function refreshBrightBookRP(a)
a.image_red:setVisible(g.mainData.fashionBrightBookData:getFashionBrightBookRP())
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView=a.panel:getUIByName("ListView_item")
a.button_equip=a.panel:getUIByName("Button_equip")
a.button_equip_attr=a.panel:getUIByName("Button_equip_attr")
a.button_equip_looks=a.panel:getUIByName("Button_equip_looks")
a.button_huoqu=a.panel:getUIByName("Button_huoqu")
a.image_name=a.panel:getUIByName("Image_name")
a.panel_have=a.panel:getUIByName("Panel_have")
a.image_bgRight=a.panel:getUIByName("Image_bgRight")
a.button_qiehuan=a.panel:getUIByName("Button_qiehuan")
a.button_book=a.panel:getUIByName("Button_book")
a.image_red=a.panel:getUIByName("Image_red")
a.button_bright_book=a.panel:getUIByName("Button_bright_book")
a.button_strength=a.panel:getUIByName("Button_strength")
a.button_reborn=a.panel:getUIByName("Button_reborn")
a.image_timeBg=a.panel:getUIByName("Image_timeBg")
a.label_timeNum=a.panel:getUIByName("Label_timeNum")
a.button_bright_book:setVisible(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_186))
a:refreshBrightBookRP()
a:initButtonQiehuan()
a:initFashionItem()
a.panel_location=a.panel:getUIByName("Panel_location")
for b=1,4 do
a["label_attrName"..b]=a.panel:getUIByName("Label_attrName"..b)
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_stengthName"..b]=a.panel:getUIByName("Label_stengthName"..b)
a["label_strengthAttr"..b]=a.panel:getUIByName("Label_strengthAttr"..b)
end
a._resourcesUI=ResourcesUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
a.button_huoqu:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a:onSelectItem(g.mainData.userdata.dress_id)
end
_B(_M,"playHeroSound",3855,"removeHeroSound",2585,"removeEnterHeroSound",2583,"upToTopLayer",3478)
function update(a)
local b=g.databaseManager.fashionReader:getRowById(a.current_id)
local c=g.mainData.userdata.dress_info[a.current_id]
a.button_strength:setVisible(b.is_infinite==1)
a.button_reborn:setVisible(b.is_infinite==1)
a.image_timeBg:setVisible(b.is_infinite==0 and c~=nil)
local d=b["lihui_id"][g.mainData.userdata.sex]
a:removeHeroSound()
a:playHeroSound(b["default_sound"][g.mainData.userdata.sex])
a:addHeroView()
local e=a.proxy.dress_info[a.current_id]
for f=1,4 do
local h=b["base_attr"][f]
if(h)then
local i=g.databaseManager.affixReader:getName(h[1])
a["label_attrName"..f]:setText(i)
a["label_attr"..f]:setText(h[2])
else
a["label_attrName"..f]:setText(" ")
a["label_attr"..f]:setText(" ")
end
local j=b["grow_attr"][f]
if(j)then
local k=g.databaseManager.affixReader:getName(j[1])
a["label_stengthName"..f]:setText(k)
a["label_strengthAttr"..f]:setText(j[2]*((e or 1)-1))
else
a["label_stengthName"..f]:setText(" ")
a["label_strengthAttr"..f]:setText(" ")
end
end
if(e)then
a.panel_have:setVisible(true)
a.button_huoqu:setVisible(false)
a.button_equip_looks:setVisible(a.current_id~=g.mainData.userdata.dress_id)
a.button_equip_attr:setVisible(a.current_id~=g.mainData.userdata.attr_dress_id)
else
a.panel_have:setVisible(false)
a.button_huoqu:setVisible(true)
end
if(b["name_art"])then
a.image_name:setVisible(true)
a.image_name:loadTexture(string.format("gameImage/icon/%s.png",b["name_art"]))
else
a.image_name:setVisible(false)
end
a:addEffectName(b)
end
_B(_M,"addEffectName",6649)
function updateStrengthAttr(a)
local b=g.databaseManager.fashionReader:getRowById(a.current_id)
local c=a.proxy.dress_info[a.current_id]
for d=1,4 do
local e=b["grow_attr"][d]
if(e)then
local f=g.databaseManager.affixReader:getName(e[1])
a["label_stengthName"..d]:setText(f)
a["label_strengthAttr"..d]:setText(e[2]*((c or 1)-1))
else
a["label_stengthName"..d]:setText(" ")
a["label_strengthAttr"..d]:setText(" ")
end
end
end
_B(_M,"addHeroView",2915,"addLihuiSprite",6803)
function addArmature(a)
local b=g.databaseManager.fashionReader:getRowById(a.current_id)
local c=b["model"][g.mainData.userdata.sex]
local d=g.databaseManager.heroModelReader:getRowById(c)
a:loadArmatureRes(c)
local e={type=g.modelConst.MT_NPC,motion_id=c,npcData={},is_scale=b["is_scale"],motion_effect=d["motion_effect"]}
a.armature=g.actionDisplayManager:creatActionSprite(e)
a.armature:setPosition(ccp(0,25))
a.armature:setScale(1.38)
a.panel_location:addNode(a.armature)
end
_B(_M,"removeHeroView",5156,"initFashionItem",8036)
function onSelectItem(a,b)
for c,d in ipairs(a.item_list)do
d:setSelect(d.id==b)
end
if(b==a.current_id)then
return
end
a.current_id=b
if(a.current_id==DEFAULT_ID)then
a.image_bgRight:setVisible(false)
else
a.image_bgRight:setVisible(true)
end
a:update()
a:initTimer()
end
_B(_M,"createEventTable",7598,"createTabSound",5804,"initButtonQiehuan",4766,"onBrightBook",1139,"onPanelTouch",4360,"onButtonReborn",8226,"addItemNum",2890,"onButtonQiehuan",4423)
function onButtonHuoqu(a)
local b=g.databaseManager.fashionReader:getRowById(a.current_id)
if b.is_infinite==0 then
if not g.mainData.timeMachineData:isFunctionOpen()then
return g.alertSuspend:showAlert(lang("translate_4318"))
end
local c=require("game.game_TM.TM.EnTimeMachineProxy")
c:ins():openTMMainScene()
else
g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_22)
end
end
function onButtonCard(a)
g.mainData.userdata.dress_new_fashionBook=false
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_FASHION_BOOK)
end
function onButtonEquipAttr(a)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_67,true)==false)then
return
end
if(g.mainData.fashionBrightBookData:getSlotIsActivateById(a.current_id))then
g.alertSuspend:showAlert(lang("translate_3153"))
return
end
if(a.current_id==g.mainData.userdata.attr_dress_id)then
g.alertSuspend:showAlert(lang("hero_fashion_3"))
return
end
local b=function()
for b,c in ipairs(a.item_list)do
c:setEquip()
end
a.button_equip_attr:setVisible(false)
g.alertSuspend:showAlert(lang("hero_fashion_4"))
AudioEngine.playEffectByID(428)
end
a.proxy:sendSetAttrDress(a.current_id,b)
end
_B(_M,"onButtonEquipLooks",7246,"onButtonStrength",6908,"loadArmatureRes",3854,"clearArmatureRes",2556)
function refreshIten(a)
for b,c in ipairs(a.item_list)do
c:setHave()
c:setEquip()
end
end
function initTimer(a)
a:removeTime()
local b=g.mainData.userdata.dress_expire[a.current_id]
local c=g.mainData.userdata.dress_info[a.current_id]
if not b or not c then
return
end
local d=b-g.timeManager:getServerTime()
if a._timeLblAdapter then a._timeLblAdapter:setLessTime(d)return end
a.label_timeNum:setText(g.timeUtil:getTimeString(d))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.label_timeNum,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(d)
end
_B(_M,"_lessTimerChangeFunc",1049)
function _lessTimerComplete(a)a.image_timeBg:setVisible(false)a:removeTime()end
_B(_M,"removeTime",2120)
function clear(a)
a.current_id=nil
a:removeHeroSound()
a:removeHeroView()
a:removeNoter()
a:removeRes()
a:clearArmatureRes()
a:removeTime()
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
end
_B(_M,"getName",400) end)
_R("game/modules/fashion/FashionProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
dress_info=nil
_ins=nil
_B(_M,"ins",951,"ctor",223,"init",1672,"initConfig",6829)
function sendSetAttrDress(a,b,c)
if(b==g.mainData.userdata.attr_dress_id)then
return
end
if(a.dress_info[b]==nil)then
return
end
g.network:sendMsg("dress.setAttrDress",
function(d,e)
a:onSetAttrDress(d,e,b,c)
end,
{b})
end
function onSetAttrDress(a,b,c,d,e)
if(b==true)then
g.mainData.userdata:setAttrDressId(d)
g.mainData.heroFormationData.rpNode_arm:clearState()
if(e)then
e()
end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_FASHION_CHANGE,1)
end
end
function sendSet(a,b,c)
if(b==g.mainData.userdata.dress_id)then
return
end
if(a.dress_info[b]==nil)then
return
end
g.network:sendMsg("dress.set",
function(d,e)
a:onSet(d,e,b,c)
end,
{b})
end
_B(_M,"onSet",5831)
function sendReinforce(a,b,c,d)
g.network:sendMsg("dress.reinforce",
function(e,f)
a:onReinforce(e,f,b,c,d)
end,
{b})
end
_B(_M,"onReinforce",6612)
function sendReinforceAuto(a,b,c)
g.network:sendMsg("dress.reinforceOneKey",
function(d,e)
if d.level==0 then
g.alertSuspend:showAlert(lang("translate_2694"))
return
end
g.mainData.userdata:delCopper(d.copper)
a.dress_info[b]=a.dress_info[b]+d.level
if(b==g.mainData.userdata.attr_dress_id)then
g.mainData.userdata:setAttrDressId(b)
end
if(c)then
c(d.level)
end
sendNotification(g.noteConst.NOTE_FASHION_STRENGTH_OK)
end,
{b})
end
function sendRebornDress(a,b,c)
if(g.spendManager:checkIsEnoughByInfo(a.fashion_reborn_use[1][1],a.fashion_reborn_use[1][2],true)==false)then
return
end
g.network:sendMsg("dress.rebornDress",
function(d,e)
a:onRebornDressOk(d,e,c,b)
end,
{b})
end
_B(_M,"onRebornDressOk",7018) end)
_R("game/modules/fashion/FashionStrengthPanel",function(...) module(...,_SU"BasePanel",_PS)FashionProxy=_RM"fashion.FashionProxy"LihuiSprite=require"ui.lihui.LihuiSprite"BaseItemSlot=require"ui.slot.BaseItemSlot"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"UIEffectUtil=require"ui.UIEffectUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_B(_M,"ctor",5773,"addNoter",1429,"removeNoter",841,"bagUpdate",179)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_fashion_strength"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_levelBefore=a.panel:getUIByName"Label_levelBefore"a.label_levelAfter=a.panel:getUIByName"Label_levelAfter"a.image_item1=a.panel:getUIByName"Image_item1"a.image_item2=a.panel:getUIByName"Image_item2"a.label_itemName1=a.panel:getUIByName"Label_itemName1"a.label_itemName2=a.panel:getUIByName"Label_itemName2"a.image_itemBg=a.panel:getUIByName"Image_itemBg"a.label_copper=a.panel:getUIByName"Label_copper"a.label_num1=a.panel:getUIByName"Label_num1"a.label_num2=a.panel:getUIByName"Label_num2"a.image_name=a.panel:getUIByName"Image_name"a.panel_location=a.panel:getUIByName"Panel_location"a.panel:getUIByName"Button_strength":enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.panel:getUIByName"Button_strength_auto":enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.label_max=a.panel:getUIByName"Label_max"a.label_talent=a.panel:getUIByName"Label_talent"a.image_talent=a.panel:getUIByName"Image_talent"for b=1,4 do a[string.format("image_attr%s_bg",b)]=a.panel:getUIByName(string.format("Image_attr%s_bg",b))a["label_attrName"..b]=a.panel:getUIByName("Label_attrName"..b)a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)a["label_attrNew"..b]=a.panel:getUIByName("Label_attrNew"..b)end a.slot1=BaseItemSlot:new()a.slot1:regUi(a.image_item1)a.slot2=BaseItemSlot:new()a.slot2:regUi(a.image_item2)if a.record.name_art then a.image_name:setVisible(true)a.image_name:loadTexture(string.format("gameImage/icon/%s.png",a.record.name_art))else a.image_name:setVisible(false)end a:addEffectName(a.record)a:addHeroView(a.record.lihui_id[a.proxy.sex])a._resourcesUI=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo{{g.priceTypeConst.ITEM,10015},g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}a:addChild(a._resourcesUI)a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)end
_B(_M,"addEffectName",6024,"loadRes",1081,"removeRes",1084,"clear",5035,"createEventTable",5060,"createTabSound",2747,"addHeroView",6162,"removeHeroView",4263)
function update(a)local b=a.proxy.dress_info[a.current_id]local c=b+1 if b>=g.mainData.userdata.reinforceMax_fashion then c=b end a.label_levelBefore:setText(b)a.label_levelAfter:setText(c)for d=1,4 do local e=a.record.grow_attr[d]if e then a[string.format("image_attr%s_bg",d)]:setVisible(true)local f=g.databaseManager.affixReader:getName(e[1])a["label_attrName"..d]:setText(f)a["label_attr"..d]:setText(e[2]*(b-1))a["label_attrNew"..d]:setText(e[2]*(c-1))else a[string.format("image_attr%s_bg",d)]:setVisible(false)end end a:updateGift()if b>=g.mainData.userdata.reinforceMax_fashion then a.image_itemBg:setVisible(false)a.label_max:setVisible(true)return end a.item_use=a.record.strength_item_use[b]a.item_num=a.record.strength_item_num[b]a.copper=a.record.strength_copper_num[b]a.label_copper:setText(a.copper)for h=1,2 do a:updateItem(h,a.item_use[h],a.item_num[h])end end
_B(_M,"updateItem",7530,"updateGift",7974,"getUnlockGift",4934,"onButtonStrength",8157,"onButtonStrengthAuto",8170,"playEffect",1859,"playLvUpEffect",1225,"getName",401) end)
_R("game/modules/fashion/FashionUnlockGiftOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
function parseArgs(a,b)
a.heroInfo=g.mainData.herosData:getMajorHeroInfo()
a.id=b["id"]or 2
a.gift_id=b["gift_id"]or 641201
a.level=g.mainData.userdata.dress_info[a.id]-1
a.last_level=b.last_level or nil
a.record=g.databaseManager.fashionReader:getRowById(a.id)
a.lh_id=a.record["lihui_id"][g.mainData.userdata.sex]
a.haveGift=true
end
function _getName(a,b)
if(b==0)then
return a.record["name"]
else
return string.format("%s%s",a.record["name"],"+"..b)
end
end
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_qianghua"))
local b,c,d=g.qualityColourConst.getColourByQualityId(a.record["quality"])
a.labelName1:setColor(ccc3(b,c,d))
a.labelName2:setColor(ccc3(b,c,d))
a.labelName1:setText(a:_getName(a.last_level and a.last_level or a.level))
a.labelName2:setText(a:_getName(a.level+1))
local e=g.databaseManager.herogiftReader:getRowById(a.gift_id)
a.label_unlock:setText(e["name"])
a.label_des:setText(" ")
a.des=e["des"]or"des"
for f=1,4 do
local h=a[string.format("label_attrName%s",f)]
local i=a[string.format("label_attrBefore%s",f)]
local j=a[string.format("label_attrAfter%s",f)]
local k=a[string.format("label_num%s",f)]
local l=a.record["grow_attr"][f]
if(l)then
local m=g.databaseManager.affixReader:getName(l[1])
h:setText(m)
i:setText(l[2]*(a.last_level and a.last_level or(a.level-1)))
j:setText(l[2]*a.level)
k:setText(l[2])
end
end
end
function addLihuiSprite(a)
local b=LihuiSprite:new()
b:setId(a.lh_id)
a.panel_hero:addChild(b)
b:setPosition(ccp(160,50))
b:setAnchorPoint(ccp(0.5,0.5))
b:setScale(0.75)
local c=function()
b:setVisible(false)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
b:runAction(CCSequence:create(d))
local e=LihuiSprite:new()
e:setId(a.lh_id)
a.panel_hero:addChild(e)
e:setPosition(ccp(160,50))
e:setAnchorPoint(ccp(0.5,0.5))
e:setScale(0.8)
a.armature=e
e:setVisible(false)
local f=CCArray:create()
f:addObject(CCDelayTime:create(62/60))
f:addObject(CCCallFunc:create(function()e:setVisible(true)end))
f:addObject(CCDelayTime:create(8/60))
f:addObject(CCScaleTo:create(3/60,1.5))
f:addObject(CCScaleTo:create(45/60,2.5))
f:addObject(CCMoveTo:create(4/60,ccp(160,150)))
f:addObject(CCScaleTo:create(4/60,0.75))
e:runAction(CCSequence:create(f))
end
function getName(a)return g.panelNameConst.fashionUnlockGiftOkPanel end end)
_R("game/modules/fashion/component/FashionBookEmptyItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_handbook_empty")
a:addChild(a.panel)
a:setSize(CCSize(444,470))
a.panel:getUIByName("Image_icon1"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")
a.panel:getUIByName("Image_icon2"):loadTexture("gameImage/icon/fashion/fashion_book_0.png")
end end)
_R("game/modules/fashion/component/FashionBookItem",function(...) module(...,_SU"BaseListViewCell",_PS)
FashionProxy=_RM"fashion.FashionProxy"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_handbook_item")
a:addChild(a.panel)
a.label_title=a.panel:getUIByName("Label_title")
a.panel_image=a.panel:getUIByName("Panel_image")
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_title=a.panel:getUIByName("Image_title")
a.Image_3=a.panel:getUIByName("Image_3")
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
end
a.image_zhanli=a.panel:getUIByName("Image_zhanli")
a.image_zhanli:setAnchorPoint(ccp(0,0.5))
a.image_fc=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.image_fc:setText(1000)
a.image_fc:setAnchorPoint(ccp(0,0.5))
a.image_fc:setPositionX(a.image_zhanli:getSize().width)
a.image_zhanli:addChild(a.image_fc)
a.image_zhanli:setVisible(false)
a.Label_point=a.panel:getUIByName("Label_point")
a.bookCells={}
end
function setData(a,b,c)
if not b then return end
a.data=b
local d=b._data or b
if type(d)~="table"or not d.suit_attr then return end
a.logicData=d
a.Label_point:setText(string.format(lang("translate_2618"),d.point))
a.label_title:setText(d["name"])
local e=d["suit_attr"]
for f=1,4 do
local h=a["label_attr"..f]
local i=e[f]
if(i)then
local j=string.format("%s+%s",g.databaseManager.affixReader:getAffixNameById(i[1]),g.databaseManager.affixReader:getShowValue(i[1],i[2]))
h:setText(j)
else
h:setText("")
end
end
a:addCell()
local k={}
for l=1,4 do
local m=e[l]
if(m)then
k[m[1]]=m[2]
end
end
a:addFc(AttrCalculateUtil:getAttrMapFc(k))
end
function addFc(a,b)
a.image_fc:setText(b)
local c=a.image_fc:getSize().width+a.image_zhanli:getSize().width
a.image_zhanli:setPositionX(a:getSize().width/2-c/2)
end
function addCell(a)
local b=20
local c=50
local d=c
local e=172
local f=400
local h=0
local i=#a.logicData["fashion_id"]
if i==1 then
h=60
else
h=100
end
local j=true
for k,l in ipairs(a.logicData["fashion_id"])do
local m=g.databaseManager.fashionReader:getRowById(l)
local n=a:createCell(m)
table.insert(a.bookCells,n)
n:setPositionX(d)
a.panel_image:addChild(n)
d=d+e+b
local o=g.mainData.userdata.dress_info[l]
if(o)then
n:setOpacity(255)
n:getUIByName("Image_jihuo"):setVisible(true)
else
n:setOpacity(150)
n:getUIByName("Image_jihuo"):setVisible(false)
j=false
end
end
local p=#a.logicData["fashion_id"]
local q=(p-1)*b+e*p+c*2
Logger.showTrace("==================width = %s",q)
a:setSize(CCSize(q,f))
a.image_bg:setSize(CCSize(q-10,f-15))
a.Image_3:setSize(CCSize(q-24,126))
a.image_title:setPositionX(q/2)
a.label_attr1:setPositionX(q/2)
a.label_attr2:setPositionX(q/2)
a.label_attr3:setPositionX(q/2)
a.label_attr4:setPositionX(q/2)
a.image_zhanli:setVisible(j)
end
function createCell(a,b)
local c=g.baseJsonUI:new("UI_fashion_handbook_imageCell")
c:getUIByName("Label_name"):setVisible(false)
c:getUIByName("Image_name"):setVisible(false)
local d=b["book_icon"][g.mainData.userdata.sex]
c:getUIByName("Image_icon"):loadTexture(string.format("gameImage/icon/%s.png",d))
return c
end
_B(_M,"clearData",3818,"dispose",224) end)
_R("game/modules/fashion/component/FashionBookPointGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",5263)
function setData(a,b,c)
super.setData(a,b,c)
local d=g.mainData.fashionData:getHavePoint()
local e=d>=b.point_need
a.labelName:setText(string.format(lang("translate_2619"),b.point_need))
local f=g.databaseManager.herogiftReader:getRowById(b.hero_gift_id)
a.labelState:setText(f.des)
if e then
a.labelName:setColor(ccc3(0x52,0xf9,0x1e))
a.labelState:setColor(ccc3(0x52,0xf9,0x1e))
else
a.labelName:setColor(ccc3(0xff,0xc8,0x5c))
a.labelState:setColor(ccc3(0xff,0xc8,0x5c))
end
end end)
_R("game/modules/fashion/component/FashionInfoAttrItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setRecord(a,b)
for c=1,4 do
local d=a.panel:getUIByName(string.format("Label_attr%s",c))
local e=a.panel:getUIByName(string.format("Label_name%s",c))
local f=b["base_attr"][c]
if(f)then
local h=g.databaseManager.affixReader:getName(f[1])
e:setText(h)
d:setText(f[2])
else
e:setText(" ")
d:setText(" ")
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/fashion/component/FashionInfoGiftItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_skill")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titleLbl=a.panel:getUIByName("Label_title")
a._titleLbl:setText(lang("hero_attr_title_gift"))
a._container=a.panel:getUIByName("Panel_container")
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_qianghuatianfu.png")
end
_B(_M,"_getColor",4515)
function _getGiftNum(a,b)return#b["strength_gift"]end
_B(_M,"_creatLabelName",4894,"_creatLabelDes",6129)
function setRecord(a,b)a:_initGift(b,0)end
function _initGift(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=#b.strength_gift
local e=0
local f=150
local h=a:_getGiftNum(b)
if(h==0)then
local i=Label:create()
i:setColor(ccc3(0xec,0xd7,0xb7))
i:setFontSize(22)
i:setAnchorPoint(ccp(0.5,1))
a._container:addChild(i)
i:setText(lang("heroFormation_4"))
e=e+35
i:setPosition(ccp(225,e))
e=e+20
a.titlePanel:setPositionY(e)
local j=10
local k,l=a.panel:getSize().width,e+a.titlePanel:getSize().height
a:setSize(CCSize(k,l+j))
return
end
for m=d,1,-1 do
local n=b.strength_gift[m]
local o,p=n[1],n[2]
local q,r=a:_getColor(o<=c)
local s=g.databaseManager.herogiftReader:getRowById(p)
local t=a:_creatLabelName(r,s["name"])
a._container:addChild(t)
local u=s.des or lang("heroFormation_2")
local v=string.format("<tp=1,c=%s,fs=22,>%s@|",q,u)
if(o>c)then
v=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("hero_fashion_8").."@|",o)..v
end
v="<>"..v
local w=g.stringUtil.getShowStrLen(u)
local x=255
if w>x then
local y=string.sub(u,1,g.stringUtil.getLenByShowLen3(u,x))
local z=string.sub(u,g.stringUtil.getLenByShowLen3(u,x)+1)
v=string.format("<><tp=1,c=ffc85c,fs=22,>"..lang("hero_fashion_8").."@|<tp=1,c=%s,fs=22,>%s@|<tp=1,c=%s,fs=22,>%s@|",o or m,q,y,q,z)
end
local A=a:_creatLabelDes(v)
a._container:addChild(A)
e=e+A:getTextHeight()+7
t:setPosition(ccp(35,e))
A:setPosition(ccp(f,e))
end
e=e+3
a.titlePanel:setPositionY(e)
local B=10
a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+B))
end
_B(_M,"update",2,"createInstance",239) end)
