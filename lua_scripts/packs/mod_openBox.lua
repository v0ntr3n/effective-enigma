local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm _R("game/modules/openBox/OpenBoxGoldBuyTipsPanel",function(...)module(...,_SU"BasePanel",_PS)
OpenBoxProxy=_RM"openBox.OpenBoxProxy"function ctor(a,b,c) super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=OpenBoxProxy:ins()a.specialID=c["specialID"]a.buyItemId=c[
"buyItemId"]a.buyNum=c["buyNum"]a.fn=c["fn"]super.ctor(a,b,c)a:initlayout()a:setData()a:setOutSideClose(true)end function
initlayout(a)a.panel=g.baseJsonUI:new("UI_openBoxHint")a.Label_title=a.panel:getUIByName("Label_title")a.Label_tips2=a.panel:
getUIByName("Label_tips2")a.Label_price=a.panel:getUIByName("Label_price")a.Label_keyNum=a.panel:getUIByName("Label_keyNum")a
.Button_cancel=a.panel:getUIByName("Button_cancel")a.Button_buy=a.panel:getUIByName("Button_buy")a:addWidget(a.panel)a.panel:
addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStroke(a.Label_title,ccc3(0x4f,
0x20,0))a.Button_cancel:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.Button_buy:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,
true)end function createTabEvent(a)local b={}b["Button_cancel"]=function()a:close()end b["Button_buy"]=function()a:buy()end
return b end function createTabSound(a)local b={}b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_buy"]=g.
soundConst.SOUND_UI_NORMAL_CLICK return b end function setData(a)local b=a.proxy:getAllCostByTimes(a.buyItemId,a.buyNum)a.
Label_price:setText(b)local c=a.Label_price:getSize()a.Label_keyNum:setPosition(ccp(c.width+179,38))end function buy(a)local
b=a.proxy:getAllCostByTimes(a.buyItemId,a.buyNum)if not g.spendManager:checkIsEnoughByFixSingleData({g.priceTypeConst.GOLD,b}
,true)then return end local c=function()g.mainData.userdata:delGoldRecharge(b)if a.fn then a.fn()end a:close()end a.proxy:
openRandgiftBoxByGold(a.buyItemId,a.buyNum,c,b,a.specialID)end function getName(a)return g.panelNameConst.
openBoxGoldBuyTipsPanel end _B(_M,"dispose",224)end)_R("game/modules/openBox/OpenBoxItemCell",function(...)module(...,_SU
"BaseListViewCell",_PS)UIEffectUtil=require"ui.UIEffectUtil"_B(_M,"ctor",5996)function setData(a,b)super.setData(a,b)end
function initItem(a)a:initLayout()if a.data[1]==g.priceTypeConst.ITEM and(a.data[2]==0 or not a.fragmentTyps[g.itemFactory:
getItemTypeByTid(a.data[2])])then local b=g.priceIconFactory:getPriceQualityByTypeAndID(a.data[1],a.data[2])end AudioEngine.
playEffectByID(455)local c=g.priceIconFactory:createIconById(a.data[1],a.data[2],a.data[3],g.priceTypeConst.TYPE_5,true,g.
priceTypeConst.TIPS_TYPE_CLICK,true,true)a:addChild(c)c:setPosition(ccp(35,0))end _B(_M,"initLayout",3324,"dispose",981)end
)_R("game/modules/openBox/OpenBoxItemListInfoPanel",function(...)module(...,_SM"uiModule.GainItemListInfoPanel",_PS)
OpenBoxProxy=_RM"openBox.OpenBoxProxy"GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"wupinhuode_baoguang_1=
"gainItem/wupinhuode_baoguang_1"wupinhuode_wupindonghua_1="gainItem/wupinhuode_wupindonghua_1"xingyunbx_dakai_1=
"common/xingyunbx_dakai_1"xingyunbx_dakai_2="common/xingyunbx_dakai_2"xingyunbx_dakai_D="common/xingyunbx_dakai_D"
OpenBoxItemCell=_RM"openBox.OpenBoxItemCell"function ctor(a,b,c)if type(c)~="table"then super.ctor(a,b)a:abortCtor()return end a.specialID=c.id a.delayOpen=000 super.ctor(a,b,c.items) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.
proxy=OpenBoxProxy:ins()a.proxy:checkDataAvialable(function(...)a:init()end)end function init(a)a:setOpenBoxPanel()a:
addNoter()end function addNoter(a)if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)==false then regNotification(g.noteConst.
BAG_DATA_CHANGE,a._refresh,a)end end _B(_M,"removeNoter",2824)function _initLayout(a)a._ui=g.baseJsonUI:new
"UI_current_reward2"a.mainLayer:addChild(a._ui)a._confirmBtn=a._ui:getUIByName"Button_confirm"a.panel_7=a._ui:getUIByName
"Panel_7"a._img_titleBg=a._ui:getUIByName"Image_gongxihuode"a._itemContainerParent=a._ui:getUIByName"Panel_icon"a.
_itemContainer=Layout:create()a._itemContainerParent:addChild(a._itemContainer)a._confirmBtn:setVisible(false)a.openBox=a._ui
:getUIByName"Panel_show"a.lb_tips1=a._ui:getUIByName"Label_tips1"a.lb_tips2=a._ui:getUIByName"Label_tips2"a.lb_tips3=a._ui:
getUIByName"Label_tips3"a.img_bg=a._ui:getUIByName"Image_bg1"a.lb_times=a._ui:getUIByName"Label_times"a.btn_open1=a._ui:
getUIByName"Button_open1"a.btn_open10=a._ui:getUIByName"Button_open10"a.btn_openall=a._ui:getUIByName"Button_openAll"a.
img_gold1=a._ui:getUIByName"Image_gold1"a.img_gold10=a._ui:getUIByName"Image_gold10"a.lb_num1=a._ui:getUIByName"Label_num1"a.
lb_num10=a._ui:getUIByName"Label_num10"a._ui:addEvent(a:_createEvent())a._ui:addEvent(a:_createEvent2())a._ui:
addTouchBeginSoundMap(a:createTabSound())a:setBtnVisible(false)a:startMotion()end function startMotion(a)a.delayOpen=0 a:
setOutSideClose(true,true)a:setBtnVisible(true)a:_setData(a.items)end function _createEvent2(a)local b={}b.Button_open1=
function()a:openRandgiftBox(true)end b.Button_open10=function()a:openRandgiftBox(false)end b.Button_openAll=function()a:
openRandgiftBox(false)end return b end function createTabSound(a)local b={}b.Button_open1=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_open10=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_openAll=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function
_refresh(a,b)a:setOpenBoxPanel()end function _setData(a,b)a._itemContainer:removeAllChildrenWithCleanup(true)if#b<6 then a.
_itemContainer:setPosition(ccp(525,273))else a._itemContainer:setPosition(ccp(525,293))end a:_sortPanel(b)end function
_sortPanel(a,b)local c=135 local d=135 local e=5 local f=5 local g=0 local h=0 local i=0 local j={}for k,l in ipairs(b)do k=k
-1 local m=k%f local n=math.floor(k/f)local o=OpenBoxItemCell:new()o:setData(l)a._itemContainer:addChild(o)local p=(c+e)*m
local q=-n*(d+e)-d o:setPosition(ccp(p,q))table.insert(j,o)if p>g then g=p end if q<h then h=q end end g=g+c i=math.abs(h)
local r=a._itemContainerParent:getSize()local s=(r.width-g)*.5 local t=(r.height+i)*.5 a._itemContainer:setPosition(ccp(s-20,
t))local u=CCDirector:sharedDirector():getRunningScene():convertToNodeSpace(ccp(561,367))local v=a._itemContainer:
convertToNodeSpace(u)a:moveMotion(j,ccp(v.x-80,v.y-10))end function openRandgiftBox(a,b)local c=a.proxy.boxData[a.specialID]
if g.mainData.bagData:bagIsFullByBagTb(c.use_bag_ids)then return end if a.proxy:getCanBuyNumById(c.key_id)<=0 then g.
moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"openBox_1",tip2=lang"openBox_2"})return end local d=a.proxy.
itemNumTab[c.key_id]if b then a:openBoxByNum(a.specialID,c,1)else if d>0 then if d>10 then a:openBoxByNum(a.specialID,c,10)
else a:openBoxByNum(a.specialID,c,d)end else a.num=a.proxy:getCanBuyNumById(c.key_id)if a.num>10 then a.num=10 end a:
openBoxByNum(a.specialID,c,a.num)end end end function moveMotion(a,b,c)if a._listViewAdapter then a._listViewAdapter:
setTouchMovedEnabled(true)end a:setRewardMoveMotion(b,c,function(b,c,d)a:checkSpecialItem(b,c,d)end,function()if a.items and#
a.items<=10 and a.listView_reward then a.listView_reward:setTouchEnabled(false)end a:regGuide()end)a:setOutSideClose(true,
true)a:setBtnVisible(true)end _B(_M,"checkSpecialItem",1385)function setRewardMoveMotion(a,b,c,d,e,f)local g=type(b)=="table"
and b or(type(d)=="table"and d or nil)local h=type(e)=="function"and e or(type(f)=="function"and f or nil)if g then for i=1,#
g do local j=g[i]if not tolua.isnull(j)then if j.initItem then j:initItem()end j:setVisible(true)if j.setOpacity then j:
setOpacity(255)end end end end if h then h()end end function _moveRewardMotion(a,b,c,d,e,f,h)c:setOpacity(255)local i=
UIEffectUtil:playArmatureOnce("wupinhuode_wupindonghua_1",nil,ccp(85,72),1,c,nil,function()c:initItem()end)i:setScale(1.2)
local j=d.x local k=d.y local l=c:getPositionX()local m=c:getPositionY()c:setPosition(ccp(j,k))local n=function()e(b,c,h)end
g.util:performWithDelay(c,n,5/60)local o=CCArray:create()o:addObject(CCMoveTo:create(f,ccp(l,m)))local p=CCCallFunc:create(
function()UIEffectUtil:playArmatureOnce("wupinhuode_uibao_1",nil,ccp(85,72),2,c,2)end)o:addObject(p)c:runAction(CCSequence:
create(o))end function openBoxByNum(a,b,c,d)local e=function()a:close()end if not a.proxy:checkSuffItemByTplId(c.key_id,d)
then local f=a.proxy:getAllCostByTimes(c.key_id,d)if not g.spendManager:checkIsEnoughByFixSingleData({g.priceTypeConst.GOLD,f
},true)then return end local h=function(b)g.mainData.userdata:delGoldRecharge(f)if a.cbfn then a.cbfn()end a:close()end a.
proxy:openRandgiftBoxByGold(c.key_id,d,h,f,b)return end a.proxy:openRandgiftBoxByKey(c.key_id,d,e,b)end function
setOpenBoxPanel(a)local b=a.proxy.boxData[a.specialID]local c=a.proxy.itemNumTab[b.key_id]local d=false if c>0 then a.
btn_openall:setVisible(c<10)a.btn_open10:setVisible(c>=10)else a.btn_openall:setVisible(false)a.btn_open10:setVisible(true)d=
true local e=a.proxy:getAllCostByTimes(b.key_id,1)local f=a.proxy:getAllCostByTimes(b.key_id,10)a.lb_num1:setText(e)a.
lb_num10:setText(f)end a.img_gold1:setVisible(d)a.img_gold10:setVisible(d)a.lb_num1:setVisible(d)a.lb_num10:setVisible(d)c=a:
getOpenNumByKid(a.specialID)if c==0 then a.lb_tips2:setText(lang"openBox_3")a.lb_tips1:setVisible(false)a.lb_times:
setVisible(false)else a.lb_times:setText(c)a.lb_tips1:setVisible(true)a.lb_times:setVisible(true)end if a.specialID~=2 then a
.lb_tips1:setVisible(false)a.lb_tips2:setVisible(false)a.lb_times:setVisible(false)a.lb_tips3:setVisible(false)end end _B(_M,
"getOpenNumByKid",5427)function setBtnVisible(a,b)a.openBox:setVisible(b)end function getName(a)return g.panelNameConst.
openBoxItemListInfoPanel end _B(_M,"clickOutSideHandler",1620,"dispose",994)if not
_patchedDeepAudit3V1_scripts_game_modules_openBox_OpenBoxItemListInfoPanel_lua then
_patchedDeepAudit3V1_scripts_game_modules_openBox_OpenBoxItemListInfoPanel_lua=true pcall(function()if OpenBoxProxy and not
OpenBoxProxy._patchedAudit3OpenBoxProxy then OpenBoxProxy._patchedAudit3OpenBoxProxy=true function OpenBoxProxy.
onOpenRandgiftBox(a,b,c,d,e,f,h)if type(b)~="table"then return end a.boxOpenData[f].open_times=(a.boxOpenData[f].open_times
or 0)+e local i={}for j,k in ipairs(b)do local l,m,n,o=g.util:parseDrops(k)local p=g.util:mergeTable(l,m)local q=g.util:
mergeTable(n,o)local r=g.util:mergeTable(p,q)if#m>0 then g.rewardManager:addRewardsByFixTb(m,false)end for s,t in ipairs(r)do
table.insert(i,t)end end a:initBagItemNum()if d then d()end g.moduleManager.open(g.panelNameConst.openBoxItemListInfoPanel,{
id=h,items=i,num=a.boxOpenData[f].open_times})end function OpenBoxProxy.onOpenRandgiftBoxByGold(a,b,c,d,e,f,h,i)if type(b)~=
"table"then return end a.boxOpenData[h].open_times=(a.boxOpenData[h].open_times or 0)+e a.boxOpenData[h].gold_open_times=(a.
boxOpenData[h].gold_open_times or 0)+e local j={}for k,l in ipairs(b)do local m,n,o,p=g.util:parseDrops(l)local q=g.util:
mergeTable(m,n)local r=g.util:mergeTable(o,p)local s=g.util:mergeTable(q,r)if#n>0 then g.rewardManager:addRewardsByFixTb(n,
false)end for t,u in ipairs(s)do table.insert(j,u)end end a:initBagItemNum()if d then d(e)end g.moduleManager.open(g.
panelNameConst.openBoxItemListInfoPanel,{id=i,items=j,num=a.boxOpenData[h].open_times})end end local a,b=pcall(require,
"game.modules.openBox.OpenBoxGoldBuyTipsPanel")if a and type(b)=="table"and not b._patchedAudit3OpenBoxTip then b.
_patchedAudit3OpenBoxTip=true function b.buy(a)local b=os.time()if a._buyingUntil and b<a._buyingUntil then return end local
c=a.proxy:getAllCostByTimes(a.buyItemId,a.buyNum)if not g.spendManager:checkIsEnoughByFixSingleData({g.priceTypeConst.GOLD,c}
,true)then return end a._buyingUntil=b+3 local d=function()a._buyingUntil=nil g.mainData.userdata:delGoldRecharge(c)if a.fn
then a.fn()end a:close()end a.proxy:openRandgiftBoxByGold(a.buyItemId,a.buyNum,d,c,a.specialID)end end end)function _refresh(
a,b)if a.proxy and a.proxy.initBagItemNum then a.proxy:initBagItemNum()end a:setOpenBoxPanel()end function openRandgiftBox(a,
b)local c=a.proxy and a.proxy.boxData and a.proxy.boxData[a.specialID]if not c then return end if g.mainData.bagData:
bagIsFullByBagTb(c.use_bag_ids)then return end if a.proxy.initBagItemNum then a.proxy:initBagItemNum()end local d=c.key_id
local e=(a.proxy.itemNumTab and tonumber(a.proxy.itemNumTab[d]))or 0 if b then if e>=1 then a:openBoxByNum(a.specialID,c,1)
return end if a.proxy:getCanBuyNumById(d)<=0 then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang
"openBox_1",tip2=lang"openBox_2"})return end a:openBoxByNum(a.specialID,c,1)else if e>0 then local f=e>10 and 10 or e a:
openBoxByNum(a.specialID,c,f)return end local h=a.proxy:getCanBuyNumById(d)if h<=0 then g.moduleManager.open(g.panelNameConst
.vipNotEnoughPanel,{tip1=lang"openBox_1",tip2=lang"openBox_2"})return end a.num=h>10 and 10 or h a:openBoxByNum(a.specialID,c
,a.num)end end function reOpen(a,b)if type(b)~="table"then return end a.specialID=b.id or a.specialID local c=b.items or{}a.
items=a:mergeRewards(c)if a.proxy and a.proxy.initBagItemNum then a.proxy:initBagItemNum()end a:setOpenBoxPanel()a:_setData(a
.items)end end if not _patchedRecheck4LoadRes_scripts_game_modules_openBox_OpenBoxItemListInfoPanel_lua_V1 then
_patchedRecheck4LoadRes_scripts_game_modules_openBox_OpenBoxItemListInfoPanel_lua_V1=true function loadRes(a)g.assetManager:
loadRes"gainItem/wupinhuode_baoguang_1"g.assetManager:loadRes"gainItem/wupinhuode_wupindonghua_1"g.assetManager:loadRes
"common/xingyunbx_dakai_1"g.assetManager:loadRes"common/xingyunbx_dakai_2"g.assetManager:loadRes"common/xingyunbx_dakai_D"
super.loadRes(a)end function removeRes(a)g.assetManager:removeRes"gainItem/wupinhuode_baoguang_1"g.assetManager:removeRes
"gainItem/wupinhuode_wupindonghua_1"g.assetManager:removeRes"common/xingyunbx_dakai_1"g.assetManager:removeRes
"common/xingyunbx_dakai_2"g.assetManager:removeRes"common/xingyunbx_dakai_D"super.removeRes(a)end end end)_R(
"game/modules/openBox/OpenBoxPanel",function(...)module(...,_SU"BasePanel",_PS)GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"
OpenBoxProxy=_RM"openBox.OpenBoxProxy"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"UIEffectUtil=require
"ui.UIEffectUtil"xingyunbx_changtai_huang_up="common/xingyunbx_changtai_huang_up"xingyunbx_changtai_lan_up=
"common/xingyunbx_changtai_lan_up"function ctor(a,b)super.ctor(a,b)a:loadRes()g.assetManager:addSpriteFrameByName"UI_openBox"
a.proxy=OpenBoxProxy:ins()a.proxy:checkDataAvialable(function()g.stat.sendStat(g.pointConst.POINT_OPENBOX)a.proxy:
initBagItemNum()a:init()end)end _B(_M,"loadRes",2,"removeRes",2)function getShopItemByid(a,b)for c,d in pairs(g.mainData.
shopGoldData.shopItemsMap)do if d.itemData.templateId==b then return d end end return nil end function init(a)a.buyItemId=nil
a:addNoter()a:initLayout()a:setPanelData()a:initResources()end _B(_M,"initResources",2898)function addNoter(a)if
hasNotification(g.noteConst.BAG_DATA_CHANGE,a)==false then regNotification(g.noteConst.BAG_DATA_CHANGE,a._refreshLabel,a)end
end _B(_M,"removeNoter",2824)function _refreshLabel(a,b)a.proxy:initBagItemNum()a:setPanelData()a.proxy:clearRpState()end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_openBox"for _,bn in ipairs({"Image_buttonBg1","Image_buttonBg2"})do local bw=a.panel:getWidgetByName(bn)if bw and bw.setScale9Enabled then bw:setScale9Enabled(true)end end a.img_box1=a.panel:getUIByName"Image_box1"a.img_box2=a.panel:
getUIByName"Image_box2"a.Label_tips1=a.panel:getUIByName"Label_tips1"a.Label_num=a.panel:getUIByName"Label_num"a.Label_tips2=
a.panel:getUIByName"Label_tips2"a.Label_tips3=a.panel:getUIByName"Label_tips3"a.Label_tips4=a.panel:getUIByName"Label_tips4"a
.Image_key1=a.panel:getUIByName"Image_key1"a.Image_key2=a.panel:getUIByName"Image_key2"a.Image_gold1=a.panel:getUIByName
"Image_gold1"a.Image_gold2=a.panel:getUIByName"Image_gold2"a.Image_key1_more=a.panel:getUIByName"Image_key1_more"a.
Image_key2_more=a.panel:getUIByName"Image_key2_more"a.Image_gold1_more=a.panel:getUIByName"Image_gold1_more"a.
Image_gold2_more=a.panel:getUIByName"Image_gold2_more"a.Label_goldNum1=a.panel:getUIByName"Label_goldNum1"a.Label_goldNum2=a.
panel:getUIByName"Label_goldNum2"a.Label_goldNum1_more=a.panel:getUIByName"Label_goldNum1_more"a.Label_goldNum2_more=a.panel:
getUIByName"Label_goldNum2_more"a.Button_open1=a.panel:getUIByName"Button_openOne1"a.Button_open2=a.panel:getUIByName
"Button_openOne2"a.Button_openTen1=a.panel:getUIByName"Button_openTen1"a.Button_openTen2=a.panel:getUIByName"Button_openTen2"
local b=a.panel:getUIByName"Image_title"local c,d=b:getPosition()b:setPosition(ccp(c+80,d))g.util.addLabelStroke(a.
Label_goldNum1,ccc3(0x5c,0x33,0x20))g.util.addLabelStroke(a.Label_goldNum2,ccc3(0x5c,0x33,0x20))g.util.addLabelStroke(a.
Label_goldNum1_more,ccc3(0x5c,0x33,0x20))g.util.addLabelStroke(a.Label_goldNum2_more,ccc3(0x5c,0x33,0x20))g.util.
addLabelStroke(a.Label_tips1,ccc3(0x26,0x17,0x17))g.util.addLabelStroke(a.Label_num,ccc3(0x26,0x17,0x17))g.util.
addLabelStroke(a.Label_tips2,ccc3(0x26,0x17,0x17))g.util.addLabelStroke(a.Label_tips3,ccc3(0x26,0x17,0x17))g.util.
addLabelStroke(a.Label_tips4,ccc3(0x26,0x17,0x17))a.Button_open1:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)a.Button_open2
:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)a.Button_openTen1:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)a.
Button_openTen2:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)a.Button_open1:setTitleOffsetPosition(ccp(0,2))a.Button_open2:
setTitleOffsetPosition(ccp(0,2))a.Button_openTen1:setTitleOffsetPosition(ccp(0,2))a.Button_openTen2:setTitleOffsetPosition(
ccp(0,2))a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:
startMotion()end _B(_M,"startMotion",2)function setPanelData(a)local b=a.proxy.itemNumTab[a.proxy.boxData[1].key_id]if b>0
then a.Label_goldNum1:setText(string.format("X%s",b))a.Label_goldNum1_more:setText(string.format("X%s",b))if b<10 then a.
Button_openTen1:setTitleText(lang"openBox_4")else a.Button_openTen1:setTitleText(lang"openBox_5")end else local c=a.proxy.
boxData[1].key_id local d=a.proxy.boxOpenData[c].gold_open_times or 0 local e=a.proxy:getCostByTimes(c,d)a.Label_goldNum1:
setText(e)local f=a.proxy:getAllCostByTimes(c,10)a.Label_goldNum1_more:setText(f)a.Button_openTen1:setTitleText(lang
"openBox_5")end a.Image_gold1:setVisible(not(b>0))a.Image_key1:setVisible(b>0)a.Image_key1_more:setVisible(b>0)a.
Image_gold1_more:setVisible(not(b>0))b=a.proxy.itemNumTab[a.proxy.boxData[2].key_id]if b>0 then a.Label_goldNum2:setText(
string.format("X%s",b))a.Label_goldNum2_more:setText(string.format("X%s",b))if b<10 then a.Button_openTen2:setTitleText(lang
"openBox_4")else a.Button_openTen2:setTitleText(lang"openBox_5")end else local g=a.proxy.boxData[2].key_id local h=a.proxy.
boxOpenData[g].gold_open_times or 0 local i=a.proxy:getCostByTimes(g,h)a.Label_goldNum2:setText(i)local j=a.proxy:
getAllCostByTimes(g,10)a.Label_goldNum2_more:setText(j)a.Button_openTen2:setTitleText(lang"openBox_5")end a.Image_gold2:
setVisible(not(b>0))a.Image_key2:setVisible(b>0)a.Image_key2_more:setVisible(b>0)a.Image_gold2_more:setVisible(not(b>0))b=a:
getOpenNumByKid(2)if b==0 then a.Label_tips3:setText(lang"openBox_3")a.Label_tips1:setVisible(false)a.Label_num:setVisible(
false)a.Label_tips2:setVisible(false)else a.Label_num:setText(b)a.Label_tips1:setVisible(true)a.Label_tips2:setVisible(true)a
.Label_num:setVisible(true)end end _B(_M,"getOpenNumByKid",5427)function createTabEvent(a)local b={}b.Button_openOne1=
function()a:openBox1(true)end b.Button_openOne2=function()a:openBox2(true)end b.Button_openTen1=function()a:openBox1(false)
end b.Button_openTen2=function()a:openBox2(false)end b.Button_exit=function()a:close()end return b end function
createTabSound(a)local b={}b.Button_openOne1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_openOne2=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_openTen1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_openTen2=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK return b end function openBox1(a,b)local c=1 a:
openRandgiftBox(c,a.proxy.boxData[1],b)end function openBox2(a,b)local c=2 a:openRandgiftBox(c,a.proxy.boxData[2],b)end
function openRandgiftBox(a,b,c,d)if g.mainData.bagData:bagIsFullByBagTb(c.use_bag_ids)then return end local e=a.proxy.
itemNumTab[c.key_id]if d then a:openBoxByNum(b,c,1)else if e and e>0 then if e>10 then a:openBoxByNum(b,c,10)else a:
openBoxByNum(b,c,e)end else a:openBoxByNum(b,c,10)end end end function openBoxByNum(a,b,c,d)local e=function()a:setPanelData(
)end if not a.proxy:checkSuffItemByTplId(c.key_id,d)then if a.proxy:checkBuyNumFullByTplId(c.key_id,d)then local f={specialID
=b,buyItemId=c.key_id,buyNum=d,fn=e}g.moduleManager.open(g.panelNameConst.openBoxGoldBuyTipsPanel,f)else g.moduleManager.
open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"openBox_1",tip2=lang"openBox_2"})end else a.proxy:openRandgiftBoxByKey(c.
key_id,d,e,b)end end function getName(a)return g.panelNameConst.openBoxPanel end function dispose(a)g.assetManager:
removeSpriteFrameByName"UI_openBox"sendNotification(g.noteConst.NOTE_DISCOVER_START_MOVE)a:removeRes()a:removeNoter()a.
_resourcesUI:dispose()super.dispose(a)end if not _patchedDeepAudit3V1_scripts_game_modules_openBox_OpenBoxPanel_lua then
_patchedDeepAudit3V1_scripts_game_modules_openBox_OpenBoxPanel_lua=true pcall(function()if OpenBoxProxy and not OpenBoxProxy.
_patchedAudit3OpenBoxProxy then OpenBoxProxy._patchedAudit3OpenBoxProxy=true function OpenBoxProxy.onOpenRandgiftBox(a,b,c,d,
e,f,h)if type(b)~="table"then return end a.boxOpenData[f].open_times=(a.boxOpenData[f].open_times or 0)+e local i={}for j,k
in ipairs(b)do local l,m,n,o=g.util:parseDrops(k)local p=g.util:mergeTable(l,m)local q=g.util:mergeTable(n,o)local r=g.util:
mergeTable(p,q)if#m>0 then g.rewardManager:addRewardsByFixTb(m,false)end for s,t in ipairs(r)do table.insert(i,t)end end a:
initBagItemNum()if d then d()end g.moduleManager.open(g.panelNameConst.openBoxItemListInfoPanel,{id=h,items=i,num=a.
boxOpenData[f].open_times})end function OpenBoxProxy.onOpenRandgiftBoxByGold(a,b,c,d,e,f,h,i)if type(b)~="table"then return
end a.boxOpenData[h].open_times=(a.boxOpenData[h].open_times or 0)+e a.boxOpenData[h].gold_open_times=(a.boxOpenData[h].
gold_open_times or 0)+e local j={}for k,l in ipairs(b)do local m,n,o,p=g.util:parseDrops(l)local q=g.util:mergeTable(m,n)
local r=g.util:mergeTable(o,p)local s=g.util:mergeTable(q,r)if#n>0 then g.rewardManager:addRewardsByFixTb(n,false)end for t,u
in ipairs(s)do table.insert(j,u)end end a:initBagItemNum()if d then d(e)end g.moduleManager.open(g.panelNameConst.
openBoxItemListInfoPanel,{id=i,items=j,num=a.boxOpenData[h].open_times})end end local a,b=pcall(require,
"game.modules.openBox.OpenBoxGoldBuyTipsPanel")if a and type(b)=="table"and not b._patchedAudit3OpenBoxTip then b.
_patchedAudit3OpenBoxTip=true function b.buy(a)local b=os.time()if a._buyingUntil and b<a._buyingUntil then return end local
c=a.proxy:getAllCostByTimes(a.buyItemId,a.buyNum)if not g.spendManager:checkIsEnoughByFixSingleData({g.priceTypeConst.GOLD,c}
,true)then return end a._buyingUntil=b+3 local d=function()a._buyingUntil=nil g.mainData.userdata:delGoldRecharge(c)if a.fn
then a.fn()end a:close()end a.proxy:openRandgiftBoxByGold(a.buyItemId,a.buyNum,d,c,a.specialID)end end end)end if not
_patchedRecheck4LoadRes_scripts_game_modules_openBox_OpenBoxPanel_lua_V1 then
_patchedRecheck4LoadRes_scripts_game_modules_openBox_OpenBoxPanel_lua_V1=true function loadRes(a)g.assetManager:loadRes
"common/xingyunbx_changtai_huang_up"g.assetManager:loadRes"common/xingyunbx_changtai_lan_up"end function removeRes(a)g.
assetManager:removeRes"common/xingyunbx_changtai_huang_up"g.assetManager:removeRes"common/xingyunbx_changtai_lan_up"end end
if not _patchedRecheck4OpenBoxV1 then _patchedRecheck4OpenBoxV1=true function startMotion(a)if a.img_box1 and not tolua.
isnull(a.img_box1)then a.arm1=UIEffectUtil:playArmature("xingyunbx_changtai_lan_up",nil,ccp(0,0),0,a.img_box1)end if a.
img_box2 and not tolua.isnull(a.img_box2)then a.arm3=UIEffectUtil:playArmature("xingyunbx_changtai_huang_up",nil,ccp(0,0),3,a
.img_box2)end end end end)_R("game/modules/openBox/OpenBoxProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)
function essentialData(a)return{g.mainData.bagData,g.mainData.shopGoldData}end function ctor(a)super.ctor(a)a.boxData={}a.
itemNumTab={}a:initTableData()regNotification(g.noteConst.FIXED_TIME_REACH,a._fixedTimeRefreshData,a)end function
_moduleRequestMethodName(a)return g.netConst.CS_ACTIVITY_GET_OPEN_BOX_INFO end _B(_M,"_isModuleRequestRepeat",6)function
parseData(a,b)if not b then return end for c,d in pairs(b)do local e=d["last_gold_open_time"]if not e or not g.timeUtil:
checkTimeIsToday(e)then d["last_gold_open_time"]=0 d["gold_open_times"]=0 end a.boxOpenData[tonumber(c)]=d end end function
_fixedTimeRefreshData(a)for b,c in pairs(a.boxOpenData)do if c and c["gold_open_times"]then c["gold_open_times"]=0 end end
end function initTableData(a)for b=1,2 do local c=a:getBoxDataById(b)a.boxData[b]=c end a.boxOpenData={}local d=a.boxData[1][
"key_id"]local e=a.boxData[2]["key_id"]a.boxOpenData[d],a.boxOpenData[e]={},{}a.boxOpenData[d]["open_times"]=a.boxData[1][
"base_count"]a.boxOpenData[e]["open_times"]=a.boxData[2]["base_count"]for f,h in pairs(a.boxOpenData)do h["gold_open_times"]=
0 h["last_gold_open_time"]=0 end a.increaseArray={}a.increaseArray[d]=a.boxData[1]["increase_array"]a.increaseArray[e]=a.
boxData[2]["increase_array"]local i=g.mainData.userdata.vip a.buyLimit={}a.buyLimit[d]=a.boxData[1]["buy_limit"][1]+a.boxData
[1]["buy_limit"][2]*i a.buyLimit[e]=a.boxData[2]["buy_limit"][1]+a.boxData[2]["buy_limit"][2]*i end function
getTodayBuyNumById(a,b)return a.boxOpenData[b]["gold_open_times"]end function getAllCostByTimes(a,b,c)local d=0 local e=a.
boxOpenData[b]["gold_open_times"]or 0 for f=1,c do d=d+a:getCostByTimes(b,e)e=e+1 end return d end function getCostByTimes(a,
b,c)return g.util.getCostByTimes(a.increaseArray[b],c)end function initBagItemNum(a)a.keySumNum=0 local b=a.boxData[1][
"key_id"]a.itemNumTab[b]=a:getBagItemNumByItemTplId(b)a.keySumNum=a.keySumNum+a.itemNumTab[b]local c=a.boxData[2]["key_id"]a.
itemNumTab[c]=a:getBagItemNumByItemTplId(c)a.keySumNum=a.keySumNum+a.itemNumTab[c]end function getKeySumNum(a)if not g.
mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_54)then return 0 end return a.keySumNum or 0 end function
addItemNumByKeyNum(a,b,c)a.itemNumTab[b]=a.itemNumTab[b]+c end function checkSuffItemByTplId(a,b,c)if a.itemNumTab[b]<c then
return false end return true end function checkBuyNumFullByTplId(a,b,c)local d=a.boxOpenData[b]["gold_open_times"]+c if a.
buyLimit[b]>=d then return true end return false end function getCanBuyNumById(a,b)return a.buyLimit[b]-a.boxOpenData[b][
"gold_open_times"]end function getBagItemNumByItemTplId(a,b)local c=g.mainData.bagData:getNumByTempId(b)return c end function
getBoxDataById(a,b)local c=g.databaseManager.activityOpenBoxReader:getRowById(b)return c end function openRandgiftBoxByKey(a,
b,c,d,e)local f=function(f,g)a:onOpenRandgiftBox(f,g,d,e,c,b)end g.network:sendMsg(g.netConst.
CS_ACTIVITY_EXCHANGE_OPEN_BOX_BY_KEY,f,{b,c})end function onOpenRandgiftBox(a,b,c,d,e,f,h)a.boxOpenData[h]["open_times"]=a.
boxOpenData[h]["open_times"]+f local i=a.boxData[e]["key_id"]local j={}for k,l in ipairs(b)do local m,n,o,p=g.util:
parseDrops(l)local q=g.util:mergeTable(m,n)local r=g.util:mergeTable(o,p)local s=g.util:mergeTable(q,r)if#n>0 then g.
rewardManager:addRewardsByFixTb(n,false)end for t,u in ipairs(s)do table.insert(j,u)end end if d then d()end g.moduleManager.
open(g.panelNameConst.openBoxItemListInfoPanel,{id=e,items=j,num=a.boxOpenData[h]["open_times"]})end function
openRandgiftBoxByGold(a,b,c,d,e,f)local h=function(g,h)a:onOpenRandgiftBoxByGold(g,h,d,c,e,b,f)end g.network:sendMsg(g.
netConst.CS_ACTIVITY_EXCHANGE_OPEN_BOX_BY_GOLD,h,{b,c})end function onOpenRandgiftBoxByGold(a,b,c,d,e,f,h,i)a.boxOpenData[h][
"open_times"]=a.boxOpenData[h]["open_times"]+e a.boxOpenData[h]["gold_open_times"]=a.boxOpenData[h]["gold_open_times"]+e
local j={}for k,l in ipairs(b)do local m,n,o,p=g.util:parseDrops(l)local q=g.util:mergeTable(m,n)local r=g.util:mergeTable(o,
p)local s=g.util:mergeTable(q,r)if#n>0 then g.rewardManager:addRewardsByFixTb(n,false)end for t,u in ipairs(s)do table.
insert(j,u)end end if d then d(e)end g.moduleManager.open(g.panelNameConst.openBoxItemListInfoPanel,{id=i,items=j,num=a.
boxOpenData[h]["open_times"]})end function clearRpState(a)sendNotification(g.noteConst.NOTE_OPEN_BOX_RED_STATE)end function
checkShowRedPoint(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_54)then return false end for b,c in
ipairs(a.boxData)do local d=c["key_id"]if a.itemNumTab[d]>0 then return true end end return false end end)

