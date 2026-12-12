local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/vip/VipCheckPanel",function(...)module(...,_SU"BasePanel",_PS)_B(_M,"ctor",2787)
function initPanel(a)a:setBlackBg()a.panel=g.baseJsonUI:new("UI_vip_check_id")a:addWidget(a.panel)a:initComp()end function
initComp(a)local b=a.panel:getUIByName("Label_content1")local c=a.panel:getUIByName("Button_confirm")local d=nil if a.data
then d=a.data c:setTitleText(lang("translate_2355"))end b:setText(d or lang("translate_1724"))a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local b={}b["Button_cancel"]=
function()a:close()end b["Button_confirm"]=function()g.SDKUtil.enterUserCenter()a:close()end return b end _B(_M,
"createTabSound",3340)function getName(a)return g.panelNameConst.vipCheckPanel end end)_R(
"game/modules/vip/VipFirstRechargePanel",function(...)module(...,_SU"BasePanel",_PS)VipProxy=_RM"vip.VipProxy"_B(_M,"dispose"
,994,"addNoter",2,"removeNoter",2)function ctor(a)super.ctor(a)if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end g.moduleManager.open(g.panelNameConst.actFirstGiftPanel)end function initLayout(a
)g.assetManager:addSpriteFrameByName("UI_vip")a._panel=g.baseJsonUI:new("UI_vip_first_recharge")a:addWidget(a._panel)a._panel
:addEvent(a:createTabEvent())a._img_reward=a._panel:getUIByName("Image_reward")a:updateReward()end function updateReward(a)a.
_img_reward:removeAllChildren()local b=a._proxy:getFirstPayReward()local c=20 local d=80 local e=-35 local f={}if b then
local h=#b if h>0 then if 0==h%2 then local i=h/2 local j=i*(d+c)while(h>0)do f[h]=j h=h-1 j=j-d-c end else local k=(h+1)/2
local l=(k-1)*(d+c)-d*0.5 while(h>0)do f[h]=l h=h-1 l=l-d-c end end end local m=1 for n,o in pairs(b)do local p=g.
priceIconFactory:createIconByTable(o,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_FLOAT)p:setPosition(ccp(f[m],e))
a._img_reward:addChild(p)m=m+1 end end end _B(_M,"rechargeHandler",2)function createTabEvent(a)local b={}b["Button_close"]=
function(...)a:close()end b["Button_recharge"]=function(...)a:rechargeHandler()end return b end function getName(a)return g.
panelNameConst.vipFirstPanel end end)_R("game/modules/vip/VipGiftCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(
_M,"dispose",1643)function ctor(a)super.ctor(a)a._size=CCSize(100,100)a:setSize(a._size)a:setTouchEnabled(false)end _B(_M,
"setData",3007)function updateCell(a)if a._item then a._item:removeFromParentAndCleanup(true)end a._item=nil a._item=g.
priceIconFactory:createIconByTable(a._data,a._data[4]or g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,
true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a:addChild(a._item)end _B(_M,"setSelected",2,"cancelSelected",2)end)_R(
"game/modules/vip/VipPanel",function(...)module(...,_SU"BasePanel",_PS)VipProxy=_RM"vip.VipProxy"UIEffectUtil=_RU
"UIEffectUtil"_recharge_type="recharge"_privilege_type="privilege"PageNavigator=_RU"PageNavigatorUI"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
VipPrivilegePageCell=_RM"vip.vipPrivilege.VipPrivilegePageCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
VipChargeCell=_RM"vip.vipCharge.VipChargeCell"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"function addNoter(a
)regNotification(g.netConst.CS_USER_BUYVIPGIFT,a.updateVipGift,a)regNotification(g.noteConst.NOTE_VIP_GIFT_FRESH,a.
updateVipGift,a)regNotification(g.noteConst.USER_DATA_CHANGE,a.updateDesPanel,a)end function removeNoter(a
)removeNotification(g.netConst.CS_USER_BUYVIPGIFT,a)removeNotification(g.noteConst.USER_DATA_CHANGE,a)removeNotification(g.
noteConst.NOTE_VIP_GIFT_FRESH,a)end function loadRes(a)g.assetManager:loadRes("vip/chongzhiTX_saoguang")g.assetManager:
loadRes("vip/chongzhiTX_yuanbao")g.assetManager:loadRes("vip/chongzhiTX_yueka")end function removeRes(a)g.assetManager:
removeRes("vip/chongzhiTX_saoguang")g.assetManager:removeRes("vip/chongzhiTX_yuanbao")g.assetManager:removeRes(
"vip/chongzhiTX_yueka")end function dispose(a)sendNotification(g.noteConst.MAIN_UI_VISIBLE,true)a.proxy=nil a._panel=nil a.
_recharge_type=nil a._privilege_type=nil a._paneltype=nil a._privilege_panel=nil a._btn_buy_all_vip=nil a._buyingAllVip=nil if a._spine_qizi then a._spine_qizi:dispose(
)end a:removeChargeListView()a:removePrivilegeListView()a:removeNoter()a._resourcesUI:dispose()g.assetManager:
removeSpriteFrame("jsonUI/uiSourcePkg/UI_vip")a:removeRes()super.dispose(a)end function ctor(a,b)super.ctor(a,b)a._paneltype=
a._recharge_type a._proxy=VipProxy:ins()a._proxy:checkDataAvialable(function(...)sendNotification(g.noteConst.
NOTE_VIP_GIFT_FRESH,true)end)a:dataReady()end function dataReady(a)sendNotification(g.noteConst.MAIN_UI_VISIBLE,false)g.
assetManager:addSpriteFrame("jsonUI/uiSourcePkg/UI_vip")a:loadRes()a:initLayout()a:setBlackBg()a:addNoter()a:initResouceUI()a
:panelReady()end function initLayout(a)a._vipLv=a._proxy:getVip()a._max_level=a._proxy:getMaxVip()a._panel=g.baseJsonUI:new(
"UI_vip_main")a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._btn_recharge=a._panel:getUIByName(
"Button_recharge")a._btn_privilege=a._panel:getUIByName("Button_privilege")a._btn_vip_guest=a._panel:getUIByName(
"Button_vip_guest")a.label_tips=a._panel:getUIByName("Label_tips")g.util.addLabelStroke(a.label_tips,ccc3(0,0,0))a.
_btn_recharge:setVisible(false)a._btn_recharge:setTouchEnabled(false)a._btn_vip_guest:setVisible(false)a._btn_vip_guest:
setTouchEnabled(false)a._progresss_bar=a._panel:getUIByName("ProgressBar_14")a._privilege_panel=a._panel:getUIByName(
"Panel_vip")a._privilege_panel:setVisible(false)a._img_privilege_red=a._panel:getUIByName("Image_red")a._img_privilege_red:
setVisible(false)a:updateDesPanel()a:initRechargeListView()a:updateGiftRedState()a._panel:addTouchBeginSoundMap(a:
createTabSound())a.image_qizi=a._panel:getUIByName("Image_qizi")a.image_qizi:setVisible(false)a.image_tequan=a._panel:
getUIByName("Image_bg_tequan")local b=g.spineSpriteManager:getEffectSprite("qizi","qizi",1)b:setPosition(ccp(a.image_qizi:
getPosition()))b:setAnchorPoint(ccp(0.5,0.5))b:playAnimation("NORMAL",true)a.image_tequan:addChild(b)a._spine_qizi=b
UIEffectUtil:playArmature("chongzhiTX_saoguang","chongzhiTX_saoguang_big",ccp(0,0),0,a._btn_recharge)UIEffectUtil:
playArmature("chongzhiTX_saoguang","chongzhiTX_saoguang_big",ccp(0,0),0,a._btn_privilege)a._btn_buy_all_vip=Button:create()a._btn_buy_all_vip:loadTextures("jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png","jsonUI/publicSource/button/public_button_anniu5.png")a._btn_buy_all_vip:setName("Button_buyAllVip")a._btn_buy_all_vip:setScale(0.82)a._btn_buy_all_vip:setPosition(ccp(425,367))a._btn_buy_all_vip:setTitleText("Nhận hết")a._btn_buy_all_vip:setTitleFontSize(22)a._btn_buy_all_vip:setTitleColor(ccc3(255,255,255))if a._btn_buy_all_vip.enableTitleStroke then a._btn_buy_all_vip:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)end a._btn_buy_all_vip:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end a:buyAllVipGiftsHandler()end end)a._privilege_panel:addChild(a._btn_buy_all_vip,50)a:_updateBuyAllVipBtn()end _B(_M,"initResouceUI",4325)
function updateDesPanel(a)a._vipLv=a._proxy:getVip()if not a._lb_level or tolua.isnull(a._lb_level)then local b=a._panel:
getUIByName("Panel_vip_level")local c=0 a._lb_level=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,c)b:addChild(a._lb_level
)a._lb_level:setPosition(ccp(0,2))end a._lb_level:setText(a._vipLv)if not a._lb_next_level or tolua.isnull(a._lb_next_level)
then local d=a._panel:getUIByName("Panel_vip_nextLevel")local e=0 a._lb_next_level=g.baseNumberImage:new(g.numberImageConst.
VIP_TYPE,e)d:addChild(a._lb_next_level)a._lb_next_level:setPosition(ccp(0,-2))end local f=0 local h=""local i=a._panel:
getUIByName("Image_15")local j=a._panel:getUIByName("Panel_pay")local k=a._panel:getUIByName("Label_maxlevel")if a._vipLv>=a.
_max_level then local l=lang("vip_max_level_tip")local m=g.mainData.userdata.vip_exp local n=g.databaseManager.vipReader:
getChargeRequire(a._max_level)f=m*100/n h=string.format("%d/%d",m,n)j:setVisible(false)k:setText(lang("vip_reach_max_level"))
else local o=g.mainData.userdata.vip_exp local p=g.databaseManager.vipReader:getChargeRequire(a._vipLv+1)a._lb_next_level:
setText(a._vipLv+1)local q=string.format("%s%d",lang("vip_level_des1"),p-o)f=o*100/p h=string.format("%d/%d",o,p)a._panel:
getUIByName("Label_vipPay"):setText(q)a._panel:getUIByName("Label_next_level_name"):setText(lang("vip_level_des2"))j:
setVisible(true)k:setText("")end a._progresss_bar:setPercent(f)local r=a._panel:getUIByName("Label_exp")r:setText(h)end
function _startMotion(a)a._recharegeAdapter:setTouchMovedEnabled(false)local function b()a._recharegeAdapter:
setTouchMovedEnabled(true)end g.motionManager:showItemsByStep(a._recharegeAdapter:getShowAllCell(),b)end function
initRechargeListView(a)a:removeChargeListView()local b=nil if not a._rechargelistview then a._rechargelistview=a._panel:
getUIByName("ListView_recharge")b=true end a._rechargelistview:setVisible(true)a._rechargelistview:setTouchEnabled(true)a.
_recharegeAdapter=ListViewWithBaseCellAdapter:new()a._recharegeAdapter:regUI(a._rechargelistview,VipChargeCell,135,8,2,460,10
)local c=a._proxy:getAllPay()a._recharegeAdapter:resetData(c)if b then a:_startMotion()end end function removeChargeListView(
a)if a._recharegeAdapter then a._recharegeAdapter:dispose()a._recharegeAdapter=nil end end function initPrivilegeListView(a)a
:removePrivilegeListView()if not a._privilegelistview then a._privilegelistview=a._panel:getUIByName("ListView_vip")end a.
_privilegelistview:setTouchEnabled(true)a._pageNavigator=PageNavigator:new()a._pageNavigator:regUI(a._panel:getUIByName(
"Button_left"),a._panel:getUIByName("Button_right"),nil,nil,g.soundConst.SOUND_CHANGE_PAGE_BTN)a._privilegePageAdapter=
ListViewWithPageNavigatorAdapter:new()a._privilegePageAdapter:regInfo(a._privilegelistview,a._pageNavigator,1,
VipPrivilegePageCell,950)a._privilegePageAdapter:resetMoveTime(0)a._privilegePageAdapter:setTouchMovedEnabled(false)local b=a
._proxy:getVipData()a._privilegePageAdapter:refreshData(b)local c=a._proxy:getShowLowVipLevel()local d=a._vipLv if c and 0==c
then d=d+1 end a._privilegePageAdapter:resetPage(d)end function removePrivilegeListView(a)if a._privilegePageAdapter then a.
_privilegePageAdapter:dispose()a._privilegePageAdapter=nil end if a._pageNavigator then a._pageNavigator=nil end end function
switchPanel(a)local b=false if a._recharge_type==a._paneltype then a._paneltype=a._privilege_type a._rechargelistview:
setVisible(false)if not a._privilegePageAdapter then a:initPrivilegeListView()end a._privilegelistview:setVisible(true)a.
_privilege_panel:setVisible(true)a._btn_privilege:setVisible(false)a._btn_privilege:setTouchEnabled(false)a._btn_recharge:
setVisible(true)a._btn_recharge:setTouchEnabled(true)local c=require("game.modules.vipVisitant.EnVipVisitantProxy"):ins()b=c:
checkIsVipVisitant()elseif a._privilege_type==a._paneltype then a._paneltype=a._recharge_type a._privilege_panel:setVisible(
false)a._privilegelistview:setVisible(false)if not a._recharegeAdapter then a:initRechargeListView()end a._rechargelistview:
setVisible(true)a._btn_privilege:setVisible(true)a._btn_privilege:setTouchEnabled(true)a._btn_recharge:setVisible(false)a.
_btn_recharge:setTouchEnabled(false)end a._btn_vip_guest:setVisible(false)a:_updateBuyAllVipBtn()end function _getUnboughtVipGiftLevels(a)local lvs={}local total=0 local mv=a._proxy:getVip()for _,lv in ipairs(a._proxy:getVipData()or{})do local n=tonumber(lv)if n~=nil and n<=mv and not g.mainData.vipData:getStateByVipLv(n)then table.insert(lvs,n)total=total+(tonumber(a._proxy:getGiftCurrentPrice(n))or 0)end end return lvs,total end function _updateBuyAllVipBtn(a)if not a._btn_buy_all_vip or tolua.isnull(a._btn_buy_all_vip)then return end local lvs=a:_getUnboughtVipGiftLevels()local has=#lvs>0 a._btn_buy_all_vip:setTouchEnabled(has)g.util:shader(a._btn_buy_all_vip,has and 0 or 1,true)end function buyAllVipGiftsHandler(a)if a._buyingAllVip then return end local lvs,total=a:_getUnboughtVipGiftLevels()if#lvs==0 then a:_updateBuyAllVipBtn()return end local go=function()if a._buyingAllVip then return end if total>0 and not g.spendManager:checkIsEnoughByFixSingleData({g.priceTypeConst.GOLD,total},true)then return end a._buyingAllVip=true a._proxy:sendBuyAllVipGift(function()a._buyingAllVip=false a:_updateBuyAllVipBtn()end)end if total>0 then g.moduleManager.open(g.panelNameConst.spendGoldPanel,{cancelCb=nil,sureCb=go,tip1=string.format("Mua hết %d gói đặc quyền VIP (%d NB)?",#lvs,total),tip2="",spendNum=0,title=lang("prompt"),cancelBtnText=lang("cancel"),sureBtnText=lang("ok")})else go()end end function updateVipGift(a)if a._privilege_type==
a._paneltype then if a._privilegePageAdapter then local b=a._privilegePageAdapter:getCurShowFirstIndex()local c=a.
_privilegePageAdapter:getCellByIndex(b)if c then c:updateGift()end end end a:updateGiftRedState()a:_updateBuyAllVipBtn()end function
updateGiftRedState(a)local b=g.mainData.vipData:checkCanBuyGift()a._img_privilege_red:setVisible(b)end function
firstRechargeHandler(a)a:close()g.moduleManager.open(g.panelNameConst.actFirstGiftPanel)end function vipGuesetHandler(a)local b=
require("game.modules.vipVisitant.EnVipVisitantProxy"):ins()b:showVipVisitantView()end function createTabEvent(a)local b={}b[
"Button_close"]=function()a:close()end b["Button_privilege"]=function()a:switchPanel()end b["Button_recharge"]=function()a:
switchPanel()end b["Button_vip_guest"]=function()a:vipGuesetHandler()end return b end function createTabSound(a)local b={}b[
"Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_privilege"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Button_recharge"]
=g.soundConst.SOUND_CHAT_SEND_BTN b["Button_vip_guest"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"backPanel",
1272)function reOpen(a,b)a._paneltype=a._privilege_type a:switchPanel()end function getName(a)return g.panelNameConst.
vipPanel end end)_R("game/modules/vip/VipProxy",function(...)module(...,_SC"BaseProxy",_PS)BagConsts=_RM
"bag.BagConst.BagConsts"_platform="android"_isOpen=true _B(_M,"ins",951)function ctor(a)super.ctor(a)a._vipDesTab={}a.
_goodsInfo={}a:initQudaoTab()end _B(_M,"_moduleRequestMethodName",2,"_moduleRequestArgs",37)function essentialData(a)return{g
.mainData.userdata,g.mainData.vipData,g.mainData.monthCardData}end _B(_M,"parseData",36)function initQudaoTab(a)a.
_vip_qudao_tab={}a._vip_qudao_tab[1]=true a._vip_qudao_tab[2]=true a._vip_qudao_tab[3]=true a._vip_qudao_tab[4]=true a.
_vip_qudao_tab[5]=true a._vip_qudao_tab[6]=true a._vip_qudao_tab[7]=true a._vip_qudao_tab[8]=true a._vip_qudao_tab[9]=true a.
_vip_qudao_tab[10]=true a._vip_qudao_tab[11]=true a._vip_qudao_tab[12]=true a._vip_qudao_tab[13]=true a._vip_qudao_tab[14]=
true a._vip_qudao_tab[15]=true a._vip_qudao_tab[16]=true end function getQudaoChargeIsOpen(a,b)if a._vip_qudao_tab and b then
return a._vip_qudao_tab[tonumber(b)]end end function getCanOpenCharge()local a=true local b=g.loginHash.canPay if b and 0==
tonumber(b)then a=false end return a end function getVip(a)return tonumber(g.mainData.userdata.vip or 0)end function
getShowLowVipLevel(a)return a._show_low_vip_level end function getRechargeAccumAll(a)local b=a:getVip()local c=tonumber(g.
mainData.userdata.gold_recharge_accum_all or 0)if c<=0 and b>0 then return a:getChargeRequire(b)end return c end function
getFirstPayReward(a)return g.databaseManager.currentConfigReader:getFirstPayReward()end function getGoodsInfo(a)return a.
_goodsInfo end _B(_M,"getVipGiftBuyDataByLevel",36)function getVipDesTabs(a,b)if not a._vipDesTab[b]then a._vipDesTab[b]={}
local c,d=g.databaseManager.vipReader:getVipDes(b)if c and"table"==type(c)then for e,f in pairs(c)do local h={}h["str"]=f h[
"des"]="des"table.insert(a._vipDesTab[b],h)end end if d and"table"==type(d)then for i,j in pairs(d)do local k={}k["str"]=j k[
"des"]="des_add"table.insert(a._vipDesTab[b],k)end end end return a._vipDesTab[b]end _B(_M,"getChargeRequire",1359)function
getMaxVip(a)if not a._vipMaxLv then a._vipMaxLv=g.databaseManager.vipReader:getMaxVipLevel()end return a._vipMaxLv end
function getVipGift(a,b)return g.databaseManager.vipReader:getVipGif(b)end function getVipData(a)if not a._vip_data then a.
_vip_data={}local b=a:getMaxVip()for c=0,b do local d=g.databaseManager.vipReader:getIsShowInPanel(c)if d and 1==tonumber(d)
then table.insert(a._vip_data,c)if not a._show_low_vip_level then a._show_low_vip_level=c end end end end return a._vip_data
end function getAllPay(a)local b=g.SDKUtil.getPL()or a._platform local c=g.databaseManager.payReader:getPayByPlatform(b,a.
_isOpen)if not c then return{}end local d={1007,1008,1207,1208}if g.SDKUtil.getAppleReviewState()then d={1007,1008,1207,1208,
1013,1010}end local e={}local f=true for h,i in pairs(c)do f=true for j,k in ipairs(d)do if i["id"]==k then f=false break end
end if f then table.insert(e,i)end end return e end function getBuyLimitById(a,b)return g.databaseManager.payReader:
getBuyLimitById(b)end function getGiftOriginPrice(a,b)return g.databaseManager.vipReader:getGiftOriginPrice(b)end function
getGiftCurrentPrice(a,b)return g.databaseManager.vipReader:getGiftCurrentPrice(b)end function checkCanBuyVipGift(a,b)local c=
a:getGiftCurrentPrice(b)local d=g.spendManager:checkIsEnoughByFixSingleData({g.priceTypeConst.GOLD,c},true)if not d then return
false end local e=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)if e then return false end local f=g.mainData.bagData
:bagIsFullByBagType(BagConsts.BAG_ARM)if f then return false end return true end function sendGetVipGift(a,b)if a:checkCanBuyVipGift(b)then g.
network:sendMsg(g.netConst.CS_USER_BUYVIPGIFT,function(b,c)a:vipGiftResponse(b,c)end,{b})end end function vipGiftResponse(a,b
,c)local d=c[1]g.mainData.vipData:updateVipGiftDataByVipLv(d,true)local e=a:getGiftCurrentPrice(d)g.mainData.userdata:
delGoldRecharge(e)local f=a:getVipGift(d)local h=true local i={}if f then for j,k in pairs(f)do h=false table.insert(i,k)
local l=k[1]local m=k[3]if l and m then if g.priceTypeConst.COPPER==l then g.mainData.userdata:addCopper(m)end end end end if
h then g.tipsManager:showTextTips(lang("legion_no_reward_tips"))else g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,i)end sendNotification(g.netConst.CS_USER_BUYVIPGIFT)end function sendBuyAllVipGift(a,b)g.network:sendMsg("user.buyAllVipGift",function(c,d)a:onBuyAllVipGift(c,d,b)end,{})end function onBuyAllVipGift(a,b,c,d)local bought=(type(b)=="table"and type(b.bought)=="table")and b.bought or{}local totalGold=type(b)=="table"and tonumber(b.total_gold)or nil local calcGold=0 local rawRw={}for _,lv in ipairs(bought)do local n=tonumber(lv)if n~=nil then g.mainData.vipData:updateVipGiftDataByVipLv(n,true)calcGold=calcGold+(tonumber(a:getGiftCurrentPrice(n))or 0)local f=a:getVipGift(n)if f then for _,k in pairs(f)do table.insert(rawRw,k)if k[1]==g.priceTypeConst.COPPER and k[3]then g.mainData.userdata:addCopper(k[3])end end end end end local spend=totalGold or calcGold if spend>0 then g.mainData.userdata:delGoldRecharge(spend)end local merged=(#rawRw>0 and g.util:mergeRewards(rawRw))or rawRw if#merged>0 then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,merged)else g.tipsManager:showTextTips(lang("legion_no_reward_tips"))end sendNotification(g.netConst.CS_USER_BUYVIPGIFT)if d then d(bought)end end end)_R(
"game/modules/vip/vipCharge/VipChargeCell",function(...)module(...,_SU"BaseListViewCell",_PS)VipProxy=_RM"vip.VipProxy"
UIEffectUtil=_RU"UIEffectUtil"ConsoleProxy=_RM"console.ConsoleProxy"function dispose(a)a._recharge_type=nil if a.
_icon_armature then a._icon_armature:removeFromParentAndCleanup(true)end a._icon_armature=nil a:removeNoter()super.dispose(a)
end function removeNoter(a)removeNotification(g.noteConst.USER_DATA_CHANGE,a)end function addNoter(a)regNotification(g.
noteConst.USER_DATA_CHANGE,a.updateCell,a)end function ctor(a)super.ctor(a)a._proxy=VipProxy:ins()a:initLayout()a:addNoter()
end function initLayout(a)a._panel=g.baseJsonUI:new("UI_vip_item")a._panel:addEvent(a:createEventTable())a:setSize(a._panel:
getSize())a:addChild(a._panel)a._panel:addTouchBeginSoundMap(a:createTabSound())a._lb_gold=a._panel:getUIByName("Label_gold")
a._img_recomm=a._panel:getUIByName("Image_recomm")a._img_icon=a._panel:getUIByName("Image_gold")a._img_icon:setVisible(true)a
._lb_extra_info=a._panel:getUIByName("Label_extra")a._btn_buy=a._panel:getUIByName("Button_buy")a._btn_buy:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a._btn_buy:setTitleOffsetPosition(ccp(0,2))UIEffectUtil:playArmature("chongzhiTX_saoguang",
"chongzhiTX_saoguang_small",ccp(0,0),0,a._btn_buy)end _B(_M,"setData",3007)function updateCell(a)if g.SDKUtil.
getAppleReviewState()then a:updateAppleReview()return end local b=a._data["id"]local c=a._data["title"]a._lb_gold:setText(c)
local d=g.mainData.userdata:getRecommendChargeById(b)local e=0 local f=0 local h=a._data["first_reward"]local i=a._data[
"general_reward"]local j=a._data["daily_reward"]local k=a._data["days"]local l=g.resPathConst.UiSource.."vip/"local m=nil a.
_recharge_type=a._data["recharge_type"]local n=true if k and tonumber(k)>0 and j then local o=a._data["Stall"]local p=g.
mainData.monthCardData:getCardDataByStall(o)if p and not p["canbuy_repeat"]then if p["is_bought"]then n=false end end f=
tonumber(k)if j and"table"==type(j)and j[1]and j[1][3]then e=tonumber(j[1][3])else e=j end local q=string.format("%s%s",l,
"vip_icon_activity.png")a._img_recomm:loadTexture(q)m="chongzhiTX_yueka"else local r=nil if d then if i and"table"==type(i)
and i[1]and i[1][3]then e=tonumber(i[1][3])else e=i end r=string.format("%s%s",l,"vip_icon_recommended.png")else if h and
"table"==type(h)and h[1]and h[1][3]then e=tonumber(h[1][3])else e=h end r=string.format("%s%s",l,"vip_icon_word_firstPay.png"
)end a._img_recomm:loadTexture(r)m="chongzhiTX_yuanbao"end local s=a._data["des"]if k and tonumber(k)>0 then a._lb_extra_info
:setText(s)else if d then s=a._data["common_des"]a._lb_extra_info:setText(s)else a._lb_extra_info:setText(s)end end local t=a
._data["icon"]local u=string.format("%s%s.png",g.resPathConst.Icon,t)a._img_icon:loadTexture(u)a._btn_buy:setTouchEnabled(n)
if n then local v=tonumber(a._data["button_name"]or 0).."VND"a._btn_buy:setTitleText(v)g.util:shader(a._btn_buy,0,true)else a
._btn_buy:setTitleText(lang("vip_had_buy"))g.util:shader(a._btn_buy,1,true)end if a._icon_armature then a._icon_armature:
removeFromParentAndCleanup(true)a._icon_armature=nil end a._icon_armature=UIEffectUtil:playArmature(m,nil,ccp(0,0),0,a.
_img_icon)end function updateAppleReview(a)local b=a._data["id"]local c=false local d=nil if g.databaseManager.payReader:
getCurIdIsMonthCard(b)then c=true elseif g.databaseManager.payReader:getCurIdIsLongCard(b)then c=true end local e=""if c then
local f=a._data["base_reward"]e=string.format("%d%s",f,lang("gold"))d="chongzhiTX_yueka"else e=a._data["title"]d=
"chongzhiTX_yuanbao"end a._lb_gold:setText(e)a._lb_extra_info:setText("")local h=g.resPathConst.UiSource.."vip/"local i=
string.format("%s%s",h,"vip_icon_recommended.png")a._img_recomm:loadTexture(i)local j=tonumber(a._data["button_name"]or 0)..
"VND"a._btn_buy:setTitleText(j)local k=a._data["icon"]local l=string.format("%s%s.png",g.resPathConst.Icon,k)a._img_icon:
loadTexture(l)if a._icon_armature then a._icon_armature:removeFromParentAndCleanup(true)a._icon_armature=nil end a.
_icon_armature=UIEffectUtil:playArmature(d,nil,ccp(0,0),0,a._img_icon)end function buyHandler(a)local b=a._proxy:
getCanOpenCharge()if b then local c=g.loginHash.userExInfo if c then c=cjson.decode(c)end if not g.SDKUtil.
getAppleReviewState()and c and c.idcardStatus==0 then g.moduleManager.open(g.panelNameConst.vipCheckPanel)return end local d=
nil if a._data["recharge_type"]==1 then d="00"else if g.databaseManager.payReader:getCurIdIsMonthCard(a._data["id"])then d=
"01"elseif g.databaseManager.payReader:getCurIdIsLongCard(a._data["id"])then d="02"end end g.SDKUtil.pay(tostring(a._data[
"id"]),tostring(a._data["consume_money"]),d,a._data["title"],a._data["currency_name"],a._data["des"])else g.alertSuspend:
showAlert(lang("vip_not_open"))end end _B(_M,"createEventTable",2604,"createTabSound",1924)end)_R(
"game/modules/vip/vipPrivilege/VipPrivilegeCell",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"dispose",224)
function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new("UI_vip_labelItem")a._lb_des=a._panel:getUIByName("Label_des")a:
setSize(a._panel:getSize())a:addChild(a._panel)end _B(_M,"setData",3134)function updateCell(a,b)local c=b["str"]local d=b[
"des"]if d and c then a._lb_des:setText(c)end end end)_R("game/modules/vip/vipPrivilege/VipPrivilegePageCell",function(...
)module(...,_SU"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"VipPrivilegeCell=_RM
"vip.vipPrivilege.VipPrivilegeCell"VipGiftCell=_RM"vip.VipGiftCell"VipProxy=_RM"vip.VipProxy"function addBindable(a)g.
mainData.userdata:bindSetter("vip",a.updateGift,a)end function removeBindable(a)g.mainData.userdata:unbindSetter("vip",a)end
function dispose(a)if a._listViewAdapter then a._listViewAdapter:dispose()end a._listViewAdapter=nil if a._giftAdapter then a
._giftAdapter:dispose()end a._giftAdapter=nil a:removeBindable()a._fixHeight=nil a._proxy=nil a._fixNum=nil a._current_price=
nil a._current_level=nil super.dispose(a)end function ctor(a)super.ctor(a)a._proxy=VipProxy:ins()a:initLayout()a:addBindable(
)end function initLayout(a)a._panel=g.baseJsonUI:new("UI_vip_listview")a._panel:addEvent(a:createTabEvent())if not a.
_lb_level then local b=a._panel:getUIByName("Panel_vip_level_big")local c=0 a._lb_level=g.baseNumberImage:new(g.
numberImageConst.VIP_TYPE,c)b:addChild(a._lb_level)a._lb_level:setPosition(ccp(0,0))end if not a._lb_big_level then local d=a
._panel:getUIByName("Panel_vip_num")local e=0 a._lb_big_level=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,e)d:addChild(a
._lb_big_level)a._lb_big_level:setPosition(ccp(0,5))end a._listview=a._panel:getUIByName("ListView_1")a:setSize(a._panel:
getSize())a:addChild(a._panel)a._cellHeight=40 a._fixNum=1 a._fixHeight=490 a._listViewAdapter=ListViewWithBaseCellAdapter:
new()a._listViewAdapter:regUI(a._listview,VipPrivilegeCell,a._cellHeight,5,a._fixNum,a._fixHeight,0)a._giftview=a._panel:
getUIByName("ListView_gift")a._giftAdapter=ListViewWithBaseCellAdapter:new()a._giftAdapter:regUI(a._giftview,VipGiftCell,80,
10)a._lb_origianl_gold=a._panel:getUIByName("Label_origianl_price")a._lb_present_gold=a._panel:getUIByName(
"Label_present_price")a._btn_buy=a._panel:getUIByName("Button_buy")a._btn_buy:setTitleText(lang("buy"))a._btn_buy:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_buy:setTitleOffsetPosition(ccp(0,2))a._lb_core_name=a._panel:
getUIByName("Label_core_name")a._lb_core_des=a._panel:getUIByName("Label_core_content")a._lb_core_name:setText(" ")a.
_lb_core_des:setText(" ")a._img_core_icon=a._panel:getUIByName("Image_core_icon")a._panel:addTouchBeginSoundMap(a:
createTabSound())local f=a._panel:getUIByName("Image_origianl")if g.SDKUtil.getAppleReviewState()then f:setVisible(false)else
f:setVisible(true)end end function setData(a,b,c)super.setData(a,b,c)a._data=b a._current_level=tonumber(b or 0)a:updateCell(
b)end function updateCell(a,b)a._lb_level:setText(b)a._lb_big_level:setText(b)local c=a._panel:getUIByName(
"Panel_vip_level_big")local d=c:getPositionX()local e=a._lb_level:getWidth()local f=a._panel:getUIByName("Image_2")local h=f:
getContentSize()f:setPositionX(d+e+10+h.width*0.5)local i=a._panel:getUIByName("Panel_vip_num")local j=i:getPositionX()e=a.
_lb_big_level:getWidth()local k=a._panel:getUIByName("Image_17")h=k:getContentSize()k:setPositionX(j+e+10+h.width*0.5)local l
=g.databaseManager.vipReader:_getIdByVipLevel(b)local m=g.databaseManager.vipReader:getRowById(l)local n=m["core_name"]local
o=m["core_des"]local p=m["core_icon"]a._lb_core_name:setText(n)a._lb_core_des:setText(o)local q=string.format("%s%s.png",g.
resPathConst.Icon,p)a._img_core_icon:loadTexture(q)local r=a._proxy:getVipDesTabs(b)a._listViewAdapter:resetData(r)local s=a.
_proxy:getVipGift(b)or{}a._giftAdapter:resetData(s)local t=a._proxy:getGiftOriginPrice(b)or 0 a._lb_origianl_gold:setText(
tostring(t))local u=a._proxy:getGiftCurrentPrice(b)or 0 a._current_price=u a._lb_present_gold:setText(tostring(u))a:
updateGift()end function updateGift(a)a._vipLv=a._proxy:getVip()if a._current_level>a._vipLv then g.util:shader(a._btn_buy,1)
a._btn_buy:setTitleText(lang("buy"))a._btn_buy:setTouchEnabled(false)else local b=g.mainData.vipData:getStateByVipLv(a.
_current_level)if b then g.util:shader(a._btn_buy,1)a._btn_buy:setTitleText(lang("vip_had_buy"))a._btn_buy:setTouchEnabled(
false)else g.util:shader(a._btn_buy,0)a._btn_buy:setTitleText(lang("buy"))a._btn_buy:setTouchEnabled(true)end end end
function buyHandler(a)local b=function()local prx=a._proxy or VipProxy:ins()if prx then prx:sendGetVipGift(a._current_level)
end end local c={cancelCb=nil,sureCb=b,tip1=lang("vip_sure_buy_gift"),tip2="",spendNum=0,title=lang("prompt"),cancelBtnText=
lang("cancel"),sureBtnText=lang("ok")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,c)end function createTabEvent(a)
local b={}b["Button_buy"]=function(...)a:buyHandler()end return b end _B(_M,"createTabSound",1923)end)
