local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RT=_P.rt local _RU=_P.ru
_R("game/game_TM/modules_TM/heroDress/HeroDressBookAttrPanel",function(...) module(...,_SU"BasePanel",_PS)HeroDressData=g.mainData_TM.heroDressData
_B(_M,"ctor",3416,"initLayout",3897,"init",5236) _BT(_M,"createItem",7815)
_BT(_M,"getName",422) end)
_R("game/game_TM/modules_TM/heroDress/HeroDressBookGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroDressBookGiftCell=_RT"heroDress.component.HeroDressBookGiftCell"
HeroDressData=g.mainData_TM.heroDressData
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",3269,"initLayout",6357,"cellCreater",4103,"init",145) _BT(_M,"createGiftItems",5842)
_BT(_M,"getName",423) end)
_R("game/game_TM/modules_TM/heroDress/HeroDressProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function sendSetDress(a,b,c,d)
if(b["dressId"]==c)then
return
end
g.network:sendMsg("tmDressHero.setDress",
function(c,e)
a:onSetDress(c,e,b,d)
end,
{b["hid"],c})
end
_BT(_M,"onSetDress",5684) end)
_R("game/game_TM/modules_TM/heroDress/HeroStoryDressPanel",function(...) module(...,_SU"BasePanel",_PS)
BaseRotateList=_RU"rotateList.BaseRotateList"
HeroDressRotateItem=_RT"heroDress.HeroDressRotateItem"
HeroDressProxy=_RT"heroDress.HeroDressProxy"
TouchSprite=_RU"touchSprite.TouchSprite"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",5826,"dispose",975)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroStory_dress_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.image_name_bg=a.panel:getUIByName("Image_name_bg")
a.label_name=a.panel:getUIByName("Label_name")
a.image_name=a.panel:getUIByName("Image_name")
a.panel_name=a.panel:getUIByName("Panel_name")
a.button_huoqu=a.panel:getUIByName("Button_huoqu")
a.button_qiehuan=a.panel:getUIByName("Button_qiehuan")
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
a.panel_info=a.panel:getUIByName("Panel_info")
a.label_hero_story=a.panel:getUIByName("Label_hero_story")
a.list_view_hero_story=a.panel:getUIByName("ListView_hero_story")
a.panel:getUIByName("Button_tujian"):setVisible(false)
a.list_view_hero_story:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
if a.rotateList then
a.rotateList:setTouchEnabled(false)
end
elseif c==TOUCH_EVENT_MOVED then
elseif c==TOUCH_EVENT_ENDED then
if a.rotateList then
a.rotateList:setTouchEnabled(true)
end
end
end)
for b=1,6 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_all_attr"..b]=a.panel:getUIByName("Label_all_attr"..b)
a["label_attr"..b]:setVisible(false)
a["label_all_attr"..b]:setVisible(false)
end
end
_B(_M,"showFinished",1031,"initRotateList",7395)
_BT(_M,"initDressDataList",7021)
function createDressData(a,b)
local c=nil
if(b==0)then
c={id=b,name=a.heroInfo:getName(),lh_id=a:getLihuiId(),motion_id=a:getMotionId(),is_scale=a.heroInfo["record"]["is_scale"],is_have=true
,quality=a.heroInfo["quality"],heroInfo=a.heroInfo,motion_effect=a.heroInfo["record"]["motion_effect"],body_effect=a.heroInfo["record"]["spine_effect "]}
a:loadArmatureRes(a:getMotionId())
else
local d=g.databaseManager_TM.heroDressReader:getRowById(b)
local e=g.databaseManager.heroModelReader:getRowById(d["motion_id"])
c={id=b,name=d["name"],lh_id=d["lh_id"],motion_id=d["motion_id"],is_scale=d["is_scale"],is_have=g.mainData_TM.heroDressData.dressMap[b]
,quality=d["quality"],heroInfo=d,motion_effect=e["motion_effect"]}
a:loadArmatureRes(d["motion_id"])
end
return c
end
_B(_M,"getLihuiId",4985,"getMotionId",4986,"_moveEndCb",1803,"setIntroduction",3729,"update",8313,"createEventTable",5895,"createTabSound",3835,"onButtonQiehuan",6143) _BT(_M,"setAllAttr",8341,"setAttr",8121,"onButtonTujian",2097)
function onButtonHuoqu(a)
local b=a.dress_data_list[a.select_index]
if(not b["is_have"])then
g.moduleManager.open(g.panelNameConst_TM.heroStoryGuidePanel,{data=b,type=1})
elseif(a.heroInfo["dress_id"]==b["id"])then
return
else
local c=function()
AudioEngine.playEffectByID(428)
a:update(a.select_index)
end
a.proxy:sendSetDress(a.heroInfo,b["id"],c)
end
end
_B(_M,"loadArmatureRes",3854,"clearArmatureRes",2556)
_BT(_M,"getName",427) end)
_R("game/game_TM/modules_TM/heroDress/HeroStoryGuidePanel",function(...) module(...,_SU"BasePanel",_PS)
heroTitleData=g.mainData_TM.heroTitleData
playerTitleData=g.mainData_TM.playerTitleData
UIEffectUtil=_RU"UIEffectUtil"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
PlayerTitleGuideCell=_RT"playerTitle.PlayerTitleGuideCell"
LinkDto=require("game.game_TM.struct_TM.link.LinkDto")
_data=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a._type=c.type
a._data=c.data
a:_initLayout()
a:_initData()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_timeMachine_Guide_Panel")
a.listview=a.panel:getUIByName("ListView_show")
a.label_name=a.panel:getUIByName("Label_name")
a.panel_name=a.panel:getUIByName("Panel_title")
a.image_name=a.panel:getUIByName("Image_title")
g.util.addLabelStroke(a.label_name,ccc3(0,0,0))
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,PlayerTitleGuideCell,116,2,1,549,0)
end
function _initData(a)a:_setItemId(a._data)a:setTitleInfoById(a._data["heroInfo"])end
function _setItemId(a,b)
a.label_name:setText(b["name"])
local c,d,e=g.qualityColourConst.getColourByQualityId(b["quality"])
a.label_name:setColor(ccc3(c,d,e))
if b["id"]~=0 then
if(b.heroInfo["dress_name_art"])then
a.image_name:setVisible(true)
a.image_name:loadTexture(string.format("gameImage/icon/%s.png",b.heroInfo["dress_name_art"]))
end
local f=b.heroInfo["dress_name_effect"]
if(f)then
a.image_name:setVisible(false)
a.panel_name:setVisible(true)
g.assetManager:loadRes("common/"..f)
if a.armature_name~=nil then
a.armature_name:removeFromParentAndCleanup(true)
a.armature_name=nil
end
a.armature_name=UIEffectUtil:playArmature(f,nil,ccp(0,0),0,a.panel_name)
end
end
end
_B(_M,"setTitleInfoById",1593,"checkStronghLink",5911,"sortCopy",7014)
function dispose(a)
a._type=nil
a._data=nil
a.panel=nil
super.dispose(a)
end
function getName(a)return g.panelNameConst_TM.heroStoryGuidePanel end end)
_R("game/game_TM/modules_TM/heroDress/component/HeroDressBookGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",5264)
function setData(a,b,c)
super.setData(a,b,c)
local d=g.mainData_TM.heroDressData.point>=b.point_need
a.labelName:setText(string.format(lang("translate_2466"),b.point_need))
local e=g.databaseManager.herogiftReader:getRowById(b.hero_gift_id)
a.labelState:setText(e.des)
if d then
a.labelName:setColor(ccc3(0x52,0xf9,0x1e))
a.labelState:setColor(ccc3(0x52,0xf9,0x1e))
else
a.labelName:setColor(ccc3(0xff,0xc8,0x5c))
a.labelState:setColor(ccc3(0xff,0xc8,0x5c))
end
end end)
