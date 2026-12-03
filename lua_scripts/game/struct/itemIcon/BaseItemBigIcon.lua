module(...,seeall("ui.BaseUI"),package.seeall)
TemplateItem=require("game.struct.item.TemplateItem")
UIEffectUtil=require("ui.UIEffectUtil")
PetArmatureView=require("game.modules.pet.component.PetArmatureView")
function createInstance()
return Layout:create()
end
function ctor(a,b,...)
super.ctor(a,b,...)
end
function setTemplateId(a,b)
local c=TemplateItem:new()
c:initData(b)
a:setItemInfo(c)
end
function setItemInfo(a,b)
a.itemInfo=b
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_PET or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
a.pet_view=PetArmatureView:new()
a:addChild(a.pet_view)
if(a.itemInfo["dbItem"]["lh_id"])then
a.pet_view:addLihui(a.itemInfo["dbItem"]["lh_id"])
else
a.pet_view:addArmature(a.itemInfo["dbItem"]["motion_id"])
end
a.pet_view:setPosition(ccp(0,-130))
return
end
local c=0.9
a:addDarkGoldArmEffectDownDown()
a:addTreasureEffectDown()
a:addAwakeEffectDown()
a:addBrochureEffectDown()
a:addGoldArmEffectDown()
if b.dbItem.effect_name or b.dbItem.big_effect_name then
if a.effectSprite==nil then
if b.dbItem.big_effect_name then
a:addEffect(b.dbItem.big_effect_name,a:getEffectPath())
else
a:addEffect(b.dbItem.effect_name,a:getEffectPath())
end
a.effectSprite:setScale(c)
if b.dbItem.offset and#b.dbItem.offset>0 then
a.effectSprite:setPosition(ccp(b.dbItem.offset[1],b.dbItem.offset[2]))
end
end
else
if a.icon==nil then
a.icon=ImageView:create()
a.icon:loadTexture(a.itemInfo.large_pic)
a:addChild(a.icon)
a.icon:setScale(c)
end
if b.dbItem.offset and#b.dbItem.offset>0 then
a.icon:setPosition(ccp(b.dbItem.offset[1],b.dbItem.offset[2]))
end
a:setSize(a.icon:getSize())
end
a:addBrochureEffect()
a:addTreasureEffectUp()
a:addBrochureEffectUp()
a:addAwakeEffectUp()
a:addGoldArmEffectUp()
end
function getEffectPath(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_ARM or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then
return"arms/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
return"treasure/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
return"awake/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then
return"spirit/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD_FRAGMENT then
return"godArm/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
return"Brochure/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_YANWU then
return"common/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM then
return"arms/"
end
end
function addEffect(a,b,c)
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path=c
a.effectSprite=g.actionDisplayManager:getActionSprite(d)
a:addNode(a.effectSprite)
a.effectSprite:play()
a:setSize(a.effectSprite:getContentSize())
end
function addTreasureEffectDown(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
if a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE and a.itemInfo.dbItem.type==6 then
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="peishiTX_lh_fazhen_down"
b.path="treasure/"
a.effectTreasureSpriteDown=g.actionDisplayManager:getActionSprite(b)
a:addNode(a.effectTreasureSpriteDown)
a.effectTreasureSpriteDown:setPosition(ccp(0,-110))
a.effectTreasureSpriteDown:play()
end
end
end
function addAwakeEffectDown(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
local b
local c=ccp(0,-130)
if a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
b="jewel_trayGold_TX_down"
c=ccp(0,0)
elseif a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
b="jewel_colorgold_TX_down"
c=ccp(0,0)
elseif a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
b="jewel_purpleGold_thirdTX_down"
c=ccp(0,0)
elseif a.itemInfo.purpleGold_rank and a.itemInfo.purpleGold_rank>=1 then
c=ccp(0,0)
if a.itemInfo.purpleGold_rank==1 then
b="jewel_purpleGold_firstTX_down"
elseif a.itemInfo.purpleGold_rank==2 then
b="jewel_purpleGold_secondTX_down"
else
return
end
elseif a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_RED then
b="baowuTX_shenghong"
else
return
end
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path="common/"
a.effectTreasureSpriteDown=g.actionDisplayManager:getActionSprite(d)
a:addNode(a.effectTreasureSpriteDown)
a.effectTreasureSpriteDown:setPosition(c)
a.effectTreasureSpriteDown:play()
end
end
function addAwakeEffectUp(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
local b
if a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_TRAY_GOLD then
b="jewel_trayGold_TX_up"
elseif a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
b="jewel_colorgold_TX_up"
elseif a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
b="jewel_purpleGold_thirdTX_up"
elseif a.itemInfo.purpleGold_rank and a.itemInfo.purpleGold_rank>=1 then
if a.itemInfo.purpleGold_rank==1 then
b="jewel_purpleGold_firstTX_up"
elseif a.itemInfo.purpleGold_rank==2 then
b="jewel_purpleGold_secondTX_up"
else
return
end
else
return
end
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="common/"
a.effectTreasureSpriteUp=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectTreasureSpriteUp)
a.effectTreasureSpriteUp:setPosition(ccp(0,0))
a.effectTreasureSpriteUp:play()
end
end
function addBrochureEffectDown(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
local b
if a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
b="jinnangTX_tongyong_down"
elseif a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_ORANGE then
b="jinnangTX_tongyong_cheng_down"
else
return
end
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="Brochure/"
a.effectTreasureSpriteDown=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectTreasureSpriteDown)
a.effectTreasureSpriteDown:play()
end
end
function addDarkGoldArmEffectDownDown(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_ARM or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then
local b
local c
if a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
b="anjinzhuangbeiTX_tongyong3"
c=ccp(0,0)
else
return
end
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path="common/"
a.effectTreasureSpriteDownDown=g.actionDisplayManager:getActionSprite(d)
a:addNode(a.effectTreasureSpriteDownDown)
a.effectTreasureSpriteDownDown:setPosition(c)
a.effectTreasureSpriteDownDown:play()
end
end
function addGoldArmEffectDown(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_ARM or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then
local b
local c
if a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_GOLD then
b="jinzhuangTX_tongyong_down"
c=ccp(0,-140)
elseif a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
b="anjinzhuangbeiTX_tongyong2"
c=ccp(0,0)
else
return
end
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path="common/"
a.effectTreasureSpriteDown=g.actionDisplayManager:getActionSprite(d)
a:addNode(a.effectTreasureSpriteDown)
a.effectTreasureSpriteDown:setPosition(c)
a.effectTreasureSpriteDown:play()
end
end
function addBrochureEffect(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
local b=a.itemInfo.dbItem.big_effect_add
if b then
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="Brochure/"
a.effectBrochure=g.actionDisplayManager:getActionSprite(c)
a.icon:addNode(a.effectBrochure)
a.effectBrochure:play()
end
end
end
function addBrochureEffectUp(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
local b
if a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
b="jinnangTX_tongyong_up"
elseif a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_ORANGE then
b="jinnangTX_tongyong_cheng_up"
else
return
end
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="Brochure/"
a.effectTreasureSpriteUp=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectTreasureSpriteUp)
a.effectTreasureSpriteUp:play()
end
end
function addGoldArmEffectUp(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_ARM or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then
local b
local c
if a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_GOLD then
b="jinzhuangTX_tongyong_up"
c=ccp(0,-140)
elseif a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
b="anjinzhuangbeiTX_tongyong1"
c=ccp(0,0)
else
return
end
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path="common/"
a.effectTreasureSpriteUp=g.actionDisplayManager:getActionSprite(d)
a:addNode(a.effectTreasureSpriteUp)
a.effectTreasureSpriteUp:setPosition(c)
a.effectTreasureSpriteUp:play()
end
end
function addTreasureEffectUp(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
if a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE and a.itemInfo.dbItem.type==6 then
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="peishiTX_lh_fazhen_up"
b.path="treasure/"
a.effectTreasureSpriteUp=g.actionDisplayManager:getActionSprite(b)
a:addNode(a.effectTreasureSpriteUp)
a.effectTreasureSpriteUp:setPosition(ccp(0,-150))
a.effectTreasureSpriteUp:play()
end
end
end
function playFloat(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
if a.itemInfo.dbItem.type==5 then return end
end
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_PET or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
return
end
if a.itemInfo.dbItem.effect_name or a.itemInfo.dbItem.big_effect_name then
UIEffectUtil:playFloat(a.effectSprite,ccp(0,-10),ccp(0,10),1)
else
UIEffectUtil:playFloat(a.icon,ccp(0,-10),ccp(0,10),1)
end
end
function dispose(a)
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite=nil
end
if a.effectTreasureSpriteDown then
a.effectTreasureSpriteDown:dispose()
a.effectTreasureSpriteDown=nil
end
if a.effectTreasureSpriteUp then
a.effectTreasureSpriteUp:dispose()
a.effectTreasureSpriteUp=nil
end
if a.effectBrochure then
a.effectBrochure:dispose()
a.effectBrochure=nil
end
if a.pet_view then
a.pet_view:dispose()
a.pet_view=nil
end
end
