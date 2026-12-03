local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/actMonsterNian/ActMonsterNianChapterInfoDto",function(...) module(...,seeall("lib.Class"),_PS)BitArray=require("lib.BitArray")
function ctor(a,...)
super.ctor(a,...)
a.chapter_id=nil
a.is_get_reward=nil
a.strongh_ids={}
a.map_strongh_ids={}
a.star_num=0
end
function setData(a,b,c)
if b and c then
local d={}
local e=g.databaseManager.actMonsterNianCopyChapterReader:getCopyChapterInfoById(b)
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
local b=g.databaseManager.actMonsterNianCopyChapterReader:getCopyChapterInfoById(a.chapter_id)
local c=b:getMaxStarNum()
if a.star_num>=c then
return true
end
end
end
_B(_M,"setRewardTagByIndex",3138)
function checkHasBoxReward(a)
local b=g.databaseManager.actMonsterNianCopyChapterReader:getRowById(a.chapter_id)
local c=b["score_require"]
for d,e in pairs(c)do
if a.star_num>=e and not a.box_reward_tag[d]then
return true
end
end
end
function checkCanGetBoxByIndex(a,b)
local c=g.databaseManager.actMonsterNianCopyChapterReader:getRowById(a.chapter_id)
local d=c["score_require"]
if b<=a.box_num then
for e,f in pairs(d)do
if e==b and not a.box_reward_tag[e]and a.star_num>=f then
return true
end
end
end
end
_B(_M,"getAllShowStronghIds",7213,"getStronghStarNumById",6349,"checkStronghIsFinished",4565,"checkStronghStarIsReach",4584,"checkStronghIsPass",3400,"retsetStarNum",6383,"calculateIsPass",6452,"changeStarNumByStrongh",6536,"getStronghStarChangeIndex",6533) end)
_R("game/modules/actMonsterNian/ActMonsterNianCopyChapterDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
chapterName=nil
description=nil
icon=nil
background_pic=nil
background_music=nil
background_EffectSound=nil
level_limit=nil
copyIds=nil
rewards=nil
scores=nil
copyType=nil
nextChapterId=nil
preChapterId=nil
copyIdsIndex=nil
openChapters=nil
requireChapters=nil
isShow=nil
firstDialogId=nil
nameWordImage=nil
dropItems=nil
hasTransferEffect=nil
transferEffects=nil
transferDialogId=nil
beforeTransferEffects=nil
_B(_M,"ctor",7578)
function parseDB2Dto(a,b)
if b==nil then return end
a.id=b.id
a.name=b.name
a.chapterName=b.chapter
a.description=b.description
a.icon=b.icon
a.iconOffset=b.icon_offset
a.isShow=b.is_show
a.firstDialogId=b.copy_first_dialog_id
a.nameWordImage=b.image_name_word
a.fightEndFragmentMotionInfo=b.starsFall
local c=g.databaseManager.copyBgReader:getAllIds()
local d=false
for e,f in ipairs(c)do
if a.id==f then d=true break end
end
if d then
a.background_pic=g.databaseManager.copyBgReader:getRowById(a.id).bg
else
a.background_pic="sceneBg1.jpg"
end
a.background_music=b.background_music
a.background_EffectSound=b.background_sound
a.level_limit=b.level_require
a.copyType=b.copy_type
a.nextChapterId=b.next_copy
a.preChapterId=b.pre_copy
a.openChapters=b.open_copy_id
a.passCopyDes=b.passcopy_des
a.requireChapters=b.require_copy_id or{}
a.sceneEffect=b.effect or{}
a.openFuncNamePic=b.open_function_name
a.dropItems=b.hero_drop or{}
a.hasTransferEffect=b.if_effect or 0
a.transferEffects=b.transEffect
a.transferDialogId=b.trans_dialoggroup or 0
a.beforeTransferEffects=b.trans_backEffect
a.copyIds={}
local h=1
while true do
local i=b["strongh_"..h]
if i==nil then break end
table.insert(a.copyIds,i)
h=h+1
end
if#a.copyIds~=b.strongh_number then
Logger.showFatal(string.format("副本章节的据点数量填写不匹配，章节ID为:%d",a.id))
end
a.copyIdsIndex={}
for j=1,999 do
local k=b["strongh_"..j]
if k~=nil and k~=0 and k~=""then
a.copyIdsIndex[k]=j
else
break
end
end
a.rewards={}
if b.reward_1~=nil and#b.reward_1>0 then
table.insert(a.rewards,b.reward_1)
if b.reward_2~=nil and#b.reward_2>0 then
table.insert(a.rewards,b.reward_2)
if b.reward_3~=nil and#b.reward_3>0 then
table.insert(a.rewards,b.reward_3)
end
end
end
a.scores=b.score_require or{}
if#a.rewards~=#a.scores then
Logger.showFatal(string.format("副本章节的奖励数量填写不匹配，字段名称为score_require和reward_x，章节ID为:%d",a.id))
end
end
_B(_M,"getBoxNum",194,"getMaxStarNum",881,"getProgressMaxStarNum",881,"getRewardByBoxIndex",762,"getScoreByBoxIndex",763) end)
_R("game/modules/actMonsterNian/ActMonsterNianProxy",function(...) module(...,_SC"BaseProxy",_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"
actMonsterNianData=g.mainData.actMonsterNianData
_ins=nil
_B(_M,"ins",951)
function essentialData(a)return{actMonsterNianData}end
function getChapterIds(a)
local b=g.databaseManager.actMonsterNianCopyChapterReader:getAllIds()
local c={}
if not b then
return c
end
for d,e in ipairs(b)do
local f=g.databaseManager.actMonsterNianCopyChapterReader:getRowById(e)
table.insert(c,f)
end
return c
end
function checkChapterIsPassed(a,b)return actMonsterNianData:checkChapterIsPassed(b)end
function checkHasBoxReward(a,b)return actMonsterNianData:checkHasBoxReward(b)end
function checkChapterCanAttack(a,b)
if actMonsterNianData:getInfoByChapterId(b)then
return true
else
local c=g.databaseManager.actMonsterNianCopyChapterReader:getRowById(b)
local d=c["require_copy_id"]
if not d or#d<=0 then
return true
end
end
end
_B(_M,"getAllOpenedCopyChapter",1036,"checkHasOpenedByChapterId",3519)
function getChapterStarNum(a,b)
local c=actMonsterNianData:getInfoByChapterId(b)
if c then
return c["star_num"]
end
end end)
_R("game/modules/actMonsterNian/ActMonsterNianScene",function(...) module(...,_SU"BaseScene",_PS)
ActMonsterNianSelectSprite=_RM"actMonsterNian.actMonsterNianSelectPanel.ActMonsterNianSelectSprite"
BarrageProxy=_RM"barrage.BarrageProxy"
enDialogProxy=_RM("dialog.EnDialogProxy"):ins()
actMonsterNianProxy=_RM("actMonsterNian.ActMonsterNianProxy"):ins()
LessTimeLabelAdapter2=_RU"LessTimeLabelAdapter2"
FIRST_ID=200001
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
a.restTimer:dispose()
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
a:checkDialog()
a:sceneReady()
a:enterBarrageRoom()
g.mainData.actMonsterNianData:setRedTag(g.timeManager:getServerTime())
a._bgSound=AudioEngine.playEffectByID(100)
end
function checkDialog(a)
local b=actMonsterNianProxy:getChapterStarNum(FIRST_ID)or 0
if b==0 then
enDialogProxy:showDialog(g.mainData.userdata.currentConfig.monster_nian_first_dialog_id)
end
end
function initlayout(a)
a._panel=g.baseJsonUI:new("UI_monster_nian_choose")
a:addWidget(a._panel)
a._selectSpContainer=a._panel:getUIByName("Panel_bg")
a._btnBack=a._panel:getUIByName("Button_back")
a.restTimeLab=a._panel:getUIByName("Label_rest_time")
a.restTimer=LessTimeLabelAdapter2:new()
a.restTimer:regInfo(a.restTimeLab,a.actTimerFunc,a,a.actTimerComplete,a)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createSoundTab())
a._normalSp=nil
a:initNormalSelectSp({type=2})
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ACT_MONSTER_NIAN).endTime or 0
local c=g.timeManager:getServerTime()
local d=b-c
if d<=0 then
a.restTimeLab:setText(lang("newYear_5"))
else
a.restTimer:setLessTime(d)
end
end
function actTimerFunc(a,b)
a.restTimeLab:setText(string.format(lang("translate_2072"),g.timeUtil:getTimeString(b)))
end
function actTimerComplete(a,b)a.restTimeLab:setText(lang("newYear_5"))end
function initNormalSelectSp(a,b)
if not a._normalSp then
a._normalSp=ActMonsterNianSelectSprite:new()
a._selectSpContainer:addChild(a._normalSp)
end
a._normalSp:setData(b)
end
_B(_M,"enterBarrageRoom",3561,"formationBtnHandler",1123)
function createEventTab(a)
local b={}
b["Button_back"]=function()g.moduleManager.backScene()end
b["Button_formation"]=function(...)a:formationBtnHandler()end
b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,51)end
return b
end
function createSoundTab(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_formation"]=g.soundConst.SOUND_TX_UI_BUZHEN
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"backScene",3565) end)
_R("game/modules/actMonsterNian/actMonsterNianCopyInfo/ActMonsterNianCopyInfo",function(...) module(...,_SU"BasePanel",_PS)
actMonsterNianProxy=_RM("actMonsterNian.ActMonsterNianProxy"):ins()
actMonsterNianCopyProxy=_RM("actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyProxy"):ins()
ActMonsterNianCopyInfoSprite=_RM"actMonsterNian.actMonsterNianCopyInfo.ActMonsterNianCopyInfoSprite"
function dispose(a)
if a._info_sprite then
a._info_sprite:dispose()
end
a._info_sprite=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._copyId=c["copyId"]
a._chapter_id=c["chapter_id"]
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
a._info_sprite=ActMonsterNianCopyInfoSprite:new()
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
local b=actMonsterNianCopyProxy:getStarNumByStronghId(a._chapter_id,a._copyId)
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
actMonsterNianCopyProxy:sendAttack(a._copyId,a._chapter_id,b)
end
_B(_M,"resetAtkNum",2)
function getName(a)return g.panelNameConst.actMonsterNianCopyInfo end end)
_R("game/modules/actMonsterNian/actMonsterNianCopyInfo/ActMonsterNianCopyInfoSprite",function(...) module(...,_SU"BaseUI",_PS)
ActMonsterNianStarRewardCell=_RM"actMonsterNian.actMonsterNianCopyInfo.ActMonsterNianStarRewardCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"dispose",2945,"ctor",1019)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_monster_nian_fight")
a:addChild(a.layout)
a._lb_cost_engry=a.layout:getUIByName("Label_num")
a._lb_power=a.layout:getUIByName("Label_power")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a.layout:getUIByName("ListView_show"),ActMonsterNianStarRewardCell,140,3)
a.layout:addEvent(a:createTabEvent())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"resetData",2316)
function regBtnCb(a,b)a._fightCb=b end
_B(_M,"updateLayout",7761,"createTabEvent",5168)
function createTabSound(a)
local b={}
b["Button_pk"]=g.soundConst.SOUND_TX_UI_FUBEN
b["Button_army"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"createInstance",239) end)
_R("game/modules/actMonsterNian/actMonsterNianCopyInfo/ActMonsterNianStarRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
actMonsterNianCopyProxy=_RM("actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyProxy"):ins()
_B(_M,"ctor",1015,"initLayout",5532,"setData",7223)
function refreshUI(a)
local b=a._data.chapter_id
local c=a._data.copy_id
local d=actMonsterNianCopyProxy:checkStronghStarIsReach(b,c,a._index)
local e=""
if d then
e=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_cuplicate_icon_reach")
else
e=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_cuplicate_icon_undone")
end
a._markImg:loadTexture(e)
end end)
_R("game/modules/actMonsterNian/actMonsterNianCopyPanel/ActMonsterNianCopyBgCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"dispose",2206,"ctor",223,"removeArmatureRes",3917,"getWidth",76,"getHeight",52,"createInstance",239)
if not _patchedRecheck4BgCell_scripts_game_modules_actMonsterNian_actMonsterNianCopyPanel_ActMonsterNianCopyBgCell_lua_V1 then _patchedRecheck4BgCell_scripts_game_modules_actMonsterNian_actMonsterNianCopyPanel_ActMonsterNianCopyBgCell_lua_V1=true function resetData(a,b)if a.removeArmatureRes then pcall(a.removeArmatureRes,a)end local c=g.databaseManager.backgroundReader:getInfoById(b)if not c then return end local d=ImageView:create()d:setAnchorPoint(ccp(0,0))d:loadTexture(string.format("%s%s.jpg",g.resPathConst.CopyBg,c.pic))d:setPositionY(-g.config.max_desigh_h*.5)a:addChild(d)a._width=d:getContentSize().width a._height=d:getContentSize().height a._urlMap={}for e,f in ipairs(c.effectIds or{})do local h=g.databaseManager.backgroundEffectReader:getRowById(f.id)if h and h.name then local i=string.format("common/%s",h.name)a._urlMap[#a._urlMap+1]=i g.assetManager:loadRes(i)local j=CCArmature:create(h.name)if j and not tolua.isnull(j)then j:setPosition(ccp(f.x or 0,f.y or 0))local k=j.getAnimation and j:getAnimation()if k and k.play then pcall(k.play,k,h.name,-1,-1,1)end if _G.__safeAttachNodeOrWidget then _G.__safeAttachNodeOrWidget(a,j,0)else a:addNode(j)end end end end end end end)
_R("game/modules/actMonsterNian/actMonsterNianCopyPanel/ActMonsterNianCopyBgSprite",function(...) module(...,_SU"BaseUI",_PS)
ActMonsterNianCopyBgCell=_RM"actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyBgCell"
_B(_M,"dispose",123,"ctor",129,"_initLayout",1866)
function resetData(a,b)
a._id=b
a:_clearCells()
local c=g.databaseManager.copyBgReader:getRowById(a._id)
local d=c.bg
local e=g.databaseManager.backgroundReader:getIdArrById(d)
a._cells={}
local f=0
local h=g.config.max_desigh_h
for i,j in ipairs(e)do
local k=ActMonsterNianCopyBgCell:new()
k:resetData(j)
a._cellContainer:addChild(k)
k:setPosition(ccp(f,0))
f=f+k:getWidth()
a._cells[#a._cells+1]=k
local l=k:getHeight()
if l>h then
h=l
end
end
a._width=f
a._height=h
end
_B(_M,"getWidth",76,"getHeight",52,"_clearCells",3985,"createInstance",239) end)
_R("game/modules/actMonsterNian/actMonsterNianCopyPanel/ActMonsterNianCopyBoxPanel",function(...) module(...,_SU"BasePanel",_PS)
actMonsterNianCopyProxy=_RM("actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyProxy"):ins()
DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_type=nil
_B(_M,"dispose",4039,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
super.ctor(a)
a._chapterDto=c["chapterDto"]
a._box_index=c["boxIndex"]
a._call_back=c["cb"]
a:initLayout()
a:setOutSideClose(true)
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
local b=a._panel:getUIByName("Label_title")
b:setText(lang("legion_box_reward"))
a._btn_reward=a._panel:getUIByName("Button_confirm")
local c=ImageView:create()
c:setAnchorPoint(ccp(0,0))
c:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_star"))
c:setPosition(ccp((34-c:getContentSize().width)/2,(34-c:getContentSize().height)/2))
a._panel:addChild(c)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,100)
local d=a._chapterDto.rewards[a._box_index]
if#d>4 then
a._list_adapter:resetData(d)
else
a:_setItemContainerData(d)
a._list_adapter:resetData({})
end
local e=a._chapterDto:getScoreByBoxIndex(a._box_index)
local f=actMonsterNianCopyProxy:getChapterStarNum(a._chapterDto.id)
local h=a._panel:getUIByName("Label_information")
local i=a._panel:getUIByName("Label_num")
local j=a._panel:getUIByName("Label_information2")
h:setText(lang("ui_538"))
i:setText(tostring(e))
j:setText(lang("armRecuit_3"))
h:setAnchorPoint(ccp(1,0.5))
i:setAnchorPoint(ccp(0.5,0.5))
j:setAnchorPoint(ccp(0,0.5))
local k=a._chapterDto.id
local l=actMonsterNianCopyProxy:checkCanGetBoxByIndex(k,a._box_index)
if f>=e then
if l then
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:setTouchEnabled(true)
g.util:shader(a._btn_reward,0)
i:setColor(ccc3(0,255,0))
else
a._btn_reward:setTitleText(lang("have_get_reward"))
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
i:setColor(ccc3(0,255,0))
end
else
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
i:setColor(ccc3(255,0,0))
end
a._btn_reward:enableTitleStroke(ccc3(0,0,0),1,true)
local m,n=i:getPosition()
local o=i:getContentSize()
h:setPosition(ccp(m-o.width*0.5,n))
local p=c:getSize()
c:setPosition(ccp(m+o.width*0.5,n-p.height*0.5))
local q=c:getPositionX()
j:setPosition(ccp(q+p.width,n))
end
_B(_M,"_initItemContainer",2289,"_setItemContainerData",7517)
function getReward(a)
actMonsterNianCopyProxy:sendGetBoxReward(a._chapterDto.id,a._box_index,function()
local b=a._call_back
a:close()
if b then
b()
end
end)
end
_B(_M,"createEventTab",2616,"createTabSound",1933)
function getName(a)return g.panelNameConst.actMonsterNianCopyBoxPanel end end)
_R("game/modules/actMonsterNian/actMonsterNianCopyPanel/ActMonsterNianCopyPointItem",function(...) module(...,_SU"BaseUI",_PS)
actMonsterNianCopyProxy=_RM("actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
_jsonUI=nil
_nameLbl=nil
_copyId=nil
function dispose(a)
g.assetManager:removeRes("common/fubenrenchuxianTX")
a:_clearSwordArmature()
a._headImg:stopAllActions()
a._jsonUI=nil
super.dispose(a)
end
_B(_M,"_createSwordArmature",3994,"ctor",4032,"addNoter",2,"removeNoter",2)
function _initLayout(a)
a._jsonUI=g.baseJsonUI:new("UI_cuplicate_judian")
a:addChild(a._jsonUI)
a._nameLbl=a._jsonUI:getUIByName("Label_name")
g.util.addLabelStroke(a._nameLbl)
a._headPanel=a._jsonUI:getUIByName("Panel_army")
a._headImg=ImageView:create()
a._headPanel:addChild(a._headImg)
a._swordPanel=a._jsonUI:getUIByName("Panel_sword")
a._starPanel=a._jsonUI:getUIByName("Panel_star")
a._image_shadow=a._jsonUI:getUIByName("Image_shadow")
a._headImg:setTouchEnabled(true)
a._headImg:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
a:_runHeadClickAction()
elseif c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(a._dto.enterEffectId)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACT_MONSTER_NIAN)then
if actMonsterNianCopyProxy:checkCurStronghIsFinished(a._chapter_id,a._copyId)then
g.alertSuspend:showAlert(lang("translate_1081"))
else
g.moduleManager.open(g.panelNameConst.actMonsterNianCopyInfo,{copyId=a._copyId,chapter_id=a._chapter_id})
end
else
g.alertSuspend:showAlert(lang("newYear_5"))
end
elseif c==TOUCH_EVENT_CANCELED then
a:_runHeadNormalAction()
end
end)
a._img_finish=ImageView:create()
local b=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_manxingtongguan")
a._img_finish:setVisible(false)
a._img_finish:loadTexture(b)
a._jsonUI:addChild(a._img_finish)
end
_B(_M,"_runHeadClickAction",5921,"_runHeadNormalAction",5920)
function setData(a,b,c)
a:_showNodes(false)
a._copyId=b
a._chapter_id=c
a._dto=g.databaseManager.copyReader:getCopyInfoById(b)
a._nameLbl:setText(a._dto.name)
a._headHeight=0
a._headScale=1
if a._dto.icon and a._dto.icon~=""then a:_refreshHead()end
a:_refreshStarLbl()
if a._dto.stronghType==3 then
a._nameLbl:setColor(ccc3(0xD7,0x38,0xEE))
elseif a._dto.stronghType==2 then
a._nameLbl:setColor(ccc3(0x25,0xa5,0xEF))
else
a._nameLbl:setColor(ccc3(0xFF,0xFC,0xED))
end
local d=a._headHeight+a._headImg:getPositionY()+30
a._nameLbl:setPositionY(d)
a._starPanel:setPositionY(d+15)
a._swordPanel:setPositionY(a._nameLbl:getPositionY()+80)
a._img_finish:setPositionY(a._headHeight*0.5+a._headImg:getPositionY())
a:_headImageRunAction(a._headImg:getPositionY())
local e=actMonsterNianCopyProxy:checkCurStronghIsFinished(a._chapter_id,a._copyId)
a._img_finish:setVisible(e)
end
_B(_M,"_refreshHead",7973)
function _headImageRunAction(a)
local b=actMonsterNianCopyProxy:getStarNumByStronghId(a._chapter_id,a._copyId)
if(b==0)then
local c,d=a._headImg:getPosition()
local e=function()
a:_runHeadNormalAction()
a:_addSwordArmature()
a:_showNodes(true)
UIEffectUtil:playArmatureOnce("fubenrenchuxianTX",nil,ccp(0,0),1,a._image_shadow)
end
local f=CCArray:create()
if(a._dto["monster_jump_type"]==1)then
a._headImg:setPosition(ccp(c,d+300))
f:addObject(CCMoveTo:create(0.3,ccp(c,d)))
else
a._headImg:setPosition(ccp(c+300,d))
f:addObject(CCJumpTo:create(0.3,ccp(c,d),100,1))
end
local g,h=a._headImg:getScaleX(),a._headImg:getScaleY()
f:addObject(CCScaleTo:create(0.03,0.8*g,0.8*h))
f:addObject(CCScaleTo:create(0.03,g,h))
f:addObject(CCScaleTo:create(0.03,0.9*g,0.9*h))
f:addObject(CCScaleTo:create(0.03,g,h))
f:addObject(CCCallFunc:create(e))
a._headImg:runAction(CCSequence:create(f))
else
a:_runHeadNormalAction()
a:_showNodes(true)
end
end
_B(_M,"_addSwordArmature",3206,"_showNodes",3226)
function _refreshStarLbl(a)
a._star1=a._jsonUI:getUIByName("Image_star1")
a._star2=a._jsonUI:getUIByName("Image_star2")
a._star3=a._jsonUI:getUIByName("Image_star3")
a._star1:setVisible(false)
a._star2:setVisible(false)
a._star3:setVisible(false)
local b={}
local c=a._jsonUI:getUIByName("Image_starBg1")
c:setVisible(false)
b[1]=c
c=a._jsonUI:getUIByName("Image_starBg2")
c:setVisible(false)
b[2]=c
c=a._jsonUI:getUIByName("Image_starBg3")
c:setVisible(false)
b[3]=c
local d=31
local e=-d/2*(a._dto.difficulties-1)
for f=1,a._dto.maxStarNum do
b[f]:setVisible(true)
end
local g=actMonsterNianCopyProxy:getStarNumByStronghId(a._chapter_id,a._copyId)
local h=1
while h<=g do
a["_star"..h]:setVisible(true)
h=h+1
end
if g==0 then
else
a:_clearSwordArmature()
end
end
_B(_M,"_clearSwordArmature",3317,"_backupFragmentPos",2935,"createInstance",239) end)
_R("game/modules/actMonsterNian/actMonsterNianCopyPanel/ActMonsterNianCopyProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
fightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
_chapter_id=nil
actMonsterNianData=g.mainData.actMonsterNianData
_B(_M,"ins",951)
function _moduleRequestMethodName(a)return g.netConst.CS_ACT_MONSTER_NIAN_GETSTRONGHINFO end
_B(_M,"_moduleRequestArgs",515)
function parseData(a,b)actMonsterNianData:setStronghInfoByChapter(a._chapter_id,b)end
function essentialData(a)return{actMonsterNianData}end
_B(_M,"setChapterId",551,"getChapterId",44)
function getChapterInfoById(a,b)return actMonsterNianData:getInfoByChapterId(b)end
function getStronghInfoByChapter(a,b)return actMonsterNianData:getStronghInfoByChapter(b)end
_B(_M,"getStarNumByStronghId",3013)
function getChapterStarNum(a,b)
local c=a:getChapterInfoById(b)
if c then
return c["star_num"]
end
end
function checkCanGetBoxByIndex(a,b,c)return actMonsterNianData:checkCanGetBoxByIndex(b,c)end
_B(_M,"getAllShowStronghIds",2677,"checkCurStronghIsFinished",3011,"checkStronghStarIsReach",3534)
function sendGetBoxReward(a,b,c,d)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACT_MONSTER_NIAN)then
if a:checkCanGetBoxByIndex(b,c)then
g.network:sendMsg(g.netConst.CS_ACT_MONSTER_NIAN_FETCHREWARD,function(e)a:onGetBoxReward(e,b,c,d)end,{b,c-1})
end
else
g.alertSuspend:showAlert(lang("newYear_5"))
end
end
function onGetBoxReward(a,b,c,d,e)
if b=="ok"then
local f
local h=g.databaseManager.actMonsterNianCopyChapterReader:getCopyChapterInfoById(c)
local i=h.rewards[d]
g.rewardManager:addRewardsByFixTb(i,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,i)
local j=a:getChapterInfoById(c)
if j then
j:setRewardTagByIndex(d,g.timeManager:getServerTime())
end
if e then
e()
end
actMonsterNianData:updateRedState()
elseif b=="not_open"then
g.alertSuspend:showAlert(lang("newYear_5"))
end
end
function checkIsTheLastStrongh(a,b)
local c=g.databaseManager.actMonsterNianCopyChapterReader:getLastStronghId()
if c and c==b then
return true
end
end
function sendAttack(a,b,c,d)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACT_MONSTER_NIAN)then
local e=a:getChapterInfoById(c)
if e:getStronghStarNumById(b)==0 then
local f=actMonsterNianData.left_num
if f<=0 then
g.alertSuspend:showAlert(lang("translate_2071"))
return
end
end
local h=g.databaseManager.copyReader:getRowById(b)
local i=h["stamina_cost_win"]
if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.ACTION,i,true)then
local j=function(e,f)
a:onAttack(e,b,c,d)
end
g.network:sendMsg(g.netConst.CS_ACT_MONSTER_NIAN_ATTACK,j,{b,c})
end
else
g.alertSuspend:showAlert(lang("newYear_5"))
end
end
function onAttack(a,b,c,d,e)
if b=="not_open"then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
if e then e()end
fightProxy:clearData()
fightProxy:setFightData(b)
local f=false
local h=nil
local i=nil
local j=a:getChapterInfoById(d)
f=j:checkStronghIsPass(c)
if not f then
local k=g.mainData.userdata.level
local l=g.mainData.userdata.vip
local m=g.databaseManager.currentConfigReader:getCopyDircetJumpVipLimit()
if l>=m[3]or k>=m[2]then
f=true
i=m[1]-1
if i and i>0 then
h=string.format(lang("translate_1185"),g.util:getChineseByNum(i))
else
i=nil
end
else
local n=g.databaseManager.currentConfigReader:getCopyJumpCondition()
if l>=n[3]or k>=n[2]then
f=true
i=n[1]-1
if i and i>0 then
h=string.format(lang("translate_1186"),m[3],g.util:getChineseByNum(i))
else
i=nil
end
else
local o=g.databaseManager.currentConfigReader:getCopyShowJumpBtnLimit()
if l>=o[3]and k>=o[2]then
f=true
i=o[1]-1
h=string.format(lang("translate_1187"),n[2],n[3],g.util:getChineseByNum(n[1]))
else
f=false
end
end
end
end
local p=g.databaseManager.copyReader:getCopyInfoById(c)
local q=p._fightInfo
local r=p.attackControls
local s={
bgPic=q.pic,
bgSound=q.music,
appearance_type=q.appearance_type,
dialog=q.dialog,
fightCondition=q.judge,
hideFightEffect=not p.isStartFightMotion,
isJump=true,
jumpRound=i,
jumpConditionStr=h,
showHero=q.fightShowHero,
isShowBarrageBtn=true
}
fightProxy:setFightBaseData(s)
fightProxy:setFightOperateType(r)
a.battleInfo=q
g.battleManager:creatFight(g.fightConst.MONSTER_NIAN_FIGHT,{id=c,chapter_id=d})
end
function sendPass(a,b,c,d)
g.network:sendMsg(g.netConst.CS_ACT_MONSTER_NIAN_PASS,function(b)a:onSuccessPass(b,c,d)end,{c,d,b})
end
function onSuccessPass(a,b,c,d)
if not b or b=="not_open"then
g.moduleManager.backScene()
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
local e=tonumber(b["battle_result"]or 0)
local f=tonumber(b["starStatus"]or 0)
if e==0 then
a:fightFailed()
elseif e==1 then
local h=a:getChapterInfoById(c)
if h then
local i=h:getStronghStarNumById(d)
local j=false
local k=h.star_num
h:changeStarNumByStrongh(d,f)
local l=h.star_num
if l>k then
j=true
end
if i==0 and j then
actMonsterNianData.left_num=actMonsterNianData.left_num-1
end
if j then
actMonsterNianData:successAttackChapter(c)
local m=g.databaseManager.copyReader:getRowById(d)
local n=m["stamina_cost_win"]
g.mainData.userdata:delExecution(n)
a:dealStarReward(h,d)
g.moduleManager.open(g.panelNameConst.actMonsterNianStarRewardPanel,{chapter_id=c,id=d,
backCb=function()g.moduleManager.backScene()end})
else
local o=CopyAccountDto:new()
o.type=CopyAccountDto.TYPE_KING_ROAD
o.starNum=h:getStronghStarNumById(d)
o.tips=lang("ui_2047")
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=o})
end
end
end
end
_B(_M,"dealStarReward",5585,"fightSuccess",1861,"fightFailed",4411) end)
_R("game/modules/actMonsterNian/actMonsterNianCopyPanel/ActMonsterNianCopyRoadSprite",function(...) module(...,_SU"BaseUI",_PS)
ActMonsterNianCopyPointItem=_RM"actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyPointItem"
actMonsterNianCopyProxy=_RM("actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyProxy"):ins()
_proxy=nil
_points=nil
_pointContainer=nil
_chapterId=nil
_maxSize=nil
COPY_SWORD_ARMATURE_URL="copy/fubenjian"
_B(_M,"dispose",4048,"clearSceneArmature",5848,"clearAllPoints",4982,"ctor",6264)
function refreshData(a,b)
a:clearAllPoints()
a._chapterId=b
local c=g.databaseManager.actMonsterNianCopyChapterReader:getCopyChapterInfoById(b)
a:reloadSceneArmature()
a._points={}
local d=actMonsterNianCopyProxy:getAllShowStronghIds(a._chapterId)or{}
local e=#d
local f=0
local h=0
a._hasMotionShowItem=false
for i=1,e do
local j=ActMonsterNianCopyPointItem:new()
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
local c=g.databaseManager.actMonsterNianCopyChapterReader:getCopyChapterInfoById(b)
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
_R("game/modules/actMonsterNian/actMonsterNianCopyPanel/ActMonsterNianCopyScene",function(...) module(...,_SU"BaseScene",_PS)
ActMonsterNianCopyRoadSprite=_RM"actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyRoadSprite"
ActMonsterNianCopyBgSprite=_RM"actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyBgSprite"
FormationUtil=_RM"heroFormation.FormationUtil"
BarrageProxy=_RM"barrage.BarrageProxy"
ActMonsterNianStarInfo=_RM"actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianStarInfo"
actMonsterNianCopyProxy=_RM("actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyProxy"):ins()
actMonsterNianProxy=_RM("actMonsterNian.ActMonsterNianProxy"):ins()
actMonsterNianData=g.mainData.actMonsterNianData
_panel=nil
_road=nil
_copyChapterDto=nil
_priceInfoItem=nil
_starInfo=nil
_normalBtnMask=nil
_eliteBtnMask=nil
_bg=nil
_motionContainer=nil
_pageNavigator=nil
_chapters=nil
_backBtnCb=nil
baoxiangTX_A="common/baoxiangTX_A"
baoxiangTX="common/baoxiangTX"
baoxiangTX_A_1="common/baoxiangTX_A_1"
baoxiangTX_A_2="common/baoxiangTX_A_2"
function dispose(a)
g.assetManager:removeSpriteFrameByName("UI_cuplicate")
a:removeRes()
a:removeBindable()
if a._effectSoundId then
AudioEngine.stopEffect(a._effectSoundId)
a._effectSoundId=nil
end
super.dispose(a)
end
_B(_M,"clear",6237,"removeRes",3904,"loadRes",3903)
function addBindable(a)
g.mainData.actMonsterNianData:bindSetter("_today_unlock_num",a.updateNum,a)
end
function removeBindable(a)g.mainData.actMonsterNianData:unbindSetter("_today_unlock_num",a)end
function ctor(a,b,c)
g.assetManager:addSpriteFrameByName("UI_cuplicate")
a._tb=b
a._panel=nil
a._road=nil
a._priceInfoItem=nil
a._starInfo=nil
a._bg=nil
a._motionContainer=nil
a._pageNavigator=nil
a._chapters=nil
a._barrageProxy=BarrageProxy:ins()
a:loadRes()
end
function enterShow(a)
local b=a._tb.copyChapterId
actMonsterNianCopyProxy:setChapterId(b)
if actMonsterNianCopyProxy:getStronghInfoByChapter(b)then
a:dataReady()
else
actMonsterNianCopyProxy:checkDataAvialable(function()a:dataReady()end)
end
end
function dataReady(a)
a:sceneReady()
local b=a._tb.copyChapterId
local c=actMonsterNianCopyProxy:getAllShowStronghIds(b)
if c and#c>0 then
a:initLayout()
a:enterBarrageRoom()
a:addBindable()
else
a:addBindable()
a:backBtnHandler()
g.alertSuspend:showAlert(lang("translate_1083"))
end
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_monster_nian_main")
a:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._bgPanel=a._panel:getUIByName("Panel_bg")
a._backBtn=a._panel:getUIByName("Button_back")
a._bgPanel=a._panel:getUIByName("Panel_bg")
a._motionContainer=a._panel:getUIByName("ScrollView_Bg")
a._nameLbl=a._panel:getUIByName("Label_name")
a._formationTipLbl=a._panel:getUIByName("Label_tag")
a:initRedPoint()
a.btn_formation=a._panel:getUIByName("Button_formation")
a._lb_unlock_num=a._panel:getUIByName("Label_position_num")
g.util.addLabelStroke(a._formationTipLbl,ccc3(00,00,00))
g.util.addLabelStroke(a._lb_unlock_num)
a._formationTipImg=a._panel:getUIByName("Image_tag")
a:addSubComp()
a:initStarInfo()
a:normalBtnHandler()
a:checkFormationStatus()
a:updateNum()
end
function addSubComp(a)
a._bgSprite=ActMonsterNianCopyBgSprite:new()
a._bgPanel:addChild(a._bgSprite)
a._road=ActMonsterNianCopyRoadSprite:new()
a._road:setPositionY(-g.config.fixSize.height/2)
a._bgPanel:addChild(a._road)
end
function initRedPoint(a)
a._redPointFormation=a:creatRedPoint(a._panel:getUIByName("Button_formation"))
end
function initStarInfo(a)
a._starInfo=ActMonsterNianStarInfo:new()
a._starInfo:regInfo(a._panel)
end
_B(_M,"jump2DesCopy",4591,"normalBtnHandler",4600)
function refreshData(a,b)
a._copyChapterDto=g.databaseManager.actMonsterNianCopyChapterReader:getCopyChapterInfoById(b)
a._nameLbl:setText(a._copyChapterDto.name)
local c=a._copyChapterDto.id
a._bgSprite:resetData(c)
a._bgHeightGap=a._bgSprite:getHeight()-768
a._road:setBgHeightGap(a._bgHeightGap)
a._road:refreshData(c)
a._starInfo:resetData(a._copyChapterDto)
a:checkFormationStatus()
local d=a._road:getMaxSize()
local e=actMonsterNianCopyProxy:getAllShowStronghIds(c)
local f=a._copyChapterDto.copyIds
if#e==#f then
a._motionContainer:setInnerContainerSize(CCSize(a._bgSprite:getWidth(),a._bgSprite:getHeight()))
else
local h=a:_caleMaxNum(d[1]+250,g.config.visibleSize.width)
if h>a._bgSprite:getWidth()then h=a._bgSprite:getWidth()end
local i=a:_caleMaxNum(d[2]+400,g.config.visibleSize.height)
if i>a._bgSprite:getHeight()then i=a._bgSprite:getHeight()end
a._motionContainer:setInnerContainerSize(CCSize(h,i))
end
a:_playBgMusic()
a:playBgEffectSound()
end
function updateNum(a)a._lb_unlock_num:setText(actMonsterNianData.left_num)end
function updateNextButton(a)
a._btn_next=a._panel:getUIByName("Button_next")
a._btn_next:setPosition(ccp(1029,163))
a._btn_next:stopAllActions()
if not a._copyChapterDto then return nil end
local b=a._copyChapterDto.nextChapterId
if b and actMonsterNianProxy:checkChapterCanAttack(b)then
a._btn_next:setVisible(true)
g.uiEffectUtil:playFloat(a._btn_next,ccp(-10,0),ccp(10,0),0.5)
else
a._btn_next:setVisible(false)
end
end
_B(_M,"checkFormationStatus",7313,"creatRedPoint",5972,"playBgEffectSound",4244,"_pauseEffect",1477,"_playBgMusic",157,"getBgMusicId",1582,"_caleMaxNum",4737,"jumpToPercentBothDirection",2046,"getMotionContainerX",1218)
function getRoadJumpPercent(a)
local function b(b)
local c,d=0,0
if b.pos[1]+200<g.config.visibleSize.width then
c=0
else
c=(b.pos[1]+200)/a._motionContainer:getInnerContainerSize().width*100
if c>100 then c=100 end
end
if b.pos[2]+a._bgHeightGap+300<g.config.visibleSize.height then
d=0
else
d=(b.pos[2]+a._bgHeightGap-200)/(a._motionContainer:getInnerContainerSize().height-640)*100
if d>100 then d=100 end
end
d=100-d
return c,d
end
local c,d=0,0
if a._tb and(not a._tb.copyId)then
local e=actMonsterNianCopyProxy:getAllShowStronghIds(a._tb.copyChapterId)
if e and(#e>0)then
a._tb.copyId=e[#e]
end
end
if a._tb and a._tb.copyId then
local f=g.databaseManager.copyReader:getCopyInfoById(a._tb.copyId)
if f.chapterId==a._tb.copyChapterId then
return b(f)
end
else
local h=actMonsterNianCopyProxy:getAllShowStronghIds(a._copyChapterDto.id)
if h and(#h>0)then
local i=h[#h]
local j=g.databaseManager.copyReader:getCopyInfoById(i)
return b(j)
end
end
local k=a._road:getMaxSize()[1]+200
if k<g.config.visibleSize.width then k=0 end
c=k/a._motionContainer:getInnerContainerSize().width*100
k=a._road:getMaxSize()[2]+300
if k<g.config.visibleSize.height then k=0 end
d=k/a._motionContainer:getInnerContainerSize().height*100
d=100-d
return c,d
end
_B(_M,"enterBarrageRoom",3561,"leaveBarrageRoom",2,"backScene",2548,"backBtnHandler",531,"chatBtnHandler",1126,"formationHandler",1728)
function nextChapterHandler(a)
if not a._copyChapterDto then return nil end
local b=a._copyChapterDto.nextChapterId
if b and actMonsterNianProxy:checkChapterCanAttack(b)then
a._tb={copyChapterId=b,backBtnCb=function()end}
local c=a._tb.copyChapterId
actMonsterNianCopyProxy:setChapterId(c)
if actMonsterNianCopyProxy:getStronghInfoByChapter(c)then
a:jump2DesCopy()
else
actMonsterNianCopyProxy:checkDataAvialable(function()a:jump2DesCopy()end)
end
end
end
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)a:backBtnHandler()end
b["Button_chat"]=function(...)a:chatBtnHandler()end
b["Button_danmu"]=function()g.moduleManager.open(g.panelNameConst.barragePanel)end
b["Button_formation"]=function()a:formationHandler()end
b["Button_next"]=function()a:nextChapterHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_danmu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_formation"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_next"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/actMonsterNian/actMonsterNianCopyPanel/ActMonsterNianStarInfo",function(...) module(...,seeall("lib.Class"),_PS)
actMonsterNianCopyProxy=_RM("actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyProxy"):ins()
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"dispose",1474,"clearArmatureByIndex",6547,"new",544)
function regInfo(a,b)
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
local d=actMonsterNianCopyProxy:getChapterStarNum(a._chapterDto.id)
a._scorePro:setPercent(d/c*100)
a._lb_total_star:setText(string.format("/%d",c))
a._lb_cur_star:setText(d)
a:updateBoxInfo()
end
function updateBoxInfo(a)
score=a._chapterDto:getScoreByBoxIndex(1)
a:clearArmatureByIndex(1)
local b=4
local c=actMonsterNianCopyProxy:getChapterStarNum(a._chapterDto.id)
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
function checkCanGetBoxReward(a,b)
return actMonsterNianCopyProxy:checkCanGetBoxByIndex(a._chapterDto.id,b)
end
function getRewardHandler(a,b)
local c=function()a:updateBoxInfo()end
g.moduleManager.open(g.panelNameConst.actMonsterNianCopyBoxPanel,{chapterDto=a._chapterDto,boxIndex=b,cb=c})
end end)
_R("game/modules/actMonsterNian/actMonsterNianCopyStarReward/ActMonsterNianStarRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
actMonsterNianCopyProxy=_RM("actMonsterNian.actMonsterNianCopyPanel.ActMonsterNianCopyProxy"):ins()
CopyStarRewardCell=_RM"copy.copyStarReward.CopyStarRewardCell"
COPY_SUCCESS_WIN_TITLE="copy/zhandoushengliTX_hengfu_guang"
_B(_M,"clear",625,"ctor",6350,"initLayout",7135,"winTitleMotion",4395,"startMotion",3925)
function resetData(a)
a._starRewardPanel:removeAllChildrenWithCleanup(true)
local b=actMonsterNianCopyProxy:getChapterInfoById(a._chapter_id)
if b then
local c=g.databaseManager.copyReader:getCopyInfoById(a._copyId)
local d=b:getStronghStarChangeIndex(a._copyId)
local e=0
local f=30
local h=180
for i,j in ipairs(d)do
local k=CopyStarRewardCell:new()
a._starRewardPanel:addChild(k)
k:setPositionX(e)
k:setData(c.starConditionArr[j],i)
e=e+h+f
end
e=e-f
a._starRewardPanel:setPositionX(-e*.5)
end
end
_B(_M,"backBtnHandler",2560,"createTabEvent",2756,"createTabSound",1974,"getName",390) end)
_R("game/modules/actMonsterNian/actMonsterNianSelectPanel/ActMonsterNianSelectListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
actMonsterNianProxy=_RM("actMonsterNian.ActMonsterNianProxy"):ins()
CopyConsts=_RM"copy.CopyConsts"
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"
CCP_MAP={ccp(170,182+64),ccp(184,333+64),ccp(187,183+64),ccp(192,297+64),ccp(170,153+64)}
ARMATURE_MAP={}
_B(_M,"dispose",1668,"removeJiBanItems",3922,"clearSwordArmature",3317,"clearBuildingArmature",3314)
function ctor(a)
super.ctor(a)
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
a._chapterDto=g.databaseManager.actMonsterNianCopyChapterReader:getCopyChapterInfoById(e)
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
local e=actMonsterNianProxy:getChapterStarNum(c)or 0
a._starLbl:setText(string.format("%d/%d",e,d))
a._completeImg:setVisible(d==e)
a:checkHasBox()
a:clearBuildingArmature()
a._lastArmatureName=nil
local f=actMonsterNianProxy:checkChapterCanAttack(c)
if f then
g.util:shader(a,0,true)
if actMonsterNianProxy:checkChapterIsPassed(c)then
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
if actMonsterNianProxy:checkHasBoxReward(b)then
c=true
end
a._hasBoxImg:setVisible(c)
end
_B(_M,"addSwordArmature",4079,"createSwordArmature",3994,"initBuildingArmature",7304)
function openChapter(a)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACT_MONSTER_NIAN)then
local b={copyChapterId=a._chapterId,backBtnCb=function()
if a.updateChapter then a:updateChapter()end
end}
g.moduleManager.open(g.sceneNameConst.actMonsterNianCopyScene,b,true)
else
g.alertSuspend:showAlert(lang("newYear_5"))
end
end
function addEvents(a)
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
if actMonsterNianProxy:checkChapterCanAttack(a._chapterId)then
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
_R("game/modules/actMonsterNian/actMonsterNianSelectPanel/ActMonsterNianSelectListItem_bg",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",1019)
function initlayout(a)
a._roadBgImg=ImageView:create()
a._roadBgImg:setAnchorPoint(ccp(0,0.5))
a._roadBgImg:setPositionY(384)
a:addChild(a._roadBgImg)
end
_B(_M,"setData",5947) end)
_R("game/modules/actMonsterNian/actMonsterNianSelectPanel/ActMonsterNianSelectListItem_line",function(...) module(...,_SU"BaseListViewCell",_PS)
actMonsterNianProxy=_RM("actMonsterNian.ActMonsterNianProxy"):ins()
CCP_MAP={ccp(170+75,182+20),ccp(184+70,333-30),ccp(187+75,183+51),ccp(192+75,297-70),ccp(170+55,153+10)}
function dispose(a)a:clearOpenMotion()end
_B(_M,"ctor",4254)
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
a._chapterDto=g.databaseManager.actMonsterNianCopyChapterReader:getCopyChapterInfoById(d)
local f=a._chapterDto.nextChapterId
if f then
local h=actMonsterNianProxy:checkChapterCanAttack(f)
if not h then
g.util:shader(a._roadImg,1,true)
else
g.util:shader(a._roadImg,0,true)
end
end
end
end
_B(_M,"playOpenMotion",7214,"clearOpenMotion",3984) end)
_R("game/modules/actMonsterNian/actMonsterNianSelectPanel/ActMonsterNianSelectSprite",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
actMonsterNianProxy=_RM("actMonsterNian.ActMonsterNianProxy"):ins()
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
ActMonsterNianSelectListItem=_RM"actMonsterNian.actMonsterNianSelectPanel.ActMonsterNianSelectListItem"
ActMonsterNianSelectListItem_bg=_RM"actMonsterNian.actMonsterNianSelectPanel.ActMonsterNianSelectListItem_bg"
ActMonsterNianSelectListItem_line=_RM"actMonsterNian.actMonsterNianSelectPanel.ActMonsterNianSelectListItem_line"
_B(_M,"dispose",5736,"ctor",1019)
function initlayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_chooseBg")
a:addChild(a._layout)
a._listView_bg=ListViewWithBaseCellAdapter:new()
a._listView_bg:regUI(a._layout:getUIByName("ListView_bg"),ActMonsterNianSelectListItem_bg,341)
a._listView_line=ListViewWithBaseCellAdapter:new()
a._listView_line:regUI(a._layout:getUIByName("ListView_line"),ActMonsterNianSelectListItem_line,341)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a._layout:getUIByName("ListView_cell"),ActMonsterNianSelectListItem,341)
a._listView:regScorllViewEventCb(a.scrollHandler,a)
end
function cellLineCreator(a,b,c)
local d="ActMonsterNianSelectListItem_line"..(b%5)
local e=a._listView_line:getCellByCellTypeFromPool(d)
if e~=nil then
return e
end
e=ActMonsterNianSelectListItem_line:new()
e:setCellType(d)
return e
end
function cellBgCreator(a,b,c)
local d="ActMonsterNianSelectListItem_bg"..(b%5)
local e=a._listView_bg:getCellByCellTypeFromPool(d)
if e~=nil then
return e
end
e=ActMonsterNianSelectListItem_bg:new()
e:setCellType(d)
return e
end
_B(_M,"scrollHandler",3212,"setMoveEnable",930)
function setData(a,b,c)
a._tb=b
local d=actMonsterNianProxy:getChapterIds()
local e=1
local f={}
local g=#d
for h,i in ipairs(d)do
local j=ListViewUnfixedWidthDto:new()
j:setData({id=i.id,isLast=(h==g)})
f[h]=j
if actMonsterNianProxy:checkChapterCanAttack(i.id)then
e=h
end
end
a._listView:resetData(f)
a._listView_bg:resetData(f)
a._listView_line:resetData(f)
if c~=true then
a._listView:selectedIndex(e)
a._listView_bg:selectedIndex(e)
a._listView_line:selectedIndex(e)
end
end
_B(_M,"forceJumpIndex",3225,"upToTopLayer",5034,"recheckData",1774,"createInstance",239) end)
