local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/halidom/HalidomUtil",function(...) module(...,seeall("lib.Class"),_PS)
HaildomExtProxy=_RM"halidom.ext.HaildomExtProxy"
function isHalidomCanLevelUp(a,b)
if(HaildomExtProxy:ins():isHalidomCanLevelUpStatus(b)==false)then
return false
end
return true
end
function isHalidomCanProgress(a,b)
if(HaildomExtProxy:ins():isHalidomCanProgress(b)==false)then
return false
end
return true
end
function isHalidomCanWash(a,b)
if(HaildomExtProxy:ins():checkWashHalidom(b)==false)then
return false
end
return true
end end)
_R("game/modules/halidom/bag/gemBag/BagGemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_halidom_gem_cell")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.lb_equip=a.panel:getUIByName("Label_equip")
a.bt_go=a.panel:getUIByName("Button_go")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_name:setText(b.dbItem.name)
local d=a._data:getHalidomInfo()
if d then
a.lb_equip:setVisible(true)
a.lb_equip:setText(string.format(lang("translate_1639"),d.dbItem.name))
a.bt_go:setVisible(false)
else
a.lb_equip:setVisible(false)
a.bt_go:setVisible(true)
end
a:addItemIcon(b)
a:addAttrPanel()
end
_B(_M,"addItemIcon",6475,"addAttrPanel",3913,"clearAttrPanel",1548,"createAttribute",6840,"createLabel",7787,"createTabEvent",2627,"createTabSound",1950)
function selected(a)
local b=g.databaseManager.currentConfigReader:getGemOpenLevel()
if g.mainData.userdata.level>=b then
g.moduleManager.open(g.panelNameConst.gemComposePanel)
else
g.alertSuspend:showAlert(string.format(lang("zyl_bag_11"),b))
end
end
_B(_M,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/halidom/bag/gemBag/BagGemPanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagGemProxy=_RM"halidom.bag.gemBag.BagGemProxy"
BagGemCell=_RM"halidom.bag.gemBag.BagGemCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BagGemProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.bagGemPanel end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_gem")
a.listview=a.panel:getUIByName("ListView_show")
a.btnGem=a.panel:getUIByName("Button_gem")
a.btnCompose=a.panel:getUIByName("Button_compose")
a.panel_openGrid=a.panel:getUIByName("Panel_openGrid")
a.lb_limit=a.panel:getUIByName("Label_limit")
a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")
a.lb_limit_max=a.panel:getUIByName("Label_limitNum2")
a:addWidget(a.panel)
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
end
function createTabEvent(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_addLimit"]=function()a:openGrid()end
b["Button_compose"]=function()a:compose()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_addLimit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagGemCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
function initBtnInfo(a)
a.btnGem:setTitleText(lang("translate_1566"))
a.btnGem:setTag(BagConsts.BUTTONGEM)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnGem]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnGem)
a:updateGridStatus()
end
_B(_M,"onBtnCallback",1869)
function update_Items(a)a._listViewAdapter:resetData(a:updateData())a:updateGridStatus()end
function updateGridStatus(a)
local b=a.tabButtons.currentBtn:getTag()
local c=a.proxy:getCurrentGridNumByBagType(BagConsts.BAG[b])
local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])
a.lb_limit_has:setText(c)
a.lb_limit_max:setText("/"..d)
if c<d then
a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))
else
a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))
end
end
function compose(a)
local b=g.databaseManager.currentConfigReader:getGemComposeMultiOpenLv()
if g.mainData.userdata.vip<b then
g.alertSuspend:showAlert(string.format(lang("translate_2032"),b))
return
end
if not g.mainData.bagData:checkGemComposePoint()then
g.alertSuspend:showAlert(lang("translate_2033"))
return
end
local c=function()
a.proxy:gemCompose()
end
local d=g.databaseManager.currentConfigReader:getHalidomGemLimit()
local e={
cancelCb=nil,
sureCb=c,
tip1=lang("translate_2034"),
tip2=string.format(lang("translate_2035"),d),
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("bag_cancel"),
sureBtnText=lang("bag_confirm")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,e)
end end)
_R("game/modules/halidom/bag/gemBag/BagGemProxy",function()return function(...) module(...,_SM"bag.BaseBagProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",681)
function getItemTbByBagType(a,b)local c={}for d,e in pairs(a:getBagMapByBagType(b))do table.insert(c,e)end for f,h in ipairs(g.mainData.halidomData:getAllGems())do table.insert(c,h)end a:sortGemBagData(c)return c end
function sortGemBagData(a,b)table.sort(b,function(a,b)local c=a:getHalidomInfo()local d=b:getHalidomInfo()if c and d==nil then return true elseif c==nil and d then return false end if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.num~=b.num then return a.num>b.num end if a.templateId~=b.templateId then return a.templateId>b.templateId end end)end
function gemCompose(a)if tonumber(g.mainData.userdata.vip or 0)<4 then local b={}local function c()local b=a:getBagMapByBagType(22)or{}local c={}for d,e in pairs(b)do if e and e.num and e.num>=3 and e.dbItem and e.dbItem.after then table.insert(c,e.templateId)end end table.sort(c)return c[1]end local d=0 local function e()d=d+1 local f=(d<=200)and c()or nil if not f then if next(b)~=nil then a:onGemCompose(b,{})end return end local h=g.itemFactory:getRecord(f).after g.network:sendMsg("exchange.composeGem",function(c,d)if c=="ok"and h then b[tostring(h)]=(b[tostring(h)]or 0)+1 e()else if next(b)~=nil then a:onGemCompose(b,{})end end end,{f,1})end e()return end g.network:sendMsg("exchange.quickComposeGem",function(b,c)a:onGemCompose(b,c)end,{})end
function onGemCompose(a,b,c)if b then local d={}for e,f in pairs(b)do table.insert(d,{4,tonumber(e),tonumber(f)})end g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)end end
local function c()pcall(function()local a=package and package.loaded and(package.loaded["game/modules/halidom/bag/gemBag/BagGemPanel"]or package.loaded["game.modules.halidom.bag.gemBag.BagGemPanel"])if type(a)=="table"and not a._patchedComposeAuditV3 then a._patchedComposeAuditV3=true function a.compose(a)if a.proxy and a.proxy.gemCompose then a.proxy:gemCompose()end end end end)end c()if ins and not _patchedInsGemHookV3 then _patchedInsGemHookV3=true local a=ins function ins(b,...)c()return a(b,...)end end if getBagGemData and not _patchedGetBagGemDataHookV3 then _patchedGetBagGemDataHookV3=true local a=getBagGemData function getBagGemData(b,...)c()return a(b,...)end end if not _patchedDeepAudit3V1_scripts_game_modules_halidom_bag_gemBag_BagGemProxy_lua then _patchedDeepAudit3V1_scripts_game_modules_halidom_bag_gemBag_BagGemProxy_lua=true function gemCompose(a)local b=999 pcall(function()if g.databaseManager and g.databaseManager.currentConfigReader and g.databaseManager.currentConfigReader.getHalidomGemLimit then b=tonumber(g.databaseManager.currentConfigReader:getHalidomGemLimit())or 999 end end)local function c()local c=(g.bagConsts and g.bagConsts.BAG_GEM)or"gem"local d=a:getBagMapByBagType(c)or(g.mainData and g.mainData.bagData and g.mainData.bagData.bagGemMap)or{}local e={}for f,h in pairs(d)do if h and(tonumber(h.num)or 0)>=3 and h.dbItem and h.dbItem.after then local i=tonumber(h.dbItem.level or h.dbItem.gem_level or 0)or 0 if i<b then table.insert(e,h.templateId)end end end table.sort(e)return e[1]end if not c()then g.alertSuspend:showAlert(lang"translate_2033")return end local function d()local b={}local d=0 local function e()d=d+1 local f=(d<=200)and c()or nil if not f then if next(b)~=nil then a:onGemCompose(b,{})end return end local h=g.itemFactory:getRecord(f)local i=h and h.after g.network:sendMsg("exchange.composeGem",function(c)if c=="ok"and i then b[tostring(i)]=(b[tostring(i)]or 0)+1 e()else if next(b)~=nil then a:onGemCompose(b,{})end end end,{f,1})end e()end local e=g.databaseManager and g.databaseManager.currentConfigReader and g.databaseManager.currentConfigReader.getRawConfig and g.databaseManager.currentConfigReader:getRawConfig()local f=(e and tonumber(e.gem_compose_multi_openLv))or 4 if tonumber(g.mainData.userdata.vip or 0)<f then d()return end g.network:sendMsg("exchange.quickComposeGem",function(b,c)if type(b)=="table"then a:onGemCompose(b,c)else d()end end,{})end function onGemCompose(a,b,c)if type(b)~="table"or next(b)==nil then return end local d={}for e,f in pairs(b)do local h=tonumber(e)local i=tonumber(f)or 0 if h and i>0 then table.insert(d,{4,h,i})end end if#d>0 then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)end end end end end,true)
_R("game/modules/halidom/bag/halidomBag/BagHalidomCell",function(...) module(...,_SU"BaseListViewCell",_PS)_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_halidom_fragment_cell")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_des=a.panel:getUIByName("Label_des")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
end
_B(_M,"setData",6261,"addItemIcon",6475,"createTabEvent",2627,"createTabSound",1950,"selected",2927,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/halidom/bag/halidomBag/BagHalidomPanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagHalidomProxy=_RM"halidom.bag.halidomBag.BagHalidomProxy"
BagHalidomCell=_RM"halidom.bag.halidomBag.BagHalidomCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BagHalidomProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.bagHalidomPanel end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_fragment")
a.listview=a.panel:getUIByName("ListView_show")
a.btnHalidomFragment=a.panel:getUIByName("Button_halidom_fragment")
a:addWidget(a.panel)
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
end
_B(_M,"createTabEvent",2599,"createTabSound",1920)
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagHalidomCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
function initBtnInfo(a)
a.btnHalidomFragment:setTitleText(lang("translate_1598"))
a.btnHalidomFragment:setTag(BagConsts.BUTTONHALIDOMRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnHalidomFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnHalidomFragment)
end
_B(_M,"onBtnCallback",1869,"update_Items",1063) end)
_R("game/modules/halidom/bag/halidomBag/BagHalidomProxy",function(...) module(...,_SM"bag.BaseBagProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function getItemTbByBagType(a,b)
local c={}
for d,e in pairs(a:getBagMapByBagType(b))do
table.insert(c,e)
end
a:sortHalidomFragmentBagData(c)
return c
end
_B(_M,"sortHalidomFragmentBagData",6450) end)
_R("game/modules/halidom/bag/tip/HalidomAndGemTip",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)super.ctor(a,b,c)a:_initLayout(c["item"],c["title"])end
function _initLayout(a,b,c)
a.panel=g.baseJsonUI:new("UI_Tips_Item")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_own=a.panel:getUIByName("Label_own")
a.lb_num=a.panel:getUIByName("Label_ownNum")
a.lb_info=a.panel:getUIByName("Label_describe")
a.lb_title=a.panel:getUIByName("Label_title")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a.panel:setTouchEnabled(false)
a:setItemInfo(b)
a:setOutSideClose(true)
a.lb_title:setText(c)
end
_B(_M,"createTabEvent",2978,"createTabSound",1932,"setItemInfo",6311,"addItemIcon",6288,"dispose",224)
function getName(a)return g.panelNameConst.halidomAndGemTip end end)
_R("game/modules/halidom/compose/GemComposeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
GemComposeProxy=_RM"halidom.compose.GemComposeProxy"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
_B(_M,"createInstance",239)
function ctor(a)
super.ctor(a)
regNotification(g.noteConst.GEM_COMPOSE_SELECTED,a.onGemSelected,a)
a.proxy=GemComposeProxy:ins()
a:setSize(CCSize(100,100))
if a.effectSprite==nil then
a.effectSprite=a:createEffect("zhuangbeiTX_cheng_taozhuang","formation/")
a.effectSprite:play()
end
a.effectSprite:setPosition(ccp(50,50))
a:addNode(a.effectSprite,2)
a.effectSprite:setVisible(false)
end
_B(_M,"createEffect",4733,"setData",4410)
function addItemIcon(a,b)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
if a.typeIcon then
a.typeIcon:removeFromParentAndCleanup(true)
a.typeIcon=nil
end
a.itemIcon=BaseItemIcon:new()
a.itemIcon:setTemplateId(b.dbItem.id,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100,b.num)
a:addChild(a.itemIcon,1)
if b.dbItem.gem_type>=5 then
a.typeIcon=g.baseJsonUI:new("UI_halidom_gem_type")
local c=a.typeIcon:getUIByName("Label_type")
c:setText(b.dbItem.world_show)
g.util.addLabelStroke(c,ccc3(0x89,0x16,0))
a:addChild(a.typeIcon,2)
a.typeIcon:setPosition(ccp(65,65))
a.typeIcon:setScale(0.85)
end
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
end
function iconSelected(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(58)
if a.proxy.currentSelectItemTid==a._data.dbItem.id then return end
a.proxy.currentSelectItemTid=a._data.dbItem.id
sendNotification(g.noteConst.GEM_COMPOSE_SELECTED,{tid=a._data.dbItem.id,num=a._data.num})
a:checkSelected()
end
end
_B(_M,"checkSelected",3988,"onGemSelected",139)
function dispose(a)
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite=nil
end
if hasNotification(g.noteConst.GEM_COMPOSE_SELECTED,a)then
removeNotification(g.noteConst.GEM_COMPOSE_SELECTED,a)
end
super.dispose(a)
print("GemComposeCell dispose")
end end)
_R("game/modules/halidom/compose/GemComposePanel",function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"GemComposeProxy=_RM"halidom.compose.GemComposeProxy"TabButtonList=require"ui.TabButtonList"GemComposeCell=_RM"halidom.compose.GemComposeCell"BaseItemWithNameIcon=_RS"itemIcon.BaseItemWithNameIcon"ROW_HAS_NUM=4 COMPOSE_NEED_NUM=3
function ctor(a,b,c)super.ctor(a,b,c)g.assetManager:loadRes"formation/zhuangbeiTX_cheng_taozhuang"g.assetManager:loadRes"common/baoshihechengTX_hebing"a.proxy=GemComposeProxy:ins()a._isOk=true a.proxy:checkDataAvialable(function(...)a:dataReady()end)end
_B(_M,"dispose",5413)
function getName(a)return g.panelNameConst.gemComposePanel end
_B(_M,"dataReady",4157)
function regNote(a)regNotification(g.noteConst.GEM_COMPOSE_SELECTED,a.onSelected,a)end
function removeNote(a)if hasNotification(g.noteConst.GEM_COMPOSE_SELECTED,a)then removeNotification(g.noteConst.GEM_COMPOSE_SELECTED,a)end end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_halidom_gem_composite"a.listview=a.panel:getUIByName"ListView_show"a.btnGemCompose=a.panel:getUIByName"Button_gem_composite"a.panel_befor1=a.panel:getUIByName"Panel_befor1"a.panel_befor2=a.panel:getUIByName"Panel_befor2"a.panel_befor3=a.panel:getUIByName"Panel_befor3"a.panel_after=a.panel:getUIByName"Panel_after"a.img_effect=a.panel:getUIByName"Image_34"a.bt_add=a.panel:getUIByName"Button_add"a:addWidget(a.panel)a:setBlackBg()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"initComposeIcons",7202,"createTabEvent",4000,"createTabSound",3090,"initBtnInfo",6906)
function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,GemComposeCell,100,10,ROW_HAS_NUM,100,10)end
_B(_M,"onBtnCallback",1387,"hideIcons",3882,"onSelected",8083)
function add(a)if g.mainData.bagData:bagIsFullByBagID(22)then return end if not a._isOk then return end local b=a.proxy.currentSelectItemTid local c=g.mainData.bagData:getNumByTempId(b)local d=(b and g.itemFactory:getRecord(b).after)if c<COMPOSE_NEED_NUM or(not d)then a.proxy:select(function()a:_update()end)else local e=function()a:_update()a._isOk=true AudioEngine.playEffectByID(539)end a._isOk=false a.proxy:composeGem(a.proxy.currentSelectItemTid,e)end end
function _update(a)a._isOk=true a._listViewAdapter:resetData(a.proxy:getGemData())a:onSelected()end end)
_R("game/modules/halidom/compose/GemComposeProxy",function(...) module(...,_SC"BaseProxy",_PS)currentSelectItemTid=nil _ins=nil
_B(_M,"ins",951,"ctor",1009,"essentialData",1494)
function getGemData(a)
local b={}
for c,d in pairs(g.mainData.bagData.bagGemMap)do
if b[d.templateId]==nil then
b[d.templateId]=d.num
else
b[d.templateId]=d.num+b[d.templateId]
end
end
local e={}
for f,h in pairs(b)do
local i={}
i.dbItem=g.itemFactory:getRecord(f)
i.num=h
table.insert(e,i)
end
a:sortGemData(e)
return e
end
function sortGemData(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.dbItem.gem_level~=b.dbItem.gem_level then
return a.dbItem.gem_level>b.dbItem.gem_level
end
if a.num~=b.num then
return a.num>b.num
end
if a.dbItem.id~=b.dbItem.id then
return a.dbItem.id>b.dbItem.id
end
end
)
end
function select(a,b)
local c
for d,e in ipairs(a:getGemData())do
if e.num>=3 and e["dbItem"]["after"]then
c=e["dbItem"]["id"]
break
end
end
if c then
a.currentSelectItemTid=c
if b then b()end
else
g.alertSuspend:showAlert(lang("translate_1689"))
end
end
_B(_M,"composeGem",4313,"onComposeGem",2330) end)
_R("game/modules/halidom/ext/HaildomExtPanel",function(...) module(...,_SU"BasePanel",_PS)HaildomExtProxy=_RM"halidom.ext.HaildomExtProxy"HaildomInfoUIAdapter=_RM"halidom.ext.component.HaildomInfoUIAdapter"HaildomStrengthUIAdapter=_RM"halidom.ext.component.HaildomStrengthUIAdapter"HaildomAdvanceUIAdapter=_RM"halidom.ext.component.HaildomAdvanceUIAdapter"HalidomWashUIAdapter=_RM"halidom.ext.component.HalidomWashUIAdapter"HalidomGuideUIAdapter=_RM"halidom.ext.component.HalidomGuideUIAdapter"HalidomIconEffect=_RM"halidom.main.component.HalidomIconEffect"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_ADVANCE=3 PAGE_WASH=4 PAGE_GUIDE=5 page=nil currentAdapterClass=nil adapterInsMap=nil adapterMap={}adapterMap[PAGE_INFO]=HaildomInfoUIAdapter adapterMap[PAGE_STRENGTH]=HaildomStrengthUIAdapter adapterMap[PAGE_ADVANCE]=HaildomAdvanceUIAdapter adapterMap[PAGE_WASH]=HalidomWashUIAdapter adapterMap[PAGE_GUIDE]=HalidomGuideUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_WASH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
function clear(a)a._is_play_effect=nil if not tolua.isnull(a.haildomBg)then a.haildomBg:dispose()a.haildomBg:removeFromParentAndCleanup(true)a.haildomBg=nil end a:removeNoter()a:removeRes()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass=nil a.uiAdapter=nil for b,c in pairs(a.adapterInsMap)do c:dispose()end a.adapterInsMap=nil if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a.haildomExtProxy=nil end
function ctor(a,b,c)super.ctor(a,b,c)a._resourcesUI=nil a.adapterInsMap={}a.page=1 a.item=c.item a.haildomExtProxy=HaildomExtProxy:ins()a.haildomExtProxy:checkDataAvialable(function()a:dataReady()end)end
function dataReady(a)a:addNoter()a:loadRes()a:initLayout()a:initQueue()a:setItem()a:setPage()a:panelReady()end
_B(_M,"addResourceUI",4511)
function addNoter(a)regNotification(g.noteConst.HALIDOM_WEEKLY_REFRESH,a.onHalidomWeeklyRefresh,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.HALIDOM_WEEKLY_REFRESH,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_halidom_main_in"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_name=a.panel:getUIByName"Label_name"a.panel_halidom=a.panel:getUIByName"Panel_halidom"a.image_level_redpoint=a.panel:getUIByName"Image_level_redpoint"a.image_jinjie_redpoint=a.panel:getUIByName"Image_jinjie_redpoint"a.image_wash_redpoint=a.panel:getUIByName"Image_xilian_redpoint"a.bt_left=a.panel:getUIByName"Button_left"a.bt_right=a.panel:getUIByName"Button_right"a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_right=g.soundConst.SOUND_CHANGE_PAGE_BTN return b end
function createEventTable(a)local b={}b.Button_back=function()a:close()end b.Button_left=function()a:leftHandler()end b.Button_right=function()a:rightHandler()end return b end
function setItem(a)a:update_name()a:_addHaildomBg()a:updateRedPoint()end
function update_name(a)if a.item.progress_level and a.item.progress_level>0 then a.label_name:setText(string.format("%s+%s",a.item.dbItem.name,a.item.progress_level))else a.label_name:setText(a.item.dbItem.name)end local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))a.label_name:setColor(b)end
function _addHaildomBg(a)local b=a.item and a.item.dbItem and a.item.dbItem.id or nil if not tolua.isnull(a.haildomBg)then if a._lastBgTemplateId==b then a.haildomBg:setDbInfo(a.item.dbItem)return end a.haildomBg:dispose()a.haildomBg:removeFromParentAndCleanup(true)a.haildomBg=nil end a._lastBgTemplateId=b a.haildomBg=HalidomIconEffect:new()a.haildomBg:setDbInfo(a.item.dbItem)a.panel_halidom:addChild(a.haildomBg)end
_B(_M,"setPage",2913)
function initTabButtons(a,b)local c=a.panel:getUIByName"Button_information"local d=a.panel:getUIByName"Button_levelUp"local e=a.panel:getUIByName"Button_jinJie"local f=a.panel:getUIByName"Button_xilian"local g=a.panel:getUIByName"Button_huoqutujing"a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local h={c,d,e,f,g}a.btnList=h local i={}i[c]=function()a:_tabBtnsHandler(1)end i[d]=function()a:_tabBtnsHandler(2)end i[e]=function()a:_tabBtnsHandler(3)end i[f]=function()a:_tabBtnsHandler(4)end i[g]=function()a:_tabBtnsHandler(5)end a.tabButtons:setButtons(i)a.tabButtons:setDefaultSelect(h[b])a.tabButtons:setBtnList(h)a:setTabBtnListVisible()end
function _tabBtnsHandler(a,b)if a.currentAdapterPage==PAGE_WASH and b~=PAGE_WASH then sendNotification(g.noteConst.HALIDOM_AUTOWASH_STOP)end a:showUIAdapter(b)a:addResourceUI(b)end
function onHalidomWeeklyRefresh(a)if a.currentAdapterPage==PAGE_INFO then a:showUIAdapter(PAGE_INFO)end end
function setTabBtnListVisible(a)a.tabButtons:resetBtnVisible()local b={}if not a.item.isActivate then b[PAGE_STRENGTH]=true b[PAGE_ADVANCE]=true b[PAGE_WASH]=true end if a.item.dbItem.open_concise~=1 then b[PAGE_WASH]=true end if next(b)then a.tabButtons:setBtnVisible(b)end end
_B(_M,"showUIAdapter",5010)
function getUIAdapter(a,b)local c=a.adapterInsMap[b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c:setItem(a.item)c.haildomExtPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end
_B(_M,"bagUpdate",188)
function updateRedPoint(a)a.image_level_redpoint:setVisible(false)a.image_jinjie_redpoint:setVisible(false)a.image_wash_redpoint:setVisible(false)if not a.item.isActivate then return end local b=a.haildomExtProxy:isHalidomCanLevelUpStatus(a.item)a.image_level_redpoint:setVisible(b)local c=a.haildomExtProxy:isHalidomCanProgress(a.item)a.image_jinjie_redpoint:setVisible(c)local d=a.haildomExtProxy:checkWashHalidom(a.item)a.image_wash_redpoint:setVisible(d)end
_B(_M,"closeHandler",1210)
function close(a)if a.currentAdapterPage==PAGE_WASH and a.uiAdapter._isAotoWash then g.alertSuspend:showAlert(lang"translate_3907")return else super.close(a)end end
function initQueue(a)local b={}for c,d in ipairs(g.databaseManager.halidomSysReader:getAllIds())do local e=a.haildomExtProxy:getHalidomDataById(d)table.insert(b,e)end a.queue=nil if b then a.queue=CircularQueue:new()a.queue:init(b,a.item)end end
function leftHandler(a)if a._is_play_effect then return end if a.queue then a.queue.currentItem=a.queue.currentItem.pre a:touchChangeHalidom()end end
function rightHandler(a)if a._is_play_effect then return end if a.queue then a.queue.currentItem=a.queue.currentItem.next a:touchChangeHalidom()end end
function touchChangeHalidom(a)a.item=a.queue.currentItem.value a:setItem()sendNotification(g.noteConst.HALIDOM_AUTOWASH_STOP)if(a.currentAdapterPage==PAGE_STRENGTH or a.currentAdapterPage==PAGE_ADVANCE)and(not a.item.isActivate)then a:showUIAdapter(PAGE_INFO)a:addResourceUI(PAGE_INFO)a.tabButtons:setDefaultSelect(a.btnList[1])elseif a.currentAdapterPage==PAGE_WASH and(not a.item.isActivate or a.item.dbItem.open_concise~=1)then a:showUIAdapter(PAGE_INFO)a:addResourceUI(PAGE_INFO)a.tabButtons:setDefaultSelect(a.btnList[1])else if a.uiAdapter then a.uiAdapter:update(a.item)end end a:setTabBtnListVisible()end
_B(_M,"onLevelUp",2785,"playLvUpEffect",774,"updateHalidomAdvanceView",191)
function getName(a)return g.panelNameConst.haildomExtPanel end
if not _patchedRecheck4LoadRes_scripts_game_modules_halidom_ext_HaildomExtPanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_halidom_ext_HaildomExtPanel_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_shengji_down"g.assetManager:loadRes"common/wujiangshengji_shengji_up"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_shengji_down"g.assetManager:removeRes"common/wujiangshengji_shengji_up"end end end)
_R("game/modules/halidom/ext/HaildomExtProxy",function(...) module(...,_SC"BaseProxy",_PS)FormationTipUtil=_RM"heroFormation.FormationTipUtil"_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.expItemList={10038,10039,10040,10041}end
_B(_M,"essentialData",681,"getHalidomDataById",1367)
function isHalidomCanLevelUpStatus(a,b)local c,d,e=b:getReinforceExp()if c>=b:getReinforceMax()then return false end local f=true local h=e-d local i=0 for j=1,4 do local k=a.expItemList[j]local l=g.mainData.bagData:getNumByTempId(k)local m=g.itemFactory:getRecord(k)i=i+m.enhance_provide_exp*l end if h<=i then return true end return false end
function isHalidomCanLevelUp(a,b)local c,d,e=b:getReinforceExp()if c>=b:getReinforceMax()then return false,"level_limit"end local f=true local h=e-d local i=0 for j=1,4 do local k=a.expItemList[j]local l=g.mainData.bagData:getNumByTempId(k)if l~=0 then f=false end local m=g.itemFactory:getRecord(k)i=i+m.enhance_provide_exp*l end if h>i then if f then return false,"no_item"else return true end end return true end
function isHalidomCanProgress(a,b,c)if b.progress_level>=b:getProgressMax()then if c then g.alertSuspend:showAlert(lang"translate_1634")end return false end if b.reinforce_level<b.dbItem.progress_need_lv[b.progress_level+1]then if c then g.alertSuspend:showAlert(lang"pet_10")end return false end local d=b.dbItem local e=b.progress_level+1 if d.halidom_upgread_cost[e]>g.mainData.userdata.copper then if c then g.alertSuspend:showAlert(lang"pet_11")end return false end local f,h=d.progress_item_cost[e][1],d.progress_item_cost[e][2]local i,j=d.progress_item_cost_number[e][1],d.progress_item_cost_number[e][2]local k=g.mainData.bagData:getNumByTempId(f)local l=g.mainData.bagData:getNumByTempId(h)local m=i<=k and j<=l if(c)and not m then g.alertSuspend:showAlert(lang"translate_1635")end return m end
function reinforceHaildom(a,b,c,d)g.network:sendMsg("halidom.reinforceHaildom",function(c,e)a:onReinforceHaildom(c,e,b,d)end,{b.dbItem.id,c})end
function onReinforceHaildom(a,b,c,d,e)local f=b.exp local h=b.newLevel d:setReinforceLevel(h,f)if e then e(b)end sendNotification(g.noteConst.HALIDOM_REINFORCE_OK,d)end
function progressHaildom(a,b,c,d)local e=function(e,f)a:onProgressHaildom(e,f,b,c,d)end g.network:sendMsg("halidom.progressHaildom",e,{b.dbItem.id})end
function onProgressHaildom(a,b,c,d,e,f)if b=="ok"then d:setProgressLevel(d.progress_level+1)g.spendManager:spendByInfo(g.priceTypeConst.COPPER,f)if e then e()end sendNotification(g.noteConst.HALIDOM_PROGRESS_OK,d)end end
function checkWashHalidom(a,b,c)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_264,c)then return false end if b.dbItem.open_concise~=1 then return false end local d=b.dbItem.id local e=0 for f,h in ipairs(b.washAttr)do if h and h.attr_lock then e=e+1 end end local i,j=b.dbItem.xilian_cost,b.dbItem.suo_cost local k=i local l=g.mainData.bagData:getNumByTempId(k[2])if l<k[3]then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k[2]})end return false end if e>=b.dbItem.xilian_num then if c then g.alertSuspend:showAlert(lang"translate_4502")end return false elseif e>0 then local m=g.mainData.bagData:getNumByTempId(k[2])if m<j[e]then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k[2]})end return false end end return true end
function lockXiLianField(a,b,c,d)local e=b:getWashIndex(c)g.network:sendMsg("halidom.washLock",function(e,f)if e=="ok"then a:onLockFunc(b,c,d)end end,{b.dbItem.id,e})end
function onLockFunc(a,b,c,d)b:setWashLockState(c,true)if type(d)=="function"then d()end sendNotification(g.noteConst.HALIDOM_WASH_UPDATE,{curIndex=c})end
function unlockXiLianField(a,b,c,d)local e=b:getWashIndex(c)g.network:sendMsg("halidom.washUnLock",function(e,f)if e=="ok"then a:onUnlockFunc(b,c,d)end end,{b.dbItem.id,e})end
function onUnlockFunc(a,b,c,d)b:setWashLockState(c,false)if type(d)=="function"then d()end sendNotification(g.noteConst.HALIDOM_WASH_UPDATE,{curIndex=c})end
function halidomXiLian(a,b,c)if not a:checkWashHalidom(b,true)then return end g.network:sendMsg("halidom.washHalidom",function(d,e)a:onXiLian(d,b,c)end,{b.dbItem.id},c~=nil)end
function onXiLian(a,b,c,d)c:addWashNum()c:setWashAttr(b.wash_attr)g.mainData.halidomData:setCalculateFlag()FormationTipUtil:showFcTip()if type(d)=="function"then d()end sendNotification(g.noteConst.HALIDOM_WASH_UPDATE)end end)
_R("game/modules/halidom/ext/component/HaildomAdvanceUIAdapter",function(...) module(...,seeall"lib.Class",_PS)HaildomExtProxy=_RM"halidom.ext.HaildomExtProxy"HalidomAdvanceSlot=_RM"halidom.ext.component.HalidomAdvanceSlot"HalidomAdvanceAttrs=_RM"halidom.ext.component.HalidomAdvanceAttrs"
_B(_M,"dispose",2917)
function ctor(a)a.proxy=HaildomExtProxy:ins()a:initLayout()a:regNote()end
_B(_M,"regNote",1430,"removeNote",841)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_halidom_progress"a.lb_level1=a.panel:getUIByName"Label_levelBefore"a.lb_level2=a.panel:getUIByName"Label_levelAfter"a.panel_attrs=a.panel:getUIByName"Panel_10"a.lb_name1=a.panel:getUIByName"Label_name1"a.lb_name2=a.panel:getUIByName"Label_name2"a.lb_num1=a.panel:getUIByName"Label_num1"a.lb_num2=a.panel:getUIByName"Label_num2"a.lb_full=a.panel:getUIByName"Label_full"a.img_gift=a.panel:getUIByName"Image_giftUnlock"a.lb_cost=a.panel:getUIByName"Label_wasteValue"a.lb_waste=a.panel:getUIByName"Label_waste"a.img_silver=a.panel:getUIByName"Image_silver"a.img_point=a.panel:getUIByName"Image_point"a.lb_require=a.panel:getUIByName"Label_condition"a.lb_name1:setText" "a.lb_num1:setText" "a.lb_name2:setText" "a.lb_num2:setText" "g.util.addLabelStrokeHex(a.lb_waste,"5c3320")g.util.addLabelStrokeHex(a.lb_cost,"5c3320")a.bt_progress=a.panel:getUIByName"Button_progress"a.panel_herogift=a.panel:getUIByName"Panel_herogift"a.lb_herogift=a.panel:getUIByName"Label_herogift"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initSlot()end
function initSlot(a)local b=HalidomAdvanceSlot:new()local c=a.panel:getUIByName"Image_frame1"b:regUi(c)a.slot_1=b local d=HalidomAdvanceSlot:new()local e=a.panel:getUIByName"Image_frame2"d:regUi(e)a.slot_2=d end
_B(_M,"createEventTable",5061,"createTabSound",3221,"onTouchSlot1",2928,"onTouchSlot2",2929)
function onButtonProgress(a)if a.proxy:isHalidomCanProgress(a.item,true)==false then return end local b=function()a:updateValue()a.haildomExtPanel:updateHalidomAdvanceView()g.moduleManager.open(g.panelNameConst.halidomAdvanceOkPanel,{item=a.item})end a.proxy:progressHaildom(a.item,b,a.cost_copper)end
_B(_M,"clearCellAttrs",4323)
function createCellAttrs(a)local b=#a.item.dbItem.base_ids if a.cell_attrs and not tolua.isnull(a.cell_attrs)and a._cell_attrs_count==b then return end a:clearCellAttrs()a._cell_attrs_count=b a.cell_attrs=HalidomAdvanceAttrs:new(b)a.panel_attrs:addChild(a.cell_attrs)a.cell_attrs:setPositionY((a.panel_attrs:getSize().height-a.cell_attrs:getSize().height)/2)end
_B(_M,"setItem",1243,"update",1243,"updateCopper",5463,"updateValue",5414)
function updateValue_normal(a)a.lb_full:setVisible(a.isProgressMax)a.lb_cost:setVisible(not a.isProgressMax)a.img_silver:setVisible(not a.isProgressMax)local b=a.item.progress_level+1 if b>=a.item:getProgressMax()then b=a.item:getProgressMax()end local c=a.item.progress_level+1 a.item_id_1,a.item_id_2=a.record.progress_item_cost[c][1],a.record.progress_item_cost[c][2]local d,e=a.record.progress_item_cost_number[c][1],a.record.progress_item_cost_number[c][2]a.slot_1:addContent(a.item_id_1)a.slot_1 ._ui:setVisible(true)a.lb_num1:setVisible(true)a.lb_name1:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_1))a.lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_1))))local f=g.mainData.bagData:getNumByTempId(a.item_id_1)a.lb_num1:setText(string.format("%s/%s",f,d))local h=f<d a.slot_1:setIconOpacity(h)if h then a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num1:setColor(ccc3(0xce,0xba,0xad))end if e>0 then a.slot_2 ._ui:setVisible(true)a.slot_2:addContent(a.item_id_2)a.lb_name2:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_2))a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_2))))local i=g.mainData.bagData:getNumByTempId(a.item_id_2)a.lb_num2:setText(string.format("%s/%s",i,e))local j=i<e a.lb_num2:setVisible(true)a.slot_2:setIconOpacity(j)a.slot_2 ._ui:setVisible(true)if j then a.lb_num2:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num2:setColor(ccc3(0xce,0xba,0xad))end else a.slot_2 ._ui:setVisible(false)a.lb_num2:setVisible(false)end a.lb_level1:setText(a.item.progress_level)a.lb_level2:setText(b)a:updateCopper(a.record.halidom_upgread_cost[c]or 0)a.img_point:setVisible(true)local k=a.item:getProgressAdd(1)for l=1,#a.item.dbItem.base_ids do local m=a.cell_attrs["cell"..l].lb_attrName local n=a.cell_attrs["cell"..l].lb_attr local o=a.cell_attrs["cell"..l].lb_attrAfter local p=a.cell_attrs["cell"..l].img_point o:setVisible(true)p:setVisible(true)local q=a.item.attrMap[l]local r=k[l]if q then local s=g.databaseManager.affixReader:getName(q[1])local t=q[2]+r[2]m:setText(s)n:setText(q[2]or 0)o:setText(t or 0)else m:setText" "n:setText" "o:setText" "p:setVisible(false)end end if a.item.reinforce_level>=a.item.dbItem.progress_need_lv[a.item.progress_level+1]then a.lb_require:setColor(ccc3(0x2f,0xf1,0x35))a.lb_require:setText""else a.lb_require:setColor(ccc3(0xff,0x1e,0x1e))a.lb_require:setText(string.format(lang"pet_4",a.item.dbItem.progress_need_lv[a.item.progress_level+1]))end end
function updateValue_max(a)local b=a.item.progress_level if a.item:getProgressMax()==b then a.lb_num1:setVisible(false)a.lb_num2:setVisible(false)a.slot_1 ._ui:setVisible(false)a.slot_2 ._ui:setVisible(false)end a.lb_level1:setText(a.item.progress_level)a.lb_level2:setText" "a.lb_name1:setText" "a.lb_name2:setText" "a.lb_full:setVisible(a.isProgressMax)a:updateCopper(0)a.img_point:setVisible(true)local c=a.item:getProgressAdd(1)for d=1,4 do local e=a.cell_attrs["cell"..d].lb_attrName local f=a.cell_attrs["cell"..d].lb_attr local h=a.cell_attrs["cell"..d].lb_attrAfter local i=a.cell_attrs["cell"..d].img_point local j=a.item:getProgressMax()>b h:setVisible(j)i:setVisible(j)local k=a.item.attrMap[d]local l=c[d]if k then local m=g.databaseManager.affixReader:getName(k[1])local n=k[2]+l[2]e:setText(m)f:setText(k[2]or 0)h:setText(n or 0)else e:setText" "f:setText" "h:setText" "i:setVisible(false)end end a.lb_require:setText""end
_B(_M,"onBagChange",8376)
function updateGift(a)if a.label_giftName==nil then a.label_giftName=Label:create()a.label_giftName:setFontSize(22)a.label_giftName:setAnchorPoint(ccp(0,0))a.label_giftName:setPosition(ccp(75,-12))a.img_gift:addChild(a.label_giftName)end if a.isProgressMax then a.label_giftName:setText" "a.panel_herogift:setVisible(false)return end local b=a.item.progress_level+1 local c=a.item:getNextProgressGift(a.item.progress_level)local d=""local e=""if c then local f if c.type==1 then f=g.databaseManager.herogiftReader:getRowById(c.gift_id)e=string.format(lang"translate_719",f.name,b)else f=g.databaseManager.halidomSystemGiftReader:getRowById(c.gift_id)e=string.format(lang"translate_719",f.name,b)end a.label_giftName:setText(e)a.panel_herogift:setVisible(true)a.lb_herogift:setText(f.des)else a.label_giftName:setText" "a.panel_herogift:setVisible(false)end end end)
_R("game/modules/halidom/ext/component/HaildomInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
HalidomDetailInfoCell=_RM"halidom.ext.component.attr.HalidomDetailInfoCell"
HalidomWashDetailCell=_RM"halidom.ext.component.HalidomWashDetailCell"
HalidomItemGift=_RM"halidom.ext.component.attr.HalidomItemGift"
HalidomAttrDetailCell=_RM"halidom.ext.component.attr.HalidomAttrDetailCell"
HalidomGemAdd=_RM"halidom.ext.component.attr.HalidomGemAdd"
_B(_M,"ctor",152,"initLayout",3885)
function setItem(a,b)
a:removeItem()
a.item_attr=HalidomAttrDetailCell:new()
a.item_attr:setData(b.attrMap)
a.listView:pushBackCustomItem(a.item_attr)
local c=g.databaseManager.halidomIdleWeeklyPlanReader:getRowById(1)
if b.dbItem.quality>=c.att_quality then
if g.mainData.halidomIdleData.card_end_time and g.mainData.halidomIdleData.card_end_time>0 then
a.item_attr_weekly=HalidomAttrDetailCell:new()
a.item_attr_weekly:setData(b.weekly_attrMap)
a.item_attr_weekly.panel:getUIByName("Image_quality"):loadTexture(string.format("%sword/halidom_idle_add.png",g.resPathConst.PublicSource))
a.listView:pushBackCustomItem(a.item_attr_weekly)
end
end
if b.dbItem.open_concise==1 and next(b.washAttr)then
a.item_wash=HalidomWashDetailCell:new()
a.item_wash:setData(b)
a.listView:pushBackCustomItem(a.item_wash)
end
a.item_gift=HalidomItemGift:new()
a.item_gift:setItem(b)
a.listView:pushBackCustomItem(a.item_gift)
a.item_gem_add=HalidomGemAdd:new()
a.item_gem_add:setItem(b)
a.listView:pushBackCustomItem(a.item_gem_add)
a.halidomDetailInfo=HalidomDetailInfoCell:new()
a.halidomDetailInfo:setItem(b)
a.listView:pushBackCustomItem(a.halidomDetailInfo)
end
_B(_M,"setDbItem",592,"update",1346,"removeItem",1305,"dispose",1402) end)
_R("game/modules/halidom/ext/component/HaildomStrengthUIAdapter",function(...) module(...,seeall"lib.Class",_PS)HaildomExtProxy=_RM"halidom.ext.HaildomExtProxy"BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"HalidomStrengthAttrs=_RM"halidom.ext.component.HalidomStrengthAttrs"UIEffectUtil=require"ui.UIEffectUtil"
_B(_M,"dispose",4686)
function ctor(a,b,c)super.ctor(a,b,c)a.proxy=HaildomExtProxy:ins()a.proxy:checkDataAvialable(function()a:dataReady()end)end
function dataReady(a)a:regNote()a:loadRes()a.isBtnAvailable=true a.itemList=a.proxy.expItemList a:initLayout()a:initItem()end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_halidom_levelUp"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_level=a.panel:getUIByName"Label_level"a.label_exp=a.panel:getUIByName"Label_exp"a.bar=a.panel:getUIByName"ProgressBar_7"a.panel_attrs=a.panel:getUIByName"Panel_attrs"a.panel:getUIByName"Button_levelUpFive":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUp":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUpFive":setTitleOffsetPosition(ccp(0,2))a.panel:getUIByName"Button_levelUp":setTitleOffsetPosition(ccp(0,2))a.progressBarAdapter=ProgressBarAdapter:new()a.progressBarAdapter:regUI{label_level=a.label_level,bar=a.bar,label_per=a.label_exp}local b=function(b)if b and a.item:isReinforceLimit()then a.label_exp:setText(lang"ui_4147")end end a.progressBarAdapter.callback=b end
_B(_M,"initItem",7997,"createEventTable",6755,"createTabSound",4995,"regNote",1430,"removeNote",841,"onBagChange",6518)
function checkHalidomLevelUpRequest(a,b)local c,d=a.proxy:isHalidomCanLevelUp(b)if d=="level_limit"then g.alertSuspend:showAlert(lang"translate_745")elseif d=="no_item"then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.itemList[1]})end return c end
_B(_M,"playEffect",1859)
function onButtonLvUp(a,b)if a.isBtnAvailable==true then if a:checkHalidomLevelUpRequest(a.item)==false then return end local c,d,e=a.item:getReinforceExp()if d>=e then b=0 end local f=function(b)a:onLvUp(b)end a.proxy:reinforceHaildom(a.item,b,f)a.isBtnAvailable=false end end
function onLvUp(a,b)a.isBtnAvailable=true local c=b.newLevel-a.v1 local d=b.cost local e={}local f=a.item:getReinforceExp()local g=a.item:getReinforceAdd(f)local h=a.item:getReinforceAdd(f-c)for i,j in ipairs(a.item.attrMap)do g[i][2]=g[i][2]-h[i][2]table.insert(e,g[i])end local k=function()a.haildomExtPanel:onLevelUp(c,e)end a:playEffect(k,d)a:updateValue(true)end
_B(_M,"onTouchSlot",4017,"setItem",2762,"clearCellAttrs",4323)
function createCellAttrs(a)local b=#a.item.dbItem.base_ids if a.cell_attrs and not tolua.isnull(a.cell_attrs)and a._cell_attrs_count==b then return end a:clearCellAttrs()a._cell_attrs_count=b a.cell_attrs=HalidomStrengthAttrs:new(b)a.panel_attrs:addChild(a.cell_attrs)a.cell_attrs:setPositionY((a.panel_attrs:getSize().height-a.cell_attrs:getSize().height)/2)end
_B(_M,"update",3615,"setHistoryExpInfo",2204,"getHistoryExpInfo",1221,"updateValue",8270,"getProgressExpMap",3966)
if not _patchedRecheck4LoadRes_scripts_game_modules_halidom_ext_component_HaildomStrengthUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_halidom_ext_component_HaildomStrengthUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_bao"end end end)
_R("game/modules/halidom/ext/component/HalidomAdvanceAttrs",function(...) module(...,_SU"BaseUI",_PS)
HalidomAdvanceCell=_RM"halidom.ext.component.HalidomAdvanceCell"
CELL_WIDTH=400
CELL_HEIGHT=30
_B(_M,"createInstance",199,"ctor",3020)
function createAttrsUI(a)
for b=a.cell_num,1,-1 do
a["cell"..b]=HalidomAdvanceCell:new()
a:addChild(a["cell"..b])
a["cell"..b]:setPositionY((a.cell_num-b)*CELL_HEIGHT)
end
a:setSize(CCSize(CELL_WIDTH,CELL_HEIGHT*a.cell_num))
end
_B(_M,"dispose",115) end)
_R("game/modules/halidom/ext/component/HalidomAdvanceCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_attrs_cell2")
a.lb_attrName=a.panel:getUIByName("Label_attrName")
a.lb_attr=a.panel:getUIByName("Label_attr")
a.lb_attrAfter=a.panel:getUIByName("Label_attrAfter")
a.img_point=a.panel:getUIByName("Image_point")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2) end)
_R("game/modules/halidom/ext/component/HalidomAdvanceOkPanel",function(...) module(...,_SU"tierPromotion.BaseUpgradeOkPanel",_PS)
HalidomIconEffect=_RM"halidom.main.component.HalidomIconEffect"
_uiJson="UI_halidom_UpgradeSucess"
_attrCount=6
_rollCount=7
_fixedAction12Frames=260
_iconEffectKey="HalidomIconEffect"
_B(_M,"parseArgs",936)
function updateValue(a)
local b=a.item.progress_level-1
a:_applyTypedGift(a.item:getNextProgressGift(b),"halidomSystemGiftReader")
a.labelName1:setText(string.format(lang("translate_1577"),b))
a.labelName2:setText(string.format(lang("translate_1577"),b+1))
local c=a.item.attrMap
local d=a.item:getProgressAdd(1)
a.attr_add={}
local e=g.databaseManager.affixReader
for f=1,6 do
local h=c[f]
if h then
local i=h[2]
local j=i-d[f][2]
a:_setAttrRow(f,e:getName(h[1]),j,i)
else
a:_setAttrRow(f,nil)
end
end
end
function getName(a)return g.panelNameConst.halidomAdvanceOkPanel end end)
_A("game/modules/halidom/ext/component/HalidomAdvanceSlot","game/modules/bingfu/ext/component/BingFuAdvanceSlot")
_A("game/modules/halidom/ext/component/HalidomGuideUIAdapter","game/modules/bingShu/component/BingShuGuideUIAdapter")
_R("game/modules/halidom/ext/component/HalidomStrengthAttrs",function(...) module(...,_SU"BaseUI",_PS)
HalidomStrengthCell=_RM"halidom.ext.component.HalidomStrengthCell"
CELL_WIDTH=400
CELL_HEIGHT=30
_B(_M,"createInstance",199,"ctor",3020)
function createAttrsUI(a)
for b=a.cell_num,1,-1 do
a["cell"..b]=HalidomStrengthCell:new()
a:addChild(a["cell"..b])
a["cell"..b]:setPositionY((a.cell_num-b)*CELL_HEIGHT)
end
a:setSize(CCSize(CELL_WIDTH,CELL_HEIGHT*a.cell_num))
end
_B(_M,"dispose",115) end)
_R("game/modules/halidom/ext/component/HalidomStrengthCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_attrs_cell")
a.lb_attrName=a.panel:getUIByName("Label_attrName")
a.lb_attr=a.panel:getUIByName("Label_attr")
a.lb_attrAdd=a.panel:getUIByName("Label_attrAdd")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2) end)
_R("game/modules/halidom/ext/component/HalidomWashCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HaildomExtProxy=_RM"halidom.ext.HaildomExtProxy"
UIEffectUtil=_RU"UIEffectUtil"
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
data=nil
_B(_M,"dispose",1681)
function ctor(a)
super.ctor(a)
a._proxy=HaildomExtProxy:ins()
a._panel=g.baseJsonUI:new("UI_halidom_xilian_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a.label_att_name=a._panel:getUIByName("Label_att_name")
a.label_att_num=a._panel:getUIByName("Label_att_num")
a.label_att_per=a._panel:getUIByName("Label_att_per")
a.image_suo_no=a._panel:getUIByName("Image_suo_no")
a.image_suo_yes=a._panel:getUIByName("Image_suo_yes")
a.label_tishi=a._panel:getUIByName("Label_tishi")
a.image_bg=a._panel:getUIByName("Image_bg")
a.panel_touch=a._panel:getUIByName("Panel_touch")
local function b(b,c)
if c==TOUCH_EVENT_ENDED then
if a.parent._isAotoWash then
g.alertSuspend:showAlert(lang("translate_3907"))
return
end
a._proxy:lockXiLianField(a.data.item,a.index)
end
end
a.image_suo_no:addTouchEventListener(b)
local function c(b,c)
if c==TOUCH_EVENT_ENDED then
if a.parent._isAotoWash then
g.alertSuspend:showAlert(lang("translate_3907"))
return
end
a._proxy:unlockXiLianField(a.data.item,a.index)
end
end
a.image_suo_yes:addTouchEventListener(c)
local function d(b,c)
if c==TOUCH_EVENT_ENDED then
local d=a.data.itemSlotInfo
if not d then
return
end
local e=function()
a._proxy:openSlotByItem(a.data.item,d)
end
local f={
cancelCb=nil,
sureCb=e,
cost=a.data.item.dbItem.xilian_item_unlock[a.data.itemSlotInfo],
item=a.data.item,
slot=d
}
g.moduleManager.open(g.panelNameConst.soulStoneWashOpenItemSlotPanel,f)
end
end
a:addNoter()
end
_B(_M,"addNoter",1425,"removeNoter",839,"onPlay",4132)
function setData(a,b,c)
super.setData(a,b,c)
a.data=b
a.parent=b.parent
a.index=c
a:updateCell()
end
function updateCell(a)
a:setPanelClick(true)
if a.data.isOpen then
if a.data.attr_id then
a:setTipShow(false)
a:setQualityColor()
a:setDesc()
a:setPanelClick(false,a.data.attr_lock)
else
a:setTipShow(true,lang("ui_4468"))
end
elseif a.data.unlockNum then
local b=a.data.unlockNum-a.data.curWashNum
if b<=0 then
a:setTipShow(true,lang("ui_4468"))
else
a:setTipShow(true,string.format(lang("translate_3689"),b))
end
elseif a.data.itemSlotInfo then
a:setTipShow(true,"")
a:setItemSlotTipShow(true)
end
end
function setDesc(a)
local b=g.databaseManager.halidomWashInfoReader:getRowById(a.data.attr_id)
local c=g.databaseManager.affixReader:getAffixNameById(b.affix_id)
a.label_att_name:setText(c)
a.label_att_num:setText((a.data.attr_type==1 and a.data.attr_num/10000*100 or a.data.attr_num)..(a.data.attr_type==1 and"%"or""))
local d=math.ceil(a.data.att_per)
if d==100 and a.data.att_per~=100 then
d=99
end
a.label_att_per:setText("("..d.."%)")
a.image_suo_no:setVisible(not a.data.attr_lock)
a.image_suo_yes:setVisible(a.data.attr_lock)
end
_B(_M,"setQualityColor",6061)
function setTipShow(a,b,c)
a.label_att_name:setVisible(not b)
a.label_att_num:setVisible(not b)
a.label_att_per:setVisible(not b)
a.image_suo_no:setVisible(not b)
a.image_suo_yes:setVisible(not b)
a.label_tishi:setVisible(b)
if b and c then
a.label_tishi:setText(c)
end
end
_B(_M,"setItemSlotTipShow",2159)
function setPanelClick(a,b,c)
local function d(a,b)
end
local function e(b,c)
if c==TOUCH_EVENT_ENDED then
if a.parent._isAotoWash then
g.alertSuspend:showAlert(lang("translate_3907"))
return
end
a._proxy:lockXiLianField(a.data.item,a.index)
end
end
local function f(b,c)
if c==TOUCH_EVENT_ENDED then
if a.parent._isAotoWash then
g.alertSuspend:showAlert(lang("translate_3907"))
return
end
a._proxy:unlockXiLianField(a.data.item,a.index)
end
end
if b then
a.panel_touch:addTouchEventListener(d)
else
if c then
a.panel_touch:addTouchEventListener(f)
else
a.panel_touch:addTouchEventListener(e)
end
end
end
_B(_M,"playAction",5694,"stopLabelAction",2576) end)
_R("game/modules/halidom/ext/component/HalidomWashDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50 _noteHeight=nil
_B(_M,"createInstance",199,"ctor",1753)
function init(a)
a.panel=g.baseJsonUI:new("UI_halidom_xilian_shuxing")
a.panel_title=a.panel:getUIByName("Panel_title")
a.img_title=a.panel:getUIByName("Image_title")
a.label_num=a.panel:getUIByName("Label_att_num")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b)
titleImgUrl="public_word_xilianshuxing"
if titleImgUrl then
a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,titleImgUrl))
end
a.item=b
a.label_num:setText("")
local c=0
for d,e in ipairs(b.washAttr)do
if e.attr_id then
c=c+1
end
end
local f=c
local h=0
for i=c,1,-1 do
local j=b.washAttr[i]
local k=g.databaseManager.halidomWashInfoReader:getRowById(j.attr_id).affix_id
if k~=0 then
h=h+1
local l=j.attr_value
local m=a:createLabel(k,l,j.attr_id)
m:setPosition(ccp(30,_labelHeight*(h-1)+5+a._noteHeight))
a:addChild(m)
end
end
local n=f*_labelHeight+_titleHeight+a._noteHeight
a.panel_title:setPositionY(_labelHeight*f+5+a._noteHeight)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,n))
a:setSize(CCSizeMake(a.panel:getSize().width,n))
end
function getXilianNum(a,b)
local c=0
if b then
local d=b.dbItem.xilian_value
local e=b.dbItem.xilian_point
local f={}
for h,i in pairs(d)do
f[i]=e[h]
end
if b.washAttr then
local j=b.dbItem.xilian_value
for k,l in pairs(b.washAttr)do
if l then
if not g.util:tableIsNil(l)then
local m,n=a:getItemQualityAndPer(l.attr_id,l.attr_num,j)
c=c+f[m]
end
end
end
end
end
return c
end
function getItemQualityAndPer(a,b,c,d)
local e=1
local f=1
local h=g.databaseManager.halidomWashInfoReader:getRowById(b)
for i,j in ipairs(d)do
local k=h["value_"..j]
if k then
if c>=k[1]and c<=k[2]then
e=i
break
end
end
end
f=c/h.max_value*100
return e,f
end
function createLabel(a,b,c,d)
local e=1
local f=CCLabelTTF:create("","",22)
f:setColor(ccc3(0xce,0xba,0xad))
f:ignoreAnchorPointForPosition(false)
f:setAnchorPoint(ccp(0,0))
f:setPositionX(0)
f:setHorizontalAlignment(kCCTextAlignmentLeft)
f:setVerticalAlignment(kCCTextAlignmentCenter)
local h=CCLabelTTF:create("","",22)
h:setColor(ccc3(0xFF,0xFF,0xFF))
h:ignoreAnchorPointForPosition(false)
h:setAnchorPoint(ccp(0,0))
h:setPositionX(0)
h:setHorizontalAlignment(kCCTextAlignmentLeft)
h:setVerticalAlignment(kCCTextAlignmentCenter)
f:setString(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
h:setString(g.databaseManager.affixReader:getShowValue(b,c))
local i=a.item.dbItem.xilian_value
local j=a:getItemQualityAndPer(d,c,i)
f:setColor(ccc3(g.qualityColourConst.getColourByQualityId(j)))
h:setColor(ccc3(g.qualityColourConst.getColourByQualityId(j)))
local k=Layout:create()
k:setSize(CCSizeMake(200,30))
k.num=e
if is_gift then
k:setSize(CCSizeMake(f:getDimensions().width,f:getDimensions().height))
k.num=e
end
k:addNode(f)
h:setPositionX(140)
k:addNode(h)
return k
end
_B(_M,"createTabSound",533,"createEventTable",533,"onTishi",6192) end)
_R("game/modules/halidom/ext/component/HalidomWashPanel",function(...) module(...,_SU"BasePanel",_PS)
SoulStoneWashDes=_RM"heroSoulJade.component.SoulStoneWashDes"
SoulStoneWashDesCellPer=_RM"heroSoulJade.component.SoulStoneWashDesCellPer"
ArmWashNoteCell=_RM"heroSoulJade.component.SoulStoneWashCell"
_B(_M,"ctor",2048,"_init",805,"_initLayout",5255,"_setLayout",5452,"createMapBg",519)
function getWashNoteData(a)
local b=g.databaseManager.halidomWashInfoReader:getAllIds()
local c={}
local d={}
for e=1,#b do
local f=g.databaseManager.halidomWashInfoReader:getRowById(b[e])
for h=1,10 do
if f["value_"..h]then
d[h]={}
d[h].quality=h
d[h].per=f["pro_"..h]/100 .."%"
end
end
table.insert(c,{des=f.des,maxValue=f.per and f.max_value/100 .."%"or f.max_value})
end
return c,d
end
_B(_M,"dispose",107)
function getName(a)return g.panelNameConst.HalidomWashPanel end end)
_R("game/modules/halidom/ext/component/HalidomWashUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
HaildomExtProxy=_RM"halidom.ext.HaildomExtProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
AdvancedCostCell=_RM"heroSoulJade.component.AdvancedCostCell"
HalidomWashCell=_RM"halidom.ext.component.HalidomWashCell"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
MAX_QUALITY=4
_B(_M,"update",1347,"setItem",3390)
function _refreshLayout(a)
local b=a._item._washQualityData
a.lockNum=0
a.haveHighQuality=false
for c,d in ipairs(b)do
if d.isOpen and d.att_quality then
if d.att_quality>=MAX_QUALITY and not d.attr_lock then
a.haveHighQuality=true
end
if d.attr_lock then
a.lockNum=a.lockNum+1
end
end
d.item=a._item
d.parent=a
end
a:setSuccinctAtt(b)
a:setCost(type(maxLv)=="string",a.lockNum)
a:setSuperAttr()
a._label_color:setText(SoulStoneConst.COLOR_STRING[a:getMaxQualityColor()])
a._label_color:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a:getMaxQualityColor())))
end
function getMaxQualityColor(a)
local b=a._item.dbItem.xilian_value
local c=0
for d,e in pairs(b)do
if c<e then
c=e
end
end
return c
end
function setCost(a)
local b=a.panel:getUIByName("Panel_cost")
b:setVisible(false)
local c=a._item["templateId"]
local d=a._item["reinforce_level"]-1
local e=""
local f=a.panel:getUIByName("Label_cost")
f:setText(e)
f={}
local g=a._item.dbItem.xilian_cost
f[1]={id=g[2],num=g[3],item=a._item}
if a.lockNum>0 then
f[1].num=a._item.dbItem.suo_cost[a.lockNum]
end
a._itemListView:resetData(f)
end
_B(_M,"setSuccinctAtt",1594)
function setSuperAttr(a)
a._label_add:setText("")
a._label_reduce:setText("")
a.panel:getUIByName("Label_jia"):setText("")
a.panel:getUIByName("Label_jian"):setText("")
end
function addNoter(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst.HALIDOM_WASH_UPDATE,a._refreshLayout,a)
regNotification(g.noteConst.HALIDOM_AUTOWASH_STOP,a.stopAutoWash,a)
end
function removeNoter(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.HALIDOM_WASH_UPDATE,a)
removeNotification(g.noteConst.HALIDOM_AUTOWASH_STOP,a)
end
function ctor(a)
a._proxy=HaildomExtProxy:ins()
a:addNoter()
a:_initLayout()
super.ctor(a)
end
_B(_M,"bagUpdate",594)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_xilian")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._image_red=a.panel:getUIByName("Image_red")
a._attListView=ListViewWithBaseCellAdapter:new()
a._attListView:regUI(a.panel:getUIByName("ListView_att"),HalidomWashCell,38)
a._itemListView=ListViewWithBaseCellAdapter:new()
a._itemListView:regUI(a.panel:getUIByName("ListView_item"),AdvancedCostCell,215)
a._label_add=a.panel:getUIByName("Label_jia_value")
a._label_reduce=a.panel:getUIByName("Label_jian_value")
a._label_color=a.panel:getUIByName("Label_color")
a._button_auto=a.panel:getUIByName("Button_auto")
end
function _initRedPoint(a)local b=false a._image_red:setVisible(b)end
function _lvUpHandler(a)
if a._isAotoWash then
g.alertSuspend:showAlert(lang("translate_3907"))
return
end
if a.haveHighQuality then
local b={
cancelCb=nil,
sureCb=function()
a._proxy:halidomXiLian(a._item,nil)
end,
tip1=lang("translate_3685"),
tip2="",
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,b)
else
a._proxy:halidomXiLian(a._item,nil)
end
end
function onButtonWashIntro(a)g.moduleManager.open(g.panelNameConst.HalidomWashPanel)end
_B(_M,"_directWash",4761,"_autoWash",6818)
function startAutoWash(a)
if not a._proxy:checkWashHalidom(a._item,true)then
return
end
a._autoWashCb=function()
g.util:performWithDelay(a._button_auto,function()a:_autoWashLvUpHandler(a.needQuality,a._autoWashCb)end,1)
end
local b=function(b)
a.needQuality=b
a:_autoWashLvUpHandler(-1,a._autoWashCb)
a._isAotoWash=true
a._itemListView:getCellByIndex(1)._icon:setTouchEnabled(false)
a._button_auto:setTitleText(lang("translate_4503"))
end
g.moduleManager.open(g.panelNameConst.soulJadeChoosePanel,b)
end
function _autoWashLvUpHandler(a,b,c)
if not a._proxy:checkWashHalidom(a._item,true)then a:stopAutoWash()return end
if b>0 then
local d=a._item._washQualityData
for e,f in pairs(d)do
if f.isOpen and not f.attr_lock and f.att_quality and f.att_quality>=b then
a:stopAutoWash()
return
end
end
end
a._proxy:halidomXiLian(a._item,c)
end
function stopAutoWash(a)
if a._isAotoWash then
local b=a._itemListView:getCellByIndex(1)
if b then
b._icon:setTouchEnabled(true)
end
a._button_auto:setTitleText(lang("ui_4483"))
a._button_auto:stopAllActions()
a._isAotoWash=false
a._autoWashCb=nil
end
end
_B(_M,"getShowAttrData",36)
function createEventTable(a)
local b={}
b["Button_advance"]=function()a:_lvUpHandler()end
b["Button_directive"]=function()a:_directWash()end
b["Button_shuoming_1"]=function()a:onButtonWashIntro()end
b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,165)end
b["Button_auto"]=function()a:_autoWash()end
return b
end
function createTabSound(a)
local b={}
b["Button_advance"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_directive"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shuoming_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_auto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"dispose",5729,"upToTopLayer",132,"removeAllItems",1300) end)
_R("game/modules/halidom/ext/component/attr/HalidomAttrDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=45
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_halidom_attr_in")
a.panel_title=a.panel:getUIByName("Panel_attr_title")
a:addChild(a.panel)
end
_B(_M,"setData",7642,"createLabel",7732) end)
_A("game/modules/halidom/ext/component/attr/HalidomDetailInfoCell","game/modules/bingShu/component/attr/BingShuDetailInfoCell")
_R("game/modules/halidom/ext/component/attr/HalidomGemAdd",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",6798)
function setItem(a,b)
a.gem_add=b.dbItem["progress_gem_add_des"]
a.progress_level=b.progress_level
a:_initGift()
end
_B(_M,"_getColor",4515)
function _getGiftNum(a)return#a.gem_add end
_B(_M,"_creatLabelName",4894,"_creatLabelDes",6127)
function _initGift(a)
a._container:removeAllChildrenWithCleanup(true)
local b=a.gem_add
local c=a.progress_level
local d=0
local e=10
local f=a:_getGiftNum()
if(f==0)then
local g=Label:create()
g:setColor(ccc3(0xec,0xd7,0xb7))
g:setFontSize(22)
g:setAnchorPoint(ccp(0.5,1))
a._container:addChild(g)
g:setText(lang("translate_1636"))
d=d+35
g:setPosition(ccp(225,d))
d=d+20
a.titlePanel:setPositionY(d)
local h=10
local i,j=a.panel:getSize().width,d+a.titlePanel:getSize().height
a:setSize(CCSize(i,j+h))
return
end
for k=f,1,-1 do
local l=b[k]
local m,n=l[1],l[2]
local o,p=a:_getColor(m<=c)
local q=n
local r=string.format("<tp=1,c=%s,fs=22,>%s@|",o,q)
if(m>c)then
r=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("hero_attr_content_gift_1").."@|",m)..r
end
r="<>"..r
local s=a:_creatLabelDes(r)
a._container:addChild(s)
d=d+s:getTextHeight()+7
s:setPosition(ccp(e,d))
end
d=d+3
a.titlePanel:setPositionY(d)
local t=10
a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+t))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/halidom/ext/component/attr/HalidomItemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_skill")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titleLbl=a.panel:getUIByName("Label_title")
a._titleLbl:setText(lang("hero_attr_title_gift"))
a._container=a.panel:getUIByName("Panel_container")
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_texing.png")
end
_B(_M,"setItem",3726,"_getColor",4515,"_getGiftNum",193,"_creatLabelName",4894,"_creatLabelDes",6129)
function _initGift(a)
a._container:removeAllChildrenWithCleanup(true)
local b=a.gift_data
local c=a.progress_level
local d=0
local e=150
local f=a:_getGiftNum()
if(f==0)then
local h=Label:create()
h:setColor(ccc3(0xec,0xd7,0xb7))
h:setFontSize(22)
h:setAnchorPoint(ccp(0.5,1))
a._container:addChild(h)
h:setText(lang("translate_1637"))
d=d+35
h:setPosition(ccp(225,d))
d=d+20
a.titlePanel:setPositionY(d)
local i=10
local j,k=a.panel:getSize().width,d+a.titlePanel:getSize().height
a:setSize(CCSize(j,k+i))
return
end
for l=f,1,-1 do
local m=b[l]
local n,o,p=m.level,m.gift_id,m.type
local q=(n<=c)and(a.isActivate)
local r,s=a:_getColor(q)
local t
if p==1 then
t=g.databaseManager.herogiftReader:getRowById(o)
elseif p==2 then
t=g.databaseManager.halidomSystemGiftReader:getRowById(o)
end
local u=a:_creatLabelName(s,t["name"])
a._container:addChild(u)
local v=nil
if(p==2)then
v=ImageView:create()
v:loadTexture("jsonUI/publicSource/bg/public_bg_tianfudi.png")
a._container:addChild(v)
v:setAnchorPoint(ccp(0,1))
end
local w=t.des or lang("heroFormation_2")
local x=string.format("<tp=1,c=%s,fs=22,>%s@|",r,w)
if(n>c)then
x=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("hero_attr_content_gift_1").."@|",n)..x
elseif n==0 and(not a.isActivate)then
x=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_1638").."@|")..x
end
x="<>"..x
local y=a:_creatLabelDes(x)
a._container:addChild(y)
d=d+y:getTextHeight()+7
u:setPosition(ccp(35,d))
y:setPosition(ccp(e,d))
if(v)then
v:setPosition(ccp(-7,d+5))
end
end
d=d+3
a.titlePanel:setPositionY(d)
local z=10
a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+z))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/halidom/main/HalidomMainProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",681,"getHalidomDataById",1367)
function getHalidomIconData(a)return g.databaseManager.halidomSysReader:getAllIds()end
function getIndexByHalidomId(a,b)
for c,d in ipairs(a:getHalidomIconData())do
if d==b then
return c
end
end
end
function getCurrentHalidomId(a)return g.mainData.halidomData.current_id end
_B(_M,"combineMap",4814)
function getRebornReward(a,b)
local c={}
local d=a:getHalidomExpReward(b.reinforce_exp)
c=a:combineMap(d,c)
local e={}
local f=0
for h=1,b.progress_level do
local i=b.dbItem["progress_item_cost"][h]
local j=b.dbItem["progress_item_cost_number"][h]
for k,l in ipairs(i)do
if e[l]==nil then
e[l]=j[k]
else
e[l]=e[l]+j[k]
end
end
f=f+b.dbItem["halidom_upgread_cost"][h]
end
c=a:combineMap(e,c)
local m={}
for n,o in pairs(b.halidom_slot_map)do
m[o.dbItem.id]=(m[o.dbItem.id]or 0)+o.num
end
c=a:combineMap(m,c)
local p={}
for q,r in pairs(c)do
table.insert(p,{g.priceTypeConst.ITEM,q,r})
end
if f>0 then
table.insert(p,{g.priceTypeConst.COPPER,0,f})
end
return p
end
function getHalidomExpGoods(a)
local b={10038,10039,10040,10041}
local c={}
for d,e in ipairs(b)do
local f=g.itemFactory:getRecord(e)
table.insert(c,f)
end
table.sort(c,function(a,b)
return a["enhance_provide_exp"]>b["enhance_provide_exp"]
end
)
return c
end
function getHalidomExpReward(a,b)
local c=a:getHalidomExpGoods()
local d={}
local e=b
for f,g in ipairs(c)do
local h=math.floor(e/g["enhance_provide_exp"])
e=e%g["enhance_provide_exp"]
if h>0 then
d[g.id]=h
end
end
return d
end
function reborn(a,b,c,d)
g.network:sendMsg("halidom.rebornHalidom",function(e,f)a:onReborn(e,f,c,b,d)end,{b.dbItem.id})
end
function onReborn(a,b,c,d,e,f)
if b=="ok"then
local h=e.dbItem.halidom_renascence_cost[1][1]
local i=e.dbItem.halidom_renascence_cost[1][2]
g.spendManager:spendByInfo(h,i)
g.rewardManager:addRewardsByFixTb(f,false)
e:reborn()
if d then d()end
end
end
function activate(a,b,c)
if g.mainData.bagData:getNumByTempId(b.dbItem.fragment_id[1][1])<b.dbItem.fragment_id[1][2]then
g.alertSuspend:showAlert(lang("ui_771"))
return
end
g.network:sendMsg("halidom.composeHaildom",function(d,e)a:onActivate(d,e,c,b)end,{b.dbItem.id})
end
function onActivate(a,b,c,d,e)
if b=="ok"then
e:setActivate(true)
if d then d()end
FormationTipUtil:showFcTip()
end
end
function leave(a,b,c)
if b==a:getCurrentHalidomId()then
if c then c()end
return
end
g.network:sendMsg("halidom.leave",function(d,e)a:onLeave(d,e,c,b)end,{b})
end
function onLeave(a,b,c,d,e)
if b=="ok"then
g.mainData.halidomData.current_id=e
d()
end
end end)
_R("game/modules/halidom/main/HalidomMainScene",function(...) module(...,_SU"BaseScene",_PS)BagConsts=_RM"bag.BagConst.BagConsts"HalidomMainProxy=_RM"halidom.main.HalidomMainProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ProgressBarWithUI=require"ui.progressBar.ProgressBarWithUI"HalidomLeftCell=_RM"halidom.main.component.HalidomLeftCell"HalidomDetailCell=_RM"halidom.main.component.HalidomDetailCell"HalidomWeeklyDetailCell=_RM"halidom.main.component.HalidomWeeklyDetailCell"GemSlot=_RM"halidom.main.component.GemSlot"HalidomIconEffect=_RM"halidom.main.component.HalidomIconEffect"HalidomGemTitle=_RM"halidom.main.component.HalidomGemTitle"HalidomGemInfoCell=_RM"halidom.main.component.HalidomGemInfoCell"HalidomSystemGift=_RM"halidom.main.component.HalidomSystemGift"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"HalidomUnionItem=_RM"halidom.main.HalidomUnion.HalidomUnionItem"gem_slot_tb=nil GEM_EFFECT_1="common/UI_shenqibaoshixiangqianiTX_baodian"GEM_EFFECT_2="common/UI_shenqibaoshixiangqianiTX_xunhuan"FIRE_EFFECT="common/UI_shenqibaoshixiangqianiTX_huoyan"
function dispose(a)if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a:removeNoter()a:clear_slot()if not tolua.isnull(a.bigIcon)then a.bigIcon:dispose()a.bigIcon:removeFromParentAndCleanup(true)a.bigIcon=nil end a.currentData=nil a.proxy=nil super.dispose(a)end
function ctor(a,b,c)super.ctor(a,b,c)a.gem_slot_tb={}a.proxy=HalidomMainProxy:ins()end
_B(_M,"enterShow",2989)
function addNoter(a)regNotification(g.noteConst.HALIDOM_ICON_SELECTED,a.select_item,a)regNotification(g.noteConst.HALIDOM_GEM_SELECTED,a.update_gem,a)regNotification(g.noteConst.HALIDOM_REINFORCE_OK,a._update_status,a)regNotification(g.noteConst.HALIDOM_PROGRESS_OK,a._update_status,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)regNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_RED_POINT,a.setHalidomIdleRp,a)regNotification(g.noteConst.HALIDOM_WEEKLY_REFRESH,a.showInfo,a)end
function removeNoter(a)if hasNotification(g.noteConst.HALIDOM_ICON_SELECTED,a)then removeNotification(g.noteConst.HALIDOM_ICON_SELECTED,a)end if hasNotification(g.noteConst.HALIDOM_GEM_SELECTED,a)then removeNotification(g.noteConst.HALIDOM_GEM_SELECTED,a)end if hasNotification(g.noteConst.HALIDOM_REINFORCE_OK,a)then removeNotification(g.noteConst.HALIDOM_REINFORCE_OK,a)end if hasNotification(g.noteConst.HALIDOM_PROGRESS_OK,a)then removeNotification(g.noteConst.HALIDOM_PROGRESS_OK,a)end if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end if hasNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_RED_POINT,a)then removeNotification(g.noteConst.NOTE_HALIDOMIDLE_REFRESH_RED_POINT,a)end if hasNotification(g.noteConst.HALIDOM_WEEKLY_REFRESH,a)then removeNotification(g.noteConst.HALIDOM_WEEKLY_REFRESH,a)end end
function dataReady(a)a:addNoter()a:loadEffect()a:_initLayout()a:_initListView()a:_bgEffect()a:_update()a:sceneReady()a:updateRedStatus()end
function _initLayout(a)a.panel=g.baseJsonUI:new"UI_halidom_main"a.panel_effect_down=a.panel:getUIByName"Panel_effect_down"a.panel_progress=a.panel:getUIByName"Panel_progress"a.panel_gem=a.panel:getUIByName"Panel_gem"a.panel_halidom_down=a.panel:getUIByName"Panel_halidom_effect"a.listview_right=a.panel:getUIByName"ListView_bgRight"a.listview_left=a.panel:getUIByName"ListView_halidom"a.lb_name=a.panel:getUIByName"Label_name"a.bar=ProgressBarWithUI:new(a.panel:getUIByName"ProgressBar_fragment")a.lb_exp=a.panel:getUIByName"Label_exp"a.img_gem2=a.panel:getUIByName"Image_gem_2"a.img_gem3=a.panel:getUIByName"Image_gem_3"a.img_gem4=a.panel:getUIByName"Image_gem_4"a.img_gem6=a.panel:getUIByName"Image_gem_6"a.bt_get=a.panel:getUIByName"Button_get"a.bt_awake=a.panel:getUIByName"Button_awake"a.bt_fragment=a.panel:getUIByName"Button_fragment"a.bt_composite=a.panel:getUIByName"Button_composite"a.bt_reinforce=a.panel:getUIByName"Button_qianghua"a.bt_reborn=a.panel:getUIByName"Button_chongsheng"a.bt_halidom_idle=a.panel:getUIByName"Button_halidom_idle"a.img_halidom_idle_red=a.panel:getUIByName"Image_halidom_idle_red"a.img_red=a.panel:getUIByName"Image_composite_red"a.img_reinforce_red=a.panel:getUIByName"Image_qianghua_red"a.img_gem2:setVisible(false)a.img_gem3:setVisible(false)a.img_gem4:setVisible(false)a.img_gem6:setVisible(false)a.img_up=a.panel:getUIByName"Image_up"a.img_down=a.panel:getUIByName"Image_down"a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)end
function setHalidomIdleRp(a)a.img_halidom_idle_red:setVisible(g.mainData.halidomIdleData:getHalidomIdleRp())end
function _initListView(a)a._listViewLeftAdapter=ListViewWithBaseCellAdapter:new()a._listViewLeftAdapter:regUI(a.listview_left,HalidomLeftCell,125,0,0,120,0)a._listViewLeftAdapter:regScorllViewEventCb(a.cellArrow,a)end
_B(_M,"cellArrow",5557,"setBarStatus",6710)
function select_item(a,b)a.currentData=b.data a.current_halidom_id=a.currentData.dbItem.id if a.currentData.progress_level and a.currentData.progress_level>0 then a.lb_name:setText(string.format("%s+%s",a.currentData.dbItem.name,a.currentData.progress_level))else a.lb_name:setText(a.currentData.dbItem.name)end a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentData.dbItem.quality)))if not tolua.isnull(a.bigIcon)then a.bigIcon:dispose()a.bigIcon:removeFromParentAndCleanup(true)a.bigIcon=nil end a.bigIcon=HalidomIconEffect:new()a.bigIcon:setDbInfo(a.currentData.dbItem,true)a.panel_halidom_down:addChild(a.bigIcon)a:checkStatus()a:showInfo()a:updateRedStatus()end
function select_gem(a)for b,c in ipairs(a.gem_slot_tb)do c:update_slot()end a:showInfo()end
function update_gem(a,b)local c=b.data.op local d=b.data.pos for e,f in ipairs(a.gem_slot_tb)do f:update_slot()end if c=="add"or c=="transfer"then local g=a.gem_slot_tb[d]g:playEffect()end a:showInfo()end
function _update_status(a,b)local c=b.data if c==a.currentData then a:select_gem()end if a.currentData.progress_level and a.currentData.progress_level>0 then a.lb_name:setText(string.format("%s+%s",a.currentData.dbItem.name,a.currentData.progress_level))else a.lb_name:setText(a.currentData.dbItem.name)end end
function bagUpdate(a)a:updateRedStatus()end
_B(_M,"checkGemOpen",3718)
function checkStatus(a)a.img_gem2:setVisible(false)a.img_gem3:setVisible(false)a.img_gem4:setVisible(false)a.img_gem6:setVisible(false)if a.currentData.isActivate then a.bigIcon:isActivate()a.bt_get:setVisible(false)a.bt_awake:setVisible(false)a.bt_fragment:setVisible(true)a.panel_progress:setVisible(false)a.panel_gem:setVisible(true)a.bt_composite:setVisible(true)a.bt_reinforce:setVisible(true)a.bt_reborn:setVisible(true)local b=a.currentData.dbItem.hole_number if a["img_gem"..b]then a["img_gem"..b]:setVisible(true)end a:createGemSlot()else a.bigIcon:isNotActivate()a.bt_composite:setVisible(false)a.bt_fragment:setVisible(false)a.bt_reinforce:setVisible(false)a.bt_reborn:setVisible(false)a.panel_gem:setVisible(false)a.panel_progress:setVisible(true)local c=a:setBarStatus(a.currentData.dbItem)if c>=1 then a.bt_get:setVisible(false)a.bt_awake:setVisible(true)else a.bt_get:setVisible(true)a.bt_awake:setVisible(false)end end end
function createGemSlot(a)a:clear_slot()for b,c in ipairs(a.currentData.dbItem.coords)do a["slot"..b]=GemSlot:new()a["slot"..b]:setData(a.currentData,b)a.panel_gem:addChild(a["slot"..b])a["slot"..b]:setPosition(ccp(c[1],c[2]))table.insert(a.gem_slot_tb,a["slot"..b])end end
function clear_slot(a)for b,c in ipairs(a.gem_slot_tb)do c:dispose()c:removeFromParentAndCleanup(true)c=nil end a.gem_slot_tb={}end
function showInfo(a)a.listview_right:removeAllItems()local b=HalidomDetailCell:new()b:setData(a.currentData.attr_show_map)a.listview_right:pushBackCustomItem(b)local c=g.databaseManager.halidomIdleWeeklyPlanReader:getRowById(1)if a.currentData.isActivate and a.currentData.dbItem.quality>=c.att_quality and g.mainData.halidomIdleData.card_end_time and g.mainData.halidomIdleData.card_end_time>0 then local d=HalidomWeeklyDetailCell:new()d:setData(a.currentData.weekly_attrMap)a.listview_right:pushBackCustomItem(d)end local e=HalidomSystemGift:new()e:setItem(a.currentData)a.listview_right:pushBackCustomItem(e)local f=HalidomGemTitle:new()f:setData(a.currentData)a.listview_right:pushBackCustomItem(f)for h=1,a.currentData.dbItem.hole_number do local i=HalidomGemInfoCell:new()i:setData(a.currentData,h)a.listview_right:pushBackCustomItem(i)end local j=g.databaseManager.halidomUnionReader:getUnionRowMapByQuality(a.currentData.dbItem.quality)if next(j)~=nil then local k=HalidomUnionItem:new()k:setData(a.currentData)a.listview_right:pushBackCustomItem(k)end a:setHalidomIdleStatus()end
function setHalidomIdleStatus(a)if not a.currentData.isActivate then a.bt_halidom_idle:setVisible(false)return end local b=g.databaseManager.halidomIdleConfigReader:getRowById(1)if a.currentData.dbItem.quality<b.quality then a.bt_halidom_idle:setVisible(false)return end a.bt_halidom_idle:setVisible(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_264))end
function activate(a)local b=function()a._effect_util:playSucessEffect("jihuo",0)a:checkStatus()a:showInfo()local b=a._listViewLeftAdapter:getCellByIndex(a._listViewLeftAdapter:getSelectedIndex())b:setStatus()end a.proxy:activate(a.currentData,b)end
function _update(a)a._listViewLeftAdapter:resetData(a.proxy:getHalidomIconData())local b=a.proxy:getIndexByHalidomId(a.proxy:getCurrentHalidomId())a._listViewLeftAdapter:selectedIndex(b)end
function createTabEvent(a)local b={}b.Button_exit=function()a:close_sys()end b.Panel_halidom_touch=function()g.moduleManager.open(g.panelNameConst.haildomExtPanel,{item=a.currentData})end b.Button_get=function()g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.currentData.dbItem.fragment_id[1][1]})end b.Button_awake=function()a:activate()end b.Button_fragment=function()g.moduleManager.open(g.panelNameConst.bagHalidomPanel)end b.Button_composite=function()local b,c=a:checkGemOpen()if b then g.moduleManager.open(g.panelNameConst.gemComposePanel)else g.alertSuspend:showAlert(string.format(lang"zyl_bag_11",c))end end b.Button_qianghua=function()g.moduleManager.open(g.panelNameConst.haildomExtPanel,{item=a.currentData})end b.Button_chongsheng=function()a:reborn()end b.Button_halidom_idle=function()g.moduleManager.open(g.panelNameConst.halidomIdlePanel)end return b end
function reborn(a)if not a.currentData.isActivate then g.alertSuspend:showAlert(lang"translate_1740")return end if not(a.currentData.reinforce_exp>0)then g.alertSuspend:showAlert(lang"translate_1741")return end local b=a.proxy:getRebornReward(a.currentData)if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_GEM)then return end local c=a.currentData.dbItem.halidom_renascence_cost[1][1]local d=a.currentData.dbItem.halidom_renascence_cost[1][2]local e=function()local e=function()a:_update()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)end if not g.spendManager:checkIsEnoughByInfo(c,d,true)then return end a.proxy:reborn(a.currentData,e,b)end local f={hasMoney={type=c,price=d}}g.moduleManager.open(g.panelNameConst.getHalidomRewardTip,{b,e,f})end
function createTabSound(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_get=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_awake=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_fragment=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_composite=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_halidom_idle=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_qianghua=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_chongsheng=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function close_sys(a)local b=function()g.moduleManager.backScene()end a.proxy:leave(a.current_halidom_id,b)end
function updateRedStatus(a)if a.currentData.isActivate then a.img_red:setVisible(g.mainData.bagData:checkGemComposePoint())else a.img_red:setVisible(false)end a.img_reinforce_red:setVisible(a.currentData:checkReinforceRedPoint())for b,c in ipairs(a._listViewLeftAdapter:getShowAllCell())do c:setStatus()end a:setHalidomIdleRp()end
_B(_M,"backScene",1751)
function getName(a)return g.sceneNameConst.halidomMainScene end
if not _patchedRecheck4LoadRes_scripts_game_modules_halidom_main_HalidomMainScene_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_halidom_main_HalidomMainScene_lua_V1=true function loadEffect(a)g.assetManager:loadRes"common/UI_shenqibaoshixiangqianiTX_baodian"g.assetManager:loadRes"common/UI_shenqibaoshixiangqianiTX_xunhuan"g.assetManager:loadRes"common/UI_shenqibaoshixiangqianiTX_huoyan"end function unloadEffect(a)g.assetManager:removeRes"common/UI_shenqibaoshixiangqianiTX_baodian"g.assetManager:removeRes"common/UI_shenqibaoshixiangqianiTX_xunhuan"g.assetManager:removeRes"common/UI_shenqibaoshixiangqianiTX_huoyan"end end if not _patchedRecheck4HalidomBgV1 then _patchedRecheck4HalidomBgV1=true function _bgEffect(a)if a.panel_effect_down and not tolua.isnull(a.panel_effect_down)then g.uiEffectUtil:playArmature("UI_shenqibaoshixiangqianiTX_huoyan","UI_shenqibaoshixiangqianiTX_huoyan",ccp(0,0),1,a.panel_effect_down)end end end end)
_R("game/modules/halidom/main/HalidomUnion/HalidomUnionCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_union_des")
a:addChild(a.panel)
a.Label_union_name=a.panel:getUIByName("Label_union_name")
a.Panel_des=a.panel:getUIByName("Panel_des")
end
function setData(a,b,c)
local d="30f038"
local e=""
if c then
a.Label_union_name:setText(b.name..":")
a.Label_union_name:setColor(ccc3(48,240,56))
e=b.des_name
else
a.Label_union_name:setText(b.name..":")
a.Label_union_name:setColor(ccc3(255,255,255))
d="F8F8FF"
e=b.des
end
a._container=a.Panel_des
local f=a:_creatLabelDes(d,e)
a._container:addChild(f)
local g=f:getTextHeight()
f:setPositionY(15)
if g+10>40 then
a:setSize(CCSize(a.panel:getSize().width,g+10))
end
a.panel:setPositionX(3)
a.panel:setPositionY(g+5)
end
function _creatLabelDes(a,b,c,d)
c=c or""
local e=string.format("<tp=1,c=%s,fs=18,>%s@|",b,c)
local f,h=g.richTextUtil:hypertextToTable(e)
local i=g.richTextUtil:createRichTextFromTable(f,CCSize(141,0),h)
i:setAnchorPoint(ccp(0,0))
return i
end end)
_R("game/modules/halidom/main/HalidomUnion/HalidomUnionItem",function(...) module(...,_SU"BaseUI",_PS)
HalidomUnionCell=_RM"halidom.main.HalidomUnion.HalidomUnionCell"
_B(_M,"createInstance",199)
function ctor(a,b)super.ctor(a,b)a:_initLayout()end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_show_union_cell")
a:addChild(a.panel)
a.Panel_container=a.panel:getUIByName("Panel_container")
end
function setData(a,b)
a._itemData=b
local c=g.databaseManager.halidomUnionReader:getUnionRowMapByQuality(a._itemData.dbItem.quality)
local d=10
local e=0
local f=d
for h,i in ipairsByKey(c)do
local j=HalidomUnionCell:new()
j:setData(i,a._itemData:isActivityByUnionId(i.id))
a.Panel_container:addChild(j)
local k=j:getSize()
f=f-k.height-d
j:setPosition(ccp(e,f))
end
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height+(-1*f)))
a.panel:setPositionY(-1*f)
end end)
_R("game/modules/halidom/main/component/GemSlot",function(...) module(...,_SU"BaseUI",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
HalidomConst=_RC"HalidomConst"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_gem_inlay")
a.panel_effect=a.panel:getUIByName("Panel_effect")
a.panel_effect_up=a.panel:getUIByName("Panel_effect_up")
a.img_add=a.panel:getUIByName("Image_inlay")
a.lb_lock=a.panel:getUIByName("Label_lock")
a.img_lock=a.panel:getUIByName("Image_lock")
a.lb_gem=a.panel:getUIByName("Label_gem")
a.img_red=a.panel:getUIByName("Image_inlay_red")
a.img_gem=a.panel:getUIByName("Image_gem")
a:addChild(a.panel)
a.img_add:setTouchEnabled(true)
a.img_gem:setTouchEnabled(true)
a.img_gem:ignoreContentAdaptWithSize(false)
a.img_gem:setSize(CCSize(100,100))
g.util.addLabelStroke(a.lb_lock,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_gem,ccc3(0,0,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b="UI_shenqibaoshixiangqianiTX_xunhuan"
g.uiEffectUtil:playArmature(b,b,ccp(0,0),1,a.panel_effect)
a.panel_effect:setVisible(false)
UIEffectUtil:playFloat(a.img_add,ccp(0,-8),ccp(0,8),1.5)
UIEffectUtil:playFloat(a.img_gem,ccp(0,-8),ccp(0,8),1.5)
end
function createTabEvent(a)
local b={}
b["Image_inlay"]=function()g.moduleManager.open(g.panelNameConst.gemSelectPanel,{pos=a.pos,halidom_info=a.halidom_info})end
b["Image_gem"]=function()a:selected_gem()end
return b
end
_B(_M,"createTabSound",3382)
function setData(a,b,c)
a.halidom_info=b
a.pos=c
a:update_slot()
end
_B(_M,"playEffect",4006)
function update_slot(a)
local b=a.halidom_info.dbItem.hole_type[a.pos]
a.lb_gem:setText(string.format(lang("translate_1694"),HalidomConst.TYPE_NAME[b]))
a.img_red:setVisible(false)
a.img_gem:setVisible(false)
a.panel_effect:setVisible(false)
if a.halidom_info.progress_level>=a.halidom_info.dbItem.hole_open[a.pos]then
local c,d=a:checkGemOpen()
if c then
a.lb_lock:setVisible(false)
a.img_lock:setVisible(false)
a.img_add:setVisible(true)
a:checkAddGem()
a.img_red:setVisible(a.halidom_info:checkRedByPos(a.pos))
else
a.lb_lock:setVisible(true)
a.img_lock:setVisible(true)
a.img_add:setVisible(false)
a.lb_lock:setText(string.format(lang("translate_714"),d))
end
else
a.lb_lock:setVisible(true)
a.img_lock:setVisible(true)
a.img_add:setVisible(false)
local e,f=a:checkGemOpen()
if e then
a.lb_lock:setText(string.format(lang("translate_1695"),a.halidom_info.dbItem.hole_open[a.pos]))
else
a.lb_lock:setText(string.format(lang("translate_714"),f))
end
end
end
_B(_M,"checkGemOpen",3718)
function checkAddGem(a)
a.img_gem:setVisible(false)
local b=a.halidom_info:getGemByPos(a.pos)
if b then
a.img_gem:setVisible(true)
local c=b.small_pic
a.img_gem:loadTexture(c)
a.img_add:setVisible(false)
a.panel_effect:setVisible(true)
end
end
function selected_gem(a)
g.moduleManager.open(g.panelNameConst.gemTakeOffPanel,{pos=a.pos,halidom_info=a.halidom_info})
end
function dispose(a)
a.halidom_info=nil
a.pos=nil
super.dispose(a)
end end)
_R("game/modules/halidom/main/component/HalidomDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=24 _titleHeight=40
_B(_M,"createInstance",199,"ctor",1013,"init",3888,"setData",7661)
function createLabel(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xce,0xba,0xad))
d:setAnchorPoint(ccp(0,0))
d:setPositionX(0)
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xFF,0xFF,0xFF))
e:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(200,30))
f:addChild(d)
e:setPositionX(d:getSize().width+5)
f:addChild(e)
return f
end end)
_R("game/modules/halidom/main/component/HalidomGemInfoCell",function(...) module(...,_SU"BaseUI",_PS)
BaseItemWithNameIcon=_RS"itemIcon.BaseItemWithNameIcon"
HalidomConst=_RC"HalidomConst"
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_show_gem_cell_cell")
a:addChild(a.panel)
a.img_gem=a.panel:getUIByName("Image_gem")
a.panel_attrs=a.panel:getUIByName("Panel_attrs")
a:setSize(a.panel:getSize())
end
function setData(a,b,c)
a.item=b
local d=b:getGemByPos(c)
a.gemInfo=d
if d then
a:addGemIcon(d)
a:addAttr(d.dbItem["attr"])
else
a:addNote(b.dbItem.hole_type[c])
end
end
function addNote(a,b)
local c=Label:create()
c:setFontSize(20)
c:setColor(ccc3(0xff,0xc8,0x5c))
c:setAnchorPoint(ccp(0,0))
c:setText(string.format(lang("translate_1691"),HalidomConst.TYPE_NAME[b]))
local d=(a.panel_attrs:getSize().width-c:getSize().width)/2
local e=(a.panel_attrs:getSize().height-c:getSize().height)/2
c:setPosition(ccp(d,e))
a.panel_attrs:addChild(c)
end
_B(_M,"addGemIcon",6169,"addAttr",3627,"createAttribute",7419)
function createLabel(a,b,c)
local d=Label:create()
d:setFontSize(20)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(20)
e:setColor(ccc3(0xff,0xf8,0xd0))
e:setAnchorPoint(ccp(0,0))
local f=a.item:getActiviteUnionAddPercent()
local h=0.0
if f[b]then
h=f[b]/10000
end
local i=(1+a.item.progress_gem_add/10000+h)
if a.gemInfo.dbItem.gem_type>=5 then
i=1
end
e:setText(g.databaseManager.affixReader:getShowValue(b,math.floor(c*i)))
local j=Layout:create()
j:setSize(CCSizeMake(130,22))
j:addChild(d)
e:setPositionX(d:getSize().width+5)
j:addChild(e)
return j
end
_B(_M,"dispose",224) end)
_R("game/modules/halidom/main/component/HalidomGemTitle",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_show_gem_cell")
a.lb_add=a.panel:getUIByName("Label_add")
a.lb_colorAdd=a.panel:getUIByName("Label_colourAdd")
a.lb_gemLimit=a.panel:getUIByName("Label_gem_limit")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
local c=b.progress_gem_add/100
if c>0 and b.isActivate then
a.lb_add:setText(string.format(lang("translate_3108"),c))
else
a.lb_add:setText(" ")
end
c=b.progress_colorgem_add/100
if c>0 and b.isActivate then
a.lb_colorAdd:setText(string.format(lang("translate_4128"),c))
else
a.lb_colorAdd:setText(" ")
end
a.lb_gemLimit:setText(string.format(lang("translate_3109"),lang("quality_"..b.dbItem.gem_quality_limit)))
end
_B(_M,"dispose",224) end)
_R("game/modules/halidom/main/component/HalidomIconEffect",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"ctor",1532)
function setDbInfo(a,b,c)
if b["effect_down"]then
a:addEffectDown(b["effect_down"])
end
if b["spine_id"]then
a.icon=g.spineSpriteManager:getLihuiSprite(b["spine_id"])
a:setSize(a.icon:getContentSize())
else
a.icon=ImageView:create()
a.icon:loadTexture(string.format("%shalidom/%s.png",g.resPathConst.GameImage,b["big_pic"]))
a:setSize(a.icon:getSize())
end
a:addChild(a.icon)
if b["effect_up"]then
a:addEffectUp(b["effect_up"])
end
if b["spine_other"]then
local d=b["spine_other"]
a.spine_other=g.spineSpriteManager:getEffectSprite(d,d)
a:addChild(a.spine_other)
a.spine_other:playAnimation(d,true)
end
if c then
a:setOffect(b["move"][1],b["move"][2])
a:setScaleIcon(b["scale"])
else
a:setOffect(b["move_in"][1],b["move_in"][2])
a:setScaleIcon(b["scale_in"])
end
a.info=b
end
_B(_M,"isActivate",7166,"isNotActivate",6658,"setScaleIcon",5392,"setOffect",7507,"playFloat",7295)
function addEffectDown(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="halidom/"
a.effectSpriteDown=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectSpriteDown)
a.effectSpriteDown:play()
end
function addEffectUp(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="halidom/"
a.effectSpriteUp=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectSpriteUp)
a.effectSpriteUp:play()
end
_B(_M,"dispose",6642) end)
_R("game/modules/halidom/main/component/HalidomLeftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/icon/halidomSmall/halidom_zi.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/icon/halidomSmall/halidom_cheng.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/icon/halidomSmall/halidom_hong.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/icon/halidomSmall/halidom_jin.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/icon/halidomSmall/halidom_anjin.png",
}
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_halidom_list_cell")
a.img_choose=a.panel:getUIByName("Image_select")
a.img_red=a.panel:getUIByName("Image_red")
a.img_slot=a.panel:getUIByName("Image_slot")
a:addChild(a.panel)
a.frame=ImageView:create()
a.frame:ignoreContentAdaptWithSize(false)
a.img_slot:addChild(a.frame)
a.frame:setSize(CCSize(138,136))
a.frame:setPosition(ccp(50,50))
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a.img_slot:addChild(a.icon)
a.icon:setSize(CCSize(138,136))
a.icon:setPosition(ccp(50,50))
a:setSize(a.panel:getSize())
a.img_choose:setVisible(false)
a.img_red:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",2659,"createTabSound",1990)
function setData(a,b,c)
super.setData(a,b,c)
a._data=g.mainData.halidomData.halidomMap[b]
a:setStatus()
end
function setStatus(a,b)
a.frame:loadTexture(ColorMap[a._data.dbItem.quality])
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a._data.dbItem.small_pic))
if a._data.isActivate==true then
g.util:shader(a.img_slot,0,true)
else
g.util:shader(a.img_slot,1,true)
end
a.img_red:setVisible(a:checkRedPoint())
end
_B(_M,"checkRedPoint",651)
function setSelected(a)
a.img_choose:setVisible(true)
sendNotification(g.noteConst.HALIDOM_ICON_SELECTED,a._data)
end
_B(_M,"cancelSelected",611,"dispose",954) end)
_R("game/modules/halidom/main/component/HalidomSystemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",4911,"setItem",3726,"_getColor",4515,"_getGiftNum",193,"_creatLabelName",4894,"_creatLabelDes",6127)
function _initGift(a)
a._container:removeAllChildrenWithCleanup(true)
local b=a.gift_data
local c=a.progress_level
local d=0
local e=10
local f=a:_getGiftNum()
if(f==0)then
local h=Label:create()
h:setColor(ccc3(0xec,0xd7,0xb7))
h:setFontSize(22)
h:setAnchorPoint(ccp(0.5,1))
a._container:addChild(h)
h:setText(lang("translate_1637"))
d=d+35
h:setPosition(ccp(225,d))
d=d+20
a.titlePanel:setPositionY(d)
local i=10
local j,k=a.panel:getSize().width,d+a.titlePanel:getSize().height
a:setSize(CCSize(j,k+i))
return
end
for l=f,1,-1 do
local m=b[l]
local n,o,p=m.level,m.gift_id,m.type
local q=(n<=c)and(a.isActivate)
local r,s=a:_getColor(q)
if p==2 then
local t=g.databaseManager.halidomSystemGiftReader:getRowById(o)
local u=t.des or lang("heroFormation_2")
local v=string.format("<tp=1,c=%s,fs=22,>%s@|",r,u)
local w=string.format("<tp=1,c=%s,fs=22,>%s  @|",r,t["name"])
if(n>c)then
v=string.format(w.."<tp=1,c=ffc85c,fs=22,>"..lang("hero_attr_content_gift_1").."@|",n)..v
elseif n==0 and(not a.isActivate)then
v=string.format(w.."<tp=1,c=ffc85c,fs=22,>"..lang("translate_1638").."@|")..v
else
v=w..v
end
v="<>"..v
if c>=n or n==0 then
local x=a:_creatLabelDes(v)
a._container:addChild(x)
d=d+x:getTextHeight()+7
x:setPosition(ccp(e,d))
end
end
end
d=d+3
a.titlePanel:setPositionY(d)
local y=10
a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+y))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/halidom/main/component/HalidomWeeklyDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=24 _titleHeight=40
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_halidom_idle_show_attr_cell")
a.panel_title=a.panel:getUIByName("Panel_title")
a:addChild(a.panel)
end
_B(_M,"setData",7661,"createLabel",7731) end)
_R("game/modules/halidom/main/getRewardTip/GetHalidomRewardTip",function(...) module(...,_SU"BasePanel",_PS)
DecomposeGainItemCell=_RM"decompose.getRewardTip.DecomposeGainItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",5589)
function init(a)
a.panel=g.baseJsonUI:new("UI_haildom_ConfirmPanel")
a.listview=a.panel:getUIByName("ListView_item")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_des=a.panel:getUIByName("Label_des")
a.panel_show=a.panel:getUIByName("Panel_show")
a.img_gold=a.panel:getUIByName("Image_gold")
a.lb_gold=a.panel:getUIByName("Label_goldNum")
a.bt_cancel=a.panel:getUIByName("Button_cancel")
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a.bt_cancel:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:setOutSideClose(true)
a.bt_confirm:setTitleText(lang("decompose_sure"))
a.bt_cancel:setTitleText(lang("decompose_cancel"))
a.lb_des:setText(lang("decompose_spend_tip"))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,DecomposeGainItemCell,130,0,4,110,20)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setPanelData()
end
_B(_M,"setPanelData",6240,"setListViewPos",6295,"createTabEvent",4639,"createTabSound",3342,"dispose",2)
function getName(a)return g.panelNameConst.getHalidomRewardTip end end)
_R("game/modules/halidom/main/item/HalidomItem",function(...) module(...,seeall("lib.Class"),_PS)
HalidomUtil=_RM"halidom.HalidomUtil"
HalidomConst=_RC"HalidomConst"
isActivate=nil
reinforce_exp=nil
reinforce_level=nil
progress_level=nil
halidom_slot_map=nil
progress_gem_add=nil
progress_colorgem_add=nil
attrMap=nil
gem_attrMap=nil
colorGem_attrMap=nil
gift_attrMap=nil
system_attrMap=nil
wash_attrMap=nil
attr_show_map=nil
function ctor(a,...)
super.ctor(a,...)
a.isActivate=false
a.attrMap={}
a.gem_attrMap={}
a.colorGem_attrMap={}
a.wash_attrMap={}
end
function initGiftMap(a)
a.giftMap_progress={}
a.giftMap_sys={}
for b,c in ipairs(a["dbItem"]["halidom_gift"])do
local d,e=c[1],c[2]
a.giftMap_progress[d]=e
end
for f,g in ipairs(a["dbItem"]["halidom_system"])do
local h,i=g[1],g[2]
a.giftMap_sys[h]=i
end
end
function setDBItem(a,b)
a.dbItem=b
a.reinforce_exp=0
a.reinforce_level=1
a.progress_level=0
a.progress_gem_add=0
a.progress_colorgem_add=0
a.halidom_slot_map={}
a.washAttr={}
a.wash_num=0
a:initGiftMap()
a:_calculateAttr()
a:setWashData()
end
function setActivate(a,b)
a.isActivate=b
a:freshActiviteUnion()
a:_setCalculateFlag()
end
function setData(a,b)
a.isActivate=true
a.reinforce_exp=b["reinforceExp"]
a.reinforce_level=b["reinforceLevel"]
a.progress_level=b["progressLevel"]
a:_initHalidomSlot(b["va_halidom"])
a.wash_num=b["wash_num"]or 0
a.washAttr=a:convertWashAttr(b["va_wash_attr"])
a:_calculateAttr()
a:setWashData()
end
function reCalculateAttr(a)a:_calculateAttr()end
function _initHalidomSlot(a,b)
a.halidom_slot_map={}
for c,d in pairs(b)do
local e=tonumber(c)
local f=g.itemFactory:creatItem(d)
f:setHalidomIdAndPos(a.dbItem.id,e)
a.halidom_slot_map[e]=f
end
end
function addGem(a,b)
a.halidom_slot_map[b.position]=b
a:_calculateGemAttr()
a:_setCalculateFlag()
a:_calculateShowAttr()
end
function removeGemByPos(a,b)
a.halidom_slot_map[b]=nil
a:_calculateGemAttr()
a:_setCalculateFlag()
a:_calculateShowAttr()
end
function getGemByPos(a,b)return a.halidom_slot_map[b]end
function getGemSlotStatusByPos(a,b)
local c=a.dbItem.hole_open[b]
local d=a.progress_level>=c
local e=a:getGemByPos(b)
local f=a.dbItem.hole_type[b]
return d,f,e
end
function getReinforceExp(a)
local b=a.reinforce_level
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["halidom_levelUp_id"],b)
local d=a.reinforce_exp-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a["dbItem"]["halidom_levelUp_id"],b)
return b,d,c
end
_B(_M,"getReinforceMax",663,"isReinforceLimit",880)
function getLevelTotalExp(a,b)
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["halidom_levelUp_id"],b)
return c
end
_B(_M,"getReinforceAdd",5621,"setReinforceLevel",3526,"getProgressMax",536,"setProgressLevel",2291,"getProgressAdd",5622,"getNextProgressGift",3619)
function getAllGiftData(a)
local b={}
for c,d in pairs(a.giftMap_sys)do
table.insert(b,{type=2,gift_id=d,level=c})
end
a:sortData(b)
return b
end
function sortData(a,b)
table.sort(b,function(a,b)
if a.level~=b.level then
return a.level<b.level
end
end
)
end
function _calculateAttr(a)
a.attrMap={}
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level,a.progress_level)}
table.insert(a.attrMap,e)
end
a.weekly_attrMap={}
local f=g.databaseManager.halidomIdleWeeklyPlanReader:getRowById(1)
if a.dbItem.quality>=f.att_quality then
if g.mainData.halidomIdleData.card_end_time and g.mainData.halidomIdleData.card_end_time>0 then
local h=f.privilege3/10000
for i,j in ipairs(a.attrMap)do
a.weekly_attrMap[i]={j[1],j[2]*h}
end
end
end
a:_calculateGiftAttr()
a:_calculateGemAttr()
a:_calculateSystemAttr()
a:_calculateWashAttr()
a:_calculateShowAttr()
end
_B(_M,"_calculateAttrBase",6138)
function _calculateProgressGemAdd(a)
local b=0
for c,d in ipairs(a.dbItem["progress_gem_add"])do
if(a.progress_level>=d[1])then
b=b+d[2]
end
end
a.progress_gem_add=b
b=0
for e,f in ipairs(a.dbItem["progress_colorgem_add"])do
if(a.progress_level>=f[1])then
b=b+f[2]
end
end
a.progress_colorgem_add=b
end
function _calculateGemAttr(a)
a:_calculateProgressGemAdd()
a.gem_attrMap={}
a.colorGem_attrMap={}
for b,c in pairs(a.halidom_slot_map)do
if c.dbItem.gem_type>=5 then
g.attrUtil:addAttrs(a.colorGem_attrMap,c["dbItem"]["attr"])
else
g.attrUtil:addAttrs(a.gem_attrMap,c["dbItem"]["attr"])
end
end
end
function _calculateGiftAttr(a)
a.gift_attrMap={}
for b,c in ipairs(a.dbItem["halidom_gift"])do
local d,e=c[1],c[2]
if(a.progress_level>=d)then
local f=g.databaseManager.herogiftReader:getRowById(e)
g.attrUtil:addAttrs(a.gift_attrMap,f["attri_ids"])
end
end
end
function _calculateSystemAttr(a)
a.system_attrMap={}
for b,c in ipairs(a.dbItem["halidom_system"])do
local d,e=c[1],c[2]
if(a.progress_level>=d)then
local f=g.databaseManager.halidomSystemGiftReader:getRowById(e)
g.attrUtil:addAttrs(a.system_attrMap,f["scale"])
end
end
end
function _calculateWashAttr(a)
a.wash_attrMap={}
local b=g.databaseManager.halidomWashInfoReader
local c=g.databaseManager.affixReader
for d,e in ipairsByKey(a.washAttr)do
if e.attr_id then
local f=b:getRowById(e.attr_id)
a.wash_attrMap[f.affix_id]=(a.wash_attrMap[f.affix_id]or 0)+e.attr_value
end
end
end
function _setCalculateFlag(a)g.mainData.halidomData:setCalculateFlag()end
function _calculateShowAttr(a)
a.attr_show_map={}
local b={}
for c,d in ipairs(a.attrMap)do
local e,f=d[1],d[2]
a.attr_show_map[c]={e,f}
b[e]=c
end
local g=a:getActiviteUnionAddPercent()
for h,i in pairs(a.gem_attrMap)do
if g[h]then
i=i*(1+a.progress_gem_add/10000+g[h]/10000)
else
i=i*(1+a.progress_gem_add/10000)
end
local j=b[h]
if(j)then
local k=a.attr_show_map[j]
k[2]=k[2]+i
else
table.insert(a.attr_show_map,{h,i})
b[h]=#a.attr_show_map
end
end
for l,m in pairs(a.colorGem_attrMap)do
local n=1
if g[l]then
n=(1+a.progress_colorgem_add/10000)
else
n=(1+a.progress_colorgem_add/10000)
end
m=m*n
local o=b[l]
if(o)then
local p=a.attr_show_map[o]
p[2]=p[2]+m
else
table.insert(a.attr_show_map,{l,m})
b[l]=#a.attr_show_map
end
end
for q,r in pairs(a.gift_attrMap)do
local s=b[q]
if(s)then
local t=a.attr_show_map[s]
t[2]=t[2]+r
else
table.insert(a.attr_show_map,{q,r})
b[q]=#a.attr_show_map
end
end
end
_B(_M,"checkCanActivate",4992)
function checkReinforceRedPoint(a)
if a.isActivate then
if HalidomUtil:isHalidomCanLevelUp(a)then
return true
end
if HalidomUtil:isHalidomCanProgress(a)then
return true
end
if HalidomUtil:isHalidomCanWash(a)then
return true
end
return false
else
return false
end
end
function checkRedPoint(a)
if a.isActivate then
if HalidomUtil:isHalidomCanLevelUp(a)then
return true
end
if HalidomUtil:isHalidomCanProgress(a)then
return true
end
if HalidomUtil:isHalidomCanWash(a)then
return true
end
if a:checkPosRed()then
return true
end
if a:checkHalidomIdleRp()then
return true
end
return false
else
return a:checkCanActivate()
end
end
function checkHalidomIdleRp(a)
local b=g.databaseManager.halidomIdleConfigReader:getRowById(1)
if a.dbItem.quality<b.quality then
return false
end
return g.mainData.halidomIdleData:getHalidomIdleRp()
end
function checkPosRed(a)
local b=g.databaseManager.currentConfigReader:getGemOpenLevel()
if not(g.mainData.userdata.level>=b)then
return false
end
for c=1,a.dbItem["hole_number"]do
local d,e,f=a:getGemSlotStatusByPos(c)
if d and(not f)then
for h,i in pairs(g.mainData.bagData.bagGemMap)do
if i.dbItem["gem_type"]==e then
return true
end
end
end
end
return false
end
function checkRedByPos(a,b)
local c,d,e=a:getGemSlotStatusByPos(b)
if c and(not e)then
for f,h in pairs(g.mainData.bagData.bagGemMap)do
if h.dbItem["gem_type"]==d then
return true
end
end
end
return false
end
function reborn(a)
a.reinforce_exp=0
a.reinforce_level=1
a.progress_level=0
a.progress_gem_add=0
a.progress_colorgem_add=0
a.halidom_slot_map={}
a:_calculateAttr()
a:_setCalculateFlag()
end
function freshActiviteUnion(a)
if not a.isActivate then return end
local b=g.mainData.halidomData.halidomMap or{}
local c={}
for d,e in pairs(b)do
if e.isActivate and e.dbItem.quality==a.dbItem.quality then
table.insert(c,e)
end
end
a._activiteUnionMap={}
local f=g.databaseManager.halidomUnionReader:getUnionRowMapByQuality(a.dbItem.quality)
for h,i in pairs(f)do
if i.union_type==HalidomConst.UNION_CONDITION_TYPE_NUM then
if#c>=i.judge_num then
a._activiteUnionMap[i.id]=i
end
end
end
end
function getActiviteUnionAddPercent(a)
if not a.isActivate then return{}end
a:freshActiviteUnion()
if a._activiteUnionMap==nil then return{}end
local b={}
for c,d in pairs(a._activiteUnionMap)do
for e,f in pairs(d.related_ids)do
if not b[f[1]]then b[f[1]]=0 end
b[f[1]]=b[f[1]]+f[2]
end
end
return b
end
function isActivityByUnionId(a,b)
if not a.isActivate then return false end
a:freshActiviteUnion()
if a._activiteUnionMap==nil then return false end
if a._activiteUnionMap[b]then return true end
return false
end
function convertWashAttr(a,b)
b=toarray(b)
a.washAttr={}
a.washAttrIndex={}
local c=#a.dbItem.xilian_num_unlock
local d=0
local e=function(a)
for b,c in pairs({})do
if c==a then
return b
end
end
end
for f,g in ipairs(b)do
a.washAttr[f+d]=g
a.washAttrIndex[f+d]=f
end
return a.washAttr
end
function getWashIndex(a,b)return a.washAttrIndex[b]end
function addWashNum(a)a.wash_num=a.wash_num+1 end
_B(_M,"setWashAttr",2860,"setWashLockState",2320)
function setWashData(a)local b=a:getWashData()a._washQualityData=b end
function getWashData(a)
local b={}
if a.dbItem.open_concise~=1 then
return b
end
local c,d=a.dbItem.xilian_num,a.dbItem.xilian_num_unlock
for e=1,c do
local f=a.washAttr[e]
local h={}
if f then
if not g.util:tableIsNil(f)then
h.isOpen=true
h.attr_id=f.attr_id
h.attr_num=f.attr_value
h.attr_type=f.attr_type
h.att_quality,h.att_per=a:getItemQualityAndPer(h.attr_id,h.attr_num)
h.attr_lock=f.attr_lock
h.curWashNum=a.wash_num
h.unlockNum=d[e]
h.item=a._item
else
h.isOpen=true
end
else
h.isOpen=false
h.curWashNum=a.wash_num
h.unlockNum=d[e]
h.itemSlotInfo=e>#d and e-#d
h.item=a._item
end
b[e]=h
end
return b
end
function getItemQualityAndPer(a,b,c)
local d=1
local e=1
local f=g.databaseManager.halidomWashInfoReader:getRowById(b)
local h=a.dbItem.xilian_value
for i,j in ipairs(h)do
local k=f["value_"..j]
if k then
if c>=k[1]and c<=k[2]then
d=i
break
end
end
end
e=c/f.max_value*100
return d,e
end end)
_R("game/modules/halidom/main/select/GemSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
GemSelectProxy=_RM"halidom.main.select.GemSelectProxy"
function dispose(a)
a.gem=nil
a.proxy=nil
a.callback_close=nil
super.dispose(a)
end
_B(_M,"createInstance",239)
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(460,133))
a.proxy=GemSelectProxy:ins()
a:initLayout()
end
function initLayout(a)
local b=g.baseJsonUI:new("UI_halidom_gem_choose_inlay")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.lb_name=b:getUIByName("Label_name")
a.img_icon=b:getUIByName("Image_icon")
a.panel_attr=b:getUIByName("Panel_attr")
a.lb_belong=b:getUIByName("Label_inlay")
a.button_equip=b:getUIByName("Button_go")
a.button_loot=b:getUIByName("Button_loot")
end
_B(_M,"createEventTable",4200,"createTabSound",2277)
function setInfo(a,b,c)a.halidom_info=b a.pos=c end
function equip(a)
local b=function()
a.callback_close()
end
a.proxy:addGem(a.pos,a.halidom_info,a.gem,b)
end
function translate(a)
local b=function()
a.callback_close()
end
a.proxy:transferGem(a.pos,a.halidom_info,a.gem,b)
end
function setData(a,b)
a.lb_name:setText(b["dbItem"]["name"])
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])))
a:addIcon(b["dbItem"]["id"])
local c=b:getHalidomInfo()
if c then
a.lb_belong:setText(string.format(lang("translate_1639"),c.dbItem.name))
a.button_equip:setVisible(false)
a.button_loot:setVisible(true)
else
a.lb_belong:setText(" ")
a.button_equip:setVisible(true)
a.button_loot:setVisible(false)
end
a:addAttr(b.dbItem["attr"])
a.gem=b
end
_B(_M,"addIcon",5395,"addAttr",3627,"createAttribute",6622,"createLabel",7745) end)
_R("game/modules/halidom/main/select/GemSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
GemSelectItem=_RM"halidom.main.select.GemSelectItem"
GemSelectProxy=_RM"halidom.main.select.GemSelectProxy"
_B(_M,"dispose",1678)
function ctor(a,b,c)
super.ctor(a,b,c)
a.halidom_info=c["halidom_info"]
a.pos=c["pos"]
a._type=a.halidom_info.dbItem["hole_type"][a.pos]
a.proxy=GemSelectProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",820,"regNote",2,"removeNote",2)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_armChoose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.lb_hide=a.panel:getUIByName("Label_hide")
a.lb_hide:setText(lang("translate_1699"))
a.checkBox=a.panel:getUIByName("CheckBox_12")
a.checkBox:setSelectedState(false)
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_10"),GemSelectItem,133,ArmSelectTitleItem,30,0,2,460)
a.listView:regCellCreater(a.cellCreater,a)
a.listView:resetData(a:getGems(a._type))
a:setOutSideClose(true)
end
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("GemSelectItem")
if d~=nil then
return d
end
d=GemSelectItem:new()
d:setCellType("GemSelectItem")
d:setInfo(a.halidom_info,a.pos)
d.callback_close=function()a:close()end
return d
end
_B(_M,"createEventTable",2649,"createTabSound",1325)
function onCheckBox(a)a:setGems()end
function setGems(a)
local b=a._type
local c=not a.checkBox:getSelectedState()
if(c)then
a.listView:resetData(a:getBagGems(b))
else
a.listView:resetData(a:getGems(b))
end
end
function getBagGems(a,b)
local c={}
for d,e in ipairs(a.proxy:getBagGems(b))do
table.insert(c,e)
end
local f=g.mainData.userdata.currentConfig.halidom_gem_quality[1][1]
if a.halidom_info.dbItem.quality>=f then
for h,i in ipairs(a.proxy:getBagColorGems())do
table.insert(c,i)
end
a.proxy:sortGemBagData(c)
end
local j=ListViewTitleDto:new()
j:setData(lang("translate_1700"))
table.insert(c,1,j)
return c
end
function getGems(a,b)
local c={}
local d=ListViewTitleDto:new()
d:setData(lang("translate_1700"))
table.insert(c,d)
local e=g.mainData.userdata.currentConfig.halidom_gem_quality[1][1]
if a.halidom_info.dbItem.quality>=e then
local f=a.proxy:getBagGems(b)
f=g.util:mergeTable(f,a.proxy:getBagColorGems())
a.proxy:sortGemBagData(f)
for h,i in ipairs(f)do
table.insert(c,i)
end
else
for j,k in ipairs(a.proxy:getBagGems(b))do
table.insert(c,k)
end
end
local l=ListViewTitleDto:new()
l:setData(lang("translate_1701"))
table.insert(c,l)
if a.halidom_info.dbItem.quality>=e then
for m,n in ipairs(a.proxy:getEquipColorGems(nil,a.halidom_info.dbItem.id))do
table.insert(c,n)
end
end
for o,p in ipairs(a.proxy:getEquipGems(b,a.halidom_info.dbItem.id))do
table.insert(c,p)
end
return c
end
function getName(a)return g.panelNameConst.gemSelectPanel end end)
_R("game/modules/halidom/main/select/GemSelectProxy",function(...) module(...,_SC"BaseProxy",_PS)
BagConsts=_RM"bag.BagConst.BagConsts"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.bagData,g.mainData.halidomData}end
function getBagGems(a,b)
local c={}
for d,e in pairs(g.mainData.bagData.bagGemMap)do
if b==e.dbItem.gem_type then
table.insert(c,e)
end
end
a:sortGemBagData(c)
return c
end
function getBagColorGems(a,b)
local c={}
for d,e in pairs(g.mainData.bagData.bagGemMap)do
if b then
if b==e.dbItem.gem_type then
table.insert(c,e)
end
else
if e.dbItem.gem_type>=5 then
table.insert(c,e)
end
end
end
a:sortGemBagData(c)
return c
end
function getEquipGems(a,b,c)
local d={}
for e,f in pairs(g.mainData.halidomData:getAllGems())do
if b==f.dbItem.gem_type and f.halidom_id~=c then
table.insert(d,f)
end
end
a:sortGemBagData(d)
return d
end
function getEquipColorGems(a,b,c)
local d={}
for e,f in pairs(g.mainData.halidomData:getAllGems())do
if b==f.dbItem.gem_type and f.halidom_id~=c then
table.insert(d,f)
elseif not b and f.dbItem.gem_type>=5 and f.halidom_id~=c then
table.insert(d,f)
end
end
a:sortGemBagData(d)
return d
end
function sortGemBagData(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.dbItem.gem_level~=b.dbItem.gem_level then
return a.dbItem.gem_level>b.dbItem.gem_level
end
if a.num~=b.num then
return a.num>b.num
end
if a.templateId~=b.templateId then
return a.templateId>b.templateId
end
end
)
end
function checkColorGemConflict(a,b,c,d)
local e=c.dbItem.gem_type
if e<=4 then
return
end
local f=b.dbItem.quality
local h=0
for i,j in ipairs(g.mainData.userdata.currentConfig.halidom_gem_quality)do
if j[1]==f then
h=j[2]
end
end
local k=0
for l,m in pairs(b.halidom_slot_map)do
if m.dbItem.gem_type==e then
if m.position~=d then
k=k+1
end
if k>=h then
return true
end
end
end
end
function addGem(a,b,c,d,e)
if c.dbItem["gem_quality_limit"]<d.dbItem["quality"]then
g.alertSuspend:showAlert(lang("translate_1697"))
return
elseif a:checkColorGemConflict(c,d,b)then
g.alertSuspend:showAlert(lang("translate_3110"))
return
end
local f=c.dbItem.id
local h=d.id
g.network:sendMsg("halidom.addGem",function(f,g)a:onAddGem(f,g,e,b,c,d)end,{f,b,h})
end
function onAddGem(a,b,c,d,e,f,h)
if b=="ok"then
h:setHalidomIdAndPos(f.dbItem.id,e)
f:addGem(h)
sendNotification(g.noteConst.HALIDOM_GEM_SELECTED,{op="add",pos=e})
if d then d()end
FormationTipUtil:showFcTip()
end
end
function transferGem(a,b,c,d,e)
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_GEM)then return end
if c.dbItem["gem_quality_limit"]<d.dbItem["quality"]then
g.alertSuspend:showAlert(lang("translate_1697"))
return
elseif a:checkColorGemConflict(c,d)then
g.alertSuspend:showAlert(lang("translate_3110"))
return
end
local f=d.halidom_id
local h=c.dbItem.id
local i=d.position
local j=b
g.network:sendMsg("halidom.transferGem",function(f,g)a:onTransferGem(f,g,e,b,c,d)end,{f,h,i,j})
end
function onTransferGem(a,b,c,d,e,f,h)
if b=="ok"then
local i=g.mainData.halidomData.halidomMap[h.halidom_id]
i:removeGemByPos(h.position)
h:setHalidomIdAndPos(f.dbItem.id,e)
f:addGem(h)
sendNotification(g.noteConst.HALIDOM_GEM_SELECTED,{op="transfer",pos=e})
if d then d()end
FormationTipUtil:showFcTip()
end
end
function removeGem(a,b,c)
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_GEM)then return end
g.network:sendMsg("halidom.removeGem",function(d,e)a:onRemoveGem(d,e,b,c)end,{b.halidom_id,b.position})
end
function onRemoveGem(a,b,c,d,e)
if b=="ok"then
local f=g.mainData.halidomData.halidomMap[d.halidom_id]
f:removeGemByPos(d.position)
if e then e()end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.HALIDOM_GEM_SELECTED,{op="remove",pos=d.position})
end
end end)
_R("game/modules/halidom/main/select/GemTakeOffPanel",function(...) module(...,_SU"BasePanel",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
GemSelectProxy=_RM"halidom.main.select.GemSelectProxy"
_B(_M,"dispose",965)
function ctor(a,b,c)
super.ctor(a,b,c)
a.halidom_info=c["halidom_info"]
a.pos=c["pos"]
a.proxy=GemSelectProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)a:initLayout()a:setData()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_halidom_gem_check")
a.panel:addEvent(a:createEventTable())
a:addWidget(a.panel)
a.panel_bg=a.panel:getUIByName("Panel_36")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.panel_bg:setTouchEnabled(false)
a:setOutSideClose(true)
end
_B(_M,"createEventTable",4190)
function onChange(a)
g.moduleManager.open(g.panelNameConst.gemSelectPanel,{pos=a.pos,halidom_info=a.halidom_info})
a:close()
end
function onTakeOff(a)
local b=function()
g.alertSuspend:showAlert(lang("translate_1696"))
a:close()
end
a.proxy:removeGem(a.gem,b)
end
function setData(a)
local b=a.halidom_info:getGemByPos(a.pos)
a.lb_name:setText(b["dbItem"]["name"])
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])))
a:addIcon(b["dbItem"]["id"])
a:addAttr(b.dbItem["attr"])
a.gem=b
end
_B(_M,"addIcon",5394,"addAttr",3627,"createAttribute",6622,"createLabel",7745)
function getName(a)return g.panelNameConst.gemTakeOffPanel end end)
