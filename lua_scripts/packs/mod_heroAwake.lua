local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P
.su local _RM=_P.rm local _RU=_P.ru _R("game/modules/heroAwake/HeroAwakeAttrPanel",function(...)module(...,_SU"BasePanel",_PS
)HeroAwakeAttrItemGift=_RM"heroAwake.component.HeroAwakeAttrItemGift"HeroAwakeAttrItemAttr=_RM
"heroAwake.component.HeroAwakeAttrItemAttr"_B(_M,"ctor",3757)function initLayout(a)a.panel=g.baseJsonUI:new("UI_awake_des")a:
addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_tupodesc")local b=HeroAwakeAttrItemAttr:new()b:setData(a.args)a.
listView:pushBackCustomItem(b)local c=HeroAwakeAttrItemGift:new()c:setData({a.args["gift_id"]})a.listView:pushBackCustomItem(
c)end function getName(a)return g.panelNameConst.heroAwakeAttrPanel end end)_R("game/modules/heroAwake/HeroAwakeNewHeroPanel"
,function(...)module(...,_SU"BasePanel",_PS)HeroAwakeAttrItemGift=_RM"heroAwake.component.HeroAwakeAttrItemGift"
HeroAwakeAttrItemSkill=_RM"heroAwake.component.HeroAwakeAttrItemSkill"LihuiSprite=_RU"lihui.LihuiSprite"_B(_M,"ctor",3759)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_awake_newhero_panel")a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)a:addWidget(a.panel)a.label_heroname=a.panel:getUIByName(
"Label_heroname")a.listView=a.panel:getUIByName("ListView_newhero_des")a.panel_hero=a.panel:getUIByName("Panel_hero")if(not a
.heroInfo["isProtagonist"])then local b=HeroAwakeAttrItemSkill:new()b:setData(a.heroInfo)a.listView:pushBackCustomItem(b)end
local c=HeroAwakeAttrItemGift:new()local d={}for e,f in ipairs(a.heroInfo["record"]["awake_gift_ids"])do table.insert(d,f[2])
end c:setData(d)a.listView:pushBackCustomItem(c)a.label_heroname:setText(a.heroInfo["record"]["awake_name"]or a.heroInfo:
getName())local h=ccc3(g.qualityColourConst.getColourByQualityId(6))a.label_heroname:setColor(h)a:addLihuiSprite()end _B(_M,
"addLihuiSprite",6327)function getName(a)return g.panelNameConst.heroAwakeNewHeroPanel end end)_R(
"game/modules/heroAwake/HeroAwakeOkPanel",function(...)module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)_B(_M,
"parseArgs",3227,"updateValue",8250,"getName",416)end)_R("game/modules/heroAwake/HeroAwakePanel",function(...)module(...,_SU
"BasePanel",_PS)BaseRotateList=_RU"rotateList.BaseRotateList"HeroAwakeRotateItem=_RM"heroAwake.HeroAwakeRotateItem"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"LihuiSprite=_RU"lihui.LihuiSprite"HeroAwakeUtil=_RM"heroAwake.HeroAwakeUtil"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"HeroProgressHeroSlot=_RM
"heroFormation.component.HeroProgressHeroSlot"HeroProxy=_RM"hero.HeroProxy"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"function ctor(a,b,c)super.ctor(a,b,c) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.
proxy=a.HeroProxy:ins()a:regNote()a:loadRes()a.heroInfo=c a:initLayout()a._effect_util=a.ArmSucessEffectUtil:new()a.
_effect_util:regPanel(a.panel)a.awake_rank_num=a:getMainData().userdata.currentConfig["awake_rank_level"][1]a:hideUI()end function getMainData(a)return g.mainData end function getPanelConst(a)return g.panelNameConst end function getNoteConst(a)return g.noteConst end function
hideUI(a)if(a.heroInfo["quality"]==5)then a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a.panel_item3:
setVisible(false)a.button_awake:setVisible(false)if a.btn_quickAwake then a.btn_quickAwake:setVisible(false)end a.label_awake_condition:setText(lang("translate_981"))end end function
dispose(a)a:removeNote()a:removeRes()if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a:
removeLihuiSprite()if(a.heroInfo["formationPos"]~=nil)then sendNotification(a:getNoteConst().HERO_AWAKE_PANEL_CLOSE)end super.
dispose(a)end function showFinished(a)super.showFinished(a)a:initRotateList()a:addResourceUI()a:addLihuiSprite()end _B(_M,
"regNote",1430,"removeNote",841)function loadRes(a)g.assetManager:loadRes("common/juexingguangqiuTX")g.assetManager:loadRes(
"common/wjlihuisjTX_renwu")g.assetManager:loadRes("heroStar/zhanxingTX_bomb")g.assetManager:loadRes("heroStar/tishidianliang"
)end function removeRes(a)g.assetManager:removeRes("common/juexingguangqiuTX")g.assetManager:removeRes(
"common/wjlihuisjTX_renwu")g.assetManager:removeRes("heroStar/zhanxingTX_bomb")g.assetManager:removeRes(
"heroStar/tishidianliang")end _B(_M,"onBagChange",187)function addResourceUI(a,b)if(a._resourcesUI==nil)then a._resourcesUI=
ResourcesUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.
priceTypeConst.ITEM,10031}})end end _B(_M,"addLihuiSprite",5923,"removeLihuiSprite",4491)function updateLihuiSprite(a)if(a.heroInfo.is_awakeChange)then local nid=a.heroInfo:getLihuiId()if nid and(not a.armature or a.armature._id~=nid)then a:removeLihuiSprite()a:addLihuiSprite()end end end function initLayout(a)a.panel=g.baseJsonUI
:new("UI_awake")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.
panel_wujianglihui=a.panel:getUIByName("Panel_wujianglihui")a.label_heroname=a.panel:getUIByName("Label_heroname")a.
button_awake=a.panel:getUIByName("Button_awake")a.button_awake:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)if a.button_awake and a.button_awake.clone then local qb=a.button_awake:clone()local px,py=a.button_awake:getPosition()a.button_awake:setPosition(ccp(px-95,py))qb:setName("Button_quickAwake")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickAwake()end end)a.button_awake:getParent():addChild(qb,10)a.btn_quickAwake=qb end a.label_num1=a.
panel:getUIByName("Label_num1")a.label_num2=a.panel:getUIByName("Label_num2")a.label_num3=a.panel:getUIByName("Label_num3")a.
panel_item1=a.panel:getUIByName("Panel_item1")a.panel_item2=a.panel:getUIByName("Panel_item2")a.panel_item3=a.panel:
getUIByName("Panel_item3")a.label_level_before=a.panel:getUIByName("Label_level_before")a.label_level_after=a.panel:
getUIByName("Label_level_after")a.label_awake_condition=a.panel:getUIByName("Label_awake_condition")a.panel_awake_gift=a.
panel:getUIByName("Panel_awake_gift")a.label_gift_name=a.panel:getUIByName("Label_gift_name")a.label_gift_des=a.panel:
getUIByName("Label_gift_des")a.panel_attr_after=a.panel:getUIByName("Panel_attr_after")for b=1,4 do a["label_attr_name"..b]=a
.panel:getUIByName("Label_attr_name"..b)a["label_attr_before"..b]=a.panel:getUIByName("Label_attr_before"..b)a[
"label_attr_after"..b]=a.panel:getUIByName("Label_attr_after"..b)end a.image_level_staron1=a.panel:getUIByName(
"Image_level_staron1")a.image_level_staron2=a.panel:getUIByName("Image_level_staron2")a.image_level_staron3=a.panel:
getUIByName("Image_level_staron3")a.image_level_staron4=a.panel:getUIByName("Image_level_staron4")a.image_rank_ball=a.panel:
getUIByName("Image_rank_ball")for c=1,5 do a["label_star_"..c]=a.panel:getUIByName("Label_star_"..c)end a.panel_levelup=a.
panel:getUIByName("Panel_levelup")a.image_levelup_bg=a.panel:getUIByName("Image_levelup_bg")a:initStar()a:initSlot()a:
updateValue()a:updateStar()a:updateMaterials()end function initStar(a)a.star_pos_list={}for b=1,4 do local c,d=a[
"image_level_staron"..b]:getPosition()a.star_pos_list[b]={c,d}local e=CCArmature:create("tishidianliang")e:setPosition(ccp(c,
d))e:setScale(0.8)a["tishidianliang"..b]=e a.panel_levelup:addNode(e)local f=e:getAnimation()f:setSpeedScale(0.5)f:
playWithIndex(0,-1,-1,1)end end function initSlot(a)local b=a.HeroProgressItemSlot:new()b:regUi(a.panel_item1)a["slot_item"]=
b local c=a.HeroProgressHeroSlot:new()c:regUi(a.panel_item2)a["slot_hero"]=c local d=a.HeroProgressItemSlot:new()d:regUi(a.
panel_item3)a["slot_item2"]=d end function initRotateList(a)local b=a.awake_rank_num a._astrolabeListItemAdapter=
BaseRotateList:new(a:getTouchPriority()-1,{240,125,350,350})a.panel_wujianglihui:addChild(a._astrolabeListItemAdapter)a.
_astrolabeListItemAdapter:setScrollingScale(0.6,1)a._astrolabeListItemAdapter:setScrollingReSpeed(10)a.
_astrolabeListItemAdapter:setScrollingMoveMultipleAngle(true)a._astrolabeListItemAdapter:setIsCirculation(true)a.
_astrolabeListItemAdapter:regCb(a._moveCb,a,a._moveEndCb,a)a._astrolabeListItemAdapter:regUI(a.HeroAwakeRotateItem,360/b,220,
80)local c={}for d=1,b do table.insert(c,{level=d,heroInfo=a.heroInfo})end a._astrolabeListItemAdapter:resetData(c)a.
_astrolabeListItemAdapter:jumpToIndex(math.min(a.heroInfo["awake_rank"]+1,b))end function updateMaterials(a)if(a.heroInfo:
isAwakeMax())then a.panel_item1:setVisible(false)a.label_num1:setVisible(false)a.panel_item2:setVisible(false)a.label_num2:
setVisible(false)a.panel_item3:setVisible(false)a.label_num3:setVisible(false)return end local b=a.heroInfo.awake_level_index
+1 local md=a:getMainData()local c=a.heroInfo["record"]["awake_item_cost"][b]local d=a.heroInfo["record"]["awake_hero_cost"][b]if(c and c[2]>0)then a
.panel_item1:setVisible(true)a.label_num1:setVisible(true)local e,f=c[1],c[2]a["slot_item"]:addContent(e)local o1=md.bagData:getNumByTempId(e)a.label_num1:
setText(string.format("%s/%s",o1,f))if(o1<f)then a.
label_num1:setColor(ccc3(0xdc,0x37,0x37))else a.label_num1:setColor(ccc3(0xce,0xba,0xad))end else a.panel_item1:setVisible(
false)a.label_num1:setVisible(false)end if(d and d[2]>0)then a.panel_item2:setVisible(true)a.label_num2:setVisible(true)local
h,i=d[1],d[2]a["slot_hero"]:addContent(h)local o2=md.herosData:getProgressHeroNum(h)a.label_num2:setText(string.format("%s/%s",o2
,i))if(o2<i)then a.label_num2:setColor(ccc3(0xdc,0x37,0x37))else a.label_num2:
setColor(ccc3(0xce,0xba,0xad))end else a.panel_item2:setVisible(false)a.label_num2:setVisible(false)end if(a.heroInfo[
"record"]["awake_new_item_id"]and#a.heroInfo["record"]["awake_new_item_id"]>0)then local j=a.heroInfo["record"][
"awake_new_item_id"][b]if(j and j[2]and j[2]>0)then a.panel_item3:setVisible(true)a.label_num3:setVisible(true)local k,l=j[1],j[2]a["slot_item2"]:addContent(k)local o3=md.bagData:getNumByTempId(k)a.label_num3:setText(string.
format("%s/%s",o3,l))if(o3<l)then a.label_num3:setColor(
ccc3(0xdc,0x37,0x37))else a.label_num3:setColor(ccc3(0xce,0xba,0xad))end else a.panel_item3:setVisible(false)a.label_num3:
setVisible(false)end else a.panel_item3:setVisible(false)a.label_num3:
setVisible(false)end end function updateValue(a)a.label_heroname:setText(a.heroInfo:getName())local b=ccc3(g.
qualityColourConst.getColourByQualityId(a.heroInfo.record["init_quality"]))a.label_heroname:setColor(b)local c,d=a.heroInfo:
getAwakeRankAndLevel()local e,f=a.heroInfo:getNextAwakeRankAndLevel()a.is_level_up=f>d a.label_level_before:setText(string.
format(lang("translate_982"),c,d))a.label_level_after:setText(string.format(lang("translate_982"),e,f))a:updateAttrBefore()a:
updateAttrAfter()a:updateDes()a:updateGift()end function updateAttrBefore(a)local b=a.heroInfo:getShowBaseAttr()local c,d=a.
heroInfo:getAwakeRankAndLevel()local e=a.HeroAwakeUtil:getAttr(a.heroInfo,c,d)a.attrMap_before=e for f=1,4 do local h=b[f]
local i=g.databaseManager.affixReader:getName(h)a["label_attr_name"..f]:setText(i)a["label_attr_before"..f]:setText(e[h])end
end function updateAttrAfter(a)if(a.heroInfo:isAwakeMax())then a.panel_attr_after:setVisible(false)return end local b=a.
heroInfo:getShowBaseAttr()local c,d=a.heroInfo:getNextAwakeRankAndLevel()local e=a.HeroAwakeUtil:getAttr(a.heroInfo,c,d)a.
attrMap_after=e for f=1,4 do local g=b[f]a["label_attr_after"..f]:setText(e[g])if(e[g]>a.attrMap_before[g])then a[
"label_attr_after"..f]:setColor(ccc3(0x2f,0xf1,0x35))else a["label_attr_after"..f]:setColor(ccc3(0xff,0xf8,0xd0))end end end
function updateGift(a)if(a.heroInfo:isAwakeMax())then a.panel_awake_gift:setVisible(false)return end local b,c=a.heroInfo:
getNextAwakeGift()if(b)then local d=g.databaseManager.herogiftReader:getRowById(b)a.panel_awake_gift:setVisible(true)a.
label_gift_name:setText(string.format(lang("translate_983"),d["name"],c))a.label_gift_des:setText(d["des"])else a.
panel_awake_gift:setVisible(false)end end function updateDes(a)if(a.heroInfo:isAwakeMax())then a.label_awake_condition:
setText(lang("translate_984"))a.label_awake_condition:setColor(ccc3(0xce,0xba,0xad))a.button_awake:setVisible(false)if a.btn_quickAwake then a.btn_quickAwake:setVisible(false)end return
end local b=a.heroInfo:getAwakeLimit()if(b)then if(a.heroInfo:isAwakeLimit())then a.label_awake_condition:setText(string.
format(lang("translate_868"),b[2],b[1]))else a.label_awake_condition:setText(" ")end else a.label_awake_condition:setText(" "
)end end _B(_M,"updateStar",8204)function createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b[
"Button_awake"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Panel_item1"]=58 b[
"Panel_item2"]=58 b["Panel_item3"]=58 return b end function createEventTable(a)local b={}b["Button_back"]=function()a:close()
end b["Button_awake"]=function()a:onButtonAwake()end b["Button_yulan"]=function()a:onButtonYulan()end b["Panel_item1"]=
function()a:onPanelItem1()end b["Panel_item2"]=function()a:onPanelItem2()end b["Panel_item3"]=function()a:onPanelItem3()end
return b end function onPanelItem1(a)local b=a.heroInfo.awake_level_index+1 local c=a.heroInfo["record"]["awake_item_cost"][b
]if(c)then local d,e=c[1],c[2]g.moduleManager.open(a:getPanelConst().bagGuidePanel,{type="item",data=d})end end function
onPanelItem2(a)local b=a.heroInfo.awake_level_index+1 local c=a.heroInfo["record"]["awake_hero_cost"][b]if(c)then local d,e=c
[1],c[2]g.moduleManager.open(a:getPanelConst().bagGuidePanel,{type="hero",data=d})end end function onPanelItem3(a)if(a.
heroInfo["record"]["awake_new_item_id"]and#a.heroInfo["record"]["awake_new_item_id"]>0)then local b=a.heroInfo.
awake_level_index+1 local c=a.heroInfo["record"]["awake_new_item_id"][b]if(c)then local d,e=c[1],c[2]g.moduleManager.open(a:getPanelConst().bagGuidePanel,{type="item",data=d})end end end _B(_M,"setCanOperate",2150)function onButtonYulan(a)g.
moduleManager.open(a:getPanelConst().heroAwakeNewHeroPanel,a.heroInfo)end function onButtonAwake(a)if(a.proxy:isCanAwake(a.
heroInfo,true)==false)then return end a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after local b=nil
if(a.is_level_up)then b=function()a:showAttrEffect()a:updateStar()end else b=function()a:showRotateItemOK(a.heroInfo[
"awake_rank"])end end local c=function()a:updateValue()a:updateMaterials()a:updateLihuiSprite()b()end a:setCanOperate(false)a.proxy:sendAwake(a.
heroInfo,c)end function onQuickAwake(a)if a._quickAwake then return end if not a.heroInfo then return end a._quickAwake=true a._quickAwakeSteps=0 local function done()local n=a._quickAwakeSteps or 0 a._quickAwake=false if not tolua.isnull(a.panel)then a:updateValue()a:updateMaterials()a:updateStar()a:updateLihuiSprite()if a._astrolabeListItemAdapter and not tolua.isnull(a._astrolabeListItemAdapter)then for d=1,a.awake_rank_num do local e=a._astrolabeListItemAdapter:getCellByIndex(d)if e then e:updateState(a.heroInfo["awake_rank"]>=d)end end a._astrolabeListItemAdapter:jumpToIndex(math.min(a.heroInfo["awake_rank"]+1,a.awake_rank_num))end a:setCanOperate(true)end if n>0 then a.FormationTipUtil:showFcTip()g.alertSuspend:showAlert("Đã giác tỉnh nhanh +"..n.." cấp!")end end local function step()if tolua.isnull(a.panel)or not a.heroInfo or a._quickAwakeSteps>=50 then done()return end local tip=(a._quickAwakeSteps==0)if a.proxy:isCanAwake(a.heroInfo,tip)==false then done()return end a:setCanOperate(false)a.proxy:sendAwake(a.heroInfo,function()a._quickAwakeSteps=(a._quickAwakeSteps or 0)+1 step()end)end step()end function showAttrEffect(a)local b=a.star_pos_list[a.heroInfo["awake_level"]]if b then local c=UIEffectUtil:
playArmatureOnce("zhanxingTX_bomb",nil,ccp(b[1],b[2]),1,a.panel_levelup)if c then c:setScale(0.8)end end local d=function()a.FormationTipUtil:
showFcTip()end local e=a.heroInfo["awake_level_attr_index"]local f=a.heroInfo.record["awake_level_up"][e]if f then a._effect_util:
playSucessEffect("shengji",1,{f},d,nil,nil)end a:setCanOperate(true)end function showRotateItemOK(a,b)a._astrolabeListItemAdapter
:scorllToIndex(b,function()a:onScrollFinish(b)end)end function onScrollFinish(a,b)local c=function()a:showAwakeOkPanel()a.
_astrolabeListItemAdapter:jumpToIndex(math.min(b+1,a.awake_rank_num))a:setCanOperate(true)end local d=function()a:updateStar(
)UIEffectUtil:playArmatureOnce("wjlihuisjTX_renwu",nil,ccp(20,140),1,a.armature,1,c)AudioEngine.playEffectByID(507)for d=1,a.
awake_rank_num do local e=a._astrolabeListItemAdapter:getCellByIndex(d)e:updateState(b>=d)end end UIEffectUtil:
playArmatureOnce("juexingguangqiuTX",nil,ccp(0,-30),1,a.panel_wujianglihui,2,d)UIEffectUtil:playArmatureOnce(
"juexingguangqiuTX",nil,ccp(0,0),1,a.image_rank_ball,2)g.util:shader(a.image_rank_ball,0,true)AudioEngine.playEffectByID(437)
end function showAwakeOkPanel(a)local b={}b["heroInfo"]=a.heroInfo b["attr_before"]=a.attrMap_before_temp b["attr_after"]=a.
attrMap_after_temp g.moduleManager.open(a:getPanelConst().heroAwakeOkPanel,b)a:setCanOperate(true)end function getName(a)
return a:getPanelConst().heroAwakePanel end end)_R("game/modules/heroAwake/HeroAwakeRotateItem",function(...)module(...,_SU
"BaseListViewCell",_PS)UIEffectUtil=_RU"UIEffectUtil"_B(_M,"ctor",1015)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_awake_rotate_item")a:addChild(a.panel)a.label_des=a.panel:getUIByName("Label_des")a.image_ball=a.panel:getUIByName(
"Image_ball")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())g.util.addLabelStrokeHex(
a.label_des,"11223b")UIEffectUtil:playFloat(a.image_ball,ccp(0,-5),ccp(0,5),0.85)end _B(_M,"createTabSound",1982,
"createEventTable",2650)function onImage(a)local b=a.heroInfo.heroAttrInfo.awake_giftMap[a.rank]g.moduleManager.open(g.
panelNameConst.heroAwakeAttrPanel,{rank=a.rank,heroInfo=a.heroInfo,gift_id=b})end function setData(a,b,c)super.setData(a,b,c)
a.heroInfo=b["heroInfo"]a.rank=b["level"]local d=lang("translate_979")a.label_des:setText(string.format(d,b["level"]))a.
image_ball:loadTexture(string.format("jsonUI/publicSource/button/public_button_awake_ball%s.png",b["level"]))if(a.heroInfo[
"awake_rank"]<b["level"])then g.util:shader(a.image_ball,1,true)else g.util:shader(a.image_ball,0,true)a.label_des:
setVisible(true)end end function updateState(a,b)if(not b)then g.util:shader(a.image_ball,1,true)else g.util:shader(a.
image_ball,0,true)a.label_des:setVisible(true)end end end)_R("game/modules/heroAwake/HeroAwakeUtil",function(...)module(...,
seeall("lib.Class"),_PS)function getAttr(a,b,c,d)local e=b["record"]local f={}local h=b["starInfo"]for i,j in pairs(e[
"base_attrs_map"])do a:_addValue(i,j*(1+h:getBasicPerAdd(i)),f)end for k,l in pairs(e["grow_attrs_map"])do l=l*(b["level"]-1)
a:_addValue(k,l*(1+h:getBasicPerAdd(k)),f)end for m,n in pairs(e["progress_attrs_map"])do n=n*b["evolve_level"]a:_addValue(m,
n*(1+h:getBasicPerAdd(m)),f)end for o,p in ipairs(e["awake_rank_up"])do local q=p[1]local r=p[2]*c a:_addValue(q,r,f)end
local s=c*(g.mainData.userdata.currentConfig["awake_rank_level"][2]-1)+d local alu=e["awake_level_up"]or{}for t=1,math.min(s,
#alu)do local u=alu[t]if type(u)=="table"then local v,w=u[1],u[2]a:_addValue(v,w,f)end end for x,y in pairs(f)do f[x]=math.
floor(y)end return f end _B(_M,"_addValue",2891)end)_R("game/modules/heroAwake/component/HeroAwakeAttrItemAttr",function(...
)module(...,_SU"BaseUI",_PS)HeroAwakeUtil=_RM"heroAwake.HeroAwakeUtil"_B(_M,"ctor",152)function initLayout(a)a.panel=g.
baseJsonUI:new("UI_awake_des_attr")a:addChild(a.panel)a:setSize(a.panel:getSize())end function setData(a,b)a.data=b a.panel:
getUIByName("Label_level_before"):setText(string.format(lang("translate_980"),b["rank"]-1))a.panel:getUIByName(
"Label_level_after"):setText(string.format(lang("translate_980"),b["rank"]))local c=b.heroInfo:getShowBaseAttr()local d=
HeroAwakeUtil:getAttr(b.heroInfo,b["rank"]-1,0)local e=HeroAwakeUtil:getAttr(b.heroInfo,b["rank"],0)for f=1,4 do local h=c[f]
local i=g.databaseManager.affixReader:getName(h)a.panel:getUIByName("Label_attr_name"..f):setText(i)a.panel:getUIByName(
"Label_attr_before"..f):setText(d[h]or 0)a.panel:getUIByName("Label_attr_after"..f):setText(e[h]or 0)end end _B(_M,
"createInstance",239)end)_R("game/modules/heroAwake/component/HeroAwakeAttrItemGift",function(...)module(...,_SU"BaseUI",_PS
)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_awake_des_tianfu")a:addChild(a.panel)a.titlePanel=a.
panel:getUIByName("Panel_4")a._container=a.panel:getUIByName("Panel_container")end _B(_M,"setData",7959,"_creatLabelName",
4894,"_creatLabelDes",6129,"createInstance",239)end)_A("game/modules/heroAwake/component/HeroAwakeAttrItemSkill",
"game/modules/counsellor/awake/component/CounsellorAwakeAttrItemSkill")
