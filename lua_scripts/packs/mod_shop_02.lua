local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/shop/goldShop/GoldShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=GoldShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.goldShopBuyPanel end end)
_R("game/modules/shop/goldShop/GoldShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
GoldShopView=_RM"shop.goldShop.GoldShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=GoldShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.goldShopPanel end end)
_R("game/modules/shop/goldShop/GoldShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_GOLD
a.bindableData=g.mainData and g.mainData.shopGoldData or nil
if not a.bindableData then
local ok,tmCtx=pcall(require,"core.TMContext")
if ok and type(tmCtx)=="table"and type(tmCtx.getMain)=="function"then
local md=tmCtx.getMain("mainData")
if md and md.shopGoldData then a.bindableData=md.shopGoldData end
end
end
a:readCommonQuickBuyData()
end
function getShopItemsByType(a,b)
local c=1
if b==g.shopConst.BT_WEEK then
c=2
end
local d={}
for e,f in ipairs(a:getDataByMap(a.bindableData.shopItemsMap))do
if f.dbShopItem.ware_tabs==c then
table.insert(d,f)
end
end
a:sortGoodData(d)
return d
end end)
_R("game/modules/shop/goldShop/GoldShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
GoldShopProxy=_RM"shop.goldShop.GoldShopProxy"
_B(_M,"ctor",6113,"_addNoter",4058,"_removeNoter",3169)
function _initLayout(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_Shop_classicswar_Panel")
a.bt_refresh=a.panel:getUIByName("Button_refresh")
a.bt_shop=a.panel:getUIByName("Button_shop")
a.bt_reward=a.panel:getUIByName("Button_reward")
a.img_mainBg=a.panel:getUIByName("Image_mainBg")
a.img_title=a.panel:getUIByName("Image_word_title")
a.lb_note=a.panel:getUIByName("Label_note")
a.lb_time=a.panel:getUIByName("Label_time")
a.img_coin2=a.panel:getUIByName("Image_coin")
a.lb_refreshCoinNum=a.panel:getUIByName("Label_refresh_coin_num")
a.panel_refresh=a.panel:getUIByName("Panel_refresh")
a.panel_refresh_x=a.panel_refresh:getPositionX()
a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")
a.listview=a.panel:getUIByName("ListView_show")
a.listview_reward=a.panel:getUIByName("ListView_reward")
a.ListView_week_reward=a.panel:getUIByName("ListView_week_reward")
a.button_five=a.panel:getUIByName("Button_five")
a.lb_max_times=a.panel:getUIByName("Label_remain_num")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a.panel_free=a.panel:getUIByName("Panel_free")
a.lb_autoDes=a.panel:getUIByName("Label_autoDes")
a.lb_freeNum=a.panel:getUIByName("Label_freeNum")
a.lb_lessTimer=a.panel:getUIByName("Label_count_down")
a.panel_choose=a.panel:getUIByName("Panel_choose")
a.img_bg_select=a.panel:getUIByName("Image_bgSelect")
a.img_select=a.panel:getUIByName("Image_select")
a.Image_weekreward_red=a.panel:getUIByName("Image_weekreward_red")
a.Image_weekreward_red:setVisible(false)
a.Button_week_reward=a.panel:getUIByName("Button_week_reward")
a.bt_shop:setTag(g.shopConst.BT_SHOP)
a.bt_reward:setTag(g.shopConst.BT_REWARD)
a.Button_week_reward:setTag(g.shopConst.BT_WEEK)
a.Button_week_reward:setTitleText(lang("translate_2867"))
a.Button_week_reward:setVisible(false)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initButtonQuickBuy()
end
_B(_M,"_initButtons",8278)
function onBtnCallback(a,b)
a.img_talk:setVisible(false)
if b==g.shopConst.BT_SHOP then
a.shopFlag=false
a._listViewAdapter:resetData(a.proxy:getShopItemsByType(g.shopConst.BT_SHOP))
a:_startMotion(a._listViewAdapter)
a._resourcesUI:regInfo({g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD},nil,true)
a.lb_talk:setText(a._shopConfig.talk)
a.img_title:loadTexture(string.format("%sword/%s.png",g.resPathConst.PublicSource,a._shopConfig.title_word))
a:_initButtonQuickBuy()
elseif a.rewardFlag==true and b==g.shopConst.BT_REWARD then
a.rewardFlag=false
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
a:_startMotion(a._listViewAdapterReward)
a:openRewardTip()
elseif b==g.shopConst.BT_WEEK then
a.weekFlag=false
a._listViewAdapter:resetData(a.proxy:getShopItemsByType(g.shopConst.BT_WEEK))
a:_startMotion(a._listViewAdapter)
g.classicsWarRedTree:cleanWeekShopRedState()
g.classicsWarRedTree:freshNodeState(g.redDotNodeConst.RED_CLASSICSWAR_SHOP_WEEK)
a.bt_quickBuy:setVisible(false)
a.lb_talk:setText(lang("translate_2868"))
a.img_title:loadTexture(string.format("%sword/%s.png",g.resPathConst.PublicSource,"public_word_shizhuangshangdian"))
a._resourcesUI:regInfo({g.priceTypeConst.SKINCOIN_PURPLE,g.priceTypeConst.SKINCOIN_ORANGE,g.priceTypeConst.SKINCOIN_RED,g.priceTypeConst.SKINCOIN_GOLD,g.priceTypeConst.SKINCOIN_DARKGOLD},nil,true)
end
if b==g.shopConst.BT_SHOP then
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
a.ListView_week_reward:setVisible(false)
elseif b==g.shopConst.BT_REWARD then
a.listview:setVisible(false)
a.listview_reward:setVisible(true)
a.ListView_week_reward:setVisible(false)
elseif b==g.shopConst.BT_WEEK then
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
a.ListView_week_reward:setVisible(false)
end
end
_B(_M,"listViewDelay",815,"_buy",7849,"_freshShopList",7046,"onCommonQuickBuy",5048,"_shopSelect",5065,"dispose",1024) end)
_R("game/modules/shop/heroLegendShop/HeroLegendShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
HeroLegendShopProxy=_RM"shop.heroLegendShop.HeroLegendShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=HeroLegendShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.heroLegendShopBuyPanel end end)
_R("game/modules/shop/heroLegendShop/HeroLegendShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
HeroLegendShopView=_RM"shop.heroLegendShop.HeroLegendShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=HeroLegendShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.heroLegendShopPanel end end)
_R("game/modules/shop/heroLegendShop/HeroLegendShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_HERO_LEGEND
a.bindableData=g.mainData.shopHeroLegendData
a.isShowTip=true
a:readCommonQuickBuyData()
end
_B(_M,"getGoodItemsByType",4808) end)
_R("game/modules/shop/heroLegendShop/HeroLegendShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
HeroLegendShopProxy=_RM"shop.heroLegendShop.HeroLegendShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.armFlag1=true
a.armFlag2=true
a.armFlag3=true
a.proxy=HeroLegendShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_HERO_LEGEND_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_HERO_LEGEND_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_HERO_LEGEND_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_HERO_LEGEND_REFRESH,a)
end
function _initLayout(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_heroLegend_shop")
a.bt_refresh=a.panel:getUIByName("Button_refresh")
a.bt_red=a.panel:getUIByName("Button_red")
a.bt_purple=a.panel:getUIByName("Button_purple")
a.bt_orange=a.panel:getUIByName("Button_orange")
a.img_mainBg=a.panel:getUIByName("Image_mainBg")
a.img_title=a.panel:getUIByName("Image_word_title")
a.lb_note=a.panel:getUIByName("Label_note")
a.lb_time=a.panel:getUIByName("Label_time")
a.img_coin2=a.panel:getUIByName("Image_coin")
a.lb_refreshCoinNum=a.panel:getUIByName("Label_refresh_coin_num")
a.panel_refresh=a.panel:getUIByName("Panel_refresh")
a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")
a.listview_red=a.panel:getUIByName("ListView_red")
a.listview_purple=a.panel:getUIByName("ListView_purple")
a.listview_orange=a.panel:getUIByName("ListView_orange")
a.lb_max_times=a.panel:getUIByName("Label_remain_num")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a.bt_red:setTitleText(lang("ui_2940"))
a.bt_purple:setTag(g.shopConst.BT_ARM1)
a.bt_orange:setTag(g.shopConst.BT_ARM2)
a.bt_red:setTag(g.shopConst.BT_ARM3)
a:addChild(a.panel)
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initButtonQuickBuy()
end
_B(_M,"_initRefresh",7102,"createTabEvent",6834,"createTabSound",5101)
function _initListView(a)
a._listViewAdapterArm1=ListViewWithBaseCellAdapter:new()
a._listViewAdapterArm1:regUI(a.listview_purple,nil,121,2,2,472,0)
a._listViewAdapterArm1:regCellCreater(a.cellCreater1,a)
a._listViewAdapterArm2=ListViewWithBaseCellAdapter:new()
a._listViewAdapterArm2:regUI(a.listview_orange,nil,121,2,2,472,0)
a._listViewAdapterArm2:regCellCreater(a.cellCreater2,a)
a._listViewAdapterArm3=ListViewWithBaseCellAdapter:new()
a._listViewAdapterArm3:regUI(a.listview_red,nil,121,2,2,472,0)
a._listViewAdapterArm3:regCellCreater(a.cellCreater3,a)
end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.bt_purple]=function()a:onBtnCallback(g.shopConst.BT_ARM1)end
b[a.bt_orange]=function()a:onBtnCallback(g.shopConst.BT_ARM2)end
b[a.bt_red]=function()a:onBtnCallback(g.shopConst.BT_ARM3)end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_purple)
a.listview_purple:setVisible(true)
a.listview_red:setVisible(false)
a.listview_orange:setVisible(false)
end
function listViewDelay(a)
a._listViewAdapterArm1:resetData(a.proxy:getGoodItemsByType(g.shopConst.PURPLEITEM))
a.armFlag1=false
a:_startMotion(a._listViewAdapterArm1,0.06)
end
function onBtnCallback(a,b)
if a.armFlag1==true and b==g.shopConst.BT_ARM1 then
a.armFlag1=false
a._listViewAdapterArm1:resetData(a.proxy:getGoodItemsByType(g.shopConst.PURPLEITEM))
a:_startMotion(a._listViewAdapterArm1)
elseif a.armFlag2==true and b==g.shopConst.BT_ARM2 then
a.armFlag2=false
a._listViewAdapterArm2:resetData(a.proxy:getGoodItemsByType(g.shopConst.ORANGEITEM))
a:_startMotion(a._listViewAdapterArm2)
elseif a.armFlag3==true and b==g.shopConst.BT_ARM3 then
a.armFlag3=false
a._listViewAdapterArm3:resetData(a.proxy:getGoodItemsByType(g.shopConst.REDITEM))
a:_startMotion(a._listViewAdapterArm3)
end
a.listview_purple:setVisible(false)
a.listview_orange:setVisible(false)
a.listview_red:setVisible(false)
if b==g.shopConst.BT_ARM1 then
a.listview_purple:setVisible(true)
elseif b==g.shopConst.BT_ARM2 then
a.listview_orange:setVisible(true)
elseif b==g.shopConst.BT_ARM3 then
a.listview_red:setVisible(true)
end
end
_B(_M,"cellCreater1",5485,"cellCreater2",5486)
function cellCreater3(a,b,c)
local d=a._listViewAdapterArm3:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function listview_update(a)
a._listViewAdapterArm1:resetData(a.proxy:getGoodItemsByType(g.shopConst.PURPLEITEM))
a._listViewAdapterArm2:resetData(a.proxy:getGoodItemsByType(g.shopConst.ORANGEITEM))
a._listViewAdapterArm3:resetData(a.proxy:getGoodItemsByType(g.shopConst.REDITEM))
local b=a.tabButtons.currentBtn:getTag()
if b==g.shopConst.BT_ARM1 then
a:_startMotion(a._listViewAdapterArm1)
elseif b==g.shopConst.BT_ARM2 then
a:_startMotion(a._listViewAdapterArm2)
elseif b==g.shopConst.BT_ARM3 then
a:_startMotion(a._listViewAdapterArm3)
end
end
_B(_M,"_refresh",7291)
function _buy(a,b)
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
local c=b.data.buyNum
local d=b.data.ret
if d=="auto"or d=="check"then
g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))
return
end
local e={a.currentSelect.rewardFormat[1],a.currentSelect.rewardFormat[2],a.currentSelect.rewardFormat[3]*c}
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.rewardListInfoManager:showInfo({e},nil,g.rewardListInfoManager.xinxianying)
g.rewardManager:addRewardByFixSingleData(e,false)
end
function _updateHasNum(a)
super._updateHasNum(a)
local b=a.tabButtons.currentBtn:getTag()
if b==g.shopConst.BT_ARM1 then
a._listViewAdapterArm1:resetData(a.proxy:getGoodItemsByType(g.shopConst.PURPLEITEM))
elseif b==g.shopConst.BT_ARM2 then
a._listViewAdapterArm2:resetData(a.proxy:getGoodItemsByType(g.shopConst.ORANGEITEM))
elseif b==g.shopConst.BT_ARM3 then
a._listViewAdapterArm3:resetData(a.proxy:getGoodItemsByType(g.shopConst.REDITEM))
end
end
function dispose(a)
super.dispose(a)
a.proxy=nil
a.armFlag1=nil
a.armFlag2=nil
a.armFlag3=nil
if a._listViewAdapterArm1 then
a._listViewAdapterArm1:dispose()
a._listViewAdapterArm1=nil
end
if a._listViewAdapterArm2 then
a._listViewAdapterArm2:dispose()
a._listViewAdapterArm2=nil
end
if a._listViewAdapterArm3 then
a._listViewAdapterArm3:dispose()
a._listViewAdapterArm3=nil
end
end end)
_R("game/modules/shop/honourShop/HonourShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
HonourShopProxy=_RM"shop.honourShop.HonourShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=HonourShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024,"showFinished",229)
function getName(a)return g.panelNameConst.honourShopBuyPanel end end)
_R("game/modules/shop/honourShop/HonourShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
HonourShopView=_RM"shop.honourShop.HonourShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=HonourShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"showFinished",2,"dispose",2076)
function getName(a)return g.panelNameConst.honourShopPanel end end)
_R("game/modules/shop/honourShop/HonourShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_HONOUR
a.bindableData=g.mainData.shopHonourData
a:readCommonQuickBuyData()
end end)
_R("game/modules/shop/honourShop/HonourShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
HonourShopProxy=_RM"shop.honourShop.HonourShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=HonourShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)a:init();end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_HONOUR_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_HONOUR_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_HONOUR_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_HONOUR_REFRESH,a)
end
_B(_M,"dispose",1024) end)
_R("game/modules/shop/ironGoldShop/IronGoldShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
IronGoldShopProxy=_RM"shop.ironGoldShop.IronGoldShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=IronGoldShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.ironGoldShopBuyPanel end end)
_R("game/modules/shop/ironGoldShop/IronGoldShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
IronGoldShopView=_RM"shop.ironGoldShop.IronGoldShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=IronGoldShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.ironGoldShopPanel end end)
_R("game/modules/shop/ironGoldShop/IronGoldShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_IRON_GOLD
a.bindableData=g.mainData.shopIronGoldData
a.isShowRewardTip=true
a:readCommonQuickBuyData()
end end)
_R("game/modules/shop/ironGoldShop/IronGoldShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
IronGoldShopProxy=_RM"shop.ironGoldShop.IronGoldShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=IronGoldShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a.bt_quickBuy:setVisible(false)
a:check()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_IRON_GOLD_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_IRON_GOLD_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_IRON_GOLD_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_IRON_GOLD_REFRESH,a)
end
_B(_M,"dispose",1024) end)
_R("game/modules/shop/petShop/PetShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
PetShopProxy=_RM"shop.petShop.PetShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=PetShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.petShopBuyPanel end end)
_A("game/modules/shop/petShop/PetShopItemCell","game/modules/bingfu/shop/BingFuShopItemCell")
_R("game/modules/shop/petShop/PetShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
PetShopView=_RM"shop.petShop.PetShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=PetShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.petShopPanel end end)
_R("game/modules/shop/petShop/PetShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_PET
a.bindableData=g.mainData.shopPetData
a.isShowTip=true
a.isShowBuyTip=true
a.select=true
a:readQuickBuyData()
end end)
_R("game/modules/shop/petShop/PetShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
PetShopProxy=_RM"shop.petShop.PetShopProxy"
PetShopItemCell=_RM"shop.petShop.PetShopItemCell"
function ctor(a,b)
super.ctor(a,b)
a.proxy=PetShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_PET_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_PET_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_PET_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_PET_REFRESH,a)
end
_B(_M,"_initListView",4842)
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("PetShopItemCell")
if d~=nil then
return d
end
d=PetShopItemCell:new()
d:setCellType("PetShopItemCell")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
_B(_M,"_shopSelect",7914,"dispose",1024) end)
_R("game/modules/shop/renownShop/RenownShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
RenownShopProxy=_RM"shop.renownShop.RenownShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=RenownShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024,"showFinished",229)
function getName(a)return g.panelNameConst.renownShopBuyPanel end end)
_R("game/modules/shop/renownShop/RenownShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
RenownShopView=_RM"shop.renownShop.RenownShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=RenownShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"showFinished",2,"dispose",2076)
function getName(a)return g.panelNameConst.renownShopPanel end end)
_R("game/modules/shop/renownShop/RenownShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_RENOWN
a.bindableData=g.mainData.shopRenownData
a:readCommonQuickBuyData()
end end)
_R("game/modules/shop/renownShop/RenownShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
RenownShopProxy=_RM"shop.renownShop.RenownShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=RenownShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)a:init();end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_RENOWN_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_RENOWN_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_RENOWN_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_RENOWN_REFRESH,a)
end
_B(_M,"dispose",1024) end)
_R("game/modules/shop/shopEnter/ShopEnterCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ShopEnterProxy=_RM"shop.shopEnter.ShopEnterProxy"
function ctor(a)
super.ctor(a)
a.proxy=ShopEnterProxy:ins()
a:_initLayout()
end
function _addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_NEW_TIP,a._showTip,a)
regNotification(g.shopConst.NOTE_SHOP_FREE_SHOW,a._showRedTip,a)
end
function _removeNoter(a)
if hasNotification(g.shopConst.NOTE_SHOP_NEW_TIP,a)then
removeNotification(g.shopConst.NOTE_SHOP_NEW_TIP,a)
end
if hasNotification(g.shopConst.NOTE_SHOP_FREE_SHOW,a)then
removeNotification(g.shopConst.NOTE_SHOP_FREE_SHOW,a)
end
end
_B(_M,"clearData",779)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Shop_EnterCell")
a.img_bg=a.panel:getUIByName("Image_bg")
a.img_tip=a.panel:getUIByName("Image_tips_bg")
a.img_title=a.panel:getUIByName("Image_title")
a.lb_note=a.panel:getUIByName("Label_note")
a.img_icon=a.panel:getUIByName("Image_icon")
a.panel_note=a.panel:getUIByName("Panel_note")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
g.util.addLabelStroke(a.lb_note,ccc3(0,0,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:setAnchorPoint(ccp(0.5,0.5))
a.panel:setPosition(ccp(a:getSize().width/2,a:getSize().height/2))
end
function setData(a,b,c)
super.setData(a,b)
a:clearRedPoint()
a:removeArmature()
a.img_icon:setVisible(true)
a._data=b
if b.title_icon and b.title_icon~=""then
a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.title_icon))
end
if b.icon and b.icon~=""then
a.img_icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.icon))
else
a.img_icon:setVisible(false)
end
a:checkOpen()
a:checkRedPoint()
a:checkShowTip()
if a.open then
a:_addNoter()
end
end
function checkOpen(a)
a.panel_note:setVisible(true)
g.util:shader(a.img_bg,0,false)
g.util:shader(a.img_icon,0,false)
g.util:shader(a.img_title,0,false)
local b=g.shopManager:findDBShopConfigById(a._data.id).function_node_id
if b then
a.open=g.mainData.openSwitchData:isAlreadyOpen(b)
if a.open then
a.panel_note:setVisible(false)
a:addArmature()
else
a.lb_note:setText(g.databaseManager.openSwitchReader:preOpenDes(b))
g.util:shader(a.img_bg,1,false)
g.util:shader(a.img_icon,1,false)
g.util:shader(a.img_title,1,false)
end
else
a.open=true
a.panel_note:setVisible(false)
a:addArmature()
end
end
function _showTip(a,b)
local c=b.data.type
local d=b.data.isShow
if c==a._data.id then
a.img_tip:setVisible(d)
end
end
function _showRedTip(a,b)
local c=b.data.type
if c==a._data.id then
a:checkRedPoint()
end
end
function createArmature(a,b)
local c=CCArmature:create(b)
local d=c:getAnimation()
d:play(b,-1,-1,1)
return c
end
function addArmature(a)
a:removeArmature()
if a.armature==nil then
local b=a._data.effect
if b then
a.armature=a:createArmature(b)
a.img_icon:setVisible(false)
a.panel:addNode(a.armature)
a.armature:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
else
a.img_icon:setVisible(true)
end
end
end
function removeArmature(a)
if not tolua.isnull(a.armature)then
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
end
function createTabEvent(a)
local b={}
b["Panel_8"]=function(...)a:shopJump()end
return b
end
_B(_M,"createTabSound",1997)
function shopJump(a)
if a.open then
if a._data.shop_type==g.shopConst.SHOP_TYPE_2 then
g.linkTargetManager:linkById(a._data.shop_link_target_id)
else
g.moduleManager.open(g.panelNameConst.shopLinkPanel,{id=a._data.id})
end
a.proxy:setIsShowTipByShopType(a._data.id)
else
g.alertSuspend:showAlert(a.lb_note:getStringValue())
end
end
function createRedIcon(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
local c=ImageView:create()
c:setAnchorPoint(CCPoint(0,0));
c:loadTexture(b)
c:setPosition(ccp(a.panel:getSize().width-c:getSize().width-10,a.panel:getSize().height-c:getSize().height))
return c
end
function checkShowTip(a)
if not a.open then a.img_tip:setVisible(false)return end
a.img_tip:setVisible(a.proxy:getIsShowTipByShopType(a._data.id))
end
function checkRedPoint(a)
if not a.open then return end
local b=a:getShopDataById(a._data.id)
if b==nil then return end
local c=b:check()
if a.redIcon==nil and c then
a.redIcon=a:createRedIcon()
a.panel:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+20)
elseif a.redIcon and c==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
function clearRedPoint(a)
if a.redIcon then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
function getShopDataById(a,b)
if b==g.shopConst.SHOP_TYPE_ARENA then
return g.mainData.shopArenaData
elseif b==g.shopConst.SHOP_TYPE_SOUL then
return g.mainData.shopSoulData
elseif b==g.shopConst.SHOP_TYPE_TOWER then
return g.mainData.shopTowerData
elseif b==g.shopConst.SHOP_TYPE_GOLD then
return g.mainData.shopGoldData
elseif b==g.shopConst.SHOP_TYPE_CLAN then
return g.mainData.shopClanData
elseif b==g.shopConst.SHOP_TYPE_WORLDBOSS then
return g.mainData.shopWorldBossData
elseif b==g.shopConst.SHOP_TYPE_AWAKE then
return g.mainData.shopAwakeData
elseif b==g.shopConst.SHOP_TYPE_PET then
return g.mainData.shopPetData
elseif b==g.shopConst.SHOP_TYPE_HONOUR then
return g.mainData.shopHonourData
elseif b==g.shopConst.SHOP_TYPE_RENOWN then
return g.mainData.shopRenownData
elseif b==g.shopConst.SHOP_TYPE_CROSSBATTLE then
return g.mainData.shopCrossBattleData
elseif b==g.shopConst.SHOP_TYPE_GOD then
return g.mainData.shopGodData
elseif b==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
return g.mainData.shopGodAnimalData
elseif b==g.shopConst.SHOP_TYPE_BROCHURE then
return g.mainData.shopBrochureData
elseif b==g.shopConst.SHOP_TYPE_BINGFU then
return g.mainData.shopBingFuData
elseif b==g.shopConst.SHOP_TYPE_GEM then
return g.mainData.shopGemData
elseif b==g.shopConst.SHOP_TYPE_CLASSICSWAR then
return g.mainData.classicsWarShopData
elseif b==g.shopConst.SHOP_TYPE_EXCHANGE then
return g.mainData.shopExchangeData
elseif b==g.shopConst.SHOP_TYPE_FIRSTRIDE then
return g.mainData.shopFirstRideData
else
return nil
end
end
function getShopEffectById(a,b)
if b==g.shopConst.SHOP_TYPE_ARENA then
return"shangpinTX_shengwangrk"
elseif b==g.shopConst.SHOP_TYPE_SOUL then
return nil
elseif b==g.shopConst.SHOP_TYPE_TOWER then
return"shangpinTX_zhuangbeishd"
elseif b==g.shopConst.SHOP_TYPE_GOLD then
return"shangpinTX_putongrk"
elseif b==g.shopConst.SHOP_TYPE_CLAN then
return"shangpinTX_shilirukou"
elseif b==g.shopConst.SHOP_TYPE_WORLDBOSS then
return"shangpinTX_gongxun"
elseif b==g.shopConst.SHOP_TYPE_AWAKE then
return"shangpinTX_zhenbaoshd"
elseif b==g.shopConst.SHOP_TYPE_BOX then
return"shangpinTX_xingyunbx"
else
return nil
end
end
function dispose(a)
a:clearRedPoint()
a:removeArmature()
a:_removeNoter()
a._data=nil
a._isSclected=nil
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/shop/shopEnter/ShopEnterPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ShopEnterCell=_RM"shop.shopEnter.ShopEnterCell"
ShopEnterProxy=_RM"shop.shopEnter.ShopEnterProxy"
GOLDSHOPEFFECT="shop/shangpinTX_putongrk"
WORLDBOSSSHOPEFFECT="shop/shangpinTX_gongxun"
TOWERSHOPEFFECT="shop/shangpinTX_zhuangbeishd"
AWAKESHOPEFFECT="shop/shangpinTX_zhenbaoshd"
BOXSHOPEFFECT="shop/shangpinTX_xingyunbx"
CLANSHOPEFFECT="shop/shangpinTX_shilirukou"
ARENASHOPEFFECT="shop/shangpinTX_shengwangrk"
SOULSHOPEFFECT=""
RENOWNSHOPEFFECT="shop/shangdianTX_mingwang"
PETSHOPEFFECT="shop/shangdianTX_chongwu"
BIWUSHOPEFFECT="shop/biwushangdianTX_tubiao"
GODSHOPEFFECT="shop/shangdianTX_shenbing"
GEMSHOPEFFECT="shop/shangdianTX_shenqi"
EXCHANGEEFFECT="shop/shangdianTX_shenqi"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=ShopEnterProxy:ins()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function init(a)
g.assetManager:addSpriteFrameByName("shop")
a:_addNoter()
a:loadEffect()
a:_initLayout()
a:_initListView()
g.motionManager:popupItem(a.img_bg)
a:panelReady()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Shop_EnterBg")
a.listview=a.panel:getUIByName("ListView_show")
a.bt_close=a.panel:getUIByName("Button_back")
a.img_bg=a.panel:getUIByName("Image_bg")
a:addWidget(a.panel)
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
g.stat.sendStat(g.pointConst.POINT_SHOP_ENTER)
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,ShopEnterCell,236,10,3,284,15)
a._listViewAdapter:resetData(a.proxy:getShopEnterData())
a:_startMotion(a._listViewAdapter)
end
function loadEffect(a)
g.assetManager:loadRes(GOLDSHOPEFFECT)
g.assetManager:loadRes(WORLDBOSSSHOPEFFECT)
g.assetManager:loadRes(TOWERSHOPEFFECT)
g.assetManager:loadRes(AWAKESHOPEFFECT)
g.assetManager:loadRes(CLANSHOPEFFECT)
g.assetManager:loadRes(ARENASHOPEFFECT)
g.assetManager:loadRes(BOXSHOPEFFECT)
g.assetManager:loadRes(RENOWNSHOPEFFECT)
g.assetManager:loadRes(PETSHOPEFFECT)
g.assetManager:loadRes(BIWUSHOPEFFECT)
g.assetManager:loadRes(GODSHOPEFFECT)
g.assetManager:loadRes(GEMSHOPEFFECT)
g.assetManager:loadRes(EXCHANGEEFFECT)
end
function unloadEffect(a)
g.assetManager:removeRes(GOLDSHOPEFFECT)
g.assetManager:removeRes(WORLDBOSSSHOPEFFECT)
g.assetManager:removeRes(TOWERSHOPEFFECT)
g.assetManager:removeRes(AWAKESHOPEFFECT)
g.assetManager:removeRes(CLANSHOPEFFECT)
g.assetManager:removeRes(ARENASHOPEFFECT)
g.assetManager:removeRes(BOXSHOPEFFECT)
g.assetManager:removeRes(RENOWNSHOPEFFECT)
g.assetManager:removeRes(PETSHOPEFFECT)
g.assetManager:removeRes(BIWUSHOPEFFECT)
g.assetManager:removeRes(GODSHOPEFFECT)
g.assetManager:removeRes(GEMSHOPEFFECT)
g.assetManager:removeRes(EXCHANGEEFFECT)
end
_B(_M,"createTabEvent",2748,"createTabSound",1920)
function _addNoter(a)regNotification(g.shopConst.NOTE_SHOP_RED_POINT,a._update,a)end
_B(_M,"_removeNoter",2829)
function _update(a)a._listViewAdapter:resetData(a.proxy:getShopEnterData())end
function _startMotion(a,b)
b:setTouchMovedEnabled(false)
local function c()
b:setTouchMovedEnabled(true)
end
local d=b:getShowAllCell()
local e={}
for f,h in ipairs(d)do
table.insert(e,h.panel)
end
g.motionManager:showAndScaleToItemsByStep(e,c,5/60,0.75,6/60,1.02,2/60)
end
function dispose(a)
g.assetManager:removeSpriteFrameByName("shop")
a:unloadEffect()
a:_removeNoter()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.shopEnterPanel end end)
_R("game/modules/shop/shopEnter/ShopEnterProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",1867,"ctor",1016)
function essentialData(a)
return{
g.mainData.userdata,g.mainData.legionData,g.mainData.rebelData,g.mainData.fiendData,
g.mainData.arenaData,g.mainData.bagData,g.mainData.dotaData,
g.mainData.shopArenaData,g.mainData.shopSoulData,
g.mainData.shopTowerData,g.mainData.shopGoldData,
g.mainData.shopWorldBossData,g.mainData.shopClanData,g.mainData.shopAwakeData,g.mainData.shopSteryData,g.mainData.shopRenownData,
g.mainData.shopPetData,g.mainData.shopHonourData,g.mainData.shopCrossBattleData,g.mainData.shopSoloData,g.mainData.shopGodData,
g.mainData.shopGodAnimalData,g.mainData.shopHeroLegendData,g.mainData.shopBrochureData,g.mainData.shopGemData,g.mainData.shopBingFuData,
g.mainData.shopNationalWarData,g.mainData.shopExchangeData,g.mainData.shopIronGoldData,
g.mainData.shopFirstRideData
}
end
function getShopEnterData(a)
local b=g.shopManager:getShopEnterData()
local c={}
for d,e in ipairs(b)do
if a.limitBtnCheckFuns[e.id]then
if a.limitBtnCheckFuns[e.id]()==true then
table.insert(c,e)
end
else
table.insert(c,e)
end
end
return c
end
function initLimitShopOpenFuns(a)
a.limitBtnCheckFuns={}
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_STERY]=function()
return g.mainData.shopSteryData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_RENOWN]=function()
return g.mainData.shopRenownData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_PET]=function()
return g.mainData.shopPetData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_HONOUR]=function()
return g.mainData.shopHonourData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_CROSSBATTLE]=function()
return g.mainData.shopCrossBattleData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_SOLO]=function()
return g.mainData.shopSoloData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_GOD]=function()
return g.mainData.shopGodData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_BINGFU]=function()
return g.mainData.shopBingFuData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_GOD_ANIMAL]=function()
return g.mainData.shopGodAnimalData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_HERO_LEGEND]=function()
return g.mainData.shopHeroLegendData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_GEM]=function()
return g.mainData.shopGemData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_CLASSICSWAR]=function()
return g.mainData.classicsWarShopData:isOpen()
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_UNIFYWORLD]=function()
return g.mainData.shopUnifyWorldData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_FIRSTRIDE]=function()
return g.mainData.firstRideData:isFunctionOpen()and g.mainData.shopFirstRideData:checkShopIsOpen()
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_SOARINGCOPY]=function()
return g.mainData.soaringCopyData:checkIsOpen()
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_DEVILCOPY]=function()
return g.mainData.devilCopyData:checkIsOpen()
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER]=function()
return not g.mainData.userdata.cross_guild_close
end
end
function getIsShowTipByShopType(a,b)
if b==g.shopConst.SHOP_TYPE_SOUL then
return g.mainData.shopSoulData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_AWAKE then
return g.mainData.shopAwakeData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_PET then
return g.mainData.shopPetData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_GOLD then
return g.mainData.shopGoldData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_ARENA then
return g.mainData.shopArenaData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_CLAN then
return g.mainData.shopClanData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_TOWER then
return g.mainData.shopTowerData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_RENOWN then
return g.mainData.shopRenownData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_HONOUR then
return g.mainData.shopHonourData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_SOLO then
return g.mainData.shopSoloData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_CROSSBATTLE then
return g.mainData.shopCrossBattleData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_GOD then
return g.mainData.shopGodData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
return g.mainData.shopGodAnimalData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_BROCHURE then
return g.mainData.shopBrochureData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_BINGFU then
return g.mainData.shopBrochureData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_GEM then
return g.mainData.shopGemData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_EXCHANGE then
return g.mainData.shopExchangeData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_FIRSTRIDE then
return g.mainData.shopFirstRideData.isAutoRefresh
elseif b==g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER then
return g.mainData.shopClanCrossServerData.isAutoRefresh
end
return false
end
function setIsShowTipByShopType(a,b)
if b==g.shopConst.SHOP_TYPE_SOUL then
g.mainData.shopSoulData.isAutoRefresh=false
elseif b==g.shopConst.SHOP_TYPE_AWAKE then
g.mainData.shopAwakeData.isAutoRefresh=false
elseif b==g.shopConst.SHOP_TYPE_PET then
g.mainData.shopPetData.isAutoRefresh=false
elseif b==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
g.mainData.shopGodAnimalData.isAutoRefresh=false
elseif b==g.shopConst.SHOP_TYPE_BROCHURE then
g.mainData.shopBrochureData.isAutoRefresh=false
elseif b==g.shopConst.SHOP_TYPE_BINGFU then
g.mainData.shopBrochureData.isAutoRefresh=false
elseif b==g.shopConst.SHOP_TYPE_GEM then
g.mainData.shopGemData.isAutoRefresh=false
elseif b==g.shopConst.SHOP_TYPE_FIRSTRIDE then
g.mainData.shopFirstRideData.isAutoRefresh=false
end
end end)
_R("game/modules/shop/shopLink/ShopLinkPanel",function(...) module(...,_SU"BasePanel",_PS)
PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
ShopLinkProxy=_RM"shop.shopLink.ShopLinkProxy"
ShopPageCell=_RM"shop.shopLink.ShopPageCell"
function ctor(a,b,c)
super.ctor(a,b,c)
if c then a._id=c.id or 2 else a._id=2 end
a.proxy=ShopLinkProxy:ins()
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function init(a)
a:_addNoter()
a:_initLayout()
a:_initListView()
a:playShopSound()
g.uiEffectUtil:delayDoCallback(a,1,function()a:panelReady()a:setMoveEnd()end)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Shop_Page")
a.listview=a.panel:getUIByName("ListView_page")
a.bt_left=a.panel:getUIByName("Button_leftPage")
a.bt_right=a.panel:getUIByName("Button_rightPage")
a:addWidget(a.panel)
g.util:adapterNodePosition(a.listview)
end
function setMoveEnd(a)
local function b()
local b=a._pageNavigator:getCurrentPage()
local c=a.proxy:getShopIdByPage(b)
if c==a._id then return end
a:removeShopSound()
a:playShopSound()
end
a._listViewAdapter:regCb(b,nil)
end
function _addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_PAGE_CLOSE,a.close,a)
regNotification(g.shopConst.NOTE_STERY_CLOSE,a._change,a)
end
function _removeNoter(a)
if hasNotification(g.shopConst.NOTE_SHOP_PAGE_CLOSE,a)then
removeNotification(g.shopConst.NOTE_SHOP_PAGE_CLOSE,a)
end
if hasNotification(g.shopConst.NOTE_STERY_CLOSE,a)then
removeNotification(g.shopConst.NOTE_STERY_CLOSE,a)
end
end
function _initListView(a)
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.bt_left,a.bt_right,nil,nil,g.soundConst.SOUND_CHANGE_PAGE_BTN)
local b=1136
if g.layerManager.is_need_selfAdaptation_bg then
b=b*g.layerManager.selfAdaptation_scaleX
a.listview:setPositionX(-(b-1136)/2)
a.listview:setSize(CCSize(b,a.listview:getSize().height))
end
a._listViewAdapter=ListViewWithPageNavigatorAdapter:new()
a._listViewAdapter:regInfo(a.listview,a._pageNavigator,1,ShopPageCell,b)
a._listViewAdapter:setTouchMovedEnabled(false)
a._listViewAdapter:setDataAndJumpToIndex(a.proxy:getOpenShopTb(),a.proxy:jumpToIndexByShopId(a._id))
end
function playShopSound(a)
local b=a._pageNavigator:getCurrentPage()
a._id=a.proxy:getShopIdByPage(b)
local c=g.shopManager:findDBShopConfigById(a._id).sound_id
if(c)then
a.soundId=AudioEngine.playEffectByID(c)
end
end
_B(_M,"removeShopSound",2585)
function _change(a)
if a._id==g.shopConst.SHOP_TYPE_STERY then
a:close()
else
a._listViewAdapter:setDataAndJumpToIndex(a.proxy:getOpenShopTb(),a.proxy:jumpToIndexByShopId(a._id))
end
end
function dispose(a)
a:removeShopSound()
a:_removeNoter()
a._listViewAdapter:dispose()
a._listViewAdapter=nil
a._pageNavigator=nil
a._id=nil
super.dispose(a)
end
function getName(a)return g.panelNameConst.shopLinkPanel end end)
_R("game/modules/shop/shopLink/ShopLinkProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",1867,"ctor",1016)
function essentialData(a)
return{
g.mainData.userdata,g.mainData.legionData,g.mainData.rebelData,g.mainData.fiendData,
g.mainData.arenaData,g.mainData.bagData,g.mainData.dotaData,
g.mainData.shopArenaData,g.mainData.shopSoulData,
g.mainData.shopTowerData,g.mainData.shopGoldData,g.mainData.shopGemData,
g.mainData.shopWorldBossData,g.mainData.shopClanData,g.mainData.shopAwakeData,g.mainData.shopSteryData,g.mainData.shopExchangeData,
g.mainData.shopUnifyWorldData,
g.mainData.shopFirstRideData,
}
end
function getOpenShopData(a)
local b={}
local c=g.databaseManager.shopConfigReader:getAllShopConfig()
for d,e in pairs(c)do
if e.shop_type==g.shopConst.SHOP_TYPE_1 then
if a.limitBtnCheckFuns[d]then
if a.limitBtnCheckFuns[d]()then
table.insert(b,e)
end
else
if e.function_node_id then
if g.mainData.openSwitchData:isAlreadyOpen(e.function_node_id)then
table.insert(b,e)
end
else
table.insert(b,e)
end
end
end
end
table.sort(b,function(a,b)
if a.sort_id~=b.sort_id then
return a.sort_id<b.sort_id
end
end)
return b
end
function initLimitShopOpenFuns(a)
a.limitBtnCheckFuns={}
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_STERY]=function()
return g.mainData.shopSteryData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_CLASSICSWAR]=function()
return g.mainData.classicsWarShopData:isOpen()
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_UNIFYWORLD]=function()
return g.mainData.shopUnifyWorldData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_FIRSTRIDE]=function()
return g.mainData.shopFirstRideData.open
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_DEVILCOPY]=function()
return g.mainData.devilCopyData:checkIsOpen()
end
a.limitBtnCheckFuns[g.shopConst.SHOP_TYPE_SOARINGCOPY]=function()
return g.mainData.soaringCopyData:checkIsOpen()
end
end
function getOpenShopTb(a)
local b={}
for c,d in ipairs(a:getOpenShopData())do
table.insert(b,d.id)
end
return b
end
function jumpToIndexByShopId(a,b)
for c,d in ipairs(a:getOpenShopData())do
if b==d.id then
return c
end
end
return 1
end
function getShopIdByPage(a,b)return a:getOpenShopTb()[b]end end)
_R("game/modules/shop/shopLink/ShopPageCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ArenaShopView=_RM"shop.arenaShop.ArenaShopView"
TowerShopView=_RM"shop.towerShop.TowerShopView"
AwakeShopView=_RM"shop.awakeShop.AwakeShopView"
ClanShopView=_RM"shop.clanShop.ClanShopView"
ClanCrossServerShopView=_RM"shop.clanCrossServerShop.ClanCrossServerShopView"
GoldShopView=_RM"shop.goldShop.GoldShopView"
SoulShopView=_RM"shop.soulShop.SoulShopView"
WorldBossShopView=_RM"shop.worldBossShop.WorldBossShopView"
SteryShopView=_RM"shop.steryShop.SteryShopView"
RenownShopView=_RM"shop.renownShop.RenownShopView"
PetShopView=_RM"shop.petShop.PetShopView"
HonourShopView=_RM"shop.honourShop.HonourShopView"
SoloShopView=_RM"shop.soloShop.SoloShopView"
CrossBattleShopView=_RM"shop.crossBattleShop.CrossBattleShopView"
GodShopView=_RM"shop.godShop.GodShopView"
GodAnimalShopView=_RM"shop.godAnimalShop.GodAnimalShopView"
HeroLegendShopView=_RM"shop.heroLegendShop.HeroLegendShopView"
BrochureShopView=_RM"brochure.shop.BrochureShopView"
GemShopView=_RM"shop.gemShop.GemShopView"
BingFuShopView=_RM"bingfu.shop.BingFuShopView"
ClassicsWarShopView=_RM"shop.classicsWarShop.ClassicsWarShopView"
DevilCopyShopView=_RM"devilCopy.shop.DevilCopyShopView"
NationalWarShopView=_RM"nationalWar.shop.NationalWarShopView"
ExchangeShopView=_RM"shop.exchangeShop.ExchangeShopView"
UnifyWorldShopView=_RM"shop.unifyWorldShop.UnifyWorldShopView"
FirstRideShopView=_RM"shop.firstRideShop.FirstRideShopView"
SoaringCopyShopView=_RM"soaringCopy.shop.SoaringCopyShopView"
IronGoldShopView=_RM"shop.ironGoldShop.IronGoldShopView"
_B(_M,"ctor",223)
function setData(a,b,c)
super.setData(a,b)
a._data=b
a:_initShop()
g.util:performWithDelay(a,function()a.panel:listViewDelay()end,0.3)
end
function _initShop(a)
if a.panel==nil then
a.panel=a:createShopPanelById(a._data)
a:addChild(a.panel)
local b=1136
if g.layerManager.is_need_selfAdaptation_bg then
b=b*g.layerManager.selfAdaptation_scaleX
a.panel:setPositionX((b-1136)/2)
end
a:setSize(CCSize(b,a.panel:getContentSize().height))
g.util:adapterNodePosition(a.panel,true)
else
a.panel:dispose()
a.panel:removeFromParentAndCleanup(true)
a.panel=nil
a:_initShop()
end
end
function createShopPanelById(a,b)
if b==g.shopConst.SHOP_TYPE_ARENA then
return ArenaShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_SOUL then
return SoulShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_TOWER then
return TowerShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_GOLD then
return GoldShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_CLAN then
return ClanShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_CLAN_CROSS_SERVER then
return ClanCrossServerShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_WORLDBOSS then
return WorldBossShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_AWAKE then
return AwakeShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_STERY then
return SteryShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_RENOWN then
return RenownShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_PET then
return PetShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_HONOUR then
return HonourShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_SOLO then
return SoloShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_CROSSBATTLE then
return CrossBattleShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_GOD then
return GodShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
return GodAnimalShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_HERO_LEGEND then
return HeroLegendShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_BROCHURE then
return BrochureShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_GEM then
return GemShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_BINGFU then
return BingFuShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_CLASSICSWAR then
return ClassicsWarShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_DEVILCOPY then
return DevilCopyShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_NATIONALWAR then
return NationalWarShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_EXCHANGE then
return ExchangeShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_UNIFYWORLD then
return UnifyWorldShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_FIRSTRIDE then
return FirstRideShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_SOARINGCOPY then
return SoaringCopyShopView:new({closeCb=function()a:closeCb()end})
elseif b==g.shopConst.SHOP_TYPE_IRON_GOLD then
return IronGoldShopView:new({closeCb=function()a:closeCb()end})
else
return nil
end
end
function closeCb(a,b)sendNotification(g.shopConst.NOTE_SHOP_PAGE_CLOSE)end
_B(_M,"dispose",2076) end)
_R("game/modules/shop/soloShop/SoloShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
SoloShopProxy=_RM"shop.soloShop.SoloShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=SoloShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024,"showFinished",229)
function getName(a)return g.panelNameConst.soloShopBuyPanel end end)
_R("game/modules/shop/soloShop/SoloShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
SoloShopView=_RM"shop.soloShop.SoloShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=SoloShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"showFinished",2,"dispose",2076)
function getName(a)return g.panelNameConst.soloShopPanel end end)
_R("game/modules/shop/soloShop/SoloShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_SOLO
a.bindableData=g.mainData.shopSoloData
a:readCommonQuickBuyData()
end end)
_R("game/modules/shop/soloShop/SoloShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
SoloShopProxy=_RM"shop.soloShop.SoloShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=SoloShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)a:init();end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_SOLO_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_SOLO_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_SOLO_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_SOLO_REFRESH,a)
end
_B(_M,"dispose",1024) end)
_R("game/modules/shop/soulShop/SoulShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
SoulShopProxy=_RM"shop.soulShop.SoulShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=SoulShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.soulShopBuyPanel end end)
_A("game/modules/shop/soulShop/SoulShopItemCell","game/modules/bingfu/shop/BingFuShopItemCell")
_R("game/modules/shop/soulShop/SoulShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
SoulShopView=_RM"shop.soulShop.SoulShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=SoulShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.soulShopPanel end end)
_R("game/modules/shop/soulShop/SoulShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_SOUL
a.bindableData=g.mainData.shopSoulData
a.isShowTip=true
a.isShowBuyTip=true
a.select=true
a:readQuickBuyData()
end end)
_R("game/modules/shop/soulShop/SoulShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
SoulShopProxy=_RM"shop.soulShop.SoulShopProxy"
SoulShopItemCell=_RM"shop.soulShop.SoulShopItemCell"
function ctor(a,b)
super.ctor(a,b)
a.proxy=SoulShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
g.stat.sendStat(g.pointConst.POINT_SHOP_SOUL)
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_SOUL_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_SOUL_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_SOUL_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_SOUL_REFRESH,a)
end
_B(_M,"_initListView",4842)
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("SoulShopItemCell")
if d~=nil then
return d
end
d=SoulShopItemCell:new()
d:setCellType("SoulShopItemCell")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
_B(_M,"_shopSelect",7914,"dispose",1024) end)
_R("game/modules/shop/steryShop/SteryShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
SteryShopProxy=_RM"shop.steryShop.SteryShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=SteryShopProxy:ins()
a:_addNoter()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
function _addNoter(a)
regNotification(g.shopConst.NOTE_STERY_CLOSE,a.close,a)
super._addNoter(a)
end
function _removeNoter(a)
if hasNotification(g.shopConst.NOTE_STERY_CLOSE,a)then
removeNotification(g.shopConst.NOTE_STERY_CLOSE,a)
end
super._removeNoter(a)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.steryShopBuyPanel end end)
_R("game/modules/shop/steryShop/SteryShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
SteryShopView=_RM"shop.steryShop.SteryShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=SteryShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
a:_addNoter()
end
function showFinished(a)
if a.panel.proxy.bindableData.open==false then
g.tipsManager:showTextTips(lang("zyl_shop_1"))
a:_closePanel()
end
end
function _addNoter(a)regNotification(g.shopConst.NOTE_STERY_CLOSE,a._closePanel,a)end
function _removeNoter(a)
if hasNotification(g.shopConst.NOTE_STERY_CLOSE,a)then
removeNotification(g.shopConst.NOTE_STERY_CLOSE,a)
end
end
function _closePanel(a)print("SteryShopPanel close")a:close()end
function dispose(a)
a:_removeNoter()
a.panel:dispose()
a.panel=nil
super.dispose(a)
end
function getName(a)return g.panelNameConst.steryShopPanel end end)
_R("game/modules/shop/steryShop/SteryShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_STERY
a.isShowBuyTip=true
a.bindableData=g.mainData.shopSteryData
end
_B(_M,"getGoodItemsByType",4808)
function isForever(a)return g.mainData.shopSteryData:isForever()end
function getOpenTimes(a)return g.mainData.shopSteryData.open_time or 0 end
_B(_M,"randomItems",1585,"randomFun",5077) end)
_R("game/modules/shop/steryShop/SteryShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
SteryShopProxy=_RM"shop.steryShop.SteryShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.countryFlag1=true
a.countryFlag2=true
a.countryFlag3=true
a.countryFlag4=true
a.proxy=SteryShopProxy:ins()
a:_initShopConfig()
a:check()
a.proxy:checkDataAvialable(function(...)
a:checkIsOpen()
end)
end
function checkIsOpen(a)
if a.proxy.bindableData.open==false then
return
end
a:_initLayout()
a:init()
a:_initLastTimer()
end
function _initLastTimer(a)
local b=a.proxy:isForever()
if b then
a.lb_timeExist:setVisible(false)
a.lb_noteExist:setVisible(false)
else
a.lb_timeExist:setVisible(true)
a.lb_noteExist:setVisible(true)
a:_initCloseTime()
end
end
function _initCloseTime(a)
if a._timeCloseLblAdapter then return end
a._timeCloseLblAdapter=LessTimeLabelAdapter:new()
a._timeCloseLblAdapter:regInfo(a.lb_timeExist,a._lessTimerChangeFunc,a,a._lessTimerCloseComplete,a)
a._timeCloseLblAdapter:setLessTime(a:getCloseLessTime())
end
_B(_M,"_lessTimerCloseComplete",2057)
function getCloseLessTime(a)
local b=g.timeManager:getServerTime()
local c=a.proxy:getOpenTimes()+a._shopConfig.exist_time-b
if c>0 then
return c
else
return 0
end
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_STERY_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_STERY_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
if hasNotification(g.shopConst.NOTE_SHOP_STERY_BUY,a)then
removeNotification(g.shopConst.NOTE_SHOP_STERY_BUY,a)
end
if hasNotification(g.shopConst.NOTE_SHOP_STERY_REFRESH,a)then
removeNotification(g.shopConst.NOTE_SHOP_STERY_REFRESH,a)
end
end
function _initLayout(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_Shop_Panel_mystery")
a.bt_refresh=a.panel:getUIByName("Button_refresh")
a.bt_country1=a.panel:getUIByName("Button_wei")
a.bt_country2=a.panel:getUIByName("Button_shu")
a.bt_country3=a.panel:getUIByName("Button_wu")
a.bt_country4=a.panel:getUIByName("Button_qun")
a.img_mainBg=a.panel:getUIByName("Image_mainBg")
a.img_title=a.panel:getUIByName("Image_word_title")
a.lb_note=a.panel:getUIByName("Label_note")
a.lb_time=a.panel:getUIByName("Label_time")
a.img_coin2=a.panel:getUIByName("Image_coin")
a.lb_refreshCoinNum=a.panel:getUIByName("Label_refresh_coin_num")
a.panel_refresh=a.panel:getUIByName("Panel_refresh")
a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")
a.lb_noteExist=a.panel:getUIByName("Label_note_exist")
a.lb_timeExist=a.panel:getUIByName("Label_time_exist")
a.listview_country1=a.panel:getUIByName("ListView_reward")
a.listview_country2=a.panel:getUIByName("ListView_purple")
a.listview_country3=a.panel:getUIByName("ListView_orange")
a.listview_country4=a.panel:getUIByName("ListView_show")
a.lb_max_times=a.panel:getUIByName("Label_remain_num")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a.bt_country1:setTag(g.shopConst.COUNTRY_1)
a.bt_country2:setTag(g.shopConst.COUNTRY_2)
a.bt_country3:setTag(g.shopConst.COUNTRY_3)
a.bt_country4:setTag(g.shopConst.COUNTRY_4)
a:addChild(a.panel)
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_initRefresh",7102)
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)
if a.nextGuide then a:nextGuide()end
sendNotification(g.shopConst.NOTE_SHOP_RED_POINT)
a._close()
end
b["Button_refresh"]=function(...)a:_refreshList()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.bt_country1]=function()a:onBtnCallback(g.shopConst.COUNTRY_1)end
b[a.bt_country2]=function()a:onBtnCallback(g.shopConst.COUNTRY_2)end
b[a.bt_country3]=function()a:onBtnCallback(g.shopConst.COUNTRY_3)end
b[a.bt_country4]=function()a:onBtnCallback(g.shopConst.COUNTRY_4)end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_country1)
a.listview_country1:setVisible(true)
a.listview_country2:setVisible(false)
a.listview_country3:setVisible(false)
a.listview_country4:setVisible(false)
end
function listViewDelay(a)
a._listViewAdapterCountry1:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_1))
a.countryFlag1=false
a:_startMotion(a._listViewAdapterCountry1,0.06)
end
function _initListView(a)
a._listViewAdapterCountry1=ListViewWithBaseCellAdapter:new()
a._listViewAdapterCountry1:regUI(a.listview_country1,nil,121,2,2,472,0)
a._listViewAdapterCountry1:regCellCreater(a.cellCreater1,a)
a._listViewAdapterCountry2=ListViewWithBaseCellAdapter:new()
a._listViewAdapterCountry2:regUI(a.listview_country2,nil,121,2,2,472,0)
a._listViewAdapterCountry2:regCellCreater(a.cellCreater2,a)
a._listViewAdapterCountry3=ListViewWithBaseCellAdapter:new()
a._listViewAdapterCountry3:regUI(a.listview_country3,nil,121,2,2,472,0)
a._listViewAdapterCountry3:regCellCreater(a.cellCreater3,a)
a._listViewAdapterCountry4=ListViewWithBaseCellAdapter:new()
a._listViewAdapterCountry4:regUI(a.listview_country4,nil,121,2,2,472,0)
a._listViewAdapterCountry4:regCellCreater(a.cellCreater4,a)
end
function cellCreater1(a,b,c)
local d=a._listViewAdapterCountry1:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater2(a,b,c)
local d=a._listViewAdapterCountry2:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater3(a,b,c)
local d=a._listViewAdapterCountry3:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function cellCreater4(a,b,c)
local d=a._listViewAdapterCountry4:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
function onBtnCallback(a,b)
if a.countryFlag1==true and b==g.shopConst.COUNTRY_1 then
a.countryFlag1=false
a._listViewAdapterCountry1:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_1))
a:_startMotion(a._listViewAdapterCountry1)
elseif a.countryFlag2==true and b==g.shopConst.COUNTRY_2 then
a.countryFlag2=false
a._listViewAdapterCountry2:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_2))
a:_startMotion(a._listViewAdapterCountry2)
elseif a.countryFlag3==true and b==g.shopConst.COUNTRY_3 then
a.countryFlag3=false
a._listViewAdapterCountry3:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_3))
a:_startMotion(a._listViewAdapterCountry3)
elseif a.countryFlag4==true and b==g.shopConst.COUNTRY_4 then
a.countryFlag4=false
a._listViewAdapterCountry4:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_4))
a:_startMotion(a._listViewAdapterCountry4)
end
a.listview_country1:setVisible(false)
a.listview_country2:setVisible(false)
a.listview_country3:setVisible(false)
a.listview_country4:setVisible(false)
if b==g.shopConst.COUNTRY_1 then
a.listview_country1:setVisible(true)
elseif b==g.shopConst.COUNTRY_2 then
a.listview_country2:setVisible(true)
elseif b==g.shopConst.COUNTRY_3 then
a.listview_country3:setVisible(true)
elseif b==g.shopConst.COUNTRY_4 then
a.listview_country4:setVisible(true)
end
end
function _refresh(a,b)
local c=b.data.refreshType
local d=b.data.type
if c=="auto"then
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
elseif c=="ok"then
if d==g.shopConst.SHOP_REFRESH_TYPE_MONEY then
g.spendManager:spendByInfo(a.coin_type,a.currentGold)
elseif d==g.shopConst.SHOP_REFRESH_TYPE_ITEM then
a._isCheckItem=true
end
end
AudioEngine.playEffectByID(g.soundConst.SOUND_CHANGE_PAGE_BTN)
a.countryFlag1=true
a.countryFlag2=true
a.countryFlag3=true
a.countryFlag4=true
local e=a.tabButtons.currentBtn:getTag()
if e==g.shopConst.COUNTRY_1 then
a.countryFlag1=false
a._listViewAdapterCountry1:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_1))
a:_startMotion(a._listViewAdapterCountry1)
elseif e==g.shopConst.COUNTRY_2 then
a.countryFlag2=false
a._listViewAdapterCountry2:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_2))
a:_startMotion(a._listViewAdapterCountry2)
elseif e==g.shopConst.COUNTRY_3 then
a.countryFlag3=false
a._listViewAdapterCountry3:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_3))
a:_startMotion(a._listViewAdapterCountry3)
elseif e==g.shopConst.COUNTRY_4 then
a.countryFlag4=false
a._listViewAdapterCountry4:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_4))
a:_startMotion(a._listViewAdapterCountry4)
end
a:_updateHasNum()
end
function listview_update(a)
a._listViewAdapterCountry1:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_1))
a._listViewAdapterCountry2:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_2))
a._listViewAdapterCountry3:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_3))
a._listViewAdapterCountry4:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_4))
end
function _shopSelect(a,b)
a.currentSelect=b
a.proxy.currentItem=a.currentSelect
if a.currentSelect.dbShopItem.ware_type==0 then
a.proxy:shopBuy(a.currentSelect.dbShopItemId,a.currentSelect.dbShopItemId,1,0)
else
local c=function()
a.proxy:shopBuy(a.currentSelect.gid,a.currentSelect.dbShopItemId,1)
end
a:checkGoldMoney(a.currentSelect,1,c)
end
end
function _buy(a,b)
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
local c=b.data.buyNum
local d=b.data.ret
if d=="auto"or d=="check"then
g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))
return
end
local e={a.currentSelect.rewardFormat[1],a.currentSelect.rewardFormat[2],a.currentSelect.rewardFormat[3]*c}
if a.currentSelect.dbShopItem.ware_type==1 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
elseif a.currentSelect.dbShopItem.ware_type==0 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
end
g.rewardListInfoManager:showInfo({e},nil,g.rewardListInfoManager.xinxianying)
g.rewardManager:addRewardByFixSingleData(e,false)
local f=a.tabButtons.currentBtn:getTag()
local h={}
if a.currentSelect.rewardFormat[1]~=g.priceTypeConst.ITEM and a.currentSelect.rewardFormat[1]~=g.priceTypeConst.HERO then
local i=a.tabButtons.currentBtn:getTag()
if i==g.shopConst.COUNTRY_1 then
a._listViewAdapterCountry1:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_1))
elseif i==g.shopConst.COUNTRY_2 then
a._listViewAdapterCountry2:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_2))
elseif i==g.shopConst.COUNTRY_3 then
a._listViewAdapterCountry3:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_3))
elseif i==g.shopConst.COUNTRY_4 then
a._listViewAdapterCountry4:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_4))
end
end
a:checkRedPoint()
end
function dispose(a)
super.dispose(a)
a.proxy=nil
a.countryFlag1=nil
a.countryFlag2=nil
a.countryFlag3=nil
a.countryFlag4=nil
if a._listViewAdapterCountry1 then
a._listViewAdapterCountry1:dispose()
a._listViewAdapterCountry1=nil
end
if a._listViewAdapterCountry2 then
a._listViewAdapterCountry2:dispose()
a._listViewAdapterCountry2=nil
end
if a._listViewAdapterCountry3 then
a._listViewAdapterCountry3:dispose()
a._listViewAdapterCountry3=nil
end
if a._listViewAdapterCountry4 then
a._listViewAdapterCountry4:dispose()
a._listViewAdapterCountry4=nil
end
if a._timeCloseLblAdapter then
a._timeCloseLblAdapter:dispose()
a._timeCloseLblAdapter=nil
end
end end)
_R("game/modules/shop/steryShop/steryOpen/SteryShopOpenBtn",function(...) module(...,_SU"BaseUI",_PS)
SteryShopProxy=_RM"shop.steryShop.SteryShopProxy"
Button=_RU"Button"
_B(_M,"createInstance",239)
function ctor(a,b)
a._refreshCb=b
a.proxy=SteryShopProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)a:initlayout()a:addNoter()end
function addNoter(a)regNotification(g.shopConst.NOTE_STERY_OPEN,a.open,a)end
function removeNoter(a)
if hasNotification(g.shopConst.NOTE_STERY_OPEN,a)then
removeNotification(g.shopConst.NOTE_STERY_OPEN,a)
end
end
function initlayout(a)
local b=g.resPathConst.PublicSource.."button/public_button_mystery.png"
local c={b,b,""}
a.btn=Button:new{title="",onClick=nil,bgs=c,}
a:addChild(a.btn)
a.btn:setAnchorPoint(CCPoint(0.5,0.5))
a.btn:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
a.btn:setScale(0.9)
g.util:shader(a.btn,1,false,true)
else
local d=false
if c==TOUCH_EVENT_ENDED then
a:btnFunc()
d=true
elseif c==TOUCH_EVENT_CANCELED then
d=true
end
if d and a.btn then
a.btn:setScale(1)
g.util:shader(a.btn,0)
end
end
end)
a.btn:setVisible(a:checkBtnShow())
if a._refreshCb then
a._refreshCb()
end
end
function open(a)
if not a.btn then return end
a.btn:setVisible(a:checkBtnShow())
if a._refreshCb then
a._refreshCb()
end
end
_B(_M,"checkBtnShow",671,"isBtnShow",1898)
function btnFunc(a)
AudioEngine.playEffectByID(2)
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_STERY)
end
function dispose(a)
a:removeNoter()
if a.btn then
a.btn:removeFromParentAndCleanup(true)
a.btn=nil
end
a.proxy=nil
super.dispose(a)
end end)
_R("game/modules/shop/steryShop/steryOpen/SteryShopOpenCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223,"setData",2506)
function createIcon(a,b)
if a.icon==nil then
a.icon=g.priceIconFactory:createIconByTable(b.rewardFormat,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a:addChild(a.icon)
a:setSize(a.icon:getSize())
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:createIcon(b)
end
end
_B(_M,"dispose",224) end)
_R("game/modules/shop/steryShop/steryOpen/SteryShopOpenPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SteryShopOpenCell=_RM"shop.steryShop.steryOpen.SteryShopOpenCell"
SteryShopProxy=_RM"shop.steryShop.SteryShopProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a._callBack=c.cb
g.mainData.shopSteryData:resetState()
a.proxy=SteryShopProxy:ins()
a.proxy:checkDataAvialable(function(...)
g.mainData.shopSteryData:getSteryData(
function()
a:_init()
end
)
end)
end
function _init(a)
a:_initLayout()
a:_initListView()
a:_initHeroBg()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Shop_mysteryShop")
a:addWidget(a.panel)
a.listview=a.panel:getUIByName("ListView_9")
a.panel_pic=a.panel:getUIByName("Panel_picture")
a.lb_note=a.panel:getUIByName("Label_jiesuo")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
AudioEngine.playEffectByID(g.soundConst.SOUND_ENVELOPE_OPEN_FLASH)
g.util.addLabelStroke(a.lb_note,ccc3(0,0,0))
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,SteryShopOpenCell,100,20,0,100,0)
a._listViewAdapter:resetData(a.proxy:randomItems())
end
function _initHeroBg(a)
a:clearPic()
if a.heroArmature==nil then
a.heroArmature=g.spineSpriteManager:getLihuiOffsetSprite(1501)
a.panel_pic:addChild(a.heroArmature)
end
end
_B(_M,"clearPic",3199)
function createTabEvent(a)
local b={}
b["Button_go"]=function(...)
g.moduleManager.close(g.panelNameConst.copySweepPanel)
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_STERY)
a._callBack=nil
a:close()
end
return b
end
_B(_M,"createTabSound",1950)
function close(a)
if a._callBack then
a._callBack()
end
super.close(a)
end
function dispose(a)a:clearPic()super.dispose(a)end
function getName(a)return g.panelNameConst.steryShopOpenPanel end end)
_R("game/modules/shop/towerShop/TowerShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
TowerShopProxy=_RM"shop.towerShop.TowerShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=TowerShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.towerShopBuyPanel end end)
_R("game/modules/shop/towerShop/TowerShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
TowerShopView=_RM"shop.towerShop.TowerShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=TowerShopView:new({closeCb=function()a:close()sendNotification(g.noteConst.TOWER_SHOP_CLOSE)end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.towerShopPanel end end)
_R("game/modules/shop/towerShop/TowerShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_TOWER
a.bindableData=g.mainData.shopTowerData
a.isShowRewardTip=true
a:readCommonQuickBuyData()
end
_B(_M,"getGoodItemsByType",4808) end)
_R("game/modules/shop/towerShop/TowerShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
TowerShopProxy=_RM"shop.towerShop.TowerShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.armFlag1=true
a.armFlag2=true
a.proxy=TowerShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
g.stat.sendStat(g.pointConst.POINT_SHOP_TOWER)
a.proxy:checkDataAvialable(function(...)
a:init()
a:regGuide()
end)
end
_B(_M,"_addNoter",4059,"_removeNoter",3170)
function _initLayout(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_Shop_Panel_equip")
a.bt_refresh=a.panel:getUIByName("Button_refresh")
a.bt_shop=a.panel:getUIByName("Button_shop")
a.bt_reward=a.panel:getUIByName("Button_reward")
a.bt_arm1=a.panel:getUIByName("Button_purple")
a.bt_arm2=a.panel:getUIByName("Button_orange")
a.img_mainBg=a.panel:getUIByName("Image_mainBg")
a.img_title=a.panel:getUIByName("Image_word_title")
a.lb_note=a.panel:getUIByName("Label_note")
a.lb_time=a.panel:getUIByName("Label_time")
a.img_coin2=a.panel:getUIByName("Image_coin")
a.lb_refreshCoinNum=a.panel:getUIByName("Label_refresh_coin_num")
a.panel_refresh=a.panel:getUIByName("Panel_refresh")
a.panel_refreshCost=a.panel:getUIByName("Panel_refreshCost")
a.listview=a.panel:getUIByName("ListView_show")
a.listview_reward=a.panel:getUIByName("ListView_reward")
a.listview_purple=a.panel:getUIByName("ListView_purple")
a.listview_orange=a.panel:getUIByName("ListView_orange")
a.lb_max_times=a.panel:getUIByName("Label_remain_num")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a.bt_shop:setTag(g.shopConst.BT_SHOP)
a.bt_reward:setTag(g.shopConst.BT_REWARD)
a.bt_arm1:setTag(g.shopConst.BT_ARM1)
a.bt_arm2:setTag(g.shopConst.BT_ARM2)
a:addChild(a.panel)
a.bt_refresh:setTitleText("")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initButtonQuickBuy()
end
_B(_M,"_initRefresh",7102,"createTabEvent",6834,"createTabSound",5101)
function _initButtons(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.bt_shop]=function()a:onBtnCallback(g.shopConst.BT_SHOP)end
b[a.bt_reward]=function()
a:onBtnCallback(g.shopConst.BT_REWARD)
if a.redRewardIcon then
a.redRewardIcon:removeFromParentAndCleanup(true)
a.redRewardIcon=nil
end
a.proxy.bindableData:ignoreRewardRed()
a.proxy.bindableData:checkRedPoint()
if a.nextGuide then a:nextGuide()end
end
b[a.bt_arm1]=function()a:onBtnCallback(g.shopConst.BT_ARM1)end
b[a.bt_arm2]=function()a:onBtnCallback(g.shopConst.BT_ARM2)end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_shop)
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
a.listview_purple:setVisible(false)
a.listview_orange:setVisible(false)
end
_B(_M,"listViewDelay",4035,"onBtnCallback",8219,"_initListView",7790,"cellCreater1",5484,"cellCreater2",5487,"cellCreater3",5485,"cellCreater4",5486)
function listview_update(a)
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst.GOODSITEM))
a._listViewAdapterArm1:resetData(a.proxy:getGoodItemsByType(g.shopConst.PURPLEITEM))
a._listViewAdapterArm2:resetData(a.proxy:getGoodItemsByType(g.shopConst.ORANGEITEM))
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
local b=a.tabButtons.currentBtn:getTag()
if b==g.shopConst.BT_SHOP then
a:_startMotion(a._listViewAdapter)
elseif b==g.shopConst.BT_REWARD then
a:_startMotion(a._listViewAdapterReward)
elseif b==g.shopConst.BT_ARM1 then
a:_startMotion(a._listViewAdapterArm1)
elseif b==g.shopConst.BT_ARM2 then
a:_startMotion(a._listViewAdapterArm2)
end
end
_B(_M,"_refresh",7291,"_buy",8259)
function dispose(a)
a:unregGuide()
super.dispose(a)
a.proxy=nil
a.armFlag1=nil
a.armFlag2=nil
if a._listViewAdapterArm1 then
a._listViewAdapterArm1:dispose()
a._listViewAdapterArm1=nil
end
if a._listViewAdapterArm2 then
a._listViewAdapterArm2:dispose()
a._listViewAdapterArm2=nil
end
end
function getGuideName(a)return"TowerShopPanel"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local c=a.bt_reward
a:_guideLogic(c)
elseif b.subFlag==1 then
local d=a.button_back
a:_guideLogic(d,true)
elseif b.subFlag==3 then
local e=g.databaseManager.currentConfigReader:getShopRewardTipsLevel()
if g.mainData.userdata.level>=e then
g.guideManager:jump(a._guideDto)
else
a:openRewardTip(true)
a:nextGuide()
end
return
end
end
_B(_M,"_guideLogic",7722,"guideClear",108) end)
_R("game/modules/shop/unifyWorldShop/UnifyWorldShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
UnifyWorldShopProxy=_RM"shop.unifyWorldShop.UnifyWorldShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=UnifyWorldShopProxy:ins()
a:_addNoter()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"_addNoter",2368,"_removeNoter",3596,"dispose",1024)
function getName(a)return g.panelNameConst.unifyWorldShopBuyPanel end end)
_R("game/modules/shop/unifyWorldShop/UnifyWorldShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
UnifyWorldShopProxy=_RM"shop.unifyWorldShop.UnifyWorldShopProxy"
UnifyWorldShopView=_RM"shop.unifyWorldShop.UnifyWorldShopView"
function ctor(a,b)
super.ctor(a,b)
a.proxy=UnifyWorldShopProxy:ins()
a.proxy:checkDataAvialable(function(...)
a.panel=UnifyWorldShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
a:_addNoter()
end)
end
_B(_M,"showFinished",3477)
function _addNoter(a)regNotification(g.shopConst.NOTE_UNIFYWORLD_CLOSE,a._closePanel,a)end
function _removeNoter(a)
if hasNotification(g.shopConst.NOTE_UNIFYWORLD_CLOSE,a)then
removeNotification(g.shopConst.NOTE_UNIFYWORLD_CLOSE,a)
end
end
_B(_M,"_closePanel",143,"dispose",3442)
function getName(a)return g.panelNameConst.unifyWorldShopPanel end end)
_R("game/modules/shop/unifyWorldShop/UnifyWorldShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_UNIFYWORLD
a.isShowBuyTip=true
a.bindableData=g.mainData.shopUnifyWorldData
end
_B(_M,"getGoodItemsByType",4808,"isForever",6,"getOpenTimes",924,"randomItems",1585,"randomFun",5077) end)
_R("game/modules/shop/unifyWorldShop/UnifyWorldShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
UnifyWorldShopProxy=_RM"shop.unifyWorldShop.UnifyWorldShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=UnifyWorldShopProxy:ins()
a:_initShopConfig()
a:check()
a.proxy:checkDataAvialable(function(...)
a:checkIsOpen()
end)
end
_B(_M,"checkIsOpen",3987,"_initButtons",2,"checkRedPoint",2,"_initLastTimer",5380,"_initCloseTime",4446,"_lessTimerCloseComplete",2801)
function getCloseLessTime(a)
local b=g.timeManager:getServerTime()
local c,d=g.mainData.unifyWorldData:getShopOpenTime()
if d-b>0 then
return d-b
end
local e=g.mainData.unifyWorldData:shopEndTime()-b
if e>0 then
return e
else
return 0
end
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_UNIFYWORLD_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_UNIFYWORLD_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
if hasNotification(g.shopConst.NOTE_UNIFYWORLD_BUY,a)then
removeNotification(g.shopConst.NOTE_UNIFYWORLD_BUY,a)
end
if hasNotification(g.shopConst.NOTE_UNIFYWORLD_REFRESH,a)then
removeNotification(g.shopConst.NOTE_UNIFYWORLD_REFRESH,a)
end
end
_B(_M,"_initLayout",7794,"_initRefresh",2)
function _initRefreshTime(a)
local b=g.timeManager:getServerTime()
local c,d=g.mainData.unifyWorldData:getShopOpenTime()
if d-b>0 then
a.lb_note:setText(lang("translate_3052"))
else
a.lb_note:setText(lang("ui_3986"))
end
a._timeCloseLblAdapter:setLessTime(a:getCloseLessTime())
end
_B(_M,"createTabEvent",5458,"createTabSound",3337,"_initListView",4841,"cellCreater",5484,"_refresh",7370,"listview_update",3292,"_shopSelect",7457,"_buy",7854,"dispose",5093) end)
_R("game/modules/shop/worldBossShop/WorldBossProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_WORLDBOSS
a.bindableData=g.mainData.shopWorldBossData
end end)
_R("game/modules/shop/worldBossShop/WorldBossShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
WorldBossProxy=_RM"shop.worldBossShop.WorldBossProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=WorldBossProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024)
function getName(a)return g.panelNameConst.worldBossShopBuyPanel end end)
_R("game/modules/shop/worldBossShop/WorldBossShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
WorldBossShopView=_RM"shop.worldBossShop.WorldBossShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=WorldBossShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"dispose",2076)
function getName(a)return g.panelNameConst.worldBossShopPanel end end)
_R("game/modules/shop/worldBossShop/WorldBossShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
WorldBossProxy=_RM"shop.worldBossShop.WorldBossProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=WorldBossProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
g.stat.sendStat(g.pointConst.POINT_SHOP_WORLDBOSS)
a.proxy:checkDataAvialable(function(...)a:init()end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_WORLDBOSS_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_WORLDBOSS_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_WORLDBOSS_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_WORLDBOSS_REFRESH,a)
end
_B(_M,"dispose",1024) end)
