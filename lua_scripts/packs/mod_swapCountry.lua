local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/swapCountry/SwapCountryPanel",function(...) module(...,_SU"BasePanel",_PS)
SwapCountryProxy=_RM"swapCountry.SwapCountryProxy"
SwapConst=_RC"SwapConst"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
UIEffectUtil=_RU"UIEffectUtil"
TemplateItem=_RS"item.TemplateItem"
HeroConst=_RC"HeroConst"
_proxy=nil
_is_play_effect=nil
function dispose(a)
a._proxy:clearData()
a._proxy=nil
a._type=nil
if a._resourcesUI then
a._resourcesUI:dispose()
end
a._resourcesUI=nil
a:removeNoter()
a:removeRes()
super.dispose(a)
end
function removeRes(a)
g.assetManager:removeRes("common/zhenrongzhuanhuanTX_jiantou")
g.assetManager:removeRes("common/qizhiTX_qun")
g.assetManager:removeRes("common/qizhiTX_wuguo")
g.assetManager:removeRes("common/qizhiTX_shuguo")
g.assetManager:removeRes("common/qizhiTX_weiguo")
g.assetManager:removeRes("common/zhenyingzhuanhuanTX_xuanzhong")
g.assetManager:removeRes("common/qizhiTX_qun_guang")
g.assetManager:removeRes("common/qizhiTX_shuguo_guang")
g.assetManager:removeRes("common/qizhiTX_weiguo_guang")
g.assetManager:removeRes("common/qizhiTX_wuguo_guang")
end
function loadRes(a)
g.assetManager:loadRes("common/zhenrongzhuanhuanTX_jiantou")
g.assetManager:loadRes("common/qizhiTX_qun")
g.assetManager:loadRes("common/qizhiTX_wuguo")
g.assetManager:loadRes("common/qizhiTX_shuguo")
g.assetManager:loadRes("common/qizhiTX_weiguo")
g.assetManager:loadRes("common/zhenyingzhuanhuanTX_xuanzhong")
g.assetManager:loadRes("common/qizhiTX_qun_guang")
g.assetManager:loadRes("common/qizhiTX_shuguo_guang")
g.assetManager:loadRes("common/qizhiTX_weiguo_guang")
g.assetManager:loadRes("common/qizhiTX_wuguo_guang")
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_SWAP_SUCCESS,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_SWAP_SUCCESS,a.onSwapSuccess,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=SwapCountryProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:loadRes()
a:initLayout()
a:playNormalEffect()
a:initResouceUI()
a:updateLayout()
a:addNoter()
a:panelReady()
end
function initResouceUI(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
local b=g.databaseManager.currentConfigReader:getConfig()
local c=b["swap_country_item"]
local d={}
for e,f in pairs(c)do
local h=f[1]
if g.priceTypeConst.ITEM==h then
local i={h,f[2]}
table.insert(d,i)
end
end
table.insert(d,g.priceTypeConst.COPPER)
table.insert(d,g.priceTypeConst.GOLD)
a._resourcesUI:regInfo(d)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replaceCountry_main")
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createTabEvent())
local b=a._panel:getUIByName("Label_add")
local c=a._panel:getUIByName("Label_select")
b:setText(lang("swap_add_country"))
c:setText(lang("swap_select_country"))
a._btn_scane=a._panel:getUIByName("Button_scan")
a._btn_scane:setTitleText(lang("swap_country_scan"))
a._btn_scane:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a._btn_scane:setTitleOffsetPosition(ccp(0,2))
a._btn_swap=a._panel:getUIByName("Button_replace")
a._btn_swap:setTitleText(lang("swap_country"))
a._btn_swap:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a._btn_swap:setTitleOffsetPosition(ccp(0,2))
g.util.addLabelStroke(b)
g.util.addLabelStroke(c)
a._img_cost=a._panel:getUIByName("Image_gold")
a._lb_cost=a._panel:getUIByName("Label_goldNum")
g.util.addLabelStroke(a._lb_cost)
a._btn_add=a._panel:getUIByName("Button_add")
a._btn_select=a._panel:getUIByName("Button_select")
a._add_pos=ccp(a._btn_add:getPosition())
a._select_pos=ccp(a._btn_select:getPosition())
local d=ccc3(0xff,0xc8,0x5c)
local e=ccc3(0x2f,0xf1,0x35)
local f=22
local h={}
h[1]={["txt"]=lang("swap_country_att_des_1"),["color"]=d,["isStroke"]=true}
h[2]={["txt"]="100%",["color"]=e,["isStroke"]=true}
h[3]={["txt"]=lang("swap_country_att_des_2"),["color"]=d,["isStroke"]=true}
local i=a:getRichTable(h)
a._lb_rich_des=g.richTextUtil:createRichTextFromTable(i)
a._lb_rich_des:setPosition(ccp(568,535))
a._panel:addChild(a._lb_rich_des,3)
local j=a._panel:getUIByName("Image_desBg")
local k=a._lb_rich_des:getSize()
local l=CCSize(k.width+50,k.height+10)
j:setSize(l)
a._panel_cost=a._panel:getUIByName("Panel_des")
local m=a._panel:getUIByName("Label_numDes")
m:setText(string.format("%s:",lang("swap_country_times")))
g.util.addLabelStroke(m)
a._lb_swap_num=a._panel:getUIByName("Label_swapNum")
g.util.addLabelStroke(a._lb_swap_num)
end
_B(_M,"getRichTable",6992)
function playNormalEffect(a)
a._arrow_armature=UIEffectUtil:playArmature("zhenrongzhuanhuanTX_jiantou",nil,ccp(g.config.design_w*0.5,250),0,
a._panel)
end
function updateLayout(a)
a:updateAddLayer()
a:updateSelectLayer()
a:updateCostLayer()
a:updateTimesLayer()
end
function updateTimesLayer(a)
local b=a._proxy:getMaxSwapTimes()
local c=a._proxy:getLeftSwapTimes()
a._lb_swap_num:setText(string.format("%s/%s",c,b))
end
function updateAddLayer(a)
a._left_armatrue=a:removeCountryEffect(a._left_armatrue)
a._left_guang=a:removeCountryEffect(a._left_guang)
local b=a._proxy:getLeftCountry()
local c=true
a._btn_add:stopAllActions()
a._btn_add:setPosition(a._add_pos)
if b then
local d=a._panel:getUIByName("Panel_beforeClick")
local e=a._proxy:getEffectNameByCountry(b)
a._left_armatrue=UIEffectUtil:playArmature(e,nil,ccp(0,0),0,d)
a._left_armatrue:setAnchorPoint(CCPoint(0.5,0))
local f=d:getSize().width*0.5
local g=50
a._left_armatrue:setPosition(ccp(f,g))
local h=a._panel:getUIByName("Image_fazhen")
local i=a._proxy:getGuangNameByCountry(b)
a._left_guang=UIEffectUtil:playArmature(i,nil,ccp(0,5),0,h)
c=false
else
local j=a:getFloatEffect()
a._btn_add:runAction(j)
end
a._btn_add:setVisible(c)
end
function updateSelectLayer(a)
a._right_armature=a:removeCountryIcon(a._right_armature)
a._right_guang=a:removeCountryEffect(a._right_guang)
local b=a._proxy:getRightCountry()
local c=true
a._btn_select:stopAllActions()
a._btn_select:setPosition(a._select_pos)
if b then
local d=a._panel:getUIByName("Panel_afterClick")
local e=a._proxy:getEffectNameByCountry(b)
a._right_armature=UIEffectUtil:playArmature(e,nil,ccp(0,0),0,d)
a._right_armature:setAnchorPoint(CCPoint(0.5,0))
local f=d:getSize().width*0.5
local g=50
a._right_armature:setPosition(ccp(f,g))
local h=a._panel:getUIByName("Image_fazhen2")
local i=a._proxy:getGuangNameByCountry(b)
a._right_guang=UIEffectUtil:playArmature(i,nil,ccp(0,5),0,h)
c=false
else
local j=a:getFloatEffect()
a._btn_select:runAction(j)
end
a._btn_select:setVisible(c)
end
function onSwapSuccess(a)
local b=a._proxy:getLeftCountry()
local c=a._proxy:getRightCountry()
a._is_play_effect=true
local d=a._proxy:getListData()
if not d then
local e=a._proxy:getListShowDataByCountry(b,c)
a._proxy:setListData(e)
end
local f={}
f["left_country"]=b
f["right_country"]=c
f["call_back"]=function()
a._proxy:clearDataByCountry(b)
a._proxy:clearDataByCountry(c)
a._proxy:setLeftCountry()
a._proxy:setRightCountry()
a._proxy:setListData()
a:updateLayout()
a._is_play_effect=false
end
g.moduleManager.open(g.panelNameConst.swapCountryOkPanel,f)
end
function updateCostLayer(a)
local b=a._proxy:getLeftCountry()
local c=a._proxy:getRightCountry()
local d=false
if b and c then
local e=a._proxy:getSwapCountryCost()
local f=0
local h=nil
local i=1
for j,k in pairs(e)do
local l=k[1]
local m=k[2]
f=k[3]
if g.priceTypeConst.ITEM==l then
local n=TemplateItem:new(m)
h=n.small_pic
i=0.4
else
h=g.priceIconFactory:getPriceIconPath(l)
end
end
if h then
a._img_cost:loadTexture(h)
a._img_cost:setScale(i)
end
a._img_cost:setScale(i)
a._lb_cost:setText(tostring(f))
d=true
end
a._panel_cost:setVisible(d)
end
function bagUpdate(a)a:updateCostLayer()end
_B(_M,"removeCountryIcon",2991,"removeCountryEffect",2991,"playShakeAction",2479)
function getFloatEffect(a)
local b=1
local c=10
local d=CCMoveBy:create(b,ccp(0,c))
local e=CCMoveBy:create(b,ccp(0,-c))
local f=CCArray:create()
f:addObject(d)
f:addObject(e)
return CCRepeatForever:create(CCSequence:create(f))
end
_B(_M,"formationHandler",1728,"closeHandler",1066)
function addHandler(a)
local b={}
b["use"]=SwapConst.USE_ADD
b["call_back"]=function()
a:updateLayout()
end
g.moduleManager.open(g.panelNameConst.swapCountrySelectPanel,b)
end
function selectHandler(a)
local b={}
b["use"]=SwapConst.USE_SELECT
b["call_back"]=function()
a:updateLayout()
end
g.moduleManager.open(g.panelNameConst.swapCountrySelectPanel,b)
end
function swapHandler(a)
if a._is_play_effect then
return
end
local b=a._proxy:getLeftCountry()
local c=a._proxy:getRightCountry()
if b and c then
local d={}
d["left_country"]=b
d["right_country"]=c
d["button_type"]=SwapConst.BUTTON_SWAP
g.moduleManager.open(g.panelNameConst.swapCountryPreviewPanel,d)
else
g.alertSuspend:showAlert(lang("swap_country_select_tip"))
end
end
function scanHandler(a)
local b=a._proxy:getLeftCountry()
local c=a._proxy:getRightCountry()
if b and c then
local d={}
d["left_country"]=b
d["right_country"]=c
d["button_type"]=SwapConst.BUTTON_SCAN
g.moduleManager.open(g.panelNameConst.swapCountryPreviewPanel,d)
else
g.alertSuspend:showAlert(lang("swap_country_select_tip"))
end
end
function explainHandler(a)g.moduleManager.open(g.panelNameConst.introductionPanel,16)end
function createTabEvent(a)
local b={}
b["Button_exit"]=function()a:closeHandler()end
b["Button_formation"]=function()a:formationHandler()end
b["Panel_beforeClick"]=function()a:addHandler()end
b["Panel_afterClick"]=function()a:selectHandler()end
b["Button_add"]=function()a:addHandler()end
b["Button_select"]=function()a:selectHandler()end
b["Button_replace"]=function()a:swapHandler()end
b["Button_scan"]=function()a:scanHandler()end
b["Button_explain"]=function()a:explainHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_formation"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_beforeClick"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_afterClick"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_select"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_replace"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_scan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.swapCountryPanel end end)
_R("game/modules/swapCountry/SwapCountryProxy",function(...) module(...,_SC"BaseProxy",_PS)
SwapConst=_RC"SwapConst"
HeroConst=_RC"HeroConst"
ListViewTitleDto=_RS"ListViewTitleDto"
_can_swap_hero=nil
_can_swap_hero_fragment=nil
_can_swap_awake=nil
_can_swap_awake_fragment=nil
_left_country=nil
_right_country=nil
_use_type=nil
_button_type=nil
_list_data=nil
_last_successSwapCountry_timestamp=nil
_swapCountry_cd_time=120
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_SWAP_COUNTRY_GET_NUM end
_B(_M,"_moduleRequestArgs",37,"essentialData",1491)
function parseData(a,b)a._have_swap_times=b end
function clearData(a)
a._can_swap_hero=nil
a._can_swap_hero_fragment=nil
a._can_swap_awake=nil
a._can_swap_awake_fragment=nil
a._left_country=nil
a._right_country=nil
a._use_type=nil
end
function getLeftSwapTimes(a)
local b=tonumber(a:getMaxSwapTimes())or 0
local raw=a._have_swap_times
local c=0
if type(raw)=="number"then c=raw
elseif type(raw)=="string"then c=tonumber(raw)or 0
elseif type(raw)=="table"then c=tonumber(raw.swap_num or raw.num or raw.count or raw[1])or 0
end
return math.max(0,b-c)
end
function getMaxSwapTimes(a)
local b=g.databaseManager.currentConfigReader:getConfig()
local c=b["swap_num_limit"]
return c
end
function clearDataByCountry(a,b)
if a._can_swap_hero and a._can_swap_hero[b]then
a._can_swap_hero[b]=nil
end
if a._can_swap_hero_fragment and a._can_swap_hero_fragment[b]then
a._can_swap_hero_fragment[b]=nil
end
if a._can_swap_awake and a._can_swap_awake[b]then
a._can_swap_awake[b]=nil
end
if a._can_swap_awake_fragment and a._can_swap_awake_fragment[b]then
a._can_swap_awake_fragment[b]=nil
end
end
function setUseType(a,b)a._use_type=b end
function getUseType(a)return a._use_type end
function setButtonType(a,b)a._button_type=type end
function getButtonType(a)return a._button_type end
function checkHeroInFormationByCountry(a,b)
if not b then
return true
end
local c=g.databaseManager.swapCountryReader:getAllCanSwapHeroByCountry(b)
local d=g.mainData.heroFormationData:getAllHeroInfo()or{}
for e,f in pairs(d)do
local h=f["htid"]
if c[h]then
local i=f:getName()
g.alertSuspend:showAlert(string.format(lang("swap_country_hero_in_formation_tip"),i))
return true
end
end
local j=g.mainData.heroFormationData:getAllPartnerHeroInfo()or{}
for k,l in pairs(j)do
local m=l["htid"]
if c[m]then
local n=l:getName()
g.alertSuspend:showAlert(string.format(lang("swap_country_hero_in_partner_tip"),n))
return true
end
end
local o=g.mainData.heroFormationData:getAllBuddyHeroInfo()or{}
for p,q in pairs(o)do
local r=q["htid"]
if c[r]then
local s=q:getName()
g.alertSuspend:showAlert(string.format(lang("translate_1049"),s))
return true
end
end
local t=g.itemConsts.ITEM_TYPE_AWAKE
local u=g.databaseManager.swapCountryReader:getAllCanSwapItemByCountry(b,t)
local v=g.mainData.heroFormationData:getAllAwakes()or{}
for w,x in pairs(v)do
local y=x["templateId"]
if u[y]then
local z=x.dbItem.name
g.alertSuspend:showAlert(string.format(lang("swap_country_awake_in_formation_tip"),z))
return true
end
end
return false
end
function checkHeroIsAwakeByCountry(a,b)
if not b then
return true
end
local c=g.databaseManager.swapCountryReader:getAllCanSwapHeroByCountry(b)
local d=g.mainData.herosData:getHeroInfoListUnPos()
for e,f in pairs(d)do
local h=f["htid"]
local i=g.databaseManager.heroReader:getInfoById(h)
if i["country"]==b and c[h]then
if f:isAwaked()then
local j=f:getName()
g.alertSuspend:showAlert(string.format(lang("translate_967"),j))
return true
end
end
end
return false
end
function checkAwakeHeroCanSwap(a,b,c)
if not b or not c then
return
end
if not a._can_swap_hero or not a._can_swap_hero[b]then
a:initCanSwapDataByCountry(b)
end
if not a._can_swap_hero or not a._can_swap_hero[c]then
a:initCanSwapDataByCountry(c)
end
local function d(a,d,e)
if e then
for f,h in pairs(a)do
if f and h then
local i=g.databaseManager.heroReader:getRowById(f)
local j=i["hero_awake_open"]or 0
if j==1 then
local k=g.databaseManager.swapCountryReader:getSwapDataByID(f,c)
local l=k[b]
d[l]=h
end
end
end
else
for m,n in pairs(a)do
if m and n then
local o=g.databaseManager.heroReader:getRowById(m)
local p=o["hero_awake_open"]or 0
if p==1 then
d[m]=n
end
end
end
end
return d
end
local e={}
local f={}
local h=d(a._can_swap_hero[b],{})
h=d(a._can_swap_hero[c],h,true)
for i,j in pairs(h)do
local k=g.databaseManager.swapCountryReader:getSwapDataByID(i,b)
local l=k[c]
f[i]=true
f[l]=true
e[i]=l
end
local m={}
local n=g.mainData.herosData:getHeroInfoListUnPos()
for o,p in pairs(n)do
local q=p["htid"]
if f[q]then
local r=m[q]
if r then
if not r:isAwaked()then
m[q]=p
end
else
m[q]=p
end
end
end
for s,t in pairs(e)do
local u=false
local v=false
if m[s]then
if m[s]:isAwaked()then
u=true
end
end
if m[t]then
if m[t]:isAwaked()then
v=true
end
end
local w=nil
local x=nil
if u and not v then
w=t
x=m[s]
elseif v and not u then
w=s
x=m[t]
end
if w then
local y=g.databaseManager.heroReader:getRowById(w)
local z=y["hero_awake_open"]or 0
if z~=1 then
local A=x:getName()
g.alertSuspend:showAlert(string.format(lang("translate_967"),A))
return true
end
end
end
return false
end
function checkDarkGoldHeroCanSwap(a,b,c)
if not b or not c then
return
end
local d=g.mainData.herosData:getHeroInfoListUnPos()
for e,f in pairs(d)do
if f:isUpDarkGold()then
if f.record.country==b then
local h=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,b)
local i=h[c]
if i then
local j=g.databaseManager.heroReader:getRowById(i)
local k=j["hero_darkGold_open"]or 0
if k~=1 then
local l=g.databaseManager.heroReader:getRowById(j.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_2320"),l,f:getName()))
return true
end
end
elseif f.record.country==c then
local m=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,c)
local n=m[b]
if n then
local o=g.databaseManager.heroReader:getRowById(n)
local p=o["hero_darkGold_open"]or 0
if p~=1 then
local q=g.databaseManager.heroReader:getRowById(o.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_2320"),q,f:getName()))
return true
end
end
end
end
end
return false
end
function checkPurpleGoldHeroCanSwap(a,b,c)
if not b or not c then
return
end
local d=g.mainData.herosData:getHeroInfoListUnPos()
for e,f in pairs(d)do
if f:isUpPurpleGold()then
if f.record.country==b then
local h=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,b)
local i=h[c]
if i then
local j=g.databaseManager.heroReader:getRowById(i)
local k=j["hero_purpleGold_open"]or 0
if k~=1 then
local l=g.databaseManager.heroReader:getRowById(j.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_2696"),l,f:getName()))
return true
end
end
elseif f.record.country==c then
local m=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,c)
local n=m[b]
if n then
local o=g.databaseManager.heroReader:getRowById(n)
local p=o["hero_purpleGold_open"]or 0
if p~=1 then
local q=g.databaseManager.heroReader:getRowById(o.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_2696"),q,f:getName()))
return true
end
end
end
end
end
return false
end
function checkColorGoldHeroCanSwap(a,b,c)
if not b or not c then
return
end
local d=g.mainData.herosData:getHeroInfoListUnPos()
for e,f in pairs(d)do
if f:isUpColorGold()then
if f.record.country==b then
local h=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,b)
local i=h[c]
if i then
local j=g.databaseManager.heroReader:getRowById(i)
local k=j["hero_colorGold_open"]or 0
if k~=1 or j["hero_colorGold_open2"]==1 then
local l=g.databaseManager.heroReader:getRowById(j.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_3379"),l,f:getName()))
return true
end
end
elseif f.record.country==c then
local m=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,c)
local n=m[b]
if n then
local o=g.databaseManager.heroReader:getRowById(n)
local p=o["hero_colorGold_open"]or 0
if p~=1 or o["hero_colorGold_open2"]==1 then
local q=g.databaseManager.heroReader:getRowById(o.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_3379"),q,f:getName()))
return true
end
end
end
end
end
return false
end
function checkTrayGoldHeroCanSwap(a,b,c)
if not b or not c then
return
end
local d=g.mainData.herosData:getHeroInfoListUnPos()
for e,f in pairs(d)do
if f:isUpTrayGold()then
if f.record.country==b then
local h=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,b)
local i=h[c]
if i then
local j=g.databaseManager.heroReader:getRowById(i)
local k=j["hero_trayGold_open"]or 0
if k~=1 or j["hero_trayGold_open2"]==1 then
local l=g.databaseManager.heroReader:getRowById(j.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_3743"),l,f:getName()))
return true
end
end
elseif f.record.country==c then
local m=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,c)
local n=m[b]
if n then
local o=g.databaseManager.heroReader:getRowById(n)
local p=o["hero_trayGold_open"]or 0
if p~=1 or o["hero_trayGold_open2"]==1 then
local q=g.databaseManager.heroReader:getRowById(o.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_3743"),q,f:getName()))
return true
end
end
end
end
end
return false
end
function checkGildGoldHeroCanSwap(a,b,c)
if not b or not c then
return
end
local d=g.mainData.herosData:getHeroInfoListUnPos()
for e,f in pairs(d)do
if f:isUpGildGold()then
if f.record.country==b then
local h=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,b)
local i=h[c]
if i then
local j=g.databaseManager.heroReader:getRowById(i)
local k=j["hero_gildGold_open"]or 0
if k~=1 or j["hero_gildGold_open2"]==1 then
local l=g.databaseManager.heroReader:getRowById(j.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_4251"),l,f:getName()))
return true
end
end
elseif f.record.country==c then
local m=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,c)
local n=m[b]
if n then
local o=g.databaseManager.heroReader:getRowById(n)
local p=o["hero_gildGold_open"]or 0
if p~=1 or o["hero_gildGold_open2"]==1 then
local q=g.databaseManager.heroReader:getRowById(o.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_4251"),q,f:getName()))
return true
end
end
end
end
end
return false
end
function checkIronGoldHeroCanSwap(a,b,c)
if not b or not c then
return
end
local d=g.mainData.herosData:getHeroInfoListUnPos()
for e,f in pairs(d)do
if f:isUpIronGold()then
if f.record.country==b then
local h=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,b)
local i=h[c]
if i then
local j=g.databaseManager.heroReader:getRowById(i)
local k=j["hero_ironGold_open"]or 0
if k~=1 or j["hero_ironGold_open2"]==1 then
local l=g.databaseManager.heroReader:getRowById(j.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_4668"),l,f:getName()))
return true
end
end
elseif f.record.country==c then
local m=g.databaseManager.swapCountryReader:getSwapDataByID(f.htid,c)
local n=m[b]
if n then
local o=g.databaseManager.heroReader:getRowById(n)
local p=o["hero_ironGold_open"]or 0
if p~=1 or o["hero_ironGold_open2"]==1 then
local q=g.databaseManager.heroReader:getRowById(o.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_4669"),q,f:getName()))
return true
end
end
end
end
end
return false
end
function checkGoldHeroCanSwap(a,b,c)
if not b or not c then
return
end
if not a._can_swap_hero or not a._can_swap_hero[b]then
a:initCanSwapDataByCountry(b)
end
if not a._can_swap_hero or not a._can_swap_hero[c]then
a:initCanSwapDataByCountry(c)
end
local function d(a,d,e)
if e then
for f,h in pairs(a)do
if f and h then
local i=g.databaseManager.heroReader:getRowById(f)
local j=i["hero_gold_open"]or 0
if j==1 then
local k=g.databaseManager.swapCountryReader:getSwapDataByID(f,c)
local l=k[b]
d[l]=h
end
end
end
else
for m,n in pairs(a)do
if m and n then
local o=g.databaseManager.heroReader:getRowById(m)
local p=o["hero_gold_open"]or 0
if p==1 then
d[m]=n
end
end
end
end
return d
end
local e={}
local f={}
local h=d(a._can_swap_hero[b],{})
h=d(a._can_swap_hero[c],h,true)
for i,j in pairs(h)do
local k=g.databaseManager.swapCountryReader:getSwapDataByID(i,b)
local l=k[c]
f[i]=true
f[l]=true
e[i]=l
end
local m={}
local n=g.mainData.herosData:getHeroInfoListUnPos()
for o,p in pairs(n)do
local q=p["htid"]
if f[q]then
local r=m[q]
if r then
if not r:isUpGold()then
m[q]=p
end
else
m[q]=p
end
end
end
for s,t in pairs(e)do
local u=false
local v=false
if m[s]then
if m[s]:isUpGold()then
u=true
end
end
if m[t]then
if m[t]:isUpGold()then
v=true
end
end
local w=nil
local x=nil
if u and not v then
w=t
x=m[s]
elseif v and not u then
w=s
x=m[t]
end
if w then
local y=g.databaseManager.heroReader:getRowById(w)
local z=y["hero_gold_open"]or 0
if z~=1 then
local A=x:getName()
g.alertSuspend:showAlert(string.format(lang("translate_1742"),A))
return true
end
end
end
return false
end
function checkGoldAwakeCanSwap(a,b,c)
if not b or not c then
return
end
if not a._can_swap_awake or not a._can_swap_awake[b]then
a:initCanSwapDataByCountry(b)
end
if not a._can_swap_awake or not a._can_swap_awake[c]then
a:initCanSwapDataByCountry(c)
end
local function d(a,d,e)
if e then
for f,h in pairs(a)do
if f and h then
local i=g.itemFactory:getRecord(f)
local j=i["gold_open"]or 0
if j==1 then
local k=g.databaseManager.swapCountryReader:getSwapDataByID(f,c)
local l=k[b]
d[l]=h
end
end
end
else
for m,n in pairs(a)do
if m and n then
local o=g.itemFactory:getRecord(m)
local p=o["gold_open"]or 0
if p==1 then
d[m]=n
end
end
end
end
return d
end
local e={}
local f={}
local h=d(a._can_swap_awake[b],{})
h=d(a._can_swap_awake[c],h,true)
for i,j in pairs(h)do
local k=g.databaseManager.swapCountryReader:getSwapDataByID(i,b)
local l=k[c]
f[i]=true
f[l]=true
e[i]=l
end
local m={}
local n=g.mainData.bagData:getAwakes()
for o,p in pairs(n)do
local q=p["dbItem"]["id"]
if f[q]then
local r=m[q]
if r then
if not r:isUpGold()then
m[q]=p
end
else
m[q]=p
end
end
end
for s,t in pairs(e)do
local u=false
local v=false
if m[s]then
if m[s]:isUpGold()then
u=true
end
end
if m[t]then
if m[t]:isUpGold()then
v=true
end
end
local w=nil
local x=nil
if u and not v then
w=t
x=m[s]
elseif v and not u then
w=s
x=m[t]
end
if w then
local y=g.itemFactory:getRecord(w)
local z=y["gold_open"]or 0
if z~=1 then
local A=x["dbItem"]["name"]
g.alertSuspend:showAlert(string.format(lang("translate_1742"),A))
return true
end
end
end
return false
end
function checkDarkGoldAwakeCanSwap(a,b,c)
if not b or not c then
return
end
local d=g.mainData.bagData:getAwakes()
for e,f in pairs(d)do
if f:isUpDarkGold()then
if f.dbItem.country==b then
local h=g.databaseManager.swapCountryReader:getSwapDataByID(f.dbItem.id,b)
local i=h[c]
local j=g.itemFactory:getRecord(i)
local k=j["darkGold_open"]or 0
if k~=1 then
local l=g.itemFactory:getRecord(j.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_2320"),l,f.dbItem.name))
return true
end
elseif f.dbItem.country==c then
local m=g.databaseManager.swapCountryReader:getSwapDataByID(f.dbItem.id,c)
local n=m[b]
local o=g.itemFactory:getRecord(n)
local p=o["darkGold_open"]or 0
if p~=1 then
local q=g.itemFactory:getRecord(o.prototype).name
g.alertSuspend:showAlert(string.format(lang("translate_2320"),q,f.dbItem.name))
return true
end
end
end
end
return false
end
function initCanSwapDataByCountry(a,b)
if not b then
return
end
local c=g.databaseManager.swapCountryReader:getAllCanSwapHeroByCountry(b)
local d={}
local e=g.mainData.herosData:getHeroInfoListUnPos()or{}
for f,h in pairs(e)do
local i=h["htid"]
if c[i]then
d[i]=true
end
end
if not a._can_swap_hero then
a._can_swap_hero={}
end
a._can_swap_hero[b]=d
local j=function(a,b)
local c={}
a=a or{}
b=b or{}
for d,e in pairs(a)do
local f=e["templateId"]
if b[f]then
c[f]=true
end
end
return c
end
local k=g.itemConsts.ITEM_TYPE_HEROFRAGMENT
local l=g.databaseManager.swapCountryReader:getAllCanSwapItemByCountry(b,k)
local m=g.mainData.bagData:getBagByItemType(k)
if not a._can_swap_hero_fragment then
a._can_swap_hero_fragment={}
end
a._can_swap_hero_fragment[b]=j(m,l)
k=g.itemConsts.ITEM_TYPE_AWAKE
local n=g.databaseManager.swapCountryReader:getAllCanSwapItemByCountry(b,k)
local o=g.mainData.bagData:getBagByItemType(k)
if not a._can_swap_awake then
a._can_swap_awake={}
end
a._can_swap_awake[b]=j(o,n)
k=g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT
local p=g.databaseManager.swapCountryReader:getAllCanSwapItemByCountry(b,k)
local q=g.mainData.bagData:getBagByItemType(k)
if not a._can_swap_awake_fragment then
a._can_swap_awake_fragment={}
end
a._can_swap_awake_fragment[b]=j(q,p)
end
function checkHaveSwapDataByCountry(a,b,c)
if not b then
return
end
if not a._can_swap_hero or not a._can_swap_hero[b]then
a:initCanSwapDataByCountry(b)
end
local d=a._can_swap_hero[b]or{}
for e,f in pairs(d)do
if e and f then
return true
end
end
local h=a._can_swap_awake[b]or{}
for i,j in pairs(h)do
if i and j then
return true
end
end
local k=a._can_swap_hero_fragment[b]or{}
for l,m in pairs(k)do
if l and m then
return true
end
end
local n=a._can_swap_awake_fragment[b]or{}
for o,p in pairs(n)do
if o and p then
return true
end
end
if c then
g.alertSuspend:showAlert(lang("swap_country_no_data_can_swap"))
end
end
function getSwapPreviewDataByCountry(a,b,c)
if not b or not c then
return
end
if not a._can_swap_hero or not a._can_swap_hero[b]then
a:initCanSwapDataByCountry(b)
end
if not a._can_swap_hero or not a._can_swap_hero[c]then
a:initCanSwapDataByCountry(c)
end
local function d(a,d,e)
if e then
for f,h in pairs(a)do
if f and h then
local i=g.databaseManager.swapCountryReader:getSwapDataByID(f,c)
local j=i[b]
if j then
d[j]=h
end
end
end
else
for k,l in pairs(a)do
if k and l then
d[k]=l
end
end
end
return d
end
local function e(a,d,e)
if e then
for f,h in pairs(a)do
if f and h then
local i=g.databaseManager.swapCountryReader:getSwapDataByID(f,c)
local j=i[b]
if j then
local k=g.itemFactory:getRecord(j)
local l=k["composit_hero_id"]
d[l]=h
end
end
end
else
for m,n in pairs(a)do
if m and n then
local o=g.itemFactory:getRecord(m)
local p=o["composit_hero_id"]
d[p]=n
end
end
end
return d
end
local function f(a,d,e)
if e then
for f,h in pairs(a)do
if f and h then
local i=g.databaseManager.swapCountryReader:getSwapDataByID(f,c)
local j=i[b]
if j then
d[j]=h
end
end
end
else
for k,l in pairs(a)do
if k and l then
d[k]=l
end
end
end
return d
end
local function h(a,d,e)
if e then
for f,h in pairs(a)do
if f and h then
local i=g.databaseManager.swapCountryReader:getSwapDataByID(f,c)
local j=i[b]
if j then
local k=g.itemFactory:getRecord(j)
local l=k["composit_id"]
d[l]=h
end
end
end
else
for m,n in pairs(a)do
if m and n then
local o=g.itemFactory:getRecord(m)
local p=o["composit_id"]
d[p]=n
end
end
end
return d
end
local i={}
local j=a._can_swap_hero[b]or{}
i=d(j,i)
local k=a._can_swap_hero[c]or{}
i=d(k,i,true)
local l=a._can_swap_hero_fragment[b]or{}
i=e(l,i)
local m=a._can_swap_hero_fragment[c]or{}
i=e(m,i,true)
local n=function(a,b)
local c=a["id"]
local d=b["id"]
return c>d
end
local o={}
for p,q in pairs(i)do
local r={}
r["icon_type"]=g.priceTypeConst.HERO
r["id"]=p
local s=g.databaseManager.swapCountryReader:getSwapDataByID(p,b)
r["right_id"]=s[c]
table.insert(o,r)
end
table.sort(o,n)
local t={}
local u=a._can_swap_awake[b]or{}
t=f(u,t)
local v=a._can_swap_awake[c]or{}
t=f(v,t,true)
local w=a._can_swap_awake_fragment[b]or{}
t=h(w,t)
local x=a._can_swap_awake_fragment[c]or{}
t=h(x,t,true)
local y={}
for z,A in pairs(t)do
local B={}
B["icon_type"]=g.priceTypeConst.ITEM
B["id"]=z
local C=g.databaseManager.swapCountryReader:getSwapDataByID(z,b)
B["right_id"]=C[c]
table.insert(y,B)
end
table.sort(y,n)
return o,y
end
function setLeftCountry(a,b)a._left_country=b end
function getLeftCountry(a)return a._left_country end
function setRightCountry(a,b)a._right_country=b end
function getRightCountry(a)return a._right_country end
function setListData(a,b)a._list_data=b end
function getListData(a)return a._list_data end
function getListShowDataByCountry(a,b,c)
if not b or not c then
return
end
local d,e=a:getSwapPreviewDataByCountry(b,c)
local f={}
local g=ListViewTitleDto:new()
local h=lang("swap_country_hero_scan")
g:setData(h)
table.insert(f,g)
for i,j in pairs(d)do
table.insert(f,j)
end
local k=ListViewTitleDto:new()
local l=lang("swap_country_awake_scan")
k:setData(l)
table.insert(f,k)
for m,n in pairs(e)do
table.insert(f,n)
end
return f
end
function getCountryData(a)
local b={}
b[1]=HeroConst.country_wei
b[2]=HeroConst.country_shu
b[3]=HeroConst.country_wu
b[4]=HeroConst.country_qun
return b
end
_B(_M,"getBgNameByCountry",5714)
function getPicNameByCountry(a,b)
local c={}
c[HeroConst.country_wei]="public_bg_wei.png"
c[HeroConst.country_shu]="public_bg_shu.png"
c[HeroConst.country_wu]="public_bg_wu.png"
c[HeroConst.country_qun]="public_bg_qun.png"
return string.format("%s%s%s",g.resPathConst.PublicSource,"bg/",c[b])
end
_B(_M,"getEffectNameByCountry",4953,"getGuangNameByCountry",4954)
function getSwapCountryCost(a,b)
local c=g.databaseManager.currentConfigReader:getConfig()
local d=c["swap_country_item"]
local e=false
for f,h in pairs(d)do
local i=h[2]
local j=h[3]
local k=g.mainData.bagData:getNumByTempId(i)
if j>k then
e=true
break
end
end
if e then
local l=c["swap_country"]
return l
else
return d
end
end
function checkCanSendSwapCountry(a,b,c)
if not b or not c then
return
end
local d=a:checkHaveSwapDataByCountry(b)or a:checkHaveSwapDataByCountry(c)
if not d then
g.alertSuspend:showAlert(lang("swap_country_none_tip"))
return
end
local e=a:getSwapCountryCost()
for f,h in pairs(e)do
local i=h[1]
local j=h[3]
if i==g.priceTypeConst.ITEM then
return true
else
local k=a:getLeftSwapTimes()
if k<=0 then
g.alertSuspend:showAlert(lang("swap_country_none_times_tip"))
return
end
local l=g.spendManager:checkIsEnoughByFixSingleData({i,j},true)
if not l then
return
end
end
end
return true
end
function sendSwapCountry(a,b,c)
if not b or not c then
return
end
if not a:checkCanSendSwapCountry(b,c)then
return
end
if(a._last_successSwapCountry_timestamp)then
local d=os.time()-a._last_successSwapCountry_timestamp
if(d<a._swapCountry_cd_time)then
g.alertSuspend:showAlert(string.format(lang("translate_2185"),a._swapCountry_cd_time-d))
return
end
end
g.network:sendMsg(g.netConst.CS_SWAP_COUNTRY,
function(d,e)
a:onSuccessSwapCountry(d,b,c)
end,
{b,c})
return true
end
function onSuccessSwapCountry(a,b,c,d)
if"ok"==b then
local e=a:getSwapCountryCost()
for f,h in pairs(e)do
local i=h[1]
if i~=g.priceTypeConst.ITEM then
local j=h[3]
g.spendManager:spendByFixSingleData({i,j})
a._have_swap_times=(a._have_swap_times or 0)+1
end
end
local k,l=a:getSwapPreviewDataByCountry(c,d)
local m={}
for n,o in pairs(k)do
local p=o["id"]
local q=o["right_id"]
g.mainData.herosData:swapCountryModifyHeroInfo(p,q)
local r=g.databaseManager.heroReader:getInfoById(p)
local s=r["hero_fragment"]
if not m[s]then
r=g.databaseManager.heroReader:getInfoById(q)
local t=r["hero_fragment"]
g.mainData.bagData:changeFragmentByTid(s,t)
m[s]=true
end
end
local u={}
for v,w in pairs(l)do
local x=w["id"]
local y=w["right_id"]
g.mainData.bagData:changeAwakeByTid(x,y)
local z=g.itemFactory:getRecord(x)
local A=z["jewel_fragment"]
if not u[A]then
z=g.itemFactory:getRecord(y)
local B=z["jewel_fragment"]
g.mainData.bagData:changeFragmentByTid(A,B)
u[A]=true
end
end
sendNotification(g.noteConst.NOTE_SWAP_SUCCESS)
a._last_successSwapCountry_timestamp=os.time()
elseif"in_cd"==b then
g.alertSuspend:showAlert(lang("swap_country_send_too_fast"))
end
end end)
_R("game/modules/swapCountry/component/SwapCountryOkPanel",function(...) module(...,_SU"BasePanel",_PS)SwapCountryProxy=_RM"swapCountry.SwapCountryProxy"SwapConst=_RC"SwapConst"ListViewWithTitleLineAdapter=require"ui.listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"SwapCountryPreviewCell=_RM"swapCountry.component.SwapCountryPreviewCell"SwapCountryReviewTitleCell=_RM"swapCountry.component.SwapCountryReviewTitleCell"ListViewTitleDto=_RS"ListViewTitleDto"UIEffectUtil=require"ui.UIEffectUtil"_proxy=nil
function dispose(a)a._left_country=nil a._right_country=nil a._proxy=nil if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a:removeRes()super.dispose(a)end
function loadRes(a)g.assetManager:loadRes"heroProgress/jinjiechenggong_xuanwoTX_2"g.assetManager:loadRes"common/chongwushengxingTX_juanzhou"g.assetManager:loadRes"heroProgress/baowuhuodeTX_up"g.assetManager:loadRes"heroProgress/jinjiechenggong_guangTX"g.assetManager:loadRes"heroProgress/jinjiechenggong_hengfuguangTX_1"g.assetManager:loadRes"heroProgress/jinjiechenggong_hengfuguangTX_2"end
function removeRes(a)g.assetManager:removeRes"heroProgress/jinjiechenggong_xuanwoTX_2"g.assetManager:removeRes"common/chongwushengxingTX_juanzhou"g.assetManager:removeRes"heroProgress/baowuhuodeTX_up"g.assetManager:removeRes"heroProgress/jinjiechenggong_guangTX"g.assetManager:removeRes"heroProgress/jinjiechenggong_hengfuguangTX_1"g.assetManager:removeRes"heroProgress/jinjiechenggong_hengfuguangTX_2"end
function ctor(a,b,c)super.ctor(a)c=c or{}a._left_country=c.left_country a._right_country=c.right_country a._call_back=c.call_back a._proxy=SwapCountryProxy:ins()a:loadRes()a:dataReady()end
function dataReady(a)a:setBlackBg()a:initLayout()a:initListView()a:initCountryIcon()a:playStartEffect()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_replaceCountry_success"a:addWidget(a._panel)local b=a._panel:getUIByName"ListView_show"a._list_adapter=ListViewWithTitleLineAdapter:new()a._list_adapter:regUI(b,SwapCountryPreviewCell,80,SwapCountryReviewTitleCell,30,15)a._img_title=a._panel:getUIByName"Image_title"a._img_bg=a._panel:getUIByName"Image_bg"a._panel_icon=a._panel:getUIByName"Panel_icon"a._panel_bg=a._panel:getUIByName"Panel_bg"a._panel_bg:setVisible(false)end
function initListView(a)local b=a._proxy:getListData()if b then a._list_adapter:resetData(b)else a._list_adapter:resetData{}end a._list_data=b or{}end
function initCountryIcon(a)local b=1 local c=g.config.fixSize local d=a._proxy:getEffectNameByCountry(a._left_country)a._mid_armature=UIEffectUtil:playArmature(d,nil,ccp(c.width*.5,c.height*.5),0,a._panel,1)a._mid_armature:setScale(b)local e=a._proxy:getEffectNameByCountry(a._right_country)a._up_armature=UIEffectUtil:playArmature(e,nil,ccp(0,-200),0,a._panel_icon,1)a._up_armature:setScale(b)end
function playStartEffect(a)if a._mid_armature then a._mid_armature:setVisible(false)end if a._panel_icon then a._panel_icon:setVisible(true)end if a._up_armature then a._up_armature:setVisible(true)a._up_armature:setPositionY(0)end if a._panel_bg then a._panel_bg:setVisible(true)end if a._img_title then a._img_title:setVisible(true)a._img_title:setScale(1)end if a._img_bg then a._img_bg:setVisible(true)a._img_bg:setOpacity(255)end a:setOutSideClose(true,true)if true then return end end
_B(_M,"removeCountryEffect",2991,"clickOutSideHandler",144)
function closeHandler(a)local b=a._call_back a:close()if b then b()end end
function getName(a)return g.panelNameConst.swapCountryOkPanel end end)
_R("game/modules/swapCountry/component/SwapCountryPreviewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SwapCountryProxy=_RM"swapCountry.SwapCountryProxy"
SwapConst=_RC"SwapConst"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_proxy=nil
function dispose(a)
a._callback=nil
a._proxy=nil
a:clearData()
super.dispose(a)
end
function clearData(a)
a._data=nil
if a._left_icon and not tolua.isnull(a._left_icon)then
a._left_icon:removeFromParentAndCleanup(true)
end
a._left_icon=nil
if a._right_icon and not tolua.isnull(a._right_icon)then
a._right_icon:removeFromParentAndCleanup(true)
end
a._right_icon=nil
end
_B(_M,"ctor",2986,"regCallback",550)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replaceCountry_details_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_left_icon=a._panel:getUIByName("Image_before_icon")
a._img_right_icon=a._panel:getUIByName("Image_after_icon")
a._lb_left_name=a._panel:getUIByName("Label_before_name")
a._lb_right_name=a._panel:getUIByName("Label_after_name")
a._lb_left_num=a._panel:getUIByName("Label_before_num")
a._lb_right_num=a._panel:getUIByName("Label_after_num")
a._lb_left_frag_name=a._panel:getUIByName("Label_before_fragment")
a._lb_right_frag_name=a._panel:getUIByName("Label_after_fragment")
a._lb_left_frag_num=a._panel:getUIByName("Label_before_fragmentNum")
a._lb_right_frag_num=a._panel:getUIByName("Label_after_fragmentNum")
a._lb_before_tips=a._panel:getUIByName("Label_before_tips")
a._panel_left=a._panel:getUIByName("Panel_1")
a._panel_right=a._panel:getUIByName("Panel_2")
a._img_arrow=a._panel:getUIByName("Image_arrows")
end
function setData(a,b,c)
super.setData(a,b,c)
a:clearData()
a._lb_before_tips:setVisible(false)
a._data=b
a._index=c
a._icon_type=nil
a:updateCell()
end
function updateCell(a)
a:udpateIcon()
local b=a._data["id"]
local c=a._data["icon_type"]
a._icon_type=c
local d=a._data["right_id"]
local e=""
local f=""
local h=0
local i=0
local j=nil
local k=""
local l=""
local m=0
local n=0
local o=nil
local p=function(a)
if a then
local b=g.databaseManager.heroReader:getInfoById(a)
local c=b["name"]
local d=ccc3(g.qualityColourConst.getColourByQualityId(b.init_quality))
local e=g.mainData.herosData:getHtidNum(a)
local f=b["hero_fragment"]
local h=g.itemFactory:getRecord(f)
local i=h["name"]
local j=g.mainData.bagData:getNumByTempId(f)
if b["unupgrade_hero_id"]then
j=0
end
return c,d,e,i,j
end
end
local q=function(a)
if a then
local b=g.itemFactory:getRecord(a)
local c=b["name"]
local d=ccc3(g.qualityColourConst.getColourByQualityId(b.quality))
local e=g.mainData.bagData:getNumByTempId(a)
local f=b["jewel_fragment"]
local h=g.itemFactory:getRecord(f)
local i=h["name"]
local j=g.mainData.bagData:getNumByTempId(f)
if b["orange_arm_id"]then
j=0
end
return c,d,e,i,j
end
end
local r=nil
if g.priceTypeConst.HERO==c then
r=p
local s=g.mainData.jointSkillData:getJointSkillItem2(b)
if s then
a._lb_before_tips:setVisible(s.reinforce_exp>0)
end
elseif g.priceTypeConst.ITEM==c then
r=q
end
if r and b then
e,j,h,f,i=r(b)
end
if r and d then
k,o,m,l,n=r(d)
end
local t=function(a,b)
local c=ccp(a:getPosition())
local d=a:getSize()
c.x=c.x+d.width+b
return c
end
local u=10
a._lb_left_name:setText(e)
a._lb_left_name:setColor(j)
a._lb_left_num:setText(string.format("x%d",h))
a._lb_left_frag_name:setText(f)
a._lb_left_frag_name:setColor(j)
a._lb_left_frag_num:setText(string.format("x%d",i))
a._lb_left_num:setPosition(t(a._lb_left_name,u))
a._lb_left_frag_num:setPosition(t(a._lb_left_frag_name,u))
a._lb_right_name:setText(k)
a._lb_right_name:setColor(o)
a._lb_right_num:setText(string.format("x%d",m))
a._lb_right_frag_name:setText(l)
a._lb_right_frag_name:setColor(o)
a._lb_right_frag_num:setText(string.format("x%d",n))
a._lb_right_num:setPosition(t(a._lb_right_name,u))
a._lb_right_frag_num:setPosition(t(a._lb_right_frag_name,u))
end
function udpateIcon(a)
local b=a._data["icon_type"]
if g.priceTypeConst.HERO==b then
a:addHeroIcon()
elseif g.priceTypeConst.ITEM==b then
a:addItemIcon()
end
end
function addItemIcon(a)
if not a._data or not a._data["id"]then
return
end
local b=a._data["id"]
local c=a._img_left_icon:getSize()
local d=ccp(-c.width*0.5,-c.height*0.5)
if b then
a._left_icon=BaseItemIcon:new()
a._left_icon:setTemplateId(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_70)
a._left_icon:setPosition(d)
a._img_left_icon:addChild(a._left_icon)
end
local e=a._data["right_id"]
if e then
a._right_icon=BaseItemIcon:new()
a._right_icon:setTemplateId(e,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_70)
a._right_icon:setPosition(d)
a._img_right_icon:addChild(a._right_icon)
end
end
function addHeroIcon(a,b)
if not a._data or not a._data["id"]then
return
end
local c=a._data["id"]
local d=a._img_left_icon:getSize()
local e=ccp(-d.width*0.5,-d.height*0.5)
if c then
a._left_icon=BaseHeroIcon:new()
a._left_icon:setHtid(c)
a._left_icon:setScale(0.7)
a._left_icon:setPosition(e)
a._img_left_icon:addChild(a._left_icon)
end
local f=a._data["right_id"]
if f then
a._right_icon=BaseHeroIcon:new()
a._right_icon:setHtid(f)
a._right_icon:setPosition(e)
a._right_icon:setScale(0.7)
a._img_right_icon:addChild(a._right_icon)
end
end
function getLeftPanel(a)
if a._panel_left and not tolua.isnull(a._panel_left)then
return a._panel_left
end
end
function getRightPanel(a)
if a._panel_right and not tolua.isnull(a._panel_right)then
return a._panel_right
end
end
function getImageArrow(a)
if a._img_arrow and not tolua.isnull(a._img_arrow)then
return a._img_arrow
end
end
_B(_M,"getTitle",2) end)
_R("game/modules/swapCountry/component/SwapCountryPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
SwapConst=_RC"SwapConst"
SwapCountryProxy=_RM"swapCountry.SwapCountryProxy"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
SwapCountryPreviewCell=_RM"swapCountry.component.SwapCountryPreviewCell"
SwapCountryReviewTitleCell=_RM"swapCountry.component.SwapCountryReviewTitleCell"
ListViewTitleDto=_RS"ListViewTitleDto"
UIEffectUtil=_RU"UIEffectUtil"
TemplateItem=_RS"item.TemplateItem"
HeroConst=_RC"HeroConst"
_proxy=nil
_is_send=nil
function dispose(a)
a._left_country=nil
a._right_country=nil
a._button_type=nil
a._is_send=nil
a._proxy=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._left_country=c["left_country"]
a._right_country=c["right_country"]
a._button_type=c["button_type"]
a._proxy=SwapCountryProxy:ins()
a:dataReady()
end
function dataReady(a)
a:initLayout()
a:setBlackBg()
a:initListView()
a:initCountryIcon()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replaceCountry_scan")
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createEventTable())
a._panel_left=a._panel:getUIByName("Panel_before")
a._panel_right=a._panel:getUIByName("Panel_after")
local b=a._panel:getUIByName("Button_confirm")
local c=nil
local d=nil
local e=false
if a._button_type==SwapConst.BUTTON_SCAN then
c=a._panel:getUIByName("ListView_show1")
d=a._panel:getUIByName("ListView_show")
elseif a._button_type==SwapConst.BUTTON_SWAP then
c=a._panel:getUIByName("ListView_show")
d=a._panel:getUIByName("ListView_show1")
e=true
end
d:setVisible(false)
b:setVisible(e)
if e then
local f=a._panel:getUIByName("Label_des")
f:setText(lang("ok"))
a._img_cost=a._panel:getUIByName("Image_gold")
a._lb_cost=a._panel:getUIByName("Label_goldNum")
g.util.addLabelStroke(f)
g.util.addLabelStroke(a._lb_cost)
a:updateCostLayer()
end
a._list_adapter=ListViewWithTitleLineAdapter:new()
a._list_adapter:regUI(c,SwapCountryPreviewCell,80,SwapCountryReviewTitleCell,30,15)
end
function initListView(a)
local b=a._proxy:getListShowDataByCountry(a._left_country,a._right_country)
if b then
a._list_adapter:resetData(b)
a._proxy:setListData(b)
else
a._list_adapter:resetData({})
end
end
function initCountryIcon(a)
local b=function(a)
local b=0
if a==HeroConst.country_wei then
b=40
elseif a==HeroConst.country_shu then
b=50
elseif a==HeroConst.country_wu then
b=40
elseif a==HeroConst.country_qun then
b=45
end
return b
end
local c=a._proxy:getPicNameByCountry(a._left_country)
a._left_country_icon=ImageView:create()
a._left_country_icon:loadTexture(c)
a._left_country_icon:setPositionY(b(a._left_country))
a._panel_left:addChild(a._left_country_icon)
local d=a._proxy:getPicNameByCountry(a._right_country)
a._right_country_icon=ImageView:create()
a._right_country_icon:loadTexture(d)
a._right_country_icon:setPositionY(b(a._right_country))
a._panel_right:addChild(a._right_country_icon)
end
function updateCostLayer(a)
local b=a._proxy:getSwapCountryCost()
local c=0
local d=nil
local e=1
for f,h in pairs(b)do
local i=h[1]
local j=h[2]
c=h[3]
if g.priceTypeConst.ITEM==i then
local k=TemplateItem:new(j)
d=k.small_pic
e=0.4
else
d=g.priceIconFactory:getPriceIconPath(i)
end
end
if d then
a._img_cost:loadTexture(d)
a._img_cost:setScale(e)
end
a._img_cost:setScale(e)
a._lb_cost:setText(tostring(c))
end
_B(_M,"closeHandler",143)
function swapHandler(a)
if a._left_country and a._right_country then
if not a._is_send then
a._is_send=a._proxy:sendSwapCountry(a._left_country,a._right_country)
if a._is_send then
a:closeHandler()
end
end
end
end
function createEventTable(a)
local b={}
b["Button_exit"]=function()a:closeHandler()end
b["Button_confirm"]=function()a:swapHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.swapCountryPreviewPanel end end)
_R("game/modules/swapCountry/component/SwapCountryReviewTitleCell",function(...) module(...,_SU"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)
_data=nil
_label=nil
_B(_M,"dispose",1633)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_replaceCountry_title_cell")
a:addChild(a._panel)
a._label=a._panel:getUIByName("Label_herodes")
end
_B(_M,"setData",1849)
function updateCell(a)
if a._data then
local b=a._data:getData()
a._label:setText(b)
end
end
function getTitle(a)
if a._label and not tolua.isnull(a._label)then
return a._label
end
end
_B(_M,"getLeftPanel",2,"getRightPanel",2,"getImageArrow",2) end)
_R("game/modules/swapCountry/component/SwapCountrySelectCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SwapCountryProxy=_RM"swapCountry.SwapCountryProxy"
SwapConst=_RC"SwapConst"
UIEffectUtil=_RU"UIEffectUtil"
HeroConst=_RC"HeroConst"
_proxy=nil
_country_armature=nil
function dispose(a)
a._callback=nil
a._proxy=nil
super.dispose(a)
end
_B(_M,"ctor",2986,"regCallback",550)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replaceCountry_selectCountry_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_country=a._panel:getUIByName("Image_country")
a._img_bottom=a._panel:getUIByName("Image_di")
local b=a._panel:getSize()
local c=ccp(b.width*0.5,b.height*0.5)
a._select_armature=UIEffectUtil:playArmature("zhenyingzhuanhuanTX_xuanzhong",nil,c,0,a._panel,2)
a._panel:addTouchEventListener(function(b,c)a:selected(b,c)end)
end
function selected(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
local d=a._proxy:checkHeroInFormationByCountry(a._data)
if d then
return
end
local e=nil
local f=a._proxy:getUseType()
if f==SwapConst.USE_SELECT then
e=a._proxy:getLeftCountry()
elseif f==SwapConst.USE_ADD then
e=a._proxy:getRightCountry()
end
if e and e==a._data then
g.alertSuspend:showAlert(string.format(lang("swap_country_the_same_tip")))
return
end
if e then
local h=nil
h=a._proxy:checkHaveSwapDataByCountry(e)
if not h then
h=a._proxy:checkHaveSwapDataByCountry(a._data)
end
if not h then
g.alertSuspend:showAlert(string.format(lang("swap_country_none_tip")))
return
end
if a._proxy:checkAwakeHeroCanSwap(a._data,e)then
return
end
if a._proxy:checkGoldHeroCanSwap(a._data,e)then
return
end
if a._proxy:checkDarkGoldHeroCanSwap(a._data,e)then
return
end
if a._proxy:checkPurpleGoldHeroCanSwap(a._data,e)then
return
end
if a._proxy:checkColorGoldHeroCanSwap(a._data,e)then
return
end
if a._proxy:checkTrayGoldHeroCanSwap(a._data,e)then
return
end
if a._proxy:checkGildGoldHeroCanSwap(a._data,e)then
return
end
if a._proxy:checkIronGoldHeroCanSwap(a._data,e)then
return
end
if a._proxy:checkGoldAwakeCanSwap(a._data,e)then
return
end
if a._proxy:checkDarkGoldAwakeCanSwap(a._data,e)then
return
end
end
if select_country and select_country==a._data then
a._isSelect=true
end
local i=nil
if not a._isSelect then
i=true
end
a:updateSelect(i)
local j={}
j["select"]=a._isSelect
j["info"]=a._data
j["index"]=a._index
sendNotification(g.noteConst.NOTE_SWAP_SELECT,j)
end
end
_B(_M,"setData",3636)
function updateCell(a)
local b=a._proxy:getUseType()
local c=nil
if b==SwapConst.USE_ADD then
c=a._proxy:getLeftCountry()
elseif b==SwapConst.USE_SELECT then
c=a._proxy:getRightCountry()
end
a._isSelect=false
if c and c==a._data then
a._isSelect=true
end
a._country_armature=a:removeCountryEffect(a._country_armature)
local d=a._proxy:getEffectNameByCountry(a._data)
local e=ccp(a._img_country:getPosition())
local f=ccp(e.x,60)
a._country_armature=UIEffectUtil:playArmature(d,nil,f,1,a._panel,1)
a._country_armature:setScale(0.85)
a._country_armature:setAnchorPoint(CCPoint(0.5,0))
a._country_armature:setPosition(f)
local h=a._panel:getUIByName("Panel_3")
a._guang_armature=a:removeCountryEffect(a._guang_armature)
local i=a._proxy:getGuangNameByCountry(a._data)
local j=ccp(f.x,40)
a._guang_armature=UIEffectUtil:playArmature(i,nil,j,0,h,0)
a._guang_armature:setScale(0.8)
local k=a._proxy:getBgNameByCountry(a._data)
a._img_country:loadTexture(k)
if a._isSelect then
local l={}
l["select"]=a._isSelect
l["info"]=a._data
l["index"]=a._index
sendNotification(g.noteConst.NOTE_SWAP_SELECT,l)
end
a._select_armature:setVisible(a._isSelect)
end
_B(_M,"removeCountryEffect",2991,"updateSelect",2016) end)
_R("game/modules/swapCountry/component/SwapCountrySelectPanel",function(...) module(...,_SU"BasePanel",_PS)
SwapCountryProxy=_RM"swapCountry.SwapCountryProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SwapCountrySelectCell=_RM"swapCountry.component.SwapCountrySelectCell"
SwapConst=_RC"SwapConst"
_proxy=nil
_list_adapter=nil
_use_type=nil
_lst_select_index=nil
_call_back=nil
_cur_select_index=nil
function dispose(a)
a._proxy=nil
a._type=nil
a._use_type=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._lst_select_index=nil
a._cur_select_index=nil
a:removeNoter()
if a._ownSwapRes then
a._ownSwapRes=nil
g.assetManager:removeRes("common/qizhiTX_qun")
g.assetManager:removeRes("common/qizhiTX_wuguo")
g.assetManager:removeRes("common/qizhiTX_shuguo")
g.assetManager:removeRes("common/qizhiTX_weiguo")
g.assetManager:removeRes("common/zhenyingzhuanhuanTX_xuanzhong")
end
super.dispose(a)
end
_B(_M,"removeNoter",864)
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._use_type=c["use"]or SwapConst.USE_ADD
a._call_back=c["call_back"]
a._proxy=SwapCountryProxy:ins()
a._proxy:setUseType(a._use_type)
a:dataReady()
end
_B(_M,"addNoter",1459)
function dataReady(a)
if not(CCArmatureDataManager and CCArmatureDataManager:sharedArmatureDataManager():getAnimationData("qizhiTX_weiguo"))then
a._ownSwapRes=true
g.assetManager:loadRes("common/qizhiTX_qun")
g.assetManager:loadRes("common/qizhiTX_wuguo")
g.assetManager:loadRes("common/qizhiTX_shuguo")
g.assetManager:loadRes("common/qizhiTX_weiguo")
g.assetManager:loadRes("common/zhenyingzhuanhuanTX_xuanzhong")
end
a:initLayout()
a:addNoter()
a:refreshItems()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replaceCountry_selectCountry")
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createEventTable())
local b=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,SwapCountrySelectCell,205,40)
a._list_adapter:setBoundariesGap(0,0,10,0)
local c=a._panel:getUIByName("Label_title")
c:setText(lang("swap_select_country"))
g.util.addLabelStroke(c)
local d=a._panel:getUIByName("Button_confirm")
d:setTitleText(lang("ok"))
d:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
end
function refreshItems(a)local b=a._proxy:getCountryData()a._list_adapter:resetData(b)end
function updateSelect(a,b)
local c=b["data"]
if c then
local d=c["select"]
local e=c["info"]
local f=c["index"]
local g=nil
if d then
g=e
end
if SwapConst.USE_ADD==a._use_type then
a._proxy:setLeftCountry(g)
if not g then
a._cur_select_index=nil
else
a._cur_select_index=f
end
elseif SwapConst.USE_SELECT==a._use_type then
a._proxy:setRightCountry(g)
end
if a._lst_select_index and a._lst_select_index~=f then
local h=a._list_adapter:getCellByIndex(a._lst_select_index)
if h then
h:updateSelect(false)
end
end
a._lst_select_index=f
end
end
_B(_M,"clickOutSideHandler",144)
function closeHandler(a)
if a._call_back then
a._call_back()
end
a:close()
end
_B(_M,"createEventTable",2614,"createTabSound",1933)
function getName(a)return g.panelNameConst.swapCountrySelectPanel end end)
