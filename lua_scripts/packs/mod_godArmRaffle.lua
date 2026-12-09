local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("game/modules/godArmRaffle/GodArmRafflePanel",
function()return function(...)module(...,_SU"BasePanel",_PS)GodArmRaffleProxy=_RM"godArmRaffle.GodArmRaffleProxy"
GodArmRaffleConst=_RC"GodArmRaffleConst"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"TemplateItem=_RS
"item.TemplateItem"BaseItemIcon=_RS"itemIcon.MaterialIcon"GodArmNameItem=_RM"godArmRaffle.item.GodArmNameItem"GodArmUnionItem
=_RM"godArmRaffle.item.GodArmUnionItem"GodArmRaffleNewItem=_RM"godArmRaffle.item.GodArmRaffleNewItem"ResourcesFreeCombineUI=
_RM"uiModule.ResourcesFreeCombineUI"RaffleTipsItem=_RM"raffle.RaffleTipsItem"UIEffectUtil=require"ui.UIEffectUtil"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"FrameRate=60 TagIdx=1 function dispose(a)sendNotification(g.noteConst.
NOTE_VISABLE_RAFFLE_MAIN,true)a.costTypeTen=nil a._proxy=nil a.float_soundid=nil g.assetManager:removeSpriteFrame
"jsonUI/uiSourcePkg/recuit"if a.item_tip~=nil then a.item_tip:dispose()a.item_tip:removeFromParentAndCleanup(true)a.item_tip=
nil end a:removeReviewItem()g.spineSpriteManager:clearSpineCache()a:removeBindable()a:removeNoter()a:removeRes()a:
removeSignalNewItem()a:removeLuckEffect()a:removeRecoveryTimer()super.dispose(a)end function addNoter(a)regNotification(g.
noteConst.NOTE_GODARM_RAFFLE_SUCCESS,a.sucessRaffle,a)regNotification(g.noteConst.NOTE_GODARM_GET_LUCK_SUCCESS,a.
cbReceiveSucess,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.resetCost,a)end function removeNoter(a)removeNotification(g.
noteConst.NOTE_GODARM_RAFFLE_SUCCESS,a)removeNotification(g.noteConst.NOTE_GODARM_GET_LUCK_SUCCESS,a)removeNotification(g.
noteConst.BAG_DATA_CHANGE,a)end _B(_M,"addBindable",1710,"removeBindable",1088)function removeReviewItem(a)local b=function(a
)if a then for b,c in pairs(a)do if c~=nil then c:dispose()c:removeFromParentAndCleanup(true)end end end end b(a._title_tb)b(
a._item_tb)b(a._item_touch)b(a._union_tb)a._title_tb=nil a._item_tb=nil a._item_touch=nil a._union_tb=nil end function
loadRes(a)g.assetManager:loadRes"raffle/choujiangTX_juanzhou"g.assetManager:loadRes"heroProgress/baowuhuodeTX_up"g.
assetManager:loadRes"raffle/Bossxz_lizi"g.assetManager:loadRes"heroProgress/baowuhuodeTX_down"g.assetManager:loadRes
"raffle/chouyingxiongTX_mengban"g.assetManager:loadRes"common/shenbingjiemianTX"end function removeRes(a)g.assetManager:
removeRes"raffle/choujiangTX_juanzhou"g.assetManager:removeRes"heroProgress/baowuhuodeTX_up"g.assetManager:removeRes
"raffle/Bossxz_lizi"g.assetManager:removeRes"heroProgress/baowuhuodeTX_down"g.assetManager:removeRes
"raffle/chouyingxiongTX_mengban"g.assetManager:removeRes"common/shenbingjiemianTX"end _B(_M,"removeArm",1601)function
removeSignalNewItem(a)if a._signal_new_item then a._signal_new_item:dispose()a._signal_new_item:removeFromParentAndCleanup(
true)end a._signal_new_item=nil end function removeLuckEffect(a)if not a._luck_effect_array then return end for b,c in pairs(
a._luck_effect_array)do c:dispose()c:removeFromParentAndCleanup(true)end a._luck_effect_array=nil end function
removeRecoveryTimer(a)if a._recovery_timer then g.timerManager:removeTimer(a._recovery_timer)end a._recovery_timer=nil
sendNotification(g.noteConst.NOTE_GODARM_RECOVERY_TIME_END)end function ctor(a,b,c)super.ctor(a,b)a._proxy=GodArmRaffleProxy:
ins()a._item_tb=nil a._title_tb=nil a._item_touch=nil a.float_soundid=nil c=c or{}a._raffle_id=c[1]or GodArmRaffleConst.
RAFFLE_GOD_ID a.showFlag=c[2]or GodArmRaffleConst.RAFFLE_PER g.assetManager:addSpriteFrame"jsonUI/uiSourcePkg/recuit"a.
runHeros=a._proxy:getRunHeros(a._raffle_id)a.maxShowIdx=#(a.runHeros)a.curShowIdx=1 a.firstbuy=true a._proxy:
checkDataAvialable(function(...)a:dataReady()end)end function dataReady(a)a:loadRes()a:initLayout()a:initResources()a:
initLuckPanel()a:addNoter()a:addBindable()a:updateLayout()end function initLayout(a)a._panel=g.baseJsonUI:new
"UI_godarm_recruit_get"a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:
createTabSound())a.img_fazhen=a._panel:getUIByName"Image_fazhen"a.img_fazhen:setVisible(false)a.img_bg_hengfu=a._panel:
getUIByName"Image_titleBg"a._img_dazhe=a._panel:getUIByName"Image_dazhe"a._img_dazhe:setVisible(false)a._img_title_bg=a.
_panel:getUIByName"Image_titleNameBg"a._btn_review=a._panel:getUIByName"Button_yulan"a._btn_ten=a._panel:getUIByName
"Button_ten"a._btn_one=a._panel:getUIByName"Button_one"a._btn_again=a._panel:getUIByName"Button_again"a._btn_confirm=a._panel
:getUIByName"Button_confirm"a._btn_back=a._panel:getUIByName"Button_back"a._btn_scan=a._panel:getUIByName"Button_chakanxinxi"
a._panel_hero=a._panel:getUIByName"Panel_hero"a._panel_hero_name=a._panel:getUIByName"Image_nameBg"a._lb_godarm_name=a._panel
:getUIByName"Label_name"a._panel_profession=a._panel:getUIByName"Panel_career"a._panel_country=a._panel:getUIByName
"Panel_country"a._img_cost_left=a._panel:getUIByName"Image_icon1"a._lb_cost_left=a._panel:getUIByName"Label_price1"a.
_lb_cost_free=a._panel:getUIByName"Label_cost_num"a._img_cost_right=a._panel:getUIByName"Image_icon2"a._lb_cost_right=a.
_panel:getUIByName"Label_price2"a._lb_discount=a._panel:getUIByName"Label_18"a._lb_price=a._panel:getUIByName"Label_price"a.
tfd_word3=a._panel:getUIByName"Label_word3"a.tfd_word4=a._panel:getUIByName"Label_word4"a.tfd_times=a._panel:getUIByName
"Label_times"a.tfd_times:setPosition(ccp(a.tfd_times:getPositionX()+5,a.tfd_times:getPositionY()))a.tfd_pinzhi=a._panel:
getUIByName"Label_pinzhi"a.panel2=a._panel:getUIByName"Panel_2"a.panel2:setZOrder(30)a.img_light=a._panel:getUIByName
"Image_light"a.img_light:setZOrder(20)a._panel_lihui=a._panel:getUIByName"Panel_lihui"a._img_luck=a._panel:getUIByName
"Image_luckBg"a._img_luck:setZOrder(200)a._lb_cur_luck=a._panel:getUIByName"Label_luckTotal"g.util.addLabelStrokeHex(a.
_lb_cur_luck,"4d2c0f")a.pro_luck=a._panel:getUIByName"Image_luckProgress"a.probar_luck=a._panel:getUIByName"ProgressBar_5"a.
tfd_luck=a._panel:getUIByName"Label_luckJinDu"a.tfd_pro_luck=a._panel:getUIByName"Label_luckName"a._lb_time=a._panel:
getUIByName"Label_time"a._lb_time:setText""g.util.addLabelStrokeHex(a._lb_price,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_word3
,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_word4,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_times,"4d2c0f")g.util.
addLabelStrokeHex(a.tfd_pinzhi,"4d2c0f")g.util.addLabelStrokeHex(a._lb_cost_left,"4d2c0f")g.util.addLabelStrokeHex(a.
_lb_cost_free,"4d2c0f")g.util.addLabelStrokeHex(a._lb_cost_right,"4d2c0f")g.util.addLabelStrokeHex(a.tfd_pro_luck,"4d2c0f")g.
util.addLabelStrokeHex(a.tfd_luck,"4d2c0f")a._signal_effect_pos=ccp(a._panel_hero:getPositionX(),a._panel_hero:getPositionY()
+90)a._lb_left_buy_times=a._panel:getUIByName"Label_shengyu_number"end function initResources(a)local b=g.databaseManager.
godArmReader:getRowById(a._raffle_id)local c=b.raffle_item local d=c[1][1]a._resourcesUI=ResourcesFreeCombineUI:new()a.
_resourcesUI:regInfo{{g.priceTypeConst.ITEM,d},g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}a:addChild(a._resourcesUI)end
function initLuckPanel(a)a._show_luck=false local b=g.databaseManager.godArmReader:getRowById(a._raffle_id)local c=b.
luck_godarm_gift if c then a._show_luck=true end a._img_luck:setVisible(a._show_luck)if not a._show_luck then return end
local d=b.luck_hero_head a._luck_icon={}for e,f in ipairs(c)do local h=f[1]local i=f[2]local j=d[e]local k=a._panel:
getUIByName("Label_luck"..e)k:setText(h)local l=function()local b={}b.raffle_id=a._raffle_id b.luck_score=h b.direct_id=i
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)g.moduleManager.open(g.panelNameConst.godArmChoosePanel,b)end
local m=a._panel:getUIByName("Image_headBg"..e)local n=TemplateItem:new()n:initData(j)icon=BaseItemIcon:new()icon:
setAnchorPoint(ccp(.5,.5))icon:setItemInfo(n,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_50)icon:addTouchEventListener(l)m:
addChild(icon,2)a._luck_icon[e]=icon end end function updateLayout(a)a:updateBtn()a:updateFlag(a.showFlag)a:updateCost()a:
updateLuckLayer()a:updateGoal()if a.showFlag==GodArmRaffleConst.RAFFLE_PER then a._panel_lihui:setVisible(true)a:
playLuckRound(a._cur_luck_num)if not a._lihui_init then a:heroReviewTimer()a._lihui_init=true end else a._panel_lihui:
setVisible(false)end end function heroReviewTimer(a)a:removeReviewItem()a.TagIdx=1 a._item_tb={}a._title_tb={}a._item_touch={
}a._union_tb={}a.img_light:setVisible(true)a:playReviewItem()end _B(_M,"playReviewItem",192)function updateCost(a)a:
removeRecoveryTimer()local b=a._proxy:getIsFree(a._raffle_id)local c=a._proxy:getCostTipsByIdAndType(a._raffle_id,
GodArmRaffleConst.RAFFLE_SIGNAL)if b then a._lb_cost_free:setVisible(true)a._img_cost_left:setVisible(false)a._lb_cost_left:
setVisible(false)else local d,e=a._proxy:getCanRecoveryFree(a._raffle_id)if d and e>0 then local f=function()a:
removeRecoveryTimer()a._lb_time:setText" "a:updateCost()end local h=function()e=e-1 local b=g.timeUtil:getTimeString(e,true)
local c=string.format("%s%s",b,lang"ui_1083")a._lb_time:setText(c)end a._recovery_timer=g.timerManager:addTimer(1,h,f,e)local
i=g.timeUtil:getTimeString(e,true)local j=string.format("%s%s",i,lang"ui_1083")a._lb_time:setText(j)end a._lb_cost_free:
setVisible(false)a._img_cost_left:setVisible(true)a._lb_cost_left:setVisible(true)a._img_cost_left:loadTexture(c.pic)a.
_img_cost_left:setScale(c.scale)if g.priceTypeConst.GOLD==c.cost_type then a._lb_cost_left:setText(c.cost)else a.
_lb_cost_left:setText("x"..c.cost)end if c.less_item==true and c.less_coin then a._lb_cost_left:setColor(ccc3(0xdc,0x37,0x37)
)else a._lb_cost_left:setColor(ccc3(0xec,0xd7,0xb7))end end local k=a._proxy:getCostTipsByIdAndType(a._raffle_id,
GodArmRaffleConst.RAFFLE_MULTILE)a._img_cost_right:loadTexture(k.pic)a._img_cost_right:setScale(k.scale)if g.priceTypeConst.
GOLD==k.cost_type then a._lb_cost_right:setText(k.cost)else a._lb_cost_right:setText("x"..k.cost)end if k.less_item==true and
k.less_coin then a._lb_cost_right:setColor(ccc3(0xdc,0x37,0x37))else a._lb_cost_right:setColor(ccc3(0xec,0xd7,0xb7))end local
l=g.mainData.godArmRaffleData:getFirstTenRaffle(a._raffle_id)if l then a._lb_discount:setText(lang"raffle_sanzhe")else a.
_lb_discount:setText(lang"raffle_chaozhi")end a.costTypeTen=k.cost_type local m=a._proxy:getLeftGoldTodayNum(a._raffle_id)a.
_lb_left_buy_times:setText(m)end function updateBtn(a)if a.showFlag==GodArmRaffleConst.RAFFLE_PER then a._btn_one:setVisible(
true)a._btn_ten:setVisible(true)a._btn_again:setVisible(false)a._btn_confirm:setVisible(false)else a._btn_one:setVisible(
false)a._btn_ten:setVisible(false)a._btn_again:setVisible(true)a._btn_confirm:setVisible(true)end end function updateFlag(a,b
)local c=false local d=false if b==GodArmRaffleConst.RAFFLE_PER then c=true d=false else c=false d=true end a._btn_review:
setVisible(c)a._img_cost_right:setVisible(c)a._lb_cost_right:setVisible(c)a._img_title_bg:setVisible(c)a._resourcesUI:
setVisible(c)a._panel_hero_name:setVisible(d)a._lb_price:setVisible(d)a._btn_scan:setVisible(d)a.img_bg_hengfu:setVisible(d)
end function updateGoal(a)local b,c,d=a._proxy:getLeftHighTimes(a._raffle_id)local e=" "if b>0 then a.tfd_word3:setVisible(
true)a.tfd_word4:setVisible(true)a.tfd_times:setVisible(true)a.tfd_pinzhi:setVisible(true)a.tfd_times:setText(b)a.tfd_pinzhi:
setText(string.format("%s%s",c,lang"ui_1795"))a.tfd_pinzhi:setColor(d)a.tfd_word3:setPositionX(466)a.tfd_word3:setText(lang
"raffle_to_get")else a.tfd_word3:setPositionX(520)a.tfd_word3:setText(lang"raffle_must_get")a.tfd_word4:setVisible(false)a.
tfd_times:setVisible(false)end end function updateRewardCopper(a,b)local c,d=a._proxy:getRewardCopperByIdAndType(a._raffle_id
,b)a._lb_price:setText(string.format(lang"raffle_limit_title",d))end function updateLuckLayer(a)if not a._show_luck then
return end if a.showFlag==GodArmRaffleConst.RAFFLE_PER then a._img_luck:setVisible(true)else a._img_luck:setVisible(false)end
a:removeLuckEffect()a._luck_effect_array={}a._cur_luck_num=a._proxy:getCurLuckNum(a._raffle_id)a._max_luck_num=a._proxy:
getMaxLuckNum(a._raffle_id)a._lb_cur_luck:setText(a._cur_luck_num)local b=a._proxy:getLuckInfo(a._raffle_id)or{}local c=g.
databaseManager.godArmReader:getRowById(a._raffle_id)local d=c.luck_godarm_gift for e,f in ipairs(d)do local h=f[1]local i=b[
h]local j=a._panel:getUIByName("Image_yilingqu"..e)j:setZOrder(3)local k=a._luck_icon[e]local l=true local m=0 if i then j:
setVisible(true)l=false else j:setVisible(false)if a._cur_luck_num>=h then else m=1 end end k:setTouchEnabled(l)g.util:
shader(k,m,true)end end function setAllChildPanelVisible(a,b)a.panel2:setVisible(b)a._btn_scan:setVisible(b)end function
btnTouchEnabld(a,b)a._btn_one:setTouchEnabled(b)a._btn_ten:setTouchEnabled(b)a._btn_back:setTouchEnabled(b)a._btn_again:
setTouchEnabled(b)a._btn_confirm:setTouchEnabled(b)end function cbReceiveSucess(a,b)a:updateLuckLayer()a:playLuckRound(a.
_cur_luck_num)end _B(_M,"resetCost",2)function sucessRaffle(a,b)local c=b.data a:updateLayout()a:updateRewardCopper(c.type)
local d=g.moduleManager:checkHasOpenPanel(g.panelNameConst.godArmRaffleShowPanel)if not d then local e=a._proxy:
getRaffleData()local f={}for h,i in pairs(e)do local j,k,l,m=g.util:parseDrops(i)g.rewardManager:addRewardsByFixTb(k,false)
local n=g.util:parseDropsToTable(i)table.insert(f,n[1])end a._per_luck=a._proxy:getPerLuckNum(a._raffle_id)g.moduleManager.
open(g.panelNameConst.godArmRaffleShowPanel,{items=f,luck_per=a._per_luck,pos=a.show_pos,raffle_id=a._raffle_id,raffle_type=c
.type})end end function playLuckRound(a,b,c)if b==nil then b=0 end if b>=a._max_luck_num then b=a._max_luck_num end a.
probar_luck:setPercent(b/a._max_luck_num*100)a.tfd_luck:setText(b.."/"..a._max_luck_num)end function walkHeroToPosLiHui(a,b,c
,d,e,f,g,h)local i=ccp(b:getPositionX(),b:getPositionY())local j=ccpSub(f,i)local k=ccpDistance(f,i)local l=2 local function
m(a)if h then h()end end local n=CCCallFuncN:create(m)local o=CCEaseInOut:create(CCMoveBy:create(l,j),2)local p=CCArray:
create()p:addObject(o)p:addObject(n)b:runAction(CCSpawn:createWithTwoActions(CCScaleTo:create(l,g),CCSequence:create(p)))
local q=CCEaseInOut:create(CCMoveBy:create(l,ccp(j.x,0)),2)local r=CCArray:create()r:addObject(q)c:runAction(CCSequence:
create(r))local s=CCEaseInOut:create(CCMoveBy:create(l,ccp(j.x,0)),2)local t=CCArray:create()t:addObject(s)d:runAction(
CCSequence:create(t))local u=CCEaseInOut:create(CCMoveBy:create(l,ccp(j.x,0)),2)local v=CCArray:create()v:addObject(u)e:
runAction(CCSequence:create(v))end function showSingleHero(a)if a._signal_new_item~=nil then a._signal_new_item:setVisible(
true)end end function openTenResultPanel(a,b)g.moduleManager.open(g.panelNameConst.godArmGetTenPanel,{b.id,b.type})end
function clickOneHandler(a)a:oneRaffleHandler()end function clickAgainHandler(a)if a.float_soundid then AudioEngine.
stopEffect(a.float_soundid)end if a.item_tip then a.item_tip:dispose()a.item_tip:removeFromParentAndCleanup(true)a.item_tip=
nil end a:oneRaffleHandler()end function clickTenHandler(a)a:tenRaffleHandler()end function clickConfirmHandler(a)if a.
float_soundid then AudioEngine.stopEffect(a.float_soundid)end if a.item_tip~=nil then a.item_tip:dispose()a.item_tip:
removeFromParentAndCleanup(true)a.item_tip=nil end a.showFlag=GodArmRaffleConst.RAFFLE_PER a:updateLayout()end function
oneRaffleHandler(a)a._proxy:sendOneRaffleServer(a._raffle_id)end _B(_M,"tenRaffleHandler",1393)function scanHandler(a)g.
moduleManager.open(g.panelNameConst.godArmRaffleScanPanel,a._raffle_id)end function checkHandler(a)if a.template_id and
tonumber(a.template_id)>0 then local b=g.itemFactory:getItemTypeByTid(a.template_id)if b==g.itemConsts.ITEM_TYPE_GOD then g.
moduleManager.open(g.panelNameConst.godPopPanel,{godId=a.template_id})elseif b==g.itemConsts.ITEM_TYPE_GOD_FRAGMENT then g.
moduleManager.open(g.panelNameConst.godFragmentPopPanel,{godFragmentId=a.template_id})end end end function backHandler(a)a:
close()super.close(a)end function createEventTable(a)local b={}b.Button_yulan=function()a:scanHandler()end b.Button_back=
function()a:backHandler()end b.Button_one=function()a:clickOneHandler()end b.Button_ten=function()a:clickTenHandler()end b.
Button_again=function()a:clickAgainHandler()end b.Button_confirm=function()a:clickConfirmHandler()end b.Button_chakanxinxi=
function()a:checkHandler()end return b end function createTabSound(a)local b={}b.Button_yulan=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_one=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_ten=g.soundConst.SOUND_CHAT_SEND_BTN b.Button_again=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_confirm=g.soundConst.
SOUND_CHAT_SEND_BTN b.Button_chakanxinxi=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function getName(a)return g.
panelNameConst.godArmRafflePanel end if not _patchedDeepAudit3V1_scripts_game_modules_godArmRaffle_GodArmRafflePanel_lua then
_patchedDeepAudit3V1_scripts_game_modules_godArmRaffle_GodArmRafflePanel_lua=true pcall(function()if GodArmRaffleProxy and
not GodArmRaffleProxy._patchedAudit3GodArmProxy then GodArmRaffleProxy._patchedAudit3GodArmProxy=true local a=
GodArmRaffleProxy.onResponseOneRaffle function GodArmRaffleProxy.onResponseOneRaffle(b,c,d,e)if type(c)~="table"or not c.
reward then return end return a(b,c,d,e)end local b=GodArmRaffleProxy.onResponseMultiRaffle function GodArmRaffleProxy.
onResponseMultiRaffle(a,c,d,e,f)if type(c)~="table"or not c.reward then return end return b(a,c,d,e,f)end end end)function
resetCost(a)if not a._proxy then return end a._proxy._cost_items={}a._proxy:resetAllCostTips()a:updateCost()end end if not
_patchedRecheck4GodArmRaffleV1 then _patchedRecheck4GodArmRaffleV1=true function playReviewItem(a)if type(a.runHeros)~=
"table"or#a.runHeros==0 or not a._panel_lihui or tolua.isnull(a._panel_lihui)then return end local b=a.runHeros[a.curShowIdx]
if not b then return end a.curShowIdx=(a.curShowIdx%a.maxShowIdx)+1 local c=(a.TagIdx%2)+1 local d=GodArmNameItem:new()d:
setArmData(b)d:setPosition(ccp(g.config.visibleSize.width-130,410))d:setZOrder(90)a._title_tb[c]=d local e=GodArmUnionItem:
new()e:setItemData(b)e:setPosition(ccp(g.config.visibleSize.width+300,310))e:setZOrder(90)a._union_tb[c]=e local f=e:getSize(
)local h=BaseItemBigIcon:new()h:setTemplateId(b)a._panel_lihui:addChild(h)a._item_tb[c]=h local i=GodArmRaffleNewItem:new()
local j=350 h:setPosition(ccp(g.config.visibleSize.width+200,j))h:setZOrder(10)i:setZOrder(100)i:scanAndNameVisible(false)i:
setPosition(ccp(g.config.visibleSize.width,50))i:setCurTid(b)i:addTouch()a._item_touch[c]=i a._panel_lihui:addChild(d)a.
_panel_lihui:addChild(i)a._panel_lihui:addChild(e)local k=CCArray:create()k:addObject(CCCallFunc:create(function()if tolua.
isnull(a)or tolua.isnull(h)then return end a:walkHeroToPosLiHui(h,d,i,e,ccp(a._panel_hero:getPositionX(),j),1.2,function()if
tolua.isnull(a)or tolua.isnull(h)then return end local b=CCArray:create()b:addObject(CCDelayTime:create(2))b:addObject(
CCCallFunc:create(function()if tolua.isnull(a)or tolua.isnull(h)then return end a:walkHeroToPosLiHui(h,d,i,e,ccp(-f.width,j),
1,function()local function b(a)if a and not tolua.isnull(a)then pcall(a.dispose,a)if a:getParent()then a:
removeFromParentAndCleanup(true)end end end if a._title_tb then a._title_tb[c]=nil end if a._item_tb then a._item_tb[c]=nil
end if a._item_touch then a._item_touch[c]=nil end if a._union_tb then a._union_tb[c]=nil end b(d)b(h)b(i)b(e)end)end))b:
addObject(CCDelayTime:create(.8))b:addObject(CCCallFunc:create(function()if not tolua.isnull(a)then a:playReviewItem()end end
))h:runAction(CCSequence:create(b))end)end))h:runAction(CCSequence:create(k))a.TagIdx=a.TagIdx+1 end local f=updateLuckLayer
function updateLuckLayer(a)if f then f(a)end if not a._show_luck or not a._panel or tolua.isnull(a._panel)then return end a.
_luck_effect_array=a._luck_effect_array or{}local b=a._proxy:getLuckInfo(a._raffle_id)or{}local c=g.databaseManager.
godArmReader:getRowById(a._raffle_id)if not c or type(c.luck_godarm_gift)~="table"then return end for d,e in ipairs(c.
luck_godarm_gift)do local h=e[1]local i=b[h]if not i and(tonumber(a._cur_luck_num)or 0)>=h and not a._luck_effect_array[d]
then local j=a._panel:getUIByName("Image_headBg"..d)if j and not tolua.isnull(j)then local k,l=pcall(function()local a={type=
g.modelConst.MT_NORMALEFFECT,motion_id="wupinhuode_uihuang_1",path="gainItem/"}local b=g.actionDisplayManager:
getActionSprite(a)b:setScale(.6)b:play()j:addNode(b,1)return b end)if k and l then a._luck_effect_array[d]=l end end end end
end end end end,true)_R("game/modules/godArmRaffle/GodArmRaffleProxy",function(...)module(...,_SC"BaseProxy",_PS)
GodArmRaffleConst=_RC"GodArmRaffleConst"TemplateItem=_RS"item.TemplateItem"BagConsts=_RM"bag.BagConst.BagConsts"_B(_M,"ins",
951,"ctor",223,"_moduleRequestMethodName",309,"_moduleRequestArgs",37)function essentialData(a)return{g.mainData.bagData,g.
mainData.godArmRaffleData}end function parseData(a,b)a._raffle_info={}a._cost_items={}a._cost_tips={}if b then g.mainData.
godArmRaffleData:setRaffleInfo(b)a._raffle_info=g.mainData.godArmRaffleData:getRaffleInfo()end end _B(_M,"getRaffleInfo",66,
"getRaffleData",65)function setCostItemsByType(a,b,c)if a._cost_items then a._cost_items[b]=c end end function getCostItems(a
)return a._cost_items end function setRaffleData(a,b)a._raffle_data=b end function getFreeTimes(a,b)return g.mainData.
godArmRaffleData:getFreeTimes(b)end function getFreeLimitTimesById(a,b)return g.mainData.godArmRaffleData:
getFreeLimitTimesById(b)end function getCanRecoveryFree(a,b)return g.mainData.godArmRaffleData:getCanRecoveryFree(b)end
function getIsFree(a,b)return g.mainData.godArmRaffleData:getIsFree(b)end function getTodayBuyNum(a,b)return g.mainData.
godArmRaffleData:getGoldToadyNumById(b)end function getTodayBuyLimit(a,b)return g.mainData.godArmRaffleData:getBuyLimitById(b
)end function getLeftGoldTodayNum(a,b)return g.mainData.godArmRaffleData:getLeftGoldTodayNum(b)end function getRunHeros(a,b)
local c=g.databaseManager.godArmReader:getRowById(b)return c["main_show_godarms"]end function resetAllCostTips(a)local b={
GodArmRaffleConst.RAFFLE_GOD_ID}for c,d in pairs(b)do a:initCostTipsById(d)end end function initCostTipsById(a,b)local c=a:
resetCostTipsById(b)if not a._cost_tips[GodArmRaffleConst.RAFFLE_SIGNAL]then a._cost_tips[GodArmRaffleConst.RAFFLE_SIGNAL]={}
end a._cost_tips[GodArmRaffleConst.RAFFLE_SIGNAL][b]=c[GodArmRaffleConst.RAFFLE_SIGNAL]if not a._cost_tips[GodArmRaffleConst.
RAFFLE_MULTILE]then a._cost_tips[GodArmRaffleConst.RAFFLE_MULTILE]={}end a._cost_tips[GodArmRaffleConst.RAFFLE_MULTILE][b]=c[
GodArmRaffleConst.RAFFLE_MULTILE]end function getCostTipsByIdAndType(a,b,c)if b and c then if not a._cost_tips[c]or not a.
_cost_tips[c][b]then a:initCostTipsById(b)end return a._cost_tips[c][b]end end function resetCostTipsByIdAndType(a,b,c)if b
and c then a._cost_items={}a:initCostTipsById(b)return a._cost_tips[c][b]end end function getRewardCopperByIdAndType(a,b,c)
return g.mainData.godArmRaffleData:getRewardCopperByIdAndType(b,c)end function getRaffleCostCoinSingle(a,b)local c=g.
databaseManager.godArmReader:getRowById(b)local d=c["raffle_cost"]local e=tonumber(d[1][1])local f=tonumber(d[1][2])local h=g
.priceIconFactory:getPriceIconPath(e,g.priceTypeConst.TYPE_1)local i={}i["pic"]=h i["scale"]=0.4 i["cost"]=f i["cost_type"]=e
return i end function resetCostTipsById(a,b)local c=g.databaseManager.godArmReader:getRowById(b)local d=c["raffle_item"]local
e=false local f=c["raffle_cost"]if f and type(f)=="table"and f[1]then e=true end local h=c["multi_raffle_item"]local i=c[
"first_ten"]local j=c["multi_raffle_cost"]local k=false if j and type(j)=="table"and j[1]then k=true end local l={}l[
GodArmRaffleConst.RAFFLE_SIGNAL]=d l[GodArmRaffleConst.RAFFLE_MULTILE]=h local m={}m[GodArmRaffleConst.RAFFLE_SIGNAL]=e m[
GodArmRaffleConst.RAFFLE_MULTILE]=k local n={}n[GodArmRaffleConst.RAFFLE_SIGNAL]=f n[GodArmRaffleConst.RAFFLE_MULTILE]=j
local o={}for p,q in pairs(l)do local r={}local s=false r["less_item"]=true r["less_coin"]=true r["number_limit"]=false local
t=m[p]local u=nil if q and type(q)=="table"and q[1]then local v=tonumber(q[1][1])local w=tonumber(q[1][2])local x=g.mainData.
bagData:getNumByTempId(v)local y=x if not a._cost_items[v]then a._cost_items[v]=x else local z=a._cost_items[v]y=math.min(z,x
)end u=y if y and y>=w then s=true r["less_item"]=false end local A=TemplateItem:new(v)local B=A:getDBTable()r["pic"]=A.
small_pic r["scale"]=0.4 r["cost"]=w r["cost_itemtype"]=v r["name"]=B["name"]end local C=n[p]if not t or s then r["less_coin"
]=false r["have_num"]=u elseif t then local D=1 if GodArmRaffleConst.RAFFLE_MULTILE==p then local E=g.mainData.
godArmRaffleData:getFirstTenRaffle(b)if E then C=i end D=g.databaseManager.godArmReader:getMultiRaffleNumber(b)end local F=g.
mainData.godArmRaffleData:getLeftGoldTodayNum(b)if D>F then r["number_limit"]=true end local G=tonumber(C[1][1])local H=
tonumber(C[1][2])local I=g.priceIconFactory:getPriceIconPath(G,g.priceTypeConst.TYPE_1)r["pic"]=I r["scale"]=0.4 r["cost"]=H
r["cost_type"]=G if g.spendManager:checkIsEnoughByInfo(G,H,false)then r["less_coin"]=false end r["less_item"]=false r[
"have_num"]=g.priceIconFactory:getValueByType(G)end o[p]=r end return o end function getLeftHighTimes(a,b)local c=a.
_raffle_info[b]["raffle_num"]local d=g.databaseManager.godArmReader:getCountdrop(b)c=c+1 local e=nil local f=nil local h=0
local i=nil for j,k in pairs(d)do local l=c%k local m=nil if 0==l then m=0 else m=k-l end if not e then e=m i=j else if e>m
then i=j end e=math.min(e,m)end if k>h then f=j h=k end end local n=""local o=nil if f==i then n=lang("quality_5")o=ccc3(g.
qualityColourConst.getColourByQualityId(5))else n=lang("quality_4")o=ccc3(g.qualityColourConst.getColourByQualityId(4))end
return e,n,o end function updateRaffleCost(a,b,c)if not b or not c then return end local d=a:getCostTipsByIdAndType(b,c)local
e=false if d then local f=d["cost_type"]local h=d["cost"]local i=d["cost_itemtype"]if f and h and h>0 then local j={}j[1]=f j
[2]=h g.spendManager:spendByFixSingleData(j)e=true elseif i and h and h>0 then local k=a:getCostItems()if k then local l=k[i]
if l and l>0 then local m=l-h a:setCostItemsByType(i,m)end end end end return e end function getNextVipAndTimes(a)local b=g.
mainData.userdata.vip local c=g.databaseManager.vipReader:getGodArmRecuitLimit(b)local d=g.databaseManager.vipReader:
getMaxVipLevel()for e=b+1,d do local f=g.databaseManager.vipReader:getGodArmRecuitLimit(e)if f>c then return e,f end end end
function checkRaffleServer(a,b,c)if not b or not c then return end local d=a:getCostTipsByIdAndType(b,c)local e=false if
GodArmRaffleConst.RAFFLE_SIGNAL==c then e=a:getIsFree(b)end if e then return e end if d then local f=true if d["less_item"]
then f=false local h=d["name"]or""h=h..lang("raffle_less")g.alertSuspend:showAlert(h)return end if d["number_limit"]then f=
false local i,j=a:getNextVipAndTimes()if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()or not i then g
.alertSuspend:showAlert(lang("buy_limit"))return end local k=lang("have_used_times")local l=string.format(lang(
"to_vippanel_to_have_times"),i,j)g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=k,tip2=l})return end if d[
"less_coin"]then local m=d["cost"]f=false g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("less_gold_tips"
),tip2=" "})end return f end end function sendOneRaffleServer(a,b)if not b then return end if not a:checkRaffleServer(b,
GodArmRaffleConst.RAFFLE_SIGNAL)then return end g.network:sendMsg(g.netConst.CS_GODARM_RAFFLE_SIGNAL,function(c,d)a:
onResponseOneRaffle(c,d,b)end,{b})return true end function onResponseOneRaffle(a,b,c,d)local e=a:getIsFree(d)if e then g.
mainData.godArmRaffleData:freshInfoAfterRaffle(d)else local f=a:updateRaffleCost(d,GodArmRaffleConst.RAFFLE_SIGNAL)if f then
g.mainData.godArmRaffleData:addGoldToadyNumById(d,1)end end g.mainData.godArmRaffleData:addRaffleNumber(d,1)g.mainData.
godArmRaffleData:setLuckNumById(d,b["godarm_luck_num"])g.mainData.godArmRaffleData:setLuckBoomById(d,b["luck_boom"])a:
setRaffleData(b.reward)a:resetAllCostTips()local h,i=a:getRewardCopperByIdAndType(d,GodArmRaffleConst.RAFFLE_SIGNAL)g.
mainData.userdata:addCopper(i)local j={}j["id"]=d j["type"]=GodArmRaffleConst.RAFFLE_SIGNAL g.mainData.godArmRaffleData:
updateRedState()sendNotification(g.noteConst.NOTE_GODARM_RAFFLE_SUCCESS,j)end function sendMultiRaffleServer(a,b,c)if not b
then return end if not a:checkRaffleServer(b,GodArmRaffleConst.RAFFLE_MULTILE)then return end g.network:sendMsg(g.netConst.
CS_GODARM_RAFFLE_MULTI,function(d,e)a:onResponseMultiRaffle(d,e,b,c)end,{b})end function onResponseMultiRaffle(a,b,c,d,e)
local f=a:updateRaffleCost(d,GodArmRaffleConst.RAFFLE_MULTILE)local h=g.databaseManager.godArmReader:getMultiRaffleNumber(d)
if f then g.mainData.godArmRaffleData:addGoldToadyNumById(d,h)end g.mainData.godArmRaffleData:addRaffleNumber(d,h)if e==g.
priceTypeConst.GOLD then g.mainData.godArmRaffleData:setFirstTenRaffle(d,true)end a:setRaffleData(b.reward)g.mainData.
godArmRaffleData:setLuckNumById(d,b["godarm_luck_num"])g.mainData.godArmRaffleData:setLuckBoomById(d,b["luck_boom_num"])a:
resetAllCostTips()local i,j=a:getRewardCopperByIdAndType(d,GodArmRaffleConst.RAFFLE_MULTILE)g.mainData.userdata:addCopper(j)
local k={}k["id"]=d k["type"]=GodArmRaffleConst.RAFFLE_MULTILE g.mainData.godArmRaffleData:updateRedState()sendNotification(g
.noteConst.NOTE_GODARM_RAFFLE_SUCCESS,k)end _B(_M,"getCurLuckNum",1365)function getMaxLuckNum(a,b)local c=g.databaseManager.
godArmReader:getRowById(b)return c["luck_top"]or 0 end function getPerLuckNum(a,b)return g.mainData.godArmRaffleData:
getPerLuckNumById(b)end function getCurLuckBoom(a,b)return g.mainData.godArmRaffleData:getLuckBoomById(b)end function
getAddLuckNum(a,b)return g.mainData.godArmRaffleData:getAddLuckNumById(b)end function getLuckInfo(a,b)return g.mainData.
godArmRaffleData:getLuckInfo(b)end function formatLimitCbData(a,b)local c=b local d={}for e,f in pairs(c)do for h=1,#(f)do if
type(f[h].item)=="table"then for i,j in pairs(f[h].item)do table.insert(d,{g.priceTypeConst.ITEM,tonumber(i),tonumber(j)})end
end if type(f[h].hero)=="table"then for k,l in pairs(f[h].hero)do table.insert(d,{g.priceTypeConst.HERO,tonumber(k),1,
tonumber(l)})end end end end return d end function isBagFull(a)if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_ARM)==
true or g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_SOUL)==true then return true end if g.mainData.herosData:
isNumMax()then return true end return false end end)_R("game/modules/godArmRaffle/choose/GodArmChooseCell",function(...
)module(...,_SU"BaseListViewCell",_PS)GodArmChooseProxy=_RM"godArmRaffle.choose.GodArmChooseProxy"BaseItemIcon=_RS
"itemIcon.BaseItemIcon"function dispose(a)a._isSelect=nil end function ctor(a)super.ctor(a)a._proxy=GodArmChooseProxy:ins()a.
_panel=g.baseJsonUI:new("UI_godarm_recruit_chooseBagItem")a:setSize(a._panel:getSize())a:addChild(a._panel)a._img_icon=a.
_panel:getUIByName("Image_1")a._lb_name=a._panel:getUIByName("Label_2")a._btn_select=a._panel:getUIByName("CheckBox_5")g.util
.addLabelStroke(a._lb_name,ccc3(0x00,0x00,0x00))a._panel:addTouchEventListener(function(b,c)a:selected(b,c)end)end function
setData(a,b,c)super.setData(a,b,c)a._data=b a._index=c a:addItemIcon(b.icon_info)a._isSelect=false local d=a._proxy:
getSelectId()if d and d==a._data.id then a._isSelect=true end a:updateSelect(a._isSelect)end function addItemIcon(a,b)if a.
itemIcon==nil then a.itemIcon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.
TIPS_TYPE_FLOAT,false,true)a.itemIcon:setAnchorPoint(CCPoint(0.5,0.5))a.itemIcon:setTouchEnabled(false)a._img_icon:addChild(a
.itemIcon)a._lb_name:setText(a._data.name)a._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality)
))else a:removeChild(a.itemIcon)a.itemIcon=nil a:addItemIcon(b)end end function selected(a,b,c)if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)local d=nil if not a._isSelect then d=true end a:updateSelect(d)local
e={}e["select"]=a._isSelect e["info"]=a._data.id e["index"]=a._index e["number"]=a._data.number sendNotification(g.noteConst.
NOTE_GODARM_RAFFLE_SELECT,e)end end _B(_M,"updateSelect",2014,"setSelected",2,"cancelSelected",2)end)_R(
"game/modules/godArmRaffle/choose/GodArmChoosePanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=
_RU"ListViewWithBaseCellAdapter"GodArmChooseCell=_RM"godArmRaffle.choose.GodArmChooseCell"GodArmChooseProxy=_RM
"godArmRaffle.choose.GodArmChooseProxy"function dispose(a)if a._call_back~=nil then a._call_back()end if a._list_adapter then
a._list_adapter:dispose()end a._list_adapter=nil a._list_datas=nil a:removeNoter()a._raffle_id=nil a._cur_luck_socre=nil a.
_cur_direct_id=nil a._lst_select_index=nil a._cur_index=nil a._is_open=nil a._proxy=nil end function addNoter(a
)regNotification(g.noteConst.NOTE_GODARM_RAFFLE_SELECT,a.updateSelect,a)end function removeNoter(a)removeNotification(g.
noteConst.NOTE_GODARM_RAFFLE_SELECT,a)end function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=GodArmChooseProxy:ins()a._raffle_id=c
["raffle_id"]a._cur_luck_socre=c["luck_score"]a._cur_direct_id=c["direct_id"]a._call_back=c.call a._list_datas=nil a:
initLayout()a:updateListView()a:setOutSideClose(true)a:addNoter()end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_godarm_recruit_chooseBag")a._panel:setTouchEnabled(false)a._panel:addEvent(a:createTabEvent())a._panel:
addTouchBeginSoundMap(a:createTabSound())a:addWidget(a._panel)local b=a._panel:getUIByName("Button_confirm")b:
enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)local c=a._proxy:getCurLuckNum(a._raffle_id)if c>=a._cur_luck_socre then a.
_is_open=true end if not a._is_open then b:setTouchEnabled(false)g.util:shader(b,1,true)end a._list_view=a._panel:
getUIByName("ListView_7")a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._list_view,GodArmChooseCell
,155,10,4,154,0)end function initListData(a)if not a._cur_direct_id then return end local b=g.databaseManager.
directInfoReader:getRowById(a._cur_direct_id)local c=b["choose"]local d={}for e,f in pairs(c)do local h=f[2]local i=f[1]local
j=f[3]if h then local k=g.itemFactory:getRecord(h)local l={}l.id=h l.quality=k.quality l.item_class=k.item_class l.name=k.
name l.number=j local m={}m[1]=i m[2]=h m[3]=j l.icon_info=m table.insert(d,l)end end table.sort(d,a.sortFunc)a._list_datas=d
end _B(_M,"sortFunc",7193)function updateListView(a)if not a._list_datas then a:initListData()end local b=a._list_datas or{}a
._list_adapter:resetData(b)if#b<=4 then a._list_view:setPositionY(a._list_view:getPositionY()-100)end end function
updateSelect(a,b)local c=b["data"]if not c then return end local d=c["select"]local e=c["info"]local f=c["index"]local g=c[
"number"]local h=nil local i=nil local j=nil if d then h=e i=f j=g end a._cur_index=i a._proxy:setSelectId(h)a._proxy:
setNumber(j)if a._lst_select_index and a._lst_select_index~=f then local k=a._list_adapter:getCellByIndex(a._lst_select_index
)if k then k:updateSelect(false)end end a._lst_select_index=f end function confirmHandler(a)if a._cur_index then a._proxy:
sendGetChooseArm(a._raffle_id,a._cur_luck_socre,a._cur_index-1,function()a:closeHandler()end)else a:closeHandler()end end
function closeHandler(a)a._proxy:setSelectId()a:close()end _B(_M,"clickOutSideHandler",144,"createTabEvent",2615,
"createTabSound",1933)function getName(a)return g.panelNameConst.godArmChoosePanel end end)_R(
"game/modules/godArmRaffle/choose/GodArmChooseProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"ctor",223,
"setSelectId",565,"getSelectId",71)function setNumber(a,b)a._number=b end _B(_M,"getCurLuckNum",1365)function
sendGetChooseArm(a,b,c,d,e)g.network:sendMsg(g.netConst.CS_GODARM_RAFFLE_GET_LUCK,function(f,g)a:onSuccessGetChooseArm(f,b,c,
d)if e then e()end end,{c,d})end function onSuccessGetChooseArm(a,b,c,d,e)local f={{g.priceTypeConst.ITEM,a._select_id,a.
_number}}g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)g.mainData.godArmRaffleData:setLuckNumById(c,b)g.
mainData.godArmRaffleData:setLuckState(c,d)g.mainData.godArmRaffleData:updateRedState()sendNotification(g.noteConst.
NOTE_GODARM_GET_LUCK_SUCCESS,args)end end)_R("game/modules/godArmRaffle/item/GodArmNameItem",function(...)module(...,_SU
"BaseUI",_PS)function dispose(a)g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/recuit")super.dispose(a)end function
ctor(a)super.ctor(a)g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/recuit")a._panel=g.baseJsonUI:new(
"UI_godarm_recruit_heroName")a:setSize(a._panel:getSize())a:addChild(a._panel)a._lb_name=a._panel:getUIByName("Label_name")
end function setArmData(a,b)local c=g.itemFactory:getRecord(b)local d=c["quality"]local e=ccc3(g.qualityColourConst.
getColourByQualityId(d))a._lb_name:setText(c.name)a._lb_name:setColor(e)end _B(_M,"createInstance",239)end)_R(
"game/modules/godArmRaffle/item/GodArmRaffleNewItem",function(...)module(...,_SU"BaseUI",_PS)BaseItemBigIcon=_RS
"itemIcon.BaseItemBigIcon"_base_scale=1 function dispose(a)a:clearArmature()a._template_id=nil a.scaleX=nil super.dispose(a)
end function clearArmature(a)if a._armBg then a._armBg:dispose()a._armBg:removeFromParentAndCleanup(true)end a._armBg=nil end
function ctor(a)super.ctor(a)a.scaleX=a._base_scale a._panel=g.baseJsonUI:new("UI_godarm_recruit_getItem")a:setSize(a._panel:
getSize())a._panel:addEvent(a:createEventTable())a:addChild(a._panel)a._lb_name=a._panel:getUIByName("Label_name")a.
base_panel=a._panel:getUIByName("Panel_touch")g.util.addLabelStrokeHex(a._lb_name,"000000")a._panel:getUIByName("Image_bg"):
setVisible(false)a.base_panel:setTouchEnabled(true)end function setTemplateId(a,b)if b then a._template_id=b a:
updateArmature()end end function updateArmature(a)if not a._template_id then return end a:clearArmature()local b=g.
itemFactory:getRecord(a._template_id)local c=b["name"]local d=b["quality"]local e=ccc3(g.qualityColourConst.
getColourByQualityId(d))a._lb_name:setColor(e)a._lb_name:setText(c)a._armBg=BaseItemBigIcon:new()a._armBg:setTemplateId(a.
_template_id)local f=ccp(135,120)a._armBg:setPosition(f)a._panel:addChild(a._armBg)end function scanAndNameVisible(a,b)a.
_lb_name:setVisible(b)end function heroScaleX(a,b)if a._armBg then a.scaleX=b*a._base_scale a._armBg:setScaleX(a.scaleX)end
end function sizeOfHero(a)return a._armBg:getContentSize().width,a._armBg:getContentSize().height end function setBgScale(a,b
)a._armBg:setScale(b)end function setNamePosDown(a)a._lb_name:setPosition(ccp(150,0))end function setCurTid(a,b)a.cur_tid=b
end function addTouch(a)local function b(b,c)if c==TOUCH_EVENT_ENDED then if a.cur_tid~=nil then g.moduleManager.open(g.
panelNameConst.godPopPanel,{godId=a.cur_tid})end AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)end end a.
base_panel:addTouchEventListener(b)end _B(_M,"scanHandler",2)function createEventTable(a)local b={}b["Panel_touch"]=function(
)a:scanHandler()end return b end _B(_M,"createInstance",239)end)_R("game/modules/godArmRaffle/item/GodArmUnionItem",function(
...)module(...,_SU"BaseUI",_PS)_B(_M,"dispose",224)function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new(
"UI_godarm_recruit_union")a:setSize(a._panel:getSize())a:addChild(a._panel)a._list_union_view=a._panel:getUIByName(
"ListView_union")a._list_union_view:setItemsMargin(10)end function setItemData(a,b)a._list_union_view:removeAllItems()local c
=g.itemFactory:getRecord(b)local d=c["union_hero"]or{}local e=false for f,h in ipairs(d)do local i=h[2]local j=g.
priceIconFactory:createIconById(g.priceTypeConst.HERO,i,nil,g.priceTypeConst.TYPE_3,true)a._list_union_view:
pushBackCustomItem(j)e=true end a._panel:setVisible(e)end _B(_M,"createInstance",239)end)_R(
"game/modules/godArmRaffle/scan/GodArmRaffleScanCell",function(...)module(...,_SU"BaseListViewCell",_PS)BaseHeroIcon=_RS
"heroIcon.BaseHeroIcon"_B(_M,"dispose",2513,"ctor",3682,"setData",1849)function updateCell(a)if a._item then a._item:
removeFromParentAndCleanup(true)a._item=nil end if not a._data then return end a._item=g.priceIconFactory:createIconById(g.
priceTypeConst.ITEM,a._data.id,1,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,false,g.soundConst.
SOUND_CHAT_SEND_BTN)local b=ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality))if a._item.labelName then a._item
.labelName:setColor(b)end a:addChild(a._item)local c=a._item:getContentSize()end end)_R(
"game/modules/godArmRaffle/scan/GodArmRaffleScanPanel",function(...)module(...,_SU"BasePanel",_PS)RaffleConst=_RC
"RaffleConst"TabButtonList=_RU"TabButtonList"ListViewWithTitleLineAdapter=_RU
"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"GodArmRaffleScanTitleCell=_RM
"godArmRaffle.scan.GodArmRaffleScanTitleCell"ListViewTitleDto=_RS"ListViewTitleDto"GodArmRaffleScanCell=_RM
"godArmRaffle.scan.GodArmRaffleScanCell"_B(_M,"dispose",4034)function ctor(a,b,c)super.ctor(a,b)a._cur_raffle_id=c or 1 a.
_list_datas=nil a:initLayout()a:setOutSideClose(true)end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_godarm_recruit_scan")a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a.img_bg=a._panel:getUIByName("Image_di"
)a.img_bg2=a._panel:getUIByName("Image_bg")a.img_bg2:setZOrder(4)local b=a._panel:getUIByName("ListView_7")a._list_adapter=
ListViewWithTitleLineAdapter:new()a._list_adapter:regUI(b,GodArmRaffleScanCell,110,GodArmRaffleScanTitleCell,30,15,6,5,125)a:
updateListView()a:blackBg()end _B(_M,"blackBg",7025)function sortFunc(a,b)local c=a local d=b local e=tonumber(c["quality"])
local f=tonumber(d["quality"])local g=tonumber(c["item_class"])local h=tonumber(d["item_class"])if e>f then return true
elseif e<f then return false else if g>h then return true elseif g<h then return false else if tonumber(a.id)<tonumber(b.id)
then return true else return false end end end end function initListData(a)local b=g.databaseManager.godArmReader:getRowById(
a._cur_raffle_id)or{}local c=b["show_godarms"]if not c then return end local d={}for e,f in pairs(c)do local h=f if h then
local i=g.itemFactory:getRecord(h)local j={}j.id=h j.quality=i.quality j.item_class=i.item_class table.insert(d,j)end end
table.sort(d,a.sortFunc)a._list_datas={}local k=nil for l,m in ipairs(d)do local n=tonumber(m["quality"]or 0)if n>0 then if
not k or k~=n then local o=ListViewTitleDto:new()o:setData(n)table.insert(a._list_datas,o)end table.insert(a._list_datas,m)k=
n end end end function updateListView(a)if not a._list_datas then a:initListData()end local b=a._list_datas or{}if b then a.
_list_adapter:resetData(b)end end _B(_M,"createEventTable",533)function getName(a)return g.panelNameConst.
godArmRaffleScanPanel end end)_R("game/modules/godArmRaffle/scan/GodArmRaffleScanTitleCell",function(...)module(...,_SU
"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)_data=nil _label=nil _B(_M,"dispose",1633)function
ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new("UI_godarm_recruit_scanItem")a:addChild(a._panel)a._label=a._panel:getUIByName(
"Label_quality")end _B(_M,"setData",1849)function updateCell(a)if a._data then local b=a._data:getData()or 1 local c=lang(
"quality_"..b)..lang("ui_1794")a._label:setText(c)local d=ccc3(g.qualityColourConst.getColourByQualityId(b))a._label:
setColor(d)end end end)_R("game/modules/godArmRaffle/show/GodArmGetTenPanel",function(...)module(...,_SU"BasePanel",_PS)
GodArmRaffleProxy=_RM"godArmRaffle.GodArmRaffleProxy"GodArmRaffleConst=_RC"GodArmRaffleConst"GodArmRaffleNewItem=_RM
"godArmRaffle.item.GodArmRaffleNewItem"GodArmShowHighPanel=_RM"godArmRaffle.show.GodArmShowHighPanel"UIEffectUtil=require
"ui.UIEffectUtil"RaffleTipsItem=_RM"raffle.RaffleTipsItem"FrameRate=60 function dispose(a)a._proxy=nil a._raffle_id=nil a.
_original_data=nil a._cur_index=nil a._template_id=nil a._items=nil a._cur_pos=nil a._signal_hero=nil a._signal_effect_pos=
nil g.assetManager:removeSpriteFrame"jsonUI/uiSourcePkg/recuit"if a.item_tip~=nil then a.item_tip:dispose()a.item_tip:
removeFromParentAndCleanup(true)a.item_tip=nil end if a._quit_call_back then a._quit_call_back()end if a.arm_juanzhou then a.
arm_juanzhou:removeFromParentAndCleanup(true)a.arm_juanzhou=nil end if a.arm_chuxian then a.arm_chuxian:
removeFromParentAndCleanup(true)a.arm_chuxian=nil end a._quit_call_back=nil g.numberUtil:killAllMotions()a:removeRes()super.
dispose(a)end function removeRes(a)g.assetManager:removeRes"raffle/choujiangTX_juanzhou"g.assetManager:removeRes
"raffle/choujiangTX_shilian_up"g.assetManager:removeRes"raffle/choujiangTX_shilian_down"g.assetManager:removeRes
"raffle/choujiangTX_beiguang"end _B(_M,"removeAllItems",5152)function loadRes(a)g.assetManager:loadRes
"raffle/choujiangTX_juanzhou"g.assetManager:loadRes"raffle/choujiangTX_shilian_up"g.assetManager:loadRes
"raffle/choujiangTX_shilian_down"g.assetManager:loadRes"raffle/choujiangTX_beiguang"end function ctor(a,b,c)super.ctor(a)a.
_proxy=GodArmRaffleProxy:ins()g.assetManager:addSpriteFrame"jsonUI/uiSourcePkg/recuit"if c and type(c)=="table"then a.
_raffle_id=c[1]a._panel_type=c[2]a._original_data=c[3]a._quit_call_back=c[4]end end _B(_M,"showFinished",2725)function
initLayout(a)a._panel=g.baseJsonUI:new"UI_godarm_recruit_tenBg"a:addWidget(a._panel)a.bg_path_arm=g.resPathConst.PublicSource
.."big/big_bg_jiuguan.jpg"a.tfd_copper=a._panel:getUIByName"Label_3_0"a.img_title=a._panel:getUIByName"Image_titleBg"a._bg=a.
_panel:getUIByName"Panel_2"a.img_bg=a._panel:getUIByName"Image_bg"a.img_bg:loadTexture(a.bg_path_arm)a._signal_effect_pos=
ccp(570,230)a.pro_luck=a._panel:getUIByName"Image_luckProgress"a.probar_luck=a._panel:getUIByName"ProgressBar_5"a.tfd_luck=a.
_panel:getUIByName"Label_luckJinDu"a.tfd_pro_luck=a._panel:getUIByName"Label_luckName"g.util.addLabelStrokeHex(a.tfd_luck,
"4d2c0f")g.util.addLabelStrokeHex(a.tfd_pro_luck,"4d2c0f")a.pro_luck:setVisible(false)a.tfd_pro_luck:setVisible(false)local b
=a._proxy:getMaxLuckNum(a._raffle_id)if b>0 then a._cur_luck_num=a._proxy:getCurLuckNum(a._raffle_id)a._per_luck=a._proxy:
getPerLuckNum(a._raffle_id)a:updateLuck(a._per_luck)a._show_luck=true end local c,d=a._proxy:getRewardCopperByIdAndType(a.
_raffle_id,GodArmRaffleConst.RAFFLE_MULTILE)a.tfd_copper:setText(string.format(lang"raffle_limit_title",d))a:readyPlayItem()a
:playJuanzhouEffect()a.bgCanTouch=false a._bg:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_ENDED then if a.bgCanTouch
==true then a:backHandler()end end end)a:whiteBg()end _B(_M,"setAllChildPanelVisible",2162,"whiteBg",7162,"playWhiteBg",6403)
function playJuanzhouEffect(a,b,c)a:setAllChildPanelVisible(true)a:playItem()if true then return end end function blackBg(a)a
.lay_bg=CCLayerColor:create(ccc4(0,0,0,60),g.config.designSize.width+500,g.config.designSize.height+1500)a.lay_bg:setColor(
ccc3(0,0,0))a.lay_bg:setOpacity(.6*255)a.lay_bg:setPosition(ccp(-100,-500))a.lay_bg:setAnchorPoint(ccp(0,0))a._panel:addNode(
a.lay_bg)end _B(_M,"playBgFade",6465)function readyPlayItem(a)a._cur_index=1 a._cur_pos=ccp(40,285)a:removeAllItems()if
GodArmRaffleConst.RAFFLE_SIGNAL==a._panel_type or GodArmRaffleConst.RAFFLE_MULTILE==a._panel_type then a._original_data=a.
_proxy:getRaffleData()end end function getCurPlayData(a,b)if not b then return end local c,d,e if GodArmRaffleConst.
RAFFLE_NEW_ITEM==a._panel_type then c=b[1]d=b[2]e=b[3]else c=g.priceTypeConst.ITEM for f,h in pairs(b)do d=tonumber(f)e=h end
end return c,d,e end function playItem(a)if not a._original_data then return end while a._original_data[a._cur_index]do local
b=a._original_data[a._cur_index]local c,d,e=a:getCurPlayData(b)if d then a:showMultileHero(d)else a._cur_index=a._cur_index+1
end end a:setOutSideClose(true)a.bgCanTouch=true if a._show_luck then a.pro_luck:setVisible(true)a.tfd_pro_luck:setVisible(
true)a:updateLuck(a._cur_luck_num,nil)end if true then return end end function showMultileHero(a,b)local c=
GodArmRaffleNewItem:new()c:setTemplateId(b)c:setPosition(a._cur_pos)c:setBgScale(.6)c:setZOrder(50)table.insert(a._items,c)a.
_panel:addChild(c,50)a._cur_index=a._cur_index+1 if 0==(a._cur_index-1)%5 then a._cur_pos=ccp(40,85)else a._cur_pos.x=a.
_cur_pos.x+200 end a:setAllHeroItemVisible(true)c:setOpacity(255)end function playItemEffect(a,b,c,d,e)a:showMultileHero(e)a:
setAllHeroItemVisible(true)if c then c()end if true then return end end function quitFromHigh(a)a:playItem()end function
playLuckTip(a,b,c)a:updateLuck(a._cur_luck_num,nil)if true then return end end function updateLuck(a,b,c)if a._raffle_id==
GodArmRaffleConst.RAFFLE_GOD_ID then a.max_luck_num=a._proxy:getMaxLuckNum(a._raffle_id)a.probar_luck:setPercent(b/a.
max_luck_num*100)a.tfd_luck:setText(b.."/"..a.max_luck_num)if c~=nil then local d={label=a.tfd_luck,startNumber=c,endNumber=b
,motionTime=.5,motionSection=10,maxScale=1.3,strfmt="%d".."/"..a.max_luck_num}g.numberUtil:numberMotion(d)end end end _B(_M,
"setAllHeroItemVisible",3399)function close(a)g.moduleManager.close(g.panelNameConst.godArmRafflePanel)super.close(a)end
function backHandler(a)g.moduleManager.close(g.panelNameConst.godArmRafflePanel)g.moduleManager.close(g.panelNameConst.
godArmGetTenPanel)end function getName(a)return g.panelNameConst.godArmGetTenPanel end end)_R(
"game/modules/godArmRaffle/show/GodArmRaffleShowPanel",function(...)module(...,_SM"raffle.RaffleVipShowPanel",_PS)
GodArmRaffleProxy=_RM"godArmRaffle.GodArmRaffleProxy"GodArmRaffleConst=_RC"GodArmRaffleConst"function addNoter(a
)regNotification(g.noteConst.NOTE_GODARM_RAFFLE_SUCCESS,a.cbRaffleSucess,a)regNotification(g.noteConst.
NOTE_GODARM_RECOVERY_TIME_END,a.timeendNoter,a)end function ctor(a,b,c) super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.delayOpen=0 a.flag_first=true a.luck_per=c.luck_per
a._raffle_id=c.raffle_id a._raffle_type=c.raffle_type c.typeid=0 c.notTouchOutSide=true super.ctor(a,b,c)a:setOutSideClose(
true,true)end _B(_M,"showFinished",137)function _initLayout(a)a._ui=g.baseJsonUI:new"UI_current_reward2"a._ui:addEvent(a:
createTabEvent())a._ui:addTouchBeginSoundMap(a:createTabSound())a:whiteBg()a.mainLayer:addChild(a._ui)local b=a._ui:
getUIByName"Panel_again"b:setVisible(false)local c=a._ui:getUIByName"Panel_have"c:setVisible(false)local d=a._ui:getUIByName
"Button_openAll"d:setVisible(false)local e=a._ui:getUIByName"Button_confirm"e:setVisible(false)local f=a._ui:getUIByName
"Button_buyMore"f:setVisible(false)a.panel_hide=a._ui:getUIByName"Panel_hide"a.img_bg=a._ui:getUIByName"Image_bg"a.img_bg:
setVisible(true)a.panel_hide:setVisible(false)a.panel_hide:setZOrder(4)a.tfd_title=a._ui:getUIByName"Label_choujiang"a.
tfd_title:setVisible(true)a._img_titleBg=a._ui:getUIByName"Image_gongxihuode"a._itemContainerParent=a._ui:getUIByName
"Panel_icon"a._itemContainer=Layout:create()a._itemContainerParent:addChild(a._itemContainer)a.label_luck=a._ui:getUIByName
"Panel_luck"a.probar_luck=a._ui:getUIByName"ProgressBar_7"a.tfd_pro_luck=a._ui:getUIByName"Label_luck"a.label_luck:
setVisible(false)a.openBox=a._ui:getUIByName"Panel_show"a.lb_tips1=a._ui:getUIByName"Label_tips1"a.lb_tips2=a._ui:getUIByName
"Label_tips2"a.lb_tips3=a._ui:getUIByName"Label_tips3"g.util.addLabelStrokeHex(a.lb_tips2,"4d2c0f")g.util.addLabelStrokeHex(a
.lb_tips3,"4d2c0f")a.lb_tips3:setText(lang"ui_1814")a.lb_times=a._ui:getUIByName"Label_times"a.btn_open1=a._ui:getUIByName
"Button_open1"a.btn_open10=a._ui:getUIByName"Button_open10"local h="jsonUI/publicSource/button/public_button_zaizhaoyici.png"
a.btn_open1:loadTextureNormal(h)local i="jsonUI/publicSource/button/public_button_zaizhaowuci.png"a.btn_open10:
loadTextureNormal(i)a.img_gold1=a._ui:getUIByName"Image_gold1"a.img_gold10=a._ui:getUIByName"Image_gold10"a.lb_num1=a._ui:
getUIByName"Label_num1"a.lb_num10=a._ui:getUIByName"Label_num10"local j=g.resPathConst.PublicSource..
"big/public_big_godarm.jpg"a.img_bg:loadTexture(j)a.tabListUI=a._ui:getUIByName"ListView_4"a.tabList=
ListViewWithBaseCellAdapter:new()a:setBtnVisible(false)a.openBox:setPositionY(20)a.label_luck:setPositionY(135)a:blackBg()a:
updateLayer()end function updateLayer(a)a._proxy=GodArmRaffleProxy:ins()local b,c=a._proxy:getRewardCopperByIdAndType(a.
_raffle_id,a._raffle_type)a.tfd_title:setText(string.format(lang"raffle_limit_title",c))a._max_luck=a._proxy:getMaxLuckNum(a.
_raffle_id)a._cur_luck=a._proxy:getCurLuckNum(a._raffle_id)if#a.items<=6 then a.tabListUI:setSize(CCSize(700,310))a.tabListUI
:setPosition(ccp(-220,-150))a.tabList:regUI(a.tabListUI,RaffleVipShowCell,150,10,3,130,20)else a.tabListUI:setSize(CCSize(800
,310))a.tabListUI:setPosition(ccp(-390,-150))a.tabList:regUI(a.tabListUI,RaffleVipShowCell,150,10,5,130,20)end local d=
function()a:startMotion()end if a.flag_first==true then a:playJuanzhou(d)else d()end a:updateCost()end function updateLuck(a,
b,c)local d=b if b>=a._max_luck then d=a._max_luck end a.probar_luck:setPercent(d/a._max_luck*100)a.tfd_pro_luck:setText(b..
"/"..a._max_luck)a.label_luck:setVisible(true)end function updateCost(a)local b=a._proxy:getIsFree(a._raffle_id)local c=a.
_proxy:getCostTipsByIdAndType(a._raffle_id,GodArmRaffleConst.RAFFLE_SIGNAL)local d=ccc3(0xdc,0x37,0x37)local e=ccc3(0xec,0xd7
,0xb7)if b then a.img_gold1:setVisible(false)a.lb_num1:setText(lang"ui_644")a.lb_num1:setColor(ccc3(0x2f,0xf1,0x35))a.lb_num1
:setPositionX(40)else a.img_gold1:setVisible(true)a.img_gold1:loadTexture(c.pic)a.img_gold1:setScale(c.scale)a.lb_num1:
setText(c.cost)a.lb_num1:setPositionX(80)if c.less_item==true and c.less_coin then a.lb_num1:setColor(d)else a.lb_num1:
setColor(e)end end local f=a._proxy:getCostTipsByIdAndType(a._raffle_id,GodArmRaffleConst.RAFFLE_MULTILE)a.img_gold10:
loadTexture(f.pic)a.img_gold10:setScale(f.scale)a.lb_num10:setText(f.cost)if f.less_item==true and f.less_coin then a.
lb_num10:setColor(d)else a.lb_num10:setColor(e)end a.costTypeTen=f.cost_type local g,h,i=a._proxy:getLeftHighTimes(a.
_raffle_id)if g>0 then a.lb_tips1:setVisible(true)a.lb_times:setVisible(true)a.lb_times:setText(g)a.lb_tips2:setText(lang
"ui_552")a.lb_tips3:setPositionX(306)else a.lb_tips1:setVisible(false)a.lb_times:setVisible(false)a.lb_tips2:setText(lang
"ui_2361")a.lb_tips3:setPositionX(220)end end _B(_M,"playJuanzhou",2763)function _moveRewardMotion(a,b,c,d,e,f)for g=1,#e do
if e[g].initItem and not e[g].iconItem then e[g]:initItem(e[g]._data or e[g].data)end e[g]:setOpacity(255)end d=#e+1 if d>#e
then a.tabList:setTouchMovedEnabled(true)a:setButtonsTouchable(true)f()a:setBtnVisible(true)a.flag_first=false a:updateLuck(a
._cur_luck,nil)a.luck_per=a._cur_luck a:setOutSideClose(true,true)return end local h=e[d]local i=UIEffectUtil:
playArmatureOnce("wupinhuode_wupindonghua_1",nil,ccp(85,65),1,h,nil,function()h:initItem()end)i:setScale(1.2)local j=120
local k=120 local l=h:getPositionX()local m=h:getPositionY()h:setPosition(ccp(j,k))local n=CCArray:create()n:addObject(
CCMoveTo:create(c/2,ccp(l,m)))local o=CCCallFunc:create(function()local a=UIEffectUtil:playArmatureOnce("wupinhuode_uibao_1",
nil,ccp(85,65),2,h,2)a:setScale(1.2)end)n:addObject(o)local p=CCCallFunc:create(function()h:setOpacity(255)local g=function()
d=d+1 a:_moveRewardMotion(b,c,d,e,f)end a:checkSpecialItem(index,h,g)end)n:addObject(p)h:runAction(CCSequence:create(n))end
function setBtnVisible(a,b)a.openBox:setVisible(b)end function setButtonsTouchable(a,b)a.btn_open1:setVisible(b)a.btn_open10:
setVisible(b)end function checkSpecialItem(a,b,c,d)local e=false local f=c.data[2]local h=g.itemFactory:getRecord(f)if h then
local i=h.quality or 0 local j=false local k=g.itemFactory:getItemTypeByTid(f)if g.itemConsts.ITEM_TYPE_GOD==k and tonumber(i
)>=g.itemQualityConst.ITEN_QUALITY_ORANGE then e=true end end if e then local l=function()if a._ui then g.util:
performWithDelay(a._ui,d,.1)end end local m={}m.type=g.priceTypeConst.ITEM m.id=f m.call_back=l g.moduleManager.open(g.
panelNameConst.gainSignalItemShowPanel,m)else d()end end _B(_M,"timeendNoter",597)function cbRaffleSucess(a,b)AudioEngine.
playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)a.rewards={}a.items={}local c=a._proxy:getRaffleData()for d,e in pairs(c)do
local f,h,i,j=g.util:parseDrops(e)g.rewardManager:addRewardsByFixTb(h,false)local k=g.util:parseDropsToTable(e)table.insert(a
.rewards,k[1])table.insert(a.items,k[1])end a:resetLayer()end function resetLayer(a)a.luck_per=a._proxy:getPerLuckNum(a.
_raffle_id)a:removeAllItems()a:updateLayer()end function buyHandler(a)a._raffle_type=GodArmRaffleConst.RAFFLE_SIGNAL if a.
_proxy:sendOneRaffleServer(a._raffle_id)then if a.float_soundid then AudioEngine.stopEffect(a.float_soundid)end end end
function buyTenHandler(a)a._raffle_type=GodArmRaffleConst.RAFFLE_MULTILE if a.float_soundid then AudioEngine.stopEffect(a.
float_soundid)end a._proxy:sendMultiRaffleServer(a._raffle_id,a.costTypeTen)end function backHandler(a)g.moduleManager.close(
g.panelNameConst.godArmRaffleShowPanel)end function createTabEvent(a)local b={}b.Button_open1=function()a:buyHandler()end b.
Button_open10=function()a:buyTenHandler()end return b end function createTabSound(a)local b={}b.Button_open1=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_open10=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function getName(a)return g.
panelNameConst.godArmRaffleShowPanel end if not
_patchedDeepAudit3V1_scripts_game_modules_godArmRaffle_show_GodArmRaffleShowPanel_lua then
_patchedDeepAudit3V1_scripts_game_modules_godArmRaffle_show_GodArmRaffleShowPanel_lua=true pcall(function()if
GodArmRaffleProxy and not GodArmRaffleProxy._patchedAudit3GodArmProxy then GodArmRaffleProxy._patchedAudit3GodArmProxy=true
local a=GodArmRaffleProxy.onResponseOneRaffle function GodArmRaffleProxy.onResponseOneRaffle(b,c,d,e)if type(c)~="table"or
not c.reward then return end return a(b,c,d,e)end local b=GodArmRaffleProxy.onResponseMultiRaffle function GodArmRaffleProxy.
onResponseMultiRaffle(a,c,d,e,f)if type(c)~="table"or not c.reward then return end return b(a,c,d,e,f)end end end)function
onBagDataChange(a)if not a._proxy then return end a._proxy._cost_items={}a._proxy:resetAllCostTips()a:updateCost()end
function addNoter(a)regNotification(g.noteConst.NOTE_GODARM_RAFFLE_SUCCESS,a.cbRaffleSucess,a)regNotification(g.noteConst.
NOTE_GODARM_RECOVERY_TIME_END,a.timeendNoter,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagDataChange,a)end function
removeNoter(a)removeNotification(g.noteConst.NOTE_GODARM_RAFFLE_SUCCESS,a)removeNotification(g.noteConst.
NOTE_GODARM_RECOVERY_TIME_END,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end end end)_R(
"game/modules/godArmRaffle/show/GodArmShowHighPanel",function(...)module(...,_SU"BasePanel",_PS)GodArmRaffleNewItem=_RM
"godArmRaffle.item.GodArmRaffleNewItem"BaseSkillIcon=_RS"icon.BaseSkillIcon"LabelTyperDecorate=require"ui.LabelTyperDecorate"
UIEffectUtil=require"ui.UIEffectUtil"FrameRate=60 function dispose(a)a._template_id=nil a._item_id=nil a.heroInfo=nil a:
removeSignalGodArm()a:removeRes()super.dispose(a)end function removeSignalGodArm(a)if a._signal_god_arm then a.
_signal_god_arm:dispose()a._signal_god_arm:removeFromParentAndCleanup(true)end a._signal_god_arm=nil end function ctor(a,b,c)
super.ctor(a) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end if c and type(c)=="table"then a._template_id=c[1]a._item_id=c[2]a._cb=c[3]a._type=c[4]a._mul=c.mul a.bg_path=g.
resPathConst.PublicSource.."big/big_bg_jiuguan.jpg"a._blackbg=c.black_bg a._audio=c.audio end a:loadRes()end function
showFinished(a)super.showFinished(a)a:initLayout()end function initLayout(a)a._panel=g.baseJsonUI:new
"UI_godarm_recruit_goodHero"a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:
createTabSound())a._bg=a._panel:getUIByName"Image_bg"a._bg:setVisible(true)a._img_deco=a._panel:getUIByName"Image_deco"a.
_img_deco:setZOrder(5)a._panel_item=a._panel:getUIByName"Panel_hero"a._lb_item_name=a._panel:getUIByName"Label_name"a._lb_des
=a._panel:getUIByName"Label_heroDes2"a._img_des=a._panel:getUIByName"Image_jianjie"a._lb_quality=a._panel:getUIByName
"Label_qualificationNum"a._img_quality=a._panel:getUIByName"Image_zizhi"a.img_lineL=a._panel:getUIByName"Image_pointL"a.
img_line=a._panel:getUIByName"Image_line"a._img_location=a._panel:getUIByName"Image_dingwei"a._lb_location=a._panel:
getUIByName"Label_heroDes"a._lb_location:setText""g.util.addLabelStrokeHex(a._lb_item_name,"000000")g.util.addLabelStrokeHex(
a._lb_des,"000000")g.util.addLabelStrokeHex(a._lb_location,"000000")g.util.addLabelStrokeHex(a._lb_quality,"000000")if a.
bg_path then a._bg:loadTexture(a.bg_path)end if a._blackbg==true then a._bg:setOpacity(0)a:blackBgDown()end a._panel_2=a.
_panel:getUIByName"Panel_2"a._panel_2:setZOrder(30)a.scaleFlag=1 if a._type==true then a.scaleFlag=-1 a._bg:setOpacity(0)end
a._signal_effect_pos=ccp(a._panel_item:getPositionX()+30,a._panel_item:getPositionY()+50)a._config=g.itemFactory:getRecord(a.
_template_id)a:blackBg()a:playItem()a:showItemInfo()a._img_deco:setVisible(true)a:setAllChildPanelVisible(true)end function
playItem(a)a._signal_god_arm=GodArmRaffleNewItem:new()a._signal_god_arm:setTemplateId(a._template_id)a._signal_god_arm:
setPosition(ccp(a._signal_effect_pos.x,a._signal_effect_pos.y+150))a._signal_god_arm:setAnchorPoint(ccp(.5,.5))a.
_signal_god_arm:setZOrder(10)a._panel:addChild(a._signal_god_arm)end function showItemInfo(a)local b=a._config.name local c=a
._config.quality local d=a._config.brief local e=ccc3(g.qualityColourConst.getColourByQualityId(c))local f=g.
qualityColourConst.getColorNameById(c)a._lb_quality:setText(a._config.item_class)a._img_quality:setOpacity(0)a._lb_quality:
setOpacity(0)a._lb_item_name:setOpacity(0)a._img_des:setVisible(false)a._lb_location:setVisible(false)a.img_lineL:setVisible(
false)a.img_lineL:setPosition(ccp(a.img_lineL:getPositionX()+200,a.img_lineL:getPositionY()))a._lb_location:setPosition(ccp(a
._lb_location:getPositionX()+200,a._lb_location:getPositionY()))a._img_des:setPosition(ccp(a._img_des:getPositionX()+200,a.
_img_des:getPositionY()))a.img_line:setVisible(false)a.img_line:setPosition(ccp(a.img_line:getPositionX()-243+28,a.img_line:
getPositionY()))a._img_location:setPosition(ccp(a._img_location:getPositionX()-52,a._img_location:getPositionY()))a.
_img_location:setVisible(false)a._lb_des:setText(a._config.des)a._item_id=nil a._lb_item_name:setText(a._config.name)a.
_lb_item_name:setColor(e)a._lb_item_name:setPosition(ccp(a._lb_item_name:getPositionX()-35,a._lb_item_name:getPositionY()))
local h=a._lb_item_name:getContentSize().width a._bg:setTouchEnabled(false)a._bg:addTouchEventListener(function(b,c)a:
backHandler()end)a:playItemEffect()local i=a._config.progress_sound if i then AudioEngine.playEffectByID(i)end end function
playShadowEffect(a,b,c)local d=a._signal_effect_pos if a._signal_god_arm==nil then a._signal_god_arm=GodArmRaffleNewItem:new(
)a._panel:addChild(a._signal_god_arm)end a._signal_god_arm:setAnchorPoint(ccp(.5,.3))a._signal_god_arm:scanAndNameVisible(
false)a._signal_god_arm:setTemplateId(b)a._signal_god_arm:setPosition(d)a._signal_god_arm:setScale(.7)a._signal_god_arm:
setPosition(d)local e=g.itemFactory:getRecord(b)local f=CCArray:create()f:addObject(CCScaleTo:create(4/FrameRate,4*.5))f:
addObject(CCScaleTo:create(32/FrameRate,4.2*.5))f:addObject(CCEaseBounceOut:create(CCScaleTo:create(4/FrameRate,1.2)))local h
=function()a:shakeScreen()a:playDownSmoke()a._signal_god_arm:setScale(1.16*1.2)end f:addObject(CCCallFunc:create(h))a.
_signal_god_arm:runAction(CCSequence:create(f))end _B(_M,"playDownSmoke",192)function adjustmentPos(a,b)if b>0 then local c,d
=a.img_lineL:getPosition()a.img_lineL:setPosition(ccp(c-b,d))a._lb_des:setPosition(ccp(a._lb_des:getPositionX()-b,a._lb_des:
getPositionY()))a._img_location:setPosition(ccp(a._img_location:getPositionX()-b,a._img_location:getPositionY()))local e,f=a.
img_line:getPosition()a.img_line:setPosition(ccp(e-b,f))a._lb_location:setPosition(ccp(a._lb_location:getPositionX()-b,a.
_lb_location:getPositionY()))a._img_des:setPosition(ccp(a._img_des:getPositionX()-b,a._img_des:getPositionY()))end end _B(_M,
"blackBg",7415,"setAllChildPanelVisible",933,"blackBgDown",6994,"shakeScreen",7394,"showPointOutside",7455)function
playItemEffect(a)a._signal_god_arm:setVisible(true)a._img_quality:setOpacity(255)a._lb_quality:setOpacity(255)a._lb_item_name
:setOpacity(255)a.img_lineL:setPositionX(a.img_lineL:getPositionX()-200)a.img_lineL:setVisible(true)a._lb_location:
setPositionX(a._lb_location:getPositionX()-200)a._lb_location:setVisible(true)a._lb_location:setText(a._config.location)a.
_img_des:setPositionX(a._img_des:getPositionX()-200)a._img_des:setVisible(true)a.img_line:setPositionX(a.img_line:
getPositionX()+215)a.img_line:setVisible(true)a._img_location:setPositionX(a._img_location:getPositionX()+52)a._img_location:
setVisible(true)a.lay_bg:setOpacity((a._type==true and.85 or.7)*255)a:allActionOver()if true then return end end _B(_M,
"playEffectGood",192,"playBgFade",4492,"playEffectGoodRight",192,"allActionOver",1267)function backHandler(a)if a._cb~=nil
then a._cb()end sendNotification(g.noteConst.NOTE_RAFFLE_SHOW_HERO,nil)a:close()end _B(_M,"createEventTable",533,
"createTabSound",533)function getName(a)return g.panelNameConst.godArmShowHighPanel end if not
_patchedRecheck4LoadRes_scripts_game_modules_godArmRaffle_show_GodArmShowHighPanel_lua_V1 then
_patchedRecheck4LoadRes_scripts_game_modules_godArmRaffle_show_GodArmShowHighPanel_lua_V1=true function loadRes(a)g.
assetManager:addSpriteFrame"jsonUI/uiSourcePkg/recuit"g.assetManager:loadRes"raffle/Bossxz_bomb"g.assetManager:loadRes
"raffle/Bossxz_jinengming"g.assetManager:loadRes"raffle/Bossxz_languang"g.assetManager:loadRes"raffle/Bossxz_lizi"g.
assetManager:loadRes"heroProgress/baowuhuodeTX_down"g.assetManager:loadRes"heroProgress/baowuhuodeTX_up"end function
removeRes(a)g.assetManager:removeSpriteFrame"jsonUI/uiSourcePkg/recuit"g.assetManager:removeRes"raffle/Bossxz_bomb"g.
assetManager:removeRes"raffle/Bossxz_jinengming"g.assetManager:removeRes"raffle/Bossxz_languang"g.assetManager:removeRes
"raffle/Bossxz_lizi"g.assetManager:removeRes"heroProgress/baowuhuodeTX_down"g.assetManager:removeRes
"heroProgress/baowuhuodeTX_up"end end if not _patchedRecheck4GodArmHighShadowV1 then _patchedRecheck4GodArmHighShadowV1=true
function playShadowAct(a,b)a:playShadowEffect(a._template_id)if b then a:setAllChildPanelVisible(true)b()end if a.
_signal_god_arm and not tolua.isnull(a._signal_god_arm)then a._signal_god_arm:setVisible(true)end end end end)
