local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local
_RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("game/modules/uiModule/BaseUpgradeOkPanel",function(...)
module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)chongwushengxingTX_bomb="common/chongwushengxingTX_bomb"
chongwushengxingTX_juanzhou="common/chongwushengxingTX_juanzhou"jinengjiesuoTX="common/jinengjiesuoTX"_B(_M,"parseArgs",
936)function loadRes(a)g.assetManager:loadRes(chongwushengxingTX_bomb)g.assetManager:loadRes(chongwushengxingTX_juanzhou)
g.assetManager:loadRes(jinengjiesuoTX)g.assetManager:loadRes("raffle/Bossxz_jinengming")super.loadRes(a)end function
removeRes(a)g.assetManager:removeRes(chongwushengxingTX_bomb)g.assetManager:removeRes(chongwushengxingTX_juanzhou)g.assetManager:removeRes(
jinengjiesuoTX)g.assetManager:removeRes("raffle/Bossxz_jinengming")super.removeRes(a)end function
_initCommonProgressWidgets(a,b)a.panel=g.baseJsonUI:new(b)a:addWidget(a.panel)a.labelName1=a.panel:getUIByName(
"Label_name1")a.Image_xuhua=a.panel:getUIByName("Image_xuhua")g.util.addLabelStrokeHex(a.labelName1,"000000")a.title=a.panel:getUIByName(
"Image_title")a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")a.image_shadow=a.panel:getUIByName("Image_shadow")a.label_unlock
=a.panel:getUIByName("Label_unlock")a.image_bg_des=a.panel:getUIByName("Image_bg_des")a.label_des=a.panel:getUIByName(
"Label_des")a.panel_hero=a.panel:getUIByName("Panel_hero")a.panel_up=a.panel:getUIByName("Panel_up")a.panel_gift=a.panel:getUIByName(
"Panel_gift")a.panel_skill=a.panel:getUIByName("Panel_skill")g.util.addLabelStrokeHex(a.label_unlock,"5c3320")a._dialogLbl
=DialogTyper:new()a._dialogLbl:regLabel(a.label_des)for c=1,4 do a[string.format("label_attrName%s",c)]=a.panel:getUIByName(
string.format("Label_attrName%s",c))a[string.format("label_attrBefore%s",c)]=a.panel:getUIByName(string.format(
"Label_attrBefore%s",c))a[string.format("label_attrAfter%s",c)]=a.panel:getUIByName(string.format("Label_attrAfter%s",c))
a[string.format("image_point%s",c)]=a.panel:getUIByName(string.format("Image_point%s",c))a[string.format("label_num%s",c)]
=a.panel:getUIByName(string.format("Label_num%s",c))a[string.format("image_add%s",c)]=a.panel:getUIByName(string.format(
"Image_add%s",c))a[string.format("panel_attr%s",c)]=a.panel:getUIByName(string.format("Panel_attr%s",c))end a.panel_add=
a.panel:getUIByName("Panel_add")end function buildSkillIconQuality(a,b)a.iconQuality=ImageView:create()a.iconQuality:ignoreContentAdaptWithSize(
false)a.panel_skill:addChild(a.iconQuality)a._frame=g.util:getColorBgPathByQuality(b["quality"])a.iconQuality:loadTexture(
a._frame)a.iconQuality:setSize(CCSize(80,80))a.iconQuality:setAnchorPoint(ccp(0.5,0.5))a.iconQuality:setScale(0)a.imgSkill
=ImageView:create()a.imgSkill:ignoreContentAdaptWithSize(false)a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,
b["icon"]))a.imgSkill:setSize(CCSize(80,80))a.iconQuality:addChild(a.imgSkill)a.imgSkill:setAnchorPoint(ccp(0.5,0.5))end
function buildGiftRecordDesc(a,b)if b["add_trigger_skill"]then local c=g.databaseManager.skillReader:getRowById(b[
"add_trigger_skill"])return a:getSkillDes(c,1)end local d=nil for e,f in ipairs(b["attri_ids"])do local h=g.databaseManager.affixReader:getName(
f[1])local i=g.databaseManager.affixReader:getShowValue(f[1],f[2])d=d and string.format("%s,%s:+%s",d,h,i)or string.format(
"%s:+%s",h,i)end return d end function fillAttrRows(a,b,c)a.attr_add={}for d=1,4 do local e=a[string.format(
"label_attrName%s",d)]local f=a[string.format("label_attrBefore%s",d)]local h=a[string.format("label_attrAfter%s",d)]
local i=a[string.format("label_num%s",d)]local j=a[string.format("image_point%s",d)]local k=a[string.format(
"image_add%s",d)]local l,m,n=b(d)if l~=nil then e:setText(g.databaseManager.affixReader:getName(l))f:setText(m)h:setText(
n)i:setText(0)a.attr_add[d]=n-m if c then j:setVisible(true)k:setVisible(true)end else e:setVisible(false)f:setVisible(
false)h:setVisible(false)i:setVisible(false)j:setVisible(false)k:setVisible(false)end end end function getSkillValue(a,b,
c,d)local e=loadstring(string.format("function fun(level) local data %s return data end return fun",b))()return e(d)end
function getSkillDes(a,b,c)local d=b["desc"]for e,f in ipairs(b["des_replace"])do local g=a:getSkillValue(f,b["id"],c)d=
string.gsub(d,"%[data"..e.."%]",g)end return d end _B(_M,"addArmatureShadow",2,"_creatArmture",261)function playEffect(a)
AudioEngine.playEffectByID(10)UIEffectUtil:playArmatureOnce("chongwushengxingTX_juanzhou",nil,ccp(g.config.fixSize.width
/2,768/2),1,a.panel,1)UIEffectUtil:playArmatureOnce("jinjiechenggong_xuanwoTX_2",nil,ccp(g.config.fixSize.width/2-402,
768/2-356),1,a.panel_hero,-1)UIEffectUtil:playArmatureOnce("baowuhuodeTX_up",nil,ccp(160,20),62,a.panel_up)UIEffectUtil:playArmature(
"jinjiechenggong_guangTX",nil,ccp(160,100),113,a.panel_hero)UIEffectUtil:playArmatureOnce(
"jinjiechenggong_hengfuguangTX_1",nil,ccp(0,0),140,a.title)local b=UIEffectUtil:playArmatureOnce(
"jinjiechenggong_hengfuguangTX_2",nil,ccp(0,0),140,a.title,-100)b:setScale(1.4)UIEffectUtil:playArmature(
"jinengjiesuoTX","jinengjiesuoTX_dongtai",ccp(167,90),241,a.panel_gift,nil,function()end,function()end)if a.haveGift
then UIEffectUtil:delayDoCallback(a.panel,253,function()a:playSkillAction()AudioEngine.playEffectByID(23)end)end end
function buildSkillZoomSequence(a)local b=5/60 local c=CCArray:create()c:addObject(CCScaleTo:create(b,3.5))c:addObject(
CCRotateTo:create(b,-90))local d=4/60 local e=CCArray:create()e:addObject(CCScaleTo:create(d,0.6))e:addObject(CCRotateTo:create(
d,0))local f=CCArray:create()f:addObject(CCSpawn:create(c))f:addObject(CCSpawn:create(e))f:addObject(CCScaleTo:create(4/
60,1))f:addObject(CCCallFunc:create(function()local b=function()AudioEngine.playEffectByID(492)end UIEffectUtil:playArmatureOnce(
"Bossxz_jinengming","Bossxz_jinengming",ccp(0,0),9,a.iconQuality,1,nil,b)end))return CCSequence:create(f)end function
playSkillAction(a)a.iconQuality:runAction(buildSkillZoomSequence(a))end _B(_M,"runPanelAddRollAction",7713)function
playActionAttr(a)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr1,0,13,-40,nil,function()end)UIEffectUtil:playFadeInAndMoveTo(
a.panel_attr2,8,21,-40)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr3,16,29,-40)UIEffectUtil:playFadeInAndMoveTo(a.panel_attr4,
24,37,-40)runPanelAddRollAction(a,37)end _B(_M,"clearAdditionComp",2)function dispose(a)a:clearAdditionComp()a:removeRes()
super.dispose(a)end function createStatueBigPicIcon(a,b)local c=ImageView:create()local d=nil for e,f in ipairs(a.big_pic)
do if f[1]==b+1 then d=f[2]end end c:loadTexture(string.format("%sstatue/%s.png",g.resPathConst.GameImage,d))return c
end function runDelayedFirstArmature(a,b,c,d,e)a.armature=b b:setPosition(c)if d then b:setScale(d)end a.panel_hero:addChild(
b)local f=CCArray:create()f:addObject(CCDelayTime:create(62/60))f:addObject(CCCallFunc:create(function()b:setVisible(
false)if e then b:setPosition(e)end end))b:runAction(CCSequence:create(f))end function runStatueSecondArmature(a)local b
=a:_creatImage()b:setPosition(ccp(170,80))a.panel_hero:addChild(b)b:setVisible(false)local c=CCArray:create()c:addObject(
CCDelayTime:create(62/60))c:addObject(CCCallFunc:create(function()b:setVisible(true)b:setScale(0.52)end))c:addObject(
CCScaleTo:create(8/60,2))c:addObject(CCScaleTo:create(33/60,2.5))c:addObject(CCScaleTo:create(6/60,1))c:addObject(
CCCallFunc:create(function()b:setVisible(false)local c=a:_creatImage()c:setPosition(ccp(160,100))a.panel_hero:addChild(c)
end))b:runAction(CCSequence:create(c))end function playStatueGiftEffect(a)if a.haveGift then if a.isSkill then
UIEffectUtil:playArmature("jinengjiesuoTX","jinengjiesuoTX_dongtai",ccp(167,90),241,a.panel_gift)UIEffectUtil:delayDoCallback(
a.panel,241,function()a:playSkillAction()AudioEngine.playEffectByID(23)end)else local b=function()UIEffectUtil:playArmature(
"tianfujiesuoTX","tianfujiesuoTX_changtai",ccp(167,90),0,a.panel_gift)end local c=function()if a.haveGift then
AudioEngine.playEffectByID(411)end end UIEffectUtil:playArmatureOnce("tianfujiesuoTX","tianfujiesuoTX_dongtai",ccp(167,
90),241,a.panel_gift,nil,b,c)end end end function runSwapSecondArmature(a,b)local c=a:_creatImage()c:setPosition(b)a.panel_hero:addChild(
c)c:setVisible(false)local d=CCArray:create()d:addObject(CCDelayTime:create(62/60))d:addObject(CCCallFunc:create(
function()c:setVisible(true)c:setScale(0.4)end))d:addObject(CCScaleTo:create(3/60,1))d:addObject(CCScaleTo:create(43/60,
1.3))d:addObject(CCScaleTo:create(4/60,0.4))d:addObject(CCCallFunc:create(function()c:setVisible(false)a.armature:setVisible(
true)end))c:runAction(CCSequence:create(d))end function createSwapTemplateBigIcon(a,b)local c=a:new()c:setTemplateId(b)
if c.icon then c.icon:setScale(0.8)end return c end end)_R("game/modules/uiModule/FirstFightVideoSoundPanel",function(
...)module(...,_SU"BasePanel",_PS)function getName(a)return g.panelNameConst.firstFightVideoSoundPanel end end)_R(
"game/modules/uiModule/GainItemCell",function()return function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",
5996,"setData",2669)function initItem(a,b)local c=g.priceTypeConst.TYPE_5 if b[1]==g.priceTypeConst.ITEM and(b[2]==0 or
not a.fragmentTyps[g.itemFactory:getItemTypeByTid(b[2])])then if g.itemFactory:getItemTypeByTid(b[2])==g.itemConsts.ITEM_TYPE_SPIRIT
then c=g.priceTypeConst.TYPE_8 else local d=g.priceIconFactory:getPriceQualityByTypeAndID(b[1],b[2])end end a.iconItem=g.priceIconFactory:createIconById(
b[1],b[2],b[3],c,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a:addChild(a.iconItem)
a.iconItem:setPosition(ccp(40,0))if b[1]==g.priceTypeConst.HERO then if b.is_awake_hero then local e=g.databaseManager.heroReader:getRowById(
b[2])a.iconItem:setLabelName(e.awake_name)a.iconItem:setIconHeadPic(e.awake_head_pic)end end if b[1]==g.priceTypeConst.SKIN
then end end _B(_M,"showSpiritEffect",6583,"clearData",5504,"dispose",224,"showData",2261)local c=initItem function
initItem(a,b)if type(b)=="table"and a.iconItem and not tolua.isnull(a.iconItem)and a._cachedType==b[1]and a._cachedId==b[
2]and not b.is_awake_hero then if a.iconItem.updateNums then a.iconItem:updateNums(b[3]or 1)end a.iconItem:setVisible(
true)return end if a.iconItem and not tolua.isnull(a.iconItem)then a.iconItem:removeFromParentAndCleanup(true)end a.iconItem
=nil if c then c(a,b)end a._cachedType=type(b)=="table"and b[1]or nil a._cachedId=type(b)=="table"and b[2]or nil end end
end,true)_R("game/modules/uiModule/GainItemCellNoTouch",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",
5996,"setData",2669)function initItem(a,b)a:initLayout()local c=g.priceTypeConst.TYPE_5 if b[1]==g.priceTypeConst.ITEM
and(b[2]==0 or not a.fragmentTyps[g.itemFactory:getItemTypeByTid(b[2])])then if g.itemFactory:getItemTypeByTid(b[2])==g.itemConsts.ITEM_TYPE_SPIRIT
then c=g.priceTypeConst.TYPE_8 else local d=g.priceIconFactory:getPriceQualityByTypeAndID(b[1],b[2])end end a.iconItem=g.priceIconFactory:createIconById(
b[1],b[2],b[3],c,true,g.priceTypeConst.TIPS_TYPE_NONE,true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a:addChild(a.iconItem)
a.iconItem:setPosition(ccp(40,0))if b[1]==g.priceTypeConst.HERO then if b.is_awake_hero then local e=g.databaseManager.heroReader:getRowById(
b[2])a.iconItem:setLabelName(e.awake_name)a.iconItem:setIconHeadPic(e.awake_head_pic)end end end _B(_M,
"showSpiritEffect",6583,"initLayout",5155,"dispose",981,"showData",2261)end)_R(
"game/modules/uiModule/GainItemListBasePanel",function()return function(...)module(...,_SU"BasePanel",_PS)RaffleConst=
_RC"RaffleConst"GainItemCell=_RM"uiModule.GainItemCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UIEffectUtil=_RU"UIEffectUtil"wupinhuode_guangxian_1="gainItem/wupinhuode_guangxian_1"wupinhuode_huodejiangli_down=
"gainItem/wupinhuode_huodejiangli_down"wupinhuode_huodejiangli_down1="gainItem/wupinhuode_huodejiangli_down1"
wupinhuode_ziguang_1="gainItem/wupinhuode_ziguang_1"wupinhuode_huodejiangli_up="gainItem/wupinhuode_huodejiangli_up"
wupinhuode_uibao_1="gainItem/wupinhuode_uibao_1"dangewupinhuode="gainItem/dangewupinhuode"dangewupinhuode_baoguang_1="gainItem/dangewupinhuode_baoguang_1"local BASE_RES_LIST={wupinhuode_guangxian_1,dangewupinhuode,
dangewupinhuode_baoguang_1,}local _baseResLoaded=false function _initBaseLayers(a)a.bgLayer=a:createLayer()a.mainLayer=a:createLayer()a.topLayer=a:createLayer()
a:addWidget(a.bgLayer)a:addWidget(a.mainLayer)a:addWidget(a.topLayer)end function _assertItemDataIds(a)for b,c in ipairs(
a.items)do if c[1]==4 then LuaAssert(c[2],"*****获得的物品没id******"..c[1])end end end function mergeRewards(a,b,c)local d={}
local function e(a)for b,c in ipairs(d)do if c[1]==a[1]then c[3]=c[3]+a[3]return end end table.insert(d,{a[1],a[2],a[3]})
end for f,h in ipairs(b)do local i=g.databaseManager.priceIconReader:getRowById(h[1])if i and i["merge"]==1 and not c
then e(h)else table.insert(d,h)end end return d end function loadRes(a)if not _baseResLoaded then for b,c in ipairs(BASE_RES_LIST)do g.assetManager:loadRes(
c)end _baseResLoaded=true end if a._extraResList then for d,e in ipairs(a._extraResList)do g.assetManager:loadRes(e)end end end function
removeRes(a)if a._extraResList then for d,e in ipairs(
a._extraResList)do g.assetManager:removeRes(e)end end end _B(_M,"createLayer",1857)function _initBaseRewardUI(a,b)a._ui=
g.baseJsonUI:new("UI_current_reward3")a.mainLayer:addChild(a._ui)a.panel_7=a._ui:getUIByName("Panel_7")a._img_title=a._ui:getUIByName(
"Image_gongxihuode")a.img_bg=a._ui:getUIByName("Image_bg1")a._itemContainerParent=a._ui:getUIByName("Panel_icon")a._itemContainer
=Layout:create()a._itemContainerParent:addChild(a._itemContainer)a.listView_reward=a._ui:getUIByName("ListView_reward")a._listViewAdapter
=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listView_reward,b,130,10,5,130,20)a._listViewAdapter:setBoundariesGap(
25,40,155,0)end function _initLayout(a)a:_initBaseRewardUI(a.cell or a.GainItemCell)a._ui:addEvent(a:_createEvent())a._ui:addTouchBeginSoundMap(
a:createTabSound())a:startMotion()AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)end function
_playBaseOpenEffects(a)g.util:performWithDelay(a._img_title,function()a:_setData(a.items)end,10/60)UIEffectUtil:playArmatureOnce(
"dangewupinhuode_baoguang_1",nil,ccp(g.config.fixSize.width/2,g.config.fixSize.height/2),1,a.bgLayer)UIEffectUtil:playScaleToAndFadeInThenScaleTo(
a.img_bg,8,18,0.5,1.2,22,1)UIEffectUtil:playArmature("wupinhuode_guangxian_1",nil,ccp(g.config.fixSize.width/2,g.config.fixSize.height
/2),7,a.bgLayer)end function startMotion(a)a:_playBaseOpenEffects()end _B(_M,"closeHandler",143,"clickOutSideHandler",
1620)function close(a)a:nextGuide()if a._closeCb then a._closeCb()end a:removeRes()sendNotification(g.noteConst.NOTE_CLOSE_GAIN_PANEL)
a:unregGuide()super.close(a)end _B(_M,"clear",221,"_createEvent",37,"createTabSound",37)function _setData(a,b)a._itemContainer:removeAllChildrenWithCleanup(
true)if#b<6 then a._listViewAdapter:resetData({})a:_sortPanel(b)else a:_setListView(b)end end function _setListView(a,b)
a._listViewAdapter:resetData(b)local c=a._listViewAdapter:getShowAllCell()local d=CCDirector:sharedDirector():getRunningScene():convertToNodeSpace(
ccp(568,320))local e=c[1]:getParent():convertToNodeSpace(d)a:moveMotion(c,ccp(e.x-70,e.y-45))end function _sortPanel(a,b)
local c,d,e,f=130,130,10,5 local g,h=0,0 local i={}local j=a.cell or a.GainItemCell for k,l in ipairs(b)do local m=k-1
local n=m%f local o=math.floor(m/f)local p=j:new()p:setData(l)a._itemContainer:addChild(p)local q=(c+e)*n local r=-o*(d+
e)-d p:setPosition(ccp(q,r))table.insert(i,p)if q>g then g=q end if r<h then h=r end end g=g+c local s=math.abs(h)local
t=a._itemContainerParent:getSize()a._itemContainer:setPosition(ccp((t.width-g)*0.5-55,(t.height+s)*0.5))local u=
CCDirector:sharedDirector():getRunningScene():convertToNodeSpace(ccp(568,320))local v=a._itemContainer:convertToNodeSpace(
u)a:moveMotion(i,ccp(v.x-70,v.y-45))end function _finishStepScroll(a,b)if#a.items>10 then a._listViewAdapter:scrollToPercent(
100,1)else a.listView_reward:setTouchEnabled(false)end if b then b()end end function _playDefaultItemBurst(a)local b=
function()local b=UIEffectUtil:playArmatureOnce("dangewupinhuode",nil,ccp(90,72),1,a)b:setScale(1.2)end UIEffectUtil:playFadeIn(
a,1,15,b)end _B(_M,"setBtnVisible",36,"unregGuide",635,"nextGuide",833,"regGuide",634,"guideProcess",556,"_guideLogic",
7382,"guideClear",108)end end,true)_R("game/modules/uiModule/GainItemListInfoCustomPanel",function(...)module(...,_SM
"uiModule.GainItemListInfoPanel",_PS)function ctor(a,b,c,d)super.super.ctor(a,b,c,d)if type(c)~="table"then if a.abortCtor
then a:abortCtor()else a._closedDuringCtor=true end return end a:setBlackBg(false,180)a:loadRes()a.bgLayer=a:createLayer()
a.mainLayer=a:createLayer()a.topLayer=a:createLayer()a:addWidget(a.bgLayer)a:addWidget(a.mainLayer)a:addWidget(a.topLayer)
if c.items then a.specialID=c.id a._closeCb=c.closeCb if c and c.isBabelTowerItem then a.items=c.items else a.items=a:mergeRewards(
c.items,d)end if c.noTouch then a.cell=GainItemCell else a.cell=GainItemCell end else a.items=a:mergeRewards(c,d)a.cell=
GainItemCell end a.args=c a:_initLayout()a:setBlackBg()for e,f in ipairs(a.items)do if f[1]==4 then LuaAssert(f[2],
"*****获得的物品没id******"..f[1])end end end function _initLayout(a)super._initLayout(a)if a.args and a.args.pic then a._ui:getUIByName
"Image_gongxihuode":loadTexture(a.args.pic)end a:setOutSideClose(true,true)end function getName(a)return g.panelNameConst.gainItemListInfoCustomPanel
end end)_R("game/modules/uiModule/GainItemListInfoPanel",function(...)module(...,_SM"uiModule.GainItemListBasePanel",_PS)
GainItemCellNoTouch=_RM"uiModule.GainItemCellNoTouch"function ctor(a,b,c,d)super.ctor(a,b)if type(c)~="table"then if a.abortCtor
then a:abortCtor()else a._closedDuringCtor=true end return end a:setBlackBg(false,180)a:loadRes()a:_initBaseLayers()a.auto_close
=c.auto_close a.close_time=c.close_time if c.items then a.specialID=c["id"]a._closeCb=c["closeCb"]if c[
"isBabelTowerItem"]then a.items=c["items"]else a.items=a:mergeRewards(c["items"],d)end a.cell=c.noTouch and a.GainItemCellNoTouch
or a.GainItemCell else a.items=a:mergeRewards(c,d)a.cell=a.GainItemCell end a:_initLayout()a:setBlackBg()a:_assertItemDataIds()
end function startMotion(a)if a.auto_close then local b=a.close_time or 2 g.uiEffectUtil:delayDoCallback(a._ui,b*60,
function()a:closeHandler()end)end a:_playBaseOpenEffects()end function moveMotion(a,b,c)a._listViewAdapter:setTouchMovedEnabled(
false)local d=function()a:regGuide()a._listViewAdapter:setTouchMovedEnabled(true)g.util:performWithDelay(a,function()a:setOutSideClose(
true,true)end,0.15)end a:showItemsByStep(b,d,0.15)end function showItemsByStep(a,b,c,d)local e=function()a:_finishStepScroll(
c)end local f=#b if b and f>0 then d=d or 0.03 local h=function(a)a:setVisible(true)AudioEngine.playEffectByID(400)if a.iconItem.itemInfo
and a.iconItem.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then return end _playDefaultItemBurst(a)end for i=1,
f-1 do local j=b[i]j:setVisible(false)g.util:performWithDelay(j,function()h(j)end,d*i)end local k=b[f]k:setVisible(false)
g.util:performWithDelay(k,function()h(k)e()end,d*f)else e()end end function getName(a)return g.panelNameConst.gainItemListInfoPanel
end function getGuideName(a)return"GainItemListInfoPanel"end end)_R("game/modules/uiModule/GainItemListInfoSpecialPanel",
function(...)module(...,_SM"uiModule.GainItemListBasePanel",_PS)function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"
then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a:loadRes()a:_initBaseLayers()if c.items
then a.specialID=c["id"]a._closeCb=c["closeCb"]a._isNotClick=c["isNotClick"]a.items=a:mergeRewards(c["items"])else a.items
=a:mergeRewards(c)end a:_initLayout()a:setBlackBg()end function checkSpecialItem(a,b,c)if not a.specialID then c()return end local sr=g.databaseManager and g.databaseManager.specialReader local d=sr and sr:getRowById(a.specialID)for e,f in ipairs(d and d["id_array"]or{})do if b["data"]and b["data"][1]==g.priceTypeConst.ITEM and b["data"][2]==f then local h=function()if a._ui then g.util:performWithDelay(a._ui,c,0.1)end end g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,{
type=g.priceTypeConst.ITEM,id=f,call_back=h,})return end end c()end function moveMotion(a,b)a._listViewAdapter:setTouchMovedEnabled(
false)local c=function(b,c)a:checkSpecialItem(b,c)end local d=function()a:regGuide()a._listViewAdapter:setTouchMovedEnabled(
true)g.util:performWithDelay(a,function()a:setOutSideClose(true,true)a:showInAppComment()end,0.15)end a:showItemsByStep(
b,c,d,0.15)end function showItemsByStep(a,b,c,d,e)local f=function()a:_finishStepScroll(d)end local h=b and#b or 0 if h==0 then f()return end for i=1,h do b[i]:setVisible(false)end local j=function(b,c,d)b:setVisible(true)if a._isNotClick then b.iconItem:setTouchEnabled(false)
end local f=function()local a=UIEffectUtil:playArmatureOnce("dangewupinhuode",nil,ccp(90,72),1,b)AudioEngine.playEffectByID(
400)a:setScale(1.2)end UIEffectUtil:playFadeIn(b,1,15,f)g.util:performWithDelay(b,function()c(b,d)end,e)end local k=1
local l l=function()if h<k then f()else local cur=b[k]k=k+1 j(cur,c,l)end end g.util:performWithDelay(b[k],l,e)end function getName(a)
return g.panelNameConst.gainItemListInfoSpecialPanel end function getGuideName(a)return"GainItemListInfoSpecialPanel"end
function showInAppComment(a)local b=g.databaseManager.currentConfigReader:getBoxEvaluate()for c,d in ipairs(a.items or{})
do for e,f in ipairs(b)do if tonumber(d[2])==tonumber(f)and d[1]==g.priceTypeConst.ITEM then return g.SDKUtil.showInAppComment()
end end end end end)_R("game/modules/uiModule/GainItemListInfoSpiritPanel",function()return function(...)module(...,_SM
"uiModule.GainItemListBasePanel",_PS)GainItemCell=_RM"uiModule.GainItemSpiritCell"zhanhunshilianchouTX_bao=
"common/zhanhunshilianchouTX_bao"zhanhunshilianchouTX_zi="common/zhanhunshilianchouTX_zi"zhanhunshilianchouTX_cheng=
"common/zhanhunshilianchouTX_cheng"_extraResList={zhanhunshilianchouTX_bao,zhanhunshilianchouTX_zi,
zhanhunshilianchouTX_cheng,}function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end a._bottomTips=nil a:setBlackBg(false,180)a:loadRes()a:_initBaseLayers()a._isMotionEnd
=false if c.items then a.specialID=c["id"]a._closeCb=c["closeCb"]a.items=a:mergeRewards(c["items"])else a.items=a:mergeRewards(
c)end a:_initLayout(c["spend"],c["spend2"])a:setBlackBg()a:_assertItemDataIds()end local function createSpendTipLayout(a)
local b=Layout:create()local c=Label:create()c:ignoreContentAdaptWithSize(true)c:setFontSize(26)c:setText(lang(
"translate_751"))c:setColor(ccc3(0xff,0xc8,0x5c))c:setAnchorPoint(ccp(0,0))b:addChild(c)local d=c:getPositionX()+c:getContentSize().width
local e=g.priceIconFactory:createIconByTable(a[1],g.priceTypeConst.TYPE_6)b:addChild(e)e:setBgVisible(false)e:setPosition(
ccp(d+5,-5))d=e:getPositionX()+35 c=Label:create()c:ignoreContentAdaptWithSize(true)c:setAnchorPoint(ccp(0,0))c:setFontSize(
26)c:setText(a[1][3])c:setColor(ccc3(0xff,0xff,0xff))b:addChild(c)c:setPosition(ccp(d+5,0))d=c:getPositionX()+c:getContentSize().width
return b,d end function _initBottomTips(a,b)if b then local c,d=createSpendTipLayout(b)a._bottomTips=c a._bottomTips:setPosition(
ccp(568-d*0.5,100))a._ui:addChild(a._bottomTips)end end function _initBottomTips2(a,b)if b then local c,d=
createSpendTipLayout(b)a._bottomTips2=c if a._bottomTips then a._bottomTips2:setPosition(ccp(a._bottomTips:getPositionX(),
60))else a._bottomTips2:setPosition(ccp(568-d*0.5,90))end a._ui:addChild(a._bottomTips2)end end function _initLayout(a,b,
c)a:_initBaseRewardUI(a.GainItemCell)a._listViewAdapter:regCellCreater(a._createListViewCell,a)a:_initBottomTips(b)a:_initBottomTips2(
c)a:startMotion()AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)end function _createListViewCell(a,b,c)local d
=a._listViewAdapter:getCellByCellTypeFromPool("GainItemCellType")if d~=nil then d:setShowImmediate(a._isMotionEnd)return
d end d=a.GainItemCell:new()d:setCellType("GainItemCellType")d:setShowImmediate(a._isMotionEnd)return d end function
startMotion(a)if a._bottomTips then a._bottomTips:setVisible(false)end if a._bottomTips2 then a._bottomTips2:setVisible(
false)end a:_playBaseOpenEffects()end function close(a)sendNotification(g.noteConst.NOTE_CLOSE_GAIN_PANEL)if a._closeCb
then a._closeCb()end a:removeRes()super.super.close(a)end function moveMotion(a,b,c)a._listViewAdapter:setTouchMovedEnabled(
false)local d=function()a._listViewAdapter:setTouchMovedEnabled(true)g.util:performWithDelay(a,function()a:setOutSideClose(
true,true)end,0.15)end local function e()if a._bottomTips then a._bottomTips:setVisible(true)g.uiEffectUtil:playFadeIn(a._bottomTips,
1,8,d)if a._bottomTips2 then a._bottomTips2:setVisible(true)g.uiEffectUtil:playFadeIn(a._bottomTips2,1,8,d)end else d()
end end a:showItemsByStep(b,e,0.15)end function showItemsByStep(a,b,c,d)local e=function()a._isMotionEnd=true a:_finishStepScroll(
c)end local f=#b if b and f>0 then d=d or 0.03 local h=function(b)b:showData()b:setVisible(true)AudioEngine.playEffectByID(
400)if b.iconItem.itemInfo and b.iconItem.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then local c=a._ui:convertToNodeSpace(
b:convertToWorldSpace(ccp(100,60)))UIEffectUtil:playArmatureOnce("zhanhunshilianchouTX_bao","zhanhunshilianchouTX_bao",c,
1,a._ui)b:showSpiritEffect()return end _playDefaultItemBurst(b)end for i=1,f-1 do local j=b[i]j:setVisible(false)g.util:performWithDelay(
j,function()h(j)end,d*i)end local k=b[f]k:setVisible(false)g.util:performWithDelay(k,function()h(k)g.util:performWithDelay(
a,function()e()end,0.3)end,d*f)else e()end end function getName(a)return g.panelNameConst.gainItemListInfoSpiritPanel
end end end,true)_R("game/modules/uiModule/GainItemSpiritCell",function(...)module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a.txQuality={}a.fragmentTyps={}a.fragmentTyps[g.itemConsts.ITEM_TYPE_HEROFRAGMENT]=true a.fragmentTyps[
g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT]=true a.fragmentTyps[g.itemConsts.ITEM_TYPE_FRAGMENT]=true a.fragmentTyps[g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT]
=true a._spiritEffect=nil end function setData(a,b)a._data=b super.setData(a,b)if a._showImmediate then a:showData()a:showSpiritEffect(
a._showImmediate)end end function setShowImmediate(a,b)a._showImmediate=b end function showData(a)a:initItem(a._data)end
function initItem(a,b)a:initLayout()local c=g.priceTypeConst.TYPE_5 if b[1]==g.priceTypeConst.ITEM and(b[2]==0 or not a.fragmentTyps[
g.itemFactory:getItemTypeByTid(b[2])])then if g.itemFactory:getItemTypeByTid(b[2])==g.itemConsts.ITEM_TYPE_SPIRIT then c
=g.priceTypeConst.TYPE_8 else local d=g.priceIconFactory:getPriceQualityByTypeAndID(b[1],b[2])end end local e=ccp(40,0)
if not a._isfastPreySpirit then a.iconItem=g.priceIconFactory:createIconById(b[1],b[2],b[3],c,true,g.priceTypeConst.TIPS_TYPE_CLICK,
true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)else if b[1]==g.priceTypeConst.SPIRIT_COIN then c=g.priceTypeConst.TYPE_8
a.iconItem=g.priceIconFactory:createIconById(b[1],b[2],b[3],c,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a.iconItem:setBgVisible(false)else a.iconItem=g.priceIconFactory:createIconById(b[1],b[2],b[3],c,true,g.priceTypeConst.TIPS_TYPE_CLICK,
true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)end end a:addChild(a.iconItem)a.iconItem:setPosition(e)if a.iconItem.setBgIsBlack
then a.iconItem:setBgIsBlack()end end function isFastPreySpirit(a,b)a._isfastPreySpirit=b end _B(_M,"showSpiritEffect",
6583,"initLayout",5155,"dispose",981)end)_R("game/modules/uiModule/GainSignalItemShowPanel",function(...)module(...,_SU
"BasePanel",_PS)BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"BaseCountryIcon=_RS"icon.BaseCountryIcon"BaseSkillIcon=_RS
"icon.BaseSkillIcon"raffleHighHeroPanel="game.modules.raffle.RaffleHighHeroPanel"PetArmatureView=_RM
"pet.component.PetArmatureView"GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"TopAnimalArmatureView
=_RM"topAnimal.component.TopAnimalArmatureView"_supportsTopAnimal=true YanWuItemBigIcon=_RM
"heroYanWu.component.YanWuItemBigIcon"function dispose(a)a._type=nil a._id=nil a._hid=nil a._call_back=nil a.guideFlag=
nil a:clearArmBigIcon()a:removeHeroArmature()a:removeRes()if a._effectSoundId then AudioEngine.stopEffect(a._effectSoundId)
end if a._drawSoundId then AudioEngine.stopEffect(a._drawSoundId)end if a._hechengSoundId then AudioEngine.stopEffect(a._hechengSoundId)
end if a._nameSoundId then AudioEngine.stopEffect(a._nameSoundId)end if a._getSoundID then AudioEngine.stopEffect(a._getSoundID)
end AudioEngine.stopEffectByID(495)a._effectSoundId=nil g.guideManager:unregister(a)super.dispose(a)end function
removeRes(a)g.assetManager:removeRes("heroProgress/baowuhuodeTX_down")g.assetManager:removeRes(
"heroProgress/baowuhuodeTX_up")end function clearArmBigIcon(a)if a._arm_big_icon then a._arm_big_icon:dispose()a._arm_big_icon:removeFromParentAndCleanup(
true)end a._arm_big_icon=nil end function removeHeroArmature(a)if a._hero_armature then a._hero_armature:dispose()a._hero_armature:removeFromParentAndCleanup(
true)a._hero_armature=nil end end function ctor(a,b,c)super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end a:loadRes()a._type=c["type"]a._id=c["id"]a._call_back=c["call_back"]a._hid=
c["hid"]a._hide_btn=c["hide_btn"]a._number=c["number"]a:initLayout()end function showFinished(a)super.showFinished(a)if
g.priceTypeConst.ITEM==a._type then if g.itemFactory:getItemTypeByTid(a._id)==g.itemConsts.ITEM_TYPE_COUNSELLOR then a:playCounsellorShowEffect()
else a:playArmShowEffect()end elseif g.priceTypeConst.HERO==a._type then a:playHeroShowEffect()end end function loadRes(
a)g.assetManager:loadRes("heroProgress/baowuhuodeTX_down")g.assetManager:loadRes("heroProgress/baowuhuodeTX_up")end
function initLayout(a)a._panel=g.baseJsonUI:new("UI_current_get")a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())a.btn_quit=a._panel:getUIByName("Button_quit")a.btn_quit:setTitleText(
lang("ok"))a.btn_quit:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)a._lb_name=a._panel:getUIByName("Label_name")a._panel_arm_icon
=a._panel:getUIByName("Panel_arm_icon")a._img_arm_name=a._panel:getUIByName("Image_equipName")a._panel_hero_icon=a._panel:getUIByName(
"Panel_hero_icon")a._img_get=a._panel:getUIByName("Image_backplane")a._img_shadow=a._panel:getUIByName("Image_shadow")a._img_shadow:setVisible(
false)a._panel_bg=CCLayerColor:create(ccc4(0,0,0,255),g.config.fixSize.width,768)a._panel_bg:setColor(ccc3(0,0,0))a._panel_bg:setPosition(
ccp(0,-64))a._panel:addNode(a._panel_bg,0)a._panel_bg:setVisible(false)a._img_arm_name:setVisible(false)local b=a._panel:getUIByName(
"Button_detail")if a._hide_btn then b:setVisible(false)b:setTouchEnabled(false)end a.btn_quit:setTouchEnabled(false)end
function updateArmBigIcon(a)a:clearArmBigIcon()if not a._id then return end a._img_shadow:setVisible(true)local b=g.itemFactory:getItemTypeByTid(
a._id)local c=""local d=1 if b==g.itemConsts.ITEM_TYPE_PET then local e=g.databaseManager.petInfoReader:getRowById(a._id)
a._arm_big_icon=PetArmatureView:new()local f=ccp(a._panel_arm_icon:getPosition())local h=ccp(a._panel_hero_icon:getPosition())
local i=e["lh_id"]local j=h.y-f.y if i then a._arm_big_icon:addLihui(i)else local k=e["motion_id"]a._arm_big_icon:addArmature(
k)j=j+50 end a._arm_big_icon:setPositionY(j)a._panel_arm_icon:addChild(a._arm_big_icon)d=e["quality"]c=e["name"]elseif b
==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then local l=g.databaseManager.godAnimalInfoReader:getRowById(a._id)a._arm_big_icon=
GodAnimalArmatureView:new()local m=ccp(a._panel_arm_icon:getPosition())local n=ccp(a._panel_hero_icon:getPosition())
local o=l["lh_id"]local p=n.y-m.y if o then a._arm_big_icon:addLihui(o)else local q=l["motion_id"]a._arm_big_icon:addArmature(
q)p=p+50 end a._arm_big_icon:setPositionY(p)a._panel_arm_icon:addChild(a._arm_big_icon)d=l["quality"]c=l["name"]elseif a._supportsTopAnimal
and b==g.itemConsts.ITEM_TYPE_TOP_ANIMAL then local r=g.databaseManager.topAnimalInfoReader:getRowById(a._id)a._arm_big_icon
=TopAnimalArmatureView:new()local s=ccp(a._panel_arm_icon:getPosition())local t=ccp(a._panel_hero_icon:getPosition())
local u=r["lh_id"]local v=t.y-s.y if u then a._arm_big_icon:addLihui(u)else local w=r["motion_id"]a._arm_big_icon:addArmature(
w)v=v+50 end a._arm_big_icon:setPositionY(v)a._panel_arm_icon:addChild(a._arm_big_icon)d=r["quality"]c=r["name"]elseif b
==g.itemConsts.ITEM_TYPE_YANWU then a._arm_big_icon=YanWuItemBigIcon:new()a._arm_big_icon:setTemplateId(a._id)a._panel_arm_icon:addChild(
a._arm_big_icon)local x=g.itemFactory:getItemTypeByTid(a._id)if x and g.itemConsts.ITEM_TYPE_ARM==x then local y=ccp(0,
20)a._arm_big_icon:setPosition(y)end c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.ITEM,a._id)d=g.priceIconFactory:getPriceQualityByTypeAndID(
g.priceTypeConst.ITEM,a._id)else a._arm_big_icon=BaseItemBigIcon:new()a._arm_big_icon:setTemplateId(a._id)a._panel_arm_icon:addChild(
a._arm_big_icon)local z=g.itemFactory:getItemTypeByTid(a._id)if z and g.itemConsts.ITEM_TYPE_ARM==z then local A=ccp(0,
20)a._arm_big_icon:setPosition(A)end c=g.priceIconFactory:getPriceNameByTypeAndID(g.priceTypeConst.ITEM,a._id)d=g.priceIconFactory:getPriceQualityByTypeAndID(
g.priceTypeConst.ITEM,a._id)end if a._number and a._number>1 then c=string.format("%sx%s",c,a._number)end local B=ccc3(g.qualityColourConst.getColourByQualityId(
d))a._quality=d a._lb_name:setText(c)a._lb_name:setColor(B)a._effectSoundId=AudioEngine.playEffectByID(g.soundConst.SOUND_ITEM_HECHENG)
end function playArmShowEffect(a)local b=g.itemFactory:getItemTypeByTid(a._id)if b==g.itemConsts.ITEM_TYPE_PET then a:playNormalItemShowEffect()
else a:playNormalItemShowEffect()end end function playNormalItemShowEffect(a)a:updateArmBigIcon()local b=g.itemFactory:getItemTypeByTid(
a._id)if a._arm_big_icon then local c=a._panel_arm_icon local d=ccp(c:getPosition())a:createArmature("baowuhuodeTX_up",a._panel,
d,3)c:setScale(0)local e=0.08 local f=CCScaleTo:create(e,1)local h=0.04 local i=CCScaleTo:create(h,2)local j=0.8 local k
=CCArray:create()k:addObject(CCScaleTo:create(j,2.2))k:addObject(CCRotateTo:create(j,-4))k:addObject(CCMoveBy:create(j,
ccp(0,20)))local l=CCRotateTo:create(j,0)local m=0.01 local n=CCArray:create()n:addObject(CCScaleTo:create(m,1))n:addObject(
CCRotateTo:create(m,0))n:addObject(CCMoveBy:create(m,ccp(0,-20)))local o=CCArray:create()o:addObject(f)o:addObject(i)o:addObject(
CCSpawn:create(k))o:addObject(CCCallFunc:create(function()a._panel_bg:setVisible(true)end))o:addObject(CCSpawn:create(n))
o:addObject(CCCallFunc:create(function()a._drawSoundId=AudioEngine.playEffectByID(g.soundConst.SOUND_TX_GET_HERO)a:createArmature(
"baowuhuodeTX_down",a._panel,d,3,function()end)g.motionManager:shakeScreen(a._panel,2,3,nil,nil,function()if g.itemConsts.ITEM_TYPE_PET
~=b and g.itemConsts.ITEM_TYPE_GOD_ANIMAL~=b and(not a._supportsTopAnimal or g.itemConsts.ITEM_TYPE_TOP_ANIMAL~=b)then a._arm_big_icon:playFloat()
end g.util:performWithDelay(a,function()a:playNameEffect()end,0.5)end)a._panel_bg:setVisible(false)end))c:runAction(
CCSequence:create(o))a._hechengSoundId=AudioEngine.playEffectByID(g.soundConst.SOUND_ITEM_HECHENG)end end function
playCounsellorShowEffect(a)local b=g.databaseManager.counsellorInfoReader:getRowById(a._id)a:removeHeroArmature()local c
=g.databaseManager.heroReader:getInfoById(b.hero_id)a._hero_motion_id=b["motion_id"]if a._hero_motion_id then local d={
type=g.modelConst.MT_NPC,motion_id=a._hero_motion_id,npcData={},is_scale=c["is_scale"]}a._hero_armature=g.actionDisplayManager:getActionSprite(
d)a._hero_armature:setScale(1.25)a._panel_hero_icon:addNode(a._hero_armature)local e=b.quality local f=ccc3(g.qualityColourConst.getColourByQualityId(
e))a._quality=e a._lb_name:setColor(f)local h=b["name"]if a._number and a._number>1 then h=string.format("%sx%s",h,a._number)
end a._lb_name:setText(h)local i=nil local j=b["draw_sound"]if j then a._drawSoundId=AudioEngine.playEffectByID(j)end
end g.util:performWithDelay(a,function()a:playNameEffect()end,0.2)end function playHeroShowEffect(a)local b=g.databaseManager.heroReader:getInfoById(
a._id)a:initHeroArmature()local c=b.init_quality if c>=g.itemQualityConst.ITEN_QUALITY_ORANGE then local d=function()g.util:performWithDelay(
a,function()a:playNameEffect()end,0.2)end local e=b["zhanshi_lihui"]local f=g.panelNameConst.raffleHighHeroPanel if e
then f=g.panelNameConst.raffleHighHeroPanelRaffle end g.moduleManager.open(f,{a._id,nil,d,mul=true,black_bg=false,audio=
false})else a:playHeroShadowEffect()end end function playHeroShadowEffect(a)local b=ccp(568,300)local c0=g.databaseManager.heroReader:getInfoById(a._id)if not a._hero_armature or not c0 or not c0.all_pic or c0.all_pic==""then if a._hero_armature then a._hero_armature:setVisible(true)end g.util:performWithDelay(a,function()a:playNameEffect()end,0.2)return end a._hero_armature:setVisible(
false)local c=function()local c=g.databaseManager.heroReader:getInfoById(a._id)local d=CCSprite:create(string.format(
"%s%s.png",g.resPathConst.GameImage,c.all_pic))a._panel:addNode(d)d:setAnchorPoint(ccp(0.5,0.5))d:setPosition(b)d:setScale(
0.7)d:setZOrder(3)local e=CCSprite:create(string.format("%s%s.png",g.resPathConst.GameImage,c.all_pic))e:setAnchorPoint(
ccp(0.5,0.5))e:setPosition(b)e:setScale(0.7*2.75)e:setOpacity(0.3*255)e:setZOrder(4)a._panel:addNode(e)local f=CCArray:create()
f:addObject(CCScaleTo:create(4/60,4*0.5))f:addObject(CCScaleTo:create(32/60,4.2*0.5))f:addObject(CCEaseBounceOut:create(
CCScaleTo:create(4/60,1.2)))local h=function()d:removeFromParentAndCleanup(true)a._effectSoundId=AudioEngine.playEffectByID(
g.soundConst.SOUND_TX_GET_HERO)local c=a:createArmature("baowuhuodeTX_down",a._panel,b,4)if a._hero_armature then a._hero_armature:setVisible(
true)end g.motionManager:shakeScreen(a._panel,2,3,nil,nil,function()g.util:performWithDelay(a,function()a:playNameEffect()
end,0.5)end)end f:addObject(CCCallFunc:create(h))d:runAction(CCSequence:create(f))local i=CCArray:create()i:addObject(
CCScaleTo:create(8/60,4.64*0.7))i:addObject(CCScaleTo:create(26/60,5.15*0.7))local j=function()e:runAction(CCSpawn:createWithTwoActions(
CCFadeTo:create(8/60,1),CCScaleTo:create(8/60,7.1)))end i:addObject(CCCallFunc:create(j))local k=function()e:removeFromParentAndCleanup(
true)end i:addObject(CCCallFunc:create(k))e:runAction(CCSequence:create(i))end local d=CCArray:create()d:addObject(
CCDelayTime:create(3/60))d:addObject(CCCallFunc:create(c))a:runAction(CCSequence:create(d))a:createArmature(
"baowuhuodeTX_up",a._panel,b,5)a._hechengSoundId=AudioEngine.playEffectByID(g.soundConst.SOUND_ITEM_HECHENG)end function
initHeroArmature(a)a:removeHeroArmature()local b=g.databaseManager.heroReader:getInfoById(a._id)if not b then return end local d=b.init_quality or 4 local e=ccc3(g.qualityColourConst.getColourByQualityId(d))a._quality=d a._lb_name:setColor(
e)local f=b["name"]or""if a._number and a._number>1 then f=string.format("%sx%s",f,a._number)end a._lb_name:setText(f)a._hero_motion_id=b[
"motion_id"]if a._hero_motion_id and a._hero_motion_id~=""then local c={type=g.modelConst.MT_NPC,motion_id=a._hero_motion_id,npcData={},is_scale=
b["is_scale"]}a._hero_armature=g.actionDisplayManager:getActionSprite(c)if a._hero_armature then a._hero_armature:setScale(1.8)a._panel_hero_icon:addNode(
a._hero_armature)end local i=b["draw_sound"]if i then a._drawSoundId=AudioEngine.playEffectByID(i)end end end function
playArmFloatEffect(a)a._arm_big_icon:setPosition(ccp(0,0))a._arm_big_icon:stopAllActions()local b=1 local c=10 local d=
CCMoveBy:create(b,ccp(0,c))local e=CCMoveBy:create(b,ccp(0,-c))local f=CCArray:create()f:addObject(d)f:addObject(e)a._arm_big_icon:runAction(
CCRepeatForever:create(CCSequence:create(f)))end function playNameEffect(a)a._img_arm_name:setVisible(true)a._img_arm_name:setScale(
4)local b=0.1 local c=CCArray:create()c:addObject(CCScaleTo:create(b,1))a._img_arm_name:runAction(CCSequence:create(c))g.guideManager:register(
a)if g.guideManager:getCurStepName()=="DialogPanel"then g.alertSuspend:showAlert(lang("qw_39"))end a.btn_quit:setTouchEnabled(
true)local d=g.soundConst.SOUND_ARENA_DEFEATED a._nameSoundId=AudioEngine.playEffectByID(d)if g.priceTypeConst.ITEM==a._type
then if a._quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE then AudioEngine.playEffectByID(495)end end end function
detailHandler(a)if not a._id then return end if g.priceTypeConst.HERO==a._type then g.moduleManager.open(g.panelNameConst.heroInfoTips,{
hid=a._id})elseif g.priceTypeConst.ITEM==a._type then local b=g.itemFactory:getItemTypeByTid(a._id)if b then if g.itemConsts.ITEM_TYPE_ARM
==b then g.moduleManager.open(g.panelNameConst.armInfoPopPanel,{tid=a._id})elseif g.itemConsts.ITEM_TYPE_TREASURE==b
then g.moduleManager.open(g.panelNameConst.armInfoPopPanel,{tid=a._id})elseif g.itemConsts.ITEM_TYPE_AWAKE==b then g.moduleManager.open(
g.panelNameConst.awakePopPanel,{tid=a._id})elseif g.itemConsts.ITEM_TYPE_SPIRIT==b then g.moduleManager.open(g.panelNameConst.spiritPopPanel,{
tid=a._id})elseif g.itemConsts.ITEM_TYPE_PET==b then g.moduleManager.open(g.panelNameConst.petInfoTips,{petId=a._id})
elseif g.itemConsts.ITEM_TYPE_GOD==b then g.moduleManager.open(g.panelNameConst.godPopPanel,{godId=a._id})elseif g.itemConsts.ITEM_TYPE_GOD_ANIMAL
==b then g.moduleManager.open(g.panelNameConst.godAnimalPanel,{godAnimalId=a._id})elseif g.itemConsts.ITEM_TYPE_BROCHURE
==b then g.moduleManager.open(g.panelNameConst.brochureInfoTips,{brochureId=a._id})elseif g.itemConsts.ITEM_TYPE_COUNSELLOR
==b then g.moduleManager.open(g.panelNameConst.counsellorDetailPanel,{a._id,1})elseif g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM
==b then local c=require("game.struct.item.CounsellorArmItem"):new()c:initDataByTid(a._id)g.moduleManager.open(g.panelNameConst.counsellorArmInfoPanel,
c)elseif g.itemConsts.ITEM_TYPE_SOUL_STONE==b then local d=require("game.struct.item.SoulStoneItem"):new()d:initDataByTid(
a._id)g.moduleManager.open(g.panelNameConst.soulStoneMainPanel,{item=d,is_other_view=true})elseif g.itemConsts.ITEM_TYPE_SOUL_JADE
==b then local e=require("game.struct.item.SoulJadeItem"):new()e:initDataByTid(a._id)g.moduleManager.open(g.panelNameConst.soulJadeMainPanel,{
item=e,is_other_view=true})elseif a._supportsTopAnimal and g.itemConsts.ITEM_TYPE_TOP_ANIMAL==b then g.moduleManager.open(
g.panelNameConst.topAnimalPanel,{topAnimalId=a._id})end end end end _B(_M,"getSkillDes",6081)function getSkillValue(a,b,
c)local d="function fun(level,hero_level,hero_progress_level) local data %s return data end return fun"d=string.format(d,
b)local e=g.mainData.herosData:getHeroInfo(a._hid)local f=loadstring(d)()if e then return f(e:getSkillLevel(c),e["level"],
e["evolve_level"])else return f(1,1,0)end end function quitHandler(a)local b=a._call_back if a.guideFlag==true then g.guideManager:nextStep(
a._guideDto)g.moduleManager.close(g.panelNameConst.bagSoulPanel)end a:close()if b then b()end end function
quitHeroInfoPanel(a)a._panel_hero:setVisible(false)end function createTabSound(a)local b={}b["Button_quit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_detail"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end function createEventTable(a)local b={}b["Button_detail"]
=function()a:detailHandler()end b["Button_quit"]=function()a:quitHandler()end return b end function getName(a)return g.panelNameConst.gainSignalItemShowPanel
end function createArmature(a,b,c,d,e,f)if b and c then d=d or ccp(0,0)e=e or 0 local g=CCArmature:create(b)g:setPosition(
d)local h=g:getAnimation()c:addNode(g,e)h:playWithIndex(0)h:setMovementEventCallFunc(function(a,b,c)if 1==b then g:removeFromParentAndCleanup(
true)if f then f()end end end)return g end end function guideProcess(a,b)a._guideDto=b a.btn_quit=a._panel:getUIByName(
"Button_quit")a.guideFlag=true a:_guideLogic(a.btn_quit)end _B(_M,"_guideLogic",7382,"guideClear",108)function
getGuideName(a)return"GainSignalItemShowPanel"end end)_R("game/modules/uiModule/ImageIntroductionPanel",function(...)
module(...,_SU"BasePanel",_PS)function ctor(a,b,c)super.ctor(a,b)if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor
=true end return end if not c then Logger.showFatal("未传说明数据")end a.initData=c a:_initLayout()a:updateCheckLayer()a:setOutSideClose(
true)end function _initLayout(a)a.panel=g.baseJsonUI:new("UI_current_imageIntroduction")a:addWidget(a.panel)a.title=a.panel:getUIByName(
"Label_title")a.introImg=a.panel:getUIByName("Image_introduction")a.leftBtn=a.panel:getUIByName("Button_left")a.rightBtn
=a.panel:getUIByName("Button_right")a.panel_check=a.panel:getUIByName("Panel_check")a.check_box=a.panel:getUIByName(
"CheckBox_8")g.util.addLabelStrokeHex(a.title,"2d1a08",1)a.configData=g.databaseManager.imageIntroductionReader:getRowById(
a.initData)a:refreshInfo(1)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
function updateCheckLayer(a)a.panel_check:setVisible(false)end function createTabEvent(a)local b={}b["Button_left"]=
function()a:refreshInfo(a.index-1)end b["Button_right"]=function()a:refreshInfo(a.index+1)end return b end _B(_M,
"createTabSound",3366)function refreshInfo(a,b)a.index=b if a.index==1 then a.leftBtn:setVisible(false)else a.leftBtn:setVisible(
true)end if a.index==a.configData.total_num then a.rightBtn:setVisible(false)else a.rightBtn:setVisible(true)end local c
=a.configData["introduction_"..a.index]a.introImg:loadTexture(string.format("%sbig/%s",g.resPathConst.PublicSource,c))
end function getName(a)return g.panelNameConst.imageIntroductionPanel end end)_R(
"game/modules/uiModule/ImageIntroductionTagPanel",function(...)module(...,_SM"uiModule.ImageIntroductionPanel",_PS)
function dispose(a)a._is_show_check=nil a.initData=nil a._call_back=nil super.dispose(a)end function ctor(a,b,c)super.ctor(
a)if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end if not c then Logger.showFatal(
"未传说明数据")end a.initData=c["id"]a._is_show_check=c["show_check"]a._call_back=c["call_back"]a:_initLayout()a:updateCheckLayer()
a:setOutSideClose(true)end function updateCheckLayer(a)a.panel_check:setVisible(a._is_show_check)end function
clickOutSideHandler(a)local b=a.check_box:getSelectedState()local c=a._call_back a:close()if c then c(b)end end function
checkBoxHandler(a)local b=a.check_box:getSelectedState()a.check_box:setSelectedState(not b)end function createTabEvent(a)
local b={}b["Button_left"]=function()a:refreshInfo(a.index-1)end b["Button_right"]=function()a:refreshInfo(a.index+1)end
b["Panel_check"]=function()a:checkBoxHandler()end return b end function createTabSound(a)local b={}b["Button_left"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
b["Button_right"]=g.soundConst.SOUND_CHANGE_PAGE_BTN b["Panel_check"]=g.soundConst.SOUND_SELECTED b["CheckBox_8"]=g.soundConst.SOUND_SELECTED
return b end function getName(a)return g.panelNameConst.imageIntroductionTagPanel end end)_R(
"game/modules/uiModule/IntroductionPanel",function(...)module(...,_SU"BasePanel",_PS)_B(_M,"ctor",4024)function
_initLayout(a)a.panel=g.baseJsonUI:new("UI_current_introduction")a:addWidget(a.panel)a.title=a.panel:getUIByName(
"Label_title")a.contentLV=a.panel:getUIByName("ListView_content")a.contentLV:setDirection(SCROLLVIEW_DIR_VERTICAL)g.util.addLabelStrokeHex(
a.title,"2d1a08",1)local b=g.databaseManager.introductionReader:getRowById(a.initData)for c=1,b.total_num do local d=
Label:create()d:setText(b[string.format("introduction_%d",c)])d:setColor(ccc3(0xce,0xba,0xad))d:setFontSize(22)d:setFontName(
"FZDHTJW--GB1-0")local e=d:getSize()local f=math.ceil(e.width/660)local h=f*25+16 d:setSize(CCSize(660,h))d:ignoreContentAdaptWithSize(
false)a.contentLV:pushBackCustomItem(d)end a:setOutSideClose(true)end _B(_M,"getName",435)end)_R(
"game/modules/uiModule/ResourcesFreeCombineUI",function(...)module(...,_SU"BaseUI",_PS)ResourcesCell=_RM
"uiModule.resourcesUI.ResourcesCell"_B(_M,"createInstance",239,"ctor",2802)function regInfo(a,b,c,d)a._gap=c or 24 a._data
=b or{g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}a:_recycleCells()a._cellArr={}local e=0 a._width
=0 a._height=0 for f,h in ipairs(a._data)do local i=a:_createCell()i:resetData(h,(type(d)=="table"and{d[f]}or{d})[1])i:setPositionX(
e)i:setPositionY(0)a._height=i:getSize().height a._width=e+i:getSize().width e=e+i:getSize().width+a._gap a._cellArr[f]=
i end a:setPosition(ccp((g.config.fixSize.width-a._width-11),595))end _B(_M,"_createCell",5926,"_recycleCells",5733,
"setPosition",3612,"setPositionY",3388)function setPositionX(a,b)a._container:setPositionX(b)end function getOriginalY(a)
return a._oriY end function getPositionY(a)return a._container:getPositionY()end function getPositionX(a)return a._container:getPositionX()
end function getPosition(a)return a._container:getPosition()end function getSize(a)return CCSize(a._width,a._height)end
_B(_M,"_clearAllCells",4860,"backShow",2107)function dispose(a)a:_clearAllCells()super.dispose(a)end end)_R(
"game/modules/uiModule/functionOpen/FunctionOpenPanel",function(...)module(...,_SU"BasePanel",_PS)copyProxy=_RM(
"copy.CopyProxy"):ins()UIEffectUtil=_RU"UIEffectUtil"xingongnengkaiqi_zi="common/xingongnengkaiqi_zi"
xingongnengkaiqi_guangzhuan="common/xingongnengkaiqi_guangzhuan"xingongnengkaiqi_guangzhuan1=
"common/xingongnengkaiqi_guangzhuan1"xingongnengkaiqi_baoguang="common/xingongnengkaiqi_baoguang"xingongnengkaiqi_huxi=
"common/xingongnengkaiqi_huxi"function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end local d=g.databaseManager.openSwitchReader:getInfoById(c.id)a._id=d.id a._icon
=d.icon a._linkId=d.link_target_id a._linkData=d.link_target_data a:loadRes()a:_initLayout()a:setBlackBg()AudioEngine.playEffectByID(
g.soundConst.SOUND_TX_GET_HERO)end _B(_M,"loadRes",4603,"removeRes",4606)function _initLayout(a)a._layout=g.baseJsonUI:new(
"UI_levelup_functionOpen")a:addWidget(a._layout)a._layout:addEvent(a:_createEvents())a._layout:addTouchBeginSoundMap(a:createTabSound())
a.Image_title=a._layout:getUIByName("Image_title")a.Label_word=a._layout:getUIByName("Label_word")a.Image_bg=a._layout:getUIByName(
"Image_bg")a.Button_cancel=a._layout:getUIByName("Button_cancel")a.Button_jump=a._layout:getUIByName("Button_jump")a.panel_cut
=a._layout:getUIByName("Panel_cut")local b=a._layout:getUIByName("Button_cancel")b:setTitleText(lang("translate_329"))b:enableTitleStroke(
ccc3(0x82,0x23,0x0f),2,true)b=a._layout:getUIByName("Button_jump")b:setTitleText(lang("translate_330"))b:enableTitleStroke(
ccc3(0x82,0x23,0x0f),2,true)a._iconImg=a._layout:getUIByName("Image_pic")local c=string.format("%s%s%s.png",g.resPathConst.PublicSource,
"main_button/",a._icon)a._iconImg:loadTexture(c)a:startMotion()end function startMotion(a)local b=function()g.guideManager:register(
a)end UIEffectUtil:playScaleToAndFadeIn(a.Image_bg,4,15,0.1,1)UIEffectUtil:playScaleToAndFadeIn(a.Image_title,18,25,0.1,
1)UIEffectUtil:playArmatureOnce("xingongnengkaiqi_zi",nil,ccp(0,8),25,a.Image_title,0)UIEffectUtil:playArmature(
"xingongnengkaiqi_guangzhuan",nil,ccp(275,0),24,a.panel_cut,-3)UIEffectUtil:playArmatureOnce(
"xingongnengkaiqi_guangzhuan1",nil,ccp(0,0),24,a.Image_title,-2)UIEffectUtil:playScaleToAndFadeIn(a._iconImg,35,45,2,1)
local c=function()AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)end UIEffectUtil:playArmatureOnce(
"xingongnengkaiqi_baoguang",nil,ccp(0,0),45,a._iconImg,-2,nil,c)UIEffectUtil:playArmature("xingongnengkaiqi_huxi",nil,
ccp(0,0),45,a._iconImg,-3)UIEffectUtil:playScaleToAndFadeIn(a.Label_word,46,50,0.1,1)UIEffectUtil:playScaleToAndFadeIn(a.Button_cancel,
52,60,0.1,1)UIEffectUtil:playScaleToAndFadeIn(a.Button_jump,52,60,0.1,1,b)end _B(_M,"_createEvents",4188)function
createTabSound(a)local b={}b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_jump"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b end function _cancleHandler(a)a:close()sendNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL)end _B(_M,"_link",
4249)function clear(a)a:removeRes()g.guideManager:nextStep(a._guideDto)g.guideManager:unregister(a)super.clear()end
function getName(a)return g.panelNameConst.functionOpenPanel end function getGuideName(a)return"FunctionOpenPanel"end
function guideProcess(a,b)Logger.showInfo("FunctionOpenPanel guideProcess")a._guideDto=b if b.subFlag==2 then a:_guideLogic(
a.Button_jump)end end _B(_M,"_guideLogic",7382,"guideClear",108)end)_R(
"game/modules/uiModule/getReward/SweepGetRewardPanel",function()return function(...)module(...,seeall("ui.BasePanel"),
package.seeall)ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")GainItemCell=require(
"game.modules.uiModule.GainItemCell")UIEffectUtil=require("ui.UIEffectUtil")function getName(self)return g.panelNameConst.sweepGetRewardPanel
end function dispose(self)self._listAdapter:dispose()self:_unloade()super.dispose(self)end function _loade(self)g.assetManager:loadRes(
"gainItem/dangewupinhuode")end function _unloade(self)g.assetManager:removeRes("gainItem/dangewupinhuode")end function
ctor(self,options,args)super.ctor(self,options,args)if type(args)~="table"then if self.abortCtor then self:abortCtor()
else self._closedDuringCtor=true end return end Logger.showTrace("=========%s",args)self:_loade()self._rewards=args.rewards
or{}self.score=args.score self._suerCb=args.sureCB self._title=args.title self:_initLayout()self:_setReward()end
function _initLayout(self)self._panel=g.baseJsonUI:new("UI_babelTower_sweep")self:addWidget(self._panel)self._panel:addEvent(
self:createTabEvent())self._panel:addTouchBeginSoundMap(self:createTabSound())self.Button_confirm=self._panel:getUIByName(
"Button_confirm")self.Label_title=self._panel:getUIByName("Label_title")self.Label_des_number=self._panel:getUIByName(
"Label_des_number")self.Button_confirm:enableTitleStroke(ccc3(0,0,0),1,true)self.Button_confirm:setVisible(false)self.ListView_main
=self._panel:getUIByName("ListView_main")self._listAdapter=ListViewWithBaseCellAdapter:new()self._listAdapter:regUI(self.ListView_main,
GainItemCell,130,10,4,130,20)if self._title then self.Label_title:setText(self._title)end end function _setReward(self)
local num=#self._rewards if num>0 and num<4 then local posx=self.ListView_main:getPositionX()+(self.ListView_main:getSize().width
-130*num-30*(num-1))/2 self.ListView_main:setPositionX(posx)end self._listAdapter:resetData(self._rewards)if num>0 then
local items=self._listAdapter:getShowAllCell()self:_moveMotion(items)else self.Button_confirm:setVisible(true)end if
self.score then self.Label_des_number:setText(self.score)end end function _moveMotion(self,items)self._listAdapter:setTouchMovedEnabled(
false)local endCbFn=function()self._listAdapter:setTouchMovedEnabled(true)g.util:performWithDelay(self,function()self.Button_confirm:setVisible(
true)end,0.15)end self:_showItemsByStep(items,endCbFn,0.15)end function _showItemsByStep(self,items,endCbFunc,delay)
local endCb=function()if#self._rewards>10 then self._listAdapter:scrollToPercent(100,1)else self.ListView_main:setTouchEnabled(
false)end if endCbFunc then endCbFunc()end end local leng=#items for i=1,leng do local item=items[i]item:setVisible(
false)end local show=function(item,continueFn)item:setVisible(true)local fn=function()local armature=UIEffectUtil:playArmatureOnce(
"dangewupinhuode",nil,ccp(90,72),1,item)AudioEngine.playEffectByID(400)armature:setScale(1.2)end UIEffectUtil:playFadeIn(
item,1,15,fn)g.util:performWithDelay(item,function()continueFn()end,delay)end local index=1 local continueFn=nil
continueFn=function()if leng<index then endCb()else show(items[index],continueFn)index=index+1 end end g.util:performWithDelay(
items[index],continueFn,delay)end function _btnConfirmHandler(self)local suerCb=self._suerCb self:close()if suerCb then
suerCb()end end function createTabEvent(self)local t={}t["Button_confirm"]=function()self:_btnConfirmHandler()end return
t end function createTabSound(self)local t={}t["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK return t end end end,
true)_R("game/modules/uiModule/resourcesUI/ResourcesCell",function()return function(...)module(...,_SU"BaseUI",_PS)
LinkTargetTypeConst=_RC"LinkTargetTypeConst"_B(_M,"createInstance",239,"ctor",129)function _initLayout(a)a._layout=g.baseJsonUI:new
"UI_current_source"a:addChild(a._layout)a._iconContainer=a._layout:getUIByName"Panel_icon"a._numLbl=a._layout:getUIByName
"Label_source"a._imgPuls=a._layout:getUIByName"Image_plus"a._bgImg=a._layout:getUIByName"Image_bg"g.util.addLabelStroke(
a._numLbl,ccc3(0x26,0x17,0x17),1)a._layout:addEvent(a:createTabEvent())a._layout:addTouchBeginSoundMap(a:createTabSound())
end function createTabSound(a)local b={}b.Image_bg=g.soundConst.SOUND_CHAT_SEND_BTN return b end function createTabEvent(
a)local b={}b.Image_bg=function(...)a:_link()end return b end function _link(a)if not a._onLink then return end if a._type
==g.priceTypeConst.COPPER then g.moduleManager.open(g.panelNameConst.buyCoinPanel)elseif a._type==g.priceTypeConst.GOLD
then g.moduleManager.open(g.panelNameConst.vipPanel)elseif a._type==g.priceTypeConst.EXECUTION then g.moduleManager.open(
g.panelNameConst.buyItemPopupPanel,{id=22102})elseif a._type==g.priceTypeConst.LUCKY_EGG_TICKET then local b=require
"game.modules.activity.actEightYears.ActEightYearsProxy":new()b:buyTicket()else local c,d=g.databaseManager.currentConfigReader:getBuyTokenCost()
local e=g.databaseManager.actWheelRankConfigReader:getCostByTimes(g.activityConst.ACT_WHEEL_RANK_TYPE_1,1)if a._type==g.priceTypeConst.ITEM
then if a._data[2]==15008 then g.moduleManager.open(g.panelNameConst.buyItemPopupPanel,{id=a._data[2]})elseif a._data[2]
==19901 then g.moduleManager.open(g.panelNameConst.actDailyFundDrawBatchBuyPanel,{id=a._data[2]})elseif a._data[2]==d
then local f=require"game.modules.raffle.RaffleProxy":new()f:openBuyTokenPanel(d)elseif a._data[2]==e[2]then local h=
require"game.modules.actPowerWheel.ActPowerWheelProxy":new()h:openBuyItemPanel(e[2])else g.moduleManager.open(g.panelNameConst.bagGuidePanel,{
type="item",data=a._data[2]})end else g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="res",data=a._type})end
end end _B(_M,"getSize",656,"clearData",2233)function _initBind(a,b,c)local d={}d[g.priceTypeConst.COPPER]={
changeHandler=a._copperChange,addBindable=function()g.mainData.userdata:bindSetter("copper",a._copperChange,a)end,
removeBindable=function()g.mainData.userdata:unbindSetter("copper",a)end}d[g.priceTypeConst.GOLD]={changeHandler=a._goldChange,
addBindable=function()g.mainData.userdata:bindSetter("gold",a._goldChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"gold",a)end}d[g.priceTypeConst.EXECUTION]={changeHandler=a._executionChange,addBindable=function()g.mainData.userdata:bindSetter(
"execution",a._executionChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("execution",a)end}d[g.priceTypeConst.ENERGY]
={changeHandler=a._energyChange,addBindable=function()g.mainData.userdata:bindSetter("energy",a._energyChange,a)end,
removeBindable=function()g.mainData.userdata:unbindSetter("energy",a)end}d[g.priceTypeConst.WORLDBOSS]={changeHandler=a._bossCoinChange,
addBindable=function()g.mainData.userdata:bindSetter("boss_coin",a._bossCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"boss_coin",a)end}d[g.priceTypeConst.ARENA_COIN]={changeHandler=a._arenaCoinChange,addBindable=function()g.mainData.userdata:bindSetter(
"arena_coin",a._arenaCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("arena_coin",a)end}d[g.priceTypeConst.FAME]
={changeHandler=a._fameChange,addBindable=function()g.mainData.userdata:bindSetter("fame",a._fameChange,a)end,
removeBindable=function()g.mainData.userdata:unbindSetter("fame",a)end}d[g.priceTypeConst.PET_COIN]={changeHandler=a._petCoinChange,
addBindable=function()g.mainData.userdata:bindSetter("pet_coin",a._petCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"pet_coin",a)end}d[g.priceTypeConst.TEAM_COIN]={changeHandler=a._worldTeamCoinChange,addBindable=function()g.mainData.userdata:bindSetter(
"world_team_coin",a._worldTeamCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"world_team_coin",a)end}d[g.priceTypeConst.AWAKEARM_COIN]={changeHandler=a._awakeArmCoinChange,addBindable=function()g.mainData.userdata:bindSetter(
"awakeArm_coin",a._awakeArmCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("awakeArm_coin",a)
end}d[g.priceTypeConst.CROSS_COIN]={changeHandler=a._crossBattleCoinChange,addBindable=function()g.mainData.userdata:bindSetter(
"world_person_score",a._crossBattleCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"world_person_score",a)end}d[g.priceTypeConst.LORDWAR_COIN]={changeHandler=a._lordwarCoinChange,addBindable=function()g.mainData.userdata:bindSetter(
"lordwar_coin",a._lordwarCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("lordwar_coin",a)end}
d[g.priceTypeConst.GODARM_COIN]={changeHandler=a._godarmCoinChange,addBindable=function()g.mainData.userdata:bindSetter(
"godarm_coin",a._godarmCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("godarm_coin",a)end}d[
g.priceTypeConst.GODANIMAL_COIN]={changeHandler=a._godAnimalCoinChange,addBindable=function()g.mainData.userdata:bindSetter(
"godanimal_coin",a._godAnimalCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("godanimal_coin",
a)end}d[g.priceTypeConst.HERO_SOUL]={changeHandler=a._heroSoulChange,addBindable=function()g.mainData.userdata:bindSetter(
"hero_soul",a._heroSoulChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("hero_soul",a)end}d[g.priceTypeConst.TOWER_COIN]
={changeHandler=a._towerCoinChange,addBindable=function()g.mainData.userdata:bindSetter("tower_coin",a._towerCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("tower_coin",a)end}d[g.priceTypeConst.BINGFU_COIN]={
changeHandler=a._bingfuCoinChange,addBindable=function()g.mainData.userdata:bindSetter("bingfu_coin",a._bingfuCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("bingfu_coin",a)end}d[g.priceTypeConst.GUILD_CONTRIBUTION]
={changeHandler=a._guildContributionChange,addBindable=function()g.mainData.userdata:bindSetter("guild_point",a._guildContributionChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("guild_point",a)end}d[g.priceTypeConst.ITEM]={
changeHandler=a._bagChange,addBindable=function()regNotification(g.noteConst.BAG_DATA_CHANGE,a._bagChange,a)end,
removeBindable=function()removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end}d[g.priceTypeConst.LUCKY_COIN]={
changeHandler=a._luckyCoinChange,addBindable=function()g.mainData.actHappyLotteryData:bindSetter("lucky_coin",a._luckyCoinChange,
a)end,removeBindable=function()g.mainData.actHappyLotteryData:unbindSetter("lucky_coin",a)end}d[g.priceTypeConst.HAPPY_LOTTERY_COIN]
={changeHandler=a._happyLotteryCoinChange,addBindable=function()g.mainData.actHappyLotteryData:bindSetter(
"happy_lottery_coin",a._happyLotteryCoinChange,a)end,removeBindable=function()g.mainData.actHappyLotteryData:unbindSetter(
"happy_lottery_coin",a)end}d[g.priceTypeConst.GOLDEN_CUP]={changeHandler=a._goldenCupChange,addBindable=function()g.mainData.actHappyLotteryData:bindSetter(
"golden_cup",a._goldenCupChange,a)end,removeBindable=function()g.mainData.actHappyLotteryData:unbindSetter("golden_cup",
a)end}d[g.priceTypeConst.COPPER_COIN]={changeHandler=a._copperCupChange,addBindable=function()g.mainData.actHappyLotteryData:bindSetter(
"copper_cup",a._copperCupChange,a)end,removeBindable=function()g.mainData.actHappyLotteryData:unbindSetter("copper_cup",
a)end}d[g.priceTypeConst.POTTERY_COIN]={changeHandler=a._potteryCupChange,addBindable=function()g.mainData.actHappyLotteryData:bindSetter(
"pottery_cup",a._potteryCupChange,a)end,removeBindable=function()g.mainData.actHappyLotteryData:unbindSetter(
"pottery_cup",a)end}d[g.priceTypeConst.BROCHURE_COIN]={changeHandler=a._brochureChange,addBindable=function()g.mainData.userdata:bindSetter(
"brochure_coin",a._brochureChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("brochure_coin",a)end}
d[g.priceTypeConst.BROCHURE_POINT]={changeHandler=a._brochurePointChange,addBindable=function()g.mainData.userdata:bindSetter(
"strategy",a._brochurePointChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("strategy",a)end}d[g.priceTypeConst.FC]
={changeHandler=a._fcChange,addBindable=function()g.mainData.userdata:bindSetter("fc",a._fcChange,a)end,removeBindable=
function()g.mainData.userdata:unbindSetter("fc",a)end}d[g.priceTypeConst.REBEL_COIN]={changeHandler=a._rebelCoinChange,
addBindable=function()g.mainData.userdata:bindSetter("rebel_coin",a._rebelCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"rebel_coin",a)end}d[g.priceTypeConst.STAR_SOUL_COIN]={changeHandler=a._starSoulChange,addBindable=function()g.mainData.userdata:bindSetter(
"star_soul",a._starSoulChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("star_soul",a)end}d[g.priceTypeConst.GRAIN]
={changeHandler=a._grainChange,addBindable=function()g.mainData.userdata:bindSetter("grain",a._grainChange,a)end,
removeBindable=function()g.mainData.userdata:unbindSetter("grain",a)end}d[g.priceTypeConst.HERO_LEGEND_COIN]={
changeHandler=a._heroLegendCoinChange,addBindable=function()g.mainData.userdata:bindSetter("hero_legend_coin",a._heroLegendCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("hero_legend_coin",a)end}d[g.priceTypeConst.LEGEND_BOOK_COIN]
={changeHandler=a._legendBookCoinChange,addBindable=function()g.mainData.userdata:bindSetter("legend_book_coin",a._legendBookCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("legend_book_coin",a)end}d[g.priceTypeConst.HUNT_DEER_COIN]
={changeHandler=a._huntDeerCoinChange,addBindable=function()g.mainData.userdata:bindSetter("huntdeer_coin",a._huntDeerCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("huntdeer_coin",a)end}d[g.priceTypeConst.SUPER_CHECK_IN_SCORE]
={changeHandler=a._superCheckInScoreChange,addBindable=function()g.mainData.userdata:bindSetter("superCheckInScore",a._superCheckInScoreChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("superCheckInScore",a)end}d[g.priceTypeConst.SPIRIT_COIN]
={changeHandler=a._spiritExpChange,addBindable=function()g.mainData.userdata:bindSetter("spirit_coin",a._spiritExpChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("spirit_coin",a)end}d[g.priceTypeConst.DARK_GOLD_COIN]={
changeHandler=a._darkGoldCoinChange,addBindable=function()g.mainData.userdata:bindSetter("darkgold_coin",a._darkGoldCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("darkgold_coin",a)end}d[g.priceTypeConst.SAVE_GOLD_COIN]
={changeHandler=a._saveGoldCoinChange,addBindable=function()g.mainData.activitySaveGoldData:bindSetter("_score",a._saveGoldCoinChange,
a)end,removeBindable=function()g.mainData.activitySaveGoldData:unbindSetter("_score",a)end}d[g.priceTypeConst.SAVE_GOLD_TICKET]
={changeHandler=a._saveGoldTicketChange,addBindable=function()g.mainData.activitySaveGoldData:bindSetter("_ticket",a._saveGoldTicketChange,
a)end,removeBindable=function()g.mainData.activitySaveGoldData:unbindSetter("_ticket",a)end}d[g.priceTypeConst.CLASSICWAR_COIN]
={changeHandler=a._classicWarCoinChange,addBindable=function()g.mainData.userdata:bindSetter("classic_war_coin",a._classicWarCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("classic_war_coin",a)end}d[g.priceTypeConst.BINGSHU_YANBINGYU]
={changeHandler=a._classicWarYanbingyuChange,addBindable=function()g.mainData.userdata:bindSetter("bingshu_coin",a._classicWarYanbingyuChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("bingshu_coin",a)end}d[g.priceTypeConst.DEVIL_COIN]={
changeHandler=a._devilCoinChange,addBindable=function()g.mainData.userdata:bindSetter("devil_coin",a._devilCoinChange,a)
end,removeBindable=function()g.mainData.userdata:unbindSetter("devil_coin",a)end}d[g.priceTypeConst.SOARING_COIN]={
changeHandler=a._soaringCoinChange,addBindable=function()g.mainData.userdata:bindSetter("soaring_coin",a._soaringCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("soaring_coin",a)end}d[g.priceTypeConst.GOD_ANIMAL_EXPLORE_COIN]
={changeHandler=a._godAnimalExploreCoinChange,addBindable=function()g.mainData.userdata:bindSetter(
"god_animal_explore_coin",a._godAnimalExploreCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"god_animal_explore_coin",a)end}d[g.priceTypeConst.NATIONALWAR_COIN]={changeHandler=a._nationalWarCoinChange,addBindable
=function()g.mainData.userdata:bindSetter("country_war_coin",a._nationalWarCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"country_war_coin",a)end}d[g.priceTypeConst.SKINCOIN_PURPLE]={changeHandler=a._skincoin_purplenChange,addBindable=
function()g.mainData.userdata:bindSetter("skincoin_purple",a._skincoin_purplenChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"skincoin_purple",a)end}d[g.priceTypeConst.SKINCOIN_ORANGE]={changeHandler=a._skincoin_orangeChange,addBindable=function()
g.mainData.userdata:bindSetter("skincoin_orange",a._skincoin_orangeChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"skincoin_orange",a)end}d[g.priceTypeConst.SKINCOIN_RED]={changeHandler=a._skincoin_redChange,addBindable=function()g.mainData.userdata:bindSetter(
"skincoin_red",a._skincoin_redChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("skincoin_red",a)
end}d[g.priceTypeConst.SKINCOIN_GOLD]={changeHandler=a._skincoin_goldChange,addBindable=function()g.mainData.userdata:bindSetter(
"skincoin_gold",a._skincoin_goldChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("skincoin_gold",a)
end}d[g.priceTypeConst.SKINCOIN_DARKGOLD]={changeHandler=a._skincoin_darkgoldChange,addBindable=function()g.mainData.userdata:bindSetter(
"skincoin_darkgold",a._skincoin_darkgoldChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"skincoin_darkgold",a)end}d[g.priceTypeConst.BINGO_STAR]={changeHandler=a._skincoin_bingoStarChange,addBindable=function()
g.mainData.actBingoData:bindSetter("star1_num",a._skincoin_bingoStarChange,a)end,removeBindable=function()g.mainData.actBingoData:unbindSetter(
"star1_num",a)end}d[g.priceTypeConst.BINGO_DOUBLESTAR]={changeHandler=a._skincoin_bingoDoubleStarChange,addBindable=
function()g.mainData.actBingoData:bindSetter("star2_num",a._skincoin_bingoDoubleStarChange,a)end,removeBindable=function()
g.mainData.actBingoData:unbindSetter("star2_num",a)end}d[g.priceTypeConst.UNIFY_WORLD_COIN]={changeHandler=a._skincoin_unifyorldCoinChange,
addBindable=function()g.mainData.userdata:bindSetter("unify_coin",a._skincoin_unifyorldCoinChange,a)end,removeBindable=
function()g.mainData.userdata:unbindSetter("unify_coin",a)end}d[g.priceTypeConst.FIRST_RIDE_COIN]={changeHandler=a._skincoin_firstRideCoinChange,
addBindable=function()g.mainData.userdata:bindSetter("first_ride_coin",a._skincoin_firstRideCoinChange,a)end,
removeBindable=function()g.mainData.userdata:unbindSetter("first_ride_coin",a)end}d[g.priceTypeConst.CROSS_GUILD_COIN]={
changeHandler=a._crossGuildCoinChange,addBindable=function()g.mainData.userdata:bindSetter("cross_guild_coin",a._crossGuildCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("cross_guild_coin",a)end}d[g.priceTypeConst.VOUCHER_COIN]
={changeHandler=a._voucherCoinChange,addBindable=function()g.mainData.userdata:bindSetter("voucher_coin",a._voucherCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("voucher_coin",a)end}d[g.priceTypeConst.QUSHUIYAN_SCORE]
={changeHandler=a._qushuiyanCoinChange,addBindable=function()g.mainData.userdata:bindSetter("qushuiyan_coin",a._qushuiyanCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("qushuiyan_coin",a)end}d[g.priceTypeConst.HUNSHIXILIAN_COIN]
={changeHandler=a._hunshixilianCoinChange,addBindable=function()g.mainData.userdata:bindSetter("hunshixilian_coin",a._hunshixilianCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("hunshixilian_coin",a)end}d[g.priceTypeConst.CROSSTECH_COIN]
={changeHandler=a._hunshiTechChange,addBindable=function()g.mainData.userdata:bindSetter("cross_guild_tech_coin",a._hunshiTechChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("cross_guild_tech_coin",a)end}d[g.priceTypeConst.SECRETPASS_SCORE]
={changeHandler=a._secretPassScoreCoinChange,addBindable=function()g.mainData.userdata:bindSetter("secret_pass_score",a._secretPassScoreCoinChange,
a)end,removeBindable=function()g.mainData.userdata:unbindSetter("secret_pass_score",a)end}d[g.priceTypeConst.EIGHT_YEARS_SCORE]
={changeHandler=a._activity8YearsScoreChange,addBindable=function()g.mainData.userdata:bindSetter(
"activity_8years_score",a._activity8YearsScoreChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"activity_8years_score",a)end}d[g.priceTypeConst.EIGHT_YEARS_EXCHANGE]={changeHandler=a._activity8YearsExchangeChange,
addBindable=function()g.mainData.userdata:bindSetter("activity_8years_exchange",a._activity8YearsExchangeChange,a)end,
removeBindable=function()g.mainData.userdata:unbindSetter("activity_8years_exchange",a)end}d[g.priceTypeConst.LUCKY_EGG_TICKET]
={changeHandler=a._activity8YearsLuckTicketChange,addBindable=function()g.mainData.actEightYearsData.luckEggData:bindSetter(
"lucky_ticket",a._activity8YearsLuckTicketChange,a)end,removeBindable=function()g.mainData.actEightYearsData.luckEggData:unbindSetter(
"lucky_ticket",a)end}d[g.priceTypeConst.EIGHT_YEARS_TICKET]={changeHandler=a._activity8YearsTurnTicketChange,addBindable
=function()g.mainData.actEightYearsData.turnTableData:bindSetter("wheel_ticket",a._activity8YearsTurnTicketChange,a)end,
removeBindable=function()g.mainData.actEightYearsData.turnTableData:unbindSetter("wheel_ticket",a)end}d[g.priceTypeConst.TIME_MACHINE_VOUCHER_COIN]
={changeHandler=a._timeMachineCoinChange,addBindable=function()g.mainData.userdata:bindSetter(
"time_machine_voucher_coin",a._timeMachineCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter(
"time_machine_voucher_coin",a)end}d[g.priceTypeConst.NINE_LUCKY_EGG_TICKET]={changeHandler=a._nineLuckyEggTicketChange,
addBindable=function()g.mainData.actNineYearsData:bindSetter("lucky_ticket",a._nineLuckyEggTicketChange,a)end,
removeBindable=function()g.mainData.actNineYearsData:unbindSetter("lucky_ticket",a)end}d[g.priceTypeConst.NINE_YEARS_COIN1]
={changeHandler=a._nineYearsCoin1Change,addBindable=function()g.mainData.actNineYearsData:bindSetter("year_coin",a._nineYearsCoin1Change,
a)end,removeBindable=function()g.mainData.actNineYearsData:unbindSetter("year_coin",a)end}d[g.priceTypeConst.NINE_YEARS_COIN2]
={changeHandler=a._nineYearsCoin2Change,addBindable=function()g.mainData.actNineYearsData:bindSetter("year_ticket",a._nineYearsCoin2Change,
a)end,removeBindable=function()g.mainData.actNineYearsData:unbindSetter("year_ticket",a)end}d[g.priceTypeConst.NINE_EDICT_COIN]
={changeHandler=a._nineEdictScoreChange,addBindable=function()g.mainData.actNineYearsData:bindSetter("edict_score",a._nineEdictScoreChange,
a)end,removeBindable=function()g.mainData.actNineYearsData:unbindSetter("edict_score",a)end}d[g.priceTypeConst.NINE_CAKE_COIN]
={changeHandler=a._ninePersonalScoreChange,addBindable=function()g.mainData.actNineYearsData:bindSetter("personal_score",
a._ninePersonalScoreChange,a)end,removeBindable=function()g.mainData.actNineYearsData:unbindSetter("personal_score",a)
end}d[g.priceTypeConst.IRON_GOLD_COIN]={changeHandler=a._ironGoldCoinChange,addBindable=function()g.mainData.userdata:bindSetter(
"iron_gold_coin",a._ironGoldCoinChange,a)end,removeBindable=function()g.mainData.userdata:unbindSetter("iron_gold_coin",
a)end}local e=d[b]if not e then return end a._removeBindable=e.removeBindable e.addBindable()e.changeHandler(a,nil,true)
a._changeHandler=e.changeHandler a._type=b end function _ninePersonalScoreChange(a)if not a._numLbl then return end
local b=g.mainData.actNineYearsData.personal_score b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end function
_ironGoldCoinChange(a)if not a._numLbl then return end local b=g.mainData.userdata:getIronGoldCoin()b=g.util.dealNumToWanStr(
b)a._numLbl:setText(b)end function _nineEdictScoreChange(a)if not a._numLbl then return end local b=g.mainData.actNineYearsData.edict_score
b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end function _nineLuckyEggTicketChange(a)if not a._numLbl then return end
local b=g.mainData.actNineYearsData.lucky_ticket b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end function
_nineYearsCoin1Change(a)if not a._numLbl then return end local b=g.mainData.actNineYearsData.year_coin b=g.util.dealNumToWanStr(
b)a._numLbl:setText(b)end function _nineYearsCoin2Change(a)if not a._numLbl then return end local b=g.mainData.actNineYearsData.year_ticket
b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end function _timeMachineCoinChange(a)if not a._numLbl then return end
local b=g.mainData.userdata.time_machine_voucher_coin a._numLbl:setText(b)end _B(_M,"_activity8YearsTurnTicketChange",
4626,"_activity8YearsLuckTicketChange",4625,"_hunshixilianCoinChange",4471,"_hunshiTechChange",4466,
"_qushuiyanCoinChange",4474,"_secretPassScoreCoinChange",4476,"_activity8YearsScoreChange",4458,
"_activity8YearsExchangeChange",4457,"backShow",1770)function _voucherCoinChange(a)if not a._numLbl then return end
local b=g.mainData.userdata:getVoucherCoin()a._numLbl:setText(b)end _B(_M,"_skincoin_unifyorldCoinChange",4484,
"_skincoin_firstRideCoinChange",4469,"_skincoin_bingoStarChange",4452,"_skincoin_bingoDoubleStarChange",4451,
"_skincoin_purplenChange",4480,"_skincoin_orangeChange",4479,"_skincoin_redChange",4481,"_skincoin_goldChange",4478,
"_skincoin_darkgoldChange",4477,"_nationalWarCoinChange",4472,"_spiritExpChange",4482,"_devilCoinChange",4648,
"_soaringCoinChange",4649,"_crossGuildCoinChange",4647,"_luckyCoinChange",4276,"_happyLotteryCoinChange",4275,
"_goldenCupChange",4274,"_copperCupChange",4273,"_potteryCupChange",4277,"_brochureChange",4463,"_brochurePointChange",
4464,"_fcChange",4278,"_grainChange",4279,"_heroLegendCoinChange",4280,"_legendBookCoinChange",4282,
"_huntDeerCoinChange",4281,"_superCheckInScoreChange",4455,"_rebelCoinChange",4475,"_darkGoldCoinChange",4467,
"_saveGoldCoinChange",4453,"_saveGoldTicketChange",4454,"_classicWarCoinChange",4465,"_classicWarYanbingyuChange",4461,
"_bagChange",4076,"_guildContributionChange",4456,"_towerCoinChange",4483,"_bingfuCoinChange",4460,"_heroSoulChange",
4470,"_arenaCoinChange",4459,"_fameChange",4468,"_petCoinChange",4473,"_worldTeamCoinChange",4485,"_awakeArmCoinChange",
4668,"_crossBattleCoinChange",4670,"_lordwarCoinChange",4674,"_godarmCoinChange",4673,"_godAnimalCoinChange",4671,
"_godAnimalExploreCoinChange",4672,"_bossCoinChange",4462,"_copperChange",4669,"_goldChange",4524,"_executionChange",
5407,"_energyChange",5406,"_starSoulChange",4525)function _showNumberAction(a,b,c,d,e,f)if not b or tolua.isnull(b)then
return end d=d or""a.srcNum=c local h=c if f then h=g.util.dealNumToWanStr(c)end b:setText(tostring(h)..d)end function
_showNumberAction2(a,b,c)local d=ui d=Label:create()b:addChild(d)local e=b:getSize()d:setFontSize(20)d:setText((c<0 and
c or"+"..c))d:setPosition(ccp(0,0))d:setAnchorPoint(ccp(.5,.5))g.util.addLabelStroke(d,ccc3(50,50,50),1)d:setScale(.25)
if c>0 then d:setColor(ccc3(0x2f,0xf1,0x35))else d:setColor(ccc3(0xdc,0x37,0x37))end local f=CCArray:create()f:addObject(
CCScaleTo:create(.2,1))f:addObject(CCMoveBy:create(.4,ccp(0,e.height*.5)))f:addObject(CCFadeOut:create(.2))f:addObject(
CCCallFuncN:create(function()if _G.__deferRemoveNodeSafe then _G.__deferRemoveNodeSafe(d)end end))d:runAction(CCSequence:create(
f))end function resetData(a,b,c)if tolua.isnull(a)then return end local d=a._removeBindable a._removeBindable=nil if d
then pcall(d)end if a._iconContainer and not tolua.isnull(a._iconContainer)then a._iconContainer:removeAllChildren()end
if a._imgPuls and not tolua.isnull(a._imgPuls)then a._imgPuls:setVisible(false)end a._data=b if type(a._data)=="table"
then a._onLink=a._data[3]or c else a._onLink=c end if a._bgImg and not tolua.isnull(a._bgImg)then a._bgImg:setTouchEnabled(
a._onLink and true or false)end local e local f=g.priceIconFactory if type(a._data)~="table"then if f then local h,i=
pcall(f.createIconById,f,a._data,0,0,g.priceTypeConst.TYPE_6)if h then e=i end end a:_initBind(a._data)else if f then
local j,k=pcall(f.createIconById,f,a._data[1],a._data[2],0,g.priceTypeConst.TYPE_6)if j then e=k end end a:_initBind(a._data[
1])end if e~=nil and not tolua.isnull(e)and a._iconContainer and not tolua.isnull(a._iconContainer)then if e.setBgVisible
then pcall(e.setBgVisible,e,false)end if e.addNode or e.setTouchEnabled then a._iconContainer:addChild(e)else a._iconContainer:addNode(
e)end end if a._onLink and a._imgPuls and not tolua.isnull(a._imgPuls)then a._imgPuls:setVisible(true)end end do local c
=_initBind function _initBind(a,b,d)if tolua.isnull(a)then return end local e=pcall(c,a,b,d)if not e then a._removeBindable
=nil end end local d=_showNumberAction function _showNumberAction(a,b,c,e,f,g)if not b or tolua.isnull(b)then return end
return d(a,b,tonumber(c)or c or 0,e or"",f,g)end function dispose(a)local b=a._removeBindable a._removeBindable=nil if g
and g.numberUtil and g.numberUtil.killAllMotions then pcall(g.numberUtil.killAllMotions,g.numberUtil)end if b then pcall(
b)end if super and super.dispose then pcall(super.dispose,a)end end end end end,true)_R(
"game/modules/uiModule/rewardFloat/RewardFloatItem",function(...)module(...,_SU"BaseListViewCell",_PS)function setData(a,
b)a:initLayout()a:setTouchEnabled(false)local c=g.priceIconFactory:createIconById_revert(b[1],b[2],b[3],g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_NONE,
true)if c and c.setTouchEnabled then pcall(c.setTouchEnabled,c,false)end a:addChild(c)super.setData(a,b)end _B(_M,"initLayout",212,"dispose",224)end)_R(
"game/modules/uiModule/rewardFloat/RewardFloatUI",function(...)module(...,_SU"BaseUI",_PS)RewardFloatItem=_RM
"uiModule.rewardFloat.RewardFloatItem"local function _disableTouchTree(n)if not n or(tolua and tolua.isnull and tolua.isnull(n))then return end local w=(tolua and tolua.cast and(tolua.cast(n,"Widget")or tolua.cast(n,"CCNode")))or n if w.setTouchEnabled then pcall(w.setTouchEnabled,w,false)end if w.getChildren then local ch=w:getChildren()if ch and ch.count then for idx=0,ch:count()-1 do local sub=ch:objectAtIndex(idx)if sub then _disableTouchTree(sub)end end end end end function ctor(a,b,c,d)a:_initLayout()a:_setData(b,c)local tl=g.layerManager and g.layerManager.tipsLayer if tl then local prev=tl._activeRewardFloatUI if prev and prev~=a and not(tolua and tolua.isnull and tolua.isnull(prev))then if prev.stopAllActions then pcall(prev.stopAllActions,prev)end pcall(prev.dispose,prev)end tl._activeRewardFloatUI=a tl:addChild(a)end AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)a:setOpacity(0)a:_runAction()end function _runAction(a)
local b=(g.config.fixSize.width-a._layout:getSize().width)/2 local c=(g.config.fixSize.height-a._layout:getSize().height)
/2 a:setPosition(ccp(b,c-100))local d=CCArray:create()local e=CCArray:create()local f=0.5 local h=CCFadeIn:create(f-0.30)
e:addObject(h)local i=CCMoveTo:create(f-0.30,ccp(b,c))d:addObject(i)d:addObject(CCDelayTime:create(1.0))e:addObject(
CCDelayTime:create(1.0))local j=CCMoveTo:create(f,ccp(b,c+170))local k=CCFadeOut:create(f)d:addObject(k)e:addObject(j)
local l=CCCallFunc:create(function(...)a:dispose()end)d:addObject(l)local m=CCSequence:create(d)a:runAction(m)a:runAction(
CCSequence:create(e))end function _setData(a,b,c,d)if c then a._desLab:setVisible(true)a._desLab:setText(c)a._itemContainer:setPosition(
ccp(-172,-90))end if not b then return end local e=80 local f=120 local g=20 local h=5 a._itemContainer:removeAllChildrenWithCleanup(
true)local i=0 local j=0 local k=0 for l,m in ipairs(b)do l=l-1 local n=l%h local o=math.floor(l/h)local p=
RewardFloatItem:new()p:setData(m)_disableTouchTree(p)a._itemContainer:addChild(p)local q=(e+g)*n local r=-o*(f+g)-f p:setPosition(ccp(q,r))
if q>i then i=q end if r<j then j=r end end i=i+e k=math.abs(j)local s=a._itemContainerParent:getSize()local t=(s.width-
i)*0.5 local u=(s.height+k)*0.5 a._itemContainer:setPosition(ccp(t,u))end function _initLayout(a)a:setTouchEnabled(false)a._layout=g.baseJsonUI:new(
"UI_current_rewardFloat")a:addChild(a._layout)a._itemContainerParent=a._layout:getUIByName("Panel_rewardContainer")a._desLab
=a._layout:getUIByName("Label_des")a._desLab:setVisible(false)a._itemContainer=Layout:create()a._itemContainer:setTouchEnabled(false)a._itemContainerParent:addChild(
a._itemContainer)_disableTouchTree(a._layout)local p59=a._layout:getUIByName("Panel_59")if p59 and p59.setTouchEnabled then p59:setTouchEnabled(false)end end function dispose(a)local tl=g.layerManager and g.layerManager.tipsLayer if tl and tl._activeRewardFloatUI==a then tl._activeRewardFloatUI=nil end if a:getParent()then a:removeFromParentAndCleanup(true)end end _B(_M,
"createInstance",239)end)_R("game/modules/uiModule/spendGold/SpendGoldNewPanel",function(...)module(...,_SU"BasePanel",
_PS)function ctor(a,b,c)super.ctor(a,b)a.isSelect=false a:_initLayout()if not c then a._tips1:setText(lang(
"translate_607"))a._tips2:setText(lang("translate_607"))else a._cancleCb=c.cancelCb a._sureCb=c.sureCb a._checkCb=c.checkCb
a._spendNum=c.spendNum or 0 a._tips1:setText(c.tip1 or"")a._tips2:setText(c.tip2 or"")if c.cancelBtnText then a._cancelBtn:setTitleText(
c.cancelBtnText)end if c.sureBtnText then a._sureBtn:setTitleText(c.sureBtnText)end if c.isBlackBg==true then a:setBlackBg(
not c.isBlackBg)end if(c.richText)then a:addRichText(c.richText)end if c.bCheck==nil then a.checkBg:setVisible(false)
else a.checkBg:setVisible(true)a:setSelect(c.bCheck)if c.checkStr then a.checkLab:setText(c.checkStr)end end end a:setOutSideClose(
true)end _B(_M,"addRichText",6222)function _initLayout(a)a.panel=g.baseJsonUI:new("UI_current_buy_new")a:addWidget(a.panel)
a.panel:addEvent(a:_createEvents())a.panel:addTouchBeginSoundMap(a:createTabSound())a._tips1=a.panel:getUIByName(
"Label_content1")a._tips2=a.panel:getUIByName("Label_content2")a._cancelBtn=a.panel:getUIByName("Button_cancel")a._cancelBtn:setTitleText(
lang("friend_19"))a._sureBtn=a.panel:getUIByName("Button_confirm")a._sureBtn:setTitleText(lang("friend_18"))a._sureBtn:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a._cancelBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)local b=nil b=a.panel:getUIByName(
"Label_title")g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))a.checkBg=a.panel:getUIByName("Image_checkBg")a.checkImg=a.panel:getUIByName(
"Image_check")a.checkLab=a.panel:getUIByName("Label_checkWord")end function setSelect(a,b)a._bCheck=b a.checkImg:setVisible(
b)end function _selectHandler(a)a:setSelect(not a._bCheck)end function _createEvents(a)local b={}b["Button_cancel"]=
function()a:_cancelHandler()end b["Button_confirm"]=function()a:_sureBtnHandler()end b["Image_checkBg"]=function()a:_selectHandler()
end return b end function createTabSound(a)local b={}b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_checkBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"_cancelHandler",1769,"_sureBtnHandler",6012,"clear",2)function dispose(a)if a._checkCb then a._checkCb(a._bCheck)
end super.dispose(a)end function getName(a)return g.panelNameConst.spendGoldNewPanel end end)_R(
"game/modules/uiModule/spendGold/SpendGoldPanel",function(...)module(...,_SU"BasePanel",_PS)CrossBattleProxy=_RM
"crossBattle.CrossBattleProxy"function ctor(a,b,c)a.crossBattleProxy=CrossBattleProxy:ins()super.ctor(a,b)a:_initLayout()
if not c then a._tips1:setText(lang("translate_607"))a._tips2:setText(lang("translate_607"))else a._cancleCb=c.cancelCb
a._sureCb=c.sureCb a._selectCb=c.selecteCb a._spendNum=c.spendNum or 0 a.alertType=c.alertType a._tips1:setText(c.tip1
or"")a._tips2:setText(c.tip2 or"")if c.cancelBtnText then a._cancelBtn:setTitleText(c.cancelBtnText)end if c.sureBtnText
then a._sureBtn:setTitleText(c.sureBtnText)end if c.isBlackBg==true then a:setBlackBg(not c.isBlackBg)end if(c[
"richText"])then a:addRichText(c["richText"])end if a.alertType==1 then a.pl_box:setVisible(true)a.ck_box:setSelectedState(
false)if c.checkTips then a._boxTips:setText(c.checkTips)end end end a:setOutSideClose(true)end _B(_M,"addRichText",6221,
"_initLayout",8006,"_createEvents",4187,"createTabSound",4373,"_cancelHandler",1769,"_sureBtnHandler",6012,"clear",2)
function dispose(a)if a.alertType==1 and a.ck_box:getSelectedState()==true then a.crossBattleProxy.angry_flag=1 if a._selectCb
then a._selectCb(true)end end end _B(_M,"getName",473)end)_R("game/modules/uiModule/vipNotEnough/VipNotEnoughPanel",
function(...)module(...,_SU"BasePanel",_PS)VipGiftCell=_RM"vip.VipGiftCell"function ctor(a,b,c)super.ctor(a,b)a:_initLayout()
if not c then a._tips1:setText(lang("translate_607"))a._tips2:setText(lang("translate_607"))else a._tips1:setText(c.tip1
or"")a._tips2:setText(c.tip2 or"")a._cancleCb=c.cancelCb a._sureCb=c.sureCb if c.cancelBtnText then a._cancelBtn:setTitleText(
c.cancelBtnText)end if c.sureBtnText then end if c.isOutSideClose then a:setOutSideClose(c.isOutSideClose,c.outSideNotBlack)
elseif c.isOutSideClose==nil then a:setOutSideClose(true)end end end function _initLayout(a)a._layout=g.baseJsonUI:new(
"UI_current_vip")a:addWidget(a._layout)a._layout:addEvent(a:_createEvents())a._layout:addTouchBeginSoundMap(a:createTabSound())
a._tips1=a._layout:getUIByName("Label_content1")a._tips2=a._layout:getUIByName("Label_content2")a._cancelBtn=a._layout:getUIByName(
"Button_cancel")a._cancelBtn:setTitleText(lang("ui_560"))a._sureBtn=a._layout:getUIByName("Button_charge")a._sureBtn:setTitleText(
" ")a._sureBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._cancelBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.listView=a._layout:getUIByName("ListView_vip_gift")a.panel_vip=a._layout:getUIByName("Panel_vip")a:initVipGift()local
b=nil b=a._layout:getUIByName("Label_title")g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))end function initVipGift(a)
local b=g.mainData.userdata:getNextVipLevel()local c=g.databaseManager.vipReader:getVipGif(b)for d,e in ipairs(c)do
local f=VipGiftCell:new()f:setData(e)a.listView:pushBackCustomItem(f)end local h=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,
0)a.panel_vip:addChild(h)h:setText(b)end function _createEvents(a)local b={}b["Button_cancel"]=function()a:_cancelHandler()
end b["Button_charge"]=function()a:_chargeHandler()end return b end function createTabSound(a)local b={}b[
"Button_cancel"]=2 b["Button_charge"]=2 return b end _B(_M,"_cancelHandler",1769)function _chargeHandler(a)if a._sureCb
then a._sureCb()else g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)end a:close()end _B(_M,"clear",
2)function getName(a)return g.panelNameConst.vipNotEnoughPanel end end)_R(
"game/modules/uiModule/GainItemListInfoSmallPanel",function(...)module(...,_SU"BasePanel",_PS)GainItemCell=_RM
"uiModule.GainItemCell"function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"then if a.abortCtor then a:abortCtor()else
a._closedDuringCtor=true end return end a:_initLayout()a:_setData(c)end function _initLayout(a)a._ui=g.baseJsonUI:new(
"UI_taskReward")a:addWidget(a._ui)a._ui:getUIByName("Label_title"):setText(lang("translate_603"))a._itemContainerParent=
a._ui:getUIByName("Panel_item")a._itemContainer=Layout:create()a._itemContainerParent:addChild(a._itemContainer)a._ui:addEvent({
Button_confirm=function()a:close()end})end function _setData(a,b)a._itemContainer:removeAllChildrenWithCleanup(true)
local c,d=0,0 for e,f in ipairs(b)do local idx=e-1 local x=100*(idx%5)local y=-120*math.floor(idx/5)-100 local it=
GainItemCell:new()it:setData(f)a._itemContainer:addChild(it)it:setPosition(ccp(x,y))if x>c then c=x end if y<d then d=y
end end local sz=a._itemContainerParent:getSize()a._itemContainer:setPosition(ccp((sz.width-(c+80))*0.5,(sz.height+math.abs(
d))*0.5))end function getName(a)return g.panelNameConst.gainItemListInfoSmallPanel end end)_R(
"game/modules/uiModule/IntroductionConfirmPanel",function(...)module(...,_SU"BasePanel",_PS)function ctor(a,b,c)super.ctor(
a,b)if not c then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.initData=c a:_initLayout()
end function _initLayout(a)a.panel=g.baseJsonUI:new("UI_current_introduction_chlidren")a:addWidget(a.panel)a.panel:addEvent({
Button_confirm=function()a:close()end})a.panel:addTouchBeginSoundMap({Button_confirm=g.soundConst.SOUND_UI_NORMAL_BACK})
a.title=a.panel:getUIByName("Label_title")a.contentLV=a.panel:getUIByName("ListView_content")a.contentLV:setDirection(
SCROLLVIEW_DIR_VERTICAL)g.util.addLabelStrokeHex(a.title,"2d1a08",1)local cfg=g.databaseManager.introductionReader:getRowById(
a.initData)for i=1,(cfg and cfg.total_num or 0)do local lb=Label:create()lb:setText(cfg[string.format("introduction_%d",
i)])lb:setColor(ccc3(0xce,0xba,0xad))lb:setFontSize(22)lb:setFontName("FZDHTJW--GB1-0")local sz=lb:getSize()lb:setSize(
CCSize(660,math.ceil(sz.width/660)*22+16))lb:ignoreContentAdaptWithSize(false)a.contentLV:pushBackCustomItem(lb)end a:setBlackBg(
false)end function getName(a)return g.panelNameConst.introductionConfirmPanel end end)
