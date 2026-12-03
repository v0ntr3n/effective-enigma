local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _RM=_P.rm
_R("game/modules/heroFormationOther/FormationDetailView",function()return function(...)
module(...,seeall("game.modules.heroFormation.FormationDetailView"),package.seeall)HeroBrochureSlotGroup=require("game.modules.heroFormationOther.component.HeroBrochureSlotGroup")
ban_touch_hero=nil function ctor(self,options,args)self.ban_touch_arm=args["ban_touch_arm"]self.ban_touch_spirit=args["ban_touch_spirit"]
self.ban_touch_brochure=args["ban_touch_brochure"]super.ctor(self,options)self:showFc()end
function initLayout(self)super.initLayout(self)self:hideUIs()end
function showFc(self)self.image_fcBg=self.ui:getUIByName("Image_fcBg")self.image_fcBg:setVisible(true)
local info=self.proxy and self.proxy.heroFormationInfo local userInfo=info and info.userInfo local num_image=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
num_image:setText((userInfo and userInfo["fight_force"])or 0)num_image:setPosition(ccp(-70,-12))self.image_fcBg:addChild(num_image)
self.moraleLab:setText((info and info["morale"])or 0)end
function hideUIs(self)local t={["Button_hero"]=true,["Button_train"]=true,["Button_equip"]=true,["Button_fashionChange"]=true,
["Button_morale"]=true,["Button_yanwu"]=true,["Button_soulSkill"]=true,["Button_heroSkin"]=true}for k,v in pairs(t)do
local ui=self.ui:getUIByName(k)ui:setVisible(false)end g.util.addLabelStrokeHex(self.moraleLab,"000000",1)
self.moraleBg:setVisible(true)end
function createEventTable(self)local t={}t["Button_spirit"]=function()self:onButtonSpirit()end return t
end function updateButtonFashionChange(self)self.ui:getUIByName("Button_fashionChange"):setVisible(false)
end function onButtonSpirit(self)self.is_show_panel_spirit=not self.is_show_panel_spirit self.panel_arm:setVisible(not self.is_show_panel_spirit)
self.panel_spirit:setVisible(self.is_show_panel_spirit)if(self.is_show_panel_spirit)then self.button_spirit:loadTextureNormal("jsonUI/publicSource/button/public_button_zhuangbei_new.png")
else self.button_spirit:loadTextureNormal("jsonUI/publicSource/button/public_button_zhanhun_new.png")end
self:updateLabelJob()end function _creatHeroArmSlotGroup(self)local HeroArmSlotGroup=require("game.modules.heroFormationOther.component.HeroArmSlotGroup")
local temp=HeroArmSlotGroup:new()temp.ban_touch_arm=self.ban_touch_arm return temp end
function _creatHeroSpiritSlotGroup(self)local HeroSpiritSlotGroup=require("game.modules.heroFormationOther.component.HeroSpiritSlotGroup")
local temp=HeroSpiritSlotGroup:new()temp.ban_touch_spirit=self.ban_touch_spirit return temp end
function _creatBrochureSlotGroup(self)local temp=HeroBrochureSlotGroup:new()temp.ban_touch_brochure=self.ban_touch_brochure
return temp end function _creatBingFuSlotGroup(self)local temp=require("game.modules.heroFormationOther.component.HeroBingFuSlotGroup"):new()
return temp end function _creatBingShuSlotGroup(self)local temp=require("game.modules.heroFormationOther.component.HeroBingShuSlotGroup"):new()
return temp end function _creatJobSkillSlotGroup(self)local temp=require("game.modules.heroFormationOther.component.HeroJobSkillSlotGroup"):new()
return temp end function _creatHunShiSlotGroup(self)local temp=require("game.modules.heroFormationOther.component.HeroSoulStoneSlotGroup"):new()
return temp end function _creatHunYuSlotGroup(self)local temp=require("game.modules.heroFormationOther.component.HeroSoulJadeSlotGroup"):new()
return temp end function _addDefaultArmature(self)super._addDefaultArmature(self)self.armature:setVisible(false)
end function onTouchPanelHero(self)if(self.ban_touch_hero)then return end if(self.heroInfo)then local temp={}
local posMap=(self.proxy and self.proxy.heroFormationInfo and self.proxy.heroFormationInfo.position)or{}
for _,hid in ipairsByKey(toarray(posMap))do table.insert(temp,hid)end g.moduleManager.open(g.panelNameConst.formationOtherHeroDetail,{self.heroInfo["hid"],0,nil,temp})
end end function setCurrentPosition(self,pos)self.currentPosition=pos self.armSlotGroup:setCurrentPosition(pos)
self.spiritSlotGroup:setCurrentPosition(pos)self.brochureSlotGroup:setCurrentPosition(pos)self.bingFuSlotGroup:setCurrentPosition(pos)
self.bingShuSlotGroup:setCurrentPosition(pos)self.jobSkillSlotGroup:setCurrentPosition(pos)self.hunShiSlotGroup:setCurrentPosition(pos)
self.hunYuSlotGroup:setCurrentPosition(pos)local info=self.proxy and self.proxy.heroFormationInfo local hid=info and info["position"]and info["position"][pos]or nil
self:setHid(hid)end function setHid(self,hid)local heroInfo=(hid and tostring(hid)~="0"and self.proxy and self.proxy.heroFormationInfo)
and self.proxy.heroFormationInfo:getHeroInfo(hid)or nil if(heroInfo)then self.heroInfo=heroInfo if self.heroInfo.unionInfo then
self.heroInfo.unionInfo:initState(self.heroInfo.formationPos)end local evolve_level=""if(self.heroInfo["evolve_level"]>0)then
evolve_level=string.format("+%s",self.heroInfo["evolve_level"])end self.label_name:setText(self.heroInfo:getName()..evolve_level)
self.label_level:setText(self.heroInfo["level"])self.label_ziZhi:setText(self.heroInfo["record"]["qualification"])
local r,g,b=g.qualityColourConst.getColourByQualityId(self.heroInfo:getQuality())self.label_name:setColor(ccc3(r,g,b))
self:addSkillIcon()self:updateValue()self:updateUnion()self:updateAura()self:removeHeroSound()self:playHeroSound()
self:refreshPlayerTitle()else self:clearHero()self:clearSkillIcon()self:refreshPlayerTitle()self:updatePetView()
end self:addHeroView()self.button_hero:setVisible(false)self:addCareerIcon()self:setCountryIcon()self:updateLabelJob()
end function updateRemindArrow(self)self:clearRemindArrow()end
function updateSpiritRed(self)self.image_spiritRed:setVisible(false)end
function updateFashionRed(self)self.image_fashionRed:setVisible(false)end
function _getAttr(self,key)return self.heroInfo:getAttr(key)end
function initImageFc(self)end
function updateFc(self)end function onTouchDetailAttrPanel(self)end
function onTouchUnionPanel(self)end
function onTouchAuraPanel(self)end
function updateLabelJob(self)local info=self.proxy and self.proxy.heroFormationInfo local jobData=info and info.job
if not self.is_show_panel_spirit and jobData and jobData.level and jobData.level>0 and self.heroInfo and self.heroInfo["isProtagonist"]then
local jobLvRow=g.databaseManager.jobListReader:getRowById(jobData.level)local jobNameRow=jobData.name and g.databaseManager.jobListReader:getRowById(jobData.name)
if jobLvRow and jobNameRow then self.label_job:setVisible(true)self.image_job:setVisible(true)local jobRank=jobLvRow.jobtier
local res=g.resPathConst.UiSource..string.format("jobrelevant/jobgrademark%s.png",jobRank)self.image_job:loadTexture(res)
local jobName=jobNameRow.jobname self.label_job:setText(jobName)local size=self.label_job:getContentSize()
self.image_job:setPositionX(-size.width/2-50)self.image_job:setPositionY(20)return end end self.label_job:setVisible(false)
self.image_job:setVisible(false)end
end end,true)
_R("game/modules/heroFormationOther/FormationScene",function(...) module(...,_SM"heroFormation.FormationScene",_PS)
_B(_M,"enterShow",7038,"partnerShowUiPoint",608,"createEventTable",2620)
function _creatFormationSlotItem(a)
local b=require("game.modules.heroFormationOther.component.FormationSlotItem")
local c=b:new()
return c
end
function _creatHeroBuddyView(a)
local b=require("game.modules.heroFormationOther.component.HeroBuddyView")
return b:new()
end
_B(_M,"regNote",2,"removeNote",2,"addResourceUI",2)
function _creatFormationDetailView(a)
local b=require("game.modules.heroFormationOther.FormationDetailView")
local c=b:new(nil,{ban_touch_arm=a.ban_touch_arm,
ban_touch_spirit=a.ban_touch_spirit,ban_touch_brochure=a.ban_touch_brochure})
c.formationScene=a
c.ban_touch_hero=a.ban_touch_hero
return c
end
function _creatGodAnimalView(a)
GodAnimalView=require("game.modules.heroFormationOther.GodAnimalView")
return GodAnimalView:new()
end
function _creatTopAnimalView(a)
TopAnimalView=require("game.modules.heroFormationOther.TopAnimalView")
return TopAnimalView:new()
end
_B(_M,"_creatCounsellorView",1056)
function _creatHeroUnionView(a)
local b=require("game.modules.heroUnionOther.HeroUnionView")
return b:new()
end
function back(a)g.moduleManager:backScene()end end)
_R("game/modules/heroFormationOther/GodAnimalView",function()return function(...)
module(...,seeall("game.modules.godAnimal.GodAnimalView"),package.seeall)
function createEventTable(self)local t={}t["Image_head1"]=function()self.index=1 self:update()end t["Image_head2"]=function()self.index=2 self:update()end
t["Image_head3"]=function()self.index=3 self:update()end t["Image_head4"]=function()self.index=4 self:update()end
t["Button_left"]=function()self.index=INDEXES[(self.index-2)%#INDEXES+1]self:update()end t["Button_right"]=function()self.index=INDEXES[self.index%#INDEXES+1]self:update()end
return t end function initLayout(self)super.initLayout(self)self.changeBtn:setVisible(false)self.takeOffBtn:setVisible(false)
self.protecionBtn:setVisible(false)end
function createTabSound(self)local t={}t["Image_head1"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Image_head2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
t["Image_head3"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Image_head4"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Button_left"]=g.soundConst.SOUND_UI_NORMAL_CLICK
t["Button_right"]=g.soundConst.SOUND_UI_NORMAL_CLICK return t end
function update(self)super.update(self)local item=self:getItemData()if(item)then local attrMap=item.attrMap
local progressAttrMap=item.progressAttrMap local attrRate=item.attrRate local affixReader=g.databaseManager.affixReader
for i=1,4 do local key=attrMap[i][1]local value=item.server_attr_map[key]or 0 self.baseAttr[i]:setText(math.floor(value))
self.rateAdd[i]:setText(string.format("%d(%d%%)",math.floor(value*attrRate),attrRate*100))end end end
function getItemData(self)local info=self.proxy and self.proxy.heroFormationInfo local data=info and info:getGodAnimalData()or{}
return data[self.index or 1]end
function updateIcon(self)local info=self.proxy and self.proxy.heroFormationInfo local data=info and info:getGodAnimalData()or{}
for i=1,#INDEXES do local item=data[i]if item then self["icon_head"..i]:setItemInfo(item,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
self["icon_head"..i]:setVisible(true)self["image_add"..i]:setVisible(false)else self["icon_head"..i]:setVisible(false)
self["image_add"..i]:setVisible(true)end end end
end end,true)
_R("game/modules/heroFormationOther/HeroDetailPanel",function()return function(...)
module(...,seeall("game.modules.heroFormation.HeroDetailPanel"),package.seeall)
function regNote(self)end function removeNote(self)end
function setHid(self,hid)super.setHid(self,hid)self.button_awake:setVisible(false)self.button_dress:setVisible(false)
self.button_gold:setVisible(false)self.button_darkGold:setVisible(false)self.button_purpleGold:setVisible(false)
self.button_colorGold:setVisible(false)self.button_trayGold:setVisible(false)self.button_gildGold:setVisible(false)
self.button_ironGold:setVisible(false)self.button_herobreach:setVisible(false)self.button_pill:setVisible(false)
self.button_jointSkill:setVisible(false)self.button_story_dress:setVisible(false)self.button_group:setVisible(false)
self.button_zhankai:setVisible(false)self.button_groupRed:setVisible(false)self.image_zhankai:setVisible(false)
self.image_goldRed:setVisible(false)end
function updateButtonGroup(self)end
function setRedPoint(self)end
function showUIAdapter(self,class)local class=require("game.modules.heroFormationOther.component.attr.HeroAttrUIAdapter")
if(self.uiAdapter)then self.uiAdapter:dispose()self.uiAdapter=nil end self.currentAdapterClass=class self.uiAdapter=class:new()
self.uiAdapter:setHeroInfo(self.heroInfo)self:addWidget(self.uiAdapter.panel)end
function setTabBtnListVisible(self)self.tabButtons:resetBtnVisible()local indexMap={}indexMap[2]=true
indexMap[3]=true indexMap[4]=true indexMap[5]=true self.tabButtons:setBtnVisible(indexMap)end
function addResourceUI(self)end
function updateButtonJointSkill(self)end
function updateButtonDarkGold(self)end
function updateButtonPurpleGold(self)end
function updateButtonColorGold(self)end
function updateButtonTrayGold(self)end
function updateButtonGildGold(self)end
function updateButtonIronGold(self)end
function updateSomeButtons(self)end
function updateButtonBreach(self)end
function _getHeroInfo(self,hid)local proxy=require("game.modules.formation.FormationProxy"):ins()return proxy and proxy.heroFormationInfo and proxy.heroFormationInfo:getHeroInfo(hid)
end function getName(self)return g.panelNameConst.formationOtherHeroDetail end
function showFinished(self)end
function setFc(self)self.image_zhanli:setVisible(false)end
end end,true)
_R("game/modules/heroFormationOther/TopAnimalView",function()return function(...)
module(...,seeall("game.modules.topAnimal.TopAnimalView"),package.seeall)
function createEventTable(self)local t={}t["Image_head1"]=function()self.index=1 self:update()end t["Image_head2"]=function()self.index=2 self:update()end
t["Image_head3"]=function()self.index=3 self:update()end t["Image_head4"]=function()self.index=4 self:update()end
t["Button_left"]=function()self.index=INDEXES[(self.index-2)%#INDEXES+1]self:update()end t["Button_right"]=function()self.index=INDEXES[self.index%#INDEXES+1]self:update()end
return t end function initLayout(self)super.initLayout(self)self.changeBtn:setVisible(false)self.takeOffBtn:setVisible(false)
self.protecionBtn:setVisible(false)end
function createTabSound(self)local t={}t["Image_head1"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Image_head2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
t["Image_head3"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Image_head4"]=g.soundConst.SOUND_UI_NORMAL_CLICK t["Button_left"]=g.soundConst.SOUND_UI_NORMAL_CLICK
t["Button_right"]=g.soundConst.SOUND_UI_NORMAL_CLICK return t end
function update(self)super.update(self)local item=self:getItemData()if(item)then local attrMap=item.attrMap
local progressAttrMap=item.progressAttrMap local attrRate=item.attrRate local affixReader=g.databaseManager.affixReader
for i=1,4 do local key=attrMap[i][1]local value=item.server_attr_map[key]or 0 self.baseAttr[i]:setText(math.floor(value))
self.rateAdd[i]:setText(string.format("%d(%d%%)",math.floor(value*attrRate),attrRate*100))end end end
function getItemData(self)local info=self.proxy and self.proxy.heroFormationInfo local data=info and info:getTopAnimalData()or{}
return data[self.index or 1]end
function updateIcon(self)local info=self.proxy and self.proxy.heroFormationInfo local data=info and info:getTopAnimalData()or{}
for i=1,#INDEXES do local item=data[i]if item then self["icon_head"..i]:setItemInfo(item,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
self["icon_head"..i]:setVisible(true)self["image_add"..i]:setVisible(false)else self["icon_head"..i]:setVisible(false)
self["image_add"..i]:setVisible(true)end end end
end end,true)
_R("game/modules/heroFormationOther/component/FormationSlotItem",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.FormationSlotItem"),package.seeall)
function regNote(self)end function removeNote(self)end
function _creatHeroSlot(self)local HeroSlot=require("game.modules.heroFormationOther.component.HeroSlot")
local temp=HeroSlot:new()return temp end
function addHero(self,index)local proxy=require("game.modules.formation.FormationProxy"):ins()local info=proxy and proxy.heroFormationInfo
local hid=info and info["position"]and info["position"][index]local heroInfo=hid and info:getHeroInfo(hid)
if(heroInfo)then local slot=self[string.format("slot_%s",index)]slot:addHero(heroInfo)end end
function updateGodAnimal(self)local proxy=require("game.modules.formation.FormationProxy"):ins()self.godAnimalSlot:setLock(false)
local info=proxy and proxy.heroFormationInfo local godData=info and info:getGodAnimalData()or{}local item=godData[1]
self.godAnimalSlot:setData(item)end
function updateTopAnimal(self)local proxy=require("game.modules.formation.FormationProxy"):ins()self.topAnimalSlot:setLock(false)
local info=proxy and proxy.heroFormationInfo local topData=info and info:getTopAnimalData()or{}local item=topData[1]or topData[2]or topData[3]or topData[4]
self.topAnimalSlot:setData(item)end
function refreshGodAnimalRedP(self)self.godAnimalRedP:setVisible(false)end
function refreshTopAnimalRedP(self)self.topAnimalRedP:setVisible(false)end
function refreshCounsellorRedP(self)self.counsellorRedP:setVisible(false)end
end end,true)
_R("game/modules/heroFormationOther/component/HeroArmSlotGroup",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.HeroArmSlotGroup"),package.seeall)
function regNote(self)end function removeNote(self)end
function setCurrentPosition(self,pos)if(self.currentPosition==pos)then return end self:slotClear()self.currentPosition=pos
local proxy=require("game.modules.formation.FormationProxy"):ins()local info=proxy and proxy.heroFormationInfo
local hid=info and info["position"]and info["position"][pos]if(hid and tostring(hid)~="0")then self.heroInfo=info:getHeroInfo(hid)
local armInfo=info:getArmInfo(self.currentPosition)local arms=armInfo and armInfo["armingDetail"]or{}for i=1,SLOT_NUM do
local armType=slot2Arm[i]local arm=arms[tostring(armType)]if(arm)then self:slotAddArm(i,arm)end end end
end function _creatArmSlot(self,ui_name,ui_point_name,class)local ui=self.jsonUI:getUIByName(ui_name)
local ui_point=self.jsonUI:getUIByName(ui_point_name)local armSlot=class:new()armSlot:regUi(ui,ui_point,false)
return armSlot end function onTouchSlot(self,index)if true then return end if(self.ban_touch_arm)then
return end local proxy=require("game.modules.formation.FormationProxy"):ins()local hid=proxy.heroFormationInfo["position"][self.currentPosition]
if(hid==nil)then return end local type=slot2Arm[index]if(type==9)then self:showGodArmView(type)elseif(type==8)then
self:showPetView(type)else self:showArmView(type)end end
function showGodArmView(self,type)local proxy=require("game.modules.formation.FormationProxy"):ins()local arm=proxy.heroFormationInfo:getArmInfo(self.currentPosition):getArm(type)
if(arm)then g.moduleManager.open(g.panelNameConst.godArmMainPanel,{["item"]=arm,["type"]=0,["is_other_view"]=true})
end end function showArmView(self,type)local proxy=require("game.modules.formation.FormationProxy"):ins()
local arm=proxy.heroFormationInfo:getArmInfo(self.currentPosition):getArm(type)if(arm)then g.moduleManager.open(g.panelNameConst.armExtMain,{arm,["only_show_armInfo"]=true,["hide_owner"]=true,["is_other_view"]=true})
end end function showPetView(self,type)local proxy=require("game.modules.formation.FormationProxy"):ins()
local arm=proxy.heroFormationInfo:getArmInfo(self.currentPosition):getArm(type)if(arm)then g.moduleManager.open(g.panelNameConst.petMainPanel,{["item"]=arm,["type"]=0,["is_other_view"]=true})
end end function initLayout(self)if(g.mainData.userdata.pet_close==true)then self.jsonUI:getUIByName("Panel_image_slot8"):setVisible(false)
return end if g.mainData.userdata.godArm_close then self.jsonUI:getUIByName("Image_slot9"):setVisible(false)
end end
end end,true)
_R("game/modules/heroFormationOther/component/HeroBingFuSlotGroup",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.HeroBingFuSlotGroup"),package.seeall)
function regNote(self)end function removeNote(self)end
function checkSlot(self,pos)local slot=self:getSlot(pos)slot:showUiPoint(false)end
function setCurrentPosition(self,pos)if(self.currentPosition==pos)then return end self:slotClear()self.currentPosition=pos
local proxy=require("game.modules.formation.FormationProxy"):ins()local formationInfo=proxy and proxy.heroFormationInfo
local hid=formationInfo and formationInfo["position"]and formationInfo["position"][pos]if(hid and tostring(hid)~="0")then
local info=formationInfo:getBingFuInfo(self.currentPosition)if info then for i=1,SLOT_NUM do local item=info:getItem(i)
if(item)then self:slotAddItem(i,item)end end end end end
function onTouchSlot(self,index)if true then return end end
end end,true)
_R("game/modules/heroFormationOther/component/HeroBingShuSlotGroup",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.HeroBingShuSlotGroup"),package.seeall)
function regNote(self)end function removeNote(self)end
function checkSlot(self,pos)local slot=self:getSlot(pos)slot:showUiPoint(false)end
function setCurrentPosition(self,pos)if(self.currentPosition==pos)then return end self:slotClear()self.currentPosition=pos
local proxy=require("game.modules.formation.FormationProxy"):ins()local formationInfo=proxy and proxy.heroFormationInfo
local hid=formationInfo and formationInfo["position"]and formationInfo["position"][pos]if(hid and tostring(hid)~="0")then
local info=formationInfo:getBingShuInfo(self.currentPosition)if info then for i=1,SLOT_NUM do local item=info:getItem(i)
if(item)then self:slotAddItem(i,item)end end end end end
function onTouchSlot(self,index)if true then return end end
end end,true)
_R("game/modules/heroFormationOther/component/HeroBrochureSlotGroup",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.HeroBrochureSlotGroup"),package.seeall)
function regNote(self)end function removeNote(self)end
function checkSlot(self,pos)local slot=self:getSlot(pos)slot:showUiPoint(false)end
function setCurrentPosition(self,pos)if(self.currentPosition==pos)then return end self:slotClear()self.currentPosition=pos
local proxy=require("game.modules.formation.FormationProxy"):ins()local formationInfo=proxy and proxy.heroFormationInfo
local hid=formationInfo and formationInfo["position"]and formationInfo["position"][pos]if(hid and tostring(hid)~="0")then
local info=formationInfo:getBrochureInfo(self.currentPosition)if info then for i=1,SLOT_NUM do local item=info:getItem(i)
if(item)then self:slotAddItem(i,item)end end end end end
function onTouchSlot(self,index)if true then return end if self.ban_touch_brochure then return end local proxy=require("game.modules.formation.FormationProxy"):ins()
local hid=proxy.heroFormationInfo["position"][self.currentPosition]if(hid==nil)then return end local info=proxy.heroFormationInfo:getBrochureInfo(self.currentPosition)
local item=info:getItem(index)if(item)then g.moduleManager.open(g.panelNameConst.brochureExtMainPanel,{item=item,["type"]=0,["is_other_view"]=true})
end end
end end,true)
_R("game/modules/heroFormationOther/component/HeroBuddyView",function(...) module(...,_SM"heroBuddy.HeroBuddyView",_PS)
_B(_M,"regNote",2,"removeNote",2)
function getPageData(a)
local b={}
local c={}
for d,e in ipairs(g.mainData.heroFormationData.buddyRecordList)do
table.insert(c,e)
if#c==4 then
table.insert(b,{records=c,isShow=true})
c={}
end
end
return b
end
function setAttrShow(a)a.panel_allAttr:setVisible(false)a.panel_des:setVisible(true)end end)
_R("game/modules/heroFormationOther/component/HeroJobSkillSlotGroup",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.HeroJobSkillSlotGroup"),package.seeall)
function regNote(self)end function removeNote(self)end
function checkSlot(self,pos)local slot=self:getSlot(pos)slot:showUiPoint(false)end
function setCurrentPosition(self,pos)if(self.currentPosition==pos)then return end self:slotClear()self.currentPosition=pos
local proxy=require("game.modules.formation.FormationProxy"):ins()local formationInfo=proxy and proxy.heroFormationInfo
local hid=formationInfo and formationInfo["position"]and formationInfo["position"][pos]if(hid and tostring(hid)~="0")then
local info=formationInfo:getJobSkillInfo(self.currentPosition)if info then for i=1,SLOT_NUM do local item=info:getItem(i)
if(item)then self:slotAddItem(i,item)end end end end end
function onTouchSlot(self,index)if true then return end end
end end,true)
_R("game/modules/heroFormationOther/component/HeroSlot",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.HeroSlot"),package.seeall)
function isOpen(self)local info=self.proxy and self.proxy.heroFormationInfo local userInfo=info and info["userInfo"]
local level_user=(userInfo and tonumber(userInfo["level"]))or 0 return level_user>=(self.openLevel or 0)
end function _addIconPlus(self)end
end end,true)
_R("game/modules/heroFormationOther/component/HeroSoulJadeSlotGroup",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.HeroSoulJadeSlotGroup"),package.seeall)
function regNote(self)end function removeNote(self)end
function checkSlot(self,pos)local slot=self:getSlot(pos)slot:showUiPoint(false)end
function setCurrentPosition(self,pos)if(self.currentPosition==pos)then return end self:slotClear()self.currentPosition=pos
local proxy=require("game.modules.formation.FormationProxy"):ins()local formationInfo=proxy and proxy.heroFormationInfo
local hid=formationInfo and formationInfo["position"]and formationInfo["position"][pos]self.heroInfo=nil
if(hid and tostring(hid)~="0")then local info=formationInfo:getSoulJadeInfo(self.currentPosition)self.heroInfo=formationInfo:getHeroInfo(hid)
if info then for i=1,SLOT_NUM do local item=info:getItem(i)if(item)then self:slotAddItem(i,item)end end
end end self:checkShowSlot()end
function onTouchSlot(self,index)if self.ban_touch_soulStone then return end local proxy=require("game.modules.formation.FormationProxy"):ins()
local hid=proxy.heroFormationInfo["position"][self.currentPosition]if(hid==nil)then return end local info=proxy.heroFormationInfo:getSoulJadeInfo(self.currentPosition)
local item=info:getItem(index)if(item)then g.moduleManager.open(g.panelNameConst.soulJadeMainPanel,{item=item,["type"]=0,["is_other_view"]=true})
end end function checkShowSlot(self,bl)local slot=self.jsonUI:getUIByName("Image_hunshi_slot1")if self.heroInfo then
local canAdd=require("game.modules.heroSoulStone.SoulStoneProxy"):ins():checkCanAddSoulStone(self.heroInfo.htid)or false
slot:setVisible(canAdd)else slot:setVisible(false)end end
end end,true)
_R("game/modules/heroFormationOther/component/HeroSoulStoneSlotGroup",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.HeroSoulStoneSlotGroup"),package.seeall)
function regNote(self)end function removeNote(self)end
function checkSlot(self,pos)local slot=self:getSlot(pos)slot:showUiPoint(false)end
function setCurrentPosition(self,pos)if(self.currentPosition==pos)then return end self:slotClear()self.currentPosition=pos
local proxy=require("game.modules.formation.FormationProxy"):ins()local formationInfo=proxy and proxy.heroFormationInfo
local hid=formationInfo and formationInfo["position"]and formationInfo["position"][pos]self.heroInfo=nil
if(hid and tostring(hid)~="0")then local info=formationInfo:getSoulStoneInfo(self.currentPosition)self.heroInfo=formationInfo:getHeroInfo(hid)
if info then for i=1,SLOT_NUM do local item=info:getItem(i)if(item)then self:slotAddItem(i,item)end end
end end self:checkShowSlot()end
function onTouchSlot(self,index)if self.ban_touch_soulStone then return end local proxy=require("game.modules.formation.FormationProxy"):ins()
local hid=proxy.heroFormationInfo["position"][self.currentPosition]if(hid==nil)then return end local info=proxy.heroFormationInfo:getSoulStoneInfo(self.currentPosition)
local item=info:getItem(index)if(item)then g.moduleManager.open(g.panelNameConst.soulStoneMainPanel,{item=item,["type"]=0,["is_other_view"]=true})
end end function checkShowSlot(self,bl)local slot=self.jsonUI:getUIByName("Image_hunshi_slot1")if self.heroInfo then
local canAdd=require("game.modules.heroSoulStone.SoulStoneProxy"):ins():checkCanAddSoulStone(self.heroInfo.htid)or false
slot:setVisible(canAdd)else slot:setVisible(false)end end
end end,true)
_R("game/modules/heroFormationOther/component/HeroSpiritSlot",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.HeroSpiritSlot"),package.seeall)
function isOpen(self)local proxy=require("game.modules.formation.FormationProxy"):ins()local userInfo=proxy and proxy.heroFormationInfo and proxy.heroFormationInfo.userInfo
local level_user=(userInfo and tonumber(userInfo["level"]))or 0 return level_user>=(self.openLevel or 0)
end
end end,true)
_R("game/modules/heroFormationOther/component/HeroSpiritSlotGroup",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.HeroSpiritSlotGroup"),package.seeall)
HeroSpiritSlot=require("game.modules.heroFormationOther.component.HeroSpiritSlot")
function regNote(self)end function removeNote(self)end
function setCurrentPosition(self,pos)if(self.currentPosition==pos)then return end self:slotClear()self.currentPosition=pos
local proxy=require("game.modules.formation.FormationProxy"):ins()local info=proxy and proxy.heroFormationInfo
local hid=info and info["position"]and info["position"][pos]SLOT_NUM=g.mainData.userdata.currentConfig["spirit_open_num"]
if(hid and tostring(hid)~="0")then self.heroInfo=info:getHeroInfo(hid)local spiritInfo=info:getSpiritInfo(self.currentPosition)
if spiritInfo then for i=1,SLOT_NUM do local item=spiritInfo:getItem(i)if(item)then self:slotAddItem(i,item)
end end end end end function onTouchSlot(self,index)if true then return end if(self.ban_touch_spirit)then
return end local slot=self:getSlot(index)if(slot:isOpen()==false)then return end local proxy=require("game.modules.formation.FormationProxy"):ins()
local hid=proxy.heroFormationInfo["position"][self.currentPosition]if(hid==nil)then g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
return end local spiritInfo=proxy.heroFormationInfo:getSpiritInfo(self.currentPosition)local item=spiritInfo:getItem(index)
if(item)then g.moduleManager.open(g.panelNameConst.spiritMainPanel,{["item"]=item,["is_other_view"]=true})
end end
end end,true)
_R("game/modules/heroFormationOther/component/attr/AttrItemAttr",function(...) module(...,_SM"heroFormation.component.attr.AttrItemAttr",_PS)
function setHeroInfo(a,b)
local c=b
local d=c:getShowBaseAttr()
for e=1,4 do
local f=d[e]
local h=g.databaseManager.affixReader:getName(f)
local i=c:getAttr(f)
a:setLabel(e,h,i)
end
local j=g.databaseManager.heroInterfaceReader:getRowById(1)["tri_attr_base"]
for k=1,3 do
local l=j[k]
local m=g.databaseManager.affixReader:getName(l)
local n=c:getAttr(l)
a:setLabel(k+4,m,n)
end
end end)
_R("game/modules/heroFormationOther/component/attr/AttrItemUnion",function(...) module(...,_SM"heroFormation.component.attr.AttrItemUnion",_PS)
function _creatAttrItemUnionItem(a)
local b=require("game.modules.heroFormationOther.component.attr.AttrItemUnionItem")
return b:new()
end
_B(_M,"_getArmUnionState",517,"_getHeroUnionState",101) end)
_R("game/modules/heroFormationOther/component/attr/AttrItemUnionItem",function()return function(...)
module(...,seeall("game.modules.heroFormation.component.attr.AttrItemUnionItem"),package.seeall)
function ctor(self)self.state_union=true super.ctor(self)end
function setState(self)super.setState(self,self.state_union)end
function _getHeroIconState(self,id)local proxy=require("game.modules.formation.FormationProxy"):ins()
local unionMap=proxy and proxy.heroFormationInfo and proxy.heroFormationInfo.unionMap local value=(unionMap and unionMap[id])or false
if(value==false)then self.state_union=false end return value end
function _getArmIconState(self,id)local value=false if(value==false)then self.state_union=false end
return value end
end end,true)
_R("game/modules/heroFormationOther/component/attr/HeroAttrUIAdapter",function(...) module(...,_SM"heroFormation.component.attr.HeroAttrUIAdapter",_PS)
function getClassList(a)
local b=require("game.modules.heroFormationOther.component.attr.AttrItemAttr")
local c=require("game.modules.heroFormationOther.component.attr.AttrItemUnion")
local d={}
if a.heroInfo:isCanUpGold()then
d={b,AttrItemSkill,AttrItemAwake,c,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift}
elseif(a.heroInfo:isCanAwake())then
d={b,AttrItemSkill,AttrItemAwake,c,AttrItemGift,AttrItemAwakeGift}
else
d={b,AttrItemSkill,AttrItemAwake,c,AttrItemGift}
end
if(#a.heroInfo.record["upgrade_gift"]>0)then
table.insert(d,AttrItemUpgradeGift)
end
local e={AttrItemDestinyDes,AttrItemWash,AttrItemDes}
for f,g in ipairs(e)do
table.insert(d,g)
end
return d
end end)
