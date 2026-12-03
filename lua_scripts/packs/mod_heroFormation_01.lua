local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/heroFormation/AutoStrengthenUIEffectUtil",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
arm2Slot=_RC"HeroConst".arm2Slot
yijianqianghuaTX_zhuangbei="autoStrengthen/yijianqianghuaTX_zhuangbei"
yijianqianghuaTX_shuzi="autoStrengthen/yijianqianghuaTX_shuzi"
yijianqianghuaTX_baiping="autoStrengthen/yijianqianghuaTX_baiping"
touxiangkuang_up="MagicEffect/touxiangkuang_up"
callback_finish=nil
function regUI(a,b)
a.jsonUI=b
a:initLayout()
a:loadRes()
end
function initLayout(a)
for b=1,4 do
a[string.format("image_slot%s",b)]=a.jsonUI:getUIByName(string.format("Image_slot%s",b))
a["label_attr"..b]=a.jsonUI:getUIByName(string.format("Label_%sNum",b))
end
end
function loadRes(a)
g.assetManager:loadRes(yijianqianghuaTX_zhuangbei)
g.assetManager:loadRes(yijianqianghuaTX_shuzi)
g.assetManager:loadRes(yijianqianghuaTX_baiping)
g.assetManager:loadRes(touxiangkuang_up)
end
function removeRes(a)
g.assetManager:removeRes(yijianqianghuaTX_zhuangbei)
g.assetManager:removeRes(yijianqianghuaTX_shuzi)
g.assetManager:removeRes(yijianqianghuaTX_baiping)
g.assetManager:removeRes(touxiangkuang_up)
end
function setAttr(a,b)a.t=b end
function play(a,b)
a.callback_finish=b
a:removeAttrPanel()
a:setLabelOldValue()
a:playArmSlotEffect()
a:playAttrView()
end
function stop(a)
a.callback_finish=nil
a.data=nil
a.attr_last=nil
a.attr_now=nil
g.numberUtil:killAllMotions()
a:removeAttrPanel()
end
function setLabelOldValue(a)
for b=1,4 do
local c=a["label_attr"..b]
c:setText(a.attr_last[b])
end
end
function playLabelRoll(a)
for b=1,4 do
local c=a["label_attr"..b]
if(a.attr_last[b]<a.attr_now[b])then
local d={["label"]=c,["startNumber"]=a.attr_last[b],["endNumber"]=a.attr_now[b],["motionTime"]=0.5
,["motionSection"]=10,["maxScale"]=1.3}
g.numberUtil:numberMotion(d)
end
end
end
function playArmSlotEffect(a)
local b={}
for c,d in ipairs(a.data["type_list"])do
table.insert(b,arm2Slot[d])
end
for e,f in ipairs(b)do
local g=a["image_slot"..f]
local h=UIEffectUtil:playArmatureOnce("yijianqianghuaTX_zhuangbei",nil,ccp(40,40),0,g,10)
h:setScale(0.8)
end
AudioEngine.playEffectByID(429)
end
function playAttrView(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_autostrengthen_panel")
g.layerManager.alertLayer:addChild(a.panel)
local b=a.panel:getUIByName("Panel_full")
b:setVisible(false)
UIEffectUtil:delayDoCallback(a.panel,35,function()b:setVisible(true)AudioEngine.playEffectByID(24)end)
UIEffectUtil:playFadeOut(a.panel:getUIByName("Image_bg"),122,142)
UIEffectUtil:playFadeOut(a.panel:getUIByName("Image_des"),122,142)
UIEffectUtil:playFadeOut(a.panel:getUIByName("Label_masterDes"),122,142)
UIEffectUtil:playFadeOut(a.panel:getUIByName("Label_masterLv"),122,142)
a.panel:getUIByName("Image_bg"):setVisible(true)
a.panel:getUIByName("Image_des"):setVisible(true)
a.panel:getUIByName("Label_masterDes"):setVisible(true)
a.panel:getUIByName("Label_masterLv"):setVisible(true)
UIEffectUtil:delayDoCallback(a.panel,142,function()FormationTipUtil:showFcTip()a:playLabelRoll()end)
UIEffectUtil:delayDoCallback(a.panel,187,function()if(a.callback_finish)then a.callback_finish()end end)
UIEffectUtil:playArmatureOnce("yijianqianghuaTX_baiping",nil,ccp(g.config.fixSize.width/2,768/2),30,a.panel,10)
for c=1,4 do
local d=a.data["attr"][c]
local e=a.panel:getUIByName(string.format("Label_attr%s",c))
if(d)then
e:setVisible(true)
g.util.addLabelStrokeHex(e,"000000")
e:setText(a:getAttrStr(d[1],d[2]))
UIEffectUtil:playArmatureOnce("yijianqianghuaTX_shuzi",nil,ccp(50,0),38,e,10)
UIEffectUtil:playMoveTo(e,123,146,ccp(820,490),function()e:setVisible(false)end)
else
e:setVisible(false)
end
end
local f=165
local h=nil
local i=a.data["level"]
if(i and i>0)then
h=true
f=f+135
a.panel:getUIByName("Label_masterLv"):setText(i)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_masterLv"),"000000")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_masterDes"),"000000")
local j=g.databaseManager.lvUpMasterReader:getAttr(1,i)
for k=1,4 do
local l=j[k]
local m=a.panel:getUIByName(string.format("Label_masterAttr%s",k))
if(l)then
m:setVisible(true)
g.util.addLabelStrokeHex(m,"000000")
m:setText(a:getAttrStr(l[1],l[2]))
UIEffectUtil:playArmatureOnce("yijianqianghuaTX_shuzi",nil,ccp(50,0),38,m,10)
UIEffectUtil:playMoveTo(m,123,146,ccp(470,310),function()m:setVisible(false)end)
else
m:setVisible(false)
end
end
else
a.panel:getUIByName("Panel_strengthenBg"):setVisible(false)
end
local n=a.data["gift_list"]
local o=#n
if(o>0)then
f=f+150*o/4
if(not h)then
a.panel:getUIByName("Panel_gift"):setPositionY(240)
end
for p=1,4 do
local q=n[p]
if(q)then
local r=a:_creatLabelGift(q)
a.panel:getUIByName("Panel_giftCell"..p):addChild(r)
UIEffectUtil:playMoveTo(r,123,146,ccp(470,310),function()r:setVisible(false)end)
end
end
end
a.panel:getUIByName("Image_bg"):setSize(CCSize(450,f))
end
function _creatLabelGift(a,b)
local c,d=b["id"],b["gift_id"]
local e=g.itemFactory:getRecord(c)
local f=g.databaseManager.herogiftReader:getRowById(d)
local h=string.format("<tp=2,c=%s,fs=24,>%s@|",g.qualityColourConst.colorStringTable[e["quality"]],e["name"])
..lang("heroFormation_18")..string.format("<tp=2,c=2ff135,fs=24,>%s %s@|",f["name"],f["des"])
local i,j=g.richTextUtil:hypertextToTable(h)
j["isStroke"]=true
j["StrokeColor"]=ccc3(0x00,0x00,0x00)
j["StrokeSize"]=1
local k=g.richTextUtil:createRichTextFromTable(i,nil,j)
k:setAnchorPoint(ccp(0.5,0))
return k
end
function getAttrStr(a,b,c)
local d=g.databaseManager.affixReader:getAffixNameById(b)
local e=g.databaseManager.affixReader:getShowValue(b,c)
return string.format("%s:%s",d,e)
end
function removeAttrPanel(a)
if(a.panel)then
a.panel:removeFromParentAndCleanup(true)
a.panel=nil
end
end
function dispose(a)a:stop()a:removeRes()end end)
_R("game/modules/heroFormation/FormationDetailUnionView",function(...) module(...,seeall("lib.Class"),_PS)UNION_NUM=14
function ctor(a,b,c)a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_hero_union")
for b=1,UNION_NUM do
local c=string.format("label_union%s",b)
a[c]=a.panel:getUIByName(string.format("Label_bind%s",b))
a[c]:setText(" ")
end
end
function clearUnion(a)
for b=1,UNION_NUM do
local c=string.format("label_union%s",b)
a[c]:setText(" ")
end
end
function updateUnion(a,b)
a:clearUnion()
local c=0
for d,e in ipairs(b["unionInfo"]["union_hero_list"])do
c=c+1
a:_setUnionLabel(c,e)
end
for f,g in ipairs(b["unionInfo"]:getShowArmUnion())do
c=c+1
a:_setUnionLabel(c,g)
end
end
function _setUnionLabel(a,b,c)
local d=a[string.format("label_union%s",b)]
local e=c["record"]
local f=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
local h=ccc3(g.colorConst.getRGB(g.colorConst.color_a1938a))
d:setText(e["name"])
if(c["state"])then
d:setColor(f)
else
d:setColor(h)
end
end end)
_R("game/modules/heroFormation/FormationDetailView",function(...) module(...,seeall("lib.Class"),_PS)
HeroArmSlotGroup=_RM"heroFormation.component.HeroArmSlotGroup"
FormationProxy=_RM"formation.FormationProxy"
ArmProxy=_RM"arm.ArmProxy"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
BaseSkillIcon=_RS"icon.BaseSkillIcon"
BaseCountryIcon=_RS"icon.BaseCountryIcon"
BaseCareerIcon=_RS"icon.BaseCareerIcon"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
HeroProxy=_RM"hero.HeroProxy"
UIEffectUtil=_RU"UIEffectUtil"
FormationDetailViewUIEffectUtil=_RM"heroFormation.FormationDetailViewUIEffectUtil"
AutoStrengthenUIEffectUtil=_RM"heroFormation.AutoStrengthenUIEffectUtil"
LihuiSprite=_RU"lihui.LihuiSprite"
FcStrengthenUtil=_RM"fcStrengthen.FcStrengthenUtil"
FormationUtil=_RM"heroFormation.FormationUtil"
HeroSpiritSlotGroup=_RM"heroFormation.component.HeroSpiritSlotGroup"
HeroYanWuSlotGroup=_RM"heroFormation.component.HeroYanWuSlotGroup"
HeroBrochureSlotGroup=_RM"heroFormation.component.HeroBrochureSlotGroup"
HeroBingFuSlotGroup=_RM"heroFormation.component.HeroBingFuSlotGroup"
HeroBingShuSlotGroup=_RM"heroFormation.component.HeroBingShuSlotGroup"
HeroJobSkillSlotGroup=_RM"heroFormation.component.HeroJobSkillSlotGroup"
PetArmatureView=_RM"pet.component.PetArmatureView"
PlayerTitleIcon=_RU"PlayerTitleIcon"
FormationDetailUnionView=_RM"heroFormation.FormationDetailUnionView"
FormationDetailViewRightCell=_RM"heroFormation.FormationDetailViewRightCell"
HeroFormationDetailAuraItem=_RM"heroFormation.component.HeroFormationDetailAuraItem"
HeroSoulStoneSlotGroup=_RM"heroFormation.component.HeroSoulStoneSlotGroup"
HeroSoulJadeSlotGroup=_RM"heroFormation.component.HeroSoulJadeSlotGroup"
ui=nil
heroInfo=nil
currentPosition=nil
motion_id_map=nil
career_icon=nil
formationScene=nil
can_touch_panle_hero=nil
function ctor(a,b)
super.ctor(a,b)
a.motion_id_map={}
a:initLayout()
a:playUIEffect(b)
a.proxy=a.FormationProxy:ins()
a.armProxy=a.ArmProxy:ins()
a:addPlayerTitle()
a.can_touch_panle_hero=true
end
function dispose(a)
g.guideManager:unregister(a)
a.formationScene=nil
a.petArmatrueView:dispose()
a:clearArmatureRes()
a.armSlotGroup:dispose()
a.spiritSlotGroup:dispose()
a.yanWuSlotGroup:dispose()
a.brochureSlotGroup:dispose()
a.bingFuSlotGroup:dispose()
a.bingShuSlotGroup:dispose()
a.jobSkillSlotGroup:dispose()
a.hunShiSlotGroup:dispose()
a.hunYuSlotGroup:dispose()
a.autoStrengthenUIEffectUti:dispose()
a:removeHeroSound()
a.ui:removeFromParentAndCleanup(true)
end
function playUIEffect(a,b)
if(b==nil)then
a:_playEffect()
end
end
function moveEndPlayUIEffect(a)a:_playEffect()end
function _playEffect(a)
if(a.formationDetailViewUIEffectUtil==nil)then
a.formationDetailViewUIEffectUtil=a.FormationDetailViewUIEffectUtil:new()
a.formationDetailViewUIEffectUtil:regUI(a.ui)
end
a.formationDetailViewUIEffectUtil:play()
a.can_touch_panle_hero=false
UIEffectUtil:delayDoCallback(a.panel_hero,55,function()a.can_touch_panle_hero=true end)
end
function initLayout(a)
a.ui=g.baseJsonUI:new("UI_heroFormation_hero3")
a.listView_right=a.ui:getUIByName("ListView_right_attrs")
local b=FormationDetailViewRightCell:new()
a.listView_right:pushBackCustomItem(b)
b:setData({parent=a})
a.ui:addEvent(a:createEventTable())
a.ui:addTouchBeginSoundMap(a:createTabSound())
a.panel_hero=a.ui:getUIByName("Panel_touch")
a.label_name=a.ui:getUIByName("Label_heroName")
a.button_equip=a.ui:getUIByName("Button_equip")
a.button_fashion=a.ui:getUIByName("Button_fashion")
a.button_morale=a.ui:getUIByName("Button_morale")
a.label_job=a.ui:getUIByName("Label_jobname")
a.image_job=a.ui:getUIByName("Image_2")
a.button_soulSkill=a.ui:getUIByName("Button_soulSkill")
a.button_equip_spirit=a.ui:getUIByName("Button_equip_spirit")
a.button_hero=a.ui:getUIByName("Button_hero")
a.image_bgRight=a.ui:getUIByName("Image_bgRight")
a.button_heroSkin=a.ui:getUIByName("Button_heroSkin")
a.panel_brochure=a.ui:getUIByName("Panel_brochure")
a.panel_bingfu=a.ui:getUIByName("Panel_bingfu")
a.panel_bingShu=a.ui:getUIByName("Panel_bingshu")
a.panel_jobSkill=a.ui:getUIByName("Panel_jobskill")
a.panel_hunshi=a.ui:getUIByName("Panel_hunshi")
a.panel_hunyu=a.ui:getUIByName("Panel_hunyu")
a.img_pill=a.ui:getUIByName("Image_pill")
a.img_pill:setVisible(false)
a.panel_career=a.ui:getUIByName("Panel_career")
a.panel_country=a.ui:getUIByName("Panel_country")
a.panel_cut=a.ui:getUIByName("Panel_cut")
a.image_arrow_levelUp=a.ui:getUIByName("Image_arrow_levelUp")
a.image_arrow_progress=a.ui:getUIByName("Image_arrow_progress")
a.image_arrow_awake=a.ui:getUIByName("Image_arrow_awake")
a.moraleBg=a.ui:getUIByName("Image_moraleBg")
a.moraleLab=a.ui:getUIByName("Label_morale")
a.moraleBg:setVisible(false)
a.image_arrow_levelUp:setScale(0.8)
a.image_arrow_progress:setScale(0.8)
a.image_arrow_awake:setScale(0.8)
UIEffectUtil:playFloat(a.image_arrow_levelUp,ccp(0,-10),ccp(0,10),0.5)
UIEffectUtil:playFloat(a.image_arrow_progress,ccp(0,-10),ccp(0,10),0.5)
UIEffectUtil:playFloat(a.image_arrow_awake,ccp(0,-10),ccp(0,10),0.5)
a.panel_pet=a.ui:getUIByName("Panel_pet")
a.petArmatrueView=PetArmatureView:new()
a.panel_pet:addChild(a.petArmatrueView)
a:setLabelStroke()
a:addEventPanelHero()
a.formationDetailUnionView=FormationDetailUnionView:new()
a.listView_union:pushBackCustomItem(a.formationDetailUnionView.panel)
a:initArmSlotGroup()
a.autoStrengthenUIEffectUti=AutoStrengthenUIEffectUtil:new()
a.autoStrengthenUIEffectUti:regUI(a.ui)
a.skill_slot_armature=UIEffectUtil:playArmature("touxiangkuang_up",nil,ccp(0,0),0,a.skill_slot3,10)
a.skill_slot_armature:setScale(0.6)
a.skill_slot_armature:setVisible(false)
if(g.SDKUtil.getAppleReviewState())then
a.ui:getUIByName("Button_fashionChange"):setVisible(false)
a.button_heroSkin:setVisible(false)
end
a.image_heroSkinRed=a.ui:getUIByName("Image_heroSkinRed")
a.image_fashionRed=a.ui:getUIByName("Image_fashionRed")
a.panel_arm=a.ui:getUIByName("Panel_arm")
a.panel_spirit=a.ui:getUIByName("Panel_spirit")
a.panel_yanwu=a.ui:getUIByName("Panel_yanwu")
a.image_spiritRed=a.ui:getUIByName("Image_spiritRed")
a.image_moraleRed=a.ui:getUIByName("Image_moraleRed")
a.image_yanwuRed=a.ui:getUIByName("Image_yanwuRed")
a.image_yanwuRed:setVisible(false)
a.is_show_panel_spirit=false
a.is_show_panel_yanwu=false
a:initYanWuSlotGroup()
a:initSpiritSlotGroup()
a:initBrochureSlotGroup()
a:initBingFuSlotGroup()
a:initBingShuSlotGroup()
a:initJobSkillSlotGroup()
a:initHunShiSlotGroup()
a:initHunYuSlotGroup()
a.button_yanwu=a.ui:getUIByName("Button_yanwu")
a.button_spirit=a.ui:getUIByName("Button_spirit")
if(g.mainData.userdata.yanwu_close)then
a.button_yanwu:setVisible(false)
else
local c=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_195)
a.button_yanwu:setVisible(g.mainData.userdata:getButtonShowPreLevel()>=c["require_lv"])
end
if(g.mainData.userdata.spirit_close)then
a.button_spirit:setVisible(false)
else
local d=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_68)
a.button_spirit:setVisible(g.mainData.userdata:getButtonShowPreLevel()>=d["require_lv"])
end
a.button_morale=a.ui:getUIByName("Button_morale")
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_139)then
a.button_morale:setVisible(true)
a:updateMoraleRed()
else
a.button_morale:setVisible(false)
a.ui:getUIByName("Button_fashionChange"):setPositionX(a.button_morale:getPositionX())
end
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_151)then
a.button_soulSkill:setVisible(true)
else
a.button_soulSkill:setVisible(false)
end
a:initImageFc()
a.panel_playerTitle=a.ui:getUIByName("Panel_playerTitle")
a.image_equip_xuanzhong=a.ui:getUIByName("Image_equip_xuanzhong")
a.image_train_xuanzhong=a.ui:getUIByName("Image_train_xuanzhong")
a.image_equip_xuanzhong:setVisible(false)
a.image_train_xuanzhong:setVisible(false)
a.button_train=a.ui:getUIByName("Button_train")
end
function initImageFc(a)
a.image_fcBg=a.ui:getUIByName("Image_fcBg")
a.ui:getUIByName("Image_fc"):loadTexture("jsonUI/publicSource/word/public_word_zhanli.png")
a.image_fcBg_num=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.image_fcBg_num:setPosition(ccp(-80,-12))
a.image_fcBg:addChild(a.image_fcBg_num)
end
function setLabelStroke(a)
g.util.addLabelStrokeHex(a.label_name,"11223b")
g.util.addLabelStrokeHex(a.label_level,"4b1313")
g.util.addLabelStrokeHex(a.label_ziZhi,"4b1313")
g.util.addLabelStrokeHex(a.ui:getUIByName("Label_level"),"4b1313")
g.util.addLabelStrokeHex(a.ui:getUIByName("Label_qualification"),"4b1313")
g.util.addLabelStrokeHex(a.ui:getUIByName("Label_upgrade_level"),"4b1313")
g.util.addLabelStrokeHex(a.label_name1,"421f1b")
g.util.addLabelStrokeHex(a.label_name2,"421f1b")
g.util.addLabelStrokeHex(a.label_name3,"421f1b")
g.util.addLabelStrokeHex(a.label_name4,"421f1b")
g.util.addLabelStrokeHex(a.label_job,"390e01",2)
end
function clearRemindArrow(a)
a.image_arrow_levelUp:setVisible(false)
a.image_arrow_progress:setVisible(false)
a.image_arrow_awake:setVisible(false)
end
function updateRemindArrow(a)
a:clearRemindArrow()
if(g.mainData.userdata:isOpenHeroAwake()and a.heroInfo["record"]["hero_awake_open"]==1 and a.HeroProxy:ins():isCanAwake(a.heroInfo))then
a.image_arrow_awake:setVisible(true)
elseif(a.heroInfo:isCanProgress()and a.HeroProxy:ins():isHeroCanProgress(a.heroInfo))then
a.image_arrow_progress:setVisible(true)
elseif(a.heroInfo["isProtagonist"]==false and a.HeroProxy:ins():isHeroCanLevelUp(a.heroInfo))then
a.image_arrow_levelUp:setVisible(true)
end
end
function clearUnion(a)a.formationDetailUnionView:clearUnion()end
function updateUnion(a)a.formationDetailUnionView:updateUnion(a.heroInfo)end
function updateAura(a)
if#a.heroInfo["record"]["aura_id"]>0 then
if not a.auraItem then
a.auraItem=a.HeroFormationDetailAuraItem:new()
a.listView_right:pushBackCustomItem(a.auraItem)
end
a.auraItem:setHeroInfo(a.heroInfo,a)
else
if a.auraItem then
a.listView_right:removeItem(1)
a.auraItem=nil
end
end
end
function clearAura(a)
if a.auraItem then
a.listView_right:removeItem(1)
a.auraItem=nil
end
end
function createEventTable(a)
local b={}
b["Button_heroSkin"]=function()a:onButtonSkinChange()end
b["Button_fashion"]=function()a:onButtonChange()end
b["Panel_career"]=function()a:onTouchCareerPanel()end
b["Button_hero"]=function()a:onButtonHero()end
b["Button_equip"]=function()a:onButtonEquip()end
b["Button_fashionChange"]=function()a:onButtonFashionChange()end
b["Button_yanwu"]=function()a:onButtonYanWu()end
b["Button_spirit"]=function()a:onButtonSpirit()end
b["Button_equip_spirit"]=function()a:onButtonAddSpirits()end
b["Button_train"]=function()a:onButtonTrain()end
b["Button_morale"]=function()a:onButtonMorale()end
b["Button_soulSkill"]=function()g.moduleManager.open(g.panelNameConst.soulSkillPanel,a.heroInfo and a.heroInfo["formationPos"])end
return b
end
function createTabSound(a)
local b={}
b["Button_equip"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fashion"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_hero"]=2
b["Button_fashionChange"]=2
b["Button_yanwu"]=2
b["Button_spirit"]=2
b["Button_equip_spirit"]=2
b["Button_train"]=2
b["Button_morale"]=2
b["Button_soulSkill"]=2
b["Button_heroSkin"]=2
return b
end
function onButtonTrain(a)
a.image_train_xuanzhong:setVisible(true)
local b={}
b["callback_close"]=function()a.image_train_xuanzhong:setVisible(false)end
b["heroInfo"]=a.heroInfo
g.moduleManager.open(g.panelNameConst.formationDetailViewTrainPanel,b)
end
function onButtonEquip(a)
a.image_equip_xuanzhong:setVisible(true)
local b={}
b["callback_strength"]=function()a:onButtonStrength()end
b["callback_armMaster"]=function()a:onButtonArmMaster()end
b["callback_addArms"]=function()a:onButtonAddArms()end
b["callback_close"]=function()a.image_equip_xuanzhong:setVisible(false)end
b["heroInfo"]=a.heroInfo
g.moduleManager.open(g.panelNameConst.formationDetailViewEquipPanel,b)
end
_B(_M,"onButtonStarSoul",1176,"onButtonBreach",4355)
function onButtonSpirit(a)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_68,true)==false)then
return
end
a.is_show_panel_spirit=not a.is_show_panel_spirit
a.panel_arm:setVisible(not a.is_show_panel_spirit)
a.panel_spirit:setVisible(a.is_show_panel_spirit)
a.button_equip_spirit:setVisible(a.is_show_panel_spirit)
a.button_equip:setVisible(not a.is_show_panel_spirit)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_117)==false)then
a.panel_brochure:setVisible(false)
else
a.panel_brochure:setVisible(true)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_128)==false)then
a.panel_bingfu:setVisible(false)
else
a.panel_bingfu:setVisible(true)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_155)==false)then
a.panel_bingShu:setVisible(false)
else
a.panel_bingShu:setVisible(true)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163)==false)then
a.panel_jobSkill:setVisible(false)
else
a.panel_jobSkill:setVisible(true)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_213)==false)then
a.panel_hunshi:setVisible(false)
else
a.panel_hunshi:setVisible(true)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_235)==false)then
a.panel_hunyu:setVisible(false)
else
a.panel_hunyu:setVisible(true)
end
if a.is_show_panel_spirit then
a.panel_brochure:setVisible(not a.is_show_panel_spirit)
a.panel_bingfu:setVisible(not a.is_show_panel_spirit)
a.panel_bingShu:setVisible(not a.is_show_panel_spirit)
a.panel_jobSkill:setVisible(not a.is_show_panel_spirit)
a.panel_hunshi:setVisible(not a.is_show_panel_spirit)
a.panel_hunyu:setVisible(not a.is_show_panel_spirit)
end
a.ui:getUIByName("Button_train"):setVisible(not a.is_show_panel_spirit)
if(a.is_show_panel_spirit)then
a.button_spirit:loadTextureNormal("jsonUI/publicSource/button/public_button_zhuangbei_new.png")
else
a.button_spirit:loadTextureNormal("jsonUI/publicSource/button/public_button_zhanhun_new.png")
end
a:updateYanWuRed()
a:updateButtonYanWu()
a:updateSpiritRed()
a:updateButtonFashionChange()
a:updateButtonHero()
a:updateButtonEquip()
a:updateButtonTrain()
a:updateButtonMorale()
a:updateLabelJob()
end
_B(_M,"updateYanWuRed",2)
function onButtonYanWu(a)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_195,true)==false)then
return
end
a.is_show_panel_yanwu=not a.is_show_panel_yanwu
a.panel_arm:setVisible(not a.is_show_panel_yanwu)
a.panel_yanwu:setVisible(a.is_show_panel_yanwu)
a.button_equip:setVisible(not a.is_show_panel_yanwu)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_117)==false)then
a.panel_brochure:setVisible(false)
else
a.panel_brochure:setVisible(true)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_128)==false)then
a.panel_bingfu:setVisible(false)
else
a.panel_bingfu:setVisible(true)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_155)==false)then
a.panel_bingShu:setVisible(false)
else
a.panel_bingShu:setVisible(true)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163)==false)then
a.panel_jobSkill:setVisible(false)
else
a.panel_jobSkill:setVisible(true)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_213)==false)then
a.panel_hunshi:setVisible(false)
else
a.panel_hunshi:setVisible(true)
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_235)==false)then
a.panel_hunyu:setVisible(false)
else
a.panel_hunyu:setVisible(true)
end
if a.is_show_panel_yanwu then
a.panel_brochure:setVisible(not a.is_show_panel_yanwu)
a.panel_bingfu:setVisible(not a.is_show_panel_yanwu)
a.panel_bingShu:setVisible(not a.is_show_panel_yanwu)
a.panel_jobSkill:setVisible(not a.is_show_panel_yanwu)
a.panel_hunshi:setVisible(not a.is_show_panel_yanwu)
a.panel_hunyu:setVisible(not a.is_show_panel_yanwu)
end
a.ui:getUIByName("Button_train"):setVisible(not a.is_show_panel_yanwu)
if(a.is_show_panel_yanwu)then
a.button_yanwu:loadTextureNormal("jsonUI/publicSource/button/public_button_zhuangbei_new.png")
else
a.button_yanwu:loadTextureNormal("jsonUI/uiSource/yanwu/yanwu_in.png")
end
a:updateYanWuRed()
a:updateButtonSpirit()
a:updateSpiritRed()
a:updateButtonFashionChange()
a:updateButtonHero()
a:updateButtonEquip()
a:updateButtonTrain()
a:updateButtonMorale()
a:updateLabelJob()
end
function updateButtonYanWu(a)
local b=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_195)
local c=g.mainData.userdata:getButtonShowPreLevel()>=b["require_lv"]
if(not a.is_show_panel_spirit)and(not g.mainData.userdata.yanwu_close)and c and a.heroInfo then
a.button_yanwu:setVisible(true)
else
a.button_yanwu:setVisible(false)
end
end
function updateButtonSpirit(a)
local b=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_68)
local c=g.mainData.userdata:getButtonShowPreLevel()>=b["require_lv"]
if(not a.is_show_panel_yanwu)and(not g.mainData.userdata.spirit_close)and c and a.heroInfo then
a.button_spirit:setVisible(true)
else
a.button_spirit:setVisible(false)
end
end
function onButtonHero(a)
if(a.heroInfo==nil)then return end
if(a.heroInfo["record"]["lh_id"]==nil)then return end
a:removeHeroView()
g.mainData.configData:setConfig("hero_show_lihui",not g.mainData.configData:getConfig("hero_show_lihui"))
if(g.mainData.configData:getConfig("hero_show_lihui"))then
a:addLihuiSprite()
else
a:addArmature()
end
a:updateButtonHero()
end
function updateButtonHero(a)
if(a.heroInfo and a.heroInfo["record"]["lh_id"])then
a.button_hero:setVisible(true)
if(g.mainData.configData:getConfig("hero_show_lihui"))then
a.button_hero:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
else
a.button_hero:loadTextureNormal("jsonUI/publicSource/button/public_button_lihui.png")
end
else
a.button_hero:setVisible(false)
end
end
function onTouchUnionPanel(a)
g.guideManager:nextStep(a._guideDto)
if(a.heroInfo and a.heroInfo:getUnionNum()>0)then
g.moduleManager.open(g.panelNameConst.formationHeroUnion,a.heroInfo)
end
end
function onTouchAuraPanel(a)g.moduleManager.open(g.panelNameConst.heroAuraPanel,a.heroInfo)end
function onTouchCareerPanel(a)
if(a.heroInfo)then
g.moduleManager.open(g.panelNameConst.formationHeroCareer)
end
end
function onTouchDetailAttrPanel(a)
if(a.heroInfo)then
g.moduleManager.open(g.panelNameConst.formationHeroDetailAttr,a.heroInfo)
end
end
function setCountryIcon(a)
if(a.countryIcon==nil)then
a.countryIcon=BaseCountryIcon:new()
a.countryIcon:setPosition(ccp(10,2))
a.countryIcon:setScale(0.65)
a.panel_country:addChild(a.countryIcon)
end
a.countryIcon:setVisible(false)
if(a.heroInfo)then
a.countryIcon:setVisible(true)
a.countryIcon:setId(a.heroInfo["record"]["country"])
end
end
function addCareerIcon(a)
a:clearCareerIcon()
if(a.heroInfo and a.heroInfo.isProtagonist==false)then
a.career_icon=BaseCareerIcon:new()
a.career_icon:setId(a.heroInfo["record"]["career"])
a.career_icon:setPosition(ccp(15,8))
a.career_icon:setScale(0.9)
a.panel_career:addChild(a.career_icon)
end
end
function clearCareerIcon(a)
if(a.career_icon)then
a.career_icon:removeFromParentAndCleanup(true)
end
a.career_icon=nil
end
function addEventPanelHero(a)
local b=nil
local c=nil
local function d(d,e)
if(a.can_touch_panle_hero==false)then
return
end
if a._guideDto then
if e==TOUCH_EVENT_ENDED then
a:onTouchPanelHero()
g.guideManager:nextStep(a._guideDto)
end
return
end
if e==TOUCH_EVENT_BEGAN then
b=TOUCH_EVENT_BEGAN
AudioEngine.playEffectByID(58)
elseif e==TOUCH_EVENT_ENDED then
if(b==TOUCH_EVENT_BEGAN)then
a:onTouchPanelHero()
elseif(b==TOUCH_EVENT_MOVED)then
a:onTouchMoveEnd()
end
b=nil
c=nil
elseif e==TOUCH_EVENT_MOVED then
b=TOUCH_EVENT_MOVED
local f=tolua.cast(d:getTouchMovePos(),"CCPoint")
local h=0
if(c)then
h=f.x-c
a:updateArmaturePos(h)
end
c=f.x
else
if(b==TOUCH_EVENT_BEGAN)then
a:onTouchPanelHero()
elseif(b==TOUCH_EVENT_MOVED)then
a:onTouchMoveEnd()
end
b=nil
c=nil
end
end
a.panel_hero:addTouchEventListener(d)
end
function updateArmaturePos(a,b)
local c=a.armature:getPosition()
a.armature:setPositionX(c+b)
local d=a.armature:getPosition()
if(d-a.armature_x>150)then
a.armature:setPositionX(150+a.armature_x)
elseif(d-a.armature_x<-150)then
a.armature:setPositionX(-150+a.armature_x)
end
end
function onTouchMoveEnd(a)
local b=a.armature:getPosition()
a.armature:setPositionX(a.armature_x)
if(b-a.armature_x>-10 and b-a.armature_x<10)then
a:onTouchPanelHero()
return
end
if(b-a.armature_x<-130)then
local c=a.currentPosition+1
if(c<=6 and a.proxy:isbattleNumOpen(c))then
a.formationScene:setIndex(c)
a.formationScene:moveListView(c)
a:moveEndPlayUIEffect()
end
elseif(b-a.armature_x>130)then
local d=a.currentPosition-1
if(d>=1 and a.proxy:isbattleNumOpen(d))then
a.formationScene:setIndex(d)
a.formationScene:moveListView(d)
a:moveEndPlayUIEffect()
end
end
end
function initArmSlotGroup(a)
a.armSlotGroup=a:_creatHeroArmSlotGroup()
a.armSlotGroup:regSlot(a.ui)
a.armSlotGroup.updateCallback=function()a:updateValue()end
end
function _creatHeroArmSlotGroup(a)local b=a.HeroArmSlotGroup:new()return b end
function initYanWuSlotGroup(a)
a.yanWuSlotGroup=a.HeroYanWuSlotGroup:new()
a.yanWuSlotGroup:regSlot(a.ui)
a.yanWuSlotGroup.updateCallback=function()a:updateValue()end
end
function initSpiritSlotGroup(a)
a.spiritSlotGroup=a:_creatHeroSpiritSlotGroup()
a.spiritSlotGroup:regSlot(a.ui)
a.spiritSlotGroup.updateCallback=function()a:updateValue()end
end
function _creatHeroSpiritSlotGroup(a)local b=a.HeroSpiritSlotGroup:new()return b end
function initBrochureSlotGroup(a)
a.brochureSlotGroup=a:_creatBrochureSlotGroup()
a.brochureSlotGroup:regSlot(a.ui)
a.brochureSlotGroup.updateCallback=function()a:updateValue()end
end
function _creatBrochureSlotGroup(a)local b=a.HeroBrochureSlotGroup:new()return b end
function initBingFuSlotGroup(a)
a.bingFuSlotGroup=a:_creatBingFuSlotGroup()
a.bingFuSlotGroup:regSlot(a.ui)
a.bingFuSlotGroup.updateCallback=function()a:updateValue()end
end
function initBingShuSlotGroup(a)
a.bingShuSlotGroup=a:_creatBingShuSlotGroup()
a.bingShuSlotGroup:regSlot(a.ui)
a.bingShuSlotGroup.updateCallback=function()a:updateValue()end
end
function initJobSkillSlotGroup(a)
a.jobSkillSlotGroup=a:_creatJobSkillSlotGroup()
a.jobSkillSlotGroup:regSlot(a.ui)
a.jobSkillSlotGroup.updateCallback=function()a:updateValue()end
end
function _creatBingFuSlotGroup(a)local b=a.HeroBingFuSlotGroup:new()return b end
function _creatBingShuSlotGroup(a)local b=a.HeroBingShuSlotGroup:new()return b end
function _creatJobSkillSlotGroup(a)local b=a.HeroJobSkillSlotGroup:new()return b end
function initHunShiSlotGroup(a)
a.hunShiSlotGroup=a:_creatHunShiSlotGroup()
a.hunShiSlotGroup:regSlot(a.ui)
a.hunShiSlotGroup.updateCallback=function()a:updateValue()end
end
function _creatHunShiSlotGroup(a)local b=a.HeroSoulStoneSlotGroup:new()return b end
function initHunYuSlotGroup(a)
a.hunYuSlotGroup=a:_creatHunYuSlotGroup()
a.hunYuSlotGroup:regSlot(a.ui)
a.hunYuSlotGroup.updateCallback=function()a:updateValue()end
end
function _creatHunYuSlotGroup(a)local b=a.HeroSoulJadeSlotGroup:new()return b end
function onButtonSkinChange(a)
g.moduleManager.open(g.panelNameConst.heroSkinPanel,{soundId=a.soundId,heroInfo=a.heroInfo})
end
function onButtonFashionChange(a)
if(g.SDKUtil.getAppleReviewState())then
return
end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_67,true)==false)then
return
end
g.moduleManager.open(g.panelNameConst.fashionPanel,a.soundId)
end
function onButtonChange(a)
if(a.heroInfo==nil)then
g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
elseif(a.heroInfo.isProtagonist==false)then
g.moduleManager.open(g.panelNameConst.formationHeroChoose,{1,a.currentPosition})
else
g.alertSuspend:showAlert(lang("hero_formation_alert_3"))
end
end
function onStrengthOk(a,b)
local c=a.heroInfo:getArmInfo():getMasterLevel(1)
local d=nil
if(c>a.armMaster_level)then
d=function()
g.moduleManager.open(g.panelNameConst.armMasterOk,{["level"]=c-1,["id"]=1})
end
end
a.autoStrengthenUIEffectUti.attr_now=a.attr_last
a.autoStrengthenUIEffectUti.data=b
a.autoStrengthenUIEffectUti:play(d)
end
function onButtonStrength(a)
a.autoStrengthenUIEffectUti.attr_last=a.attr_last
if(a.heroInfo)then
if(a.armProxy:checkAutoReinforce(a.heroInfo)==false)then
return
end
local b=a:calculateStrengthCost()
if(b==0)then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="res",data=g.priceTypeConst.COPPER})
return false
end
a.armMaster_level=a.heroInfo:getArmInfo():getMasterLevel(1)
local c=function(b)a:onStrengthOk(b)end
local d={sureCb=function()a.armProxy:sendAutoReinforceArmRequest(a.currentPosition,c)end,tip1="",
title=lang("heroFormation_19"),cancelBtnText=lang("heroFormation_20"),sureBtnText=lang("heroFormation_21"),isBlackBg=false,richText=string.format(lang("heroFormation_22"),b)}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,d)
else
g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
end
end
function calculateStrengthCost(a)
local b=0
local c=g.mainData.userdata.copper
local d={}
local e=a.heroInfo:getArmInfo()
local f=function(a,b)
if(a["level"]<b["level"])then
return true
elseif(a["level"]>b["level"])then
return false
elseif(a["type"]<b["type"])then
return true
else
return false
end
end
for h=1,4 do
local i=e["armingDetail"][tostring(h)]
if(i)then
table.insert(d,{type=h,id=i["dbItem"]["en_id"],level=i["reinforce_level"]})
end
end
local j=g.mainData.userdata.reinforceMax_arm
while(c>0)do
table.sort(d,f)
local k=d[1]
if(k["level"]==j)then
break
end
local l=g.databaseManager.equipLvUpReader:getCopper(k["id"],k["level"])
if(c>=l)then
b=b+l
c=c-l
k["level"]=k["level"]+1
else
break
end
end
return b
end
function onTouchPanelHero(a)
if(a.heroInfo)then
local b={}
for c,d in ipairsByKey(toarray(g.mainData.heroFormationData.position))do
table.insert(b,d)
end
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{a.heroInfo["hid"],2,nil,b,["source_panel"]="FormationDetailView"})
else
g.moduleManager.open(g.panelNameConst.formationHeroChoose,{1,a.currentPosition})
end
end
function onButtonAddSpirits(a)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_68,true)==false)then
return
end
if(a.heroInfo)then
local b=require("game.modules.heroSpirit.SpiritProxy")
b:ins():sendAddMultiSpirit(a.currentPosition)
else
g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
end
end
function onButtonAddArms(a)
if(a.heroInfo)then
a.proxy:sendAddMultiArmingRequest(a.currentPosition)
else
g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
end
end
function onButtonArmMaster(a)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_44,true)==false)then
return
end
if(a.heroInfo)then
local b=a.heroInfo:getArmInfo()
if(b:isArmFull()or b:isTreasureFull())then
g.moduleManager.open(g.panelNameConst.armMaster,a.heroInfo)
else
g.alertSuspend:showAlert(lang("hero_formation_alert_4"))
end
else
g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
end
end
function setCurrentPosition(a,b)
a.currentPosition=b
a.armSlotGroup:setCurrentPosition(b)
a.spiritSlotGroup:setCurrentPosition(b)
a.yanWuSlotGroup:setCurrentPosition(b)
a.brochureSlotGroup:setCurrentPosition(b)
a.bingFuSlotGroup:setCurrentPosition(b)
a.bingShuSlotGroup:setCurrentPosition(b)
a.jobSkillSlotGroup:setCurrentPosition(b)
a.hunShiSlotGroup:setCurrentPosition(b)
a.hunYuSlotGroup:setCurrentPosition(b)
a:setButtonChangeName(b)
local c=g.mainData.heroFormationData["position"][b]
a:setHid(c)
end
_B(_M,"setButtonChangeName",36)
function playFcStrengthenLabel(a)
local b=g.databaseManager.currentConfigReader:getConfig()
if(g.mainData.userdata.level<b["formation_strength_open_level"])then
return
end
a.panel_cut:removeAllChildrenWithCleanup(true)
local c=FcStrengthenUtil:getInfoList(a.heroInfo)
if(#c>0)then
local d=c[1]
local e=d["record"]["des"]
local f=g.qualityColourConst.getColorStrByQid(a.heroInfo["record"]["init_quality"])
e=string.format(e,f)
e=string.gsub(e,"%[hero_name%]",a.heroInfo:getName())
local h,i=g.richTextUtil:hypertextToTable(e)
i.isStroke=true
local j=g.richTextUtil:createRichTextFromTable(h,nil,i)
j:setAnchorPoint(CCPoint(0,0))
j:setPosition(ccp(670,7))
local k=ImageView:create()
k:setAnchorPoint(CCPoint(1,0))
k:loadTexture(string.format("%smainPush/diaochan.png",g.resPathConst.GameImage))
k:setPosition(ccp(0,-5))
j:addChild(k)
a.panel_cut:addChild(j)
local l=j:getSize()
local m,n=l.width,l.height
local o=CCArray:create()
o:addObject(CCMoveTo:create(10,ccp(-m,7)))
local p=function()j:removeFromParentAndCleanup(true)end
o:addObject(CCCallFunc:create(p))
local q=CCSequence:create(o)
j:runAction(q)
end
end
function setHid(a,b)
a.autoStrengthenUIEffectUti:stop()
if(b)then
a.heroInfo=g.mainData.herosData:getHeroInfo(b)
a:playFcStrengthenLabel()
a:removeHeroSound()
local c=g.guideManager:getCurStepDto()
local d=g.guideManager:getCurStepDtoOnce()
if c~=nil and(c.id==140 or c.id==141 or c.id==142 or c.id==94
or c.id==95 or c.id==96)then
elseif d~=nil and(d.id==10315 or d.id==10314 or d.id==10311 or d.id==10310
)then
else
a:playHeroSound()
end
a:addSkillIcon()
a:updateValue()
a:updateUnion()
a:updateAura()
a:updateRemindArrow()
else
a:clearAura()
a:clearHero()
a:clearSkillIcon()
a:clearRemindArrow()
a.image_spiritRed:setVisible(false)
a:updatePetView()
end
a:refreshPlayerTitle()
a:addHeroView()
a:addCareerIcon()
a:setCountryIcon()
a:updateFc()
a:updateLabelUpgradeLevel()
a:updateAwakeLevel()
a:updateButtonEquip()
a:updateButtonTrain()
a:updateMoraleRed()
a:updateButtonMorale()
a:updateLabelJob()
a:updateButtonSoulSkill()
end
function updateButtonEquip(a)
if((not a.is_show_panel_yanwu)and(not a.is_show_panel_spirit)and a.heroInfo)then
a.button_equip:setVisible(true)
else
a.button_equip:setVisible(false)
end
end
function updateButtonMorale(a)
if(not a.is_show_panel_yanwu)and(not a.is_show_panel_spirit)and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_139)and a.heroInfo and a.heroInfo["isProtagonist"]then
a.button_morale:setVisible(true)
else
a.button_morale:setVisible(false)
end
end
function updateLabelJob(a)
if(not a.is_show_panel_yanwu)and(not a.is_show_panel_spirit)and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163)and a.heroInfo and a.heroInfo["isProtagonist"]then
a.label_job:setVisible(true)
a.image_job:setVisible(true)
local b=g.databaseManager.jobListReader:getRowById(g.mainData.jobData.jobLevel).jobtier
local c=g.resPathConst.UiSource..string.format("jobrelevant/jobgrademark%s.png",b)
a.image_job:loadTexture(c)
local d=g.mainData.jobData:getJobName()
a.label_job:setText(d)
local e=a.label_job:getContentSize()
a.image_job:setPositionX(-e.width/2-50)
a.image_job:setPositionY(20)
else
a.label_job:setVisible(false)
a.image_job:setVisible(false)
end
end
function updateButtonSoulSkill(a)
if(not a.is_show_panel_yanwu)and(not a.is_show_panel_spirit)and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_151)and a.heroInfo then
a.button_soulSkill:setVisible(true)
else
a.button_soulSkill:setVisible(false)
end
end
function updateButtonTrain(a)
if((not a.is_show_panel_yanwu)and(not a.is_show_panel_spirit)and a.heroInfo)then
a.button_train:setVisible(true)
else
a.button_train:setVisible(false)
end
end
function updateAwakeLevel(a)
if(a.heroInfo==nil)then
a.panel_awake_level:setVisible(false)
elseif(a.heroInfo:isCanAwake())then
a.panel_awake_level:setVisible(true)
for b=1,6 do
a["Image_star_on"..b]:setVisible(a.heroInfo["awake_rank"]>=b)
end
else
a.panel_awake_level:setVisible(false)
end
end
function updateLabelUpgradeLevel(a)
if(a.heroInfo and a.heroInfo["quality"]>=5 and(#a.heroInfo["record"]["hero_upgrade_ids"]>0))then
if a.heroInfo:isUpIronGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_4547"),a.heroInfo["ironGold_rank"],a.heroInfo["ironGold_level"]))
return
elseif a.heroInfo:isUpGildGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_4242"),a.heroInfo["gildGold_rank"],a.heroInfo["gildGold_level"]))
return
elseif a.heroInfo:isUpTrayGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_3722"),a.heroInfo["trayGold_rank"],a.heroInfo["trayGold_level"]))
return
elseif a.heroInfo:isUpColorGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_3133"),a.heroInfo["colorGold_rank"],a.heroInfo["colorGold_level"]))
return
elseif a.heroInfo:isUpPurpleGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_2704"),a.heroInfo["purpleGold_rank"],a.heroInfo["purpleGold_level"]))
return
elseif a.heroInfo:isUpDarkGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_2307"),a.heroInfo["darkGold_rank"],a.heroInfo["darkGold_level"]))
return
elseif a.heroInfo:isUpGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_1728"),a.heroInfo["gold_rank"],a.heroInfo["gold_level"]))
return
end
local b=lang("translate_1577")
if(a.heroInfo["quality"]==5)then
b=lang("translate_863")
elseif(a.heroInfo["quality"]==6)then
b=lang("translate_864")
end
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(b,a.heroInfo["upgrade_level"]))
else
a.label_upgrade_level:setVisible(false)
end
end
function updateFc(a)
if(a.heroInfo and a.heroInfo["formationPos"])then
a.image_fcBg:setVisible(true)
a.image_fcBg_num:setVisible(true)
a.image_fcBg_num:setText(a.heroInfo:getFc())
else
a.image_fcBg:setVisible(false)
a.image_fcBg_num:setVisible(false)
end
end
_B(_M,"playHeroSound",3213,"removeHeroSound",2585)
function _creatSkillIcon(a,b)
local c=BaseSkillIcon:new()
c:setSkillId(b,60)
g.floatTipsManager:regNode(c.icon,g.floatTipsTypeConst.SKILL_TYPE,{c.record,a.heroInfo})
return c
end
function addSkillIcon(a)
a:clearSkillIcon()
local b=a.heroInfo.record["awake_arm"][1]
if(b)then
a.skill_slot3:setVisible(true)
a.skill_slot1:setPositionX(55)
a.skill_slot2:setPositionX(129)
a.skill_Icon3=a.BaseItemIcon:new()
a.skill_Icon3:setTemplateId(b,50)
a.skill_Icon3:setPosition(ccp(-25,-25))
a.skill_slot3:addChild(a.skill_Icon3,-1)
a.skill_Icon3 .iconQuality:setVisible(false)
g.floatTipsManager:regNode(a.skill_Icon3,g.floatTipsTypeConst.AWAKE_TYPE,{a.heroInfo})
else
a.skill_slot3:setVisible(false)
a.skill_slot1:setPositionX(93)
a.skill_slot2:setPositionX(165)
end
a.skill_Icon1=a:_creatSkillIcon(a.heroInfo:getCommonSkill())
a.skill_slot1:addChild(a.skill_Icon1,-1)
a.skill_Icon2=a:_creatSkillIcon(a.heroInfo:getAngrySkill())
a.skill_slot2:addChild(a.skill_Icon2,-1)
end
function updateAngrySkillIcon(a)
if(a.skill_Icon2)then
a.skill_Icon2:removeFromParentAndCleanup(true)
a.skill_Icon2=nil
end
a.skill_Icon2=a:_creatSkillIcon(a.heroInfo:getAngrySkill())
a.skill_slot2:addChild(a.skill_Icon2,-1)
end
function updateArmAwakeSkillIcon(a)
local b=a.heroInfo.record["awake_arm"][1]
if(b and a.skill_Icon3)then
local c,d=a.heroInfo:isEnableAwakeArm()
if(c)then
a.skill_Icon3:setOpacity(255)
a.skill_slot_armature:setVisible(true)
else
a.skill_Icon3:setOpacity(150)
a.skill_slot_armature:setVisible(false)
end
end
end
function updateArmMasterRp(a)
if(a.heroInfo)then
a.image_armMasterRed:setVisible(a.heroInfo:getArmInfo():getMasterRedPoint())
else
a.image_armMasterRed:setVisible(false)
end
end
function clearSkillIcon(a)
a.skill_slot3:setVisible(true)
a.skill_slot1:setPositionX(55)
a.skill_slot2:setPositionX(129)
if(a.skill_Icon1)then
a.skill_Icon1:removeFromParentAndCleanup(true)
a.skill_Icon1=nil
end
if(a.skill_Icon2)then
a.skill_Icon2:removeFromParentAndCleanup(true)
a.skill_Icon2=nil
end
if(a.skill_Icon3)then
a.skill_Icon3:removeFromParentAndCleanup(true)
a.skill_Icon3=nil
end
end
armature_x=nil
_B(_M,"loadArmatureRes",3854,"clearArmatureRes",2556)
function updatePetView(a)
local b=nil
local c=nil
local d=nil
if(a.heroInfo)then
local e=a.heroInfo:getPetItem()
if(e)then
b=e["dbItem"]["motion_id"]
c=e["dbItem"]["formation_direction"]
d=ccp(e["dbItem"]["formation_off_set"][1],e["dbItem"]["formation_off_set"][2])
end
end
a.petArmatrueView:addArmature(b,d)
if(a.petArmatrueView.armature and(c==1))then
a.petArmatrueView.armature:setScaleX(-1)
end
end
function addHeroView(a)
a:removeHeroView()
if(a.heroInfo)then
if(a.heroInfo["record"]["lh_id"]and g.mainData.configData:getConfig("hero_show_lihui"))then
a:addLihuiSprite()
else
a:addArmature()
end
else
a:_addDefaultArmature()
end
a:updateButtonHero()
if(not g.SDKUtil.getAppleReviewState())then
a:updateButtonFashionChange()
end
end
function updateButtonFashionChange(a)
if((not a.is_show_panel_yanwu)and(not a.is_show_panel_spirit)and a.heroInfo and a.heroInfo["isProtagonist"])then
a.ui:getUIByName("Button_fashionChange"):setVisible(true)
a:updateFashionRed()
else
a.ui:getUIByName("Button_fashionChange"):setVisible(false)
end
a.button_heroSkin:setVisible(false)
if g.mainData.heroSkinData:isOpen()and a.heroInfo and a.heroInfo.record.heroSkin_dress_open==1 then
a.button_heroSkin:setVisible(true)
end
end
function updateSpiritRed(a)
if(a.is_show_panel_spirit)then
a.image_spiritRed:setVisible(false)
else
if(a.heroInfo)then
a.image_spiritRed:setVisible(a.FormationUtil:getPositionSpiritRpState(a.currentPosition))
else
a.image_spiritRed:setVisible(false)
end
end
end
function updateHeroSkinRed(a)
if(a.heroInfo and not a.heroInfo["isProtagonist"])then
a.image_heroSkinRed:setVisible(a.FormationUtil:getHeroSkinState(a.heroInfo))
end
end
function updateFashionRed(a)
if(a.heroInfo and a.heroInfo["isProtagonist"])then
a.image_fashionRed:setVisible(a.FormationUtil:getFashionState(1))
end
end
function updateMoraleRed(a)
g.mainData.heroFormationData:getMoraleCalculateData():refreshData()
local b,c=g.mainData.heroFormationData:getMoraleCalculateData():getRed()
b=b or g.mainData.configData:getConfig("showMoraleGiftRed")or false
c=c or g.mainData.configData:getConfig("showPurpleGoldMoraleGiftRed")or false
a.image_moraleRed:setVisible(b or c)
end
function onButtonMorale(a)
g.mainData.heroFormationData:getMoraleCalculateData():resetRed(1)
g.moduleManager.open(g.panelNameConst.moraleGiftPanel,function()
a:updateMoraleRed()
end)
end
function addArmature(a)
local b=a.heroInfo:getMotionId()
a:loadArmatureRes(b)
local c=a.heroInfo:getIsDress()
local d=a.heroInfo["record"]["spine_effect"]
local e=a.heroInfo:getMotionEffect()
if a.heroInfo.isProtagonist then
e=g.databaseManager.heroModelReader:getRowById(b)["motion_effect"]
end
if c then
d=nil
end
local f={type=g.modelConst.MT_NPC,motion_id=b,npcData={},is_scale=a.heroInfo["record"]["is_scale"],body_effect=d,motion_effect=e}
a.armature=g.actionDisplayManager:creatActionSprite(f)
a.armature_x=160
a.armature:setPosition(ccp(a.armature_x,-80))
a.armature:setScale(1.38)
a.panel_hero:addNode(a.armature)
a:playSkill()
if(a.petArmatrueView)then
a.petArmatrueView:setVisible(true)
end
end
function playSkill(a)
if(a.formationScene.playSkillMap[a.heroInfo["hid"]])then
return
end
a.formationScene.playSkillMap[a.heroInfo["hid"]]=true
local b=CCArray:create()
b:addObject(CCDelayTime:create(1))
local c=function()
a.armature:setCallBack(function()a:onPlaySkillFinish()end)
if a.heroInfo["record"]["skill_show"]then
a.armature:playArmature(g.fightConst.SKILL_ZHANSHI_)
else
a.armature:playArmature(g.fightConst.SKILL_ANGRY_)
end
end
b:addObject(CCCallFunc:create(c))
a.armature:runAction(CCSequence:create(b))
end
_B(_M,"onPlaySkillFinish",2341)
function _addDefaultArmature(a)
a.armature=ImageView:create()
a.armature:setAnchorPoint(CCPoint(0,0))
a.armature_x=-35
a.armature:setPosition(ccp(a.armature_x,-80))
a.armature:loadTexture("jsonUI/uiSource/heroFormation/heroFormation_sketch.png")
a.panel_hero:addChild(a.armature)
end
_B(_M,"removeHeroView",5156)
function addLihuiSprite(a)
a.armature_x=172
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(a.heroInfo:getLihuiId())
a.panel_hero:addChild(a.armature)
a.armature:setPosition(ccp(a.armature_x,-100))
if(a.petArmatrueView)then
a.petArmatrueView:setVisible(false)
end
end
function addPlayerTitle(a)
local b=a.PlayerTitleIcon:new()
a.panel_playerTitle:addChild(b)
a.playerTitle=b
end
function refreshPlayerTitle(a)
local b
if a.heroInfo then
b={id=a.heroInfo:getTitle(),size=2}
else
b={}
end
a.playerTitle:setData(b)
end
function clearHero(a)
a.heroInfo=nil
a.label_name:setText(" ")
a.label_level:setText(" ")
a.label_ziZhi:setText(" ")
a:removeHeroView()
for b=1,4 do
local c=a[string.format("label_name%s",b)]
local d=a[string.format("label_attr%s",b)]
c:setText(" ")
d:setText(" ")
end
a.formationDetailUnionView:clearUnion()
a:clearAura()
end
attr_last=nil
function updateValue(a)
if(a.heroInfo==nil)then
return
end
a.label_name:setText(a.heroInfo:getNameWitheEvolveLevel())
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())))
if a.heroInfo:getQuality()==12 then
g.util.addLabelStrokeHex(a.label_name,"831c78",3)
elseif a.heroInfo:getQuality()==13 then
g.util.addLabelStrokeHex(a.label_name,"883432",3)
else
g.util.addLabelStrokeHex(a.label_name,"11223b")
end
a.label_level:setText(a.heroInfo["level"])
a.label_ziZhi:setText(a.heroInfo["record"]["qualification"])
a.attr_last={}
local b=a.heroInfo:getShowBaseAttr()
for c=1,4 do
local d=a[string.format("label_name%s",c)]
local e=a[string.format("label_attr%s",c)]
local f=b[c]
local h=g.databaseManager.affixReader:getName(f)
local i=a:_getAttr(f)
d:setText(h)
e:setText(i)
a.attr_last[c]=i
end
a:updateUnion()
a:updateAura()
a:updateRemindArrow()
a:updateArmAwakeSkillIcon()
a:updateAngrySkillIcon()
a:updateFashionRed()
a:updateSpiritRed()
a:updateYanWuRed()
a:updateFc()
a:updatePetView()
a:updateLabelUpgradeLevel()
a:updateAwakeLevel()
a:updateHeroSkinRed()
a:updatePillIcon()
end
function updatePillIcon(a)
if a.heroInfo.pill_rank>0 then
a.img_pill:setVisible(true)
local b=g.resPathConst.Icon..a.heroInfo:getCurrentPillImagePath()
a.img_pill:loadTexture(b)
else
a.img_pill:setVisible(false)
end
end
function _getAttr(a,b)return a.AttrCalculateUtil:getAttr(a.heroInfo,b)end
function getGuideName(a)return"FormationDetailView"end
_B(_M,"regGuide",634)
function guideProcess(a,b)
a._guideDto=b
local function c()
Logger.showInfo("guideDto.subFlag == 18--next")
g.guideManager:nextStep(a._guideDto)
end
local d=nil
if b.subFlag==2 then
d=a.panel_hero
elseif b.subFlag==4 then
local e=a.heroInfo
if e.evolve_level and e.evolve_level>0 then
g.guideManager:jump(a._guideDto)
return
end
d=a.panel_hero
elseif b.subFlag==3 then
d=a.panel_union
sendNotification(g.noteConst.HERO_SELECT_HERO_BY_INDEX,{index=3})
elseif b.subFlag==5 or b.subFlag==6 then
local f=1;
Logger.showInfo("g.mainData.heroFormationData:isFormationHaveArm()--%s",g.mainData.heroFormationData:isFormationHaveArm())
if g.mainData.heroFormationData:isFormationHaveArm()==true and b.subFlag==5 then
g.guideManager:jump(a._guideDto)
return
end
Logger.showInfo("#(g.mainData.bagData:getEquipsByType(index) ) --%s",#(g.mainData.bagData:getEquipsByType(f)))
if#(g.mainData.bagData:getEquipsByType(f))==0 and b.subFlag==5 then
g.guideManager:jump(a._guideDto)
return
end
if g.mainData.heroFormationData:getArmInfo(1):getArm(1)==nil and b.subFlag==6 then
Logger.showInfo("位置上没装备")
g.guideManager:jump(a._guideDto)
return
end
g.guideManager:checkSave(a._guideDto)
sendNotification(g.noteConst.HERO_SELECT_HERO_BY_INDEX,{index=2})
a.armSlotGroup:regNextStep(c)
d=a.armSlotGroup:getSlot(2):getUI()
elseif b.subFlag==18 then
a.is_show_panel_spirit=false
Logger.showInfo("guideDto.subFlag == 18--")
a:onButtonSpirit()
a.spiritSlotGroup:regNextStep(c)
d=a.armSlotGroup:getSlot(1):getUI()
else
return
end
local h,i=d:getPosition()
local j=d:getSize()
local k=d:getParent():convertToWorldSpace(ccp(h+j.width/2,i+j.height/2))
if b.subFlag==2 then
k=d:getParent():convertToWorldSpace(ccp(h+j.width/2,i+j.height/4))
end
k=g.util:adapterPosition(k,false)
if b.isLock then
g.guideUIManager:lockScreen(k,j.width/2,j.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(k,j.width/2,j.height/2)
end
end
g.guideUIManager:showGuideFrame(k,j.width/2,j.height/2)
end
_B(_M,"guideClear",108) end)
_R("game/modules/heroFormation/FormationDetailViewEquipPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a)
a.callback_strength=c["callback_strength"]
a.callback_armMaster=c["callback_armMaster"]
a.callback_addArms=c["callback_addArms"]
a.callback_close=c["callback_close"]
a.heroInfo=c["heroInfo"]
a:initLayout()
a:setOutSideClose(true,true,true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_hero3_equip_cell")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_armMasterRed=a.panel:getUIByName("Image_armMasterRed")
a.image_armMasterRed:setVisible(a.heroInfo:getArmInfo():getMasterRedPoint())
end
function createEventTable(a)
local b={}
b["Button_armMaster"]=function()a:onButtonArmMaster()end
b["Button_equip"]=function()a:onButtonEquip()end
b["Button_arm"]=function()a:onButtonArm()end
return b
end
function createTabSound(a)
local b={}
b["Button_armMaster"]=2
b["Button_equip"]=2
b["Button_arm"]=2
return b
end
function onButtonArmMaster(a)a.callback_armMaster()end
function onButtonEquip(a)a.callback_addArms()end
function onButtonArm(a)a.callback_strength()end
_B(_M,"close",961)
function getName(a)return g.panelNameConst.formationDetailViewEquipPanel end end)
_R("game/modules/heroFormation/FormationDetailViewRightCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",1015,"createInstance",239)
function setData(a,b)
a.data=b
local c=b.parent
a.parent=b.parent
c.label_level=a.ui:getUIByName("Label_levelNum")
c.label_ziZhi=a.ui:getUIByName("Label_qualificationNum")
c.label_upgrade_level=a.ui:getUIByName("Label_upgrade_level")
c.panel_level=a.ui:getUIByName("Panel_level")
c.panel_awake_level=a.ui:getUIByName("Panel_awake_level")
for d=1,6 do
c["Image_star_on"..d]=a.ui:getUIByName(string.format("Image_star%s_on",d))
end
c.label_attr1=a.ui:getUIByName("Label_1Num")
c.label_attr2=a.ui:getUIByName("Label_2Num")
c.label_attr3=a.ui:getUIByName("Label_3Num")
c.label_attr4=a.ui:getUIByName("Label_4Num")
c.label_name1=a.ui:getUIByName("Label_1")
c.label_name2=a.ui:getUIByName("Label_2")
c.label_name3=a.ui:getUIByName("Label_3")
c.label_name4=a.ui:getUIByName("Label_4")
c.panel_union=a.ui:getUIByName("Panel_union")
c.skill_slot1=a.ui:getUIByName("Image_skillBg1")
c.skill_slot2=a.ui:getUIByName("Image_skillBg2")
c.skill_slot3=a.ui:getUIByName("Image_skillBg3")
c.listView_union=a.ui:getUIByName("ListView_union")
end
function initLayout(a)
a.ui=g.baseJsonUI:new("UI_heroFormation_hero3_list_cell")
a:addChild(a.ui)
a:setSize(a.ui:getSize())
a.ui:addEvent(a:createEventTable())
a.ui:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Panel_detailAttr_alert"]=58
return b
end
function createEventTable(a)
local b={}
b["Panel_union"]=function()a.parent:onTouchUnionPanel()end
b["Panel_detailAttr_alert"]=function()a.parent:onTouchDetailAttrPanel()end
return b
end
function dispose(a)
if hasNotification(g.noteConst.NOTE_HERO_FORMATION_CLEAR_HERO,a)then
removeNotification(g.noteConst.NOTE_HERO_FORMATION_CLEAR_HERO,a)
end
super.dispose(a)
end end)
_R("game/modules/heroFormation/FormationDetailViewTrainPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RM"hero.HeroProxy"
HeroPillProxy=_RM"heroPill.main.HeroPillProxy"
_B(_M,"ctor",4728)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_hero3_train_cell")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.button_starsoul=a.panel:getUIByName("Button_starSoul")
a.button_herobreach=a.panel:getUIByName("Button_herobreach")
a.image_breachRed=a.panel:getUIByName("Image_breachRed")
a.button_awake=a.panel:getUIByName("Button_awake")
a.image_awakeRed=a.panel:getUIByName("Image_awakeRed")
a.button_pill=a.panel:getUIByName("Button_pill")
a.image_pillRed=a.panel:getUIByName("Image_pillRed")
a.pos_x_list={}
a.pos_x_list[1]=a.button_starsoul:getPositionX()
a.pos_x_list[2]=a.button_herobreach:getPositionX()
a.pos_x_list[3]=a.button_awake:getPositionX()
a.pos_x_list[4]=a.button_pill:getPositionX()
a.button_index=0
a:updateButtonStarsoul()
a:updateButtonBreach()
a:updateButtonAwake()
a:updateButtonPill()
end
_B(_M,"updateButtonPos",2981)
function updateButtonStarsoul(a)
if a.heroInfo["isProtagonist"]then
local b=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_108)
a.button_starsoul:setVisible(b)
if(b)then
a:updateButtonPos(a.button_starsoul)
end
else
a.button_starsoul:setVisible(false)
end
end
_B(_M,"updateButtonBreach",6749)
function updateButtonPill(a)
if a.heroInfo:isCanUpPill()then
a.button_pill:setVisible(true)
local b=HeroPillProxy:ins():checkRedPoint(a.heroInfo)
a.image_pillRed:setVisible(b)
a:updateButtonPos(a.button_pill)
else
a.button_pill:setVisible(false)
end
end
_B(_M,"updateButtonAwake",7138,"createEventTable",5898,"createTabSound",3837,"onButtonStarSoul",1176,"onButtonHerobreach",4628,"onButtonAwake",4081,"onButtonPill",2546,"close",961,"getName",402) end)
_R("game/modules/heroFormation/FormationDetailViewUIEffectUtil",function(...) module(...,seeall"lib.Class",_PS)UIEffectUtil=require"ui.UIEffectUtil"isReady=nil jsonUI=nil
function regUI(a,b)a.jsonUI=b a:initLayout()end
function initLayout(a)for b=1,8 do a[string.format("image_slot%s",b)]=a.jsonUI:getUIByName(string.format("Image_slot%s",b))a[string.format("image_slot_red%s",b)]=a.jsonUI:getUIByName(string.format("Image_slot_red%s",b))end for c=5,6 do a[string.format("image_frame%s",c)]=a.jsonUI:getUIByName(string.format("Image_frame%s",c))end a.panel_title=a.jsonUI:getUIByName"Panel_title"a.panel_bottom=a.jsonUI:getUIByName"Panel_bottom"a.image_bgRight=a.jsonUI:getUIByName"ListView_right_attrs"a.panel_touch=a.jsonUI:getUIByName"Panel_touch"end
_B(_M,"play",192) end)
_R("game/modules/heroFormation/FormationScene",function(...) module(...,_SU"BaseScene",_PS)
FormationDetailView=_RM"heroFormation.FormationDetailView"
HeroUnionView=_RM"heroUnion.HeroUnionView"
GodAnimalView=_RM"godAnimal.GodAnimalView"
TopAnimalView=_RM"topAnimal.TopAnimalView"
CounsellorView=_RM"counsellor.CounsellorView"
HeroBuddyView=_RM"heroBuddy.HeroBuddyView"
FormationProxy=_RM"formation.FormationProxy"
FormationSlotItem=_RM"heroFormation.component.FormationSlotItem"
FormationView=_RM"formation.FormationView"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
UIEffectUtil=_RU"UIEffectUtil"
BroadcastView=_RM"main.broadcast.BroadcastView"
UIEffect_total_frame=60
detailView=nil
unionView=nil
formationView=nil
currentPosition=nil
ui_effect_flag=nil
playSkillMap=nil
bg1_path="jsonUI/publicSource/big/big_bg_lineUp_changjing.jpg"
bg2_path="jsonUI/publicSource/big/big_bg_zhenrong.jpg"
NEWEFFECT="common/newziUI"
effect_sence_zhucheng_shengdan_1="common/effect_sence_zhucheng_shengdan_1"
effect_sence_zhucheng_shengdan_2="common/effect_sence_zhucheng_shengdan_2"
effect_sence_zhucheng_shengdan_3="common/effect_sence_zhucheng_shengdan_3"
function loadRes(a)
g.assetManager:loadRes(NEWEFFECT)
g.assetManager:loadRes(effect_sence_zhucheng_shengdan_1)
g.assetManager:loadRes(effect_sence_zhucheng_shengdan_2)
g.assetManager:loadRes(effect_sence_zhucheng_shengdan_3)
end
function removeRes(a)
g.assetManager:removeRes(NEWEFFECT)
g.assetManager:removeRes(effect_sence_zhucheng_shengdan_1)
g.assetManager:removeRes(effect_sence_zhucheng_shengdan_2)
g.assetManager:removeRes(effect_sence_zhucheng_shengdan_3)
end
function enterShow(a,b)
a.proxy=a.FormationProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady(b or 1)end)
end
function regNote(a)
regNotification(g.noteConst.FORMATION_HERO_ON,a.sendHeroOn,a)
regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)
regNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,a.updateFormationGodAnimal,a)
regNotification(g.noteConst.FORMATION_TOPANIMAL_CHG_OK,a.updateFormationTopAnimal,a)
regNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK,a.refreshCounsellorRedPDelay,a)
regNotification(g.noteConst.COUNSELLOR_PANEL_CLOSE,a.refreshCounsellorRedP,a)
regNotification(g.noteConst.HERO_DETAIL_CLOSE,a.onHeroDetailClose,a)
regNotification(g.noteConst.HERO_PILL_CLOSE,a.onUpdatePillIcon,a)
regNotification(g.noteConst.HERO_SELECT_HERO_BY_INDEX,a.onHeroSelectByIndex,a)
regNotification(g.noteConst.NOTE_FC_AND_ATTR_ADD,a.onFcAndAttrAdd,a)
regNotification(g.noteConst.ARM_EXT_MAIN_PANEL_CLOSE,a.onHeroDetailClose,a)
regNotification(g.noteConst.NOTE_FASHION_CHANGE,a.onFashionChange,a)
regNotification(g.noteConst.NOTE_FASHION_STRENGTH_OK,a.onFashionStrengthOk,a)
regNotification(g.noteConst.HERO_UPGRADE_PANEL_CLOSE,a.onHeroDetailClose,a)
regNotification(g.noteConst.HERO_AWAKE_PANEL_CLOSE,a.onHeroAwakeClose,a)
regNotification(g.noteConst.FASHIONBRIGHTBOOK_REFRESH_RP,a.onFashionStrengthOk,a)
regNotification(g.noteConst.NOTE_HEROSKIN_UP_SECCESS,a.onSkinStrengthOk,a)
regNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN,a.onSkinStrengthOk,a)
regNotification(g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,a.onSkinStrengthOk,a)
end
function removeNote(a)
removeNotification(g.noteConst.FORMATION_HERO_ON,a)
removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)
removeNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,a)
removeNotification(g.noteConst.FORMATION_TOPANIMAL_CHG_OK,a)
removeNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK,a)
removeNotification(g.noteConst.COUNSELLOR_PANEL_CLOSE,a)
removeNotification(g.noteConst.HERO_DETAIL_CLOSE,a)
removeNotification(g.noteConst.HERO_PILL_CLOSE,a)
removeNotification(g.noteConst.HERO_SELECT_HERO_BY_INDEX,a)
removeNotification(g.noteConst.NOTE_FC_AND_ATTR_ADD,a)
removeNotification(g.noteConst.ARM_EXT_MAIN_PANEL_CLOSE,a)
removeNotification(g.noteConst.NOTE_FASHION_CHANGE,a)
removeNotification(g.noteConst.NOTE_FASHION_STRENGTH_OK,a)
removeNotification(g.noteConst.HERO_UPGRADE_PANEL_CLOSE,a)
removeNotification(g.noteConst.HERO_AWAKE_PANEL_CLOSE,a)
removeNotification(g.noteConst.FASHIONBRIGHTBOOK_REFRESH_RP,a)
removeNotification(g.noteConst.NOTE_HEROSKIN_UP_SECCESS,a)
removeNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN,a)
removeNotification(g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,a)
end
function onHeroAwakeClose(a)
if(a.detailView)then
a.detailView:addHeroView()
a.detailView:updateValue()
a.formationSlotItem:addHero(a.currentPosition)
end
end
_B(_M,"onSkinStrengthOk",1583,"onFashionStrengthOk",1583)
function onFashionChange(a,b)
if(a.detailView)then
a.detailView:addHeroView()
a.detailView:updateValue()
end
local c=b["data"]
if(c)then
a.formationSlotItem:addHero(c)
a.formationSlotItem:checkHeroRedPointByPos(c)
end
end
function onFcAndAttrAdd(a,b)
local c=b["data"]
g.fcChangeMotionItem:showFcByValue(c[2],c[1])
g.tipsManager:showAttributeChangeTips({["attr"]=c[3],["gap"]=-50})
end
function onHeroSelectByIndex(a,b)
if b.data then
if b.data.index==3 or b.data.index==1 then
a._guideSelectedIndex=true
a:setIndex(b.data.index)
end
end
end
function dataReady(a,b)
g.stat.sendStat(g.pointConst.POINT_HERO_FORMATION)
g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/heroFormation")
a:loadRes()
a:regNote()
a:initLayout()
if not a._guideSelectedIndex then
a:setIndex(b)
end
a._guideSelectedIndex=nil
local c=CCDelayTime:create(UIEffect_total_frame/60)
local d=CCCallFunc:create(function()
g.guideManager:register(a)
end)
a:runAction(CCSequence:createWithTwoActions(c,d))
a:sceneReady()
end
function setIndex(a,b)
if(a.currentPosition==b)then
return
end
a.currentPosition=b
a:setCurrentShowHero(b)
a.formationSlotItem:setSelect(b)
local c=CCDelayTime:create(UIEffect_total_frame/60)
local d=CCCallFunc:create(function()
a.detailView:regGuide()
end)
a:runAction(CCSequence:createWithTwoActions(c,d))
end
function clearIndex(a)a.currentPosition=nil a.formationSlotItem:cancelSelect()end
function initLayout(a)
a._scene=g.baseJsonUI:new("UI_heroFormation_main")
a:addWidget(a._scene)
a._scene:addEvent(a:createEventTable())
a._scene:addTouchBeginSoundMap(a:createTabSound())
a.button_back=a._scene:getUIByName("Button_exit")
a.image_bg=a._scene:getUIByName("Image_heroFormation_l2")
a.listView=a._scene:getUIByName("ListView_hero")
local b=a:_creatFormationSlotItem()
a.formationSlotItem=b
b.onTouchPosition=function(b)if a._resourcesUI then a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end a:setIndex(b)end
b.onTouchUnion=function()if a._resourcesUI then a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end a:showUnionView()a.formationSlotItem:setSelect(7)end
b.onTouchBuddy=function()
local b=g.databaseManager.currentConfigReader:getBuddyLevelLimit()
if g.mainData.userdata.level>=b then
a:showBuddyView()
a.formationSlotItem:setSelect(8)
if a._resourcesUI then
a._resourcesUI:regInfo({{g.priceTypeConst.ITEM,19010},g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
else
g.alertSuspend:showAlert(string.format(lang("translate_1026"),b))
end
end
b.onTouchGodAnimal=function()
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_102,true)then
a:showGodAnimalView()
a.formationSlotItem:setSelect(9)
if a._resourcesUI then
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
end
end
b.onTouchTopAnimal=function()
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_268,true)then
a:showTopAnimalView()
a.formationSlotItem:setSelect(11)
if a._resourcesUI then
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
end
end
b.onTouchCounsellor=function()
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_204,true)then
a:showCounsellorView()
a.formationSlotItem:setSelect(10)
if a._resourcesUI then
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
end
end
a.listView:pushBackCustomItem(b)
a:showDetailView()
a:addResourceUI()
a:partnerShowUiPoint()
a:refreshGodAnimalRedP()
a:refreshTopAnimalRedP()
a:refreshCounsellorRedP()
a.playSkillMap={}
a.broadcastView=BroadcastView:new({scene=g.sceneNameConst.formationScene})
a.broadcastView:setPosition(ccp(218,475))
a:addWidget(a.broadcastView)
UIEffectUtil:playFadeIn(a["image_bg"],1,6)
UIEffectUtil:playFadeIn(a["button_back"],1,6)
UIEffectUtil:playFadeInAndMoveTo(a.formationSlotItem.panel,21,28,-164,0)
if(a._resourcesUI)then
UIEffectUtil:playFadeInAndMoveTo(a._resourcesUI._container,21,28,0,210)
end
end
function _creatFormationSlotItem(a)local b=a.FormationSlotItem:new()return b end
function partnerShowUiPoint(a)
a.formationSlotItem:checkHeroRedPoint()
a.formationSlotItem:checkPartnerRedPoint()
a.formationSlotItem:checkBuddyRedPoint()
end
function refreshGodAnimalRedP(a)a.formationSlotItem:refreshGodAnimalRedP()end
function refreshTopAnimalRedP(a)a.formationSlotItem:refreshTopAnimalRedP()end
function refreshCounsellorRedPDelay(a)
g.uiEffectUtil:delayDoCallback(a,30,function()
a.formationSlotItem:refreshCounsellorRedP()
end)
end
function refreshCounsellorRedP(a)a.formationSlotItem:refreshCounsellorRedP()end
function addResourceUI(a)
a._resourcesUI=a.ResourcesUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
function createEventTable(a)
local b={}
b["Button_exit"]=function()g.guideManager:nextStep(a._guideDto);a:back()end
b["Button_lineUp"]=function()a:showFormationView()end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_lineUp"]=56
return b
end
_B(_M,"showFormationPanel",1144,"updateBg",36,"showFormationView",1144)
function showDetailView(a)
a:hideUnionView()
a:hideBuddyView()
a:hideGodAnimalView()
a:hideTopAnimalView()
a:hideCounsellorView()
a:clearFormationView()
a:updateBg(bg2_path)
if(a.detailView==nil)then
a.detailView=a:_creatFormationDetailView()
a.ui_effect_flag=true
a:addWidget(a.detailView.ui)
else
a.detailView.ui:setVisible(true)
end
end
function _creatFormationDetailView(a)
local b=a.FormationDetailView:new(a.ui_effect_flag)
b.formationScene=a
return b
end
function showUnionView(a)
a.currentPosition=nil
a:hideDetailView()
a:hideBuddyView()
a:hideGodAnimalView()
a:hideTopAnimalView()
a:hideCounsellorView()
a:clearFormationView()
a:updateBg(bg2_path)
if(a.unionView==nil)then
a.unionView=a:_creatHeroUnionView()
a.unionView.formationScene=a
a:addWidget(a.unionView.ui)
elseif(a.unionView.ui:isVisible()==false)then
a.unionView:update()
a.unionView.ui:setVisible(true)
end
end
function showBuddyView(a)
a.currentPosition=nil
a:hideDetailView()
a:hideUnionView()
a:hideGodAnimalView()
a:hideTopAnimalView()
a:hideCounsellorView()
a:clearFormationView()
a:updateBg(bg2_path)
if(a.buddyView==nil)then
a.buddyView=a:_creatHeroBuddyView()
a.buddyView.formationScene=a
a:addWidget(a.buddyView.ui)
elseif(a.buddyView.ui:isVisible()==false)then
a.buddyView:update()
a.buddyView.ui:setVisible(true)
end
end
function showGodAnimalView(a)
a.currentPosition=nil
a:hideDetailView()
a:hideUnionView()
a:hideBuddyView()
a:hideTopAnimalView()
a:hideCounsellorView()
a:clearFormationView()
a:updateBg(bg2_path)
if(a.godAnimalView==nil)then
a.godAnimalView=a:_creatGodAnimalView()
a.godAnimalView.formationScene=a
a:addWidget(a.godAnimalView.ui)
elseif(a.godAnimalView.ui:isVisible()==false)then
a.godAnimalView:update()
a.godAnimalView.ui:setVisible(true)
end
a.godAnimalView:playChooseSound()
end
function showTopAnimalView(a)
a.currentPosition=nil
a:hideDetailView()
a:hideUnionView()
a:hideBuddyView()
a:hideGodAnimalView()
a:hideCounsellorView()
a:clearFormationView()
a:updateBg(bg2_path)
if(a.topAnimalView==nil)then
a.topAnimalView=a:_creatTopAnimalView()
a.topAnimalView.formationScene=a
a:addWidget(a.topAnimalView.ui)
elseif(a.topAnimalView.ui:isVisible()==false)then
a.topAnimalView:update()
a.topAnimalView.ui:setVisible(true)
end
a.topAnimalView:playChooseSound()
end
function showCounsellorView(a)
a.currentPosition=nil
a:hideGodAnimalView()
a:hideTopAnimalView()
a:hideDetailView()
a:hideUnionView()
a:hideBuddyView()
a:clearFormationView()
a:updateBg(bg2_path)
if(a.counsellorView==nil)then
a.counsellorView=a:_creatCounsellorView()
a.counsellorView.formationScene=a
a:addWidget(a.counsellorView.ui)
elseif(a.counsellorView.ui:isVisible()==false)then
a.counsellorView:update()
a.counsellorView.ui:setVisible(true)
end
a.counsellorView:playChooseSound()
end
function _creatHeroBuddyView(a)return HeroBuddyView:new()end
function _creatGodAnimalView(a)return GodAnimalView:new()end
function _creatTopAnimalView(a)return TopAnimalView:new()end
function _creatCounsellorView(a)return CounsellorView:new()end
function _creatHeroUnionView(a)return a.HeroUnionView:new()end
function hideDetailView(a)
if(a.detailView)then
a.detailView:removeHeroSound()
a.detailView.ui:setVisible(false)
end
end
function hideUnionView(a)
if(a.unionView)then
a.unionView.ui:setVisible(false)
end
end
function hideBuddyView(a)
if(a.buddyView)then
a.buddyView.ui:setVisible(false)
end
end
function hideGodAnimalView(a)
if(a.godAnimalView)then
a.godAnimalView.ui:setVisible(false)
end
end
function hideTopAnimalView(a)
if(a.topAnimalView)then
a.topAnimalView.ui:setVisible(false)
end
end
function hideCounsellorView(a)
if(a.counsellorView)then
a.counsellorView.ui:setVisible(false)
end
end
function clearDetailView(a)
if(a.detailView)then
a.detailView:dispose()
a.detailView=nil
end
end
function clearUnionView(a)
if(a.unionView)then
a.unionView:dispose()
a.unionView=nil
end
end
function clearBuddyView(a)
if(a.buddyView)then
a.buddyView:dispose()
a.buddyView=nil
end
end
function clearGodAnimalView(a)
if(a.godAnimalView)then
a.godAnimalView:dispose()
a.godAnimalView=nil
end
end
function clearTopAnimalView(a)
if(a.topAnimalView)then
a.topAnimalView:dispose()
a.topAnimalView=nil
end
end
function clearCounsellorView(a)
if(a.counsellorView)then
a.counsellorView:dispose()
a.counsellorView=nil
end
end
function clearFormationView(a)
if(a.formationView)then
a.formationView:dispose()
a.formationView=nil
end
end
function moveListView(a,b)
if(b>=5)then
a.listView:jumpToBottom()
else
a.listView:jumpToTop()
end
end
function setCurrentShowHero(a,b)a:showDetailView()a.detailView:setCurrentPosition(b)end
function sendHeroOn(a,b)
local c=b["data"]["heroInfo"]
local d=b["data"]["pos"]
a.proxy:sendSetHero2PositionRequest(d,c["hid"])
end
function onHeroOnOK(a,b)
local c,d=b["data"][1],b["data"][2]
a.formationSlotItem:addHero(c)
a.formationSlotItem:setSelect(c)
a:setCurrentShowHero(c)
end
function updateFormationGodAnimal(a)
a.formationSlotItem:updateGodAnimal()
a.formationSlotItem:refreshGodAnimalRedP()
end
function updateFormationTopAnimal(a)
a.formationSlotItem:updateTopAnimal()
a.formationSlotItem:refreshTopAnimalRedP()
end
_B(_M,"onUpdatePillIcon",1583)
function onHeroDetailClose(a)
if(a.detailView)then
a.detailView:updateValue()
end
if a.buddyView then
a.buddyView:update()
end
end
_B(_M,"back",531)
function clearResourcesUI(a)
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
end
function clearFormationSlotItem(a)
if(a.formationSlotItem)then
a.formationSlotItem:dispose()
a.formationSlotItem=nil
end
end
function clear(a)
g.fcChangeMotionItem:remove()
g.tipsManager:removeAttributeChangeTips()
g.guideManager:unregister(a)
a:removeRes()
g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/heroFormation")
a.currentPosition=nil
a:clearResourcesUI()
a:removeNote()
a:clearDetailView()
a:clearUnionView()
a:clearFormationView()
a:clearFormationSlotItem()
a:clearBuddyView()
a:clearGodAnimalView()
a:clearTopAnimalView()
a:clearCounsellorView()
if(a.broadcastView)then
a.broadcastView:dispose()
end
end
function getGuideName(a)return"FormationScene"end
function guideProcess(a,b)
a._guideDto=b
local c=function()
g.guideManager:nextStep(b)
end
if b.subFlag==2 or b.subFlag==3 or b.subFlag==21 then
local d=b.subFlag
if d~=21 and g.mainData.heroFormationData:getHeroInfo(d)then
g.guideManager:jump(a._guideDto)
return
end
if d==21 then
d=2
local e=g.mainData.heroFormationData:getHeroInfo(d)
if e.level>1 then
g.guideManager:jump(a._guideDto)
return
end
end
g.guideUIManager:lockScreen(ccp(0,0),0,0)
g.guideUIManager:setBlack(ccp(0,0),0,0)
local f=CCDelayTime:create(1/60)
local h=CCCallFunc:create(function()
a.listView:setTouchMovedEnabled(false)
local e=a.formationSlotItem:getSlotItemByIndex(d)
a.formationSlotItem:regGuideNextStepCb(c)
local f,h=e:getPosition()
local i=e:getSize()
local j=e:getParent():convertToWorldSpace(ccp(f+i.width/2,h+i.height/2))
j=g.util:adapterPosition(j,false)
if b.isLock then
g.guideUIManager:lockScreen(j,i.width/2,i.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(j,i.width/2,i.height/2)
else
g.guideUIManager:hideBlack()
end
else
g.guideUIManager:unlockScreen()
end
g.guideUIManager:showGuideFrame(j,i.width/2,i.height/2)
end)
a:runAction(CCSequence:createWithTwoActions(f,h))
elseif b.subFlag==1 then
local i=a.button_back
local j,k=i:getPosition()
local l=i:getSize()
local m=i:getParent():convertToWorldSpace(ccp(j+l.width/2,k-l.height/2))
m=g.util:adapterPosition(m,false)
if b.isLock then
g.guideUIManager:lockScreen(m,l.width/2,l.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(m,l.width/2,l.height/2)
end
end
g.guideUIManager:showGuideFrame(m,l.width/2,l.height/2)
end
end
function guideClear(a)
if a._guideDto and(a._guideDto.subFlag==2 or a._guideDto.subFlag==3)then
a.listView:setTouchMovedEnabled(true)
end
a._guideDto=nil
end
function upToTop(a)
if a.detailView then
a.detailView:updateMoraleRed()
end
end end)
_R("game/modules/heroFormation/FormationUtil",function(...) module(...,seeall("lib.Class"),_PS)
HeroConst=_RC"HeroConst"
ArmUtil=_RM"arm.ArmUtil"
HeroProxy=_RM"hero.HeroProxy"
ArmProxy=_RM"arm.ArmProxy"
ArmConst=_RC"ArmConst"
SpiritUtil=_RM"heroSpirit.SpiritUtil"
BrochureUtil=_RM"brochure.BrochureUtil"
BingFuUtil=_RM"bingfu.BingFuUtil"
PetProxy=_RM"pet.PetProxy"
SpiritProxy=_RM"heroSpirit.SpiritProxy"
ArmRedProxy=_RM"armRed.ArmRedProxy"
GodArmProxy=_RM"godArm.GodArmProxy"
ArmEvolveProxy=_RM"armEvolve.ArmEvolveProxy"
PetProxy=_RM"pet.PetProxy"
soulStoneUtil=_RM"heroSoulStone.SoulStoneUtil"
soulJadeUtil=_RM"heroSoulJade.SoulStoneUtil"
_B(_M,"isHaveBetterArm",8011,"getEquipsByType",6031,"getPositionRpState",7536,"getPositionRpStateByPos",7320,"getPositionArmRpState",6535,"_getPositionHaveHeroToFit",6406,"isFormationHaveArmToFit",6441,"_getPositionHaveArmToFit",5587,"_compareOldArmWithNewArms",5529,"getToFitArms",6626,"isHeroCanProgress",5424,"isHeroCanLevelUp",4881,"isArmCanProgress",7624,"isArmCanToRed",7886)
function getHeroSkinState(a,b)
if not b or not g.mainData.heroSkinData or not g.mainData.heroSkinData:isOpen()then
return false
end
local c=b.formationPos and g.mainData.heroFormationData:getSkinInfo(b.formationPos)or nil
if c and c.id and c.id>0 and c:getItem()and c:getItem():isSkinCanLevelUp()then
return true
end
local d=(b.record and b.record.heroSkin_dress_id)or{}
for e,f in ipairs(d)do
local h=g.mainData.heroSkinData:getSkinById(f)
if h and h:isSkinCanStarUp()then
return true
end
end
local i=g.mainData.heroSkinData:getSkinsNew()or{}
for j,k in ipairs(d)do
if i[k]then
return true
end
end
return false
end
function getFashionState(a,b)
if(b==1)then
if(g.mainData.userdata.dress_id==1)then
local c=0
for d,e in pairs(g.mainData.userdata.dress_info)do
c=c+1
end
if(c>1)then return true end
end
if g.mainData.fashionBrightBookData:getFashionBrightBookRP()then
return true
end
end
return false
end
_B(_M,"getToFitBrochure",6976,"getToFitBingFu",6223,"getToFitBingShu",6224,"getToFitPloy",6226,"getToFitJobSkill",6225)
function getToFitSpirits(a,b,c)
local d={}
local e={}
local f=g.mainData.heroFormationData:getSpiritInfo(b)
local h=g.mainData.userdata.slot2Spirit
local i=h[c]
local j=f:getItem(c)
local k=nil
if(j)then
k=j["type"]
end
for l,m in pairs(g.mainData.bagData.bagSpiritMap)do
if(m["dbItem"]["if_exp"]~=1)then
if(i[m["affix_type"]])then
if(f:isHaveType(m["dbItem"]["type"])==false)then
table.insert(d,m)
elseif(m["type"]==k)then
table.insert(d,m)
end
end
end
end
local n=g.mainData.heroFormationData:getAllSpirits()
for o,p in pairs(n)do
if(p["formationPos"]~=b)then
if(i[p["affix_type"]])then
if(f:isHaveType(p["dbItem"]["type"])==false)then
table.insert(e,p)
elseif(p["type"]==k)then
table.insert(e,p)
end
end
end
end
return d,e
end
_B(_M,"getToFitYanWu",6632,"isHaveBetterYanWu",517,"getToFitSoulStone",6586,"getToFitSoulJade",6585,"isHaveBetterSoulStone",7095,"_compareOldSoulStoneWithNewBrochures",3767,"isHaveBetterSoulJade",7094,"_compareOldSoulJadeWithNewBrochures",3766,"isHaveBetterSpirit",8033,"_compareOldSpiritWithNewSpirits",3765,"getPositionSpiritRpState",4559,"isFormationHaveSpiritToFit",5383,"_getPositionHaveSpiritToFit",5520,"isSpiritCanProgress",2866,"_getPositionHaveSpiritToProgress",5908,"isCanOpenUnionByIndex",6126,"isCanOpenUnion",6522,"isHaveBetterBrochure",7093,"_compareOldBrochureWithNewBrochures",3764)
function isHaveBetterBingFu(a,b)
local c={}
local d=g.mainData.heroFormationData:getBingFuInfo(b)
local e=d:getItem()
for f,h in pairs(g.mainData.bingFuData.bingFuMap)do
if(h.isActivate and(not h.formationPos))then
table.insert(c,h)
end
end
if(e==nil)then
return#c>0
else
if(#c>0)then
return a:_compareOldBingFuWithNewBingFus(e,c)
else
return false
end
end
end
function isHaveBetterBingShu(a,b)
local c={}
local d=g.mainData.heroFormationData:getBingShuInfo(b)
local e=d:getItem()
for f,h in pairs(g.mainData.bingShuData.bingShuMap)do
if(h.isActivate and(not h.formationPos))then
table.insert(c,h)
end
end
if(e==nil)then
return#c>0
end
return false
end
function isHaveBetterJobSkill(a,b)
local c={}
local d=g.mainData.heroFormationData:getJobSkillInfo(b)
local e=d:getItem()
for f,h in pairs(g.mainData.jobData.jobSkillMap)do
if(h.isActivate and(not h.formationPos))then
table.insert(c,h)
end
end
if(e==nil)then
return#c>0
end
return false
end
_B(_M,"_compareOldBingFuWithNewBingFus",3763,"isArmCanEvolve",5708) end)
_R("game/modules/heroFormation/GodAnimalChooseItem",function(...) module(...,_SU"BaseListViewCell",_PS)
FormationProxy=_RM("formation.FormationProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TemplateItem=_RS"item.TemplateItem"
GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"
GodAnimalProtectionProxy=_RM("godAnimal.protection.GodAnimalProtectionProxy"):ins()
_B(_M,"ctor",7035)
function setData(a,b,c)
super.setData(a,b,c)
local d=b.dbItem
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
if b.progress_level>0 then
a.nameLab:setText(string.format("%s +%d",d.name,b.progress_level))
else
a.nameLab:setText(d.name)
end
a.levelLab:setText("LV."..b.reinforce_level)
a:addItemIcon(b)
end
_B(_M,"addItemIcon",7129,"iconSelected",5079)
function createEventTable(a)
local b={}
b["Button_add"]=function()
local b={}
b["item"]=a.data
sendNotification(g.noteConst.NOTE_GODANIMAL_CHOOSE,b)
end
return b
end
_B(_M,"createTabSound",1917,"clearData",222,"dispose",224) end)
_R("game/modules/heroFormation/GodAnimalChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
FormationProxy=_RM("formation.FormationProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
GodAnimalChooseItem=_RM"heroFormation.GodAnimalChooseItem"
GodAnimalProtectionProxy=_RM("godAnimal.protection.GodAnimalProtectionProxy"):ins()
TYPE_FORMATION=1
TYPE_PROTECTION=2
_B(_M,"dispose",994,"clear",2240)
function removeNoter(a)removeNotification(g.noteConst.NOTE_GODANIMAL_CHOOSE,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_GODANIMAL_CHOOSE,a.receiveChooseNoter,a)
end
_B(_M,"ctor",5945)
function initPanel(a)
a:setOutSideClose(true)
a.panel=g.baseJsonUI:new("UI_heroFormation_godAnimalChoose")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
local b=g.mainData.bagData:getItemsByType(g.itemConsts.ITEM_TYPE_GOD_ANIMAL)
if a.use_type==TYPE_FORMATION then
local c=g.mainData.heroFormationData.godAnimalData
if a.index==1 then
if c[2]~=nil then
b=a:exceptGodAnimal(b,c[2].dbItem.position)
end
if c[3]~=nil then
b=a:exceptGodAnimalByProtoId(b,c[3].dbItem.prototype)
end
if c[4]~=nil then
b=a:exceptGodAnimalByProtoId(b,c[4].dbItem.prototype)
end
elseif a.index==2 then
if c[1]~=nil then
b=a:exceptGodAnimal(b,c[1].dbItem.position)
end
if c[3]~=nil then
b=a:exceptGodAnimalByProtoId(b,c[3].dbItem.prototype)
end
if c[4]~=nil then
b=a:exceptGodAnimalByProtoId(b,c[4].dbItem.prototype)
end
elseif a.index==3 then
if c[1]~=nil then
b=a:exceptGodAnimalByProtoId(b,c[1].dbItem.prototype)
end
if c[2]~=nil then
b=a:exceptGodAnimalByProtoId(b,c[2].dbItem.prototype)
end
if c[4]~=nil then
b=a:exceptGodAnimalByProtoId(b,c[4].dbItem.prototype)
end
elseif a.index==4 then
if c[1]~=nil then
b=a:exceptGodAnimalByProtoId(b,c[1].dbItem.prototype)
end
if c[2]~=nil then
b=a:exceptGodAnimalByProtoId(b,c[2].dbItem.prototype)
end
if c[3]~=nil then
b=a:exceptGodAnimalByProtoId(b,c[3].dbItem.prototype)
end
end
end
a:sortGodAnimalBagData(b)
local d=a.panel:getUIByName("ListView_godAnimal")
local e=a.panel:getUIByName("Label_empty")
if#b==0 then
e:setVisible(true)
else
e:setVisible(false)
end
d:setDirection(1)
d:setTouchEnabled(true)
d:setBounceEnabled(true)
a.godAnimalLVA=ListViewWithBaseCellAdapter:new()
a.godAnimalLVA:regUI(d,GodAnimalChooseItem,131,10,2,457,18)
a.godAnimalLVA:resetData(b)
end
_B(_M,"exceptGodAnimal",5137,"exceptGodAnimalByProtoId",5138,"sortGodAnimalBagData",7526)
function receiveChooseNoter(a,b)
local c=b["data"]
if c then
local d=c["item"]
local e=function()
local b=a.sure_back
a:close()
if b then
b()
end
end
if a.use_type==TYPE_FORMATION then
FormationProxy:sendAddGodAnimal(d,a.index,e)
else
GodAnimalProtectionProxy:sendAddProtection(d,a.protection_id,e)
end
end
end
function getName(a)return g.panelNameConst.godAnimalChoosePanel end end)
_R("game/modules/heroFormation/HeroAuraDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroAuraDetailCell=_RM"heroFormation.component.HeroAuraDetailCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b,c)
super.ctor(a)
a.aura_id=c
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_aura_group")
a:addWidget(a.panel)
a.listView_hero=a.panel:getUIByName("ListView_hero")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_hero,HeroAuraDetailCell,105,10,1,204,0)
a.label_title=a.panel:getUIByName("Label_tilte")
a:refreshPanel()
end
function refreshPanel(a)
local b=g.databaseManager.heroAuraReader:getRowById(a.aura_id)
a._listViewAdapter:resetData(b["condition_ids"])
a:setListViewPos(b["condition_ids"])
a.label_title:setText(b["condition_name"])
end
_B(_M,"setListViewPos",5332,"dispose",224)
function getName(a)return g.panelNameConst.heroAuraDetailPanel end end)
_R("game/modules/heroFormation/HeroAuraPanel",function(...) module(...,_SU"BasePanel",_PS)
AttrItemAuraItem=_RM"heroFormation.component.attr.AttrItemAuraItem"
_B(_M,"ctor",3266)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_auraPop")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_aura")
a:updateContent()
end
function updateContent(a)
local b=a.heroInfo:getAuraInfo()
for c,d in ipairs(a.heroInfo["record"]["aura_id"])do
local e=g.databaseManager.heroAuraReader:getRowById(d)
local f=AttrItemAuraItem:new()
f:setHeroInfo(a.heroInfo,d)
local h=false
for i,j in ipairs(b)do
if d==j then
h=true
break
end
end
f:setState(h)
a.listView:pushBackCustomItem(f)
end
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.heroAuraPanel end end)
_R("game/modules/heroFormation/HeroCareerPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",2694)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_career")
a:addWidget(a.panel)
local b=a.panel:getUIByName("Label_type1")
local c=a.panel:getUIByName("Label_type2")
local d=a.panel:getUIByName("Label_type3")
local e=a.panel:getUIByName("Label_type4")
b:addChild(a:_creatIcon("career_3"))
c:addChild(a:_creatIcon("career_2"))
d:addChild(a:_creatIcon("career_4"))
e:addChild(a:_creatIcon("career_1"))
end
function _creatIcon(a,b)
local c=ImageView:create()
c:setAnchorPoint(CCPoint(0,0))
c:setPosition(ccp(-80,-25))
c:loadTexture("gameImage/career/"..b..".png")
return c
end
function getName(a)return g.panelNameConst.formationHeroCareer end end)
_R("game/modules/heroFormation/HeroChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
HeroChooseItem=_RM"heroFormation.component.HeroChooseItem"
HeroUtil=_RM"hero.HeroUtil"
FormationProxy=_RM"formation.FormationProxy"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
ListViewTitleDto=_RS"ListViewTitleDto"
TYPE_ON_FORMATION=1
TYPE_PARTNER=2
TYPE_BUDDY=3
type=nil
pos=nil
heroInfo_source=nil
titleCellHeight=30
function ctor(a,b,c)
super.ctor(a)
a.type=c[1]
a.pos=c[2]
if(a.type==TYPE_ON_FORMATION)then
a.heroInfo_source=g.mainData.heroFormationData:getHeroInfo(a.pos)
elseif(a.type==TYPE_PARTNER)then
a.heroInfo_source=g.mainData.heroFormationData:getPartnerHeroInfo(a.pos)
elseif(a.type==TYPE_BUDDY)then
a.heroInfo_source=g.mainData.heroFormationData:getBuddyHeroInfo(a.pos)
end
a.proxy=FormationProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
function dataReady(a)
a:regNote()
a:initLayout()
g.guideManager:register(a)
a:setBlackBg()
local b=CCDelayTime:create(1/60)
local c=CCCallFunc:create(
function()
a:setOutSideClose(true)
end
)
a:runAction(CCSequence:createWithTwoActions(b,c))
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_choose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_14"),a.cellClass,140,ArmSelectTitleItem,titleCellHeight,0,2,465)
a.listView:regCellCreater(a.cellCreater,a)
a.listView:resetData(a:getHeroList())
end
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("HeroChooseItem")
if d==nil then
d=HeroChooseItem:new()
d:setCellType("HeroChooseItem")
end
d.onButtonCallback=function()g.guideManager:nextStep(a._guideDto);a:onItemButtonTouch(c[1],d.heroInfo)end
return d
end
function onUpdate(a)a.listView:resetData(a:getHeroList())end
function onItemButtonTouch(a,b,c)
if(a.type==TYPE_PARTNER)then
sendNotification(g.noteConst.FORMATION_PARTNER_ON,b["hid"])
elseif(a.type==TYPE_BUDDY)then
a.proxy:sendSetBuddyRequest(a.pos,b["hid"])
else
if c:isOnFormation()then
a.proxy:transHeroPos(a.pos,b.formationPos)
else
a.proxy:sendSetHero2PositionRequest(a.pos,b["hid"])
end
end
end
function regNote(a)
regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)
regNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a.onHeroOnOK,a)
regNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a.onHeroOnOK,a)
regNotification(g.noteConst.HERO_LV_UP_OK,a.onUpdate,a)
regNotification(g.noteConst.HERO_PROGRESS_OK,a.onUpdate,a)
end
function removeNote(a)
removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)
removeNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a)
removeNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a)
removeNotification(g.noteConst.HERO_LV_UP_OK,a)
removeNotification(g.noteConst.HERO_PROGRESS_OK,a)
end
_B(_M,"onHeroOnOK",143)
function getHeroList(a)
if(a.type==TYPE_ON_FORMATION)then
return a:formationData()
elseif(a.type==TYPE_PARTNER or a.type==TYPE_BUDDY)then
return a:partnerData()
end
end
function partnerData(a)
local b={}
local c=nil
if(a.heroInfo_source)then
c=a.heroInfo_source["record"]["prototype"]
end
for d,e in pairs(g.mainData.herosData.heroInfoMap)do
local f=e["record"]["prototype"]
if(g.mainData.heroFormationData.unionMap[f]==nil)then
a:addHeroListItem(e,b)
elseif(f==c and not e:isOnFormation())then
a:addHeroListItem(e,b)
end
end
table.sort(b,HeroUtil.sortHeroInfo)
return b
end
function formationData(a)
local b={}
local c={}
local d={}
local e=nil
if(a.heroInfo_source)then
e=a.heroInfo_source["record"]["prototype"]
end
if a.heroInfo_source then
for f,h in pairs(g.mainData.heroFormationData:getAllHeroInfo())do
local i=h["record"]["prototype"]
if not(i==e or h.isProtagonist)then
table.insert(c,{h,0})
end
end
end
for j,k in pairs(g.mainData.herosData.heroInfoMap)do
local l=k["record"]["prototype"]
if(g.mainData.heroFormationData.unionMap[l]==nil)then
a:addHeroListItem(k,d)
elseif(l==e and not k:isOnFormation())then
a:addHeroListItem(k,d)
end
end
table.sort(c,HeroUtil.sortHeroInfo)
table.sort(d,HeroUtil.sortHeroInfo)
local m=ListViewTitleDto:new()
m:setData(lang("translate_938"))
table.insert(b,m)
for n,o in ipairs(d)do
table.insert(b,o)
end
if#c>0 then
local p=ListViewTitleDto:new()
p:setData(lang("translate_637"))
table.insert(b,p)
for q,r in ipairs(c)do
table.insert(b,r)
end
end
return b
end
_B(_M,"addHeroListItem",7723,"createEventTable",533,"createTabSound",533,"clear",1290)
function getName(a)return g.panelNameConst.formationHeroChoose end
function getGuideName(a)return"HeroChoosePanel"end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local c=CCDelayTime:create(1/60)
local d=CCCallFunc:create(function()
Logger.showInfo("guideProcess-----")
local c=a.listView:getCellByIndex(2)
local d=c:getInBtn()
local e,f=d:getPosition()
local h=d:getSize()
local i=d:getParent():convertToWorldSpace(ccp(e,f))
i=g.util:adapterPosition(i,false)
if b.isLock then
g.guideUIManager:lockScreen(i,h.width/2,h.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(i,h.width/2,h.height/2)
end
end
g.guideUIManager:showGuideFrame(i,h.width/2,h.height/2)
end)
a:runAction(CCSequence:createWithTwoActions(c,d))
end
end
_B(_M,"guideClear",108) end)
_R("game/modules/heroFormation/HeroConditionUnionPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroConditionUnionCell=_RM"heroFormation.component.HeroConditionUnionCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
function ctor(a,b,c)
super.ctor(a)
a.union_id=c
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_union_group")
a:addWidget(a.panel)
a.listView_hero=a.panel:getUIByName("ListView_hero")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_hero,HeroConditionUnionCell,105,10,1,204,0)
a.label_title=a.panel:getUIByName("Label_tilte")
a:refreshPanel()
end
function refreshPanel(a)
local b=g.databaseManager.heroUnionReader:getRowById(a.union_id)
a._listViewAdapter:resetData(b["condition_ids"])
a:setListViewPos(b["condition_ids"])
a.label_title:setText(b["condition_name"])
end
_B(_M,"setListViewPos",5332,"dispose",224)
function getName(a)return g.panelNameConst.heroConditionUnionPanel end end)
_R("game/modules/heroFormation/HeroDetailAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
DetailAttrItemCommon=_RM"heroFormation.component.detailAttr.DetailAttrItemCommon"
DetailAttrItemSenior=_RM"heroFormation.component.detailAttr.DetailAttrItemSenior"
DetailAttrItemSuper=_RM"heroFormation.component.detailAttr.DetailAttrItemSuper"
_B(_M,"ctor",3266)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetailAttr_panel")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_attr")
local b=DetailAttrItemCommon:new()
b:setHeroInfo(a.heroInfo)
a.listView:pushBackCustomItem(b)
b=DetailAttrItemSenior:new()
b:setHeroInfo(a.heroInfo)
a.listView:pushBackCustomItem(b)
b=DetailAttrItemSuper:new()
b:setHeroInfo(a.heroInfo)
a.listView:pushBackCustomItem(b)
end
function getName(a)return g.panelNameConst.formationHeroDetailAttr end end)
_R("game/modules/heroFormation/HeroDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroAttrUIAdapter=_RM"heroFormation.component.attr.HeroAttrUIAdapter"
HeroLvUpUIAdapter=_RM"heroFormation.component.HeroLvUpUIAdapter"
HeroProgressUIAdapter=_RM"heroFormation.component.HeroProgressUIAdapter"
HeroStarUpUIAdapter=_RM"heroFormation.component.HeroStarUpUIAdapter"
HeroGuideUIAdapter=_RM"heroFormation.component.HeroGuideUIAdapter"
HeroEvaluateUIAdapter=_RM"heroFormation.component.HeroEvaluateUIAdapter"
HeroWashUIAdapter=_RM"heroFormation.component.HeroWashUIAdapter"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
BaseCountryIcon=_RS"icon.BaseCountryIcon"
BaseCareerIcon=_RS"icon.BaseCareerIcon"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
HeroProxy=_RM"hero.HeroProxy"
FormationProxy=_RM"formation.FormationProxy"
UIEffectUtil=_RU"UIEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
BagConsts=_RM"bag.BagConst.BagConsts"
LihuiSprite=_RU"lihui.LihuiSprite"
HeroPillProxy=_RM"heroPill.main.HeroPillProxy"
TabButtonList=_RU"TabButtonList"
CircularQueue=require("lib.CircularQueue")
TYPE_DEFAULT=0
TYPE_PARTNER=1
TYPE_FORMATION=2
TYPE_BUDDY=3
type=nil
PAGE_INFO=1
PAGE_LEVELUP=2
PAGE_PROGRESS=3
PAGE_DENSITY=4
PAGE_GUIDE=6
PAGE_EVALUATE=7
PAGE_WASH=5
page=nil
adapterMap={}
adapterMap[PAGE_INFO]=HeroAttrUIAdapter
adapterMap[PAGE_LEVELUP]=HeroLvUpUIAdapter
adapterMap[PAGE_PROGRESS]=HeroProgressUIAdapter
adapterMap[PAGE_DENSITY]=HeroStarUpUIAdapter
adapterMap[PAGE_GUIDE]=HeroGuideUIAdapter
adapterMap[PAGE_EVALUATE]=HeroEvaluateUIAdapter
adapterMap[PAGE_WASH]=HeroWashUIAdapter
resourcesUIMap={}
resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_LEVELUP]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_PROGRESS]={g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,10010}}
resourcesUIMap[PAGE_DENSITY]={g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,g.priceTypeConst.ITEM_STAR_ID}}
resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_EVALUATE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_WASH]={g.priceTypeConst.GOLD,15,{g.priceTypeConst.ITEM,10030},{g.priceTypeConst.ITEM,19070}}
currentAdapterClass=nil
adapterInsMap=nil
partnerPos=nil
motion_id_map=nil
is_show_only_page_info=nil
bg_path=nil
function ctor(a,b,c)
super.ctor(a)
g.bezierGrainUtil:clearAll()
a.adapterInsMap={}
local d=c[1]
a.type=c[2]or TYPE_DEFAULT
a.page=c[3]or PAGE_INFO
a.partnerPos=c[5]
a.is_show_only_page_info=c["is_show_only_page_info"]or false
a.bg_path=c["bg_path"]
a.guideToMainScene=nil
a.motion_id_map={}
a:loadRes()
a:initQueue(c[4],d)
a:regNote()
a:initLayout()
a:setHid(d)
a:setPage()
a._levelupBtn=a.panel:getUIByName("Button_levelUp")
a._progressBtn=a.panel:getUIByName("Button_jinJie")
a.fc,a.attrMap_total=g.mainData.heroFormationData:getFc()
local e=g.guideManager:getCurStepDto()
if e~=nil and(e.id==144 or e.id==143 or e.id==142
or e.id==171 or e.id==172 or e.id==173
)then
else
a:playHeroSound()
end
a:panelReady()
end
function loadRes(a)
g.assetManager:loadRes("common/wujiangshengji_shengji_down")
g.assetManager:loadRes("common/wujiangshengji_shengji_up")
g.assetManager:loadRes("common/wjlihuisjTX_renwu")
end
function removeRes(a)
g.assetManager:removeRes("common/wujiangshengji_shengji_down")
g.assetManager:removeRes("common/wujiangshengji_shengji_up")
g.assetManager:removeRes("common/wjlihuisjTX_renwu")
end
_B(_M,"loadHeroRes",3854,"clearHeroRes",2556,"initQueue",3648,"setPage",2913)
function updateButtonPill(a)
if(a.heroInfo==nil)or a.currentAdapterPage==PAGE_WASH then
a.button_pill:setVisible(false)
else
if a.heroInfo:isCanUpPill()then
local b=HeroPillProxy:ins():checkRedPoint(a.heroInfo)
a.image_pillRed:setVisible(b)
a.button_pill:setVisible(true)
else
a.button_pill:setVisible(false)
a.image_pillRed:setVisible(false)
end
end
end
function updateButtonJointSkill(a)
a.button_jointSkill:setVisible(false)
a.image_jointSkillRed:setVisible(false)
if not a.heroInfo then return end
if a.currentAdapterPage==PAGE_WASH then return end
local b=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_131)
if b and a.heroInfo.quality>=7 and a.heroInfo.record["jointskill_open"]then
a.button_jointSkill:setVisible(true)
local c=g.mainData.jointSkillData:getJointSkillItem(a.heroInfo.htid)
if c then
a.image_jointSkillRed:setVisible(c:checkRedPoint())
end
end
end
function updateButtonDarkGold(a)
a.button_darkGold:setVisible(false)
a.image_darkGoldRed:setVisible(false)
if not a.heroInfo then return end
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_139)then return end
if a.currentAdapterPage==PAGE_WASH then return end
if a.heroInfo:isCanUpDarkGold()then
a.button_darkGold:setVisible(true)
else
a.button_darkGold:setVisible(false)
end
if a.heroInfo:isCanUpDarkGold()then
local b=HeroProxy:ins():isCanUpDarkGold(a.heroInfo)
a.image_darkGoldRed:setVisible(b)
return true,b
end
end
function updateButtonPurpleGold(a)
a.button_purpleGold:setVisible(false)
a.image_purpleGoldRed:setVisible(false)
if not a.heroInfo then return end
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_156)then return end
if a.currentAdapterPage==PAGE_WASH then return end
if a.heroInfo:isCanUpPurpleGold()then
a.button_purpleGold:setVisible(true)
else
a.button_purpleGold:setVisible(false)
end
if a.heroInfo:isCanUpPurpleGold()then
local b=HeroProxy:ins():isCanUpPurpleGold(a.heroInfo)
a.image_purpleGoldRed:setVisible(b)
return true,b
end
end
function updateButtonColorGold(a)
a.button_colorGold:setVisible(false)
a.image_colorGoldRed:setVisible(false)
if not a.heroInfo then return end
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_187)then return end
if a.currentAdapterPage==PAGE_WASH then return end
if a.heroInfo:isCanUpColorGold()then
a.button_colorGold:setVisible(true)
else
a.button_colorGold:setVisible(false)
end
if a.heroInfo:isCanUpColorGold()then
local b=HeroProxy:ins():isCanToColorGold(a.heroInfo)or HeroProxy:ins():isColorGoldGiftRedPoint(a.heroInfo)
a.image_colorGoldRed:setVisible(b)
return true,b
end
end
function updateButtonTrayGold(a)
a.button_trayGold:setVisible(false)
a.image_trayGoldRed:setVisible(false)
if not a.heroInfo then return end
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_217)then return end
if a.currentAdapterPage==PAGE_WASH then return end
if a.heroInfo:isCanUpTrayGold()then
a.button_trayGold:setVisible(true)
else
a.button_trayGold:setVisible(false)
end
if a.heroInfo:isCanUpTrayGold()then
local b=HeroProxy:ins():isCanToTrayGold(a.heroInfo)or HeroProxy:ins():isTrayGoldGiftRedPoint(a.heroInfo)
a.image_trayGoldRed:setVisible(b)
return true,b
end
end
function updateButtonGildGold(a)
a.button_gildGold:setVisible(false)
a.image_gildGoldRed:setVisible(false)
if not a.heroInfo then return end
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_245)then return end
if a.currentAdapterPage==PAGE_WASH then return end
if a.heroInfo:isCanUpGildGold()then
a.button_gildGold:setVisible(true)
else
a.button_gildGold:setVisible(false)
end
if a.heroInfo:isCanUpGildGold()then
local b=HeroProxy:ins():isCanToGildGold(a.heroInfo)or HeroProxy:ins():isGildGoldGiftRedPoint(a.heroInfo)
a.image_gildGoldRed:setVisible(b)
return true,b
end
end
function updateButtonIronGold(a)
a.button_ironGold:setVisible(false)
a.image_ironGoldRed:setVisible(false)
if not a.heroInfo then return end
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_275)then return end
if a.currentAdapterPage==PAGE_WASH then return end
if a.heroInfo:isCanUpIronGold()then
a.button_ironGold:setVisible(true)
else
a.button_ironGold:setVisible(false)
end
if a.heroInfo:isCanUpIronGold()then
local b=HeroProxy:ins():isCanToIronGold(a.heroInfo)or HeroProxy:ins():isIronGoldGiftRedPoint(a.heroInfo)
a.image_ironGoldRed:setVisible(b)
return true,b
end
end
function updateButtonBreach(a)
if(a.heroInfo==nil)then
a.button_herobreach:setVisible(false)
elseif a.currentAdapterPage==PAGE_WASH then
a.button_herobreach:setVisible(false)
else
local b=a.HeroProxy:ins().upgrade_limit
local c=a.heroInfo["quality"]
if(b and b[c]and#a.heroInfo["record"]["hero_upgrade_ids"]>0)then
a.button_herobreach:setVisible(true)
local d=a.HeroProxy:ins():isHeroCanUpgrade(a.heroInfo)
a.image_breachRed:setVisible(d)
else
a.button_herobreach:setVisible(false)
end
end
end
function setHid(a,b)
local c=a:_getHeroInfo(b)
if(c==nil)then return end
a.heroInfo=a:_getHeroInfo(b)
a:updateSomeButtons()
a:updateButtonJointSkill()
a:updateButtonBreach()
a:updateButtonGroup()
if(a.type==TYPE_DEFAULT)then
a.button_change:setVisible(false)
a.button_takeOff:setVisible(false)
else
if(a.heroInfo["isProtagonist"])then
a.button_change:setVisible(false)
a.button_takeOff:setVisible(false)
else
a.button_change:setVisible(true)
a.button_takeOff:setVisible(true)
end
end
a.label_name:setText(a.heroInfo:getNameWitheEvolveLevel())
a.label_ziZhi:setText(a.heroInfo["record"]["qualification"])
a.label_level:setText(a.heroInfo["level"])
local d,e,f=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())
a.label_name:setColor(ccc3(d,e,f))
a:addHeroView()
a:setCareerIcon()
a:setCountryIcon()
a:setRedPoint()
a:setFc()
end
function updateSomeButtons(a)
if a.currentAdapterPage==PAGE_WASH then
a.button_awake:setVisible(false)
a.button_gold:setVisible(false)
a.button_pill:setVisible(false)
a.button_dress:setVisible(false)
a.button_story_dress:setVisible(false)
else
if(g.mainData.userdata:isOpenHeroAwake()and a.heroInfo["record"]["hero_awake_open"]==1)then
a.button_awake:setVisible(true)
else
a.button_awake:setVisible(false)
end
if a.heroInfo:isCanUpPill()then
a.button_pill:setVisible(true)
else
a.button_pill:setVisible(false)
end
a.button_story_dress:setVisible(a.heroInfo["record"]["heroStory_dress_open"]==1)
local b=a.heroInfo["record"]["hero_dress_open"]==1
a.button_dress:setVisible(b)
local c=false
for d,e in ipairs(a.heroInfo["record"]["dress_id"])do
c=c or g.mainData.heroDressData.dress_new[e]
end
a.image_dressRed:setVisible(c)
end
end
function setFc(a)
if(a.heroInfo["formationPos"])then
a.image_zhanli:setVisible(true)
a.image_num_fc:setText(a.heroInfo:getFc())
else
a.image_zhanli:setVisible(false)
a.image_num_fc:setVisible(false)
end
end
function setCountryIcon(a)
if(a.heroInfo["record"]["country"])then
local b=string.format("%scountry/country_%s.png",g.resPathConst.GameImage,a.heroInfo["record"]["country"])
a.image_country:loadTexture(b)
a.image_country:setVisible(true)
else
a.image_country:setVisible(false)
end
end
function setCareerIcon(a)
if(a.heroInfo["record"]["career"])then
local b=string.format("%scareer/career_%s.png",g.resPathConst.GameImage,a.heroInfo["record"]["career"])
a.image_career:loadTexture(b)
a.image_career:setVisible(true)
else
a.image_career:setVisible(false)
end
end
_B(_M,"_getHeroInfo",1372)
function setTabBtnListVisible(a)
a.tabButtons:resetBtnVisible()
local b=false
local c={}
if(a.is_show_only_page_info)then
c[PAGE_LEVELUP]=true
c[PAGE_DENSITY]=true
c[PAGE_PROGRESS]=true
c[PAGE_GUIDE]=true
c[PAGE_WASH]=true
b=true
else
if(a.heroInfo["isProtagonist"])then
c[PAGE_LEVELUP]=true
c[PAGE_GUIDE]=true
end
local d=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_29)
if(not d or a.heroInfo["record"]["hero_destiny_ids"]==nil)then
c[PAGE_DENSITY]=true
end
if(a.heroInfo:isCanProgress()==false)then
c[PAGE_PROGRESS]=true
end
if(a.heroInfo["isProtagonist"]or a.heroInfo["quality"]<5)then
b=true
end
if(HeroProxy:ins():checkOpenWash(a.heroInfo)==false)then
c[PAGE_WASH]=true
end
end
if(next(c))then
a.tabButtons:setBtnVisible(c)
end
a.button_evaluate:setVisible(false)
end
function bagUpdate(a)a:setRedPoint()end
function setRedPoint(a)
a.image_level_redpoint:setVisible(false)
a.image_jinjie_redpoint:setVisible(false)
a.image_star_redpoint:setVisible(false)
if(a.heroInfo["isProtagonist"]==false)then
local b=HeroProxy:ins():isHeroCanLevelUp(a.heroInfo)
a.image_level_redpoint:setVisible(b)
end
if(a.heroInfo:isCanProgress())then
local c=HeroProxy:ins():isHeroCanProgress(a.heroInfo)
a.image_jinjie_redpoint:setVisible(c)
end
local d=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_29)
if(d and a.heroInfo["record"]["hero_destiny_ids"])then
local e=HeroProxy:ins():isHeroCanUpStar(a.heroInfo)
a.image_star_redpoint:setVisible(e)
end
a.image_awakeRed:setVisible(false)
if(g.mainData.userdata:isOpenHeroAwake()and a.heroInfo["record"]["hero_awake_open"]==1)then
local f=HeroProxy:ins():isCanAwake(a.heroInfo)
a.image_awakeRed:setVisible(f)
end
a.image_pillRed:setVisible(false)
if a.heroInfo:isCanUpPill()then
local h=HeroPillProxy:ins():checkRedPoint(a.heroInfo)
a.image_pillRed:setVisible(h)
end
a:updateButtonBreach()
a:updateButtonPill()
a:updateButtonJointSkill()
a:updateButtonGroup()
end
function updateButtonGold(a)
if a.heroInfo:isCanUpGold()then
local b=HeroProxy:ins():isCanUpGold(a.heroInfo)
a.image_goldRed:setVisible(b)
a.button_gold:setVisible(true)
return true,b
end
return false,false
end
function updateButtonGroup(a)
local b={"updateButtonGold","updateButtonDarkGold","updateButtonPurpleGold","updateButtonColorGold","updateButtonTrayGold","updateButtonGildGold","updateButtonIronGold"}
local c=0
local d=0
a.button_group:setVisible(false)
a.button_zhankai:setVisible(false)
a.button_groupRed:setVisible(false)
a.image_zhankai:setVisible(false)
a.button_gold:setVisible(false)
a.image_goldRed:setVisible(false)
if a.currentAdapterPage==PAGE_WASH then return end
for e,f in ipairs(b)do
if a[f]then
local g,h=a[f](a)
if g then
d=d+1
end
if h then
c=c+1
end
end
end
a.button_group:setVisible(d>0)
a.button_groupRed:setVisible(c>0)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name=a.panel:getUIByName("Label_name")
a.label_ziZhi=a.panel:getUIByName("Label_ziZhiValue")
a.label_level=a.panel:getUIByName("Label_levelValue")
a.button_change=a.panel:getUIByName("Button_change")
a.button_takeOff=a.panel:getUIByName("Button_takeOff")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.panel_career=a.panel:getUIByName("Panel_career")
a.button_back=a.panel:getUIByName("Button_back")
a.button_hero=a.panel:getUIByName("Button_hero")
a.button_left=a.panel:getUIByName("Button_left")
a.button_right=a.panel:getUIByName("Button_right")
a.image_level_redpoint=a.panel:getUIByName("Image_level_redpoint")
a.image_jinjie_redpoint=a.panel:getUIByName("Image_jinjie_redpoint")
a.image_star_redpoint=a.panel:getUIByName("Image_jiangxing_redpoint")
a.img_star_gift=a.panel:getUIByName("Image_bg_star")
a.label_star_gift_level=a.panel:getUIByName("Label_star_level")
a.label_star_gift_des=a.panel:getUIByName("Label_star_attr")
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_country=a.panel:getUIByName("Image_country")
a.image_career=a.panel:getUIByName("Image_career")
a.image_zhanli=a.panel:getUIByName("Image_zhanli")
a.panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.image_num_fc=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.panel_zhanli:addChild(a.image_num_fc)
a.button_evaluate=a.panel:getUIByName("Button_evaluate")
a.button_evaluate:setVisible(false)
a.button_awake=a.panel:getUIByName("Button_awake")
a.image_awakeRed=a.panel:getUIByName("Image_awakeRed")
a.button_dress=a.panel:getUIByName("Button_dress")
a.image_dressRed=a.panel:getUIByName("Image_dressRed")
a.button_story_dress=a.panel:getUIByName("Button_storyDress")
a.image_story_dress_red=a.panel:getUIByName("Image_storyDressRed")
a.image_story_dress_red:setVisible(false)
a.button_gold=a.panel:getUIByName("Button_gold")
a.button_darkGold=a.panel:getUIByName("Button_darkGold")
a.button_purpleGold=a.panel:getUIByName("Button_purpleGold")
a.button_colorGold=a.panel:getUIByName("Button_colorGold")
a.button_trayGold=a.panel:getUIByName("Button_trayGold")
a.button_gildGold=a.panel:getUIByName("Button_gilding")
a.button_ironGold=a.panel:getUIByName("Button_ironGold")
a.button_group=a.panel:getUIByName("Button_group")
a.button_zhankai=a.panel:getUIByName("Button_zhankai")
a.button_groupRed=a.panel:getUIByName("Button_groupRed")
a.image_zhankai=a.panel:getUIByName("Image_zhankai")
a.image_goldRed=a.panel:getUIByName("Image_goldRed")
a.image_darkGoldRed=a.panel:getUIByName("Image_darkGoldRed")
a.image_purpleGoldRed=a.panel:getUIByName("Image_purpleGoldRed")
a.image_colorGoldRed=a.panel:getUIByName("Image_colorGoldRed")
a.image_trayGoldRed=a.panel:getUIByName("Image_trayGoldRed")
a.image_gildGoldRed=a.panel:getUIByName("Image_gildingRed")
a.image_ironGoldRed=a.panel:getUIByName("Image_ironGoldRed")
a.button_herobreach=a.panel:getUIByName("Button_herobreach")
a.image_breachRed=a.panel:getUIByName("Image_breachRed")
a.button_pill=a.panel:getUIByName("Button_pill")
a.image_pillRed=a.panel:getUIByName("Image_pillRed")
a.button_jointSkill=a.panel:getUIByName("Button_jointskill")
a.image_jointSkillRed=a.panel:getUIByName("Image_jointskillRed")
if(a.bg_path)then
a.image_bg:loadTexture(a.bg_path)
end
if(a.queue==nil)then
a.button_left:setVisible(false)
a.button_right:setVisible(false)
end
if(a.type==TYPE_DEFAULT)then
end
a:setStroke()
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
end
function addResourceUI(a,b)
if(a._resourcesUI==nil)then
a._resourcesUI=a.ResourcesUI:new()
a:addChild(a._resourcesUI)
end
a._resourcesUI:regInfo(a.resourcesUIMap[b])
end
function setStroke(a)
g.util.addLabelStrokeHex(a.label_name,"000000")
g.util.addLabelStrokeHex(a.label_level,"000000")
g.util.addLabelStrokeHex(a.label_ziZhi,"000000")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_level"),"000000")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_ziZhi"),"000000")
g.util.addLabelStrokeHex(a.label_star_gift_des,"000000")
a.panel:getUIByName("Button_change"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:getUIByName("Button_takeOff"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:getUIByName("Button_change"):setTitleOffsetPosition(ccp(15,0))
a.panel:getUIByName("Button_takeOff"):setTitleOffsetPosition(ccp(15,0))
end
function regNote(a)
regNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a.close,a)
regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOk,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a.close,a)
regNotification(g.noteConst.HERO_LV_UP_OK,a.setFc,a)
end
function removeNote(a)
removeNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a)
removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a)
removeNotification(g.noteConst.HERO_LV_UP_OK,a)
end
function onHeroOnOk(a)a.is_not_send_attr=true a:close()end
function addHeroView(a)
a:removeHeroView()
if(a.heroInfo["record"]["lh_id"]and g.mainData.configData:getConfig("hero_show_lihui"))then
a:addLihuiSprite()
else
a:addArmature()
end
a.button_hero:setVisible(false)
end
function addLihuiSprite(a)
a.armature=LihuiSprite:new()
a.armature:setId(a.heroInfo:getLihuiId())
a.panel_hero:addChild(a.armature)
a.armature:setPosition(ccp(165+12,12-60))
a.armature:setScale(0.85)
end
_B(_M,"addArmature",7730)
function onProgressOk(a)a.label_name:setText(a.heroInfo:getNameWitheEvolveLevel())end
function onLevelUp(a,b,c)
a.label_level:setText(a.heroInfo["level"])
a:playLvUpEffect(b,c)
a:addLvUpSound()
end
_B(_M,"addLvUpSound",776)
function playLvUpEffect(a,b,c)
local d=function()
if a._effect_util then
local d=function()a.FormationTipUtil:showFcTip()end
local e=nil
if(a.heroInfo:isLvUpOpenProgress())then
a._effect_util:setSpeedScale(0.5)
local f=ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality()))
e={
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=string.format("[%s]",a.heroInfo:getNameWitheEvolveLevel()),
["color"]=f,["fontSize"]=28,["isStroke"]=true},
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=lang("heroFormation_23"),
["color"]=ccc3(0xec,0xd7,0xb7),["fontSize"]=28,["isStroke"]=true},
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=string.format("+%d",a.heroInfo["evolve_level"]+1),
["color"]=ccc3(0x42,0xcd,0x46),["fontSize"]=28,["isStroke"]=true},
}
end
a._effect_util:playSucessEffect("shengji",b,c,d,nil,nil,e)
if(a.armature.class_name~="LihuiSprite")then
a.armature:setCallBack(function()a:onPlayVictoryFinish()end)
a.armature:playArmature(g.fightConst.VICTORY_)
end
end
end
if(a.armature.class_name~="LihuiSprite")then
UIEffectUtil:playArmatureOnce("wujiangshengji_shengji_up",nil,ccp(140,0),1,a.panel_hero)
UIEffectUtil:playArmatureOnce("wujiangshengji_shengji_down",nil,ccp(140,30),1,a.panel_hero,-1,d)
else
UIEffectUtil:playArmatureOnce("wjlihuisjTX_renwu",nil,ccp(170,90),1,a.panel_hero,1,d)
end
end
_B(_M,"onPlayVictoryFinish",2341,"playStarUpEffect",5443,"removeHeroView",5156,"onButtonHero",2)
function createEventTable(a)
local b={}
b["Button_back"]=function()g.guideManager:nextStep(a._guideDto);a:close()
if a.guideToMainScene==true then
g.moduleManager.open(g.sceneNameConst.mainScene)
end
end
b["Button_change"]=function()a:onButtonChange()end
b["Button_takeOff"]=function()a:onButtonTakeOff()end
b["Button_left"]=function()a:onTouchLeft()end
b["Button_right"]=function()a:onTouchRight()end
b["Button_hero"]=function()a:onButtonHero()end
b["Button_awake"]=function()a:onButtonAwake()end
b["Button_dress"]=function()a:onButtonDress()end
b["Button_storyDress"]=function()a:onButtonStoryDress()end
b["Button_gold"]=function()a:onButtonGold()end
b["Button_darkGold"]=function()a:onButtonDarkGold()end
b["Button_purpleGold"]=function()a:onButtonPurpleGold()end
b["Button_colorGold"]=function()a:onButtonColorGold()end
b["Button_trayGold"]=function()a:onButtonTrayGold()end
b["Button_gilding"]=function()a:onButtonGildGold()end
b["Button_ironGold"]=function()a:onButtonIronGold()end
b["Button_pill"]=function()a:onButtonPill()end
b["Button_jointskill"]=function()a:onButtonJointSkill()end
b["Button_herobreach"]=function()a:onButtonBreach()end
b["Button_group"]=function()a:onButtonOpenGorup()end
b["Button_zhankai"]=function()a:onButtonCloseGorup()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_change"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_takeOff"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_left"]=72
b["Button_right"]=72
b["Button_awake"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_dress"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_storyDress"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_darkGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_purpleGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_colorGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_trayGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gilding"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_ironGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_pill"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_jointskill"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_group"]=g.soundConst.SOUND_TX_GENGDUO_BTN
b["Button_herobreach"]=2
return b
end
function onButtonOpenGorup(a)
a.image_zhankai:setVisible(true)
a.button_group:setVisible(false)
a.button_zhankai:setVisible(true)
end
function onButtonCloseGorup(a)
a.image_zhankai:setVisible(false)
a.button_group:setVisible(true)
a.button_zhankai:setVisible(false)
end
function onButtonIronGold(a)
g.moduleManager.open(g.panelNameConst.heroIronGoldPanel,{a.heroInfo})
a:close()
end
_B(_M,"onButtonBreach",4355)
function onButtonGold(a)
g.moduleManager.open(g.panelNameConst.heroGoldPanel,a.heroInfo)
a:close()
end
function onButtonDarkGold(a)
g.moduleManager.open(g.panelNameConst.heroDarkGoldPanel,a.heroInfo)
a:close()
end
function onButtonPurpleGold(a)
g.moduleManager.open(g.panelNameConst.heroPurpleGoldPanel,a.heroInfo)
a:close()
end
function onButtonColorGold(a)
g.moduleManager.open(g.panelNameConst.heroColorGoldPanel,{a.heroInfo})
a:close()
end
function onButtonTrayGold(a)
g.moduleManager.open(g.panelNameConst.heroTrayGoldPanel,{a.heroInfo})
a:close()
end
function onButtonGildGold(a)
g.moduleManager.open(g.panelNameConst.heroGildGoldPanel,{a.heroInfo})
a:close()
end
_B(_M,"onButtonPill",2546)
function onButtonJointSkill(a)
a:removeHeroSound()
g.moduleManager.open(g.sceneNameConst.jointSkillScene,a.heroInfo.htid,true)
a:close()
end
function onButtonDress(a)
a:removeHeroSound()
g.moduleManager.open(g.panelNameConst.heroDressPanel,a.heroInfo)
a:close()
end
function onButtonStoryDress(a)
a:removeHeroSound()
g.moduleManager.open(g.panelNameConst.heroStoryDressPanel,a.heroInfo)
a:close()
end
_B(_M,"onButtonAwake",4081)
function onButtonEvaluate(a)
if(a.heroInfo and a.heroInfo["isProtagonist"]==false)then
g.moduleManager.open(g.panelNameConst.heroEvaluate,a.heroInfo["htid"])
end
end
function onTouchLeft(a)
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["pre"]
a:touchChangeHero()
end
end
function onTouchRight(a)
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["next"]
a:touchChangeHero()
end
end
_B(_M,"removeHeroSound",2585)
function playHeroSound(a)
if(a.currentAdapterPage==PAGE_DENSITY)then
return
end
local b=a.heroInfo:getDefaultSound()
if(b)then
a.soundId=AudioEngine.playEffectByID(b)
end
end
function touchChangeHero(a)
a:setHid(a.queue.currentItem["value"])
if(a.currentAdapterClass:checkHeroAvailable(a.heroInfo)==false)then
a:showUIAdapter(PAGE_INFO)
a:addResourceUI(PAGE_INFO)
a:changeTabButtonsDefaultSelect(1)
else
a.uiAdapter:update(a.heroInfo)
a:removeHeroSound()
a:playHeroSound()
if(a.currentAdapterPage==PAGE_DENSITY)then
g.alertSuspend:showAlert(string.format(lang("heroFormation_24"),a.heroInfo:getName()))
end
end
a:setTabBtnListVisible()
end
function onButtonChange(a)
if(a.heroInfo.isProtagonist)then
return
end
if(a.type==TYPE_PARTNER)then
g.moduleManager.open(g.panelNameConst.formationHeroChoose,{2,a.partnerPos})
elseif(a.type==TYPE_FORMATION and a.heroInfo["formationPos"])then
g.moduleManager.open(g.panelNameConst.formationHeroChoose,{1,a.heroInfo["formationPos"]})
a:close()
elseif(a.type==TYPE_BUDDY)then
g.moduleManager.open(g.panelNameConst.formationHeroChoose,{3,a.heroInfo["buddyPos"]})
a:close()
end
end
function onButtonTakeOff(a)
if(a.heroInfo.isProtagonist)then
return
end
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_GOD)==true then
Logger.showInfo("bag full god")
return
end
a:removeHeroSound()
if(a.type==TYPE_PARTNER)then
sendNotification(g.noteConst.FORMATION_PARTNER_ON,0)
elseif(a.type==TYPE_FORMATION and a.heroInfo["formationPos"])then
a.FormationProxy:ins():sendUnsetHeroFromPositionRequest(a.heroInfo)
elseif(a.type==TYPE_BUDDY)then
a.FormationProxy:ins():sendSetBuddyRequest(a.heroInfo["buddyPos"],0)
end
end
function initTabButtons(a,b)
local c=a.panel:getUIByName("Button_information")
local d=a.panel:getUIByName("Button_levelUp")
local e=a.panel:getUIByName("Button_jinJie")
local f=a.panel:getUIByName("Button_jiangXing")
local h=a.panel:getUIByName("Button_huoqutujing")
local i=a.panel:getUIByName("Button_evaluate")
local j=a.panel:getUIByName("Button_xilian")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local k={}
k[c]=5
k[d]=5
k[e]=5
k[f]=5
k[j]=5
k[i]=2
k[h]=5
a.tabButtons:setTouchBeginSoundMap(k)
local l={c,d,e,f,j,h}
a.btnList=l
for m,n in ipairs(l)do
end
local o={}
o[c]=function()a:_tabBtnsHandler(1)end
o[d]=function()g.guideManager:nextStep(a._guideDto);a:_tabBtnsHandler(2)end
o[e]=function()g.guideManager:nextStep(a._guideDto);a:_tabBtnsHandler(3)end
o[f]=function()a:_tabBtnsHandler(4)end
o[j]=function()a:_tabBtnsHandler(5)end
o[h]=function()a:_tabBtnsHandler(6)end
o[i]=function()a:_tabBtnsHandler(7)end
a.tabButtons:setButtons(o)
a.tabButtons:setDefaultSelect(l[b])
a.tabButtons:setBtnList(l)
a:setTabBtnListVisible()
end
_B(_M,"changeTabButtonsDefaultSelect",1597)
function _tabBtnsHandler(a,b)
a:showUIAdapter(b)
a:addResourceUI(b)
a:updateSomeButtons()
a:updateButtonBreach()
a:updateButtonJointSkill()
a:updateButtonGroup()
end
function showUIAdapter(a,b)
local c=a.adapterMap[b]
if(a.uiAdapter)then
a.uiAdapter.panel:setVisible(false)
end
a.currentAdapterClass=c
a.currentAdapterPage=b
a.uiAdapter=a:getUIAdapter(b)
a._heroProgress_guide=false
if b==PAGE_LEVELUP then
a.uiAdapter:regGuide()
elseif b==PAGE_PROGRESS then
a._heroProgress_guide=true
a.uiAdapter:regGuide()
end
end
function getUIAdapter(a,b)
local c=a.adapterInsMap[b]
if(c==nil)then
local d=a.adapterMap[b]
c=d:new()
a.adapterInsMap[b]=c
a.panel:addChild(c.panel)
c:setHeroInfo(a.heroInfo)
c.heroDetailPanel=a
else
c:update(a.heroInfo)
end
c.panel:setVisible(true)
return c
end
function clear(a)
a._heroProgress_guide=nil
g.guideManager:unregister(a)
sendNotification(g.noteConst.HERO_DETAIL_CLOSE)
g.mainData.herosData.dataChangeFlag=true
a:removeRes()
a:clearHeroRes()
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
a:removeNote()
a:removeHeroView()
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
if(a.is_not_send_attr)then
return
end
local d,e=g.mainData.heroFormationData:getFc()
local f=a.AttrCalculateUtil:getAttrMapDis(a.attrMap_total,e,{1,9,4,5})
sendNotification(g.noteConst.NOTE_FC_AND_ATTR_ADD,{d,a.fc,f})
end
function getName(a)return g.panelNameConst.formationHeroDetail end
function showFinished(a)
g.guideManager:register(a)
if a._heroProgress_guide then
if(a.uiAdapter.regGuide)then
a.uiAdapter:regGuide()
end
end
end
function getGuideName(a)return"HeroDetailPanel"end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
if a._guideNeedSubFlag~=b.subFlag then
a._guideDto=nil
return
end
local c=a.uiAdapter:getGuideBtn()
local d,e=c:getPosition()
local f=c:getSize()
local h=c:getParent():convertToWorldSpace(ccp(d+f.width/2,e+f.height/2))
h=g.util:adapterPosition(h,false)
if b.isLock then
local function i()
a:nextGuideStep()
end
g.guideUIManager:lockScreen(ccp(0,0),0,0,i)
if b.isBlackBg then
g.guideUIManager:setBlack(h,f.width/2,f.height/2)
end
end
g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2,true,true)
a:addGuideTimer()
else
local j=nil
if b.subFlag==1 then
j=a.button_back
elseif b.subFlag==11 then
a.guideToMainScene=true
j=a.button_back
elseif b.subFlag==3 then
if a.heroInfo["level"]>1 then
g.guideManager:jump(a._guideDto)
return
end
j=a._levelupBtn
elseif b.subFlag==4 then
j=a._progressBtn
else
a._guideDto=nil
return
end
local k,l=j:getPosition()
local m=j:getSize()
local n=nil
if b.subFlag==1 or b.subFlag==11 then
n=j:getParent():convertToWorldSpace(ccp(k+m.width/2,l-m.height/2))
else
n=j:getParent():convertToWorldSpace(ccp(k,l))
end
n=g.util:adapterPosition(n,false)
if b.isLock then
g.guideUIManager:lockScreen(n,m.width/2,m.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(n,m.width/2,m.height/2)
end
end
g.guideUIManager:showGuideFrame(n,m.width/2,m.height/2)
end
end
_B(_M,"nextGuideStep",2084)
function addGuideTimer(a)
local b=3
local function c()
a:nextGuideStep()
end
local d=CCSequence:createWithTwoActions(
CCDelayTime:create(b),
CCCallFunc:create(c)
)
a._guideAction=a:runAction(d)
end
_B(_M,"guideClear",108) end)
_R("game/modules/heroFormation/HeroEvaluateInputPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RM"hero.HeroProxy"
EditBox=_RU"EditBox"
maxLength=40
function ctor(a,b,c)
super.ctor(a)
a.htid=c["htid"]
a.callback=c["callback"]
a.proxy=HeroProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_shuru")
a:addWidget(a.panel)
a.panel:getUIByName("Image_bg"):setTouchEnabled(true)
a.panel:getUIByName("Label_content"):setVisible(false)
a.panel:getUIByName("Button_send"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.panel:getUIByName("Button_send"):setTitleOffsetPosition(ccp(0,2))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_head=a.panel:getUIByName("Image_head")
local b=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)
local c=string.format("%sbarrage/%s.png",g.resPathConst.Icon,b["barrage_head"][g.mainData.userdata.sex])
a.image_head:loadTexture(c)
a:createInputBox()
end
function createInputBox(a)
local b=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.inputBox=EditBox:new(CCSizeMake(330,120),nil,true)
a.inputBox:setPosition(ccp(4,-1))
a.inputBox:setAnchorPoint(ccp(0.5,0.5))
a.inputBox:setPlaceHolder(lang("heroFormation_25"))
a.inputBox:setText("")
a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
a.inputBox:setFontColor(ccc3(0xff,0xc8,0x5c))
a.inputBox:setMaxLength(20)
a.inputBox:setInputMode(kEditBoxInputModeSingleLine)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(a:getTouchPriority())
a.panel:getUIByName("Image_contentBg"):addNode(a.inputBox)
end
_B(_M,"createEventTable",2638,"createTabSound",1323)
function onButtonSend(a)
local b=a.inputBox:getText()
if(b=="")then
g.alertSuspend:showAlert(lang("heroFormation_26"))
return
end
if not g.stringUtil.utfStrCheck(b)then
g.alertSuspend:showAlert(lang("heroFormation_27"))
return
end
a.proxy:sendDoEvaluate(a.htid,b,a.callback)
AudioEngine.playEffectByID(479)
a:close()
end
_B(_M,"setTouchPriorityForSelf",3734)
function getName(a)return g.panelNameConst.heroEvaluateInput end end)
_R("game/modules/heroFormation/HeroEvaluatePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroEvaluateItem=_RM"heroFormation.component.HeroEvaluateItem"
HeroIcon=_RM"heroUnion.component.HeroIcon"
EditBox=_RU"EditBox"
HeroProxy=_RM"hero.HeroProxy"
htid=nil
function ctor(a,b,c)
super.ctor(a)
a.htid=c
a.record=g.databaseManager.heroReader:getRowById(a.htid)
a.char_limit=g.databaseManager.currentConfigReader:getConfig()["evaluate_char_limit"]
a.proxy=HeroProxy:ins()
a:initLayout()
a:setOutSideClose(true)
a.proxy:sendGetHeroEvaluate(a.htid,function(b)b["praiseEids"]=toarray(b["praiseEids"])a:dataReady(b)end)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_evaluate")
a.panel:getUIByName("Panel_29"):setTouchEnabled(false)
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_hero_icon=a.panel:getUIByName("Panel_hero_icon")
a.label_heroName=a.panel:getUIByName("Label_heroName")
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_evaluate"),nil,75,0,1,880)
a.listView:regCellCreater(a.cellCreater,a)
a:createInputBox()
if(a.htid)then
local b=HeroIcon:new()
b:setHtid(a.htid,80)
a.panel_hero_icon:addChild(b)
a.label_heroName:setText(a.record["name"])
a.label_heroName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.record["init_quality"])))
end
end
function dataReady(a,b)
a.ret=b
local c=b["hotEvaluate"]
local d=b["otherEvaluate"]
local e={}
for f,g in ipairs(c)do
g["is_hot"]=true
table.insert(e,g)
end
for h,i in ipairs(d)do
table.insert(e,i)
end
a.listView:resetData(e)
end
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("HeroEvaluateItem")
if d==nil then
d=HeroEvaluateItem:new()
d:setCellType("HeroEvaluateItem")
d.praiseEids=a.ret["praiseEids"]
end
return d
end
function createEventTable(a)
local b={}
b["Button_evaluate"]=function()a:onButtonSend()end
return b
end
_B(_M,"createTabSound",1320)
function onButtonSend(a)
local b=a.inputBox:getText()
if(b=="")then
g.alertSuspend:showAlert(lang("heroFormation_26"))
return
end
if not g.stringUtil.utfStrCheck(b)then
g.alertSuspend:showAlert(lang("heroFormation_27"))
return
end
a.inputBox:setText("")
local c=function(b)
table.insert(a.ret["otherEvaluate"],1,b)
a:dataReady(a.ret)
AudioEngine.playEffectByID(479)
end
a.proxy:sendDoEvaluate(a.htid,b,c)
end
function createInputBox(a)
local b=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.inputBox=EditBox:new(CCSizeMake(650,53),nil,true)
a.inputBox:setPosition(ccp(4,-1))
a.inputBox:setAnchorPoint(ccp(0.5,0.5))
a.inputBox:setPlaceHolder(lang("heroFormation_25"))
a.inputBox:setText("")
a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
a.inputBox:setFontColor(ccc3(0xff,0xc8,0x5c))
a.inputBox:setMaxLength(a.char_limit)
a.inputBox:setInputMode(kEditBoxInputModeSingleLine)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(a:getTouchPriority())
a.panel:getUIByName("Image_inputBg"):addNode(a.inputBox)
end
_B(_M,"setTouchPriorityForSelf",3734)
function getName(a)return g.panelNameConst.heroEvaluate end end)
_R("game/modules/heroFormation/HeroUnionPanel",function(...) module(...,_SU"BasePanel",_PS)
AttrItemUnionItem=_RM"heroFormation.component.attr.AttrItemUnionItem"
HeroUtil=_RM"hero.HeroUtil"
function ctor(a,b,c)
super.ctor(a)
a.heroInfo=c
a:initLayout()
a:setOutSideClose(true)
g.guideManager:register(a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_unionPop")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_1")
a:updateContent()
end
function updateContent(a)
local b=a.heroInfo:getUnionInfo()
local c=b["union_hero_list"]
local d=#c
for e=1,d do
local f=AttrItemUnionItem:new()
local g=c[e]["record"]
f:setRecord(g)
f:setState(a:_getHeroUnionState(g))
a.listView:pushBackCustomItem(f)
end
local h=a:_getUnionArmList(a.heroInfo.record)
for i=#h,1,-1 do
local j=AttrItemUnionItem:new()
j.formationPos=a.heroInfo.formationPos
local k=h[i]
j:setRecord(k)
j:setState(a:_getArmUnionState(k,a.heroInfo.formationPos))
a.listView:pushBackCustomItem(j)
end
end
_B(_M,"_getArmUnionState",1381,"_getHeroUnionState",748,"_getUnionArmList",7662,"_sortUnionArm",5971)
function dispose(a)a:nextGuideStep()super.dispose(a)end
function addGuideTimer(a)
local b=3
local function c()
a:nextGuideStep()
a:close()
end
local d=CCSequence:createWithTwoActions(
CCDelayTime:create(b),
CCCallFunc:create(c)
)
a._guideAction=a:runAction(d)
end
_B(_M,"nextGuideStep",2084)
function getName(a)return g.panelNameConst.formationHeroUnion end
function getGuideName(a)return"HeroUnionPanel"end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local c=a.panel
local d,e=c:getPosition()
local f=c:getSize()
local h=c:getParent():convertToWorldSpace(ccp(d+f.width/2,e+f.height/2))
h=g.util:adapterPosition(h,false)
end
end
_B(_M,"guideClear",2226) end)
_R("game/modules/heroFormation/MoraleCalculateData",function(...) module(...,seeall("lib.Class"),_PS)_morale=nil _dirty=nil _ins=nil
_B(_M,"ins",951,"ctor",7315,"setRedDirty",794)
function setDirty(a)a._dirty=true end
function refreshData(a)
local b
if a._shouldShowRed then
b=#a.giftTb
lastPurpleGoldGiftNum=#a.purpleGoldGiftTb
end
a.giftTb={}
a.purpleGoldGiftTb={}
a.giftAttrMap={}
local c=0
local d=0
local e=g.mainData.heroFormationData
for f,h in pairs(e.position)do
local i=e:getHeroInfo(f)
if(i)then
c=c+i:getMorale()
d=d+i:getPurpleGoldMorale()
end
end
local j=e:getAllArms()
for k,l in ipairs(j)do
c=c+l:getMorale()
d=d+l:getPurpleGoldMorale()
end
local m=e:getAllAwakes()
for n,o in ipairs(m)do
c=c+o:getMorale()
d=d+o:getPurpleGoldMorale()
end
local p=e:getAllTreasures()
for q,r in ipairs(p)do
c=c+r:getMorale()
d=d+r:getPurpleGoldMorale()
end
local s=e:getAllGodArms()
for t,u in ipairs(s)do
c=c+u:getMorale()
d=d+u:getPurpleGoldMorale()
end
local v=e:getAllPets()
for w,x in ipairs(v)do
c=c+x:getMorale()
d=d+x:getPurpleGoldMorale()
end
local y=e:getAllBrochures()
for z,A in ipairs(y)do
c=c+A:getMorale()
d=d+A:getPurpleGoldMorale()
end
local B=e:getGodAnimalData()
for C,D in pairs(B)do
c=c+D:getMorale()
d=d+D:getPurpleGoldMorale()
end
a._morale=c
a._purpleGoldMorale=d
for E,F in ipairs(a.allGiftTb)do
if c<F.morale then
break
else
a.giftTb[E]=F
end
end
if a._shouldShowRed then
if b~=#a.giftTb then
a._isRed=true
if not g.mainData.configData:getConfig("showMoraleGiftRed")then
g.mainData.configData:setConfig("showMoraleGiftRed",true)
end
end
end
for G,H in ipairs(a.giftTb)do
local I=g.databaseManager.herogiftReader:getRowById(H.gift)
g.attrUtil:addAttrs(a.giftAttrMap,I["attri_ids"])
end
for J,K in ipairs(a.allPurpleGoldGiftTb)do
if d<K.morale then
break
else
a.purpleGoldGiftTb[J]=K
end
end
if a._shouldShowRed then
if lastPurpleGoldGiftNum~=#a.purpleGoldGiftTb then
a._isRedPurpleGold=true
if not g.mainData.configData:getConfig("showPurpleGoldMoraleGiftRed")then
g.mainData.configData:setConfig("showPurpleGoldMoraleGiftRed",true)
end
end
end
for L,M in ipairs(a.purpleGoldGiftTb)do
local N=g.databaseManager.herogiftReader:getRowById(M.gift)
g.attrUtil:addAttrs(a.giftAttrMap,N["attri_ids"])
end
a._dirty=false
end
_B(_M,"getRed",655,"resetRed",6344,"getAttr",2773,"getAttrMap",1575,"getGiftTb",1576,"getPurpleGoldGiftTb",1577) end)
_R("game/modules/heroFormation/TopAnimalChooseItem",function(...) module(...,_SU"BaseListViewCell",_PS)
FormationProxy=_RM("formation.FormationProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TemplateItem=_RS"item.TemplateItem"
GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"
GodAnimalProtectionProxy=_RM("godAnimal.protection.GodAnimalProtectionProxy"):ins()
_B(_M,"ctor",7035)
function setData(a,b,c)
super.setData(a,b,c)
local d=b.dbItem
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
g.util.addLabelStroke(a.nameLab,ccc3(0x88,0x34,0x32))
if b.progress_level>0 then
a.nameLab:setText(string.format("%s +%d",d.name,b.progress_level))
else
a.nameLab:setText(d.name)
end
a.levelLab:setText("LV."..b.reinforce_level)
a:addItemIcon(b)
end
_B(_M,"addItemIcon",7129)
function iconSelected(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.topAnimalMainPanel,{item=a.data,["is_other_view"]=true})
end
end
function createEventTable(a)
local b={}
b["Button_add"]=function()
local b={}
b["item"]=a.data
sendNotification(g.noteConst.NOTE_TOPANIMAL_CHOOSE,b)
end
return b
end
_B(_M,"createTabSound",1917,"clearData",222,"dispose",224) end)
_R("game/modules/heroFormation/TopAnimalChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
FormationProxy=_RM("formation.FormationProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TopAnimalChooseItem=_RM"heroFormation.TopAnimalChooseItem"
TYPE_FORMATION=1
TYPE_PROTECTION=2
_B(_M,"dispose",994)
function clear(a)
if a.topAnimalLVA then
a.topAnimalLVA:dispose()
end
super.clear(a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_TOPANIMAL_CHOOSE,a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_TOPANIMAL_CHOOSE,a.receiveChooseNoter,a)
end
_B(_M,"ctor",5945)
function initPanel(a)
a:setOutSideClose(true)
a.panel=g.baseJsonUI:new("UI_topLevelAnimal_choose")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
local b=g.mainData.bagData:getItemsByType(g.itemConsts.ITEM_TYPE_TOP_ANIMAL)
if a.use_type==TYPE_FORMATION then
local c=g.mainData.heroFormationData.topAnimalData
for d=1,4 do
if c[d]~=nil then
b=a:exceptTopAnimalByProtoId(b,c[d].dbItem.prototype)
end
end
end
a:sortTopAnimalBagData(b)
local e=a.panel:getUIByName("ListView_godAnimal")
local f=a.panel:getUIByName("Label_empty")
if#b==0 then
f:setVisible(true)
else
f:setVisible(false)
end
e:setDirection(1)
e:setTouchEnabled(true)
e:setBounceEnabled(true)
a.topAnimalLVA=ListViewWithBaseCellAdapter:new()
a.topAnimalLVA:regUI(e,TopAnimalChooseItem,131,10,2,457,18)
a.topAnimalLVA:resetData(b)
end
function exceptTopAnimalSelf(a,b,c)
if not c then return b end
local d={}
for e,f in ipairs(b)do
if f.gid~=c.gid then
table.insert(d,f)
end
end
return d
end
_B(_M,"exceptTopAnimal",5137,"exceptTopAnimalByProtoId",5138)
function sortTopAnimalBagData(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.star_level~=b.star_level then
return a.star_level>b.star_level
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level
end
if a.dbItem.item_class~=b.dbItem.item_class then
return a.dbItem.item_class>b.dbItem.item_class
end
if a.templateId~=b.templateId then
return a.templateId<b.templateId
end
end
)
end
function receiveChooseNoter(a,b)
local c=b["data"]
if c then
local d=c["item"]
local e=function()
local b=a.sure_back
a:close()
if b then
b()
end
end
if a.use_type==TYPE_FORMATION then
FormationProxy:sendAddTopAnimal(d,a.index,e)
end
end
end
function getName(a)return g.panelNameConst.topAnimalChoosePanel end end)
_R("game/modules/heroFormation/component/ArmIcon",function(...) module(...,seeall("game.struct.itemIcon.BaseItemIcon"),_PS)
ArmProxy=_RM"arm.ArmProxy"
UIEffectUtil=_RU"UIEffectUtil"
ArmConst=_RC"ArmConst"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
function addLabelName(a)
a.labelName=Label:create()
a.labelName:setFontSize(20)
a.labelName:setAnchorPoint(CCPoint(0.5,0))
a.labelName:setPosition(ccp(40,-24))
g.util.addLabelStrokeHex(a.labelName,"000000")
a:addChild(a.labelName)
end
function addArrow(a)
if(ArmConst.isTreasure(a.itemInfo.type))then
return
end
local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))
b:setPosition(ccp(70,10))
b:loadTexture("jsonUI/publicSource/icon/public_icon_pointUp2.png")
b:setScale(0.8)
a:addChild(b)
a.arrow=b
UIEffectUtil:playFloat(a.arrow,ccp(0,-6),ccp(0,6),0.35)
a:updateArrow()
end
function setArrow(a,b)a.arrow=b a:updateArrow()end
function updateArrow(a)
if(a.arrow)then
local b=ArmProxy:ins():checkCanReinforce(a.itemInfo)
a.arrow:setVisible(b)
end
end
function addLevel(a)
a.imageLevel=ImageView:create()
a.imageLevel:setAnchorPoint(CCPoint(0,0))
a.imageLevel:setPosition(ccp(5,55))
a:addChild(a.imageLevel)
local b=g.resPathConst.ItemFrame.."item_strength_"..a.itemInfo.dbItem.quality..".png"
a.imageLevel:loadTexture(b)
a.labelLevel=Label:create()
a.labelLevel:setFontSize(20)
a.labelLevel:setAnchorPoint(CCPoint(0.5,0))
a.labelLevel:setPosition(ccp(22,54))
a.labelLevel:setText(a.itemInfo["reinforce_level"])
g.util.addLabelStrokeHex(a.labelLevel,"424242")
a:addChild(a.labelLevel)
end
function addProgressLevel(a)
a.imageProgressLevel=ImageView:create()
a.imageProgressLevel:setAnchorPoint(CCPoint(1,0))
a.imageProgressLevel:setPosition(ccp(98,2))
a:addChild(a.imageProgressLevel)
local b=g.resPathConst.ItemFrame.."item_progress.png"
a.imageProgressLevel:loadTexture(b)
a.labelProgressLevel=Label:create()
a.labelProgressLevel:setFontSize(20)
a.labelProgressLevel:setAnchorPoint(CCPoint(0.5,0))
a.labelProgressLevel:setPosition(ccp(70,5))
a:addChild(a.labelProgressLevel)
a.labelProgressLevel:setText(a.itemInfo["progress_level"]..lang("heroFormation_6"))
if(a.itemInfo["progress_level"]>0)then
a.imageProgressLevel:setVisible(true)
a.labelProgressLevel:setVisible(true)
else
a.imageProgressLevel:setVisible(false)
a.labelProgressLevel:setVisible(false)
end
end
function addGoldLevel(a)
a.imageGoldLevel=ImageView:create()
a.imageGoldLevel:setAnchorPoint(CCPoint(0,1))
a.imageGoldLevel:setPosition(ccp(80,80))
a:addChild(a.imageGoldLevel)
local b=g.resPathConst.ItemFrame.."item_strength_"..a.itemInfo.dbItem.quality..".png"
a.imageGoldLevel:loadTexture(b)
a.labelGoldLevel=Label:create()
a.labelGoldLevel:setFontSize(20)
a.labelGoldLevel:setAnchorPoint(CCPoint(0.5,0.5))
a.labelGoldLevel:setPosition(ccp(95,70))
a.labelGoldLevel:setText(lang("number_"..a.itemInfo["gold_rank"]))
g.util.addLabelStrokeHex(a.labelGoldLevel,"ffd820")
a:addChild(a.labelGoldLevel)
if(a.itemInfo["gold_rank"]>0)then
a.imageGoldLevel:setVisible(true)
a.labelGoldLevel:setVisible(true)
else
a.imageGoldLevel:setVisible(false)
a.labelGoldLevel:setVisible(false)
end
end
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
if(a.labelName)then
if(ArmConst.isPet(b.type))then
a.labelName:setText(b["dbItem"]["name"])
a:showStar()
elseif(ArmConst.isGodArm(b.type))then
local d=b["dbItem"]["name"]
if b["upgrade_level"]and b["upgrade_level"]>0 then
d=d.."+"..b["upgrade_level"]
end
a.labelName:setText(d)
elseif(ArmConst.isAwake(b.type))then
a:showStar(b.star_level)
a.labelName:setText(b:getNameWithProgressLevel())
else
a.labelName:setText(b:getNameWithProgressLevel())
end
if(ArmConst.isArm(b.type))then
a:showStar(b.star_rank)
elseif(ArmConst.isTreasure(b.type))then
a:showStar(b.star_level)
end
local e,f,h=g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])
a.labelName:setColor(ccc3(e,f,h))
end
end
function updateItemInfo(a,b)a:setItemInfo(a.itemInfo,b)end
function _updateLabelName(a)
if(a.itemInfo["progress_level"]==0)then
a.image_progress_level:setVisible(false)
else
a.image_progress_level:setVisible(true)
a.image_progress_level:setText("+"..a.itemInfo["progress_level"])
local b=a.image_progress_level:getSize()
a.labelName:setPositionX(50-b.width/2)
end
end
function update(a)
if(a.labelLevel)then
a.labelLevel:setText(a.itemInfo["reinforce_level"])
end
if a.labelGoldLevel then
a.labelGoldLevel:setText(lang("number_"..a.itemInfo["gold_rank"]))
end
a:updateArrow()
if(a.labelName)then
if(ArmConst.isPet(a.itemInfo.type))then
a._star:setStarNum(a.itemInfo.progress_level)
elseif(ArmConst.isGodArm(a.itemInfo.type))then
local b=a.itemInfo["dbItem"]["name"]
if a.itemInfo["upgrade_level"]and a.itemInfo["upgrade_level"]>0 then
b=b.."+"..a.itemInfo["upgrade_level"]
end
a.labelName:setText(b)
else
a.labelName:setText(a.itemInfo:getNameWithProgressLevel())
end
if(ArmConst.isArm(a.itemInfo.type))then
a._star:setStarNum(a.itemInfo.star_rank)
elseif(ArmConst.isTreasure(a.itemInfo.type)or ArmConst.isAwake(a.itemInfo.type))then
a._star:setStarNum(a.itemInfo.star_level)
end
end
end
function showStar(a,b)
a._star=PetAdvanceStarView:new()
a._star:regUI(a,a:getSize().width,2)
a._star:setStarNum(b or a.itemInfo.progress_level)
end end)
_R("game/modules/heroFormation/component/FormationSlotItem",function(...) module(...,_SU"BaseListViewCell",_PS)HeroSlot=_RM"heroFormation.component.HeroSlot"GodAnimalSlot=_RM"godAnimal.component.GodAnimalSlot"TopAnimalSlot=_RM"topAnimal.component.TopAnimalSlot"HeroSlotLock=_RM"heroUnion.component.HeroSlotLock"FormationUtil=_RM"heroFormation.FormationUtil"GodAnimalProxy=_RM("godAnimal.GodAnimalProxy"):ins()TopAnimalProxy=_RM("topAnimal.TopAnimalProxy"):ins()UIEffectUtil=require"ui.UIEffectUtil"onTouchPosition=nil onTouchUnion=nil onTouchGodAnimal=nil onTouchTopAnimal=nil onTouchCounsellor=nil
function ctor(a,b)super.ctor(a,b)a:setSize(CCSize(125,1214))a:init()a:regNote()end
function init(a)a.heroFormationData=g.mainData.heroFormationData a.panel=g.baseJsonUI:new"UI_heroFormation_mainItem"a:addChild(a.panel)a:initRedPoint()a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initSlot()a:initSelectImage()a:updateHero()a:updateGodAnimal()a:updateTopAnimal()a:updateCounsellor()end
_B(_M,"regNote",7653,"removeNote",7165,"onBuddyOnOk",1558)
function onOpenPartnerOk(a)a:checkPartnerRedPoint()end
function onOpenBuddyOk(a)a:checkBuddyRedPoint()end
function checkPartnerRedPoint(a)a:showUiPoint(g.mainData.heroFormationData:isHavePartnerToOn())end
function checkBuddyRedPoint(a)local b=g.mainData.heroFormationData:isHaveBuddyToOn()or g.mainData.heroFormationData:isHaveBuddyToOpen()a.img_buddy:setVisible(b)end
function onFormationHeroOnOk(a)g.mainData.heroFormationData.rpNode_partner:clearState()a:checkPartnerRedPoint()a:checkHeroRedPoint()a:checkBuddyRedPoint()end
_B(_M,"dispose",166,"checkHeroRedPointByPos",2307,"_doCheckHeroRedPointNow",5376,"checkHeroRedPoint",7140)
function refreshGodAnimalRedP(a)a.godAnimalRedP:setVisible(g.mainData.heroFormationData.rpNode_godAnimal:getState())end
function refreshTopAnimalRedP(a)a.topAnimalRedP:setVisible(g.mainData.heroFormationData.rpNode_topAnimal:getState())end
function refreshCounsellorRedP(a)a.counsellorRedP:setVisible(g.mainData.heroFormationData.rpNode_counsellor:getState())end
function initRedPoint(a)a._ui_point=a.panel:getUIByName"Image_red"a.img_buddy=a.panel:getUIByName"Image_red8"a.img_buddy:setVisible(false)a.godAnimalRedP=a.panel:getUIByName"Image_red9"a.godAnimalRedP:setVisible(false)a.topAnimalRedP=a.panel:getUIByName"Image_red11"a.topAnimalRedP:setVisible(false)a.counsellorRedP=a.panel:getUIByName"Image_red10"a.counsellorRedP:setVisible(false)for b=1,6 do local c="_ui_point"..b a[c]=a.panel:getUIByName("Image_red"..b)a[c]:setVisible(false)end end
_B(_M,"showUiPoint",934,"showUiPointByIndex",3002)
function createEventTable(a)local b={}b.Image_slot1=function()a:onTouchPos(1)a:playTouchEffect(1)end b.Image_slot2=function()a:onTouchPos(2)a:playTouchEffect(2)end b.Image_slot3=function()a:onTouchPos(3)a:playTouchEffect(3)end b.Image_slot4=function()a:onTouchPos(4)a:playTouchEffect(4)end b.Image_slot5=function()a:onTouchPos(5)a:playTouchEffect(5)end b.Image_slot6=function()a:onTouchPos(6)a:playTouchEffect(6)end b.Image_slot7=function()a.onTouchUnion()a:playTouchEffect(7)end b.Image_slot8=function()a.onTouchBuddy()a:playTouchEffect(8)end b.Image_slot9=function()a.onTouchGodAnimal()a:playTouchEffect(9)end b.Image_slot10=function()a.onTouchCounsellor()a:playTouchEffect(10)end b.Image_slot11=function()a.onTouchTopAnimal()a:playTouchEffect(11)end return b end
_B(_M,"playTouchEffect",36)
function createTabSound(a)local b={}b.Image_slot1=55 b.Image_slot2=55 b.Image_slot3=55 b.Image_slot4=55 b.Image_slot5=55 b.Image_slot6=55 b.Image_slot7=58 b.Image_slot8=58 b.Image_slot9=58 b.Image_slot10=58 return b end
function initSlot(a)for b=1,6 do a[string.format("slot_%s",b)]=a:_creatSlot(b)end a.godAnimalSlot=a:_creatGodAnimalSlot()a.topAnimalSlot=a:_creatTopAnimalSlot()a.counsellorSlot=a:_creatCounsellorSlot()end
function initSelectImage(a)for b=1,11 do a[string.format("select_%s",b)]=a.panel:getUIByName(string.format("Image_select%s",b))a:playSelectImage(a[string.format("select_%s",b)])end end
_B(_M,"playSelectImage",5761)
function setSelect(a,b)for c=1,11 do local d=a[string.format("select_%s",c)]d:setVisible(c==b)end end
function cancelSelect(a)for b=1,11 do local c=a[string.format("select_%s",b)]c:setVisible(false)end end
_B(_M,"_creatSlot",4799,"_creatGodAnimalSlot",2868)
function _creatTopAnimalSlot(a,b)local c=TopAnimalSlot:new()c:regUI(a.panel:getUIByName"Image_slot11")return c end
_B(_M,"_creatCounsellorSlot",6152,"_creatHeroSlot",872,"onTouchPos",5068,"showFormationPanel",1144)
function updateHero(a)for b=1,6 do a:addHero(b)end end
function addHero(a,b)local c=a.heroFormationData:getHeroInfo(b)local d=a[string.format("slot_%s",b)]if c then d:addHero(c)else if d then d:removeHero()end end end
_B(_M,"updateGodAnimal",5696)
function updateTopAnimal(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_268,false)then a.topAnimalSlot:setLock(false)local b=g.mainData.heroFormationData:getTopAnimalData()[1]or g.mainData.heroFormationData:getTopAnimalData()[2]or g.mainData.heroFormationData:getTopAnimalData()[3]or g.mainData.heroFormationData:getTopAnimalData()[4]a.topAnimalSlot:setData(b)else a.topAnimalSlot:setLock(true)end end
_B(_M,"updateCounsellor",5641,"getSlotItemByIndex",2180,"regGuideNextStepCb",557) end)
_R("game/modules/heroFormation/component/HeroArmSlot",function(...) module(...,seeall("lib.Class"),_PS)
ArmIcon=_RM"heroFormation.component.ArmIcon"
UIEffectUtil=_RU"UIEffectUtil"
ArmConst=_RC"ArmConst"
ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"
_gildGoldSuitScaleDivisor=100
_ui=nil
_icon=nil
_ui_point=nil
isPointVisible=nil
isSelfView=nil
_B(_M,"ctor",950)
function regUi(a,b,c,d)
a._ui=b
a._ui_point=c
a:showUiPoint(false)
a.isSelfView=d
if(d)then
a:addIconPlus()
end
end
_B(_M,"regUiArrow",570,"showUiPoint",1596)
function update(a)
if(a._icon)then
a._icon:update()
end
end
function updateToRed(a)
if(a.arm)then
a:addArm(a.arm)
end
end
_B(_M,"addIconPlus",2)
function _createIcon(a,b)
local c=80
local d=a.ArmIcon:new()
d:addLabelName()
d:setItemInfo(b,c)
d:addLevel()
if(a.isSelfView)then
d:setArrow(a._ui_arrow)
end
local e=nil
local f=nil
local h=c/a._gildGoldSuitScaleDivisor
local i=ccp(c/2,c/2)
if(ArmConst.isArm(b["type"]))then
if(b["dbItem"]["quality"]==3)then
if(b["dbItem"]["suit_id"])then
f=UIEffectUtil:playArmature("zhuangbeiTX_lan_taozhuang",nil,i,0,d)
end
elseif(b["dbItem"]["quality"]==4)then
e=UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",nil,i,0,d)
if(b["dbItem"]["suit_id"])then
f=UIEffectUtil:playArmature("zhuangbeiTX_zi_taozhuang",nil,i,0,d)
end
elseif(b["dbItem"]["quality"]==5)then
e=UIEffectUtil:playArmature("zhuangbeiTX_cheng_tubiao",nil,i,0,d)
if(b["dbItem"]["suit_id"])then
f=UIEffectUtil:playArmature("zhuangbeiTX_cheng_taozhuang",nil,i,0,d)
end
elseif(b["dbItem"]["quality"]==6)then
e=UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,i,0,d)
if(b["dbItem"]["suit_id"])then
f=UIEffectUtil:playArmature("zhuangbeiTX_hong_taozhuang",nil,i,0,d)
end
elseif(b["dbItem"]["quality"]==7)then
e=UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,i,0,d)
if(b["dbItem"]["suit_id"])then
f=UIEffectUtil:playArmature("zhuangbeiTX_cheng_taozhuang",nil,i,0,d)
end
elseif(b["dbItem"]["quality"]==8)then
e=UIEffectUtil:playArmature("anjinzhuangbeiTX_saoguang",nil,i,0,d)
if(b["dbItem"]["suit_id"])then
f=UIEffectUtil:playArmature("anjinzhuangbeiTX_kuang",nil,i,0,d)
end
elseif(b["dbItem"]["quality"]==9)then
e=UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",nil,i,0,d)
if(b["dbItem"]["suit_id"])then
f=UIEffectUtil:playArmature("zhuangbeiTX_zijin_taozhuang",nil,i,0,d)
end
elseif(b["dbItem"]["quality"]==10)then
e=UIEffectUtil:playArmature("caijinzhuangbeiTX_saoguang",nil,i,0,d)
if(b["dbItem"]["suit_id"])then
UIEffectUtil:playArmature("caijinzhuangbeiTX_kuang",nil,i,0,d,nil,nil,nil,c/100)
end
elseif(b["dbItem"]["quality"]==11)then
e=UIEffectUtil:playArmature("panjinzhuangbeiTX_saoguang",nil,i,0,d)
if(b["dbItem"]["suit_id"])then
UIEffectUtil:playArmature("panjinzhuangbeiTX_kuang",nil,i,0,d,nil,nil,nil,c/120)
end
elseif(b["dbItem"]["quality"]==12)then
e=UIEffectUtil:playArmature("liujinzhuangbeiTX_saoguang",nil,i,0,d)
if(b["dbItem"]["suit_id"])then
UIEffectUtil:playArmature("liujinzhuangbeiTX_kuang",nil,i,0,d,nil,nil,nil,c/100)
end
end
elseif(ArmConst.isTreasure(b["type"]))then
if(b["dbItem"]["quality"]==6)then
e=UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,i,0,d)
elseif(b["dbItem"]["quality"]==7)then
e=UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,i,0,d)
elseif(b["dbItem"]["quality"]==8)then
e=UIEffectUtil:playArmature("anjinzhuangbeiTX_saoguang",nil,i,0,d)
elseif(b["dbItem"]["quality"]==9)then
e=UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",nil,i,0,d)
e=UIEffectUtil:playArmature("frame_9",nil,i,0,d)
elseif(b["dbItem"]["quality"]==10)then
e=UIEffectUtil:playArmature("caijinzhuangbeiTX_saoguang",nil,i,0,d)
f=UIEffectUtil:playArmature("caijinzhuangbeiTX_kuang",nil,i,0,d)
elseif(b["dbItem"]["quality"]==11)then
e=UIEffectUtil:playArmature("panjinzhuangbeiTX_saoguang",nil,i,0,d)
f=UIEffectUtil:playArmature("panjinzhuangbeiTX_kuang",nil,i,0,d)
elseif(b["dbItem"]["quality"]==12)then
e=UIEffectUtil:playArmature("liujinzhuangbeiTX_saoguang",nil,i,0,d)
f=UIEffectUtil:playArmature("liujinzhuangbeiTX_kuang",nil,i,0,d)
end
end
if(e)then
e:setScale(h)
end
if(f)then
f:setScale(h)
end
if b.runeId and b.runeId>0 then
local j=g.resPathConst.PublicSource.."bg/public_bg_rune_small_bg.png"
local k=ImageView:create()
k:setAnchorPoint(ccp(0.5,0.5))
k:setPosition(ccp(70,70))
k:loadTexture(j)
k:setScale(0.8)
d:addChild(k)
local l=g.databaseManager.runeArmReader:getRowById(b.runeId)
local m=ImageView:create()
m:setAnchorPoint(ccp(0.5,0.5))
m:setPosition(ccp(70,70))
m:loadTexture(g.resPathConst.Icon..l.rune_small_icon..".png")
m:setScale(0.8)
d:addChild(m)
end
if b.route and b.route>0 then
local n
if b["type"]==5 then
n=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,a.ArmPurpleGoldConst["ICON_MA_ROUTE_"..b.route])
elseif b["type"]==6 then
n=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,a.ArmPurpleGoldConst["ICON_YIN_ROUTE_"..b.route])
else
n=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,a.ArmPurpleGoldConst["ICON_ROUTE_"..b.route])
end
local o=ImageView:create()
o:setAnchorPoint(ccp(0.5,0.5))
o:setPosition(ccp(70,70))
o:loadTexture(n)
o:setScale(0.8)
d:addChild(o,2)
end
return d
end
function addArm(a,b)
a:removeArm()
a.arm=b
a._icon=a:_createIcon(b)
a._ui:addChild(a._icon,2)
end
function removeArm(a)
if(a._icon)then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
if(a._ui_arrow)then
a._ui_arrow:setVisible(false)
end
end
_B(_M,"getUI",75) end)
_R("game/modules/heroFormation/component/HeroArmSlotGroup",function(...) module(...,seeall"lib.Class",_PS)ArmUtil=_RM"arm.ArmUtil"HeroArmSlot=_RM"heroFormation.component.HeroArmSlot"HeroAwakeArmSlot=_RM"heroFormation.component.HeroAwakeArmSlot"HeroPetArmSlot=_RM"heroFormation.component.HeroPetArmSlot"HeroGodArmSlot=_RM"heroFormation.component.HeroGodArmSlot"slot2Arm=_RC"HeroConst".slot2Arm arm2Slot=_RC"HeroConst".arm2Slot HeroConst=_RC"HeroConst"FormationUtil=_RM"heroFormation.FormationUtil"UIEffectUtil=require"ui.UIEffectUtil"currentPosition=nil jsonUI=nil updateCallback=nil SLOT_NUM=9
_B(_M,"regNote",8192,"removeNote",7933,"onPetBreakOk",4714,"onArmToRedOk",4714,"onRuneChangeOk",4714,"onArmEvolveOk",4714,"onArmToGoldOk",4714,"onGodArmToRedOk",4714,"onGodArmToGoldOk",4714,"onGodArmToDarkGoldOk",4714,"onHeroOnOK",4220,"update",1566,"updateSlot",3310,"onBagChange",7633,"checkSlots",5274,"onAddArming",4722,"onRemoveArming",3256,"onTransferArming",1345,"ctor",7757,"dispose",7758,"initLayout",4930)
function fixLayout(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_94)==false then a.jsonUI:getUIByName"Image_slot9":setVisible(false)a.jsonUI:getUIByName"Image_slot1":setPosition(ccp(238,396))a.jsonUI:getUIByName"Image_slot2":setPosition(ccp(720,396))a.jsonUI:getUIByName"Image_slot3":setPosition(ccp(238,261))a.jsonUI:getUIByName"Image_slot4":setPosition(ccp(720,261))a.jsonUI:getUIByName"Image_slot5":setPosition(ccp(238,113))a.jsonUI:getUIByName"Image_slot6":setPosition(ccp(720,113))a.jsonUI:getUIByName"Image_frame5":setPosition(ccp(238,113))a.jsonUI:getUIByName"Image_frame6":setPosition(ccp(720,113))a.jsonUI:getUIByName"Panel_image_slot7":setPosition(ccp(638,413))a.jsonUI:getUIByName"Panel_image_slot8":setPosition(ccp(348,413))a.jsonUI:getUIByName"Image_slot7":loadTexture"jsonUI/publicSource/icon/public_icon_toumingtu.png"a.jsonUI:getUIByName"Image_slot8":loadTexture"jsonUI/publicSource/icon/public_icon_toumingtu.png"for b=1,6 do a.jsonUI:getUIByName("Image_slot"..b):setScale(100/80)end a.jsonUI:getUIByName"Image_slot7":setScale(70/80)a.jsonUI:getUIByName"Image_slot8":setScale(70/80)end local c=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_55)local d=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_74)a.jsonUI:getUIByName"Panel_image_slot7":setVisible(g.mainData.userdata:getButtonShowPreLevel()>=c.require_lv)a.jsonUI:getUIByName"Panel_image_slot8":setVisible(g.mainData.userdata:getButtonShowPreLevel()>=d.require_lv)end
_B(_M,"regSlot",8025,"_creatArmSlot",5189,"createEventTable",4708,"createTabSound",3941,"checkSlot",6812,"setCurrentPosition",7250,"slotClear",3066,"getSlot",1519,"slotAddArm",2325,"slotRemoveArm",1852,"onTouchSlot",8020,"showGodArmView",7422)
function showPetView(a,b)local c=g.mainData.heroFormationData:getArmInfo(a.currentPosition):getArm(b)local d,e=FormationUtil:getToFitArms(b)local f={a.currentPosition,d,e,c,type=b}if c==nil then if#d>0 or#e>0 then g.moduleManager.open(g.panelNameConst.armSelect,f)else a:showArmGuide(b)end else local h=g.mainData.heroFormationData:getAllPets()g.moduleManager.open(g.panelNameConst.petMainPanel,{item=c,type=1,itemList=h})end end
_B(_M,"showArmView",7754,"showArmGuide",4018,"getGuideArm",7465,"setHeroInfo",5127,"checkCanGuideByIndex",5521,"_nextGuideStep",1772,"regNextStep",561) end)
_R("game/modules/heroFormation/component/HeroAuraDetailCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeroIcon=_RM"heroUnion.component.HeroIcon"
HeroUtil=_RM"hero.HeroUtil"
function ctor(a)
super.ctor(a)
a.hero_icon=HeroIcon:new()
a.hero_icon:setPosition(ccp(0,40))
a:addChild(a.hero_icon)
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
local d=b
a._index=c
a.hero_icon:setHtid(d)
if a:getHasHero(d)then
a.hero_icon:setOpacity(255)
else
a.hero_icon:setOpacity(150)
end
a.hero_icon:showName(true)
end
_B(_M,"getHasHero",747,"setSelected",2,"cancelSelected",2,"dispose",224) end)
_R("game/modules/heroFormation/component/HeroAwakeArmSlot",function(...) module(...,_SM"heroFormation.component.HeroArmSlot",_PS)
UIEffectUtil=_RU"UIEffectUtil"
ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"
function addArm(a,b)super.addArm(a,b)end
function removeArm(a)super.removeArm(a)end
function regLableAwake(a,b)a.label_awake=b end
function regBg(a,b)a.bg=b end
function _createIcon(a,b)
local c=ArmIcon:new()
c:addLabelName()
c.labelName:setPosition(ccp(40,-24))
c:setItemInfo(b,80)
if(ArmConst.isAwake(b["type"]))then
if(b["dbItem"]["quality"]==13)then
UIEffectUtil:playArmature("xuanjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.70)
UIEffectUtil:playArmature("xuanjinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.70)
elseif(b["dbItem"]["quality"]==12)then
UIEffectUtil:playArmature("liujinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("liujinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==11)then
armature_tubiao=UIEffectUtil:playArmature("panjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("panjinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==10)then
UIEffectUtil:playArmature("caijinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("caijinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==9)then
UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
armature_tubiao=UIEffectUtil:playArmature("touxiangkuangTX_WJmohua",nil,ccp(40,40),0,c,1,nil,nil,0.85)
elseif(b["dbItem"]["quality"]==8)then
UIEffectUtil:playArmature("anjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==7)then
UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==6)then
UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
else
UIEffectUtil:playArmature("zhenbaoTX",nil,ccp(40,40),0,c)
end
end
if b.route and b.route>0 then
a:addRouteIcon(c,b.route)
local d=g.databaseManager.runeArmReader:getRowById(b.route)
end
return c
end
function addRouteIcon(a,b,c)
local d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,a.ArmPurpleGoldConst["ICON_ROUTE_"..c])
local e=ImageView:create()
e:setAnchorPoint(ccp(0.5,0.5))
e:setPosition(ccp(70,70))
e:loadTexture(d)
e:setScale(0.8)
b:addChild(e,2)
end end)
_R("game/modules/heroFormation/component/HeroBingFuSlot",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
BingFuItemIcon=_RS"itemIcon.BingFuItemIcon"
_ui=nil
_icon=nil
_ui_point=nil
isPointVisible=nil
_B(_M,"ctor",950,"regUi",3421,"showUiPoint",1596,"update",1298,"updateToRed",1789)
function _createIcon(a,b)
local c=80
local d=BingFuItemIcon:new()
d:setItemInfo(b,c)
d:showStar()
d.iconQuality:setVisible(false)
UIEffectUtil:playArmature("jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)
a:addLabelName(d,b)
return d
end
_B(_M,"addItem",4783,"addLabelName",7059,"removeItem",3598,"getUI",75) end)
_R("game/modules/heroFormation/component/HeroBingFuSlotGroup",function(...) module(...,seeall"lib.Class",_PS)FormationUtil=_RM"heroFormation.FormationUtil"HeroBingFuSlot=_RM"heroFormation.component.HeroBingFuSlot"SLOT_NUM=1 currentPosition=nil jsonUI=nil updateCallback=nil
_B(_M,"ctor",983,"dispose",990)
function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.HERO_ADD_BINGFU_OK,a.onAddItem,a)regNotification(g.noteConst.HERO_REMOVE_BINGFU_OK,a.onRemoveItem,a)regNotification(g.noteConst.HERO_TRANSFER_BINGFU_OK,a.onTransferItem,a)regNotification(g.noteConst.BINGFU_REINFORCE_OK,a.update,a)regNotification(g.noteConst.BINGFU_PROGRESS_OK,a.update,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)end
function removeNote(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_ADD_BINGFU_OK,a)removeNotification(g.noteConst.HERO_REMOVE_BINGFU_OK,a)removeNotification(g.noteConst.HERO_TRANSFER_BINGFU_OK,a)removeNotification(g.noteConst.BINGFU_REINFORCE_OK,a)removeNotification(g.noteConst.BINGFU_PROGRESS_OK,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end
_B(_M,"onHeroOnOK",4220,"update",826,"onBagChange",7633,"onAddItem",5073,"onRemoveItem",2996,"onTransferItem",703)
function regSlot(a,b)a.jsonUI=b a.jsonUI:addEvent(a:createEventTable())a.jsonUI:addTouchBeginSoundMap(a:createTabSound())for c=1,SLOT_NUM do local d=string.format("slot%s",c)a[d]=a:createSlot(string.format("Image_bingfu_slot%s",c),string.format("Image_bingfu_slot%s_red",c),string.format("Image_bingfu_slot%s_bg",c))end local e=a.jsonUI:getUIByName"Panel_bingfu"if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_128)==false then e:setVisible(false)else e:setVisible(true)end end
function createSlot(a,b,c,d)local e=a.jsonUI:getUIByName(b)local f=a.jsonUI:getUIByName(c)local g=a.jsonUI:getUIByName(d)local h=HeroBingFuSlot:new()h:regUi(e,f,g)return h end
function createEventTable(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_bingfu_slot%s",c)b[d]=function()a:onTouchSlot(c)end end return b end
function createTabSound(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_bingfu_slot%s",c)b[d]=57 end return b end
_B(_M,"checkSlots",1473)
function checkSlot(a,b)local c=a:getSlot(b)c:update()local d=FormationUtil:isHaveBetterBingFu(a.currentPosition)local e=g.mainData.heroFormationData:getBingFuInfo(a.currentPosition)local f=e:getItem()c:showUiPoint(d)end
function setCurrentPosition(a,b)if a.currentPosition==b then return end a:slotClear()a.currentPosition=b local c=g.mainData.heroFormationData.position[b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(c)local d=g.mainData.heroFormationData:getBingFuInfo(a.currentPosition)for e=1,SLOT_NUM do local f=d:getItem(e)if f then a:slotAddItem(e,f)end a:checkSlot(e)end end end
_B(_M,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1853)
function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_128,true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]if c==nil then g.alertSuspend:showAlert(lang"hero_formation_alert_1")return end local d=g.mainData.heroFormationData:getBingFuInfo(a.currentPosition)local e=d:getItem(b)if e then local f=g.mainData.heroFormationData:getAllBingFus()g.moduleManager.open(g.panelNameConst.bingFuExtPanel,{item=e,type=1,itemList=f})else local h,i=FormationUtil:getToFitBingFu(a.currentPosition)if#h>0 or#i>0 then local j={}j.formationPos=a.currentPosition j.pos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst.bingFuSelectPanel,j)else local k=g.databaseManager.currentConfigReader:getConfig().bingfu_guide[b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})end end end end)
_R("game/modules/heroFormation/component/HeroBingShuSlot",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
BingShuItemIcon=_RS"itemIcon.BingShuItemIcon"
_ui=nil
_icon=nil
_ui_point=nil
isPointVisible=nil
_B(_M,"ctor",950,"regUi",3421,"showUiPoint",1596,"update",1298,"updateToRed",1789)
function _createIcon(a,b)
local c=80
local d=BingShuItemIcon:new()
d:setItemInfo(b,c)
d:showStar()
d.iconQuality:setVisible(false)
UIEffectUtil:playArmature("jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)
a:addLabelName(d,b)
return d
end
_B(_M,"addItem",4783,"addLabelName",7059,"removeItem",3598,"getUI",75) end)
_R("game/modules/heroFormation/component/HeroBingShuSlotGroup",function(...) module(...,seeall"lib.Class",_PS)FormationUtil=_RM"heroFormation.FormationUtil"HeroBingShuSlot=_RM"heroFormation.component.HeroBingShuSlot"SLOT_NUM=1 currentPosition=nil jsonUI=nil updateCallback=nil
_B(_M,"ctor",983,"dispose",990)
function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.HERO_ADD_BINGSHU_OK,a.onAddItem,a)regNotification(g.noteConst.HERO_REMOVE_BINGSHU_OK,a.onRemoveItem,a)regNotification(g.noteConst.BINGSHU_REINFORCE_OK,a.update,a)regNotification(g.noteConst.BINGSHU_PROGRESS_OK,a.update,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)end
function removeNote(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_ADD_BINGSHU_OK,a)removeNotification(g.noteConst.HERO_REMOVE_BINGSHU_OK,a)removeNotification(g.noteConst.BINGSHU_REINFORCE_OK,a)removeNotification(g.noteConst.BINGSHU_PROGRESS_OK,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end
_B(_M,"onHeroOnOK",4220,"update",826,"onBagChange",7633,"onAddItem",5073,"onRemoveItem",2996,"onTransferItem",703)
function regSlot(a,b)a.jsonUI=b a.jsonUI:addEvent(a:createEventTable())a.jsonUI:addTouchBeginSoundMap(a:createTabSound())for c=1,SLOT_NUM do local d=string.format("slot%s",c)a[d]=a:createSlot(string.format("Image_bingshu_slot%s",c),string.format("Image_bingshu_slot%s_red",c),string.format("Image_bingshu_slot%s_bg",c))end local e=a.jsonUI:getUIByName"Panel_bingshu"if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_155)==false then e:setVisible(false)else e:setVisible(true)end end
function createSlot(a,b,c,d)local e=a.jsonUI:getUIByName(b)local f=a.jsonUI:getUIByName(c)local g=a.jsonUI:getUIByName(d)local h=HeroBingShuSlot:new()h:regUi(e,f,g)return h end
function createEventTable(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_bingshu_slot%s",c)b[d]=function()a:onTouchSlot(c)end end return b end
function createTabSound(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_bingshu_slot%s",c)b[d]=57 end return b end
_B(_M,"checkSlots",1473)
function checkSlot(a,b)local c=a:getSlot(b)c:update()local d=FormationUtil:isHaveBetterBingShu(a.currentPosition)local e=g.mainData.heroFormationData:getBingShuInfo(a.currentPosition)local f=e:getItem()c:showUiPoint(d)end
function setCurrentPosition(a,b)if a.currentPosition==b then return end a:slotClear()a.currentPosition=b local c=g.mainData.heroFormationData.position[b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(c)local d=g.mainData.heroFormationData:getBingShuInfo(a.currentPosition)for e=1,SLOT_NUM do local f=d:getItem(e)if f then a:slotAddItem(e,f)end a:checkSlot(e)end end end
_B(_M,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1853)
function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_155,true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]if c==nil then g.alertSuspend:showAlert(lang"hero_formation_alert_1")return end local d=g.mainData.heroFormationData:getBingShuInfo(a.currentPosition)local e=d:getItem(b)if e then local f=g.mainData.heroFormationData:getAllBingShus()g.moduleManager.open(g.panelNameConst.bingShuPanel,{item=e,type=1,itemList=f})else local h,i=FormationUtil:getToFitBingShu(a.currentPosition)if#h>0 or#i>0 then local j={}j.formationPos=a.currentPosition j.pos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst.bingShuSelectPanel,j)else local k=1700001 g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})end end end end)
_R("game/modules/heroFormation/component/HeroBrochureSlot",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
BrochureItemIcon=_RS"itemIcon.BrochureItemIcon"
_ui=nil
_icon=nil
_ui_point=nil
isPointVisible=nil
_B(_M,"ctor",950,"regUi",3421,"showUiPoint",1596)
function update(a)
if a._icon then
a._icon:showStar()
if(a.item)then
local b,c,d=g.qualityColourConst.getColourByQualityId(a.item["dbItem"]["quality"])
a.labelName:setColor(ccc3(b,c,d))
end
end
end
_B(_M,"updateToRed",1789)
function _createIcon(a,b)
local c=80
local d=BrochureItemIcon:new()
d:setItemInfo(b,c)
d:showStar()
d.iconQuality:setVisible(false)
UIEffectUtil:playArmature("jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)
a:addLabelName(d,b)
return d
end
_B(_M,"addItem",4783,"addLabelName",7143,"removeItem",3598,"getUI",75) end)
_R("game/modules/heroFormation/component/HeroBrochureSlotGroup",function(...) module(...,seeall"lib.Class",_PS)FormationUtil=_RM"heroFormation.FormationUtil"HeroBrochureSlot=_RM"heroFormation.component.HeroBrochureSlot"SLOT_NUM=1 currentPosition=nil jsonUI=nil updateCallback=nil
_B(_M,"ctor",983,"dispose",990)
function regNote(a)regNotification(g.noteConst.HERO_ADD_BROCHURE_OK,a.onAddItem,a)regNotification(g.noteConst.HERO_REMOVE_BROCHURE_OK,a.onRemoveItem,a)regNotification(g.noteConst.HERO_TRANSFER_BROCHURE_OK,a.onTransferItem,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.BROCHURE_REINFORCE_OK,a.update,a)regNotification(g.noteConst.BROCHURE_PROGRESS_OK,a.update,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)end
function removeNote(a)removeNotification(g.noteConst.HERO_ADD_BROCHURE_OK,a)removeNotification(g.noteConst.HERO_REMOVE_BROCHURE_OK,a)removeNotification(g.noteConst.HERO_TRANSFER_BROCHURE_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.BROCHURE_REINFORCE_OK,a)removeNotification(g.noteConst.BROCHURE_PROGRESS_OK,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end
_B(_M,"onHeroOnOK",4220,"update",826,"onBagChange",7633,"onAddItem",4723,"onRemoveItem",2309,"onTransferItem",703)
function regSlot(a,b)a.jsonUI=b a.jsonUI:addEvent(a:createEventTable())a.jsonUI:addTouchBeginSoundMap(a:createTabSound())for c=1,SLOT_NUM do local d=string.format("slot%s",c)a[d]=a:createSlot(string.format("Image_brochure_slot%s",c),string.format("Image_brochure_slot%s_red",c),string.format("Image_brochure_slot%s_bg",c))end local e=a.jsonUI:getUIByName"Panel_brochure"if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_117)==false then e:setVisible(false)else e:setVisible(true)end end
function createSlot(a,b,c,d)local e=a.jsonUI:getUIByName(b)local f=a.jsonUI:getUIByName(c)local g=a.jsonUI:getUIByName(d)local h=HeroBrochureSlot:new()h:regUi(e,f,g)return h end
function createEventTable(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_brochure_slot%s",c)b[d]=function()a:onTouchSlot(c)end end return b end
function createTabSound(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_brochure_slot%s",c)b[d]=57 end return b end
_B(_M,"checkSlots",1473)
function checkSlot(a,b)local c=a:getSlot(b)c:update()local d=FormationUtil:isHaveBetterBrochure(a.currentPosition,b)local e=g.mainData.heroFormationData:getBrochureInfo(a.currentPosition)local f=e:getItem(b)c:showUiPoint(d)end
function setCurrentPosition(a,b)if a.currentPosition==b then return end a:slotClear()a.currentPosition=b local c=g.mainData.heroFormationData.position[b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(c)local d=g.mainData.heroFormationData:getBrochureInfo(a.currentPosition)for e=1,SLOT_NUM do local f=d:getItem(e)if f then a:slotAddItem(e,f)end a:checkSlot(e)end end end
_B(_M,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1853)
function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_117,true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]if c==nil then g.alertSuspend:showAlert(lang"hero_formation_alert_1")return end local d=g.mainData.heroFormationData:getBrochureInfo(a.currentPosition)local e=d:getItem(b)if e then local f=g.mainData.heroFormationData:getAllBrochures()g.moduleManager.open(g.panelNameConst.brochureExtMainPanel,{item=e,type=1,itemList=f})else local h,i=FormationUtil:getToFitBrochure(a.currentPosition,b)if#h>0 or#i>0 then local j={}j.formationPos=a.currentPosition j.pos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst.brochureSelectPanel,j)else local k=g.databaseManager.currentConfigReader:getConfig().brochure_guide[b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})end end end end)
_R("game/modules/heroFormation/component/HeroChooseItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
heroInfo=nil
onButtonCallback=nil
type=nil
pos=nil
_B(_M,"ctor",3231,"init",7797,"createEventTable",4199,"createTabSound",2276,"onTouchIcon",3562,"addAwakeLevelStar",5600)
function setData(a,b)
a:clearData()
a.heroInfo=b[1]
local c=b[2]
local d=b[3]or 0
a.item=BaseHeroIcon:new()
a.item:setHeroInfo(b[1])
a.item:showNewTip()
a.image_frame:addChild(a.item)
a.label_name:setText(a.heroInfo:getNameWitheEvolveLevel())
a.label_level:setText("LV."..a.heroInfo["level"])
local e,f,h=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())
a.label_name:setColor(ccc3(e,f,h))
if(c>0)then
a.lable_des:setText(string.format(lang("heroFormation_7"),c))
else
a.lable_des:setText(" ")
end
if d>0 then
a.label_aura:setText(string.format(lang("translate_2864"),d))
else
a.label_aura:setText(" ")
end
if c>0 and d<=0 then
a.lable_des:setPosition(a.des_pos)
end
if d>0 and c<=0 then
a.label_aura:setPosition(a.des_pos)
end
if d>0 and c>0 then
a.lable_des:setPosition(a.des_pos)
a.label_aura:setPosition(a.aura_pos)
end
if(a.heroInfo["quality"]>=5)then
a.label_upgrade_level:setVisible(true)
if a.heroInfo:isUpIronGold()then
a.label_upgrade_level:setText(string.format(lang("translate_4555"),a.heroInfo["ironGold_rank"]))
elseif a.heroInfo:isUpGildGold()then
a.label_upgrade_level:setText(string.format(lang("translate_4246"),a.heroInfo["gildGold_rank"]))
elseif a.heroInfo:isUpTrayGold()then
a.label_upgrade_level:setText(string.format(lang("translate_3726"),a.heroInfo["trayGold_rank"]))
elseif a.heroInfo:isUpColorGold()then
a.label_upgrade_level:setText(string.format(lang("translate_3131"),a.heroInfo["colorGold_rank"]))
elseif a.heroInfo:isUpPurpleGold()then
a.label_upgrade_level:setText(string.format(lang("translate_2702"),a.heroInfo["purpleGold_rank"]))
elseif a.heroInfo:isUpDarkGold()then
a.label_upgrade_level:setText(string.format(lang("translate_2303"),a.heroInfo["darkGold_rank"]))
elseif a.heroInfo:isUpGold()then
a.label_upgrade_level:setText(string.format(lang("translate_1726"),a.heroInfo["gold_rank"]))
else
local i=lang("translate_1577")
if(a.heroInfo["quality"]==5)then
i=lang("translate_863")
elseif(a.heroInfo["quality"]==6)then
i=lang("translate_864")
end
a.label_upgrade_level:setText(string.format(i,a.heroInfo["upgrade_level"]))
end
else
a.label_upgrade_level:setVisible(false)
end
a:addAwakeLevelStar()
end
_B(_M,"clearData",2584,"createInstance",239,"dispose",1275,"getInBtn",54) end)
_A("game/modules/heroFormation/component/HeroConditionUnionCell","game/modules/heroFormation/component/HeroAuraDetailCell")
_R("game/modules/heroFormation/component/HeroEvaluateItem",function(...) module(...,_SU"BaseListViewCell",_PS)
HeroProxy=_RM"hero.HeroProxy"
HeroIcon=_RS"heroIcon.BaseHeroIcon"
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(470,120))
a:init()
end
function init(a)
local b=g.baseJsonUI:new("UI_heroDetail_evaluateItem")
a:addChild(b)
a.image_icon_re=b:getUIByName("Image_icon_re")
a.label_name=b:getUIByName("Label_name")
a.label_evaluate=b:getUIByName("Label_evaluate")
a.label_zan=b:getUIByName("Label_zan")
a.panle_icon=b:getUIByName("Panel_icon")
a.label_chaping=b:getUIByName("Label_chaping")
b:addEvent(a:createEventTable())
end
function createEventTable(a)
local b={}
b["Button_zan"]=function()a:onButtonZan()end
b["Button_chaping"]=function()a:onButtonChaping()end
return b
end
function updateZan(a)
g.alertSuspend:showAlert(lang("heroFormation_8"))
AudioEngine.playEffectByID(422)
a.data["praise"]=a.data["praise"]+1
a.label_zan:setText(a.data["praise"])
a.praiseEids[a.data["eid"]]=true
end
function onButtonZan(a)
if(a.praiseEids[a.data["eid"]])then
g.alertSuspend:showAlert(lang("heroFormation_9"))
return
end
HeroProxy:ins():sendEvaluatePraise(a.data["eid"],function()a:updateZan()end)
end
function updateChaping(a)
AudioEngine.playEffectByID(422)
a.data["negative"]=a.data["negative"]+1
a.label_chaping:setText(a.data["negative"])
a.negativeEids[a.data["eid"]]=true
end
function onButtonChaping(a)
if(a.negativeEids[a.data["eid"]])then
g.alertSuspend:showAlert(lang("heroFormation_10"))
return
end
HeroProxy:ins():sendEvaluateNegative(a.data["eid"],function()a:updateChaping()end)
end
function setData(a,b)
a.data=b
a.label_name:setText(a.data["va_message"]["sender_uname"])
a.label_evaluate:setText(a.data["va_message"]["message"])
a.label_zan:setText(a.data["praise"])
a.label_chaping:setText(a.data["negative"]or 0)
a.image_icon_re:setVisible(a.data["is_hot"]or false)
if(a.icon)then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
a.icon=HeroIcon:new()
a.icon:setHtid(a.data["va_message"]["sender_utid"],80)
a.panle_icon:addChild(a.icon)
a.label_name:setText(a.data["va_message"]["sender_uname"])
local c,d,e=g.qualityColourConst.getColourByQualityId(a.icon.record["init_quality"])
a.label_name:setColor(ccc3(c,d,e))
end end)
_R("game/modules/heroFormation/component/HeroEvaluateUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
HeroProxy=_RM"hero.HeroProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroEvaluateItem=_RM"heroFormation.component.HeroEvaluateItem"
function ctor(a,b,...)
super.ctor(a,b)
a.proxy=HeroProxy:ins()
local c=g.databaseManager.currentConfigReader:getConfig()
a.evaluate_lv_limit=c["evaluate_lv_limit"]
a.evaluate_num_limit=c["evaluate_num_limit"]
a:regNote()
a:initLayout()
end
function dataReady(a,b)
a.ret=b
a.count=b["count"]
local c=b["hotEvaluate"]
local d=b["otherEvaluate"]
local e={}
for f,g in ipairs(c)do
g["is_hot"]=true
table.insert(e,g)
end
for h,i in ipairs(d)do
table.insert(e,i)
end
a.listView:resetData(e)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_evaluate")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:getUIByName("Button_evaluate"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_evaluate"),nil,120,0,1,470)
a.listView:regCellCreater(a.cellCreater,a)
end
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("HeroEvaluateItem")
if d==nil then
d=HeroEvaluateItem:new()
d:setCellType("HeroEvaluateItem")
d.praiseEids=a.ret["praiseEids"]
d.negativeEids=a.ret["negativeEids"]
end
return d
end
function createEventTable(a)
local b={}
b["Button_evaluate"]=function()a:onButtonEvaluate()end
return b
end
_B(_M,"createTabSound",1320)
function onButtonEvaluate(a)
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
if(g.mainData.userdata.level<a.evaluate_lv_limit)then
g.alertSuspend:showAlert(string.format(lang("heroFormation_11"),a.evaluate_lv_limit))
return
end
if(a.ret["count"]>=a.evaluate_num_limit)then
g.alertSuspend:showAlert(lang("heroFormation_12"))
return
end
local b=function(b)
table.insert(a.ret["otherEvaluate"],1,b)
a.ret["count"]=a.ret["count"]+1
a:dataReady(a.ret)
AudioEngine.playEffectByID(479)
end
g.moduleManager.open(g.panelNameConst.heroEvaluateInput,{htid=a.heroInfo["htid"],callback=b})
end
_B(_M,"regNote",2,"removeNote",2)
function setHeroInfo(a,b)
a.heroInfo=b
a.proxy:sendGetHeroEvaluate(b["htid"],function(b)b["praiseEids"]=toarray(b["praiseEids"])
b["negativeEids"]=toarray(b["negativeEids"])
a:dataReady(b)end)
end
_B(_M,"update",705)
function checkHeroAvailable(a,b)return not b["isProtagonist"]and(b["quality"]>=5)end
function dispose(a)
a.heroDetailPanel=nil
a:removeNote()
a.panel:removeFromParentAndCleanup(true)
end end)
_R("game/modules/heroFormation/component/HeroFormationDetailAuraItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_hero_aura")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setHeroInfo(a,b,c)
a.heroInfo=b
a.parent=c
local d=b:getAuraInfo()
for e,f in ipairs(b["record"]["aura_id"])do
local h=g.databaseManager.heroAuraReader:getRowById(f)
local i=a.panel:getUIByName("Label_aura"..e)
i:setText(h["name"])
local j=false
local k=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
local l=ccc3(g.colorConst.getRGB(g.colorConst.color_a1938a))
for m,n in ipairs(d)do
if f==n then
j=true
break
end
end
if j then
i:setColor(k)
else
i:setColor(l)
end
end
end
function createTabSound(a)
local b={}
b["Panel_aura"]=58
return b
end
function createEventTable(a)
local b={}
b["Panel_aura"]=function()
if a.parent then
a.parent:onTouchAuraPanel()
end
end
return b
end
_B(_M,"update",2) end)
_R("game/modules/heroFormation/component/HeroGodArmSlot",function(...) module(...,_SM"heroFormation.component.HeroArmSlot",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
_big_item_icon=nil
function addArm(a,b)
super.addArm(a,b)
a.label_des:setVisible(false)
a.bg:setVisible(false)
end
function removeArm(a)
super.removeArm(a)
a.label_des:setVisible(true)
a.bg:setVisible(true)
if a._big_item_icon then
a._big_item_icon:dispose()
a._big_item_icon:removeFromParentAndCleanup(true)
end
a._big_item_icon=nil
end
function regLableDes(a,b)a.label_des=b end
function regBg(a,b)a.bg=b end
function _createIcon(a,b)
local c=ArmIcon:new()
c:addLabelName()
c.labelName:setPosition(ccp(40,-24))
c.iconQuality:setVisible(false)
c:setItemInfo(b,80)
c.icon:setVisible(false)
a._big_item_icon=BaseItemBigIcon:new()
a._big_item_icon:setItemInfo(b)
a._big_item_icon:setScale(0.5)
local d=a._ui:getSize()
a._big_item_icon:setPosition(ccp(d.width*0.5,d.height*0.5))
a._big_item_icon:playFloat()
a._ui:addChild(a._big_item_icon,2)
return c
end end)
_R("game/modules/heroFormation/component/HeroGuideUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroFragmentGuideCell=_RU"itemsTipsUI.soul.components.HeroFragmentGuideCell"
copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
LinkDto=_RS"link.LinkDto"
_data=nil
strongh_link_map=nil
_B(_M,"ctor",2800,"initLayout",6053)
function regNote(a)
regNotification(g.noteConst.BAG_GUIDE_CLOSE,a.onNote,a)
regNotification(g.noteConst.COPY_NUM_CHANGE,a.onCopyNumChange,a)
end
function removeNote(a)
removeNotification(g.noteConst.BAG_GUIDE_CLOSE,a)
removeNotification(g.noteConst.COPY_NUM_CHANGE,a)
end
function onNote(a)
if(a.heroDetailPanel)then
a.heroDetailPanel:removeHeroSound()
end
end
function onCopyNumChange(a,b)
local c=b["data"]["copyId"]
if(a.strongh_link_map[c])then
if a._listViewAdapter then
a._listViewAdapter:resetData(a:checkStronghLink(a._data))
end
end
end
function setHeroInfo(a,b)
a._data=b["record"]
a:checkCopyData(a._data,function()
if a._listViewAdapter then
a._listViewAdapter:resetData(a:checkStronghLink(a._data))
end
end)
a.strongh_link_map={}
for c,d in ipairs(a._data.strongh_link)do
a.strongh_link_map[d]=true
end
end
_B(_M,"update",705)
function checkHeroAvailable(a,b)return not b["isProtagonist"]end
_B(_M,"cellCreater",5082,"checkCopyData",6458,"checkStronghLink",7198,"sortCopy",7014)
function dispose(a)
a.heroDetailPanel=nil
a:removeNote()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
a.panel:removeFromParentAndCleanup(true)
end end)
_R("game/modules/heroFormation/component/HeroJobSkillSlot",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
JobSkillIconEffect=_RM"job.component.JobSkillIconEffect"
_ui=nil
_icon=nil
_ui_point=nil
isPointVisible=nil
_B(_M,"ctor",950,"regUi",3421,"showUiPoint",1596)
function update(a)if a._icon then end end
_B(_M,"updateToRed",1789)
function _createIcon(a,b)
local c=80
local d=JobSkillIconEffect:new()
d:setDbInfo(b.dbItem,true)
local e=d:getSize()
d:changeSize(CCSize(e.width*0.3,e.height*0.3))
d.icon:setAnchorPoint(ccp(0,0))
UIEffectUtil:playArmature("jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)
a:addLabelName(d,b)
return d
end
_B(_M,"addItem",4783)
function addLabelName(a,b,c)
local d=Label:create()
d:setFontSize(20)
d:setAnchorPoint(CCPoint(0.5,0))
d:setPosition(ccp(40,-18))
g.util.addLabelStrokeHex(d,"000000")
b:addChild(d)
local e,f,h=g.qualityColourConst.getColourByQualityId(c["dbItem"]["quality"])
d:setColor(ccc3(e,f,h))
local i=c["dbItem"]["jobSkill_name"]
if c.reinforce_level>1 then
i=string.format("%s Lv%s",i,c.reinforce_level)
end
d:setText(i)
end
_B(_M,"removeItem",3598,"getUI",75) end)
_R("game/modules/heroFormation/component/HeroJobSkillSlotGroup",function(...) module(...,seeall"lib.Class",_PS)FormationUtil=_RM"heroFormation.FormationUtil"HeroJobSkillSlot=_RM"heroFormation.component.HeroJobSkillSlot"SLOT_NUM=1 currentPosition=nil jsonUI=nil updateCallback=nil
_B(_M,"ctor",983,"dispose",990)
function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.HERO_ADD_JOB_SKILL_OK,a.onAddItem,a)regNotification(g.noteConst.HERO_REMOVE_JOB_SKILL_OK,a.onRemoveItem,a)regNotification(g.noteConst.JOB_SKILL_REINFORCE_OK,a.update,a)regNotification(g.noteConst.JOB_SKILL_PROGRESS_OK,a.update,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)end
function removeNote(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_ADD_JOB_SKILL_OK,a)removeNotification(g.noteConst.HERO_REMOVE_JOB_SKILL_OK,a)removeNotification(g.noteConst.JOB_SKILL_REINFORCE_OK,a)removeNotification(g.noteConst.JOB_SKILL_PROGRESS_OK,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end
_B(_M,"onHeroOnOK",4220,"update",826,"onBagChange",7633,"onAddItem",5073,"onRemoveItem",2996,"onTransferItem",703)
function regSlot(a,b)a.jsonUI=b a.jsonUI:addEvent(a:createEventTable())a.jsonUI:addTouchBeginSoundMap(a:createTabSound())for c=1,SLOT_NUM do local d=string.format("slot%s",c)a[d]=a:createSlot(string.format("Image_jobskill_slot%s",c),string.format("Image_jobskill_slot%s_red",c),string.format("Image_jobskill_slot%s_bg",c))end local e=a.jsonUI:getUIByName"Panel_jobskill"if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163)==false then e:setVisible(false)else e:setVisible(true)end end
function createSlot(a,b,c,d)local e=a.jsonUI:getUIByName(b)local f=a.jsonUI:getUIByName(c)local g=a.jsonUI:getUIByName(d)local h=HeroJobSkillSlot:new()h:regUi(e,f,g)return h end
function createEventTable(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_jobskill_slot%s",c)b[d]=function()a:onTouchSlot(c)end end return b end
function createTabSound(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_jobskill_slot%s",c)b[d]=57 end return b end
_B(_M,"checkSlots",1473)
function checkSlot(a,b)local c=a:getSlot(b)c:update()local d=FormationUtil:isHaveBetterJobSkill(a.currentPosition)local e=g.mainData.heroFormationData:getJobSkillInfo(a.currentPosition)local f=e:getItem()c:showUiPoint(d)end
function setCurrentPosition(a,b)if a.currentPosition==b then return end a:slotClear()a.currentPosition=b local c=g.mainData.heroFormationData.position[b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(c)local d=g.mainData.heroFormationData:getJobSkillInfo(a.currentPosition)for e=1,SLOT_NUM do local f=d:getItem(e)if f then a:slotAddItem(e,f)end a:checkSlot(e)end end end
_B(_M,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1853)
function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163,true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]if c==nil then g.alertSuspend:showAlert(lang"hero_formation_alert_1")return end local d=g.mainData.heroFormationData:getJobSkillInfo(a.currentPosition)local e=d:getItem(b)if e then local f=g.mainData.heroFormationData:getAllJobSkills()g.moduleManager.open(g.panelNameConst.jobSkillPanel,{item=e,type=1,itemList=f})else local h,i=FormationUtil:getToFitJobSkill(a.currentPosition)if#h>0 or#i>0 then local j={}j.formationPos=a.currentPosition j.pos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst.jobSkillSelectPanel,j)else local k=1850001 g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})end end end end)
_R("game/modules/heroFormation/component/HeroLvUpItemIcon",function(...) module(...,seeall("game.struct.itemIcon.BaseItemIcon"),_PS)
function updateNums(a,b)
a.lblIconNum:setText(b)
if(b>0)then
a:setOpacity(255)
else
a:setOpacity(150)
end
end end)
_R("game/modules/heroFormation/component/HeroLvUpUIAdapter",function(...) module(...,seeall"lib.Class",_PS)BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"HeroProxy=_RM"hero.HeroProxy"AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"UIEffectUtil=require"ui.UIEffectUtil"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"itemList=nil isBtnAvailable=nil
_B(_M,"ctor",4427,"initLayout",8247,"regNote",3455,"removeNote",2378,"onBagChange",5958,"playEffect",1859,"update",2464,"setHeroInfo",2156,"updateValue",8220,"getProgressExpMap",3965,"initItem",7543,"createEventTable",7007,"createTabSound",4995,"onTouchSlot",4017,"onButtonLvUp",4718,"onLvUp",7196,"checkHeroLevelUpRequest",5939)
function checkHeroAvailable(a,b)return not b.isProtagonist end
_B(_M,"dispose",3980,"regGuide",634)
function getGuideName(a)return"HeroLvUpUIAdapter"end
_B(_M,"guideProcess",7537,"guideClear",108)
if not _patchedRecheck4LoadRes_scripts_game_modules_heroFormation_component_HeroLvUpUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_heroFormation_component_HeroLvUpUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_bao"end end end)
_R("game/modules/heroFormation/component/HeroPetArmSlot",function(...) module(...,_SM"heroFormation.component.HeroArmSlot",_PS)
function addArm(a,b)super.addArm(a,b)end
function removeArm(a)super.removeArm(a)end
function regLableAwake(a,b)a.label_awake=b end
function regBg(a,b)a.bg=b end
function _createIcon(a,b)
local c=ArmIcon:new()
c:addLabelName()
c.labelName:setPosition(ccp(40,-24))
c:setItemInfo(b,80)
c:addLevel()
if(ArmConst.isPet(b["type"]))then
if(b["dbItem"]["quality"]==6)then
UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==7)then
UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==8)then
UIEffectUtil:playArmature("anjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==9)then
UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
armature_tubiao=UIEffectUtil:playArmature("touxiangkuangTX_WJmohua",nil,ccp(40,40),0,c,1,nil,nil,0.85)
elseif(b["dbItem"]["quality"]==10)then
UIEffectUtil:playArmature("caijinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("caijinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==11)then
UIEffectUtil:playArmature("panjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("panjinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==12)then
UIEffectUtil:playArmature("liujinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("liujinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
else
UIEffectUtil:playArmature("zhenbaoTX",nil,ccp(40,40),0,c)
end
end
if b.route and b.route>0 then
local d
if b["type"]==5 then
d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,ArmPurpleGoldConst["ICON_MA_ROUTE_"..b.route])
elseif b["type"]==6 then
d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,ArmPurpleGoldConst["ICON_YIN_ROUTE_"..b.route])
else
d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,ArmPurpleGoldConst["ICON_ROUTE_"..b.route])
end
local e=ImageView:create()
e:setAnchorPoint(ccp(0.5,0.5))
e:setPosition(ccp(70,70))
e:loadTexture(d)
e:setScale(0.8)
c:addChild(e,2)
end
return c
end end)
_R("game/modules/heroFormation/component/HeroProgressHeroSlot",function(...) module(...,_SU"BaseSlotAdapter",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function _createIcon(a)
local b=BaseHeroIcon:new()
b:setHtid(a._data,80)
return b
end
_B(_M,"setIconOpacity",3116) end)
_R("game/modules/heroFormation/component/HeroProgressItemSlot",function(...) module(...,_SU"BaseSlotAdapter",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
function _createIcon(a)
local b=BaseItemIcon:new()
b:setTemplateId(a._data,80)
return b
end
_B(_M,"setIconOpacity",3116) end)
_R("game/modules/heroFormation/component/HeroProgressOkPanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
DialogTyper=_RU"LabelTyperDecorate"
LihuiSprite=_RU"lihui.LihuiSprite"
heroInfo=nil
FrameRate=60
jinjiechenggong_xuanwoTX_1="heroProgress/jinjiechenggong_xuanwoTX_1"
jinjiechenggong_xuanwoTX_2="heroProgress/jinjiechenggong_xuanwoTX_2"
baowuhuodeTX_up="heroProgress/baowuhuodeTX_up"
baowuhuodeTX_down="heroProgress/baowuhuodeTX_down"
jinjiechenggong_guangTX="heroProgress/jinjiechenggong_guangTX"
jinjiechenggong_hengfuguangTX_1="heroProgress/jinjiechenggong_hengfuguangTX_1"
jinjiechenggong_hengfuguangTX_2="heroProgress/jinjiechenggong_hengfuguangTX_2"
tianfujiesuoTX="heroProgress/tianfujiesuoTX"
function ctor(a,b,c)
super.ctor(a)
a:parseArgs(c)
a:loadRes()
a:initLayout()
a:updateValue()
a:playEffect()
a:playAction()
a:playAction12()
if(a.heroInfo and a.heroInfo["record"]["lh_id"])then
a:addLihuiSprite()
a.image_shadow:stopAllActions()
a.image_shadow:setVisible(false)
else
a:addArmatureFirst()
a:addArmature()
a:addArmatureShadow()
end
a:addSound()
g.guideManager:register(a)
end
function parseArgs(a,b)a.heroInfo=b end
function loadRes(a)
g.assetManager:loadRes(tianfujiesuoTX)
g.assetManager:loadRes(jinjiechenggong_xuanwoTX_1)
g.assetManager:loadRes(jinjiechenggong_xuanwoTX_2)
g.assetManager:loadRes(baowuhuodeTX_up)
g.assetManager:loadRes(baowuhuodeTX_down)
g.assetManager:loadRes(jinjiechenggong_guangTX)
g.assetManager:loadRes(jinjiechenggong_hengfuguangTX_1)
g.assetManager:loadRes(jinjiechenggong_hengfuguangTX_2)
end
function removeRes(a)
g.assetManager:removeRes(tianfujiesuoTX)
g.assetManager:removeRes(jinjiechenggong_xuanwoTX_1)
g.assetManager:removeRes(jinjiechenggong_xuanwoTX_2)
g.assetManager:removeRes(baowuhuodeTX_up)
g.assetManager:removeRes(baowuhuodeTX_down)
g.assetManager:removeRes(jinjiechenggong_guangTX)
g.assetManager:removeRes(jinjiechenggong_hengfuguangTX_1)
g.assetManager:removeRes(jinjiechenggong_hengfuguangTX_2)
end
_B(_M,"dispose",996)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_progressItem")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.labelName2=a.panel:getUIByName("Label_name2")
g.util.addLabelStrokeHex(a.labelName1,"000000")
g.util.addLabelStrokeHex(a.labelName2,"000000")
a.title=a.panel:getUIByName("Image_title")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_shadow=a.panel:getUIByName("Image_shadow")
a.label_unlock=a.panel:getUIByName("Label_unlock")
a.image_bg_des=a.panel:getUIByName("Image_bg_des")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.panel_up=a.panel:getUIByName("Panel_up")
a.panel_gift=a.panel:getUIByName("Panel_gift")
a.panel_skill=a.panel:getUIByName("Panel_skill")
g.util.addLabelStrokeHex(a.label_unlock,"5c3320")
a._dialogLbl=DialogTyper:new()
a._dialogLbl:regLabel(a.label_des)
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))
end
a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")
a.panel_attr3=a.panel:getUIByName("Panel_attr3")
a.panel_attr4=a.panel:getUIByName("Panel_attr4")
a.panel_add=a.panel:getUIByName("Panel_add")
end
function updateValue(a)
local b=a.upLevel or 1
local c,d,e=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())
a.labelName1:setColor(ccc3(c,d,e))
a.labelName2:setColor(ccc3(c,d,e))
a.labelName1:setText(a.heroInfo:getNameWitheEvolveLevel())
a.labelName2:setText(string.format("%s%s",a.heroInfo:getName(),"+"..(a.heroInfo["evolve_level"]+b)))
local f=a.heroInfo:getNextGift()
if(f)then
a.haveGift=true
local h=g.databaseManager.herogiftReader:getRowById(f)
a.label_unlock:setText(h["name"])
a.label_des:setText(" ")
a.des=h["des"]or"des"
else
a.panel_gift:setVisible(false)
end
local i=a.heroInfo
local j=i:getProgressId()
if(j>0)then
a.progress_record=g.databaseManager.heroProgressReader:getRowById(j)
end
local k=i:getShowBaseAttr()
local l=nil
if(a.progress_record and a.progress_record["progress_new_hero_id"])then
l=g.databaseManager.heroReader:getRowById(a.progress_record["progress_new_hero_id"])
end
a.attr_add={}
for m=1,4 do
local n=a[string.format("label_attrName%s",m)]
local o=a[string.format("label_attrBefore%s",m)]
local p=a[string.format("label_attrAfter%s",m)]
local q=a[string.format("label_num%s",m)]
local r=k[m]
local s=g.databaseManager.affixReader:getName(r)
local t=a.AttrCalculateUtil:getAttr(i,r)
local u=0
if(l)then
u=i:getAttr_newHero(r,l)
else
u=t+(i["record"]["progress_attrs_map"][r]or 0)*b
end
n:setText(s)
o:setText(t)
p:setText(u)
q:setText(0)
a.attr_add[m]=u-t
end
end
function _creatArmture(a)
local b=a.heroInfo:getMotionId()
local c={type=g.modelConst.MT_NPC,motion_id=b,npcData={},is_scale=a.heroInfo["record"]["is_scale"]}
local d=g.actionDisplayManager:creatActionSprite(c)
d:setAnchorPointToBodyPoint()
return d
end
function _creatImage(a)
local b=ImageView:create()
local c=a.heroInfo.record["all_pic"]
local d=string.format("%s%s.png",g.resPathConst.GameImage,c)
b:loadTexture(d)
return b
end
function addLihuiSprite(a)
local b=LihuiSprite:new()
b:setId(a.heroInfo:getLihuiId())
a.panel_hero:addChild(b)
b:setPosition(ccp(160,50))
b:setAnchorPoint(ccp(0.5,0.5))
b:setScale(0.75)
local c=function()
b:setVisible(false)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
b:runAction(CCSequence:create(d))
local e=LihuiSprite:new()
e:setId(a.heroInfo:getLihuiId())
a.panel_hero:addChild(e)
e:setPosition(ccp(160,50))
e:setAnchorPoint(ccp(0.5,0.5))
e:setScale(0.8)
a.armature=e
e:setVisible(false)
local f=CCArray:create()
f:addObject(CCDelayTime:create(62/60))
f:addObject(CCCallFunc:create(function()e:setVisible(true)end))
f:addObject(CCDelayTime:create(8/60))
f:addObject(CCScaleTo:create(3/60,1.5))
f:addObject(CCScaleTo:create(45/60,2.5))
f:addObject(CCMoveTo:create(4/60,ccp(160,150)))
f:addObject(CCScaleTo:create(4/60,0.75))
e:runAction(CCSequence:create(f))
end
function addArmatureFirst(a)
local b=a:_creatArmture()
a.armature=b
b:setPosition(ccp(160,120))
b:setScale(1.15)
a.panel_hero:addNode(b)
local c=function()
b:setVisible(false)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
b:runAction(CCSequence:create(d))
end
function addArmatureShadow(a)
local b=a:_creatImage()
b:setPosition(ccp(160,120))
b:setOpacity(255*0.6)
a.panel_hero:addChild(b)
b:setVisible(false)
local c=function()
b:setVisible(true)
b:setScale(0.52)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
d:addObject(CCDelayTime:create(10/60))
d:addObject(CCScaleTo:create(2/60,1.26))
d:addObject(CCScaleTo:create(41/60,2.3))
d:addObject(CCSpawn:createWithTwoActions(CCFadeOut:create(4/60),CCScaleTo:create(4/60,3)))
b:runAction(CCSequence:create(d))
end
function addArmature(a)
local b=a:_creatImage()
b:setPosition(ccp(160,120))
a.panel_hero:addChild(b)
b:setVisible(false)
local c=function()
b:setVisible(true)
b:setScale(0.52)
end
local d=function()
b:setVisible(false)
a.armature:setVisible(true)
end
local e=CCArray:create()
e:addObject(CCDelayTime:create(62/60))
e:addObject(CCCallFunc:create(c))
e:addObject(CCScaleTo:create(3/60,1))
e:addObject(CCScaleTo:create(43/60,1.3))
e:addObject(CCScaleTo:create(4/60,0.52))
e:addObject(CCCallFunc:create(d))
b:runAction(CCSequence:create(e))
end
_B(_M,"onPlayVictoryFinish",2341)
function addSound(a)
AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_PROGRESS)
UIEffectUtil:delayDoCallback(a.panel,134,function()AudioEngine.playEffectByID(6)end)
end
function playEffect(a)
AudioEngine.playEffectByID(10)
UIEffectUtil:playArmatureOnce("jinjiechenggong_xuanwoTX_1",nil,ccp(g.config.fixSize.width/2,768/2),1,a.panel,1)
UIEffectUtil:playArmatureOnce("jinjiechenggong_xuanwoTX_2",nil,ccp(g.config.fixSize.width/2-402,768/2-356),1,a.panel_hero,-1)
UIEffectUtil:playArmatureOnce("baowuhuodeTX_up",nil,ccp(160,20),62,a.panel_up)
UIEffectUtil:playArmatureOnce("baowuhuodeTX_down",nil,ccp(160,50),126,a.panel_up)
UIEffectUtil:playArmature("jinjiechenggong_guangTX",nil,ccp(160,100),113,a.panel_hero)
UIEffectUtil:playArmatureOnce("jinjiechenggong_hengfuguangTX_1",nil,ccp(0,0),140,a.title)
local b=UIEffectUtil:playArmatureOnce("jinjiechenggong_hengfuguangTX_2",nil,ccp(0,0),140,a.title,-100)
b:setScale(1.4)
local c=function()
UIEffectUtil:playArmature("tianfujiesuoTX","tianfujiesuoTX_changtai",ccp(167,90),0,a.panel_gift)
end
local d=function()
if(a.haveGift)then
AudioEngine.playEffectByID(411)
end
end
UIEffectUtil:playArmatureOnce("tianfujiesuoTX","tianfujiesuoTX_dongtai",ccp(167,90),241,a.panel_gift,nil,c,d)
end
function playAction(a)
UIEffectUtil:playScaleToAndFadeIn(a.title,134,143,2.7)
UIEffectUtil:playFadeIn(a.image_shadow,122,125)
if(a.haveGift)then
UIEffectUtil:playFadeIn(a.image_bg_des,316,321)
UIEffectUtil:playFadeIn(a.label_unlock,316,321)
local b=function()
a._dialogLbl:setText(a.des)
end
UIEffectUtil:delayDoCallback(a.label_des,321,b)
end
UIEffectUtil:playFadeIn(a.image_bg_attr,146,175,nil)
UIEffectUtil:playFadeIn(a.labelName1,160,166)
UIEffectUtil:playFadeIn(a.labelName2,160,166)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr1,175,182,-40,nil,function()AudioEngine.playEffectByID(413)end)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr2,180,187,-40)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr3,185,192,-40)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr4,190,197,-40)
a.panel_add:setVisible(false)
local c,d=a.panel_add:getPosition()
a.panel_add:setPosition(ccp(c,d-40))
if a.attr_add then
local e=function()
a.panel_add:setVisible(true)
end
local f=CCArray:create()
f:addObject(CCDelayTime:create(206/60))
f:addObject(CCCallFunc:create(e))
f:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(7/60),CCMoveBy:create(7/60,ccp(0,55))))
f:addObject(CCMoveBy:create(5/60,ccp(0,-22)))
f:addObject(CCMoveBy:create(3/60,ccp(0,7)))
f:addObject(CCCallFunc:create(function()a:playLabelRoll()end))
a.panel_add:runAction(CCSequence:create(f))
end
UIEffectUtil:delayDoCallback(a.panel,112,function()g.motionManager:shakeScreen(a.panel:getParent(),2,1,2/60,1,nil)end)
end
function playLabelRoll(a)
for b=1,4 do
if(a.attr_add and a.attr_add[b])then
local c=a["label_num"..b]
local d={["label"]=c,["startNumber"]=0,["endNumber"]=a.attr_add[b],["motionTime"]=0.5
,["motionSection"]=10,["maxScale"]=1.3}
g.numberUtil:numberMotion(d)
end
end
end
function playAction12(a)
local b=CCArray:create()
local c=0
if a.attr_add then
c=391
else
c=260
end
b:addObject(CCDelayTime:create(c/FrameRate))
local d=function()
a:setBlackBg(true)
a:setOutSideClose(true)
end
b:addObject(CCCallFunc:create(d))
a:runAction(CCSequence:create(b))
end
function getName(a)return g.panelNameConst.heroProgressOk end
function close(a)
if g.guideManager:getCurStepName()=="HeroProgressOkPanel"then
g.guideManager:nextStep(a._guideDto)
g.moduleManager.close(g.panelNameConst.formationHeroDetail)
g.moduleManager.open(g.sceneNameConst.mainScene)
end
super.close(a)
end
function clear(a)
g.numberUtil:killAllMotions()
a:playFcTip()
a._dialogLbl:dispose()
if a.armature.class_name=="LihuiSprite"then
a.armature:dispose()
end
a.heroInfo=nil
g.guideManager:unregister(a)
end
function playFcTip(a)a.FormationTipUtil:showFcTip()end
function getGuideName(a)return"HeroProgressOkPanel"end
_B(_M,"guideProcess",556,"guideClear",108) end)
_R("game/modules/heroFormation/component/HeroProgressUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
HeroProgressHeroSlot=_RM"heroFormation.component.HeroProgressHeroSlot"
HeroProxy=_RM"hero.HeroProxy"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
progress_record=nil
isProtagonist=nil
label_waste_x=nil
label_waste_y=nil
_B(_M,"ctor",2200)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_progress")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_level1=a.panel:getUIByName("Label_levelBefore")
a.label_level2=a.panel:getUIByName("Label_levelAfter")
a.label_name1=a.panel:getUIByName("Label_name1")
a.label_num1=a.panel:getUIByName("Label_num1")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_num2=a.panel:getUIByName("Label_num2")
a.label_name3=a.panel:getUIByName("Label_name3")
a.label_num3=a.panel:getUIByName("Label_num3")
a.label_des=a.panel:getUIByName("Label_full")
a.image_gift=a.panel:getUIByName("Image_giftUnlock")
a.label_cost=a.panel:getUIByName("Label_wasteValue")
a.label_waste=a.panel:getUIByName("Label_waste")
a.image_silver=a.panel:getUIByName("Image_silver")
a.panel_attr_after=a.panel:getUIByName("Panel_attr_after")
a.label_waste_x,a.label_waste_y=a.label_waste:getPosition()
a.image_plus1=a.panel:getUIByName("Image_plus1")
a.image_plus2=a.panel:getUIByName("Image_plus2")
a.image_plus3=a.panel:getUIByName("Image_plus3")
a.label_name1:setText(" ")
a.label_name2:setText(" ")
a.label_name3:setText(" ")
a.label_num1:setText(" ")
a.label_num2:setText(" ")
a.label_num3:setText(" ")
g.util.addLabelStrokeHex(a.label_waste,"5c3320")
g.util.addLabelStrokeHex(a.label_cost,"5c3320")
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attr%s",b)]=a.panel:getUIByName(string.format("Label_attr%s",b))
a[string.format("label_attrAdd%s",b)]=a.panel:getUIByName(string.format("Label_attrAdd%s",b))
end
a:initSlot()
a.button_progress=a.panel:getUIByName("Button_progress")
a.panel_herogift=a.panel:getUIByName("Panel_herogift")
a.label_herogift=a.panel:getUIByName("Label_herogift")
end
function createEventTable(a)
local b={}
b["Button_progress"]=function()g.guideManager:nextStep(a._guideDto);a:onButtonProgress()end
b["Image_frame1"]=function()a:onTouchSlot1()end
b["Image_frame2"]=function()a:onTouchSlot2()end
b["Image_frame3"]=function()a:onTouchSlot3()end
return b
end
function createTabSound(a)
local b={}
b["Button_progress"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_frame1"]=58
b["Image_frame2"]=58
b["Image_frame3"]=58
return b
end
_B(_M,"regNote",1430,"removeNote",841,"onBagChange",8423,"updateGift",7944,"onTouchSlot1",4991,"onTouchSlot2",6499,"onTouchSlot3",7366)
function showProgressOk(a)g.moduleManager.open(g.panelNameConst.heroProgressOk,a.heroInfo)end
_B(_M,"onButtonProgress",7081,"update",705)
function setHeroInfo(a,b)a.heroInfo=b a:updateValue()end
_B(_M,"updateValue",5206)
function updateValue_normal(a)
local b=a.heroInfo
local c=b:getProgressId()
a.progress_record=g.databaseManager.heroProgressReader:getRowById(c)
a.isProtagonist=b.isProtagonist
if(b.level<a.progress_record["require_hero_lv"])then
a.label_des:setVisible(true)
a.label_des:setText(string.format(lang("heroFormation_14"),a.progress_record["require_hero_lv"]))
a.label_des:setColor(ccc3(0xdc,0x37,0x37))
elseif a.progress_record["require_red_upgrade_level"]and(b["quality"]<6 or(b["upgrade_level"]<a.progress_record["require_red_upgrade_level"]))then
a.label_des:setVisible(true)
a.label_des:setText(string.format(lang("translate_1424"),a.progress_record["require_red_upgrade_level"]))
a.label_des:setColor(ccc3(0xdc,0x37,0x37))
elseif a.progress_record["require_gold_rank"]and(b["gold_rank"]<a.progress_record["require_gold_rank"])then
a.label_des:setVisible(true)
a.label_des:setText(string.format(lang("translate_2182"),a.progress_record["require_gold_rank"]))
a.label_des:setColor(ccc3(0xdc,0x37,0x37))
elseif a.progress_record["require_awake_rank"]and(b["awake_rank"]<a.progress_record["require_awake_rank"])then
a.label_des:setVisible(true)
a.label_des:setText(string.format(lang("translate_2183"),a.progress_record["require_awake_rank"]))
a.label_des:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_des:setVisible(false)
end
local d,e=a.progress_record["progress_item_cost"][1][1],a.progress_record["progress_item_cost"][1][2]
local f=a.progress_record["progress_hero_cost"][1]
a["slot_1"]:addContent(d)
a.label_name1:setText(" ")
local h=g.mainData.bagData:getNumByTempId(d)
a.label_num1:setText(string.format("%s/%s",h,e))
local i=h<e
a.image_plus1:setVisible(i)
a["slot_1"]:setIconOpacity(i)
if(i)then
a.label_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num1:setColor(ccc3(0xce,0xba,0xad))
end
if(f)then
a["slot_2"]._ui:setVisible(true)
a["slot_2"]:addContent(f[1])
a.label_name2:setText(" ")
local j=g.mainData.herosData:getProgressHeroNum(f[1])
a.label_num2:setText(string.format("%s/%s",j,f[2]))
local k=j<f[2]
a.image_plus2:setVisible(k)
a.label_num2:setVisible(true)
a["slot_2"]:setIconOpacity(k)
a["slot_2"]._ui:setVisible(true)
if(k)then
a.label_num2:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num2:setColor(ccc3(0xce,0xba,0xad))
end
else
a["slot_2"]._ui:setVisible(false)
a.image_plus2:setVisible(false)
a.label_num2:setVisible(false)
end
if(a.isProtagonist and a.progress_record["progress_item_cost"][2])then
local l,m=a.progress_record["progress_item_cost"][2][1],a.progress_record["progress_item_cost"][2][2]
a["slot_3"]._ui:setVisible(true)
a.image_plus3:setVisible(true)
a.label_num3:setVisible(true)
a["slot_3"]:addContent(l)
a.label_name3:setText(" ")
local n=g.mainData.bagData:getNumByTempId(l)
a.label_num3:setText(string.format("%s/%s",n,m))
local o=n<m
a.image_plus3:setVisible(o)
a["slot_3"]:setIconOpacity(o)
if(o)then
a.label_num3:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num3:setColor(ccc3(0xce,0xba,0xad))
end
elseif a.progress_record["progress_new_item_id"]and#a.progress_record["progress_new_item_id"]>0 then
local p,q=a.progress_record["progress_new_item_id"][1][1],a.progress_record["progress_new_item_id"][1][2]
a["slot_3"]._ui:setVisible(true)
a.image_plus3:setVisible(true)
a.label_num3:setVisible(true)
a["slot_3"]:addContent(p)
a.label_name3:setText(" ")
local r=g.mainData.bagData:getNumByTempId(p)
a.label_num3:setText(string.format("%s/%s",r,q))
local s=r<q
a.image_plus3:setVisible(s)
a["slot_3"]:setIconOpacity(s)
if(s)then
a.label_num3:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num3:setColor(ccc3(0xce,0xba,0xad))
end
else
a["slot_3"]._ui:setVisible(false)
a.image_plus3:setVisible(false)
a.label_num3:setVisible(false)
end
a.label_level1:setText(b["evolve_level"])
a.label_level2:setText(b["evolve_level"]+1)
local t=b:getShowBaseAttr()
local u=nil
if(a.progress_record["progress_new_hero_id"])then
u=g.databaseManager.heroReader:getRowById(a.progress_record["progress_new_hero_id"])
end
for v=1,4 do
local w=a[string.format("label_attrName%s",v)]
local x=a[string.format("label_attr%s",v)]
local y=a[string.format("label_attrAdd%s",v)]
local z=t[v]
local A=g.databaseManager.affixReader:getName(z)
local B=AttrCalculateUtil:getAttr(b,z)
local C=0
if(u)then
C=b:getAttr_newHero(z,u)
else
C=B+(b["record"]["progress_attrs_map"][z]or 0)
end
w:setText(A)
x:setText(B)
y:setText(C)
end
a:updateCopper(a.progress_record["progress_copper_cost"]or 0)
end
_B(_M,"updateCopper",6665,"updateValue_max",7682,"initSlot",7000,"checkHeroAvailable",102,"dispose",2543,"regGuide",634)
function getGuideName(a)return"HeroProgressUIAdapter"end
_B(_M,"guideProcess",7538,"guideClear",108) end)
_R("game/modules/heroFormation/component/HeroSlot",function(...) module(...,_SM"heroUnion.component.HeroSlot",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function setIndex(a,b)
a.index=b
a.openLevel=a:_getOpenLevel(b)
if(a:isOpen()==false)then
a:_addLock()
else
a:_addIconPlus()
end
end
function _getOpenLevel(a,b)return g.mainData.userdata.hero_position_map[b]end
function _addLock(a)
a.lock=HeroSlotLock:new()
a.lock:setOpenLevel(a.openLevel)
a._ui:addChild(a.lock)
end
function _createIcon(a,b)
local c=BaseHeroIcon:new()
c:setHeroInfo(b,100)
return c
end end)
_R("game/modules/heroFormation/component/HeroSoulJadeSlot",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
SoulJadeItemIcon=_RS"itemIcon.SoulJadeItemIcon"
_ui=nil
_icon=nil
_ui_point=nil
isPointVisible=nil
_B(_M,"ctor",950,"regUi",3421,"showUiPoint",1596,"update",5373,"updateToRed",1789)
function _createIcon(a,b)
local c=80
local d=SoulJadeItemIcon:new()
d:setItemInfo(b,c)
d.iconQuality:setVisible(false)
UIEffectUtil:playArmature("jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)
a:addLabelName(d,b)
return d
end
_B(_M,"addItem",4783,"addLabelName",7143,"removeItem",3598,"getUI",75) end)
_R("game/modules/heroFormation/component/HeroSoulJadeSlotGroup",function(...) module(...,seeall"lib.Class",_PS)FormationUtil=_RM"heroFormation.FormationUtil"HunYuSlot=_RM"heroFormation.component.HeroSoulJadeSlot"SoulStoneItem=_RS"item.SoulStoneItem"ItemFactory=_RS("item.ItemFactory"):ins()SLOT_NUM=1 currentPosition=nil jsonUI=nil updateCallback=nil
_B(_M,"ctor",983,"dispose",990,"regNote",6938,"removeNote",6187,"onHeroOnOK",4220,"update",826,"onBagChange",7633,"onAddItem",4723,"onRemoveItem",2309,"onTransferItem",703,"regSlot",7400,"createSlot",5723,"createEventTable",4707,"createTabSound",3940,"checkSlots",1473,"checkSlot",5710,"setCurrentPosition",7215,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1854)
function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_213,true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]if c==nil then return end local d=g.mainData.heroFormationData:getSoulJadeInfo(a.currentPosition)local e=d:getItem(b)if e then g.moduleManager.open(g.panelNameConst.soulJadeMainPanel,{item=e,type=1})else local f,h=FormationUtil:getToFitSoulJade(a.currentPosition,b)if#f>0 or#h>0 then local i={}i.formationPos=a.currentPosition i.pos=b i.bagItems=f i.heroItems=h g.moduleManager.open(g.panelNameConst.soulJadeSelectPanel,i)else local j=g.databaseManager.currentConfigReader:getConfig().hunyu_guide[b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j})end end end
function checkShowSlot(a,b)local c=a.jsonUI:getUIByName"Image_hunyu_slot1"local d=g.mainData.heroFormationData.position[a.currentPosition]if not d then c:setVisible(false)return end local e=g.mainData.herosData:getHeroInfo(d)if e then local f=require"game.modules.heroSoulJade.SoulStoneProxy":ins():checkCanAddSoulStone(e.htid)or false if not f then a:slotRemoveItem()end c:setVisible(f)else c:setVisible(false)end end end)
_R("game/modules/heroFormation/component/HeroSoulStoneSlot",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
SoulStoneItemIcon=_RS"itemIcon.SoulStoneItemIcon"
_ui=nil
_icon=nil
_ui_point=nil
isPointVisible=nil
_B(_M,"ctor",950,"regUi",3421,"showUiPoint",1596,"update",5373,"updateToRed",1789)
function _createIcon(a,b)
local c=80
local d=SoulStoneItemIcon:new()
d:setItemInfo(b,c)
d.iconQuality:setVisible(false)
UIEffectUtil:playArmature("jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)
a:addLabelName(d,b)
return d
end
_B(_M,"addItem",4783,"addLabelName",7143,"removeItem",3598,"getUI",75) end)
_R("game/modules/heroFormation/component/HeroSoulStoneSlotGroup",function(...) module(...,seeall"lib.Class",_PS)FormationUtil=_RM"heroFormation.FormationUtil"HunShiSlot=_RM"heroFormation.component.HeroSoulStoneSlot"SoulStoneItem=_RS"item.SoulStoneItem"ItemFactory=_RS("item.ItemFactory"):ins()SLOT_NUM=1 currentPosition=nil jsonUI=nil updateCallback=nil
_B(_M,"ctor",983,"dispose",990,"regNote",6937,"removeNote",6186,"onHeroOnOK",4220,"update",826,"onBagChange",7633,"onAddItem",4723,"onRemoveItem",2309,"onTransferItem",703,"regSlot",7399,"createSlot",5722,"createEventTable",4706,"createTabSound",3939,"checkSlots",1473,"checkSlot",5711,"setCurrentPosition",7216,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1854)
function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_213,true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]if c==nil then return end local d=g.mainData.heroFormationData:getSoulStoneInfo(a.currentPosition)local e=d:getItem(b)if e then g.moduleManager.open(g.panelNameConst.soulStoneMainPanel,{item=e,type=1})else local f,h=FormationUtil:getToFitSoulStone(a.currentPosition,b)if#f>0 or#h>0 then local i={}i.formationPos=a.currentPosition i.pos=b i.bagItems=f i.heroItems=h g.moduleManager.open(g.panelNameConst.soulStoneSelectPanel,i)else local j=g.databaseManager.currentConfigReader:getConfig().hunshi_guide[b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j})end end end
function checkShowSlot(a,b)local c=a.jsonUI:getUIByName"Image_hunshi_slot1"local d=g.mainData.heroFormationData.position[a.currentPosition]if not d then c:setVisible(false)return end local e=g.mainData.herosData:getHeroInfo(d)if e then local f=require"game.modules.heroSoulStone.SoulStoneProxy":ins():checkCanAddSoulStone(e.htid)or false if not f then a:slotRemoveItem()end c:setVisible(f)else c:setVisible(false)end end end)
_R("game/modules/heroFormation/component/HeroSpiritSlot",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
HeroSpiritSlotLock=_RM"heroFormation.component.HeroSpiritSlotLock"
SpiritItemWithNameIcon=_RS"itemIcon.SpiritItemWithNameIcon"
_ui=nil
_icon=nil
_ui_point=nil
isPointVisible=nil
_image_des=nil
_B(_M,"ctor",1618)
function initLayout(a)
a.view=g.baseJsonUI:new("UI_heroFormation_hero_spiritItem")
local b=a.view:getUIByName("Image_spirit")
local c=a.view:getUIByName("Image_spirit_red")
a:regUi(b,c)
a:regLabelLevel(a.view:getUIByName("Label_lv_spirit"))
a.view:addEvent(a:createEventTable())
a.view:addTouchBeginSoundMap(a:createTabSound())
end
function createEventTable(a)
local b={}
b["Image_spirit"]=function()a.onTouchSlotCallback()end
return b
end
function createTabSound(a)
local b={}
b["Image_spirit"]=57
return b
end
_B(_M,"regUi",3127)
function regLabelLevel(a,b)a._label_level=b end
_B(_M,"regUiArrow",570,"showUiPoint",934)
function update(a)
if(a._icon)then
a._label_level:setText(a.item["reinforce_level"])
if(a.item["progress_level"]>0)then
a._icon.lbName:setText(string.format("%s+%s",a.item["dbItem"]["name"],a.item["progress_level"]))
end
end
end
function _createIcon(a,b)
local c=SpiritItemWithNameIcon:new()
c:setItemInfo(b,130)
c.lbName:setPositionY(c.lbName:getPositionY()-10)
if(b["progress_level"]>0)then
c.lbName:setText(string.format("%s+%s",b["dbItem"]["name"],b["progress_level"]))
end
return c
end
function addItem(a,b)
a.item=b
a:removeItem()
a._icon=a:_createIcon(b)
a._ui:addChild(a._icon)
a._label_level:setText(b["reinforce_level"])
a:setImageDesVisible(false)
end
_B(_M,"removeItem",4178,"setImageDesVisible",2173,"getUI",75)
function _addLock(a)
a.lock=HeroSpiritSlotLock:new()
a.lock:setOpenLevel(a.openLevel)
a._ui:addChild(a.lock)
end
function setIndex(a,b)
a.index=b
a.openLevel=g.mainData.userdata.hero_spirit_map[b]
if(a:isOpen()==false)then
a:_addLock()
else
a:_addImageDes()
end
end
_B(_M,"_addImageDes",7418,"_addIconPlus",3214)
function _creatIconPlus(a)
local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))
b:setPosition(ccp(40,40))
b:loadTexture("jsonUI/publicSource/icon/public_icon_plus.png")
return b
end
_B(_M,"isOpen",1222) end)
_R("game/modules/heroFormation/component/HeroSpiritSlotGroup",function(...) module(...,seeall"lib.Class",_PS)SLOT_NUM=6 HeroConst=_RC"HeroConst"FormationUtil=_RM"heroFormation.FormationUtil"UIEffectUtil=require"ui.UIEffectUtil"HeroSpiritSlot=_RM"heroFormation.component.HeroSpiritSlot"currentPosition=nil jsonUI=nil updateCallback=nil
_B(_M,"regNote",7205,"removeNote",6495,"onToRedOk",4724,"onAdvanceOk",824,"onBagChange",7172,"onHeroOnOK",4220,"update",804,"updateSlot",3311,"onAddSpirit",6123,"onRemoveSpirit",2308)
function onTransferSpirit(a,b)a:onAddSpirit(b)end
_B(_M,"ctor",2702,"dispose",991,"regSlot",7088,"createEventTable",4709,"createTabSound",3942,"checkSlots",3602,"checkSlot",5941,"setCurrentPosition",7037,"slotClear",3067,"getSlot",1521,"slotAddItem",2326,"slotRemoveItem",1853)
function onTouchSlot(a,b)a:_nextGuideStep()local c=a:getSlot(b)if c:isOpen()==false then return end local d=g.mainData.heroFormationData.position[a.currentPosition]if d==nil then g.alertSuspend:showAlert(lang"hero_formation_alert_1")return end local e=g.mainData.heroFormationData:getSpiritInfo(a.currentPosition)local f=g.mainData.heroFormationData:getSpiritInfo(a.currentPosition):getItem(b)if f then g.moduleManager.open(g.panelNameConst.spiritMainPanel,{item=f,type=1})else local h,i=FormationUtil:getToFitSpirits(a.currentPosition,b)if#h>0 or#i>0 then local j={}j.formationPos=a.currentPosition j.spiritPos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst.spiritSelect,j)else local k=g.databaseManager.currentConfigReader:getConfig().spirit_guide[b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})end end end
_B(_M,"setHeroInfo",5128,"_nextGuideStep",1772,"regNextStep",561) end)
_R("game/modules/heroFormation/component/HeroSpiritSlotLock",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a,b)
super.ctor(a,b)
local c=g.baseJsonUI:new("UI_heroFormation_spiritLock")
a:addChild(c)
a.label_des=c:getUIByName("Label_level")
end
function setOpenLevel(a,b)a.label_des:setText(string.format(lang("heroFormation_16"),b))end
_B(_M,"createInstance",239) end)
_R("game/modules/heroFormation/component/HeroStarAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroStarGift=_RM"heroFormation.component.attr.HeroStarGift"
HeroStarAttr=_RM"heroFormation.component.attr.HeroStarAttr"
HeroAngrySkill=_RM"heroFormation.component.attr.HeroAngrySkill"
_hero_info=nil
_list_items=nil
function dispose(a)
a._hero_info=nil
a._list_items=nil
if a._list_view then
a._list_view:removeAllItems()
end
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
a._hero_info=c
a:dataReady()
end
function dataReady(a)
a:initLayout()
a:panelReady()
a:setOutSideClose(true)
a:updateListView()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_heroDetail_preview")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a._panel:getUIByName("ListView_attr")
a:addWidget(a._panel)
end
function updateListView(a)
if a._list_view then
a._list_view:removeAllItems()
end
if not a._hero_info then
return
end
local b=HeroStarAttr:new()
b:setHeroInfo(a._hero_info)
a._list_view:pushBackCustomItem(b)
local c=HeroAngrySkill:new()
c:setHeroInfo(a._hero_info)
a._list_view:pushBackCustomItem(c)
a._list_items={}
table.insert(a._list_items,b)
table.insert(a._list_items,c)
local d=a._hero_info.record.hero_destiny_gift
if d and#d>0 then
local e=HeroStarGift:new()
e:setHeroInfo(a._hero_info)
a._list_view:pushBackCustomItem(e)
table.insert(a._list_items,e)
end
end
_B(_M,"closeHandler",2,"createEventTable",533,"createTabSound",533)
function getName(a)return g.panelNameConst.heroStarAttrPanel end end)
_R("game/modules/heroFormation/component/HeroStarUpUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
HeroProxy=_RM"hero.HeroProxy"
BaseSkillIcon=_RS"icon.BaseSkillIcon"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
HeroStarAttr=_RM"heroFormation.component.attr.HeroStarAttr"
UIEffectUtil=_RU"UIEffectUtil"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_hero_info=nil
_hero_destiny_data=nil
_proxy=nil
_cur_star_id=nil
_cur_star_level=nil
_is_draw=nil
_open_effect=nil
_cur_star_pos=nil
_lst_star_info=nil
_atts_label=nil
_skill_icon=nil
_skill_id=nil
_list_items=nil
_all_up_level=nil
_all_add_att=nil
_all_add_basis_att=nil
_is_play_effect=nil
_cur_click_tag=nil
function dispose(a)
a._hero_info=nil
a._proxy=nil
a._hero_destiny_data=nil
a._cur_star_id=nil
a._cur_star_level=nil
a._is_draw=nil
a._cur_star_pos=nil
a._lst_star_info=nil
a._skill_id=nil
a._list_items=nil
a._all_up_level=nil
a._all_add_att=nil
a._all_add_basis_att=nil
a._is_play_effect=nil
a._cur_click_tag=nil
a:clearHeadData()
a:removeEffectPath()
a:removeNewAddLayout()
a:removeNote()
if a._attr_item then
a._attr_item:removeFromParentAndCleanup(true)
end
a._attr_item=nil
a.panel:removeFromParentAndCleanup(true)
super.dispose(a)
end
function removeEffectPath(a)
g.assetManager:removeRes("heroStar/zhanxingTX_bomb")
g.assetManager:removeRes("heroStar/tishidianliang")
g.assetManager:removeRes("heroStar/zhanxingTX_baihu")
g.assetManager:removeRes("heroStar/zhanxingTX_qinglong")
g.assetManager:removeRes("heroStar/zhanxingTX_xuanwu")
g.assetManager:removeRes("heroStar/zhanxingTX_zhuque")
end
function removeAttsLabel(a)
if a._atts_label then
for b,c in pairs(a._atts_label)do
c:removeFromParentAndCleanup(true)
end
end
a._atts_label={}
end
function removeNewAddLayout(a)
if a._open_effect then
a._open_effect:removeFromParentAndCleanup(true)
end
a._open_effect=nil
if a._lb_star_max_att then
a._lb_star_max_att:removeFromParentAndCleanup(true)
end
a._lb_star_max_att=nil
a:removeAttsLabel()
end
_B(_M,"clearHeadData",3975,"regNote",1429,"removeNote",841)
function ctor(a)
super.ctor(a)
a._proxy=a.HeroProxy:ins()
a._cur_click_tag=0
a:initLayout()
a:loadEffectPath()
a:regNote()
end
function loadEffectPath(a)
g.assetManager:loadRes("heroStar/zhanxingTX_bomb")
g.assetManager:loadRes("heroStar/tishidianliang")
g.assetManager:loadRes("heroStar/zhanxingTX_baihu")
g.assetManager:loadRes("heroStar/zhanxingTX_qinglong")
g.assetManager:loadRes("heroStar/zhanxingTX_xuanwu")
g.assetManager:loadRes("heroStar/zhanxingTX_zhuque")
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_star")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._img_bg=a.panel:getUIByName("Image_bg")
a._lb_level_name=a.panel:getUIByName("Label_lv")
a._lb_cost=a.panel:getUIByName("Label_wasteValue")
g.util.addLabelStroke(a._lb_cost)
a._btn_strength=a.panel:getUIByName("Button_stengthen")
a._lb_hero_name=a.panel:getUIByName("Label_hero_name")
a._panel_head=a.panel:getUIByName("Panel_touxiang")
a._lb_rate_name=a.panel:getUIByName("Label_gailv")
a._lb_rate_name:setText(lang("hero_star_light_rate")..":")
a._lb_rate=a.panel:getUIByName("Label_pro")
a.image_waiting=a.panel:getUIByName("Image_waiting")
a.image_waiting:setVisible(false)
a.image_bg2=a.panel:getUIByName("Image_bg2")
a.image_bg2:setTouchEnabled(true)
end
_B(_M,"update",705)
function setHeroInfo(a,b)
a.panel:stopAllActions()
a._hero_info=b
a._is_draw=nil
a._lst_star_info=nil
a._all_up_level=0
a._cur_click_tag=0
a._all_add_att=nil
a._all_add_basis_att=nil
a._list_items=nil
a._is_play_effect=nil
if a._list_view then
a._list_view:removeAllItems()
end
a:cacluteCurStarPos()
a:updateStarLayout()
a:updateHeadView()
a:updateAddAttrView()
a:hideWaiting()
end
function cacluteCurStarPos(a)
a._cur_star_id=nil
a._cur_star_level=nil
if not a._hero_info then
return
end
local b=a._hero_info["record"]["hero_destiny_ids"]
a._hero_destiny_data=g.databaseManager.heroDestintyReader:getHeroDestinyDataByIds(b)
if not a._hero_destiny_data then
return
end
local c=a._hero_info["star_pos"]or 0
c=c+1
local d=a._hero_info["star_level"]or 0
for e,f in ipairs(a._hero_destiny_data)do
local h=f["id"]
if c==e then
a._cur_star_id=h
a._cur_star_level=d
a._cur_star_pos=c
break
end
end
end
function updateStarLayout(a)
a:updateLayout()
a:updateCostLabel()
a:updateAddAttrView()
end
function updateLayout(a)
local b=a._hero_info["hero_star_level"]or 0
if not a._cur_star_pos then
return
end
a:removeNewAddLayout()
local c=a._hero_info.starInfo
if not a._lst_star_info then
a._lst_star_info=c
end
a._lb_level_name:setText(string.format(lang("hero_star_level"),a._cur_star_level,a._cur_star_pos-1))
local d=a._hero_info.record.career
local e=string.format("%s%s%d.png",g.resPathConst.UiSource,"heroDetail/heroDetail_starBg",d)
a._img_bg:loadTexture(e)
local f=nil
local h=nil
local i=a.panel:getUIByName("Image_bg2")
for j,k in ipairs(a._hero_destiny_data)do
local l=k["id"]
local m=k["name"]
local n=a.panel:getUIByName("Image_star"..j)
local o=a.panel:getUIByName("Image_staron"..j)
if a._cur_star_pos>j then
o:setVisible(true)
else
o:setVisible(false)
end
if not a._is_draw then
n:setZOrder(2)
f=ccp(n:getPosition())
if h then
local p=CCDrawNode:create()
p:drawSegment(f,h,1,ccc4f(0xa1,0x69,0x15,1))
i:addNode(p)
end
h=f
end
end
local q=g.databaseManager.heroDestintyReader:getRowById(a._cur_star_id)
local r=CCSize(0,30)
local s=ccp(0,110)
local t=2
local u=a.panel:getUIByName("Image_attr")
u:setVisible(true)
if g.heroConst.HERO_STAR_MAX==a._cur_star_pos then
local v=q["grow_basis_attrs"]
local w=#v
local x=""
for y,z in pairs(v)do
local A=string.format("%s",g.databaseManager.affixReader:getName(z[1]))
local B=g.databaseManager.affixReader:getShowValue(z[1],z[2])
x=string.format("+%s%%",B*100/10000)
break
end
a.panel:getUIByName("Label_attr"):setText(lang("base_attr"))
a.panel:getUIByName("Label_attr_num"):setText(x)
else
local C=c:getLevelUpAddAttrsByPos(a._cur_star_pos)
if C then
local D=a.panel:getUIByName("Label_attr")
local E=a.panel:getUIByName("Label_attr_num")
for F,G in pairs(C)do
local H=G[1]
local I=G[2]
local J=string.format("%s",g.databaseManager.affixReader:getName(H))
local K=g.databaseManager.affixReader:getShowValue(H,I)
local L=string.format("+%s",K)
D:setText(J)
E:setText(L)
end
end
end
local M=a.panel:getUIByName("Image_attr")
local N=a.panel:getUIByName("Image_star"..a._cur_star_pos)
img_attr_pos=ccp(N:getPosition())
img_attr_pos.y=img_attr_pos.y+M:getSize().height*0.5+M:getSize().height*0.5+10
M:setPosition(img_attr_pos)
a._is_draw=true
local O=a.panel:getUIByName(string.format("Image_star%d",a._cur_star_pos))
a._open_effect=CCArmature:create("tishidianliang")
O:addNode(a._open_effect)
local P=a._open_effect:getAnimation()
P:setSpeedScale(0.5)
P:playWithIndex(0,-1,-1,1)
end
function updateCostLabel(a)
local b=false
local c=a._proxy:getStarUpCost(a._cur_star_id,a._cur_star_level)
local d=g.databaseManager.levelLimitReader:getConfig()
local e=a._hero_info["record"]["hero_destiny_lv_limit"]or a.config["hero_destiny_lv_factor"][3]
if a._cur_star_level>=e then
b=true
end
local f=ccc3(0xFF,0xF8,0xD0)
if b then
a._lb_cost:setText("0")
a._lb_rate:setText("")
a._lb_rate_name:setText("")
else
a._btn_strength:setTouchEnabled(true)
local h=tonumber(c[1][2])
local i=tonumber(c[1][3])
local j=string.format("%d",i)
a._lb_cost:setText(j)
local k=g.mainData.bagData:getNumByTempId(h)
if i>k then
f=ccc3(0xdc,0x37,0x37)
end
local l=g.databaseManager.levelUpProbabilityReader:getRateByIdAndLevel(a._cur_star_id,
a._cur_star_level)
if l then
l=string.format("%s%%",l*100/10000)
a._lb_rate:setText(l)
a._lb_rate_name:setText(lang("hero_star_light_rate")..":")
end
end
a._lb_cost:setColor(f)
end
function updateAddAttrView(a)
if not a._attr_item then
a._attr_item=a.HeroStarAttr:new()
local b=a.panel:getUIByName("Panel_zonglan")
b:addChild(a._attr_item)
end
a._attr_item:setHeroInfo(a._hero_info)
end
function updateHeadView(a)
a:removeHeadImage()
if a._hero_info.isProtagonist then
a._lb_hero_name:setText(g.mainData.userdata.uname)
a:setHeadImage()
else
a._lb_hero_name:setText(a._hero_info["record"]["name"])
a._img_head=a.BaseHeroIcon:new()
a._img_head:setHeroInfo(a._hero_info,80)
a._panel_head:addChild(a._img_head)
end
local b=ccc3(g.qualityColourConst.getColourByQualityId(a._hero_info:getQuality()))
a._lb_hero_name:setColor(b)
end
function bagUpdate(a)a:updateCostLabel()end
function playAttrTipEffect(a,b,c)
if not a.heroDetailPanel then
return
end
local d=a._all_up_level
local e=nil
if a._all_add_att then
e={}
for f,h in pairs(a._all_add_att)do
e[f]=h
end
end
local i=nil
if a._all_add_basis_att then
i={}
for j,k in pairs(a._all_add_basis_att)do
i[j]=k
end
end
local l=function()
a.FormationTipUtil:showFcTip()
a:removeHavePlayedAllAdd(d,e)
a:removeHavePlayedAllAdd(0,i,true)
if c then
c()
end
end
local m=a:getShowTipData(e,i)
local n=nil
if b and b>0 then
local o=string.format(lang("heroFormation_17"),b)
n={
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=o,
["color"]=name_color,["fontSize"]=28,["isStroke"]=true
}
}
end
a.heroDetailPanel:playStarUpEffect(d,m,l,n)
end
function onStarLevelUpOk(a,b,c)
if not a._cur_star_pos then
return
end
local d=b["add_ji"]or 1
local e=b["fail_times"]
a._is_play_effect=true
local f=a._lst_star_info:getNextGift()
local h=a._hero_info.starInfo
a._lst_star_info=h
if a._open_effect then
a._open_effect:removeFromParentAndCleanup(true)
end
a._open_effect=nil
local i=a._cur_star_pos
a:cacluteCurStarPos()
local j=0
if(c)then
j=c
a._all_up_level=c
end
local k=i
local l=a._hero_info
local m=nil
local n=function()
if m then
return
end
a:playAttrTipEffect(e,function()
a._is_play_effect=nil
end)
a:updateStarLayout()
m=nil
end
local o=a.panel:getUIByName("Image_attr")
o:setVisible(false)
local p=nil
p=function()
if l["hid"]~=a._hero_info["hid"]then
a:updateStarLayout()
return
end
local b=function()
j=j+1
if d>j then
if not m then
local b=a.panel:getUIByName("Image_staron"..k)
b:setVisible(true)
end
k=k+1
if k>g.heroConst.HERO_STAR_MAX then
for c=1,g.heroConst.HERO_STAR_MAX do
local e=a.panel:getUIByName("Image_staron"..c)
e:setVisible(false)
end
k=1
end
p()
end
end
local c=a.panel:getUIByName(string.format("Image_star%d",k))
if d>1 then
local e=CCArmature:create("zhanxingTX_bomb")
c:addNode(e)
local f=e:getAnimation()
f:setSpeedScale(2)
f:playWithIndex(0)
f:setMovementEventCallFunc(function(a,b,c)
if 1==b then
e:removeFromParentAndCleanup(true)
end
end)
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_HERO_STAR_TEN)
else
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_HERO_STAR)
UIEffectUtil:playArmatureOnce("zhanxingTX_bomb",nil,ccp(0,0),0,c,1)
end
g.util:performWithDelay(a.panel,b,0.5)
if k==g.heroConst.HERO_STAR_MAX then
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_HERO_STAR_SKILL)
local i,o=a:getCareerEffectName()
UIEffectUtil:playArmatureOnce(i,o,ccp(0,0),0,a._img_bg,1)
local q={}
q["is_percent"]=true
q["attr"]=h:getLevelUpAddBasisAttrsByPos(k)
a:calclulateAllAdd(1,q)
else
local r=h:getLevelUpAddAttrsByPos(k)
a:calclulateAllAdd(1,r)
end
if d-j==1 then
n()
end
end
p()
end
function calclulateAllAdd(a,b,c)
if not b or not c then
return
end
if not a._all_up_level then
a._all_up_level=1
else
a._all_up_level=a._all_up_level+b
end
local d=c["is_percent"]
local e=c
local f=nil
if d then
a._all_add_basis_att=a._all_add_basis_att or{}
f=a._all_add_basis_att
e=c["attr"]
else
a._all_add_att=a._all_add_att or{}
f=a._all_add_att
end
for g,h in pairs(e)do
local i=h[1]
local j=h[2]
if not f[i]then
f[i]={}
f[i][1]=i
f[i][2]=j
else
f[i][2]=f[i][2]+j
end
end
end
function removeHavePlayedAllAdd(a,b,c,d)
if a._all_up_level and b then
a._all_up_level=math.max(0,a._all_up_level-b)
end
local e=nil
if d then
e=a._all_add_basis_att
else
e=a._all_add_att
end
if not e or not c then
return
end
for f,g in pairs(c)do
local h=g[1]
local i=g[2]
if e[h]then
local j=math.max(e[h][2]-i,0)
if j>0 then
e[h][2]=j
else
e[h]=nil
end
end
end
end
function getShowTipData(a,b,c)
if not b and not c then
return
end
local d={}
if c then
for e,f in pairs(c)do
local h={}
local i=g.databaseManager.affixReader:getAffixNameById(f[1])
h["not_att"]=true
h["des"]=string.format("%s + %s%%",i,f[2]*100/10000)
table.insert(d,h)
end
end
if b then
local j=#d
local k=false
if j>=2 then
k=true
end
local l=1
for m,n in pairs(b)do
if k then
local o={}
o["not_att"]=true
local p=g.databaseManager.affixReader:getAffixNameById(n[1])
local q=g.databaseManager.affixReader:getShowValue(n[1],n[2])
local r=p.." + "..q
local s=d[l]
if s then
r=string.format("%s   %s",r,s["des"])
end
o["des"]=r
d[l]=o
l=l+1
else
local t={}
t[1]=n[1]
t[2]=n[2]
table.insert(d,t)
end
end
end
return d
end
function setHeadImage(a)
a:removeHeadImage()
local b=g.mainData.herosData:getMajorHeroInfo():getQuality()
local c=g.mainData.userdata.dress_id
local d=g.pid
local e=g.mainData.userdata.utid
local f="note_ranklist_head_icon"
a._note_head_icon=string.format("%s_%s_%s",f,d,e)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
a._img_head=g.userHeadManager:getUserHead(d,nil,80,80,e,a._note_head_icon,b,c)
a:addHeadImage()
end
_B(_M,"addHeadHandler",1495)
function addHeadImage(a)
if a._img_head then
a._img_head:ignoreAnchorPointForPosition(false)
a._img_head:setAnchorPoint(ccp(0,0))
a._panel_head:addNode(a._img_head)
end
end
_B(_M,"removeHeadImage",2230)
function strengthHandler(a)
if a._is_play_effect then
return
end
if a._hero_info and a._cur_star_id and a._cur_star_level then
a._proxy:sendStarLevelUpRequest(a._hero_info,a._cur_star_id,a._cur_star_level,
function(b)a:onStarLevelUpOk(b)end)
end
end
function autoStrengthHandler(a)
if a._is_play_effect then
return
end
if a._hero_info and a._cur_star_id and a._cur_star_level then
a._proxy:sendAutoStarLevelUpRequest(a._hero_info,a._cur_star_id,a._cur_star_level,
function(b)a:onStarLevelUpOk(b)end)
end
end
function onStrengthMax(a)
if a._hero_info and a._cur_star_id and a._cur_star_level then
a._proxy:sendStarlevelUpToMaxRequest(a._hero_info,a._cur_star_id,a._cur_star_level,
function(b)a:onStarLevelUpOk(b,(b["add_ji"]or 1)-1)end,function()a:playWaiting()end,function()a:hideWaiting()end)
end
end
function playWaiting(a)a.image_waiting:setVisible(true)end
function hideWaiting(a)a.image_waiting:setVisible(false)end
function attrHandler(a)g.moduleManager.open(g.panelNameConst.heroStarAttrPanel,a._hero_info)end
function createEventTable(a)
local b={}
b["Button_stengthen"]=function()a:strengthHandler()end
b["Button_stengthen10"]=function()a:autoStrengthHandler()end
b["Button_stengthenhighest"]=function()a:onStrengthMax()end
return b
end
function createTabSound(a)
local b={}
b["Button_stengthen"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_stengthen10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_stengthenhighest"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function checkHeroAvailable(a,b)return(b["record"]["hero_destiny_ids"]~=nil)end
function getCareerEffectName(a)
local b=a._hero_info.record.career
if g.heroConst.career_baihu==b then
return"zhanxingTX_baihu","zhanxingTX_baihu_dongtai"
elseif g.heroConst.career_zhuque==b then
return"zhanxingTX_zhuque","zhanxingTX_zhuque_dongtai"
elseif g.heroConst.career_xuanwu==b then
return"zhanxingTX_xuanwu","zhanxingTX_xuanwu_dongtai"
elseif g.heroConst.career_qinglong==b then
return"zhanxingTX_qinglong","zhanxingTX_qinglong_dongtai"
end
end end)
_R("game/modules/heroFormation/component/HeroWashAttrItem",function(...) module(...,_SU"BaseUI",_PS)is_open=nil
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_herowash_attr")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.label_value=a.panel:getUIByName("Label_value")
a.label_star=a.panel:getUIByName("Label_star")
end
function setWashId(a,b)
if(b)then
local c=g.databaseManager.heroWashReader:getRowById(b)
local d=ccc3(g.qualityColourConst.getColourByQualityId(c["quality"]))
a.label_name:setColor(d)
a.label_star:setColor(d)
a.label_value:setColor(d)
a.label_name:setText(c["name"])
a.label_star:setText(c["star"])
a.label_value:setText(string.format("+%s",a:getAttrValue(c)))
else
a.label_name:setText(" ")
a.label_value:setText(" ")
a.label_star:setText(" ")
end
end
_B(_M,"getAttrValue",6315,"createInstance",239) end)
_R("game/modules/heroFormation/component/HeroWashAutoAlertPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RM"hero.HeroProxy"
function ctor(a,b,c)
super.ctor(a)
a.proxy=HeroProxy:ins()
c=c or{}
a.callback=c["callback"]
a.cost_type=c["cost_type"]or 1
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_autowash_des")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_choose=a.panel:getUIByName("Image_choose")
a.image_choose:setVisible(false)
a._lb_tips=a.panel:getUIByName("Label_tips3")
local b=""
if a.cost_type==1 then
b=lang("ui_1903")
else
b=lang("translate_1190")
end
a._lb_tips:setText(b)
end
_B(_M,"createEventTable",5222,"onImageBgChoose",3440,"onButtonUse",801,"createTabSound",533)
function getName(a)return g.panelNameConst.heroWashAutoAlertPanel end end)
_R("game/modules/heroFormation/component/HeroWashAutoResultPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",3267)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_autowash_result")
a:addWidget(a.panel)
a.panel:getUIByName("Label_desc4"):setText(string.format(lang("translate_1025"),a.ret["washNum"]))
a.panel:getUIByName("Label_name"):setText(string.format(lang("translate_1025"),a.ret["washNum"]))
local b=g.databaseManager.heroWashReader:getRowById(a.ret["lastWashId"])
a.panel:getUIByName("Label_star"):setText(b["star"])
a.panel:getUIByName("Label_name"):setText(string.format("%s+%s",b["name"],a:getAttrValue(b)))
local c=ccc3(g.qualityColourConst.getColourByQualityId(b["quality"]))
a.panel:getUIByName("Label_star"):setColor(c)
a.panel:getUIByName("Label_name"):setColor(c)
for d=1,2 do
a["panel_cost"..d]=a.panel:getUIByName("Panel_cost"..d)
a["label_cost"..d]=a.panel:getUIByName("Label_cost"..d)
a["Image_cost"..d]=a.panel:getUIByName("Image_cost"..d)
end
a.panel_cost1:setVisible(false)
a.panel_cost2:setVisible(false)
for e,f in pairs(a.ret["cost"])do
a["panel_cost"..e]:setVisible(true)
local h,i,j=f[1],f[2],f[3]
if(h==4)then
local k=g.databaseManager.smallIconReader:getRowById(i)
local l=string.format("%s%s.png",g.resPathConst.GameImage,k.path)
a["Image_cost"..e]:loadTexture(l)
a["label_cost"..e]:setText(j)
else
a["Image_cost"..e]:loadTexture(g.priceIconFactory:getPriceIconPath(h))
a["label_cost"..e]:setText(j)
end
end
end
_B(_M,"getAttrValue",6315)
function getName(a)return g.panelNameConst.heroWashAutoResultPanel end end)
_R("game/modules/heroFormation/component/HeroWashLuckyRewardTipsPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b)
a:_initLayout()
local d=string.format(lang("translate_2818"),c.lucky,c.star[1],c.star[2])
a._tips:setText(d)
a._sureCb=c.cb
a._isCanSure=c.available
if not a._isCanSure then
a._btnGet:setTouchEnabled(false)
g.util:shader(a._btnGet,1,true)
end
a:setOutSideClose(true)
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_heroDetail_herowash_luckyReward_tips")
a:addWidget(a._layout)
a._layout:setTouchEnabled(false)
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:createTabSound())
a._btnGet=a._layout:getUIByName("Button_get")
a._tips=a._layout:getUIByName("Label_tips3")
temp=a._layout:getUIByName("Label_title")
g.util.addLabelStroke(temp,ccc3(0x2d,0x1a,0x08))
end
function _createEvents(a)
local b={}
b["Button_get"]=function()a:_getHandler()end
return b
end
_B(_M,"createTabSound",1322)
function _getHandler(a)
if a._sureCb then
a._sureCb()
end
a:close()
end
function getName(a)return g.panelNameConst.heroWashLuckyRewardTipsPanel end end)
_R("game/modules/heroFormation/component/HeroWashNotePanel",function(...) module(...,_SM"arm.component.ArmWashNotePanel",_PS)
HeroProxy=_RM"hero.HeroProxy"
TabButtonList=_RU"TabButtonList"
function ctor(a,b,c)
local d={data=HeroProxy:ins().heroWashConfig["weapon_attr"]}
super.ctor(a,b,d)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_washattr_panel")
a.lb_title=a.panel:getUIByName("Label_title")
a.listview=a.panel:getUIByName("ListView_show")
a.btn1=a.panel:getUIByName("Button_realwashattr1")
a.btn2=a.panel:getUIByName("Button_realwashattr2")
a.btn3=a.panel:getUIByName("Button_realwashattr3")
a.btn4=a.panel:getUIByName("Button_realwashattr4")
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,ArmWashNoteCell,30,0,4,160,0)
a:_initButtons()
end
function getName(a)return g.panelNameConst.heroWashNotePanel end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={[a.btn1]=5,[a.btn2]=5,[a.btn3]=5,[a.btn4]=5}
a.tabButtons:setTouchBeginSoundMap(b)
local c={}
c[a.btn1]=function()a:onBtn(1)end
c[a.btn2]=function()a:onBtn(2)end
c[a.btn3]=function()a:onBtn(3)end
c[a.btn4]=function()a:onBtn(4)end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.btn1)
end
function onBtn(a,b)
if b==1 then
a._data=HeroProxy:ins().heroWashConfig["weapon_attr"]
else
a._data=HeroProxy:ins().heroWashConfig["weapon_attr"..b]
end
a:_setLayout()
end end)
_R("game/modules/heroFormation/component/HeroWashNowAttrItem",function(...) module(...,_SU"BaseUI",_PS)
HeroProxy=_RM"hero.HeroProxy"
is_open=nil
function ctor(a)a.proxy=HeroProxy:ins()a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_herowash_attrnow")
a:addChild(a.panel)
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.label_des=a.panel:getUIByName("Label_des")
a.label_name=a.panel:getUIByName("Label_name")
a.label_value=a.panel:getUIByName("Label_value")
a.label_star=a.panel:getUIByName("Label_star")
a.image_attr_dian=a.panel:getUIByName("Image_attr_dian")
a.image_attr_xuanding=a.panel:getUIByName("Image_attr_xuanding")
a.image_star=a.panel:getUIByName("Image_star")
a.image_bg=a.panel:getUIByName("Image_bg")
a.panel:addEvent(a:createEventTable())
a:setSelect(false)
end
function hideSelectUI(a)a.panel:getUIByName("Image_attr_down"):setVisible(false)end
function setSelect(a,b)
a.image_attr_xuanding:stopAllActions()
a.image_attr_dian:setVisible(b)
a.image_attr_xuanding:setVisible(b)
if(b)then
a:playSelectImage(a.image_attr_xuanding)
end
end
_B(_M,"playSelectImage",5761,"createEventTable",2651)
function onTouch(a)
if(not a.is_open)then
return
end
if(a.callback)then
a.callback()
end
end
_B(_M,"getAttrValue",6315)
function setData(a,b,c)
if c<=2 then
a.is_open=b["upgrade_level"]>=a.proxy.hero_wash_open[c]and b:getQuality()>=6
elseif c==3 then
a.is_open=b:isDarkGoldMax()
elseif c==4 then
a.is_open=b:isPurpleGoldMax()
end
a.wash_id=b:getWashId(c)
if(a.wash_id)then
local d=g.databaseManager.heroWashReader:getRowById(a.wash_id)
a.label_name:setText(d["name"])
a.label_star:setText(d["star"])
a.label_value:setText(string.format("+%s",a:getAttrValue(d)))
local e=ccc3(g.qualityColourConst.getColourByQualityId(d["quality"]))
a.label_name:setColor(e)
a.label_star:setColor(e)
a.label_value:setColor(e)
a.image_star:setVisible(true)
a.panel_attr:setVisible(true)
a.label_des:setVisible(false)
if(a.is_open)then
g.util:shader(a.image_bg,0,true)
else
g.util:shader(a.image_bg,1,true)
end
else
a.panel_attr:setVisible(a.is_open)
a.label_name:setText(" ")
a.label_value:setText(" ")
a.label_star:setText(" ")
a.image_star:setVisible(false)
a.label_des:setVisible(not a.is_open)
if c<=2 then
a.label_des:setText(string.format(lang("translate_862"),a.proxy.hero_wash_open[c]))
elseif c==3 then
a.label_des:setText(lang("translate_2816"))
elseif c==4 then
a.label_des:setText(lang("translate_2817"))
end
if(a.is_open)then
g.util:shader(a.image_bg,0,true)
else
g.util:shader(a.image_bg,1,true)
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroFormation/component/HeroWashUIAdapter",function(...) module(...,seeall"lib.Class",_PS)HeroProxy=_RM"hero.HeroProxy"HeroWashNowAttrItem=_RM"heroFormation.component.HeroWashNowAttrItem"HeroWashAttrItem=_RM"heroFormation.component.HeroWashAttrItem"TabButtonList=require"ui.TabButtonList"select_attr_index=nil is_ban_button=nil select_oneKeyIndex_map=nil oneKeyIndex_quality_map={{3,4},{4,5},{5,6},{6,7}}oneKeyIndex_des_map={{lang"translate_1022",lang"translate_1023"},{lang"translate_1023",lang"ui_2098"},{lang"ui_2098",lang"translate_2812"},{lang"translate_2812",lang"translate_2813"}}_select_cost_type=nil COST_ITEM=1 COST_GOLD=2
_B(_M,"ctor",4977,"dispose",1688,"initLayout",8321,"_initButtons",7356,"initOneKeyIndex",5693,"updateOneKeyIndex",6910,"regNote",3456,"removeNote",2379,"onBagChange",190,"onWashTransferOk",4237,"initAttrItem",6700,"onSelectAttrItem",6248,"selectAttrItem",6607,"onButtonSelectWashCost",6032,"createEventTable",7885,"onAutoWashBg",5124,"createTabSound",533,"onButtonAttrShow",1153,"onButtonLock",5166,"onButtonHeroChange",4073,"onButtonReplace",6014,"onButtonCancel",6305,"onButtonWash",7891,"onBox",7251,"onGetBox",2516)
function checkLastWashId(a,b,c)local d=a.heroInfo:getLastWashId(a.select_attr_index)if d then local e=g.databaseManager.heroWashReader:getRowById(d)local f if b==1 then f=a.proxy.heroWashConfig.wash_mind_level else f=a.proxy.heroWashConfig["wash_mind_level"..b]end if e.star>=f then local h={cancelCb=nil,sureCb=c,tip1=string.format(lang"zyl_11",e.star),tip2=nil,spendNum=0,title=lang"zyl_12",cancelBtnText=lang"zyl_13",sureBtnText=lang"zyl_14"}g.moduleManager.open(g.panelNameConst.spendGoldPanel,h)else c()end else c()end end
_B(_M,"onWashSaveFinish",825,"onWashFinish",5194)
function updateUseRes(a)local b local c local d if a.select_attr_index==1 then b=a.proxy.heroWashConfig.wash_use[1]c=a.proxy.heroWashConfig.use_item[1]d=a.proxy.heroWashConfig.use_gold[1]else b=a.proxy.heroWashConfig["wash_use".. 2][1]c=a.proxy.heroWashConfig["use_item"..a.select_attr_index][1]d=a.proxy.heroWashConfig["use_gold"..a.select_attr_index][1]end local e=g.mainData.bagData:getNumByTempId(c[2])local f=g.databaseManager.smallIconReader:getRowById(c[2])local h=string.format("%s%s.png",g.resPathConst.GameImage,f.path)if e>=c[3]or a.select_attr_index>2 then a.image_cost:loadTexture(h)a.label_cost:setText(c[3])a._first_cost_type="item"else a.image_cost:loadTexture(g.priceIconFactory:getPriceIconPath(b[1]))a.label_cost:setText(b[3])a._first_cost_type="money"end a.img_cost2:loadTexture(g.priceIconFactory:getPriceIconPath(d[1]))a.label_cost2:setText(d[3])if a._select_cost_type==COST_ITEM then a.useType=a._first_cost_type else a.useType="money"end end
_B(_M,"updateAttrItem",6943)
function updateBox(a)if not a.isProWash then return end local b=a.select_attr_index local c=a.proxy.heroWashConfig["lucky_reward_limit"..b]local d=g.mainData.heroWashData:getHeroWashLuckyNum(b)local e=g.mainData.heroWashData:getHeroWashBoxStatus(b)for f=1,2 do a["box"..f]:setTouchEnabled(not e[f])a["lb_box"..f]:setText(c[f])if d<c[f]then a["box"..f]:setBright(true)a["boxEffect"..f]:setVisible(false)else a["box"..f]:setBright(false)if e[f]then a["box"..f]:loadTextureDisabled(string.format("%spublic_box_%s_open.png",g.resPathConst.PublicSourceBox,f+2))a["boxEffect"..f]:setVisible(false)else a["box"..f]:loadTextureDisabled(string.format("%spublic_box_%s_full.png",g.resPathConst.PublicSourceBox,f+2))a["boxEffect"..f]:setVisible(true)end end end a.label_lucky:setText(d)local h=d/c[2]a.bar:setPercent(h*100)local i=g.mainData.heroWashData:getHeroWashWashTime(b)local j=tonumber(g.mainData.userdata.vip or 0)local k=g.databaseManager.vipReader:getHeroHighWashGoldTimes(j)a.label_goldTip:setText(string.format(lang"translate_2814",k[b-2]-i))end
_B(_M,"updateLastWashAttr",6602,"updateLockButton",5852,"update",705,"setHeroInfo",7447,"checkHeroAvailable",1352,"onBtnNormal",5950,"onBtnPro",5951,"weighProWash",1523)
if not _patchedRecheck4LoadRes_scripts_game_modules_heroFormation_component_HeroWashUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_modules_heroFormation_component_HeroWashUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/zhuangbeixilianTX"g.assetManager:loadRes"common/zhuangbeixilianTX_tihuan"end function removeRes(a)g.assetManager:removeRes"common/zhuangbeixilianTX"g.assetManager:removeRes"common/zhuangbeixilianTX_tihuan"end end end)
_R("game/modules/heroFormation/component/HeroYanWuSlot",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
HeroYanWuSlotLock=_RM"heroFormation.component.HeroSpiritSlotLock"
YanWuItemWithNameIcon=_RS"itemIcon.YanWuItemWithNameIcon"
_ui=nil
_icon=nil
_ui_point=nil
isPointVisible=nil
_image_des=nil
_B(_M,"ctor",1618)
function initLayout(a)
a.view=g.baseJsonUI:new("UI_heroFormation_hero_yanwu")
local b=a.view:getUIByName("Image_kuang")
local c=a.view:getUIByName("Image_red")
local d=a.view:getUIByName("Label_ name")
d:setVisible(false)
a:regUi(b,c)
a:regLabelLevel(a.view:getUIByName("Label_lv"))
a.view:addEvent(a:createEventTable())
a.view:addTouchBeginSoundMap(a:createTabSound())
end
function createEventTable(a)
local b={}
b["Image_kuang"]=function()a.onTouchSlotCallback()end
return b
end
function createTabSound(a)
local b={}
b["Image_kuang"]=57
return b
end
_B(_M,"regUi",3127)
function regLabelLevel(a,b)a._label_level=b end
_B(_M,"regUiArrow",570,"showUiPoint",934)
function update(a)
if(a._icon)then
a._label_level:setText(a.item["reinforce_level"])
if(a.item["progress_level"]>0)then
a._icon.lbName:setText(string.format(lang("translate_3415"),a.item["dbItem"]["name"],a.item["progress_level"]))
a._icon.lbName:setColor(a._icon:getColor())
end
end
end
function _createIcon(a,b)
local c=YanWuItemWithNameIcon:new()
c:setItemInfo(b,150,"formation")
c.lbName:setPositionY(c.lbName:getPositionY()-22)
c.lbName:setPositionX(c.lbName:getPositionX()-15)
if(b["progress_level"]>0)then
c.lbName:setText(string.format(lang("translate_3415"),b["dbItem"]["name"],b["progress_level"]))
end
return c
end
function addItem(a,b)
a.item=b
a:removeItem()
a._icon=a:_createIcon(b)
a._icon:setPositionY(a._icon:getPositionY()+5)
a._ui:addChild(a._icon)
a._label_level:setText(b["reinforce_level"])
g.util.addLabelStroke(a._label_level,ccc3(0x55,0x3a,0x1d),1)
a:setImageDesVisible(false)
end
_B(_M,"removeItem",4178,"setImageDesVisible",2173,"getUI",75)
function _addLock(a)
a.lock=HeroYanWuSlotLock:new()
a.lock:setOpenLevel(a.openLevel)
a._ui:addChild(a.lock)
end
function setIndex(a,b)
a.index=b
a.openLevel=g.mainData.userdata.hero_yanWu_map[b]
if(a:isOpen()==false)then
a:_addLock()
else
a:_addIconPlus()
end
end
_B(_M,"_addImageDes",7418,"_addIconPlus",3214)
function _creatIconPlus(a)
local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))
b:setPosition(ccp(70,70))
b:loadTexture("jsonUI/publicSource/icon/public_icon_plus.png")
return b
end
_B(_M,"isOpen",1222) end)
_R("game/modules/heroFormation/component/HeroYanWuSlotGroup",function(...) module(...,seeall("lib.Class"),_PS)
SLOT_NUM=4
HeroConst=_RC"HeroConst"
FormationUtil=_RM"heroFormation.FormationUtil"
UIEffectUtil=_RU"UIEffectUtil"
HeroYanWuSlot=_RM"heroFormation.component.HeroYanWuSlot"
currentPosition=nil
jsonUI=nil
updateCallback=nil
_B(_M,"regNote",6593,"removeNote",5731,"onToRedOk",5074,"onAdvanceOk",824,"onBagChange",3747,"onHeroOnOK",4561,"update",804,"updateSlot",3312,"onAddYanWu",6170,"onRemoveSpirit",2497)
function onTransferSpirit(a,b)a:onAddYanWu(b)end
_B(_M,"ctor",3021,"dispose",1288,"regSlot",7189,"createEventTable",4709,"createTabSound",3942,"checkSlots",3603,"checkSlot",5470,"setCurrentPosition",7155,"slotClear",3067,"getSlot",1522,"slotAddItem",2326,"slotRemoveItem",1853,"onTouchSlot",8004,"setHeroInfo",5336) end)
_R("game/modules/heroFormation/component/attr/AttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
_B(_M,"ctor",152,"initLayout",3889)
function setHtid(a,b)
local c=g.databaseManager.heroReader:getRowById(b)
for d,e in ipairs(c.show_base_attr)do
local f=g.databaseManager.affixReader:getName(e)
local h=c.base_attrs_map[e]
a:setLabel(d,f,h)
end
local i=g.databaseManager.heroInterfaceReader:getRowById(1)["tri_attr_base"]
for j=1,3 do
local k=i[j]
local l=g.databaseManager.affixReader:getName(k)
local m=c.base_attrs_map[k]or 0
a:setLabel(j+4,l,m)
end
end
_B(_M,"setHeroInfo",7384,"setLabel",5490,"update",2,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/AttrItemAura",function(...) module(...,_SU"BaseUI",_PS)
AttrItemUnionItem=_RM"heroFormation.component.attr.AttrItemUnionItem"
HeroUtil=_RM"hero.HeroUtil"
_titleLbl=nil
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_skill")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titleLbl=a.panel:getUIByName("Label_title")
a._titleLbl:setText(lang("ui_3565"))
a._container=a.panel:getUIByName("Panel_container")
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_aura.png")
end
function setHeroInfo(a,b)
a.heroInfo=b
a.record=b["record"]
a:_setAuraUseLabel(true)
end
function setRecord(a,b)a.record=b a:_setAuraUseLabel(false)end
_B(_M,"_getColor",4515,"_creatLabelName",4894,"_creatLabelDes",7389)
function _setAuraUseLabel(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
local d=a.record["aura_id"]
local e={}
if b then
e=a.heroInfo:getAuraInfo()
end
for f=1,#d do
local h=g.databaseManager.heroAuraReader:getRowById(d[f])
local i=false
for j,k in ipairs(e)do
if k==d[f]then
i=true
break
end
end
local l,m=a:_getColor(i)
local n=a:_creatLabelName(m,h["name"])
a._container:addChild(n)
local o=a:_creatLabelDes(l,h["des"],h["des_name"])
a._container:addChild(o)
c=c+o:getTextHeight()+10
n:setPosition(ccp(15,c))
o:setPosition(ccp(135,c))
end
c=c+3
a.titlePanel:setPositionY(c)
local p=10
local q,r=a.panel:getSize().width,c+a.titlePanel:getSize().height
a:setSize(CCSize(q,r+p))
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/AttrItemAuraItem",function(...) module(...,_SU"BaseUI",_PS)
HeroIcon=_RM"heroUnion.component.HeroIcon"
HeroUtil=_RM"hero.HeroUtil"
_B(_M,"ctor",152,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_auraItem")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.label_des=a.panel:getUIByName("Label_attr")
a.listview=a.panel:getUIByName("ListView_show")
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_bg_light=a.panel:getUIByName("Image_bg_light")
a.image_flag=a.panel:getUIByName("Image_flag")
a.image_flag_light=a.panel:getUIByName("Image_flag_light")
a.panle_attr=a.panel:getUIByName("Panel_attr")
a.panle_attr:setVisible(false)
a:setSize(CCSize(490,200))
end
function setHeroInfo(a,b,c)
a.heroInfo=b
a.record=g.databaseManager.heroAuraReader:getRowById(c)
a.label_name:setText(a.record["name"])
a:addIcon()
local d=a.record["des"]or""
if(a.record["des_name"])then
d=string.gsub(d,"%[name%]",a.record["des_name"])
end
a.label_des:setText(d)
end
_B(_M,"setState",6732)
function addIconEvnet(a,b,c)
local function d(b,d)
if d==TOUCH_EVENT_ENDED then
if c==1 then
local e=a.record["group_user_id"]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="hero",data=e})
return
end
if#a.record["condition_ids"]==a.record["condition_num"]then
local f=0
if c~=1 then
f=a.record["condition_ids"][c-1]
end
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="hero",data=f})
else
g.moduleManager.open(g.panelNameConst.heroAuraDetailPanel,a.record["id"])
end
end
end
b:setTouchEnabled(true)
b:addTouchEventListener(d)
end
function addIcon(a)
local b=40
local c=nil
local d=0
for e,f in ipairs(a.record["condition_ids"])do
if HeroUtil:getHasHero(f)then
d=d+1
end
end
for g,h in ipairs(a.record["condition_icon"])do
local i=HeroIcon:new()
i:setIconHeadPic("hero/"..h)
i:setIconQuality(a.record["icon_quality"][g])
i:addIconTag(a.record["icon_tag"][g])
i:setType(80)
a:addIconEvnet(i,g)
local j=false
if g==1 then
j=true
else
if g<=d+1 then
j=true
end
end
if(j==false)then i:setOpacity(150)end
a.listview:pushBackCustomItem(i)
end
end
_B(_M,"_getHeroIconState",747,"dispose",2) end)
_R("game/modules/heroFormation/component/attr/AttrItemAwake",function(...) module(...,_SU"BaseUI",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_skill")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titleLbl=a.panel:getUIByName("Label_title")
a._titleLbl:setText(lang("hero_attr_title_awake"))
a._container=a.panel:getUIByName("Panel_container")
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_zhuanshubaowu.png")
end
_B(_M,"_creatLabelName",4894)
function _creatLabelDes(a,b)
local c,d=g.richTextUtil:hypertextToTable(b)
local e=g.richTextUtil:createRichTextFromTable(c,CCSize(300,0),d)
e:setAnchorPoint(ccp(0,0))
return e
end
function setHtid(a,b)local c=g.databaseManager.heroReader:getRowById(b)a:setRecord(c)end
function setHeroInfo(a,b)a:setRecord(b["record"])a:setState(b:isEnableAwakeArm())end
function setRecord(a,b)
a._container:removeAllChildrenWithCleanup(true)
a.label_des=nil
local c=0
local d=b["awake_arm"][1]
if(d)then
local e=b["awake_gift"]
local f,h=e[1],e[2]
local i=g.databaseManager.herogiftReader:getRowById(f)
local j=string.format(lang("hero_attr_content_awake_1"),i["name"],h,i["des"])
local k=string.format("<><tp=1,c=%s,fs=22,>%s@|","cebaad",j)
a.label_des=a:_creatLabelDes(k)
a._container:addChild(a.label_des)
c=c+a.label_des:getTextHeight()
a.label_des:setPosition(ccp(125,c))
local l=g.itemFactory:getRecord(d)
a.label_name=a:_creatLabelName(ccc3(g.qualityColourConst.getColourByQualityId(l["quality"])),l["name"])
a._container:addChild(a.label_name)
c=c+30
a.label_name:setPosition(ccp(125,c))
a.icon=a:_createItemIcon(d)
a.icon:setAnchorPoint(ccp(0,1))
a.icon:setPosition(ccp(20,c+5))
a._container:addChild(a.icon)
else
local m=Label:create()
m:setColor(ccc3(0xec,0xd7,0xb7))
m:setFontSize(22)
m:setAnchorPoint(ccp(0.5,1))
a._container:addChild(m)
m:setText(lang("hero_attr_content_awake_none"))
c=c+35
m:setPosition(ccp(225,c))
c=c+20
a.titlePanel:setPositionY(c)
local n=10
local o,p=a.panel:getSize().width,c+a.titlePanel:getSize().height
a:setSize(CCSize(o,p+n))
return
end
c=c+10
a.titlePanel:setPositionY(c)
local q=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+q))
end
function _createItemIcon(a,b)
local c=BaseItemIcon:new()
c:setTemplateId(b,90)
a:addIconEvnet(c,b,"item")
return c
end
function addIconEvnet(a,b,c,d)
local function e(a,b)
if b==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(58)
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type=d,data=c})
end
end
b:setTouchEnabled(true)
b:addTouchEventListener(e)
end
function setState(a,b)
local c=nil
if(b)then
c=ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))
else
c=ccc3(0xec,0xd7,0xb7)
end
if(a.label_des)then
a.label_des:setColor(c)
end
end
_B(_M,"createInstance",239) end)
