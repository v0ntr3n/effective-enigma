local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/kingRoad/KingRoadChapterInfoDto",function(...) module(...,seeall("lib.Class"),_PS)BitArray=require("lib.BitArray")
function ctor(a,...)
super.ctor(a,...)
a.chapter_id=nil
a.is_get_reward=nil
a.strongh_ids={}
a.map_strongh_ids={}
a.star_num=0
a.box_reward_tag=0
end
function setData(a,b,c)
if b and c then
local d={}
local e=g.databaseManager.kingRoadCopyChapterReader:getCopyChapterInfoById(b)
a.map_strongh_ids=e.copyIds
a.chapter_id=b
a.star_num=c.star_num
a.box_reward_tag={}
local f=c.prize or{}
for h,i in pairs(f)do
a.box_reward_tag[tonumber(h)]=i
end
a.is_pass=false
if c.pass and c.pass==1 then
a.is_pass=true
end
a.box_num=#e.scores
end
end
_B(_M,"setStronghInfo",6762,"getStronghInfo",96,"checkIsPassed",89)
function checkIsFinished(a)
if a:checkIsPassed()then
local b=g.databaseManager.kingRoadCopyChapterReader:getCopyChapterInfoById(a.chapter_id)
local c=b:getMaxStarNum()
if a.star_num>=c then
return true
end
end
end
_B(_M,"setRewardTagByIndex",3138)
function checkHasBoxReward(a)
local b=g.databaseManager.kingRoadCopyChapterReader:getRowById(a.chapter_id)
local c=b["score_require"]
for d,e in pairs(c)do
local f=a.box_reward_tag[d]or 0
if a.star_num>=e and f~=1 then
return true
end
end
end
function checkCanGetBoxByIndex(a,b)
local c=g.databaseManager.kingRoadCopyChapterReader:getRowById(a.chapter_id)
local d=c["score_require"]
if b<=a.box_num then
for e,f in pairs(d)do
local h=a.box_reward_tag[e]or 0
if e==b and h~=1 and a.star_num>=f then
return true
end
end
end
end
_B(_M,"getAllShowStronghIds",7213,"getStronghStarNumById",6349,"checkStronghIsFinished",4565,"checkStronghStarIsReach",4584,"checkStronghIsPass",3400,"retsetStarNum",6383,"calculateIsPass",6452,"changeStarNumByStrongh",6536,"getStronghStarChangeIndex",6533) end)
_A("game/modules/kingRoad/KingRoadCopyChapterDto","game/modules/actMonsterNian/ActMonsterNianCopyChapterDto")
_R("game/modules/kingRoad/KingRoadProxy",function(...) module(...,_SC"BaseProxy",_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
_ins=nil
_B(_M,"ins",951)
function essentialData(a)return{g.mainData.kingRoadData}end
function getChapterIds(a)
local b=g.databaseManager.kingRoadCopyChapterReader:getAllIds()
local c={}
if not b then
return c
end
for d,e in ipairs(b)do
local f=g.databaseManager.kingRoadCopyChapterReader:getRowById(e)
table.insert(c,f)
end
return c
end
function checkChapterIsPassed(a,b)return g.mainData.kingRoadData:checkChapterIsPassed(b)end
function checkHasBoxReward(a,b)return g.mainData.kingRoadData:checkHasBoxReward(b)end
function checkChapterCanAttack(a,b)
if g.mainData.kingRoadData:getInfoByChapterId(b)then
return true
else
local c=g.databaseManager.kingRoadCopyChapterReader:getRowById(b)
local d=c["require_copy_id"]
if not d or#d<=0 then
return true
end
end
end
_B(_M,"getAllOpenedCopyChapter",1036,"checkHasOpenedByChapterId",3519)
function getChapterStarNum(a,b)
local c=g.mainData.kingRoadData:getInfoByChapterId(b)
if c then
return c["star_num"]
end
end end)
_R("game/modules/kingRoad/KingRoadScene",function(...) module(...,_SU"BaseScene",_PS)
KingRoadSelectSprite=_RM"kingRoad.kingRoadSelectPanel.KingRoadSelectSprite"
BarrageProxy=_RM"barrage.BarrageProxy"
LINE_ARMATURE_1="copy/fbdituzoulu_1"
LINE_ARMATURE_2="copy/fbdituzoulu_2"
LINE_ARMATURE_3="copy/fbdituzoulu_3"
LINE_ARMATURE_4="copy/fbdituzoulu_4"
LINE_ARMATURE_5="copy/fbdituzoulu_5"
POINT_ARMATURE="copy/fbchengzhentubiao_xing"
CHAPTER_ARMATURE_1="copy/fubenjianzhu_huangjinjun"
CHAPTER_ARMATURE_2="copy/fubenjianzhu_hulaoguan"
CHAPTER_ARMATURE_3="copy/fubenjianzhu_huoshaoluoyang"
CHAPTER_ARMATURE_4="copy/fubenjianzhu_shuiyanxiapi"
CHAPTER_ARMATURE_5="copy/fubenjianzhu_sunjianzhisi"
CHAPTER_ARMATURE_6="copy/fubenjianzhu_taoyuancun"
CHAPTER_ARMATURE_7="copy/fubenjianzhu_yuanshuchengdi"
CHAPTER_TX_PATH="copy/"
CHAPTER_FRESHER_REWARD_UP_TX="fubensuipianTX_1"
CHAPTER_FRESHER_REWARD_DOWN_TX="fubensuipianTX_2"
COPY_SWORD_ARMATURE_URL="copy/fubenjian"
function dispose(a)
g.assetManager:removeSpriteFrameByName("UI_cuplicate")
a:removeRes()
if a._normalSp then
a._normalSp:dispose()
end
a._normalSp=nil
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
a:leaveBarrageRoom()
super.dispose(a)
end
_B(_M,"leaveBarrageRoom",520,"removeRes",7580,"loadRes",7579)
function ctor(a)
super.ctor(a)
g.assetManager:addSpriteFrameByName("UI_cuplicate")
a._args=tb
a._tabButtons=nil
a._lastTabIndex=nil
a._lastBtn=nil
a._selectSp=nil
a._selectSpContainer=nil
a._barrageProxy=BarrageProxy:ins()
a:loadRes()
a:initlayout()
a:sceneReady()
a:enterBarrageRoom()
g.mainData.kingRoadData:setRedTag(g.timeManager:getServerTime())
a._bgSound=AudioEngine.playEffectByID(100)
end
function initlayout(a)
a._panel=g.baseJsonUI:new("UI_newdungeon_choose")
a:addWidget(a._panel)
a._selectSpContainer=a._panel:getUIByName("Panel_bg")
a._btnBack=a._panel:getUIByName("Button_back")
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createSoundTab())
a._normalSp=nil
a:initNormalSelectSp({type=2})
end
function initNormalSelectSp(a,b)
if not a._normalSp then
a._normalSp=KingRoadSelectSprite:new()
a._selectSpContainer:addChild(a._normalSp)
end
a._normalSp:setData(b)
end
_B(_M,"enterBarrageRoom",3561,"formationBtnHandler",1123)
function rankHandler(a)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGROAD)then
g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.KING_ROAD})
else
g.alertSuspend:showAlert(lang("newYear_5"))
end
end
function createEventTab(a)
local b={}
b["Button_back"]=function()g.moduleManager.backScene()end
b["Button_formation"]=function(...)a:formationBtnHandler()end
b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,26)end
b["Button_rank"]=function()a:rankHandler()end
return b
end
function createSoundTab(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_formation"]=g.soundConst.SOUND_TX_UI_BUZHEN
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rank"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"backScene",3565) end)
_R("game/modules/kingRoad/kingRoadCopyInfo/KingRoadCopyInfo",function(...) module(...,_SU"BasePanel",_PS)
KingRoadProxy=_RM"kingRoad.KingRoadProxy"
KingRoadCopyProxy=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyProxy"
KingRoadCopyInfoSprite=_RM"kingRoad.kingRoadCopyInfo.KingRoadCopyInfoSprite"
function dispose(a)
if a._info_sprite then
a._info_sprite:dispose()
end
a._info_sprite=nil
a._proxy=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._copyId=c["copyId"]
a._chapter_id=c["chapter_id"]
a._proxy=KingRoadCopyProxy:ins()
a:initLayout()
a:initHeadImg()
a:updateStar()
a:setOutSideClose(true)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_cuplicate_InfoPanel")
a:addWidget(a._panel)
a._lb_name=a._panel:getUIByName("Label_title")
a._img_head=a._panel:getUIByName("Image_head")
a._img_light=a._panel:getUIByName("Image_judianLight")
a._panel_info=a._panel:getUIByName("Panel_fuben")
a._info_sprite=KingRoadCopyInfoSprite:new()
a._panel_info:addChild(a._info_sprite)
local b=g.databaseManager.copyReader:getRowById(a._copyId)
a._lb_name:setText(b["name"])
local c=function()
a:fightHandler()
end
local d=function()
a:resetAtkNum()
end
a._info_sprite:regBtnCb(c,d)
a._info_sprite:resetData(a._chapter_id,a._copyId)
end
_B(_M,"initHeadImg",8089)
function updateStar(a)
if not a._panel then return end
a._star1=a._panel:getUIByName("Image_star1")
a._star2=a._panel:getUIByName("Image_star2")
a._star3=a._panel:getUIByName("Image_star3")
a._star1:setVisible(false)
a._star2:setVisible(false)
a._star3:setVisible(false)
local b=a._proxy:getStarNumByStronghId(a._chapter_id,a._copyId)
local c=1
while c<=b do
local d=a["_star"..c]
d:setVisible(true)
c=c+1
end
end
function fightHandler(a)
local b=function()
a:close()
end
a._proxy:sendAttack(a._copyId,a._chapter_id,b)
end
_B(_M,"resetAtkNum",2)
function getName(a)return g.panelNameConst.kingRoadCopyInfo end end)
_R("game/modules/kingRoad/kingRoadCopyInfo/KingRoadCopyInfoSprite",function(...) module(...,_SU"BaseUI",_PS)
KingRoadStarRewardCell=_RM"kingRoad.kingRoadCopyInfo.KingRoadStarRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"dispose",2945,"ctor",1019)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_newdungeon_fight")
a:addChild(a.layout)
a._lb_cost_engry=a.layout:getUIByName("Label_num")
a._lb_power=a.layout:getUIByName("Label_power")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a.layout:getUIByName("ListView_show"),KingRoadStarRewardCell,140,3)
a.layout:addEvent(a:createTabEvent())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"resetData",2316)
function regBtnCb(a,b)a._fightCb=b end
_B(_M,"updateLayout",7761,"createTabEvent",5168)
function createTabSound(a)
local b={}
b["Button_pk"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_army"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239) end)
_R("game/modules/kingRoad/kingRoadCopyInfo/KingRoadStarRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
KingRoadCopyProxy=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyProxy"
function ctor(a)
super.ctor(a)
a._proxy=KingRoadCopyProxy:ins()
a:initLayout()
end
_B(_M,"initLayout",5532,"setData",7223,"refreshUI",6544) end)
_R("game/modules/kingRoad/kingRoadCopyPanel/KingRoadCopyBgCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"dispose",2206,"ctor",223,"removeArmatureRes",3917,"getWidth",76,"getHeight",52,"createInstance",239)
if not _patchedRecheck4BgCell_scripts_game_modules_kingRoad_kingRoadCopyPanel_KingRoadCopyBgCell_lua_V1 then _patchedRecheck4BgCell_scripts_game_modules_kingRoad_kingRoadCopyPanel_KingRoadCopyBgCell_lua_V1=true function resetData(a,b)if a.removeArmatureRes then pcall(a.removeArmatureRes,a)end local c=g.databaseManager.backgroundReader:getInfoById(b)if not c then return end local d=ImageView:create()d:setAnchorPoint(ccp(0,0))d:loadTexture(string.format("%s%s.jpg",g.resPathConst.CopyBg,c.pic))d:setPositionY(-g.config.max_desigh_h*.5)a:addChild(d)a._width=d:getContentSize().width a._height=d:getContentSize().height a._urlMap={}for e,f in ipairs(c.effectIds or{})do local h=g.databaseManager.backgroundEffectReader:getRowById(f.id)if h and h.name then local i=string.format("common/%s",h.name)a._urlMap[#a._urlMap+1]=i g.assetManager:loadRes(i)local j=CCArmature:create(h.name)if j and not tolua.isnull(j)then j:setPosition(ccp(f.x or 0,f.y or 0))local k=j.getAnimation and j:getAnimation()if k and k.play then pcall(k.play,k,h.name,-1,-1,1)end if _G.__safeAttachNodeOrWidget then _G.__safeAttachNodeOrWidget(a,j,0)else a:addNode(j)end end end end end end end)
_R("game/modules/kingRoad/kingRoadCopyPanel/KingRoadCopyBgSprite",function(...) module(...,_SU"BaseUI",_PS)KingRoadCopyBgCell=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyBgCell"
_B(_M,"dispose",123,"ctor",129,"_initLayout",1866)
function resetData(a,b)a._id=b a:_clearCells()local c=g.databaseManager.copyBgReader:getRowById(a._id)local d=c.bg local e=g.databaseManager.backgroundReader:getIdArrById(d)a._cells={}local f=0 local h=g.config.max_desigh_h for i,j in ipairs(e)do local k=KingRoadCopyBgCell:new()k:resetData(j)a._cellContainer:addChild(k)k:setPosition(ccp(f,0))f=f+k:getWidth()a._cells[#a._cells+1]=k local l=k:getHeight()if l>h then h=l end end a._width=f a._height=h end
_B(_M,"getWidth",76,"getHeight",52,"_clearCells",3985,"createInstance",239) end)
_R("game/modules/kingRoad/kingRoadCopyPanel/KingRoadCopyBoxPanel",function(...) module(...,_SU"BasePanel",_PS)
KingRoadCopyProxy=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyProxy"
DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_type=nil
function dispose(a)
a._proxy=nil
a._type=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:removeNoter()
super.dispose(a)
end
_B(_M,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
super.ctor(a)
a._proxy=KingRoadCopyProxy:ins()
a._chapterDto=c["chapterDto"]
a._box_index=c["boxIndex"]
a._call_back=c["cb"]
a:initLayout()
a:setOutSideClose(true)
a:addNoter()
end
_B(_M,"initLayout",8419,"_initItemContainer",2289,"_setItemContainerData",7517,"getReward",4538,"createEventTab",2616,"createTabSound",1933)
function getName(a)return g.panelNameConst.kingRoadCopyBoxPanel end end)
_R("game/modules/kingRoad/kingRoadCopyPanel/KingRoadCopyPointItem",function(...) module(...,_SU"BaseUI",_PS)KingRoadCopyProxy=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyProxy"UIEffectUtil=require"ui.UIEffectUtil"_jsonUI=nil _nameLbl=nil _copyId=nil
function dispose(a)g.assetManager:removeRes"common/fubenrenchuxianTX"a:_clearSwordArmature()a._headImg:stopAllActions()a._jsonUI=nil super.dispose(a)end
function _createSwordArmature(a)local b=CCArmature:create"fubenjian"local c=b:getAnimation()c:play("fubenjian",-1,-1,1)return b end
function ctor(a,...)super.ctor(a,...)a._jsonUI=nil a._copyId=nil g.assetManager:loadRes"common/fubenrenchuxianTX"a._proxy=KingRoadCopyProxy:ins()a:_initLayout()end
_B(_M,"addNoter",2,"removeNoter",2)
function _initLayout(a)a._jsonUI=g.baseJsonUI:new"UI_cuplicate_judian"a:addChild(a._jsonUI)a._nameLbl=a._jsonUI:getUIByName"Label_name"g.util.addLabelStroke(a._nameLbl)a._headPanel=a._jsonUI:getUIByName"Panel_army"a._headImg=ImageView:create()a._headPanel:addChild(a._headImg)a._swordPanel=a._jsonUI:getUIByName"Panel_sword"a._starPanel=a._jsonUI:getUIByName"Panel_star"a._image_shadow=a._jsonUI:getUIByName"Image_shadow"a._headImg:setTouchEnabled(true)a._headImg:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_BEGAN then a:_runHeadClickAction()elseif c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(a._dto.enterEffectId)if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGROAD)then if a._proxy:checkCurStronghIsFinished(a._chapter_id,a._copyId)then g.alertSuspend:showAlert(lang"translate_1081")else g.moduleManager.open(g.panelNameConst.kingRoadCopyInfo,{copyId=a._copyId,chapter_id=a._chapter_id})end else g.alertSuspend:showAlert(lang"newYear_5")end elseif c==TOUCH_EVENT_CANCELED then a:_runHeadNormalAction()end end)a._img_finish=ImageView:create()local b=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_manxingtongguan")a._img_finish:setVisible(false)a._img_finish:loadTexture(b)a._jsonUI:addChild(a._img_finish)end
_B(_M,"_runHeadClickAction",5921,"_runHeadNormalAction",5920)
function setData(a,b,c)a:_showNodes(false)a._copyId=b a._chapter_id=c a._dto=g.databaseManager.copyReader:getCopyInfoById(b)a._nameLbl:setText(a._dto.name)a._headHeight=0 a._headScale=1 if a._dto.icon and a._dto.icon~=""then a:_refreshHead()end a:_refreshStarLbl()if a._dto.stronghType==3 then a._nameLbl:setColor(ccc3(0xD7,0x38,0xEE))elseif a._dto.stronghType==2 then a._nameLbl:setColor(ccc3(0x25,0xa5,0xEF))else a._nameLbl:setColor(ccc3(0xFF,0xFC,0xED))end local d=a._headHeight+a._headImg:getPositionY()+30 a._nameLbl:setPositionY(d)a._starPanel:setPositionY(d+15)a._swordPanel:setPositionY(a._nameLbl:getPositionY()+80)a._img_finish:setPositionY(a._headHeight*.5+a._headImg:getPositionY())a:_headImageRunAction(a._headImg:getPositionY())local e=a._proxy:checkCurStronghIsFinished(a._chapter_id,a._copyId)a._img_finish:setVisible(e)end
function _refreshHead(a)local b=a._headImg:getContentSize()local c=g.databaseManager.pictureOffsetReader:getPictureInfoById(a._dto.icon)a._headImg:setTextureRect(CCRect(0,0,b.width,b.height))a._headImg:loadTexture(c.url)local d=a._headImg:getContentSize()if c.anchorOffset then a._headImg:setAnchorPoint(ccp(c.anchorOffset[1]/d.width,c.anchorOffset[2]/d.height))else a._headImg:setAnchorPoint(ccp(.5,0))end a._headHeight=(d.height-c.y)*c.scaleY a._headImg:setTextureRect(CCRect(c.x,0,d.width-c.x,d.height-c.y))a._headImg:setScaleX(c.scaleX)a._headImg:setScaleY(c.scaleY)local e=false if c.flip==2 then e=true end a._headImg:setFlipX(e)end
function _headImageRunAction(a)local b=a._proxy:getStarNumByStronghId(a._chapter_id,a._copyId)if b==0 then a:_runHeadNormalAction()a:_addSwordArmature()a:_showNodes(true)return end if false then local c,d=a._headImg:getPosition()local e=function()a:_runHeadNormalAction()a:_addSwordArmature()a:_showNodes(true)UIEffectUtil:playArmatureOnce("fubenrenchuxianTX",nil,ccp(0,0),1,a._image_shadow)end local f=CCArray:create()if a._dto.monster_jump_type==1 then a._headImg:setPosition(ccp(c,d+300))f:addObject(CCMoveTo:create(.3,ccp(c,d)))else a._headImg:setPosition(ccp(c+300,d))f:addObject(CCJumpTo:create(.3,ccp(c,d),100,1))end local g,h=a._headImg:getScaleX(),a._headImg:getScaleY()f:addObject(CCScaleTo:create(.03,.8*g,.8*h))f:addObject(CCScaleTo:create(.03,g,h))f:addObject(CCScaleTo:create(.03,.9*g,.9*h))f:addObject(CCScaleTo:create(.03,g,h))f:addObject(CCCallFunc:create(e))a._headImg:runAction(CCSequence:create(f))else a:_runHeadNormalAction()a:_showNodes(true)end end
_B(_M,"_addSwordArmature",3206,"_showNodes",3226)
function _refreshStarLbl(a)a._star1=a._jsonUI:getUIByName"Image_star1"a._star2=a._jsonUI:getUIByName"Image_star2"a._star3=a._jsonUI:getUIByName"Image_star3"a._star1:setVisible(false)a._star2:setVisible(false)a._star3:setVisible(false)local b={}local c=a._jsonUI:getUIByName"Image_starBg1"c:setVisible(false)b[1]=c c=a._jsonUI:getUIByName"Image_starBg2"c:setVisible(false)b[2]=c c=a._jsonUI:getUIByName"Image_starBg3"c:setVisible(false)b[3]=c local d=31 local e=-d/2*(a._dto.difficulties-1)for f=1,a._dto.maxStarNum do b[f]:setVisible(true)end local g=a._proxy:getStarNumByStronghId(a._chapter_id,a._copyId)local h=1 while h<=g do a["_star"..h]:setVisible(true)h=h+1 end if g==0 then else a:_clearSwordArmature()end end
_B(_M,"_clearSwordArmature",3317,"_backupFragmentPos",2935,"createInstance",239) end)
_R("game/modules/kingRoad/kingRoadCopyPanel/KingRoadCopyProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)_ins=nil fightProxy=require"game.battle.fight.FightProxy":ins()CopyAccountDto=_RS"copy.CopyAccountDto"_chapter_id=nil
_B(_M,"ins",951)
function _moduleRequestMethodName(a)return g.netConst.CS_KINGROAD_GETSTRONGHINFO end
_B(_M,"_moduleRequestArgs",515)
function parseData(a,b)g.mainData.kingRoadData:setStronghInfoByChapter(a._chapter_id,b)end
function essentialData(a)return{g.mainData.kingRoadData}end
_B(_M,"setChapterId",551,"getChapterId",44)
function getChapterInfoById(a,b)return g.mainData.kingRoadData:getInfoByChapterId(b)end
function getStronghInfoByChapter(a,b)return g.mainData.kingRoadData:getStronghInfoByChapter(b)end
_B(_M,"getStarNumByStronghId",3013)
function getChapterStarNum(a,b)local c=a:getChapterInfoById(b)if c then return c.star_num end end
function getTodayUnlockNum(a)return g.mainData.kingRoadData:getTodayUnlockNum()end
function checkCanGetBoxByIndex(a,b,c)return g.mainData.kingRoadData:checkCanGetBoxByIndex(b,c)end
_B(_M,"getAllShowStronghIds",2677,"checkCurStronghIsFinished",3011,"checkStronghStarIsReach",3534)
function sendGetBoxReward(a,b,c,d)if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGROAD)then if a:checkCanGetBoxByIndex(b,c)then g.network:sendMsg(g.netConst.CS_KINGROAD_GETREWARD,function(e)a:onGetBoxReward(e,b,c,d)end,{b,c-1})end else g.alertSuspend:showAlert(lang"newYear_5")end end
function onGetBoxReward(a,b,c,d,e)if b=="ok"then local f local h=g.databaseManager.kingRoadCopyChapterReader:getCopyChapterInfoById(c)local i=h.rewards[d]g.rewardManager:addRewardsByFixTb(i,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,i)local j=a:getChapterInfoById(c)if j then j:setRewardTagByIndex(d,1)end if e then e()end g.mainData.kingRoadData:updateRedState()elseif b=="not_open"then g.alertSuspend:showAlert(lang"newYear_5")end end
function checkIsTheLastStrongh(a,b)local c=g.databaseManager.kingRoadCopyChapterReader:getLastStronghId()if c and c==b then return true end end
function sendAttack(a,b,c,d)if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGROAD)then local e=a:getChapterInfoById(c)if e:getStronghStarNumById(b)==0 then local f=g.mainData.kingRoadData:getTodayUnlockNum()local h=g.databaseManager.currentConfigReader:getKingRoadDailyNum()if f>=h then g.alertSuspend:showAlert(lang"translate_1221")return end end local i=g.databaseManager.copyReader:getRowById(b)local j=i.stamina_cost_win if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.ACTION,j,true)then local k=function(e,f)a:onAttack(e,b,c,d)end g.network:sendMsg(g.netConst.CS_KINGROAD_ATTACK,k,{b,c})end else g.alertSuspend:showAlert(lang"newYear_5")end end
function onAttack(a,b,c,d,e)if b=="not_open"then a:_unlockAutoBusy()a:setAutoClimb(false)g.alertSuspend:showAlert(lang"newYear_5")return end if e then e()end if a._skipBattleScene~=false then a:_settleKingRoadZeroScene(b,c,d)return end fightProxy:clearData()fightProxy:setFightData(b)local f=false local h local i local j=a:getChapterInfoById(d)f=true if false then local k=g.mainData.userdata.level local l=g.mainData.userdata.vip local m=g.databaseManager.currentConfigReader:getCopyDircetJumpVipLimit()if l>=m[3]or k>=m[2]then f=true i=m[1]-1 if i and i>0 then h=string.format(lang"translate_1185",g.util:getChineseByNum(i))else i=nil end else local n=g.databaseManager.currentConfigReader:getCopyJumpCondition()if l>=n[3]or k>=n[2]then f=true i=n[1]-1 if i and i>0 then h=string.format(lang"translate_1186",m[3],g.util:getChineseByNum(i))else i=nil end else local o=g.databaseManager.currentConfigReader:getCopyShowJumpBtnLimit()if l>=o[3]and k>=o[2]then f=true i=o[1]-1 h=string.format(lang"translate_1187",n[2],n[3],g.util:getChineseByNum(n[1]))else f=false end end end end local p=g.databaseManager.copyReader:getCopyInfoById(c)local q=p._fightInfo local r=p.attackControls local s={bgPic=q.pic,bgSound=q.music,appearance_type=q.appearance_type,dialog=q.dialog,fightCondition=q.judge,hideFightEffect=not p.isStartFightMotion,isJump=true,jumpRound=i,jumpConditionStr=h,showHero=q.fightShowHero,isShowBarrageBtn=true}fightProxy:setFightBaseData(s)fightProxy:setFightOperateType(r)a.battleInfo=q g.battleManager:creatFight(g.fightConst.COPY_KINGROAD_FIGHT,{id=c,chapter_id=d})end
function sendPass(a,b,c,d)g.network:sendMsg(g.netConst.CS_KINGROAD_PASS,function(b)a:onSuccessPass(b,c,d)end,{d,b})end
function onSuccessPass(a,b,c,d,e)if not b or b=="not_open"then a:_unlockAutoBusy()a:setAutoClimb(false)if not e then g.moduleManager.backScene()end g.alertSuspend:showAlert(lang"newYear_5")return end local f=tonumber((type(b)=="table"and(b.battle_result or(b.win and 1)))or(b=="ok"and 1)or 0)local h=tonumber((type(b)=="table"and b.starStatus)or 7)if h<=0 and f==1 then h=7 end if f==0 then a:_unlockAutoBusy()a:setAutoClimb(false)if e then g.timerManager:addTimer(.01,nil,function()g.alertSuspend:showAlert"Khiêu chiến Vương Giả Chi Lộ thất bại"if a._sceneRefreshCb then pcall(a._sceneRefreshCb)end end,1)else a:fightFailed()end elseif f==1 then local i=a:getChapterInfoById(c)if i then local j=i:getStronghStarNumById(d)local k=false local l=i.star_num i:changeStarNumByStrongh(d,h)local m=i.star_num if m>l then k=true end if j==0 and k then g.mainData.kingRoadData:addTodayUnlockNum(1)end if k then g.mainData.kingRoadData:successAttackChapter(c)local n=g.databaseManager.copyReader:getRowById(d)local o=n.stamina_cost_win g.mainData.userdata:delExecution(o)local p=a:dealStarReward(i,d)if e then if p and#p>0 and g.rewardListInfoManager then pcall(function()g.rewardListInfoManager:showInfo(p)end)end else g.moduleManager.open(g.panelNameConst.kingRoadStarRewardPanel,{chapter_id=c,id=d,backCb=function()g.moduleManager.backScene()end})end elseif not e then local q=CopyAccountDto:new()q.type=CopyAccountDto.TYPE_KING_ROAD q.starNum=i:getStronghStarNumById(d)q.tips=lang"ui_2047"g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=q})end end a:_unlockAutoBusy()if e then a:autoClaimChapterBox(c)g.timerManager:addTimer(.01,nil,function()if a._sceneRefreshCb then pcall(a._sceneRefreshCb)end end,1)end end end
function dealStarReward(a,b,c)local d=g.databaseManager.copyReader:getCopyInfoById(c)local e=b:getStronghStarChangeIndex(c)local f={}for h,i in ipairs(e)do local j=d.starConditionRewardArr[i]g.rewardManager:addRewardsByFixTb(j,false)for k,l in ipairs(j or{})do table.insert(f,l)end end return f end
_B(_M,"fightSuccess",1861,"fightFailed",4411)
local function l()if not g or not g.timerManager or g.timerManager._fastRepeatingTimerShimmed then return end g.timerManager._fastRepeatingTimerShimmed=true local a=g.timerManager.addTimer g.timerManager.addTimer=function(b,c,d,e,f,g,h,i)if(f==nil or f==0)and d==nil and e~=nil then d=e if g==nil then g=h end end return a(b,c,d,e,f,g,h,i)end end
_B(_M,"_getNowSec",2424,"_lockAutoBusy",1386,"_unlockAutoBusy",777,"_checkAutoBusyWatchdog",4620)
function setSkipBattleScene(a,b)a._skipBattleScene=(b~=false)end
_B(_M,"getSkipBattleScene",1895)
function setAutoClimb(a,b)l()a._autoClimbKingRoad=(b==true)a:_unlockAutoBusy()if a._autoClimbTimerId then g.timerManager:removeTimer(a._autoClimbTimerId)a._autoClimbTimerId=nil end if a._autoClimbKingRoad then a:setSkipBattleScene(true)a._autoClimbTimerId=g.timerManager:addTimer(.12,nil,a._onAutoClimbTick,0,nil,a)a:_onAutoClimbTick()end end
function getAutoClimb(a)return a._autoClimbKingRoad==true end
function _onAutoClimbTick(a)if not a._autoClimbKingRoad then if a._autoClimbTimerId then g.timerManager:removeTimer(a._autoClimbTimerId)a._autoClimbTimerId=nil end a:_unlockAutoBusy()return end a:_checkAutoBusyWatchdog()if a._autoBusy then return end pcall(function()a:stepAutoClimb()end)end
function regSceneRefreshCb(a,b,c)a._sceneRefreshCb=b a._sceneNextChapterCb=c end
function autoClaimChapterBox(a,b)if not b then return end local c=g.databaseManager.kingRoadCopyChapterReader:getCopyChapterInfoById(b)local d=(c and c.rewards and#c.rewards)or 3 local function e(f)if f>d then return end if not a:checkCanGetBoxByIndex(b,f)then e(f+1)return end local h=false local i=g.timerManager and g.timerManager:addTimer(2.5,function()if h then return end h=true e(f+1)end,nil,1)g.network:sendMsg(g.netConst.CS_KINGROAD_GETREWARD,function(d)if i and g.timerManager then pcall(function()g.timerManager:removeTimer(i)end)end if h then return end h=true if d=="ok"then local j=c and c.rewards and c.rewards[f]if j then g.rewardManager:addRewardsByFixTb(j,false)if g.rewardListInfoManager then pcall(function()g.rewardListInfoManager:showInfo(j)end)end end local k=a:getChapterInfoById(b)if k then k:setRewardTagByIndex(f,1)end g.mainData.kingRoadData:updateRedState()if a._sceneRefreshCb then pcall(a._sceneRefreshCb)end end e(f+1)end,{b,f-1},true)end e(1)end
function _settleKingRoadZeroScene(a,b,c,d)if type(b)=="table"and(b.battle_result~=nil or b.win~=nil)and not b.battleInfo then a:onSuccessPass(b,d,c,true)return end local e=""pcall(function()local a=require"game.battle.fight.FightReportCreater":ins()local d=require"game.battle.fight.FightUtils":ins()fightProxy:clearData()fightProxy:setFightData(b)local f=g.databaseManager.copyReader:getCopyInfoById(c)local h=f and f._fightInfo local i=f and f.attackControls local j={bgPic=h and h.pic,bgSound=h and h.music,appearance_type=h and h.appearance_type,dialog=h and h.dialog,fightCondition=h and h.judge,hideFightEffect=true,isJump=true,isShowBarrageBtn=false}fightProxy:setFightBaseData(j)fightProxy:setFightOperateType(i)local k=_G.IS_SERVER local l=_G.IS_CLIENTTEST local m=_G.sendNotification local n=_G._FIGHTLOGIC _G.IS_SERVER=true _G.IS_CLIENTTEST=true _G.sendNotification=function()end local o=d.FightLogInfo local p=require"game.battle.fight.FightOperateLogic":new()d.FightLogInfo=o _G._FIGHTLOGIC=p collectgarbage"stop"p:start()collectgarbage"restart"p:stop()_G._FIGHTLOGIC=n _G.IS_SERVER=k _G.IS_CLIENTTEST=l _G.sendNotification=m local q=a:getReport()if q then q.isUserJump=true e=GameUtil:zipData(amf3 .encode(q))end end)if e==""then pcall(function()e=GameUtil:zipData(amf3 .encode{isUserJump=true,appraisal=50})end)end a:_lockAutoBusy()g.network:sendMsg(g.netConst.CS_KINGROAD_PASS,function(b)a:onSuccessPass(b,d,c,true)end,{c,e})end
function stepAutoClimb(a)if not a._autoClimbKingRoad then return end a:_checkAutoBusyWatchdog()if a._autoBusy then return end if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGROAD)then a:setAutoClimb(false)g.alertSuspend:showAlert(lang"newYear_5")if a._sceneRefreshCb then pcall(a._sceneRefreshCb)end return end local b=a:getChapterId()if not b then a:setAutoClimb(false)return end local c=a:getStronghInfoByChapter(b)if not c then a:_lockAutoBusy()a:checkDataAvialable(function()a:_unlockAutoBusy()if a._sceneRefreshCb then pcall(a._sceneRefreshCb)end end)return end a:autoClaimChapterBox(b)local d=a:getAllShowStronghIds(b)or{}local e=a:getChapterInfoById(b)local f if e then for h,i in ipairs(d)do if not e:checkStronghIsPass(i)then f=i break end end end if not f then for j,k in ipairs(d)do if not a:checkCurStronghIsFinished(b,k)then f=k break end end end if f then if e and e:getStronghStarNumById(f)==0 then local l=g.mainData.kingRoadData:getTodayUnlockNum()local m=g.databaseManager.currentConfigReader:getKingRoadDailyNum()if l>=m then a:setAutoClimb(false)g.alertSuspend:showAlert(lang"translate_1221")if a._sceneRefreshCb then pcall(a._sceneRefreshCb)end return end end local n=g.databaseManager.copyReader:getRowById(f)local o=n and n.stamina_cost_win or 0 if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.ACTION,o,true)then a:setAutoClimb(false)if a._sceneRefreshCb then pcall(a._sceneRefreshCb)end return end a._skipBattleScene=true a:_lockAutoBusy()a:sendAttack(f,b)return end local p=g.databaseManager.kingRoadCopyChapterReader:getCopyChapterInfoById(b)local q=p and p.nextChapterId local r=require"game.modules.kingRoad.KingRoadProxy":ins()if q and r:checkChapterCanAttack(q)then a:_lockAutoBusy()a:setChapterId(q)a:checkDataAvialable(function()a:_unlockAutoBusy()if a._sceneNextChapterCb then pcall(function()a._sceneNextChapterCb(q)end)elseif a._sceneRefreshCb then pcall(a._sceneRefreshCb)end end)return end a:setAutoClimb(false)g.alertSuspend:showAlert"Đã hoàn thành Auto Vương Giả Chi Lộ chương hiện tại!"if a._sceneRefreshCb then pcall(a._sceneRefreshCb)end end end end,true)
_R("game/modules/kingRoad/kingRoadCopyPanel/KingRoadCopyRoadSprite",function(...) module(...,_SU"BaseUI",_PS)
KingRoadCopyPointItem=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyPointItem"
KingRoadCopyProxy=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyProxy"
_proxy=nil
_points=nil
_pointContainer=nil
_chapterId=nil
_maxSize=nil
COPY_SWORD_ARMATURE_URL="copy/fubenjian"
_B(_M,"dispose",4048,"clearSceneArmature",5848,"clearAllPoints",4982)
function ctor(a,...)
super.ctor(a,...)
a._proxy=KingRoadCopyProxy:ins()
a._points=nil
a._chapterId=nil
a._maxSize={0,0}
a._sceneArmatureContainer=Layout:create()
a:addChild(a._sceneArmatureContainer)
a._pointContainer=Layout:create()
a:addChild(a._pointContainer)
g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)
end
function refreshData(a,b)
a:clearAllPoints()
a._chapterId=b
local c=g.databaseManager.kingRoadCopyChapterReader:getCopyChapterInfoById(b)
a:reloadSceneArmature()
a._points={}
local d=a._proxy:getAllShowStronghIds(a._chapterId)or{}
local e=#d
local f=0
local h=0
a._hasMotionShowItem=false
for i=1,e do
local j=KingRoadCopyPointItem:new()
a._pointContainer:addChild(j)
local k=g.databaseManager.copyReader:getCopyInfoById(d[i])
local l=k.pos
local m=l[2]+a._posYGap
if l[1]>f then f=l[1]end
if m>h then h=m end
j:setPosition(ccp(l[1],m))
j:setData(d[i],a._chapterId)
table.insert(a._points,j)
end
a._maxSize={f,h}
end
function reloadSceneArmature(a)
local b=a._chapterId
local c=g.databaseManager.kingRoadCopyChapterReader:getCopyChapterInfoById(b)
local d=c.sceneEffect
if#d%3~=0 then
Logger.showFatal(string.format("副本章节的effect填写不正确，数组长度应该是3的倍数，章节ID为:%d",a._chapterId))
return
end
if a._lastEffects~=d then
a:clearSceneArmature()
a._lastEffects=d
local e=1
local f=#d
while f>e do
a:loadSceneArmature(d[e],d[e+1],d[e+2])
e=e+3
end
end
end
_B(_M,"loadSceneArmature",6715,"setBgHeightGap",563,"getMaxSize",61,"changeHasMotionShowItem",109,"checkHasMotionItem",51,"_motion2ShowItem",36,"createInstance",239) end)
_R("game/modules/kingRoad/kingRoadCopyPanel/KingRoadCopyScene",function()return function(...) module(...,_SU"BaseScene",_PS)KingRoadCopyRoadSprite=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyRoadSprite"KingRoadCopyBgSprite=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyBgSprite"FormationUtil=_RM"heroFormation.FormationUtil"BarrageProxy=_RM"barrage.BarrageProxy"KingRoadStarInfo=_RM"kingRoad.kingRoadCopyPanel.KingRoadStarInfo"KingRoadCopyProxy=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyProxy"KingRoadProxy=_RM"kingRoad.KingRoadProxy"_panel=nil _road=nil _copyChapterDto=nil _priceInfoItem=nil _starInfo=nil _normalBtnMask=nil _eliteBtnMask=nil _bg=nil _motionContainer=nil _pageNavigator=nil _chapters=nil _backBtnCb=nil baoxiangTX_A="common/baoxiangTX_A"baoxiangTX="common/baoxiangTX"baoxiangTX_A_1="common/baoxiangTX_A_1"baoxiangTX_A_2="common/baoxiangTX_A_2"
function dispose(a)if a._sceneAutoClimbTimerId then g.timerManager:removeTimer(a._sceneAutoClimbTimerId)a._sceneAutoClimbTimerId=nil end if a._proxy and a._proxy.setAutoClimb then a._proxy:setAutoClimb(false)a._proxy:regSceneRefreshCb(nil,nil)end g.assetManager:removeSpriteFrameByName"UI_cuplicate"a._proxy=nil a:removeRes()a:removeBindable()if a._effectSoundId then AudioEngine.stopEffect(a._effectSoundId)a._effectSoundId=nil end super.dispose(a)end
_B(_M,"clear",6237,"removeRes",3904,"loadRes",3903)
function addBindable(a)g.mainData.kingRoadData:bindSetter("_today_unlock_num",a.updateNum,a)end
function removeBindable(a)g.mainData.kingRoadData:unbindSetter("_today_unlock_num",a)end
function ctor(a,b,c)g.assetManager:addSpriteFrameByName"UI_cuplicate"a._tb=b a._panel=nil a._road=nil a._priceInfoItem=nil a._starInfo=nil a._bg=nil a._motionContainer=nil a._pageNavigator=nil a._chapters=nil a._barrageProxy=BarrageProxy:ins()a._proxy=KingRoadCopyProxy:ins()a:loadRes()end
function enterShow(a)local b=a._tb.copyChapterId a._proxy:setChapterId(b)if a._proxy:getStronghInfoByChapter(b)then a:dataReady()else a._proxy:checkDataAvialable(function()a:dataReady()end)end end
function dataReady(a)a:sceneReady()local b=a._tb.copyChapterId local c=a._proxy:getAllShowStronghIds(b)if c and#c>0 then a:initLayout()a:enterBarrageRoom()a:addBindable()else a:addBindable()a:backBtnHandler()g.alertSuspend:showAlert(lang"translate_1083")end end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_newdungeon_main"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._bgPanel=a._panel:getUIByName"Panel_bg"a._backBtn=a._panel:getUIByName"Button_back"a._bgPanel=a._panel:getUIByName"Panel_bg"a._motionContainer=a._panel:getUIByName"ScrollView_Bg"a._nameLbl=a._panel:getUIByName"Label_name"a._formationTipLbl=a._panel:getUIByName"Label_tag"a:initRedPoint()a.btn_formation=a._panel:getUIByName"Button_formation"a._lb_unlock_num=a._panel:getUIByName"Label_position_num"g.util.addLabelStroke(a._formationTipLbl,ccc3(00,00,00))g.util.addLabelStroke(a._lb_unlock_num)a._formationTipImg=a._panel:getUIByName"Image_tag"a:addSubComp()a:initStarInfo()a:normalBtnHandler()a:checkFormationStatus()a:updateNum()a:_initFastMenuBar()end
function addSubComp(a)a._bgSprite=KingRoadCopyBgSprite:new()a._bgPanel:addChild(a._bgSprite)a._road=KingRoadCopyRoadSprite:new()a._road:setPositionY(-g.config.fixSize.height/2)a._bgPanel:addChild(a._road)end
_B(_M,"initRedPoint",1545)
function initStarInfo(a)a._starInfo=KingRoadStarInfo:new()a._starInfo:regInfo(a._panel)end
_B(_M,"jump2DesCopy",4591,"normalBtnHandler",4600)
function refreshData(a,b)a._copyChapterDto=g.databaseManager.kingRoadCopyChapterReader:getCopyChapterInfoById(b)a._nameLbl:setText(a._copyChapterDto.name)local c=a._copyChapterDto.id a._bgSprite:resetData(c)a._bgHeightGap=a._bgSprite:getHeight()-768 a._road:setBgHeightGap(a._bgHeightGap)a._road:refreshData(c)a._starInfo:resetData(a._copyChapterDto)a:checkFormationStatus()local d=a._road:getMaxSize()local e=a._proxy:getAllShowStronghIds(c)local f=a._copyChapterDto.copyIds if#e==#f then a._motionContainer:setInnerContainerSize(CCSize(a._bgSprite:getWidth(),a._bgSprite:getHeight()))else local h=a:_caleMaxNum(d[1]+250,g.config.visibleSize.width)if h>a._bgSprite:getWidth()then h=a._bgSprite:getWidth()end local i=a:_caleMaxNum(d[2]+400,g.config.visibleSize.height)if i>a._bgSprite:getHeight()then i=a._bgSprite:getHeight()end a._motionContainer:setInnerContainerSize(CCSize(h,i))end a:_playBgMusic()a:playBgEffectSound()end
function updateNum(a)local b=g.databaseManager.currentConfigReader:getKingRoadDailyNum()local c=a._proxy:getTodayUnlockNum()a._lb_unlock_num:setText(b-c)end
function updateNextButton(a)a._btn_next=a._panel:getUIByName"Button_next"a._btn_next:setPosition(ccp(1029,163))a._btn_next:stopAllActions()if not a._copyChapterDto then return nil end local b=a._copyChapterDto.nextChapterId local c=KingRoadProxy:ins()if b and c:checkChapterCanAttack(b)then a._btn_next:setVisible(true)g.uiEffectUtil:playFloat(a._btn_next,ccp(-10,0),ccp(10,0),.5)else a._btn_next:setVisible(false)end end
_B(_M,"checkFormationStatus",7267,"creatRedPoint",5972,"playBgEffectSound",4244,"_pauseEffect",1477,"_playBgMusic",157,"getBgMusicId",1582,"_caleMaxNum",4737,"jumpToPercentBothDirection",2046,"getMotionContainerX",1218,"getRoadJumpPercent",8340,"enterBarrageRoom",1581,"leaveBarrageRoom",2,"backScene",2548,"backBtnHandler",531,"chatBtnHandler",1126,"formationHandler",1728)
function nextChapterHandler(a)if not a._copyChapterDto then return nil end local b=a._copyChapterDto.nextChapterId local c=KingRoadProxy:ins()if b and c:checkChapterCanAttack(b)then a._tb={copyChapterId=b,backBtnCb=function()end}local d=a._tb.copyChapterId a._proxy:setChapterId(d)if a._proxy:getStronghInfoByChapter(d)then a:jump2DesCopy()else a._proxy:checkDataAvialable(function()a:jump2DesCopy()end)end end end
function createTabEvent(a)local b={}b.Button_back=function(...)a:backBtnHandler()end b.Button_chat=function(...)a:chatBtnHandler()end b.Button_danmu=function()g.moduleManager.open(g.panelNameConst.barragePanel)end b.Button_formation=function()a:formationHandler()end b.Button_next=function()a:nextChapterHandler()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_chat=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_danmu=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_next=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
local function f()if not g or not g.timerManager or g.timerManager._fastRepeatingTimerShimmed then return end g.timerManager._fastRepeatingTimerShimmed=true local a=g.timerManager.addTimer g.timerManager.addTimer=function(b,c,d,e,f,g,h,i)if(f==nil or f==0)and d==nil and e~=nil then d=e if g==nil then g=h end end return a(b,c,d,e,f,g,h,i)end end
function _onSceneAutoClimbTick(a)if tolua.isnull(a)or not a._proxy then return end a:_refreshFastMenuBar()if a._proxy:getAutoClimb()and a._proxy._onAutoClimbTick then a._proxy:_onAutoClimbTick()end end
function _initFastMenuBar(a)if not a._panel or not tolua.isnull(a._fastMenuNode)then return end f()if a._sceneAutoClimbTimerId then g.timerManager:removeTimer(a._sceneAutoClimbTimerId)a._sceneAutoClimbTimerId=nil end a._sceneAutoClimbTimerId=g.timerManager:addTimer(.12,nil,a._onSceneAutoClimbTick,0,nil,a)a._proxy:regSceneRefreshCb(function()if not tolua.isnull(a)and a._panel then a:normalBtnHandler()a:updateNum()a:_refreshFastMenuBar()end end,function(b)if not tolua.isnull(a)and a._panel then a:jump2DesCopy()a:_refreshFastMenuBar()end end)local b=Layout:create()b:setSize(CCSize(440,44))b:setAnchorPoint(ccp(.5,.5))b:setPosition(ccp(568,590))b:setTouchEnabled(false)a._panel:addChild(b,999)a._fastMenuNode=b local function c(a,c)local d=Layout:create()d:setBackGroundColorType(1)d:setBackGroundColor(ccc3(25,35,50))d:setBackGroundColorOpacity(210)d:setSize(CCSize(210,38))d:setAnchorPoint(ccp(0,0))d:setPosition(ccp(a,3))d:setTouchEnabled(true)local e=Label:create()e:setFontSize(18)e:setPosition(ccp(105,19))g.util.addLabelStroke(e,ccc3(0,0,0))d:addChild(e)d:addTouchEventListener(function(a,b)if b==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)c()end end)b:addChild(d)return d,e end a._btnAutoClimb,a._lblAutoClimb=c(0,function()local b=not a._proxy:getAutoClimb()if b then a._proxy:setSkipBattleScene(true)end a._proxy:setAutoClimb(b)a:_refreshFastMenuBar()end)a._btnSkipBattle,a._lblSkipBattle=c(220,function()local b=not a._proxy:getSkipBattleScene()a._proxy:setSkipBattleScene(b)if not b and a._proxy:getAutoClimb()then a._proxy:setAutoClimb(false)end a:_refreshFastMenuBar()end)a:_refreshFastMenuBar()end
function _refreshFastMenuBar(a)if not a._proxy then return end if a._lblAutoClimb and not tolua.isnull(a._lblAutoClimb)then local b=a._proxy:getAutoClimb()a._lblAutoClimb:setText(b and"[Auto Leo Tháp: BẬT]"or"[Auto Leo Tháp: TẮT]")a._lblAutoClimb:setColor(b and ccc3(0x55,0xff,0x55)or ccc3(0xff,0xd7,0x00))end if a._lblSkipBattle and not tolua.isnull(a._lblSkipBattle)then local c=a._proxy:getSkipBattleScene()a._lblSkipBattle:setText(c and"[Skip Cảnh Đánh: BẬT]"or"[Skip Cảnh Đánh: TẮT]")a._lblSkipBattle:setColor(c and ccc3(0x55,0xff,0x55)or ccc3(0xff,0x99,0x55))end end end end,true)
_R("game/modules/kingRoad/kingRoadCopyPanel/KingRoadStarInfo",function(...) module(...,seeall("lib.Class"),_PS)
KingRoadCopyProxy=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyProxy"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"dispose",2223,"clearArmatureByIndex",6547,"new",544)
function regInfo(a,b)
a._proxy=KingRoadCopyProxy:ins()
a._template=b
a._lb_need_star=b:getUIByName("Label_star")
a._lb_total_star=b:getUIByName("Label_startotal")
a._lb_cur_star=b:getUIByName("Label_starnow")
a._panel_star=b:getUIByName("Panel_star")
a._boxBtn=b:getUIByName("Button_box")
a._star=b:getUIByName("Image_star")
a._scorePro=ProgressBarWithUI:new(b:getUIByName("ProgressBar_box"))
g.util.addLabelStroke(a._lb_need_star)
g.util.addLabelStroke(a._lb_total_star)
g.util.addLabelStroke(a._lb_cur_star)
local function c(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_DIANJIBAOXIANG)
end
if c==TOUCH_EVENT_ENDED then
a:getRewardHandler(1)
end
end
a._boxBtn:addTouchEventListener(c)
end
function resetData(a,b)
a._chapterDto=b
local c=a._chapterDto:getProgressMaxStarNum()
local d=a._proxy:getChapterStarNum(a._chapterDto.id)
a._scorePro:setPercent(d/c*100)
a._lb_total_star:setText(string.format("/%d",c))
a._lb_cur_star:setText(d)
a:updateBoxInfo()
end
function updateBoxInfo(a)
score=a._chapterDto:getScoreByBoxIndex(1)
a:clearArmatureByIndex(1)
local b=4
local c=a._proxy:getChapterStarNum(a._chapterDto.id)
if score then
a._panel_star:setVisible(true)
a._lb_need_star:setText(tostring(score))
if c>=score then
if a:checkCanGetBoxReward(1)then
a._armature1=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a._boxBtn)
a._armature1_down=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a._boxBtn,-999)
a._armature1:setScale(0.7)
a._armature1_down:setScale(0.7)
a._boxBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_full",b)))
else
a._boxBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_open",b)))
end
else
local d=string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_close",b))
a._boxBtn:loadTextureNormal(d)
a:clearArmatureByIndex(1)
end
else
a._panel_star:setVisible(false)
end
end
_B(_M,"checkCanGetBoxReward",2040)
function getRewardHandler(a,b)
local c=function()a:updateBoxInfo()end
g.moduleManager.open(g.panelNameConst.kingRoadCopyBoxPanel,{chapterDto=a._chapterDto,boxIndex=b,cb=c})
end end)
_R("game/modules/kingRoad/kingRoadCopyStarReward/KingRoadStarRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
KingRoadCopyProxy=_RM"kingRoad.kingRoadCopyPanel.KingRoadCopyProxy"
CopyStarRewardCell=_RM"copy.copyStarReward.CopyStarRewardCell"
COPY_SUCCESS_WIN_TITLE="copy/zhandoushengliTX_hengfu_guang"
_B(_M,"clear",625)
function ctor(a,b,c)
super.ctor(a)
g.assetManager:loadRes(COPY_SUCCESS_WIN_TITLE)
a._chapter_id=c.chapter_id
a._copyId=c.id
a._backCb=c.backCb
a._proxy=KingRoadCopyProxy:ins()
a:setBlackBg()
a:initLayout()
a:resetData()
a:winTitleMotion()
a:startMotion()
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)
end
_B(_M,"initLayout",7135,"winTitleMotion",4395,"startMotion",3925,"resetData",7442,"backBtnHandler",2560,"createTabEvent",2756,"createTabSound",1974,"getName",390) end)
_R("game/modules/kingRoad/kingRoadSelectPanel/KingRoadSelectListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
KingRoadProxy=_RM"kingRoad.KingRoadProxy"
CopyConsts=_RM"copy.CopyConsts"
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"
CCP_MAP={ccp(170,182+64),ccp(184,333+64),ccp(187,183+64),ccp(192,297+64),ccp(170,153+64)}
ARMATURE_MAP={}
function dispose(a)
a:clearSwordArmature()
a:clearBuildingArmature()
a.proxy=nil
super.dispose(a)
end
_B(_M,"removeJiBanItems",3922,"clearSwordArmature",3317,"clearBuildingArmature",3314)
function ctor(a)
super.ctor(a)
a.proxy=KingRoadProxy:ins()
a._container=Layout:create()
a:addChild(a._container)
a._layout=g.baseJsonUI:new("UI_cuplicate_chooseItem")
a._container:addChild(a._layout)
a._chapterLbl=a._layout:getUIByName("Label_chapter")
a._chapterBgImg=a._layout:getUIByName("Image_chapterBg")
a._nameImg=a._layout:getUIByName("Image_name_word")
a._nameBgImg=a._layout:getUIByName("Image_nameBg")
a._starLbl=a._layout:getUIByName("Label_star")
a._buildingPanel=a._layout:getUIByName("Panel_building")
a._starImg=a._layout:getUIByName("Image_star")
a._starBgImg=a._layout:getUIByName("Image_starBg")
a._completeImg=a._layout:getUIByName("Image_complete")
a._hasBoxImg=a._layout:getUIByName("Image_prompt")
a._conditionLbl=a._layout:getUIByName("Label_condition")
a._conditionBgImg=a._layout:getUIByName("Image_condition")
a._openFuncPanel=a._layout:getUIByName("Panel_function")
a._openFuncNameImg=a._layout:getUIByName("Image_functionName")
a._jibanItemContainer=a._layout:getUIByName("Panel_jiban")
a._jibanImg=a._layout:getUIByName("Image_jiban")
g.util.addLabelStroke(a._conditionLbl)
a._buildingImg=ImageView:create()
a._buildingPanel:addChild(a._buildingImg)
a._buildingImg:setAnchorPoint(ccp(0,0))
a:addEvents()
a:runHasBoxImgMotion()
end
_B(_M,"runHasBoxImgMotion",6443)
function setData(a,b,c)
super.setData(a,b,c)
local d=c%(#CCP_MAP)
if d==0 then d=5 end
a._container:setPosition(CCP_MAP[d])
local e=tonumber(b:getData().id)
a._chapterId=e
a._chapterDto=g.databaseManager.kingRoadCopyChapterReader:getCopyChapterInfoById(e)
a._nameBgImg:loadTexture(string.format("%s%s.png",g.resPathConst.UI_COPY,"cuplicate_title_copyElite"))
a._chapterLbl:setText(a._chapterDto.chapterName)
a._chapterBgImg:setSize(CCSize(a._chapterLbl:getSize().width+20,a._chapterBgImg:getSize().height))
a._nameImg:loadTexture(string.format("%scopy_word/%s.png",g.resPathConst.PublicSource,a._chapterDto.nameWordImage))
a._nameBgImg:setSize(CCSize(a._nameImg:getSize().width+76,a._nameBgImg:getSize().height))
local f=a._chapterDto.iconOffset
local h=ccp(f[1]or 0,f[2]or 0)
a._buildingImg:setPosition(h)
a._buildingImg:loadTexture(string.format("%scopyBuilding/%s.png",g.resPathConst.GameImage,a._chapterDto.icon))
a._isLast=b:getData().isLast
a:updateChapter()
a:updateJiBanLayer()
end
function updateChapter(a,b)
a._openFuncPanel:setVisible(false)
a._chapterBgImg:setVisible(true)
a._nameBgImg:setVisible(true)
a._conditionLbl:setText("")
a._conditionBgImg:setVisible(false)
local c=a._chapterDto.id
if b then
g.util:shader(a._container,1,true)
if a._buildingArmature then a._buildingArmature:setVisible(false)end
else
g.util:shader(a._container,0,true)
if a._buildingArmature then a._buildingArmature:setVisible(true)end
end
local d=a._chapterDto:getProgressMaxStarNum()or 0
local e=a.proxy:getChapterStarNum(c)or 0
a._starLbl:setText(string.format("%d/%d",e,d))
a._completeImg:setVisible(d==e)
a:checkHasBox()
a:clearBuildingArmature()
a._lastArmatureName=nil
local f=a.proxy:checkChapterCanAttack(c)
if f then
g.util:shader(a,0,true)
if a.proxy:checkChapterIsPassed(c)then
a:clearSwordArmature()
else
a:addSwordArmature()
end
if a._chapterDto.icon then
a:initBuildingArmature(g.util:split(a._chapterDto.icon,"_")[2])
end
else
g.util:shader(a,1,true)
a:clearSwordArmature()
end
a._buildingImg:setTouchEnabled(f)
a._starBgImg:setVisible(f)
end
_B(_M,"updateJiBanLayer",8176,"checkItemStatus",5130)
function checkHasBox(a)
local b=a._chapterId
local c=false
if a.proxy:checkHasBoxReward(b)then
c=true
end
a._hasBoxImg:setVisible(c)
end
_B(_M,"addSwordArmature",4079,"createSwordArmature",3994,"initBuildingArmature",7304)
function openChapter(a)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGROAD)then
local b={copyChapterId=a._chapterId,backBtnCb=function()
if a.updateChapter then a:updateChapter()end
end}
g.moduleManager.open(g.sceneNameConst.kingRoadCopyScene,b,true)
else
g.alertSuspend:showAlert(lang("newYear_5"))
end
end
function addEvents(a)
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
if a.proxy:checkChapterCanAttack(a._chapterId)then
local d=g.soundConst.SOUND_CLICK_BUILD
if d then
AudioEngine.playEffectByID(d)
end
a._buildingImg:setScale(1.1)
end
elseif c==TOUCH_EVENT_ENDED then
a:openChapter()
if a._buildingImg then a._buildingImg:setScale(1)end
else
if a._buildingImg then a._buildingImg:setScale(1)end
end
end
a._buildingImg:addTouchEventListener(b)
end end)
_R("game/modules/kingRoad/kingRoadSelectPanel/KingRoadSelectListItem_bg",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1019)
function initlayout(a)a._roadBgImg=ImageView:create()a._roadBgImg:setAnchorPoint(ccp(0,.5))a._roadBgImg:setPositionY(384)a:addChild(a._roadBgImg)end
_B(_M,"setData",5947) end)
_R("game/modules/kingRoad/kingRoadSelectPanel/KingRoadSelectListItem_line",function(...) module(...,_SU"BaseListViewCell",_PS)
KingRoadProxy=_RM"kingRoad.KingRoadProxy"
CCP_MAP={ccp(170+75,182+20),ccp(184+70,333-30),ccp(187+75,183+51),ccp(192+75,297-70),ccp(170+55,153+10)}
_B(_M,"dispose",793)
function ctor(a)
super.ctor(a)
a._proxy=KingRoadProxy:ins()
a._roadImg=ImageView:create()
a._roadImg:setAnchorPoint(ccp(0,0))
a:addChild(a._roadImg)
end
function setData(a,b,c)
super.setData(a,b,c)
a:clearOpenMotion()
local d=tonumber(b:getData().id)
a._chapterId=d
local e=c%5
if e==0 then e=5 end
if a._lineType~=e then
a._lineType=e
a._roadImg:setPosition(CCP_MAP[e])
a._roadImg:loadTexture(string.format("%scopyRoad/road_%d.png",g.resPathConst.GameImage,e))
end
a._isLast=b:getData().isLast
a._roadImg:setVisible(not a._isLast)
if not a._isLast then
a._chapterDto=g.databaseManager.kingRoadCopyChapterReader:getCopyChapterInfoById(d)
local f=a._chapterDto.nextChapterId
if f then
local h=a._proxy:checkChapterCanAttack(f)
if not h then
g.util:shader(a._roadImg,1,true)
else
g.util:shader(a._roadImg,0,true)
end
end
end
end
_B(_M,"playOpenMotion",7214,"clearOpenMotion",3984) end)
_R("game/modules/kingRoad/kingRoadSelectPanel/KingRoadSelectSprite",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
KingRoadProxy=_RM"kingRoad.KingRoadProxy"
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
KingRoadSelectListItem=_RM"kingRoad.kingRoadSelectPanel.KingRoadSelectListItem"
KingRoadSelectListItem_bg=_RM"kingRoad.kingRoadSelectPanel.KingRoadSelectListItem_bg"
KingRoadSelectListItem_line=_RM"kingRoad.kingRoadSelectPanel.KingRoadSelectListItem_line"
_B(_M,"dispose",5736)
function ctor(a)
super.ctor(a)
a.proxy=KingRoadProxy:ins()
a:initlayout()
end
function initlayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_chooseBg")
a:addChild(a._layout)
a._listView_bg=ListViewWithBaseCellAdapter:new()
a._listView_bg:regUI(a._layout:getUIByName("ListView_bg"),KingRoadSelectListItem_bg,341)
a._listView_line=ListViewWithBaseCellAdapter:new()
a._listView_line:regUI(a._layout:getUIByName("ListView_line"),KingRoadSelectListItem_line,341)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a._layout:getUIByName("ListView_cell"),KingRoadSelectListItem,341)
a._listView:regScorllViewEventCb(a.scrollHandler,a)
end
function cellLineCreator(a,b,c)
local d="KingRoadSelectListItem_line"..(b%5)
local e=a._listView_line:getCellByCellTypeFromPool(d)
if e~=nil then
return e
end
e=KingRoadSelectListItem_line:new()
e:setCellType(d)
return e
end
function cellBgCreator(a,b,c)
local d="KingRoadSelectListItem_bg"..(b%5)
local e=a._listView_bg:getCellByCellTypeFromPool(d)
if e~=nil then
return e
end
e=KingRoadSelectListItem_bg:new()
e:setCellType(d)
return e
end
_B(_M,"scrollHandler",3212,"setMoveEnable",930,"setData",7609,"forceJumpIndex",3225,"upToTopLayer",5034,"recheckData",1774,"createInstance",239) end)