_R("game/modules/openBox/OpenBoxBuyKeyPopupPanel",function(...)
module(... , seeall("game.modules.shop.BaseShopBuyPanel") , package.seeall)
GoldShopProxy = require("game.modules.shop.goldShop.GoldShopProxy")
OpenBoxProxy = require("game.modules.openBox.OpenBoxProxy")
function ctor(self,options, args)
super.ctor(self,options, args) if type(args)~="table"then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end
self.needNum= args.num
self.cbfn = args.fun
self.boxId = args.boxId
self.itemId = args.id
self.proxy = GoldShopProxy:ins()
self.proxy:checkDataAvialable(function(...)
local isExist = false
for _, shopItem in pairs(g.mainData.shopGoldData.shopItemsMap) do
if shopItem.itemData.templateId == self.itemId then
self.currentItem = shopItem
isExist = true
break
end
end
if not isExist then Logger.showFatal("钻石商店没有该物品id"..self.itemId) end
self.proxy.currentItem = self.currentItem
self:init()
end)
end
function init(self)
self:initlayout()
self:initData()
end
function initlayout(self)
self.panel = g.baseJsonUI:new("UI_openBoxConfirm")
self.label_title = self.panel:getUIByName("Label_title")
self.label_tips = self.panel:getUIByName("Label_tips")
self.label_tips2 = self.panel:getUIByName("Label_tips2")
self.panel_key = self.panel:getUIByName("Panel_key")
self.label_keyNum = self.panel:getUIByName("Label_keyNum")
self.label_tips3 = self.panel:getUIByName("Label_tips3")
self.label_num2 = self.panel:getUIByName("Label_num2")
self.label_tips4 = self.panel:getUIByName("Label_tips4")
self.label_tips5 = self.panel:getUIByName("Label_tips5")
self.button_cancel = self.panel:getUIByName("Button_cancel")
self.button_buy = self.panel:getUIByName("Button_buy")
self.label_price = self.panel:getUIByName("Label_price")
self.button_cancel:enableTitleStroke(ccc3(0x5c, 0x33, 0x20), 2, true)
self.button_buy:enableTitleStroke(ccc3(0x5c, 0x33, 0x20), 2, true)
g.util.addLabelStroke(self.label_price, ccc3(0x5c, 0x33, 0x20))
self.panel:addEvent(self:createTabEvent())
self.panel:addTouchBeginSoundMap(self:createTabSound())
self.button_buy:setTitleOffsetPosition(ccp(-35,0))
self:setOutSideClose(true)
self:addWidget(self.panel)
local tab = {}
tab[33002] = "openBox_key1"
tab[33003] = "openBox_key2"
local iconPath = string.format("%sopenBox/%s.png",g.resPathConst.UiSource,tab[self.itemId])
self.icon = ImageView:create()
self.icon:setAnchorPoint(CCPoint(0,0))
self.icon:loadTexture(iconPath)
self.icon:setPosition(ccp(0,0))
self.panel_key:addChild(self.icon)
end
function initData(self)
self.openBoxProxy = OpenBoxProxy:ins()
self.num  = 1
if self.currentItem:getCanBuyNum() < self.needNum then
self.num  = self.currentItem:getCanBuyNum()
else
self.num  = self.needNum
end
self.label_keyNum:setText(string.format("X%s",self.num))
self.label_num2:setText(self.currentItem:getCanBuyNum())
self.price_totle ,self.red = self:getPriceStatus(self.currentItem,self.num)
self.label_price:setText(self.price_totle)
end
function createTabEvent(self)
local tab = {}
tab["Button_buy"] = function() self:shopBuy() end
tab["Button_cancel"] = function() self:close() end
return tab
end
function createTabSound(self)
local tab = {}
tab["Button_cancel"] = g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_buy"] = g.soundConst.SOUND_UI_NORMAL_CLICK
return tab
end
function shopBuy(self)
if self.currentItem:getCanBuyNum() <=0 then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel, {tip1 = lang("openBox_1"), tip2 = lang("openBox_2")})
return end
if not g.spendManager:checkIsEnoughByFixSingleData({g.priceTypeConst.GOLD,self.price_totle},true) then
return
end
local fun = function(num) self.currentItem:updateStatus(num) if self.cbfn then self.cbfn() end self:close() end
self.openBoxProxy:openRandgiftBoxByGold(self.itemId,self.num,fun,self.price_totle,self.boxId)
end
function getName(self)
return g.panelNameConst.actBuyKeyPopupPanel
end
function dispose(self)
self.proxy = nil
self.icon = nil
super.dispose(self)
end
end)
