local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=
_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/generalBook/GeneralBookBingFuIcon",function(...
)module(...,_SU"BaseUI",_PS)PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"GeneralBookProxy=_RM
"generalBook.GeneralBookProxy"_B(_M,"createInstance",199)function ctor(a,b)super.ctor(a)a.proxy=GeneralBookProxy:ins()a.
generalId=b[1]a.id=b[2]a._effect_util=b[3]a._star=PetAdvanceStarView:new()a._star:setStarNum(0)a:initLayout()a:addNoter()a:
refreshUI()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_general_book_bingfu_icon")a:addChild(a.panel)a.imageIcon=a.
panel:getUIByName("Image_bingfu_icon")a.imageLvUp=a.panel:getUIByName("Image_lvUp")a.imageLvUp:setTouchEnabled(true)a.
panelStar=a.panel:getUIByName("Panel_star")a._star:regUI(a.panelStar,a.panelStar:getSize().width,2)a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end function refreshUI(a)a:setItemInfo(g.mainData.
bingFuData.bingFuMap[a.id])end function addNoter(a)regNotification(g.noteConst.NOTE_GENERAL_BOOK_REFRESH,a.refreshUI,a)if not
hasNotification(g.noteConst.BINGFU_PROGRESS_OK,a)then regNotification(g.noteConst.BINGFU_PROGRESS_OK,a.refreshUI,a)end end
function removeNoter(a)if hasNotification(g.noteConst.NOTE_GENERAL_BOOK_REFRESH,a)then removeNotification(g.noteConst.
NOTE_GENERAL_BOOK_REFRESH,a)end if hasNotification(g.noteConst.BINGFU_PROGRESS_OK,a)then removeNotification(g.noteConst.
BINGFU_PROGRESS_OK,a)end end function setTempId(a,b,c)local d={}d.dbItem=g.databaseManager.bingFuInfoReader:getRowById(b)a:
setItemInfo(d,c)end function setItemInfo(a,b,c)a.itemInfo=b a.imageIcon:loadTexture(string.format("%s%s.png",g.resPathConst.
Icon,a.itemInfo.dbItem["small_pic"]))a:showStar()if not a.itemInfo.isActivate then a.imageIcon:setTouchEnabled(true)g.util:
shader(a.imageIcon,1,true)else a.imageIcon:setTouchEnabled(true)g.util:shader(a.imageIcon,0,true)end local d=a.itemInfo.
progress_level local gbItem=a.generalId and g.mainData.generalBookData:getItemById(a.generalId)if d>((gbItem and gbItem.
starExp and gbItem.starExp[a.id])or 0)then a.imageLvUp:setVisible(true)else a.imageLvUp:setVisible(false)end end function
showStar(a)a._star:setStarNum(a.itemInfo.progress_level)end function createTabSound(a)local b={}b["Image_bingfu_icon"]=g.
soundConst.SOUND_UI_NORMAL_CLICK b["Panel_touch"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_lvUp"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)local b={}b["Image_bingfu_icon"]=function()if a.itemInfo.
isActivate then g.moduleManager.open(g.panelNameConst.bingFuExtPanel,{item=a.itemInfo})else local b=require(
"game.modules.bingfu.main.BingFuMainProxy"):ins():getIndexByBingFuId(a.itemInfo.dbItem.id)or 1 g.moduleManager.open(g.
sceneNameConst.bingFuMainScene,b,true)end end b["Image_lvUp"]=function()local b=g.mainData.generalBookData:getItemById(a.
generalId)a.proxy:saveLastLevel(b)a.proxy:generalBookUpByStar(a.generalId,a.id,function()a:onLvUp()end)end b["Panel_touch"]=b
["Image_lvUp"]return b end function onLvUp(a)local b,c,d=a.proxy:getLastLevel()local e=g.mainData.generalBookData:
getItemById(a.generalId)if e.dbItem.id~=b then return end local f=e.attrList local h={}if e.reinforce_level>c then for i,j in
ipairs(f)do if j[2]>(d[j[1]]or 0)then table.insert(h,{j[1],j[2]-(d[j[1]]or 0)})end end end a:playLvUpEffect(e.reinforce_level
-c,h)end function playLvUpEffect(a,b,c)AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)if a._effect_util then local
d=nil if b>0 then a._effect_util:playSucessEffect("shengji",b,c)else a._effect_util:playSucessEffect("shengji",b)end end end
function dispose(a)super.dispose(a)a:removeNoter()if not tolua.isnull(a._star)then a._star:dispose()a._star=nil end end end
)_R("game/modules/generalBook/GeneralBookItem",function(...)module(...,seeall("lib.Class"),_PS)function ctor(a,...)super.
ctor(a,...)a.attrMap={}a.attrList={}a.starExp={}a.reinforce_level=0 a.reinforce_exp=0 end function setData(a,b)a.reinforce_level=tonumber(b and b.level)or 0 a
.reinforce_exp=tonumber(b and b.total_exp)or 0 a.starExp={}for c,d in pairs((b and b.star_exp)or{})do a.starExp[tonumber(c)]=d end a:_calculateAttr()end
_B(_M,"setDBItem",576,"getAttr",1045)function _calculateAttr(a)a.attrMap={}local b=a.dbItem.attr_type for c,d in pairs(g.
databaseManager.generalBookInfoReader:getLevelAttr(b,a.reinforce_level)or{})do a.attrMap[c]=(a.attrMap[c]or 0)+d end a.attrList=g
.attrUtil:getAttrList(a.attrMap)table.sort(a.attrList,function(a,b)if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)or((a[1
]<20)and(b[1]<20))then return(a[1]%10%7)<(b[1]%10%7)elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then return a[1]
<b[1]else return(a[1]>101)and(a[1]<120)end end)g.mainData.generalBookData:setCalculateFlag()end function getNextLevelAttr(a,b
)if a.reinforce_level>=a:levelLimit()then return end local c=a.dbItem.attr_type local d=g.databaseManager.
generalBookInfoReader:getLevelAttr(c,a.reinforce_level)local e=g.databaseManager.generalBookInfoReader:getLevelAttr(c,a.
reinforce_level+1)if not(e and e[b])then return end return e[b]-(d[b]or 0)end function levelLimit(a)return a.dbItem.
level_limit end function getQuality(a)return a.dbItem.quality end function getRed(a)local b=a.dbItem.bingfu_id local c=false
for d,e in ipairs(b)do local f=g.mainData.bingFuData.bingFuMap[e]local h=f and f.progress_level or 0 if h>(a.starExp[e]or 0)
and a:isCanUpLevel()then c=true break end end return c end _B(_M,"getReinforceMax",257,"getReinforceExp",5648,
"getLevelTotalExp",3124,"setReinforceLevel",2879,"isReinforced",1220,"getLevelTotalReinforceExp",3630)function isCanUpLevel(a
,b)if a:levelLimit()<=a.reinforce_level then if b then g.alertSuspend:showAlert(lang("translate_3532"))end return false end
local c=a.dbItem.bingfu_id local d=0 for e,f in ipairs(c)do local h=g.mainData.bingFuData.bingFuMap[f]if h.progress_level>=h:
getProgressMax()then d=d+1 end end local i=a.dbItem.lv_condition for j,k in ipairs(i)do if a.reinforce_level>=k[1]and d<k[2]
then if b then g.alertSuspend:showAlert(string.format(lang("translate_3911"),k[2],lang("quality_"..a.dbItem.quality)))end
return false end end return true end function getReinforceAdd(a,b)local c={}local d=a.dbItem.attr_type local e=g.
databaseManager.generalBookInfoReader:getLevelAttr(d,a.reinforce_level)or{}local f=g.databaseManager.generalBookInfoReader:
getLevelAttr(d,a.reinforce_level+1)if not(f)then return{}end for h,i in pairs(f)do c[h]=i-(e[h]or 0)end local j=g.attrUtil:
getAttrList(c)table.sort(j,function(a,b)if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)or((a[1]<20)and(b[1]<20))then
return(a[1]%10%7)<(b[1]%10%7)elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then return a[1]<b[1]else return(a[1]>
101)and(a[1]<120)end end)return j end _B(_M,"isCanReborn",6)function getMaxSkillLv(a)local b=0 local c=a.dbItem.suit_gift for
d,e in ipairs(c)do if d>b and a.reinforce_level>=e[1]then b=d end end return b end function isAllActivate(a)for b,c in
ipairs(a.dbItem.bingfu_id)do local d=g.mainData.bingFuData.bingFuMap[c]if not d.isActivate then return false end end return
true end end)_R("game/modules/generalBook/GeneralBookMainPanel",function(...)module(...,_SU"BasePanel",_PS)GeneralBookProxy=
_RM"generalBook.GeneralBookProxy"GeneralBookBingFuIcon=_RM"generalBook.GeneralBookBingFuIcon"UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b,...)super.ctor(a)a.proxy=GeneralBookProxy:ins()a.proxy:checkDataAvialable(function()a:dataReady()end)end
function dataReady(a)a:loadRes()a:initlayout()a:addNoter()a:refreshUI()a:panelReady()local b=g.mainData.configData:getConfig(
"generalBookEnter")if b==nil then g.mainData.configData:setConfig("generalBookEnter",true)sendNotification(g.noteConst.
NOTE_GENERAL_BOOK_REFRESH)end end function refreshRed(a)for b=1,#g.databaseManager.generalBookInfoReader:getAllIds()do local
c=g.mainData.generalBookData:getItemById(b):getRed()a["imageRed"..b]:setVisible(c)end end _B(_M,"backPanel",162)function
initlayout(a)a.panel=g.baseJsonUI:new("UI_general_book_main")a:addWidget(a.panel)for b=1,#g.databaseManager.
generalBookInfoReader:getAllIds()do a["panelEffect"..b]=a.panel:getUIByName("Panel_effect"..(b+6))a["imageGeneral"..b]=a.
panel:getUIByName("Image_general"..(b+6))a["labelName"..b]=a.panel:getUIByName("Label_name"..(b+6))a["imageRed"..b]=a.panel:
getUIByName("Image_red"..(b+6))a["labelLv"..b]=a.panel:getUIByName("Label_lv_num"..(b+6))a["panelUp"..b]=a.panel:getUIByName(
"Panel_up"..(b+6))a["panelDown"..b]=a.panel:getUIByName("Panel_down"..(b+6))end a.panel:addEvent(a:createEventTable())a.panel
:addTouchBeginSoundMap(a:createTabSound())a:addNodeEffect()end function loadRes(a)g.assetManager:loadRes(
"common/generalBook_battle_effect_up")g.assetManager:loadRes("common/generalBook_battle_effect_down")end function removeRes(a
)g.assetManager:removeRes("common/generalBook_battle_effect_up")g.assetManager:removeRes(
"common/generalBook_battle_effect_down")end function refreshUI(a)for b=1,#g.databaseManager.generalBookInfoReader:getAllIds()
do local c=g.mainData.generalBookData.generalBookMap[b]local d=ccc3(g.qualityColourConst.getColourByQualityId(c.dbItem.
quality))a["labelName"..b]:setText(c.dbItem.name)a["labelName"..b]:setColor(d)a["labelLv"..b]:setText(c.reinforce_level)a[
"effect"..b]:setVisible(c:isAllActivate())end a:refreshRed()end function addNoter(a)regNotification(g.noteConst.
NOTE_GENERAL_BOOK_REFRESH,a.refreshUI,a)regNotification(g.noteConst.BINGFU_PROGRESS_OK,a.refreshUI,a)end function
removeNoter(a)removeNotification(g.noteConst.NOTE_GENERAL_BOOK_REFRESH,a)removeNotification(g.noteConst.BINGFU_PROGRESS_OK,a)
end function createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_shuoming"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Panel_effect7"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Panel_effect8"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Panel_effect9"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_61"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end function createEventTable(a)local b={}b["Button_back"]=function()a:close()end b["Button_shuoming"]=function()g.
moduleManager.open(g.panelNameConst.introductionPanel,108)end b["Panel_effect7"]=function()a:openDetail(1)end b[
"Panel_effect8"]=function()a:openDetail(2)end b["Panel_effect9"]=function()a:openDetail(3)end b["Button_61"]=function()g.
moduleManager.open(g.panelNameConst.generalBookViewPanel)end return b end function addNodeEffect(a)for b=1,#g.databaseManager
.generalBookInfoReader:getAllIds()do local c=g.databaseManager.generalBookInfoReader:getRowById(b)a["imageGeneral"..b]:
loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.main_icon))local d=c.effect if d then local e={}e.type=g.
modelConst.MT_NORMALEFFECT e.motion_id=d e.path="common/"local f=g.actionDisplayManager:getActionSprite(e)f:play()a[
"imageGeneral"..b]:addNode(f)local h=c.main_effect or 0.5 f:setScale(h)a["effect"..b]=f local i=c.main_effect2 or 0.6
UIEffectUtil:playArmature("generalBook_battle_effect_up",nil,ccp(0,0),1,a["panelUp"..b],1,nil,nil,i)UIEffectUtil:
playArmature("generalBook_battle_effect_down",nil,ccp(0,0),1,a["panelDown"..b],1,nil,nil,i)end end end _B(_M,"openDetail",
1844)function getName(a)return g.panelNameConst.generalBookMainPanel end _B(_M,"removeEffect",2,"dispose",2527)end)_R(
"game/modules/generalBook/GeneralBookPanel",function(...)module(...,_SU"BasePanel",_PS)GeneralBookProxy=_RM
"generalBook.GeneralBookProxy"GeneralBookBingFuIcon=_RM"generalBook.GeneralBookBingFuIcon"ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"GeneralBookSkillCell=_RM"generalBook.component.GeneralBookSkillCell"GeneralBookAttrCell=_RM
"generalBook.component.GeneralBookAttrCell"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"_B(_M,"ctor",4891)function
dataReady(a)a:loadRes()a:initlayout()a:addNoter()a:addBingFuIcon()a:refreshUI()a:panelReady()end function getBingFuPanel(a,b)
local c=g.databaseManager.generalBookInfoReader:getRowById(a.id)local d=c.show_type return a.panel:getUIByName("Panel_bingfu"
..(d).."_"..b)end function initlayout(a)a.panel=g.baseJsonUI:new("UI_general_book_info")a:addWidget(a.panel)a._effect_util=
ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)a.listViewSkill=a.panel:getUIByName("ListView_skill_show")a.
labelName=a.panel:getUIByName("Label_name")a.listView=a.panel:getUIByName("ListView_att_show")a.listViewAdapter=
ListViewWithBaseCellAdapter:new()a.listViewAdapter:regUI(a.listView,GeneralBookAttrCell,35,0,1,340,0)a.panel:addEvent(a:
createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())for b=1,3 do a["panelBingFu"..b]=a.panel:getUIByName(
"Panel_bingfu"..(b))end local c=g.databaseManager.generalBookInfoReader:getRowById(a.id)local d=c.show_type a["panelBingFu"..
d]:setVisible(true)end _B(_M,"loadRes",2,"removeRes",2)function addNoter(a)regNotification(g.noteConst.
NOTE_GENERAL_BOOK_REFRESH,a.refreshUI,a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_GENERAL_BOOK_REFRESH,a
)end function createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_weiyang"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)local b={}b["Button_back"]=function()a:close()end b[
"Button_weiyang"]=function()g.moduleManager.open(g.panelNameConst.generalBookUpPanel,a.id)end return b end _B(_M,"backPanel",
162)function refreshUI(a)a.item=g.mainData.generalBookData:getItemById(a.id)a.labelName:setText(a.item.dbItem.name)local b=
ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))a.labelName:setColor(b)local c=a.item.dbItem.suit_gift
local d={}a.listViewSkill:removeAllItems()for e,f in ipairs(c)do local h=GeneralBookSkillCell:new()if f[1]>a.item.
reinforce_level then h:setData({f[2],a.item.dbItem.skill_des[e],f[1]})else h:setData({f[2],a.item.dbItem.skill_des[e]})end a.
listViewSkill:pushBackCustomItem(h)end local i=a.item:getReinforceAdd()local j=a.item.attrList local k=a.item.attrMap local l
=math.max(#i,#j)local m={}for n=1,l do if i[n]then local o=g.databaseManager.affixReader:getName(i[n][1])local p=g.
databaseManager.affixReader:getShowValue(i[n][1],k[i[n][1]]or 0)local q=i[n][2]==0 and""or"+"..g.databaseManager.affixReader:
getShowValue(i[n][1],i[n][2])table.insert(m,{o,p,q})elseif j[n]then local r=g.databaseManager.affixReader:getName(j[n][1])
local s=g.databaseManager.affixReader:getShowValue(j[n][1],j[n][2])table.insert(m,{r,s,""})else end end a.listViewAdapter:
resetData(m)end function addBingFuIcon(a)a.bingFuIcons={}local b=g.databaseManager.generalBookInfoReader:getRowById(a.id)
local c=b.bingfu_id for d,e in ipairs(c)do local f=GeneralBookBingFuIcon:new({a.id,e,a._effect_util})table.insert(a.
bingFuIcons,f)a:getBingFuPanel(d):addChild(f)end end _B(_M,"openDetail",1844)function getName(a)return g.panelNameConst.
generalBookPanel end function removeEffect(a)for b,c in pairs(a.bingFuIcons)do c:dispose()c:removeFromParentAndCleanup(true)c
=nil end end _B(_M,"dispose",2527)end)_R("game/modules/generalBook/GeneralBookProxy",function(...)module(...,_SC"BaseProxy",
_PS)FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"ins",951,"ctor",223)function toString()return
"GeneralBookProxy"end _B(_M,"essentialData",37)function generalBookUp(a,b,c,d,e)local f=g.mainData.generalBookData:
getItemById(b)if f:isCanUpLevel(true)then g.network:sendMsg(g.netConst.CS_GENERAL_BOOK_LEVEL_BY_ITEM,function(b)f:
setReinforceLevel(b.level,b.total_exp)FormationTipUtil:showFcTip()sendNotification(g.noteConst.NOTE_GENERAL_BOOK_REFRESH)a:
checkGiftGain(f)if e then e()end end,{b,c,d})end end function generalBookUpByStar(a,b,c,d)local e=g.mainData.generalBookData:
getItemById(b)if e:isCanUpLevel(true)then g.network:sendMsg(g.netConst.CS_GENERAL_BOOK_LEVEL_BY_STAR,function(b)e:
setReinforceLevel(b.level,b.total_exp)local c=b.star_exp for f,h in pairs(c)do e.starExp[tonumber(f)]=h end FormationTipUtil:
showFcTip()sendNotification(g.noteConst.NOTE_GENERAL_BOOK_REFRESH)g.mainData.generalBookData:checkRedPoint()a:checkGiftGain(e
)if d then d()end end,{b,c})end end function saveLastLevel(a,b)a.oldLevel=b.reinforce_level a.oldAttr=b.attrMap a.oldId=b.
dbItem.id end function getLastLevel(a)return a.oldId,a.oldLevel,a.oldAttr end function checkGiftGain(a,b)local c=b.dbItem.
suit_gift if a.oldId~=b.dbItem.id then return end local d=nil local e=b.reinforce_level for f,h in ipairs(c)do if e>=h[1]and
h[1]>a.oldLevel then d=h[2]end end if d then local i={item=b,giftId=d,oldAttr=a.oldAttr,oldLevel=a.oldLevel}g.moduleManager.
open(g.panelNameConst.generalBookUnlockGiftOkPanel,i)end end end)_R("game/modules/generalBook/GeneralBookUnlockGiftOkPanel",
function(...)module(...,_SM"arm.component.ArmUnlockGiftOkPanel",_PS)BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"function
initLayout(a)a.panel=g.baseJsonUI:new("UI_general_book_levelUpSuccess")a:addWidget(a.panel)a.labelName1=a.panel:getUIByName(
"Label_name1")a.labelName2=a.panel:getUIByName("Label_name2")g.util.addLabelStrokeHex(a.labelName1,"000000")g.util.
addLabelStrokeHex(a.labelName2,"000000")a.title=a.panel:getUIByName("Image_title")a.image_bg_attr=a.panel:getUIByName(
"Image_bg_attr")a.image_arrow=a.panel:getUIByName("Image_pointBig")a.image_shadow=a.panel:getUIByName("Image_shadow")a.
label_unlock=a.panel:getUIByName("Label_unlock")a.image_bg_des=a.panel:getUIByName("Image_bg_des")a.label_des=a.panel:
getUIByName("Label_des")a.panel_hero=a.panel:getUIByName("Panel_hero")a.panel_up=a.panel:getUIByName("Panel_up")a.panel_gift=
a.panel:getUIByName("Panel_gift")a.panel_skill=a.panel:getUIByName("Panel_skill")a.listViewAttr=a.panel:getUIByName(
"ListView_att_show")g.util.addLabelStrokeHex(a.label_unlock,"5c3320")a._dialogLbl=DialogTyper:new()a._dialogLbl:regLabel(a.
label_des)local b=#a.attrsAfter for c=1,b do local d=g.baseJsonUI:new("UI_general_book_levelUpSuccess_cell")a[string.format(
"label_attrName%s",c)]=d:getUIByName(string.format("Label_attrName%s",1))a[string.format("label_attrBefore%s",c)]=d:
getUIByName(string.format("Label_attrBefore%s",1))a[string.format("label_attrAfter%s",c)]=d:getUIByName(string.format(
"Label_attrAfter%s",1))a[string.format("image_point%s",c)]=d:getUIByName(string.format("Image_point%s",1))a[string.format(
"label_num%s",c)]=d:getUIByName(string.format("Label_num%s",1))a[string.format("image_add%s",c)]=d:getUIByName(string.format(
"Image_add%s",1))a[string.format("panel_add%s",c)]=d:getUIByName(string.format("Panel_add"))a["panel_attr"..c]=d:getUIByName(
"Panel_attr1")a.listViewAttr:pushBackCustomItem(d)end a.panel_add=a.panel:getUIByName("Panel_add")end function _creatImage(a)
local b=ImageView:create()b:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.arm.dbItem.main_icon))return b end _B(
_M,"addArmatureFirst",6828)function addArmature(a)local b=a:_creatImage()b:setPosition(ccp(170,80))a.panel_hero:addChild(b)b:
setVisible(false)local c=function()if b and not tolua.isnull(b)then b:setVisible(true)b:setScale(0.52)end end local d=function()if a._isClosing or not a.panel_hero or tolua.isnull(a.panel_hero)then return end if b and not tolua.isnull(b)then b:setVisible(false)end local c=a:
_creatImage()c:setScale(1.15)c:setPosition(ccp(160,100))a.panel_hero:addChild(c)end local e=CCArray:create()e:addObject(
CCDelayTime:create(UIEffectUtil.effSec(62)))e:addObject(CCCallFunc:create(c))e:addObject(CCScaleTo:create(UIEffectUtil.effSec(8),2))e:addObject(CCScaleTo:create(
UIEffectUtil.effSec(33),2.5))e:addObject(CCScaleTo:create(UIEffectUtil.effSec(6),1))e:addObject(CCCallFunc:create(d))b:runAction(CCSequence:create(e))end
function parseArgs(a,b)a.arm=b["item"]a.attrsBefore=b["oldAttr"]or{}a.attrsAfter=a.arm.attrList a.oldLevel=b.oldLevel or 0 a.
newLevel=a.arm.reinforce_level a._gift_id=b.giftId end function updateValue(a)local b,c,d=g.qualityColourConst.
getColourByQualityId(a.arm["dbItem"]["quality"])a.labelName1:setColor(ccc3(b,c,d))a.labelName2:setColor(ccc3(b,c,d))local e=0
local f=lang("ui_221")local h="public_word_dengjitisheng"a.title:loadTexture(string.format("%s%s.png",g.resPathConst.
PublicWordSource,h))if a._gift_id then a.haveGift=true local i=g.databaseManager.herogiftReader:getRowById(a._gift_id)a.
label_unlock:setText(i["name"])a.label_des:setText(" ")a.des=i["des"]or"des"else a.label_unlock:setText(" ")a.label_des:
setText(" ")end a.labelName1:setText(string.format("%s%s",f,a.oldLevel))a.labelName2:setText(string.format("%s%s",f,a.
newLevel))a.attr_add={}for j=1,#a.attrsAfter do local k=a[string.format("label_attrName%s",j)]local l=a[string.format(
"label_attrBefore%s",j)]local m=a[string.format("label_attrAfter%s",j)]local n=a[string.format("label_num%s",j)]local o=a[
string.format("image_point%s",j)]local p=a[string.format("image_add%s",j)]local q=a.attrsAfter[j]if(q)then local r=a.
attrsBefore[q[1]]local s=g.databaseManager.affixReader:getAffixNameById(q[1])k:setText(s)l:setText(g.databaseManager.
affixReader:getShowValue(q[1],r or"0"))m:setText(g.databaseManager.affixReader:getShowValue(q[1],q[2]))n:setText("0")a.
attr_add[j]=q[2]-(a.attrsBefore[q[1]]or 0)else k:setVisible(false)l:setVisible(false)m:setVisible(false)n:setVisible(false)o:
setVisible(false)p:setVisible(false)end end end _B(_M,"playSkillAction",2)function playEffect(a)super.super.playEffect(a)end
function getName(a)return g.panelNameConst.generalBookUnlockGiftOkPanel end function playLabelRoll(a)for b=1,#a.attrsAfter do
if(a.attr_add and a.attr_add[b])then local c=a["label_num"..b]local d={["label"]=c,["startNumber"]=0,["endNumber"]=a.attr_add
[b],["motionTime"]=0.5,["motionSection"]=10,["maxScale"]=1.3}local e=a.attrsAfter[b]local f=e[1]local h=e[2]local i=g.
databaseManager.affixReader:getShowValue(f,h)if string.find(i,"%%")then d.endNumber=d.endNumber/100 d.strfmt="%s%%"end g.
numberUtil:numberMotion(d)end end end function playAction(a)UIEffectUtil:playScaleToAndFadeIn(a.title,134,143,2.7)
UIEffectUtil:playFadeIn(a.image_shadow,122,125)if(a.haveGift)then UIEffectUtil:playFadeIn(a.image_bg_des,316,321)UIEffectUtil
:playFadeIn(a.label_unlock,316,321)local b=function()if not a._isClosing and a._dialogLbl then a._dialogLbl:setText(a.des)end end UIEffectUtil:delayDoCallback(a.label_des,
321,b)end UIEffectUtil:playFadeIn(a.image_bg_attr,146,175,nil)UIEffectUtil:playFadeIn(a.image_arrow,146,175,nil)UIEffectUtil:
playFadeIn(a.labelName1,160,166)UIEffectUtil:playFadeIn(a.labelName2,160,166)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr1,
175,182,-40,nil,function()AudioEngine.playEffectByID(413)end)for c=2,#a.attrsAfter do UIEffectUtil:playFadeInAndMoveTo(a[
"panel_attr"..c],180,187,-40)end for d=1,#a.attrsAfter do a[string.format("panel_add%s",d)]:setVisible(false)local e,f=a[
string.format("panel_add%s",d)]:getPosition()a[string.format("panel_add%s",d)]:setPosition(ccp(e,f-40))end if a.attr_add then
local h=function()end for i=1,#a.attrsAfter do local j=CCArray:create()j:addObject(CCDelayTime:create(UIEffectUtil.effSec(206)))j:addObject(
CCCallFunc:create(function()local p=a["panel_add"..i]if not a._isClosing and p and not tolua.isnull(p)then p:setVisible(true)end end))j:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(UIEffectUtil.effSec(7)),CCMoveBy:create(UIEffectUtil.effSec(7),ccp(0,55))))j:addObject(CCMoveBy:create(UIEffectUtil.effSec(5),ccp(0,-22)))j:addObject(CCMoveBy:create(UIEffectUtil.effSec(3),ccp(0,7))
)if i==#a.attrsAfter then j:addObject(CCCallFunc:create(function()if not a._isClosing then a:playLabelRoll()end end))end a["panel_add"..i]:runAction(
CCSequence:create(j))end end UIEffectUtil:delayDoCallback(a.panel,112,function()if not a._isClosing and a.panel and not tolua.isnull(a.panel)then g.motionManager:shakeScreen(a.panel:
getParent(),2,1,2/60,1,nil)end end)end end)_R("game/modules/generalBook/GeneralBookUpPanel",function(...)module(...,_SU
"BasePanel",_PS)UIEffectUtil=require"ui.UIEffectUtil"GeneralBookProxy=_RM"generalBook.GeneralBookProxy"GeneralBookAttrUpCell=
_RM"generalBook.component.GeneralBookAttrUpCell"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"_B(_M,
"ctor",4891)function dataReady(a)a:loadRes()a:initlayout()a:addNoter()a:setHistoryExpInfo()a:refreshUI()a:panelReady()end
function initlayout(a)a.panel=g.baseJsonUI:new"UI_general_book_levelUp"a:addWidget(a.panel)a.panelLh=a.panel:getUIByName
"Panel_lh_effect"a.imageLh=a.panel:getUIByName"Image_lh"a.labelUnlock=a.panel:getUIByName"Label_unlock"a.labelSkill=a.panel:
getUIByName"Label_skill_name"a.labelDes=a.panel:getUIByName"Label_skill_des"a.labelLv=a.panel:getUIByName"Label_level"a.
labelExp=a.panel:getUIByName"Label_exp"a.labelLevelMax=a.panel:getUIByName"Label_level_max"a.bar=a.panel:getUIByName
"ProgressBar_7"a.imageFrame=a.panel:getUIByName"Image_item_bg"a.imagePlus=a.panel:getUIByName"Image_item"a.labelName=a.panel:
getUIByName"Label_name"a.listView=a.panel:getUIByName"ListView_12"a.effectUp=a.panel:getUIByName"Panel_up"a.effectDown=a.
panel:getUIByName"Panel_down"a.listViewAdapter=ListViewWithBaseCellAdapter:new()a.listViewAdapter:regUI(a.listView,
GeneralBookAttrUpCell,45,0,1,390,0)a.progressBarAdapter=ProgressBarAdapter:new()a.progressBarAdapter:regUI{label_level=a.
labelLv,bar=a.bar,label_per=a.labelExp}a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound()
)a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)a.imageLh:loadTexture(string.format("%s%s.png",g.
resPathConst.Icon,a.item.dbItem.icon))local b=a.item.dbItem.effect if b then local c={}c.type=g.modelConst.MT_NORMALEFFECT c.
motion_id=b c.path="common/"local d=g.actionDisplayManager:getActionSprite(c)d:play()a.imageLh:addNode(d)a.effect=d
UIEffectUtil:playArmature("generalBook_battle_effect_up",nil,ccp(0,0),1,a.effectUp,1,nil,nil,1)UIEffectUtil:playArmature(
"generalBook_battle_effect_down",nil,ccp(0,0),1,a.effectDown,1,nil,nil,1)end end function loadRes(a)g.assetManager:loadRes
"common/generalBook_battle_effect_up"g.assetManager:loadRes"common/generalBook_battle_effect_down"g.assetManager:loadRes
"common/wujiangshengji_shengji_down"g.assetManager:loadRes"common/wujiangshengji_shengji_up"g.assetManager:loadRes
"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes"common/generalBook_battle_effect_up"g.
assetManager:removeRes"common/generalBook_battle_effect_down"g.assetManager:removeRes"common/wujiangshengji_shengji_down"g.
assetManager:removeRes"common/wujiangshengji_shengji_up"g.assetManager:removeRes"common/wujiangshengji_bao"end function
addNoter(a)if not hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshUI,
a)end end _B(_M,"removeNoter",841)function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.
Image_item_bg=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_levelUp1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_levelUp2=g.
soundConst.SOUND_UI_NORMAL_CLICK return b end function createEventTable(a)local b={}b.Button_back=function()a:close()end b.
Image_item_bg=function()g.moduleManager.open(g.panelNameConst.generalBookUpSelectPanel,{a.id,function(b)a.selectTid=b a:
refreshUI()end})end b.Button_levelUp1=function()a:onGeneralUp()end b.Button_levelUp2=function()a:onGeneralUp(true)end return
b end function onGeneralUp(a,b)if not a.selectTid then g.moduleManager.open(g.panelNameConst.generalBookUpSelectPanel,{a.id,
function(b)a.selectTid=b a:refreshUI()end})return end a.proxy:saveLastLevel(a.item)a.proxy:generalBookUp(a.id,a.selectTid,b,
function()a:onLvUp()a:refreshUI(true)end)end function refreshUI(a,b)a.labelName:setText(a.item.dbItem.name)local c=ccc3(g.
qualityColourConst.getColourByQualityId(a.item.dbItem.quality))a.labelName:setColor(c)if b then local d,e,f=a:
getHistoryExpInfo()local h,i,j=a.item:getReinforceExp()local k=a:getProgressExpMap(d,h)local l={lv=d,exp=e,total_exp=f}local
m={lv=h,exp=i,total_exp=j}a.progressBarAdapter:play(l,m,k)a.labelExp:setText(string.format("%s/%s",i,j))a:setHistoryExpInfo()
else local n,o,p=a.item:getReinforceExp()a.labelLv:setText(n)a.labelExp:setText(string.format("%s/%s",o,p))a.bar:setPercent(o
/p*100)end if a.item.reinforce_level>=a.item:levelLimit()then a.labelExp:setVisible(false)a.labelLevelMax:setVisible(true)
else a.labelExp:setVisible(true)a.labelLevelMax:setVisible(false)end local q=a.item.dbItem.suit_gift a.labelUnlock:setText""a
.labelSkill:setText""a.labelDes:setText""for r,s in ipairs(q)do if s[1]>a.item.reinforce_level then local t=g.databaseManager
.herogiftReader:getRowById(s[2])a.labelUnlock:setText("("..s[1]..lang"translate_3912")a.labelSkill:setText(t.name)a.labelDes:
setText(t.des)break end end local u=a.item:getReinforceAdd()local v=a.item.attrList local w=a.item.attrMap local x=math.max(#
u,#v)local y={}for z=1,x do if u[z]then local A=g.databaseManager.affixReader:getName(u[z][1])local B=g.databaseManager.
affixReader:getShowValue(u[z][1],w[u[z][1]]or 0)local C=u[z][2]==0 and""or"+"..g.databaseManager.affixReader:getShowValue(u[z
][1],u[z][2])table.insert(y,{A,B,C})elseif v[z]then local D=g.databaseManager.affixReader:getName(v[z][1])local E=g.
databaseManager.affixReader:getShowValue(v[z][1],v[z][2])table.insert(y,{D,E,""})else end end a.listViewAdapter:resetData(y)
if a.itemIcon then a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil end if a.selectTid then local F=a.selectTid
local G=g.mainData.bagData:getNumByTempId(F)if G>0 then a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,F,
G,g.priceTypeConst.TYPE_7,true,g.priceTypeConst.TIPS_TYPE_CLICK)a.imageFrame:addChild(a.itemIcon)a.itemIcon:setTouchEnabled(
false)a.imagePlus:setVisible(false)else a.selectTid=nil a.imagePlus:setVisible(true)end else a.imagePlus:setVisible(true)end
a.effect:setVisible(a.item:isAllActivate())end function getName(a)return g.panelNameConst.generalBookUpPanel end function
dispose(a)a:removeNoter()a:removeRes()a.selectTid=nil super.dispose(a)end _B(_M,"setHistoryExpInfo",2204,"getHistoryExpInfo",
1221,"getProgressExpMap",3966)function onLvUp(a)local b,c,d=a.proxy:getLastLevel()if a.item.dbItem.id~=b then return end
local e=a.item.attrList local f={}for g,h in ipairs(e)do if h[2]>(d[h[1]]or 0)then table.insert(f,{h[1],h[2]-(d[h[1]]or 0)})
end end local i=function()a:onLevelUp(a.item.reinforce_level-c,f)end a:playEffect(i)end _B(_M,"playEffect",1514,"onLevelUp",
2785)function playLvUpEffect(a,b,c)if a._effect_util and b and b>0 then a._effect_util:playSucessEffect("shengji",b,c)end if
true then return end end end)_R("game/modules/generalBook/GeneralBookUpSelectPanel",function(...)module(...,_SU"BasePanel",
_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"GeneralBookUpSelectCell=_RM
"generalBook.component.GeneralBookUpSelectCell"TabButtonList=_RU"TabButtonList"function ctor(a,b,c)super.ctor(a,b) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._cb=c[2]a
.id=c[1]a:initLayout()end function getName(a)return g.panelNameConst.generalBookUpSelectPanel end function initLayout(a)a.
_panel=g.baseJsonUI:new("UI_general_book_bag")a._panel:setTouchEnabled(false)a:addWidget(a._panel)a._listViewShow=a._panel:
getUIByName("ListView_show")a.btnBingFuFragment=a._panel:getUIByName("Button_bingfu_bt")a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listViewShow,nil,135,0,2,460,0)a._listViewAdapter:
regCellCreater(a._cellCreater,a)a._panel:addEvent(a:_createEventTab())a._panel:addTouchBeginSoundMap(a:_createTabSound())a:
initBtnInfo()a:onBtnCallback()end function _createEventTab(a)local b={}b["Button_exit"]=function()a._cb()a:close()end return
b end _B(_M,"_createTabSound",1938)function _cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool(
"GeneralBookUpSelectCell")if d~=nil then return d end d=GeneralBookUpSelectCell:new()d:setCellType("GeneralBookUpSelectCell")
return d end _B(_M,"dispose",224)function initBtnInfo(a)a.tabButtons=TabButtonList:new()a.tabButtons:
setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons
:setAllDefaultSound()local b={}b[a.btnBingFuFragment]=function()a:onBtnCallback()end a.tabButtons:setButtons(b)a.tabButtons:
setDefaultSelect(a.btnBingFuFragment)end function onBtnCallback(a)local b=g.databaseManager.generalBookInfoReader:getRowById(
a.id)local c=b.bingfu_id local d={}for e,f in ipairs(c)do local h=g.mainData.bingFuData.bingFuMap[f]local i=h.dbItem.
fragment_id[1][1]local j=g.mainData.bagData:getNumByTempId(i)if j>0 and h.isActivate then local k={i,j,b.exp,function(b)a.
_cb(b)a:close()end}table.insert(d,k)end end a._listViewAdapter:resetData(d)end end)_R(
"game/modules/generalBook/GeneralBookViewPanel",function(...)module(...,_SU"BasePanel",_PS)GeneralBookViewSkillTitle=_RM
"generalBook.component.GeneralBookViewSkillTitle"GeneralBookViewAttrTitle=_RM"generalBook.component.GeneralBookViewAttrTitle"
GeneralBookViewSkillCell=_RM"generalBook.component.GeneralBookViewSkillCell"GeneralBookViewAttrCell=_RM
"generalBook.component.GeneralBookViewAttrCell"_B(_M,"ctor",3529)function getName(a)return g.panelNameConst.
generalBookViewPanel end function initLayout(a)a.panel=g.baseJsonUI:new("UI_general_book_preview")a.panel:setTouchEnabled(
false)a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_attr")end function initData(a)local b=
GeneralBookViewAttrTitle:new()a.listView:pushBackCustomItem(b)local c=g.mainData.generalBookData.attrList or{}for d=1,#c,2 do
local e=GeneralBookViewAttrCell:new()e:setData({c[d],c[d+1]})a.listView:pushBackCustomItem(e)end local f=
GeneralBookViewSkillTitle:new()a.listView:pushBackCustomItem(f)local h=g.mainData.generalBookData.generalBookMap or{}for i,j in ipairs(h)do local k=j:getMaxSkillLv()if k>0 then local l=GeneralBookViewSkillCell:new()local m=j.dbItem.all_skill_des[k]local
n=j.dbItem.suit_gift[k][2]l:setData({n,m})a.listView:pushBackCustomItem(l)end end end _B(_M,"dispose",224)function getName(a)
return g.panelNameConst.generalBookViewPanel end end)_R("game/modules/generalBook/component/GeneralBookAttrCell",function(...
)module(...,_SU"BaseListViewCell",_PS)function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_general_book_info_att_cell")a
.labelName=a.panel:getUIByName("Label_attrName")a.labelNum=a.panel:getUIByName("Label_attr")a:addChild(a.panel)end function
setData(a,b,c)super.setData(a,b,c)a.labelName:setText(b[1])a.labelNum:setText(b[2])end _B(_M,"dispose",224)end)_R(
"game/modules/generalBook/component/GeneralBookAttrUpCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(a)
super.ctor(a)a.panel=g.baseJsonUI:new("UI_general_book_levelUp_att_cell")a.labelName=a.panel:getUIByName("Label_attrName1")a.
labelNum=a.panel:getUIByName("Label_attr1")a.labelAdd=a.panel:getUIByName("Label_attrAdd1")a:addChild(a.panel)end function
setData(a,b,c)super.setData(a,b,c)a.labelName:setText(b[1])a.labelNum:setText(b[2])a.labelAdd:setText(b[3])end _B(_M,
"dispose",224)end)_R("game/modules/generalBook/component/GeneralBookSkillCell",function(...)module(...,_SU"BaseUI",_PS)
function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_general_book_info_skill_cell")a.labelName=a.panel:getUIByName(
"Label_skill_name")a.labelDes=a.panel:getUIByName("Label_skill_des")a.labelUnlock=a.panel:getUIByName("Label_unlock")a.
imageTitle=a.panel:getUIByName("Image_6")a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b)a._data=b a.
giftId=b[1]a.height=b[2]or 134 a.level=b[3]local c=g.databaseManager.herogiftReader:getRowById(b[1])a.labelName:setText(c.
name)a.labelDes:setText(c.des)if a.level then a.labelUnlock:setText(string.format(lang("translate_2800"),a.level))else a.
labelUnlock:setText("")a.labelDes:setColor(ccc3(0x52,0xf9,0x1e))end local d=a.panel:getSize().height-a.height a:setSize(
CCSize(a.panel:getSize().width,a.height))a.labelName:setPositionY(a.labelName:getPositionY()-d)a.labelDes:setPositionY(a.
labelDes:getPositionY()-d)a.labelUnlock:setPositionY(a.labelUnlock:getPositionY()-d)a.imageTitle:setPositionY(a.imageTitle:
getPositionY()-d)end _B(_M,"addItemIcon",6475,"createInstance",239)end)_R(
"game/modules/generalBook/component/GeneralBookUpSelectCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(
a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_general_book_item")a.img_icon=a.panel:getUIByName("Image_item")a.lb_name=a.panel:
getUIByName("Label_name")a.bt_go=a.panel:getUIByName("Button_show")a.labelExp=a.panel:getUIByName("Label_num")a.bt_go:
enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:addChild(a.panel)a:setSize(a.
panel:getSize())a.panel:addTouchBeginSoundMap(a:createTabSound())a.panel:addEvent(a:createTabEvent())end function setData(a,b
,c)super.setData(a,b,c)a._data=b a.id=b[1]a.num=b[2]a.exp=b[3]a.cb=b[4]local d=g.databaseManager.bingFuFragmentInfoReader:
getRowById(b[1])a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))a.lb_name:setText(d.name)a.
labelExp:setText(a.exp)a:addItemIcon({dbItem=d,num=a.num})end _B(_M,"addItemIcon",6475)function createTabEvent(a)local b={}b[
"Button_show"]=function()a:selected()end return b end _B(_M,"createTabSound",1971)function selected(a)a.cb(a.id)end _B(_M,
"setSelected",2,"cancelSelected",2)end)_R("game/modules/generalBook/component/GeneralBookViewAttrCell",function(...)module(
...,_SU"BaseUI",_PS)function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_general_book_preview_att_cell")a.labelName1=a.
panel:getUIByName("Label_attrName1")a.labelValue1=a.panel:getUIByName("Label_attr1")a.labelName2=a.panel:getUIByName(
"Label_attrName2")a.labelValue2=a.panel:getUIByName("Label_attr2")a:addChild(a.panel)a:setSize(a.panel:getSize())end function
setData(a,b)a._data=b a.attr1=b[1]a.attr2=b[2]local c=g.databaseManager.affixReader:getName(b[1][1])local d=g.databaseManager
.affixReader:getShowValue(b[1][1],b[1][2]or 0)a.labelName1:setText(c)a.labelValue1:setText(d)if a.attr2 then local e=g.
databaseManager.affixReader:getName(b[2][1])local f=g.databaseManager.affixReader:getShowValue(b[2][1],b[2][2]or 0)a.
labelName2:setText(e)a.labelValue2:setText(f)else a.labelName2:setText("")a.labelValue2:setText("")end end _B(_M,
"addItemIcon",6475,"createInstance",239)end)_R("game/modules/generalBook/component/GeneralBookViewAttrTitle",function(...
)module(...,_SU"BaseUI",_PS)function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_general_book_preview_attTitle")a:
addChild(a.panel)a:setSize(a.panel:getSize())end _B(_M,"createInstance",239)end)_R(
"game/modules/generalBook/component/GeneralBookViewSkillCell",function(...)module(...,_SU"BaseUI",_PS)function ctor(a)super.
ctor(a)a.panel=g.baseJsonUI:new("UI_general_book_preview_skill_cell")a.labelName=a.panel:getUIByName("Label_skill_name")a.
labelDes=a.panel:getUIByName("Label_skill_des")a.imageTitle=a.panel:getUIByName("Image_6")a:addChild(a.panel)a:setSize(a.
panel:getSize())end function setData(a,b)a._data=b a.giftId=b[1]a.height=b[2]or 140 local c=g.databaseManager.herogiftReader:
getRowById(b[1])a.labelName:setText(c.name)a.labelDes:setText(c.des)local d=a.panel:getSize().height-a.height a:setSize(
CCSize(a.panel:getSize().width,a.height))a.labelName:setPositionY(a.labelName:getPositionY()-d)a.labelDes:setPositionY(a.
labelDes:getPositionY()-d)a.imageTitle:setPositionY(a.imageTitle:getPositionY()-d)end _B(_M,"createInstance",239)end)_R(
"game/modules/generalBook/component/GeneralBookViewSkillTitle",function(...)module(...,_SU"BaseUI",_PS)function ctor(a)super.
ctor(a)a.panel=g.baseJsonUI:new("UI_general_book_preview_skillTitle")a:addChild(a.panel)a:setSize(a.panel:getSize())end _B(_M
,"createInstance",239)end)
