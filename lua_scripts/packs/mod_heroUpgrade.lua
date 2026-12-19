local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=
_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/heroUpgrade/HeroUpgradeAttrPanel",function(...)module(...,_SU
"BasePanel",_PS)HeroUpgradeAttrItemPinzhi=_RM"heroUpgrade.component.HeroUpgradeAttrItemPinzhi"HeroUpgradeAttrItemAttr=_RM
"heroUpgrade.component.HeroUpgradeAttrItemAttr"HeroUpgradeAttrItemSkill=_RM"heroUpgrade.component.HeroUpgradeAttrItemSkill"
HeroUpgradeAttrItemAwake=_RM"heroUpgrade.component.HeroUpgradeAttrItemAwake"_B(_M,"ctor",3757)function initLayout(a)a.panel=g
.baseJsonUI:new("UI_breach_tupodesc")a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_tupodesc")if(a.args[
"upgrade_new_hero_id"])then local b=HeroUpgradeAttrItemPinzhi:new()b:setData(a.args)a.listView:pushBackCustomItem(b)end local
c=HeroUpgradeAttrItemAttr:new()c:setData(a.args)a.listView:pushBackCustomItem(c)if(a.args["upgrade_new_hero_id"])then local d
=HeroUpgradeAttrItemSkill:new()d:setHtid(a.args["upgrade_new_hero_id"])a.listView:pushBackCustomItem(d)local e=
HeroUpgradeAttrItemAwake:new()e:setHtid(a.args["upgrade_new_hero_id"])a.listView:pushBackCustomItem(e)end end function
getName(a)return g.panelNameConst.heroUpgradeAttrPanel end end)_R("game/modules/heroUpgrade/HeroUpgradeOkPanel",function(...
)module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)_B(_M,"parseArgs",5066,"updateValue",8233,"getName",432)end
)_R("game/modules/heroUpgrade/HeroUpgradePanel",function(...)module(...,_SU"BasePanel",_PS)LihuiSprite=_RU"lihui.LihuiSprite"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"HeroProgressHeroSlot=_RM
"heroFormation.component.HeroProgressHeroSlot"HeroProxy=_RM"hero.HeroProxy"BaseRotateList=_RU"rotateList.BaseRotateList"
HeroUpgradeRotateItem=_RM"heroUpgrade.HeroUpgradeRotateItem"HeroUpgradeUtil=_RM"heroUpgrade.HeroUpgradeUtil"UIEffectUtil=_RU
"UIEffectUtil"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"wujiangshenghongqiuTX="common/wujiangshenghongqiuTX"function
ctor(a,b,c)super.ctor(a,b,c) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=a.HeroProxy:ins()a.heroInfo=c a:initLayout()a:regNote()a:loadRes()end _B(_M,
"showFinished",2552)function addResourceUI(a,b)if(a._resourcesUI==nil)then a._resourcesUI=a.ResourcesUI:new()a:addChild(a.
_resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,10029}})end end
function dispose(a)if(a._resourcesUI)then a._resourcesUI:dispose()a._resourcesUI=nil end a:removeNote()a:removeRes(
)sendNotification(g.noteConst.HERO_UPGRADE_PANEL_CLOSE)super.dispose(a)end function loadRes(a)g.assetManager:loadRes(
wujiangshenghongqiuTX)g.assetManager:loadRes("common/wjlihuisjTX_renwu")end function removeRes(a)g.assetManager:removeRes(
wujiangshenghongqiuTX)g.assetManager:removeRes("common/wjlihuisjTX_renwu")end _B(_M,"regNote",1430,"removeNote",841,
"onBagChange",187)function initLayout(a)a.panel=g.baseJsonUI:new("UI_breach")a:addWidget(a.panel)a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_heroname=a.panel:getUIByName("Label_heroname")a.
panel_wujianglihui=a.panel:getUIByName("Panel_wujianglihui")a.panel_attr_after=a.panel:getUIByName("Panel_attr_after")a.
button_breach=a.panel:getUIByName("Button_breach")a.button_breach:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)if a.button_breach and a.button_breach.clone then local qb=a.button_breach:clone()local px,py=a.button_breach:getPosition()a.button_breach:setPosition(ccp(px-95,py))qb:setName("Button_quickBreach")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickBreach()end end)a.button_breach:getParent():addChild(qb,10)a.btn_quickBreach=qb end a.
button_yulan=a.panel:getUIByName("Button_yulan")a.panel_cover=a.panel:getUIByName("Panel_cover")a.panel_des=a.panel:
getUIByName("Panel_des")a.label_tupojiedian=a.panel:getUIByName("Label_tupojiedian")a.label_jiediandesc=a.panel:getUIByName(
"Label_jiediandesc")g.util.addLabelStrokeHex(a.label_tupojiedian,"000000")g.util.addLabelStrokeHex(a.label_jiediandesc,
"000000")a.label_num1=a.panel:getUIByName("Label_num1")a.label_num2=a.panel:getUIByName("Label_num2")a.panel_item1=a.panel:
getUIByName("Panel_item1")a.panel_item2=a.panel:getUIByName("Panel_item2")a.label_level_before=a.panel:getUIByName(
"Label_level_before")a.label_level_after=a.panel:getUIByName("Label_level_after")a.label_upgrade_condition=a.panel:
getUIByName("Label_upgrade_condition")for b=1,4 do a["label_attr_name"..b]=a.panel:getUIByName("Label_attr_name"..b)a[
"label_attr_before"..b]=a.panel:getUIByName("Label_attr_before"..b)a["label_attr_after"..b]=a.panel:getUIByName(
"Label_attr_after"..b)end a.panel_breach_gift=a.panel:getUIByName("Panel_breach_gift")a.label_gift_name=a.panel:getUIByName(
"Label_gift_name")a.label_gift_des=a.panel:getUIByName("Label_gift_des")a:initSlot()a:updateValue()a:updateMaterials()end
function initSlot(a)local b=a.HeroProgressItemSlot:new()b:regUi(a.panel_item1)a["slot_item"]=b local c=a.HeroProgressHeroSlot
:new()c:regUi(a.panel_item2)a["slot_hero"]=c local d=a.HeroProgressItemSlot:new()d:regUi(a.panel_item2)a["slot_item2"]=d end
function initRotateList(a)local b=#a.heroInfo["record"]["hero_upgrade_ids"]a._astrolabeListItemAdapter=BaseRotateList:new(a:
getTouchPriority()-1,{240,125,350,350})a.panel_wujianglihui:addChild(a._astrolabeListItemAdapter)a._astrolabeListItemAdapter:
setScrollingScale(0.6,1)a._astrolabeListItemAdapter:setScrollingReSpeed(10)a._astrolabeListItemAdapter:
setScrollingMoveMultipleAngle(true)a._astrolabeListItemAdapter:setIsCirculation(true)a._astrolabeListItemAdapter:regCb(a.
_moveCb,a,a._moveEndCb,a)a._astrolabeListItemAdapter:regUI(a.HeroUpgradeRotateItem,360/b,220,80)local c={}for d=1,b do table.
insert(c,{level=d,heroInfo=a.heroInfo})end a._astrolabeListItemAdapter:resetData(c)local e=#a.heroInfo["record"][
"hero_upgrade_ids"]local f=a.heroInfo["upgrade_level"]local g=math.min(a.heroInfo["upgrade_level"]+1,e)a.
_astrolabeListItemAdapter:jumpToIndex(g)end function updateMaterials(a)local b=#a.heroInfo["record"]["hero_upgrade_ids"]local
c=a.heroInfo["upgrade_level"]local d=c+1 local e=a.heroInfo["record"]["hero_upgrade_ids"][d]if(e)then local f=g.
databaseManager.heroUpgradeReader:getRowById(e)a.record=f local h,i=f["upgrade_item_cost"][1][1],f["upgrade_item_cost"][1][2]
a["slot_item"]:addContent(h)a.label_num1:setText(string.format("%s/%s",g.mainData.bagData:getNumByTempId(h),i))if(g.mainData.
bagData:getNumByTempId(h)<i)then a.label_num1:setColor(ccc3(0xdc,0x37,0x37))else a.label_num1:setColor(ccc3(0xce,0xba,0xad))
end if(#f["upgrade_hero_cost"]>0)then local j,k=f["upgrade_hero_cost"][1][1],f["upgrade_hero_cost"][1][2]a["slot_hero"]:
addContent(j)a.label_num2:setText(string.format("%s/%s",g.mainData.herosData:getProgressHeroNum(j),k))if(g.mainData.herosData
:getProgressHeroNum(j)<k)then a.label_num2:setColor(ccc3(0xdc,0x37,0x37))else a.label_num2:setColor(ccc3(0xce,0xba,0xad))end
a["slot_item2"]:removeContent()elseif(f["upgrade_item_cost"][2])then local l,m=f["upgrade_item_cost"][2][1],f[
"upgrade_item_cost"][2][2]a["slot_item2"]:addContent(l)a.label_num2:setText(string.format("%s/%s",g.mainData.bagData:
getNumByTempId(l),m))if(g.mainData.bagData:getNumByTempId(l)<m)then a.label_num2:setColor(ccc3(0xdc,0x37,0x37))else a.
label_num2:setColor(ccc3(0xce,0xba,0xad))end a["slot_hero"]:removeContent()elseif(f["upgrade_new_item_id"]and#f[
"upgrade_new_item_id"]>0)then local n,o=f["upgrade_new_item_id"][1][1],f["upgrade_new_item_id"][1][2]a["slot_item2"]:
addContent(n)a.label_num2:setText(string.format("%s/%s",g.mainData.bagData:getNumByTempId(n),o))if(g.mainData.bagData:
getNumByTempId(n)<o)then a.label_num2:setColor(ccc3(0xdc,0x37,0x37))else a.label_num2:setColor(ccc3(0xce,0xba,0xad))end a[
"slot_hero"]:removeContent()end else a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a.record=nil end end
function updateGift(a)if(a.heroInfo:isUpgradeMax())then a.panel_breach_gift:setVisible(false)return end local b,c=a.heroInfo:
getNextUpgradeGift()if(b)then local d=g.databaseManager.herogiftReader:getRowById(b)a.panel_breach_gift:setVisible(true)local
e=nil if(a.heroInfo["quality"]==5)then e=lang("translate_1783")elseif(a.heroInfo["quality"]>=6)then e=lang("translate_1784")
end a.label_gift_name:setText(string.format(e,d["name"],c))a.label_gift_des:setText(d["des"])else a.panel_breach_gift:
setVisible(false)end end function updateValue(a)a.label_heroname:setText(a.heroInfo:getName())local b=ccc3(g.
qualityColourConst.getColourByQualityId(a.heroInfo.record["init_quality"]))a.label_heroname:setColor(b)local c=#a.heroInfo[
"record"]["hero_upgrade_ids"]local d=a.heroInfo["upgrade_level"]local e=d+1 local f=a.heroInfo["record"]["hero_upgrade_ids"][
e]local h=a.heroInfo:getShowBaseAttr()local i=a.HeroUpgradeUtil:getAttr(a.heroInfo["record"],a.heroInfo,d)a.attrMap_before=i
for j=1,4 do local k=h[j]local l=g.databaseManager.affixReader:getName(k)a["label_attr_name"..j]:setText(l)a[
"label_attr_before"..j]:setText(i[k])end local m=nil if(d+1>=c)then m=a.heroInfo["record"]["upgrade_new_hero_id"]end if(f)
then local n=g.databaseManager.heroUpgradeReader:getRowById(f)local o=nil if(m)then local p=g.databaseManager.heroReader:
getRowById(m)o=a.HeroUpgradeUtil:getAttr(p,a.heroInfo,0)else o=a.HeroUpgradeUtil:getAttr(a.heroInfo["record"],a.heroInfo,d+1)
end a.attrMap_after=o for q=1,4 do local r=h[q]a["label_attr_after"..q]:setText(o[r])end local s=a.proxy.upgrade_limit[a.
heroInfo.quality][e]if(a.heroInfo["level"]>=s[1]and a.heroInfo["evolve_level"]>=s[2])then a.label_upgrade_condition:setText(
" ")else a.label_upgrade_condition:setText(string.format(lang("translate_868"),s[1],s[2]))end else a.panel_attr_after:
setVisible(false)a.label_upgrade_condition:setText(lang("translate_869"))a.label_upgrade_condition:setColor(ccc3(0xce,0xba,
0xad))end local t=nil if(a.heroInfo["quality"]==5)then t=lang("translate_863")elseif(a.heroInfo["quality"]>=6)then t=lang(
"translate_864")b=ccc3(g.qualityColourConst.getColourByQualityId(6))end a.label_level_before:setColor(b)a.label_level_after:
setColor(b)a.label_level_before:setText(string.format(t,d))a.label_level_after:setText(string.format(t,d+1))a:
updateButtonYulan()a:updateDes()a:updateGift()end function updateButtonYulan(a)if(a.heroInfo["record"]["upgrade_new_hero_id"]
)then a.button_yulan:setVisible(true)else a.button_yulan:setVisible(false)end end function updateDes(a)if(a.heroInfo[
"quality"]==5)then a.label_tupojiedian:setText(lang("translate_870"))a.label_jiediandesc:setText(lang("translate_871"))elseif
(a.heroInfo["quality"]>=6)then if(a.heroInfo["upgrade_level"]<2)then a.label_tupojiedian:setText(lang("translate_1505"))a.
label_jiediandesc:setText(lang("translate_873"))elseif(a.heroInfo["upgrade_level"]<4)then a.label_tupojiedian:setText(lang(
"translate_1506"))a.label_jiediandesc:setText(lang("translate_875"))else a.label_tupojiedian:setText("")a.label_jiediandesc:
setText("")end end end _B(_M,"addLihuiSprite",5923)function createTabSound(a)local b={}b["Button_back"]=g.soundConst.
SOUND_UI_NORMAL_BACK b["Button_breach"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_yulan"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Panel_item1"]=58 b["Panel_item2"]=58 return b end function createEventTable(a)local b={}b[
"Button_back"]=function()a:close()end b["Button_breach"]=function()a:onButtonBreach()end b["Button_yulan"]=function()a:
onButtonYulan()end b["Panel_item1"]=function()a:onPanelItem1()end b["Panel_item2"]=function()a:onPanelItem2()end return b end
function onPanelItem1(a)if(a.record)then local b=a.record local c,d=b["upgrade_item_cost"][1][1],b["upgrade_item_cost"][1][2]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c})end end function onPanelItem2(a)if(a.record)then
local b=a.record if(#b["upgrade_hero_cost"]>0)then local c,d=b["upgrade_hero_cost"][1][1],b["upgrade_hero_cost"][1][2]local e
=0 if(a.heroInfo.record["id"]==c)then e=-1 end g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="hero",data=c,fixNum
=e})elseif(b["upgrade_item_cost"][2])then local f,h=b["upgrade_item_cost"][2][1],b["upgrade_item_cost"][2][2]g.moduleManager.
open(g.panelNameConst.bagGuidePanel,{type="item",data=f})elseif(b["upgrade_new_item_id"]and#b["upgrade_new_item_id"]>0)then
local i,j=b["upgrade_new_item_id"][1][1],b["upgrade_new_item_id"][1][2]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=i})end end end function setCanOperate(a,b)a._astrolabeListItemAdapter:setTouchEnabled(b)a.button_breach:
setTouchEnabled(b)if a.btn_quickBreach then a.btn_quickBreach:setTouchEnabled(b)end end function onQuickBreach(a)if a._quickBreach then return end if not a.heroInfo then return end a._quickBreach=true a._quickBreachSteps=0 local function done()local n=a._quickBreachSteps or 0 a._quickBreach=false if not tolua.isnull(a.panel)then a:updateValue()a:updateMaterials()if a._astrolabeListItemAdapter and not tolua.isnull(a._astrolabeListItemAdapter)then a._astrolabeListItemAdapter:removeFromParentAndCleanup(true)a:initRotateList()end a:addLihuiSprite()a:setCanOperate(true)end if n>0 then g.alertSuspend:showAlert("Đã đột phá nhanh +"..n.." bậc!")end end local function step()if tolua.isnull(a.panel)or not a.heroInfo or a._quickBreachSteps>=30 then done()return end local c=a.heroInfo["upgrade_level"]+1 local d=a.heroInfo["record"]["hero_upgrade_ids"][c]local tip=(a._quickBreachSteps==0)if not d then if tip then g.alertSuspend:showAlert(lang("translate_869"))end done()return end if a.proxy:isHeroCanUpgrade(a.heroInfo,tip)==false then done()return end a:setCanOperate(false)a.proxy:sendHeroUpgrade(a.heroInfo,function()a._quickBreachSteps=(a._quickBreachSteps or 0)+1 step()end)end step()end function onButtonYulan(a)if(a.heroInfo["record"]["upgrade_new_hero_id"])then g.moduleManager.open(g.
panelNameConst.heroInfoTips,{hid=a.heroInfo["record"]["upgrade_new_hero_id"]})end end function onButtonBreach(a)local b=a.
heroInfo["upgrade_level"]local c=b+1 local d=a.heroInfo["record"]["hero_upgrade_ids"][c]if not d then g.alertSuspend:
showAlert(lang("translate_869"))return end a.quality_old=a.heroInfo["quality"]a.level_old=a.heroInfo["upgrade_level"]a.
attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after if(a.proxy:isHeroCanUpgrade(a.heroInfo,true)==false
)then return end a:setCanOperate(false)a.proxy:sendHeroUpgrade(a.heroInfo,function(b)a:showRotateItemOK(a.level_old+1,b)a:
updateValue()a:updateMaterials()end)end function showRotateItemOK(a,b,c)a._astrolabeListItemAdapter:scorllToIndex(b,function()a:onScrollFinish(b
,c)end)end function onScrollFinish(a,b,c)if(c)then a._astrolabeListItemAdapter:removeFromParentAndCleanup(true)a:
initRotateList()a:addLihuiSprite()end local d=function()a:showUpgradeOkPanel()local d=#a.heroInfo["record"][
"hero_upgrade_ids"]a._astrolabeListItemAdapter:jumpToIndex(math.min(b+1,d))if(c)then local e={}for f=1,d do table.insert(e,{
level=f,heroInfo=a.heroInfo})end a._astrolabeListItemAdapter:resetData(e)end a:setCanOperate(true)end local e=function()
UIEffectUtil:playArmatureOnce("wjlihuisjTX_renwu",nil,ccp(20,140),1,a.armature,1,d)AudioEngine.playEffectByID(507)if(not c)
then local e=#a.heroInfo["record"]["hero_upgrade_ids"]for f=1,e do local g=a._astrolabeListItemAdapter:getCellByIndex(f)g:
updateState(b>=f)end end end UIEffectUtil:playArmatureOnce("wujiangshenghongqiuTX",nil,ccp(0,-30),1,a.panel_wujianglihui,2,e)
AudioEngine.playEffectByID(437)end function showUpgradeOkPanel(a)local b={}b["heroInfo"]=a.heroInfo b["attr_before"]=a.
attrMap_before_temp b["attr_after"]=a.attrMap_after_temp b["level"]=a.level_old b["quality"]=a.quality_old g.moduleManager.
open(g.panelNameConst.heroUpgradeOkPanel,b)end function getName(a)return g.panelNameConst.heroUpgradePanel end end)_R(
"game/modules/heroUpgrade/HeroUpgradeRotateItem",function(...)module(...,_SU"BaseListViewCell",_PS)HeroUpgradeUtil=_RM
"heroUpgrade.HeroUpgradeUtil"UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",1015)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_breach_rotate_item")a:addChild(a.panel)a.label_des=a.panel:getUIByName("Label_des")a.image_ball=a.panel:getUIByName(
"Image_ball")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStrokeHex(
a.label_des,"11223b")UIEffectUtil:playFloat(a.image_ball,ccp(0,-5),ccp(0,5),0.85)end function setData(a,b,c)super.setData(a,b
,c)a.heroInfo=b["heroInfo"]a.level=b["level"]local d=nil if(a.heroInfo["quality"]==5)then d=lang("translate_863")elseif(a.
heroInfo["quality"]>=6)then d=lang("translate_864")end a.label_des:setText(string.format(d,b["level"]))local e=ccc3(g.
qualityColourConst.getColourByQualityId(a.heroInfo["quality"]))if(a.heroInfo["quality"]==5)then a.image_ball:loadTexture(
"jsonUI/publicSource/button/public_button_chengtupo.png")elseif(a.heroInfo["quality"]>=6)then a.image_ball:loadTexture(
"jsonUI/publicSource/button/public_button_hongtupo.png")e=ccc3(g.qualityColourConst.getColourByQualityId(6))end a.label_des:
setColor(e)if(a.heroInfo["upgrade_level"]<b["level"])then g.util:shader(a.panel,1,true)else g.util:shader(a.panel,0,true)a.
label_des:setVisible(true)end end _B(_M,"updateState",5071,"createTabSound",1982,"createEventTable",2650)function onImage(a)
local b=#a.heroInfo["record"]["hero_upgrade_ids"]local c=a.level-1 local d=c+1 local e=a.heroInfo["record"][
"hero_upgrade_ids"][d]local f=a.heroInfo:getShowBaseAttr()local h=HeroUpgradeUtil:getAttr(a.heroInfo["record"],a.heroInfo,c)
local i=nil local j=a.heroInfo["record"]["qualification"]local k=j local l=g.databaseManager.heroUpgradeReader:getRowById(e)
local m=nil if(a.level>=b)then m=a.heroInfo["record"]["upgrade_new_hero_id"]end if(m)then local n=g.databaseManager.
heroReader:getRowById(m)i=HeroUpgradeUtil:getAttr(n,a.heroInfo,0)k=n["qualification"]else i=HeroUpgradeUtil:getAttr(a.
heroInfo["record"],a.heroInfo,c+1)end local o={attrMap_before=h,attrMap_after=i,qualification_before=j,qualification_after=k,
level=c,heroInfo=a.heroInfo,upgrade_new_hero_id=m}g.moduleManager.open(g.panelNameConst.heroUpgradeAttrPanel,o)end end)_R(
"game/modules/heroUpgrade/HeroUpgradeUtil",function(...)module(...,seeall("lib.Class"),_PS)function getAttr(a,b,c,d)local e={
}local f=c["starInfo"]for g,h in pairs(b["base_attrs_map"])do a:_addValue(g,h*(1+f:getBasicPerAdd(g)),e)end for i,j in pairs(
b["grow_attrs_map"])do j=j*(c["level"]-1)a:_addValue(i,j*(1+f:getBasicPerAdd(i)),e)end for k,l in pairs(b[
"progress_attrs_map"])do l=l*c["evolve_level"]a:_addValue(k,l*(1+f:getBasicPerAdd(k)),e)end for m,n in pairs(b[
"upgrade_base_attrs_map"])do a:_addValue(m,n*(1+f:getBasicPerAdd(m)),e)end for o,p in pairs(b["upgrade_grow_attrs_map"])do p=
p*d a:_addValue(o,p*(1+f:getBasicPerAdd(o)),e)end for q,r in pairs(e)do e[q]=math.floor(r)end return e end _B(_M,"_addValue",
2891)end)_R("game/modules/heroUpgrade/component/HeroUpgradeAttrItemAttr",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor"
,152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_breach_tupodesc_attr")a:addChild(a.panel)a:setSize(a.panel:getSize())
end function setData(a,b)a.data=b a.panel:getUIByName("Label_level_before"):setText(b["level"])a.panel:getUIByName(
"Label_level_after"):setText(b["level"]+1)a.panel:getUIByName("Label_zizhi_before"):setText(b["qualification_before"])a.panel
:getUIByName("Label_zizhi_after"):setText(b["qualification_after"])local c=a.data.heroInfo:getShowBaseAttr()for d=1,4 do
local e=c[d]local f=g.databaseManager.affixReader:getName(e)a.panel:getUIByName("Label_attr_name"..d):setText(f)a.panel:
getUIByName("Label_attr_before"..d):setText(a.data["attrMap_before"][e])a.panel:getUIByName("Label_attr_after"..d):setText(a.
data["attrMap_after"][e])end end _B(_M,"createInstance",239)end)_R(
"game/modules/heroUpgrade/component/HeroUpgradeAttrItemAwake",function(...)module(...,_SM
"heroFormation.component.attr.AttrItemAwake",_PS)function initLayout(a)a.panel=g.baseJsonUI:new("UI_breach_tupodesc_baowu")a:
addChild(a.panel)a.titlePanel=a.panel:getUIByName("Panel_4")a._container=a.panel:getUIByName("Panel_container")a.image_title=
a.panel:getUIByName("Image_title")a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_zhuanshubaowu.png")
end end)_R("game/modules/heroUpgrade/component/HeroUpgradeAttrItemPinzhi",function(...)module(...,_SU"BaseUI",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroWithNameIcon"_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_breach_tupodesc_pinzhi")a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b)a.data=b local c=
BaseHeroIcon:new()c:setHtid(b["heroInfo"]["htid"],80)c:showName(true)a.panel:getUIByName("Panel_hero_before"):addChild(c)
local d=BaseHeroIcon:new()d:setHtid(b["upgrade_new_hero_id"],80)d:showName(true)a.panel:getUIByName("Panel_hero_after"):
addChild(d)end _B(_M,"createInstance",239)end)_R("game/modules/heroUpgrade/component/HeroUpgradeAttrItemSkill",function(...
)module(...,_SM"heroFormation.component.attr.AttrItemSkill",_PS)lastY_init=15 gapY_titlePanel=20 function initLayout(a)a.
panel=g.baseJsonUI:new("UI_breach_tupodesc_jineng")a:addChild(a.panel)a.titlePanel=a.panel:getUIByName("Panel_4")a._container
=a.panel:getUIByName("Panel_container")end end)
