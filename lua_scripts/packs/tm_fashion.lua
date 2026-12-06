local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/fashion/FashionGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",4570,"initLayout",4331,"_getColor",4515,"_creatLabelName",4894,"_creatLabelDes",5771)
function _initGift(a)
local b=a.level
local c=g.databaseManager_TM.fashionReader:getRowById(a.id)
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
_BT(_M,"getName",399) end)
_R("game/game_TM/modules_TM/fashion/FashionItem",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
FashionProxy=_RT"fashion.FashionProxy"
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
a.image_frame:setTouchEnabled(true)
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
end
function setRecord(a,b)
a.record=b
a.id=b["id"]
local c=a.record["icon"][g.mainData_TM.userdata.sex]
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
e=UIEffectUtil:playArmature("xuanjinzhuangbeiTX_kuang",nil,h,0,a.image_frame)
end
a.image_frame:addChild(a.icon)
local j=a.proxy.dress_info[a.id]
if(j)then
a.icon:setOpacity(255)
else
a.icon:setOpacity(150)
end
a:addNewTip()
a:setBrightActivate()
a:addActivity()
end
function addActivity(a)
a.imageAct=ImageView:create()
a.imageAct:setAnchorPoint(CCPoint(1,1))
a.imageAct:setPosition(ccp(100,100))
a:addChild(a.imageAct)
local b=g.resPathConst.PublicSourceIcon.."public_tm_itemIcon"..".png"
a.imageAct:loadTexture(b)
end
_B(_M,"createEventTable",2655,"createTabSound",1326,"setSelect",935)
_BT(_M,"setEquip",7594)
function setBrightActivate(a)a.image_bright_book:setVisible(false)end
_BT(_M,"onTouch",5317,"addNewTip",5417) end)
_R("game/game_TM/modules_TM/fashion/FashionPanel",function(...) module(...,_SU"BasePanel",_PS)
FashionItem=_RT"fashion.FashionItem"
FashionProxy=_RT"fashion.FashionProxy"
LihuiSprite=_RU"lihui.LihuiSprite"
ResourcesUI=_RT"uiModule.ResourcesFreeCombineUI"
UIEffectUtil=_RU"UIEffectUtil"
DEFAULT_ID=1
hero_isLihui=nil
_B(_M,"ctor",5403)
function addNoter(a)
regNotification(g.noteConst_TM.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst_TM.FASHIONBRIGHTBOOK_REFRESH_RP,a.refreshBrightBookRP,a)
end
function removeNoter(a)
removeNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst_TM.FASHIONBRIGHTBOOK_REFRESH_RP,a)
end
_B(_M,"loadRes",621,"removeRes",630)
function bagUpdate(a)a:updateStrengthAttr()end
function refreshBrightBookRP(a)a.image_red:setVisible(false)end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_fashion_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView=a.panel:getUIByName("ListView_item")
a.button_equip=a.panel:getUIByName("Button_equip")
a.button_equip_attr=a.panel:getUIByName("Button_equip_attr")
a.button_equip_looks=a.panel:getUIByName("Button_equip_looks")
a.button_strength=a.panel:getUIByName("Button_strength")
a.button_huoqu=a.panel:getUIByName("Button_huoqu")
a.image_name=a.panel:getUIByName("Image_name")
a.panel_have=a.panel:getUIByName("Panel_have")
a.image_bgRight=a.panel:getUIByName("Image_bgRight")
a.button_qiehuan=a.panel:getUIByName("Button_qiehuan")
a.button_book=a.panel:getUIByName("Button_book")
a.button_book:setVisible(false)
a.image_red=a.panel:getUIByName("Image_red")
a.button_bright_book=a.panel:getUIByName("Button_bright_book")
a.button_bright_book:setVisible(false)
a.panel:getUIByName("Label_timeTitle"):setVisible(false)
a.panel:getUIByName("Label_timeNum"):setVisible(false)
a.panel:getUIByName("Image_timeBg"):setVisible(false)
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
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER})
a.button_huoqu:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a:onSelectItem(g.mainData_TM.userdata.dress_id)
end
_B(_M,"playHeroSound",3855,"removeHeroSound",2585,"removeEnterHeroSound",2583) _BT(_M,"upToTopLayer",3478)
function update(a)
local b=g.databaseManager_TM.fashionReader:getRowById(a.current_id)
local c=b["lihui_id"][g.mainData_TM.userdata.sex]
a:removeHeroSound()
a:playHeroSound(b["default_sound"][g.mainData_TM.userdata.sex])
a:addHeroView()
local d=a.proxy.dress_info[a.current_id]
for e=1,4 do
local f=b["base_attr"][e]
if(f)then
local h=g.databaseManager.affixReader:getName(f[1])
a["label_attrName"..e]:setText(h)
a["label_attr"..e]:setText(f[2])
else
a["label_attrName"..e]:setText(" ")
a["label_attr"..e]:setText(" ")
end
local i=b["grow_attr"][e]
if(i)then
local j=g.databaseManager.affixReader:getName(i[1])
a["label_stengthName"..e]:setText(j)
a["label_strengthAttr"..e]:setText(i[2]*((d or 1)-1))
else
a["label_stengthName"..e]:setText(" ")
a["label_strengthAttr"..e]:setText(" ")
end
end
if(d)then
a.panel_have:setVisible(true)
a.button_huoqu:setVisible(false)
a.button_equip_looks:setVisible(a.current_id~=g.mainData_TM.userdata.dress_id)
a.button_equip_attr:setVisible(a.current_id~=g.mainData_TM.userdata.attr_dress_id)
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
local b=g.databaseManager_TM.fashionReader:getRowById(a.current_id)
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
_B(_M,"addHeroView",2915)
_BT(_M,"addLihuiSprite",6803)
function addArmature(a)
local b=g.databaseManager_TM.fashionReader:getRowById(a.current_id)
local c=b["model"][g.mainData_TM.userdata.sex]
local d=g.databaseManager.heroModelReader:getRowById(c)
a:loadArmatureRes(c)
local e={type=g.modelConst.MT_NPC,motion_id=c,npcData={},is_scale=b["is_scale"],motion_effect=d["motion_effect"]}
a.armature=g.actionDisplayManager:creatActionSprite(e)
a.armature:setPosition(ccp(0,25))
a.armature:setScale(1.38)
a.panel_location:addNode(a.armature)
end
_B(_M,"removeHeroView",5156)
_BT(_M,"initFashionItem",8036)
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
end
_B(_M,"createEventTable",7598,"createTabSound",5804) _BT(_M,"initButtonQiehuan",4766)
_BT(_M,"onBrightBook",1139,"onPanelTouch",4360,"onButtonReborn",8226)
_B(_M,"addItemNum",2890,"onButtonQiehuan",4423)
function onButtonHuoqu(a)g.moduleManager.open(g.panelNameConst_TM.traderShopPanel)end
function onButtonCard(a)
g.mainData_TM.userdata.dress_new_fashionBook=false
g.linkTargetManager_TM:link(g.linkTargetTypeConst.TARGET_TYPE_FASHION_BOOK)
end
function onButtonEquipAttr(a)
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_67,true)==false)then
return
end
if(a.current_id==g.mainData_TM.userdata.attr_dress_id)then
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
_BT(_M,"onButtonEquipLooks",7246,"onButtonStrength",6908)
_B(_M,"loadArmatureRes",3854,"clearArmatureRes",2556,"clear",5254)
_BT(_M,"getName",400) end)
_R("game/game_TM/modules_TM/fashion/FashionProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
dress_info=nil
_ins=nil
_B(_M,"ins",951,"ctor",223)
_BT(_M,"init",1672,"initConfig",6829)
function sendSetAttrDress(a,b,c)
if(b==g.mainData_TM.userdata.attr_dress_id)then
return
end
if(a.dress_info[b]==nil)then
return
end
g.network:sendMsg("tmDress.setAttrDress",
function(d,e)
a:onSetAttrDress(d,e,b,c)
end,
{b})
end
function onSetAttrDress(a,b,c,d,e)
if(b==true)then
g.mainData_TM.userdata:setAttrDressId(d)
if(e)then
e()
end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_FASHION_CHANGE,1)
end
end
function sendSet(a,b,c)
if(b==g.mainData_TM.userdata.dress_id)then
return
end
if(a.dress_info[b]==nil)then
return
end
g.network:sendMsg("tmDress.set",
function(d,e)
a:onSet(d,e,b,c)
end,
{b})
end
_BT(_M,"onSet",5831)
function sendReinforce(a,b,c,d)
g.network:sendMsg("tmDress.reinforce",
function(e,f)
a:onReinforce(e,f,b,c,d)
end,
{b})
end
_BT(_M,"onReinforce",6612)
function sendReinforceAuto(a,b,c)
g.network:sendMsg("tmDress.reinforceOneKey",
function(d,e)
if d.level==0 then
g.alertSuspend:showAlert(lang("translate_2694"))
return
end
g.mainData_TM.userdata:delCopper(d.copper)
a.dress_info[b]=a.dress_info[b]+d.level
if(b==g.mainData_TM.userdata.attr_dress_id)then
g.mainData_TM.userdata:setAttrDressId(b)
end
if(c)then
c(d.level)
end
sendNotification(g.noteConst_TM.NOTE_FASHION_STRENGTH_OK)
end,
{b})
end
function sendRebornDress(a,b,c)
if(g.spendManager_TM:checkIsEnoughByInfo(a.fashion_reborn_use[1][1],a.fashion_reborn_use[1][2],true)==false)then
return
end
g.network:sendMsg("tmDress.rebornDress",
function(d,e)
a:onRebornDressOk(d,e,c,b)
end,
{b})
end
_BT(_M,"onRebornDressOk",7018) end)
_R("game/game_TM/modules_TM/fashion/FashionStrengthPanel",function(...) module(...,_SU"BasePanel",_PS)FashionProxy=_RT"fashion.FashionProxy"LihuiSprite=require"ui.lihui.LihuiSprite"BaseItemSlot=require"game.game_TM.ui_TM.slot.BaseItemSlot"ResourcesFreeCombineUI=_RT"uiModule.ResourcesFreeCombineUI"ArmSucessEffectUtil=_RT"arm.ArmSucessEffectUtil"UIEffectUtil=require"ui.UIEffectUtil"FormationTipUtil=_RT"heroFormation.FormationTipUtil"
_BT(_M,"ctor",5773,"addNoter",1429,"removeNoter",841)
_B(_M,"bagUpdate",179)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_fashion_strength"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_levelBefore=a.panel:getUIByName"Label_levelBefore"a.label_levelAfter=a.panel:getUIByName"Label_levelAfter"a.image_item1=a.panel:getUIByName"Image_item1"a.image_item2=a.panel:getUIByName"Image_item2"a.label_itemName1=a.panel:getUIByName"Label_itemName1"a.label_itemName2=a.panel:getUIByName"Label_itemName2"a.image_itemBg=a.panel:getUIByName"Image_itemBg"a.label_copper=a.panel:getUIByName"Label_copper"a.label_num1=a.panel:getUIByName"Label_num1"a.label_num2=a.panel:getUIByName"Label_num2"a.image_name=a.panel:getUIByName"Image_name"a.panel_location=a.panel:getUIByName"Panel_location"a.panel:getUIByName"Button_strength":enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.panel:getUIByName"Button_strength_auto":enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.label_max=a.panel:getUIByName"Label_max"a.label_talent=a.panel:getUIByName"Label_talent"a.image_talent=a.panel:getUIByName"Image_talent"for b=1,4 do a[string.format("image_attr%s_bg",b)]=a.panel:getUIByName(string.format("Image_attr%s_bg",b))a["label_attrName"..b]=a.panel:getUIByName("Label_attrName"..b)a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)a["label_attrNew"..b]=a.panel:getUIByName("Label_attrNew"..b)end a.slot1=BaseItemSlot:new()a.slot1:regUi(a.image_item1)a.slot2=BaseItemSlot:new()a.slot2:regUi(a.image_item2)if a.record.name_art then a.image_name:setVisible(true)a.image_name:loadTexture(string.format("gameImage/icon/%s.png",a.record.name_art))else a.image_name:setVisible(false)end a:addEffectName(a.record)a:addHeroView(a.record.lihui_id[a.proxy.sex])a._resourcesUI=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo{{g.priceTypeConst.ITEM,10015},g.priceTypeConst.COPPER}a:addChild(a._resourcesUI)a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)end
_B(_M,"addEffectName",6024,"loadRes",1081,"removeRes",1084,"clear",5035,"createEventTable",5060,"createTabSound",2747,"addHeroView",6162,"removeHeroView",4263)
function update(a)local b=a.proxy.dress_info[a.current_id]local c=b+1 if b>=g.mainData_TM.userdata.reinforceMax_fashion then c=b end a.label_levelBefore:setText(b)a.label_levelAfter:setText(c)for d=1,4 do local e=a.record.grow_attr[d]if e then a[string.format("image_attr%s_bg",d)]:setVisible(true)local f=g.databaseManager.affixReader:getName(e[1])a["label_attrName"..d]:setText(f)a["label_attr"..d]:setText(e[2]*(b-1))a["label_attrNew"..d]:setText(e[2]*(c-1))else a[string.format("image_attr%s_bg",d)]:setVisible(false)end end a:updateGift()if b>=g.mainData_TM.userdata.reinforceMax_fashion then a.image_itemBg:setVisible(false)a.label_max:setVisible(true)return end a.item_use=a.record.strength_item_use[b]a.item_num=a.record.strength_item_num[b]a.copper=a.record.strength_copper_num[b]a.label_copper:setText(a.copper)for h=1,2 do a:updateItem(h,a.item_use[h],a.item_num[h])end end
_BT(_M,"updateItem",7530)
_B(_M,"getUnlockGift",4934) _BT(_M,"updateGift",7974)
_BT(_M,"onButtonStrength",8157,"onButtonStrengthAuto",8170)
_B(_M,"playEffect",1859,"playLvUpEffect",1225)
_BT(_M,"getName",401) end)
_R("game/game_TM/modules_TM/fashion/component/FashionBookPointGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",5263)
function setData(a,b,c)
super.setData(a,b,c)
local d=g.mainData_TM.fashionData:getHavePoint()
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
