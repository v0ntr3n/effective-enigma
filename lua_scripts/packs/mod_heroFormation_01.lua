local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local
_SU=_P.su local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R(
"game/modules/heroFormation/AutoStrengthenUIEffectUtil",function()return function(...)module(...,seeall("lib.Class"),
package.seeall)UIEffectUtil=require("ui.UIEffectUtil")FormationTipUtil=require(
"game.modules.heroFormation.FormationTipUtil")arm2Slot=require("game.consts.HeroConst").arm2Slot
yijianqianghuaTX_zhuangbei="autoStrengthen/yijianqianghuaTX_zhuangbei"yijianqianghuaTX_shuzi=
"autoStrengthen/yijianqianghuaTX_shuzi"yijianqianghuaTX_baiping="autoStrengthen/yijianqianghuaTX_baiping"
touxiangkuang_up="MagicEffect/touxiangkuang_up"function regUI(self,ui)self.jsonUI=ui self:initLayout()self:loadRes()end
function initLayout(self)for i=1,4 do self[string.format("image_slot%s",i)]=self.jsonUI:getUIByName(string.format(
"Image_slot%s",i))self["label_attr"..i]=self.jsonUI:getUIByName(string.format("Label_%sNum",i))end end function loadRes(
self)g.assetManager:loadRes(yijianqianghuaTX_zhuangbei)g.assetManager:loadRes(yijianqianghuaTX_shuzi)g.assetManager:loadRes(
yijianqianghuaTX_baiping)g.assetManager:loadRes(touxiangkuang_up)end function removeRes(self)g.assetManager:removeRes(
yijianqianghuaTX_zhuangbei)g.assetManager:removeRes(yijianqianghuaTX_shuzi)g.assetManager:removeRes(
yijianqianghuaTX_baiping)g.assetManager:removeRes(touxiangkuang_up)end function setAttr(self,t)self.t=t end function
play(self,callback_finish)self.callback_finish=callback_finish self:removeAttrPanel()self:setLabelOldValue()self:playArmSlotEffect()
self:playAttrView()end function stop(self)self.callback_finish=nil self.data=nil self.attr_last=nil self.attr_now=nil g.numberUtil:killAllMotions()
self:removeAttrPanel()end function setLabelOldValue(self)for i=1,4 do local label=self["label_attr"..i]label:setText(
self.attr_last[i])end end function playLabelRoll(self)for i=1,4 do local label=self["label_attr"..i]if(self.attr_last[i]
<self.attr_now[i])then local data={["label"]=label,["startNumber"]=self.attr_last[i],["endNumber"]=self.attr_now[i],[
"motionTime"]=0.5,["motionSection"]=10,["maxScale"]=1.3}g.numberUtil:numberMotion(data)end end end function
playArmSlotEffect(self)local list={}for _,type in ipairs(self.data["type_list"])do table.insert(list,arm2Slot[type])end
for _,index in ipairs(list)do local node=self["image_slot"..index]local armature=UIEffectUtil:playArmatureOnce(
"yijianqianghuaTX_zhuangbei",nil,ccp(40,40),0,node,10)armature:setScale(0.8)end AudioEngine.playEffectByID(429)end
function playAttrView(self)self.panel=g.baseJsonUI:new("UI_heroFormation_autostrengthen_panel")if self.panel.setTouchEnabled
then self.panel:setTouchEnabled(false)end g.layerManager.alertLayer:addChild(self.panel)local panel=self.panel:getUIByName(
"Panel_full")if panel and panel.setTouchEnabled then panel:setTouchEnabled(false)end panel:setVisible(false)UIEffectUtil:delayDoCallback(
self.panel,35,function()panel:setVisible(true)AudioEngine.playEffectByID(24)end)UIEffectUtil:playFadeOut(self.panel:getUIByName(
"Image_bg"),122,142)UIEffectUtil:playFadeOut(self.panel:getUIByName("Image_des"),122,142)UIEffectUtil:playFadeOut(self.panel:getUIByName(
"Label_masterDes"),122,142)UIEffectUtil:playFadeOut(self.panel:getUIByName("Label_masterLv"),122,142)self.panel:getUIByName(
"Image_bg"):setVisible(true)self.panel:getUIByName("Image_des"):setVisible(true)self.panel:getUIByName("Label_masterDes"):setVisible(
true)self.panel:getUIByName("Label_masterLv"):setVisible(true)UIEffectUtil:delayDoCallback(self.panel,142,function()
FormationTipUtil:showFcTip()self:playLabelRoll()end)UIEffectUtil:delayDoCallback(self.panel,187,function()local cb=self.callback_finish
self.callback_finish=nil self:removeAttrPanel()if cb then cb()end end)UIEffectUtil:playArmatureOnce(
"yijianqianghuaTX_baiping",nil,ccp(g.config.fixSize.width/2,768/2),30,self.panel,10)for i=1,4 do local data=self.data[
"attr"][i]local label=self.panel:getUIByName(string.format("Label_attr%s",i))if(data)then label:setVisible(true)g.util.addLabelStrokeHex(
label,"000000")label:setText(self:getAttrStr(data[1],data[2]))UIEffectUtil:playArmatureOnce("yijianqianghuaTX_shuzi",nil,
ccp(50,0),38,label,10)UIEffectUtil:playMoveTo(label,123,146,ccp(820,490),function()label:setVisible(false)end)else label:setVisible(
false)end end local bg_height=165 local is_show_master=nil local master_level=self.data["level"]if(master_level and
master_level>0)then is_show_master=true bg_height=bg_height+135 self.panel:getUIByName("Label_masterLv"):setText(
master_level)g.util.addLabelStrokeHex(self.panel:getUIByName("Label_masterLv"),"000000")g.util.addLabelStrokeHex(self.panel:getUIByName(
"Label_masterDes"),"000000")local attr_matster=g.databaseManager.lvUpMasterReader:getAttr(1,master_level)for i=1,4 do
local data=attr_matster[i]local label=self.panel:getUIByName(string.format("Label_masterAttr%s",i))if(data)then label:setVisible(
true)g.util.addLabelStrokeHex(label,"000000")label:setText(self:getAttrStr(data[1],data[2]))UIEffectUtil:playArmatureOnce(
"yijianqianghuaTX_shuzi",nil,ccp(50,0),38,label,10)UIEffectUtil:playMoveTo(label,123,146,ccp(470,310),function()label:setVisible(
false)end)else label:setVisible(false)end end else self.panel:getUIByName("Panel_strengthenBg"):setVisible(false)end
local gift_list=self.data["gift_list"]local len=#gift_list if(len>0)then bg_height=bg_height+150*len/4 if(not
is_show_master)then self.panel:getUIByName("Panel_gift"):setPositionY(240)end for i=1,4 do local data=gift_list[i]if(
data)then local label=self:_creatLabelGift(data)self.panel:getUIByName("Panel_giftCell"..i):addChild(label)UIEffectUtil:playMoveTo(
label,123,146,ccp(470,310),function()label:setVisible(false)end)end end end self.panel:getUIByName("Image_bg"):setSize(
CCSize(450,bg_height))end function _creatLabelGift(self,data)local id,gift_id=data["id"],data["gift_id"]local record=g.itemFactory:getRecord(
id)local gift=g.databaseManager.herogiftReader:getRowById(gift_id)local str=string.format("<tp=2,c=%s,fs=24,>%s@|",g.qualityColourConst.colorStringTable[
record["quality"]],record["name"])..lang("heroFormation_18")..string.format("<tp=2,c=2ff135,fs=24,>%s %s@|",gift["name"],
gift["des"])local tRich,defProp=g.richTextUtil:hypertextToTable(str)defProp["isStroke"]=true defProp["StrokeColor"]=ccc3(
0x00,0x00,0x00)defProp["StrokeSize"]=1 local label=g.richTextUtil:createRichTextFromTable(tRich,nil,defProp)label:setAnchorPoint(
ccp(0.5,0))return label end function getAttrStr(self,key,value)local name=g.databaseManager.affixReader:getAffixNameById(
key)local v=g.databaseManager.affixReader:getShowValue(key,value)return string.format("%s:%s",name,v)end function
removeAttrPanel(self)if(self.panel)then self.panel:removeFromParentAndCleanup(true)self.panel=nil end end function
dispose(self)self:stop()self:removeRes()end end end,true)_R("game/modules/heroFormation/FormationDetailUnionView",
function()return function(...)module(...,seeall("lib.Class"),package.seeall)UNION_NUM=14 function ctor(self,options,args)
self:initLayout()end function initLayout(self)self.panel=g.baseJsonUI:new("UI_heroFormation_hero_union")for i=1,
UNION_NUM do local name=string.format("label_union%s",i)self[name]=self.panel:getUIByName(string.format("Label_bind%s",i))
self[name]:setText(" ")self[name]:setFontSize(16)self[name]:setPositionX((i%2==1)and 60 or 180)end end function
clearUnion(self)for i=1,UNION_NUM do local name=string.format("label_union%s",i)self[name]:setText(" ")self[name]:setScale(
1)end end function updateUnion(self,heroInfo)self:clearUnion()local index=0 for i,info in ipairs(heroInfo["unionInfo"][
"union_hero_list"])do index=index+1 self:_setUnionLabel(index,info)end for i,info in ipairs(heroInfo["unionInfo"]:getShowArmUnion())
do index=index+1 self:_setUnionLabel(index,info)end end function _setUnionLabel(self,index,info)local label=self[string.format(
"label_union%s",index)]if not label or not info or not info["record"]then return end local record=info["record"]local c1
=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))local c2=ccc3(g.colorConst.getRGB(g.colorConst.color_a1938a))label:setText(
record["name"])label:setScale(1)local w=label:getContentSize().width if w>110 then label:setScale(110/w)end if(info[
"state"])then label:setColor(c1)else label:setColor(c2)end end end end,true)_R(
"game/modules/heroFormation/FormationDetailView",function()return function(...)module(...,seeall("lib.Class"),package.seeall)
HeroArmSlotGroup=require("game.modules.heroFormation.component.HeroArmSlotGroup")FormationProxy=require(
"game.modules.formation.FormationProxy")ArmProxy=require("game.modules.arm.ArmProxy")AttrCalculateUtil=require(
"game.modules.heroFormation.AttrCalculateUtil")BaseSkillIcon=require("game.struct.icon.BaseSkillIcon")BaseCountryIcon=
require("game.struct.icon.BaseCountryIcon")BaseCareerIcon=require("game.struct.icon.BaseCareerIcon")BaseItemIcon=require(
"game.struct.itemIcon.BaseItemIcon")HeroProxy=require("game.modules.hero.HeroProxy")UIEffectUtil=require(
"ui.UIEffectUtil")FormationDetailViewUIEffectUtil=require("game.modules.heroFormation.FormationDetailViewUIEffectUtil")
AutoStrengthenUIEffectUtil=require("game.modules.heroFormation.AutoStrengthenUIEffectUtil")LihuiSprite=require(
"ui.lihui.LihuiSprite")FcStrengthenUtil=require("game.modules.fcStrengthen.FcStrengthenUtil")FormationUtil=require(
"game.modules.heroFormation.FormationUtil")HeroSpiritSlotGroup=require(
"game.modules.heroFormation.component.HeroSpiritSlotGroup")HeroYanWuSlotGroup=require(
"game.modules.heroFormation.component.HeroYanWuSlotGroup")HeroBrochureSlotGroup=require(
"game.modules.heroFormation.component.HeroBrochureSlotGroup")HeroBingFuSlotGroup=require(
"game.modules.heroFormation.component.HeroBingFuSlotGroup")HeroBingShuSlotGroup=require(
"game.modules.heroFormation.component.HeroBingShuSlotGroup")HeroJobSkillSlotGroup=require(
"game.modules.heroFormation.component.HeroJobSkillSlotGroup")PetArmatureView=require(
"game.modules.pet.component.PetArmatureView")PlayerTitleIcon=require("ui.PlayerTitleIcon")FormationDetailUnionView=
require("game.modules.heroFormation.FormationDetailUnionView")FormationDetailViewRightCell=require(
"game.modules.heroFormation.FormationDetailViewRightCell")HeroFormationDetailAuraItem=require(
"game.modules.heroFormation.component.HeroFormationDetailAuraItem")HeroSoulStoneSlotGroup=require(
"game.modules.heroFormation.component.HeroSoulStoneSlotGroup")HeroSoulJadeSlotGroup=require(
"game.modules.heroFormation.component.HeroSoulJadeSlotGroup")function ctor(self,options)super.ctor(self,options)self.motion_id_map
={}self:initLayout()self:playUIEffect(options)self.proxy=self.FormationProxy:ins()self.armProxy=self.ArmProxy:ins()self:addPlayerTitle()
self.can_touch_panle_hero=true end function dispose(self)g.guideManager:unregister(self)self.formationScene=nil self.petArmatrueView:dispose()
self:clearArmatureRes()self.armSlotGroup:dispose()self.spiritSlotGroup:dispose()self.yanWuSlotGroup:dispose()self.brochureSlotGroup:dispose()
self.bingFuSlotGroup:dispose()self.bingShuSlotGroup:dispose()self.jobSkillSlotGroup:dispose()self.hunShiSlotGroup:dispose()
self.hunYuSlotGroup:dispose()self.autoStrengthenUIEffectUti:dispose()self:removeHeroSound()self.ui:removeFromParentAndCleanup(
true)end function playUIEffect(self,flag)if(flag==nil)then self:_playEffect()end end function moveEndPlayUIEffect(self)
self:_playEffect()end function _playEffect(self)if(self.formationDetailViewUIEffectUtil==nil)then self.formationDetailViewUIEffectUtil
=self.FormationDetailViewUIEffectUtil:new()self.formationDetailViewUIEffectUtil:regUI(self.ui)end self.formationDetailViewUIEffectUtil:play()
self.can_touch_panle_hero=false UIEffectUtil:delayDoCallback(self.panel_hero,55,function()self.can_touch_panle_hero=true
end)end function initLayout(self)self.ui=g.baseJsonUI:new("UI_heroFormation_hero3")self.listView_right=self.ui:getUIByName(
"ListView_right_attrs")local formationDetailViewRightCell=FormationDetailViewRightCell:new()self.listView_right:pushBackCustomItem(
formationDetailViewRightCell)formationDetailViewRightCell:setData({parent=self})self.ui:addEvent(self:createEventTable())
self.ui:addTouchBeginSoundMap(self:createTabSound())self.panel_hero=self.ui:getUIByName("Panel_touch")self.label_name=
self.ui:getUIByName("Label_heroName")self.button_equip=self.ui:getUIByName("Button_equip")self.button_fashion=self.ui:getUIByName(
"Button_fashion")self.button_morale=self.ui:getUIByName("Button_morale")self.label_job=self.ui:getUIByName(
"Label_jobname")self.image_job=self.ui:getUIByName("Image_2")self.button_soulSkill=self.ui:getUIByName(
"Button_soulSkill")self.button_equip_spirit=self.ui:getUIByName("Button_equip_spirit")self.button_hero=self.ui:getUIByName(
"Button_hero")self.image_bgRight=self.ui:getUIByName("Image_bgRight")self.button_heroSkin=self.ui:getUIByName(
"Button_heroSkin")self.panel_brochure=self.ui:getUIByName("Panel_brochure")self.panel_bingfu=self.ui:getUIByName(
"Panel_bingfu")self.panel_bingShu=self.ui:getUIByName("Panel_bingshu")self.panel_jobSkill=self.ui:getUIByName(
"Panel_jobskill")self.panel_hunshi=self.ui:getUIByName("Panel_hunshi")self.panel_hunyu=self.ui:getUIByName("Panel_hunyu")
self.img_pill=self.ui:getUIByName("Image_pill")self.img_pill:setVisible(false)self.panel_career=self.ui:getUIByName(
"Panel_career")self.panel_country=self.ui:getUIByName("Panel_country")self.panel_cut=self.ui:getUIByName("Panel_cut")
self.image_arrow_levelUp=self.ui:getUIByName("Image_arrow_levelUp")self.image_arrow_progress=self.ui:getUIByName(
"Image_arrow_progress")self.image_arrow_awake=self.ui:getUIByName("Image_arrow_awake")self.moraleBg=self.ui:getUIByName(
"Image_moraleBg")self.moraleLab=self.ui:getUIByName("Label_morale")self.moraleBg:setVisible(false)self.image_arrow_levelUp:setScale(
0.8)self.image_arrow_progress:setScale(0.8)self.image_arrow_awake:setScale(0.8)UIEffectUtil:playFloat(self.image_arrow_levelUp,
ccp(0,-10),ccp(0,10),0.5)UIEffectUtil:playFloat(self.image_arrow_progress,ccp(0,-10),ccp(0,10),0.5)UIEffectUtil:playFloat(
self.image_arrow_awake,ccp(0,-10),ccp(0,10),0.5)self.panel_pet=self.ui:getUIByName("Panel_pet")self.petArmatrueView=
PetArmatureView:new()self.panel_pet:addChild(self.petArmatrueView)self:setLabelStroke()self:addEventPanelHero()self.formationDetailUnionView
=FormationDetailUnionView:new()self.listView_union:pushBackCustomItem(self.formationDetailUnionView.panel)self:initArmSlotGroup()
self.autoStrengthenUIEffectUti=AutoStrengthenUIEffectUtil:new()self.autoStrengthenUIEffectUti:regUI(self.ui)self.skill_slot_armature
=UIEffectUtil:playArmature("touxiangkuang_up",nil,ccp(0,0),0,self.skill_slot3,10)self.skill_slot_armature:setScale(0.6)
self.skill_slot_armature:setVisible(false)if(g.SDKUtil.getAppleReviewState())then self.ui:getUIByName(
"Button_fashionChange"):setVisible(false)self.button_heroSkin:setVisible(false)end self.image_heroSkinRed=self.ui:getUIByName(
"Image_heroSkinRed")self.image_fashionRed=self.ui:getUIByName("Image_fashionRed")self.panel_arm=self.ui:getUIByName(
"Panel_arm")self.panel_spirit=self.ui:getUIByName("Panel_spirit")self.panel_yanwu=self.ui:getUIByName("Panel_yanwu")self.image_spiritRed
=self.ui:getUIByName("Image_spiritRed")self.image_moraleRed=self.ui:getUIByName("Image_moraleRed")self.image_yanwuRed=
self.ui:getUIByName("Image_yanwuRed")self.image_yanwuRed:setVisible(false)self.is_show_panel_spirit=false self.is_show_panel_yanwu
=false self:initYanWuSlotGroup()self:initSpiritSlotGroup()self:initBrochureSlotGroup()self:initBingFuSlotGroup()self:initBingShuSlotGroup()
self:initJobSkillSlotGroup()self:initHunShiSlotGroup()self:initHunYuSlotGroup()self.button_yanwu=self.ui:getUIByName(
"Button_yanwu")self.button_spirit=self.ui:getUIByName("Button_spirit")if(g.mainData.userdata.yanwu_close)then self.button_yanwu:setVisible(
false)else local node_195=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_195)self.button_yanwu:setVisible(
g.mainData.userdata:getButtonShowPreLevel()>=node_195["require_lv"])end if(g.mainData.userdata.spirit_close)then self.button_spirit:setVisible(
false)else local node_68=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_68)self.button_spirit:setVisible(
g.mainData.userdata:getButtonShowPreLevel()>=node_68["require_lv"])end self.button_morale=self.ui:getUIByName(
"Button_morale")if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_139)then self.button_morale:setVisible(
true)self:updateMoraleRed()else self.button_morale:setVisible(false)self.ui:getUIByName("Button_fashionChange"):setPositionX(
self.button_morale:getPositionX())end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_151)then self.button_soulSkill:setVisible(
true)else self.button_soulSkill:setVisible(false)end self:initImageFc()self.panel_playerTitle=self.ui:getUIByName(
"Panel_playerTitle")self.image_equip_xuanzhong=self.ui:getUIByName("Image_equip_xuanzhong")self.image_train_xuanzhong=
self.ui:getUIByName("Image_train_xuanzhong")self.image_equip_xuanzhong:setVisible(false)self.image_train_xuanzhong:setVisible(
false)self.button_train=self.ui:getUIByName("Button_train")end function initImageFc(self)self.image_fcBg=self.ui:getUIByName(
"Image_fcBg")self.ui:getUIByName("Image_fc"):loadTexture("jsonUI/publicSource/word/public_word_zhanli.png")self.image_fcBg_num
=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)self.image_fcBg_num:setPosition(ccp(-80,-12))self.image_fcBg:addChild(
self.image_fcBg_num)end function setLabelStroke(self)g.util.addLabelStrokeHex(self.label_name,"11223b")g.util.addLabelStrokeHex(
self.label_level,"4b1313")g.util.addLabelStrokeHex(self.label_ziZhi,"4b1313")g.util.addLabelStrokeHex(self.ui:getUIByName(
"Label_level"),"4b1313")g.util.addLabelStrokeHex(self.ui:getUIByName("Label_qualification"),"4b1313")g.util.addLabelStrokeHex(
self.ui:getUIByName("Label_upgrade_level"),"4b1313")g.util.addLabelStrokeHex(self.label_name1,"421f1b")g.util.addLabelStrokeHex(
self.label_name2,"421f1b")g.util.addLabelStrokeHex(self.label_name3,"421f1b")g.util.addLabelStrokeHex(self.label_name4,
"421f1b")g.util.addLabelStrokeHex(self.label_job,"390e01",2)end function clearRemindArrow(self)self.image_arrow_levelUp:setVisible(
false)self.image_arrow_progress:setVisible(false)self.image_arrow_awake:setVisible(false)end function updateRemindArrow(
self)self:clearRemindArrow()if(g.mainData.userdata:isOpenHeroAwake()and self.heroInfo["record"]["hero_awake_open"]==1
and self.HeroProxy:ins():isCanAwake(self.heroInfo))then self.image_arrow_awake:setVisible(true)elseif(self.heroInfo:isCanProgress()
and self.HeroProxy:ins():isHeroCanProgress(self.heroInfo))then self.image_arrow_progress:setVisible(true)elseif(self.heroInfo[
"isProtagonist"]==false and self.HeroProxy:ins():isHeroCanLevelUp(self.heroInfo))then self.image_arrow_levelUp:setVisible(
true)end end function clearUnion(self)self.formationDetailUnionView:clearUnion()end function updateUnion(self)self.formationDetailUnionView:updateUnion(
self.heroInfo)end function updateAura(self)if#self.heroInfo["record"]["aura_id"]>0 then if not self.auraItem then self.auraItem
=self.HeroFormationDetailAuraItem:new()self.listView_right:pushBackCustomItem(self.auraItem)end self.auraItem:setHeroInfo(
self.heroInfo,self)else if self.auraItem then self.listView_right:removeItem(1)self.auraItem=nil end end end function
clearAura(self)if self.auraItem then self.listView_right:removeItem(1)self.auraItem=nil end end function
createEventTable(self)local t={}t["Button_heroSkin"]=function()self:onButtonSkinChange()end t["Button_fashion"]=function()
self:onButtonChange()end t["Panel_career"]=function()self:onTouchCareerPanel()end t["Button_hero"]=function()self:onButtonHero()
end t["Button_equip"]=function()self:onButtonEquip()end t["Button_fashionChange"]=function()self:onButtonFashionChange()
end t["Button_yanwu"]=function()self:onButtonYanWu()end t["Button_spirit"]=function()self:onButtonSpirit()end t[
"Button_equip_spirit"]=function()self:onButtonAddSpirits()end t["Button_train"]=function()self:onButtonTrain()end t[
"Button_morale"]=function()self:onButtonMorale()end t["Button_soulSkill"]=function()g.moduleManager.open(g.panelNameConst.soulSkillPanel,
self.heroInfo and self.heroInfo["formationPos"])end return t end function createTabSound(self)local tab={}tab[
"Button_equip"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_fashion"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab[
"Button_hero"]=2 tab["Button_fashionChange"]=2 tab["Button_yanwu"]=2 tab["Button_spirit"]=2 tab["Button_equip_spirit"]=2
tab["Button_train"]=2 tab["Button_morale"]=2 tab["Button_soulSkill"]=2 tab["Button_heroSkin"]=2 return tab end function
onButtonTrain(self)self.image_train_xuanzhong:setVisible(true)local t={}t["callback_close"]=function()self.image_train_xuanzhong:setVisible(
false)end t["heroInfo"]=self.heroInfo local pnc=(TMContext and TMContext.isActive and TMContext.isActive()and g.panelNameConst_TM)
or g.panelNameConst g.moduleManager.open(pnc.formationDetailViewTrainPanel,t)end function onButtonEquip(self)self.image_equip_xuanzhong:setVisible(
true)local t={}t["callback_strength"]=function()self:onButtonStrength()end t["callback_armMaster"]=function()self:onButtonArmMaster()
end t["callback_addArms"]=function()self:onButtonAddArms()end t["callback_autoAdvance"]=function()self:onButtonAutoAdvance()end t["callback_autoEvolve"]=function()self:onButtonAutoEvolve()end t["callback_close"]=function()self.image_equip_xuanzhong:setVisible(
false)end t["heroInfo"]=self.heroInfo local pnc=(TMContext and TMContext.isActive and TMContext.isActive()and g.panelNameConst_TM)
or g.panelNameConst g.moduleManager.open(pnc.formationDetailViewEquipPanel,t)end function onButtonStarSoul(self)g.moduleManager.open(
g.panelNameConst.starSoulFormationPanel)end function onButtonBreach(self)if(self.HeroProxy:ins():isCanEnterHeroUpgrade(
self.heroInfo,true))then g.moduleManager.open(g.panelNameConst.heroUpgradePanel,self.heroInfo)end end function
onButtonSpirit(self)if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_68,true)==false)then return end if
self.is_show_panel_yanwu then self.is_show_panel_yanwu=false if self.panel_yanwu then self.panel_yanwu:setVisible(false)
end if self.button_yanwu then self.button_yanwu:loadTextureNormal("jsonUI/uiSource/yanwu/yanwu_in.png")end end self.is_show_panel_spirit
=not self.is_show_panel_spirit self.panel_arm:setVisible(not self.is_show_panel_spirit)self.panel_spirit:setVisible(self.is_show_panel_spirit)
self.button_equip_spirit:setVisible(self.is_show_panel_spirit)self.button_equip:setVisible(not self.is_show_panel_spirit)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_117)==false)then self.panel_brochure:setVisible(false)
else self.panel_brochure:setVisible(true)end if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_128)==
false)then self.panel_bingfu:setVisible(false)else self.panel_bingfu:setVisible(true)end if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_155)==false)then self.panel_bingShu:setVisible(false)else self.panel_bingShu:setVisible(true)end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163)==false)then self.panel_jobSkill:setVisible(false)
else self.panel_jobSkill:setVisible(true)end if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_213)==
false)then self.panel_hunshi:setVisible(false)else self.panel_hunshi:setVisible(true)end if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_235)==false)then self.panel_hunyu:setVisible(false)else self.panel_hunyu:setVisible(true)end if
self.is_show_panel_spirit then self.panel_brochure:setVisible(not self.is_show_panel_spirit)self.panel_bingfu:setVisible(
not self.is_show_panel_spirit)self.panel_bingShu:setVisible(not self.is_show_panel_spirit)self.panel_jobSkill:setVisible(
not self.is_show_panel_spirit)self.panel_hunshi:setVisible(not self.is_show_panel_spirit)self.panel_hunyu:setVisible(not
self.is_show_panel_spirit)end self.ui:getUIByName("Button_train"):setVisible(not self.is_show_panel_spirit)if(self.is_show_panel_spirit)
then self.button_spirit:loadTextureNormal("jsonUI/publicSource/button/public_button_zhuangbei_new.png")else self.button_spirit:loadTextureNormal(
"jsonUI/publicSource/button/public_button_zhanhun_new.png")end self:updateYanWuRed()self:updateButtonYanWu()self:updateSpiritRed()
self:updateButtonFashionChange()self:updateButtonHero()self:updateButtonEquip()self:updateButtonTrain()self:updateButtonMorale()
self:updateLabelJob()end function updateYanWuRed(self)end function onButtonYanWu(self)if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_195,true)==false)then return end if self.is_show_panel_spirit then self.is_show_panel_spirit=
false if self.panel_spirit then self.panel_spirit:setVisible(false)end if self.button_equip_spirit then self.button_equip_spirit:setVisible(
false)end if self.button_spirit then self.button_spirit:loadTextureNormal(
"jsonUI/publicSource/button/public_button_zhanhun_new.png")end end self.is_show_panel_yanwu=not self.is_show_panel_yanwu
self.panel_arm:setVisible(not self.is_show_panel_yanwu)self.panel_yanwu:setVisible(self.is_show_panel_yanwu)self.button_equip:setVisible(
not self.is_show_panel_yanwu)if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_117)==false)then self.panel_brochure:setVisible(
false)else self.panel_brochure:setVisible(true)end if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_128)
==false)then self.panel_bingfu:setVisible(false)else self.panel_bingfu:setVisible(true)end if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_155)==false)then self.panel_bingShu:setVisible(false)else self.panel_bingShu:setVisible(true)end
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163)==false)then self.panel_jobSkill:setVisible(false)
else self.panel_jobSkill:setVisible(true)end if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_213)==
false)then self.panel_hunshi:setVisible(false)else self.panel_hunshi:setVisible(true)end if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_235)==false)then self.panel_hunyu:setVisible(false)else self.panel_hunyu:setVisible(true)end if
self.is_show_panel_yanwu then self.panel_brochure:setVisible(not self.is_show_panel_yanwu)self.panel_bingfu:setVisible(
not self.is_show_panel_yanwu)self.panel_bingShu:setVisible(not self.is_show_panel_yanwu)self.panel_jobSkill:setVisible(
not self.is_show_panel_yanwu)self.panel_hunshi:setVisible(not self.is_show_panel_yanwu)self.panel_hunyu:setVisible(not
self.is_show_panel_yanwu)end self.ui:getUIByName("Button_train"):setVisible(not self.is_show_panel_yanwu)if(self.is_show_panel_yanwu)
then self.button_yanwu:loadTextureNormal("jsonUI/publicSource/button/public_button_zhuangbei_new.png")else self.button_yanwu:loadTextureNormal(
"jsonUI/uiSource/yanwu/yanwu_in.png")end self:updateYanWuRed()self:updateButtonSpirit()self:updateSpiritRed()self:updateButtonFashionChange()
self:updateButtonHero()self:updateButtonEquip()self:updateButtonTrain()self:updateButtonMorale()self:updateLabelJob()end
function updateButtonYanWu(self)local node_195=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_195)
local lv_open=g.mainData.userdata:getButtonShowPreLevel()>=node_195["require_lv"]if(not self.is_show_panel_spirit)and(
not g.mainData.userdata.yanwu_close)and lv_open and self.heroInfo then self.button_yanwu:setVisible(true)else self.button_yanwu:setVisible(
false)end end function updateButtonSpirit(self)local node_68=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_68)
local lv_open=g.mainData.userdata:getButtonShowPreLevel()>=node_68["require_lv"]if(not self.is_show_panel_yanwu)and(not
g.mainData.userdata.spirit_close)and lv_open and self.heroInfo then self.button_spirit:setVisible(true)else self.button_spirit:setVisible(
false)end end function onButtonHero(self)if(self.heroInfo==nil)then return end if(self.heroInfo["record"]["lh_id"]==nil)
then return end self:removeHeroView()g.mainData.configData:setConfig("hero_show_lihui",not g.mainData.configData:getConfig(
"hero_show_lihui"))if(g.mainData.configData:getConfig("hero_show_lihui"))then self:addLihuiSprite()else self:addArmature()
end self:updateButtonHero()end function updateButtonHero(self)if(self.heroInfo and self.heroInfo["record"]["lh_id"])then
self.button_hero:setVisible(true)if(g.mainData.configData:getConfig("hero_show_lihui"))then self.button_hero:loadTextureNormal(
"jsonUI/publicSource/button/public_button_xiaoren.png")else self.button_hero:loadTextureNormal(
"jsonUI/publicSource/button/public_button_lihui.png")end else self.button_hero:setVisible(false)end end function
onTouchUnionPanel(self)g.guideManager:nextStep(self._guideDto)if(self.heroInfo and self.heroInfo:getUnionNum()>0)then
local pnc=(TMContext and TMContext.isActive and TMContext.isActive()and g.panelNameConst_TM)or g.panelNameConst g.moduleManager.open(
pnc.formationHeroUnion,self.heroInfo)end end function onTouchAuraPanel(self)local pnc=(TMContext and TMContext.isActive
and TMContext.isActive()and g.panelNameConst_TM)or g.panelNameConst g.moduleManager.open(pnc.heroAuraPanel,self.heroInfo)
end function onTouchCareerPanel(self)if(self.heroInfo)then local pnc=(TMContext and TMContext.isActive and TMContext.isActive()
and g.panelNameConst_TM)or g.panelNameConst g.moduleManager.open(pnc.formationHeroCareer)end end function
onTouchDetailAttrPanel(self)if(self.heroInfo)then local pnc=(TMContext and TMContext.isActive and TMContext.isActive()
and g.panelNameConst_TM)or g.panelNameConst g.moduleManager.open(pnc.formationHeroDetailAttr,self.heroInfo)end end
function setCountryIcon(self)if(self.countryIcon==nil)then self.countryIcon=BaseCountryIcon:new()self.countryIcon:setPosition(
ccp(10,2))self.countryIcon:setScale(0.65)self.panel_country:addChild(self.countryIcon)end self.countryIcon:setVisible(
false)if(self.heroInfo)then self.countryIcon:setVisible(true)self.countryIcon:setId(self.heroInfo["record"]["country"])
end end function addCareerIcon(self)self:clearCareerIcon()if(self.heroInfo and self.heroInfo.isProtagonist==false)then
self.career_icon=BaseCareerIcon:new()self.career_icon:setId(self.heroInfo["record"]["career"])self.career_icon:setPosition(
ccp(15,8))self.career_icon:setScale(0.9)self.panel_career:addChild(self.career_icon)end end function clearCareerIcon(
self)if(self.career_icon)then self.career_icon:removeFromParentAndCleanup(true)end self.career_icon=nil end function
addEventPanelHero(self)local last_touch=nil local x=nil local function callback(sender,eventType)if(self.can_touch_panle_hero
==false)then return end if self._guideDto then if eventType==TOUCH_EVENT_ENDED then self:onTouchPanelHero()g.guideManager:nextStep(
self._guideDto)end return end if eventType==TOUCH_EVENT_BEGAN then last_touch=TOUCH_EVENT_BEGAN AudioEngine.playEffectByID(
58)elseif eventType==TOUCH_EVENT_ENDED then if(last_touch==TOUCH_EVENT_BEGAN)then self:onTouchPanelHero()elseif(
last_touch==TOUCH_EVENT_MOVED)then self:onTouchMoveEnd()end last_touch=nil x=nil elseif eventType==TOUCH_EVENT_MOVED
then last_touch=TOUCH_EVENT_MOVED local touchPos=tolua.cast(sender:getTouchMovePos(),"CCPoint")local dis=0 if(x)then dis
=touchPos.x-x self:updateArmaturePos(dis)end x=touchPos.x else if(last_touch==TOUCH_EVENT_BEGAN)then self:onTouchPanelHero()
elseif(last_touch==TOUCH_EVENT_MOVED)then self:onTouchMoveEnd()end last_touch=nil x=nil end end self.panel_hero:addTouchEventListener(
callback)end function updateArmaturePos(self,dis)local x=self.armature:getPosition()self.armature:setPositionX(x+dis)
local x=self.armature:getPosition()if(x-self.armature_x>150)then self.armature:setPositionX(150+self.armature_x)elseif(x
-self.armature_x<-150)then self.armature:setPositionX(-150+self.armature_x)end end function onTouchMoveEnd(self)local x=
self.armature:getPosition()self.armature:setPositionX(self.armature_x)if(x-self.armature_x>-10 and x-self.armature_x<10)
then self:onTouchPanelHero()return end if(x-self.armature_x<-130)then local index=self.currentPosition+1 if(index<=6 and
self.proxy:isbattleNumOpen(index))then self.formationScene:setIndex(index)self.formationScene:moveListView(index)self:moveEndPlayUIEffect()
end elseif(x-self.armature_x>130)then local index=self.currentPosition-1 if(index>=1 and self.proxy:isbattleNumOpen(
index))then self.formationScene:setIndex(index)self.formationScene:moveListView(index)self:moveEndPlayUIEffect()end end
end function initArmSlotGroup(self)self.armSlotGroup=self:_creatHeroArmSlotGroup()self.armSlotGroup:regSlot(self.ui)self.armSlotGroup.updateCallback
=function()self:updateValue()end end function _creatHeroArmSlotGroup(self)local temp=self.HeroArmSlotGroup:new()return
temp end function initYanWuSlotGroup(self)self.yanWuSlotGroup=self.HeroYanWuSlotGroup:new()self.yanWuSlotGroup:regSlot(
self.ui)self.yanWuSlotGroup.updateCallback=function()self:updateValue()end end function initSpiritSlotGroup(self)self.spiritSlotGroup
=self:_creatHeroSpiritSlotGroup()self.spiritSlotGroup:regSlot(self.ui)self.spiritSlotGroup.updateCallback=function()self:updateValue()
end end function _creatHeroSpiritSlotGroup(self)local temp=self.HeroSpiritSlotGroup:new()return temp end function
initBrochureSlotGroup(self)self.brochureSlotGroup=self:_creatBrochureSlotGroup()self.brochureSlotGroup:regSlot(self.ui)
self.brochureSlotGroup.updateCallback=function()self:updateValue()end end function _creatBrochureSlotGroup(self)local
temp=self.HeroBrochureSlotGroup:new()return temp end function initBingFuSlotGroup(self)self.bingFuSlotGroup=self:_creatBingFuSlotGroup()
self.bingFuSlotGroup:regSlot(self.ui)self.bingFuSlotGroup.updateCallback=function()self:updateValue()end end function
initBingShuSlotGroup(self)self.bingShuSlotGroup=self:_creatBingShuSlotGroup()self.bingShuSlotGroup:regSlot(self.ui)self.bingShuSlotGroup.updateCallback
=function()self:updateValue()end end function initJobSkillSlotGroup(self)self.jobSkillSlotGroup=self:_creatJobSkillSlotGroup()
self.jobSkillSlotGroup:regSlot(self.ui)self.jobSkillSlotGroup.updateCallback=function()self:updateValue()end end
function _creatBingFuSlotGroup(self)local temp=self.HeroBingFuSlotGroup:new()return temp end function
_creatBingShuSlotGroup(self)local temp=self.HeroBingShuSlotGroup:new()return temp end function _creatJobSkillSlotGroup(
self)local temp=self.HeroJobSkillSlotGroup:new()return temp end function initHunShiSlotGroup(self)self.hunShiSlotGroup=
self:_creatHunShiSlotGroup()self.hunShiSlotGroup:regSlot(self.ui)self.hunShiSlotGroup.updateCallback=function()self:updateValue()
end end function _creatHunShiSlotGroup(self)local temp=self.HeroSoulStoneSlotGroup:new()return temp end function
initHunYuSlotGroup(self)self.hunYuSlotGroup=self:_creatHunYuSlotGroup()self.hunYuSlotGroup:regSlot(self.ui)self.hunYuSlotGroup.updateCallback
=function()self:updateValue()end end function _creatHunYuSlotGroup(self)local temp=self.HeroSoulJadeSlotGroup:new()
return temp end function onButtonSkinChange(self)g.moduleManager.open(g.panelNameConst.heroSkinPanel,{soundId=self.soundId,
heroInfo=self.heroInfo})end function onButtonFashionChange(self)if(g.SDKUtil.getAppleReviewState())then return end if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_67,true)==false)then return end g.moduleManager.open(g.panelNameConst.fashionPanel,self.soundId)
end function onButtonChange(self)if(self.heroInfo==nil)then g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
elseif(self.heroInfo.isProtagonist==false)then g.moduleManager.open(g.panelNameConst.formationHeroChoose,{1,self.currentPosition})
else g.alertSuspend:showAlert(lang("hero_formation_alert_3"))end end function onStrengthOk(self,data)local
armMaster_level=self.heroInfo:getArmInfo():getMasterLevel(1)local callback=nil if(armMaster_level>self.armMaster_level)
then callback=function()g.moduleManager.open(g.panelNameConst.armMasterOk,{["level"]=armMaster_level-1,["id"]=1})end end
self.autoStrengthenUIEffectUti.attr_now=self.attr_last self.autoStrengthenUIEffectUti.data=data self.autoStrengthenUIEffectUti:play(
callback)end function onButtonStrength(self)self.autoStrengthenUIEffectUti.attr_last=self.attr_last if(self.heroInfo)
then if(self.armProxy:checkAutoReinforce(self.heroInfo)==false)then return end local copper=self:calculateStrengthCost()
if(copper==0)then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="res",data=g.priceTypeConst.COPPER})return
false end self.armMaster_level=self.heroInfo:getArmInfo():getMasterLevel(1)local callback=function(t)self:onStrengthOk(t)
end local data={sureCb=function()self.armProxy:sendAutoReinforceArmRequest(self.currentPosition,callback)end,tip1="",
title=lang("heroFormation_19"),cancelBtnText=lang("heroFormation_20"),sureBtnText=lang("heroFormation_21"),isBlackBg=
false,richText=string.format(lang("heroFormation_22"),copper)}g.moduleManager.open(g.panelNameConst.spendGoldPanel,data)
else g.alertSuspend:showAlert(lang("hero_formation_alert_1"))end end function calculateStrengthCost(self)local cost=0
local copper=g.mainData.userdata.copper local list={}local armInfo=self.heroInfo:getArmInfo()local sort=function(a,b)if(
a["level"]<b["level"])then return true elseif(a["level"]>b["level"])then return false elseif(a["type"]<b["type"])then
return true else return false end end for type=1,4 do local arm=armInfo["armingDetail"][tostring(type)]if(arm)then table.insert(
list,{type=type,id=arm["dbItem"]["en_id"],level=arm["reinforce_level"]})end end local level_max=g.mainData.userdata.reinforceMax_arm
while(copper>0)do table.sort(list,sort)local info=list[1]if(info["level"]==level_max)then break end local cost_temp=g.databaseManager.equipLvUpReader:getCopper(
info["id"],info["level"])if(copper>=cost_temp)then cost=cost+cost_temp copper=copper-cost_temp info["level"]=info[
"level"]+1 else break end end return cost end function onTouchPanelHero(self)if(self.heroInfo)then local temp={}for _,
hid in ipairsByKey(toarray(g.mainData.heroFormationData.position))do table.insert(temp,hid)end g.moduleManager.open(g.panelNameConst.formationHeroDetail,{
self.heroInfo["hid"],2,nil,temp,["source_panel"]="FormationDetailView"})else g.moduleManager.open(g.panelNameConst.formationHeroChoose,{
1,self.currentPosition})end end function onButtonAddSpirits(self)if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_68,
true)==false)then return end if(self.heroInfo)then local SpiritProxy=require("game.modules.heroSpirit.SpiritProxy")
SpiritProxy:ins():sendAddMultiSpirit(self.currentPosition)else g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
end end function onButtonAddArms(self)if(self.heroInfo)then self.proxy:sendAddMultiArmingRequest(self.currentPosition)
else g.alertSuspend:showAlert(lang("hero_formation_alert_1"))end end function onButtonAutoAdvance(self)if not self.heroInfo then g.alertSuspend:showAlert(lang("hero_formation_alert_1"))return end if self._autoAdvRunning then return end local armInfo=self.heroInfo:getArmInfo()if not armInfo then return end local expIds=g.databaseManager.normalInfoReader:getIdsByType(g.itemConsts.NORMAL_ARM_EXP)local function hasExpStone()for _,tid in pairs(expIds or{})do if(g.mainData.bagData:getNumByTempId(tid)or 0)>0 then return true end end return false end local queue={}for s=1,4 do local arm=armInfo:getArm(s)if arm and(arm.dbItem.if_progress or 0)>=1 and arm.progress_level<arm:getProgressMax()then table.insert(queue,arm)end end if#queue==0 then g.alertSuspend:showAlert("Trang bị đã tiến cấp tối đa!")return end if not hasExpStone()then g.alertSuspend:showAlert("Không đủ Đá Tiến Cấp Trang Bị!")return end self._autoAdvRunning=true local qIdx=1 local totalUp=0 local upArms={}local guard=0 local function finish()self._autoAdvRunning=false local cnt=0 for _ in pairs(upArms)do cnt=cnt+1 end if totalUp>0 then if FormationTipUtil and FormationTipUtil.showFcTip then pcall(function()FormationTipUtil:showFcTip()end)end g.alertSuspend:showAlert(string.format("Tiến cấp nhanh hoàn tất (+%d bậc cho %d trang bị)!",totalUp,cnt))else g.alertSuspend:showAlert("Không đủ nguyên liệu để tiến cấp thêm!")end end local function stepNext()guard=guard+1 if guard>60 or qIdx>#queue or not hasExpStone()then finish()return end local arm=queue[qIdx]local curLv=tonumber(arm.progress_level)or 0 local maxLv=tonumber(arm:getProgressMax())or 0 if curLv>=maxLv then qIdx=qIdx+1 stepNext()return end local want=math.min(20,maxLv-curLv)g.network:sendMsg(g.netConst.CS_FORGE_UPGRADE_LEVEL,function(ret)if type(ret)~="table"then finish()return end local newLv=tonumber(ret.level)or curLv local newExp=tonumber(ret.exp)or 0 local gained=math.max(0,newLv-curLv)arm:setProgressLevel(newLv,newExp)sendNotification(g.noteConst.ARM_ADVANCE_OK,{arm=arm,level=newLv,consume=ret.consume})if gained>0 then totalUp=totalUp+gained upArms[arm.id]=true if newLv>=maxLv then qIdx=qIdx+1 end stepNext()else qIdx=qIdx+1 stepNext()end end,{arm.id,want})end stepNext()end function onButtonAutoEvolve(self)if not self.heroInfo then g.alertSuspend:showAlert(lang("hero_formation_alert_1"))return end if self._autoEvRunning then return end local armInfo=self.heroInfo:getArmInfo()if not armInfo then return end local ArmRedProxy=require("game.modules.armRed.ArmRedProxy")local ArmEvolveProxy=require("game.modules.armEvolve.ArmEvolveProxy")local ArmGoldProxy=require("game.modules.armGold.ArmGoldProxy")local redP=ArmRedProxy and ArmRedProxy:ins()local evP=ArmEvolveProxy and ArmEvolveProxy:ins()local goldP=ArmGoldProxy and ArmGoldProxy:ins()local function safeCall(fn,...)local ok,r1,r2=pcall(fn,...)if ok then return r1,r2 end return false,nil end self._autoEvRunning=true local slotIdx=1 local totalOps=0 local guard=0 local function finish()self._autoEvRunning=false if totalOps>0 then if FormationTipUtil and FormationTipUtil.showFcTip then pcall(function()FormationTipUtil:showFcTip()end)end g.alertSuspend:showAlert(string.format("Auto Tiếp Cấp hoàn tất (+%d bước: Lên Đỏ/Tăng Sao/Tiếp Cấp/Tàng Kim)!",totalOps))else g.alertSuspend:showAlert("Không có trang bị/bảo vật đủ điều kiện Lên Đỏ / Tăng Sao / Tiếp Cấp / Tàng Kim!")end end local function stepEv()guard=guard+1 if guard>180 or slotIdx>6 then finish()return end local arm=armInfo:getArm(slotIdx)if not arm or not arm.dbItem then slotIdx=slotIdx+1 stepEv()return end local isTr=(slotIdx>=5)local db=arm.dbItem if redP then if db.red_arm_id and db.red_cost_coin and db.red_cost then if(not isTr)and safeCall(redP.isCanToRed,redP,arm,false)then redP:sendToRed(arm,function()totalOps=totalOps+1 stepEv()end)return elseif isTr and safeCall(redP.isTreasureCanToRed,redP,arm,false)then redP:sendToRedTreasure(arm,function()totalOps=totalOps+1 stepEv()end)return end end if(tonumber(db.quality)or 0)>=6 and(not safeCall(arm.isStarMax,arm))then if(not isTr)and safeCall(redP.isCanUpgradeStar,redP,arm,false)then redP:sendUpgradeStar(arm,function()totalOps=totalOps+1 stepEv()end)return elseif isTr and safeCall(redP.isTreasureCanUpgradeStar,redP,arm,false)then redP:sendUpgradeStarTreasure(arm,function()totalOps=totalOps+1 stepEv()end)return end end end if(not isTr)and evP and db.if_upgrade==1 and db.upgrade_arm_id then local canEv,extraInfo=safeCall(evP.isArmCanEvolve,evP,arm,false)if canEv then local extra=extraInfo and{extraInfo["id"],extraInfo["cost_num"]}or nil g.network:sendMsg("forge.armEvolve",function(ret,raw)if ret=="ok"then totalOps=totalOps+1 evP:onArmEvolve(ret,raw,arm,function()stepEv()end)else slotIdx=slotIdx+1 stepEv()end end,{arm.id,extra})return end end if goldP and(not safeCall(arm.isGoldMax,arm))then if(not isTr)and safeCall(goldP.isArmCanToGold,goldP,arm,false)then if goldP:sendArmToGold(arm,function()totalOps=totalOps+1 stepEv()end)then return end elseif isTr and safeCall(goldP.isTreasureCanToGold,goldP,arm,false)then if goldP:sendToGoldTreasure(arm,function()totalOps=totalOps+1 stepEv()end)then return end end end slotIdx=slotIdx+1 stepEv()end stepEv()end function onButtonArmMaster(self)if(g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_44,true)==false)then return end if(self.heroInfo)then local armInfo=self.heroInfo:getArmInfo()if(
armInfo:isArmFull()or armInfo:isTreasureFull())then g.moduleManager.open(g.panelNameConst.armMaster,self.heroInfo)else g.alertSuspend:showAlert(
lang("hero_formation_alert_4"))end else g.alertSuspend:showAlert(lang("hero_formation_alert_1"))end end function
setCurrentPosition(self,pos)self.currentPosition=pos self.armSlotGroup:setCurrentPosition(pos)self.spiritSlotGroup:setCurrentPosition(
pos)self.yanWuSlotGroup:setCurrentPosition(pos)self.brochureSlotGroup:setCurrentPosition(pos)self.bingFuSlotGroup:setCurrentPosition(
pos)self.bingShuSlotGroup:setCurrentPosition(pos)self.jobSkillSlotGroup:setCurrentPosition(pos)self.hunShiSlotGroup:setCurrentPosition(
pos)self.hunYuSlotGroup:setCurrentPosition(pos)self:setButtonChangeName(pos)local hid=g.mainData.heroFormationData[
"position"][pos]self:setHid(hid)end function setButtonChangeName(self,pos)end function playFcStrengthenLabel(self)local
config=g.databaseManager.currentConfigReader:getConfig()if(g.mainData.userdata.level<config[
"formation_strength_open_level"])then return end self.panel_cut:removeAllChildrenWithCleanup(true)local list=
FcStrengthenUtil:getInfoList(self.heroInfo)if(#list>0)then local info=list[1]local str=info["record"]["des"]local
hero_color=g.qualityColourConst.getColorStrByQid(self.heroInfo["record"]["init_quality"])str=string.format(str,
hero_color)str=string.gsub(str,"%[hero_name%]",self.heroInfo:getName())local tab,tab2=g.richTextUtil:hypertextToTable(
str)tab2.isStroke=true local label=g.richTextUtil:createRichTextFromTable(tab,nil,tab2)label:setAnchorPoint(CCPoint(0,0))
label:setPosition(ccp(670,7))local icon=ImageView:create()icon:setAnchorPoint(CCPoint(1,0))icon:loadTexture(string.format(
"%smainPush/diaochan.png",g.resPathConst.GameImage))icon:setPosition(ccp(0,-5))label:addChild(icon)self.panel_cut:addChild(
label)local size=label:getSize()local w,h=size.width,size.height local arr=CCArray:create()arr:addObject(CCMoveTo:create(
10,ccp(-w,7)))local callback=function()label:removeFromParentAndCleanup(true)end arr:addObject(CCCallFunc:create(
callback))local sep=CCSequence:create(arr)label:runAction(sep)end end function setHid(self,hid)self.autoStrengthenUIEffectUti:stop()
if(hid)then self.heroInfo=g.mainData.herosData:getHeroInfo(hid)self:playFcStrengthenLabel()self:removeHeroSound()local
curguide=g.guideManager:getCurStepDto()local curguide_once=g.guideManager:getCurStepDtoOnce()if curguide~=nil and(
curguide.id==140 or curguide.id==141 or curguide.id==142 or curguide.id==94 or curguide.id==95 or curguide.id==96)then
elseif curguide_once~=nil and(curguide_once.id==10315 or curguide_once.id==10314 or curguide_once.id==10311 or
curguide_once.id==10310)then else self:playHeroSound()end self:addSkillIcon()self:updateValue()self:updateUnion()self:updateAura()
self:updateRemindArrow()else self:clearAura()self:clearHero()self:clearSkillIcon()self:clearRemindArrow()self.image_spiritRed:setVisible(
false)self:updatePetView()end self:refreshPlayerTitle()self:addHeroView()self:addCareerIcon()self:setCountryIcon()self:updateFc()
self:updateLabelUpgradeLevel()self:updateAwakeLevel()self:updateButtonEquip()self:updateButtonTrain()self:updateMoraleRed()
self:updateButtonMorale()self:updateLabelJob()self:updateButtonSoulSkill()end function updateButtonEquip(self)if((not
self.is_show_panel_yanwu)and(not self.is_show_panel_spirit)and self.heroInfo)then self.button_equip:setVisible(true)else
self.button_equip:setVisible(false)end end function updateButtonMorale(self)if(not self.is_show_panel_yanwu)and(not self.is_show_panel_spirit)
and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_139)and self.heroInfo and self.heroInfo[
"isProtagonist"]then self.button_morale:setVisible(true)else self.button_morale:setVisible(false)end end function
updateLabelJob(self)local jobLevel=g.mainData.jobData and tonumber(g.mainData.jobData.jobLevel)or 0 if(not self.is_show_panel_yanwu)
and(not self.is_show_panel_spirit)and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163)and self.heroInfo
and self.heroInfo["isProtagonist"]and jobLevel>0 then self.label_job:setVisible(true)self.image_job:setVisible(true)
local jobRank=g.databaseManager.jobListReader:getRowById(jobLevel).jobtier local res=g.resPathConst.UiSource..string.format(
"jobrelevant/jobgrademark%s.png",jobRank)self.image_job:loadTexture(res)local jobName=g.mainData.jobData:getJobName()
self.label_job:setText(jobName)local size=self.label_job:getContentSize()self.image_job:setPositionX(-size.width/2-50)
self.image_job:setPositionY(20)else self.label_job:setVisible(false)self.image_job:setVisible(false)end end function
updateButtonSoulSkill(self)if(not self.is_show_panel_yanwu)and(not self.is_show_panel_spirit)and g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_151)and self.heroInfo then self.button_soulSkill:setVisible(true)else self.button_soulSkill:setVisible(
false)end end function updateButtonTrain(self)if((not self.is_show_panel_yanwu)and(not self.is_show_panel_spirit)and
self.heroInfo)then self.button_train:setVisible(true)else self.button_train:setVisible(false)end end function
updateAwakeLevel(self)if(self.heroInfo==nil)then self.panel_awake_level:setVisible(false)elseif(self.heroInfo:isCanAwake())
then self.panel_awake_level:setVisible(true)for i=1,6 do self["Image_star_on"..i]:setVisible(self.heroInfo["awake_rank"]
>=i)end else self.panel_awake_level:setVisible(false)end end function updateLabelUpgradeLevel(self)if(self.heroInfo and
self.heroInfo["quality"]>=5 and(#self.heroInfo["record"]["hero_upgrade_ids"]>0))then if self.heroInfo:isUpIronGold()then
self.label_upgrade_level:setVisible(true)self.label_upgrade_level:setText(string.format(lang("translate_4547"),self.heroInfo[
"ironGold_rank"],self.heroInfo["ironGold_level"]))return elseif self.heroInfo:isUpGildGold()then self.label_upgrade_level:setVisible(
true)self.label_upgrade_level:setText(string.format(lang("translate_4242"),self.heroInfo["gildGold_rank"],self.heroInfo[
"gildGold_level"]))return elseif self.heroInfo:isUpTrayGold()then self.label_upgrade_level:setVisible(true)self.label_upgrade_level:setText(
string.format(lang("translate_3722"),self.heroInfo["trayGold_rank"],self.heroInfo["trayGold_level"]))return elseif self.heroInfo:isUpColorGold()
then self.label_upgrade_level:setVisible(true)self.label_upgrade_level:setText(string.format(lang("translate_3133"),self.heroInfo[
"colorGold_rank"],self.heroInfo["colorGold_level"]))return elseif self.heroInfo:isUpPurpleGold()then self.label_upgrade_level:setVisible(
true)self.label_upgrade_level:setText(string.format(lang("translate_2704"),self.heroInfo["purpleGold_rank"],self.heroInfo[
"purpleGold_level"]))return elseif self.heroInfo:isUpDarkGold()then self.label_upgrade_level:setVisible(true)self.label_upgrade_level:setText(
string.format(lang("translate_2307"),self.heroInfo["darkGold_rank"],self.heroInfo["darkGold_level"]))return elseif self.heroInfo:isUpGold()
then self.label_upgrade_level:setVisible(true)self.label_upgrade_level:setText(string.format(lang("translate_1728"),self.heroInfo[
"gold_rank"],self.heroInfo["gold_level"]))return end local level_name=lang("translate_1577")if(self.heroInfo["quality"]
==5)then level_name=lang("translate_863")elseif(self.heroInfo["quality"]==6)then level_name=lang("translate_864")end
self.label_upgrade_level:setVisible(true)self.label_upgrade_level:setText(string.format(level_name,self.heroInfo[
"upgrade_level"]))else self.label_upgrade_level:setVisible(false)end end function updateFc(self)if(self.heroInfo and
self.heroInfo["formationPos"])then self.image_fcBg:setVisible(true)self.image_fcBg_num:setVisible(true)self.image_fcBg_num:setText(
self.heroInfo:getFc())else self.image_fcBg:setVisible(false)self.image_fcBg_num:setVisible(false)end end function
playHeroSound(self)local sound=self.heroInfo:getDefaultSound()if(sound)then self.soundId=AudioEngine.playEffectByID(
sound)end end function removeHeroSound(self)if(self.soundId)then AudioEngine.stopEffect(self.soundId)self.soundId=nil
end end function _creatSkillIcon(self,id)local icon=BaseSkillIcon:new()icon:setSkillId(id,60)g.floatTipsManager:regNode(
icon.icon,g.floatTipsTypeConst.SKILL_TYPE,{icon.record,self.heroInfo})return icon end function addSkillIcon(self)self:clearSkillIcon()
local awake_arm_id=self.heroInfo.record["awake_arm"][1]if(awake_arm_id)then self.skill_slot3:setVisible(true)self.skill_slot1:setPositionX(
55)self.skill_slot2:setPositionX(129)self.skill_Icon3=self.BaseItemIcon:new()self.skill_Icon3:setTemplateId(awake_arm_id,
50)self.skill_Icon3:setPosition(ccp(-25,-25))self.skill_slot3:addChild(self.skill_Icon3,1)self.skill_Icon3.iconQuality:setVisible(
false)g.floatTipsManager:regNode(self.skill_Icon3,g.floatTipsTypeConst.AWAKE_TYPE,{self.heroInfo})else self.skill_slot3:setVisible(
false)self.skill_slot1:setPositionX(93)self.skill_slot2:setPositionX(165)end self.skill_Icon1=self:_creatSkillIcon(self.heroInfo:getCommonSkill())
self.skill_slot1:addChild(self.skill_Icon1,1)self.skill_Icon2=self:_creatSkillIcon(self.heroInfo:getAngrySkill())self.skill_slot2:addChild(
self.skill_Icon2,1)end function updateAngrySkillIcon(self)if(self.skill_Icon2)then self.skill_Icon2:removeFromParentAndCleanup(
true)self.skill_Icon2=nil end self.skill_Icon2=self:_creatSkillIcon(self.heroInfo:getAngrySkill())self.skill_slot2:addChild(
self.skill_Icon2,1)end function updateArmAwakeSkillIcon(self)local awake_arm_id=self.heroInfo.record["awake_arm"][1]if(
awake_arm_id and self.skill_Icon3)then local isEnableAwakeArm,id=self.heroInfo:isEnableAwakeArm()if(isEnableAwakeArm)
then self.skill_Icon3:setOpacity(255)self.skill_slot_armature:setVisible(true)else self.skill_Icon3:setOpacity(150)self.skill_slot_armature:setVisible(
false)end end end function updateArmMasterRp(self)if(self.heroInfo)then self.image_armMasterRed:setVisible(self.heroInfo:getArmInfo():getMasterRedPoint())
else self.image_armMasterRed:setVisible(false)end end function clearSkillIcon(self)self.skill_slot3:setVisible(true)self.skill_slot1:setPositionX(
55)self.skill_slot2:setPositionX(129)if(self.skill_Icon1)then self.skill_Icon1:removeFromParentAndCleanup(true)self.skill_Icon1
=nil end if(self.skill_Icon2)then self.skill_Icon2:removeFromParentAndCleanup(true)self.skill_Icon2=nil end if(self.skill_Icon3)
then self.skill_Icon3:removeFromParentAndCleanup(true)self.skill_Icon3=nil end end function loadArmatureRes(self,id)if(
self.motion_id_map[id]==nil)then g.assetManager:loadRoleRes(id)self.motion_id_map[id]=true end end function
clearArmatureRes(self)for id,_ in pairs(self.motion_id_map)do g.assetManager:removeHeroRes(id)end end function
updatePetView(self)local motion_id=nil local formation_direction=nil local pos=nil if(self.heroInfo)then local item=self.heroInfo:getPetItem()
if(item)then motion_id=item["dbItem"]["motion_id"]formation_direction=item["dbItem"]["formation_direction"]pos=ccp(item[
"dbItem"]["formation_off_set"][1],item["dbItem"]["formation_off_set"][2])end end self.petArmatrueView:addArmature(
motion_id,pos)if(self.petArmatrueView.armature and(formation_direction==1))then self.petArmatrueView.armature:setScaleX(
-1)end end function addHeroView(self)self:removeHeroView()if(self.heroInfo)then if(self.heroInfo["record"]["lh_id"]and g.mainData.configData:getConfig(
"hero_show_lihui"))then self:addLihuiSprite()else self:addArmature()end else self:_addDefaultArmature()end self:updateButtonHero()
if(not g.SDKUtil.getAppleReviewState())then self:updateButtonFashionChange()end end function updateButtonFashionChange(
self)if((not self.is_show_panel_yanwu)and(not self.is_show_panel_spirit)and self.heroInfo and self.heroInfo[
"isProtagonist"])then self.ui:getUIByName("Button_fashionChange"):setVisible(true)self:updateFashionRed()else self.ui:getUIByName(
"Button_fashionChange"):setVisible(false)end self.button_heroSkin:setVisible(false)if g.mainData.heroSkinData:isOpen()
and self.heroInfo and self.heroInfo.record.heroSkin_dress_open==1 then self.button_heroSkin:setVisible(true)end end
function updateSpiritRed(self)if(self.is_show_panel_spirit)then self.image_spiritRed:setVisible(false)else if(self.heroInfo)
then self.image_spiritRed:setVisible(self.FormationUtil:getPositionSpiritRpState(self.currentPosition))else self.image_spiritRed:setVisible(
false)end end end function updateHeroSkinRed(self)if(self.heroInfo and not self.heroInfo["isProtagonist"])then self.image_heroSkinRed:setVisible(
self.FormationUtil:getHeroSkinState(self.heroInfo))end end function updateFashionRed(self)if(self.heroInfo and self.heroInfo[
"isProtagonist"])then self.image_fashionRed:setVisible(self.FormationUtil:getFashionState(1))end end function
updateMoraleRed(self)g.mainData.heroFormationData:getMoraleCalculateData():refreshData()local isRed,isRedPurpleGold=g.mainData.heroFormationData:getMoraleCalculateData():getRed()
isRed=isRed or g.mainData.configData:getConfig("showMoraleGiftRed")or false isRedPurpleGold=isRedPurpleGold or g.mainData.configData:getConfig(
"showPurpleGoldMoraleGiftRed")or false self.image_moraleRed:setVisible(isRed or isRedPurpleGold)end function
onButtonMorale(self)g.mainData.heroFormationData:getMoraleCalculateData():resetRed(1)g.moduleManager.open(g.panelNameConst.moraleGiftPanel,
function()self:updateMoraleRed()end)end function addArmature(self)local motion_id=self.heroInfo:getMotionId()self:loadArmatureRes(
motion_id)local is_dress=self.heroInfo:getIsDress()local body_effect_list=self.heroInfo["record"]["spine_effect"]local
motion_effect=self.heroInfo:getMotionEffect()if self.heroInfo.isProtagonist then motion_effect=g.databaseManager.heroModelReader:getRowById(
motion_id)["motion_effect"]end if is_dress then body_effect_list=nil end local data={type=g.modelConst.MT_NPC,motion_id=
motion_id,npcData={},is_scale=self.heroInfo["record"]["is_scale"],body_effect=body_effect_list,motion_effect=
motion_effect}self.armature=g.actionDisplayManager:creatActionSprite(data)self.armature_x=160 self.armature:setPosition(
ccp(self.armature_x,-80))self.armature:setScale(1.38)self.panel_hero:addNode(self.armature)self:playSkill()if(self.petArmatrueView)
then self.petArmatrueView:setVisible(true)end end function playSkill(self)if not self.formationScene or not self.heroInfo or not self.armature or tolua.isnull(self.armature)then return end
self.formationScene.playSkillMap=self.formationScene.playSkillMap or{}if(self.formationScene.playSkillMap[self.heroInfo[
"hid"]])then return end self.formationScene.playSkillMap[self.heroInfo["hid"]]=true local arr=CCArray:create()arr:addObject(
CCDelayTime:create(1))local callback=function()if not self.armature or tolua.isnull(self.armature)or not self.heroInfo then return end self.armature:setCallBack(function()self:onPlaySkillFinish()end)if self.heroInfo[
"record"]and self.heroInfo["record"]["skill_show"]then self.armature:playArmature(g.fightConst.SKILL_ZHANSHI_)elseif self.heroInfo.getIsDress and self.heroInfo:getIsDress()then self.armature:playArmature(g.fightConst.SKILL_ATTACK_)else self.armature:playArmature(g.fightConst.SKILL_ANGRY_)
end end arr:addObject(CCCallFunc:create(callback))self.armature:runAction(CCSequence:create(arr))end function
onPlaySkillFinish(self)if not self.armature or tolua.isnull(self.armature)then return end self.armature:setCallBack(nil)self.armature:playArmature(g.fightConst.STAND_)end function
_addDefaultArmature(self)self.armature=ImageView:create()self.armature:setAnchorPoint(CCPoint(0,0))self.armature_x=-35
self.armature:setPosition(ccp(self.armature_x,-80))self.armature:loadTexture(
"jsonUI/uiSource/heroFormation/heroFormation_sketch.png")self.panel_hero:addChild(self.armature)end function
removeHeroView(self)if(self.armature)then if self.armature.class_name=="LihuiSprite"then self.armature:dispose()end if
self.armature:getParent()then self.armature:removeFromParentAndCleanup(true)end self.armature=nil end end function
addLihuiSprite(self)self.armature_x=172 self.armature=LihuiSprite:new()self.armature:addFazhen()self.armature.fazhen:setPosition(
ccp(0,29))self.armature:setId(self.heroInfo:getLihuiId())self.panel_hero:addChild(self.armature)self.armature:setPosition(
ccp(self.armature_x,-100))if(self.petArmatrueView)then self.petArmatrueView:setVisible(false)end end function
addPlayerTitle(self)local playerTitle=self.PlayerTitleIcon:new()self.panel_playerTitle:addChild(playerTitle)self.playerTitle
=playerTitle end function refreshPlayerTitle(self)local titleData if self.heroInfo then titleData={id=self.heroInfo:getTitle(),
size=2}else titleData={}end self.playerTitle:setData(titleData)end function clearHero(self)self.heroInfo=nil self.label_name:setText(
" ")self.label_level:setText(" ")self.label_ziZhi:setText(" ")self:removeHeroView()for index=1,4 do local label1=self[
string.format("label_name%s",index)]local label2=self[string.format("label_attr%s",index)]label1:setText(" ")label2:setText(
" ")end self.formationDetailUnionView:clearUnion()self:clearAura()end function updateValue(self)if(self.heroInfo==nil)
then return end self.label_name:setText(self.heroInfo:getNameWitheEvolveLevel())self.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
self.heroInfo:getQuality())))if self.heroInfo:getQuality()==12 then g.util.addLabelStrokeHex(self.label_name,"831c78",3)
elseif self.heroInfo:getQuality()==13 then g.util.addLabelStrokeHex(self.label_name,"883432",3)else g.util.addLabelStrokeHex(
self.label_name,"11223b")end self.label_level:setText(self.heroInfo["level"])self.label_ziZhi:setText(self.heroInfo[
"record"]["qualification"])self.attr_last={}local show_base_attr=self.heroInfo:getShowBaseAttr()for index=1,4 do local
label1=self[string.format("label_name%s",index)]local label2=self[string.format("label_attr%s",index)]local key=
show_base_attr[index]local keyName=g.databaseManager.affixReader:getName(key)local value=self:_getAttr(key)label1:setText(
keyName)label2:setText(value)self.attr_last[index]=value end self:updateUnion()self:updateAura()self:updateRemindArrow()
self:updateArmAwakeSkillIcon()self:updateAngrySkillIcon()self:updateFashionRed()self:updateSpiritRed()self:updateYanWuRed()
self:updateFc()self:updatePetView()self:updateLabelUpgradeLevel()self:updateAwakeLevel()self:updateHeroSkinRed()self:updatePillIcon()
end function updatePillIcon(self)if self.heroInfo.pill_rank>0 then self.img_pill:setVisible(true)local path=g.resPathConst.Icon
..self.heroInfo:getCurrentPillImagePath()self.img_pill:loadTexture(path)else self.img_pill:setVisible(false)end end
function _getAttr(self,key)return self.AttrCalculateUtil:getAttr(self.heroInfo,key)end function getGuideName(self)return
"FormationDetailView"end function regGuide(self)g.guideManager:register(self)end function guideProcess(self,guideDto)
self._guideDto=guideDto local function nextStep()Logger.showInfo("guideDto.subFlag == 18--next")g.guideManager:nextStep(
self._guideDto)end local btn=nil if guideDto.subFlag==2 then btn=self.panel_hero elseif guideDto.subFlag==4 then local
info=self.heroInfo if info.evolve_level and info.evolve_level>0 then g.guideManager:jump(self._guideDto)return end btn=
self.panel_hero elseif guideDto.subFlag==3 then btn=self.panel_union sendNotification(g.noteConst.HERO_SELECT_HERO_BY_INDEX,{
index=3})elseif guideDto.subFlag==5 or guideDto.subFlag==6 then local index=1;Logger.showInfo(
"g.mainData.heroFormationData:isFormationHaveArm()--%s",g.mainData.heroFormationData:isFormationHaveArm())if g.mainData.heroFormationData:isFormationHaveArm()
==true and guideDto.subFlag==5 then g.guideManager:jump(self._guideDto)return end Logger.showInfo(
"#(g.mainData.bagData:getEquipsByType(index) ) --%s",#(g.mainData.bagData:getEquipsByType(index)))if#(g.mainData.bagData:getEquipsByType(
index))==0 and guideDto.subFlag==5 then g.guideManager:jump(self._guideDto)return end if g.mainData.heroFormationData:getArmInfo(
1):getArm(1)==nil and guideDto.subFlag==6 then Logger.showInfo("位置上没装备")g.guideManager:jump(self._guideDto)return end g.guideManager:checkSave(
self._guideDto)sendNotification(g.noteConst.HERO_SELECT_HERO_BY_INDEX,{index=2})self.armSlotGroup:regNextStep(nextStep)
btn=self.armSlotGroup:getSlot(2):getUI()elseif guideDto.subFlag==18 then self.is_show_panel_spirit=false Logger.showInfo(
"guideDto.subFlag == 18--")self:onButtonSpirit()self.spiritSlotGroup:regNextStep(nextStep)btn=self.armSlotGroup:getSlot(
1):getUI()else return end local _x,_y=btn:getPosition()local _size=btn:getSize()local pos=btn:getParent():convertToWorldSpace(
ccp(_x+_size.width/2,_y+_size.height/2))if guideDto.subFlag==2 then pos=btn:getParent():convertToWorldSpace(ccp(_x+_size.width
/2,_y+_size.height/4))end pos=g.util:adapterPosition(pos,false)if guideDto.isLock then g.guideUIManager:lockScreen(pos,
_size.width/2,_size.height/2)if guideDto.isBlackBg then g.guideUIManager:setBlack(pos,_size.width/2,_size.height/2)end
end g.guideUIManager:showGuideFrame(pos,_size.width/2,_size.height/2)end function guideClear(self)self._guideDto=nil end
end end,true)_R("game/modules/heroFormation/FormationDetailViewEquipPanel",function(...)module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true
end return end a.callback_strength=c["callback_strength"]a.callback_armMaster=c["callback_armMaster"]a.callback_addArms=
c["callback_addArms"]a.callback_autoAdvance=c["callback_autoAdvance"]a.callback_autoEvolve=c["callback_autoEvolve"]a.callback_close=c["callback_close"]a.heroInfo=c["heroInfo"]a:initLayout()a:setOutSideClose(true,
true,true)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroFormation_hero3_equip_cell")a:addWidget(a.panel)a.panel:addEvent(
a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.image_armMasterRed=a.panel:getUIByName(
"Image_armMasterRed")a.image_armMasterRed:setVisible(a.heroInfo:getArmInfo():getMasterRedPoint())local bArm=a.panel:getUIByName("Button_arm")local bEq=a.panel:getUIByName("Button_equip")local bMs=a.panel:getUIByName("Button_armMaster")if bArm and bArm:getParent()and(a.callback_autoAdvance or a.callback_autoEvolve)then local x1,y1=bArm:getPosition()local x2,y2=bEq and bEq:getPosition()or x1,bEq and select(2,bEq:getPosition())or(y1-70)local x3,y3=bMs and bMs:getPosition()or x1,bMs and select(2,bMs:getPosition())or y1 local dx=math.abs(x1-x2)local dy=math.abs(y1-y2)local stepY=math.max(dy,54)local stepX=math.max(dx,120)local function mkBtn(nm,txt,col,px,py,cb)local btn=Layout:create()btn:setName(nm)btn:setSize(CCSize(156,42))btn:setAnchorPoint(ccp(0.5,0.5))btn:setBackGroundColorType(LAYOUT_COLOR_SOLID or 1)btn:setBackGroundColor(col)btn:setBackGroundColorOpacity(235)btn:setTouchEnabled(true)btn:setPosition(ccp(px,py))btn:setZOrder(50)local lbl=Label:create()lbl:setFontName((g and g.fontConst and g.fontConst.DEFAULT_FONT)or"Arial")lbl:setFontSize(18)lbl:setText(txt)lbl:setColor(ccc3(255,255,255))lbl:setAnchorPoint(ccp(0.5,0.5))lbl:setPosition(ccp(78,21))if g.util and g.util.addLabelStroke then pcall(g.util.addLabelStroke,lbl,ccc3(0,0,0))end btn:addChild(lbl)btn:addTouchEventListener(function(_,ev)if ev==TOUCH_EVENT_ENDED then if AudioEngine and g.soundConst then pcall(AudioEngine.playEffectByID,g.soundConst.SOUND_UI_NORMAL_CLICK)end a:close()if cb then cb()end end end)bArm:getParent():addChild(btn)end local nx1,ny1=x1,math.max(y1,y2,y3)+stepY local nx2,ny2=x1,ny1+stepY if dx>dy then nx1=math.max(x1,x2,x3)+stepX ny1=y1 nx2=nx1 ny2=y1+52 end if a.callback_autoAdvance then mkBtn("Button_autoAdvance","Tiến cấp nhanh",ccc3(204,102,16),nx1,ny1,a.callback_autoAdvance)end if a.callback_autoEvolve then mkBtn("Button_autoEvolve","Auto Tiếp Cấp",ccc3(186,44,44),nx2,ny2,a.callback_autoEvolve)end end end function
createEventTable(a)local b={}b["Button_armMaster"]=function()a:onButtonArmMaster()end b["Button_equip"]=function()a:onButtonEquip()
end b["Button_arm"]=function()a:onButtonArm()end return b end function createTabSound(a)local b={}b["Button_armMaster"]=
2 b["Button_equip"]=2 b["Button_arm"]=2 return b end function onButtonArmMaster(a)a.callback_armMaster()end function
onButtonEquip(a)a.callback_addArms()end function onButtonArm(a)a.callback_strength()end _B(_M,"close",961)function
getName(a)return g.panelNameConst.formationDetailViewEquipPanel end end)_R(
"game/modules/heroFormation/FormationDetailViewRightCell",function()return function(...)module(...,seeall("ui.BaseUI"),
package.seeall)function ctor(self)super.ctor(self)self:initLayout()end function createInstance(options)return Layout:create()
end function setData(self,data)self.data=data local parent=data.parent self.parent=data.parent parent.label_level=self.ui:getUIByName(
"Label_levelNum")parent.label_ziZhi=self.ui:getUIByName("Label_qualificationNum")parent.label_upgrade_level=self.ui:getUIByName(
"Label_upgrade_level")parent.panel_level=self.ui:getUIByName("Panel_level")parent.panel_awake_level=self.ui:getUIByName(
"Panel_awake_level")for i=1,6 do parent["Image_star_on"..i]=self.ui:getUIByName(string.format("Image_star%s_on",i))end
parent.label_attr1=self.ui:getUIByName("Label_1Num")parent.label_attr2=self.ui:getUIByName("Label_2Num")parent.label_attr3
=self.ui:getUIByName("Label_3Num")parent.label_attr4=self.ui:getUIByName("Label_4Num")parent.label_name1=self.ui:getUIByName(
"Label_1")parent.label_name2=self.ui:getUIByName("Label_2")parent.label_name3=self.ui:getUIByName("Label_3")parent.label_name4
=self.ui:getUIByName("Label_4")parent.panel_union=self.ui:getUIByName("Panel_union")parent.skill_slot1=self.ui:getUIByName(
"Image_skillBg1")parent.skill_slot2=self.ui:getUIByName("Image_skillBg2")parent.skill_slot3=self.ui:getUIByName(
"Image_skillBg3")parent.listView_union=self.ui:getUIByName("ListView_union")end function initLayout(self)self.ui=g.baseJsonUI:new(
"UI_heroFormation_hero3_list_cell")self:addChild(self.ui)self:setSize(self.ui:getSize())self:_fixVietnameseLayout()self.ui:addEvent(
self:createEventTable())self.ui:addTouchBeginSoundMap(self:createTabSound())end function _fixVietnameseLayout(self)local
lvlCfg={{"Label_level",-13,18},{"Label_levelNum",28,18},{"Label_qualification",84,18},{"Label_qualificationNum",158,18},}
for _,cfg in ipairs(lvlCfg)do local lbl=self.ui:getUIByName(cfg[1])if lbl then lbl:setAnchorPoint(ccp(0,0.5))lbl:setPositionX(
cfg[2])lbl:setFontSize(cfg[3])end end for i=1,4 do local lbl=self.ui:getUIByName("Label_"..i)local num=self.ui:getUIByName(
"Label_"..i.."Num")if lbl then lbl:setAnchorPoint(ccp(0,0.5))lbl:setPositionX(14)lbl:setFontSize(18)end if num and lbl
then num:setAnchorPoint(ccp(0,0.5))num:setPosition(ccp(120,lbl:getPositionY()))num:setFontSize(19)end end local imgSkill
=self.ui:getUIByName("Image_skill")if imgSkill then imgSkill:setPositionX(120)end local decoCfg={{"Image_skillLeft",36,
0.68},{"Image_skillRight",204,0.68},{"Image_unionLeft",40,0.75},{"Image_unionRight",190,0.75},{"Image_qualityLeft",42,
0.80},{"Image_qualityRight",190,0.80},}for _,cfg in ipairs(decoCfg)do local img=self.ui:getUIByName(cfg[1])if img then
img:setPositionX(cfg[2])img:setScaleX(cfg[3])end end end function createTabSound(self)local tab={}tab[
"Panel_detailAttr_alert"]=58 return tab end function createEventTable(self)local tab={}tab["Panel_union"]=function()self.parent:onTouchUnionPanel()
end tab["Panel_detailAttr_alert"]=function()self.parent:onTouchDetailAttrPanel()end return tab end function dispose(self)
if hasNotification(g.noteConst.NOTE_HERO_FORMATION_CLEAR_HERO,self)then removeNotification(g.noteConst.NOTE_HERO_FORMATION_CLEAR_HERO,
self)end super.dispose(self)end end end,true)_R("game/modules/heroFormation/FormationDetailViewTrainPanel",function(...)
module(...,_SU"BasePanel",_PS)HeroProxy=_RM"hero.HeroProxy"HeroPillProxy=_RM"heroPill.main.HeroPillProxy"_B(_M,"ctor",
4728)function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroFormation_hero3_train_cell")a:addWidget(a.panel)a.panel:addEvent(
a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.button_starsoul=a.panel:getUIByName(
"Button_starSoul")a.button_herobreach=a.panel:getUIByName("Button_herobreach")a.image_breachRed=a.panel:getUIByName(
"Image_breachRed")a.button_awake=a.panel:getUIByName("Button_awake")a.image_awakeRed=a.panel:getUIByName(
"Image_awakeRed")a.button_pill=a.panel:getUIByName("Button_pill")a.image_pillRed=a.panel:getUIByName("Image_pillRed")a.pos_x_list
={}a.pos_x_list[1]=a.button_starsoul:getPositionX()a.pos_x_list[2]=a.button_herobreach:getPositionX()a.pos_x_list[3]=a.button_awake:getPositionX()
a.pos_x_list[4]=a.button_pill:getPositionX()a.button_index=0 a:updateButtonStarsoul()a:updateButtonBreach()a:updateButtonAwake()
a:updateButtonPill()end _B(_M,"updateButtonPos",2981)function updateButtonStarsoul(a)if a.heroInfo["isProtagonist"]then
local b=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_108)a.button_starsoul:setVisible(b)if(b)then a:updateButtonPos(
a.button_starsoul)end else a.button_starsoul:setVisible(false)end end _B(_M,"updateButtonBreach",6749)function
updateButtonPill(a)if a.heroInfo:isCanUpPill()then a.button_pill:setVisible(true)local b=HeroPillProxy:ins():checkRedPoint(
a.heroInfo)a.image_pillRed:setVisible(b)a:updateButtonPos(a.button_pill)else a.button_pill:setVisible(false)end end _B(
_M,"updateButtonAwake",7138,"createEventTable",5898,"createTabSound",3837,"onButtonStarSoul",1176,"onButtonHerobreach",
4628,"onButtonAwake",4081,"onButtonPill",2546,"close",961,"getName",402)end)_R(
"game/modules/heroFormation/FormationDetailViewUIEffectUtil",function(...)module(...,seeall"lib.Class",_PS)UIEffectUtil=
require"ui.UIEffectUtil"function regUI(a,b)a.jsonUI=b a:initLayout()end function initLayout(a)for b=1,8 do a[string.format(
"image_slot%s",b)]=a.jsonUI:getUIByName(string.format("Image_slot%s",b))a[string.format("image_slot_red%s",b)]=a.jsonUI:getUIByName(
string.format("Image_slot_red%s",b))end for c=5,6 do a[string.format("image_frame%s",c)]=a.jsonUI:getUIByName(string.format(
"Image_frame%s",c))end a.panel_title=a.jsonUI:getUIByName"Panel_title"a.panel_bottom=a.jsonUI:getUIByName"Panel_bottom"a.image_bgRight
=a.jsonUI:getUIByName"ListView_right_attrs"a.panel_touch=a.jsonUI:getUIByName"Panel_touch"end _B(_M,"play",192)end)_R(
"game/modules/heroFormation/FormationScene",function()return function(...)module(...,seeall("ui.BaseScene"),package.seeall)
FormationDetailView=require("game.modules.heroFormation.FormationDetailView")HeroUnionView=require(
"game.modules.heroUnion.HeroUnionView")GodAnimalView=require("game.modules.godAnimal.GodAnimalView")TopAnimalView=
require("game.modules.topAnimal.TopAnimalView")CounsellorView=require("game.modules.counsellor.CounsellorView")
HeroBuddyView=require("game.modules.heroBuddy.HeroBuddyView")FormationProxy=require(
"game.modules.formation.FormationProxy")FormationSlotItem=require(
"game.modules.heroFormation.component.FormationSlotItem")FormationView=require("game.modules.formation.FormationView")
ResourcesUI=require("game.modules.uiModule.ResourcesFreeCombineUI")UIEffectUtil=require("ui.UIEffectUtil")BroadcastView=
require("game.modules.main.broadcast.BroadcastView")UIEffect_total_frame=60 bg1_path=
"jsonUI/publicSource/big/big_bg_lineUp_changjing.jpg"bg2_path="jsonUI/publicSource/big/big_bg_zhenrong.jpg"NEWEFFECT=
"common/newziUI"effect_sence_zhucheng_shengdan_1="common/effect_sence_zhucheng_shengdan_1"
effect_sence_zhucheng_shengdan_2="common/effect_sence_zhucheng_shengdan_2"effect_sence_zhucheng_shengdan_3=
"common/effect_sence_zhucheng_shengdan_3"function loadRes(self)g.assetManager:loadRes(NEWEFFECT)g.assetManager:loadRes(
effect_sence_zhucheng_shengdan_1)g.assetManager:loadRes(effect_sence_zhucheng_shengdan_2)g.assetManager:loadRes(
effect_sence_zhucheng_shengdan_3)end function removeRes(self)g.assetManager:removeRes(NEWEFFECT)g.assetManager:removeRes(
effect_sence_zhucheng_shengdan_1)g.assetManager:removeRes(effect_sence_zhucheng_shengdan_2)g.assetManager:removeRes(
effect_sence_zhucheng_shengdan_3)end function enterShow(self,args)self.proxy=self.FormationProxy:ins()self.proxy:checkDataAvialable(
function()self:dataReady(args or 1)end)end function regNote(self)regNotification(g.noteConst.FORMATION_HERO_ON,self.sendHeroOn,
self)regNotification(g.noteConst.FORMATION_HERO_ON_OK,self.onHeroOnOK,self)regNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,
self.updateFormationGodAnimal,self)regNotification(g.noteConst.FORMATION_TOPANIMAL_CHG_OK,self.updateFormationTopAnimal,
self)regNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK,self.refreshCounsellorRedPDelay,self)regNotification(g.noteConst.COUNSELLOR_PANEL_CLOSE,
self.refreshCounsellorRedP,self)regNotification(g.noteConst.HERO_DETAIL_CLOSE,self.onHeroDetailClose,self)
regNotification(g.noteConst.HERO_PILL_CLOSE,self.onUpdatePillIcon,self)regNotification(g.noteConst.HERO_SELECT_HERO_BY_INDEX,
self.onHeroSelectByIndex,self)regNotification(g.noteConst.NOTE_FC_AND_ATTR_ADD,self.onFcAndAttrAdd,self)regNotification(
g.noteConst.ARM_EXT_MAIN_PANEL_CLOSE,self.onHeroDetailClose,self)regNotification(g.noteConst.NOTE_FASHION_CHANGE,self.onFashionChange,
self)regNotification(g.noteConst.NOTE_FASHION_STRENGTH_OK,self.onFashionStrengthOk,self)regNotification(g.noteConst.HERO_UPGRADE_PANEL_CLOSE,
self.onHeroDetailClose,self)regNotification(g.noteConst.HERO_AWAKE_PANEL_CLOSE,self.onHeroAwakeClose,self)
regNotification(g.noteConst.FASHIONBRIGHTBOOK_REFRESH_RP,self.onFashionStrengthOk,self)regNotification(g.noteConst.NOTE_HEROSKIN_UP_SECCESS,
self.onSkinStrengthOk,self)regNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN,self.onSkinStrengthOk,self)regNotification(
g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,self.onSkinStrengthOk,self)end function removeNote(self)removeNotification(g.noteConst.FORMATION_HERO_ON,
self)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,self)removeNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,
self)removeNotification(g.noteConst.FORMATION_TOPANIMAL_CHG_OK,self)removeNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK,
self)removeNotification(g.noteConst.COUNSELLOR_PANEL_CLOSE,self)removeNotification(g.noteConst.HERO_DETAIL_CLOSE,self)
removeNotification(g.noteConst.HERO_PILL_CLOSE,self)removeNotification(g.noteConst.HERO_SELECT_HERO_BY_INDEX,self)
removeNotification(g.noteConst.NOTE_FC_AND_ATTR_ADD,self)removeNotification(g.noteConst.ARM_EXT_MAIN_PANEL_CLOSE,self)
removeNotification(g.noteConst.NOTE_FASHION_CHANGE,self)removeNotification(g.noteConst.NOTE_FASHION_STRENGTH_OK,self)
removeNotification(g.noteConst.HERO_UPGRADE_PANEL_CLOSE,self)removeNotification(g.noteConst.HERO_AWAKE_PANEL_CLOSE,self)
removeNotification(g.noteConst.FASHIONBRIGHTBOOK_REFRESH_RP,self)removeNotification(g.noteConst.NOTE_HEROSKIN_UP_SECCESS,
self)removeNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN,self)removeNotification(g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,
self)end function onHeroAwakeClose(self)if(self.detailView)then self.detailView:addHeroView()self.detailView:updateValue()
self.formationSlotItem:addHero(self.currentPosition)end end function onSkinStrengthOk(self)if(self.detailView)then self.detailView:updateValue()
end end function onFashionStrengthOk(self)if(self.detailView)then self.detailView:updateValue()end end function
onFashionChange(self,note)if(self.detailView)then self.detailView:addHeroView()self.detailView:updateValue()end local
index=note["data"]if(index)then self.formationSlotItem:addHero(index)self.formationSlotItem:checkHeroRedPointByPos(index)
end end function onFcAndAttrAdd(self,note)local data=note["data"]g.fcChangeMotionItem:showFcByValue(data[2],data[1])g.tipsManager:showAttributeChangeTips({[
"attr"]=data[3],["gap"]=-50})end function onHeroSelectByIndex(self,note)if note.data then if note.data.index==3 or note.data.index
==1 then self._guideSelectedIndex=true self:setIndex(note.data.index)end end end function dataReady(self,index)g.stat.sendStat(
g.pointConst.POINT_HERO_FORMATION)g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/heroFormation")self:loadRes()self:regNote()
self:initLayout()if not self._guideSelectedIndex then self:setIndex(index)end self._guideSelectedIndex=nil local delay=
CCDelayTime:create(UIEffect_total_frame/60)local cb=CCCallFunc:create(function()g.guideManager:register(self)end)self:runAction(
CCSequence:createWithTwoActions(delay,cb))self:sceneReady()end function setIndex(self,index)if(self.currentPosition==
index)then return end self.currentPosition=index self:setCurrentShowHero(index)self.formationSlotItem:setSelect(index)
local delay=CCDelayTime:create(UIEffect_total_frame/60)local cb=CCCallFunc:create(function()self.detailView:regGuide()
end)self:runAction(CCSequence:createWithTwoActions(delay,cb))end function clearIndex(self)self.currentPosition=nil self.formationSlotItem:cancelSelect()
end function initLayout(self)local cell=self:_creatFormationSlotItem()self.ui_effect_flag=true self.detailView=self:_creatFormationDetailView()
self._resourcesUI=self.ResourcesUI:new()self.broadcastView=BroadcastView:new({scene=g.sceneNameConst.formationScene})
self._scene=g.baseJsonUI:new("UI_heroFormation_main")self:addWidget(self._scene)self._scene:addEvent(self:createEventTable())
self._scene:addTouchBeginSoundMap(self:createTabSound())self.button_back=self._scene:getUIByName("Button_exit")self.image_bg
=self._scene:getUIByName("Image_heroFormation_l2")self.listView=self._scene:getUIByName("ListView_hero")self.formationSlotItem
=cell cell.onTouchPosition=function(index)if self._resourcesUI then self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,
g.priceTypeConst.GOLD})end self:setIndex(index)end cell.onTouchUnion=function()if self._resourcesUI then self._resourcesUI:regInfo({
g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end self:showUnionView()self.formationSlotItem:setSelect(
7)end cell.onTouchBuddy=function()local require_level=g.databaseManager.currentConfigReader:getBuddyLevelLimit()if g.mainData.userdata.level
>=require_level then self:showBuddyView()self.formationSlotItem:setSelect(8)if self._resourcesUI then self._resourcesUI:regInfo({{
g.priceTypeConst.ITEM,19010},g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end else g.alertSuspend:showAlert(
string.format(lang("translate_1026"),require_level))end end cell.onTouchGodAnimal=function()if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_102,true)then self:showGodAnimalView()self.formationSlotItem:setSelect(9)if self._resourcesUI
then self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end end end cell.onTouchTopAnimal
=function()if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_268,true)then self:showTopAnimalView()self.formationSlotItem:setSelect(
11)if self._resourcesUI then self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end end end cell.onTouchCounsellor=function()if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_204,true)
then self:showCounsellorView()self.formationSlotItem:setSelect(10)if self._resourcesUI then self._resourcesUI:regInfo({g.priceTypeConst.FC,
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end end end self.listView:pushBackCustomItem(cell)if self.detailView and
self.detailView.ui then self:addWidget(self.detailView.ui)end self:showDetailView()if self._resourcesUI then self:addChild(
self._resourcesUI)self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})else
self:addResourceUI()end self:partnerShowUiPoint()self:refreshGodAnimalRedP()self:refreshTopAnimalRedP()self:refreshCounsellorRedP()
self.playSkillMap={}self.broadcastView=self.broadcastView or BroadcastView:new({scene=g.sceneNameConst.formationScene})
self.broadcastView:setPosition(ccp(218,475))self:addWidget(self.broadcastView)UIEffectUtil:playFadeIn(self["image_bg"],1,
6)if self["button_back"]then self["button_back"]:setVisible(true)end UIEffectUtil:playFadeInAndMoveTo(self.formationSlotItem.panel,
21,28,-164,0)if(self._resourcesUI)then UIEffectUtil:playFadeInAndMoveTo(self._resourcesUI._container,21,28,0,210)end end
function _creatFormationSlotItem(self)local temp=self.FormationSlotItem:new()return temp end function partnerShowUiPoint(
self)self.formationSlotItem:checkHeroRedPoint()self.formationSlotItem:checkPartnerRedPoint()self.formationSlotItem:checkBuddyRedPoint()
end function refreshGodAnimalRedP(self)self.formationSlotItem:refreshGodAnimalRedP()end function refreshTopAnimalRedP(
self)self.formationSlotItem:refreshTopAnimalRedP()end function refreshCounsellorRedPDelay(self)g.uiEffectUtil:delayDoCallback(
self,30,function()self.formationSlotItem:refreshCounsellorRedP()end)end function refreshCounsellorRedP(self)self.formationSlotItem:refreshCounsellorRedP()
end function addResourceUI(self)self._resourcesUI=self.ResourcesUI:new()self:addChild(self._resourcesUI)self._resourcesUI:regInfo({
g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end function createEventTable(self)local t={}t[
"Button_exit"]=function()g.guideManager:nextStep(self._guideDto);self:back()end t["Button_lineUp"]=function()self:showFormationView()
end return t end function createTabSound(self)local tab={}tab["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK tab[
"Button_lineUp"]=56 return tab end function showFormationPanel(self)g.moduleManager.open(g.panelNameConst.formationPanel)
end function updateBg(self,path)end function showFormationView(self)g.moduleManager.open(g.panelNameConst.formationPanel)
end function showDetailView(self)self:hideUnionView()self:hideBuddyView()self:hideGodAnimalView()self:hideTopAnimalView()
self:hideCounsellorView()self:clearFormationView()self:updateBg(bg2_path)if(self.detailView==nil)then self.detailView=
self:_creatFormationDetailView()self.ui_effect_flag=true self:addWidget(self.detailView.ui)else self.detailView.ui:setVisible(
true)end end function _creatFormationDetailView(self)local temp=self.FormationDetailView:new(self.ui_effect_flag)temp.formationScene
=self return temp end function showUnionView(self)self.currentPosition=nil self:hideDetailView()self:hideBuddyView()self:hideGodAnimalView()
self:hideTopAnimalView()self:hideCounsellorView()self:clearFormationView()self:updateBg(bg2_path)if(self.unionView==nil)
then self.unionView=self:_creatHeroUnionView()self.unionView.formationScene=self self:addWidget(self.unionView.ui)elseif(
self.unionView.ui:isVisible()==false)then self.unionView:update()self.unionView.ui:setVisible(true)end end function
showBuddyView(self)self.currentPosition=nil self:hideDetailView()self:hideUnionView()self:hideGodAnimalView()self:hideTopAnimalView()
self:hideCounsellorView()self:clearFormationView()self:updateBg(bg2_path)if(self.buddyView==nil)then self.buddyView=self:_creatHeroBuddyView()
self.buddyView.formationScene=self self:addWidget(self.buddyView.ui)elseif(self.buddyView.ui:isVisible()==false)then
self.buddyView:update()self.buddyView.ui:setVisible(true)end end function showGodAnimalView(self)self.currentPosition=
nil self:hideDetailView()self:hideUnionView()self:hideBuddyView()self:hideTopAnimalView()self:hideCounsellorView()self:clearFormationView()
self:updateBg(bg2_path)if(self.godAnimalView==nil)then self.godAnimalView=self:_creatGodAnimalView()self.godAnimalView.formationScene
=self self:addWidget(self.godAnimalView.ui)elseif(self.godAnimalView.ui:isVisible()==false)then self.godAnimalView:update()
self.godAnimalView.ui:setVisible(true)end self.godAnimalView:playChooseSound()end function showTopAnimalView(self)self.currentPosition
=nil self:hideDetailView()self:hideUnionView()self:hideBuddyView()self:hideGodAnimalView()self:hideCounsellorView()self:clearFormationView()
self:updateBg(bg2_path)if(self.topAnimalView==nil)then self.topAnimalView=self:_creatTopAnimalView()self.topAnimalView.formationScene
=self self:addWidget(self.topAnimalView.ui)elseif(self.topAnimalView.ui:isVisible()==false)then self.topAnimalView:update()
self.topAnimalView.ui:setVisible(true)end self.topAnimalView:playChooseSound()end function showCounsellorView(self)self.currentPosition
=nil self:hideGodAnimalView()self:hideTopAnimalView()self:hideDetailView()self:hideUnionView()self:hideBuddyView()self:clearFormationView()
self:updateBg(bg2_path)if(self.counsellorView==nil)then self.counsellorView=self:_creatCounsellorView()self.counsellorView.formationScene
=self self:addWidget(self.counsellorView.ui)elseif(self.counsellorView.ui:isVisible()==false)then self.counsellorView:update()
self.counsellorView.ui:setVisible(true)end self.counsellorView:playChooseSound()end function _creatHeroBuddyView(self)
return HeroBuddyView:new()end function _creatGodAnimalView(self)return GodAnimalView:new()end function
_creatTopAnimalView(self)return TopAnimalView:new()end function _creatCounsellorView(self)return CounsellorView:new()end
function _creatHeroUnionView(self)return self.HeroUnionView:new()end function hideDetailView(self)if(self.detailView)
then self.detailView:removeHeroSound()self.detailView.ui:setVisible(false)end end function hideUnionView(self)if(self.unionView)
then self.unionView.ui:setVisible(false)end end function hideBuddyView(self)if(self.buddyView)then self.buddyView.ui:setVisible(
false)end end function hideGodAnimalView(self)if(self.godAnimalView)then self.godAnimalView.ui:setVisible(false)end end
function hideTopAnimalView(self)if(self.topAnimalView)then self.topAnimalView.ui:setVisible(false)end end function
hideCounsellorView(self)if(self.counsellorView)then self.counsellorView.ui:setVisible(false)end end function
clearDetailView(self)if(self.detailView)then self.detailView:dispose()self.detailView=nil end end function
clearUnionView(self)if(self.unionView)then self.unionView:dispose()self.unionView=nil end end function clearBuddyView(
self)if(self.buddyView)then self.buddyView:dispose()self.buddyView=nil end end function clearGodAnimalView(self)if(self.godAnimalView)
then self.godAnimalView:dispose()self.godAnimalView=nil end end function clearTopAnimalView(self)if(self.topAnimalView)
then self.topAnimalView:dispose()self.topAnimalView=nil end end function clearCounsellorView(self)if(self.counsellorView)
then self.counsellorView:dispose()self.counsellorView=nil end end function clearFormationView(self)if(self.formationView)
then self.formationView:dispose()self.formationView=nil end end function moveListView(self,index)if(index>=5)then self.listView:jumpToBottom()
else self.listView:jumpToTop()end end function setCurrentShowHero(self,index)self:showDetailView()self.detailView:setCurrentPosition(
index)end function sendHeroOn(self,n)local heroInfo=n["data"]["heroInfo"]local pos=n["data"]["pos"]self.proxy:sendSetHero2PositionRequest(
pos,heroInfo["hid"])end function onHeroOnOK(self,n)local index,hid=n["data"][1],n["data"][2]self.formationSlotItem:addHero(
index)self.formationSlotItem:setSelect(index)self:setCurrentShowHero(index)end function updateFormationGodAnimal(self)
self.formationSlotItem:updateGodAnimal()self.formationSlotItem:refreshGodAnimalRedP()end function
updateFormationTopAnimal(self)self.formationSlotItem:updateTopAnimal()self.formationSlotItem:refreshTopAnimalRedP()end
function onUpdatePillIcon(self)if(self.detailView)then self.detailView:updateValue()end end function onHeroDetailClose(
self)if(self.detailView)then self.detailView:updateValue()end if self.buddyView then self.buddyView:update()end end
function back(self)g.moduleManager.backScene()end function clearResourcesUI(self)if(self._resourcesUI)then self._resourcesUI:dispose()
self._resourcesUI=nil end end function clearFormationSlotItem(self)if(self.formationSlotItem)then self.formationSlotItem:dispose()
self.formationSlotItem=nil end end function clear(self)g.fcChangeMotionItem:remove()g.tipsManager:removeAttributeChangeTips()
g.guideManager:unregister(self)self:removeRes()g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/heroFormation")self.currentPosition
=nil self:clearResourcesUI()self:removeNote()self:clearDetailView()self:clearUnionView()self:clearFormationView()self:clearFormationSlotItem()
self:clearBuddyView()self:clearGodAnimalView()self:clearTopAnimalView()self:clearCounsellorView()if(self.broadcastView)
then self.broadcastView:dispose()self.broadcastView=nil end end function getGuideName(self)return"FormationScene"end
function guideProcess(self,guideDto)self._guideDto=guideDto local nextStep=function()g.guideManager:nextStep(guideDto)
end if guideDto.subFlag==2 or guideDto.subFlag==3 or guideDto.subFlag==21 then local index=guideDto.subFlag if index~=21
and g.mainData.heroFormationData:getHeroInfo(index)then g.guideManager:jump(self._guideDto)return end if index==21 then
index=2 local info=g.mainData.heroFormationData:getHeroInfo(index)if info.level>1 then g.guideManager:jump(self._guideDto)
return end end g.guideUIManager:lockScreen(ccp(0,0),0,0)g.guideUIManager:setBlack(ccp(0,0),0,0)local delay=CCDelayTime:create(
1/60)local cb=CCCallFunc:create(function()self.listView:setTouchMovedEnabled(false)local btn=self.formationSlotItem:getSlotItemByIndex(
index)self.formationSlotItem:regGuideNextStepCb(nextStep)local _x,_y=btn:getPosition()local _size=btn:getSize()local pos
=btn:getParent():convertToWorldSpace(ccp(_x+_size.width/2,_y+_size.height/2))pos=g.util:adapterPosition(pos,false)if
guideDto.isLock then g.guideUIManager:lockScreen(pos,_size.width/2,_size.height/2)if guideDto.isBlackBg then g.guideUIManager:setBlack(
pos,_size.width/2,_size.height/2)else g.guideUIManager:hideBlack()end else g.guideUIManager:unlockScreen()end g.guideUIManager:showGuideFrame(
pos,_size.width/2,_size.height/2)end)self:runAction(CCSequence:createWithTwoActions(delay,cb))elseif guideDto.subFlag==1
then local btn=self.button_back local _x,_y=btn:getPosition()local _size=btn:getSize()local pos=btn:getParent():convertToWorldSpace(
ccp(_x+_size.width/2,_y-_size.height/2))pos=g.util:adapterPosition(pos,false)if guideDto.isLock then g.guideUIManager:lockScreen(
pos,_size.width/2,_size.height/2)if guideDto.isBlackBg then g.guideUIManager:setBlack(pos,_size.width/2,_size.height/2)
end end g.guideUIManager:showGuideFrame(pos,_size.width/2,_size.height/2)end end function guideClear(self)if self._guideDto
and(self._guideDto.subFlag==2 or self._guideDto.subFlag==3)then self.listView:setTouchMovedEnabled(true)end self._guideDto
=nil end function upToTop(self)if self.detailView then self.detailView:updateMoraleRed()end end end end,true)_R(
"game/modules/heroFormation/FormationUtil",function(...)module(...,seeall("lib.Class"),_PS)HeroConst=_RC"HeroConst"
ArmUtil=_RM"arm.ArmUtil"HeroProxy=_RM"hero.HeroProxy"ArmProxy=_RM"arm.ArmProxy"ArmConst=_RC"ArmConst"SpiritUtil=_RM
"heroSpirit.SpiritUtil"BrochureUtil=_RM"brochure.BrochureUtil"BingFuUtil=_RM"bingfu.BingFuUtil"PetProxy=_RM
"pet.PetProxy"SpiritProxy=_RM"heroSpirit.SpiritProxy"ArmRedProxy=_RM"armRed.ArmRedProxy"GodArmProxy=_RM
"godArm.GodArmProxy"ArmEvolveProxy=_RM"armEvolve.ArmEvolveProxy"PetProxy=_RM"pet.PetProxy"soulStoneUtil=_RM
"heroSoulStone.SoulStoneUtil"soulJadeUtil=_RM"heroSoulJade.SoulStoneUtil"_B(_M,"isHaveBetterArm",8011,"getEquipsByType",
6031,"getPositionRpState",7536,"getPositionRpStateByPos",7320,"getPositionArmRpState",6535,"_getPositionHaveHeroToFit",
6406,"isFormationHaveArmToFit",6441,"_getPositionHaveArmToFit",5587,"_compareOldArmWithNewArms",5529,"getToFitArms",6626,
"isHeroCanProgress",5424,"isHeroCanLevelUp",4881,"isArmCanProgress",7624,"isArmCanToRed",7886)function getHeroSkinState(
a,b)if not b or not g.mainData.heroSkinData or not g.mainData.heroSkinData:isOpen()then return false end local c=b.formationPos
and g.mainData.heroFormationData:getSkinInfo(b.formationPos)or nil if c and c.id and c.id>0 and c:getItem()and c:getItem():isSkinCanLevelUp()
then return true end local d=(b.record and b.record.heroSkin_dress_id)or{}for e,f in ipairs(d)do local h=g.mainData.heroSkinData:getSkinById(
f)if h and h:isSkinCanStarUp()then return true end end local i=g.mainData.heroSkinData:getSkinsNew()or{}for j,k in
ipairs(d)do if i[k]then return true end end return false end function getFashionState(a,b)if(b==1)then if(g.mainData.userdata.dress_id
==1)then local c=0 for d,e in pairs(g.mainData.userdata.dress_info)do c=c+1 end if(c>1)then return true end end if g.mainData.fashionBrightBookData:getFashionBrightBookRP()
then return true end end return false end _B(_M,"getToFitBrochure",6976,"getToFitBingFu",6223,"getToFitBingShu",6224,
"getToFitPloy",6226,"getToFitJobSkill",6225)function getToFitSpirits(a,b,c)local d={}local e={}local f=g.mainData.heroFormationData:getSpiritInfo(
b)local h=g.mainData.userdata.slot2Spirit local i=h[c]local j=f:getItem(c)local k=nil if(j)then k=j["type"]end for l,m
in pairs(g.mainData.bagData.bagSpiritMap)do if(m["dbItem"]["if_exp"]~=1)then if(i[m["affix_type"]])then if(f:isHaveType(
m["dbItem"]["type"])==false)then table.insert(d,m)elseif(m["type"]==k)then table.insert(d,m)end end end end local n=g.mainData.heroFormationData:getAllSpirits()
for o,p in pairs(n)do if(p["formationPos"]~=b)then if(i[p["affix_type"]])then if(f:isHaveType(p["dbItem"]["type"])==
false)then table.insert(e,p)elseif(p["type"]==k)then table.insert(e,p)end end end end return d,e end _B(_M,
"getToFitYanWu",6632,"isHaveBetterYanWu",517,"getToFitSoulStone",6586,"getToFitSoulJade",6585,"isHaveBetterSoulStone",
7095,"_compareOldSoulStoneWithNewBrochures",3767,"isHaveBetterSoulJade",7094,"_compareOldSoulJadeWithNewBrochures",3766,
"isHaveBetterSpirit",8033,"_compareOldSpiritWithNewSpirits",3765,"getPositionSpiritRpState",4559,
"isFormationHaveSpiritToFit",5383,"_getPositionHaveSpiritToFit",5520,"isSpiritCanProgress",2866,
"_getPositionHaveSpiritToProgress",5908,"isCanOpenUnionByIndex",6126,"isCanOpenUnion",6522,"isHaveBetterBrochure",7093,
"_compareOldBrochureWithNewBrochures",3764)function isHaveBetterBingFu(a,b)local c={}local d=g.mainData.heroFormationData:getBingFuInfo(
b)local e=d:getItem()for f,h in pairs(g.mainData.bingFuData.bingFuMap)do if(h.isActivate and(not h.formationPos))then
table.insert(c,h)end end if(e==nil)then return#c>0 else if(#c>0)then return a:_compareOldBingFuWithNewBingFus(e,c)else
return false end end end function isHaveBetterBingShu(a,b)local c={}local d=g.mainData.heroFormationData:getBingShuInfo(
b)local e=d:getItem()for f,h in pairs(g.mainData.bingShuData.bingShuMap)do if(h.isActivate and(not h.formationPos))then
table.insert(c,h)end end if(e==nil)then return#c>0 end return false end function isHaveBetterJobSkill(a,b)local c={}
local d=g.mainData.heroFormationData:getJobSkillInfo(b)local e=d:getItem()for f,h in pairs(g.mainData.jobData.jobSkillMap)
do if(h.isActivate and(not h.formationPos))then table.insert(c,h)end end if(e==nil)then return#c>0 end return false end
_B(_M,"_compareOldBingFuWithNewBingFus",3763,"isArmCanEvolve",5708)end)_R(
"game/modules/heroFormation/GodAnimalChooseItem",function(...)module(...,_SU"BaseListViewCell",_PS)FormationProxy=_RM(
"formation.FormationProxy"):ins()ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"TemplateItem=_RS
"item.TemplateItem"GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"GodAnimalProtectionProxy=_RM(
"godAnimal.protection.GodAnimalProtectionProxy"):ins()_B(_M,"ctor",7035)function setData(a,b,c)super.setData(a,b,c)local
d=b.dbItem a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))if b.progress_level>0 then a.nameLab:setText(
string.format("%s +%d",d.name,b.progress_level))else a.nameLab:setText(d.name)end a.levelLab:setText("LV."..b.reinforce_level)
a:addItemIcon(b)end _B(_M,"addItemIcon",7129,"iconSelected",5079)function createEventTable(a)local b={}b["Button_add"]=
function()local b={}b["item"]=a.data sendNotification(g.noteConst.NOTE_GODANIMAL_CHOOSE,b)end return b end _B(_M,
"createTabSound",1917,"clearData",222,"dispose",224)end)_R("game/modules/heroFormation/GodAnimalChoosePanel",function(
...)module(...,_SU"BasePanel",_PS)FormationProxy=_RM("formation.FormationProxy"):ins()ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"GodAnimalChooseItem=_RM"heroFormation.GodAnimalChooseItem"GodAnimalProtectionProxy=_RM(
"godAnimal.protection.GodAnimalProtectionProxy"):ins()TYPE_FORMATION=1 TYPE_PROTECTION=2 _B(_M,"dispose",994,"clear",
2240)function removeNoter(a)removeNotification(g.noteConst.NOTE_GODANIMAL_CHOOSE,a)end function addNoter(a)
regNotification(g.noteConst.NOTE_GODANIMAL_CHOOSE,a.receiveChooseNoter,a)end _B(_M,"ctor",5945)function initPanel(a)a:setOutSideClose(
true)a.panel=g.baseJsonUI:new("UI_heroFormation_godAnimalChoose")a:addWidget(a.panel)a:initComp()end function initComp(a)
local b=g.mainData.bagData:getItemsByType(g.itemConsts.ITEM_TYPE_GOD_ANIMAL)if a.use_type==TYPE_FORMATION then local c=g.mainData.heroFormationData.godAnimalData
if a.index==1 then if c[2]~=nil then b=a:exceptGodAnimal(b,c[2].dbItem.position)end if c[3]~=nil then b=a:exceptGodAnimalByProtoId(
b,c[3].dbItem.prototype)end if c[4]~=nil then b=a:exceptGodAnimalByProtoId(b,c[4].dbItem.prototype)end elseif a.index==2
then if c[1]~=nil then b=a:exceptGodAnimal(b,c[1].dbItem.position)end if c[3]~=nil then b=a:exceptGodAnimalByProtoId(b,c[
3].dbItem.prototype)end if c[4]~=nil then b=a:exceptGodAnimalByProtoId(b,c[4].dbItem.prototype)end elseif a.index==3
then if c[1]~=nil then b=a:exceptGodAnimalByProtoId(b,c[1].dbItem.prototype)end if c[2]~=nil then b=a:exceptGodAnimalByProtoId(
b,c[2].dbItem.prototype)end if c[4]~=nil then b=a:exceptGodAnimalByProtoId(b,c[4].dbItem.prototype)end elseif a.index==4
then if c[1]~=nil then b=a:exceptGodAnimalByProtoId(b,c[1].dbItem.prototype)end if c[2]~=nil then b=a:exceptGodAnimalByProtoId(
b,c[2].dbItem.prototype)end if c[3]~=nil then b=a:exceptGodAnimalByProtoId(b,c[3].dbItem.prototype)end end end a:sortGodAnimalBagData(
b)local d=a.panel:getUIByName("ListView_godAnimal")local e=a.panel:getUIByName("Label_empty")if#b==0 then e:setVisible(
true)else e:setVisible(false)end d:setDirection(1)d:setTouchEnabled(true)d:setBounceEnabled(true)a.godAnimalLVA=
ListViewWithBaseCellAdapter:new()a.godAnimalLVA:regUI(d,GodAnimalChooseItem,131,10,2,457,18)a.godAnimalLVA:resetData(b)
end _B(_M,"exceptGodAnimal",5137,"exceptGodAnimalByProtoId",5138,"sortGodAnimalBagData",7526)function receiveChooseNoter(
a,b)local c=b["data"]if c then local d=c["item"]local e=function()local b=a.sure_back a:close()if b then b()end end if a.use_type
==TYPE_FORMATION then FormationProxy:sendAddGodAnimal(d,a.index,e)else GodAnimalProtectionProxy:sendAddProtection(d,a.protection_id,
e)end end end function getName(a)return g.panelNameConst.godAnimalChoosePanel end end)_R(
"game/modules/heroFormation/HeroAuraDetailPanel",function(...)module(...,_SU"BasePanel",_PS)HeroAuraDetailCell=_RM
"heroFormation.component.HeroAuraDetailCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"function ctor(a,
b,c)super.ctor(a)if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.aura_id=c
a:initLayout()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroFormation_aura_group")a:addWidget(
a.panel)a.listView_hero=a.panel:getUIByName("ListView_hero")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(
a.listView_hero,HeroAuraDetailCell,105,10,1,204,0)a.label_title=a.panel:getUIByName("Label_tilte")a:refreshPanel()end
function refreshPanel(a)local b=g.databaseManager.heroAuraReader:getRowById(a.aura_id)a._listViewAdapter:resetData(b[
"condition_ids"])a:setListViewPos(b["condition_ids"])a.label_title:setText(b["condition_name"])end _B(_M,
"setListViewPos",5332,"dispose",224)function getName(a)return g.panelNameConst.heroAuraDetailPanel end end)_R(
"game/modules/heroFormation/HeroAuraPanel",function(...)module(...,_SU"BasePanel",_PS)AttrItemAuraItem=_RM
"heroFormation.component.attr.AttrItemAuraItem"_B(_M,"ctor",3266)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroFormation_auraPop")a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_aura")a:updateContent()end
function updateContent(a)local b=a.heroInfo:getAuraInfo()for c,d in ipairs(a.heroInfo["record"]["aura_id"])do local e=g.databaseManager.heroAuraReader:getRowById(
d)local f=AttrItemAuraItem:new()f:setHeroInfo(a.heroInfo,d)local h=false for i,j in ipairs(b)do if d==j then h=true
break end end f:setState(h)a.listView:pushBackCustomItem(f)end end _B(_M,"dispose",224)function getName(a)return g.panelNameConst.heroAuraPanel
end end)_R("game/modules/heroFormation/HeroCareerPanel",function(...)module(...,_SU"BasePanel",_PS)_B(_M,"ctor",2694)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroFormation_career")a:addWidget(a.panel)local b=a.panel:getUIByName(
"Label_type1")local c=a.panel:getUIByName("Label_type2")local d=a.panel:getUIByName("Label_type3")local e=a.panel:getUIByName(
"Label_type4")b:addChild(a:_creatIcon("career_3"))c:addChild(a:_creatIcon("career_2"))d:addChild(a:_creatIcon("career_4"))
e:addChild(a:_creatIcon("career_1"))end function _creatIcon(a,b)local c=ImageView:create()c:setAnchorPoint(CCPoint(0,0))
c:setPosition(ccp(-80,-25))c:loadTexture("gameImage/career/"..b..".png")return c end function getName(a)return g.panelNameConst.formationHeroCareer
end end)_R("game/modules/heroFormation/HeroChoosePanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
HeroChooseItem=_RM"heroFormation.component.HeroChooseItem"HeroUtil=_RM"hero.HeroUtil"FormationProxy=_RM
"formation.FormationProxy"ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"ListViewTitleDto=_RS"ListViewTitleDto"
TYPE_ON_FORMATION=1 TYPE_PARTNER=2 TYPE_BUDDY=3 titleCellHeight=30 function ctor(a,b,c)super.ctor(a)if type(c)~="table"
then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.type=c[1]a.pos=c[2]if(a.type==
TYPE_ON_FORMATION)then a.heroInfo_source=g.mainData.heroFormationData:getHeroInfo(a.pos)elseif(a.type==TYPE_PARTNER)then
a.heroInfo_source=g.mainData.heroFormationData:getPartnerHeroInfo(a.pos)elseif(a.type==TYPE_BUDDY)then a.heroInfo_source
=g.mainData.heroFormationData:getBuddyHeroInfo(a.pos)end a.proxy=FormationProxy:ins()a.proxy:checkDataAvialable(function()
a:dataReady()end)end function dataReady(a)a:regNote()a:initLayout()g.guideManager:register(a)a:setBlackBg()local b=
CCDelayTime:create(1/60)local c=CCCallFunc:create(function()a:setOutSideClose(true)end)a:runAction(CCSequence:createWithTwoActions(
b,c))end function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroFormation_choose")a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(a.panel)a.listView=ListViewWithTitleLineAdapter:new()a.listView:regUI(
a.panel:getUIByName("ListView_14"),a.cellClass,140,ArmSelectTitleItem,titleCellHeight,0,2,465)a.listView:regCellCreater(
a.cellCreater,a)a.listView:resetData(a:getHeroList())end function cellCreater(a,b,c)local d=a.listView:getCellByCellTypeFromPool(
"HeroChooseItem")if d==nil then d=HeroChooseItem:new()d:setCellType("HeroChooseItem")end d.onButtonCallback=function()g.guideManager:nextStep(
a._guideDto);a:onItemButtonTouch(c[1],d.heroInfo)end return d end function onUpdate(a)a.listView:resetData(a:getHeroList())
end function onItemButtonTouch(a,b,c)if(a.type==TYPE_PARTNER)then sendNotification(g.noteConst.FORMATION_PARTNER_ON,b[
"hid"])elseif(a.type==TYPE_BUDDY)then a.proxy:sendSetBuddyRequest(a.pos,b["hid"])else if c:isOnFormation()then a.proxy:transHeroPos(
a.pos,b.formationPos)else a.proxy:sendSetHero2PositionRequest(a.pos,b["hid"])end end end function regNote(a)
regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)regNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a.onHeroOnOK,
a)regNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a.onHeroOnOK,a)regNotification(g.noteConst.HERO_LV_UP_OK,a.onUpdate,
a)regNotification(g.noteConst.HERO_PROGRESS_OK,a.onUpdate,a)end function removeNote(a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,
a)removeNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a)removeNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a)
removeNotification(g.noteConst.HERO_LV_UP_OK,a)removeNotification(g.noteConst.HERO_PROGRESS_OK,a)end _B(_M,"onHeroOnOK",
143)function getHeroList(a)if(a.type==TYPE_ON_FORMATION)then return a:formationData()elseif(a.type==TYPE_PARTNER or a.type
==TYPE_BUDDY)then return a:partnerData()end end function partnerData(a)local b={}local c=nil if(a.heroInfo_source)then c
=a.heroInfo_source["record"]["prototype"]end for d,e in pairs(g.mainData.herosData.heroInfoMap)do local f=e["record"][
"prototype"]if(g.mainData.heroFormationData.unionMap[f]==nil)then a:addHeroListItem(e,b)elseif(f==c and not e:isOnFormation())
then a:addHeroListItem(e,b)end end table.sort(b,HeroUtil.sortHeroInfo)return b end function formationData(a)local b={}
local c={}local d={}local e=nil if(a.heroInfo_source)then e=a.heroInfo_source["record"]["prototype"]end if a.heroInfo_source
then for f,h in pairs(g.mainData.heroFormationData:getAllHeroInfo())do local i=h["record"]["prototype"]if not(i==e or h.isProtagonist)
then table.insert(c,{h,0})end end end for j,k in pairs(g.mainData.herosData.heroInfoMap)do local l=k["record"][
"prototype"]if(g.mainData.heroFormationData.unionMap[l]==nil)then a:addHeroListItem(k,d)elseif(l==e and not k:isOnFormation())
then a:addHeroListItem(k,d)end end table.sort(c,HeroUtil.sortHeroInfo)table.sort(d,HeroUtil.sortHeroInfo)local m=
ListViewTitleDto:new()m:setData(lang("translate_938"))table.insert(b,m)for n,o in ipairs(d)do table.insert(b,o)end if#c>
0 then local p=ListViewTitleDto:new()p:setData(lang("translate_637"))table.insert(b,p)for q,r in ipairs(c)do table.insert(
b,r)end end return b end _B(_M,"addHeroListItem",7723,"createEventTable",533,"createTabSound",533,"clear",1290)function
getName(a)return g.panelNameConst.formationHeroChoose end function getGuideName(a)return"HeroChoosePanel"end function
guideProcess(a,b)a._guideDto=b if b.subFlag==2 then local c=CCDelayTime:create(1/60)local d=CCCallFunc:create(function()
Logger.showInfo("guideProcess-----")local c=a.listView:getCellByIndex(2)local d=c:getInBtn()local e,f=d:getPosition()
local h=d:getSize()local i=d:getParent():convertToWorldSpace(ccp(e,f))i=g.util:adapterPosition(i,false)if b.isLock then
g.guideUIManager:lockScreen(i,h.width/2,h.height/2)if b.isBlackBg then g.guideUIManager:setBlack(i,h.width/2,h.height/2)
end end g.guideUIManager:showGuideFrame(i,h.width/2,h.height/2)end)a:runAction(CCSequence:createWithTwoActions(c,d))end
end _B(_M,"guideClear",108)end)_R("game/modules/heroFormation/HeroConditionUnionPanel",function(...)module(...,_SU
"BasePanel",_PS)HeroConditionUnionCell=_RM"heroFormation.component.HeroConditionUnionCell"ListViewWithBaseCellAdapter=
_RU"ListViewWithBaseCellAdapter"function ctor(a,b,c)super.ctor(a)if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor
=true end return end a.union_id=c a:initLayout()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroFormation_union_group")a:addWidget(a.panel)a.listView_hero=a.panel:getUIByName("ListView_hero")a._listViewAdapter
=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_hero,HeroConditionUnionCell,105,10,1,204,0)a.label_title
=a.panel:getUIByName("Label_tilte")a:refreshPanel()end function refreshPanel(a)local b=g.databaseManager.heroUnionReader:getRowById(
a.union_id)a._listViewAdapter:resetData(b["condition_ids"])a:setListViewPos(b["condition_ids"])a.label_title:setText(b[
"condition_name"])end _B(_M,"setListViewPos",5332,"dispose",224)function getName(a)return g.panelNameConst.heroConditionUnionPanel
end end)_R("game/modules/heroFormation/HeroDetailAttrPanel",function(...)module(...,_SU"BasePanel",_PS)
DetailAttrItemCommon=_RM"heroFormation.component.detailAttr.DetailAttrItemCommon"DetailAttrItemSenior=_RM
"heroFormation.component.detailAttr.DetailAttrItemSenior"DetailAttrItemSuper=_RM
"heroFormation.component.detailAttr.DetailAttrItemSuper"_B(_M,"ctor",3266)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroDetailAttr_panel")a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_attr")local b=
DetailAttrItemCommon:new()a._c1=b if a.heroInfo then b:setHeroInfo(a.heroInfo)end a.listView:pushBackCustomItem(b)b=
DetailAttrItemSenior:new()a._c2=b if a.heroInfo then b:setHeroInfo(a.heroInfo)end a.listView:pushBackCustomItem(b)b=
DetailAttrItemSuper:new()a._c3=b if a.heroInfo then b:setHeroInfo(a.heroInfo)end a.listView:pushBackCustomItem(b)end
function reOpen(a,c)local md=(_G.TMContext and _G.TMContext.isActive and _G.TMContext.isActive()and g.mainData_TM)or g.mainData
a.heroInfo=c or a.heroInfo or(md and md.heroFormationData and md.heroFormationData.getHeroInfo and md.heroFormationData:getHeroInfo(
1))or(md and md.herosData and md.herosData:getMajorHeroInfo())if a.heroInfo and a.listView then a.listView:removeAllItems()
local b=DetailAttrItemCommon:new()a._c1=b b:setHeroInfo(a.heroInfo)a.listView:pushBackCustomItem(b)b=
DetailAttrItemSenior:new()a._c2=b b:setHeroInfo(a.heroInfo)a.listView:pushBackCustomItem(b)b=DetailAttrItemSuper:new()a._c3
=b b:setHeroInfo(a.heroInfo)a.listView:pushBackCustomItem(b)end end function getName(a)return g.panelNameConst.formationHeroDetailAttr
end end)_R("game/modules/heroFormation/HeroDetailPanel",function()return function(...)module(...,seeall("ui.BasePanel"),
package.seeall)HeroAttrUIAdapter=require("game.modules.heroFormation.component.attr.HeroAttrUIAdapter")HeroLvUpUIAdapter
=require("game.modules.heroFormation.component.HeroLvUpUIAdapter")HeroProgressUIAdapter=require(
"game.modules.heroFormation.component.HeroProgressUIAdapter")HeroStarUpUIAdapter=require(
"game.modules.heroFormation.component.HeroStarUpUIAdapter")HeroGuideUIAdapter=require(
"game.modules.heroFormation.component.HeroGuideUIAdapter")HeroEvaluateUIAdapter=require(
"game.modules.heroFormation.component.HeroEvaluateUIAdapter")HeroWashUIAdapter=require(
"game.modules.heroFormation.component.HeroWashUIAdapter")ResourcesUI=require(
"game.modules.uiModule.ResourcesFreeCombineUI")BaseCountryIcon=require("game.struct.icon.BaseCountryIcon")BaseCareerIcon
=require("game.struct.icon.BaseCareerIcon")ArmSucessEffectUtil=require("game.modules.arm.ArmSucessEffectUtil")HeroProxy=
require("game.modules.hero.HeroProxy")FormationProxy=require("game.modules.formation.FormationProxy")UIEffectUtil=
require("ui.UIEffectUtil")FormationTipUtil=require("game.modules.heroFormation.FormationTipUtil")AttrCalculateUtil=
require("game.modules.heroFormation.AttrCalculateUtil")BagConsts=require("game.modules.bag.BagConst.BagConsts")
LihuiSprite=require("ui.lihui.LihuiSprite")HeroPillProxy=require("game.modules.heroPill.main.HeroPillProxy")
TabButtonList=require("ui.TabButtonList")CircularQueue=require("lib.CircularQueue")TYPE_DEFAULT=0 TYPE_PARTNER=1
TYPE_FORMATION=2 TYPE_BUDDY=3 PAGE_INFO=1 PAGE_LEVELUP=2 PAGE_PROGRESS=3 PAGE_DENSITY=4 PAGE_GUIDE=6 PAGE_EVALUATE=7
PAGE_WASH=5 adapterMap={}adapterMap[PAGE_INFO]=HeroAttrUIAdapter adapterMap[PAGE_LEVELUP]=HeroLvUpUIAdapter adapterMap[
PAGE_PROGRESS]=HeroProgressUIAdapter adapterMap[PAGE_DENSITY]=HeroStarUpUIAdapter adapterMap[PAGE_GUIDE]=
HeroGuideUIAdapter adapterMap[PAGE_EVALUATE]=HeroEvaluateUIAdapter adapterMap[PAGE_WASH]=HeroWashUIAdapter
resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_LEVELUP]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[
PAGE_PROGRESS]={g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,10010}}resourcesUIMap[PAGE_DENSITY]
={g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,g.priceTypeConst.ITEM_STAR_ID}}resourcesUIMap[
PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_EVALUATE]={g.priceTypeConst.FC,
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_WASH]={g.priceTypeConst.GOLD,15,{g.priceTypeConst.ITEM,
10030},{g.priceTypeConst.ITEM,19070}}function ctor(self,options,args)super.ctor(self)if type(args)~="table"or not args[1]
then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end g.bezierGrainUtil:clearAll()
self.adapterInsMap={}local hid=args[1]self.type=args[2]or TYPE_DEFAULT self.page=args[3]or PAGE_INFO self.partnerPos=
args[5]self.is_show_only_page_info=args["is_show_only_page_info"]or false self.bg_path=args["bg_path"]self.guideToMainScene
=nil self.motion_id_map={}self:loadRes()self:initQueue(args[4],hid)self:regNote()self:initLayout()self:setHid(hid)self:setPage()
self._levelupBtn=self.panel:getUIByName("Button_levelUp")self._progressBtn=self.panel:getUIByName("Button_jinJie")self.fc,
self.attrMap_total=g.mainData.heroFormationData:getFc()local curguide=g.guideManager:getCurStepDto()if curguide~=nil and(
curguide.id==144 or curguide.id==143 or curguide.id==142 or curguide.id==171 or curguide.id==172 or curguide.id==173)
then else self:playHeroSound()end self:panelReady()end function loadRes(self)g.assetManager:loadRes(
"common/wujiangshengji_shengji_down")g.assetManager:loadRes("common/wujiangshengji_shengji_up")g.assetManager:loadRes(
"common/wjlihuisjTX_renwu")end function removeRes(self)g.assetManager:removeRes("common/wujiangshengji_shengji_down")g.assetManager:removeRes(
"common/wujiangshengji_shengji_up")g.assetManager:removeRes("common/wjlihuisjTX_renwu")end function loadHeroRes(self,id)
if(self.motion_id_map[id]==nil)then g.assetManager:loadRoleRes(id)self.motion_id_map[id]=true end end function
clearHeroRes(self)for id,_ in pairs(self.motion_id_map)do g.assetManager:removeHeroRes(id)end end function initQueue(
self,arr,hid)if(arr)then self.queue=CircularQueue:new()self.queue:init(arr,hid)end end function setPage(self)self:initTabButtons(
self.page)self:showUIAdapter(self.page)self:addResourceUI(self.page)end function updateButtonPill(self)if(self.heroInfo
==nil)or self.currentAdapterPage==PAGE_WASH then self.button_pill:setVisible(false)else if self.heroInfo:isCanUpPill()
then local b=HeroPillProxy:ins():checkRedPoint(self.heroInfo)self.image_pillRed:setVisible(b)self.button_pill:setVisible(
true)else self.button_pill:setVisible(false)self.image_pillRed:setVisible(false)end end end function
updateButtonJointSkill(self)self.button_jointSkill:setVisible(false)self.image_jointSkillRed:setVisible(false)if not
self.heroInfo then return end if self.currentAdapterPage==PAGE_WASH then return end local jointSkill_open=g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_131)if jointSkill_open and self.heroInfo.quality>=7 and self.heroInfo.record["jointskill_open"]
then self.button_jointSkill:setVisible(true)local jointSkillItem=g.mainData.jointSkillData:getJointSkillItem(self.heroInfo.htid)
if jointSkillItem then self.image_jointSkillRed:setVisible(jointSkillItem:checkRedPoint())end end end function
updateButtonDarkGold(self)self.button_darkGold:setVisible(false)self.image_darkGoldRed:setVisible(false)if not self.heroInfo
then return end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_139)then return end if self.currentAdapterPage
==PAGE_WASH then return end if self.heroInfo:isCanUpDarkGold()then self.button_darkGold:setVisible(true)else self.button_darkGold:setVisible(
false)end if self.heroInfo:isCanUpDarkGold()then local b=HeroProxy:ins():isCanUpDarkGold(self.heroInfo)self.image_darkGoldRed:setVisible(
b)return true,b end end function updateButtonPurpleGold(self)self.button_purpleGold:setVisible(false)self.image_purpleGoldRed:setVisible(
false)if not self.heroInfo then return end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_156)
then return end if self.currentAdapterPage==PAGE_WASH then return end if self.heroInfo:isCanUpPurpleGold()then self.button_purpleGold:setVisible(
true)else self.button_purpleGold:setVisible(false)end if self.heroInfo:isCanUpPurpleGold()then local b=HeroProxy:ins():isCanUpPurpleGold(
self.heroInfo)self.image_purpleGoldRed:setVisible(b)return true,b end end function updateButtonColorGold(self)self.button_colorGold:setVisible(
false)self.image_colorGoldRed:setVisible(false)if not self.heroInfo then return end if not g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_187)then return end if self.currentAdapterPage==PAGE_WASH then return end if self.heroInfo:isCanUpColorGold()
then self.button_colorGold:setVisible(true)else self.button_colorGold:setVisible(false)end if self.heroInfo:isCanUpColorGold()
then local b=HeroProxy:ins():isCanToColorGold(self.heroInfo)or HeroProxy:ins():isColorGoldGiftRedPoint(self.heroInfo)
self.image_colorGoldRed:setVisible(b)return true,b end end function updateButtonTrayGold(self)self.button_trayGold:setVisible(
false)self.image_trayGoldRed:setVisible(false)if not self.heroInfo then return end if not g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_217)then return end if self.currentAdapterPage==PAGE_WASH then return end if self.heroInfo:isCanUpTrayGold()
then self.button_trayGold:setVisible(true)else self.button_trayGold:setVisible(false)end if self.heroInfo:isCanUpTrayGold()
then local b=HeroProxy:ins():isCanToTrayGold(self.heroInfo)or HeroProxy:ins():isTrayGoldGiftRedPoint(self.heroInfo)self.image_trayGoldRed:setVisible(
b)return true,b end end function updateButtonGildGold(self)self.button_gildGold:setVisible(false)self.image_gildGoldRed:setVisible(
false)if not self.heroInfo then return end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_245)
then return end if self.currentAdapterPage==PAGE_WASH then return end if self.heroInfo:isCanUpGildGold()then self.button_gildGold:setVisible(
true)else self.button_gildGold:setVisible(false)end if self.heroInfo:isCanUpGildGold()then local b=HeroProxy:ins():isCanToGildGold(
self.heroInfo)or HeroProxy:ins():isGildGoldGiftRedPoint(self.heroInfo)self.image_gildGoldRed:setVisible(b)return true,b
end end function updateButtonIronGold(self)self.button_ironGold:setVisible(false)self.image_ironGoldRed:setVisible(false)
if not self.heroInfo then return end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_275)then
return end if self.currentAdapterPage==PAGE_WASH then return end if self.heroInfo:isCanUpIronGold()then self.button_ironGold:setVisible(
true)else self.button_ironGold:setVisible(false)end if self.heroInfo:isCanUpIronGold()then local b=HeroProxy:ins():isCanToIronGold(
self.heroInfo)or HeroProxy:ins():isIronGoldGiftRedPoint(self.heroInfo)self.image_ironGoldRed:setVisible(b)return true,b
end end function updateButtonBreach(self)if(self.heroInfo==nil)then self.button_herobreach:setVisible(false)elseif self.currentAdapterPage
==PAGE_WASH then self.button_herobreach:setVisible(false)else local map=self.HeroProxy:ins().upgrade_limit local quality
=self.heroInfo["quality"]if(map and map[quality]and#self.heroInfo["record"]["hero_upgrade_ids"]>0)then self.button_herobreach:setVisible(
true)local b=self.HeroProxy:ins():isHeroCanUpgrade(self.heroInfo)self.image_breachRed:setVisible(b)else self.button_herobreach:setVisible(
false)end end end function setHid(self,hid)local heroInfo=self:_getHeroInfo(hid)if(heroInfo==nil)then return end self.heroInfo
=self:_getHeroInfo(hid)self:updateSomeButtons()self:updateButtonJointSkill()self:updateButtonBreach()self:updateButtonGroup()
if(self.type==TYPE_DEFAULT)then self.button_change:setVisible(false)self.button_takeOff:setVisible(false)else if(self.heroInfo[
"isProtagonist"])then self.button_change:setVisible(false)self.button_takeOff:setVisible(false)else self.button_change:setVisible(
true)self.button_takeOff:setVisible(true)end end self.label_name:setText(self.heroInfo:getNameWitheEvolveLevel())self.label_ziZhi:setText(
self.heroInfo["record"]["qualification"])self.label_level:setText(self.heroInfo["level"])local r,g,b=g.qualityColourConst.getColourByQualityId(
self.heroInfo:getQuality())self.label_name:setColor(ccc3(r,g,b))self:addHeroView()self:setCareerIcon()self:setCountryIcon()
self:setRedPoint()self:setFc()end function updateSomeButtons(self)if self.currentAdapterPage==PAGE_WASH then self.button_awake:setVisible(
false)self.button_gold:setVisible(false)self.button_pill:setVisible(false)self.button_dress:setVisible(false)self.button_story_dress:setVisible(
false)else if(g.mainData.userdata:isOpenHeroAwake()and self.heroInfo["record"]["hero_awake_open"]==1)then self.button_awake:setVisible(
true)else self.button_awake:setVisible(false)end if self.heroInfo:isCanUpPill()then self.button_pill:setVisible(true)
else self.button_pill:setVisible(false)end self.button_story_dress:setVisible(self.heroInfo["record"][
"heroStory_dress_open"]==1)local is_show_button_dress=self.heroInfo["record"]["hero_dress_open"]==1 self.button_dress:setVisible(
is_show_button_dress)local is_dress_red=false for _,id in ipairs(self.heroInfo["record"]["dress_id"])do is_dress_red=
is_dress_red or g.mainData.heroDressData.dress_new[id]end self.image_dressRed:setVisible(is_dress_red)end end function
setFc(self)if(self.heroInfo["formationPos"])then self.image_zhanli:setVisible(true)self.image_num_fc:setText(self.heroInfo:getFc())
else self.image_zhanli:setVisible(false)self.image_num_fc:setVisible(false)end end function setCountryIcon(self)if(self.heroInfo[
"record"]["country"])then local path=string.format("%scountry/country_%s.png",g.resPathConst.GameImage,self.heroInfo[
"record"]["country"])self.image_country:loadTexture(path)self.image_country:setVisible(true)else self.image_country:setVisible(
false)end end function setCareerIcon(self)if(self.heroInfo["record"]["career"])then local path=string.format(
"%scareer/career_%s.png",g.resPathConst.GameImage,self.heroInfo["record"]["career"])self.image_career:loadTexture(path)
self.image_career:setVisible(true)else self.image_career:setVisible(false)end end function _getHeroInfo(self,hid)return
g.mainData.herosData:getHeroInfo(hid)end function setTabBtnListVisible(self)self.tabButtons:resetBtnVisible()local
is_hide_evaluate=false local indexMap={}if(self.is_show_only_page_info)then indexMap[PAGE_LEVELUP]=true indexMap[
PAGE_DENSITY]=true indexMap[PAGE_PROGRESS]=true indexMap[PAGE_GUIDE]=true indexMap[PAGE_WASH]=true is_hide_evaluate=true
else if(self.heroInfo["isProtagonist"])then indexMap[PAGE_LEVELUP]=true indexMap[PAGE_GUIDE]=true end local
hero_star_open=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_29)if(not hero_star_open or self.heroInfo[
"record"]["hero_destiny_ids"]==nil)then indexMap[PAGE_DENSITY]=true end if(self.heroInfo:isCanProgress()==false)then
indexMap[PAGE_PROGRESS]=true end if(self.heroInfo["isProtagonist"]or self.heroInfo["quality"]<5)then is_hide_evaluate=
true end if(HeroProxy:ins():checkOpenWash(self.heroInfo)==false)then indexMap[PAGE_WASH]=true end end if(next(indexMap))
then self.tabButtons:setBtnVisible(indexMap)end self.button_evaluate:setVisible(false)end function bagUpdate(self)self:setRedPoint()
end function setRedPoint(self)self.image_level_redpoint:setVisible(false)self.image_jinjie_redpoint:setVisible(false)
self.image_star_redpoint:setVisible(false)if(self.heroInfo["isProtagonist"]==false)then local b=HeroProxy:ins():isHeroCanLevelUp(
self.heroInfo)self.image_level_redpoint:setVisible(b)end if(self.heroInfo:isCanProgress())then local b=HeroProxy:ins():isHeroCanProgress(
self.heroInfo)self.image_jinjie_redpoint:setVisible(b)end local hero_star_open=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_29)
if(hero_star_open and self.heroInfo["record"]["hero_destiny_ids"])then local can_up_star=HeroProxy:ins():isHeroCanUpStar(
self.heroInfo)self.image_star_redpoint:setVisible(can_up_star)end self.image_awakeRed:setVisible(false)if(g.mainData.userdata:isOpenHeroAwake()
and self.heroInfo["record"]["hero_awake_open"]==1)then local b=HeroProxy:ins():isCanAwake(self.heroInfo)self.image_awakeRed:setVisible(
b)end self.image_pillRed:setVisible(false)if self.heroInfo:isCanUpPill()then local b=HeroPillProxy:ins():checkRedPoint(
self.heroInfo)self.image_pillRed:setVisible(b)end self:updateButtonBreach()self:updateButtonPill()self:updateButtonJointSkill()
self:updateButtonGroup()end function updateButtonGold(self)if self.heroInfo:isCanUpGold()then local b=HeroProxy:ins():isCanUpGold(
self.heroInfo)self.image_goldRed:setVisible(b)self.button_gold:setVisible(true)return true,b end return false,false end
function updateButtonGroup(self)local funArr={"updateButtonGold","updateButtonDarkGold","updateButtonPurpleGold",
"updateButtonColorGold","updateButtonTrayGold","updateButtonGildGold","updateButtonIronGold"}local redNum=0 local btnNum
=0 self.button_group:setVisible(false)self.button_zhankai:setVisible(false)self.button_groupRed:setVisible(false)self.image_zhankai:setVisible(
false)self.button_gold:setVisible(false)self.image_goldRed:setVisible(false)if self.currentAdapterPage==PAGE_WASH then
return end for k,v in ipairs(funArr)do if self[v]then local btnShow,redShow=self[v](self)if btnShow then btnNum=btnNum+1
end if redShow then redNum=redNum+1 end end end self.button_group:setVisible(btnNum>0)self.button_groupRed:setVisible(
redNum>0)end function initLayout(self)self.panel=g.baseJsonUI:new("UI_heroDetail_main")self:addWidget(self.panel)self.panel:addEvent(
self:createEventTable())self.panel:addTouchBeginSoundMap(self:createTabSound())self.label_name=self.panel:getUIByName(
"Label_name")self.label_ziZhi=self.panel:getUIByName("Label_ziZhiValue")self.label_level=self.panel:getUIByName(
"Label_levelValue")self.button_change=self.panel:getUIByName("Button_change")self.button_takeOff=self.panel:getUIByName(
"Button_takeOff")self.panel_hero=self.panel:getUIByName("Panel_hero")self.panel_career=self.panel:getUIByName(
"Panel_career")self.button_back=self.panel:getUIByName("Button_back")self.button_hero=self.panel:getUIByName(
"Button_hero")self.button_left=self.panel:getUIByName("Button_left")self.button_right=self.panel:getUIByName(
"Button_right")self.image_level_redpoint=self.panel:getUIByName("Image_level_redpoint")self.image_jinjie_redpoint=self.panel:getUIByName(
"Image_jinjie_redpoint")self.image_star_redpoint=self.panel:getUIByName("Image_jiangxing_redpoint")self.img_star_gift=
self.panel:getUIByName("Image_bg_star")self.label_star_gift_level=self.panel:getUIByName("Label_star_level")self.label_star_gift_des
=self.panel:getUIByName("Label_star_attr")self.image_bg=self.panel:getUIByName("Image_bg")self.image_country=self.panel:getUIByName(
"Image_country")self.image_career=self.panel:getUIByName("Image_career")self.image_zhanli=self.panel:getUIByName(
"Image_zhanli")self.panel_zhanli=self.panel:getUIByName("Panel_zhanli")self.image_num_fc=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,
0)self.panel_zhanli:addChild(self.image_num_fc)self.button_evaluate=self.panel:getUIByName("Button_evaluate")self.button_evaluate:setVisible(
false)self.button_awake=self.panel:getUIByName("Button_awake")self.image_awakeRed=self.panel:getUIByName(
"Image_awakeRed")self.button_dress=self.panel:getUIByName("Button_dress")self.image_dressRed=self.panel:getUIByName(
"Image_dressRed")self.button_story_dress=self.panel:getUIByName("Button_storyDress")self.image_story_dress_red=self.panel:getUIByName(
"Image_storyDressRed")self.image_story_dress_red:setVisible(false)self.button_gold=self.panel:getUIByName("Button_gold")
self.button_darkGold=self.panel:getUIByName("Button_darkGold")self.button_purpleGold=self.panel:getUIByName(
"Button_purpleGold")self.button_colorGold=self.panel:getUIByName("Button_colorGold")self.button_trayGold=self.panel:getUIByName(
"Button_trayGold")self.button_gildGold=self.panel:getUIByName("Button_gilding")self.button_ironGold=self.panel:getUIByName(
"Button_ironGold")self.button_group=self.panel:getUIByName("Button_group")self.button_zhankai=self.panel:getUIByName(
"Button_zhankai")self.button_groupRed=self.panel:getUIByName("Button_groupRed")self.image_zhankai=self.panel:getUIByName(
"Image_zhankai")self.image_goldRed=self.panel:getUIByName("Image_goldRed")self.image_darkGoldRed=self.panel:getUIByName(
"Image_darkGoldRed")self.image_purpleGoldRed=self.panel:getUIByName("Image_purpleGoldRed")self.image_colorGoldRed=self.panel:getUIByName(
"Image_colorGoldRed")self.image_trayGoldRed=self.panel:getUIByName("Image_trayGoldRed")self.image_gildGoldRed=self.panel:getUIByName(
"Image_gildingRed")self.image_ironGoldRed=self.panel:getUIByName("Image_ironGoldRed")self.button_herobreach=self.panel:getUIByName(
"Button_herobreach")self.image_breachRed=self.panel:getUIByName("Image_breachRed")self.button_pill=self.panel:getUIByName(
"Button_pill")self.image_pillRed=self.panel:getUIByName("Image_pillRed")self.button_jointSkill=self.panel:getUIByName(
"Button_jointskill")self.image_jointSkillRed=self.panel:getUIByName("Image_jointskillRed")if(self.bg_path)then self.image_bg:loadTexture(
self.bg_path)end if(self.queue==nil)then self.button_left:setVisible(false)self.button_right:setVisible(false)end if(
self.type==TYPE_DEFAULT)then end self:setStroke()self._effect_util=ArmSucessEffectUtil:new()self._effect_util:regPanel(
self.panel)end function addResourceUI(self,page)if(self._resourcesUI==nil)then self._resourcesUI=self.ResourcesUI:new()
self:addChild(self._resourcesUI)end self._resourcesUI:regInfo(self.resourcesUIMap[page])end function setStroke(self)g.util.addLabelStrokeHex(
self.label_name,"000000")g.util.addLabelStrokeHex(self.label_level,"000000")g.util.addLabelStrokeHex(self.label_ziZhi,
"000000")g.util.addLabelStrokeHex(self.panel:getUIByName("Label_level"),"000000")g.util.addLabelStrokeHex(self.panel:getUIByName(
"Label_ziZhi"),"000000")g.util.addLabelStrokeHex(self.label_star_gift_des,"000000")self.panel:getUIByName(
"Button_change"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)self.panel:getUIByName("Button_takeOff"):enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)self.panel:getUIByName("Button_change"):setTitleOffsetPosition(ccp(15,0))self.panel:getUIByName(
"Button_takeOff"):setTitleOffsetPosition(ccp(15,0))end function regNote(self)regNotification(g.noteConst.FORMATION_PARTNER_ON_OK,
self.close,self)regNotification(g.noteConst.FORMATION_HERO_ON_OK,self.onHeroOnOk,self)regNotification(g.noteConst.BAG_DATA_CHANGE,
self.bagUpdate,self)regNotification(g.noteConst.FORMATION_BUDDY_ON_OK,self.close,self)regNotification(g.noteConst.HERO_LV_UP_OK,
self.onHeroLvUpNotif,self)regNotification(g.noteConst.HERO_PROGRESS_OK,self.onHeroProgressNotif,self)end function removeNote(self)removeNotification(g.noteConst.FORMATION_PARTNER_ON_OK,self)
removeNotification(g.noteConst.FORMATION_HERO_ON_OK,self)removeNotification(g.noteConst.BAG_DATA_CHANGE,self)
removeNotification(g.noteConst.FORMATION_BUDDY_ON_OK,self)removeNotification(g.noteConst.HERO_LV_UP_OK,self)removeNotification(g.noteConst.HERO_PROGRESS_OK,self)end function onHeroLvUpNotif(self)self:setFc()self:setRedPoint()end function onHeroProgressNotif(self)self:setFc()self:setRedPoint()end function
onHeroOnOk(self)self.is_not_send_attr=true self:close()end function addHeroView(self)self:removeHeroView()if(self.heroInfo[
"record"]["lh_id"]and g.mainData.configData:getConfig("hero_show_lihui"))then self:addLihuiSprite()else self:addArmature()
end self.button_hero:setVisible(false)end function addLihuiSprite(self)self.armature=LihuiSprite:new()self.armature:setId(
self.heroInfo:getLihuiId())self.panel_hero:addChild(self.armature)self.armature:setPosition(ccp(165+12,12-60))self.armature:setScale(
0.85)end function addArmature(self)local name=self.heroInfo:getMotionId()self:loadHeroRes(name)local is_dress=self.heroInfo:getIsDress()
local body_effect_list=self.heroInfo["record"]["spine_effect"]local motion_effect=self.heroInfo:getMotionEffect()if self.heroInfo.isProtagonist
then motion_effect=g.databaseManager.heroModelReader:getRowById(name)["motion_effect"]end if is_dress then
body_effect_list=nil end local data={type=g.modelConst.MT_NPC,motion_id=name,npcData={},is_scale=self.heroInfo["record"][
"is_scale"],body_effect=body_effect_list,motion_effect=motion_effect}self.armature=g.actionDisplayManager:creatActionSprite(
data)self.armature:setPosition(ccp(165,12))self.armature:setScale(1.25)self.panel_hero:addNode(self.armature)end
function onProgressOk(self)self.label_name:setText(self.heroInfo:getNameWitheEvolveLevel())self:setFc()self:setRedPoint()end function onLevelUp(self,
level_up,attrList)self.label_level:setText(self.heroInfo["level"])self:setRedPoint()self:playLvUpEffect(level_up,attrList)self:addLvUpSound()
end function addLvUpSound(self)AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)end function playLvUpEffect(self,
level_up,attrList)local fun=function()if self._effect_util then local cb=function()self.FormationTipUtil:showFcTip()end
local tb1=nil if(self.heroInfo:isLvUpOpenProgress())then self._effect_util:setSpeedScale(0.5)local name_color=ccc3(g.qualityColourConst.getColourByQualityId(
self.heroInfo:getQuality()))tb1={{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=string.format("[%s]",self.heroInfo:getNameWitheEvolveLevel()),[
"color"]=name_color,["fontSize"]=28,["isStroke"]=true},{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=lang(
"heroFormation_23"),["color"]=ccc3(0xec,0xd7,0xb7),["fontSize"]=28,["isStroke"]=true},{["type"]=g.richTextConst.TYPE_ADV_TEXT,[
"text"]=string.format("+%d",self.heroInfo["evolve_level"]+1),["color"]=ccc3(0x42,0xcd,0x46),["fontSize"]=28,["isStroke"]
=true},}end self._effect_util:playSucessEffect("shengji",level_up,attrList,cb,nil,nil,tb1)if(self.armature.class_name~=
"LihuiSprite")then self.armature:setCallBack(function()self:onPlayVictoryFinish()end)self.armature:playArmature(g.fightConst.VICTORY_)
end end end if(self.armature.class_name~="LihuiSprite")then UIEffectUtil:playArmatureOnce("wujiangshengji_shengji_up",
nil,ccp(140,0),1,self.panel_hero)UIEffectUtil:playArmatureOnce("wujiangshengji_shengji_down",nil,ccp(140,30),1,self.panel_hero,
-1,fun)else UIEffectUtil:playArmatureOnce("wjlihuisjTX_renwu",nil,ccp(170,90),1,self.panel_hero,1,fun)end end function
onPlayVictoryFinish(self)self.armature:setCallBack(nil)self.armature:playArmature(g.fightConst.STAND_)end function
playStarUpEffect(self,star_up_level,tip_data,call_back,mid_tab)if star_up_level and star_up_level>1 then self._effect_util:setSpeedScale(
0.5)else self._effect_util:setSpeedScale(1)end self._effect_util:playSucessEffect("dianliang",star_up_level,tip_data,
call_back,nil,nil,mid_tab)end function removeHeroView(self)if(self.armature)then if self.armature.class_name==
"LihuiSprite"then self.armature:dispose()end if self.armature:getParent()then self.armature:removeFromParentAndCleanup(
true)end self.armature=nil end end function onButtonHero(self)end function createEventTable(self)local t={}t[
"Button_back"]=function()local shouldGoMain=(self.guideToMainScene==true)g.guideManager:nextStep(self._guideDto);self:close()
if shouldGoMain then g.moduleManager.open(g.sceneNameConst.mainScene)end end t["Button_change"]=function()self:onButtonChange()
end t["Button_takeOff"]=function()self:onButtonTakeOff()end t["Button_left"]=function()self:onTouchLeft()end t[
"Button_right"]=function()self:onTouchRight()end t["Button_hero"]=function()self:onButtonHero()end t["Button_awake"]=
function()self:onButtonAwake()end t["Button_dress"]=function()self:onButtonDress()end t["Button_storyDress"]=function()
self:onButtonStoryDress()end t["Button_gold"]=function()self:onButtonGold()end t["Button_darkGold"]=function()self:onButtonDarkGold()
end t["Button_purpleGold"]=function()self:onButtonPurpleGold()end t["Button_colorGold"]=function()self:onButtonColorGold()
end t["Button_trayGold"]=function()self:onButtonTrayGold()end t["Button_gilding"]=function()self:onButtonGildGold()end t[
"Button_ironGold"]=function()self:onButtonIronGold()end t["Button_pill"]=function()self:onButtonPill()end t[
"Button_jointskill"]=function()self:onButtonJointSkill()end t["Button_herobreach"]=function()self:onButtonBreach()end t[
"Button_group"]=function()self:onButtonOpenGorup()end t["Button_zhankai"]=function()self:onButtonCloseGorup()end return
t end function createTabSound(self)local tab={}tab["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK tab["Button_change"]
=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_takeOff"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_left"]=72 tab[
"Button_right"]=72 tab["Button_awake"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_dress"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_storyDress"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_gold"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab[
"Button_darkGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_purpleGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab[
"Button_colorGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_trayGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab[
"Button_gilding"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_ironGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab[
"Button_pill"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_jointskill"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab[
"Button_group"]=g.soundConst.SOUND_TX_GENGDUO_BTN tab["Button_herobreach"]=2 return tab end function onButtonOpenGorup(
self)self.image_zhankai:setVisible(true)self.button_group:setVisible(false)self.button_zhankai:setVisible(true)end
function onButtonCloseGorup(self)self.image_zhankai:setVisible(false)self.button_group:setVisible(true)self.button_zhankai:setVisible(
false)end function onButtonIronGold(self)g.moduleManager.open(g.panelNameConst.heroIronGoldPanel,{self.heroInfo})self:close()
end function onButtonBreach(self)if(self.HeroProxy:ins():isCanEnterHeroUpgrade(self.heroInfo,true))then g.moduleManager.open(
g.panelNameConst.heroUpgradePanel,self.heroInfo)end end function onButtonGold(self)g.moduleManager.open(g.panelNameConst.heroGoldPanel,
self.heroInfo)self:close()end function onButtonDarkGold(self)g.moduleManager.open(g.panelNameConst.heroDarkGoldPanel,
self.heroInfo)self:close()end function onButtonPurpleGold(self)g.moduleManager.open(g.panelNameConst.heroPurpleGoldPanel,
self.heroInfo)self:close()end function onButtonColorGold(self)g.moduleManager.open(g.panelNameConst.heroColorGoldPanel,{
self.heroInfo})self:close()end function onButtonTrayGold(self)g.moduleManager.open(g.panelNameConst.heroTrayGoldPanel,{
self.heroInfo})self:close()end function onButtonGildGold(self)g.moduleManager.open(g.panelNameConst.heroGildGoldPanel,{
self.heroInfo})self:close()end function onButtonPill(self)g.moduleManager.open(g.panelNameConst.heroPillPanel,self.heroInfo)
self:close()end function onButtonJointSkill(self)self:removeHeroSound()g.moduleManager.open(g.sceneNameConst.jointSkillScene,
self.heroInfo.htid,true)self:close()end function onButtonDress(self)self:removeHeroSound()g.moduleManager.open(g.panelNameConst.heroDressPanel,
self.heroInfo)self:close()end function onButtonStoryDress(self)self:removeHeroSound()g.moduleManager.open(g.panelNameConst.heroStoryDressPanel,
self.heroInfo)self:close()end function onButtonAwake(self)if(self.heroInfo["quality"]>=5)then g.moduleManager.open(g.panelNameConst.heroAwakePanel,
self.heroInfo)self:close()end end function onButtonEvaluate(self)if(self.heroInfo and self.heroInfo["isProtagonist"]==
false)then g.moduleManager.open(g.panelNameConst.heroEvaluate,self.heroInfo["htid"])end end function onTouchLeft(self)if(
self.queue)then self.queue.currentItem=self.queue.currentItem["pre"]self:touchChangeHero()end end function onTouchRight(
self)if(self.queue)then self.queue.currentItem=self.queue.currentItem["next"]self:touchChangeHero()end end function
removeHeroSound(self)if(self.soundId)then AudioEngine.stopEffect(self.soundId)self.soundId=nil end end function
playHeroSound(self)if(self.currentAdapterPage==PAGE_DENSITY)then return end local sound=self.heroInfo:getDefaultSound()
if(sound)then self.soundId=AudioEngine.playEffectByID(sound)end end function touchChangeHero(self)self:setHid(self.queue.currentItem[
"value"])if(self.currentAdapterClass:checkHeroAvailable(self.heroInfo)==false)then self:showUIAdapter(PAGE_INFO)self:addResourceUI(
PAGE_INFO)self:changeTabButtonsDefaultSelect(1)else self.uiAdapter:update(self.heroInfo)self:removeHeroSound()self:playHeroSound()
if(self.currentAdapterPage==PAGE_DENSITY)then g.alertSuspend:showAlert(string.format(lang("heroFormation_24"),self.heroInfo:getName()))
end end self:setTabBtnListVisible()end function onButtonChange(self)if(self.heroInfo.isProtagonist)then return end if(
self.type==TYPE_PARTNER)then g.moduleManager.open(g.panelNameConst.formationHeroChoose,{2,self.partnerPos})elseif(self.type
==TYPE_FORMATION and self.heroInfo["formationPos"])then g.moduleManager.open(g.panelNameConst.formationHeroChoose,{1,
self.heroInfo["formationPos"]})self:close()elseif(self.type==TYPE_BUDDY)then g.moduleManager.open(g.panelNameConst.formationHeroChoose,{
3,self.heroInfo["buddyPos"]})self:close()end end function onButtonTakeOff(self)if(self.heroInfo.isProtagonist)then
return end if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_GOD)==true then Logger.showInfo("bag full god")return
end self:removeHeroSound()if(self.type==TYPE_PARTNER)then sendNotification(g.noteConst.FORMATION_PARTNER_ON,0)elseif(
self.type==TYPE_FORMATION and self.heroInfo["formationPos"])then self.FormationProxy:ins():sendUnsetHeroFromPositionRequest(
self.heroInfo)elseif(self.type==TYPE_BUDDY)then self.FormationProxy:ins():sendSetBuddyRequest(self.heroInfo["buddyPos"],
0)end end function initTabButtons(self,index)local btn1=self.panel:getUIByName("Button_information")local btn2=self.panel:getUIByName(
"Button_levelUp")local btn3=self.panel:getUIByName("Button_jinJie")local btn4=self.panel:getUIByName("Button_jiangXing")
local btn6=self.panel:getUIByName("Button_huoqutujing")local btn7=self.panel:getUIByName("Button_evaluate")local btn5=
self.panel:getUIByName("Button_xilian")self.tabButtons=TabButtonList:new()self.tabButtons:setButtonTitleColorAndStroke(
ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local soundMap={}soundMap[btn1]=5
soundMap[btn2]=5 soundMap[btn3]=5 soundMap[btn4]=5 soundMap[btn5]=5 soundMap[btn7]=2 soundMap[btn6]=5 self.tabButtons:setTouchBeginSoundMap(
soundMap)local btnList={btn1,btn2,btn3,btn4,btn5,btn6}self.btnList=btnList for _,btn in ipairs(btnList)do end local
btnMap={}btnMap[btn1]=function()self:_tabBtnsHandler(1)end btnMap[btn2]=function()g.guideManager:nextStep(self._guideDto);
self:_tabBtnsHandler(2)end btnMap[btn3]=function()g.guideManager:nextStep(self._guideDto);self:_tabBtnsHandler(3)end
btnMap[btn4]=function()self:_tabBtnsHandler(4)end btnMap[btn5]=function()self:_tabBtnsHandler(5)end btnMap[btn6]=
function()self:_tabBtnsHandler(6)end btnMap[btn7]=function()self:_tabBtnsHandler(7)end self.tabButtons:setButtons(btnMap)
self.tabButtons:setDefaultSelect(btnList[index])self.tabButtons:setBtnList(btnList)self:setTabBtnListVisible()end
function changeTabButtonsDefaultSelect(self,index)self.tabButtons:setDefaultSelect(self.btnList[index])end function
_tabBtnsHandler(self,page)self:showUIAdapter(page)self:addResourceUI(page)self:updateSomeButtons()self:updateButtonBreach()
self:updateButtonJointSkill()self:updateButtonGroup()end function showUIAdapter(self,page)local class=self.adapterMap[
page]if(self.uiAdapter)then self.uiAdapter.panel:setVisible(false)end self.currentAdapterClass=class self.currentAdapterPage
=page self.uiAdapter=self:getUIAdapter(page)self._heroProgress_guide=false if page==PAGE_LEVELUP then self.uiAdapter:regGuide()
elseif page==PAGE_PROGRESS then self._heroProgress_guide=true self.uiAdapter:regGuide()end end function getUIAdapter(
self,page)local uiAdapter=self.adapterInsMap[page]if(uiAdapter==nil)then local class=self.adapterMap[page]uiAdapter=
class:new()self.adapterInsMap[page]=uiAdapter self.panel:addChild(uiAdapter.panel)uiAdapter:setHeroInfo(self.heroInfo)
uiAdapter.heroDetailPanel=self else uiAdapter:update(self.heroInfo)end uiAdapter.panel:setVisible(true)return uiAdapter
end function clear(self)self._heroProgress_guide=nil g.guideManager:unregister(self)sendNotification(g.noteConst.HERO_DETAIL_CLOSE)
g.mainData.herosData.dataChangeFlag=true self:removeRes()self:clearHeroRes()if(self._resourcesUI)then self._resourcesUI:dispose()
self._resourcesUI=nil end self:removeNote()self:removeHeroView()self.currentAdapterClass=nil self.uiAdapter=nil for page,
uiAdapter in pairs(self.adapterInsMap)do uiAdapter:dispose()end self.adapterInsMap=nil if self._effect_util then self._effect_util:dispose()
self._effect_util=nil end if(self.is_not_send_attr)then return end local fc,attrMap_total=g.mainData.heroFormationData:getFc()
local attr=self.AttrCalculateUtil:getAttrMapDis(self.attrMap_total,attrMap_total,{1,9,4,5})sendNotification(g.noteConst.NOTE_FC_AND_ATTR_ADD,{
fc,self.fc,attr})end function getName(self)return g.panelNameConst.formationHeroDetail end function showFinished(self)g.guideManager:register(
self)if self._heroProgress_guide then if(self.uiAdapter.regGuide)then self.uiAdapter:regGuide()end end end function
getGuideName(self)return"HeroDetailPanel"end function guideProcess(self,guideDto)self._guideDto=guideDto if guideDto.subFlag
==2 then if self._guideNeedSubFlag~=guideDto.subFlag then self._guideDto=nil return end local btn=self.uiAdapter:getGuideBtn()
local _x,_y=btn:getPosition()local _size=btn:getSize()local pos=btn:getParent():convertToWorldSpace(ccp(_x+_size.width/2,
_y+_size.height/2))pos=g.util:adapterPosition(pos,false)if guideDto.isLock then local function touchCb()self:nextGuideStep()
end g.guideUIManager:lockScreen(ccp(0,0),0,0,touchCb)if guideDto.isBlackBg then g.guideUIManager:setBlack(pos,_size.width
/2,_size.height/2)end end g.guideUIManager:showGuideFrame(pos,_size.width/2,_size.height/2,true,true)self:addGuideTimer()
else local btn=nil if guideDto.subFlag==1 then btn=self.button_back elseif guideDto.subFlag==11 then self.guideToMainScene
=true btn=self.button_back elseif guideDto.subFlag==3 then if self.heroInfo["level"]>1 then g.guideManager:jump(self._guideDto)
return end btn=self._levelupBtn elseif guideDto.subFlag==4 then btn=self._progressBtn else self._guideDto=nil return end
local _x,_y=btn:getPosition()local _size=btn:getSize()local pos=nil if guideDto.subFlag==1 or guideDto.subFlag==11 then
pos=btn:getParent():convertToWorldSpace(ccp(_x+_size.width/2,_y-_size.height/2))else pos=btn:getParent():convertToWorldSpace(
ccp(_x,_y))end pos=g.util:adapterPosition(pos,false)if guideDto.isLock then g.guideUIManager:lockScreen(pos,_size.width/
2,_size.height/2)if guideDto.isBlackBg then g.guideUIManager:setBlack(pos,_size.width/2,_size.height/2)end end g.guideUIManager:showGuideFrame(
pos,_size.width/2,_size.height/2)end end function nextGuideStep(self)self:stopAction(self._guideAction)g.guideManager:nextStep(
self._guideDto)end function addGuideTimer(self)local time=3 local function delayTimeCb()self:nextGuideStep()end local
guideAction=CCSequence:createWithTwoActions(CCDelayTime:create(time),CCCallFunc:create(delayTimeCb))self._guideAction=
self:runAction(guideAction)end function guideClear(self)self._guideDto=nil end end end,true)_R(
"game/modules/heroFormation/HeroEvaluateInputPanel",function(...)module(...,_SU"BasePanel",_PS)HeroProxy=_RM
"hero.HeroProxy"EditBox=_RU"EditBox"maxLength=40 function ctor(a,b,c)super.ctor(a)if type(c)~="table"then if a.abortCtor
then a:abortCtor()else a._closedDuringCtor=true end return end a.htid=c["htid"]a.callback=c["callback"]a.proxy=HeroProxy:ins()
a:initLayout()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroDetail_shuru")a:addWidget(
a.panel)a.panel:getUIByName("Image_bg"):setTouchEnabled(true)a.panel:getUIByName("Label_content"):setVisible(false)a.panel:getUIByName(
"Button_send"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)a.panel:getUIByName("Button_send"):setTitleOffsetPosition(
ccp(0,2))a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.image_head=a.panel:getUIByName(
"Image_head")local b=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)local c=string.format(
"%sbarrage/%s.png",g.resPathConst.Icon,b["barrage_head"][g.mainData.userdata.sex])a.image_head:loadTexture(c)a:createInputBox()
end function createInputBox(a)local b=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)a.inputBox=
EditBox:new(CCSizeMake(330,120),nil,true)a.inputBox:setPosition(ccp(4,-1))a.inputBox:setAnchorPoint(ccp(0.5,0.5))a.inputBox:setPlaceHolder(
lang("heroFormation_25"))a.inputBox:setText("")a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)a.inputBox:setFontColor(ccc3(
0xff,0xc8,0x5c))a.inputBox:setMaxLength(20)a.inputBox:setInputMode(kEditBoxInputModeSingleLine)a.inputBox:setReturnType(
kKeyboardReturnTypeSend)a.inputBox:setTouchPriority(a:getTouchPriority())a.panel:getUIByName("Image_contentBg"):addNode(
a.inputBox)end _B(_M,"createEventTable",2638,"createTabSound",1323)function onButtonSend(a)local b=a.inputBox:getText()
if(b=="")then g.alertSuspend:showAlert(lang("heroFormation_26"))return end if not g.stringUtil.utfStrCheck(b)then g.alertSuspend:showAlert(
lang("heroFormation_27"))return end a.proxy:sendDoEvaluate(a.htid,b,a.callback)AudioEngine.playEffectByID(479)a:close()
end _B(_M,"setTouchPriorityForSelf",3734)function getName(a)return g.panelNameConst.heroEvaluateInput end end)_R(
"game/modules/heroFormation/HeroEvaluatePanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=
_RU"ListViewWithBaseCellAdapter"HeroEvaluateItem=_RM"heroFormation.component.HeroEvaluateItem"HeroIcon=_RM
"heroUnion.component.HeroIcon"EditBox=_RU"EditBox"HeroProxy=_RM"hero.HeroProxy"function ctor(a,b,c)super.ctor(a)if not c
then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.htid=c a.record=g.databaseManager.heroReader:getRowById(
a.htid)a.char_limit=g.databaseManager.currentConfigReader:getConfig()["evaluate_char_limit"]a.proxy=HeroProxy:ins()a:initLayout()
a:setOutSideClose(true)a.proxy:sendGetHeroEvaluate(a.htid,function(b)b["praiseEids"]=toarray(b["praiseEids"])a:dataReady(
b)end)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroDetail_evaluate")local p29=UIHelper:seekWidgetByName(a.panel,
"Panel_29")if p29 then p29:setTouchEnabled(false)end a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())a.panel_hero_icon=a.panel:getUIByName("Panel_hero_icon")a.label_heroName=a.panel:getUIByName(
"Label_heroName")a.listView=ListViewWithBaseCellAdapter:new()a.listView:regUI(a.panel:getUIByName("ListView_evaluate"),
nil,75,0,1,880)a.listView:regCellCreater(a.cellCreater,a)a:createInputBox()if(a.htid)then if a.panel_hero_icon then
local b=HeroIcon:new()b:setHtid(a.htid,80)a.panel_hero_icon:addChild(b)end if a.label_heroName and a.record then a.label_heroName:setText(
a.record["name"])a.label_heroName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.record["init_quality"])))end
end end function dataReady(a,b)a.ret=b local c=b["hotEvaluate"]local d=b["otherEvaluate"]local e={}for f,g in ipairs(c)
do g["is_hot"]=true table.insert(e,g)end for h,i in ipairs(d)do table.insert(e,i)end a.listView:resetData(e)end function
cellCreater(a,b,c)local d=a.listView:getCellByCellTypeFromPool("HeroEvaluateItem")if d==nil then d=HeroEvaluateItem:new()
d:setCellType("HeroEvaluateItem")d.praiseEids=a.ret["praiseEids"]end return d end function createEventTable(a)local b={}
b["Button_evaluate"]=function()a:onButtonSend()end return b end _B(_M,"createTabSound",1320)function onButtonSend(a)
local b=a.inputBox:getText()if(b=="")then g.alertSuspend:showAlert(lang("heroFormation_26"))return end if not g.stringUtil.utfStrCheck(
b)then g.alertSuspend:showAlert(lang("heroFormation_27"))return end a.inputBox:setText("")local c=function(b)table.insert(
a.ret["otherEvaluate"],1,b)a:dataReady(a.ret)AudioEngine.playEffectByID(479)end a.proxy:sendDoEvaluate(a.htid,b,c)end
function createInputBox(a)local b=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)a.inputBox=
EditBox:new(CCSizeMake(650,53),nil,true)a.inputBox:setPosition(ccp(4,-1))a.inputBox:setAnchorPoint(ccp(0.5,0.5))a.inputBox:setPlaceHolder(
lang("heroFormation_25"))a.inputBox:setText("")a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)a.inputBox:setFontColor(ccc3(
0xff,0xc8,0x5c))a.inputBox:setMaxLength(a.char_limit)a.inputBox:setInputMode(kEditBoxInputModeSingleLine)a.inputBox:setReturnType(
kKeyboardReturnTypeSend)a.inputBox:setTouchPriority(a:getTouchPriority())local inpBg=a.panel:getUIByName("Image_bg1")if
inpBg then inpBg:addNode(a.inputBox)end end _B(_M,"setTouchPriorityForSelf",3734)function getName(a)return g.panelNameConst.heroEvaluate
end end)_R("game/modules/heroFormation/HeroUnionPanel",function(...)module(...,_SU"BasePanel",_PS)AttrItemUnionItem=_RM
"heroFormation.component.attr.AttrItemUnionItem"HeroUtil=_RM"hero.HeroUtil"function ctor(a,b,c)super.ctor(a)if not c
then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.heroInfo=c a:initLayout()a:setOutSideClose(
true)g.guideManager:register(a)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroFormation_unionPop")a:addWidget(
a.panel)a.listView=a.panel:getUIByName("ListView_1")a:updateContent()end function updateContent(a)local b=a.heroInfo:getUnionInfo()
local c=b["union_hero_list"]local d=#c for e=1,d do local f=AttrItemUnionItem:new()local g=c[e]["record"]f:setRecord(g)f:setState(
a:_getHeroUnionState(g))a.listView:pushBackCustomItem(f)end local h=a:_getUnionArmList(a.heroInfo.record)for i=#h,1,-1
do local j=AttrItemUnionItem:new()j.formationPos=a.heroInfo.formationPos local k=h[i]j:setRecord(k)j:setState(a:_getArmUnionState(
k,a.heroInfo.formationPos))a.listView:pushBackCustomItem(j)end end _B(_M,"_getArmUnionState",1381,"_getHeroUnionState",
748,"_getUnionArmList",7662,"_sortUnionArm",5971)function dispose(a)a:nextGuideStep()super.dispose(a)end function
addGuideTimer(a)local b=3 local function c()a:nextGuideStep()a:close()end local d=CCSequence:createWithTwoActions(
CCDelayTime:create(b),CCCallFunc:create(c))a._guideAction=a:runAction(d)end _B(_M,"nextGuideStep",2084)function getName(
a)return g.panelNameConst.formationHeroUnion end function getGuideName(a)return"HeroUnionPanel"end function guideProcess(
a,b)a._guideDto=b if b.subFlag==2 then local c=a.panel local d,e=c:getPosition()local f=c:getSize()local h=c:getParent():convertToWorldSpace(
ccp(d+f.width/2,e+f.height/2))h=g.util:adapterPosition(h,false)end end _B(_M,"guideClear",2226)end)_R(
"game/modules/heroFormation/MoraleCalculateData",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ins",951,"ctor",
7315,"setRedDirty",794)function setDirty(a)a._dirty=true end function refreshData(a)local b if a._shouldShowRed then b=#
a.giftTb lastPurpleGoldGiftNum=#a.purpleGoldGiftTb end a.giftTb={}a.purpleGoldGiftTb={}a.giftAttrMap={}local c=0 local d
=0 local e=g.mainData.heroFormationData for f,h in pairs(e.position)do local i=e:getHeroInfo(f)if(i)then c=c+i:getMorale()
d=d+i:getPurpleGoldMorale()end end local j=e:getAllArms()for k,l in ipairs(j)do c=c+l:getMorale()d=d+l:getPurpleGoldMorale()
end local m=e:getAllAwakes()for n,o in ipairs(m)do c=c+o:getMorale()d=d+o:getPurpleGoldMorale()end local p=e:getAllTreasures()
for q,r in ipairs(p)do c=c+r:getMorale()d=d+r:getPurpleGoldMorale()end local s=e:getAllGodArms()for t,u in ipairs(s)do c
=c+u:getMorale()d=d+u:getPurpleGoldMorale()end local v=e:getAllPets()for w,x in ipairs(v)do c=c+x:getMorale()d=d+x:getPurpleGoldMorale()
end local y=e:getAllBrochures()for z,A in ipairs(y)do c=c+A:getMorale()d=d+A:getPurpleGoldMorale()end local B=e:getGodAnimalData()
for C,D in pairs(B)do c=c+D:getMorale()d=d+D:getPurpleGoldMorale()end a._morale=c a._purpleGoldMorale=d for E,F in
ipairs(a.allGiftTb)do if c<F.morale then break else a.giftTb[E]=F end end if a._shouldShowRed then if b~=#a.giftTb then
a._isRed=true if not g.mainData.configData:getConfig("showMoraleGiftRed")then g.mainData.configData:setConfig(
"showMoraleGiftRed",true)end end end for G,H in ipairs(a.giftTb)do local I=g.databaseManager.herogiftReader:getRowById(H.gift)
g.attrUtil:addAttrs(a.giftAttrMap,I["attri_ids"])end for J,K in ipairs(a.allPurpleGoldGiftTb)do if d<K.morale then break
else a.purpleGoldGiftTb[J]=K end end if a._shouldShowRed then if lastPurpleGoldGiftNum~=#a.purpleGoldGiftTb then a._isRedPurpleGold
=true if not g.mainData.configData:getConfig("showPurpleGoldMoraleGiftRed")then g.mainData.configData:setConfig(
"showPurpleGoldMoraleGiftRed",true)end end end for L,M in ipairs(a.purpleGoldGiftTb)do local N=g.databaseManager.herogiftReader:getRowById(
M.gift)g.attrUtil:addAttrs(a.giftAttrMap,N["attri_ids"])end a._dirty=false end _B(_M,"getRed",655,"resetRed",6344,
"getAttr",2773,"getAttrMap",1575,"getGiftTb",1576,"getPurpleGoldGiftTb",1577)end)_R(
"game/modules/heroFormation/TopAnimalChooseItem",function(...)module(...,_SU"BaseListViewCell",_PS)FormationProxy=_RM(
"formation.FormationProxy"):ins()ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"TemplateItem=_RS
"item.TemplateItem"GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"GodAnimalProtectionProxy=_RM(
"godAnimal.protection.GodAnimalProtectionProxy"):ins()_B(_M,"ctor",7035)function setData(a,b,c)super.setData(a,b,c)local
d=b.dbItem a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))g.util.addLabelStroke(a.nameLab,
ccc3(0x88,0x34,0x32))if b.progress_level>0 then a.nameLab:setText(string.format("%s +%d",d.name,b.progress_level))else a.nameLab:setText(
d.name)end a.levelLab:setText("LV."..b.reinforce_level)a:addItemIcon(b)end _B(_M,"addItemIcon",7129)function
iconSelected(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)g.moduleManager.open(
g.panelNameConst.topAnimalMainPanel,{item=a.data,["is_other_view"]=true})end end function createEventTable(a)local b={}b[
"Button_add"]=function()local b={}b["item"]=a.data sendNotification(g.noteConst.NOTE_TOPANIMAL_CHOOSE,b)end return b end
_B(_M,"createTabSound",1917,"clearData",222,"dispose",224)end)_R("game/modules/heroFormation/TopAnimalChoosePanel",
function(...)module(...,_SU"BasePanel",_PS)FormationProxy=_RM("formation.FormationProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"TopAnimalChooseItem=_RM"heroFormation.TopAnimalChooseItem"
TYPE_FORMATION=1 TYPE_PROTECTION=2 _B(_M,"dispose",994)function clear(a)if a.topAnimalLVA then a.topAnimalLVA:dispose()
end super.clear(a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_TOPANIMAL_CHOOSE,a)end function
addNoter(a)regNotification(g.noteConst.NOTE_TOPANIMAL_CHOOSE,a.receiveChooseNoter,a)end _B(_M,"ctor",5945)function
initPanel(a)a:setOutSideClose(true)a.panel=g.baseJsonUI:new("UI_topLevelAnimal_choose")a:addWidget(a.panel)a:initComp()
end function initComp(a)local b=g.mainData.bagData:getItemsByType(g.itemConsts.ITEM_TYPE_TOP_ANIMAL)if a.use_type==
TYPE_FORMATION then local c=g.mainData.heroFormationData.topAnimalData for d=1,4 do if c[d]~=nil then b=a:exceptTopAnimalByProtoId(
b,c[d].dbItem.prototype)end end end a:sortTopAnimalBagData(b)local e=a.panel:getUIByName("ListView_godAnimal")local f=a.panel:getUIByName(
"Label_empty")if#b==0 then f:setVisible(true)else f:setVisible(false)end e:setDirection(1)e:setTouchEnabled(true)e:setBounceEnabled(
true)a.topAnimalLVA=ListViewWithBaseCellAdapter:new()a.topAnimalLVA:regUI(e,TopAnimalChooseItem,131,10,2,457,18)a.topAnimalLVA:resetData(
b)end function exceptTopAnimalSelf(a,b,c)if not c then return b end local d={}for e,f in ipairs(b)do if f.gid~=c.gid
then table.insert(d,f)end end return d end _B(_M,"exceptTopAnimal",5137,"exceptTopAnimalByProtoId",5138)function
sortTopAnimalBagData(a,b)table.sort(b,function(a,b)if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality
end if a.star_level~=b.star_level then return a.star_level>b.star_level end if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level end if a.dbItem.item_class~=b.dbItem.item_class then return a.dbItem.item_class
>b.dbItem.item_class end if a.templateId~=b.templateId then return a.templateId<b.templateId end end)end function
receiveChooseNoter(a,b)local c=b["data"]if c then local d=c["item"]local e=function()local b=a.sure_back a:close()if b
then b()end end if a.use_type==TYPE_FORMATION then FormationProxy:sendAddTopAnimal(d,a.index,e)end end end function
getName(a)return g.panelNameConst.topAnimalChoosePanel end end)_R("game/modules/heroFormation/component/ArmIcon",
function(...)module(...,seeall("game.struct.itemIcon.BaseItemIcon"),_PS)ArmProxy=_RM"arm.ArmProxy"UIEffectUtil=_RU
"UIEffectUtil"ArmConst=_RC"ArmConst"PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"function addLabelName(a)a.labelName
=Label:create()a.labelName:setFontSize(20)a.labelName:setAnchorPoint(CCPoint(0.5,0))a.labelName:setPosition(ccp(40,-24))
g.util.addLabelStrokeHex(a.labelName,"000000")a:addChild(a.labelName)end function addArrow(a)if(ArmConst.isTreasure(a.itemInfo.type))
then return end local b=ImageView:create()b:setAnchorPoint(ccp(0,0))b:setPosition(ccp(70,10))b:loadTexture(
"jsonUI/publicSource/icon/public_icon_pointUp2.png")b:setScale(0.8)a:addChild(b)a.arrow=b UIEffectUtil:playFloat(a.arrow,
ccp(0,-6),ccp(0,6),0.35)a:updateArrow()end function setArrow(a,b)a.arrow=b a:updateArrow()end function updateArrow(a)if(
a.arrow)then local b=ArmProxy:ins():checkCanReinforce(a.itemInfo)a.arrow:setVisible(b)end end function addLevel(a)a.imageLevel
=ImageView:create()a.imageLevel:setAnchorPoint(CCPoint(0,0))a.imageLevel:setPosition(ccp(5,55))a:addChild(a.imageLevel)
local b=g.resPathConst.ItemFrame.."item_strength_"..a.itemInfo.dbItem.quality..".png"a.imageLevel:loadTexture(b)a.labelLevel
=Label:create()a.labelLevel:setFontSize(20)a.labelLevel:setAnchorPoint(CCPoint(0.5,0))a.labelLevel:setPosition(ccp(22,54))
a.labelLevel:setText(a.itemInfo["reinforce_level"])g.util.addLabelStrokeHex(a.labelLevel,"424242")a:addChild(a.labelLevel)
end function addProgressLevel(a)a.imageProgressLevel=ImageView:create()a.imageProgressLevel:setAnchorPoint(CCPoint(1,0))
a.imageProgressLevel:setPosition(ccp(98,2))a:addChild(a.imageProgressLevel)local b=g.resPathConst.ItemFrame..
"item_progress.png"a.imageProgressLevel:loadTexture(b)a.labelProgressLevel=Label:create()a.labelProgressLevel:setFontSize(
20)a.labelProgressLevel:setAnchorPoint(CCPoint(0.5,0))a.labelProgressLevel:setPosition(ccp(70,5))a:addChild(a.labelProgressLevel)
a.labelProgressLevel:setText(a.itemInfo["progress_level"]..lang("heroFormation_6"))if(a.itemInfo["progress_level"]>0)
then a.imageProgressLevel:setVisible(true)a.labelProgressLevel:setVisible(true)else a.imageProgressLevel:setVisible(
false)a.labelProgressLevel:setVisible(false)end end function addGoldLevel(a)a.imageGoldLevel=ImageView:create()a.imageGoldLevel:setAnchorPoint(
CCPoint(0,1))a.imageGoldLevel:setPosition(ccp(80,80))a:addChild(a.imageGoldLevel)local b=g.resPathConst.ItemFrame..
"item_strength_"..a.itemInfo.dbItem.quality..".png"a.imageGoldLevel:loadTexture(b)a.labelGoldLevel=Label:create()a.labelGoldLevel:setFontSize(
20)a.labelGoldLevel:setAnchorPoint(CCPoint(0.5,0.5))a.labelGoldLevel:setPosition(ccp(95,70))a.labelGoldLevel:setText(
lang("number_"..a.itemInfo["gold_rank"]))g.util.addLabelStrokeHex(a.labelGoldLevel,"ffd820")a:addChild(a.labelGoldLevel)
if(a.itemInfo["gold_rank"]>0)then a.imageGoldLevel:setVisible(true)a.labelGoldLevel:setVisible(true)else a.imageGoldLevel:setVisible(
false)a.labelGoldLevel:setVisible(false)end end function setItemInfo(a,b,c)super.setItemInfo(a,b,c)if(a.labelName)then
if(ArmConst.isPet(b.type))then a.labelName:setText(b["dbItem"]["name"])a:showStar()elseif(ArmConst.isGodArm(b.type))then
local d=b["dbItem"]["name"]if b["upgrade_level"]and b["upgrade_level"]>0 then d=d.."+"..b["upgrade_level"]end a.labelName:setText(
d)elseif(ArmConst.isAwake(b.type))then a:showStar(b.star_level)a.labelName:setText(b:getNameWithProgressLevel())else a.labelName:setText(
b:getNameWithProgressLevel())end if(ArmConst.isArm(b.type))then a:showStar(b.star_rank)elseif(ArmConst.isTreasure(b.type))
then a:showStar(b.star_level)end local e,f,h=g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])a.labelName:setColor(
ccc3(e,f,h))end end function updateItemInfo(a,b)a:setItemInfo(a.itemInfo,b)end function _updateLabelName(a)if(a.itemInfo[
"progress_level"]==0)then a.image_progress_level:setVisible(false)else a.image_progress_level:setVisible(true)a.image_progress_level:setText(
"+"..a.itemInfo["progress_level"])local b=a.image_progress_level:getSize()a.labelName:setPositionX(50-b.width/2)end end
function update(a)if(a.labelLevel)then a.labelLevel:setText(a.itemInfo["reinforce_level"])end if a.labelGoldLevel then a.labelGoldLevel:setText(
lang("number_"..a.itemInfo["gold_rank"]))end a:updateArrow()if(a.labelName)then if(ArmConst.isPet(a.itemInfo.type))then
a._star:setStarNum(a.itemInfo.progress_level)elseif(ArmConst.isGodArm(a.itemInfo.type))then local b=a.itemInfo["dbItem"][
"name"]if a.itemInfo["upgrade_level"]and a.itemInfo["upgrade_level"]>0 then b=b.."+"..a.itemInfo["upgrade_level"]end a.labelName:setText(
b)else a.labelName:setText(a.itemInfo:getNameWithProgressLevel())end if(ArmConst.isArm(a.itemInfo.type))then a._star:setStarNum(
a.itemInfo.star_rank)elseif(ArmConst.isTreasure(a.itemInfo.type)or ArmConst.isAwake(a.itemInfo.type))then a._star:setStarNum(
a.itemInfo.star_level)end end end function showStar(a,b)a._star=PetAdvanceStarView:new()a._star:regUI(a,a:getSize().width,
2)a._star:setStarNum(b or a.itemInfo.progress_level)end end)_R("game/modules/heroFormation/component/FormationSlotItem",
function(...)module(...,_SU"BaseListViewCell",_PS)HeroSlot=_RM"heroFormation.component.HeroSlot"GodAnimalSlot=_RM
"godAnimal.component.GodAnimalSlot"TopAnimalSlot=_RM"topAnimal.component.TopAnimalSlot"HeroSlotLock=_RM
"heroUnion.component.HeroSlotLock"FormationUtil=_RM"heroFormation.FormationUtil"GodAnimalProxy=_RM(
"godAnimal.GodAnimalProxy"):ins()TopAnimalProxy=_RM("topAnimal.TopAnimalProxy"):ins()UIEffectUtil=require
"ui.UIEffectUtil"function ctor(a,b)super.ctor(a,b)a:setSize(CCSize(125,1214))a:init()a:regNote()end function init(a)a.heroFormationData
=g.mainData.heroFormationData a.panel=g.baseJsonUI:new"UI_heroFormation_mainItem"a:addChild(a.panel)a:initRedPoint()a.panel:addEvent(
a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initSlot()a:initSelectImage()a:updateHero()a:updateGodAnimal()
a:updateTopAnimal()a:updateCounsellor()end _B(_M,"regNote",7653,"removeNote",7165,"onBuddyOnOk",1558)function
onOpenPartnerOk(a)a:checkPartnerRedPoint()end function onOpenBuddyOk(a)a:checkBuddyRedPoint()end function
checkPartnerRedPoint(a)a:showUiPoint(g.mainData.heroFormationData:isHavePartnerToOn())end function checkBuddyRedPoint(a)
local b=g.mainData.heroFormationData:isHaveBuddyToOn()or g.mainData.heroFormationData:isHaveBuddyToOpen()a.img_buddy:setVisible(
b)end function onFormationHeroOnOk(a)g.mainData.heroFormationData.rpNode_partner:clearState()a:checkPartnerRedPoint()a:checkHeroRedPoint()
a:checkBuddyRedPoint()end _B(_M,"dispose",166,"checkHeroRedPointByPos",2307,"_doCheckHeroRedPointNow",5376,
"checkHeroRedPoint",7140)function refreshGodAnimalRedP(a)a.godAnimalRedP:setVisible(g.mainData.heroFormationData.rpNode_godAnimal:getState())
end function refreshTopAnimalRedP(a)a.topAnimalRedP:setVisible(g.mainData.heroFormationData.rpNode_topAnimal:getState())
end function refreshCounsellorRedP(a)a.counsellorRedP:setVisible(g.mainData.heroFormationData.rpNode_counsellor:getState())
end function initRedPoint(a)a._ui_point=a.panel:getUIByName"Image_red"a.img_buddy=a.panel:getUIByName"Image_red8"a.img_buddy:setVisible(
false)a.godAnimalRedP=a.panel:getUIByName"Image_red9"a.godAnimalRedP:setVisible(false)a.topAnimalRedP=a.panel:getUIByName
"Image_red11"a.topAnimalRedP:setVisible(false)a.counsellorRedP=a.panel:getUIByName"Image_red10"a.counsellorRedP:setVisible(
false)for b=1,6 do local c="_ui_point"..b a[c]=a.panel:getUIByName("Image_red"..b)a[c]:setVisible(false)end end _B(_M,
"showUiPoint",934,"showUiPointByIndex",3002)function createEventTable(a)local b={}b.Image_slot1=function()a:onTouchPos(1)
a:playTouchEffect(1)end b.Image_slot2=function()a:onTouchPos(2)a:playTouchEffect(2)end b.Image_slot3=function()a:onTouchPos(
3)a:playTouchEffect(3)end b.Image_slot4=function()a:onTouchPos(4)a:playTouchEffect(4)end b.Image_slot5=function()a:onTouchPos(
5)a:playTouchEffect(5)end b.Image_slot6=function()a:onTouchPos(6)a:playTouchEffect(6)end b.Image_slot7=function()a.onTouchUnion()
a:playTouchEffect(7)end b.Image_slot8=function()a.onTouchBuddy()a:playTouchEffect(8)end b.Image_slot9=function()a.onTouchGodAnimal()
a:playTouchEffect(9)end b.Image_slot10=function()a.onTouchCounsellor()a:playTouchEffect(10)end b.Image_slot11=function()
a.onTouchTopAnimal()a:playTouchEffect(11)end return b end _B(_M,"playTouchEffect",36)function createTabSound(a)local b={}
b.Image_slot1=55 b.Image_slot2=55 b.Image_slot3=55 b.Image_slot4=55 b.Image_slot5=55 b.Image_slot6=55 b.Image_slot7=58 b.Image_slot8
=58 b.Image_slot9=58 b.Image_slot10=58 return b end function initSlot(a)for b=1,6 do a[string.format("slot_%s",b)]=a:_creatSlot(
b)end a.godAnimalSlot=a:_creatGodAnimalSlot()a.topAnimalSlot=a:_creatTopAnimalSlot()a.counsellorSlot=a:_creatCounsellorSlot()
end function initSelectImage(a)for b=1,11 do a[string.format("select_%s",b)]=a.panel:getUIByName(string.format(
"Image_select%s",b))a:playSelectImage(a[string.format("select_%s",b)])end end _B(_M,"playSelectImage",5761)function
setSelect(a,b)for c=1,11 do local d=a[string.format("select_%s",c)]d:setVisible(c==b)end end function cancelSelect(a)for
b=1,11 do local c=a[string.format("select_%s",b)]c:setVisible(false)end end _B(_M,"_creatSlot",4799,
"_creatGodAnimalSlot",2868)function _creatTopAnimalSlot(a,b)local c=TopAnimalSlot:new()c:regUI(a.panel:getUIByName
"Image_slot11")return c end _B(_M,"_creatCounsellorSlot",6152,"_creatHeroSlot",872,"onTouchPos",5068,
"showFormationPanel",1144)function updateHero(a)for b=1,6 do a:addHero(b)end end function addHero(a,b)local c=a.heroFormationData:getHeroInfo(
b)local d=a[string.format("slot_%s",b)]if c then d:addHero(c)else if d then d:removeHero()end end end _B(_M,
"updateGodAnimal",5696)function updateTopAnimal(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_268,
false)then a.topAnimalSlot:setLock(false)local b=g.mainData.heroFormationData:getTopAnimalData()[1]or g.mainData.heroFormationData:getTopAnimalData()[
2]or g.mainData.heroFormationData:getTopAnimalData()[3]or g.mainData.heroFormationData:getTopAnimalData()[4]a.topAnimalSlot:setData(
b)else a.topAnimalSlot:setLock(true)end end _B(_M,"updateCounsellor",5641,"getSlotItemByIndex",2180,"regGuideNextStepCb",
557)end)_R("game/modules/heroFormation/component/HeroArmSlot",function(...)module(...,seeall("lib.Class"),_PS)ArmIcon=
_RM"heroFormation.component.ArmIcon"UIEffectUtil=_RU"UIEffectUtil"ArmConst=_RC"ArmConst"ArmPurpleGoldConst=_RM
"armPurpleGold.ArmPurpleGoldConst"_gildGoldSuitScaleDivisor=100 _B(_M,"ctor",950)function regUi(a,b,c,d)a._ui=b a._ui_point
=c a:showUiPoint(false)a.isSelfView=d if(d)then a:addIconPlus()end end _B(_M,"regUiArrow",570,"showUiPoint",1596)
function update(a)if(a._icon)then a._icon:update()end end function updateToRed(a)if(a.arm)then a:addArm(a.arm)end end _B(
_M,"addIconPlus",2)function _createIcon(a,b)local c=80 local d=a.ArmIcon:new()d:addLabelName()d:setItemInfo(b,c)d:addLevel()
if(a.isSelfView)then d:setArrow(a._ui_arrow)end local e=nil local f=nil local h=c/a._gildGoldSuitScaleDivisor local i=
ccp(c/2,c/2)if(ArmConst.isArm(b["type"]))then if(b["dbItem"]["quality"]==3)then if(b["dbItem"]["suit_id"])then f=
UIEffectUtil:playArmature("zhuangbeiTX_lan_taozhuang",nil,i,0,d)end elseif(b["dbItem"]["quality"]==4)then e=UIEffectUtil:playArmature(
"zhuangbeiTX_zi_tubiao",nil,i,0,d)if(b["dbItem"]["suit_id"])then f=UIEffectUtil:playArmature("zhuangbeiTX_zi_taozhuang",
nil,i,0,d)end elseif(b["dbItem"]["quality"]==5)then e=UIEffectUtil:playArmature("zhuangbeiTX_cheng_tubiao",nil,i,0,d)if(
b["dbItem"]["suit_id"])then f=UIEffectUtil:playArmature("zhuangbeiTX_cheng_taozhuang",nil,i,0,d)end elseif(b["dbItem"][
"quality"]==6)then e=UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,i,0,d)if(b["dbItem"]["suit_id"])then f=
UIEffectUtil:playArmature("zhuangbeiTX_hong_taozhuang",nil,i,0,d)end elseif(b["dbItem"]["quality"]==7)then e=
UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,i,0,d)if(b["dbItem"]["suit_id"])then f=UIEffectUtil:playArmature(
"zhuangbeiTX_cheng_taozhuang",nil,i,0,d)end elseif(b["dbItem"]["quality"]==8)then e=UIEffectUtil:playArmature(
"anjinzhuangbeiTX_saoguang",nil,i,0,d)if(b["dbItem"]["suit_id"])then f=UIEffectUtil:playArmature(
"anjinzhuangbeiTX_kuang",nil,i,0,d)end elseif(b["dbItem"]["quality"]==9)then e=UIEffectUtil:playArmature(
"zhuangbeiTX_zi_tubiao",nil,i,0,d)if(b["dbItem"]["suit_id"])then f=UIEffectUtil:playArmature(
"zhuangbeiTX_zijin_taozhuang",nil,i,0,d)end elseif(b["dbItem"]["quality"]==10)then e=UIEffectUtil:playArmature(
"caijinzhuangbeiTX_saoguang",nil,i,0,d)if(b["dbItem"]["suit_id"])then UIEffectUtil:playArmature(
"caijinzhuangbeiTX_kuang",nil,i,0,d,nil,nil,nil,c/100)end elseif(b["dbItem"]["quality"]==11)then e=UIEffectUtil:playArmature(
"panjinzhuangbeiTX_saoguang",nil,i,0,d)if(b["dbItem"]["suit_id"])then UIEffectUtil:playArmature(
"panjinzhuangbeiTX_kuang",nil,i,0,d,nil,nil,nil,c/120)end elseif(b["dbItem"]["quality"]==12)then e=UIEffectUtil:playArmature(
"liujinzhuangbeiTX_saoguang",nil,i,0,d)if(b["dbItem"]["suit_id"])then UIEffectUtil:playArmature(
"liujinzhuangbeiTX_kuang",nil,i,0,d,nil,nil,nil,c/100)end end elseif(ArmConst.isTreasure(b["type"]))then if(b["dbItem"][
"quality"]==6)then e=UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,i,0,d)elseif(b["dbItem"]["quality"]==7)then
e=UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,i,0,d)elseif(b["dbItem"]["quality"]==8)then e=UIEffectUtil:playArmature(
"anjinzhuangbeiTX_saoguang",nil,i,0,d)elseif(b["dbItem"]["quality"]==9)then e=UIEffectUtil:playArmature(
"zhuangbeiTX_zi_tubiao",nil,i,0,d)e=UIEffectUtil:playArmature("frame_9",nil,i,0,d)elseif(b["dbItem"]["quality"]==10)then
e=UIEffectUtil:playArmature("caijinzhuangbeiTX_saoguang",nil,i,0,d)f=UIEffectUtil:playArmature("caijinzhuangbeiTX_kuang",
nil,i,0,d)elseif(b["dbItem"]["quality"]==11)then e=UIEffectUtil:playArmature("panjinzhuangbeiTX_saoguang",nil,i,0,d)f=
UIEffectUtil:playArmature("panjinzhuangbeiTX_kuang",nil,i,0,d)elseif(b["dbItem"]["quality"]==12)then e=UIEffectUtil:playArmature(
"liujinzhuangbeiTX_saoguang",nil,i,0,d)f=UIEffectUtil:playArmature("liujinzhuangbeiTX_kuang",nil,i,0,d)end end if(e)then
e:setScale(h)end if(f)then f:setScale(h)end if b.runeId and b.runeId>0 then local j=g.resPathConst.PublicSource..
"bg/public_bg_rune_small_bg.png"local k=ImageView:create()k:setAnchorPoint(ccp(0.5,0.5))k:setPosition(ccp(70,70))k:loadTexture(
j)k:setScale(0.8)d:addChild(k)local l=g.databaseManager.runeArmReader:getRowById(b.runeId)local m=ImageView:create()m:setAnchorPoint(
ccp(0.5,0.5))m:setPosition(ccp(70,70))m:loadTexture(g.resPathConst.Icon..l.rune_small_icon..".png")m:setScale(0.8)d:addChild(
m)end if b.route and b.route>0 then local n if b["type"]==5 then n=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,
a.ArmPurpleGoldConst["ICON_MA_ROUTE_"..b.route])elseif b["type"]==6 then n=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,
a.ArmPurpleGoldConst["ICON_YIN_ROUTE_"..b.route])else n=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,
a.ArmPurpleGoldConst["ICON_ROUTE_"..b.route])end local o=ImageView:create()o:setAnchorPoint(ccp(0.5,0.5))o:setPosition(
ccp(70,70))o:loadTexture(n)o:setScale(0.8)d:addChild(o,2)end return d end function addArm(a,b)a:removeArm()a.arm=b a._icon
=a:_createIcon(b)a._ui:addChild(a._icon,2)end function removeArm(a)if(a._icon)then a._icon:removeFromParentAndCleanup(
true)a._icon=nil end if(a._ui_arrow)then a._ui_arrow:setVisible(false)end end _B(_M,"getUI",75)end)_R(
"game/modules/heroFormation/component/HeroArmSlotGroup",function(...)module(...,seeall"lib.Class",_PS)ArmUtil=_RM
"arm.ArmUtil"HeroArmSlot=_RM"heroFormation.component.HeroArmSlot"HeroAwakeArmSlot=_RM
"heroFormation.component.HeroAwakeArmSlot"HeroPetArmSlot=_RM"heroFormation.component.HeroPetArmSlot"HeroGodArmSlot=_RM
"heroFormation.component.HeroGodArmSlot"slot2Arm=_RC"HeroConst".slot2Arm arm2Slot=_RC"HeroConst".arm2Slot HeroConst=_RC
"HeroConst"FormationUtil=_RM"heroFormation.FormationUtil"UIEffectUtil=require"ui.UIEffectUtil"SLOT_NUM=9 _B(_M,"regNote",
8192,"removeNote",7933,"onPetBreakOk",4714,"onArmToRedOk",4714,"onRuneChangeOk",4714,"onArmEvolveOk",4714,
"onArmToGoldOk",4714,"onGodArmToRedOk",4714,"onGodArmToGoldOk",4714,"onGodArmToDarkGoldOk",4714,"onHeroOnOK",4220,
"update",1566,"updateSlot",3310,"onBagChange",7633,"checkSlots",5274,"onAddArming",4722,"onRemoveArming",3256,
"onTransferArming",1345,"ctor",7757,"dispose",7758,"initLayout",4930)function fixLayout(a)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_94)==false then a.jsonUI:getUIByName"Image_slot9":setVisible(false)a.jsonUI:getUIByName
"Image_slot1":setPosition(ccp(238,396))a.jsonUI:getUIByName"Image_slot2":setPosition(ccp(720,396))a.jsonUI:getUIByName
"Image_slot3":setPosition(ccp(238,261))a.jsonUI:getUIByName"Image_slot4":setPosition(ccp(720,261))a.jsonUI:getUIByName
"Image_slot5":setPosition(ccp(238,113))a.jsonUI:getUIByName"Image_slot6":setPosition(ccp(720,113))a.jsonUI:getUIByName
"Image_frame5":setPosition(ccp(238,113))a.jsonUI:getUIByName"Image_frame6":setPosition(ccp(720,113))a.jsonUI:getUIByName
"Panel_image_slot7":setPosition(ccp(638,413))a.jsonUI:getUIByName"Panel_image_slot8":setPosition(ccp(348,413))a.jsonUI:getUIByName
"Image_slot7":loadTexture"jsonUI/publicSource/icon/public_icon_toumingtu.png"a.jsonUI:getUIByName"Image_slot8":loadTexture
"jsonUI/publicSource/icon/public_icon_toumingtu.png"for b=1,6 do a.jsonUI:getUIByName("Image_slot"..b):setScale(100/80)
end a.jsonUI:getUIByName"Image_slot7":setScale(70/80)a.jsonUI:getUIByName"Image_slot8":setScale(70/80)end local c=g.databaseManager.openSwitchReader:getRowById(
g.openSwitchConst.NODE_55)local d=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_74)a.jsonUI:getUIByName
"Panel_image_slot7":setVisible(g.mainData.userdata:getButtonShowPreLevel()>=c.require_lv)a.jsonUI:getUIByName
"Panel_image_slot8":setVisible(g.mainData.userdata:getButtonShowPreLevel()>=d.require_lv)end _B(_M,"regSlot",8025,
"_creatArmSlot",5189,"createEventTable",4708,"createTabSound",3941,"checkSlot",6812,"setCurrentPosition",7250,
"slotClear",3066,"getSlot",1519,"slotAddArm",2325,"slotRemoveArm",1852,"onTouchSlot",8020,"showGodArmView",7422)function
showPetView(a,b)local c=g.mainData.heroFormationData:getArmInfo(a.currentPosition):getArm(b)local d,e=FormationUtil:getToFitArms(
b)local f={a.currentPosition,d,e,c,type=b}if c==nil then if#d>0 or#e>0 then g.moduleManager.open(g.panelNameConst.armSelect,
f)else a:showArmGuide(b)end else local h=g.mainData.heroFormationData:getAllPets()g.moduleManager.open(g.panelNameConst.petMainPanel,{
item=c,type=1,itemList=h})end end _B(_M,"showArmView",7754,"showArmGuide",4018,"getGuideArm",7465,"setHeroInfo",5127,
"checkCanGuideByIndex",5521,"_nextGuideStep",1772,"regNextStep",561)end)_R(
"game/modules/heroFormation/component/HeroAuraDetailCell",function(...)module(...,_SU"BaseListViewCell",_PS)HeroIcon=_RM
"heroUnion.component.HeroIcon"HeroUtil=_RM"hero.HeroUtil"function ctor(a)super.ctor(a)a.hero_icon=HeroIcon:new()a.hero_icon:setPosition(
ccp(0,40))a:addChild(a.hero_icon)end function setData(a,b,c)super.setData(a,b,c)a._data=b local d=b a._index=c a.hero_icon:setHtid(
d)if a:getHasHero(d)then a.hero_icon:setOpacity(255)else a.hero_icon:setOpacity(150)end a.hero_icon:showName(true)end _B(
_M,"getHasHero",747,"setSelected",2,"cancelSelected",2,"dispose",224)end)_R(
"game/modules/heroFormation/component/HeroAwakeArmSlot",function(...)module(...,_SM"heroFormation.component.HeroArmSlot",
_PS)UIEffectUtil=_RU"UIEffectUtil"ArmPurpleGoldConst=_RM"armPurpleGold.ArmPurpleGoldConst"function addArm(a,b)super.addArm(
a,b)end function removeArm(a)super.removeArm(a)end function regLableAwake(a,b)a.label_awake=b end function regBg(a,b)a.bg
=b end function _createIcon(a,b)local c=ArmIcon:new()c:addLabelName()c.labelName:setPosition(ccp(40,-24))c:setItemInfo(b,
80)if(ArmConst.isAwake(b["type"]))then if(b["dbItem"]["quality"]==13)then UIEffectUtil:playArmature(
"xuanjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.70)UIEffectUtil:playArmature("xuanjinzhuangbeiTX_kuang",nil,
ccp(40,40),0,c,1,nil,nil,0.70)elseif(b["dbItem"]["quality"]==12)then UIEffectUtil:playArmature(
"liujinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)UIEffectUtil:playArmature("liujinzhuangbeiTX_kuang",nil,
ccp(40,40),0,c,1,nil,nil,0.80)elseif(b["dbItem"]["quality"]==11)then armature_tubiao=UIEffectUtil:playArmature(
"panjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)UIEffectUtil:playArmature("panjinzhuangbeiTX_kuang",nil,
ccp(40,40),0,c,1,nil,nil,0.80)elseif(b["dbItem"]["quality"]==10)then UIEffectUtil:playArmature(
"caijinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)UIEffectUtil:playArmature("caijinzhuangbeiTX_kuang",nil,
ccp(40,40),0,c,1,nil,nil,0.80)elseif(b["dbItem"]["quality"]==9)then UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",
nil,ccp(40,40),0,c,1,nil,nil,0.80)armature_tubiao=UIEffectUtil:playArmature("touxiangkuangTX_WJmohua",nil,ccp(40,40),0,c,
1,nil,nil,0.85)elseif(b["dbItem"]["quality"]==8)then UIEffectUtil:playArmature("anjinzhuangbeiTX_saoguang",nil,ccp(40,40),
0,c,1,nil,nil,0.80)elseif(b["dbItem"]["quality"]==7)then UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,ccp(40,
40),0,c,1,nil,nil,0.80)elseif(b["dbItem"]["quality"]==6)then UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,ccp(
40,40),0,c,1,nil,nil,0.80)else UIEffectUtil:playArmature("zhenbaoTX",nil,ccp(40,40),0,c)end end if b.route and b.route>0
then a:addRouteIcon(c,b.route)local d=g.databaseManager.runeArmReader:getRowById(b.route)end return c end function
addRouteIcon(a,b,c)local d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,a.ArmPurpleGoldConst[
"ICON_ROUTE_"..c])local e=ImageView:create()e:setAnchorPoint(ccp(0.5,0.5))e:setPosition(ccp(70,70))e:loadTexture(d)e:setScale(
0.8)b:addChild(e,2)end end)_R("game/modules/heroFormation/component/HeroBingFuSlot",function(...)module(...,seeall(
"lib.Class"),_PS)UIEffectUtil=_RU"UIEffectUtil"BingFuItemIcon=_RS"itemIcon.BingFuItemIcon"_B(_M,"ctor",950,"regUi",3421,
"showUiPoint",1596,"update",1298,"updateToRed",1789)function _createIcon(a,b)local c=80 local d=BingFuItemIcon:new()d:setItemInfo(
b,c)d:showStar()d.iconQuality:setVisible(false)UIEffectUtil:playArmature("jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)a:addLabelName(
d,b)return d end _B(_M,"addItem",4783,"addLabelName",7059,"removeItem",3598,"getUI",75)end)_R(
"game/modules/heroFormation/component/HeroBingFuSlotGroup",function(...)module(...,seeall"lib.Class",_PS)FormationUtil=
_RM"heroFormation.FormationUtil"HeroBingFuSlot=_RM"heroFormation.component.HeroBingFuSlot"SLOT_NUM=1 _B(_M,"ctor",983,
"dispose",990)function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.HERO_ADD_BINGFU_OK,
a.onAddItem,a)regNotification(g.noteConst.HERO_REMOVE_BINGFU_OK,a.onRemoveItem,a)regNotification(g.noteConst.HERO_TRANSFER_BINGFU_OK,
a.onTransferItem,a)regNotification(g.noteConst.BINGFU_REINFORCE_OK,a.update,a)regNotification(g.noteConst.BINGFU_PROGRESS_OK,
a.update,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)end function removeNote(a)removeNotification(
g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_ADD_BINGFU_OK,a)removeNotification(g.noteConst.HERO_REMOVE_BINGFU_OK,
a)removeNotification(g.noteConst.HERO_TRANSFER_BINGFU_OK,a)removeNotification(g.noteConst.BINGFU_REINFORCE_OK,a)
removeNotification(g.noteConst.BINGFU_PROGRESS_OK,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end _B(_M,
"onHeroOnOK",4220,"update",826,"onBagChange",7633,"onAddItem",5073,"onRemoveItem",2996,"onTransferItem",703)function
regSlot(a,b)a.jsonUI=b a.jsonUI:addEvent(a:createEventTable())a.jsonUI:addTouchBeginSoundMap(a:createTabSound())for c=1,
SLOT_NUM do local d=string.format("slot%s",c)a[d]=a:createSlot(string.format("Image_bingfu_slot%s",c),string.format(
"Image_bingfu_slot%s_red",c),string.format("Image_bingfu_slot%s_bg",c))end local e=a.jsonUI:getUIByName"Panel_bingfu"if
g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_128)==false then e:setVisible(false)else e:setVisible(
true)end end function createSlot(a,b,c,d)local e=a.jsonUI:getUIByName(b)local f=a.jsonUI:getUIByName(c)local g=a.jsonUI:getUIByName(
d)local h=HeroBingFuSlot:new()h:regUi(e,f,g)return h end function createEventTable(a)local b={}for c=1,SLOT_NUM do local
d=string.format("Image_bingfu_slot%s",c)b[d]=function()a:onTouchSlot(c)end end return b end function createTabSound(a)
local b={}for c=1,SLOT_NUM do local d=string.format("Image_bingfu_slot%s",c)b[d]=57 end return b end _B(_M,"checkSlots",
1473)function checkSlot(a,b)local c=a:getSlot(b)c:update()local d=FormationUtil:isHaveBetterBingFu(a.currentPosition)
local e=g.mainData.heroFormationData:getBingFuInfo(a.currentPosition)local f=e:getItem()c:showUiPoint(d)end function
setCurrentPosition(a,b)if a.currentPosition==b then return end a:slotClear()a.currentPosition=b local c=g.mainData.heroFormationData.position[
b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(c)local d=g.mainData.heroFormationData:getBingFuInfo(a.currentPosition)
for e=1,SLOT_NUM do local f=d:getItem(e)if f then a:slotAddItem(e,f)end a:checkSlot(e)end end end _B(_M,"slotClear",3067,
"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1853)function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_128,true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]
if c==nil then g.alertSuspend:showAlert(lang"hero_formation_alert_1")return end local d=g.mainData.heroFormationData:getBingFuInfo(
a.currentPosition)local e=d:getItem(b)if e then local f=g.mainData.heroFormationData:getAllBingFus()g.moduleManager.open(
g.panelNameConst.bingFuExtPanel,{item=e,type=1,itemList=f})else local h,i=FormationUtil:getToFitBingFu(a.currentPosition)
if#h>0 or#i>0 then local j={}j.formationPos=a.currentPosition j.pos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst.bingFuSelectPanel,
j)else local k=g.databaseManager.currentConfigReader:getConfig().bingfu_guide[b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=k})end end end end)_R("game/modules/heroFormation/component/HeroBingShuSlot",function(...)module(...,
seeall("lib.Class"),_PS)UIEffectUtil=_RU"UIEffectUtil"BingShuItemIcon=_RS"itemIcon.BingShuItemIcon"_B(_M,"ctor",950,
"regUi",3421,"showUiPoint",1596,"update",1298,"updateToRed",1789)function _createIcon(a,b)local c=80 local d=
BingShuItemIcon:new()d:setItemInfo(b,c)d:showStar()d.iconQuality:setVisible(false)UIEffectUtil:playArmature(
"jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)a:addLabelName(d,b)return d end _B(_M,"addItem",4783,"addLabelName",7059,
"removeItem",3598,"getUI",75)end)_R("game/modules/heroFormation/component/HeroBingShuSlotGroup",function(...)module(...,
seeall"lib.Class",_PS)FormationUtil=_RM"heroFormation.FormationUtil"HeroBingShuSlot=_RM
"heroFormation.component.HeroBingShuSlot"SLOT_NUM=1 _B(_M,"ctor",983,"dispose",990)function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,
a.onBagChange,a)regNotification(g.noteConst.HERO_ADD_BINGSHU_OK,a.onAddItem,a)regNotification(g.noteConst.HERO_REMOVE_BINGSHU_OK,
a.onRemoveItem,a)regNotification(g.noteConst.BINGSHU_REINFORCE_OK,a.update,a)regNotification(g.noteConst.BINGSHU_PROGRESS_OK,
a.update,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)end function removeNote(a)removeNotification(
g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_ADD_BINGSHU_OK,a)removeNotification(g.noteConst.HERO_REMOVE_BINGSHU_OK,
a)removeNotification(g.noteConst.BINGSHU_REINFORCE_OK,a)removeNotification(g.noteConst.BINGSHU_PROGRESS_OK,a)
removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end _B(_M,"onHeroOnOK",4220,"update",826,"onBagChange",7633,
"onAddItem",5073,"onRemoveItem",2996,"onTransferItem",703)function regSlot(a,b)a.jsonUI=b a.jsonUI:addEvent(a:createEventTable())
a.jsonUI:addTouchBeginSoundMap(a:createTabSound())for c=1,SLOT_NUM do local d=string.format("slot%s",c)a[d]=a:createSlot(
string.format("Image_bingshu_slot%s",c),string.format("Image_bingshu_slot%s_red",c),string.format(
"Image_bingshu_slot%s_bg",c))end local e=a.jsonUI:getUIByName"Panel_bingshu"if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_155)
==false then e:setVisible(false)else e:setVisible(true)end end function createSlot(a,b,c,d)local e=a.jsonUI:getUIByName(
b)local f=a.jsonUI:getUIByName(c)local g=a.jsonUI:getUIByName(d)local h=HeroBingShuSlot:new()h:regUi(e,f,g)return h end
function createEventTable(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_bingshu_slot%s",c)b[d]=function()
a:onTouchSlot(c)end end return b end function createTabSound(a)local b={}for c=1,SLOT_NUM do local d=string.format(
"Image_bingshu_slot%s",c)b[d]=57 end return b end _B(_M,"checkSlots",1473)function checkSlot(a,b)local c=a:getSlot(b)c:update()
local d=FormationUtil:isHaveBetterBingShu(a.currentPosition)local e=g.mainData.heroFormationData:getBingShuInfo(a.currentPosition)
local f=e:getItem()c:showUiPoint(d)end function setCurrentPosition(a,b)if a.currentPosition==b then return end a:slotClear()
a.currentPosition=b local c=g.mainData.heroFormationData.position[b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(
c)local d=g.mainData.heroFormationData:getBingShuInfo(a.currentPosition)for e=1,SLOT_NUM do local f=d:getItem(e)if f
then a:slotAddItem(e,f)end a:checkSlot(e)end end end _B(_M,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,
"slotRemoveItem",1853)function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_155,
true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]if c==nil then g.alertSuspend:showAlert(
lang"hero_formation_alert_1")return end local d=g.mainData.heroFormationData:getBingShuInfo(a.currentPosition)local e=d:getItem(
b)if e then local f=g.mainData.heroFormationData:getAllBingShus()g.moduleManager.open(g.panelNameConst.bingShuPanel,{
item=e,type=1,itemList=f})else local h,i=FormationUtil:getToFitBingShu(a.currentPosition)if#h>0 or#i>0 then local j={}j.formationPos
=a.currentPosition j.pos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst.bingShuSelectPanel,j)else
local k=1700001 g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})end end end end)_R(
"game/modules/heroFormation/component/HeroBrochureSlot",function(...)module(...,seeall("lib.Class"),_PS)UIEffectUtil=_RU
"UIEffectUtil"BrochureItemIcon=_RS"itemIcon.BrochureItemIcon"_B(_M,"ctor",950,"regUi",3421,"showUiPoint",1596)function
update(a)if a._icon then a._icon:showStar()if(a.item)then local b,c,d=g.qualityColourConst.getColourByQualityId(a.item[
"dbItem"]["quality"])a.labelName:setColor(ccc3(b,c,d))end end end _B(_M,"updateToRed",1789)function _createIcon(a,b)
local c=80 local d=BrochureItemIcon:new()d:setItemInfo(b,c)d:showStar()d.iconQuality:setVisible(false)UIEffectUtil:playArmature(
"jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)a:addLabelName(d,b)return d end _B(_M,"addItem",4783,"addLabelName",7143,
"removeItem",3598,"getUI",75)end)_R("game/modules/heroFormation/component/HeroBrochureSlotGroup",function(...)module(...,
seeall"lib.Class",_PS)FormationUtil=_RM"heroFormation.FormationUtil"HeroBrochureSlot=_RM
"heroFormation.component.HeroBrochureSlot"SLOT_NUM=1 _B(_M,"ctor",983,"dispose",990)function regNote(a)regNotification(g.noteConst.HERO_ADD_BROCHURE_OK,
a.onAddItem,a)regNotification(g.noteConst.HERO_REMOVE_BROCHURE_OK,a.onRemoveItem,a)regNotification(g.noteConst.HERO_TRANSFER_BROCHURE_OK,
a.onTransferItem,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.BROCHURE_REINFORCE_OK,
a.update,a)regNotification(g.noteConst.BROCHURE_PROGRESS_OK,a.update,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,
a.onHeroOnOK,a)end function removeNote(a)removeNotification(g.noteConst.HERO_ADD_BROCHURE_OK,a)removeNotification(g.noteConst.HERO_REMOVE_BROCHURE_OK,
a)removeNotification(g.noteConst.HERO_TRANSFER_BROCHURE_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.BROCHURE_REINFORCE_OK,a)removeNotification(g.noteConst.BROCHURE_PROGRESS_OK,a)
removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end _B(_M,"onHeroOnOK",4220,"update",826,"onBagChange",7633,
"onAddItem",4723,"onRemoveItem",2309,"onTransferItem",703)function regSlot(a,b)a.jsonUI=b a.jsonUI:addEvent(a:createEventTable())
a.jsonUI:addTouchBeginSoundMap(a:createTabSound())for c=1,SLOT_NUM do local d=string.format("slot%s",c)a[d]=a:createSlot(
string.format("Image_brochure_slot%s",c),string.format("Image_brochure_slot%s_red",c),string.format(
"Image_brochure_slot%s_bg",c))end local e=a.jsonUI:getUIByName"Panel_brochure"if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_117)==false then e:setVisible(false)else e:setVisible(true)end end function createSlot(a,b,c,d)
local e=a.jsonUI:getUIByName(b)local f=a.jsonUI:getUIByName(c)local g=a.jsonUI:getUIByName(d)local h=HeroBrochureSlot:new()
h:regUi(e,f,g)return h end function createEventTable(a)local b={}for c=1,SLOT_NUM do local d=string.format(
"Image_brochure_slot%s",c)b[d]=function()a:onTouchSlot(c)end end return b end function createTabSound(a)local b={}for c=
1,SLOT_NUM do local d=string.format("Image_brochure_slot%s",c)b[d]=57 end return b end _B(_M,"checkSlots",1473)function
checkSlot(a,b)local c=a:getSlot(b)c:update()local d=FormationUtil:isHaveBetterBrochure(a.currentPosition,b)local e=g.mainData.heroFormationData:getBrochureInfo(
a.currentPosition)local f=e:getItem(b)c:showUiPoint(d)end function setCurrentPosition(a,b)if a.currentPosition==b then
return end a:slotClear()a.currentPosition=b local c=g.mainData.heroFormationData.position[b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(
c)local d=g.mainData.heroFormationData:getBrochureInfo(a.currentPosition)for e=1,SLOT_NUM do local f=d:getItem(e)if f
then a:slotAddItem(e,f)end a:checkSlot(e)end end end _B(_M,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,
"slotRemoveItem",1853)function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_117,
true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]if c==nil then g.alertSuspend:showAlert(
lang"hero_formation_alert_1")return end local d=g.mainData.heroFormationData:getBrochureInfo(a.currentPosition)local e=d:getItem(
b)if e then local f=g.mainData.heroFormationData:getAllBrochures()g.moduleManager.open(g.panelNameConst.brochureExtMainPanel,{
item=e,type=1,itemList=f})else local h,i=FormationUtil:getToFitBrochure(a.currentPosition,b)if#h>0 or#i>0 then local j={}
j.formationPos=a.currentPosition j.pos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst.brochureSelectPanel,
j)else local k=g.databaseManager.currentConfigReader:getConfig().brochure_guide[b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=k})end end end end)_R("game/modules/heroFormation/component/HeroChooseItem",function(...)module(...,_SU
"BaseListViewCell",_PS)BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"_B(
_M,"ctor",3231,"init",7797,"createEventTable",4199,"createTabSound",2276,"onTouchIcon",3562,"addAwakeLevelStar",5600)
function setData(a,b)a:clearData()a.heroInfo=b[1]local c=b[2]local d=b[3]or 0 a.item=BaseHeroIcon:new()a.item:setHeroInfo(
b[1])a.item:showNewTip()a.image_frame:addChild(a.item)a.label_name:setText(a.heroInfo:getNameWitheEvolveLevel())a.label_level:setText(
"LV."..a.heroInfo["level"])local e,f,h=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())a.label_name:setColor(
ccc3(e,f,h))if(c>0)then a.lable_des:setText(string.format(lang("heroFormation_7"),c))else a.lable_des:setText(" ")end if
d>0 then a.label_aura:setText(string.format(lang("translate_2864"),d))else a.label_aura:setText(" ")end if c>0 and d<=0
then a.lable_des:setPosition(a.des_pos)end if d>0 and c<=0 then a.label_aura:setPosition(a.des_pos)end if d>0 and c>0
then a.lable_des:setPosition(a.des_pos)a.label_aura:setPosition(a.aura_pos)end if(a.heroInfo["quality"]>=5)then a.label_upgrade_level:setVisible(
true)if a.heroInfo:isUpIronGold()then a.label_upgrade_level:setText(string.format(lang("translate_4555"),a.heroInfo[
"ironGold_rank"]))elseif a.heroInfo:isUpGildGold()then a.label_upgrade_level:setText(string.format(lang("translate_4246"),
a.heroInfo["gildGold_rank"]))elseif a.heroInfo:isUpTrayGold()then a.label_upgrade_level:setText(string.format(lang(
"translate_3726"),a.heroInfo["trayGold_rank"]))elseif a.heroInfo:isUpColorGold()then a.label_upgrade_level:setText(
string.format(lang("translate_3131"),a.heroInfo["colorGold_rank"]))elseif a.heroInfo:isUpPurpleGold()then a.label_upgrade_level:setText(
string.format(lang("translate_2702"),a.heroInfo["purpleGold_rank"]))elseif a.heroInfo:isUpDarkGold()then a.label_upgrade_level:setText(
string.format(lang("translate_2303"),a.heroInfo["darkGold_rank"]))elseif a.heroInfo:isUpGold()then a.label_upgrade_level:setText(
string.format(lang("translate_1726"),a.heroInfo["gold_rank"]))else local i=lang("translate_1577")if(a.heroInfo["quality"]
==5)then i=lang("translate_863")elseif(a.heroInfo["quality"]==6)then i=lang("translate_864")end a.label_upgrade_level:setText(
string.format(i,a.heroInfo["upgrade_level"]))end else a.label_upgrade_level:setVisible(false)end a:addAwakeLevelStar()
end _B(_M,"clearData",2584,"createInstance",239,"dispose",1275,"getInBtn",54)end)_A(
"game/modules/heroFormation/component/HeroConditionUnionCell","game/modules/heroFormation/component/HeroAuraDetailCell")
_R("game/modules/heroFormation/component/HeroEvaluateItem",function(...)module(...,_SU"BaseListViewCell",_PS)HeroProxy=
_RM"hero.HeroProxy"HeroIcon=_RS"heroIcon.BaseHeroIcon"function ctor(a,b)super.ctor(a,b)a:setSize(CCSize(470,120))a:init()
end function init(a)local b=g.baseJsonUI:new("UI_heroDetail_evaluateItem")a:addChild(b)a.image_icon_re=b:getUIByName(
"Image_icon_re")a.label_name=b:getUIByName("Label_name")a.label_evaluate=b:getUIByName("Label_evaluate")a.label_zan=b:getUIByName(
"Label_zan")a.panle_icon=b:getUIByName("Panel_icon")a.label_chaping=b:getUIByName("Label_chaping")b:addEvent(a:createEventTable())
end function createEventTable(a)local b={}b["Button_zan"]=function()a:onButtonZan()end b["Button_chaping"]=function()a:onButtonChaping()
end return b end function updateZan(a)g.alertSuspend:showAlert(lang("heroFormation_8"))AudioEngine.playEffectByID(422)a.data[
"praise"]=a.data["praise"]+1 a.label_zan:setText(a.data["praise"])a.praiseEids[a.data["eid"]]=true end function
onButtonZan(a)if(a.praiseEids[a.data["eid"]])then g.alertSuspend:showAlert(lang("heroFormation_9"))return end HeroProxy:ins():sendEvaluatePraise(
a.data["eid"],function()a:updateZan()end)end function updateChaping(a)AudioEngine.playEffectByID(422)a.data["negative"]=
a.data["negative"]+1 a.label_chaping:setText(a.data["negative"])a.negativeEids[a.data["eid"]]=true end function
onButtonChaping(a)if(a.negativeEids[a.data["eid"]])then g.alertSuspend:showAlert(lang("heroFormation_10"))return end
HeroProxy:ins():sendEvaluateNegative(a.data["eid"],function()a:updateChaping()end)end function setData(a,b)a.data=b a.label_name:setText(
a.data["va_message"]["sender_uname"])a.label_evaluate:setText(a.data["va_message"]["message"])a.label_zan:setText(a.data[
"praise"])a.label_chaping:setText(a.data["negative"]or 0)a.image_icon_re:setVisible(a.data["is_hot"]or false)if(a.icon)
then a.icon:removeFromParentAndCleanup(true)a.icon=nil end a.icon=HeroIcon:new()a.icon:setHtid(a.data["va_message"][
"sender_utid"],80)a.panle_icon:addChild(a.icon)a.label_name:setText(a.data["va_message"]["sender_uname"])local c,d,e=g.qualityColourConst.getColourByQualityId(
a.icon.record["init_quality"])a.label_name:setColor(ccc3(c,d,e))end end)_R(
"game/modules/heroFormation/component/HeroEvaluateUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)HeroProxy=
_RM"hero.HeroProxy"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HeroEvaluateItem=_RM
"heroFormation.component.HeroEvaluateItem"function ctor(a,b,...)super.ctor(a,b)a.proxy=HeroProxy:ins()local c=g.databaseManager.currentConfigReader:getConfig()
a.evaluate_lv_limit=c["evaluate_lv_limit"]a.evaluate_num_limit=c["evaluate_num_limit"]a:regNote()a:initLayout()end
function dataReady(a,b)a.ret=b a.count=b["count"]local c=b["hotEvaluate"]local d=b["otherEvaluate"]local e={}for f,g in
ipairs(c)do g["is_hot"]=true table.insert(e,g)end for h,i in ipairs(d)do table.insert(e,i)end a.listView:resetData(e)end
function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroDetail_evaluate")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())a.panel:getUIByName("Button_evaluate"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.listView=
ListViewWithBaseCellAdapter:new()a.listView:regUI(a.panel:getUIByName("ListView_evaluate"),nil,120,0,1,470)a.listView:regCellCreater(
a.cellCreater,a)end function cellCreater(a,b,c)local d=a.listView:getCellByCellTypeFromPool("HeroEvaluateItem")if d==nil
then d=HeroEvaluateItem:new()d:setCellType("HeroEvaluateItem")d.praiseEids=a.ret["praiseEids"]d.negativeEids=a.ret[
"negativeEids"]end return d end function createEventTable(a)local b={}b["Button_evaluate"]=function()a:onButtonEvaluate()
end return b end _B(_M,"createTabSound",1320)function onButtonEvaluate(a)if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)return end if(g.mainData.userdata.level
<a.evaluate_lv_limit)then g.alertSuspend:showAlert(string.format(lang("heroFormation_11"),a.evaluate_lv_limit))return
end if(a.ret["count"]>=a.evaluate_num_limit)then g.alertSuspend:showAlert(lang("heroFormation_12"))return end local b=
function(b)table.insert(a.ret["otherEvaluate"],1,b)a.ret["count"]=a.ret["count"]+1 a:dataReady(a.ret)AudioEngine.playEffectByID(
479)end g.moduleManager.open(g.panelNameConst.heroEvaluateInput,{htid=a.heroInfo["htid"],callback=b})end _B(_M,"regNote",
2,"removeNote",2)function setHeroInfo(a,b)a.heroInfo=b a.proxy:sendGetHeroEvaluate(b["htid"],function(b)b["praiseEids"]=
toarray(b["praiseEids"])b["negativeEids"]=toarray(b["negativeEids"])a:dataReady(b)end)end _B(_M,"update",705)function
checkHeroAvailable(a,b)return not b["isProtagonist"]and(b["quality"]>=5)end function dispose(a)a.heroDetailPanel=nil a:removeNote()
a.panel:removeFromParentAndCleanup(true)end end)_R("game/modules/heroFormation/component/HeroFormationDetailAuraItem",
function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,"createInstance",239)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroFormation_hero_aura")a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())end function setHeroInfo(a,b,c)a.heroInfo=b a.parent=c local d=b:getAuraInfo()for e,f in ipairs(b[
"record"]["aura_id"])do local h=g.databaseManager.heroAuraReader:getRowById(f)local i=a.panel:getUIByName("Label_aura"..
e)i:setText(h["name"])local j=false local k=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))local l=ccc3(g.colorConst.getRGB(
g.colorConst.color_a1938a))for m,n in ipairs(d)do if f==n then j=true break end end if j then i:setColor(k)else i:setColor(
l)end end end function createTabSound(a)local b={}b["Panel_aura"]=58 return b end function createEventTable(a)local b={}
b["Panel_aura"]=function()if a.parent then a.parent:onTouchAuraPanel()end end return b end _B(_M,"update",2)end)_R(
"game/modules/heroFormation/component/HeroGodArmSlot",function(...)module(...,_SM"heroFormation.component.HeroArmSlot",
_PS)BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"function addArm(a,b)super.addArm(a,b)a.label_des:setVisible(false)a.bg:setVisible(
false)end function removeArm(a)super.removeArm(a)a.label_des:setVisible(true)a.bg:setVisible(true)if a._big_item_icon
then a._big_item_icon:dispose()a._big_item_icon:removeFromParentAndCleanup(true)end a._big_item_icon=nil end function
regLableDes(a,b)a.label_des=b end function regBg(a,b)a.bg=b end function _createIcon(a,b)local c=ArmIcon:new()c:addLabelName()
c.labelName:setPosition(ccp(40,-24))c.iconQuality:setVisible(false)c:setItemInfo(b,80)c.icon:setVisible(false)a._big_item_icon
=BaseItemBigIcon:new()a._big_item_icon:setItemInfo(b)a._big_item_icon:setScale(0.5)local d=a._ui:getSize()a._big_item_icon:setPosition(
ccp(d.width*0.5,d.height*0.5))a._big_item_icon:playFloat()a._ui:addChild(a._big_item_icon,2)return c end end)_R(
"game/modules/heroFormation/component/HeroGuideUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HeroFragmentGuideCell=_RU
"itemsTipsUI.soul.components.HeroFragmentGuideCell"copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
LinkDto=_RS"link.LinkDto"_B(_M,"ctor",2800,"initLayout",6053)function regNote(a)regNotification(g.noteConst.BAG_GUIDE_CLOSE,
a.onNote,a)regNotification(g.noteConst.COPY_NUM_CHANGE,a.onCopyNumChange,a)end function removeNote(a)removeNotification(
g.noteConst.BAG_GUIDE_CLOSE,a)removeNotification(g.noteConst.COPY_NUM_CHANGE,a)end function onNote(a)if(a.heroDetailPanel)
then a.heroDetailPanel:removeHeroSound()end end function onCopyNumChange(a,b)local c=b["data"]["copyId"]if(a.strongh_link_map[
c])then if a._listViewAdapter then a._listViewAdapter:resetData(a:checkStronghLink(a._data))end end end function
setHeroInfo(a,b)a._data=b["record"]a:checkCopyData(a._data,function()if a._listViewAdapter then a._listViewAdapter:resetData(
a:checkStronghLink(a._data))end end)a.strongh_link_map={}for c,d in ipairs(a._data.strongh_link)do a.strongh_link_map[d]
=true end end _B(_M,"update",705)function checkHeroAvailable(a,b)return not b["isProtagonist"]end _B(_M,"cellCreater",
5082,"checkCopyData",6458,"checkStronghLink",7198,"sortCopy",7014)function dispose(a)a.heroDetailPanel=nil a:removeNote()
if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end a.panel:removeFromParentAndCleanup(
true)end end)_R("game/modules/heroFormation/component/HeroJobSkillSlot",function(...)module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"JobSkillIconEffect=_RM"job.component.JobSkillIconEffect"_B(_M,"ctor",950,"regUi",3421,
"showUiPoint",1596)function update(a)if a._icon then end end _B(_M,"updateToRed",1789)function _createIcon(a,b)local c=
80 local d=JobSkillIconEffect:new()d:setDbInfo(b.dbItem,true)local e=d:getSize()d:changeSize(CCSize(e.width*0.3,e.height
*0.3))d.icon:setAnchorPoint(ccp(0,0))UIEffectUtil:playArmature("jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)a:addLabelName(
d,b)return d end _B(_M,"addItem",4783)function addLabelName(a,b,c)local d=Label:create()d:setFontSize(20)d:setAnchorPoint(
CCPoint(0.5,0))d:setPosition(ccp(40,-18))g.util.addLabelStrokeHex(d,"000000")b:addChild(d)local e,f,h=g.qualityColourConst.getColourByQualityId(
c["dbItem"]["quality"])d:setColor(ccc3(e,f,h))local i=c["dbItem"]["jobSkill_name"]if c.reinforce_level>1 then i=string.format(
"%s Lv%s",i,c.reinforce_level)end d:setText(i)end _B(_M,"removeItem",3598,"getUI",75)end)_R(
"game/modules/heroFormation/component/HeroJobSkillSlotGroup",function(...)module(...,seeall"lib.Class",_PS)FormationUtil
=_RM"heroFormation.FormationUtil"HeroJobSkillSlot=_RM"heroFormation.component.HeroJobSkillSlot"SLOT_NUM=1 _B(_M,"ctor",
983,"dispose",990)function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.HERO_ADD_JOB_SKILL_OK,
a.onAddItem,a)regNotification(g.noteConst.HERO_REMOVE_JOB_SKILL_OK,a.onRemoveItem,a)regNotification(g.noteConst.JOB_SKILL_REINFORCE_OK,
a.update,a)regNotification(g.noteConst.JOB_SKILL_PROGRESS_OK,a.update,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,
a.onHeroOnOK,a)end function removeNote(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_ADD_JOB_SKILL_OK,
a)removeNotification(g.noteConst.HERO_REMOVE_JOB_SKILL_OK,a)removeNotification(g.noteConst.JOB_SKILL_REINFORCE_OK,a)
removeNotification(g.noteConst.JOB_SKILL_PROGRESS_OK,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end _B(_M,
"onHeroOnOK",4220,"update",826,"onBagChange",7633,"onAddItem",5073,"onRemoveItem",2996,"onTransferItem",703)function
regSlot(a,b)a.jsonUI=b a.jsonUI:addEvent(a:createEventTable())a.jsonUI:addTouchBeginSoundMap(a:createTabSound())for c=1,
SLOT_NUM do local d=string.format("slot%s",c)a[d]=a:createSlot(string.format("Image_jobskill_slot%s",c),string.format(
"Image_jobskill_slot%s_red",c),string.format("Image_jobskill_slot%s_bg",c))end local e=a.jsonUI:getUIByName
"Panel_jobskill"if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163)==false then e:setVisible(false)
else e:setVisible(true)end end function createSlot(a,b,c,d)local e=a.jsonUI:getUIByName(b)local f=a.jsonUI:getUIByName(c)
local g=a.jsonUI:getUIByName(d)local h=HeroJobSkillSlot:new()h:regUi(e,f,g)return h end function createEventTable(a)
local b={}for c=1,SLOT_NUM do local d=string.format("Image_jobskill_slot%s",c)b[d]=function()a:onTouchSlot(c)end end
return b end function createTabSound(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_jobskill_slot%s",c)b[d]
=57 end return b end _B(_M,"checkSlots",1473)function checkSlot(a,b)local c=a:getSlot(b)c:update()local d=FormationUtil:isHaveBetterJobSkill(
a.currentPosition)local e=g.mainData.heroFormationData:getJobSkillInfo(a.currentPosition)local f=e:getItem()c:showUiPoint(
d)end function setCurrentPosition(a,b)if a.currentPosition==b then return end a:slotClear()a.currentPosition=b local c=g.mainData.heroFormationData.position[
b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(c)local d=g.mainData.heroFormationData:getJobSkillInfo(a.currentPosition)
for e=1,SLOT_NUM do local f=d:getItem(e)if f then a:slotAddItem(e,f)end a:checkSlot(e)end end end _B(_M,"slotClear",3067,
"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1853)function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_163,true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]
if c==nil then g.alertSuspend:showAlert(lang"hero_formation_alert_1")return end local d=g.mainData.heroFormationData:getJobSkillInfo(
a.currentPosition)local e=d:getItem(b)if e then local f=g.mainData.heroFormationData:getAllJobSkills()g.moduleManager.open(
g.panelNameConst.jobSkillPanel,{item=e,type=1,itemList=f})else local h,i=FormationUtil:getToFitJobSkill(a.currentPosition)
if#h>0 or#i>0 then local j={}j.formationPos=a.currentPosition j.pos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst.jobSkillSelectPanel,
j)else local k=1850001 g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})end end end end)_R(
"game/modules/heroFormation/component/HeroLvUpItemIcon",function(...)module(...,seeall(
"game.struct.itemIcon.BaseItemIcon"),_PS)function updateNums(a,b)a.lblIconNum:setText(b)if(b>0)then a:setOpacity(255)
else a:setOpacity(150)end end end)_R("game/modules/heroFormation/component/HeroLvUpUIAdapter",function(...)module(...,
seeall"lib.Class",_PS)BaseItemIcon=_RM"heroFormation.component.HeroLvUpItemIcon"HeroProxy=_RM"hero.HeroProxy"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"UIEffectUtil=require"ui.UIEffectUtil"ProgressBarAdapter=require
"ui.progressBar.ProgressBarAdapter"_B(_M,"ctor",4427,"initLayout",8247,"regNote",3455,"removeNote",2378,"onBagChange",
5958,"playEffect",1859,"update",2464,"setHeroInfo",2156,"updateValue",8220,"getProgressExpMap",3965,"initItem",7543,
"createEventTable",7007,"createTabSound",4995,"onTouchSlot",4017,"onButtonLvUp",4718,"onLvUp",7196,
"checkHeroLevelUpRequest",5939)function checkHeroAvailable(a,b)return not b.isProtagonist end _B(_M,"dispose",3980,
"regGuide",634)function getGuideName(a)return"HeroLvUpUIAdapter"end _B(_M,"guideProcess",7537,"guideClear",108)function
loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes
"common/wujiangshengji_bao"end end)_R("game/modules/heroFormation/component/HeroPetArmSlot",function(...)module(...,_SM
"heroFormation.component.HeroArmSlot",_PS)function addArm(a,b)super.addArm(a,b)end function removeArm(a)super.removeArm(
a)end function regLableAwake(a,b)a.label_awake=b end function regBg(a,b)a.bg=b end function _createIcon(a,b)local c=
ArmIcon:new()c:addLabelName()c.labelName:setPosition(ccp(40,-24))c:setItemInfo(b,80)c:addLevel()if(ArmConst.isPet(b[
"type"]))then if(b["dbItem"]["quality"]==6)then UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,ccp(40,40),0,c,1,
nil,nil,0.80)elseif(b["dbItem"]["quality"]==7)then UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,ccp(40,40),0,
c,1,nil,nil,0.80)elseif(b["dbItem"]["quality"]==8)then UIEffectUtil:playArmature("anjinzhuangbeiTX_saoguang",nil,ccp(40,
40),0,c,1,nil,nil,0.80)elseif(b["dbItem"]["quality"]==9)then UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",nil,ccp(
40,40),0,c,1,nil,nil,0.80)armature_tubiao=UIEffectUtil:playArmature("touxiangkuangTX_WJmohua",nil,ccp(40,40),0,c,1,nil,
nil,0.85)elseif(b["dbItem"]["quality"]==10)then UIEffectUtil:playArmature("caijinzhuangbeiTX_saoguang",nil,ccp(40,40),0,
c,1,nil,nil,0.80)UIEffectUtil:playArmature("caijinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)elseif(b["dbItem"][
"quality"]==11)then UIEffectUtil:playArmature("panjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("panjinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)elseif(b["dbItem"]["quality"]==12)
then UIEffectUtil:playArmature("liujinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)UIEffectUtil:playArmature(
"liujinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)else UIEffectUtil:playArmature("zhenbaoTX",nil,ccp(40,40),0,
c)end end if b.route and b.route>0 then local d if b["type"]==5 then d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,
ArmPurpleGoldConst["ICON_MA_ROUTE_"..b.route])elseif b["type"]==6 then d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,
ArmPurpleGoldConst["ICON_YIN_ROUTE_"..b.route])else d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,
ArmPurpleGoldConst["ICON_ROUTE_"..b.route])end local e=ImageView:create()e:setAnchorPoint(ccp(0.5,0.5))e:setPosition(ccp(
70,70))e:loadTexture(d)e:setScale(0.8)c:addChild(e,2)end return c end end)_R(
"game/modules/heroFormation/component/HeroProgressHeroSlot",function(...)module(...,_SU"BaseSlotAdapter",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"function _createIcon(a)local b=BaseHeroIcon:new()b:setHtid(a._data,80)return b
end _B(_M,"setIconOpacity",3116)end)_R("game/modules/heroFormation/component/HeroProgressItemSlot",function(...)module(
...,_SU"BaseSlotAdapter",_PS)BaseItemIcon=_RS"itemIcon.BaseItemIcon"function _createIcon(a)local b=BaseItemIcon:new()b:setTemplateId(
a._data,80)return b end _B(_M,"setIconOpacity",3116)end)_R("game/modules/heroFormation/component/HeroProgressOkPanel",
function(...)module(...,_SU"BasePanel",_PS)UIEffectUtil=_RU"UIEffectUtil"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"DialogTyper=_RU
"LabelTyperDecorate"LihuiSprite=_RU"lihui.LihuiSprite"FrameRate=60 jinjiechenggong_xuanwoTX_1=
"heroProgress/jinjiechenggong_xuanwoTX_1"jinjiechenggong_xuanwoTX_2="heroProgress/jinjiechenggong_xuanwoTX_2"
baowuhuodeTX_up="heroProgress/baowuhuodeTX_up"baowuhuodeTX_down="heroProgress/baowuhuodeTX_down"jinjiechenggong_guangTX=
"heroProgress/jinjiechenggong_guangTX"jinjiechenggong_hengfuguangTX_1="heroProgress/jinjiechenggong_hengfuguangTX_1"
jinjiechenggong_hengfuguangTX_2="heroProgress/jinjiechenggong_hengfuguangTX_2"tianfujiesuoTX=
"heroProgress/tianfujiesuoTX"function ctor(a,b,c)super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end a:parseArgs(c)if a._closedDuringCtor then return end a:loadRes()a:initLayout()
a:updateValue()a:playEffect()a:playAction()a:playAction12()if(a.heroInfo and a.heroInfo["record"]["lh_id"])then a:addLihuiSprite()
a.image_shadow:stopAllActions()a.image_shadow:setVisible(false)else a:addArmatureFirst()a:addArmature()a:addArmatureShadow()
end a:addSound()g.guideManager:register(a)end function parseArgs(a,b)a.heroInfo=b end function loadRes(a)g.assetManager:loadRes(
tianfujiesuoTX)g.assetManager:loadRes(jinjiechenggong_xuanwoTX_1)g.assetManager:loadRes(jinjiechenggong_xuanwoTX_2)g.assetManager:loadRes(
baowuhuodeTX_up)g.assetManager:loadRes(baowuhuodeTX_down)g.assetManager:loadRes(jinjiechenggong_guangTX)g.assetManager:loadRes(
jinjiechenggong_hengfuguangTX_1)g.assetManager:loadRes(jinjiechenggong_hengfuguangTX_2)end function removeRes(a)g.assetManager:removeRes(
tianfujiesuoTX)g.assetManager:removeRes(jinjiechenggong_xuanwoTX_1)g.assetManager:removeRes(jinjiechenggong_xuanwoTX_2)g.assetManager:removeRes(
baowuhuodeTX_up)g.assetManager:removeRes(baowuhuodeTX_down)g.assetManager:removeRes(jinjiechenggong_guangTX)g.assetManager:removeRes(
jinjiechenggong_hengfuguangTX_1)g.assetManager:removeRes(jinjiechenggong_hengfuguangTX_2)end _B(_M,"dispose",996)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroDetail_progressItem")a:addWidget(a.panel)a.labelName1=a.panel:getUIByName(
"Label_name1")a.labelName2=a.panel:getUIByName("Label_name2")g.util.addLabelStrokeHex(a.labelName1,"000000")g.util.addLabelStrokeHex(
a.labelName2,"000000")a.title=a.panel:getUIByName("Image_title")a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")a.image_shadow
=a.panel:getUIByName("Image_shadow")a.label_unlock=a.panel:getUIByName("Label_unlock")a.image_bg_des=a.panel:getUIByName(
"Image_bg_des")a.label_des=a.panel:getUIByName("Label_des")a.panel_hero=a.panel:getUIByName("Panel_hero")a.panel_up=a.panel:getUIByName(
"Panel_up")a.panel_gift=a.panel:getUIByName("Panel_gift")a.panel_skill=a.panel:getUIByName("Panel_skill")g.util.addLabelStrokeHex(
a.label_unlock,"5c3320")a._dialogLbl=DialogTyper:new()a._dialogLbl:regLabel(a.label_des)for b=1,4 do a[string.format(
"label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))a[string.format("label_attrBefore%s",b)]=
a.panel:getUIByName(string.format("Label_attrBefore%s",b))a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(
string.format("Label_attrAfter%s",b))a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format(
"Image_point%s",b))a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))a[string.format(
"image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))end a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")a.panel_attr3=a.panel:getUIByName("Panel_attr3")a.panel_attr4=a.panel:getUIByName(
"Panel_attr4")a.panel_add=a.panel:getUIByName("Panel_add")end function updateValue(a)local b=a.upLevel or 1 local c,d,e=
g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())a.labelName1:setColor(ccc3(c,d,e))a.labelName2:setColor(
ccc3(c,d,e))a.labelName1:setText(a.heroInfo:getNameWitheEvolveLevel())a.labelName2:setText(string.format("%s%s",a.heroInfo:getName(),
"+"..(a.heroInfo["evolve_level"]+b)))local f=a.heroInfo:getNextGift()if(f)then a.haveGift=true local h=g.databaseManager.herogiftReader:getRowById(
f)a.label_unlock:setText(h["name"])a.label_des:setText(" ")a.des=h["des"]or"des"else a.panel_gift:setVisible(false)end
local i=a.heroInfo local j=i:getProgressId()if(j>0)then a.progress_record=g.databaseManager.heroProgressReader:getRowById(
j)end local k=i:getShowBaseAttr()local l=nil if(a.progress_record and a.progress_record["progress_new_hero_id"])then l=g.databaseManager.heroReader:getRowById(
a.progress_record["progress_new_hero_id"])end a.attr_add={}for m=1,4 do local n=a[string.format("label_attrName%s",m)]
local o=a[string.format("label_attrBefore%s",m)]local p=a[string.format("label_attrAfter%s",m)]local q=a[string.format(
"label_num%s",m)]local r=k[m]local s=g.databaseManager.affixReader:getName(r)local t=a.AttrCalculateUtil:getAttr(i,r)
local u=0 if(l)then u=i:getAttr_newHero(r,l)else u=t+(i["record"]["progress_attrs_map"][r]or 0)*b end n:setText(s)o:setText(
t)p:setText(u)q:setText(0)a.attr_add[m]=u-t end end function _creatArmture(a)local b=a.heroInfo:getMotionId()local c={
type=g.modelConst.MT_NPC,motion_id=b,npcData={},is_scale=a.heroInfo["record"]["is_scale"]}local d=g.actionDisplayManager:creatActionSprite(
c)d:setAnchorPointToBodyPoint()return d end function _creatImage(a)local b=ImageView:create()local c=a.heroInfo.record[
"all_pic"]local d=string.format("%s%s.png",g.resPathConst.GameImage,c)b:loadTexture(d)return b end function
addLihuiSprite(a)local b=LihuiSprite:new()b:setId(a.heroInfo:getLihuiId())a.panel_hero:addChild(b)b:setPosition(ccp(160,
50))b:setAnchorPoint(ccp(0.5,0.5))b:setScale(0.75)local c=function()if b and not tolua.isnull(b)then b:setVisible(false)end end local d=CCArray:create()d:addObject(
CCDelayTime:create(UIEffectUtil.effSec(62)))d:addObject(CCCallFunc:create(c))b:runAction(CCSequence:create(d))local e=LihuiSprite:new()e:setId(
a.heroInfo:getLihuiId())a.panel_hero:addChild(e)e:setPosition(ccp(160,50))e:setAnchorPoint(ccp(0.5,0.5))e:setScale(0.8)a.armature
=e e:setVisible(false)local f=CCArray:create()f:addObject(CCDelayTime:create(UIEffectUtil.effSec(62)))f:addObject(CCCallFunc:create(
function()if e and not tolua.isnull(e)then e:setVisible(true)end end))f:addObject(CCDelayTime:create(UIEffectUtil.effSec(8)))f:addObject(CCScaleTo:create(UIEffectUtil.effSec(3),1.5))f:addObject(
CCScaleTo:create(UIEffectUtil.effSec(45),2.5))f:addObject(CCMoveTo:create(UIEffectUtil.effSec(4),ccp(160,150)))f:addObject(CCScaleTo:create(UIEffectUtil.effSec(4),0.75))e:runAction(
CCSequence:create(f))end function addArmatureFirst(a)local b=a:_creatArmture()a.armature=b b:setPosition(ccp(160,120))b:setScale(
1.15)a.panel_hero:addNode(b)local c=function()if b and not tolua.isnull(b)then b:setVisible(false)end end local d=CCArray:create()d:addObject(CCDelayTime:create(
UIEffectUtil.effSec(62)))d:addObject(CCCallFunc:create(c))b:runAction(CCSequence:create(d))end function addArmatureShadow(a)local b=a:_creatImage()
b:setPosition(ccp(160,120))b:setOpacity(255*0.6)a.panel_hero:addChild(b)b:setVisible(false)local c=function()if b and not tolua.isnull(b)then b:setVisible(
true)b:setScale(0.52)end end local d=CCArray:create()d:addObject(CCDelayTime:create(UIEffectUtil.effSec(62)))d:addObject(CCCallFunc:create(c))
d:addObject(CCDelayTime:create(UIEffectUtil.effSec(10)))d:addObject(CCScaleTo:create(UIEffectUtil.effSec(2),1.26))d:addObject(CCScaleTo:create(UIEffectUtil.effSec(41),2.3))d:addObject(
CCSpawn:createWithTwoActions(CCFadeOut:create(UIEffectUtil.effSec(4)),CCScaleTo:create(UIEffectUtil.effSec(4),3)))b:runAction(CCSequence:create(d))end
function addArmature(a)local b=a:_creatImage()b:setPosition(ccp(160,120))a.panel_hero:addChild(b)b:setVisible(false)
local c=function()if b and not tolua.isnull(b)then b:setVisible(true)b:setScale(0.52)end end local d=function()if b and not tolua.isnull(b)then b:setVisible(false)end if a.armature and not tolua.isnull(a.armature)then a.armature:setVisible(true)end
end local e=CCArray:create()e:addObject(CCDelayTime:create(UIEffectUtil.effSec(62)))e:addObject(CCCallFunc:create(c))e:addObject(CCScaleTo:create(
UIEffectUtil.effSec(3),1))e:addObject(CCScaleTo:create(UIEffectUtil.effSec(43),1.3))e:addObject(CCScaleTo:create(UIEffectUtil.effSec(4),0.52))e:addObject(CCCallFunc:create(d))
b:runAction(CCSequence:create(e))end _B(_M,"onPlayVictoryFinish",2341)function addSound(a)AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_PROGRESS)
UIEffectUtil:delayDoCallback(a.panel,134,function()AudioEngine.playEffectByID(6)end)end function playEffect(a)
AudioEngine.playEffectByID(10)UIEffectUtil:playArmatureOnce("jinjiechenggong_xuanwoTX_1",nil,ccp(g.config.fixSize.width/
2,768/2),1,a.panel,1)UIEffectUtil:playArmatureOnce("jinjiechenggong_xuanwoTX_2",nil,ccp(g.config.fixSize.width/2-402,768
/2-356),1,a.panel_hero,-1)UIEffectUtil:playArmatureOnce("baowuhuodeTX_up",nil,ccp(160,20),62,a.panel_up)UIEffectUtil:playArmatureOnce(
"baowuhuodeTX_down",nil,ccp(160,50),126,a.panel_up)UIEffectUtil:playArmature("jinjiechenggong_guangTX",nil,ccp(160,100),
113,a.panel_hero)UIEffectUtil:playArmatureOnce("jinjiechenggong_hengfuguangTX_1",nil,ccp(0,0),140,a.title)local b=
UIEffectUtil:playArmatureOnce("jinjiechenggong_hengfuguangTX_2",nil,ccp(0,0),140,a.title,-100)b:setScale(1.4)local c=
function()UIEffectUtil:playArmature("tianfujiesuoTX","tianfujiesuoTX_changtai",ccp(167,90),0,a.panel_gift)end local d=
function()if(a.haveGift)then AudioEngine.playEffectByID(411)end end UIEffectUtil:playArmatureOnce("tianfujiesuoTX",
"tianfujiesuoTX_dongtai",ccp(167,90),241,a.panel_gift,nil,c,d)end function playAction(a)UIEffectUtil:playScaleToAndFadeIn(
a.title,134,143,2.7)UIEffectUtil:playFadeIn(a.image_shadow,122,125)if(a.haveGift)then UIEffectUtil:playFadeIn(a.image_bg_des,
316,321)UIEffectUtil:playFadeIn(a.label_unlock,316,321)local b=function()if a._isClosing or not a._dialogLbl then return end a._dialogLbl:setText(a.des)end UIEffectUtil:delayDoCallback(
a.label_des,321,b)end UIEffectUtil:playFadeIn(a.image_bg_attr,146,175,nil)UIEffectUtil:playFadeIn(a.labelName1,160,166)
UIEffectUtil:playFadeIn(a.labelName2,160,166)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr1,175,182,-40,nil,function()
AudioEngine.playEffectByID(413)end)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr2,180,187,-40)UIEffectUtil:playFadeInAndMoveTo(
a.panel_attr3,185,192,-40)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr4,190,197,-40)a.panel_add:setVisible(false)local
c,d=a.panel_add:getPosition()a.panel_add:setPosition(ccp(c,d-40))if a.attr_add then local e=function()if a._isClosing or not a.panel_add or tolua.isnull(a.panel_add)then return end a.panel_add:setVisible(
true)end local f=CCArray:create()f:addObject(CCDelayTime:create(UIEffectUtil.effSec(206)))f:addObject(CCCallFunc:create(e))f:addObject(
CCSpawn:createWithTwoActions(CCFadeIn:create(UIEffectUtil.effSec(7)),CCMoveBy:create(UIEffectUtil.effSec(7),ccp(0,55))))f:addObject(CCMoveBy:create(UIEffectUtil.effSec(5),ccp(
0,-22)))f:addObject(CCMoveBy:create(UIEffectUtil.effSec(3),ccp(0,7)))f:addObject(CCCallFunc:create(function()if not a._isClosing then a:playLabelRoll()end end))a.panel_add:runAction(
CCSequence:create(f))end UIEffectUtil:delayDoCallback(a.panel,112,function()if a._isClosing or not a.panel or tolua.isnull(a.panel)then return end g.motionManager:shakeScreen(a.panel:getParent(),
2,1,2/60,1,nil)end)end function playLabelRoll(a)if a._isClosing then return end local inst=UIEffectUtil.isInstant()local mt=math.max(0.05,0.5/UIEffectUtil.getSpeedScale())for b=1,4 do if(a.attr_add and a.attr_add[b])then local c=a["label_num"
..b]if c and not tolua.isnull(c)then if inst then c:setText(a.attr_add[b])else local d={["label"]=c,["startNumber"]=0,["endNumber"]=a.attr_add[b],["motionTime"]=mt,["motionSection"]=10,[
"maxScale"]=1.3}g.numberUtil:numberMotion(d)end end end end end function playAction12(a)a:setBlackBg(true)a:setOutSideClose(true)end function getName(a)return g.panelNameConst.heroProgressOk
end function close(a)if a._isClosing then return end a._isClosing=true if a.stopAllActions then pcall(a.stopAllActions,a)end if a.panel and not tolua.isnull(a.panel)then pcall(a.panel.stopAllActions,a.panel)end if a.panel_add and not tolua.isnull(a.panel_add)then pcall(a.panel_add.stopAllActions,a.panel_add)end if a.label_des and not tolua.isnull(a.label_des)then pcall(a.label_des.stopAllActions,a.label_des)end if g.guideManager:getCurStepName()=="HeroProgressOkPanel"then g.guideManager:nextStep(a._guideDto)g.moduleManager.close(
g.panelNameConst.formationHeroDetail)g.moduleManager.open(g.sceneNameConst.mainScene)end super.close(a)end function
clear(a)a._isClosing=true if a.stopAllActions then pcall(a.stopAllActions,a)end if a.panel and not tolua.isnull(a.panel)then pcall(a.panel.stopAllActions,a.panel)end if a.panel_add and not tolua.isnull(a.panel_add)then pcall(a.panel_add.stopAllActions,a.panel_add)end if a.label_des and not tolua.isnull(a.label_des)then pcall(a.label_des.stopAllActions,a.label_des)end g.numberUtil:killAllMotions()a:playFcTip()if a._dialogLbl then pcall(a._dialogLbl.dispose,a._dialogLbl)a._dialogLbl=nil end if a.armature and a.armature.class_name=="LihuiSprite"then pcall(a.armature.dispose,a.armature)
end a.armature=nil a.heroInfo=nil g.guideManager:unregister(a)end function playFcTip(a)a.FormationTipUtil:showFcTip()end function
getGuideName(a)return"HeroProgressOkPanel"end _B(_M,"guideProcess",556,"guideClear",108)end)_R(
"game/modules/heroFormation/component/HeroProgressUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"HeroProgressHeroSlot=_RM
"heroFormation.component.HeroProgressHeroSlot"HeroProxy=_RM"hero.HeroProxy"AttrCalculateUtil=_RM
"heroFormation.AttrCalculateUtil"_B(_M,"ctor",2200)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroDetail_progress")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_level1
=a.panel:getUIByName("Label_levelBefore")a.label_level2=a.panel:getUIByName("Label_levelAfter")a.label_name1=a.panel:getUIByName(
"Label_name1")a.label_num1=a.panel:getUIByName("Label_num1")a.label_name2=a.panel:getUIByName("Label_name2")a.label_num2
=a.panel:getUIByName("Label_num2")a.label_name3=a.panel:getUIByName("Label_name3")a.label_num3=a.panel:getUIByName(
"Label_num3")a.label_des=a.panel:getUIByName("Label_full")a.image_gift=a.panel:getUIByName("Image_giftUnlock")a.label_cost
=a.panel:getUIByName("Label_wasteValue")a.label_waste=a.panel:getUIByName("Label_waste")a.image_silver=a.panel:getUIByName(
"Image_silver")a.panel_attr_after=a.panel:getUIByName("Panel_attr_after")a.label_waste_x,a.label_waste_y=a.label_waste:getPosition()
a.image_plus1=a.panel:getUIByName("Image_plus1")a.image_plus2=a.panel:getUIByName("Image_plus2")a.image_plus3=a.panel:getUIByName(
"Image_plus3")a.label_name1:setText(" ")a.label_name2:setText(" ")a.label_name3:setText(" ")a.label_num1:setText(" ")a.label_num2:setText(
" ")a.label_num3:setText(" ")g.util.addLabelStrokeHex(a.label_waste,"5c3320")g.util.addLabelStrokeHex(a.label_cost,
"5c3320")for b=1,4 do a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))a[
string.format("label_attr%s",b)]=a.panel:getUIByName(string.format("Label_attr%s",b))a[string.format("label_attrAdd%s",b)]
=a.panel:getUIByName(string.format("Label_attrAdd%s",b))end a:initSlot()a.button_progress=a.panel:getUIByName(
"Button_progress")if a.button_progress and a.button_progress.clone then local qb=a.button_progress:clone()local px,py=a.button_progress:getPosition()a.button_progress:setPosition(ccp(px-95,py))qb:setName("Button_quickProgress")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickProgress()end end)a.button_progress:getParent():addChild(qb,10)a.btn_quickProgress=qb end a.panel_herogift=a.panel:getUIByName("Panel_herogift")a.label_herogift=a.panel:getUIByName(
"Label_herogift")end function createEventTable(a)local b={}b["Button_progress"]=function()g.guideManager:nextStep(a._guideDto);
a:onButtonProgress()end b["Image_frame1"]=function()a:onTouchSlot1()end b["Image_frame2"]=function()a:onTouchSlot2()end
b["Image_frame3"]=function()a:onTouchSlot3()end return b end function createTabSound(a)local b={}b["Button_progress"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_frame1"]=58 b["Image_frame2"]=58 b["Image_frame3"]=58 return b end _B(_M,"regNote",1430,"removeNote",841,
"onBagChange",8423,"updateGift",7944,"onTouchSlot1",4991,"onTouchSlot2",6499,"onTouchSlot3",7366)function showProgressOk(
a)g.moduleManager.open(g.panelNameConst.heroProgressOk,a.heroInfo)end function onQuickProgress(a)if a._quickProg then return end if not a.heroInfo then return end a._quickProg=true a._quickProgSteps=0 local function done()local n=a._quickProgSteps or 0 a._quickProg=false if not tolua.isnull(a.panel)then a:updateValue()end if n>0 then if a.heroDetailPanel and a.heroDetailPanel.onProgressOk then a.heroDetailPanel:onProgressOk()end g.alertSuspend:showAlert("Đã tiến cấp nhanh +"..n.." bậc!")end end local function step()if tolua.isnull(a.panel)or not a.heroInfo or a._quickProgSteps>=50 then done()return end local tip=(a._quickProgSteps==0)if a.proxy:isHeroCanProgress(a.heroInfo,tip)==false then done()return end local pr=a.progress_record if not pr then done()return end local cost=pr["progress_copper_cost"]or 0 a.proxy:sendEvolveRequest(a.heroInfo,pr["progress_new_hero_id"],cost,function()a._quickProgSteps=(a._quickProgSteps or 0)+1 if not tolua.isnull(a.panel)then a:updateValue()end step()end,nil)end step()end _B(_M,"onButtonProgress",7081,"update",705)
function setHeroInfo(a,b)a.heroInfo=b a:updateValue()end _B(_M,"updateValue",5206)function updateValue_normal(a)local b=
a.heroInfo local c=b:getProgressId()a.progress_record=g.databaseManager.heroProgressReader:getRowById(c)a.isProtagonist=
b.isProtagonist if(b.level<a.progress_record["require_hero_lv"])then a.label_des:setVisible(true)a.label_des:setText(
string.format(lang("heroFormation_14"),a.progress_record["require_hero_lv"]))a.label_des:setColor(ccc3(0xdc,0x37,0x37))
elseif a.progress_record["require_red_upgrade_level"]and(b["quality"]<6 or(b["upgrade_level"]<a.progress_record[
"require_red_upgrade_level"]))then a.label_des:setVisible(true)a.label_des:setText(string.format(lang("translate_1424"),
a.progress_record["require_red_upgrade_level"]))a.label_des:setColor(ccc3(0xdc,0x37,0x37))elseif a.progress_record[
"require_gold_rank"]and(b["gold_rank"]<a.progress_record["require_gold_rank"])then a.label_des:setVisible(true)a.label_des:setText(
string.format(lang("translate_2182"),a.progress_record["require_gold_rank"]))a.label_des:setColor(ccc3(0xdc,0x37,0x37))
elseif a.progress_record["require_awake_rank"]and(b["awake_rank"]<a.progress_record["require_awake_rank"])then a.label_des:setVisible(
true)a.label_des:setText(string.format(lang("translate_2183"),a.progress_record["require_awake_rank"]))a.label_des:setColor(
ccc3(0xdc,0x37,0x37))else a.label_des:setVisible(false)end local d,e=a.progress_record["progress_item_cost"][1][1],a.progress_record[
"progress_item_cost"][1][2]local f=a.progress_record["progress_hero_cost"][1]a["slot_1"]:addContent(d)a.label_name1:setText(
" ")local h=g.mainData.bagData:getNumByTempId(d)a.label_num1:setText(string.format("%s/%s",h,e))local i=h<e a.image_plus1:setVisible(
i)a["slot_1"]:setIconOpacity(i)if(i)then a.label_num1:setColor(ccc3(0xdc,0x37,0x37))else a.label_num1:setColor(ccc3(0xce,
0xba,0xad))end if(f)then a["slot_2"]._ui:setVisible(true)a["slot_2"]:addContent(f[1])a.label_name2:setText(" ")local j=g.mainData.herosData:getProgressHeroNum(
f[1])a.label_num2:setText(string.format("%s/%s",j,f[2]))local k=j<f[2]a.image_plus2:setVisible(k)a.label_num2:setVisible(
true)a["slot_2"]:setIconOpacity(k)a["slot_2"]._ui:setVisible(true)if(k)then a.label_num2:setColor(ccc3(0xdc,0x37,0x37))
else a.label_num2:setColor(ccc3(0xce,0xba,0xad))end else a["slot_2"]._ui:setVisible(false)a.image_plus2:setVisible(false)
a.label_num2:setVisible(false)end if(a.isProtagonist and a.progress_record["progress_item_cost"][2])then local l,m=a.progress_record[
"progress_item_cost"][2][1],a.progress_record["progress_item_cost"][2][2]a["slot_3"]._ui:setVisible(true)a.image_plus3:setVisible(
true)a.label_num3:setVisible(true)a["slot_3"]:addContent(l)a.label_name3:setText(" ")local n=g.mainData.bagData:getNumByTempId(
l)a.label_num3:setText(string.format("%s/%s",n,m))local o=n<m a.image_plus3:setVisible(o)a["slot_3"]:setIconOpacity(o)if(
o)then a.label_num3:setColor(ccc3(0xdc,0x37,0x37))else a.label_num3:setColor(ccc3(0xce,0xba,0xad))end elseif a.progress_record[
"progress_new_item_id"]and#a.progress_record["progress_new_item_id"]>0 then local p,q=a.progress_record[
"progress_new_item_id"][1][1],a.progress_record["progress_new_item_id"][1][2]a["slot_3"]._ui:setVisible(true)a.image_plus3:setVisible(
true)a.label_num3:setVisible(true)a["slot_3"]:addContent(p)a.label_name3:setText(" ")local r=g.mainData.bagData:getNumByTempId(
p)a.label_num3:setText(string.format("%s/%s",r,q))local s=r<q a.image_plus3:setVisible(s)a["slot_3"]:setIconOpacity(s)if(
s)then a.label_num3:setColor(ccc3(0xdc,0x37,0x37))else a.label_num3:setColor(ccc3(0xce,0xba,0xad))end else a["slot_3"]._ui:setVisible(
false)a.image_plus3:setVisible(false)a.label_num3:setVisible(false)end a.label_level1:setText(b["evolve_level"])a.label_level2:setText(
b["evolve_level"]+1)local t=b:getShowBaseAttr()local u=nil if(a.progress_record["progress_new_hero_id"])then u=g.databaseManager.heroReader:getRowById(
a.progress_record["progress_new_hero_id"])end for v=1,4 do local w=a[string.format("label_attrName%s",v)]local x=a[
string.format("label_attr%s",v)]local y=a[string.format("label_attrAdd%s",v)]local z=t[v]local A=g.databaseManager.affixReader:getName(
z)local B=AttrCalculateUtil:getAttr(b,z)local C=0 if(u)then C=b:getAttr_newHero(z,u)else C=B+(b["record"][
"progress_attrs_map"][z]or 0)end w:setText(A)x:setText(B)y:setText(C)end a:updateCopper(a.progress_record[
"progress_copper_cost"]or 0)end _B(_M,"updateCopper",6665,"updateValue_max",7682,"initSlot",7000,"checkHeroAvailable",
102,"dispose",2543,"regGuide",634)function getGuideName(a)return"HeroProgressUIAdapter"end _B(_M,"guideProcess",7538,
"guideClear",108)end)_R("game/modules/heroFormation/component/HeroSlot",function(...)module(...,_SM
"heroUnion.component.HeroSlot",_PS)BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"function setIndex(a,b)a.index=b a.openLevel=a:_getOpenLevel(
b)if(a:isOpen()==false)then a:_addLock()else a:_addIconPlus()end end function _getOpenLevel(a,b)return g.mainData.userdata.hero_position_map[
b]end function _addLock(a)a.lock=HeroSlotLock:new()a.lock:setOpenLevel(a.openLevel)a._ui:addChild(a.lock)end function
_createIcon(a,b)local c=BaseHeroIcon:new()c:setHeroInfo(b,100)return c end end)_R(
"game/modules/heroFormation/component/HeroSoulJadeSlot",function(...)module(...,seeall("lib.Class"),_PS)UIEffectUtil=_RU
"UIEffectUtil"SoulJadeItemIcon=_RS"itemIcon.SoulJadeItemIcon"_B(_M,"ctor",950,"regUi",3421,"showUiPoint",1596,"update",
5373,"updateToRed",1789)function _createIcon(a,b)local c=80 local d=SoulJadeItemIcon:new()d:setItemInfo(b,c)d.iconQuality:setVisible(
false)UIEffectUtil:playArmature("jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)a:addLabelName(d,b)return d end _B(_M,
"addItem",4783,"addLabelName",7143,"removeItem",3598,"getUI",75)end)_R(
"game/modules/heroFormation/component/HeroSoulJadeSlotGroup",function(...)module(...,seeall"lib.Class",_PS)FormationUtil
=_RM"heroFormation.FormationUtil"HunYuSlot=_RM"heroFormation.component.HeroSoulJadeSlot"SoulStoneItem=_RS
"item.SoulStoneItem"ItemFactory=_RS("item.ItemFactory"):ins()SLOT_NUM=1 _B(_M,"ctor",983,"dispose",990,"regNote",6938,
"removeNote",6187,"onHeroOnOK",4220,"update",826,"onBagChange",7633,"onAddItem",4723,"onRemoveItem",2309,
"onTransferItem",703,"regSlot",7400,"createSlot",5723,"createEventTable",4707,"createTabSound",3940,"checkSlots",1473,
"checkSlot",5710,"setCurrentPosition",7215,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1854)
function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_213,true)==false then return
end local c=g.mainData.heroFormationData.position[a.currentPosition]if c==nil then return end local d=g.mainData.heroFormationData:getSoulJadeInfo(
a.currentPosition)local e=d:getItem(b)if e then g.moduleManager.open(g.panelNameConst.soulJadeMainPanel,{item=e,type=1})
else local f,h=FormationUtil:getToFitSoulJade(a.currentPosition,b)if#f>0 or#h>0 then local i={}i.formationPos=a.currentPosition
i.pos=b i.bagItems=f i.heroItems=h g.moduleManager.open(g.panelNameConst.soulJadeSelectPanel,i)else local j=g.databaseManager.currentConfigReader:getConfig().hunyu_guide[
b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j})end end end function checkShowSlot(a,b)local
c=a.jsonUI:getUIByName"Image_hunyu_slot1"local d=g.mainData.heroFormationData.position[a.currentPosition]if not d then c:setVisible(
false)return end local e=g.mainData.herosData:getHeroInfo(d)if e then local f=require
"game.modules.heroSoulJade.SoulStoneProxy":ins():checkCanAddSoulStone(e.htid)or false if not f then a:slotRemoveItem()
end c:setVisible(f)else c:setVisible(false)end end end)_R("game/modules/heroFormation/component/HeroSoulStoneSlot",
function(...)module(...,seeall("lib.Class"),_PS)UIEffectUtil=_RU"UIEffectUtil"SoulStoneItemIcon=_RS
"itemIcon.SoulStoneItemIcon"_B(_M,"ctor",950,"regUi",3421,"showUiPoint",1596,"update",5373,"updateToRed",1789)function
_createIcon(a,b)local c=80 local d=SoulStoneItemIcon:new()d:setItemInfo(b,c)d.iconQuality:setVisible(false)UIEffectUtil:playArmature(
"jinnangjiemiantongyongTX",nil,ccp(40,40),0,d)a:addLabelName(d,b)return d end _B(_M,"addItem",4783,"addLabelName",7143,
"removeItem",3598,"getUI",75)end)_R("game/modules/heroFormation/component/HeroSoulStoneSlotGroup",function(...)module(
...,seeall"lib.Class",_PS)FormationUtil=_RM"heroFormation.FormationUtil"HunShiSlot=_RM
"heroFormation.component.HeroSoulStoneSlot"SoulStoneItem=_RS"item.SoulStoneItem"ItemFactory=_RS("item.ItemFactory"):ins()
SLOT_NUM=1 _B(_M,"ctor",983,"dispose",990,"regNote",6937,"removeNote",6186,"onHeroOnOK",4220,"update",826,"onBagChange",
7633,"onAddItem",4723,"onRemoveItem",2309,"onTransferItem",703,"regSlot",7399,"createSlot",5722,"createEventTable",4706,
"createTabSound",3939,"checkSlots",1473,"checkSlot",5711,"setCurrentPosition",7216,"slotClear",3067,"getSlot",1520,
"slotAddItem",2326,"slotRemoveItem",1854)function onTouchSlot(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_213,
true)==false then return end local c=g.mainData.heroFormationData.position[a.currentPosition]if c==nil then return end
local d=g.mainData.heroFormationData:getSoulStoneInfo(a.currentPosition)local e=d:getItem(b)if e then g.moduleManager.open(
g.panelNameConst.soulStoneMainPanel,{item=e,type=1})else local f,h=FormationUtil:getToFitSoulStone(a.currentPosition,b)
if#f>0 or#h>0 then local i={}i.formationPos=a.currentPosition i.pos=b i.bagItems=f i.heroItems=h g.moduleManager.open(g.panelNameConst.soulStoneSelectPanel,
i)else local j=g.databaseManager.currentConfigReader:getConfig().hunshi_guide[b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=j})end end end function checkShowSlot(a,b)local c=a.jsonUI:getUIByName"Image_hunshi_slot1"local d=g.mainData.heroFormationData.position[
a.currentPosition]if not d then c:setVisible(false)return end local e=g.mainData.herosData:getHeroInfo(d)if e then local
f=require"game.modules.heroSoulStone.SoulStoneProxy":ins():checkCanAddSoulStone(e.htid)or false if not f then a:slotRemoveItem()
end c:setVisible(f)else c:setVisible(false)end end end)_R("game/modules/heroFormation/component/HeroSpiritSlot",function(
...)module(...,seeall("lib.Class"),_PS)UIEffectUtil=_RU"UIEffectUtil"HeroSpiritSlotLock=_RM
"heroFormation.component.HeroSpiritSlotLock"SpiritItemWithNameIcon=_RS"itemIcon.SpiritItemWithNameIcon"_B(_M,"ctor",1618)
function initLayout(a)a.view=g.baseJsonUI:new("UI_heroFormation_hero_spiritItem")local b=a.view:getUIByName(
"Image_spirit")local c=a.view:getUIByName("Image_spirit_red")a:regUi(b,c)a:regLabelLevel(a.view:getUIByName(
"Label_lv_spirit"))a.view:addEvent(a:createEventTable())a.view:addTouchBeginSoundMap(a:createTabSound())end function
createEventTable(a)local b={}b["Image_spirit"]=function()a.onTouchSlotCallback()end return b end function createTabSound(
a)local b={}b["Image_spirit"]=57 return b end _B(_M,"regUi",3127)function regLabelLevel(a,b)a._label_level=b end _B(_M,
"regUiArrow",570,"showUiPoint",934)function update(a)if(a._icon)then a._label_level:setText(a.item["reinforce_level"])if(
a.item["progress_level"]>0)then a._icon.lbName:setText(string.format("%s+%s",a.item["dbItem"]["name"],a.item[
"progress_level"]))end end end function _createIcon(a,b)local c=SpiritItemWithNameIcon:new()c:setItemInfo(b,130)c.lbName:setPositionY(
c.lbName:getPositionY()-10)if(b["progress_level"]>0)then c.lbName:setText(string.format("%s+%s",b["dbItem"]["name"],b[
"progress_level"]))end return c end function addItem(a,b)a.item=b a:removeItem()a._icon=a:_createIcon(b)a._ui:addChild(a._icon)
a._label_level:setText(b["reinforce_level"])a:setImageDesVisible(false)end _B(_M,"removeItem",4178,"setImageDesVisible",
2173,"getUI",75)function _addLock(a)a.lock=HeroSpiritSlotLock:new()a.lock:setOpenLevel(a.openLevel)a._ui:addChild(a.lock)
end function setIndex(a,b)a.index=b a.openLevel=g.mainData.userdata.hero_spirit_map[b]if(a:isOpen()==false)then a:_addLock()
else a:_addImageDes()end end _B(_M,"_addImageDes",7418,"_addIconPlus",3214)function _creatIconPlus(a)local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))b:setPosition(ccp(40,40))b:loadTexture("jsonUI/publicSource/icon/public_icon_plus.png")return
b end _B(_M,"isOpen",1222)end)_R("game/modules/heroFormation/component/HeroSpiritSlotGroup",function(...)module(...,
seeall"lib.Class",_PS)SLOT_NUM=6 HeroConst=_RC"HeroConst"FormationUtil=_RM"heroFormation.FormationUtil"UIEffectUtil=
require"ui.UIEffectUtil"HeroSpiritSlot=_RM"heroFormation.component.HeroSpiritSlot"_B(_M,"regNote",7205,"removeNote",6495,
"onToRedOk",4724,"onAdvanceOk",824,"onBagChange",7172,"onHeroOnOK",4220,"update",804,"updateSlot",3311,"onAddSpirit",
6123,"onRemoveSpirit",2308)function onTransferSpirit(a,b)a:onAddSpirit(b)end _B(_M,"ctor",2702,"dispose",991,"regSlot",
7088,"createEventTable",4709,"createTabSound",3942,"checkSlots",3602,"checkSlot",5941,"setCurrentPosition",7037,
"slotClear",3067,"getSlot",1521,"slotAddItem",2326,"slotRemoveItem",1853)function onTouchSlot(a,b)a:_nextGuideStep()
local c=a:getSlot(b)if c:isOpen()==false then return end local d=g.mainData.heroFormationData.position[a.currentPosition]
if d==nil then g.alertSuspend:showAlert(lang"hero_formation_alert_1")return end local e=g.mainData.heroFormationData:getSpiritInfo(
a.currentPosition)local f=g.mainData.heroFormationData:getSpiritInfo(a.currentPosition):getItem(b)if f then g.moduleManager.open(
g.panelNameConst.spiritMainPanel,{item=f,type=1})else local h,i=FormationUtil:getToFitSpirits(a.currentPosition,b)if#h>0
or#i>0 then local j={}j.formationPos=a.currentPosition j.spiritPos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst.spiritSelect,
j)else local k=g.databaseManager.currentConfigReader:getConfig().spirit_guide[b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=k})end end end _B(_M,"setHeroInfo",5128,"_nextGuideStep",1772,"regNextStep",561)end)_R(
"game/modules/heroFormation/component/HeroSpiritSlotLock",function(...)module(...,_SU"BaseUI",_PS)function ctor(a,b)
super.ctor(a,b)local c=g.baseJsonUI:new("UI_heroFormation_spiritLock")a:addChild(c)a.label_des=c:getUIByName(
"Label_level")end function setOpenLevel(a,b)a.label_des:setText(string.format(lang("heroFormation_16"),b))end _B(_M,
"createInstance",239)end)_R("game/modules/heroFormation/component/HeroStarAttrPanel",function(...)module(...,_SU
"BasePanel",_PS)HeroStarGift=_RM"heroFormation.component.attr.HeroStarGift"HeroStarAttr=_RM
"heroFormation.component.attr.HeroStarAttr"HeroAngrySkill=_RM"heroFormation.component.attr.HeroAngrySkill"function
dispose(a)a._hero_info=nil a._list_items=nil if a._list_view then a._list_view:removeAllItems()end super.dispose(a)end
function ctor(a,b,c)super.ctor(a)a._hero_info=c a:dataReady()end function dataReady(a)a:initLayout()a:panelReady()a:setOutSideClose(
true)a:updateListView()end function initLayout(a)a._panel=g.baseJsonUI:new("UI_heroDetail_preview")a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())a._list_view=a._panel:getUIByName("ListView_attr")a:addWidget(a._panel)
end function updateListView(a)if a._list_view then a._list_view:removeAllItems()end if not a._hero_info then return end
local b=HeroStarAttr:new()b:setHeroInfo(a._hero_info)a._list_view:pushBackCustomItem(b)local c=HeroAngrySkill:new()c:setHeroInfo(
a._hero_info)a._list_view:pushBackCustomItem(c)a._list_items={}table.insert(a._list_items,b)table.insert(a._list_items,c)
local d=a._hero_info.record.hero_destiny_gift if d and#d>0 then local e=HeroStarGift:new()e:setHeroInfo(a._hero_info)a._list_view:pushBackCustomItem(
e)table.insert(a._list_items,e)end end _B(_M,"closeHandler",2,"createEventTable",533,"createTabSound",533)function
getName(a)return g.panelNameConst.heroStarAttrPanel end end)_R(
"game/modules/heroFormation/component/HeroStarUpUIAdapter",function(...)module(...,seeall("lib.Class"),_PS)HeroProxy=_RM
"hero.HeroProxy"BaseSkillIcon=_RS"icon.BaseSkillIcon"FormationTipUtil=_RM"heroFormation.FormationTipUtil"HeroStarAttr=
_RM"heroFormation.component.attr.HeroStarAttr"UIEffectUtil=_RU"UIEffectUtil"BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function dispose(a)a._hero_info=nil a._proxy=nil a._hero_destiny_data=nil a._cur_star_id=nil a._cur_star_level=nil a._is_draw
=nil a._cur_star_pos=nil a._lst_star_info=nil a._skill_id=nil a._list_items=nil a._all_up_level=nil a._all_add_att=nil a._all_add_basis_att
=nil a._is_play_effect=nil a._cur_click_tag=nil a:clearHeadData()a:removeEffectPath()a:removeNewAddLayout()a:removeNote()
if a._attr_item then a._attr_item:removeFromParentAndCleanup(true)end a._attr_item=nil a.panel:removeFromParentAndCleanup(
true)super.dispose(a)end function removeEffectPath(a)g.assetManager:removeRes("heroStar/zhanxingTX_bomb")g.assetManager:removeRes(
"heroStar/tishidianliang")g.assetManager:removeRes("heroStar/zhanxingTX_baihu")g.assetManager:removeRes(
"heroStar/zhanxingTX_qinglong")g.assetManager:removeRes("heroStar/zhanxingTX_xuanwu")g.assetManager:removeRes(
"heroStar/zhanxingTX_zhuque")end function removeAttsLabel(a)if a._atts_label then for b,c in pairs(a._atts_label)do c:removeFromParentAndCleanup(
true)end end a._atts_label={}end function removeNewAddLayout(a)if a._open_effect then a._open_effect:removeFromParentAndCleanup(
true)end a._open_effect=nil if a._lb_star_max_att then a._lb_star_max_att:removeFromParentAndCleanup(true)end a._lb_star_max_att
=nil a:removeAttsLabel()end _B(_M,"clearHeadData",3975,"regNote",1429,"removeNote",841)function ctor(a)super.ctor(a)a._proxy
=a.HeroProxy:ins()a._cur_click_tag=0 a:initLayout()a:loadEffectPath()a:regNote()end function loadEffectPath(a)g.assetManager:loadRes(
"heroStar/zhanxingTX_bomb")g.assetManager:loadRes("heroStar/tishidianliang")g.assetManager:loadRes(
"heroStar/zhanxingTX_baihu")g.assetManager:loadRes("heroStar/zhanxingTX_qinglong")g.assetManager:loadRes(
"heroStar/zhanxingTX_xuanwu")g.assetManager:loadRes("heroStar/zhanxingTX_zhuque")end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroDetail_star")a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a._img_bg=a.panel:getUIByName(
"Image_bg")a._lb_level_name=a.panel:getUIByName("Label_lv")a._lb_cost=a.panel:getUIByName("Label_wasteValue")g.util.addLabelStroke(
a._lb_cost)a._btn_strength=a.panel:getUIByName("Button_stengthen")a._lb_hero_name=a.panel:getUIByName("Label_hero_name")
a._panel_head=a.panel:getUIByName("Panel_touxiang")a._lb_rate_name=a.panel:getUIByName("Label_gailv")a._lb_rate_name:setText(
lang("hero_star_light_rate")..":")a._lb_rate=a.panel:getUIByName("Label_pro")a.image_waiting=a.panel:getUIByName(
"Image_waiting")a.image_waiting:setVisible(false)a.image_bg2=a.panel:getUIByName("Image_bg2")a.image_bg2:setTouchEnabled(
true)end _B(_M,"update",705)function setHeroInfo(a,b)a.panel:stopAllActions()a._hero_info=b a._is_draw=nil a._lst_star_info
=nil a._all_up_level=0 a._cur_click_tag=0 a._all_add_att=nil a._all_add_basis_att=nil a._list_items=nil a._is_play_effect
=nil if a._list_view then a._list_view:removeAllItems()end a:cacluteCurStarPos()a:updateStarLayout()a:updateHeadView()a:updateAddAttrView()
a:hideWaiting()end function cacluteCurStarPos(a)a._cur_star_id=nil a._cur_star_level=nil if not a._hero_info then return
end local b=a._hero_info["record"]["hero_destiny_ids"]a._hero_destiny_data=g.databaseManager.heroDestintyReader:getHeroDestinyDataByIds(
b)if not a._hero_destiny_data then return end local c=a._hero_info["star_pos"]or 0 c=c+1 local d=a._hero_info[
"star_level"]or 0 for e,f in ipairs(a._hero_destiny_data)do local h=f["id"]if c==e then a._cur_star_id=h a._cur_star_level
=d a._cur_star_pos=c break end end end function updateStarLayout(a)a:updateLayout()a:updateCostLabel()a:updateAddAttrView()
end function updateLayout(a)local b=a._hero_info["hero_star_level"]or 0 if not a._cur_star_pos then return end a:removeNewAddLayout()
local c=a._hero_info.starInfo if not a._lst_star_info then a._lst_star_info=c end a._lb_level_name:setText(string.format(
lang("hero_star_level"),a._cur_star_level,a._cur_star_pos-1))local d=a._hero_info.record.career local e=string.format(
"%s%s%d.png",g.resPathConst.UiSource,"heroDetail/heroDetail_starBg",d)a._img_bg:loadTexture(e)local f=nil local h=nil
local i=a.panel:getUIByName("Image_bg2")for j,k in ipairs(a._hero_destiny_data)do local l=k["id"]local m=k["name"]local
n=a.panel:getUIByName("Image_star"..j)local o=a.panel:getUIByName("Image_staron"..j)if a._cur_star_pos>j then o:setVisible(
true)else o:setVisible(false)end if not a._is_draw then n:setZOrder(2)f=ccp(n:getPosition())if h then local p=CCDrawNode:create()
p:drawSegment(f,h,1,ccc4f(0xa1,0x69,0x15,1))i:addNode(p)end h=f end end local q=g.databaseManager.heroDestintyReader:getRowById(
a._cur_star_id)local r=CCSize(0,30)local s=ccp(0,110)local t=2 local u=a.panel:getUIByName("Image_attr")u:setVisible(
true)if g.heroConst.HERO_STAR_MAX==a._cur_star_pos then local v=q["grow_basis_attrs"]local w=#v local x=""for y,z in
pairs(v)do local A=string.format("%s",g.databaseManager.affixReader:getName(z[1]))local B=g.databaseManager.affixReader:getShowValue(
z[1],z[2])x=string.format("+%s%%",B*100/10000)break end a.panel:getUIByName("Label_attr"):setText(lang("base_attr"))a.panel:getUIByName(
"Label_attr_num"):setText(x)else local C=c:getLevelUpAddAttrsByPos(a._cur_star_pos)if C then local D=a.panel:getUIByName(
"Label_attr")local E=a.panel:getUIByName("Label_attr_num")for F,G in pairs(C)do local H=G[1]local I=G[2]local J=string.format(
"%s",g.databaseManager.affixReader:getName(H))local K=g.databaseManager.affixReader:getShowValue(H,I)local L=string.format(
"+%s",K)D:setText(J)E:setText(L)end end end local M=a.panel:getUIByName("Image_attr")local N=a.panel:getUIByName(
"Image_star"..a._cur_star_pos)img_attr_pos=ccp(N:getPosition())img_attr_pos.y=img_attr_pos.y+M:getSize().height*0.5+M:getSize().height
*0.5+10 M:setPosition(img_attr_pos)a._is_draw=true local O=a.panel:getUIByName(string.format("Image_star%d",a._cur_star_pos))
a._open_effect=CCArmature:create("tishidianliang")O:addNode(a._open_effect)local P=a._open_effect:getAnimation()P:setSpeedScale(
0.5)P:playWithIndex(0,-1,-1,1)end function updateCostLabel(a)local b=false local c=a._proxy:getStarUpCost(a._cur_star_id,
a._cur_star_level)local d=g.databaseManager.levelLimitReader:getConfig()local e=a._hero_info["record"][
"hero_destiny_lv_limit"]or a.config["hero_destiny_lv_factor"][3]if a._cur_star_level>=e then b=true end local f=ccc3(
0xFF,0xF8,0xD0)if b then a._lb_cost:setText("0")a._lb_rate:setText("")a._lb_rate_name:setText("")else a._btn_strength:setTouchEnabled(
true)local h=tonumber(c[1][2])local i=tonumber(c[1][3])local j=string.format("%d",i)a._lb_cost:setText(j)local k=g.mainData.bagData:getNumByTempId(
h)if i>k then f=ccc3(0xdc,0x37,0x37)end local l=g.databaseManager.levelUpProbabilityReader:getRateByIdAndLevel(a._cur_star_id,
a._cur_star_level)if l then l=string.format("%s%%",l*100/10000)a._lb_rate:setText(l)a._lb_rate_name:setText(lang(
"hero_star_light_rate")..":")end end a._lb_cost:setColor(f)end function updateAddAttrView(a)if not a._attr_item then a._attr_item
=a.HeroStarAttr:new()local b=a.panel:getUIByName("Panel_zonglan")b:addChild(a._attr_item)end a._attr_item:setHeroInfo(a._hero_info)
end function updateHeadView(a)a:removeHeadImage()if a._hero_info.isProtagonist then a._lb_hero_name:setText(g.mainData.userdata.uname)
a:setHeadImage()else a._lb_hero_name:setText(a._hero_info["record"]["name"])a._img_head=a.BaseHeroIcon:new()a._img_head:setHeroInfo(
a._hero_info,80)a._panel_head:addChild(a._img_head)end local b=ccc3(g.qualityColourConst.getColourByQualityId(a._hero_info:getQuality()))
a._lb_hero_name:setColor(b)end function bagUpdate(a)a:updateCostLabel()end function playAttrTipEffect(a,b,c)if not a.heroDetailPanel
then return end local d=a._all_up_level local e=nil if a._all_add_att then e={}for f,h in pairs(a._all_add_att)do e[f]=h
end end local i=nil if a._all_add_basis_att then i={}for j,k in pairs(a._all_add_basis_att)do i[j]=k end end local l=
function()a.FormationTipUtil:showFcTip()a:removeHavePlayedAllAdd(d,e)a:removeHavePlayedAllAdd(0,i,true)if c then c()end
end local m=a:getShowTipData(e,i)local n=nil if b and b>0 then local o=string.format(lang("heroFormation_17"),b)n={{[
"type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=o,["color"]=name_color,["fontSize"]=28,["isStroke"]=true}}end a.heroDetailPanel:playStarUpEffect(
d,m,l,n)end function onStarLevelUpOk(a,b,c)if not a._cur_star_pos then return end local d=b["add_ji"]or 1 local e=b[
"fail_times"]a._is_play_effect=true local f=a._lst_star_info:getNextGift()local h=a._hero_info.starInfo a._lst_star_info
=h if a._open_effect then a._open_effect:removeFromParentAndCleanup(true)end a._open_effect=nil local i=a._cur_star_pos
a:cacluteCurStarPos()local j=0 if(c)then j=c a._all_up_level=c end local k=i local l=a._hero_info local m=nil local n=
function()if m then return end a:playAttrTipEffect(e,function()a._is_play_effect=nil end)a:updateStarLayout()m=nil end
local o=a.panel:getUIByName("Image_attr")o:setVisible(false)local p=nil p=function()if l["hid"]~=a._hero_info["hid"]then
a:updateStarLayout()return end local b=function()j=j+1 if d>j then if not m then local b=a.panel:getUIByName(
"Image_staron"..k)b:setVisible(true)end k=k+1 if k>g.heroConst.HERO_STAR_MAX then for c=1,g.heroConst.HERO_STAR_MAX do
local e=a.panel:getUIByName("Image_staron"..c)e:setVisible(false)end k=1 end p()end end local c=a.panel:getUIByName(
string.format("Image_star%d",k))if d>1 then local e=CCArmature:create("zhanxingTX_bomb")c:addNode(e)local f=e:getAnimation()
f:setSpeedScale(3.5)f:playWithIndex(0)f:setMovementEventCallFunc(function(a,b,c)if 1==b then e:removeFromParentAndCleanup(
true)end end)AudioEngine.playEffectByID(g.soundConst.SOUND_TX_HERO_STAR_TEN)else AudioEngine.playEffectByID(g.soundConst.SOUND_TX_HERO_STAR)
UIEffectUtil:playArmatureOnce("zhanxingTX_bomb",nil,ccp(0,0),0,c,1)end g.util:performWithDelay(a.panel,b,0.18)if k==g.heroConst.HERO_STAR_MAX
then AudioEngine.playEffectByID(g.soundConst.SOUND_TX_HERO_STAR_SKILL)local i,o=a:getCareerEffectName()UIEffectUtil:playArmatureOnce(
i,o,ccp(0,0),0,a._img_bg,1)local q={}q["is_percent"]=true q["attr"]=h:getLevelUpAddBasisAttrsByPos(k)a:calclulateAllAdd(
1,q)else local r=h:getLevelUpAddAttrsByPos(k)a:calclulateAllAdd(1,r)end if d-j==1 then n()end end p()end function
calclulateAllAdd(a,b,c)if not b or not c then return end if not a._all_up_level then a._all_up_level=1 else a._all_up_level
=a._all_up_level+b end local d=c["is_percent"]local e=c local f=nil if d then a._all_add_basis_att=a._all_add_basis_att
or{}f=a._all_add_basis_att e=c["attr"]else a._all_add_att=a._all_add_att or{}f=a._all_add_att end for g,h in pairs(e)do
local i=h[1]local j=h[2]if not f[i]then f[i]={}f[i][1]=i f[i][2]=j else f[i][2]=f[i][2]+j end end end function
removeHavePlayedAllAdd(a,b,c,d)if a._all_up_level and b then a._all_up_level=math.max(0,a._all_up_level-b)end local e=
nil if d then e=a._all_add_basis_att else e=a._all_add_att end if not e or not c then return end for f,g in pairs(c)do
local h=g[1]local i=g[2]if e[h]then local j=math.max(e[h][2]-i,0)if j>0 then e[h][2]=j else e[h]=nil end end end end
function getShowTipData(a,b,c)if not b and not c then return end local d={}if c then for e,f in pairs(c)do local h={}
local i=g.databaseManager.affixReader:getAffixNameById(f[1])h["not_att"]=true h["des"]=string.format("%s + %s%%",i,f[2]*
100/10000)table.insert(d,h)end end if b then local j=#d local k=false if j>=2 then k=true end local l=1 for m,n in pairs(
b)do if k then local o={}o["not_att"]=true local p=g.databaseManager.affixReader:getAffixNameById(n[1])local q=g.databaseManager.affixReader:getShowValue(
n[1],n[2])local r=p.." + "..q local s=d[l]if s then r=string.format("%s   %s",r,s["des"])end o["des"]=r d[l]=o l=l+1
else local t={}t[1]=n[1]t[2]=n[2]table.insert(d,t)end end end return d end function setHeadImage(a)a:removeHeadImage()
local b=g.mainData.herosData:getMajorHeroInfo():getQuality()local c=g.mainData.userdata.dress_id local d=g.pid local e=g.mainData.userdata.utid
local f="note_ranklist_head_icon"a._note_head_icon=string.format("%s_%s_%s",f,d,e)if not hasNotification(a._note_head_icon,
a)then regNotification(a._note_head_icon,a.addHeadHandler,a)end a._img_head=g.userHeadManager:getUserHead(d,nil,80,80,e,
a._note_head_icon,b,c)a:addHeadImage()end _B(_M,"addHeadHandler",1495)function addHeadImage(a)if a._img_head then a._img_head:ignoreAnchorPointForPosition(
false)a._img_head:setAnchorPoint(ccp(0,0))a._panel_head:addNode(a._img_head)end end _B(_M,"removeHeadImage",2230)
function strengthHandler(a)if a._is_play_effect then return end if a._hero_info and a._cur_star_id and a._cur_star_level
then a._proxy:sendStarLevelUpRequest(a._hero_info,a._cur_star_id,a._cur_star_level,function(b)a:onStarLevelUpOk(b)end)
end end function autoStrengthHandler(a)if a._is_play_effect then return end if a._hero_info and a._cur_star_id and a._cur_star_level
then a._proxy:sendAutoStarLevelUpRequest(a._hero_info,a._cur_star_id,a._cur_star_level,function(b)a:onStarLevelUpOk(b)
end)end end function onStrengthMax(a)if a._hero_info and a._cur_star_id and a._cur_star_level then a._proxy:sendStarlevelUpToMaxRequest(
a._hero_info,a._cur_star_id,a._cur_star_level,function(b)a:onStarLevelUpOk(b,(b["add_ji"]or 1)-1)end,function()a:playWaiting()
end,function()a:hideWaiting()end)end end function playWaiting(a)a.image_waiting:setVisible(true)end function hideWaiting(
a)a.image_waiting:setVisible(false)end function attrHandler(a)g.moduleManager.open(g.panelNameConst.heroStarAttrPanel,a._hero_info)
end function createEventTable(a)local b={}b["Button_stengthen"]=function()a:strengthHandler()end b["Button_stengthen10"]
=function()a:autoStrengthHandler()end b["Button_stengthenhighest"]=function()a:onStrengthMax()end return b end function
createTabSound(a)local b={}b["Button_stengthen"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_stengthen10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_stengthenhighest"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function checkHeroAvailable(a,b)return(b[
"record"]["hero_destiny_ids"]~=nil)end function getCareerEffectName(a)local b=a._hero_info.record.career if g.heroConst.career_baihu
==b then return"zhanxingTX_baihu","zhanxingTX_baihu_dongtai"elseif g.heroConst.career_zhuque==b then return
"zhanxingTX_zhuque","zhanxingTX_zhuque_dongtai"elseif g.heroConst.career_xuanwu==b then return"zhanxingTX_xuanwu",
"zhanxingTX_xuanwu_dongtai"elseif g.heroConst.career_qinglong==b then return"zhanxingTX_qinglong",
"zhanxingTX_qinglong_dongtai"end end end)_R("game/modules/heroFormation/component/HeroWashAttrItem",function(...)module(
...,_SU"BaseUI",_PS)_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroDetail_herowash_attr")a:addChild(
a.panel)a.label_name=a.panel:getUIByName("Label_name")a.label_value=a.panel:getUIByName("Label_value")a.label_star=a.panel:getUIByName(
"Label_star")end function setWashId(a,b)if(b)then local c=g.databaseManager.heroWashReader:getRowById(b)local d=ccc3(g.qualityColourConst.getColourByQualityId(
c["quality"]))a.label_name:setColor(d)a.label_star:setColor(d)a.label_value:setColor(d)a.label_name:setText(c["name"])a.label_star:setText(
c["star"])a.label_value:setText(string.format("+%s",a:getAttrValue(c)))else a.label_name:setText(" ")a.label_value:setText(
" ")a.label_star:setText(" ")end end _B(_M,"getAttrValue",6315,"createInstance",239)end)_R(
"game/modules/heroFormation/component/HeroWashAutoAlertPanel",function(...)module(...,_SU"BasePanel",_PS)HeroProxy=_RM
"hero.HeroProxy"function ctor(a,b,c)super.ctor(a)a.proxy=HeroProxy:ins()c=c or{}a.callback=c["callback"]a.cost_type=c[
"cost_type"]or 1 a:initLayout()a:setOutSideClose(true)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroDetail_autowash_des")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_choose=a.panel:getUIByName("Image_choose")a.image_choose:setVisible(false)a._lb_tips=a.panel:getUIByName(
"Label_tips3")local b=""if a.cost_type==1 then b=lang("ui_1903")else b=lang("translate_1190")end a._lb_tips:setText(b)
end _B(_M,"createEventTable",5222,"onImageBgChoose",3440,"onButtonUse",801,"createTabSound",533)function getName(a)
return g.panelNameConst.heroWashAutoAlertPanel end end)_R("game/modules/heroFormation/component/HeroWashAutoResultPanel",
function()return function(...)module(...,seeall("ui.BasePanel"),package.seeall)function ctor(self,options,args)super.ctor(
self)if not args then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self.ret=
args self:initLayout()self:setOutSideClose(true)end function initLayout(self)self.panel=g.baseJsonUI:new(
"UI_heroDetail_autowash_result")self:addWidget(self.panel)self.panel:getUIByName("Label_desc4"):setText(string.format(
lang("translate_1025"),self.ret["washNum"]))self.panel:getUIByName("Label_name"):setText(string.format(lang(
"translate_1025"),self.ret["washNum"]))local record=g.databaseManager.heroWashReader:getRowById(self.ret["lastWashId"])
self.panel:getUIByName("Label_star"):setText(record["star"])self.panel:getUIByName("Label_name"):setText(string.format(
"%s+%s",record["name"],self:getAttrValue(record)))local color=ccc3(g.qualityColourConst.getColourByQualityId(record[
"quality"]))self.panel:getUIByName("Label_star"):setColor(color)self.panel:getUIByName("Label_name"):setColor(color)for
i=1,2 do self["panel_cost"..i]=self.panel:getUIByName("Panel_cost"..i)self["label_cost"..i]=self.panel:getUIByName(
"Label_cost"..i)self["Image_cost"..i]=self.panel:getUIByName("Image_cost"..i)end self.panel_cost1:setVisible(false)self.panel_cost2:setVisible(
false)for index,info in pairs(self.ret["cost"])do self["panel_cost"..index]:setVisible(true)local type,id,num=info[1],
info[2],info[3]if(type==4)then local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(id)if type(
path)=="string"and path~=""then self["Image_cost"..index]:loadTexture(path)end self["label_cost"..index]:setText(num)
else self["Image_cost"..index]:loadTexture(g.priceIconFactory:getPriceIconPath(type))self["label_cost"..index]:setText(
num)end end end function getAttrValue(self,washData)if#washData["attr"]>0 then return g.databaseManager.affixReader:getShowValue(
washData["attr"][1][1],washData["attr"][1][2])end if#washData["per_attr"]>0 then return string.format("%s%%",washData[
"per_attr"][1][2]/100)end end function getName(self)return g.panelNameConst.heroWashAutoResultPanel end end end,true)_R(
"game/modules/heroFormation/component/HeroWashLuckyRewardTipsPanel",function(...)module(...,_SU"BasePanel",_PS)function
ctor(a,b,c)super.ctor(a,b)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end
return end a:_initLayout()local d=string.format(lang("translate_2818"),c.lucky,c.star[1],c.star[2])a._tips:setText(d)a._sureCb
=c.cb a._isCanSure=c.available if not a._isCanSure then a._btnGet:setTouchEnabled(false)g.util:shader(a._btnGet,1,true)
end a:setOutSideClose(true)end function _initLayout(a)a._layout=g.baseJsonUI:new(
"UI_heroDetail_herowash_luckyReward_tips")a:addWidget(a._layout)a._layout:setTouchEnabled(false)a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:createTabSound())a._btnGet=a._layout:getUIByName("Button_get")a._tips=a._layout:getUIByName(
"Label_tips3")temp=a._layout:getUIByName("Label_title")g.util.addLabelStroke(temp,ccc3(0x2d,0x1a,0x08))end function
_createEvents(a)local b={}b["Button_get"]=function()a:_getHandler()end return b end _B(_M,"createTabSound",1322)function
_getHandler(a)if a._sureCb then a._sureCb()end a:close()end function getName(a)return g.panelNameConst.heroWashLuckyRewardTipsPanel
end end)_R("game/modules/heroFormation/component/HeroWashNotePanel",function(...)module(...,_SM
"arm.component.ArmWashNotePanel",_PS)HeroProxy=_RM"hero.HeroProxy"TabButtonList=_RU"TabButtonList"function ctor(a,b,c)
local d={data=HeroProxy:ins().heroWashConfig["weapon_attr"]}super.ctor(a,b,d)end function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroDetail_washattr_panel")a.lb_title=a.panel:getUIByName("Label_title")a.listview=a.panel:getUIByName(
"ListView_show")a.btn1=a.panel:getUIByName("Button_realwashattr1")a.btn2=a.panel:getUIByName("Button_realwashattr2")a.btn3
=a.panel:getUIByName("Button_realwashattr3")a.btn4=a.panel:getUIByName("Button_realwashattr4")a:addWidget(a.panel)a:setOutSideClose(
true)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,ArmWashNoteCell,30,0,4,160,
0)a:_initButtons()end function getName(a)return g.panelNameConst.heroWashNotePanel end function _initButtons(a)a.tabButtons
=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,
0xff),ccc3(0x5c,0x33,0x20))local b={[a.btn1]=5,[a.btn2]=5,[a.btn3]=5,[a.btn4]=5}a.tabButtons:setTouchBeginSoundMap(b)
local c={}c[a.btn1]=function()a:onBtn(1)end c[a.btn2]=function()a:onBtn(2)end c[a.btn3]=function()a:onBtn(3)end c[a.btn4]
=function()a:onBtn(4)end a.tabButtons:setButtons(c)a.tabButtons:setDefaultSelect(a.btn1)end function onBtn(a,b)if b==1
then a._data=HeroProxy:ins().heroWashConfig["weapon_attr"]else a._data=HeroProxy:ins().heroWashConfig["weapon_attr"..b]
end a:_setLayout()end end)_R("game/modules/heroFormation/component/HeroWashNowAttrItem",function(...)module(...,_SU
"BaseUI",_PS)HeroProxy=_RM"hero.HeroProxy"function ctor(a)a.proxy=HeroProxy:ins()a:initLayout()end function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_herowash_attrnow")a:addChild(a.panel)a.panel_attr=a.panel:getUIByName(
"Panel_attr")a.label_des=a.panel:getUIByName("Label_des")a.label_name=a.panel:getUIByName("Label_name")a.label_value=a.panel:getUIByName(
"Label_value")a.label_star=a.panel:getUIByName("Label_star")a.image_attr_dian=a.panel:getUIByName("Image_attr_dian")a.image_attr_xuanding
=a.panel:getUIByName("Image_attr_xuanding")a.image_star=a.panel:getUIByName("Image_star")a.image_bg=a.panel:getUIByName(
"Image_bg")a.panel:addEvent(a:createEventTable())a:setSelect(false)end function hideSelectUI(a)a.panel:getUIByName(
"Image_attr_down"):setVisible(false)end function setSelect(a,b)a.image_attr_xuanding:stopAllActions()a.image_attr_dian:setVisible(
b)a.image_attr_xuanding:setVisible(b)if(b)then a:playSelectImage(a.image_attr_xuanding)end end _B(_M,"playSelectImage",
5761,"createEventTable",2651)function onTouch(a)if(not a.is_open)then return end if(a.callback)then a.callback()end end
_B(_M,"getAttrValue",6315)function setData(a,b,c)if c<=2 then a.is_open=b["upgrade_level"]>=a.proxy.hero_wash_open[c]and
b:getQuality()>=6 elseif c==3 then a.is_open=b:isDarkGoldMax()elseif c==4 then a.is_open=b:isPurpleGoldMax()end a.wash_id
=b:getWashId(c)if(a.wash_id)then local d=g.databaseManager.heroWashReader:getRowById(a.wash_id)a.label_name:setText(d[
"name"])a.label_star:setText(d["star"])a.label_value:setText(string.format("+%s",a:getAttrValue(d)))local e=ccc3(g.qualityColourConst.getColourByQualityId(
d["quality"]))a.label_name:setColor(e)a.label_star:setColor(e)a.label_value:setColor(e)a.image_star:setVisible(true)a.panel_attr:setVisible(
true)a.label_des:setVisible(false)if(a.is_open)then g.util:shader(a.image_bg,0,true)else g.util:shader(a.image_bg,1,true)
end else a.panel_attr:setVisible(a.is_open)a.label_name:setText(" ")a.label_value:setText(" ")a.label_star:setText(" ")a.image_star:setVisible(
false)a.label_des:setVisible(not a.is_open)if c<=2 then a.label_des:setText(string.format(lang("translate_862"),a.proxy.hero_wash_open[
c]))elseif c==3 then a.label_des:setText(lang("translate_2816"))elseif c==4 then a.label_des:setText(lang(
"translate_2817"))end if(a.is_open)then g.util:shader(a.image_bg,0,true)else g.util:shader(a.image_bg,1,true)end end end
_B(_M,"createInstance",239)end)_R("game/modules/heroFormation/component/HeroWashUIAdapter",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)HeroProxy=require("game.modules.hero.HeroProxy")HeroWashNowAttrItem=
require("game.modules.heroFormation.component.HeroWashNowAttrItem")HeroWashAttrItem=require(
"game.modules.heroFormation.component.HeroWashAttrItem")TabButtonList=require("ui.TabButtonList")oneKeyIndex_quality_map
={{3,4},{4,5},{5,6},{6,7}}oneKeyIndex_des_map={{lang("translate_1022"),lang("translate_1023")},{lang("translate_1023"),
lang("ui_2098")},{lang("ui_2098"),lang("translate_2812")},{lang("translate_2812"),lang("translate_2813")}}COST_ITEM=1
COST_GOLD=2 function ctor(self)self.proxy=HeroProxy:ins()self.select_oneKeyIndex_map={}g.assetManager:loadRes(
"common/baoxiangTX_A_1")self:initLayout()self:loadRes()self:regNote()self.is_ban_button=nil self.select_attr_index=nil
self._select_cost_type=nil end function dispose(self)self:removeRes()self:removeNote()g.assetManager:removeRes(
"common/baoxiangTX_A_1")super.dispose(self)end function initLayout(self)self.panel=g.baseJsonUI:new(
"UI_heroDetail_herowash")self.panel:addEvent(self:createEventTable())self.panel:addTouchBeginSoundMap(self:createTabSound())
self.label_cost=self.panel:getUIByName("Label_cost1")self.image_cost=self.panel:getUIByName("Image_cost1")self.image_attr1
=self.panel:getUIByName("Image_attr1_name")self.image_attr2=self.panel:getUIByName("Image_attr2_name")self.panel_attr1=
self.panel:getUIByName("Panel_attr1")self.panel_attr2=self.panel:getUIByName("Panel_attr2")self.panel_attr3=self.panel:getUIByName(
"Panel_attr3")self.label_explain=self.panel:getUIByName("Label_explain")self.button_cancel=self.panel:getUIByName(
"Button_cancel")self.button_wash=self.panel:getUIByName("Button_wash")self.button_replace=self.panel:getUIByName(
"Button_replace")self.image_bg_attrwash=self.panel:getUIByName("Image_bg_attrwash")self.button_lock=self.panel:getUIByName(
"Button_lock")self.label_desc1=self.panel:getUIByName("Label_desc1")self.img_cost2=self.panel:getUIByName("Image_cost2")
self.label_cost2=self.panel:getUIByName("Label_cost2")self.btnWashNormal=self.panel:getUIByName("Button_hero_wash1")self.btnWashPro
=self.panel:getUIByName("Button_hero_wash2")self.proWashItems=self.panel:getUIByName("Image_luckyReward_bg")self.label_goldTip
=self.panel:getUIByName("Label_useGold_tips")self.img_cost_on1=self.panel:getUIByName("Image_attr_dian1")self.img_cost_on2
=self.panel:getUIByName("Image_attr_dian2")self.box1=self.panel:getUIByName("Button_luckyReward1")self.box2=self.panel:getUIByName(
"Button_luckyReward2")self.lb_box1=self.panel:getUIByName("Label_luckyReward1")self.lb_box2=self.panel:getUIByName(
"Label_luckyReward2")self.bar=self.panel:getUIByName("ProgressBar_luckyValue")self.label_lucky=self.panel:getUIByName(
"Label_luckyValue_num")self.img_cost_on1:setVisible(true)self.img_cost_on2:setVisible(false)self._select_cost_type=
COST_ITEM self.boxEffect1=g.uiEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,5),1,self.box1,-1,nil,nil,0.8)self.boxEffect2
=g.uiEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,5),1,self.box2,-1,nil,nil,0.8)self.boxEffect2:getAnimation():play(
"baoxiangTX_A_1",-1,-1,1)self:_initButtons()self:initAttrItem()self:initOneKeyIndex()end function _initButtons(self)self.tabButtons
=TabButtonList:new()self.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,
0xff,0xff),ccc3(0x5c,0x33,0x20))local soundMap={[self.btnWashNormal]=5,[self.btnWashPro]=5}self.tabButtons:setTouchBeginSoundMap(
soundMap)local btnMap={}btnMap[self.btnWashNormal]=function()self:onBtnNormal()end btnMap[self.btnWashPro]=function()
self:onBtnPro()end self.tabButtons:setButtons(btnMap)end function initOneKeyIndex(self)for i=1,2 do self[
"image_autowash_bg"..i]=self.panel:getUIByName("Image_autowash_bg"..i)self["image_autowash_on"..i]=self.panel:getUIByName(
"Image_autowash_on"..i)self["label_autowash_des"..i]=self.panel:getUIByName("Label_autowash_des"..i)end end function
updateOneKeyIndex(self)local select_oneKeyIndex=self.select_oneKeyIndex_map[self.select_attr_index]for i=1,2 do self[
"image_autowash_on"..i]:setVisible(false)self["label_autowash_des"..i]:setText(oneKeyIndex_des_map[self.select_attr_index][
i])local color=ccc3(g.qualityColourConst.getColourByQualityId(oneKeyIndex_quality_map[self.select_attr_index][i]))self[
"label_autowash_des"..i]:setColor(color)end if(select_oneKeyIndex)then self["image_autowash_on"..select_oneKeyIndex]:setVisible(
true)end end function regNote(self)regNotification(g.noteConst.BAG_DATA_CHANGE,self.onBagChange,self)regNotification(g.noteConst.HERO_WASH_TRANSFER_OK,
self.onWashTransferOk,self)end function removeNote(self)removeNotification(g.noteConst.BAG_DATA_CHANGE,self)
removeNotification(g.noteConst.HERO_WASH_TRANSFER_OK,self)end function onBagChange(self)self:updateUseRes()end function
onWashTransferOk(self)self.attr_item1:setData(self.heroInfo,self.isProWash and 3 or 1)self.attr_item2:setData(self.heroInfo,
self.isProWash and 4 or 2)end function loadRes(self)g.assetManager:loadRes("common/zhuangbeixilianTX")g.assetManager:loadRes(
"common/zhuangbeixilianTX_tihuan")end function removeRes(self)g.assetManager:removeRes("common/zhuangbeixilianTX")g.assetManager:removeRes(
"common/zhuangbeixilianTX_tihuan")end function initAttrItem(self)self.attr_item1=HeroWashNowAttrItem:new()self.attr_item2
=HeroWashNowAttrItem:new()self.panel_attr1:addChild(self.attr_item1)self.panel_attr2:addChild(self.attr_item2)self.attr_item1.callback
=function()self:onSelectAttrItem(1)end self.attr_item2.callback=function()self:onSelectAttrItem(2)end self.attr_item_wash
=HeroWashAttrItem:new()self.panel_attr3:addChild(self.attr_item_wash)end function onSelectAttrItem(self,index)index=self:weighProWash(
index)if(self.heroInfo:isWashAttrOpen(index)==false)then return end local last_wash_id=self.heroInfo:getLastWashId(self.select_attr_index)
local isInOnePage=self.select_attr_index>2==self.isProWash if(last_wash_id and isInOnePage)then g.alertSuspend:showAlert(
lang("translate_860"))return end self:selectAttrItem(index)end function selectAttrItem(self,index)local t={self.attr_item1,
self.attr_item2}for i,item in ipairs(t)do item:setSelect(i==index or i==index-2)end self.select_attr_index=index self.label_desc1:setText(
string.format(lang("translate_861"),self.proxy.heroWashConfig["wash_max_star"][index]))self:updateOneKeyIndex()self:updateUseRes()
self:updateBox()end function onButtonSelectWashCost(self,index)local img_array={self.img_cost_on1,self.img_cost_on2}for
_,img in pairs(img_array)do img:setVisible(false)end self._select_cost_type=index img_array[index]:setVisible(true)if
self._select_cost_type==COST_ITEM then self.useType=self._first_cost_type else self.useType="money"end end function
createEventTable(self)local t={}t["Button_wash"]=function()self:onButtonWash()end t["Button_cancel"]=function()self:onButtonCancel()
end t["Button_replace"]=function()self:onButtonReplace()end t["Button_herochange"]=function()self:onButtonHeroChange()
end t["Button_lock"]=function()self:onButtonLock()end t["Button_attrshow"]=function()self:onButtonAttrShow()end t[
"Image_autowash_bg1"]=function()self:onAutoWashBg(1)end t["Image_autowash_bg2"]=function()self:onAutoWashBg(2)end t[
"Panel_choose1"]=function()self:onButtonSelectWashCost(1)end t["Panel_choose2"]=function()self:onButtonSelectWashCost(2)
end t["Button_luckyReward1"]=function()self:onBox(1)end t["Button_luckyReward2"]=function()self:onBox(2)end t[
"Button_introduction"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,80)end return t end function
onAutoWashBg(self,index)local index_old=self.select_oneKeyIndex_map[self.select_attr_index]if(index_old and index_old==
index)then self.select_oneKeyIndex_map[self.select_attr_index]=nil else self.select_oneKeyIndex_map[self.select_attr_index]
=index end self:updateOneKeyIndex()end function createTabSound(self)local tab={}return tab end function onButtonAttrShow(
self)g.moduleManager.open(g.panelNameConst.heroWashNotePanel)end function onButtonLock(self)local callback=function()
self:updateLockButton()end if not self.heroInfo:getIsLock()then self.proxy:sendLock(self.heroInfo,callback)else self.proxy:sendUnLock(
self.heroInfo,callback)end end function onButtonHeroChange(self)if(self.proxy:isCanTransferWash(self.heroInfo,true)==
false)then return end g.moduleManager.open(g.panelNameConst.heroAttrTranslatePanel,self.heroInfo)end function
onButtonReplace(self)local last_wash_id=nil local index=nil for i=1,2 do last_wash_id=self.heroInfo:getLastWashId(self:weighProWash(
i))if(last_wash_id)then index=self:weighProWash(i)break end end if(last_wash_id)then self.proxy:sendWashSave(self.heroInfo,
index,function()self:onWashSaveFinish()end)end end function onButtonCancel(self)if(self.is_ban_button)then return end
local last_wash_id=nil local index=nil for i=1,2 do last_wash_id=self.heroInfo:getLastWashId(self:weighProWash(i))if(
last_wash_id)then index=self:weighProWash(i)break end end if(last_wash_id)then self.proxy:sendWashCancel(self.heroInfo,
index,function()self:onWashFinish()end)end end function onButtonWash(self)if(self.is_ban_button)then return end local
can_wash=true if can_wash then local callback=nil local select_oneKeyIndex=self.select_oneKeyIndex_map[self.select_attr_index]
if(select_oneKeyIndex)then local quality=self.oneKeyIndex_quality_map[self.select_attr_index][select_oneKeyIndex]
callback=function()local fun=function()self.proxy:sendOneKeyWash(self.heroInfo,self.select_attr_index,quality,self._select_cost_type,
function(ret)self:onWashFinish()g.moduleManager.open(g.panelNameConst.heroWashAutoResultPanel,ret)end)end if(self.proxy.is_close_heroWashAutoAlert)
then fun()else local data={}data["callback"]=fun data["cost_type"]=self._select_cost_type g.moduleManager.open(g.panelNameConst.heroWashAutoAlertPanel,
data)end end else callback=function()self.proxy:sendDoWash(self.heroInfo,self.select_attr_index,self._select_cost_type,
function()self:onWashFinish()end)end end self:checkLastWashId(self.select_attr_index,callback)end end function onBox(
self,boxId)local index=self.select_attr_index local need=self.proxy.heroWashConfig["lucky_reward_limit"..index]local
star=self.proxy.heroWashConfig["lucky_reward_threshold_value"..index]local flag=self.proxy:isLuckyEnough(self.select_attr_index,
boxId)g.moduleManager.open(g.panelNameConst.heroWashLuckyRewardTipsPanel,{available=flag,lucky=need[boxId],star=star[
boxId],cb=function()self.proxy:heroWashGetBox(self.heroInfo,self.select_attr_index,boxId,function()self:onGetBox()end)
end})end function onGetBox(self)self.is_ban_button=true self:updateAttrItem()g.uiEffectUtil:playArmature(
"zhuangbeixilianTX","zhuangbeixilianTX",ccp(0,0),1,self.image_bg_attrwash)AudioEngine.playEffectByID(496)self.is_ban_button
=nil end function checkLastWashId(self,index,callback)local lastWashId=self.heroInfo:getLastWashId(self.select_attr_index)
if lastWashId then local record=g.databaseManager.heroWashReader:getRowById(lastWashId)local wash_mind_level=nil if(
index==1)then wash_mind_level=self.proxy.heroWashConfig["wash_mind_level"]else wash_mind_level=self.proxy.heroWashConfig[
"wash_mind_level"..index]end if record["star"]>=wash_mind_level then local data={cancelCb=nil,sureCb=callback,tip1=
string.format(lang("zyl_11"),record["star"]),tip2=nil,spendNum=0,title=lang("zyl_12"),cancelBtnText=lang("zyl_13"),
sureBtnText=lang("zyl_14")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,data)else callback()end else callback()
end end function onWashSaveFinish(self)self.is_ban_button=true local finish_callback=function()self:updateAttrItem()self.is_ban_button
=nil end g.uiEffectUtil:playArmature("zhuangbeixilianTX_tihuan",nil,ccp(0,0),1,self.image_bg_attrwash,nil,
finish_callback)g.uiEffectUtil:delayDoCallback(self.panel,1,function()AudioEngine.playEffectByID(497)end)g.uiEffectUtil:delayDoCallback(
self.panel,40,function()AudioEngine.playEffectByID(498)end)g.uiEffectUtil:delayDoCallback(self.panel,70,function()
AudioEngine.playEffectByID(499)end)end function onWashFinish(self)self.is_ban_button=true if(g.openTest==false)then g.alertSuspend:showAlert(
string.format(lang("shen_63"),self.heroInfo:getWashCount(self.select_attr_index)))end self:updateAttrItem()g.uiEffectUtil:playArmature(
"zhuangbeixilianTX","zhuangbeixilianTX",ccp(0,0),1,self.image_bg_attrwash)AudioEngine.playEffectByID(496)self.is_ban_button
=nil end function updateUseRes(self)local wash_use=nil local use_item=nil local use_gold=nil if(self.select_attr_index==
1)then wash_use=self.proxy.heroWashConfig["wash_use"][1]use_item=self.proxy.heroWashConfig["use_item"][1]use_gold=self.proxy.heroWashConfig[
"use_gold"][1]else wash_use=self.proxy.heroWashConfig["wash_use".. 2][1]use_item=self.proxy.heroWashConfig["use_item"..
self.select_attr_index][1]use_gold=self.proxy.heroWashConfig["use_gold"..self.select_attr_index][1]end local has_num=g.mainData.bagData:getNumByTempId(
use_item[2])local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(use_item[2])if has_num>=
use_item[3]or self.select_attr_index>2 then if type(path)=="string"and path~=""then self.image_cost:loadTexture(path)end
self.label_cost:setText(use_item[3])self._first_cost_type="item"else self.image_cost:loadTexture(g.priceIconFactory:getPriceIconPath(
wash_use[1]))self.label_cost:setText(wash_use[3])self._first_cost_type="money"end self.img_cost2:loadTexture(g.priceIconFactory:getPriceIconPath(
use_gold[1]))self.label_cost2:setText(use_gold[3])if self._select_cost_type==COST_ITEM then self.useType=self._first_cost_type
else self.useType="money"end end function updateAttrItem(self)local last_wash_id=nil local index=nil for i=1,2 do
last_wash_id=self.heroInfo:getLastWashId(self:weighProWash(i))if(last_wash_id)then index=self:weighProWash(i)break end
end index=index or self.select_attr_index self:selectAttrItem(index)self.attr_item1:setData(self.heroInfo,self:weighProWash(
1))self.attr_item2:setData(self.heroInfo,self:weighProWash(2))self:updateLastWashAttr(last_wash_id)self:updateBox()end
function updateBox(self)if not self.isProWash then return end local index=self.select_attr_index local need=self.proxy.heroWashConfig[
"lucky_reward_limit"..index]local current=g.mainData.heroWashData:getHeroWashLuckyNum(index)local boxStatus=g.mainData.heroWashData:getHeroWashBoxStatus(
index)for i=1,2 do self["box"..i]:setTouchEnabled(not boxStatus[i])self["lb_box"..i]:setText(need[i])if current<need[i]
then self["box"..i]:setBright(true)self["boxEffect"..i]:setVisible(false)else self["box"..i]:setBright(false)if
boxStatus[i]then self["box"..i]:loadTextureDisabled(string.format("%spublic_box_%s_open.png",g.resPathConst.PublicSourceBox,
i+2))self["boxEffect"..i]:setVisible(false)else self["box"..i]:loadTextureDisabled(string.format(
"%spublic_box_%s_full.png",g.resPathConst.PublicSourceBox,i+2))self["boxEffect"..i]:setVisible(true)end end end self.label_lucky:setText(
current)local progress=current/need[2]self.bar:setPercent(progress*100)local time=g.mainData.heroWashData:getHeroWashWashTime(
index)local currentVipLevel=tonumber(g.mainData.userdata.vip or 0)local limit=g.databaseManager.vipReader:getHeroHighWashGoldTimes(
currentVipLevel)self.label_goldTip:setText(string.format(lang("translate_2814"),limit[index-2]-time))end function
updateLastWashAttr(self,last_wash_id)if(last_wash_id)then self.attr_item_wash:setVisible(true)self.attr_item_wash:setWashId(
last_wash_id)self.label_explain:setVisible(false)else self.attr_item_wash:setVisible(false)self.label_explain:setVisible(
true)end if(last_wash_id)then self.button_cancel:setVisible(true)self.button_replace:setVisible(true)else self.button_cancel:setVisible(
false)self.button_replace:setVisible(false)end end function updateLockButton(self)if(self.heroInfo["isProtagonist"])then
self.button_lock:setVisible(false)return else self.button_lock:setVisible(true)end if not self.heroInfo:getIsLock()then
self.button_lock:loadTextures("jsonUI/publicSource/button/public_button_heroxilian_lock1.png",nil,nil)else self.button_lock:loadTextures(
"jsonUI/publicSource/button/public_button_heroxilian_lock2.png",nil,nil)end end function update(self,heroInfo)self:setHeroInfo(
heroInfo)end function setHeroInfo(self,heroInfo)self.heroInfo=heroInfo if not self.heroInfo:isWashAttrOpen(3)then self.tabButtons:setDefaultSelect(
self.btnWashNormal)self:onBtnNormal()self.tabButtons:setDefaultBan({[self.btnWashPro]=function()g.alertSuspend:showAlert(
lang("translate_2815"))end})else if self.isProWash then self.tabButtons:setDefaultSelect(self.btnWashPro)self:onBtnPro()
else self.tabButtons:setDefaultSelect(self.btnWashNormal)self:onBtnNormal()end self.tabButtons:setDefaultBan({})end if
not self._select_cost_type then self._select_cost_type=COST_ITEM end self:updateAttrItem()self:updateLockButton()end
function checkHeroAvailable(self,heroInfo)return HeroProxy:ins():checkOpenWash(heroInfo)end function onBtnNormal(self)
self.isProWash=false self.proWashItems:setVisible(false)self.image_attr1:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,
"public_word_heroxilian_attr1"))self.image_attr2:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,
"public_word_heroxilian_attr2"))self.select_attr_index=1 self:updateAttrItem()end function onBtnPro(self)self.isProWash=
true self.proWashItems:setVisible(true)self.image_attr1:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,
"public_word_heroxilian_attr3"))self.image_attr2:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,
"public_word_heroxilian_attr4"))self.select_attr_index=3 self:updateAttrItem()end function weighProWash(self,index)
return index+(self.isProWash and 2 or 0)end end end,true)_R("game/modules/heroFormation/component/HeroYanWuSlot",
function(...)module(...,seeall("lib.Class"),_PS)UIEffectUtil=_RU"UIEffectUtil"HeroYanWuSlotLock=_RM
"heroFormation.component.HeroSpiritSlotLock"YanWuItemWithNameIcon=_RS"itemIcon.YanWuItemWithNameIcon"_B(_M,"ctor",1618)
function initLayout(a)a.view=g.baseJsonUI:new("UI_heroFormation_hero_yanwu")local b=a.view:getUIByName("Image_kuang")
local c=a.view:getUIByName("Image_red")local d=a.view:getUIByName("Label_ name")d:setVisible(false)a:regUi(b,c)a:regLabelLevel(
a.view:getUIByName("Label_lv"))a.view:addEvent(a:createEventTable())a.view:addTouchBeginSoundMap(a:createTabSound())end
function createEventTable(a)local b={}b["Image_kuang"]=function()a.onTouchSlotCallback()end return b end function
createTabSound(a)local b={}b["Image_kuang"]=57 return b end _B(_M,"regUi",3127)function regLabelLevel(a,b)a._label_level
=b end _B(_M,"regUiArrow",570,"showUiPoint",934)function update(a)if(a._icon)then a._label_level:setText(a.item[
"reinforce_level"])if(a.item["progress_level"]>0)then a._icon.lbName:setText(string.format(lang("translate_3415"),a.item[
"dbItem"]["name"],a.item["progress_level"]))a._icon.lbName:setColor(a._icon:getColor())end end end function _createIcon(
a,b)local c=YanWuItemWithNameIcon:new()c:setItemInfo(b,150,"formation")c.lbName:setPositionY(c.lbName:getPositionY()-22)
c.lbName:setPositionX(c.lbName:getPositionX()-15)if(b["progress_level"]>0)then c.lbName:setText(string.format(lang(
"translate_3415"),b["dbItem"]["name"],b["progress_level"]))end return c end function addItem(a,b)a.item=b a:removeItem()
a._icon=a:_createIcon(b)a._icon:setPositionY(a._icon:getPositionY()+5)a._ui:addChild(a._icon)a._label_level:setText(b[
"reinforce_level"])g.util.addLabelStroke(a._label_level,ccc3(0x55,0x3a,0x1d),1)a:setImageDesVisible(false)end _B(_M,
"removeItem",4178,"setImageDesVisible",2173,"getUI",75)function _addLock(a)a.lock=HeroYanWuSlotLock:new()a.lock:setOpenLevel(
a.openLevel)a._ui:addChild(a.lock)end function setIndex(a,b)a.index=b a.openLevel=g.mainData.userdata.hero_yanWu_map[b]
if(a:isOpen()==false)then a:_addLock()else a:_addIconPlus()end end _B(_M,"_addImageDes",7418,"_addIconPlus",3214)
function _creatIconPlus(a)local b=ImageView:create()b:setAnchorPoint(ccp(0,0))b:setPosition(ccp(70,70))b:loadTexture(
"jsonUI/publicSource/icon/public_icon_plus.png")return b end _B(_M,"isOpen",1222)end)_R(
"game/modules/heroFormation/component/HeroYanWuSlotGroup",function(...)module(...,seeall("lib.Class"),_PS)SLOT_NUM=4
HeroConst=_RC"HeroConst"FormationUtil=_RM"heroFormation.FormationUtil"UIEffectUtil=_RU"UIEffectUtil"HeroYanWuSlot=_RM
"heroFormation.component.HeroYanWuSlot"_B(_M,"regNote",6593,"removeNote",5731,"onToRedOk",5074,"onAdvanceOk",824,
"onBagChange",3747,"onHeroOnOK",4561,"update",804,"updateSlot",3312,"onAddYanWu",6170,"onRemoveSpirit",2497)function
onTransferSpirit(a,b)a:onAddYanWu(b)end _B(_M,"ctor",3021,"dispose",1288,"regSlot",7189,"createEventTable",4709,
"createTabSound",3942,"checkSlots",3603,"checkSlot",5470,"setCurrentPosition",7155,"slotClear",3067,"getSlot",1522,
"slotAddItem",2326,"slotRemoveItem",1853,"onTouchSlot",8004,"setHeroInfo",5336)end)_R(
"game/modules/heroFormation/component/attr/AttrItemAttr",function(...)module(...,_SU"BaseUI",_PS)AttrCalculateUtil=_RM
"heroFormation.AttrCalculateUtil"_B(_M,"ctor",152,"initLayout",3889)function setHtid(a,b)local c=g.databaseManager.heroReader:getRowById(
b)for d,e in ipairs(c.show_base_attr)do local f=g.databaseManager.affixReader:getName(e)local h=c.base_attrs_map[e]a:setLabel(
d,f,h)end local mx1=0 for d=1,4 do local lb=a.panel:getUIByName("Label_attr"..d)if lb then local x=lb:getPositionX()if x>mx1 then mx1=x end end end for d=1,4 do local lb=a.panel:getUIByName("Label_attr"..d)if lb then lb:setPositionX(mx1)end end local i=g.databaseManager.heroInterfaceReader:getRowById(1)["tri_attr_base"]for j=1,3 do local k=i[j]local l=g.databaseManager.affixReader:getName(
k)local m=c.base_attrs_map[k]or 0 a:setLabel(j+4,l,m)end local mx2=0 for j=5,7 do local lb=a.panel:getUIByName("Label_attr"..j)if lb then local x=lb:getPositionX()if x>mx2 then mx2=x end end end for j=5,7 do local lb=a.panel:getUIByName("Label_attr"..j)if lb then lb:setPositionX(mx2)end end end _B(_M,"setHeroInfo",7384,"setLabel",5490,"update",2,
"createInstance",239)end)_R("game/modules/heroFormation/component/attr/AttrItemAura",function(...)module(...,_SU"BaseUI",
_PS)AttrItemUnionItem=_RM"heroFormation.component.attr.AttrItemUnionItem"HeroUtil=_RM"hero.HeroUtil"_B(_M,"ctor",152)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_heroDetail_skill")a:addChild(a.panel)a.titlePanel=a.panel:getUIByName(
"Panel_4")a._titleLbl=a.panel:getUIByName("Label_title")a._titleLbl:setText(lang("ui_3565"))a._container=a.panel:getUIByName(
"Panel_container")a.image_title=a.panel:getUIByName("Image_title")a.image_title:loadTexture(g.resPathConst.PublicWordSource
.."public_word_aura.png")end function setHeroInfo(a,b)a.heroInfo=b a.record=b["record"]a:_setAuraUseLabel(true)end
function setRecord(a,b)a.record=b a:_setAuraUseLabel(false)end _B(_M,"_getColor",4515,"_creatLabelName",4894,
"_creatLabelDes",7389)function _setAuraUseLabel(a,b)a._container:removeAllChildrenWithCleanup(true)local c=0 local d=a.record[
"aura_id"]local e={}if b then e=a.heroInfo:getAuraInfo()end for f=1,#d do local h=g.databaseManager.heroAuraReader:getRowById(
d[f])local i=false for j,k in ipairs(e)do if k==d[f]then i=true break end end local l,m=a:_getColor(i)local n=a:_creatLabelName(
m,h["name"])a._container:addChild(n)local o=a:_creatLabelDes(l,h["des"],h["des_name"])a._container:addChild(o)c=c+o:getTextHeight()
+10 n:setPosition(ccp(15,c))o:setPosition(ccp(135,c))end c=c+3 a.titlePanel:setPositionY(c)local p=10 local q,r=a.panel:getSize().width,
c+a.titlePanel:getSize().height a:setSize(CCSize(q,r+p))end _B(_M,"createInstance",239)end)_R(
"game/modules/heroFormation/component/attr/AttrItemAuraItem",function(...)module(...,_SU"BaseUI",_PS)HeroIcon=_RM
"heroUnion.component.HeroIcon"HeroUtil=_RM"hero.HeroUtil"_B(_M,"ctor",152,"createInstance",239)function initLayout(a)a.panel
=g.baseJsonUI:new("UI_heroFormation_auraItem")a:addChild(a.panel)a.label_name=a.panel:getUIByName("Label_name")a.label_des
=a.panel:getUIByName("Label_attr")a.listview=a.panel:getUIByName("ListView_show")a.image_bg=a.panel:getUIByName(
"Image_bg")a.image_bg_light=a.panel:getUIByName("Image_bg_light")a.image_flag=a.panel:getUIByName("Image_flag")a.image_flag_light
=a.panel:getUIByName("Image_flag_light")a.panle_attr=a.panel:getUIByName("Panel_attr")a.panle_attr:setVisible(false)a:setSize(
CCSize(490,200))end function setHeroInfo(a,b,c)a.heroInfo=b a.record=g.databaseManager.heroAuraReader:getRowById(c)a.label_name:setText(
a.record["name"])a:addIcon()local d=a.record["des"]or""if(a.record["des_name"])then d=string.gsub(d,"%[name%]",a.record[
"des_name"])end a.label_des:setText(d)end _B(_M,"setState",6732)function addIconEvnet(a,b,c)local function d(b,d)if d==
TOUCH_EVENT_ENDED then if c==1 then local e=a.record["group_user_id"]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="hero",data=e})return end if#a.record["condition_ids"]==a.record["condition_num"]then local f=0 if c~=1 then f=a.record[
"condition_ids"][c-1]end g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="hero",data=f})else g.moduleManager.open(
g.panelNameConst.heroAuraDetailPanel,a.record["id"])end end end b:setTouchEnabled(true)b:addTouchEventListener(d)end
function addIcon(a)local b=40 local c=nil local d=0 for e,f in ipairs(a.record["condition_ids"])do if HeroUtil:getHasHero(
f)then d=d+1 end end for g,h in ipairs(a.record["condition_icon"])do local i=HeroIcon:new()i:setIconHeadPic("hero/"..h)i:setIconQuality(
a.record["icon_quality"][g])i:addIconTag(a.record["icon_tag"][g])i:setType(80)a:addIconEvnet(i,g)local j=false if g==1
then j=true else if g<=d+1 then j=true end end if(j==false)then i:setOpacity(150)end a.listview:pushBackCustomItem(i)end
end _B(_M,"_getHeroIconState",747,"dispose",2)end)_R("game/modules/heroFormation/component/attr/AttrItemAwake",function(
...)module(...,_SU"BaseUI",_PS)BaseItemIcon=_RS"itemIcon.BaseItemIcon"_B(_M,"ctor",152)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroDetail_skill")a:addChild(a.panel)a.titlePanel=a.panel:getUIByName("Panel_4")a._titleLbl=a.panel:getUIByName(
"Label_title")a._titleLbl:setText(lang("hero_attr_title_awake"))a._container=a.panel:getUIByName("Panel_container")a.image_title
=a.panel:getUIByName("Image_title")a.image_title:loadTexture(g.resPathConst.PublicWordSource..
"public_word_zhuanshubaowu.png")end _B(_M,"_creatLabelName",4894)function _creatLabelDes(a,b)local c,d=g.richTextUtil:hypertextToTable(
b)local e=g.richTextUtil:createRichTextFromTable(c,CCSize(300,0),d)e:setAnchorPoint(ccp(0,0))return e end function
setHtid(a,b)local c=g.databaseManager.heroReader:getRowById(b)a:setRecord(c)end function setHeroInfo(a,b)a:setRecord(b[
"record"])a:setState(b:isEnableAwakeArm())end function setRecord(a,b)a._container:removeAllChildrenWithCleanup(true)a.label_des
=nil local c=0 local d=b["awake_arm"][1]if(d)then local e=b["awake_gift"]local f,h=e[1],e[2]local i=g.databaseManager.herogiftReader:getRowById(
f)local j=string.format(lang("hero_attr_content_awake_1"),i["name"],h,i["des"])local k=string.format(
"<><tp=1,c=%s,fs=22,>%s@|","cebaad",j)a.label_des=a:_creatLabelDes(k)a._container:addChild(a.label_des)c=c+a.label_des:getTextHeight()
a.label_des:setPosition(ccp(125,c))local l=g.itemFactory:getRecord(d)a.label_name=a:_creatLabelName(ccc3(g.qualityColourConst.getColourByQualityId(
l["quality"])),l["name"])a._container:addChild(a.label_name)c=c+30 a.label_name:setPosition(ccp(125,c))a.icon=a:_createItemIcon(
d)a.icon:setAnchorPoint(ccp(0,1))a.icon:setPosition(ccp(20,c+5))a._container:addChild(a.icon)else local m=Label:create()
m:setColor(ccc3(0xec,0xd7,0xb7))m:setFontSize(22)m:setAnchorPoint(ccp(0.5,1))a._container:addChild(m)m:setText(lang(
"hero_attr_content_awake_none"))c=c+35 m:setPosition(ccp(225,c))c=c+20 a.titlePanel:setPositionY(c)local n=10 local o,p=
a.panel:getSize().width,c+a.titlePanel:getSize().height a:setSize(CCSize(o,p+n))return end c=c+10 a.titlePanel:setPositionY(
c)local q=10 a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+q))end function _createItemIcon(a,
b)local c=BaseItemIcon:new()c:setTemplateId(b,90)a:addIconEvnet(c,b,"item")return c end function addIconEvnet(a,b,c,d)
local function e(a,b)if b==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(58)g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type=d,data=c})end end b:setTouchEnabled(true)b:addTouchEventListener(e)end function setState(a,b)local c=nil if(b)then
c=ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))else c=ccc3(0xec,0xd7,0xb7)end if(a.label_des)then a.label_des:setColor(
c)end end _B(_M,"createInstance",239)end)
