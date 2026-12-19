local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P
.su local _RM=_P.rm local _RU=_P.ru _R("game/modules/godAnimal/trayGold/GodAnimalTrayGoldRoutePanel",function(...)module(...,
_SU"BasePanel",_PS)GodAnimalProxy=_RM"godAnimal.GodAnimalProxy"_B(_M,"dispose",224,"ctor",4576)function initLayout(a)a.panel=
g.baseJsonUI:new("UI_godAnimal_traygold_giftintro")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:updateUI()end function createEventTable(a)local b={}b["Button_atk"]=function()if a
.arm.trayGoldRoute==0 then g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,1,function()a.proxy:
godAnimalChooseTrayGoldRoute(a.arm,1,function()g.moduleManager.open(g.panelNameConst.godAnimalTrayGoldGiftPanel,{a.arm})a:
close()end)end})end end b["Button_def"]=function()if a.arm.trayGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
armTrayGoldChangeRoutePanel,{a.arm,2,function()a.proxy:godAnimalChooseTrayGoldRoute(a.arm,2,function()g.moduleManager.open(g.
panelNameConst.godAnimalTrayGoldGiftPanel,{a.arm})a:close()end)end})end end b["Button_nor"]=function()if a.arm.trayGoldRoute
==0 then g.moduleManager.open(g.panelNameConst.armTrayGoldChangeRoutePanel,{a.arm,3,function()a.proxy:
godAnimalChooseTrayGoldRoute(a.arm,3,function()g.moduleManager.open(g.panelNameConst.godAnimalTrayGoldGiftPanel,{a.arm})a:
close()end)end})end end b["Button_atkview"]=function()if a.arm.trayGoldRoute==0 then g.moduleManager.open(g.panelNameConst.
godAnimalTrayGoldGiftPanel,{a.arm,1})end end b["Button_defview"]=function()if a.arm.trayGoldRoute==0 then g.moduleManager.
open(g.panelNameConst.godAnimalTrayGoldGiftPanel,{a.arm,2})end end b["Button_norview"]=function()if a.arm.trayGoldRoute==0
then g.moduleManager.open(g.panelNameConst.godAnimalTrayGoldGiftPanel,{a.arm,3})end end return b end _B(_M,"createTabSound",
6062,"updateUI",2)function getName(a)return g.panelNameConst.godAnimalTrayGoldRoutePanel end end)_R(
"game/modules/godAnimal/trayGold/GodAnimalTrayGoldSkillTitle",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"createInstance",
199,"ctor",2331)function _initLayout(a)a.panel=g.baseJsonUI:new("UI_godAnimal_colorgold_tianfu_title")a.panel:getUIByName(
"Image_title"):loadTexture("jsonUI/publicSource/word/public_word_panjin_tianfu.png")a:addChild(a.panel)a:setSize(a.panel:
getSize())end _B(_M,"setData",36,"dispose",224)end)_R("game/modules/godAnimal/trayGold/GodAnimalTrayGoldUtil",function(...
)module(...,seeall("lib.Class"),_PS)function getTrayGoldAttr(a,b,c,d)local e=b["dbItem"]local f={}local h=g.mainData.userdata
.currentConfig["godAnimal_trayGold_number"]if c==h[1]then d=0 end local i=c*(h[2])+d local j=b.route or 0 for k=1,i do local
l=k local m=g.databaseManager.godAnimalTrayGoldUpReader:getRowById(l)local n=m["trayGold_atts"]or{}for o,p in pairs(n)do a:
_addValue(p[1],p[2],f)end local q=(m and m["attrs"..tostring(b.origin_quality or(e and e.quality)or 7)])or{}for r,s in pairs(q)do a:_addValue(s[1],s[2],f)end end local
t={}for u,v in pairs(f)do f[u]=math.floor(v)local w={}w[1]=u w[2]=math.floor(v)table.insert(t,w)end local x=function(a,b)
return a[1]<=b[1]end table.sort(t,x)return t,f end _B(_M,"_addValue",2891)end)_R(
"game/modules/godAnimal/upRedAndGold/GodAnimalGoldAttrPanel",function(...)module(...,_SU"BasePanel",_PS)
GodAnimalGoldAttrItemAttr=_RM"godAnimal.upRedAndGold.component.GodAnimalGoldAttrItemAttr"GodAnimalGoldAttrItemGift=_RM
"godAnimal.upRedAndGold.component.GodAnimalGoldAttrItemGift"GodAnimalGoldItemSkill=_RM
"godAnimal.upRedAndGold.component.GodAnimalGoldItemSkill"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.args=c a.item=c.item a.rank=c
.rank a:initLayout()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_gold_check")a:
addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_tupodesc")local b=a.panel:getUIByName("Label_title")b:setText(
lang("translate_2159"))local c=GodAnimalGoldAttrItemAttr:new()c:setData(a.args)a.listView:pushBackCustomItem(c)local d=a.item
:getQualityState()local e,f if d==1 then e=a.item.dbItem.red_gift[a.rank]else e=a.item.dbItem.gold_gift[a.rank]local h=g.
mainData.userdata.currentConfig["godAnimal_gold_number"]if a.rank==h[1]then f=a.item.dbItem.gold_skill end end if e then
local i=GodAnimalGoldAttrItemGift:new()i:setData({e},0,d)a.listView:pushBackCustomItem(i)end if f then local j=
GodAnimalGoldItemSkill:new()j:setData({f},{0})a.listView:pushBackCustomItem(j)end end function getName(a)return g.
panelNameConst.godAnimalGoldAttrPanel end end)_R("game/modules/godAnimal/upRedAndGold/GodAnimalGoldPreviewPanel",function(...
)module(...,_SU"BasePanel",_PS)GodAnimalRedAndGoldUtil=_RM"godAnimal.upRedAndGold.GodAnimalRedAndGoldUtil"UIEffectUtil=_RU
"UIEffectUtil"GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"GodAnimalGoldAttrItemGift=_RM
"godAnimal.upRedAndGold.component.GodAnimalGoldAttrItemGift"GodAnimalGoldItemSkill=_RM
"godAnimal.upRedAndGold.component.GodAnimalGoldItemSkill"GodAnimalGoldItemAttr=_RM
"godAnimal.upRedAndGold.component.GodAnimalGoldItemAttr"function dispose(a)if a.listView then a.listView:removeAllItems()end
a.item=nil a.godArmArmatrueView:dispose()super.dispose(a)end function ctor(a,b,c)super.ctor(a,b,c) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.item=c a:initLayout()a:
addGodAnimalView()a:initListView()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godanimal_gold_preview")a:addWidget(a.panel)a.panel_jewel=a.panel:getUIByName("Panel_jewel")a.lb_name=a.panel:
getUIByName("Label_jewelname")a.listView=a.panel:getUIByName("ListView_newjewel_des")a.lb_title=a.panel:getUIByName(
"Label_title")a.lb_title:setText(lang("translate_1901"))a.panel:getUIByName("Panel_2"):setTouchEnabled(false)a.panel:
getUIByName("Image_bg2"):setTouchEnabled(true)local b=""local c=nil if a.item:isGoldMax()then b=a.item["dbItem"]["name"]c=a.
item["dbItem"]["id"]a.new_record=a.item["dbItem"]else local d=a.item["dbItem"]["gold_id"]local e=g.itemFactory:getRecord(d)b=
e["name"]c=e["id"]a.new_record=e end if a.new_record.before_gold then a.red_record=g.itemFactory:getRecord(a.new_record.
before_gold)end a.lb_name:setText(b)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(7)))a.
godArmArmatrueView=GodAnimalArmatureView:new()a.panel_jewel:addChild(a.godArmArmatrueView)end function addGodAnimalView(a)if(
a.new_record["lh_id"])then a.godArmArmatrueView:addLihui(a.new_record["lh_id"])else a.godArmArmatrueView:addArmature(a.
new_record["motion_id"])end end function initListView(a)if a.listView then a.listView:removeAllItems()end local b=
GodAnimalRedAndGoldUtil:getGoldAttrData(a.new_record)local c=GodAnimalGoldItemAttr:new()c:setData(b)a.listView:
pushBackCustomItem(c)if a.red_record and#a.red_record["red_gift"]>0 then local d=GodAnimalGoldAttrItemGift:new()d:setData(a.
red_record["red_gift"],0,1)a.listView:pushBackCustomItem(d)end local e=GodAnimalGoldAttrItemGift:new()e:setData(a.new_record[
"gold_gift"])a.listView:pushBackCustomItem(e)local f=a.new_record.gold_skill if f then local g=GodAnimalGoldItemSkill:new()g:
setData({f})a.listView:pushBackCustomItem(g)end end function getName(a)return g.panelNameConst.godAnimalGoldPreviewPanel end
end)_R("game/modules/godAnimal/upRedAndGold/GodAnimalRedAndGoldOkPanel",function(...)module(...,_SM"armRed.ArmToRedOkPanel",
_PS)GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"jinengjiesuoTX="common/jinengjiesuoTX"_B(_M,"loadRes"
,2723,"removeRes",2724,"parseArgs",5281)function updateValue(a)a.title:loadTexture(string.format("%s%s.png",g.resPathConst.
PublicSource,"word/public_word_tupochenggong"))local b if a.skill_id then a.haveGift=true a.isSkill=true local c=g.
databaseManager.skillReader:getRowById(a.skill_id)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(
false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(5)a.iconQuality:loadTexture(a._frame)a.
iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(0.5,0.5))a.iconQuality:setScale(0)a.imgSkill=ImageView:
create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c[
"icon"]))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(0.5,0.5))a.
label_unlock:setText(" ")a.label_des:setText(" ")local d=c["desc"]for e,f in ipairs(c["des_replace"])do local h=
"local data;%s;return data"h=string.format(h,f)local i=loadstring(h)()local j="%[data"..e.."%]"d=string.gsub(d,j,i)end a.des=
d else local k=a.arm:getRedGoldGift()if k then a.haveGift=true local l=g.databaseManager.herogiftReader:getRowById(k)a.
label_unlock:setText(l["name"])a.label_des:setText(" ")a.des=l["des"]else a.haveGift=false a.panel_gift:setVisible(false)end
end a.labelName1:setColor(ccc3(0xff,0x8a,0x00))a.labelName2:setColor(ccc3(0xff,0x8a,0x00))local m,n if a.arm:getQualityState(
)==1 then m=a.arm["red_rank"]n=lang("translate_2156")a.labelName1:setText(string.format(n,m-1))a.labelName2:setText(string.
format(n,m))elseif a.arm:getQualityState()==2 then m=a.arm["gold_rank"]n=lang("translate_1777")if m==0 then a.labelName1:
setText(lang("translate_2157"))a.labelName2:setText(string.format(n,m))else a.labelName1:setText(string.format(n,m-1))a.
labelName2:setText(string.format(n,m))end elseif a.arm:getQualityState()==3 then a.labelName1:setText(string.format(lang(
"translate_1777"),a.arm["gold_rank"]-1))a.labelName2:setText(lang("translate_2158"))end a.attr_add={}for o=1,4 do local p=a[
string.format("label_attrName%s",o)]local q=a[string.format("label_attrBefore%s",o)]local r=a[string.format(
"label_attrAfter%s",o)]local s=a[string.format("label_num%s",o)]local t=a[string.format("image_point%s",o)]local u=a[string.
format("image_add%s",o)]local v=a.attr_after[o]if v then local w=v[1]local x=g.databaseManager.affixReader:getName(w)local y=
a.attr_before[w]or 0 local z=v[2]p:setText(x)q:setText(y)r:setText(z)s:setText(0)a.attr_add[o]=z-y t:setVisible(true)u:
setVisible(true)else p:setText("")q:setText("")r:setText("")s:setText("")t:setVisible(false)u:setVisible(false)end end end
_B(_M,"getSkillDes",6262,"getSkillValue",4143,"playEffect",7581,"_creatImage",5418,"addArmatureFirst",6826,"addArmature",7525
,"playSkillAction",7939)function getName(a)return g.panelNameConst.godAnimalRedAndGoldOkPanel end _B(_M,"close",2271)end)_R(
"game/modules/godAnimal/upRedAndGold/GodAnimalRedAndGoldPanel",function(...)module(...,_SU"BasePanel",_PS)
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"GodAnimalRedAndGoldUtil=_RM
"godAnimal.upRedAndGold.GodAnimalRedAndGoldUtil"AnimalStarView=_RM"pet.component.PetAdvanceStarView"
GodAnimalRedAndGoldItemSlot=_RM"godAnimal.upRedAndGold.component.GodAnimalRedAndGoldItemSlot"GodAnimalProxy=_RM
"godAnimal.GodAnimalProxy"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"UIEffectUtil=_RU"UIEffectUtil"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"function getName(a)return g.panelNameConst.godAnimalRedAndGoldPanel end function dispose(a)if
a._effect_util then a._effect_util:dispose()end a:removeNote()a:removeRes()a.proxy=nil a.select_level=nil a.item=nil a.
state_rank_data=nil a.can_up_grade=nil if a.godAnimalArmatrueView then a.godAnimalArmatrueView:dispose()a.
godAnimalArmatrueView=nil end super.dispose(a)sendNotification(g.noteConst.GODANIMAL_BACK_UPDATE)g.util:reload_scripts_dir(g.
scriptPath,"/game/modules/godAnimal")end function ctor(a,b,c) super.ctor(a) if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.item=c a.proxy=GodAnimalProxy:ins()a:regNote()a:loadRes()a:
initLayout()a:initData()end _B(_M,"regNote",1430,"removeNote",841)function loadRes(a)g.assetManager:loadRes(
"common/shenshoushengjinTX_fazhen_ui")g.assetManager:loadRes("common/shenshoushengjinTX_fazhen_up")g.assetManager:loadRes(
"common/shenshoushengjinTX_dianji")g.assetManager:loadRes("common/shenshoushengjinTX_zhuzi")g.assetManager:loadRes(
"common/shenshoushengjinTX_hongbaoshi")end function removeRes(a)g.assetManager:removeRes(
"common/shenshoushengjinTX_fazhen_ui")g.assetManager:removeRes("common/shenshoushengjinTX_fazhen_up")g.assetManager:
removeRes("common/shenshoushengjinTX_dianji")g.assetManager:removeRes("common/shenshoushengjinTX_zhuzi")g.assetManager:
removeRes("common/shenshoushengjinTX_hongbaoshi")end function initLayout(a)a.panel=g.baseJsonUI:new("UI_godanimal_gold_main")
a:addWidget(a.panel)a.panel_bigIcon=a.panel:getUIByName("Panel_spine")a.lb_type=a.panel:getUIByName("Label_rank")a.
panel_item1=a.panel:getUIByName("Panel_item1")a.lb_cost_item1=a.panel:getUIByName("Label_num1")a.panel_item2=a.panel:
getUIByName("Panel_item2")a.lb_cost_item2=a.panel:getUIByName("Label_num2")a.lb_name=a.panel:getUIByName("Label_name")a.
lb_grade=a.panel:getUIByName("Label_pinji")a.lb_level_before=a.panel:getUIByName("Label_level_before")a.lb_level_after=a.
panel:getUIByName("Label_level_after")a.panel_attr_before=a.panel:getUIByName("Panel_attr_befor")for b=1,4 do a[
"lb_attr_before"..b]=a.panel:getUIByName("Label_attr_before"..b)a["lb_attr_name"..b]=a.panel:getUIByName("Label_attr_name"..b
)end a.panel_attr_after=a.panel:getUIByName("Panel_attr_after")for c=1,4 do a["lb_attr_after"..c]=a.panel:getUIByName(
"Label_attr_after"..c)end a.lb_attrs_all=a.panel:getUIByName("Label_attrs_all")a.bt_show=a.panel:getUIByName("Button_yulan")a
.bt_gold=a.panel:getUIByName("Button_achievement_finish")if a.bt_gold and a.bt_gold.clone then local qb=a.bt_gold:clone()local px,py=a.bt_gold:getPosition()a.bt_gold:setPosition(ccp(px-95,py))qb:setName("Button_quickGold")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickGold()end end)a.bt_gold:getParent():addChild(qb,10)a.btn_quickGold=qb end a.img_gift_unlock=a.panel:getUIByName("Image_giftUnlock")a.
panel_talent=a.panel:getUIByName("Panel_awake_gift")a.lb_talent_name=a.panel:getUIByName("Label_gift_name")a.lb_talent_des=a.
panel:getUIByName("Label_gift_des")a.img_cost=a.panel:getUIByName("Image_cost_coin")a.lb_cost=a.panel:getUIByName(
"Label_cost_coin")a.lb_condition=a.panel:getUIByName("Label_tipe")a.lb_wearer=a.panel:getUIByName("Label_equip")a.
panel_gold_attr=a.panel:getUIByName("Panel_gold_attr")a.panel_gold=a.panel:getUIByName("Panel_gold")for d=1,5 do a[
"img_gold_attr"..d]=a.panel:getUIByName("Image_gold_attr"..d)a["lb_gold_attr"..d]=a.panel:getUIByName("Label_gold_attr"..d)a[
"img_level"..d]=a.panel:getUIByName("Image_gold"..d)a["panel_gold_effect"..d]=a.panel:getUIByName("Panel_gold"..d)end a.
panel_three=a.panel:getUIByName("Panel_three")for e=1,3 do a["image_red_rank"..e]=a.panel:getUIByName("Image_stone"..e)a[
"panel_red_rank"..e]=a.panel:getUIByName("Panel_effect"..e)end a.panel_five=a.panel:getUIByName("Panel_five")for f=1,5 do a[
"image_gold_rank"..f]=a.panel:getUIByName("Image_five_stone"..f)a["panel_gold_rank"..f]=a.panel:getUIByName(
"Panel_five_effect"..f)end a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.
_effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel_bigIcon)a._star=AnimalStarView:new()a._star:regUI(a.
panel:getUIByName("Panel_star"),260)a.godAnimalArmatrueView=GodAnimalArmatureView:new()a.panel_bigIcon:addChild(a.
godAnimalArmatrueView)a.panel_effect_bg=a.panel:getUIByName("Panel_effect_bg")UIEffectUtil:playArmature(
"shenshoushengjinTX_fazhen_ui",nil,ccp(0,0),1,a.panel_effect_bg)a.armature_bg=CCArmature:create(
"shenshoushengjinTX_fazhen_up")a.panel_effect_bg:addNode(a.armature_bg)a:initSlot()a:addGodAnimalView()a:initJieItem()a:
initStone()end function updateArmatureBg(a)local b=a.state_rank_data.level+1 if a.item:isGoldMax()then b=6 end local c=
"shenshoushengjinTX_fazhen_"..b local d=a.armature_bg:getAnimation()d:play(c)for e=1,5 do if a.state_rank_data.level>=e then
if not a["item_jie"..e]:isVisible()then a["item_jie"..e]:setVisible(true)a["item_jie"..e]:getAnimation():playWithIndex(1)end
else a["item_jie"..e]:setVisible(false)end end if a.item:isGoldMax()then return end local f="image_gold_rank"local g=
"effect_five_"if a.state_rank_data.flag==1 then g="effect_three_"f="image_red_rank"end for h=1,a.state_rank_data.rank_limit[1
]do if a.state_rank_data.rank>=h then a[g..h]:setVisible(true)a[f..h]:setVisible(false)else a[g..h]:setVisible(false)a[f..h]:
setVisible(true)end end end _B(_M,"initSlot",4160)function initJieItem(a)for b=1,5 do local c=CCArmature:create(
"shenshoushengjinTX_zhuzi")a["panel_gold_effect"..b]:addNode(c,0)a["item_jie"..b]=c a["item_jie"..b]:setVisible(false)local d
=CCArmature:create("shenshoushengjinTX_dianji")a["panel_gold_effect"..b]:addNode(d,0)a["item_select"..b]=d a["item_select"..b
]:setVisible(false)end end function initStone(a)for b=1,3 do local c=a["panel_red_rank"..b]local d,e=a:getStoneEffectName()
local f=CCArmature:create(d)f:setPosition(ccp(100,110))f:getAnimation():playWithIndex(1)c:addNode(f,0)a["effect_three_"..b]=f
a["effect_three_"..b]:setVisible(false)end for g=1,5 do local h=a["panel_gold_rank"..g]local i,j=a:getStoneEffectName()local
k=CCArmature:create(i)k:setPosition(ccp(100,110))k:getAnimation():playWithIndex(1)h:addNode(k,0)a["effect_five_"..g]=k a[
"effect_five_"..g]:setVisible(false)end end function addGodAnimalView(a)if(a.item.dbItem["lh_id"])then a.
godAnimalArmatrueView:addLihui(a.item.dbItem["lh_id"])else a.godAnimalArmatrueView:addArmature(a.item.dbItem["motion_id"])end
local b=a.item.dbItem["gold_scale"]if b then a.godAnimalArmatrueView:setViewScale(b)end local c=a.item.dbItem["gold_offset"]
if#c>0 then a.godAnimalArmatrueView:setViewOffset(c[1],c[2])end end function initData(a)a.state_rank_data=a.proxy:
getStateRankData(a.item)a.select_level=a.state_rank_data.level+1 a:updateArmatureBg()a:updateValue()a:updateDes()a:
updateSelectTip()end function updateSelectTip(a)for b=1,5 do if a.select_level==b then a["item_select"..b]:setVisible(true)a[
"item_select"..b]:getAnimation():playWithIndex(0)else a["item_select"..b]:setVisible(false)end end end function updateDes(a)a
.lb_name:setText(a.item["dbItem"]["name"])local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))a.
lb_name:setColor(b)a.lb_grade:setText(string.format("%s",a.item["dbItem"]["item_class"]))a.lb_type:setText(string.format(
lang("translate_2161"),g.qualityColourConst.getQualityNameById(a.item.dbItem.quality)))a.lb_type:setColor(b)a.lb_wearer:
setVisible(false)a._star:setStarNum(a.item["star_level"])a:updateCondition()end function updateCondition(a)local b=g.mainData
.userdata.currentConfig if(a.item:isGoldMax())then a.lb_condition:setText(lang("translate_2162"))a.bt_gold:setVisible(false)
else local c,d=GodAnimalRedAndGoldUtil:getIsCanUpgrade(a.item,a.state_rank_data.flag)if c then a.can_up_grade=c a.
lb_condition:setText(" ")else a.lb_condition:setText(d)a.bt_gold:setVisible(false)end end end function updateValue(a)if a.
item:isGoldMax()then a.lb_level_before:setText(lang("translate_2158"))else local b=lang("translate_1772")if a.state_rank_data
.flag==1 then b=lang("translate_2163")end a.lb_level_before:setText(string.format(b,a.state_rank_data.rank,a.state_rank_data.
level))local c,d=a.state_rank_data.rank,a.state_rank_data.level local e,f if a.state_rank_data.flag==1 then e,f=a.item:
getNextRedRankAndLevel()else e,f=a.item:getNextGoldRankAndLevel()end a.is_level_up=f>d end a.lb_level_after:setText("")a:
updateGift()a:updateJieItem()a:updateMaterials()a:updateAttrValue()a:updateTips()end function updateMaterials(a)if(a.item:
isGoldMax())then a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a.lb_cost:setVisible(false)a.img_cost:
setVisible(false)return end local b=a.state_rank_data local c=b.rank_index+a.select_level local d=b.cost_item if d and d[c]
then local e=b.cost_num local f=1 for h,i in ipairs(d[c])do local j=e[c][h]if j>0 then a["panel_item"..f]:setVisible(true)a[
"slot_item"..f]:addContent(i)local k=g.mainData.bagData:getNumByTempId(i)local l=ccc3(0xff,0xf8,0xd0)if(k<j)then l=ccc3(0xdc,
0x37,0x37)end a["lb_cost_item"..f]:setText(string.format("%s/%s",k,j))a["lb_cost_item"..f]:setColor(l)f=f+1 end end for m=f,2
do a["panel_item"..m]:setVisible(false)end else a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)end local n=b.
cost_coin_num if n and n>0 then a.img_cost:setVisible(true)a.lb_cost:setVisible(true)a.lb_cost:setText(n)else a.img_cost:
setVisible(false)a.lb_cost:setVisible(false)end if a.can_up_grade then if a.select_level>a.state_rank_data.level+1 then a.
bt_gold:setVisible(false)else a.bt_gold:setVisible(true)end end end function updateGift(a)if(a.item:isGoldMax())then a.
panel_talent:setVisible(false)return end local b,c,d local e=false if a.state_rank_data.flag==1 then b,c=a.item:
getNextRedGift()d=lang("translate_2164")else b,c=a.item:getNextGoldGift()d=lang("ui_2842")if a.state_rank_data["rank_limit"][
1]==a.state_rank_data["rank"]+1 then e=true end end if e then a.img_gift_unlock:loadTexture(g.resPathConst.PublicSource..
"word/".."public_word_jinengjiesuo.png")local f=a.item["dbItem"].gold_skill if f then local h=g.databaseManager.skillReader:
getRowById(f)a.panel_talent:setVisible(true)a.lb_talent_name:setText(string.format(lang("translate_1774"),h["name"],a.
state_rank_data["rank_limit"][1]))a.lb_talent_des:setText(h["des"])end else if(b)then local i=g.databaseManager.
herogiftReader:getRowById(b)a.panel_talent:setVisible(true)a.lb_talent_name:setText(string.format(lang("translate_2165"),d,i[
"name"],c))a.lb_talent_des:setText(i["des"])else a.panel_talent:setVisible(false)end end end function updateTips(a)if(a.item:
isGoldMax())then a.panel_gold_attr:setVisible(false)g.util:shader(a["img_level5"],0)return end local b,c,d=a.state_rank_data.
rank,a.state_rank_data.level,a.state_rank_data.flag local e=GodAnimalRedAndGoldUtil:getTipsData(a.item,b,d)for f,h in ipairs(
e)do a["lb_gold_attr"..f]:setText(h["tip"])if c>=f then a["lb_gold_attr"..f]:setColor(ccc3(0x2f,0xf1,0x35))g.util:shader(a[
"img_gold_attr"..f],0)g.util:shader(a["img_level"..f],0)else a["lb_gold_attr"..f]:setColor(ccc3(0xce,0xba,0xad))g.util:
shader(a["img_gold_attr"..f],1)g.util:shader(a["img_level"..f],1)end end end function getRankMax(a)local b if a.
state_rank_data.flag==1 then b=g.mainData.userdata.currentConfig["godAnimal_red_number"]else b=g.mainData.userdata.
currentConfig["godAnimal_gold_number"]end return b[1],b[2]end function updateAttrValue(a)if a.item:isGoldMax()then a:
updateAttrLayer()a.lb_attrs_all:setText("")else local b,c,d,e local f=g.databaseManager.godAnimalGoldUpReader local h,i=a:
getRankMax()if a.state_rank_data.flag==1 then b,c=a.item:getNextRedRankAndLevel()d=lang("ui_4943")e=a.item["dbItem"][
"red_attr"]else b,c=a.item:getNextGoldRankAndLevel()d=lang("translate_28")e=a.item["dbItem"]["gold_attr"]end if b>=h then a.
lb_level_after:setText(string.format(lang("translate_2161"),d))elseif a.select_level==i then a.lb_level_after:setText(string.
format(lang("translate_2166"),d,a.state_rank_data.rank+1,0))else a.lb_level_after:setText(string.format(lang("translate_2166"
),d,b,a.select_level))end a:updateAttrLayer()end end function updateAttrLayer(a)a.panel_attr_before:setVisible(true)a.
lb_attrs_all:setText("")local b,c=a.state_rank_data.rank,a.state_rank_data.level local d=a.state_rank_data.flag local e,f=
GodAnimalRedAndGoldUtil:getAttr(a.item,b,c,d)a.attrMap_before=f if(a.item:isGoldMax())then a.lb_level_after:setText(" ")a.
panel_attr_after:setVisible(false)a.panel:getUIByName("Image_jiantou1"):setVisible(false)for h=1,4 do local i=e[h]if i then
local j=i[1]local k=i[2]local l=g.databaseManager.affixReader:getName(j)local m=g.databaseManager.affixReader:getShowValue(j,
k)a["lb_attr_name"..h]:setText(l)a["lb_attr_before"..h]:setText(m)else a["lb_attr_name"..h]:setText("")a["lb_attr_before"..h]
:setText("")end end return end a.panel_attr_after:setVisible(true)local n=GodAnimalRedAndGoldUtil:getAttr(a.item,b,a.
select_level,d)a.attrMap_after=n for o=1,4 do local p=n[o]if p then local q=p[1]local r=p[2]local s=g.databaseManager.
affixReader:getShowValue(q,r)local t=g.databaseManager.affixReader:getName(q)a["lb_attr_name"..o]:setText(t)local u=f[q]local
v=0 if u then v=g.databaseManager.affixReader:getShowValue(q,u)a["lb_attr_before"..o]:setText(v)else a["lb_attr_before"..o]:
setText("0")end a["lb_attr_after"..o]:setText(s-v)else a["lb_attr_name"..o]:setText("")a["lb_attr_before"..o]:setText("")a[
"lb_attr_after"..o]:setText("")end end end function createEventTable(a)local b={}b["Button_back"]=function()a:close()end b[
"Button_achievement_finish"]=function()a:onButtonAchievement()end b["Button_yulan"]=function()a:onButtonPreview()end b[
"Panel_item1"]=function()a:onPanelIcon(1)end b["Panel_item2"]=function()a:onPanelIcon(2)end for c=1,5 do b["Panel_touch"..c]=
function()a:onPanelLevel(c)end end for d=1,3 do b["Panel_three_touch"..d]=function()a:onPanelAttr(d)end end for e=1,5 do b[
"Panel_five_touch"..e]=function()a:onPanelAttr(e)end end return b end function createTabSound(a)local b={}b[
"Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b[
"Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function onPanelAttr(a,b)g.moduleManager.open(g.
panelNameConst.godAnimalGoldAttrPanel,{rank=b,item=a.item})end function onPanelIcon(a,b)local c=a.state_rank_data.cost_item
local d=a.state_rank_data.rank_index+a.select_level if c and c[d]then local e=c[d][b]if e then g.moduleManager.open(g.
panelNameConst.bagGuidePanel,{type="item",data=e})end end end function onButtonPreview(a)g.moduleManager.open(g.
panelNameConst.godAnimalGoldPreviewPanel,a.item)end function onPanelLevel(a,b)if a.state_rank_data.level>=b then return end a
.select_level=b a:updateMaterials()a:updateAttrValue()a:updateSelectTip()end function updateJieItem(a)if a.item:isGoldMax()
then a.panel_three:setVisible(false)a.panel_five:setVisible(false)return end local b=g.resPathConst.PublicSource.."bg/"..
"public_bg_shenshou_shitou2.png"local c=g.resPathConst.PublicSource.."bg/".."public_bg_shenshou_shitou.png"if a.
state_rank_data.flag==1 then a.panel_three:setVisible(true)a.panel_five:setVisible(false)for d=1,3 do if a.state_rank_data.
rank>=d then a["image_red_rank"..d]:loadTexture(b)else a["image_red_rank"..d]:loadTexture(c)end end else a.panel_three:
setVisible(false)a.panel_five:setVisible(true)for e=1,5 do if a.state_rank_data.rank>=e then a["image_gold_rank"..e]:
loadTexture(b)else a["image_gold_rank"..e]:loadTexture(c)end end end end _B(_M,"onBagChange",187)function setCanOperate(a,b)a
.bt_gold:setTouchEnabled(b)if a.btn_quickGold then a.btn_quickGold:setTouchEnabled(b)end end function onQuickGold(a)if a._quickGold then return end if not a.item then return end a._quickGold=true a._quickGoldSteps=0 a:setCanOperate(false)local function done()local n=a._quickGoldSteps or 0 a._quickGold=false if not tolua.isnull(a.panel)then a:setCanOperate(true)a.state_rank_data=a.proxy:getStateRankData(a.item)a.select_level=a.state_rank_data.level+1 a:updateValue()a:updateDes()a:updateArmatureBg()a:updateSelectTip()if a.btn_quickGold then a.btn_quickGold:setVisible(a.bt_gold:isVisible())end end if n>0 then g.alertSuspend:showAlert("Đã tăng cấp nhanh +"..n.." bậc!")end end local function step()if tolua.isnull(a.panel)or not a.item or a._quickGoldSteps>=50 or not a.bt_gold:isVisible()then done()return end a.state_rank_data=a.proxy:getStateRankData(a.item)a.select_level=a.state_rank_data.level+1 local ok=a.proxy:sendGodAnimalToRedGold(a.item,a.state_rank_data,function()a._quickGoldSteps=(a._quickGoldSteps or 0)+1 if not tolua.isnull(a.panel)then a.state_rank_data=a.proxy:getStateRankData(a.item)a.select_level=a.state_rank_data.level+1 a:updateValue()a:updateDes()a:updateArmatureBg()a:updateSelectTip()end step()end)if not ok then done()end end step()end function onButtonAchievement(a)a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.
attrMap_after local b=function()a:updateValue()a:updateDes()a:updateArmatureBg()a:updateSelectTip()end local c=nil if(a.
is_level_up)then c=function()a.state_rank_data=a.proxy:getStateRankData(a.item)a.select_level=a.state_rank_data.level+1 a:
playUpLevelEffect(b)end else c=function()local c=a.state_rank_data.flag local d=a.state_rank_data.rank a.state_rank_data=a.
proxy:getStateRankData(a.item)a.select_level=a.state_rank_data.level+1 a:playUpRankEffect(function()a:showUpGoldOkPanel()b()
end,c,d)end end if a.proxy:sendGodAnimalToRedGold(a.item,a.state_rank_data,c)then a:setCanOperate(false)end end function
playUpLevelEffect(a,b)local c=a.state_rank_data.level local d=a["img_level"..c]local e="shenshoushengjinTX_zhuzi"local f=8
AudioEngine.playEffectByID(540)local g=UIEffectUtil:playArmatureOnce(e,"shenshoushengjinTX_zhuzi_bao",ccp(0,0),1,d,1)local h=
function()FormationTipUtil:showFcTip()a:setCanOperate(true)if b then b()end end UIEffectUtil:delayDoCallback(d,f,h)end
function playUpRankEffect(a,b,c,d)local e=6 AudioEngine.playEffectByID(541)UIEffectUtil:playArmatureOnce(
"shenshoushengjinTX_zhuzi","shenshoushengjinTX_zhuzi_bao",ccp(0,0),1,a["img_level5"],0,function()end)UIEffectUtil:
delayDoCallback(a.panel,20,function()local e="panel_gold_rank"local f="image_gold_rank"local g="effect_five_"if c==1 then e=
"panel_red_rank"f="image_red_rank"g="effect_three_"end a[f..(d+1)]:setVisible(false)local h=a[e..(d+1)]local i=ccp(110,100)
AudioEngine.playEffectByID(542)UIEffectUtil:playArmatureOnce("shenshoushengjinTX_hongbaoshi",
"shenshoushengjinTX_hongbaoshi_juqi",i,1,h,0,function()if b then b()end end)end)end function getStoneEffectName(a)return
"shenshoushengjinTX_hongbaoshi","shenshoushengjinTX_hongbaoshi_xunhuan"end function showUpGoldOkPanel(a)local b={}b["arm"]=a.
item b["attr_before"]=a.attrMap_before_temp b["attr_after"]=a.attrMap_after_temp b["id_before"]=a.item["dbItem"][
"before_gold"]or a.item["dbItem"]["id"]b["callback"]=function()if not a.item:isGoldMax()then a:setCanOperate(true)end end if
a.item:isGoldMax()then b["skill_id"]=a.item["dbItem"]["gold_skill"]end g.moduleManager.open(g.panelNameConst.
godAnimalRedAndGoldOkPanel,b)end end)_R("game/modules/godAnimal/upRedAndGold/GodAnimalRedAndGoldUtil",function(...)module(...
,seeall("lib.Class"),_PS)function getGoldAttrData(a,b)local c=g.mainData.userdata.currentConfig["godAnimal_gold_number"]local
d={}local e=c[1]*c[2]local f=g.itemFactory:getRecord(b["before_gold"])for h=1,e do local i=f["gold_attr"][h]local j=g.
databaseManager.godAnimalGoldUpReader:getRowById(i)local k=j["attr"]or{}for l,m in pairs(k)do a:_addValue(m[1],m[2],d)end
local n=j["attrs_all"]or{}for o,p in pairs(n)do a:_addValue(p[1],p[2],d)end end local q={}for r,s in pairs(d)do d[r]=math.
floor(s)local t={}t[1]=r t[2]=math.floor(s)table.insert(q,t)end local u=function(a,b)return a[1]<=b[1]end table.sort(q,u)
return q end function getAttr(a,b,c,d,e)local f=b["dbItem"]local h={}local i,j if e==1 then i=g.mainData.userdata.
currentConfig["godAnimal_red_number"]j="red_attr"else i=g.mainData.userdata.currentConfig["godAnimal_gold_number"]j=
"gold_attr"if e==3 then c=5 d=0 f=g.itemFactory:getRecord(b["dbItem"]["before_gold"])end end if c==i[1]then d=0 end local k=c
*(i[2])+d for l=1,k do local m=f[j][l]local n=g.databaseManager.godAnimalGoldUpReader:getRowById(m)local o=n["attr"]or{}for p
,q in pairs(o)do a:_addValue(q[1],q[2],h)end local r=n["attrs_all"]or{}for s,t in pairs(r)do a:_addValue(t[1],t[2],h)end end
local u={}for v,w in pairs(h)do h[v]=math.floor(w)local x={}x[1]=v x[2]=math.floor(w)table.insert(u,x)end local y=function(a,
b)return a[1]<=b[1]end table.sort(u,y)return u,h end _B(_M,"_addValue",2891)function getTipsData(a,b,c,d)local e,f,h local i=
b["dbItem"]if d==1 then e=g.mainData.userdata.currentConfig["godAnimal_red_number"]f="red_attr"else e=g.mainData.userdata.
currentConfig["godAnimal_gold_number"]f="gold_attr"end local j={}local k=c*(e[2])+1 for l=k,k+e[2]-1 do local m=i[f][l]local
n=g.databaseManager.godAnimalGoldUpReader:getRowById(m)local o=n["attr"]or{}local p=""for q,r in pairs(o)do local s=g.
databaseManager.affixReader:getName(r[1])local t=g.databaseManager.affixReader:getShowValue(r[1],r[2])local u=string.format(
"%s +%s",s,t)p=string.format("%s %s",p,u)end local v=n["attrs_all"]or{}for w,x in pairs(v)do local y=g.databaseManager.
affixReader:getName(x[1])local z=g.databaseManager.affixReader:getShowValue(x[1],x[2])local A=string.format(lang(
"translate_2167"),y,z)p=string.format("%s %s",p,A)end if#v==0 and#o==0 then p=lang("translate_2168")end table.insert(j,{tip=p
})end return j end function getGoldStarLimit(a,b)local c=g.mainData.userdata.currentConfig["godAnimal_gold_star_limit"]return
c[b]end function getIsCanUpgrade(a,b,c)if b:isGoldMax()then return false end local d,e,f local h=0 if c==1 then d=g.mainData.
userdata.currentConfig["godAnimal_red_limit"]f=lang("ui_4943")h=d[2]else d=g.mainData.userdata.currentConfig[
"godAnimal_gold_limit"]f=lang("translate_28")h=a:getGoldStarLimit(b.gold_rank+1)end e=string.format(lang("translate_2169"),d[
1],h,d[3],f)if b.reinforce_level<d[1]then return false,e elseif b.star_level<h then return false,e elseif b.progress_level<d[
3]then return false,e end return true end function isGodAnimalCanToRedGold(a,b,c,d)local e=c.flag local f=g.mainData.userdata
.currentConfig["godAnimal_gold_open"]if(g.mainData.userdata.level<f)then if(d)then g.alertSuspend:showAlert(string.format(
lang("translate_2170"),f[1]))end return false end local h,i=a:getIsCanUpgrade(b,e)if h==false then if(d)then g.alertSuspend:
showAlert(i)end return false end if e==1 then local j=b["dbItem"]["red_open"]if not j or j~=1 then if(d)then g.alertSuspend:
showAlert(lang("translate_2171"))end return false end if b:isRedMax()then if(d)then g.alertSuspend:showAlert(lang(
"translate_2172"))end return false end else local k=b["dbItem"]["gold_open"]if not k or k~=1 then if(d)then g.alertSuspend:
showAlert(lang("translate_2173"))end return false end if b:isGoldMax()then if(d)then g.alertSuspend:showAlert(lang(
"translate_2174"))end return false end end local l=c.cost_coin_num if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst
.COPPER,l or 0,d)then return false end local m=c.rank_index+c.level+1 local n=c.cost_item if n and n[m]then local o=c.
cost_num for p,q in ipairs(n[m])do local r=o[m][p]if r>0 then if r>g.mainData.bagData:getNumByTempId(q)then if d then g.
moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=q})end return false end end end end return true end
function getColorGoldAttr(a,b,c,d)local e=b["dbItem"]local f={}local h=g.mainData.userdata.currentConfig[
"godAnimal_colorGold_number"]if c==h[1]then d=0 end local i=c*(h[2])+d local j=b.route or 0 for k=1,i do local l=k local m=g.
databaseManager.godAnimalColorGoldUpReader:getRowById(l)local n=m["colorGold_atts"]or{}for o,p in pairs(n)do a:_addValue(p[1]
,p[2],f)end local q=m["colorGold_all_atts"]or{}for r,s in pairs(q)do a:_addValue(s[1],s[2],f)end end local t={}for u,v in
pairs(f)do f[u]=math.floor(v)local w={}w[1]=u w[2]=math.floor(v)table.insert(t,w)end local x=function(a,b)return a[1]<=b[1]
end table.sort(t,x)return t,f end end)_R("game/modules/godAnimal/upRedAndGold/component/GodAnimalGoldAttrItemAttr",function(
...)module(...,_SU"BaseUI",_PS)GodAnimalRedAndGoldUtil=_RM"godAnimal.upRedAndGold.GodAnimalRedAndGoldUtil"_B(_M,"ctor",152,
"initLayout",3895)function setData(a,b)local c=b.item:getQualityState()local d=a.panel:getSize()a.data=b a.panel:getUIByName(
"Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))a.panel:getUIByName("Label_layer_after"):
setText(string.format(lang("translate_1776"),b["rank"]))local e,f=GodAnimalRedAndGoldUtil:getAttr(b.item,b["rank"]-1,0,c)
local h=GodAnimalRedAndGoldUtil:getAttr(b.item,b["rank"],0,c)for i=1,4 do local j=h[i]local k=a.panel:getUIByName(
"Image_jiantou"..i+2)local l=a.panel:getUIByName("Label_attr_name"..i)local m=a.panel:getUIByName("Label_attr_before"..i)
local n=a.panel:getUIByName("Label_attr_after"..i)if j then local o=j[1]local p=j[2]local q=g.databaseManager.affixReader:
getName(o)l:setText(q)m:setText(f[o]or 0)n:setText(p)k:setVisible(true)else l:setText("")m:setText("")n:setText("")k:
setVisible(false)end end end _B(_M,"createInstance",239)end)_R(
"game/modules/godAnimal/upRedAndGold/component/GodAnimalGoldAttrItemGift",function(...)module(...,_SU"BaseUI",_PS)_B(_M,
"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_jewel_gold_gift")a:addChild(a.panel)a.img_title=a.panel:
getUIByName("Image_title")a.titlePanel=a.panel:getUIByName("Panel_4")a._container=a.panel:getUIByName("Panel_container")end
function setData(a,b,c,d)local e=0 local f=150 c=c or 0 local h=nil local i=nil for j=#b,1,-1 do local k=b[j]local l,m=k[1],k
[2]if c>=l then h=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))i="42cd46"else h=ccc3(g.colorConst.getRGB(g.colorConst.
color_bebebe))i="bebebe"end local n=g.databaseManager.herogiftReader:getRowById(m)local o=a:_creatLabelName(h,n["name"])a.
_container:addChild(o)local p=lang("translate_28")if d==1 then p=lang("ui_4943")a.img_title:loadTexture(g.resPathConst.
PublicSource.."word/".."public_word_shenghongtianfu.png")else a.img_title:loadTexture(g.resPathConst.PublicSource.."word/"..
"public_word_shengjintianfu.png")end local q=n.des or lang("heroFormation_2")local r if c>=l then r=string.format(
"<tp=1,c=%s,fs=22,>%s@|",i,q)else r=string.format(lang("translate_2160"),p,l,i,q)end local s=a:_creatLabelDes(r)a._container:
addChild(s)e=e+s:getTextHeight()+7 o:setPosition(ccp(35,e))s:setPosition(ccp(f,e))end e=e+3 a.titlePanel:setPositionY(e)local
t=10 a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+t))end _B(_M,"_creatLabelName",4894,
"_creatLabelDes",6129,"createInstance",239)end)_R("game/modules/godAnimal/upRedAndGold/component/GodAnimalGoldItemAttr",
function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godanimal_gold_attrs")a:addChild(a.panel)a.panel_attr=a.panel:getUIByName("Panel_container")a:setSize(a.panel:getSize())
end function setData(a,b)a._data=b a:addAttrPanel()end function addAttrPanel(a)if a._attrPanel==nil then a:createAttribute(a.
_data)else a:clearAttrPanel()a:addAttrPanel()end end _B(_M,"clearAttrPanel",1548)function createAttribute(a,b)a._attrPanel=
Layout:create()a._attrPanel:setSize(a.panel_attr:getSize())for c,d in ipairs(b)do local e=a:createLabel(d[1],d[2])a.
_attrPanel:addChild(e)if c==1 then e:setPosition(ccp(70,a.panel_attr:getSize().height-0))elseif c==2 then e:setPosition(ccp(
120+e:getSize().width,a.panel_attr:getSize().height-0))elseif c==3 then e:setPosition(ccp(70,a.panel_attr:getSize().height-36
))elseif c==4 then e:setPosition(ccp(120+e:getSize().width,a.panel_attr:getSize().height-36))end end a.panel_attr:addChild(a.
_attrPanel)end function createLabel(a,b,c)local d=Label:create()d:setFontSize(22)d:setColor(ccc3(0xff,0xc8,0x5c))d:
setAnchorPoint(ccp(0,0))d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")local e=Label:create()e:
setFontSize(22)e:setColor(ccc3(0xff,0xff8,0xd0))e:setAnchorPoint(ccp(0,0))e:setText(string.format("  %s",g.databaseManager.
affixReader:getShowValue(b,c)))local f=Layout:create()f:setSize(CCSizeMake(100,30))f:addChild(d)e:setPositionX(50)f:addChild(
e)return f end _B(_M,"createInstance",239)end)_R("game/modules/godAnimal/upRedAndGold/component/GodAnimalGoldItemSkill",
function(...)module(...,_SU"BaseUI",_PS)GodAnimalGoldItemSkillItem=_RM
"godAnimal.upRedAndGold.component.GodAnimalGoldItemSkillItem"_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_godanimal_gold_skill")a:addChild(a.panel)a:setSize(a.panel:getSize())a.titlePanel=a.panel:getUIByName("Panel_4")a.
_container=a.panel:getUIByName("Panel_container")end _B(_M,"createInstance",239,"setData",1265)function addSkillItem(a,b,c)a.
_container:removeAllChildrenWithCleanup(true)local d=#b local e=-10 for f=d,1,-1 do local g=b[f]local h=
GodAnimalGoldItemSkillItem:new()local i=0 if(c)then i=c[f]end h:setSkillId(g,i)h:setPosition(ccp(0,e))e=e+h:getSize().height
a._container:addChild(h)end a.titlePanel:setPositionY(e)local j=0 a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:
getSize().height+j))end function addSkillItem2(a,b,c,d)local e=d.giftMap_darkGold local f=d.giftMap_purpleGold local h=0 if d
.formationBind then for i=1,d.darkGold_rank do if d.purpleGold_rank>=i then local j=g.databaseManager.herogiftReader:
getRowById(f[i])h=h+(next(j.attri_ids)and j.attri_ids[1][2]or 0)else local k=g.databaseManager.herogiftReader:getRowById(e[i]
)h=h+(next(k.attri_ids)and k.attri_ids[1][2]or 0)end end end a._container:removeAllChildrenWithCleanup(true)local l=#b local
m=-10 for n=l,1,-1 do local o=b[n]local p=GodAnimalGoldItemSkillItem:new()local q=0 if(c)then q=c[n]end p:setSkillId(o,q,{h})
p:setPosition(ccp(0,m))m=m+p:getSize().height a._container:addChild(p)end a.titlePanel:setPositionY(m)local r=0 a:setSize(
CCSize(a.panel:getSize().width,m+a.titlePanel:getSize().height+r))end _B(_M,"update",2)end)_R(
"game/modules/godAnimal/upRedAndGold/component/GodAnimalGoldItemSkillItem",function(...)module(...,_SU"BaseUI",_PS)_B(_M,
"ctor",152,"initLayout",7613,"creatStarLayer",7170)function setSkillId(a,b,c)a.record=g.databaseManager.skillReader:
getRowById(b)local d=ImageView:create()d:ignoreContentAdaptWithSize(false)d:loadTexture(string.format("%s%s.png",g.
resPathConst.Icon,a.record["icon"]))d:setSize(CCSize(80,80))a.image_skill:addChild(d)a.image_skill:loadTexture(string.format(
"gameImage/frame/frame_%s.png",5))d:setAnchorPoint(ccp(0.5,0.5))local e=nil if(c>0)then e=ccc3(0x2f,0xf1,0x35)else e=ccc3(
0xff,0xf8,0xd0)d:setOpacity(150)end a.label_name:setColor(e)a.label_des:setColor(e)a.label_name2:setColor(e)for f=1,4 do a[
"label_attr"..f]:setColor(e)end a.label_name:setText(a.record.name)a.label_des:setText(a.record.desc)a.panel_attr:setVisible(
false)end _B(_M,"createInstance",239)function setSkillId(a,b,c,d)a.record=g.databaseManager.skillReader:getRowById(b)local e=
ImageView:create()e:ignoreContentAdaptWithSize(false)e:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record[
"icon"]))e:setSize(CCSize(80,80))a.image_skill:addChild(e)a.image_skill:loadTexture(string.format(
"gameImage/frame/frame_%s.png",5))e:setAnchorPoint(ccp(0.5,0.5))local f=nil if(c>0)then f=ccc3(0x2f,0xf1,0x35)else f=ccc3(
0xff,0xf8,0xd0)end a.label_name:setColor(f)a.label_des:setColor(f)a.label_name2:setColor(f)for h=1,4 do a["label_attr"..h]:
setColor(f)end a.label_name:setText(a.record.name)local i=a.record.desc for j,k in ipairs(a.record["des_replace"])do local l=
d and d[j]or 0 local m=a:getSkillValue(k,i,l)local n="%[data"..j.."%]"i=string.gsub(i,n,m)end a.label_des:setText(i)a.
panel_attr:setVisible(false)a.height=math.ceil(g.stringUtil.getShowStrLen(i)/(a.label_des:getSize().width/9))*20 if g.config.
currentOS~=g.config.TargetIOS then a.height=a.height*1.2 end if a.height<100 then a.height=100 end a.panel:setSize(CCSize(a.
panel:getSize().width,a.height+30))a:setSize(a.panel:getSize())local o=a.height+30-a.defaultHeight a.image_skill:
setPositionY(a.image_skill:getPositionY()+o)a.label_name:setPositionY(a.label_name:getPositionY()+o)a.label_des:setPositionY(
a.label_des:getPositionY()+o/2)a.label_des:setSize(CCSize(a.label_des:getSize().width,a.height))a.label_des:setFontSize(18)
end _B(_M,"getSkillValue",5346)end)_A("game/modules/godAnimal/upRedAndGold/component/GodAnimalRedAndGoldItemSlot",
"game/modules/bingfu/ext/component/BingFuAdvanceSlot")
