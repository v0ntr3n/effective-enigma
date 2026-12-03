local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/starSoul/StarSoulProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
DTO=_RS"ListViewUnfixedHeightDto"
ListViewTitleDto=_RS"ListViewTitleDto"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.userdata,g.mainData.starSoulData}end
function getSelectIndex(a)return g.mainData.starSoulData.openCurrentPage end
function getStarSoulPageData(a)return g.mainData.starSoulData.star_soul_page end
function getSkillDataByPageId(a,b)return g.mainData.starSoulData:getSkillDataByPageId(b)end
function getStarSoulMapData(a,b)
local c={}
local d=1
for e,f in pairs(g.mainData.starSoulData.star_soul_map)do
if b then
if f["skill"]["dbItem"]["skill_type"]==b then
c[d]=f
d=d+1
end
else
c[d]=f
d=d+1
end
end
local h=function(b)
local c=b["skill"]["dbItem"]["skill_type"]
local d=a:getEquipedSkill(c)
local e=b["skill"]["dbItem"]["id"]
if d and d==e then
return 1
end
return 0
end
local i=function(a,b)
local c=h(a)
local d=h(b)
if c==d then
return a["skill"]["dbItem"]["starSoul_page"]<b["skill"]["dbItem"]["starSoul_page"]
else
return c>d
end
end
table.sort(c,i)
return c
end
function getShowAttrData(a)
local b={}
local c=function(a,b)
return a["id"]<b["id"]
end
local d=function(a)
if not a then
a={}
end
local b={}
local c=1
for d,e in pairs(a)do
local f={}
f["id"]=d
f["num"]=e
b[c]=f
c=c+1
end
return b,c
end
local e,f=d(g.mainData.starSoulData:getMajorAttrData())
if f>1 then
table.sort(e,c)
local h=ListViewTitleDto:new()
h:setData(lang("translate_1176"))
table.insert(b,h)
for i,j in pairs(e)do
table.insert(b,j)
end
end
local k,l=d(g.mainData.starSoulData:getHeroAttrData())
if l>1 then
table.sort(k,c)
local m=ListViewTitleDto:new()
m:setData(lang("translate_1177"))
table.insert(b,m)
for n,o in pairs(k)do
table.insert(b,o)
end
end
return b
end
function getShowSkillData(a)
local b=a:getStarSoulMapData()
if not b then
return{}
end
local c={}
for d,e in pairs(b)do
local f=e["skill"]
local g=DTO:new()
if f["dbItem"]["skill_des2"]then
g:setData({type=1,info=f})
g:setCellHeight(220)
else
g:setData({type=2,info=f})
g:setCellHeight(160)
end
table.insert(c,g)
end
return c
end
function getUnlockDes(a,b,c)
if not b then
return""
end
local d=""
local e=0
local f=nil
local h=nil
if c then
local i=g.databaseManager.starSoulInfoReader:getRowById(b)
d=i["attr_name"]
f=i["pre_type"]
h=i["pre_id"]or{}
else
local j=g.databaseManager.starSoulSkillInfoReader:getRowById(b)
d=j["skill_name"]
f=j["pre_type"]
h=j["before"]or{}
end
local k=""
local l=#h
for m,n in pairs(h)do
local o=g.databaseManager.starSoulInfoReader:getRowById(n)
k=k..o["attr_name"]
if m<l then
k=k.."、"
end
e=o["level_next"]
end
local p=""
if l==1 then
p=string.format(lang("translate_1178"),k,e,d)
else
if f==1 then
p=string.format(lang("translate_1179"),k,e,d)
else
p=string.format(lang("translate_1180"),k,e,d)
end
end
return p
end
_B(_M,"getUpgradeCost",6794)
function upgrade(a,b,c)
g.network:sendMsg(g.netConst.CS_STAR_SOUL_UPGRADE,function(d,e)
a:onUpgrade(d,e,b,c)
end,
{b["dbItem"]["id"]})
end
function onUpgrade(a,b,c,d,e)
if b=="ok"then
local f=a:getUpgradeCost(d["dbItem"]["id"],d["level"])or{}
for h,i in pairs(f)do
if i[1]~=g.priceTypeConst.ITEM then
g.spendManager:spendByInfo(i[1],i[3])
end
end
local j,k=g.mainData.starSoulData:upgrade(d["dbItem"]["id"])
if k then
g.alertSuspend:showAlert(lang("translate_1244"))
end
FormationTipUtil:showFcTip()
if j then
sendNotification(g.noteConst.NOTE_STAR_SKILL_ACTIVATE_CLOSE)
else
if e then e()end
end
sendNotification(g.noteConst.NOTE_STAR_SOUL_POINT_LEVEL_UP)
end
end
function equipSkill(a,b,c)
if not b then
return
end
local d=b["dbItem"]["id"]
g.network:sendMsg(g.netConst.CS_STAR_SOUL_SETSKILL,function(a,e)
if a=="ok"then
local f=b["dbItem"]["skill_type"]
if f==1 then
g.mainData.starSoulData:setAngrySkill(d)
elseif f==2 then
g.mainData.starSoulData:setHeroGift(d)
end
if c then
c()
end
end
end,
{d})
end
function takeOffSkill(a,b,c)
if not b then
return
end
local d=b["dbItem"]["id"]
g.network:sendMsg(g.netConst.CS_STAR_SOUL_UNSETSKILL,function(a,d)
if a=="ok"then
local e=b["dbItem"]["skill_type"]
if e==1 then
g.mainData.starSoulData:setAngrySkill(0)
elseif e==2 then
g.mainData.starSoulData:setHeroGift(0)
end
if c then
c()
end
end
end,
{d})
end
function getEquipedSkill(a,b)
if b==1 then
return g.mainData.starSoulData:getAngrySkill()
elseif b==2 then
return g.mainData.starSoulData:getHeroGift()
end
end
function getCurrentResetGold(a)
local b=g.databaseManager.starSoulConfigInfoReader:getConfig()
local c=g.mainData.starSoulData:getResetNum()
local d=b["times"]
if c>=d then
return 0
else
return b["cost"][c+1]
end
end
function reset(a,b)
g.network:sendMsg("starSoul.resetStarSoul",function(c)
a:onReset(c,b)
end,{})
end
function onReset(a,b,c)
if b=="ok"then
local d=g.mainData.starSoulData:getResetItemData()
g.rewardManager:addRewardsByFixTb(d,true)
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,a:getCurrentResetGold())
g.mainData.starSoulData:reset()
g.mainData.starSoulData:setResetNum(g.mainData.starSoulData:getResetNum()+1)
FormationTipUtil:showFcTip()
if c then
c()
end
end
end end)
_R("game/modules/starSoul/StarSoulScene",function(...) module(...,_SU"BaseScene",_PS)
StarSoulProxy=_RM"starSoul.StarSoulProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
StarSoulSkillIcon=_RM"starSoul.component.StarSoulSkillIcon"
StarSoulPageCell=_RM"starSoul.component.StarSoulPageCell"
StarSoulCell1=_RM"starSoul.component.StarSoulCell1"
StarSoulCell2=_RM"starSoul.component.StarSoulCell2"
StarSoulCell3=_RM"starSoul.component.StarSoulCell3"
StarSoulCell4=_RM"starSoul.component.StarSoulCell4"
StarSoulCell5=_RM"starSoul.component.StarSoulCell5"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
SKILL_TYPE_PATH={"jsonUI/publicSource/icon/public_icon_zhudong.png","jsonUI/publicSource/icon/public_icon_beidong.png"}
STAR_SOUL_CELL_EFFECT1="common/tianfushuTX_liuguangA"
STAR_SOUL_CELL_EFFECT2="common/tianfushuTX_liuguangC"
STAR_SOUL_CELL_EFFECT3="common/tianfushuTX_liuguangD"
STAR_SOUL_CELL_EFFECT4="common/tianfushuTX_liuguangE"
STAR_SOUL_CELL_EFFECT5="common/tianfushuTX_liuguangF"
STAR_SOUL_SKILL_EFFECT="common/tianfushuTX_uibomb"
STAR_SOUL_BG_EFFECT="common/BG_tianfushuTX_xingkong"
currentSelected=nil
_have_equiped=nil
Page_Info=nil
function dispose(a)
a:removeNoter()
a:unloadEffect()
a.proxy=nil
a.panel=nil
a._have_equiped=nil
a.currentSelected=nil
a.Page_Info=nil
if a._skill_icon then
a._skill_icon:dispose()
a._skill_icon:removeFromParentAndCleanup(true)
end
a._skill_icon=nil
if a._resourcesUI then
a._resourcesUI:dispose()
end
a._resourcesUI=nil
g.mainData.starSoulData.redPointClose=true
g.mainData.starSoulData:checkRedPoint()
sendNotification(g.noteConst.NOTE_STAR_SOUL_CLOSE)
super.dispose(a)
end
function loadEffect(a)
g.assetManager:loadRes(STAR_SOUL_CELL_EFFECT1)
g.assetManager:loadRes(STAR_SOUL_CELL_EFFECT2)
g.assetManager:loadRes(STAR_SOUL_CELL_EFFECT3)
g.assetManager:loadRes(STAR_SOUL_CELL_EFFECT4)
g.assetManager:loadRes(STAR_SOUL_CELL_EFFECT5)
g.assetManager:loadRes(STAR_SOUL_SKILL_EFFECT)
g.assetManager:loadRes(STAR_SOUL_BG_EFFECT)
end
function unloadEffect(a)
g.assetManager:removeRes(STAR_SOUL_CELL_EFFECT1)
g.assetManager:removeRes(STAR_SOUL_CELL_EFFECT2)
g.assetManager:removeRes(STAR_SOUL_CELL_EFFECT3)
g.assetManager:removeRes(STAR_SOUL_CELL_EFFECT4)
g.assetManager:removeRes(STAR_SOUL_CELL_EFFECT5)
g.assetManager:removeRes(STAR_SOUL_SKILL_EFFECT)
g.assetManager:removeRes(STAR_SOUL_BG_EFFECT)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_STAR_SOUL_SELECTED,a._updatePage,a)
regNotification(g.noteConst.NOTE_STAR_SOUL_POINT_LEVEL_UP,a._updatePoints,a)
regNotification(g.noteConst.NOTE_STAR_SKILL_ACTIVATE,a._updateSkillActivate,a)
regNotification(g.noteConst.NOTE_STAR_RESET,a._reset_status,a)
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_STAR_SOUL_SELECTED,a)then
removeNotification(g.noteConst.NOTE_STAR_SOUL_SELECTED,a)
end
if hasNotification(g.noteConst.NOTE_STAR_SOUL_POINT_LEVEL_UP,a)then
removeNotification(g.noteConst.NOTE_STAR_SOUL_POINT_LEVEL_UP,a)
end
if hasNotification(g.noteConst.NOTE_STAR_SKILL_ACTIVATE,a)then
removeNotification(g.noteConst.NOTE_STAR_SKILL_ACTIVATE,a)
end
if hasNotification(g.noteConst.NOTE_STAR_RESET,a)then
removeNotification(g.noteConst.NOTE_STAR_RESET,a)
end
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=StarSoulProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:addNoter()
a:loadEffect()
a:_initLayout()
a:_initListView()
a:_initPointCell()
a:_update()
a:initResouceUI()
a:sceneReady()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_starSoul_bg")
a.listview=a.panel:getUIByName("ListView_bg2")
a.img_up=a.panel:getUIByName("Image_pointTop")
a.img_down=a.panel:getUIByName("Image_pointBottom")
a.panel_info=a.panel:getUIByName("Panel_position")
a.img_type=a.panel:getUIByName("Image_type")
a:addWidget(a.panel)
a._lb_name=a.panel:getUIByName("Label_8")
a.panel_bg_effect=a.panel:getUIByName("Panel_bgEffect")
a._img_icon_bg=a.panel:getUIByName("Image_bigSkill_icon")
a._lb_skill_name=a.panel:getUIByName("Label_bigSkill_name")
a._lb_skill_des=a.panel:getUIByName("Label_bigSkill_state")
a._lb_unlock_name=a.panel:getUIByName("Label_10")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._btn_equip=a.panel:getUIByName("Button_equip")
a._btn_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local b=a.panel:getUIByName("Button_check")
b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._skill_icon=StarSoulSkillIcon:new()
a._skill_icon:setTouchEnabled(true)
a._img_icon_bg:addChild(a._skill_icon)
a.Page_Info={
["UI_starSoul_page1"]=StarSoulCell1,
["UI_starSoul_page2"]=StarSoulCell2,
["UI_starSoul_page3"]=StarSoulCell3,
["UI_starSoul_page4"]=StarSoulCell4,
["UI_starSoul_page5"]=StarSoulCell5}
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
g.uiEffectUtil:playArmature("BG_tianfushuTX_xingkong","BG_tianfushuTX_xingkong",ccp(0,0),2,a.panel_bg_effect)
end
function initResouceUI(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._resourcesUI:regInfo({g.priceTypeConst.GOLD,g.priceTypeConst.COPPER,g.priceTypeConst.STAR_SOUL_COIN})
a:addChild(a._resourcesUI)
end
function _initListView(a)
a._listViewPageAdapter=ListViewWithBaseCellAdapter:new()
a._listViewPageAdapter:regUI(a.listview,StarSoulPageCell,130,0,0,125,0)
a._listViewPageAdapter:regScorllViewEventCb(a.pageCellArrow,a)
a._listViewPageAdapter:resetData(a.proxy:getStarSoulPageData())
a:selectedCurrent()
end
function selectedCurrent(a)
local b=#a.proxy:getStarSoulPageData()
local c=a.proxy:getSelectIndex()
if c>b then
c=b
end
a._listViewPageAdapter:selectedIndex(c)
end
function _initPointCell(a)
local b=a.currentSelected.dbItem["ui_name"]
if not tolua.isnull(a._pointCell)then
if b~=a._pointCell:getCellData().dbItem["ui_name"]then
a:clearPointCell()
a._pointCell=a.Page_Info[b]:new()
a.panel_info:addChild(a._pointCell)
end
else
a._pointCell=a.Page_Info[b]:new()
a.panel_info:addChild(a._pointCell)
end
end
function _updatePage(a,b)
local c=b.data
if a.currentSelected then
if a.currentSelected.dbItem.id==c.dbItem.id then return end
end
a.currentSelected=c
a:_initPointCell()
a._pointCell:setData(a.currentSelected)
a:_update()
end
function _updatePoints(a,b)
a._pointCell:setData(a.currentSelected)
a._listViewPageAdapter:resetData(a.proxy:getStarSoulPageData())
a._listViewPageAdapter:selectedIndex(a.currentSelected["dbItem"]["id"])
a:_update()
end
function _reset_status(a)a:selectedCurrent()a:_updatePoints()end
function _updateSkillActivate(a)
AudioEngine.playEffectByID(511)
AudioEngine.playEffectByID(437)
a._effect_util:playSucessEffect("jiesuo",0)
g.uiEffectUtil:playArmatureOnce("tianfushuTX_uibomb","tianfushuTX_uibomb",ccp(50,50),2,a._skill_icon)
end
function _update(a)
a._have_equiped=nil
if not a.currentSelected then
return
end
local b=a.proxy:getSkillDataByPageId(a.currentSelected["dbItem"]["id"])
local c=b["dbItem"]["id"]
a._lb_skill_name:setText(b["dbItem"]["skill_name"])
a._lb_unlock_name:setText(" ")
a.img_type:loadTexture(SKILL_TYPE_PATH[b.dbItem["skill_type"]])
a._skill_icon:setSkillInfo(b)
if b["status"]==1 then
g.util:shader(a._img_icon_bg,0,true)
a._lb_unlock_name:setText(lang("translate_1173"))
a._lb_skill_des:setText(b["dbItem"]["skill_des"])
g.util:shader(a._btn_equip,0,true)
a._btn_equip:setTouchEnabled(true)
local d=a.proxy:getEquipedSkill(b["dbItem"]["skill_type"])
if d and d==b["dbItem"]["id"]then
a._btn_equip:setTitleText(lang("ui_817"))
a._have_equiped=true
else
a._btn_equip:setTitleText(lang("ui_205"))
end
else
g.util:shader(a._img_icon_bg,1,true)
a._lb_unlock_name:setText(lang("translate_1174"))
local e=a.proxy:getUnlockDes(c)
a._lb_skill_des:setText(e)
a._btn_equip:setTitleText(lang("ui_205"))
g.util:shader(a._btn_equip,1,true)
a._btn_equip:setTouchEnabled(false)
end
a._lb_name:setText(a.currentSelected["dbItem"]["page_name"])
end
function clearPointCell(a)
if not tolua.isnull(a._pointCell)then
a._pointCell:dispose()
a._pointCell:removeFromParentAndCleanup(true)
a._pointCell=nil
end
end
_B(_M,"pageCellArrow",5556)
function createTabEvent(a)
local b={}
b["Button_back"]=function()g.moduleManager.backScene()end
b["Button_equip"]=function()a:equipSkill()end
b["Button_reset"]=function()a:decompose()end
b["Button_check"]=function()g.moduleManager.open(g.panelNameConst.starSoulSkillPanel)end
b["Button_attribute"]=function()g.moduleManager.open(g.panelNameConst.starSoulAttrPanel)end
b["Button_state"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,30)end
return b
end
function decompose(a)
if not g.mainData.starSoulData:checkCanReset()then
g.alertSuspend:showAlert(lang("translate_1423"))
else
g.moduleManager.open(g.panelNameConst.decomposeStarSoul)
end
end
function equipSkill(a)
local b=a.proxy:getSkillDataByPageId(a.currentSelected.dbItem["id"])
if b.status==0 then
g.alertSuspend:showAlert(lang("translate_1175"))
elseif b.status==1 then
local c=function()
a:_update()
a._listViewPageAdapter:resetData(a.proxy:getStarSoulPageData())
a._listViewPageAdapter:selectedIndex(a.currentSelected["dbItem"]["id"])
end
if a._have_equiped then
a.proxy:takeOffSkill(b,c)
else
a.proxy:equipSkill(b,c)
a._effect_util:playSucessEffect("zhuangbei",0)
end
end
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_equip"]=g.soundConst.SOUND_UI_STAR_SOUL
b["Button_check"]=g.soundConst.SOUND_UI_STAR_SOUL
b["Button_attribute"]=g.soundConst.SOUND_UI_STAR_SOUL
b["Button_state"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reset"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function backScene(a)a:_update()super.backScene(a)end
function getName(a)return g.sceneNameConst.starSoulScene end end)
_R("game/modules/starSoul/component/StarSoulAttrCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_starSoul_attr_check_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._lb_attr=a._panel:getUIByName("Label_attr_check_cell")
end
function setData(a,b)a._data=b a:updateCell()end
function updateCell(a)
if not a._data then
return
end
local b=a._data["id"]
local c=a._data["num"]
local d=g.databaseManager.affixReader:getAffixNameById(b)
local e=g.databaseManager.affixReader:getShowValue(b,c)
a._lb_attr:setText(d..": "..e)
end end)
_R("game/modules/starSoul/component/StarSoulAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
StarSoulAttrCell=_RM"starSoul.component.StarSoulAttrCell"
StarSoulAttrTitleCell=_RM"starSoul.component.StarSoulAttrTitleCell"
StarSoulProxy=_RM"starSoul.StarSoulProxy"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
_proxy=nil
_B(_M,"dispose",3544,"ctor",3531,"dataReady",979)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_starSoul_attr_check")
a:addWidget(a._panel)
a._list_view=a._panel:getUIByName("ListView_attr_check")
a._list_adapter=ListViewWithTitleLineAdapter:new()
a._list_adapter:regUI(a._list_view,StarSoulAttrCell,30,StarSoulAttrTitleCell,40,10,2,220,25)
local b=a._proxy:getShowAttrData()
a._list_adapter:resetData(b)
end
function getName(a)return g.panelNameConst.starSoulAttrPanel end end)
_R("game/modules/starSoul/component/StarSoulAttrTitleCell",function(...) module(...,_SU"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)
_data=nil
_label=nil
_B(_M,"dispose",1633)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_starSoul_attr_checkTitle_cell")
a:addChild(a._panel)
a._lb_des=a._panel:getUIByName("Label_7")
end
function setData(a,b)a._data=b a:updateCell()end
function updateCell(a)
if a._data then
a._lb_des:setText(a._data:getData())
end
end end)
_R("game/modules/starSoul/component/StarSoulCell1",function(...) module(...,_SU"BaseUI",_PS)
StarSoulPointIcon=_RM"starSoul.component.StarSoulPointIcon"
function dispose(a)a:removeAllIcon()super.dispose(a)end
function removeAllIcon(a)
if a._icons then
for b,c in pairs(a._icons)do
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a._icons=nil
end
function ctor(a,b)super.ctor(a,b)a:_initLayout()end
function getJsonName(a)return"UI_starSoul_page1"end
function _initLayout(a)
a.panel=g.baseJsonUI:new(a:getJsonName())
a:addChild(a.panel)
a.panel_effect=a.panel:getUIByName("Panel_effect")
a._icons={}
for b=1,a:getPointNum()do
local c=a.panel:getUIByName("Panel_attr"..b)
local d=StarSoulPointIcon:new()
c:addChild(d)
a._icons[b]=d
end
a:effect_show()
end
_B(_M,"getPointNum",11)
function effect_show(a)
local b
if a:getJsonName()=="UI_starSoul_page1"then
b="tianfushuTX_liuguangA"
elseif a:getJsonName()=="UI_starSoul_page2"then
b="tianfushuTX_liuguangC"
elseif a:getJsonName()=="UI_starSoul_page3"then
b="tianfushuTX_liuguangF"
elseif a:getJsonName()=="UI_starSoul_page4"then
b="tianfushuTX_liuguangE"
elseif a:getJsonName()=="UI_starSoul_page5"then
b="tianfushuTX_liuguangD"
end
g.uiEffectUtil:playArmature(b,b,ccp(0,0),2,a.panel_effect)
end
_B(_M,"setData",1232,"getCellData",48)
function updateLayout(a)
local b=a._data["dbItem"]["id"]
local c=g.mainData.starSoulData.star_soul_map[b]
if c then
local d=c["points"]
for e,f in pairs(d)do
local h=f["dbItem"]["position"]
if a._icons[h]then
a._icons[h]:setInfo(f)
end
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/starSoul/component/StarSoulCell2",function(...) module(...,_SM"starSoul.component.StarSoulCell1",_PS)
function getJsonName(a)return"UI_starSoul_page2"end end)
_R("game/modules/starSoul/component/StarSoulCell3",function(...) module(...,_SM"starSoul.component.StarSoulCell1",_PS)
function getJsonName(a)return"UI_starSoul_page3"end end)
_R("game/modules/starSoul/component/StarSoulCell4",function(...) module(...,_SM"starSoul.component.StarSoulCell1",_PS)
function getJsonName(a)return"UI_starSoul_page4"end
function getPointNum(a)return 14 end end)
_R("game/modules/starSoul/component/StarSoulCell5",function(...) module(...,_SM"starSoul.component.StarSoulCell1",_PS)
function getJsonName(a)return"UI_starSoul_page5"end
function getPointNum(a)return 4 end end)
_R("game/modules/starSoul/component/StarSoulLevelUpPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)UIEffectUtil=require("ui.UIEffectUtil")StarSoulProxy=require("game.modules.starSoul.StarSoulProxy")
StarSoulPointIcon=require("scripts.game.modules.starSoul.component.StarSoulPointIcon")ArmSucessEffectUtil=require("game.modules.arm.ArmSucessEffectUtil")
function dispose(self)self:removeNoter()self._proxy=nil super.dispose(self)end
function ctor(self,options,args)super.ctor(self)if type(args)=="table"then self._info=args self._id=self._info["dbItem"]["id"]
else self._id=args end self._proxy=StarSoulProxy:ins()self:dataReady()end
function dataReady(self)self:addNoter()self:initLayout()self:setOutSideClose(true)self:updateLayout()end
function addNoter(self)regNotification(g.noteConst.NOTE_STAR_SKILL_ACTIVATE_CLOSE,self.close,self)end
function removeNoter(self)if hasNotification(g.noteConst.NOTE_STAR_SKILL_ACTIVATE_CLOSE,self)then
removeNotification(g.noteConst.NOTE_STAR_SKILL_ACTIVATE_CLOSE,self)end end
function initLayout(self)self._panel=g.baseJsonUI:new("UI_starSoul_attr")self:addWidget(self._panel)self._panel:addTouchBeginSoundMap(self:createTabSound())
self._panel:addEvent(self:createTabEvent())self._lb_name=self._panel:getUIByName("Label_skillName")g.util.addLabelStroke(self._lb_name,ccc3(0,0,0))
self._lb_des=self._panel:getUIByName("Label_state")g.util.addLabelStroke(self._lb_des,ccc3(0,0,0))self._btn_level=self._panel:getUIByName("Button_levelUp")
self._btn_level:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)self._img_cost_1=self._panel:getUIByName("Image_copper")
self._lb_cost_1=self._panel:getUIByName("Label_copper")self._img_cost_2=self._panel:getUIByName("Image_starSoul")
self._lb_cost_2=self._panel:getUIByName("Label_starSoul")self._lb_open=self._panel:getUIByName("Label_openCondition")
self._lb_open:setText(" ")self._panel_icon=self._panel:getUIByName("Panel_skill_icon")local lb_level=self._panel:getUIByName("Label_levelUp")
g.util.addLabelStroke(lb_level,ccc3(0,0,0))self.lb_nextAttr_num=self._panel:getUIByName("Label_nextAttr_num")
self._effect_util=ArmSucessEffectUtil:new()self._effect_util:regPanel(self._panel)end
function updateLayout(self)local id=self._id local db_reader=g.databaseManager.starSoulInfoReader:getRowById(id)
self._lb_name:setText(db_reader["attr_name"])self._lb_des:setText(db_reader["attr_des"])self.lb_nextAttr_num:setText(string.format(lang("ui_2293"),db_reader["level_next"]))
local img_array={self._img_cost_1,self._img_cost_2}local lb_array={self._lb_cost_1,self._lb_cost_2}local cost=self._proxy:getUpgradeCost(id,self._info["level"])
if cost then for index,info in pairs(cost)do local img=img_array[index]local lb_cost=lb_array[index]if img and lb_cost then
if info[1]==g.priceTypeConst.ITEM then local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(info[2])
if type(path)=="string"and path~=""then img:loadTexture(path)end else img:loadTexture(g.priceIconFactory:getPriceIconPath(info[1]))
end lb_cost:setText(info[3])end img:setVisible(true)lb_cost:setVisible(true)end else for index,img in pairs(img_array)do
img:setVisible(false)lb_array[index]:setVisible(false)end end if self._icon then self._icon:dispose()self._icon:removeFromParentAndCleanup(true)
end self._icon=StarSoulPointIcon:new()if self._info then self._icon:setInfo(self._info)else self._icon:setId(id)
end self._panel_icon:addChild(self._icon)if self._info["status"]==1 then self._lb_open:setVisible(false)
if self._info["level"]>db_reader["level_max"]then self._btn_level:setVisible(false)elseif self._info["level"]==db_reader["level_max"]then
self._btn_level:setVisible(false)self._lb_open:setVisible(true)self._lb_open:setText(lang("translate_1242"))
else self._btn_level:setVisible(true)end else self._btn_level:setVisible(false)self._lb_open:setVisible(true)
local des=self._proxy:getUnlockDes(id,true)self._lb_open:setText(des)end end
function checkCanUp(self,info)if not info then return end local id=info["dbItem"]["id"]if info["status"]~=1 then
g.alertSuspend:showAlert(lang("translate_1169"))return end local level=info["level"]or 0 local max_level=info["dbItem"]["level_max"]
if level>=max_level then g.alertSuspend:showAlert(lang("translate_1170"))return end local cost=self._proxy:getUpgradeCost(id,info["level"])
for _,cur_cost in pairs(cost)do if cur_cost[1]==g.priceTypeConst.ITEM then local item_id=cur_cost[2]local num=g.mainData.bagData:getNumByTempId(item_id)
if cur_cost[3]>num then g.alertSuspend:showAlert(lang("translate_1171"))return end else if not g.spendManager:checkIsEnoughByInfo(cur_cost[1],cur_cost[3],true)then
return end end end return true end
function levelUpHandler(self)local callback=function()local id=self._id local db_reader=g.databaseManager.starSoulInfoReader:getRowById(id)
g.tipsManager:showTextTips(string.format("%s",db_reader.attr_des),nil,nil,nil,nil,24)self:updateLayout()
end if self:checkCanUp(self._info)then self._proxy:upgrade(self._info,callback)end end
function createTabEvent(self)local t={}t["Button_levelUp"]=function()self:levelUpHandler()end return t
end function createTabSound(self)local t={}t["Button_levelUp"]=g.soundConst.SOUND_UI_NORMAL_CLICK return t
end function getName(self)return g.panelNameConst.starSoulLevelUpPanel end
end end,true)
_R("game/modules/starSoul/component/StarSoulPageCell",function(...) module(...,_SU"BaseListViewCell",_PS)
StarSoulProxy=_RM"starSoul.StarSoulProxy"
StarSoulSkillIcon=_RM"starSoul.component.StarSoulSkillIcon"
_index=nil
_data=nil
_B(_M,"dispose",959)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_starSoul_cell")
a.img_choose=a.panel:getUIByName("Image_choose")
a.lb_name=a.panel:getUIByName("Label_name")
a.img_icon=a.panel:getUIByName("Image_frame")
a.img_lock=a.panel:getUIByName("Image_lock")
a.lb_level=a.panel:getUIByName("Label_level")
a.img_equip=a.panel:getUIByName("Image_equip")
a:addChild(a.panel)
g.util.addLabelStroke(a.lb_level,ccc3(0,0,0))
a:setSize(a.panel:getSize())
a.img_choose:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._proxy=StarSoulProxy:ins()
end
_B(_M,"setData",3635)
function setStatus(a)
a.img_lock:setVisible(false)
a.lb_name:setText(a._data.dbItem.page_name)
if a._icon then
a._icon:dispose()
a._icon:removeFromParentAndCleanup(true)
end
a._icon=StarSoulSkillIcon:new()
a._icon:setKillId(a._data["dbItem"]["starSoul_id"])
a.img_icon:addChild(a._icon)
if a._data.status==1 then
g.util:shader(a,0,true)
else
g.util:shader(a,1,true)
if g.mainData.userdata.level<a._data.dbItem.open_level then
a.img_lock:setVisible(true)
a.lb_level:setText(string.format(lang("translate_714"),a._data.dbItem.open_level))
end
end
local b=a._data["dbItem"]["starSoul_id"]
local c=g.databaseManager.starSoulSkillInfoReader:getRowById(b)
local d=c["skill_type"]
local e=a._proxy:getEquipedSkill(d)
if e and e==b then
a.img_equip:setVisible(true)
else
a.img_equip:setVisible(false)
end
end
_B(_M,"addItemIcon",6025)
function setSelected(a)
a.img_choose:setVisible(true)
if a._data.status==1 then
sendNotification(g.noteConst.NOTE_STAR_SOUL_SELECTED,a._data)
else
g.alertSuspend:showAlert(lang("translate_1172"))
end
end
_B(_M,"cancelSelected",611,"createTabEvent",2663,"createTabSound",1996) end)
_R("game/modules/starSoul/component/StarSoulPointIcon",function(...) module(...,_SU"BaseUI",_PS)_id=nil
function dispose(a)a._id=nil super.dispose(a)end
_B(_M,"removeEffect",3188)
function ctor(a,b,...)
super.ctor(a,b,...)
a._img_bg=ImageView:create()
a._img_bg:setAnchorPoint(ccp(0,0))
a._img_bg:loadTexture("gameImage/frame/frame_1.png")
a:addChild(a._img_bg)
a._img_icon=ImageView:create()
a._img_icon:setTouchEnabled(true)
a._img_icon:setAnchorPoint(ccp(0,0))
a:addChild(a._img_icon)
a._lb_level=Label:create()
a._lb_level:setFontSize(20)
a._lb_level:setColor(ccc3(0xff,0xff,0xff))
a._lb_level:setAnchorPoint(CCPoint(0.5,1))
a._lb_level:setTextHorizontalAlignment(1)
a._lb_level:setText(" ")
a:addChild(a._lb_level)
g.util.addLabelStroke(a._lb_level,ccc3(0,0,0))
a._img_icon:addTouchEventListener(function(b,c)a:clickHandler(b,c)end)
a._size=CCSize(80,80)
a:setSize(a._size)
a._img_bg:setScale(a._size.width/a._img_bg:getSize().width)
end
_B(_M,"setId",1341)
function setInfo(a,b)
a._info=b
a:setItemInfo(a._info["dbItem"]["id"])
a:updateLayer()
end
function setItemInfo(a,b)
local c=g.databaseManager.starSoulInfoReader:getRowById(b)
local d=c["attr_icon"]
if d then
local e=string.format("%s%s.png",a:getIconPath(),d)
a._img_icon:loadTexture(e)
local f=a._img_icon:getSize()
a._img_icon:setScaleX(a._size.width/f.width)
a._img_icon:setScaleY(a._size.height/f.height)
a._lb_level:setPositionX(a._size.width*0.5)
end
a._lb_level:setText(" ")
end
function updateLayer(a)
if not a._info then
return
end
local b=a._info["dbItem"]["level_max"]
a._lb_level:setText(a._info["level"].."/"..b)
if a._info["status"]==1 then
a:setGray(false)
else
a:setGray(true)
end
end
function getIconPath(a)return g.resPathConst.Icon end
_B(_M,"setGray",3852)
function showLevel(a,b)a._lb_level:setVisible(b)end
function clickHandler(a,b,c)
if c==TOUCH_EVENT_ENDED then
if a._info then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.starSoulLevelUpPanel,a._info)
end
end
end
_B(_M,"createInstance",199) end)
_R("game/modules/starSoul/component/StarSoulSkillCell",function(...) module(...,_SU"BaseListViewCell",_PS)
StarSoulSkillIcon=_RM"starSoul.component.StarSoulSkillIcon"
SKILL_TYPE_PATH={"jsonUI/publicSource/icon/public_icon_nu.png","jsonUI/publicSource/icon/public_icon_fu.png"}
_B(_M,"dispose",1643)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_starSoul_skill_check_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._lb_name=a._panel:getUIByName("Label_skill_name")
a._lb_des=a._panel:getUIByName("Label_skill_state")
a._img_icon_bg=a._panel:getUIByName("Image_skill_icon")
a._lb_fashionName=a._panel:getUIByName("Label_fashionName")
a._lb_skill_stateChange=a._panel:getUIByName("Label_skill_stateChange")
a._img_skill_type=a._panel:getUIByName("Image_skill_type")
a._lb_openCondition=a._panel:getUIByName("Label_openCondition")
a._icon=nil
end
_B(_M,"setData",1831)
function updateCell(a)
if not a._data then
return
end
if a._icon then
a._icon:dispose()
a._icon:removeFromParentAndCleanup(true)
end
local b=a._data["dbItem"]["skill_name"]
a._lb_name:setText(b)
a._lb_des:setText(a._data["dbItem"]["skill_des"])
a._icon=StarSoulSkillIcon:new()
a._icon:setKillId(a._data["dbItem"]["id"])
a._img_icon_bg:addChild(a._icon)
a._img_skill_type:loadTexture(SKILL_TYPE_PATH[a._data.dbItem["skill_type"]])
a._lb_fashionName:setVisible(false)
a._lb_skill_stateChange:setVisible(false)
if a._data["dbItem"]["skill_des2"]then
a._lb_fashionName:setVisible(true)
a._lb_fashionName:setText(a._data["dbItem"]["skill_des2"])
end
if a._data["dbItem"]["skill_des3"]then
a._lb_skill_stateChange:setVisible(true)
a._lb_skill_stateChange:setText(a._data["dbItem"]["skill_des3"])
end
local c=g.databaseManager.starSoulPageInfoReader:getRowById(a._data.dbItem["starSoul_page"])["page_name"]
a._lb_openCondition:setText(string.format(lang("translate_1240"),c))
end end)
_R("game/modules/starSoul/component/StarSoulSkillIcon",function(...) module(...,_SU"BaseUI",_PS)_id=nil
function dispose(a)a._id=nil super.dispose(a)end
_B(_M,"removeEffect",3188)
function ctor(a,b,...)
super.ctor(a,b,...)
a._img_bg=ImageView:create()
a._img_bg:loadTexture("gameImage/frame/frame_1.png")
a._img_bg:setAnchorPoint(ccp(0,0))
a:addChild(a._img_bg)
a._img_icon=ImageView:create()
a._img_icon:setAnchorPoint(ccp(0,0))
a:addChild(a._img_icon)
a._img_icon:setTouchEnabled(false)
a._img_icon:addTouchEventListener(function(b,c)a:clickHandler(b,c)end)
end
_B(_M,"setKillId",1341)
function setSkillInfo(a,b)a._info=b a:setItemInfo(a._info["dbItem"]["id"])end
function setItemInfo(a,b)
local c=g.databaseManager.starSoulSkillInfoReader:getRowById(b)
local d=c["starSoul_page"]
local e=g.databaseManager.starSoulPageInfoReader:getRowById(d)
local f=e["page_icon"]
if f then
local h=string.format("%s%s.png",a:getIconPath(),f)
a._img_icon:loadTexture(h)
a:setSize(a._img_icon:getSize())
end
end
function getIconPath(a)return g.resPathConst.Icon end
_B(_M,"setGray",3852)
function setTouchEnabled(a,b)a._img_icon:setTouchEnabled(b)end
function clickHandler(a,b,c)
if c==TOUCH_EVENT_ENDED then
if a._info then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.starSoulSkillInfoPanel,a._info)
end
end
end
_B(_M,"createInstance",199) end)
_R("game/modules/starSoul/component/StarSoulSkillInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
StarSoulProxy=_RM"starSoul.StarSoulProxy"
StarSoulSkillIcon=_RM"starSoul.component.StarSoulSkillIcon"
SKILL_TYPE_PATH={"jsonUI/publicSource/icon/public_icon_zhudong.png","jsonUI/publicSource/icon/public_icon_beidong.png"}
_B(_M,"dispose",959)
function ctor(a,b,c)
super.ctor(a)
a._skill_info=c
a._proxy=StarSoulProxy:ins()
a:dataReady()
end
_B(_M,"dataReady",1675)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_starSoul_skill")
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createTabEvent())
a._img_type=a._panel:getUIByName("Image_type")
a._lb_fashionName=a._panel:getUIByName("Label_fashionName")
a._lb_skillChange=a._panel:getUIByName("Label_skillChange")
a._lb_name=a._panel:getUIByName("Label_skillName")
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
a._lb_des=a._panel:getUIByName("Label_state")
g.util.addLabelStroke(a._lb_des,ccc3(0,0,0))
a._lb_open=a._panel:getUIByName("Label_openCondition")
a._lb_open:setText(" ")
a._panel_icon=a._panel:getUIByName("Panel_skill_icon")
end
function updateLayout(a)
local b=a._skill_info["dbItem"]["id"]
a._lb_name:setText(a._skill_info["dbItem"]["skill_name"])
a._lb_des:setText(a._skill_info["dbItem"]["skill_des"])
local c={a._img_cost_1,a._img_cost_2}
local d={a._lb_cost_1,a._lb_cost_2}
if a._icon then
a._icon:dispose()
a._icon:removeFromParentAndCleanup(true)
end
a._icon=StarSoulSkillIcon:new()
a._icon:setKillId(b)
a._panel_icon:addChild(a._icon)
if a._skill_info["status"]==1 then
a._lb_open:setVisible(false)
else
local e=a._proxy:getUnlockDes(b)
a._lb_open:setText(e)
end
a._lb_fashionName:setVisible(false)
a._lb_skillChange:setVisible(false)
a._img_type:loadTexture(SKILL_TYPE_PATH[a._skill_info.dbItem["skill_type"]])
if a._skill_info.dbItem["skill_des2"]then
a._lb_fashionName:setVisible(true)
a._lb_fashionName:setText(string.format(lang("ui_2602"),a._skill_info.dbItem["skill_des2"]))
end
if a._skill_info.dbItem["skill_des3"]then
a._lb_skillChange:setVisible(true)
a._lb_skillChange:setText(a._skill_info.dbItem["skill_des3"])
end
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.starSoulSkillInfoPanel end end)
_R("game/modules/starSoul/component/StarSoulSkillPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewUnfixedHeightAdapter=_RU"listViewAdapter.listViewUnfixedHeightAdapter.ListViewUnfixedHeightAdapter"
StarSoulSkillCell=_RM"starSoul.component.StarSoulSkillCell"
StarSoulSkillSmallCell=_RM"starSoul.component.StarSoulSkillSmallCell"
StarSoulProxy=_RM"starSoul.StarSoulProxy"
_proxy=nil
_B(_M,"dispose",3544,"ctor",3531,"dataReady",979)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_starSoul_skill_check")
a:addWidget(a._panel)
a._list_view=a._panel:getUIByName("ListView_skill_check")
a._list_adapter=ListViewUnfixedHeightAdapter:new()
a._list_adapter:regUI(a._list_view,nil,5,1)
a._list_adapter:regCellCreater(a.cellCreater,a)
local b=a._proxy:getShowSkillData()
a._list_adapter:resetData(b)
end
function cellCreater(a,b,c)
local d=c._data.type
local e
if d==1 then
e="StarSoulSkillCell"
elseif d==2 then
e="StarSoulSkillSmallCell"
end
local f=a._list_adapter:getCellByCellTypeFromPool(e)
if f~=nil then
return f
end
if d==1 then
f=StarSoulSkillCell:new()
elseif d==2 then
f=StarSoulSkillSmallCell:new()
end
f:setCellType(e)
return f
end
function getName(a)return g.panelNameConst.starSoulSkillPanel end end)
_R("game/modules/starSoul/component/StarSoulSkillSmallCell",function(...) module(...,_SU"BaseListViewCell",_PS)
StarSoulSkillIcon=_RM"starSoul.component.StarSoulSkillIcon"
SKILL_TYPE_PATH={"jsonUI/publicSource/icon/public_icon_zhudong.png","jsonUI/publicSource/icon/public_icon_beidong.png"}
_B(_M,"dispose",1643)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_starSoul_skill_check_cell_small")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._lb_name=a._panel:getUIByName("Label_skill_name")
a._lb_des=a._panel:getUIByName("Label_skill_state")
a._img_icon_bg=a._panel:getUIByName("Image_skill_icon")
a._img_skill_type=a._panel:getUIByName("Image_skill_type")
a._lb_openCondition=a._panel:getUIByName("Label_openCondition")
a._icon=nil
end
_B(_M,"setData",1831)
function updateCell(a)
if not a._data then
return
end
if a._icon then
a._icon:dispose()
a._icon:removeFromParentAndCleanup(true)
end
local b=a._data["dbItem"]["skill_name"]
a._lb_name:setText(b)
a._lb_des:setText(a._data["dbItem"]["skill_des"])
a._icon=StarSoulSkillIcon:new()
a._icon:setKillId(a._data["dbItem"]["id"])
a._img_icon_bg:addChild(a._icon)
a._img_skill_type:loadTexture(SKILL_TYPE_PATH[a._data.dbItem["skill_type"]])
local c=g.databaseManager.starSoulPageInfoReader:getRowById(a._data.dbItem["starSoul_page"])["page_name"]
a._lb_openCondition:setText(string.format(lang("translate_1240"),c))
end end)
_A("game/modules/starSoul/decompose/DecomposeRewardCell","game/modules/dota/box/DotaBoxRewardCell")
_R("game/modules/starSoul/decompose/DecomposeStarSoul",function(...) module(...,_SU"BasePanel",_PS)
StarSoulProxy=_RM"starSoul.StarSoulProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DecomposeRewardCell=_RM"starSoul.decompose.DecomposeRewardCell"
function dispose(a)
super.dispose(a)
a._proxy=nil
if a._listViewAdapter then
a._listViewAdapter:dispose()
end
end
_B(_M,"ctor",3531)
function dataReady(a)
a:initLayout()
a:initListView()
a:initReset()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_starSoul_reset")
a:addWidget(a._panel)
a._list_view=a._panel:getUIByName("ListView_reset_back")
a._lb_cost_num=a._panel:getUIByName("Label_cost_number")
a._lb_reset_times=a._panel:getUIByName("Label_rest_times")
a._lb_tips=a._panel:getUIByName("Label_tips")
a._img_res=a._panel:getUIByName("Image_35")
a._bt_ok=a._panel:getUIByName("Button_yes")
a:setOutSideClose(true)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._list_view,DecomposeRewardCell,120,30,1,100,0)
a.listviewPosX=a._list_view:getPositionX()
end
function setListViewPos(a,b)
if#b<4 then
a._list_view:setPositionX(a.listviewPosX+(a._list_view:getSize().width-105*#b-30*(#b-1))/2)
else
a._list_view:setPositionX(a.listviewPosX)
end
end
function initReset(a)
local b=g.mainData.starSoulData:getResetItemData()
a:setListViewPos(b)
a._listViewAdapter:resetData(b)
local c=g.databaseManager.starSoulConfigInfoReader:getConfig()
a._lb_tips:setText(c["tips"])
local d=g.mainData.starSoulData:getResetNum()
local e=c["times"]
a._lb_reset_times:setText(string.format("%s/%s",e-d,e))
if e-d==0 then
a._img_res:setVisible(false)
a._lb_cost_num:setVisible(false)
a._bt_ok:setTouchEnabled(false)
g.util:shader(a._bt_ok,1,true)
else
a._lb_cost_num:setVisible(true)
a._img_res:setVisible(true)
a._bt_ok:setTouchEnabled(true)
g.util:shader(a._bt_ok,0,true)
a._lb_cost_num:setText(a._proxy:getCurrentResetGold())
end
end
function createTabEvent(a)
local b={}
b["Button_yes"]=function()a:reset()end
return b
end
function createTabSound(a)
local b={}
b["Button_yes"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function reset(a)
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,a._proxy:getCurrentResetGold(),true)then
return
end
a._proxy:reset(function()
a:close()
sendNotification(g.noteConst.NOTE_STAR_RESET)
end)
end
function getName(a)return g.panelNameConst.decomposeStarSoul end end)
_R("game/modules/starSoul/formation/StarSoulFormationCell",function(...) module(...,_SU"BaseListViewCell",_PS)
StarSoulSkillIcon=_RM"starSoul.component.StarSoulSkillIcon"
StarSoulProxy=_RM"starSoul.StarSoulProxy"
SKILL_TYPE_PATH={"jsonUI/publicSource/icon/public_icon_zhudong.png","jsonUI/publicSource/icon/public_icon_beidong.png"}
function dispose(a)
a._item=nil
a._size=nil
a._proxy=nil
a._have_equiped=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_heroFormation_starSoul_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createTabEvent())
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_des=a._panel:getUIByName("Label_state")
a._img_icon_bg=a._panel:getUIByName("Image_frame")
a._img_equiped=a._panel:getUIByName("Image_3")
a._lb_unlock=a._panel:getUIByName("Label_stateChange")
a._img_type=a._panel:getUIByName("Image_type")
a._btn_equip=a._panel:getUIByName("Button_add")
a._icon=nil
a._proxy=StarSoulProxy:ins()
end
function setData(a,b,c)
if b then
a._data=b["skill"]
end
a._index=c
a:updateCell()
end
function updateCell(a)
if not a._data then
return
end
if a._icon then
a._icon:dispose()
a._icon:removeFromParentAndCleanup(true)
end
local b=a._data["dbItem"]["id"]
local c=a._data["dbItem"]["skill_name"]
a._lb_name:setText(c)
local d=false
local e=a._data["dbItem"]["fashion_id"]
if(e and g.mainData.userdata.dress_info[e])then
d=true
end
if d then
a._lb_des:setText(a._data["dbItem"]["skill_des3"])
else
a._lb_des:setText(a._data["dbItem"]["skill_des"])
end
a._icon=StarSoulSkillIcon:new()
a._icon:setKillId(a._data["dbItem"]["id"])
a._img_icon_bg:addChild(a._icon)
if a._data.status==1 then
g.util:shader(a._btn_equip,0,true)
a._btn_equip:setTouchEnabled(true)
a._icon:setGray()
else
g.util:shader(a._btn_equip,1,true)
a._btn_equip:setTouchEnabled(false)
a._icon:setGray(true)
end
local f=g.databaseManager.starSoulPageInfoReader:getRowById(a._data.dbItem["starSoul_page"])["page_name"]
a._lb_unlock:setText(string.format(lang("translate_1240"),f))
local h=a._data["dbItem"]["skill_type"]
local i=a._proxy:getEquipedSkill(h)
a._have_equiped=false
if i and i==b then
a._have_equiped=true
a._img_equiped:setVisible(true)
a._btn_equip:setTitleText(lang("ui_817"))
else
a._btn_equip:setTitleText(lang("ui_205"))
a._img_equiped:setVisible(false)
end
local j=SKILL_TYPE_PATH[h]
a._img_type:loadTexture(j)
end
function equipHandler(a)
if a._data.status==0 then
g.alertSuspend:showAlert(lang("translate_1175"))
elseif a._data.status==1 then
local b=function()
local b={}
b["index"]=a._index
b["is_equip"]=not a._have_equiped
sendNotification(g.noteConst.NOTE_STAR_SOUL_SKILL_EQUIPED,b)
end
if a._have_equiped then
a._proxy:takeOffSkill(a._data,b)
else
a._proxy:equipSkill(a._data,b)
end
end
end
function createTabEvent(a)
local b={}
b["Button_add"]=function()a:equipHandler()end
return b
end
_B(_M,"createTabSound",1917) end)
_R("game/modules/starSoul/formation/StarSoulFormationPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
StarSoulFormationCell=_RM"starSoul.formation.StarSoulFormationCell"
StarSoulProxy=_RM"starSoul.StarSoulProxy"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
TabButtonList=_RU"TabButtonList"
_proxy=nil
function dispose(a)
a._proxy=nil
a:removeNoter()
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
if a._effect_util then
a._effect_util:dispose()
end
a._effect_util=nil
a._type=nil
super.dispose(a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_STAR_SOUL_SKILL_EQUIPED,a.receiveEquiped,a)
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_STAR_SOUL_SKILL_EQUIPED,a)then
removeNotification(g.noteConst.NOTE_STAR_SOUL_SKILL_EQUIPED,a)
end
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=StarSoulProxy:ins()
a._type=1
a:dataReady()
end
_B(_M,"dataReady",2523)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_heroFormation_starSoul")
a:addWidget(a._panel)
a._btn_zhudong=a._panel:getUIByName("Button_zhudong")
a._btn_beidong=a._panel:getUIByName("Button_beidong")
a.tabButtons=TabButtonList:new()
local b={a._btn_zhudong,a._btn_beidong}
local c={}
c[a._btn_zhudong]=function()a:swithHanlder(1)end
c[a._btn_beidong]=function()a:swithHanlder(2)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setDefaultSelect(a._btn_zhudong)
a._list_view=a._panel:getUIByName("ListView_1")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,StarSoulFormationCell,195,5)
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a._panel)
end
function updateList(a)
local b=a._proxy:getStarSoulMapData(a._type)or{}
a._list_adapter:resetData(b)
end
_B(_M,"swithHanlder",1236)
function receiveEquiped(a,b)
if a._list_adapter then
local c=a._list_adapter:getCurrentScrollPercent()or 0
local d=a._proxy:getStarSoulMapData(a._type)or{}
a._list_adapter:resetData(d)
if b and b["data"]then
local e=b["data"]
local f=e["is_equip"]
a._list_adapter:jumpToPercent(c)
if f then
a._effect_util:playSucessEffect("zhuangbei",0)
end
end
end
end
function getName(a)return g.panelNameConst.starSoulFormationPanel end end)
_R("game/modules/starSoul/item/StarSoulPageItem",function(...) module(...,seeall("lib.Class"),_PS)status=nil
function ctor(a,...)super.ctor(a,...)a.status=0 end
_B(_M,"setData",576)
function setStatus(a,b)
if b then
a.status=b
end
end end)
_R("game/modules/starSoul/item/StarSoulPointItem",function(...) module(...,seeall("lib.Class"),_PS)status=nil level=nil
function ctor(a,...)
super.ctor(a,...)
a.status=0
a.level=0
end
_B(_M,"setData",576)
function setLevel(a,b)
if b then
a.level=b
end
end
function getLevel(a)return a.level end
function isLevelMax(a)return a.dbItem.level_max<=a.level end
function setStatus(a,b)
if b then
a.status=b
end
end end)
_A("game/modules/starSoul/item/StarSoulSkillItem","game/modules/starSoul/item/StarSoulPageItem")
