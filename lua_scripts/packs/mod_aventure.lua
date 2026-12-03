local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RC=_P.rc local _RU=_P.ru
_R("game/modules/aventure/AventureAnswerCell",function(...) module(...,_SU"BaseListViewCell",_PS)_data=nil _index=nil _lb_size=nil
function dispose(a)
a._data=nil
a._index=nil
a._lb_size=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a:setTouchEnabled(false)
a._panel=g.baseJsonUI:new("UI_explore_answer")
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getSize()
a:setSize(b)
a:addChild(a._panel)
a._lb_answer=a._panel:getUIByName("Label_answer")
g.util.addLabelStroke(a._lb_answer,ccc3(0x1f,0x22,0x22))
a._btn_check=a._panel:getUIByName("CheckBox_1")
end
function setData(a,b,c)
super.setData(a,b,c)
a._index=c
a._data=b
a:updateCell(b)
end
function updateCell(a)
if not a._data then
return
end
a._lb_answer:setText(a._data)
end
function setSelected(a)a._btn_check:setSelectedState(true)end
function cancelSelected(a)a._btn_check:setSelectedState(false)end
_B(_M,"createTabSound",533) end)
_R("game/modules/aventure/AventureAppearPanel",function(...) module(...,_SU"BasePanel",_PS)
AventureProxy=_RM"aventure.AventureProxy"
HeroSpineSprite=require("game.sprite.spineSprite.HeroSpineSprite")
AventureCell=_RM"aventure.AventureCell"
UIEffectUtil=_RU"UIEffectUtil"
_proxy=nil
_spineSp=nil
_title_path_table=nil
_close_call_back=nil
_is_play_action=nil
_aventure_icon=nil
_is_click_close=nil
function dispose(a)
a._proxy=nil
if a._spineSp then
a._spineSp:dispose()
a._spineSp=nil
end
if a._aventure_icon then
a._aventure_icon:dispose()
end
a._aventure_icon=nil
a._title_path_table=nil
a._is_click_close=nil
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_CLOSE_AVENTURE_APPEAR,a)end
function ctor(a,b,c)
super.ctor(a)
a._is_play_action=c["play_action"]
a._close_call_back=c["close_call_back"]
a._icon_to_pos=c["icon_to_pos"]
a._aventure_data=c["aventure_data"]
a:dataReady()
a:addNoter()
end
function addNoter(a)regNotification(g.noteConst.NOTE_CLOSE_AVENTURE_APPEAR,a.closeHandler,a)end
function dataReady(a)
a:initLayout()
a:updateLayout()
if a._is_play_action then
if a._aventure_icon then
a._aventure_icon:setVisible(false)
end
local b=function()
local b=CCArray:create()
b:addObject(CCDelayTime:create(1))
b:addObject(CCCallFunc:create(function()
a:closeHandler()
end))
a:runAction(CCSequence:create(b))
end
a:playOpenAction(b)
else
a:setOutSideClose(true,true)
end
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_explore_qiyu")
a:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel_icon=a._panel:getUIByName("Panel_icon")
a._img_bg=a._panel:getUIByName("Image_bg")
end
function updateLayout(a)
if not a._aventure_data then
return
end
if a._aventure_icon then
a._aventure_icon:dispose()
a._aventure_icon:removeFromParentAndCleanup(true)
end
local b=ccp(a._panel_icon:getPosition())
a._aventure_icon=AventureCell:new()
a._aventure_icon:setData(a._aventure_data)
a._aventure_icon:setTimeLabelVisible(false)
a._aventure_icon:setPosition(b)
a._panel:addChild(a._aventure_icon)
end
function playOpenAction(a,b)
UIEffectUtil:playArmatureOnce("qiyuTX_bao",nil,ccp(0,0),1,a._img_bg,1)
local c=CCArray:create()
a._img_bg:setVisible(false)
c:addObject(CCDelayTime:create(0.08))
c:addObject(CCCallFunc:create(function()
a._img_bg:setVisible(true)
a._img_bg:setScale(0.2)
end))
c:addObject(CCScaleTo:create(0.2,1.2))
c:addObject(CCScaleTo:create(0.1,1))
c:addObject(CCCallFunc:create(function()
a:playIconShowAction(b)
end))
a._img_bg:runAction(CCSequence:create(c))
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_HERO_STAR_SKILL)
end
function playIconShowAction(a,b)
if a._aventure_icon then
a._aventure_icon:setScale(0.2)
a._aventure_icon:setVisible(true)
local c=CCArray:create()
c:addObject(CCScaleTo:create(0.2,1.2))
c:addObject(CCScaleTo:create(0.1,1))
c:addObject(CCCallFunc:create(function()
if b then
b()
end
end))
a._aventure_icon:runAction(CCSequence:create(c))
AudioEngine.playEffectByID(g.soundConst.SOUND_DOTA_CELL_SHOW)
end
end
function playIconHideAction(a,b)
if a._aventure_icon then
local c=CCArray:create()
if a._icon_to_pos then
c:addObject(CCMoveTo:create(0.3,a._icon_to_pos))
end
c:addObject(CCScaleTo:create(0.3,0.57))
local d=CCSpawn:create(c)
local e=CCCallFunc:create(function()
if b then
b()
end
end)
local f=CCArray:create()
f:addObject(d)
f:addObject(e)
a._aventure_icon:runAction(CCSequence:create(f))
else
if b then
b()
end
end
end
function playCloseAction(a,b)
local c=CCArray:create()
c:addObject(CCScaleTo:create(0.1,0.25))
c:addObject(CCFadeOut:create(0.1))
a._img_bg:runAction(CCSpawn:create(c))
a:playIconHideAction(b)
end
function clickOutSideHandler(a)
if a._is_click_close then
return
end
a._is_click_close=true
a:closeHandler()
end
function closeHandler(a)
local b=function()
if a._close_call_back then
a._close_call_back()
end
a:close()
sendNotification(g.noteConst.NOTE_DISCOVER_START_MOVE)
end
if a._is_play_action then
a:playCloseAction(b)
else
b()
end
end
function close(a)super.close(a)end
_B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.aventureAppearPanel end
_B(_M,"backPanel",219) end)
_R("game/modules/aventure/AventureAttackUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
AventureProxy=_RM"aventure.AventureProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
VipGiftCell=_RM"vip.VipGiftCell"
_proxy=nil
_timer=nil
_left_time=nil
_imgs_reward=nil
_lbs_reward=nil
_data=nil
function addNoter(a)regNotification(g.noteConst.NOTE_DISCOVER_ATTACK,a.updateFinishLayer,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_DISCOVER_ATTACK,a)end
function dispose(a)
a._left_time=nil
a._data=nil
a:removeNoter()
a._imgs_reward=nil
a._lbs_reward=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:removeLihui()
if a._panel and a._panel:getParent()then
a._panel:removeFromParentAndCleanup(true)
end
a._panel=nil
super.dispose(a)
end
_B(_M,"removeLihui",3191,"ctor",2389,"dataReady",813)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_explore_aventure1")
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_times_name=a._panel:getUIByName("Label_energy_1")
a._lb_times_name:setText(string.format("%s:",lang("challenge_times")))
g.util.addLabelStroke(a._lb_times_name,ccc3(0x1f,0x22,0x22))
a._btn_battle=a._panel:getUIByName("Button_battle")
a._btn_battle:setTitleText(lang("challenge"))
a._btn_battle:enableTitleStroke(ccc3(0x9a,0x25,0x17),1,true)
a._btn_battle:setTitleOffsetPosition(ccp(15,3))
a._btn_success=a._panel:getUIByName("Button_success")
a._btn_success:setTitleText(lang("challenge_success"))
a._btn_success:enableTitleStroke(ccc3(0x9a,0x25,0x17),1,true)
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_times=a._panel:getUIByName("Label_energy")
a._lb_dialog=a._panel:getUIByName("Label_des")
g.util.addLabelStroke(a._lb_name,ccc3(0x53,0x24,0x1b))
g.util.addLabelStroke(a._lb_dialog,ccc3(0x60,0x29,0x29))
g.util.addLabelStroke(a._lb_times,ccc3(0x1f,0x22,0x22))
a._img_hero=a._panel:getUIByName("Image_hero")
local b=a._panel:getUIByName("Image_17")
local c=a._panel:getUIByName("Image_18")
a._imgs_reward={b,c}
local d=a._panel:getUIByName("Label_exp")
local e=a._panel:getUIByName("Label_copper")
g.util.addLabelStroke(d,ccc3(0x26,0x17,0x17))
g.util.addLabelStroke(e,ccc3(0x1f,0x22,0x22))
a._lbs_reward={d,e}
a._list_view=a._panel:getUIByName("ListView_1")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,VipGiftCell,80,10)
a._panel_fight=a._panel:getUIByName("Panel_fight")
end
_B(_M,"resetData",1231)
function udpateLayout(a)
local b=a._data["aventure_id"]
local c=g.databaseManager.discoverAventureReader:getDiscoverAventureById(b)
local d=c["name"]
a._lb_name:setText(d)
local e=c["des"]
a._lb_dialog:setText(e)
a._img_hero:setVisible(false)
a:removeLihui()
local f=c["lh_id"]
if f then
local h=ccp(a._img_hero:getPosition())
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(f)
a._lihui_sprite:setPosition(h)
a._panel:addChild(a._lihui_sprite)
end
local i=g.mainData.userdata.level
local j=c["normal_player_reward"]
local k=j*i
a._lbs_reward[1]:setText(tostring(k))
local l=c["normal_copper_base"]
local m=c["normal_copper_reward"]
local n=l+m*i
a._lbs_reward[2]:setText(tostring(n))
local o=a._proxy:getRewardListShowData(b)
if a._list_adapter then
a._list_adapter:resetData(o)
end
a:updateFinishLayer()
end
function updateFinishLayer(a)
local b=a._data["aventure_id"]
local c=g.databaseManager.discoverAventureReader:getDiscoverAventureById(b)
local d=c["fight_num"]
local e=a._data["va_fight_num"]or 0
a._lb_times:setText(d-e)
local f=false
local h=true
if a._data["finish"]then
a._panel_fight:setVisible(false)
a._btn_success:setVisible(true)
g.util:shader(a._btn_success,1)
else
a._panel_fight:setVisible(true)
a._btn_success:setVisible(false)
end
end
function attackHandler(a)a._proxy:attackAventure(a._data)end
function createTabEvent(a)
local b={}
b["Button_battle"]=function(...)a:attackHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_battle"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
return b
end end)
_R("game/modules/aventure/AventureBoxBuyPanel",function(...) module(...,_SU"BasePanel",_PS)
AventureProxy=_RM"aventure.AventureProxy"
_B(_M,"ctor",7239)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_world_team_buyNum")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_num=a._panel:getUIByName("Label_num")
a._lb_cost=a._panel:getUIByName("Label_cost")
a._panel:getUIByName("Label_content2"):setText(string.format(lang("world_team_15"),a._left_buy_num))
local b=a._panel:getUIByName("Label_content1")
b:setText(lang("translate_1446"))
a._panel:getUIByName("Button_confirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function updateBuyNum(a,b)
a._buy_num=b
if a._buy_num>a._left_buy_num then
a._buy_num=a._left_buy_num
end
if a._buy_num<0 then
a._buy_num=0
end
local c=0
local d=a._have_buy
local e=d+1
local f=e+a._buy_num-1
local h=a._aventure_reader["reward_price"]
for i=e,f do
c=c+h[i][2]
end
a._all_cost=c
local j=g.mainData.userdata:getGoldRecharge()
if a._all_cost>j then
a._lb_cost:setColor(ccc3(0xff,0x1e,0x1e))
else
a._lb_cost:setColor(ccc3(0xff,0xf8,0xd0))
end
a._lb_num:setText(a._buy_num)
a._lb_cost:setText(a._all_cost)
end
function onButtonConfirm(a)
if a._buy_num>0 then
a._proxy:sendOpenBoxAventure(a._data,a._buy_num,a._all_cost,function()
a:close()
end)
end
end
_B(_M,"onButtonChangeNum",1250,"onButtonCancel",143,"createEventTable",6926,"createTabSound",4876)
function getName(a)return g.panelNameConst.aventureBoxBuyPanel end end)
_R("game/modules/aventure/AventureBoxQuickBuyPanel",function(...) module(...,_SU"BasePanel",_PS)
AventureProxy=_RM"aventure.AventureProxy"
_B(_M,"ctor",7239)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_explore_aventure3_quickPanel")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_num=a._panel:getUIByName("Label_num")
a._lb_cost=a._panel:getUIByName("Label_cost")
a._panel:getUIByName("Label_content2"):setText(string.format(lang("world_team_15"),a._left_buy_num))
local b=a._panel:getUIByName("Label_content1")
local c=a._proxy:getAvailableAventure(3)
a.numOfBox=#c
b:setText(string.format(lang("translate_1733"),a.numOfBox))
a._panel:getUIByName("Button_confirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
function updateBuyNum(a,b)
a._buy_num=b
if a._buy_num>a._left_buy_num then
a._buy_num=a._left_buy_num
end
if a._buy_num<0 then
a._buy_num=0
end
local c=0
local d=a._have_buy
local e=d+1
local f=e+a._buy_num-1
local h=a._aventure_reader["reward_price"]
for i=e,f do
c=c+h[i][2]
end
a._all_cost=c
local j=g.mainData.userdata:getGoldRecharge()
if a._all_cost>j then
a._lb_cost:setColor(ccc3(0xff,0x1e,0x1e))
else
a._lb_cost:setColor(ccc3(0xff,0xf8,0xd0))
end
a._lb_num:setText(a._buy_num)
a._lb_cost:setText(a._all_cost*a.numOfBox)
end
function onButtonConfirm(a)
if a._buy_num>0 then
local b={}
b["position"]=1
b["times"]=a._buy_num
a._proxy:quickFinishAventure(a._data,b)
end
end
_B(_M,"onButtonChangeNum",1250,"onButtonCancel",143,"createEventTable",6926,"createTabSound",4876)
function getName(a)return g.panelNameConst.aventureBoxQuickBuyPanel end end)
_R("game/modules/aventure/AventureBoxUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
AventureProxy=_RM"aventure.AventureProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
VipGiftCell=_RM"vip.VipGiftCell"
UIEffectUtil=_RU"UIEffectUtil"
_proxy=nil
_timer=nil
_left_time=nil
_data=nil
_lst_send_success=nil
_is_play_effect=nil
function addNoter(a)
regNotification(g.noteConst.NOTE_AVENTURE_FINISH,a.receiveFinishNoter,a)
regNotification(g.noteConst.NOTE_CLOSE_GAIN_PANEL,a.receiveCloseGainPanel,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_AVENTURE_FINISH,a)
removeNotification(g.noteConst.NOTE_CLOSE_GAIN_PANEL,a)
end
function dispose(a)
a._left_time=nil
a:removeNoter()
a._data=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
if a._panel and a._panel:getParent()then
a._panel:removeFromParentAndCleanup(true)
end
a._panel=nil
a._lst_send_success=nil
a._is_play_effect=nil
a:removeRes()
super.dispose(a)
end
function removeRes(a)
g.assetManager:removeRes("common/xingyunbx_changtai_huang_up")
g.assetManager:removeRes("common/xingyunbx_dakai_D")
end
function loadRes(a)
g.assetManager:loadRes("common/xingyunbx_changtai_huang_up")
g.assetManager:loadRes("common/xingyunbx_dakai_D")
end
_B(_M,"ctor",2389)
function dataReady(a)
a:loadRes()
a:initLayout()
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_explore_aventure2")
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_dialog=a._panel:getUIByName("Label_dialog")
g.util.addLabelStroke(a._lb_name,ccc3(0x53,0x24,0x1b))
g.util.addLabelStroke(a._lb_dialog,ccc3(0x60,0x29,0x29))
a._list_view=a._panel:getUIByName("ListView_1")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,VipGiftCell,80,10)
local b=a._panel:getUIByName("Panel_box2")
UIEffectUtil:playArmature("xingyunbx_changtai_huang_up",nil,ccp(0,0),1,b)
a.quickOpenBtn=a._panel:getUIByName("Button_quickopen")
a._panel_box=a._panel:getUIByName("Panel_box")
a._img_gold=a._panel:getUIByName("Image_gold")
a._lb_cost=a._panel:getUIByName("Label_gold")
a._lb_free=a._panel:getUIByName("Label_mianfei")
a._img_black=a._panel:getUIByName("Image_black")
a._img_box_tip=a._panel:getUIByName("Image_box")
a._img_box_pos=ccp(a._img_box_tip:getPosition())
a._img_black:setVisible(false)
end
_B(_M,"resetData",1231)
function udpateLayout(a)
local b=a._data["aventure_id"]
local c=g.databaseManager.discoverAventureReader:getDiscoverAventureById(b)
local d=c["name"]
a._lb_name:setText(d)
local e=c["des"]
a._lb_dialog:setText(e)
local f=a._proxy:getRewardListShowData(b)
if a._list_adapter then
a._list_adapter:resetData(f)
end
a:updateBox()
end
function updateBox(a)
a._is_play_effect=nil
a._lst_send_success=true
a._buy_times=a._data["buy_times"]or 0
a._buy_position=a._data["buy_position"]or{}
local b=a._data["aventure_id"]
local c=g.databaseManager.discoverAventureReader:getAventureBoxNumber(b)
a._img_box_tip:setPosition(a._img_box_pos)
a._img_box_tip:stopAllActions()
if a._buy_times>=c then
a._panel_box:setVisible(false)
else
a:playBoxRewardTip()
a._panel_box:setVisible(true)
local d=g.databaseManager.discoverAventureReader:getDiscoverAventureById(b)
local e=a._buy_times+1
if a._buy_times<=0 then
a._img_gold:setVisible(false)
a._lb_cost:setText("")
a._lb_free:setText(lang("raffle_free"))
else
a._img_gold:setVisible(true)
local f=d["reward_price"]
local h=f[e]
a._lb_cost:setText(h[2])
a._lb_free:setText("")
end
end
if a._buy_times>0 then
a.quickOpenBtn:setVisible(false)
else
a.quickOpenBtn:setVisible(true)
end
end
_B(_M,"playBoxRewardTip",6444)
function receiveFinishNoter(a,b)
local c=b["data"]
if c and c["items"]then
local d=c["items"]
local e=function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
if a.aventurePanel then
a.aventurePanel:setIsPlayEffect()
end
end
local f=ccp(g.config.fixSize.width/2,g.config.fixSize.height/2)
UIEffectUtil:playArmatureOnce("xingyunbx_dakai_D",nil,f,1,a._panel,3,e)
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_XINGONGNENGKAIQI)
if a.aventurePanel then
a.aventurePanel:setIsPlayEffect(true)
end
a._img_black:setVisible(true)
end
a:updateBox()
end
function receiveCloseGainPanel(a)a._img_black:setVisible(false)end
function openBoxHandler(a,b)
g.moduleManager.open(g.panelNameConst.aventureBoxBuyPanel,a._data)
end
function quickOpenHandler(a)
local b=g.mainData.userdata
local c=b.currentConfig.discover_aventure_autoanswer
if b.level>=c[1]or b.vip>=c[2]then
g.moduleManager.open(g.panelNameConst.aventureBoxQuickBuyPanel,a._data)
else
g.alertSuspend:showAlert(string.format(lang("translate_1731"),c[1],c[2]))
end
end
function createTabEvent(a)
local b={}
b["Panel_box"]=function()a:openBoxHandler(1)end
b["Button_quickopen"]=function(...)a:quickOpenHandler()end
return b
end
function createTabSound(a)
local b={}
b["Panel_box"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quickopen"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/aventure/AventureBusinessQuickItem",function(...) module(...,_SU"BaseListViewCell",_PS)
AventureProxy=_RM("aventure.AventureProxy"):ins()
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_explore_aventure4_quickItem")
a:addChild(a.panel)
a.itemImg=a.panel:getUIByName("Image_item")
a.buyBtn=a.panel:getUIByName("Button_buy")
a.priceBeforeImg=a.panel:getUIByName("Image_before")
a.priceBeforeLab=a.panel:getUIByName("Label_price_before")
a.priceImg=a.panel:getUIByName("Image_now")
a.priceLab=a.panel:getUIByName("Label_price")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
local d=a.data["aventure_id"]
local e=g.databaseManager.discoverAventureReader:getDiscoverAventureById(d)
local f=e["shop_price"]
local h=g.priceIconFactory:getPriceIconPath(f[1][1])
a.priceImg:loadTexture(h)
a.priceLab:setText(tostring(f[1][2]))
local i=e["shop_price_before"]
local j=g.priceIconFactory:getPriceIconPath(i[1][1])
a.priceBeforeImg:loadTexture(j)
a.priceBeforeLab:setText(tostring(i[1][2]))
a.itemIcon=g.priceIconFactory:createIconByTable(e["shop_good"][1],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a.itemImg:addChild(a.itemIcon)
a.itemIcon:setPosition(ccp(-50,-50))
a:updateFinishLayer()
end
function updateFinishLayer(a)
if a.data["finish"]then
a.buyBtn:setTouchEnabled(false)
g.util:shader(a.buyBtn,1)
else
a.buyBtn:setTouchEnabled(true)
g.util:shader(a.buyBtn,0)
end
end
_B(_M,"createTabSound",1924)
function createEventTable(a)
local b={}
b["Button_buy"]=
function()
AventureProxy:finishAventure(a.data,{})
end
return b
end
_B(_M,"clearData",3079,"dispose",3080) end)
_R("game/modules/aventure/AventureBusinessQuickPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
AventureProxy=_RM("aventure.AventureProxy"):ins()
AventureBusinessQuickItem=_RM"aventure.AventureBusinessQuickItem"
heroGoldTaskData=g.mainData.heroGoldTaskData
_B(_M,"ctor",4520)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_explore_aventure4_quickPanel")
a:addWidget(a.panel)
a.titleLab=a.panel:getUIByName("Label_title")
a.buyBtn=a.panel:getUIByName("Button_buyall")
local b=a.panel:getUIByName("ListView_quickbuy")
b:setDirection(1)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.mainLVA=ListViewWithBaseCellAdapter:new()
a.mainLVA:regUI(b,AventureBusinessQuickItem,150,5,1,570)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setDataToUI(a)
local b=a.AventureProxy:getAvailableAventure(4)
a.mainLVA:resetData(b)
a.aventureList=b
end
function resetData(a)a.mainLVA:resetData(a.aventureList)end
function createTabSound(a)
local b={}
b["Button_buyall"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_buyall"]=function()
local b=AventureProxy:getQuickBusinessCost(a.aventureList[1],{})
if b then
function callback(...)
AventureProxy:quickFinishAventure(a.aventureList[1],{})
end
g.alertManager:showAlert(string.format(lang("translate_1732"),b[1][2]),callback,lang("friend_18"))
end
end
return b
end
function getName(a)return g.panelNameConst.aventureBusinessQuickPanel end
function regNote(a)regNotification(g.noteConst.NOTE_AVENTURE_FINISH,a.resetData,a)end
_B(_M,"removeNote",847,"loadRes",2,"removeRes",2,"clear",3560) end)
_R("game/modules/aventure/AventureBusinessUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
AventureProxy=_RM"aventure.AventureProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
VipGiftCell=_RM"vip.VipGiftCell"
_proxy=nil
_left_time=nil
_timer=nil
_data=nil
_B(_M,"addNoter",1443,"removeNoter",847,"dispose",5995,"removeLihui",3191,"ctor",2389,"dataReady",813)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_explore_aventure4")
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_buy=a._panel:getUIByName("Button_buy")
a._btn_buy:setTitleText(lang("buy"))
a._btn_buy:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a._btn_buy:setTitleOffsetPosition(ccp(0,3))
a.quickBuyBtn=a._panel:getUIByName("Button_quickbuy")
a._img_before_icon=a._panel:getUIByName("Image_before")
a._lb_before_buy=a._panel:getUIByName("Label_price_before")
a._img_buy_icon=a._panel:getUIByName("Image_icon")
a._lb_buy=a._panel:getUIByName("Label_price")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_dialog=a._panel:getUIByName("Label_dialog")
a._img_hero=a._panel:getUIByName("Image_hero")
a._list_view=a._panel:getUIByName("ListView_1")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,VipGiftCell,100,5,3,100,0)
g.util.addLabelStroke(a._lb_name,ccc3(0x53,0x24,0x1b))
g.util.addLabelStroke(a._lb_dialog,ccc3(0x60,0x29,0x29))
g.util.addLabelStroke(a._lb_before_buy,ccc3(0x1f,0x22,0x22))
g.util.addLabelStroke(a._lb_buy,ccc3(0x60,0x29,0x29))
a._btn_buy:enableTitleStroke(ccc3(0x9a,0x25,0x17),1,true)
end
_B(_M,"resetData",1231)
function udpateLayout(a)
local b=a._data["aventure_id"]
local c=g.databaseManager.discoverAventureReader:getDiscoverAventureById(b)
local d=c["name"]
a._lb_name:setText(d)
local e=c["des"]
a._lb_dialog:setText(e)
a._img_hero:setVisible(false)
a:removeLihui()
local f=c["lh_id"]
if f then
local h=ccp(a._img_hero:getPosition())
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(f)
a._lihui_sprite:setPosition(h)
a._panel:addChild(a._lihui_sprite)
end
local i=c["shop_price"]
local j=g.priceIconFactory:getPriceIconPath(i[1][1])
a._img_buy_icon:loadTexture(j)
a._lb_buy:setText(tostring(i[1][2]))
local k=c["shop_price_before"]
local l=g.priceIconFactory:getPriceIconPath(k[1][1])
a._img_before_icon:loadTexture(l)
a._lb_before_buy:setText(tostring(k[1][2]))
local m=a._proxy:getRewardListShowData(b)
if a._list_adapter then
a._list_adapter:resetData(m)
end
a:updateFinishLayer()
end
function updateFinishLayer(a)
if a._data["finish"]then
a._btn_buy:setTouchEnabled(false)
g.util:shader(a._btn_buy,1)
a.quickBuyBtn:setVisible(false)
else
a._btn_buy:setTouchEnabled(true)
g.util:shader(a._btn_buy,0)
a.quickBuyBtn:setVisible(true)
end
end
function quickBuyHandler(a)
local b=g.mainData.userdata
local c=b.currentConfig.discover_aventure_autoanswer
if b.level>=c[1]or b.vip>=c[2]then
g.moduleManager.open(g.panelNameConst.aventureBusinessQuickPanel,a._data)
else
g.alertSuspend:showAlert(string.format(lang("translate_1731"),c[1],c[2]))
end
end
function buyHandler(a)a._proxy:finishAventure(a._data,{})end
function createTabEvent(a)
local b={}
b["Button_buy"]=function(...)a:buyHandler()end
b["Button_quickbuy"]=function(...)a:quickBuyHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quickbuy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/aventure/AventureCell",function(...) module(...,_SU"BaseListViewCell",_PS)_data=nil _timer=nil _left_time=nil
function dispose(a)
a._data=nil
a:removeTimer()
a._left_time=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_explore_aventureItem")
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:setTouchEnabled(false)
a:addChild(a._panel)
a._img_bg=a._panel:getUIByName("Image_item")
a._lb_time=a._panel:getUIByName("Label_time")
a._lb_name=a._panel:getUIByName("Label_name")
a._img_choose=a._panel:getUIByName("Image_choose")
a._img_icon=a._panel:getUIByName("Image_icon")
a._img_choose:setVisible(false)
g.util.addLabelStroke(a._lb_name)
end
_B(_M,"removeTimer",2568,"setData",3134)
function updateCell(a)
if not a._data then
return
end
local b=a._data["aventure_id"]
local c=g.databaseManager.discoverAventureReader:getDiscoverAventureById(b)
local d=c["name"]
a._lb_name:setText(d)
local e=c["icon"]
local f=string.format("%s%s.png",g.resPathConst.Icon,e)
a._img_icon:loadTexture(f)
a:updateLayout()
end
function updateLayout(a)
a:removeTimer()
local b=a._data["end_time"]
local c=g.timeManager:getServerTime()
a._left_time=b-c
if a._left_time>0 then
a._timer=g.timerManager:addTimer(1,function()a:leftTimeUpdate()end,
function()a:leftTimeFinished()end,a._left_time,nil,nil,0)
local d=g.timeUtil:getTimeString(a._left_time)
a._lb_time:setText(d)
else
a._lb_time:setText(lang("finished"))
end
end
function leftTimeUpdate(a)
a._left_time=a._left_time-1
local b=g.timeUtil:getTimeString(a._left_time)
a._lb_time:setText(b)
end
function leftTimeFinished(a)a:removeTimer()a:updateLayout()end
function setTimeLabelVisible(a,b)a._lb_time:setVisible(b)end
function setSelected(a)
a._img_choose:setVisible(true)
sendNotification(g.noteConst.NOTE_AVENTURE_SELECT,a._data)
end
function cancelSelected(a)a._img_choose:setVisible(false)end
_B(_M,"createTabSound",533) end)
_R("game/modules/aventure/AventurePanel",function(...) module(...,_SU"BasePanel",_PS)
AventureProxy=_RM"aventure.AventureProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
AventureCell=_RM"aventure.AventureCell"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
AventureAttackUIAdapter=_RM"aventure.AventureAttackUIAdapter"
AventureBoxUIAdapter=_RM"aventure.AventureBoxUIAdapter"
AventureQuestionUIAdapter=_RM"aventure.AventureQuestionUIAdapter"
AventureBusinessUIAdapter=_RM"aventure.AventureBusinessUIAdapter"
AventureConst=_RC"AventureConst"
_proxy=nil
_panels_adapter=nil
_aventure_type=nil
_cur_adapter=nil
_cur_id=nil
_cur_aventure_data=nil
_resourcesUI=nil
_panel_data=nil
_lst_bg_path=nil
function dispose(a)
if a._list_adapter then
a._list_adapter:dispose()
end
if a._resourcesUI then
a._resourcesUI:dispose()
end
a._list_adapter=nil
a._aventure_type=nil
a._panels_adapter=nil
a._cur_aventure_data=nil
a._lst_bg_path=nil
a._cur_id=nil
a:clearPanelAdapter()
a:removeNoter()
super.dispose(a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_AVENTURE_SELECT,a)end
function ctor(a,b,c)
super.ctor(a)
a._cur_id=c
a._proxy=AventureProxy:ins()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function addNoter(a)regNotification(g.noteConst.NOTE_AVENTURE_SELECT,a.receiveSelectNoter,a)end
function initPanelData(a)
a._panels_adapter={}
a._panels_adapter[AventureConst.Aventure_Attack]=AventureAttackUIAdapter
a._panels_adapter[AventureConst.Aventure_Box]=AventureBoxUIAdapter
a._panels_adapter[AventureConst.Aventure_Question]=AventureQuestionUIAdapter
a._panels_adapter[AventureConst.Aventure_Business]=AventureBusinessUIAdapter
end
function dataReady(a)
a:initPanelData()
a:initLayout()
a:initResouceUI()
a:addNoter()
a:panelReady()
end
function initResouceUI(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._resourcesUI:regInfo({g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
a:addChild(a._resourcesUI)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_explore_aventureMain")
a:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._listview=a._panel:getUIByName("ListView_4")
a._listview:setTouchEnabled(true)
a._img_bg=a._panel:getUIByName("Image_bg")
local b=a._panel:getUIByName("Button_back")
local c=ccp(b:getPosition())
c=b:getParent():convertToWorldSpace(c)
c=a._panel:convertToNodeSpace(c)
local d=b:getContentSize()
local e=a._panel:getUIByName("Image_point1")
local f=ccp(e:getPosition())
f=e:getParent():convertToWorldSpace(f)
f=a._panel:convertToNodeSpace(f)
local h=e:getContentSize()
local i=a._panel:getUIByName("Image_point2")
local j=ccp(i:getPosition())
j=i:getParent():convertToWorldSpace(j)
j=a._panel:convertToNodeSpace(j)
local k=f.y-j.y-h.height
local l=CCSize(135,k)
a._listview:setSize(l)
local m=ccp(a._listview:getPosition())
a._listview:setPosition(ccp(m.x,j.y+h.height*0.5))
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._listview,AventureCell,135,0,1,150,0)
local n,o=a._proxy:getAventureListShowData(a._cur_id)
a._list_adapter:setCellNeedAddTouchEvent(true)
a._list_adapter:regCellSelectedCallBack(function()
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_TABBUTTON)
end,a)
if n then
a._list_adapter:resetData(n)
a._list_adapter:selectedIndex(o)
local p={}
p["data"]=n[o]
a:receiveSelectNoter(p)
end
end
function getPanelAdaperByType(a,b)
local c=a._panels_adapter[b]
if c then
return c:new()
end
end
function receiveSelectNoter(a,b)
if not b.data then
return
end
a._cur_aventure_data=b.data
local c=a._cur_aventure_data["aventure_id"]
local d=g.databaseManager.discoverAventureReader:getDiscoverAventureById(c)
local e=d["type"]
local f=d["background"]
local h=string.format("%sbig/%s.jpg",g.resPathConst.PublicSource,f)
local i=true
if a._lst_bg_path and a._lst_bg_path==h then
i=false
end
if i then
a._img_bg:loadTexture(h)
end
a._lst_bg_path=h
a:updateAdapter(e)
end
function updateAdapter(a,b)
if not a._panel_data then
a._panel_data={}
end
if a._aventure_type and a._panel_data[a._aventure_type]then
local c=a._panel_data[a._aventure_type]
c._panel:setVisible(false)
end
local d=a._panel_data[b]
if not d then
d=a:getPanelAdaperByType(b)
d.aventurePanel=a
a._panel:addChild(d._panel)
a._panel_data[b]=d
end
if d then
d._panel:setVisible(true)
d:resetData(a._cur_aventure_data)
a._cur_adapter=d
a._aventure_type=b
end
end
function setIsPlayEffect(a,b)
if b then
g.loadingManager:showBlankLoading()
else
g.loadingManager:hideBlankLoading()
end
end
function clearPanelAdapter(a)
if a._panel_data then
for b,c in pairs(a._panel_data)do
c:dispose()
end
end
a._panel_data=nil
end
function backPanel(a)
if a._cur_adapter then
a._cur_adapter:udpateLayout()
end
if a._resourcesUI then
a._resourcesUI:backShow()
end
super.backPanel(a)
end
function closeHandler(a)
sendNotification(g.noteConst.NOTE_AVENTURE_CLOSE)
sendNotification(g.noteConst.NOTE_DISCOVER_START_MOVE)
a:close()
end
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)a:closeHandler()end
return b
end
_B(_M,"createTabSound",1920)
function getName(a)return g.panelNameConst.aventurePanel end end)
_R("game/modules/aventure/AventureProxy",function(...) module(...,_SC"BaseProxy",_PS)
AventureConst=_RC"AventureConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_ins=nil
_panels_adapter=nil
_box_index=nil
_answer_index=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",286)
function essentialData(a)return{g.mainData.aventureData}end
function parseData(a,b)g.mainData.aventureData:initAventureList(b)end
function getAventureListShowData(a,b)
local c=g.mainData.aventureData:getAventureList()
if c then
local d={}
local e=1
for f,h in pairs(c)do
local i=h
local j=i["aventure_id"]
local k=g.databaseManager.discoverAventureReader:getDiscoverAventureById(j)
local l=k["time"]
i["begin_time"]=h["end_time"]-l
table.insert(d,i)
end
local m=function(a,b)
local c=a["begin_time"]
local d=b["begin_time"]
return c>d
end
table.sort(d,m)
if b then
for n,o in pairs(d)do
if b and b==o["id"]then
e=n
end
end
end
return d,e
end
end
function getRewardListShowData(a,b)
if not b then
return
end
local c=g.databaseManager.discoverAventureReader:getDiscoverAventureById(b)
local d=c["type"]
local e={}
local f=g.priceTypeConst.TYPE_4
if AventureConst.Aventure_Attack==d or AventureConst.Aventure_Box==d then
if AventureConst.Aventure_Attack==d then
f=g.priceTypeConst.TYPE_4
end
e=c["reward_scan"]
elseif AventureConst.Aventure_Business==d then
e=c["shop_good"]
f=g.priceTypeConst.TYPE_5
end
local h={}
for i,j in pairs(e)do
local k={}
k[1]=j[1]
k[2]=j[2]
k[3]=j[3]
k[4]=f
table.insert(h,k)
end
return h
end
function setBoxIndex(a,b)a._box_index=b end
function setAnswerIndex(a,b)a._answer_index=b end
function checkCanAventure(a,b,c,d)
local e=b["end_time"]
local f=g.timeManager:getServerTime()
if f>=e then
local h=lang("aventure_end")
g.alertSuspend:showAlert(h)
return
end
if b["finish"]then
local i=lang("aventure_finish")
g.alertSuspend:showAlert(i)
return
end
local j=b["aventure_id"]
local k=g.databaseManager.discoverAventureReader:getDiscoverAventureById(j)
local l=k["type"]
if AventureConst.Aventure_Attack==l then
local m=k["fight_num"]
local n=b["va_fight_num"]or 0
if n>=m then
g.alertSuspend:showAlert(lang("aventure_less_fight_num"))
return
else
return true
end
elseif AventureConst.Aventure_Box==l then
c=c or 1
local o=g.databaseManager.discoverAventureReader:getAventureBoxNumber(j)
local p=b.buy_times or 0
if p>=o then
g.alertSuspend:showAlert(lang("aventure_box_is_opened"))
return
end
local q=p+c
if q>o then
g.alertSuspend:showAlert(lang("translate_1447"))
return
end
local r=k["reward_price"]
local s=0
for t=p+1,q do
s=r[t][2]+s
end
local u=r[q]
local v=g.spendManager:checkIsEnoughByInfo(u[1],s,true)
if not v then
return
end
local w=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)
if w then
return
end
return true
elseif AventureConst.Aventure_Question==l then
if d or(a._answer_index and a._answer_index>0)then
return true
else
local x=lang("aventure_answer_tips")
g.alertSuspend:showAlert(x)
end
elseif AventureConst.Aventure_Business==l then
local y=k["shop_price"]
local z=g.spendManager:checkIsEnoughByFixTb(y,true)
if not z then
return
end
local A=k["shop_good"]
local B=g.mainData.bagData:bagIsFullByBagReward(A)
if B then
return
end
return true
end
end
function attackAventure(a,b)
if a:checkCanAventure(b)then
g.network:sendMsg(g.netConst.CS_AVENTRUE_ATTACK,
function(c,d)
a:sucessAttack(c,b)
end,
{b.id})
end
end
function sucessAttack(a,b,c)
local d=c["aventure_id"]
local e=g.databaseManager.discoverAventureReader:getDiscoverAventureById(d)
local f=e["type"]
if AventureConst.Aventure_Attack==f then
local h=b["battle_info"]
h["battle_bg"]=e["battle_bg"]
h["aventure"]=c
g.battleManager:creatFight(g.fightConst.COPY_AVENTURE,h)
end
end
function sendOpenBoxAventure(a,b,c,d,e)
if not a:checkCanAventure(b,c)then
return
end
local f={}
f["position"]=1
f["times"]=c
g.network:sendMsg(g.netConst.CS_AVENTRUE_FINISH,
function(d,f)
a:sucessFinishAventure(d,b,c)
if e then
e()
end
end,
{b.id,f})
return true
end
function finishAventure(a,b,c)
if a:checkCanAventure(b)then
g.network:sendMsg(g.netConst.CS_AVENTRUE_FINISH,
function(c,d)
a:sucessFinishAventure(c,b)
end,
{b.id,c})
return true
end
end
function sucessFinishAventure(a,b,c,d)
local e=c["aventure_id"]
local f=g.databaseManager.discoverAventureReader:getDiscoverAventureById(e)
local h=f["type"]
local i={}
if b["drop_reward"]then
local j,k,l,m=g.util:parseDrops(b["drop_reward"])
local n=g.util:mergeTable(j,k)
local o=g.util:mergeTable(l,m)
local p=g.util:mergeTable(n,o)
g.rewardManager:addRewardsByFixTb(k,false)
if AventureConst.Aventure_Box==h then
i["items"]=p
else
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,p)
end
end
local q=nil
if AventureConst.Aventure_Box==h then
local r=f["reward_price"]
local s=c.buy_times or 0
d=d or 1
local t=nil
for u=s+1,d+s do
if not t then
t={}
for v,w in pairs(r[u])do
t[v]=w
end
else
t[2]=r[u][2]+t[2]
end
end
g.spendManager:spendByFixSingleData(t)
g.mainData.aventureData:updateBoxAventureInfo(c.id,1,d)
elseif AventureConst.Aventure_Question==h then
g.mainData.aventureData:finishAventureById(c.id)
local x=f["question_reward"]
local y=f["answer_right"]
local z=nil
if a._answer_index==y then
z=x[1]
else
z=x[2]
end
q={}
table.insert(q,z)
elseif AventureConst.Aventure_Business==h then
local A=f["shop_price"]
g.spendManager:spendByFixTb(A)
g.mainData.aventureData:finishAventureById(c.id)
q=f["shop_good"]
end
if q then
g.rewardManager:addRewardsByFixTb(q,false)
local B={}
for C,D in pairs(q)do
local E=D[1]
local F=D[2]
local G=D[3]
if E==g.priceTypeConst.COPPER then
table.insert(B,{g.priceTypeConst.COPPER,0,G})
elseif E==g.priceTypeConst.GOLD then
table.insert(B,{g.priceTypeConst.GOLD,0,G})
elseif E==g.priceTypeConst.ITEM then
table.insert(B,{g.priceTypeConst.ITEM,F,G})
end
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,B)
end
sendNotification(g.noteConst.NOTE_AVENTURE_FINISH,i)
end
function getQuickBusinessCost(a,b,c)
local d=b["aventure_id"]
local e=g.databaseManager.discoverAventureReader:getDiscoverAventureById(d)
local f=e["type"]
local h=a:getAvailableAventure(f)
local i=#h
if i==0 then
g.alertSuspend:showAlert(lang("translate_1734"))
else
local j={}
j={{2,0}}
for k,l in pairs(h)do
local m=g.databaseManager.discoverAventureReader:getDiscoverAventureById(l.aventure_id)
j[1][2]=j[1][2]+m["shop_price"][1][2]
end
if not j[1]or(j[1]and g.spendManager:checkIsEnoughByInfo(j[1][1],j[1][2],true))then
return j
end
end
end
function getAvailableAventure(a,b)
local c=g.mainData.aventureData:getAventureList()
local d=g.timeManager:getServerTime()
local e=0
local f={}
if c then
for h,i in pairs(c)do
local j=i
local k=j["aventure_id"]
local l=g.databaseManager.discoverAventureReader:getDiscoverAventureById(k)
if l["type"]==b and i["end_time"]>d then
if b~=AventureConst.Aventure_Box then
if not i["finish"]then
table.insert(f,j)
end
else
if i["buy_times"]==0 then
table.insert(f,j)
end
end
end
end
end
return f
end
function quickFinishAventure(a,b,c)
local d=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)
if d then
return
end
local e=b["aventure_id"]
local f=g.databaseManager.discoverAventureReader:getDiscoverAventureById(e)
local h=f["type"]
local i=a:getAvailableAventure(h)
local j=#i
if j==0 then
g.alertSuspend:showAlert(lang("translate_1734"))
else
local k={}
if h==AventureConst.Aventure_Business then
k={{2,0}}
for l,m in pairs(i)do
local n=g.databaseManager.discoverAventureReader:getDiscoverAventureById(m.aventure_id)
k[1][2]=k[1][2]+n["shop_price"][1][2]
end
elseif h==AventureConst.Aventure_Box then
local o=f["reward_price"]
local p=b.buy_times or 0
local q=c.times or 1
local r=nil
for s=p+1,p+q do
if not r then
r={}
for t,u in pairs(o[s])do
r[t]=u
end
else
r[2]=o[s][2]+r[2]
end
end
r[2]=r[2]*j
k={r}
end
if not k[1]or(k[1]and g.spendManager:checkIsEnoughByInfo(k[1][1],k[1][2],true))then
g.network:sendMsg(g.netConst.CS_AVENTRUE_QUICK_FINISH,function(d,e)a:onQuickFinishAventure(d,b,k,c.times)end,{h,c})
end
end
end
function onQuickFinishAventure(a,b,c,d,e)
local f={}
for h,i in pairs(b)do
f[tonumber(h)]=i
end
local j=g.mainData.aventureData:getAventureList()
local k=g.databaseManager.discoverAventureReader:getDiscoverAventureById(c["aventure_id"])
local l=k["type"]
local m={}
local n={}
local o={}
local p=0
for q,r in pairs(f)do
local s=j[q].aventure_id
local t=g.databaseManager.discoverAventureReader:getDiscoverAventureById(s)
if r["drop_reward"]then
local u=g.util:parseDropsToTable(r["drop_reward"])
n=g.util:mergeTable(n,u)
end
if l==AventureConst.Aventure_Box then
elseif l==AventureConst.Aventure_Question then
local v=t["question_reward"][1]
table.insert(o,v)
elseif l==AventureConst.Aventure_Business then
table.insert(o,t["shop_good"][1])
end
if l==AventureConst.Aventure_Box then
g.mainData.aventureData:updateBoxAventureInfo(q,1,e)
else
g.mainData.aventureData:finishAventureById(q)
end
p=p+1
end
n=g.util:mergeRewards(n)
o=g.util:mergeRewards(o)
if next(n)then
g.rewardManager:addRewardsByFixTb(n,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,n)
end
if next(o)then
g.rewardManager:addRewardsByFixTb(o,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,o)
end
if l==AventureConst.Aventure_Box then
g.spendManager:spendByFixTb(d)
g.moduleManager.close(g.panelNameConst.aventureBoxQuickBuyPanel)
g.alertSuspend:showAlert(string.format(lang("translate_1735"),p))
elseif l==AventureConst.Aventure_Question then
g.alertSuspend:showAlert(string.format(lang("translate_1736"),p))
elseif l==AventureConst.Aventure_Business then
g.spendManager:spendByFixTb(d)
g.moduleManager.close(g.panelNameConst.aventureBusinessQuickPanel)
g.alertSuspend:showAlert(string.format(lang("translate_1737"),p))
end
sendNotification(g.noteConst.NOTE_AVENTURE_FINISH,m)
end
function aventureFightEnd(a,b,c,d)
local e={}
e["battleInfo"]=c
local f=function(c,e)a:onAventureFightEnd(c,b,d)end
g.network:sendMsg(g.netConst.CS_AVENTRUE_FINISH,f,{b["id"],e})
end
function onAventureFightEnd(a,b,c,d)
local e=b["is_win"]
if 0==e then
g.mainData.aventureData:addAttackAventureTimes(c.id)
local f={}
f["fail"]=true
if d then
d(f)
end
elseif 1==e then
local h=nil
if b["drop_reward"]then
local i,j,k,l=g.util:parseDrops(b["drop_reward"])
local m=g.util:mergeTable(i,j)
local n=g.util:mergeTable(k,l)
h=g.util:mergeTable(m,n)
g.rewardManager:addRewardsByFixTb(j,false)
end
local o=c["aventure_id"]
local p=g.databaseManager.discoverAventureReader:getDiscoverAventureById(o)
local q=g.mainData.userdata.level
local r=p["normal_player_reward"]
local s=r*q
local t=p["normal_copper_base"]
local u=p["normal_copper_reward"]
local v=t+u*q
g.mainData.userdata:addCopper(v)
g.mainData.aventureData:addAttackAventureTimes(c.id)
g.mainData.aventureData:finishAventureById(c.id)
if d then
local w={}
w["copper"]=v
w["exp"]=s
w["drop"]=h
w["motionEndCb"]=function()
g.mainData.heroFormationData:addExp2MajorHero(s)
end
d(w)
end
end
end
function handlerBodyPictureById(a,b,c)
if not b or not c then
return
end
local d=g.databaseManager.pictureOffsetReader:getPictureInfoById(b)
c:loadTexture(d.url)
local e=c:getContentSize()
local f=CCRect(d.x,0,e.width-d.x,e.height-d.y)
c:setTextureRect(f)
if d.flip==2 then
c:setFlipX(true)
else
c:setFlipX(false)
end
if(d.anchorOffset)then
local h=ccp(d.anchorOffset[1]/e.width,d.anchorOffset[2]/e.height)
c:setAnchorPoint(h)
end
c:setScaleX(d.scaleX)
c:setScaleY(d.scaleY)
end end)
_R("game/modules/aventure/AventureQuestionUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
AventureProxy=_RM"aventure.AventureProxy"
TabButtonList=_RU"TabButtonList"
AventureAnswerCell=_RM"aventure.AventureAnswerCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_proxy=nil
_sure_index=nil
_data=nil
_left_time=nil
_timer=nil
_B(_M,"addNoter",1443,"removeNoter",847,"dispose",5995,"removeLihui",3191,"ctor",2389,"dataReady",813)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_explore_aventure3")
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("Label_19")
b:setText(string.format("%s:",lang("aventure_right_can_get")))
local c=a._panel:getUIByName("Label_20")
c:setText(string.format("%s:",lang("aventure_wrong_can_get")))
a._btn_sure=a._panel:getUIByName("Button_confirm")
a._btn_sure:setTitleText(lang("ok"))
a._btn_sure:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a._btn_sure:setTitleOffsetPosition(ccp(0,3))
a.quickAnswerBtn=a._panel:getUIByName("Button_quickanswer")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_dialog=a._panel:getUIByName("Label_dialog")
a._img_answer=a._panel:getUIByName("Image_bg2")
a._lb_question=a._panel:getUIByName("Label_question")
a._img_hero=a._panel:getUIByName("Image_hero")
a._listview=a._panel:getUIByName("ListView_6")
a._listview:setTouchEnabled(true)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._listview,AventureAnswerCell,40,10,2,200,0)
a._list_adapter:setBoundariesGap(10,0,0,0)
a._list_adapter:regCellSelectedCallBack(function()
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end,a)
g.util.addLabelStroke(b,ccc3(0x60,0x29,0x29))
g.util.addLabelStroke(c,ccc3(0x60,0x29,0x29))
g.util.addLabelStroke(a._lb_name,ccc3(0x53,0x24,0x1b))
g.util.addLabelStroke(a._lb_dialog,ccc3(0x60,0x29,0x29))
g.util.addLabelStroke(a._lb_question,ccc3(0x53,0x24,0x1b))
a._btn_sure:enableTitleStroke(ccc3(0x9a,0x25,0x17),1,true)
end
_B(_M,"resetData",1231)
function udpateLayout(a)
local b=a._data["aventure_id"]
local c=g.databaseManager.discoverAventureReader:getDiscoverAventureById(b)
local d=c["name"]
a._lb_name:setText(d)
local e=c["question_text"]
a._lb_question:setText(e)
local f=c["des"]
a._lb_dialog:setText(f)
a._img_hero:setVisible(false)
a:removeLihui()
local h=c["lh_id"]
if h then
local i=ccp(a._img_hero:getPosition())
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(h)
a._lihui_sprite:setPosition(i)
a._panel:addChild(a._lihui_sprite)
end
local j={}
local k=4
for l=1,k do
local m=string.format("answer_text%d",l)
local n=c[m]
if n then
table.insert(j,n)
end
end
if a._list_adapter then
a._list_adapter:resetData(j)
end
if a._item_right then
a._item_right:removeFromParentAndCleanup(true)
a._item_right=nil
end
if a._item_wrong then
a._item_wrong:removeFromParentAndCleanup(true)
a._item_wrong=nil
end
local o=1
local p=c["question_reward"]
local q=nil
local r=nil
for s,t in pairs(p)do
if s==o then
q=t
else
r=t
end
end
local u=5
if q then
local v=a._panel:getUIByName("Label_19")
local w=ccp(v:getPosition())
local x=g.priceIconFactory:getPriceIconPath(q[1],g.priceTypeConst.TYPE_6)
if x then
a._item_right=ImageView:create()
a._item_right:loadTexture(x)
a._img_answer:addChild(a._item_right)
local y=a._item_right:getSize()
w.x=w.x+v:getSize().width*0.5+u+y.width*0.5
a._item_right:setPosition(w)
local z=string.format("%d",q[3])
local A=Label:create()
A:setAnchorPoint(CCPoint(0,0.5));
A:setFontSize(22)
A:setText(z)
a._item_right:addChild(A)
A:setPosition(ccp(y.width*0.5+u,0))
g.util.addLabelStroke(A,ccc3(0x1f,0x22,0x22))
end
end
if r then
local B=a._panel:getUIByName("Label_20")
local C=ccp(B:getPosition())
local D=g.priceIconFactory:getPriceIconPath(r[1],g.priceTypeConst.TYPE_6)
if D then
a._item_wrong=ImageView:create()
a._item_wrong:loadTexture(D)
a._img_answer:addChild(a._item_wrong)
local E=a._item_wrong:getSize()
C.x=C.x+B:getSize().width*0.5+u+E.width*0.5
a._item_wrong:setPosition(C)
local F=string.format("%d",r[3])
local G=Label:create()
G:setAnchorPoint(CCPoint(0,0.5));
G:setFontSize(22)
G:setText(F)
a._item_wrong:addChild(G)
G:setPosition(ccp(E.width*0.5+u,0))
g.util.addLabelStroke(G,ccc3(0x1f,0x22,0x22))
end
end
a:updateFinishLayer()
end
function updateFinishLayer(a)
if a._data["finish"]then
a._btn_sure:setTouchEnabled(false)
g.util:shader(a._btn_sure,1)
a.quickAnswerBtn:setVisible(false)
else
a._btn_sure:setTouchEnabled(true)
g.util:shader(a._btn_sure,0)
a.quickAnswerBtn:setVisible(true)
end
end
function sureHandler(a)
if a._list_adapter then
local b=a._list_adapter:getSelectedIndex()
local c={}
c["answer"]=b
a._proxy:setAnswerIndex(b)
a._proxy:finishAventure(a._data,c)
end
end
function quickAnswerHandler(a)
local b=g.mainData.userdata
local c=b.currentConfig.discover_aventure_autoanswer
if b.level>=c[1]or b.vip>=c[2]then
a._proxy:quickFinishAventure(a._data,{})
else
g.alertSuspend:showAlert(string.format(lang("translate_1731"),c[1],c[2]))
end
end
function createTabEvent(a)
local b={}
b["Button_confirm"]=function(...)a:sureHandler()end
b["Button_quickanswer"]=function(...)a:quickAnswerHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quickanswer"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
