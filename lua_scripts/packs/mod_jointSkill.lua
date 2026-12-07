local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/jointSkill/JointSkillProxy",function(...) module(...,_SC"BaseProxy",_PS)
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.rank_limit=g.mainData.userdata.currentConfig["jointskill_number"]
end
function essentialData(a)return{g.mainData.jointSkillData}end
function getIconData(a)
local b=g.databaseManager.jointSkillInfoReader:getAllIds()
local c={}
for d,e in ipairs(b)do
c[d]=g.mainData.jointSkillData.jointSkillMap[e]
end
a:iconDataSort(c)
local f={}
for h,i in ipairs(c)do
table.insert(f,i.dbItem.id)
end
return f
end
function iconDataSort(a,b)
table.sort(b,function(a,b)
if a.dbItem.country~=b.dbItem.country then
local c=g.mainData.heroFormationData:getCountryByFormation()
local d=a.dbItem.country==c
local e=b.dbItem.country==c
if d==true and e==false then
return true
elseif d==false and e==true then
return false
else
return a.dbItem.country<b.dbItem.country
end
end
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.dbItem.id~=b.dbItem.id then
return a.dbItem.id<b.dbItem.id
end
end)
end
function getJointSkillDataById(a,b)return g.mainData.jointSkillData.jointSkillMap[b]end
function getRebornReward(a,b)
local c={}
local d=a:getJointSkillExpReward(b)
c=a:combineMap(d,c)
local e={}
local f=0
local h=b["dbItem"]["progress_item_cost"]
local i=b["dbItem"]["progress_item_cost_number"]
local j=b["dbItem"]["hejiji_progress_cost"]
local k=b.progress_rank*a.rank_limit[2]+b.progress_level
for l=1,k do
local m=h[l]or{}
local n=i[l]or 0
for o,p in pairs(m)do
if n[o]>0 then
e[p]=(e[p]or 0)+n[o]
end
end
f=f+j[l]
end
c=a:combineMap(e,c)
local q={}
for r,s in pairs(c)do
table.insert(q,{g.priceTypeConst.ITEM,r,s})
end
if f>0 then
table.insert(q,{g.priceTypeConst.COPPER,0,f})
end
return q
end
function getJointSkillExpReward(a,b)
local c=a:getJointSkillExpGoods(b)
local d={}
local e=b.reinforce_exp
for f,g in ipairs(c)do
local h=math.floor(e/g["enhance_provide_exp"])
e=e%g["enhance_provide_exp"]
if h>0 then
d[g.id]=h
end
end
return d
end
_B(_M,"getJointSkillExpGoods",6256,"combineMap",4814)
function reborn(a,b,c,d)
g.network:sendMsg("jointSkill.reset",function(e,f)a:onReborn(e,f,c,b,d)end,{b.dbItem.id})
end
function onReborn(a,b,c,d,e,f)
if next(b)then
local h=e.dbItem.hejiji_renascence_cost[1][1]
local i=e.dbItem.hejiji_renascence_cost[1][3]
g.spendManager:spendByInfo(h,i)
g.rewardManager:addRewardsByFixTb(f,false)
e:reborn()
if d then d()end
end
end
function level_scene(a,b)
g.network:sendMsg("jointSkill.leave",function(c,d)a:onLevel(c,d,b)end,{b})
end
function onLevel(a,b,c,d)
if b=="ok"then
g.mainData.jointSkillData.current_skill_id=d
end
end end)
_R("game/modules/jointSkill/JointSkillScene",function(...) module(...,_SU"BaseScene",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
JointSkillProxy=_RM"jointSkill.JointSkillProxy"
JointSkillLeftCell=_RM"jointSkill.component.JointSkillLeftCell"
JointSkillBigIcon=_RM"jointSkill.icon.JointSkillBigIcon"
JointSkillInfoMainAttrDetailCell=_RM"jointSkill.component.attr.JointSkillInfoMainAttrDetailCell"
JointSkillInfoMainItemSkill=_RM"jointSkill.component.attr.JointSkillInfoMainItemSkill"
JointSkillInfoMainItemGift=_RM"jointSkill.component.attr.JointSkillInfoMainItemGift"
JointSkillInfoMainNameDes=_RM"jointSkill.component.attr.JointSkillInfoMainNameDes"
JointSkillUtil=_RM"jointSkill.JointSkillUtil"
function dispose(a)
a.proxy:level_scene(a.currentData.dbItem.id)
a:removeNoter()
a:removeItem()
a.proxy=nil
if a._big_icon then
a._big_icon:dispose()
a._big_icon:removeFromParentAndCleanup(true)
a._big_icon=nil
end
super.dispose(a)
g.util:reload_scripts_dir(g.scriptPath,"/game/modules/jointSkill")
end
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=JointSkillProxy:ins()
a.select_index=JointSkillUtil:getSelectIndexByHitd(b,a.proxy:getIconData())
end
_B(_M,"enterShow",2989)
function addNoter(a)
regNotification(g.noteConst.NOTE_JOINTSKILL_ICON_SELECTED,a.select_item,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_JOINTSKILL_ICON_SELECTED,a)then
removeNotification(g.noteConst.NOTE_JOINTSKILL_ICON_SELECTED,a)
end
if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
end
_B(_M,"loadEffect",2,"unloadEffect",2,"dataReady",4153)
function _initListView(a)
a._listViewLeftAdapter=ListViewWithBaseCellAdapter:new()
a._listViewLeftAdapter:regUI(a.listview_left,JointSkillLeftCell,140,0,0,125,0)
a._listViewLeftAdapter:regScorllViewEventCb(a.cellArrow,a)
end
_B(_M,"cellArrow",5557)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_main")
a:addWidget(a.panel)
a.listview_left=a.panel:getUIByName("ListView_hetiji")
a.listView=a.panel:getUIByName("ListView_bgRight")
a.img_up=a.panel:getUIByName("Image_up")
a.img_down=a.panel:getUIByName("Image_down")
a.bt_reinforce=a.panel:getUIByName("Button_qianghua")
a.img_qianghua_red=a.panel:getUIByName("Image_qiangha_red")
a.panel_bg=a.panel:getUIByName("Panel_effect_down")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
end
function createTabEvent(a)
local b={}
b["Button_exit"]=function()g.moduleManager.backScene()end
b["Button_explain"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,56)end
b["Button_qianghua"]=function()g.moduleManager.open(g.panelNameConst.jointSkillExtPanel,{item=a.currentData,["itemList"]=a:getItemList()})end
b["Button_chongsheng"]=function()a:reborn()end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_qianghua"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chongsheng"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getItemList(a)
local b={}
for c,d in ipairs(a.proxy:getIconData())do
local e=a.proxy:getJointSkillDataById(d)
table.insert(b,e)
end
return b
end
function select_item(a,b)
a.select_index=a._listViewLeftAdapter:getSelectedIndex()
a.currentData=b.data
if a._big_icon then
a._big_icon:dispose()
a._big_icon:removeFromParentAndCleanup(true)
a._big_icon=nil
end
a._big_icon=JointSkillBigIcon:new()
a._big_icon:setPosition(ccp(-568,-320))
a.panel_bg:addChild(a._big_icon)
a._big_icon:setData(a.currentData["dbItem"])
a:showInfo(a.currentData)
a:updateRedStatus()
end
function showInfo(a,b)
a:removeItem()
a.jointSkillInfoMainNameDes=JointSkillInfoMainNameDes:new()
a.jointSkillInfoMainNameDes:setItem(b)
a.listView:pushBackCustomItem(a.jointSkillInfoMainNameDes)
a.item_attr=JointSkillInfoMainAttrDetailCell:new()
a.item_attr:setData(b.attr_show_map)
a.listView:pushBackCustomItem(a.item_attr)
a.item_gift=JointSkillInfoMainItemGift:new()
a.item_gift:setItem(b)
a.listView:pushBackCustomItem(a.item_gift)
a.item_skill=JointSkillInfoMainItemSkill:new()
a.item_skill:setItem(b)
a.listView:pushBackCustomItem(a.item_skill)
end
_B(_M,"removeItem",1305)
function _update(a)
a._listViewLeftAdapter:resetData(a.proxy:getIconData())
local b=a.select_index
a._listViewLeftAdapter:selectedIndex(b)
end
function reborn(a)
if not(a.currentData.reinforce_exp>0)then g.alertSuspend:showAlert(lang("translate_1741"))return end
local b=a.proxy:getRebornReward(a.currentData)
local c=a.currentData.dbItem.hejiji_renascence_cost[1][1]
local d=a.currentData.dbItem.hejiji_renascence_cost[1][3]
local e=function()
local e=function()
a:_update()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
FormationTipUtil:showFcTip()
end
if not g.spendManager:checkIsEnoughByInfo(c,d,true)then return end
a.proxy:reborn(a.currentData,e,b)
end
local f={hasMoney={type=c,price=d}}
g.moduleManager.open(g.panelNameConst.getJointSkillRewardTip,{b,e,f})
end
function updateRedStatus(a)
if a.currentData then
a.img_qianghua_red:setVisible(a.currentData:checkRedPoint())
end
for b,c in ipairs(a._listViewLeftAdapter:getShowAllCell())do
c:setStatus()
end
end
_B(_M,"bagUpdate",808,"backScene",1751)
function getName(a)return g.sceneNameConst.jointSkillScene end end)
_R("game/modules/jointSkill/JointSkillUtil",function(...) module(...,seeall("lib.Class"),_PS)
function getAttr(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=g.mainData.userdata.currentConfig["jointskill_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=e["progress_attr"][j]
local l=g.databaseManager.jointSkillProgressData:getRowById(k)
local m=l["attr"]or{}
for n,o in pairs(m)do
a:_addValue(o[1],o[2],f)
end
local p=l["attrs_all"]or{}
for q,r in pairs(p)do
a:_addValue(r[1],r[2],f)
end
end
local s={}
for t,u in pairs(f)do
f[t]=math.floor(u)
local v={}
v[1]=t
v[2]=math.floor(u)
table.insert(s,v)
end
local w=function(a,b)
return a[1]<=b[1]
end
table.sort(s,w)
return s,f
end
_B(_M,"_addValue",2891)
function isJointSkillCanLevelUp(a,b)
if not b.isActivate then
if b:zhuOnFormation()then
if not b:checkHasOtherHero()then
return false,"no_activate_fu"
end
else
return false,"no_activate_zhu"
end
end
local c,d,e=b:getReinforceExp()
if(c>=b:getReinforceMax())then
return false,"level_limit"
end
local f=true
local h=e-d
local i=0
for j=1,4 do
local k=b.dbItem.goup_item[j]
local l=g.mainData.bagData:getNumByTempId(k)
if l~=0 then
f=false
end
local m=g.itemFactory:getRecord(k)
i=i+m["enhance_provide_exp"]*l
end
if(h>i)then
if f then
return false,"no_item"
else
return true,"no_red"
end
end
return true
end
function isJointSkillCanProgress(a,b,c)
if not b.isActivate then
if b:zhuOnFormation()then
if not b:checkHasOtherHero()then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2213"),b.dbItem["hero_name"][2]))
end
return false
end
else
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2214"),b.dbItem["hero_name"][1]))
end
return false
end
end
print("item.isActivate == ",b.isActivate)
if b:isProgressMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_2191"))
end
return false
end
local d,e=a:getIsCanUpgrade(b)
if d==false then
if(c)then
g.alertSuspend:showAlert(e)
end
return false
end
local f=g.mainData.userdata.currentConfig["jointskill_number"]
local h=b.progress_rank*f[2]+b.progress_level+1
local i=b["dbItem"]["hejiji_progress_cost"][h]
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,i or 0,c)then
return false
end
local j=b["dbItem"]["progress_item_cost"]
if j and j[h]then
local k=b["dbItem"]["progress_item_cost_number"]
for l,m in ipairs(j[h])do
local n=k[h][l]
if n>0 then
if n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
end
end
return true
end
function getIsCanUpgrade(a,b,c)
if not b.isActivate then
return false,lang("translate_2192")
end
local d=b["dbItem"]["progress_need_lv"][b.progress_rank+1]
if b.reinforce_level<d then
return false,string.format(lang("translate_1035"),d)
end
if b:isProgressMax()then
return false,lang("translate_2193")
end
return true
end
function checkNiangHua(a,b,c)
if c==1 then
return a:checkZhuJiangNH(b)
else
return false
end
end
function getZhuJiangHeroInfo(a,b)
for c,d in ipairs(g.mainData.heroFormationData:getAllHeroInfo())do
if d.htid==b["hero_id"][1]then
return d
end
for e,f in ipairs(b["other_ids"])do
if f==d.htid then
return d
end
end
end
end
function checkZhuJiangNH(a,b)
for c,d in ipairs(g.mainData.heroFormationData:getAllHeroInfo())do
if d.htid==b["hero_id"][1]then
if d.dress_id>0 and(not d.isProtagonist)then
return true,d.dress_id
end
end
for e,f in ipairs(b["other_ids"])do
if f==d.htid then
if d.dress_id>0 and(not d.isProtagonist)then
return true,d.dress_id
end
end
end
end
return false
end
function checkFujiangNH(a,b)
for c,d in ipairs(g.mainData.heroFormationData:getAllHeroInfo())do
if d.record.prototype==b and d.dress_id>0 and(not d.isProtagonist)then
return true,d.dress_id
end
end
for e,f in ipairs(g.mainData.heroFormationData:getAllPartnerHeroInfo())do
if f.record.prototype==b and f.dress_id>0 and(not f.isProtagonist)then
return true,f.dress_id
end
end
for h,i in ipairs(g.mainData.heroFormationData:getAllBuddyHeroInfo())do
if i.record.prototype==b and i.dress_id>0 and(not i.isProtagonist)then
return true,i.dress_id
end
end
return false
end
function getSelectIndexByHitd(a,b,c)
if not b then
local d=g.mainData.jointSkillData.current_skill_id
if d then
for e,f in ipairs(c)do
if f==d then
return e
end
end
else
return 1
end
end
for h,i in ipairs(c)do
local j=g.databaseManager.jointSkillInfoReader:getRowById(i)
if j["hero_id"][1]==b then
return h
end
for k,l in ipairs(j["other_ids"])do
if l==b then
return h
end
end
end
end
function getProgressAllAttrDes(a,b)
local c=g.databaseManager.jointSkillProgressData:getRowById(b)
local d=c["attrs_all"]or{}
if#d>0 then
return d
end
return nil
end end)
_R("game/modules/jointSkill/component/JointSkillLeftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png"
}
_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_icon_cell")
a.img_choose=a.panel:getUIByName("Image_select")
a.img_red=a.panel:getUIByName("Image_red")
a.img_slot=a.panel:getUIByName("Image_slot")
a.lb_name=a.panel:getUIByName("Label_name")
a.img_red_tips=a.panel:getUIByName("Image_red_tips")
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
a._data=g.mainData.jointSkillData.jointSkillMap[b]
a:setStatus()
end
function setStatus(a,b)
a._iconSize=100
local c=ccc3(g.qualityColourConst.getColourByQualityId(a._data.dbItem.quality))
a.lb_name:setText(a._data.dbItem.name)
a.lb_name:setColor(c)
a.frame:loadTexture(ColorMap[a._data.dbItem.quality])
a.icon:loadTexture(string.format("%sskill/%s.png",g.resPathConst.Icon,a._data.dbItem.small_pic))
a.frame:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setScale(0.8)
if a._data.isActivate==true then
g.util:shader(a.img_slot,0,true)
else
g.util:shader(a.img_slot,1,true)
end
a.img_red_tips:setVisible(a:checkRebornRedPoint())
a.img_red:setVisible(a:checkRedPoint())
end
function checkRebornRedPoint(a,b,...)
if not a._data.isActivate and(a._data.reinforce_exp>0)then
return true
end
return false
end
_B(_M,"checkRedPoint",651)
function setSelected(a)
a.img_choose:setVisible(true)
sendNotification(g.noteConst.NOTE_JOINTSKILL_ICON_SELECTED,a._data)
end
_B(_M,"cancelSelected",611,"dispose",954) end)
_R("game/modules/jointSkill/component/attr/JointSkillInfoMainAttrDetailCell",function(...) module(...,_SM"jointSkill.ext.component.attr.JointSkillAttrDetailCell",_PS)
function init(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_attr")
a.panel_title=a.panel:getUIByName("Panel_attr_title")
a:addChild(a.panel)
end
_B(_M,"setData",7643) end)
_R("game/modules/jointSkill/component/attr/JointSkillInfoMainItemGift",function(...) module(...,_SM"jointSkill.ext.component.attr.JointSkillItemGift",_PS)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end end)
_R("game/modules/jointSkill/component/attr/JointSkillInfoMainItemSkill",function(...) module(...,_SM"jointSkill.ext.component.attr.JointSkillInfoItemSkill",_PS)
JointSkillInfoMainItemSkillItem=_RM"jointSkill.component.attr.JointSkillInfoMainItemSkillItem"
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_skill")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
a.class=JointSkillInfoMainItemSkillItem
end end)
_R("game/modules/jointSkill/component/attr/JointSkillInfoMainItemSkillItem",function(...) module(...,_SM"jointSkill.ext.component.attr.JointSkillInfoItemSkillItem",_PS)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_skill_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.label_name=a.panel:getUIByName("Label_name")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.image_skill=a.panel:getUIByName("Image_skill")
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_attr"..b]:setText(" ")
end
end
function _creatLabelDes(a,b)
local c=200
local d,e=g.richTextUtil:hypertextToTable(b)
local f=g.richTextUtil:createRichTextFromTable(d,CCSize(c,0),e)
f:setAnchorPoint(ccp(0,0))
return f
end end)
_R("game/modules/jointSkill/component/attr/JointSkillInfoMainNameDes",function(...) module(...,_SM"jointSkill.ext.component.attr.JointSkillNameDes",_PS)
function init(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_des")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_progress=a.panel:getUIByName("Label_progress")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end end)
_R("game/modules/jointSkill/ext/JointSkillExtPanel",function(...) module(...,_SU"BasePanel",_PS)
JointSkillExtProxy=_RM"jointSkill.ext.JointSkillExtProxy"
JointSkillUtil=_RM"jointSkill.JointSkillUtil"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
UIEffectUtil=_RU"UIEffectUtil"
TabButtonList=_RU"TabButtonList"
CircularQueue=require("lib.CircularQueue")
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
JointSkillBigIcon2=_RM"jointSkill.icon.JointSkillBigIcon2"
JointSkillInfoUIAdapter=_RM"jointSkill.ext.component.JointSkillInfoUIAdapter"
JointSkillStrengthUIAdapter=_RM"jointSkill.ext.component.JointSkillStrengthUIAdapter"
JointSkillAdvanceUIAdapter=_RM"jointSkill.ext.component.JointSkillAdvanceUIAdapter"
TYPE_DEFAULT=0
PAGE_INFO=1
PAGE_STRENGTH=2
PAGE_ADVANCE=3
page=nil
currentAdapterClass=nil
adapterInsMap=nil
adapterMap={}
adapterMap[PAGE_INFO]=JointSkillInfoUIAdapter
adapterMap[PAGE_STRENGTH]=JointSkillStrengthUIAdapter
adapterMap[PAGE_ADVANCE]=JointSkillAdvanceUIAdapter
resourcesUIMap={}
resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
function clear(a)
a._is_play_effect=nil
if not tolua.isnull(a._big_icon)then
a._big_icon:dispose()
a._big_icon:removeFromParentAndCleanup(true)
a._big_icon=nil
end
if a._icon_armature then
a._icon_armature:dispose()
a._icon_armature:removeFromParentAndCleanup(true)
a._icon_armature=nil
end
a:removeNoter()
a:removeRes()
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
a.currentAdapterClass=nil
a.uiAdapter=nil
for b,c in pairs(a.adapterInsMap)do
c:dispose()
end
a.adapterInsMap=nil
if a._effect_util then
a._effect_util:dispose()
a._effect_util=nil
end
a.jointSkillExtProxy=nil
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._resourcesUI=nil
a.adapterInsMap={}
a.page=1
a.item=c["item"]
a.type=c["type"]or TYPE_DEFAULT
a:initQueue(c["itemList"])
a.jointSkillExtProxy=JointSkillExtProxy:ins()
a.jointSkillExtProxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",3664,"addResourceUI",4650,"addNoter",1429,"removeNoter",841)
function loadRes(a)
g.assetManager:loadRes("common/wujiangshengji_shengji_down")
g.assetManager:loadRes("common/wujiangshengji_shengji_up")
g.assetManager:loadRes("heroStar/tishidianliang")
g.assetManager:loadRes("common/UI_renwushengjinTX_xingxing")
end
function removeRes(a)
g.assetManager:removeRes("common/wujiangshengji_shengji_down")
g.assetManager:removeRes("common/wujiangshengji_shengji_up")
g.assetManager:removeRes("heroStar/tishidianliang")
g.assetManager:removeRes("common/UI_renwushengjinTX_xingxing")
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_in")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_bg=a.panel:getUIByName("Panel_halidom")
a.image_level_redpoint=a.panel:getUIByName("Image_level_redpoint")
a.image_jinjie_redpoint=a.panel:getUIByName("Image_jinjie_redpoint")
a.bt_left=a.panel:getUIByName("Button_left")
a.bt_right=a.panel:getUIByName("Button_right")
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
a._big_icon=JointSkillBigIcon2:new()
a._big_icon:setPosition(ccp(-250,-250))
a.panel_bg:addChild(a._big_icon)
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_left"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
b["Button_right"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
return b
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_left"]=function()a:leftHandler()end
b["Button_right"]=function()a:rightHandler()end
return b
end
function leftHandler(a)
if a._is_play_effect then
return
end
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["pre"]
a:touchChangeJointSkill()
end
end
function rightHandler(a)
if a._is_play_effect then
return
end
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["next"]
a:touchChangeJointSkill()
end
end
function touchChangeJointSkill(a)
a.item=a.queue.currentItem["value"]
a:setItem()
if(a.uiAdapter)then
a.uiAdapter:update(a.item)
end
a:setTabBtnListVisible()
end
function setTabBtnListVisible(a)
a.tabButtons:resetBtnVisible()
local b={}
if(next(b))then
a.tabButtons:setBtnVisible(b)
end
end
function setItem(a)a:update_name()a:updateRedPoint()end
function update_name(a)a._big_icon:setData(a.item["dbItem"])end
_B(_M,"setPage",2913)
function initTabButtons(a,b)
local c=a.panel:getUIByName("Button_information")
local d=a.panel:getUIByName("Button_levelUp")
local e=a.panel:getUIByName("Button_jinJie")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local f={c,d,e}
a.btnList=f
local g={}
g[c]=function()a:_tabBtnsHandler(1)end
g[d]=function()a:_tabBtnsHandler(2)end
g[e]=function()a:_tabBtnsHandler(3)end
a.tabButtons:setButtons(g)
a.tabButtons:setDefaultSelect(f[b])
a.tabButtons:setBtnList(f)
a:setTabBtnListVisible()
end
_B(_M,"_tabBtnsHandler",1503)
function showUIAdapter(a,b)
local c=adapterMap[b]
if(a.uiAdapter)then
a.uiAdapter.panel:setVisible(false)
end
a.currentAdapterClass=c
a.currentAdapterPage=b
a.uiAdapter=a:getUIAdapter(b)
if a.currentAdapterPage==PAGE_ADVANCE then
a._big_icon:setVisible(false)
else
a._big_icon:setVisible(true)
end
end
function getUIAdapter(a,b)
local c=a.adapterInsMap[b]
if(c==nil)then
local d=adapterMap[b]
c=d:new()
a.adapterInsMap[b]=c
a.panel:addChild(c.panel)
c:setItem(a.item)
c.jointSkillExtPanel=a
else
c:update(a.item)
end
c.panel:setVisible(true)
return c
end
_B(_M,"closeHandler",1210,"initQueue",4117,"bagUpdate",188)
function updateRedPoint(a)
a.image_level_redpoint:setVisible(false)
a.image_jinjie_redpoint:setVisible(false)
if(not a.item.isActivate)then
return
end
local b,c=JointSkillUtil:isJointSkillCanLevelUp(a.item)
if c=="no_red"then
b=false
end
a.image_level_redpoint:setVisible(b)
local d=JointSkillUtil:isJointSkillCanProgress(a.item)
a.image_jinjie_redpoint:setVisible(d)
end
_B(_M,"onLevelUp",2785)
function playLvUpEffect(a,b,c)
local d=function()
if a._effect_util then
local d=function()FormationTipUtil:showFcTip()end
local e=nil
if b>0 then
a._effect_util:playSucessEffect("shengji",b,c,d,nil,nil,e)
else
a._effect_util:playSucessEffect("shengji",b)
end
end
end
d()
end
_B(_M,"updateJointSkillAdvanceView",191)
function getName(a)return g.panelNameConst.jointSkillExtPanel end end)
_R("game/modules/jointSkill/ext/JointSkillExtProxy",function(...) module(...,_SC"BaseProxy",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
JointSkillUtil=_RM"jointSkill.JointSkillUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.jointSkillData}end
function reinforceJointSkill(a,b,c,d)
if JointSkillUtil:isJointSkillCanLevelUp(b)==false then
return false
end
g.network:sendMsg("jointSkill.levelUp",function(c,e)a:onReinforceJointSkill(c,e,b,d)end,{b.dbItem.id,c})
end
function onReinforceJointSkill(a,b,c,d,e)
local f=b["exp"]
local g=b["level"]
d:setReinforceLevel(g,f)
if e then
e(b)
end
end
function progressJointSkill(a,b,c,d)
if JointSkillUtil:isJointSkillCanProgress(b,true)==false then
return false
end
g.network:sendMsg("jointSkill.upgrade",function(e,f)
a:onProgressJointSkill(e,f,b,c,d)
end,{b.dbItem.id})
return true
end
function onProgressJointSkill(a,b,c,d,e,f)
if(b=="ok")then
g.mainData.userdata:delCopper(e)
d:progressRankLevelUp()
if(f)then
f()
end
end
end end)
_R("game/modules/jointSkill/ext/component/JointSkillAdvanceAttrs",function(...) module(...,_SU"BaseUI",_PS)
JointSkillAdvanceCell=_RM"jointSkill.ext.component.JointSkillAdvanceCell"
CELL_WIDTH=400
CELL_HEIGHT=30
_B(_M,"createInstance",199,"ctor",3020)
function createAttrsUI(a)
for b=a.cell_num,1,-1 do
a["cell"..b]=JointSkillAdvanceCell:new()
a:addChild(a["cell"..b])
a["cell"..b]:setPositionY((a.cell_num-b)*CELL_HEIGHT)
end
a:setSize(CCSize(CELL_WIDTH,CELL_HEIGHT*a.cell_num))
end
_B(_M,"dispose",115) end)
_R("game/modules/jointSkill/ext/component/JointSkillAdvanceCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_advance_attr")
a.lb_attrName=a.panel:getUIByName("Label_attrName")
a.lb_attr=a.panel:getUIByName("Label_attr")
a.lb_attrAfter=a.panel:getUIByName("Label_attrAfter")
a.img_point=a.panel:getUIByName("Image_point")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2) end)
_A("game/modules/jointSkill/ext/component/JointSkillAdvanceSlot","game/modules/bingfu/ext/component/BingFuAdvanceSlot")
_R("game/modules/jointSkill/ext/component/JointSkillAdvanceUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
JointSkillExtProxy=_RM"jointSkill.ext.JointSkillExtProxy"
JointSkillAdvanceSlot=_RM"jointSkill.ext.component.JointSkillAdvanceSlot"
JointSkillAdvanceAttrs=_RM"jointSkill.ext.component.JointSkillAdvanceAttrs"
JointSkillUtil=_RM"jointSkill.JointSkillUtil"
JointSkillIcon=_RM"jointSkill.icon.JointSkillIcon"
function dispose(a)
a:removeNote()
a.panel:removeFromParentAndCleanup(true)
a.proxy=nil
a.select_level=nil
a.item=nil
super.dispose(a)
end
function ctor(a)
a.proxy=JointSkillExtProxy:ins()
a.rank_limit=g.mainData.userdata.currentConfig["jointskill_number"]
a:initLayout()
a:regNote()
end
_B(_M,"regNote",1430,"removeNote",841)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_advance")
a.panel_tip=a.panel:getUIByName("Panel_3")
a.panel_attrs=a.panel:getUIByName("Panel_10")
a.lb_name1=a.panel:getUIByName("Label_name1")
a.lb_name2=a.panel:getUIByName("Label_name2")
a.lb_num1=a.panel:getUIByName("Label_num1")
a.lb_num2=a.panel:getUIByName("Label_num2")
a.lb_full=a.panel:getUIByName("Label_full")
a.img_gift=a.panel:getUIByName("Image_giftUnlock")
a.lb_cost=a.panel:getUIByName("Label_wasteValue")
a.img_cost=a.panel:getUIByName("Image_silver")
a.lb_waste=a.panel:getUIByName("Label_waste")
a.img_point=a.panel:getUIByName("Image_point")
a.lb_require=a.panel:getUIByName("Label_condition")
a.bt_progress=a.panel:getUIByName("Button_progress")
a.lb_level_before=a.panel:getUIByName("Label_progressLevel_now")
a.lb_level_after=a.panel:getUIByName("Label_progressLevel_next")
a.img_frame1=a.panel:getUIByName("Image_frame1")
a.img_frame2=a.panel:getUIByName("Image_frame2")
a.img_skill_name=a.panel:getUIByName("Image_small_skill_name")
a.lb_gift_desc=a.panel:getUIByName("Label_skillName_0")
a.lb_all_attr=a.panel:getUIByName("Label_all_attr")
a.lb_name1:setText(" ")
a.lb_num1:setText(" ")
a.lb_name2:setText(" ")
a.lb_num2:setText(" ")
a.lb_require:setText("")
g.util.addLabelStrokeHex(a.lb_waste,"5c3320")
g.util.addLabelStrokeHex(a.lb_cost,"5c3320")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
for b=1,6 do
a["img_up_jie"..b]=a.panel:getUIByName("Image_advance"..b)
a["img_up_jie"..b]:setTouchEnabled(true)
end
a:initSlot()
a:createTipArm()
end
function createTipArm(a)
a._icon_armature=CCArmature:create("tishidianliang")
a.panel:addNode(a._icon_armature)
local b=a._icon_armature:getAnimation()
b:setSpeedScale(0.5)
b:playWithIndex(0,-1,-1,1)
a._icon_armature:setVisible(false)
end
function updateSkillInfo(a)
a.img_skill_name:loadTexture(string.format("res/gameImage/skillName/%s.png",a.item.dbItem.name_icon))
end
function initSlot(a)
local b=JointSkillAdvanceSlot:new()
local c=a.panel:getUIByName("Image_frame1")
b:regUi(c)
a["slot_1"]=b
local d=JointSkillAdvanceSlot:new()
local e=a.panel:getUIByName("Image_frame2")
d:regUi(e)
a["slot_2"]=d
end
function createEventTable(a)
local b={}
b["Button_progress"]=function()a:onButtonProgress()end
b["Image_frame1"]=function()a:onTouchSlot1()end
b["Image_frame2"]=function()a:onTouchSlot2()end
for c=1,6 do
b["Image_advance"..c]=function()a:onPanelLevel(c)end
end
return b
end
_B(_M,"createTabSound",3607,"onTouchSlot1",2928,"onTouchSlot2",2929)
function onPanelLevel(a,b)
if a.item.progress_level>=b then
return
end
a.select_level=b
a:updateMaterials()
a:updateAttrValue()
a:updateTipInfo()
end
_B(_M,"clearCellAttrs",3923)
function createCellAttrs(a,b)
a:clearCellAttrs()
a.cell_attrs=JointSkillAdvanceAttrs:new(b)
a.panel_attrs:addChild(a.cell_attrs)
a.cell_attrs:setPositionY((a.panel_attrs:getSize().height-a.cell_attrs:getSize().height)/2)
end
_B(_M,"setItem",2858,"update",2858)
function updateValue(a)
if a.item:isProgressMax()then
a.lb_level_before:setText(lang("translate_2194"))
else
local b=lang("translate_2195")
a.lb_level_before:setText(string.format(b,a.item.progress_rank,a.item.progress_level))
local c,d=a.item:getNextProgressRankAndLevel()
a.is_level_up=d>a.item.progress_level
end
a.lb_level_after:setText("")
for e=1,6 do
if a.item.progress_level>=e then
g.util:shader(a["img_up_jie"..e],0,true)
else
g.util:shader(a["img_up_jie"..e],1,true)
end
end
a:updateTipInfo()
a:updateSkillInfo()
a:updateGift()
a:updateMaterials()
a:updateAttrValue()
end
function updateTipInfo(a)
if(a.item:isProgressMax())then a._icon_armature:setVisible(false)return end
local b=a["img_up_jie"..a.select_level]
local c,d=b:getPosition()
local e=b:getParent():convertToWorldSpace(ccp(c,d))
e=a.panel:convertToNodeSpace(e)
a._icon_armature:setPosition(e)
a._icon_armature:setVisible(true)
end
function updateMaterials(a)
a.lb_full:setVisible(false)
if(a.item:isProgressMax())then
a.lb_full:setVisible(true)
a.lb_cost:setVisible(false)
a.img_cost:setVisible(false)
a.img_frame1:setVisible(false)
a.img_frame2:setVisible(false)
a.lb_require:setVisible(false)
a.bt_progress:setVisible(false)
a.panel_tip:setVisible(false)
a["lb_num1"]:setText("")
a["lb_name1"]:setText("")
a["lb_num2"]:setText("")
a["lb_name2"]:setText("")
return
end
a.panel_tip:setVisible(true)
local b=a.item.progress_rank*a.rank_limit[2]+a.select_level
local c=a.item["dbItem"]["progress_item_cost"]
if c and c[b]then
local d=a.item["dbItem"]["progress_item_cost_number"]
local e=1
for f,h in ipairs(c[b])do
local i=d[b][f]
if i>0 then
a["item_id_"..e]=h
a["slot_"..e]:addContent(h)
a["slot_"..e]._ui:setVisible(true)
local j=g.mainData.bagData:getNumByTempId(h)
local k=ccc3(0xff,0xf8,0xd0)
if(j<i)then
k=ccc3(0xdc,0x37,0x37)
end
a["lb_num"..e]:setText(string.format("%s/%s",j,i))
a["lb_num"..e]:setColor(k)
a["lb_name"..e]:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,h))
a["lb_name"..e]:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,h))))
e=e+1
end
end
for l=e,2 do
a["img_frame"..l]:setVisible(false)
a["lb_num"..l]:setText("")
a["lb_name"..l]:setText("")
end
else
a.img_frame1:setVisible(false)
a.img_frame2:setVisible(false)
end
local m=a.item["dbItem"]["hejiji_progress_cost"][b]
if m and m>0 then
a.img_cost:setVisible(true)
a.lb_cost:setVisible(true)
a.lb_cost:setText(m)
else
a.img_cost:setVisible(false)
a.lb_cost:setVisible(false)
end
if a.select_level>a.item.progress_level+1 then
a.bt_progress:setVisible(false)
else
a.bt_progress:setVisible(true)
end
end
function updateAttrValue(a)
if a.item:isProgressMax()then
a.panel_attrs:setVisible(true)
a.lb_all_attr:setVisible(false)
a:updateAttrLayer()
else
local b,c=a.item:getNextProgressRankAndLevel()
local d,e=a.rank_limit[1],a.rank_limit[2]
if b>=d then
a.lb_level_after:setText(lang("translate_2196"))
elseif a.select_level==e then
a.lb_level_after:setText(string.format(lang("translate_2197"),a.item.progress_rank+1,0))
else
a.lb_level_after:setText(string.format(lang("translate_2197"),b,a.select_level))
end
a:updateAttrState()
end
end
function updateAttrState(a)
local b=a.item.progress_rank*a.rank_limit[2]+a.select_level
local c=JointSkillUtil:getProgressAllAttrDes(a.item.dbItem["progress_attr"][b])
if c then
a.panel_attrs:setVisible(false)
a.lb_all_attr:setVisible(true)
a:updateAllAttr(c)
else
a.panel_attrs:setVisible(true)
a.lb_all_attr:setVisible(false)
a:updateAttrLayer()
end
end
function updateAllAttr(a,b)
local c=""
for d,e in ipairs(b)do
local f=e[1]
local h=e[2]
local i=g.databaseManager.affixReader:getName(f)
local j=g.databaseManager.affixReader:getShowValue(f,h)
c=string.format(lang("translate_2198"),c,i,j)
end
a.lb_all_attr:setText(c)
end
function updateAttrLayer(a)
local b,c=JointSkillUtil:getAttr(a.item,a.item.progress_rank,a.item.progress_level)
a.attrMap_before=c
if(a.item:isProgressMax())then
local d=#b
a:createCellAttrs(d)
for e=1,d do
local f=a.cell_attrs["cell"..e]["lb_attrName"]
local h=a.cell_attrs["cell"..e]["lb_attr"]
local i=a.cell_attrs["cell"..e]["lb_attrAfter"]
local j=a.cell_attrs["cell"..e]["img_point"]
i:setVisible(false)
j:setVisible(false)
local k=b[e]
if k then
local l=k[1]
local m=k[2]
local n=g.databaseManager.affixReader:getName(l)
local o=g.databaseManager.affixReader:getShowValue(l,m)
f:setText(n)
h:setText(o)
else
f:setText("")
h:setText("")
end
end
return
end
local p=JointSkillUtil:getAttr(a.item,a.item.progress_rank,a.select_level)
a.attrMap_after=p
local q=#p
a:createCellAttrs(q)
for r=1,q do
local s=a.cell_attrs["cell"..r]["lb_attrName"]
local t=a.cell_attrs["cell"..r]["lb_attr"]
local u=a.cell_attrs["cell"..r]["lb_attrAfter"]
local v=a.cell_attrs["cell"..r]["img_point"]
u:setVisible(true)
v:setVisible(true)
local w=p[r]
if w then
local x=w[1]
local y=w[2]
local z=g.databaseManager.affixReader:getShowValue(x,y)
local A=g.databaseManager.affixReader:getName(x)
s:setText(A)
local B=c[x]
local C=0
if B then
C=g.databaseManager.affixReader:getShowValue(x,B)
t:setText(C)
else
t:setText("0")
end
u:setText(z)
else
s:setText("")
t:setText("")
u:setText("")
end
end
print("self.item.reinforce_level = ",a.item.reinforce_level)
print("progress_need_lv = ",a.item["dbItem"]["progress_need_lv"][a.item.progress_rank+1])
if a.item.reinforce_level>=a.item["dbItem"]["progress_need_lv"][a.item.progress_rank+1]then
a.lb_require:setColor(ccc3(0x2f,0xf1,0x35))
a.lb_require:setText("")
else
a.lb_require:setColor(ccc3(0xff,0x1e,0x1e))
a.lb_require:setText(string.format(lang("translate_1035"),a.item["dbItem"]["progress_need_lv"][a.item.progress_rank+1]))
end
end
function updateGift(a)
if(a.label_giftName==nil)then
a.label_giftName=Label:create()
a.label_giftName:setFontSize(22)
a.label_giftName:setAnchorPoint(ccp(0,0))
a.label_giftName:setPosition(ccp(75,-12))
a.img_gift:addChild(a.label_giftName)
end
if(a.item:isProgressMax())then
a.label_giftName:setText(" ")
return
end
local b=a.item.progress_rank+1
local c=a.item:getNextProgressGift(a.item.progress_rank)
local d=""
local e=""
if(c)then
local f=g.databaseManager.herogiftReader:getRowById(c)
a.img_gift:loadTexture("jsonUI/publicSource/word/public_word_tianfujiesuo.png")
e=string.format(lang("arm_8"),f["name"],b)
a.label_giftName:setText(e)
a.lb_gift_desc:setText(f["des"])
else
a.label_giftName:setText(" ")
a.lb_gift_desc:setText(" ")
end
end
_B(_M,"onBagChange",187)
function setCanOperate(a,b)a.bt_progress:setTouchEnabled(b)end
function onButtonProgress(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:setCanOperate(true)
a:updateValue()
end
local c=nil
if(a.is_level_up)then
c=function()
a.select_level=a.item.progress_level+1
a:playUpLevelEffect(b)
end
else
c=function()
a.select_level=a.item.progress_level+1
a.jointSkillExtPanel:updateJointSkillAdvanceView()
a:showAdvanceOkPanel()
b()
end
end
local d=a.item.progress_rank*a.rank_limit[2]+a.item.progress_level+1
local e=a.item["dbItem"]["hejiji_progress_cost"][d]
if a.proxy:progressJointSkill(a.item,e,c)then
a:setCanOperate(false)
end
end
function playUpLevelEffect(a,b)
local c=a.item.progress_level
local d=a["img_up_jie"..c]
local e="UI_renwushengjinTX_xingxing"
local f=8
AudioEngine.playEffectByID(540)
local g=UIEffectUtil:playArmatureOnce(e,nil,ccp(0,0),1,d,1)
local h=function()
FormationTipUtil:showFcTip()
a:setCanOperate(true)
if b then
b()
end
end
UIEffectUtil:delayDoCallback(d,f,h)
end
function showAdvanceOkPanel(a)
local b={}
b["item"]=a.item
b["attr_before"]=a.attrMap_before_temp
b["attr_after"]=a.attrMap_after_temp
b["callback"]=function()
if not a.item:isProgressMax()then
a:setCanOperate(true)
end
end
g.moduleManager.open(g.panelNameConst.jointSkillProgressOkPanel,b)
end end)
_R("game/modules/jointSkill/ext/component/JointSkillInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
JointSkillDetailInfoCell=_RM"jointSkill.ext.component.attr.JointSkillDetailInfoCell"
JointSkillItemGift=_RM"jointSkill.ext.component.attr.JointSkillItemGift"
JointSkillAttrDetailCell=_RM"jointSkill.ext.component.attr.JointSkillAttrDetailCell"
JointSkillInfoItemSkill=_RM"jointSkill.ext.component.attr.JointSkillInfoItemSkill"
JointSkillNameDes=_RM"jointSkill.ext.component.attr.JointSkillNameDes"
_B(_M,"ctor",152,"initLayout",3885)
function setItem(a,b)
a:removeItem()
a.jointSkillNameDes=JointSkillNameDes:new()
a.jointSkillNameDes:setItem(b)
a.listView:pushBackCustomItem(a.jointSkillNameDes)
a.item_attr=JointSkillAttrDetailCell:new()
a.item_attr:setData(b.attr_show_map)
a.listView:pushBackCustomItem(a.item_attr)
a.item_skill=JointSkillInfoItemSkill:new()
a.item_skill:setItem(b)
a.listView:pushBackCustomItem(a.item_skill)
a.item_gift=JointSkillItemGift:new()
a.item_gift:setItem(b)
a.listView:pushBackCustomItem(a.item_gift)
end
_B(_M,"setDbItem",592,"update",1346,"removeItem",1305,"dispose",1402) end)
_R("game/modules/jointSkill/ext/component/JointSkillProgressOkPanel",function(...) module(...,_SM"armRed.ArmToRedOkPanel",_PS)
JointSkillUtil=_RM"jointSkill.JointSkillUtil"
JointSkillBigIcon2=_RM"jointSkill.icon.JointSkillBigIcon2"
jinengjiesuoTX="common/jinengjiesuoTX"
function loadRes(a)super.loadRes(a)g.assetManager:loadRes(jinengjiesuoTX)end
function removeRes(a)super.removeRes(a)g.assetManager:removeRes(jinengjiesuoTX)end
function parseArgs(a,b)
a.item=b["item"]
a.callback=b["callback"]
a.attr_before=b["attr_before"]
a.attr_after=b["attr_after"]
end
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_jinjiesuccess"))
local b=a.item:getProgressGift()
if b then
a.haveGift=true
local c=g.databaseManager.herogiftReader:getRowById(b)
a.label_unlock:setText(c["name"])
a.label_des:setText(" ")
a.des=c["des"]
else
a.haveGift=false
a.panel_gift:setVisible(false)
end
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local d=a.item["progress_rank"]
local e=lang("translate_1577")
a.labelName1:setText(string.format(e,d-1))
a.labelName2:setText(string.format(e,d))
a.attr_add={}
for f=1,4 do
local h=a[string.format("label_attrName%s",f)]
local i=a[string.format("label_attrBefore%s",f)]
local j=a[string.format("label_attrAfter%s",f)]
local k=a[string.format("label_num%s",f)]
local l=a[string.format("image_point%s",f)]
local m=a[string.format("image_add%s",f)]
local n=a.attr_after[f]
if n then
local o=n[1]
local p=g.databaseManager.affixReader:getName(o)
local q=a.attr_before[o]or 0
local r=n[2]
h:setText(p)
i:setText(q)
j:setText(r)
k:setText(0)
a.attr_add[f]=r-q
l:setVisible(true)
m:setVisible(true)
else
h:setText("")
i:setText("")
j:setText("")
k:setText("")
l:setVisible(false)
m:setVisible(false)
end
end
end
function playEffect(a)
super.playEffect(a)
if a.haveGift then
local b=function()
UIEffectUtil:playArmature("tianfujiesuoTX","tianfujiesuoTX_changtai",ccp(167,90),0,a.panel_gift)
end
local c=function()
if(a.haveGift)then
AudioEngine.playEffectByID(411)
end
end
UIEffectUtil:playArmatureOnce("tianfujiesuoTX","tianfujiesuoTX_dongtai",ccp(167,90),241,a.panel_gift,nil,b,c)
end
end
function _creatImage(a)
local b=JointSkillUtil:getZhuJiangHeroInfo(a.item["dbItem"])
if b then
local c=LihuiSprite:new()
c:setId(b:getLihuiId())
return c
end
end
function addArmatureFirst(a)
local b=a:_creatArmture()
a.armature=b
b:setPosition(ccp(170,-100))
b:setScale(1.15)
a.panel_hero:addChild(b)
local c=function()
b:setVisible(false)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
b:runAction(CCSequence:create(d))
end
function addArmature(a)
local b=a:_creatImage()
b:setPosition(ccp(170,-50))
a.panel_hero:addChild(b)
b:setVisible(false)
local c=function()
b:setVisible(true)
b:setScale(0.52)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
d:addObject(CCScaleTo:create(8/60,2))
d:addObject(CCScaleTo:create(33/60,2.5))
d:addObject(CCScaleTo:create(6/60,1))
b:runAction(CCSequence:create(d))
end
_B(_M,"playSkillAction",7939)
function getName(a)return g.panelNameConst.jointSkillProgressOkPanel end
_B(_M,"close",2271) end)
_R("game/modules/jointSkill/ext/component/JointSkillStrengthAttrs",function(...) module(...,_SU"BaseUI",_PS)
JointSkillStrengthCell=_RM"jointSkill.ext.component.JointSkillStrengthCell"
CELL_WIDTH=400
CELL_HEIGHT=30
_B(_M,"createInstance",199,"ctor",3020)
function createAttrsUI(a)
for b=a.cell_num,1,-1 do
a["cell"..b]=JointSkillStrengthCell:new()
a:addChild(a["cell"..b])
a["cell"..b]:setPositionY((a.cell_num-b)*CELL_HEIGHT)
end
a:setSize(CCSize(CELL_WIDTH,CELL_HEIGHT*a.cell_num))
end
_B(_M,"dispose",115) end)
_R("game/modules/jointSkill/ext/component/JointSkillStrengthCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",2331)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_level_attr")
a.lb_attrName=a.panel:getUIByName("Label_attrName")
a.lb_attr=a.panel:getUIByName("Label_attr")
a.lb_attrAdd=a.panel:getUIByName("Label_attrAdd")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"dispose",2) end)
_R("game/modules/jointSkill/ext/component/JointSkillStrengthUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
JointSkillExtProxy=_RM"jointSkill.ext.JointSkillExtProxy"
UIEffectUtil=_RU"UIEffectUtil"
BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"
ProgressBarAdapter=_RU"progressBar.ProgressBarAdapter"
JointSkillStrengthAttrs=_RM"jointSkill.ext.component.JointSkillStrengthAttrs"
JointSkillUtil=_RM"jointSkill.JointSkillUtil"
_B(_M,"dispose",4686)
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=JointSkillExtProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",2362)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_level")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_level=a.panel:getUIByName("Label_level")
a.label_exp=a.panel:getUIByName("Label_exp")
a.bar=a.panel:getUIByName("ProgressBar_7")
a.panel_attrs=a.panel:getUIByName("Panel_attrs")
a.panel:getUIByName("Button_levelUpFive"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:getUIByName("Button_levelUp"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:getUIByName("Button_levelUpFive"):setTitleOffsetPosition(ccp(0,2))
a.panel:getUIByName("Button_levelUp"):setTitleOffsetPosition(ccp(0,2))
a.progressBarAdapter=ProgressBarAdapter:new()
a.progressBarAdapter:regUI({["label_level"]=a.label_level,["bar"]=a.bar,["label_per"]=a.label_exp})
local b=function(b)
if b and a.item:isReinforceLimit()then
a.label_exp:setText(lang("ui_4147"))
end
end
a.progressBarAdapter.callback=b
end
_B(_M,"initItem",7543)
function createEventTable(a)
local b={}
b["Button_levelUpFive"]=function()a:onButtonLvUp(5)end
b["Button_levelUp"]=function()a:onButtonLvUp(1)end
b["Image_exp1"]=function()a:onTouchSlot(1)end
b["Image_exp2"]=function()a:onTouchSlot(2)end
b["Image_exp3"]=function()a:onTouchSlot(3)end
b["Image_exp4"]=function()a:onTouchSlot(4)end
return b
end
function createTabSound(a)
local b={}
b["Button_levelUpFive"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_levelUp"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_exp1"]=58
b["Image_exp2"]=58
b["Image_exp3"]=58
b["Image_exp4"]=58
return b
end
function loadRes(a)g.assetManager:loadRes("common/wujiangshengji_bao")end
function removeRes(a)g.assetManager:removeRes("common/wujiangshengji_bao")end
_B(_M,"regNote",1430,"removeNote",841,"onBagChange",5202)
function checkJointSkillLevelUpRequest(a,b)
local c,d=JointSkillUtil:isJointSkillCanLevelUp(b)
if(d=="level_limit")then
g.alertSuspend:showAlert(lang("translate_745"))
elseif(d=="no_item")then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.itemList[1]})
elseif(d=="no_activate_zhu")then
g.alertSuspend:showAlert(string.format(lang("translate_2214"),b.dbItem["hero_name"][1]))
elseif(d=="no_activate_fu")then
g.alertSuspend:showAlert(string.format(lang("translate_2213"),b.dbItem["hero_name"][2]))
end
return c
end
function playEffect(a,b,c)
local d=a.panel:getUIByName("Image_bg3")
local e=false
for f,h in pairs(c)do
local i=a.itemSlot[tonumber(f)]
local j,k=i:getPositionX()+50,i:getPositionY()+50
local l=nil
if(e==false)then
l=b
e=true
end
UIEffectUtil:playArmatureOnce("wujiangshengji_bao",nil,ccp(40,40),1,i,2)
g.bezierGrainUtil:startMotion(d,"jsonUI/publicSource/icon/public_icon_bezier.png",10,0.5,0.01,ccp(j,k),ccp(-195,80),ccp(j-30,k+150),ccp(j-100,k+75),
0.7,0.1,nil,l)
AudioEngine.playEffectByID(404)
end
if(e==false)then
b()
end
end
function onButtonLvUp(a,b)
if(a.isBtnAvailable==true)then
if(a:checkJointSkillLevelUpRequest(a.item)==false)then
return
end
local c,d,e=a.item:getReinforceExp()
if d>=e then
b=0
end
local f=function(b)
a:onLvUp(b)
end
a.isBtnAvailable=false
a.proxy:reinforceJointSkill(a.item,b,f)
end
end
function onLvUp(a,b)
a.isBtnAvailable=true
local c=b["level"]-a.v1
local d=b["item"]
local e={}
local f=a.item:getReinforceExp()
local g=a.item:getReinforceAdd(f)
local h=a.item:getReinforceAdd(f-c)
for i,j in ipairs(a.item.showAttrMap)do
g[i][2]=g[i][2]-h[i][2]
table.insert(e,g[i])
end
local k=function()a.jointSkillExtPanel:onLevelUp(c,e)end
a:playEffect(k,d)
a:updateValue(true)
end
_B(_M,"onTouchSlot",4017)
function setItem(a,b)
a.item=b
a:setHistoryExpInfo()
a.itemList=a.item.dbItem.goup_item
a:initItem()
a:updateValue()
end
_B(_M,"clearCellAttrs",3923)
function createCellAttrs(a)
a:clearCellAttrs()
a.cell_attrs=JointSkillStrengthAttrs:new(#a.item["dbItem"]["base_ids"])
a.panel_attrs:addChild(a.cell_attrs)
a.cell_attrs:setPositionY((a.panel_attrs:getSize().height-a.cell_attrs:getSize().height)/2)
end
function update(a,b)
a.item=b
a.progressBarAdapter:removeTimer()
a:setHistoryExpInfo()
a:updateValue()
end
_B(_M,"setHistoryExpInfo",2204,"getHistoryExpInfo",1221)
function updateValue(a,b)
a:createCellAttrs()
if(b)then
local c,d,e=a:getHistoryExpInfo()
local f,h,i=a.item:getReinforceExp()
local j=a:getProgressExpMap(c,f)
local k={["lv"]=c,["exp"]=d,["total_exp"]=e}
local l={["lv"]=f,["exp"]=h,["total_exp"]=i}
a.progressBarAdapter:play(k,l,j)
a.label_exp:setText(string.format("%s/%s",h,i))
a:setHistoryExpInfo()
else
local m,n,o=a.item:getReinforceExp()
a.label_level:setText(m)
a.label_exp:setText(string.format("%s/%s",n,o))
a.bar:setPercent(n/o*100)
end
local p=nil
if not a.item:isReinforceLimit()then
p=a.item:getReinforceAdd(1)
else
a.label_exp:setText(lang("ui_4147"))
end
for q,r in ipairs(a.item.showAttrMap)do
local s=a.cell_attrs["cell"..q]["lb_attrName"]
local t=a.cell_attrs["cell"..q]["lb_attr"]
local u=a.cell_attrs["cell"..q]["lb_attrAdd"]
local v=g.databaseManager.affixReader:getName(r[1])
s:setText(string.format("%s:",v))
t:setText(r[2])
if p then
u:setText(string.format("+%s",p[q][2]))
else
u:setText(" ")
end
end
end
_B(_M,"getProgressExpMap",3966) end)
_R("game/modules/jointSkill/ext/component/attr/JointSkillAttrDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=45
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_in_attr")
a.panel_title=a.panel:getUIByName("Panel_attr_title")
a:addChild(a.panel)
end
_B(_M,"setData",7642)
function createLabel(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setPositionX(0)
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xf8,0xd0))
e:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(200,30))
f:addChild(d)
e:setPositionX(140)
f:addChild(e)
return f
end end)
_A("game/modules/jointSkill/ext/component/attr/JointSkillDetailInfoCell","game/modules/bingShu/component/attr/BingShuDetailInfoCell")
_R("game/modules/jointSkill/ext/component/attr/JointSkillInfoItemSkill",function(...) module(...,_SU"BaseUI",_PS)
JointSkillInfoItemSkillItem=_RM"jointSkill.ext.component.attr.JointSkillInfoItemSkillItem"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_in_skill")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
a.class=JointSkillInfoItemSkillItem
end
_B(_M,"createInstance",239,"setItem",2024)
function addSkillItem(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
for d,e in ipairs(b)do
local f=e["skill_id"]
local g=a.class:new()
local h=a.item.progress_rank
local i=e["require_progress"]
g:setSkillId(f,i,h)
g:setPosition(ccp(0,c))
c=c+g:getSize().height
a._container:addChild(g)
end
a.titlePanel:setPositionY(c)
local j=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+j))
end
_B(_M,"update",2) end)
_R("game/modules/jointSkill/ext/component/attr/JointSkillInfoItemSkillItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_in_skill_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.label_name=a.panel:getUIByName("Label_name")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.image_skill=a.panel:getUIByName("Image_skill")
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_attr"..b]:setText(" ")
end
end
function _creatLabelDes(a,b)
local c=300
local d,e=g.richTextUtil:hypertextToTable(b)
local f=g.richTextUtil:createRichTextFromTable(d,CCSize(c,0),e)
f:setAnchorPoint(ccp(0,0))
return f
end
function setSkillId(a,b,c,d)
a.record=g.databaseManager.skillReader:getRowById(b)
local e=ImageView:create()
e:ignoreContentAdaptWithSize(false)
e:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))
e:setSize(CCSize(80,80))
a.image_skill:addChild(e)
a.image_skill:loadTexture(string.format("gameImage/frame/frame_%s.png",a.record["quality"]or 1))
e:setAnchorPoint(ccp(0.5,0.5))
local f,h
if(d>=c)then
f=ccc3(0x2f,0xf1,0x35)
h="2ff135"
else
f=ccc3(0xff,0xf8,0xd0)
e:setOpacity(150)
h="fff8d0"
end
a.label_name:setColor(f)
a.label_des:setColor(f)
a.label_name2:setColor(f)
for i=1,4 do
a["label_attr"..i]:setColor(f)
end
if(d>=c)then
a.label_name:setText(string.format("%s",a.record["name"]))
a.label_name2:setText("")
else
a.label_name:setText(string.format("%s(",a.record["name"]))
a.label_name2:setText(string.format(lang("translate_2200"),c))
local j=a.label_name:getSize().width
a.label_name2:setPositionX(j+a.label_name:getPositionX())
end
local k=string.format("<tp=1,c=%s,fs=22,>%s@|",h,a:getSkillDes(a.record,1))
k="<>"..k
local l=a:_creatLabelDes(k)
a:addChild(l)
local m=a.label_name:getSize().height
local n=m+l:getTextHeight()
a:setSize(CCSize(a.panel:getSize().width,n+30))
a.label_des:setVisible(false)
l:setPosition(ccp(100,n-m))
a.label_name:setPositionY(n)
a.label_name2:setPositionY(n)
a.image_skill:setPositionY(n-30)
a.panel_attr:setVisible(false)
end
_B(_M,"createInstance",239,"getSkillValue",4143,"getSkillDes",6262) end)
_R("game/modules/jointSkill/ext/component/attr/JointSkillItemGift",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_in_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
function setItem(a,b)
a.gift_data=b:getGiftData()
a.progress_level=b.progress_rank
a.isActivate=b.isActivate
a:_initGift()
end
_B(_M,"_getColor",4515,"_getGiftNum",193,"_creatLabelName",4894,"_creatLabelDes",6129)
function _initGift(a)
a._container:removeAllChildrenWithCleanup(true)
local b=a.gift_data
local c=a.progress_level
local d=0
local e=195
local f=a:_getGiftNum()
if(f==0)then
local h=Label:create()
h:setColor(ccc3(0xec,0xd7,0xb7))
h:setFontSize(22)
h:setAnchorPoint(ccp(0.5,1))
a._container:addChild(h)
h:setText(lang("translate_2201"))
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
t=g.databaseManager.skillReader:getRowById(o)
end
local u=a:_creatLabelName(s,t["name"])
a._container:addChild(u)
local v=t.des or t["short_des"]
local w=string.format("<tp=1,c=%s,fs=22,>%s@|",r,v)
if(n>c)then
w=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_2202").." @|",n)..w
elseif n==0 and(not a.isActivate)then
w=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_2203").." @|")..w
end
w="<>"..w
local nameRight=20+(u.getContentSize and u:getContentSize().width or 140)
local colX=math.max(185,math.min(230,nameRight+10))
local x=a:_creatLabelDes(w,colX)
a._container:addChild(x)
d=d+math.max(x:getTextHeight(),28)+10
u:setPosition(ccp(18,d))
x:setPosition(ccp(colX,d))
end
d=d+3
a.titlePanel:setPositionY(d)
local y=10
a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+y))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/jointSkill/ext/component/attr/JointSkillNameDes",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_in_des")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_progress=a.panel:getUIByName("Label_progress")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setItem(a,b)
a.lb_level:setText(string.format(lang("translate_1789"),b.reinforce_level))
a.lb_progress:setText(string.format(lang("translate_2199"),b.progress_rank))
end end)
_R("game/modules/jointSkill/getRewardTip/GetJointSkillRewardTip",function(...) module(...,_SU"BasePanel",_PS)
DecomposeGainItemCell=_RM"decompose.getRewardTip.DecomposeGainItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",5589)
function init(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_reborn")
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
function getName(a)return g.panelNameConst.getJointSkillRewardTip end end)
_R("game/modules/jointSkill/icon/JointSkillBigIcon",function(...) module(...,_SU"BaseUI",_PS)
JointSkillUtil=_RM"jointSkill.JointSkillUtil"
_B(_M,"createInstance",239)
function dispose(a)
for b,c in ipairs(a.lihuiTb)do
c:dispose()
c:removeFromParentAndCleanup(true)
c=nil
end
a.lihuiTb=nil
super.dispose(a)
end
_B(_M,"ctor",3143,"createClippingNode",5123)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_spine_big")
a.img_left=a.panel:getUIByName("Image_big_zhujiang")
a.img_right=a.panel:getUIByName("Image_big_fujiang")
a.img_skill_name=a.panel:getUIByName("Image_big_skill_name")
a.lb_name1=a.panel:getUIByName("Label_name1")
a.lb_name2=a.panel:getUIByName("Label_name2")
a:addChild(a.panel)
end
function _initClipping(a)
a.left_node=a:createClippingNode("res/jsonUI/publicSource/bg/public_bg_zhujiang_out.png")
a.right_node=a:createClippingNode("res/jsonUI/publicSource/bg/public_bg_fujiang_out.png")
a.img_left:addNode(a.left_node)
a.img_right:addNode(a.right_node)
a.img_skill_name:loadTexture(string.format("res/gameImage/skillName/%s.png",a._data.name_icon))
for b=1,2 do
local c={
id=a._data.spine_id[b],
scale=a._data.scale[b],
offset=a._data.move[b]
}
local d=a._data.hero_id[b]
local e,f=JointSkillUtil:checkNiangHua(a._data,b)
if e then
local h=g.databaseManager.heroDressReader:getRowById(f)
c["id"]=h["lh_id"]
c["scale"]=a._data.scale_nh[b]
c["offset"]=a._data.move_nh[b]
end
local i=a:createLiHui(c)
table.insert(a.lihuiTb,i)
if b==1 then
a.left_node:addChild(i,2)
else
a.right_node:addChild(i,2)
end
end
a.lb_name1:setText(string.format("%s",a._data.hero_name[1]))
a.lb_name2:setText(string.format("%s",a._data.hero_name[2]))
end
function setData(a,b)a._data=b a:_initClipping()end
_B(_M,"createLiHui",6550) end)
_R("game/modules/jointSkill/icon/JointSkillBigIcon2",function(...) module(...,_SU"BaseUI",_PS)
JointSkillUtil=_RM"jointSkill.JointSkillUtil"
_B(_M,"createInstance",239)
function dispose(a)a:removeLiHui()super.dispose(a)end
function removeLiHui(a)
for b,c in ipairs(a.lihuiTb)do
c:dispose()
c:removeFromParentAndCleanup(true)
c=nil
end
a.lihuiTb={}
end
_B(_M,"ctor",3143,"createClippingNode",5123)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_jointSkill_spine_small")
a.img_left=a.panel:getUIByName("Image_small_zhujiang")
a.img_right=a.panel:getUIByName("Image_small_fujiang")
a.img_skill_name=a.panel:getUIByName("Image_small_skill_name")
a:addChild(a.panel)
a.left_node=a:createClippingNode("res/jsonUI/publicSource/bg/public_bg_zhujiang_in.png")
a.right_node=a:createClippingNode("res/jsonUI/publicSource/bg/public_bg_fujiang_in.png")
a.img_left:addNode(a.left_node)
a.img_right:addNode(a.right_node)
end
function _initClipping(a)
a:removeLiHui()
for b=1,2 do
local c={
id=a._data.spine_id[b],
scale=a._data.scale_in[b],
offset=a._data.move_in[b]
}
local d=a._data.hero_id[b]
local e,f=JointSkillUtil:checkNiangHua(a._data,b)
if e then
local h=g.databaseManager.heroDressReader:getRowById(f)
c["id"]=h["lh_id"]
c["scale"]=a._data.scale_in_nh[b]
c["offset"]=a._data.move_in_nh[b]
end
local i=a:createLiHui(c)
table.insert(a.lihuiTb,i)
if b==1 then
a.left_node:addChild(i,2)
else
a.right_node:addChild(i,2)
end
end
end
function setData(a,b)
a._data=b
a.img_skill_name:loadTexture(string.format("res/gameImage/skillName/%s.png",a._data.name_icon))
a:_initClipping()
end
_B(_M,"createLiHui",6550) end)
_R("game/modules/jointSkill/icon/JointSkillIcon",function(...) module(...,_SU"BaseUI",_PS)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png"
}
_B(_M,"createInstance",199)
function ctor(a,b,...)
super.ctor(a,b,...)
a.iconQuality=ImageView:create()
a.iconQuality:ignoreContentAdaptWithSize(false)
a:addChild(a.iconQuality)
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a:addChild(a.icon)
a._iconSize=g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80
end
function setInfoById(a,b,c)
local d=g.databaseManager.jointSkillInfoReader:getRowById(b)
a:setItemInfo(d,c)
end
function setItemInfo(a,b,c)
a.iconQuality:loadTexture(ColorMap[b.quality])
a.icon:loadTexture(string.format("%sskill/%s.png",g.resPathConst.Icon,b.small_pic))
if c==nil then
c=a._iconSize
else
a._iconSize=c
end
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize-2,a._iconSize-2))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
end end)
_R("game/modules/jointSkill/item/JointSkillItem",function(...) module(...,seeall("lib.Class"),_PS)
JointSkillUtil=_RM"jointSkill.JointSkillUtil"
changeState=nil
isActivate=nil
reinforce_exp=nil
reinforce_level=nil
progress_level=nil
progress_rank=nil
attrMap=nil
gift_attrMap=nil
_B(_M,"ctor",2700)
function setActivate(a,b)
if a.isActivate~=b then
a.changeState=true
end
a.isActivate=b
a:_setCalculateFlag()
end
function setDBItem(a,b)
a.dbItem=b
a:setActivateState()
a.reinforce_exp=0
a.reinforce_level=1
a:setProgressRankAndLevel(0,0)
a:initGiftMap()
a:_calculateAttr()
end
function setData(a,b)
a:setActivateState()
a.reinforce_exp=b["reinforce_exp"]
a.reinforce_level=b["reinforce_level"]
a:setProgressRankAndLevel(b["upgrade_rank"]or 0,b["upgrade_level"]or 0)
a:_calculateAttr()
end
function zhuOnFormation(a)
local b=a.dbItem["hero_id"]
local c=false
for d,e in ipairs(g.mainData.heroFormationData:getAllHeroInfo())do
if e.htid==b[1]then
c=true
end
for f,h in ipairs(a.dbItem["other_ids"])do
if h==e.htid then
c=true
end
end
end
return c
end
function setActivateState(a)
if a:zhuOnFormation()then
if a:checkHasOtherHero()then
a:setActivate(true)
return
end
end
a:setActivate(false)
end
function checkHasOtherHero(a)
local b=a.dbItem["hero_id"][2]
local c=a.dbItem["hero_limit"]
for d,e in ipairs(g.mainData.heroFormationData:getAllHeroInfo())do
if e.record.prototype==b and e.level>=c then
return true
end
end
for f,h in ipairs(g.mainData.heroFormationData:getAllPartnerHeroInfo())do
if h.record.prototype==b and h.level>=c then
return true
end
end
for i,j in ipairs(g.mainData.heroFormationData:getAllBuddyHeroInfo())do
if j.record.prototype==b and j.level>=c then
return true
end
end
return false
end
_B(_M,"getReinforceMax",663)
function initGiftMap(a)
a.giftMap_progress={}
for b,c in ipairs(a["dbItem"]["hejiji_gift"])do
local d,e=c[1],c[2]
a.giftMap_progress[d]=e
end
end
function getReinforceExp(a)
local b=a.reinforce_level
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["hejiji_levelUp_id"],b)
local d=a.reinforce_exp-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a["dbItem"]["hejiji_levelUp_id"],b)
return b,d,c
end
_B(_M,"isReinforceLimit",880)
function getLevelTotalExp(a,b)
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["hejiji_levelUp_id"],b)
return c
end
_B(_M,"getReinforceAdd",5621)
function setReinforceLevel(a,b,c)
a.changeState=true
a.reinforce_level=b or 0
a.reinforce_exp=c or 0
a:_calculateAttr()
a:_setCalculateFlag()
end
function setProgressRankAndLevel(a,b,c)
b=tonumber(b)or 0
c=tonumber(c)or 0
a.changeState=true
a.progress_rank=b
a.progress_level=c
local d=(g.mainData and g.mainData.userdata and g.mainData.userdata.currentConfig)
or(g.databaseManager and g.databaseManager.currentConfigReader and g.databaseManager.currentConfigReader:getConfig())
or{}
local e=type(d["jointskill_number"])=="table"and d["jointskill_number"]or{5,10}
a.is_progressMax=a.progress_rank>=e[1]
a.progress_level_attr_index=b*(e[2])+c
a:_calculateAttr()
a:_setCalculateFlag()
end
function isProgressMax(a)return a.is_progressMax end
function getNextProgressRankAndLevel(a)
local b=g.mainData.userdata.currentConfig["jointskill_number"]
local c=a.progress_level+1
local d=a.progress_rank
if(c>=b[2])then
c=0
d=a.progress_rank+1
end
return d,c
end
function getNextProgressGift(a,b)
for c,d in ipairsByKey(a.giftMap_progress)do
if(c>a.progress_rank)then
return d,c
end
end
end
function getProgressGift(a)return a.giftMap_progress[a.progress_rank]end
function getGiftData(a)
local b={}
for c,d in pairs(a.giftMap_progress)do
table.insert(b,{type=1,gift_id=d,level=c})
end
table.sort(b,function(a,b)
if a.level~=b.level then
return a.level<b.level
end
end
)
return b
end
function progressRankLevelUp(a)
local b,c=a:getNextProgressRankAndLevel()
a:setProgressRankAndLevel(b,c)
a:_calculateAttr()
a:_setCalculateFlag()
end
_B(_M,"getAttr",1838)
function _calculateAttr(a)
a.attrMap={}
a.showAttrMap={}
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e=a:_calculateAttrBase(d,a.reinforce_level)
a.attrMap[d]=e
table.insert(a.showAttrMap,{d,e})
end
a:_caculateProgressAttrMap()
a:_calculateShowAttr()
end
function _calculateShowAttr(a)
a.attr_show_map={}
local b={}
for c,d in ipairs(a.showAttrMap)do
local e,f=d[1],d[2]
a.attr_show_map[c]={e,f}
b[e]=c
end
for g,h in pairs(a.progress_get_attrAllMap)do
local i=b[g]
if(i)then
local j=a.attr_show_map[i]
j[2]=j[2]+h
else
table.insert(a.attr_show_map,{g,h})
b[g]=#a.attr_show_map
end
end
end
function _calculateAttrBase(a,b,c)
local d=a.dbItem["attrBaseMap"][b]or 0
local e=a.dbItem["attrGrowMap"][b]or 0
local f=d+(c-1)*e
return f
end
function _caculateProgressAttrMap(a)
a.progress_attrMap={}
a.progress_attrAllMap={}
a.progress_get_attrMap={}
a.progress_get_attrAllMap={}
for b=1,a["progress_level_attr_index"]do
local c=a["dbItem"]["progress_attr"][b]
local d=g.databaseManager.jointSkillProgressData:getRowById(c)
local e=d["attr"]or{}
for f,h in pairs(e)do
local i=a.progress_get_attrMap[h[1]]or 0
a.progress_get_attrMap[h[1]]=i+h[2]
end
local j=d["attrs_all"]or{}
for k,l in pairs(j)do
local m=a.progress_get_attrAllMap[l[1]]or 0
a.progress_get_attrAllMap[l[1]]=m+l[2]
end
end
for n,o in pairs(a.progress_get_attrMap)do
table.insert(a.progress_attrMap,{n,o})
end
for p,q in pairs(a.progress_get_attrAllMap)do
table.insert(a.progress_attrAllMap,{p,q})
end
g.attrUtil:addAttrs(a.attrMap,a.progress_attrMap)
end
function _setCalculateFlag(a)
if a.changeState then
g.mainData.jointSkillData:setCalculateFlag()
g.mainData.heroFormationData:calculateAttrGiftAddAll()
a.changeState=false
end
end
function reborn(a)
a.changeState=true
a.reinforce_exp=0
a.reinforce_level=1
a:setProgressRankAndLevel(0,0)
a:_calculateAttr()
a:_setCalculateFlag()
end
function getSkillData(a)
local b={}
for c,d in ipairs(a.dbItem["skill_limit"])do
local e,f=d[1],d[2]
table.insert(b,{skill_id=f,require_progress=e})
end
table.sort(b,function(a,b)
if a.require_progress~=b.require_progress then
return a.require_progress>b.require_progress
end
end
)
return b
end
function getCurrentSkillId(a)
local b
for c,d in ipairs(a.dbItem["skill_limit"])do
if a.progress_rank>=d[1]then
b=d[2]
end
end
return b
end
function checkRedPoint(a)
if a.isActivate then
local b,c=JointSkillUtil:isJointSkillCanLevelUp(a)
if c=="no_red"then
b=false
end
if b then
return true
end
if JointSkillUtil:isJointSkillCanProgress(a)then
return true
end
return false
else
return false
end
end
function getAngryAtkUp(a)
local b=0
local c=0
local d=a.dbItem.angry_atk_init
for e,f in ipairs(d)do
if a.progress_rank>=f[1]and f[1]>b then
b=f[1]
c=e
end
end
if c>0 then
return d[c][3],d[c][2]
else
return 0,d[1][2]
end
end
function getPercentageUp(a)
local b=0
local c=0
local d=a.dbItem.angry_atk_probability
for e,f in ipairs(d)do
if a.progress_rank>=f[1]and f[1]>b then
b=f[1]
c=e
end
end
if c>0 then
return d[c][2]
else
return nil
end
end end)
