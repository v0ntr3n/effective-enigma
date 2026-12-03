local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/copy/copyEnd/success/MineCsSuccessSprite",function(...) module(...,_SM"copy.copyEnd.success.MineSuccessSprite",_PS) end)
_R("game/modules/copy/copyEnd/success/MineSuccessSprite",function(...) module(...,_SM"copy.copyEnd.success.RobGrainSuccessSprite",_PS)
_includeFormationBtn=true end)
_R("game/modules/copy/copyEnd/success/NationalWarSuccessPanel",function(...) module(...,_SM"copy.copyEnd.success.WorldTeamSuccessPanel",_PS)
NationalWarBattleRankCell=_RM"copy.copyEnd.NationalWarBattleRankCell"
_rewardListField="rewardInfoArr"
function _afterNameLblMotion(a)a:_rewardMotion()a:_btnMotion()end
function _lessNumMotion(a)
if a._dto.type==a._dto.TYPE_NATIOINAL_WAR then return end
super._lessNumMotion(a)
end
function _btnMotion(a)
if not a._dto.type==a._dto.TYPE_NATIOINAL_WAR then return end
local b=a.NationalWarBattleRankCell:new()
a:addChild(b)
b:setPositionX(800)
b:setPositionY(185)
a:_motion(b)
end
function createBackLabel(a)
if a._dto.type==a._dto.TYPE_NATIOINAL_WAR then return end
super.createBackLabel(a)
end end)
_R("game/modules/copy/copyEnd/success/NormalFightSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_rewardTitleY=342
_eliteOffsetY=40
_afterRewardTitleMode="expPro"
_rewardY=282
_afterRewardMode="item"
_expProY=222
_afterExpProMode="end"
_hideExpOnLegend=true
_unconditionalItemTitle=true
_itemTitleY=172
_legendItemOffsetY=40
function setData(a,b)
a._dto=b
if a._dto.type==a._dto.TYPE_COPY_ELITE then
a:_rewardTitleCellMotion()
a:_rewardMotion()
else
a:_starNumTipsMotion()
end
end
function _starNumTipsMotion(a)
a._starNumTipsLabel=Label:create()
a._starNumTipsLabel:setAnchorPoint(ccp(0.5,0.5))
a._starNumTipsLabel:setFontSize(22)
a._starNumTipsLabel:setColor(ccc3(0xEC,0xD7,0xB7))
a:addChild(a._starNumTipsLabel)
a._starNumTipsLabel:setPosition(ccp(577,410))
local b={lang("shen_34"),lang("shen_35"),lang("shen_36")}
local c=a._dto.starNum
a._starNumTipsLabel:setText(string.format(lang("shen_37"),c,b[c]))
a._starNumTipsLabel:setOpacity(0)
local d=CCArray:create()
d:addObject(CCFadeIn:create(0.1))
d:addObject(CCCallFunc:create(function()
a:_rewardTitleCellMotion()
a:_rewardMotion()
end))
a._starNumTipsLabel:runAction(CCSequence:create(d))
end
function _populateRewards(a,b)
a._copperCell=a.CopyAccountCell:new()
a._copperCell:setData(g.priceTypeConst.COPPER,a._dto.copper)
b:addChild(a._copperCell)
a._expCell=a.CopyAccountCell:new()
a._expCell:setData(g.priceTypeConst.EXP,a._dto.exp)
b:addChild(a._expCell)
a._expCell:setPositionX(150)
if a._dto.legend_coin then
a._legendCoinCell=a.CopyAccountCell:new()
a._legendCoinCell:setData(g.priceTypeConst.HERO_LEGEND_COIN,a._dto.legend_coin)
b:addChild(a._legendCoinCell)
a._legendCoinCell:setPositionX(300)
end
if a._dto.is_legendCopy then
a._legendCoinCell:setPositionX(0)
a._copperCell:setVisible(false)
a._expCell:setVisible(false)
end
end
_B(_M,"playExpProgressMotion",7237) end)
_R("game/modules/copy/copyEnd/success/PassCitySuccessPanel",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="reward"
_rewardTitleY=400
_shiftDownWithoutDrop=80
_afterRewardTitleMode="expPro"
_useDtoResources=true
_rewardY=335
_rewardHasBackLabel=true
_expProY=198
_expProDropShiftY=70
_afterExpProMode="item"
_itemTitleY=210
function createBackLabel(a)
local b,c=g.mainData.passCityData:getActMultiple()
if c then
a.label=Label:create()
a.label:setFontSize(24)
a.label:setPosition(ccp(450,20))
a.label:setColor(ccc3(g.qualityColourConst.getColourByQualityId(6)))
a._rewardPanel:addChild(a.label)
a.label:setText(string.format("(%s)",c))
g.util.addLabelStroke(a.label,ccc3(0x5c,0x33,0x20))
end
end end)
_R("game/modules/copy/copyEnd/success/RebelSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
CopyAccountCell2=_RM"copy.copyEnd.CopyAccountCell2"
function setData(a,b)a._dto=b a:_tipMotion()end
function _tipMotion(a)
local b=Label:create()
b:setFontSize(24)
b:setColor(ccc3(0xec,0xd7,0xb7))
b:setAnchorPoint(CCPoint(0,0))
b:setText(lang("shen_38"))
a:addChild(b)
a:_slideNode(b,400,430,function()
a:_damageMotion()
end,{cbBeforeSettle=true})
end
_B(_M,"_damageMotion",3441)
function _damageNumMotion(a)
a._damageNumCell=a.CopyAccountCell:new()
a._damageNumCell:setData(nil,a._dto.damage,lang("shen_21"),ccc3(0xff,0xff,0xff))
a:addChild(a._damageNumCell)
a:_slideNode(a._damageNumCell,360,320,function()
a:_rebelMotion()
end,{startOffsetX=0,cbBeforeSettle=true})
end
function _rebelMotion(a)
a:_addTitleCell("_rebelPanel",2,400,250,function()
a:_rebelCoinNumMotion()
end,{cbBeforeSettle=true})
end
function _rebelCoinNumMotion(a)
a._rebelCoinCell=a.CopyAccountCell:new()
a._rebelCoinCell:setData(g.priceTypeConst.REBEL_COIN,a._dto.rebel_coin)
a:addChild(a._rebelCoinCell)
a:_slideNode(a._rebelCoinCell,410,200,function()
a:_allMotionEnd()
end,{cbBeforeSettle=true})
end end)
_R("game/modules/copy/copyEnd/success/RobGrainSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=300
_friendPosY=375
_afterFriendMode="send"
_sendPosY=425
_afterSendMode="reward1"
_rewardTitleType=6
_rewardTitleX=360
_rewardTitleY=210
_afterRewardTitleMode="end"
_rewardY=147
function _rewardTitleCellMotion1(a)
a:_addTitleCell("_rewardTitleCell1",2,360,320,function()
a:_rewardTitleCellMotion()
a:_rewardMotion()
end)
end
function _rewardMotion1(a)
a:_addRewardPanel("_rewardPanel1",400,259,function(a,b)
a._dto.resource=a._dto.resource or{}
a:_populateDtoResources(b)
end)
end
function _populateRewards(a,b)
if a._includeFormationBtn then
a._formationCell=a.CopyEndButton:new()
a._formationCell:setData(2,a._dto)
b:addChild(a._formationCell)
end
a._replayDataCell=a.CopyEndButton:new()
a._replayDataCell:setData(4,a._dto,true)
b:addChild(a._replayDataCell)
if a._includeFormationBtn then
a._replayDataCell:setPositionX(150)
end
end end)
_R("game/modules/copy/copyEnd/success/RobTreasureSuccessSprite",function(...) module(...,_SM"copy.copyEnd.fail.RobTreasureFailSprite",_PS)
_copperPosY=382
_expPosY=323
function _afterExpStatMotion(a)a:_lblMotion()end
function _lblMotion(a)
local b,c=565,270
if a._dto.isRobSuccess and#a._dto.drop>0 then
local d=a._dto.drop[1]
local e=g.priceIconFactory:getNameByTable(d)
local f=g.itemFactory:getRecord(d[2]).quality
local h={
{type=1,text=lang("shen_39"),color=ccc3(0xff,0xea,0x00),fontSize=30},
{type=1,text=e,color=ccc3(g.qualityColourConst.getColourByQualityId(f)),fontSize=30},
}
a._lbl=g.richTextUtil:createRichTextFromTable(h)
a._lbl:setAnchorPoint(ccp(0.5,0.5))
a:addChild(a._lbl)
else
c=220
a._lbl=Label:create()
a._lbl:setText(lang("shen_40"))
a:addChild(a._lbl)
a._lbl:setAnchorPoint(ccp(0.5,0.5))
a._lbl:setFontSize(30)
a._lbl:setColor(ccc3(0x52,0xF9,0x1E))
end
a._lbl:setPositionX(b)
a._lbl:setPositionY(c)
a._lbl:setOpacity(0)
local i=CCArray:create()
i:addObject(CCFadeIn:create(6/60))
i:addObject(CCDelayTime:create(10/60))
i:addObject(CCCallFunc:create(function()a:_allMotionEnd()end))
a._lbl:runAction(CCSequence:create(i))
end end)
_R("game/modules/copy/copyEnd/success/RoyalCitySuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
RoyalCityCopyEndButton=_RM"royalCity.component.RoyalCityCopyEndButton"
_entryMode="friend"
_friendPosX=330
_friendPosY=280
_afterFriendMode="send"
_sendBtnField="RoyalCityCopyEndButton"
_afterSendMode="end" end)
_R("game/modules/copy/copyEnd/success/SixYearBossCopyPVESuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
CopyAccountCell3=_RM"copy.copyEnd.CopyAccountCell3"
_entryMode="reward"
_rewardTitleY=382
_afterRewardTitleMode="end"
_rewardY=322
_afterRewardMode="item"
_unconditionalItemTitle=true
_itemTitleY=212
function _populateRewards(a,b)
if a._dto.drop_item then
a._itemCell=a:_createDropItemCell3(a._dto.drop_item,false)
a._itemCell:setPositionX(150)
b:addChild(a._itemCell)
end
end end)
_R("game/modules/copy/copyEnd/success/SoaringCopyPVESuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
CopyAccountCell3=_RM"copy.copyEnd.CopyAccountCell3"
_entryMode="reward"
_rewardTitleY=382
_afterRewardTitleMode="end"
_rewardY=322
_afterRewardMode="item"
_unconditionalItemTitle=true
_itemTitleY=212
_B(_M,"_populateRewards",6471) end)
_R("game/modules/copy/copyEnd/success/SoaringCopyPVPSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
CopyAccountCell3=_RM"copy.copyEnd.CopyAccountCell3"
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="replayThenReward"
_afterReplayMode="reward"
_rewardTitleY=222
_rewardTitleDropShiftY=50
_afterRewardTitleMode="dropTitle"
_rewardY=177
_rewardDropShiftY=50
_B(_M,"_populateRewards",6471) end)
_R("game/modules/copy/copyEnd/success/SoulGeneralSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="resourceOrItem"
_firstRewardTitle3=true
_rewardTitleY=382
_shiftDownWithoutDrop=80
_afterRewardTitleMode="item"
_useDtoResources=true
_rewardY=317
_itemTitleY=230 end)
_R("game/modules/copy/copyEnd/success/TeamBattleCSSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
WorldTeamRewardCell=_RM"copy.copyEnd.WorldTeamRewardCell"
_rewardListField="rewardArray"
_rewardStartY=200
_B(_M,"setData",2013)
function _nameLblMotion(a)
a._nameLbl=Label:create()
a._nameLbl:setFontSize(30)
a._nameLbl:setColor(ccc3(0x25,0xA5,0xEF))
a._nameLbl:setAnchorPoint(ccp(0,0.5))
a:addChild(a._nameLbl)
a._nameLbl:setPosition(ccp(440,345))
a._nameLbl:setText(a._dto.myInfo.name)
a:_motion(a._nameLbl,function()
a:_afterNameLblMotion()
end,5)
end
function _afterNameLblMotion(a)a:_rewardMotion()end
function _mvpTitleCellMotion(a)
a._mvpTitleCell=a:_titleCellMotion(9,400,function()
a:_rewardTitleCellMotion()
end)
end
function _rewardTitleCellMotion(a)
a._rewardTitleCell=a:_titleCellMotion(2,350,function()
a:_allMotionEnd()
end)
end
function _lessNumMotion(a)
a._lessNumLbl=Label:create()
a._lessNumLbl:setFontSize(24)
a._lessNumLbl:setColor(ccc3(0xff,0xf8,0xd0))
a._lessNumLbl:setAnchorPoint(ccp(0.5,0.5))
a:addChild(a._lessNumLbl)
a._lessNumLbl:setPosition(ccp(568,95))
a._lessNumLbl:setText(string.format(lang("shen_146"),a._dto.lessNum))
a:_motion(a._lessNumLbl,function()a:_allMotionEnd()end)
end
function _rewardMotion(a)
local b,c=a._rewardStartY,400
local d=a._dto[a._rewardListField]
if d then
for e,f in ipairs(d)do
local g=a.WorldTeamRewardCell:new()
g:setData(f)
a:addChild(g)
g:setPositionX(c)
g:setPositionY(b)
b=b-55
a:_motion(g)
end
end
end
function _titleCellMotion(a,b,c,d)
local e=a.CopyAccountTitleCell:new()
a:addChild(e)
e:setData(b)
e:setPositionX(400)
e:setPositionY(c)
a:_motion(e,d,0)
return e
end
function _motion(a,b,c,d)a:_slideNode(b,b:getPositionX(),b:getPositionY(),c,{delay=d or 0})end end)
_R("game/modules/copy/copyEnd/success/TmArenaSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="friend"
_friendPosX=300
_friendPosY=340
_afterFriendMode="rewardAndReplay"
_rewardTitleType=5
_rewardTitleY=222
_afterRewardTitleMode="end"
_respectHideReplay=true
_replayInRewardPanel=true
_replayIsSuccess=true
_replayPanelX=380
_replayPanelY=167 end)
_R("game/modules/copy/copyEnd/success/TopKingSuccessSprite",function(...) module(...,_SM"copy.copyEnd.fail.TopKingFailSprite",_PS)
_replayIsSuccess=true
_replayZOrder=nil
_sendPosX=960
_sendZOrder=nil
_sendPassSuccess=true
_assistAnchorX=0
_assistScoreX=410
_assistAddX=620
function setData(a,b)
a._dto=b
a:_playFormationMotion()
a:_playAssistMotion()
a:_replayMotion()
if not a._dto.isNotShowSendBtn then
a:_sendMotion()
end
end end)
_R("game/modules/copy/copyEnd/success/TowerEliteSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="resourceOrItem"
_firstRewardTitle3=true
_rewardTitleY=382
_shiftDownWithoutDrop=80
_afterRewardTitleMode="item"
_useDtoResources=true
_rewardY=317
_itemTitleY=230
_itemCallsCreateLabel=true
function createLabel(a)
if a._dto.backType=="godArm"or a._dto.backType=="passCityElite"then
return
end
a:_addBackPrivilegeLabel(a,640,260,g.activityBackConst.ACTIVITY_BACK_2)
end end)
_R("game/modules/copy/copyEnd/success/TowerSuccessPanel",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
_entryMode="reward"
_firstRewardTitle3=true
_rewardTitleY=400
_shiftDownWithoutDrop=80
_afterRewardTitleMode="expPro"
_useDtoResources=true
_rewardY=335
_rewardHasLabel=true
_expProY=198
_afterExpProMode="item"
_itemTitleY=230
function createLabel(a)
a:_addBackPrivilegeLabel(a._rewardPanel,450,16,g.activityBackConst.ACTIVITY_BACK_2)
end end)
_R("game/modules/copy/copyEnd/success/TwinsBattleSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_entryMode="reward"
_rewardTitleY=412
_rewardTitlePostDelay=10
_afterRewardTitleMode="end"
_useDtoResources=true
_rewardY=352
_afterRewardMode="item"
_unconditionalItemTitle=true
_itemTitleY=190 end)
_R("game/modules/copy/copyEnd/success/UnifyWorldSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
UnifyWorldFriendCell=_RM"copy.copyEnd.UnifyWorldFriendCell"
UnifyWorldAccountCell=_RM"copy.copyEnd.UnifyWorldAccountCell"
_entryMode="friend"
_friendClassField="UnifyWorldFriendCell"
_friendPosX=300
_friendPosY=340
_afterFriendMode="unifyWorld"
_respectHideReplay=true
_rewardTitleY=222
_rewardTitleDropShiftY=50
_afterRewardTitleMode="dropTitle"
_rewardY=177
_rewardDropShiftY=50
function _populateRewards(a,b)
a._scoreCell=a.UnifyWorldAccountCell:new()
a._scoreCell:setData(a._dto.score,a._dto.score_add)
b:addChild(a._scoreCell)
end end)
_R("game/modules/copy/copyEnd/success/WorldBossSuccessSprite",function(...) module(...,_SM"copy.copyEnd.BaseCopyResultSprite",_PS)
CopyAccountCell2=_RM"copy.copyEnd.CopyAccountCell2"
function setData(a,b)
a._dto=b
if a._dto.isLastShot==true then
a._lastShotDes=g.baseJsonUI:new("UI_cuplicate_JieSuanDes")
a:addChild(a._lastShotDes)
a:_lastShotMotion()
else
a:_motion()
end
end
_B(_M,"_motion",807)
function _lastShotMotion(a)
a:_slideNode(a._lastShotDes,578,430,function()
a:_motion()
end,{cbBeforeSettle=true})
end
function _rewardTitleCellMotion(a)
a:_addTitleCell("_rewardTitleCell",7,400,370,function()
a:_rewardTitleCellMotion2()
a:_rewardMotion2()
end)
end
function _rewardMotion(a)
a._rewardPanel=Layout:create()
a:addChild(a._rewardPanel)
local b=Label:create()
b:setFontSize(24)
b:setColor(ccc3(0xec,0xd7,0xb7))
b:setAnchorPoint(CCPoint(0,0))
b:setText(string.format("%s %s",lang("shen_21"),a._dto.damage))
a._rewardPanel:addChild(b)
a:_slideNode(a._rewardPanel,400,320,nil,{startOffsetX=0,delay=5})
end
function _rewardTitleCellMotion2(a)
local b=250+(a:_hasDrops()and 20 or 0)
a:_addTitleCell("_rewardTitleCell2",2,400,b,function()
a:_dropTitleCellMotion()
end)
end
function _rewardMotion2(a)
a._rewardPanel2=Layout:create()
a:addChild(a._rewardPanel2)
local b=a.CopyAccountCell:new()
b:setData(g.priceTypeConst.PRESTIGE,a._dto.prestige)
a._rewardPanel2:addChild(b)
if a._dto.gold and a._dto.gold>0 then
local c=a.CopyAccountCell:new()
c:setData(g.priceTypeConst.GOLD,a._dto.gold)
c:setPositionX(150)
a._rewardPanel2:addChild(c)
end
local d=200+(a:_hasDrops()and 20 or 0)
a:_slideNode(a._rewardPanel2,400,d,nil,{startOffsetX=0,delay=5})
end
function _damageMotion(a)
a._damagePanel=a.CopyAccountCell2:new()
a._damagePanel:setData(lang("shen_41"),nil,a._dto.damage)
a:addChild(a._damagePanel)
a:_slideNode(a._damagePanel,400,300,function()
a:_worldbossMotion()
end,{cbBeforeSettle=true})
end
function _worldbossMotion(a)
a._worldbossPanel=a.CopyAccountCell2:new()
a._worldbossPanel:setData(lang("shen_42"),g.priceTypeConst.PRESTIGE,a._dto.prestige)
a:addChild(a._worldbossPanel)
a:_slideNode(a._worldbossPanel,400,210,function()
a:_dropTitleCellMotion()
end,{cbBeforeSettle=true})
end end)
_R("game/modules/copy/copyEnd/success/WorldTeamSuccessPanel",function(...) module(...,_SM"copy.copyEnd.success.TeamBattleCSSuccessSprite",_PS)
_rewardListField="worldTeamRewardInfoArr"
_rewardStartY=185
function setData(a,b)
a._dto=b
a:_mvpTitleCellMotion()
a:_nameLblMotion()
end
function _rewardTitleCellMotion(a)
a._rewardTitleCell=a:_titleCellMotion(2,260,function()
a:_lessNumMotion()
a:createBackLabel()
end)
end
function createBackLabel(a)
if a._dto.type==a._dto.TYPE_CLASSICS_WAR then return end
a:_addBackPrivilegeLabel(a._rewardTitleCell,625,-50,g.activityBackConst.ACTIVITY_BACK_5)
end end)
_R("game/modules/copy/copyInfo/BaseCopyInfoSprite",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DropItemCell=_RM"copy.common.DropItemCell_noName"
proxy=_RM("copy.CopyProxy"):ins()
function ctor(a)
a.layout=g.baseJsonUI:new(a:getJsonUIName())
a:addChild(a.layout)
local b=nil
b=a.layout:getUIByName("Label_spendExecution")
b:setText(lang("shen_45"))
b=a.layout:getUIByName("Label_gainPrice")
b:setText(lang("shen_46"))
a._lessNumTitleLbl=a.layout:getUIByName("Label_lessNumTitle")
a._executionLbl=a.layout:getUIByName("Label_executionNum")
a._copperLbl=a.layout:getUIByName("Label_gainPriceNum")
a._expLbl=a.layout:getUIByName("Label_gainExpNum")
a._lessNumLbl=a.layout:getUIByName("Label_lessNum")
a._sweep1Btn=a.layout:getUIByName("Button_sweep1")
local c=a._lessNumLbl:getPositionX()
a._lessNumLbl:setPositionX(c+30)
a._sweep10Btn=a.layout:getUIByName("Button_sweep")
a._sweep10Btn:enableTitleStroke(ccc3(0x81,0x3a,0),2,true)
a._buyNumBtn=a.layout:getUIByName("Button_buyNum")
a._buyNumBtn:setTitleText(lang("reset"))
a._buyNumBtn:enableTitleStroke(ccc3(0x81,0x3a,0),2,true)
a._dropListView=ListViewWithBaseCellAdapter:new()
a._dropListView:regUI(a.layout:getUIByName("ListView_drop"),a.DropItemCell,90,5)
g.mainData.userdata:bindSetter("execution",a.refreshUI,a)
a.layout:addEvent(a:createTabEvent())
a.layout:addTouchBeginSoundMap(a:_createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_fight"]=function(...)
if a._fightCb then a._fightCb()end
end
b["Button_sweep"]=function(...)
if a._sweep10Cb then a._sweep10Cb()end
end
b["Button_sweep1"]=function(...)
if a._sweep1Cb then a._sweep1Cb()end
end
b["Button_buyNum"]=function(...)
if a._resetNumCb then a._resetNumCb()end
end
return b
end
_B(_M,"_createTabSound",5114)
function regBtnCb(a,b,c,d,e)
a._sweep1Cb=b
a._sweep10Cb=c
a._fightCb=d
a._resetNumCb=e
end
function resetData(a,b)
a._copyDto=b
a._copyId=b.id
local c=a.proxy:getCopyStarNum(b.id)
local d={}
if c>0 then
d=b.dropItems
else
d=b.dropItems_first
end
d=a:_groupDropTb(d)
a._dropListView:resetData(d)
if#d>1 then
local e=a._dropListView:getShowAllCell()
for f,h in pairs(e)do
h:setVisible(false)
end
g.util:performWithDelay(e[1],function()g.motionManager:showItemsByStep(e)end,0.15)
end
end
function refreshUI(a)
if a._copperLbl then
local b=g.mainData.petBookData:getOutput(1)/10000
a._copperLbl:setText((a._copyDto["copper_1"]*g.mainData.userdata.level+a._copyDto["copper_1_base"])*(1+b))
end
if a._expLbl then
a._expLbl:setText(a._copyDto["exp_1_hero"]*g.mainData.userdata.level)
end
local c=g.mainData.userdata:getExecution()
if a._executionLbl then
a._executionLbl:setText(a._copyDto.executionSpendSuccess)
end
a:_refreshAddTimes()
end
function _resetBuyNumLbl(a)
local b=g.databaseManager.copyReader:getCopyInfoById(a._copyId)
local c=g.mainData.copyData:getCopyInfoDto(a._copyId)
local d=g.mainData.userdata.vip
if d<g.databaseManager.vipReader:getMaxVipLevel()then
d=d+1
end
local e=g.databaseManager.vipReader:getCopyResetNumLimit(g.mainData.userdata.vip)
local f=e-c.resetNum
a._lessNumLbl:setText(string.format("%d/%d",f,e))
end
function _refreshAddTimes(a)
local b=a.proxy:getCopyLessTimes(a._copyId)
if b<1 then
a._buyNumBtn:setVisible(true)
a._lessNumTitleLbl:setText(lang("shen_47"))
a:_resetBuyNumLbl()
a._sweep10Btn:setVisible(false)
else
a._lessNumTitleLbl:setText(lang("shen_48"))
a._lessNumLbl:setText(string.format("%d/%d",b,a._copyDto.chanllengeTimesLimit))
a._buyNumBtn:setVisible(false)
local c=a.proxy:getCopyStarNum(a._copyId)
local d,e=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.EXECUTION,0,false)
local f=a._copyDto.executionSpendSuccess
local h=math.floor(e/f)
if b>h and h~=0 then
b=h
end
if c<1 then
a._sweep10Btn:setVisible(false)
else
a._sweep10Btn:setVisible(true)
local i=b
if i>10 then i=10 end
a._sweep10Btn:setTitleText(string.format(lang("shen_49"),i))
end
end
end
_B(_M,"_groupDropTb",4807)
function getJsonUIName(a)return lang("translate_114")end
_B(_M,"createInstance",239)
function dispose(a)
if g.mainData and g.mainData.userdata then g.mainData.userdata:unbindSetter("execution",a)end
if g.mainData_TM and g.mainData_TM.userdata then g.mainData_TM.userdata:unbindSetter("execution",a)end
super.dispose(a)
end end)
_R("game/modules/copy/copyInfo/CopyInfo",function()return function(...) module(...,_SU"BasePanel",_PS)CopyConsts=_RM"copy.CopyConsts"CopyProxy=_RM"copy.CopyProxy"copyFightProxy=_RM("copy.CopyFightProxy"):ins()ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()enStoryProxy=_RM("story.EnStoryProxy"):ins()enDialogProxy=_RM("dialog.EnDialogProxy"):ins()fightProxy=require"game.battle.fight.FightProxy":ins()CopyBgSprite=_RM"copy.copyPanel.CopyBgSprite"CopyDialog=_RM"copy.common.CopyDialog"EliteCopyInfoSprite=_RM"copy.copyInfo.EliteCopyInfoSprite"NormalCopyInfoSprite=_RM"copy.copyInfo.NormalCopyInfoSprite"_proxy=nil _copyId=nil _copyDto=nil _dropListView=nil _panel=nil
function ctor(a,b,c)super.ctor(a,c)a._proxy=CopyProxy:ins()a._copyId=c.copyId a._proxy.curCopyId=a._copyId a._copyDto=g.databaseManager.copyReader:getCopyInfoById(a._copyId)if a._copyDto.enterEffectId then a._soundId=AudioEngine.playEffectByID(a._copyDto.enterEffectId)end a:_initLayout()a:setBlackBg()regNotification(CopyConsts.COPY_SWEEP_CHANGE,a._refreshUI,a)g.mainData.userdata:bindSetter("execution",a._refreshUI,a)a._bgPanel=a._panel:getUIByName"Panel_bg"a:_initBgSprite()local d=a._panel:getUIByName"Image_bg"g.motionManager:popupItem(d,function()a:_motionEnd()a:_fillDialog()end,.001,.001)end
function _motionEnd(a)a:setOutSideClose(true)g.guideManager:register(a)end
_B(_M,"_initBgSprite",4972)
function _initLayout(a)a._panel=g.baseJsonUI:new"UI_cuplicate_InfoPanel"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._titleLbl=a._panel:getUIByName"Label_title"a._headImg=a._panel:getUIByName"Image_head"a._lightImg=a._panel:getUIByName"Image_judianLight"a._infoSpPanel=a._panel:getUIByName"Panel_fuben"a:_createInfoSprite()a._infoSp:resetData(a._copyDto)a:_refreshUI()a:_initPriceDataInfo()a:_initHead()a:_initDialog()a:panelReady()end
_B(_M,"_createInfoSprite",7299)
function _initHead(a)if a._copyDto.infoHeroHalfPic then a._lightImg:setVisible(true)a._headImg:setVisible(true)local b=a._headImg:getContentSize()local c=g.databaseManager.pictureOffsetReader:getPictureInfoById(a._copyDto.infoHeroHalfPic)a._headImg:setTextureRect(CCRect(0,0,b.width,b.height))a._headImg:loadTexture(c.url)local d=a._headImg:getContentSize()if c.anchorOffset then a._headImg:setAnchorPoint(ccp(c.anchorOffset[1]/d.width,c.anchorOffset[2]/d.height))else a._headImg:setAnchorPoint(ccp(.5,0))end a._headHeight=(d.height-c.y)*c.scaleY a._headImg:setTextureRect(CCRect(c.x,0,d.width-c.x,d.height-c.y))a._headImg:setScaleX(c.scaleX)a._headImg:setScaleY(c.scaleY)else a._headHeight=100 a._lightImg:setVisible(false)a._headImg:setVisible(false)end end
_B(_M,"_initDialog",6516,"_fillDialog",3473,"_clearCopyDialog",3187,"_initPriceDataInfo",2898)
function _refreshUI(a)if a._titleLbl then a._titleLbl:setText(a._copyDto.name)end a:_refreshStar()if a._infoSp then a._infoSp:refreshUI()end end
_B(_M,"fixedTimeRefreshView",969)
function _refreshStar(a)if not a._panel then return end a._star1=a._panel:getUIByName"Image_star1"a._star2=a._panel:getUIByName"Image_star2"a._star3=a._panel:getUIByName"Image_star3"a._star1:setVisible(false)a._star2:setVisible(false)a._star3:setVisible(false)local b=a._proxy:getCopyStarNum(a._copyId)local c=1 while c<=b do local d=a["_star"..c]d:setVisible(true)c=c+1 end end
_B(_M,"_resetAtkNum",2706,"createTabEvent",533)
function _createTabSound(a)local b={}b.Button_sweep=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_sweep1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_buyNum=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_fight=g.soundConst.SOUND_TX_UI_FUBEN return b end
_B(_M,"_sweep10",3597)
function _sweepByNum(a,b,c)c=c or false if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_45,true)then return end if not a:_checkFightByNum(1)then return end if a._proxy:getCopyLessTimes(a._copyId)<b then b=a._proxy:getCopyLessTimes(a._copyId)end local d=a._proxy:getCopyStarNum(a._copyId)if d<3 then g.alertSuspend:showAlert(lang"shen_50")return end local e,f=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.EXECUTION,0,false)local h=a._copyDto.executionSpendSuccess local i=math.floor(f/h)if b>i and i~=0 then b=i end if b<1 then g.alertSuspend:showAlert(lang"shen_51")return end local j=1 local k=g.databaseManager.currentConfigReader:getSweepItemId()if k then local l=g.mainData.bagData:getNumByTempId(k)if l<j then g.alertSuspend:showAlert(lang"shen_52")return end end local function m(c)a:_refreshUI()if type(c)~="table"or not c[1]then return end g.moduleManager.open(g.panelNameConst.copySweepPanel,{data=c,needAddNum=b-j,copyId=a._copyId,isSweepAll=true})end a._proxy:fightSweep(j,m,true,c)end
function _formationBtnHandler(a)g.guideManager:nextStep(a._guideDto)g.moduleManager.open(g.panelNameConst.formationPanel)end
function _fightHandler(a)local b,c=a:_checkFightByNum(1)if not b then if not c then a:_resetAtkNum()end return end a._proxy:fightById(a._proxy.curCopyId,nil,true,true)g.guideManager:nextStep(a._guideDto)end
function _checkFightByNum(a,b)local c=a._proxy:getExecution()if c<a._copyDto.executionSpendSuccess*b then g.moduleManager.open(g.panelNameConst.buyItemUsePanel,{id=22102})return false,true end if a._proxy:getCopyLessTimes(a._copyId)<1 then g.alertSuspend:showAlert(lang"shen_53")return false end return true end
_B(_M,"backPanel",2219,"_clearInfoSprite",2113)
function clear(a)g.guideManager:nextStep(a._guideDto)if a._soundId then AudioEngine.stopEffect(a._soundId)a._soundId=nil end a:_clearInfoSprite()a:_clearCopyDialog()if a._resourcesUI then a._resourcesUI:dispose()end g.guideManager:unregister(a)g.mainData.userdata:unbindSetter("execution",a)if a._priceInfo then a._priceInfo:dispose()end removeNotification(CopyConsts.COPY_SWEEP_CHANGE,a)super.clear(a)copyInfoDataController:clearRecordInfo()end
function getName(a)return g.panelNameConst.copyInfo end
function getGuideName(a)return"CopyInfo"end
function guideProcess(a,b)a._guideDto=b if b.subFlag==2 then local c=a._panel:getUIByName"Button_fight"local d,e=c:getPosition()local f=c:getSize()local h=c:getParent():convertToWorldSpace(ccp(d,e))h=g.util:adapterPosition(h,false)if b.isLock then g.guideUIManager:lockScreen(h,f.width/2,f.height/2)if b.isBlackBg then g.guideUIManager:setBlack(h,f.width/2,f.height/2)end end g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)elseif b.subFlag==3 and a._copyId==100201 then local i=a._panel:getUIByName"Button_fight"local j,k=i:getPosition()local l=i:getSize()local m=i:getParent():convertToWorldSpace(ccp(j,k))m=g.util:adapterPosition(m,false)if b.isLock then g.guideUIManager:lockScreen(m,l.width/2,l.height/2)if b.isBlackBg then g.guideUIManager:setBlack(m,l.width/2,l.height/2)end end g.guideUIManager:showGuideFrame(m,l.width/2,l.height/2)end end
_B(_M,"guideClear",108)
_patchedCoalesceCopyInfoV2=true local b=_refreshUI
function _refreshUI(a)if a._proxy and a._proxy._inSweepBatch then if not a._pendingSweepRefreshTimer and g.timerManager then a._pendingSweepRefreshTimer=g.timerManager:addTimer(.12,nil,function()a._pendingSweepRefreshTimer=nil if a._panel and not tolua.isnull(a._panel)and b then b(a)end end,1)end return end if g.moduleManager and(g.moduleManager:checkHasOpenPanel(g.panelNameConst.copySweepPanel)or g.moduleManager:checkHasOpenPanel(g.panelNameConst.copyOneKeySweepPanel))then local c=os.clock()if a._lastSweepRefreshClock and(c-a._lastSweepRefreshClock)<.15 then if not a._pendingSweepRefreshTimer and g.timerManager then a._pendingSweepRefreshTimer=g.timerManager:addTimer(.15,nil,function()a._pendingSweepRefreshTimer=nil a._lastSweepRefreshClock=os.clock()if a._panel and not tolua.isnull(a._panel)and b then b(a)end end,1)end return end a._lastSweepRefreshClock=c end if b then return b(a)end end end end,true)
_R("game/modules/copy/copyInfo/EliteCopyInfoSprite",function(...) module(...,_SM"copy.copyInfo.BaseCopyInfoSprite",_PS)
StarConditionCell=_RM"copy.copyInfo.StarConditionCell"
function ctor(a)super.ctor(a)a:_initStarCondition()end
function resetData(a,b)super.resetData(a,b)a:_setStarCondition()end
function _setStarCondition(a)a._starConditionListView:resetData(a._copyDto.starConditionArr)end
function _initStarCondition(a)
a._starConditionListView=ListViewWithBaseCellAdapter:new()
a._starConditionListView:regUI(a.layout:getUIByName("ListView_reward"),StarConditionCell,140,3)
end
function getJsonUIName(a)return"UI_cuplicate_InfoPanel_elite"end end)
_R("game/modules/copy/copyInfo/NormalCopyInfoSprite",function(...) module(...,_SM"copy.copyInfo.BaseCopyInfoSprite",_PS)
function getJsonUIName(a)return"UI_cuplicate_InfoPanel_common"end end)
_R("game/modules/copy/copyInfo/StarConditionCell",function(...) module(...,_SU"BaseListViewCell",_PS)
proxy=_RM("copy.CopyProxy"):ins()
_B(_M,"ctor",1012)
function _initLayout(a)
a.layout=g.baseJsonUI:new("UI_cuplicate_starReward")
a:addChild(a.layout)
a._rewardPanel=a.layout:getUIByName("Panel_icon_reward1")
a._markImg=a.layout:getUIByName("Image_biaoqian")
a._desLbl=a.layout:getUIByName("Label_condition")
end
function setData(a,b,c)
super.setData(a,b,c)
a._index=c
a._rewardPanel:removeAllChildrenWithCleanup(true)
a._rewardCell=g.priceIconFactory:createIconByTable(b.reward,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a._rewardPanel:addChild(a._rewardCell)
a._desLbl:setText(g.databaseManager.copyStarConditionReader:getConditionDesById(b.starId))
a:refreshUI()
end
function refreshUI(a)
local b=proxy:checkIsReachConditionByIndex(proxy.curCopyId,a._index)
local c=""
if b then
c=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_cuplicate_icon_reach")
else
c=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_cuplicate_icon_undone")
end
a._markImg:loadTexture(c)
end end)
_R("game/modules/copy/copyOneKeySweep/CopyOneKeySweepConfigPanel",function(...) module(...,_SU"BasePanel",_PS)
CopyOneKeySweepProxy=_RM"copy.copyOneKeySweep.CopyOneKeySweepProxy"
function ctor(a,b,c)
super.ctor(a,b)
a._itemId=c.itemId
a._proxy=CopyOneKeySweepProxy:ins()
a:_initLayout()
a:setOutSideClose(true)
a._proxy:resetItemId(a._itemId,function(b,c)
a._sweepNum=b
a._maxNum=c
a:_refreshNumLbl()
end)
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_yijiansaodang")
a:addWidget(a._layout)
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
a._itemNumLbl=a._layout:getUIByName("Label_number1")
a._sweepNumLbl=a._layout:getUIByName("Label_number2")
a:_initCheckBox()
a:_initItem()
end
function _refreshNumLbl(a)
a._itemNumLbl:setText(g.mainData.bagData:getNumByTempId(a._itemId))
a._sweepNumLbl:setText(string.format("%d/%d",a._sweepNum,a._maxNum))
end
function _initItem(a)
a._itemLayout=a._layout:getUIByName("Panel_item")
local b=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,a._itemId,0},g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_NONE,true,true)
a._itemLayout:addChild(b)
end
function _initCheckBox(a)
a._checkBoxTilidan=a._layout:getUIByName("CheckBox_open1")
local function b(b,c)
if c==CHECKBOX_STATE_EVENT_SELECTED then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
a._proxy:changeAutoSpendTilidan(a._checkBoxTilidan:getSelectedState())
end
a._checkBoxTilidan:addEventListenerCheckBox(b)
a._checkBoxTilidan:setSelectedState(a._proxy:getIsAutoSpendTilidan())
a._checkBoxFightRebel=a._layout:getUIByName("CheckBox_open2")
local function c(b,c)
if c==CHECKBOX_STATE_EVENT_SELECTED then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
a._proxy:changeAutoFightRebel(a._checkBoxFightRebel:getSelectedState())
end
a._checkBoxFightRebel:addEventListenerCheckBox(c)
a._checkBoxFightRebel:setSelectedState(a._proxy:getIsAutoFightRebel())
local d=function(b,c)
a._sweepNum=b
a._maxNum=c
a:_refreshNumLbl()
end
a._checkBoxElite=a._layout:getUIByName("CheckBox_open3")
local function e(b,c)
if c==CHECKBOX_STATE_EVENT_SELECTED then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
a._proxy._isFightElite=a._checkBoxElite:getSelectedState()
a._proxy:resetItemId(a._itemId,d)
end
a._checkBoxElite:addEventListenerCheckBox(e)
a._checkBoxElite:setSelectedState(a._proxy._isFightElite)
end
function _okHandler(a)
if a._sweepNum==0 then
g.tipsManager:showTextTips(lang("translate_118"))
return
end
a._proxy:startSweep()
end
_B(_M,"_createEvents",4192,"_createTabSound",3349,"addNoter",2,"removeNoter",2,"clear",2)
function getName(a)return g.panelNameConst.copyOneKeySweepConfigPanel end end)
_R("game/modules/copy/copyOneKeySweep/CopyOneKeySweepItem",function(...) module(...,_SU"BaseListViewCell",_PS)proxy=_RM("copy.CopyProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_nameLbl=nil _timesLbl=nil _expNumLbl=nil _copperNumLbl=nil _listViewAdapter=nil _noDropLbl=nil
_B(_M,"ctor",7115)
function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)a._curIndex=c local d=a._item:getUIByName"Image_exp"local e=b.exp or 0 if e>0 then a._expNumLbl:setText(tostring(e))d:setVisible(true)else d:setVisible(false)a._expNumLbl:setText""end a._timesLbl:setText(b.title or"no title")local f=b.rewards or{}local g=b.copper or 0 if#f==0 then a._noDropLbl:setVisible(true)else a._noDropLbl:setVisible(false)end a._listViewAdapter:resetData(f)d=a._item:getUIByName"Image_saoDangItemGold"if g>0 then d:setVisible(true)a._copperNumLbl:setText(g)else d:setVisible(false)a._copperNumLbl:setText""end local h=a._listViewAdapter:getShowAllCell()local i={}for j,k in ipairs(h)do local l=k:getItemContainer()l:setVisible(true)l:stopAllActions()i[j]=l end if true then return end end
_B(_M,"showMotion",558,"clearData",2337) end)
_R("game/modules/copy/copyOneKeySweep/CopyOneKeySweepItem_total",function(...) module(...,_SU"BaseListViewCell",_PS)proxy=_RM("copy.CopyProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_nameLbl=nil _timesLbl=nil _expNumLbl=nil _copperNumLbl=nil _listViewAdapter=nil _noDropLbl=nil
_B(_M,"ctor",7282)
function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)b=b.data local d=b.exp or 0 a._expNumLbl:setText(tostring(d))local e=b.rewards or{}local f=b.copper or 0 if#e==0 then a._noDropLbl:setVisible(true)else a._noDropLbl:setVisible(false)end a._listViewAdapter:resetData(e)a._copperNumLbl:setText(f)if true then return end end
_B(_M,"showMotion",558,"dispose",224,"clearData",2337) end)
_R("game/modules/copy/copyOneKeySweep/CopyOneKeySweepPanel",function()return function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"CopyOneKeySweepItem=_RM"copy.copyOneKeySweep.CopyOneKeySweepItem"CopyOneKeySweepItem_total=_RM"copy.copyOneKeySweep.CopyOneKeySweepItem_total"CopyProxy=_RM"copy.CopyProxy"TX_URL1="copy/saodangtubiaoTX"wupinhuode_huodejiangli_down1="gainItem/wupinhuode_huodejiangli_down1"TemplateItem=_RS"item.TemplateItem"CopyOneKeySweepProxy=_RM"copy.copyOneKeySweep.CopyOneKeySweepProxy"
function ctor(a,b,c)g.assetManager:loadRes(TX_URL1)g.assetManager:loadRes(wupinhuode_huodejiangli_down1)super.ctor(a,b)a._copyProxy=CopyProxy:ins()a._proxy=CopyOneKeySweepProxy:ins()a._data=c.data a:_initLayout()a:setBlackBg()g.mainData.userdata:bindSetter("level",a._levelChange,a)a:addNoter()end
_B(_M,"_levelChange",110,"_lvupPanelClose",786,"showFinished",1029)
function _recircleTimer(a)a:_clearTimer()if a._pauseSweep or a._isComplete then return end a._timerId=g.timerManager:addTimer(.01,nil,a._reSweep,1,nil,a)end
function _reSweep(a)local function b(b)if not a._addData then return end a:_addData(b)a:_recircleTimer()if not a._addHistoryData then return end a:_addHistoryData{b}end a._proxy:onSweepRebel(b)end
function _initLayout(a)a._layout=g.baseJsonUI:new"UI_cuplicate_saoDang"a:addWidget(a._layout)a._layout:addEvent(a:_createEvents())a._layout:addTouchBeginSoundMap(a:_createTabSound())a._completeBtn=a._layout:getUIByName"Button_done"a._completeBtn:enableTitleStroke(ccc3(0,0,0),1,true)a._completeBtn:setTitleText(lang"shen_64")a._isComplete=false a._titleLbl=a._layout:getUIByName"Label_title"a._titleLbl:setText(lang"ui_1657")g.util.addLabelStroke(a._titleLbl,ccc3(0x2d,0x1a,0x08))a:_initListView()a:_initDropItems()end
function _initDropItems(a)local b=a._layout:getUIByName"Panel_location1"local c=a._layout:getUIByName"Panel_location2"b:setVisible(false)c:setVisible(false)end
function _initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._layout:getUIByName"ListView_saoDang",CopyOneKeySweepItem,150,3)a._listViewAdapter:regCellCreater(a._createListViewCell,a)a._listViewAdapter:setBoundariesGap(0,50)a:_addHistoryData(a._data)a._dataLen=#a._data a._listViewAdapter:resetData(a._data)end
_B(_M,"_addData",5571)
function _createListViewCell(a,b,c)local d=1 local e=CopyOneKeySweepItem if c.isTotal then e=CopyOneKeySweepItem_total d=2 end local f=a._listViewAdapter:getCellByCellTypeFromPool("CopySweepCellType_"..d)if f~=nil then a:checkCellMotion(b,f)return f end f=e:new()f:setCellType("CopySweepCellType_"..d)a:checkCellMotion(b,f)return f end
_B(_M,"checkCellMotion",948,"_createEvents",2591,"_createTabSound",1821)
function _completeHandler(a)if not a._isComplete then a._pauseSweep=true a:_sweepEnd()end a._proxy:forceSweepEnd()a:close()end
function addNoter(a)regNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL,a._lvupPanelClose,a)regNotification("CopyOneKeySweepProxy.sweepEnd",a._sweepEnd,a)end
function removeNoter(a)removeNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL,a)removeNotification("CopyOneKeySweepProxy.sweepEnd",a)end
function _sweepEnd(a)a:_clearTimer()if a._isComplete then return end a._isComplete=true a._completeBtn:setTitleText(lang"shen_67")a:_addData{isTotal=true,data=a:_overlapTotalRewards()}a:setOutSideClose(true,true)if not a._proxy:getIsAutoFightRebel()and a._copyProxy and a._copyProxy.checkRebel then a._copyProxy:checkRebel(function()end)end end
function _overlapTotalRewards(a,b)local c=a._totalData local d={}local e=0 local f=0 for g,h in ipairs(c)do h.copper=h.copper or 0 h.exp=h.exp or 0 e=e+h.copper f=f+h.exp for i,j in pairs(h.rewards)do local k=true local l=j[2]local m=j[3]for n,o in pairs(d)do local p=o[2]local q=o[3]if tonumber(l)==tonumber(p)then k=false o[3]=q+m end end if k then d[#d+1]={j[1],j[2],j[3]}end end end local r={}r.copper=e r.exp=f r.totalNum=#c r.rewards=d return r end
_B(_M,"_clearTimer",3590)
function clear(a)g.assetManager:removeRes(TX_URL1)g.assetManager:removeRes(wupinhuode_huodejiangli_down1)g.mainData.userdata:unbindSetter("level",a)a:removeNoter()a._copyProxy:breakSweepCb()a:_clearTimer()if a._listViewAdapter then a._listViewAdapter:dispose()end a._listViewAdapter=nil a._layout=nil a._copyProxy:clearRebel()super.clear(a)end
function getName(a)return g.panelNameConst.copyOneKeySweepPanel end
if not _patchedRecheck5OneKeySweepV1 then _patchedRecheck5OneKeySweepV1=true local c=ctor function ctor(a,b,d)d=type(d)=="table"and d or{}d.data=type(d.data)=="table"and d.data or{}return c(a,b,d)end function _addHistoryData(a,b)a._totalData=a._totalData or{}for c,d in ipairs(type(b)=="table"and b or{})do a._totalData[#a._totalData+1]=d end end end end end,true)
_R("game/modules/copy/copyOneKeySweep/CopyOneKeySweepProxy",function(...) module(...,_SC"BaseProxy",_PS)TemplateItem=_RS"item.TemplateItem"copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()copyProxy=_RM("copy.CopyProxy"):ins()goldShopProxy=_RM("shop.goldShop.GoldShopProxy"):ins()enRebelProxy=_RM("rebel.EnRebelProxy"):ins()_ins=nil
_B(_M,"ins",951)
function ctor(a)a._isAutoSpendTilidan=false a._isAutoFightRebel=false a._isFightElite=false super.ctor(a)end
function resetItemId(a,b,c)a._itemId=b goldShopProxy:checkDataAvialable(function()a:_checkDataReady(c)end)end
function _checkDataReady(a,b)local c=TemplateItem:new()c:initData(a._itemId,0)local d=a._isFightElite and c.dbItem.strongh_link or c.dbItem.strongh_link_normal if not d or#d==0 then a:_caleCanSweepNum{}if b then b(a._lessSweepNum,a._maxNum)end return end local e={}for f,h in ipairs(d)do if g.mainData.copyData:checkCopyHasOpen(h)then table.insert(e,h)end end if#e==0 then a:_caleCanSweepNum(d)if b then b(a._lessSweepNum,a._maxNum)end return end local i=1 local function j()if i>#e then a:_caleCanSweepNum(d)if b then b(a._lessSweepNum,a._maxNum)end return end local c=e[i]i=i+1 local f=false local h=g.timerManager and g.timerManager:addTimer(3.0,function()if f then return end f=true j()end,nil,1)copyInfoDataController:checkChapterDataReadyByCopyId(c,function()if h and g.timerManager then pcall(function()g.timerManager:removeTimer(h)end)end if f then return end f=true j()end)end j()end
function _caleCanSweepNum(a,b)a._maxNum=0 a._copySweepNum=0 a._rebelSweepNum=0 a._lessSweepNum=0 a._copyIds={}for c,d in ipairs(b)do local e,f=a:getCopyCanSweepNum(d)if f>0 then a._lessSweepNum=a._lessSweepNum+e a._maxNum=a._maxNum+f a._copyIds[#a._copyIds+1]={id=d}end end end
function getNextCanSweepCopy(a)for b,c in ipairs(a._copyIds)do local d=c.id if a:getCopyCanSweepNum(d)>0 then return c end end return nil end
function startSweep(a)a._isFirstSweep=true a._isSweepEnd=false if a:getIsAutoFightRebel()and not enRebelProxy:checkRebelItem()then return end local function b(a)g.moduleManager.open(g.panelNameConst.copyOneKeySweepPanel,{data={a}})end a:_onSweepCopy(b)end
function _onEndSweep(a)sendNotification"CopyOneKeySweepProxy.sweepEnd"end
function forceSweepEnd(a)a._isSweepEnd=true end
function onSweepRebel(a,b)if not a:getIsAutoFightRebel()then if a._isSweepEnd then return end a:_onSweepCopy(b)return end local function c()if a._isSweepEnd then return end local function c(c)if b then a._rebelSweepNum=a._rebelSweepNum+1 c.title=string.format(lang"translate_115",a._rebelSweepNum)b(c)end end local d=a:getIsAutoFightRebel()local e=a:getIsAutoFightRebel()local f=enRebelProxy:sweepRebel(c,d,e)if f==1 then elseif f==0 then a:_onSweepCopy(b)else a:_onEndSweep()end end copyProxy:checkMysteryShop(c)end
function _onSweepCopy(a,b)local c=a:getNextCanSweepCopy()if not c then a:_onEndSweep()return end local d=c.id local e=g.databaseManager.copyReader:getCopyInfoById(d)local f=e.executionSpendSuccess local h=g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.EXECUTION,f,false)if h then copyProxy.curCopyId=d copyProxy.curCopyChapterId=e.chapterId local i=function(c)if type(c)~="table"or not c[1]then a:_onEndSweep()return end local d={}a._copySweepNum=a._copySweepNum+1 d.title=string.format(lang"translate_116",a._copySweepNum)d.exp=e.exp_1_hero*g.mainData.userdata.level local f,h=copyProxy:groupDrops(c[1])d.rewards=f d.copper=h if b then b(d)end a._isFirstSweep=false end if copyProxy:fightSweep(1,i,true,false,true)==false then a:_onEndSweep()end else a:_onSpendTilidan(f,function()a:_onSweepCopy(b)end)end end
function _onSpendTilidan(a,b,c)local function d()if a._isFirstSweep then g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.EXECUTION,b,true)else g.tipsManager:showTextTips(lang"translate_117")end a:_onEndSweep()end if a._isAutoSpendTilidan then local e=g.priceTypeConst.EXECUTION_REITEM local f=1 if g.spendManager:checkItemIsEnoughByInfo(e,f,false)then goldShopProxy:shopUse(e,f,c)else d()end else d()end end
function getIsAutoSpendTilidan(a)return a._isAutoSpendTilidan end
function changeAutoSpendTilidan(a,b)a._isAutoSpendTilidan=b end
function getIsAutoFightRebel(a)return a._isAutoFightRebel end
function changeAutoFightRebel(a,b)a._isAutoFightRebel=b end
_B(_M,"getCopyCanSweepNum",5970)
function setCopyIds(a,b)a._copyIds=b a._copySweepNum=0 a._rebelSweepNum=0 end end)
_R("game/modules/copy/copyPanel/CopyBgCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"getWidth",76,"getHeight",52,"createInstance",239,"_removeArmatureRes",2553,"dispose",2205)
if not _patchedRecheck4BgCell_scripts_game_modules_copy_copyPanel_CopyBgCell_lua_V1 then _patchedRecheck4BgCell_scripts_game_modules_copy_copyPanel_CopyBgCell_lua_V1=true function resetData(a,b)local c=g.databaseManager.backgroundReader:getInfoById(b)if not c then return end local d=ImageView:create()d:setAnchorPoint(ccp(0,0))d:loadTexture(string.format("%s%s.jpg",g.resPathConst.CopyBg,c.pic))d:setPositionY(-g.config.max_desigh_h*.5)a:addChild(d)a._width=d:getContentSize().width a._height=d:getContentSize().height a._urlMap={}for e,f in ipairs(c.effectIds or{})do local h=g.databaseManager.backgroundEffectReader:getRowById(f.id)if h and h.name then local i=string.format("common/%s",h.name)a._urlMap[#a._urlMap+1]=i g.assetManager:loadRes(i)local j=CCArmature:create(h.name)if j and not tolua.isnull(j)then j:setPosition(ccp(f.x or 0,f.y or 0))local k=j.getAnimation and j:getAnimation()if k and k.play then pcall(k.play,k,h.name,-1,-1,1)end if _G.__safeAttachNodeOrWidget then _G.__safeAttachNodeOrWidget(a,j,0)else a:addNode(j)end end end end end end end)
_R("game/modules/copy/copyPanel/CopyBgSprite",function(...) module(...,_SU"BaseUI",_PS)CopyBgCell=_RM"copy.copyPanel.CopyBgCell"
_B(_M,"ctor",129,"_initLayout",1866)
function resetData(a,b)a._id=b a:_clearCells()local c=g.databaseManager.copyBgReader:getRowById(a._id)local d=c.bg local e=g.databaseManager.backgroundReader:getIdArrById(d)a._cells={}local f=0 local h=g.config.max_desigh_h for i,j in ipairs(e)do local k=CopyBgCell:new()k:resetData(j)a._cellContainer:addChild(k)k:setPosition(ccp(f,0))f=f+k:getWidth()a._cells[#a._cells+1]=k local l=k:getHeight()if l>h then h=l end end a._width=f a._height=h end
_B(_M,"getWidth",76,"getHeight",52,"_clearCells",3985,"dispose",123,"createInstance",239) end)
_R("game/modules/copy/copyPanel/CopyBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
proxy=_RM("copy.CopyProxy"):ins()
DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_panel=nil
_data=nil
_listViewWithBaseCellAdapter=nil
function ctor(a,b,c)
super.ctor(a)
a._data=c
a:_initLayout()
a:regGuide()
a:setOutSideClose(true)
end
_B(_M,"_initLayout",8401,"_setItemContainerData",7517,"_initItemContainer",2289)
function _createEventTab(a)
local b={}
b["Button_confirm"]=function()g.guideManager:nextStep(a._guideDto);a:_getReward()end
return b
end
_B(_M,"_createTabSound",1933,"_getReward",7069,"getName",387,"dispose",1412,"regGuide",634)
function getGuideName(a)return"CopyBoxRewardPanel"end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local c=a._getRewardBtn
a:_guideLogic(c)
end
end
_B(_M,"_guideLogic",7382,"guideClear",108) end)
_R("game/modules/copy/copyPanel/CopyChapterFirstInPanel",function(...) module(...,_SU"BasePanel",_PS)
DialogTyper=_RU"LabelTyperDecorate"
COPY_FIRST_IN_URL="copy/FBzhangjie_lszd"
function ctor(a,b,c)
super.ctor(a,b,c)
g.assetManager:loadRes(COPY_FIRST_IN_URL)
a._copyChapterId=c.id
a._backCb=c.backCb
a:_initLayout()
a:setBlackBg()
a:_imgMotion()
local d=CCArray:create()
d:addObject(CCDelayTime:create(8/60))
d:addObject(CCCallFunc:create(function()a:_titleMotion()end))
a._titlePanel:runAction(CCSequence:create(d))
local e=CCArray:create()
e:addObject(CCDelayTime:create(38/60))
e:addObject(CCCallFunc:create(function()a:_resetData()end))
a:runAction(CCSequence:create(e))
end
function _imgMotion(a)
local function b(a,b)
local c,d=a:getPosition()
a:setPositionY(d+b)
local e=CCArray:create()
local f=CCMoveTo:create(8/60,ccp(c,d))
e:addObject(f)
a:runAction(CCSequence:create(e))
end
b(a._topImg,a._topImg:getContentSize().height)
b(a._bottomImg,-a._bottomImg:getContentSize().height)
end
function _motionEnd(a)
a._timerId=g.timerManager:addTimer(3,nil,a.clickOutSideHandler,1,nil,a)
a:setOutSideClose(true,true)
end
function _titleMotion(a)
local b="FBzhangjie_lszd_dongtai"
local c=CCArmature:create("FBzhangjie_lszd")
local d=c:getAnimation()
local e=false
d:setMovementEventCallFunc(function(a,b)
if tonumber(b)==1 and(not e)then
d:play("FBzhangjie_lszd_changtai",-1,-1,1)
e=true
end
end)
d:play(b,-1,-1,0)
a._titlePanel:setVisible(not g.SDKUtil.getAppleReviewState())
AudioEngine.playEffectByID(421)
end
function _resetData(a)
a._chapterDto=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a._copyChapterId)
local b=string.format("%s  %s",a._chapterDto.chapterName,a._chapterDto.name)
local c=a._chapterNameLblUI
c:setText(" ")
local d=c:getContentSize()
c:ignoreContentAdaptWithSize(false)
c:setSize(CCSize((a:utfstrlen(b)-1)*30,d.height))
g.util.addLabelStroke(a._chapterNameLblUI,ccc3(0x42,0x1f,0x1b))
a._chapterNameLbl:setText(b)
end
function utfstrlen(a,b)
local c=#b;
local d=c;
local e=0;
local f={0,0xc0,0xe0,0xf0,0xf8,0xfc};
while d~=0 do
local g=string.byte(b,-d);
local h=#f;
while f[h]do
if g>=f[h]then d=d-h;break;end
h=h-1;
end
e=e+1;
end
return e;
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_chapter")
a:addWidget(a._layout)
local b="UI_cuplicate_chapter"
if g.isGreenPack then
b="UI_cuplicate_chapter_green"
end
a._layout=g.baseJsonUI:new(b)
a:addWidget(a._layout)
a._titlePanel=a._layout:getUIByName("Panel_icon")
a._topImg=a._layout:getUIByName("Image_top")
a._bottomImg=a._layout:getUIByName("Image_bottom")
a._chapterNameLblUI=a._layout:getUIByName("Label_chapter")
a._chapterNameLblUI:setText("")
a._chapterNameLbl=DialogTyper:new()
a._chapterNameLbl:regLabel(a._chapterNameLblUI,function()a:_motionEnd()end,4)
g.guideManager:register(a)
end
function clear(a)
g.guideManager:nextStep(a._guideDto)
g.assetManager:removeRes(COPY_FIRST_IN_URL)
if a._chapterNameLbl then
a._chapterNameLbl:dispose()
end
super.clear(a)
end
function getName(a)return g.panelNameConst.copyChapterFirstInPanel end
function clickOutSideHandler(a)
if a._timerId then
g.timerManager:removeTimer(a._timerId)
a._timerId=nil
end
if a._backCb then
a._backCb()
end
super.clickOutSideHandler(a)
end
function getGuideName(a)return"CopyChapterFirstInPanel"end
_B(_M,"guideProcess",556,"guideClear",108) end)
_R("game/modules/copy/copyPanel/CopyInfoDataController",function(...) module(...,seeall"lib.Class",_PS)proxy=_RM("copy.CopyProxy"):ins()_ins=nil
_B(_M,"ins",1573)
_chapterIdMap=nil _recordMap=nil
_B(_M,"ctor",2060,"checkChapterDataReadyByCopyId",4233)
function checkChapterDataReady(a,b,c,d)b=tonumber(b)or b if not g.mainData.copyData:checkCopyChapterHasOpen(b)then if c then c(d)end return end if a._chapterIdMap[b]then a:_dataReady(c,d)return end a._pendingCallbacks=a._pendingCallbacks or{}if a._pendingCallbacks[b]then table.insert(a._pendingCallbacks[b],{cb=c,cbInstance=d})return end a._pendingCallbacks[b]={{cb=c,cbInstance=d}}local e=false local f=g.timerManager and g.timerManager:addTimer(3.0,function()if e then return end e=true local c=a._pendingCallbacks and a._pendingCallbacks[b]or{}if a._pendingCallbacks then a._pendingCallbacks[b]=nil end for d,f in ipairs(c)do a:_dataReady(f.cb,f.cbInstance)end end,nil,1)g.network:sendMsg(g.netConst.CS_COPY_CHAPTERINFO,function(c)if f and g.timerManager then pcall(function()g.timerManager:removeTimer(f)end)end if e then return end e=true pcall(function()a:_initChapterData(c,b)end)a._chapterIdMap[b]=true local d=a._pendingCallbacks and a._pendingCallbacks[b]or{}if a._pendingCallbacks then a._pendingCallbacks[b]=nil end for h,i in ipairs(d)do a:_dataReady(i.cb,i.cbInstance)end end,{b},true)end
_B(_M,"_dataReady",1266,"_initChapterData",8421)
function checkRecordReady(a,b,c,d)if a._recordMap[b]then a:_dataReady(c,d)return end g.network:sendMsg(g.netConst.CS_COPY_GET_FIGHT_RECORD,function(e)a:_saveRecord(e,b)a:_dataReady(c,d)end,{proxy.curCopyChapterId,b})end
function _saveRecord(a,b,c)a._recordMap[c]=b end
function getRecordByCopyId(a,b)return a._recordMap[b]end
function clearRecordInfo(a)a._recordMap={}end
pcall(function()local a=require"game.gamedata.CopyData"if type(a)=="table"and not a._patchedCopyDataAuditV3 then a._patchedCopyDataAuditV3=true function a.getCopyInfoDto(b,c)c=tonumber(c)or c if not c then return nil end b._copyList=b._copyList or{}if not b._copyList[c]then local d=a.CopyInfoDto or _RS"copy.CopyInfoDto"local e=d:new()e.id=tonumber(c)local f=g.databaseManager and g.databaseManager.copyReader and g.databaseManager.copyReader:getCopyInfoById(c)local h=(f and tonumber(f.chanllengeTimesLimit)and tonumber(f.chanllengeTimesLimit)>0)and tonumber(f.chanllengeTimesLimit)or 99 e.canDefeatNum=h e.resetNum=0 e.starNum=0 b._copyList[c]=e end return b._copyList[c]end function a.getCopyCanDefeatNum(a,b)local c=a:getCopyInfoDto(b)if c then local d=tonumber(c.canDefeatNum)if(not d or d<1)and(tonumber(c.starNum)or 0)==0 then local e=g.databaseManager and g.databaseManager.copyReader and g.databaseManager.copyReader:getCopyInfoById(b)return(e and tonumber(e.chanllengeTimesLimit)and tonumber(e.chanllengeTimesLimit)>0)and tonumber(e.chanllengeTimesLimit)or 99 end return d or 0 end return 0 end function a:checkCopyChapterLevelLimit(a)a=tonumber(a)local b=a and g.databaseManager and g.databaseManager.copyChapterReader and g.databaseManager.copyChapterReader:getCopyChapterInfoById(a)if not b then return false end return(tonumber(b.level_limit)or 0)<=(tonumber(g.mainData and g.mainData.userdata and g.mainData.userdata.level)or 0)end function a:checkCopyChapterFcLimit(a)a=tonumber(a)local b=a and g.databaseManager and g.databaseManager.copyChapterReader and g.databaseManager.copyChapterReader:getCopyChapterInfoById(a)if not b or b.fc_require==nil or b.fc_require==0 then return false end return(tonumber(b.fc_require)or 0)<=(tonumber(g.mainData and g.mainData.userdata and g.mainData.userdata.fight_force_max)or 0)end function a.checkCopyChapterHasOpen(a,b)b=tonumber(b)if not b then return false end local c=g.databaseManager and g.databaseManager.copyChapterReader and g.databaseManager.copyChapterReader:getCopyChapterInfoById(b)if not c then return false end if c.requireChapters and#c.requireChapters>0 then for d,e in ipairs(c.requireChapters)do if not a:checkCopyChapterIsFinished(e)then return false end end end if not a.normalChapterList and not a.eliteChapterList then return true end if(a.normalChapterList and a.normalChapterList[b])or(a.eliteChapterList and a.eliteChapterList[b])then return a:checkCopyChapterLevelLimit(b)or a:checkCopyChapterFcLimit(b)else return false end end function a.openChapter(a,b)if b==nil then return end b=tonumber(b)local c=g.databaseManager and g.databaseManager.copyChapterReader and g.databaseManager.copyChapterReader:getCopyChapterInfoById(b)if not c then return end if c.requireChapters and#c.requireChapters>0 then for d,e in ipairs(c.requireChapters)do if not a:checkCopyChapterIsFinished(e)then return end end end local f=a:_getOrCreateChapterInfo(b)local h=tonumber(c.copyIds and c.copyIds[1])if h and not f.copyIdMap[h]then local i=a:getCopyInfoDto(h)table.insert(f.copyIds,i.id)f.copyIdMap[i.id]=true end end function a.getPassCopyNum(a)local b=0 if not a.normalChapterList then return 0 end for c,d in pairs(a.normalChapterList)do if a:checkCopyChapterIsFinished(c)then b=b+1 end end return b end function a.rebuildChapterCopyIds(a,b)b=tonumber(b)if not b then return nil end local c=a:getChapterInfoDtoById(b)if not c then return nil end local d=g.databaseManager and g.databaseManager.copyChapterReader and g.databaseManager.copyChapterReader:getCopyChapterInfoById(b)if not d or not d.copyIds then return c.copyIds end local e=false for f,h in ipairs(d.copyIds)do local i=a:getCopyInfoDto(tonumber(h))if i and(tonumber(i.starNum)or 0)>0 then e=true break end end if not c._hasServerChapterInfo and not e then return c.copyIds end local j={}local k={}local l=0 local m=0 local n=false for o,p in ipairs(d.copyIds)do local q=tonumber(p)local r=a:getCopyInfoDto(q)local s=(r and tonumber(r.starNum))or 0 if s>0 then l=l+s m=m+1 if not k[q]then table.insert(j,q)k[q]=true end elseif not n then n=true if not k[q]then table.insert(j,q)k[q]=true end if(tonumber(r.canDefeatNum)or 0)<1 then local t=g.databaseManager and g.databaseManager.copyReader and g.databaseManager.copyReader:getCopyInfoById(q)r.canDefeatNum=(t and tonumber(t.chanllengeTimesLimit)and tonumber(t.chanllengeTimesLimit)>0)and tonumber(t.chanllengeTimesLimit)or 99 end end end c.copyIds=j c.copyIdMap=k c.starNum=l c.passStronghNum=m if m>=#d.copyIds and#d.copyIds>0 then local u=tonumber(d.copyIds[#d.copyIds])local v=g.databaseManager and g.databaseManager.copyReader and g.databaseManager.copyReader:getCopyInfoById(u)if v and a._checkOpenNextChapter then a:_checkOpenNextChapter(v)end end return c.copyIds end end end) end)
_R("game/modules/copy/copyPanel/CopyPanel",function(...) module(...,_SU"BasePanel",_PS)
CopyConsts=_RM"copy.CopyConsts"
PriceDataInfoItem=_RM"copy.common.PriceDataInfoItem"
enDialogProxy=_RM("dialog.EnDialogProxy"):ins()
CopyRoadSprite=_RM"copy.copyPanel.CopyRoadSprite"
CopyPointBoxesSprite=_RM"copy.copyPanel.CopyPointBoxesSprite"
CopyBgSprite=_RM"copy.copyPanel.CopyBgSprite"
CopyStarInfo=_RM"copy.copyPanel.CopyStarInfo"
copyProxy=_RM("copy.CopyProxy"):ins()
RanklistConst=_RC"RanklistConst"
CopyNote=_RC"CopyNote"
UIEffectUtil=_RU"UIEffectUtil"
FormationUtil=_RM"heroFormation.FormationUtil"
CopyPanelBtnAdapter=_RM"copy.copyPanel.CopyPanelBtnAdapter"
copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
PageNavigator=_RU"PageNavigatorUI"
TabButtonList=_RU"TabButtonList"
BarrageProxy=_RM"barrage.BarrageProxy"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
baoxiangTX_A="common/baoxiangTX_A"
baoxiangTX="common/baoxiangTX"
baoxiangTX_A_1="common/baoxiangTX_A_1"
baoxiangTX_A_2="common/baoxiangTX_A_2"
LabelTyperDecorate=_RU"LabelTyperDecorate"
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
function ctor(a,b,c)
g.assetManager:addSpriteFrameByName("UI_cuplicate")
super.ctor(a,b)
a._openCopyId=nil
if c then
a._openCopyId=c.copyId
a._backBtnCb=c.backBtnCb
end
a._tb=c
a._panel=nil
a._road=nil
a._priceInfoItem=nil
a._starInfo=nil
a._bg=nil
a._motionContainer=nil
a._pageNavigator=nil
a._chapters=nil
a._barrageProxy=BarrageProxy:ins()
regNotification(CopyNote.COPY_LOCK_ROAD_MOVE,a._lockRoadMove,a)
regNotification(CopyNote.COPY_UNLOCK_ROAD_MOVE,a._unlockRoadMove,a)
end
_B(_M,"addNoter",3480,"removeNoter",2823)
function _groupOpenInfoTb(a,b)
local c=nil
if not b then
c=a:groupDefaultCopyArgs()
elseif not b.copyChapterId then
if b.copyId then
local d=g.databaseManager.copyReader:getCopyInfoById(b.copyId)
if g.mainData.copyData:checkCopyHasOpen(b.copyId)then
c={copyChapterId=d.chapterId,copyId=b.copyId}
else
local e=g.databaseManager.copyChapterReader:getCopyChapterInfoById(d.chapterId)
c=a:groupDefaultCopyArgs(e.copyType)
end
else
c=a:groupDefaultCopyArgs()
end
else
if g.mainData.copyData:checkCopyChapterHasOpen(b.copyChapterId)then
c=b
else
local f=g.databaseManager.copyChapterReader:getCopyChapterInfoById(b.copyChapterId)
c=a:groupDefaultCopyArgs(f.copyType)
end
end
return c
end
function _lockRoadMove(a,b)
if b.data then
b=b.data
if b.isPointBox then
if b.copyId then
local c=g.databaseManager.copyReader:getCopyInfoById(b.copyId)
local d=100
if c.pos[1]+200<g.config.visibleSize.width then d=0
else d=(c.pos[1]+200)/a._motionContainer:getInnerContainerSize().width*100
end
if d>100 then d=100 end
a._motionContainer:jumpToPercentHorizontal(d)
d=100
if c.pos[2]+a._bgHeightGap+300<g.config.visibleSize.height then d=0
else d=(c.pos[2]+a._bgHeightGap+300)/a._motionContainer:getInnerContainerSize().height*100
end
if d>100 then d=100 end
a._motionContainer:jumpToPercentVertical(100-d)
end
end
end
a._isLockRoad=true
a._motionContainer:setTouchMovedEnabled(false)
end
function _unlockRoadMove(a)a._isLockRoad=false a._motionContainer:setTouchMovedEnabled(true)end
function groupDefaultCopyArgs(a,b)
b=b or a.CopyConsts.COPY_TYPE_1
if b==a.CopyConsts.COPY_TYPE_2 then
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_21,false)then
b=a.CopyConsts.COPY_TYPE_1
end
end
local c=a.copyProxy:getChapterIds(b,false)
local d=a.copyProxy:getCopyIDs(c[#c])
return{copyChapterId=c[#c],copyId=d[#d]}
end
function _resetBtnStatus(a)
if a._panelBtnAdapter then
a._panelBtnAdapter:refreshBtnStaus(a._copyChapterDto)
end
end
function _initLayout(a)
a._dataIsReady=true
a._panel=g.baseJsonUI:new("UI_cuplicate_main")
a:addWidget(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
a._panelBtnAdapter=CopyPanelBtnAdapter:new()
a._panelBtnAdapter:regLayout(a._panel)
a._backBtn=a._panel:getUIByName("Button_back")
a._systemNameImg=a._panel:getUIByName("Image_systemName")
a._bgPanel=a._panel:getUIByName("Panel_bg")
a._motionContainer=a._panel:getUIByName("ScrollView_4")
a._nameLbl=a._panel:getUIByName("Label_name")
a._formationTipImg=a._panel:getUIByName("Image_tag")
a._formationTipImg:setScaleX(1)
a._formationTipImg:setScaleY(1)
local b=CCScaleBy:create(1.1,1.05,1.05)
local c=b:reverse()
a._formationTipImg:stopAllActions()
a._formationTipImg:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(b,c)))
a._formationTipLbl=a._panel:getUIByName("Label_tag")
a:_initRedPoint()
a.btn_formation=a._panel:getUIByName("Button_formation")
g.util.addLabelStroke(a._formationTipLbl,ccc3(00,00,00))
g.assetManager:loadRes(baoxiangTX_A)
g.assetManager:loadRes(baoxiangTX)
g.assetManager:loadRes(baoxiangTX_A_1)
g.assetManager:loadRes(baoxiangTX_A_2)
a._bgSprite=CopyBgSprite:new()
a._bgPanel:addChild(a._bgSprite)
a._road=CopyRoadSprite:new()
a._road:setPositionY(-g.config.fixSize.height/2)
a._bgPanel:addChild(a._road)
a._boxes=CopyPointBoxesSprite:new()
a._boxes:setPositionY(-g.config.fixSize.height/2)
a._bgPanel:addChild(a._boxes)
a:_initStarInfo()
a:_jump2DesCopy()
regNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,a._openSwitchHandler,a)
a:_checkFormationStatus()
a:panelReady()
a:addNoter()
a.button_next=a._panel:getUIByName("Button_next")
a.button_last=a._panel:getUIByName("Button_last")
a.button_next_x=a.button_next:getPositionX()
a.button_last_x=a.button_last:getPositionX()
a:updateButtonNext()
a:updateButtonLast()
end
function updateButtonNext(a)
a.button_next=a._panel:getUIByName("Button_next")
a.button_next:stopAllActions()
a.button_next:setPositionX(a.button_next_x)
local b=g.databaseManager.copyChapterReader:getCopyChapterInfoById(copyProxy.curCopyChapterId)
local c=true
if g.guideManager:getMainGuideRunningState()and g.guideManager:getOnceGuideRunningState()then
c=false
end
if(b.nextChapterId and g.mainData.copyData:checkCopyChapterHasOpen(b.nextChapterId)and c)then
a.button_next:setVisible(true)
g.uiEffectUtil:playFloat(a.button_next,ccp(-10,0),ccp(10,0),0.5)
else
a.button_next:setVisible(false)
end
end
function updateButtonLast(a)
a.button_last=a._panel:getUIByName("Button_last")
a.button_last:stopAllActions()
a.button_last:setPositionX(a.button_last_x)
local b=g.databaseManager.copyChapterReader:getCopyChapterInfoById(copyProxy.curCopyChapterId)
local c=true
if g.guideManager:getMainGuideRunningState()and g.guideManager:getOnceGuideRunningState()then
c=false
end
if(b.preChapterId and g.mainData.copyData:checkCopyChapterHasOpen(b.preChapterId)and c)then
a.button_last:setVisible(true)
g.uiEffectUtil:playFloat(a.button_last,ccp(-10,0),ccp(10,0),0.5)
else
a.button_last:setVisible(false)
end
end
_B(_M,"_refreshRedPoint",3521,"_checkFormationStatus",7313)
function _initRedPoint(a)
a._redPointFormation=a:_creatRedPoint(a._panel:getUIByName("Button_formation"))
end
_B(_M,"_creatRedPoint",5972)
function _jump2DesCopy(a)
if a._tb and a._tb.copyChapterId then
local b=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a._tb.copyChapterId)
if b.copyType==a.CopyConsts.COPY_TYPE_2 then
a:_eliteBtnHandler()
else
a:_nomalBtnHandler()
end
else
a:_nomalBtnHandler()
end
a._tb=nil
a._openCopyId=nil
end
function _resetRedPoint(a,b)
local c=a._copyChapterDto
local d=c.preChapterId
local e=false
while true do
if d then
c=g.databaseManager.copyChapterReader:getCopyChapterInfoById(d)
if g.mainData.copyData:checkCopyChapterHasNotGetBoxReward(d)then
e=true
break
end
d=c.preChapterId
else
break
end
end
a._leftRedPoint:setVisible(e)
c=a._copyChapterDto
d=c.nextChapterId
e=false
while true do
if d then
if a.copyProxy:checkHasOpenedByChapterId(d)then
c=g.databaseManager.copyChapterReader:getCopyChapterInfoById(d)
if g.mainData.copyData:checkCopyChapterHasNotGetBoxReward(d)then
e=true
break
end
d=c.nextChapterId
else
break
end
else
break
end
end
a._rightRedPoint:setVisible(e)
end
function _openSwitchHandler(a)
if a._isHide then return end
a:_refreshData(copyProxy.curCopyChapterId)
end
function _initResourcesUI(a)
a._resourcesUI=a.ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.HERO_SOUL,g.priceTypeConst.TOWER_COIN,g.priceTypeConst.PRESTIGE,g.priceTypeConst.GUILD_CONTRIBUTION})
end
function _pageChangeHandle(a,b)
local c=a._chapters[b]
local function d()
a:_refreshData(c)
local b,d=a:_getRoadJumpPercent()
a:_jumpToPercentBothDirection(b,d)
end
a.copyInfoDataController:checkChapterDataReady(c,d)
end
function _initStarInfo(a)a._starInfo=a.CopyStarInfo:new()a._starInfo:regInfo(a._panel)end
function _refreshData(a,b)
copyProxy.curCopyChapterId=b
a._copyChapterDto=g.databaseManager.copyChapterReader:getCopyChapterInfoById(copyProxy.curCopyChapterId)
g.bindableDataChecker:checkDataAvialable(function()a:_resetBtnStatus()end,{g.mainData.rebelData,g.mainData.shopWorldBossData,g.mainData.fiendData})
local c=""
if a._copyChapterDto.copyType==CopyConsts.COPY_TYPE_2 then
c=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_title_jingyingfuben")
else
c=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_title_putongfuben")
end
a._systemNameImg:loadTexture(c)
local d=a._copyChapterDto.background_pic or"sceneBg1.jpg"
a._nameLbl:setText(a._copyChapterDto.name)
local e=a._copyChapterDto.id
a._bgSprite:resetData(e)
a._bgHeightGap=a._bgSprite:getHeight()-768
a._road:setBgHeightGap(a._bgHeightGap)
a._road:refreshData(e)
a._road:showLinkGuideHand(a._openCopyId)
a._boxes:setBgHeightGap(a._bgHeightGap)
a._boxes:resetData(e)
a._starInfo:resetData(a._copyChapterDto)
a:_checkFormationStatus()
local f=a._road:getMaxSize()
local h=a._boxes:getMaxSize()
local i=copyProxy:getCopyIDs(e)
local j=a._copyChapterDto.copyIds
if#i==#j then
a._motionContainer:setInnerContainerSize(CCSize(a._bgSprite:getWidth(),a._bgSprite:getHeight()))
else
local k=a:_caleMaxNum(f[1]+250,h[1]+250,g.config.visibleSize.width)
if k>a._bgSprite:getWidth()then k=a._bgSprite:getWidth()end
local l=a:_caleMaxNum(f[2]+400,h[2]+400,g.config.visibleSize.height)
if l>a._bgSprite:getHeight()then l=a._bgSprite:getHeight()end
a._motionContainer:setInnerContainerSize(CCSize(k,l))
end
a._starInfo:regGuide()
if g.guideManager:checkIsGuide()and e==1002 then
local m=copyProxy:getChapterGotRewards(1001)
if m:getBitValueByIndex(1)~=1 then
return
end
end
if e~=1001 then
if(not copyProxy:checkHasOpenedByChapterId(e))then
local function n()
copyProxy:saveOpenedCopyChapter(e)
a._road:reloadSceneArmature()
if a._copyChapterDto.firstDialogId then
enDialogProxy:showDialog(a._copyChapterDto.firstDialogId)
end
end
local function o()
if#a._copyChapterDto.transferEffects>1 then
g.moduleManager.open(g.panelNameConst.copyChangeSceneEffectPanel,{effects=a._copyChapterDto.transferEffects,backCb=n,soundEffects={701}})
else
n()
end
end
local function p()
if a._copyChapterDto.hasTransferEffect==1 then
if a._copyChapterDto.transferDialogId then
enDialogProxy:showDialog(a._copyChapterDto.transferDialogId,o)
else
o()
end
else
n()
end
end
if a._copyChapterDto.copyType==CopyConsts.COPY_TYPE_1 then
g.moduleManager.open(g.panelNameConst.copyChapterFirstInPanel,{id=e,backCb=p})
else
p()
end
elseif copyProxy:checkIsFirstInNormalCopy(e)then
local function q()
copyProxy:changeIsFirstInNormalCopy()
end
if a._copyChapterDto.copyType==CopyConsts.COPY_TYPE_1 then
g.moduleManager.open(g.panelNameConst.copyChapterFirstInPanel,{id=e,backCb=q})
end
end
end
a:_playBgMusic()
a:_playBgEffectSound()
end
_B(_M,"_playBgEffectSound",4244,"_pauseEffect",1477,"_playBgMusic",157,"getBgMusicId",1582,"_caleMaxNum",4737)
function _initPriceInfo(a)
a._priceInfoItem=a.PriceDataInfoItem:new()
a._priceInfoItem:regUI(a._panel:getUIByName("Label_strength"),a._panel:getUIByName("Label_silver"),a._panel:getUIByName("Label_gold"),a._panel:getUIByName("Label_bGold"))
end
function showCopyInfo(a)g.moduleManager.open(g.panelNameConst.copyInfo)end
function createTabEvent(a)
local b={}
b["Button_back"]=function(...)a:_backBtnHandler()end
b["Button_formation"]=function(...)a:_formationBtnHandler()g.guideManager:nextStep(a.guideDto)end
b["Button_rank"]=function(...)a:_rankBtnHandler()end
b["Image_bossBg"]=function(...)a:_bossBtnHandler()end
b["Image_jiaofeiBg"]=function(...)a:_discoverBtnHandler()end
b["Image_panjunBg"]=function(...)a:_rebelBtnHandler()end
b["Button_chat"]=function(...)a:_chatBtnHandler()end
b["Button_danmu"]=function()g.moduleManager.open(g.panelNameConst.barragePanel)end
b["Button_next"]=function()a:onButtonNext()end
b["Button_last"]=function()a:onButtonLast()end
return b
end
function _createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_formation"]=g.soundConst.SOUND_TX_UI_BUZHEN
b["Button_rank"]=g.soundConst.SOUND_UI_PAIHANGBANG
b["Image_bossBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_jiaofeiBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_panjunBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_danmu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_next"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_last"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function onButtonLast(a)
local b=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a.copyProxy.curCopyChapterId)
if(b.preChapterId)then
if not g.mainData.copyData:checkCopyChapterHasOpen(b.preChapterId)then
return
end
g.moduleManager.open(g.panelNameConst.copyPanel,{copyChapterId=b.preChapterId})
end
end
function onButtonNext(a)
local b=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a.copyProxy.curCopyChapterId)
if(b.nextChapterId)then
if not g.mainData.copyData:checkCopyChapterHasOpen(b.nextChapterId)then
return
end
g.moduleManager.open(g.panelNameConst.copyPanel,{copyChapterId=b.nextChapterId})
end
end
_B(_M,"_chatBtnHandler",1126)
function _rebelBtnHandler(a)
a:_pauseEffect()
local b=g.mainData.rebelData:getSelfRebelInfo()
if b.htid then
g.moduleManager.open(g.sceneNameConst.rebelScene,nil,true)
else
g.alertSuspend:showAlert(lang("shen_58"))
if a._panjunBgImg then a._panjunBgImg:setVisible(false)end
if a._positionJumpIcon then a:_positionJumpIcon()end
end
end
function _discoverBtnHandler(a)
a:_pauseEffect()
g.moduleManager.open(g.sceneNameConst.discoverScene,nil,true)
end
function _backBtnHandler(a)
if a._backBtnCb then
a._backBtnCb()
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.copySelectPanel)==true then
Logger.showInfo("self._guideDtoback--%s",a.guideDto)
g.guideManager:nextStep(a.guideDto)
else
g.guideManager:jump(a.guideDto)
end
sendNotification(CopyNote.COPY_PANEL_CLOSE)
a:close()
end
function _bossBtnHandler(a)a:_pauseEffect()g.moduleManager.open(g.panelNameConst.fiendPanel)end
function _rankBtnHandler(a)
g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.NORMAL,RanklistConst.COPY})
end
_B(_M,"_formationBtnHandler",1728)
function _nomalBtnHandler(a)
a._copyType=a.CopyConsts.COPY_TYPE_1
a._chapters=a.copyProxy:getChapterIds(a._copyType,false)
local b=a:_getTargetPage()
a:_refreshData(a._chapters[b])
local c,d=a:_getRoadJumpPercent()
a:_jumpToPercentBothDirection(c,d)
end
function _eliteBtnHandler(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_21,true)then
return
end
a._copyType=a.CopyConsts.COPY_TYPE_2
a.copyProxy:checkDataAvialable(function(...)
a._chapters=a.copyProxy:getChapterIds(a._copyType,false)
local b=a:_getTargetPage()
local function c()
a:_refreshData(a._chapters[b])
local c,d=a:_getRoadJumpPercent()
a:_jumpToPercentBothDirection(c,d)
end
a.copyInfoDataController:checkChapterDataReady(a._chapters[b],c)
end)
end
_B(_M,"_jumpToPercentBothDirection",2046,"_getMotionContainerX",1218)
function _getRoadJumpPercent(a)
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
local e=a.copyProxy:getCopyIDs(a._tb.copyChapterId)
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
local h=a.copyProxy:getCopyIDs(a._copyChapterDto.id)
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
function _getTargetPage(a)
if a.copyProxy.curCopyChapterId then
local b=a.copyProxy.curCopyChapterId
for c,d in ipairs(a._chapters)do
if d==b then
return c
end
end
end
return#a._chapters
end
function clear(a)
if not g.moduleManager:checkHasOpenPanel(g.panelNameConst.copySelectPanel)then
a:_leaveBarrageRoom()
end
a._dataIsReady=nil
if a._panelBtnAdapter then
a._panelBtnAdapter:dispose()
a._panelBtnAdapter=nil
end
g.assetManager:removeSpriteFrameByName("UI_cuplicate")
a:_pauseEffect()
if a._resourcesUI and a._resourcesUI.dispose then
a._resourcesUI:dispose()
end
a._resourcesUI=nil
g.guideManager:unregister(a)
removeNotification(CopyNote.COPY_LOCK_ROAD_MOVE,a)
removeNotification(CopyNote.COPY_UNLOCK_ROAD_MOVE,a)
a:removeNoter()
a._copyType=nil
if a._bgSprite~=nil then a._bgSprite:dispose()end
a._bgSprite=nil
if a._road~=nil then a._road:dispose()end
a._road=nil
if a._boxes~=nil then a._boxes:dispose()end
a._boxes=nil
if a._priceInfoItem~=nil then a._priceInfoItem:dispose()end
a._priceInfoItem=nil
if a._starInfo then
a._starInfo:dispose()
end
a._starInfo=nil
if a._panel:getParent()then
a._panel:removeFromParentAndCleanup(true)
end
a._panel=nil
removeNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,a)
g.assetManager:removeRes(baoxiangTX_A)
g.assetManager:removeRes(baoxiangTX)
g.assetManager:removeRes(baoxiangTX_A_1)
g.assetManager:removeRes(baoxiangTX_A_2)
super.clear(a)
end
function getName(a)return g.panelNameConst.copyPanel end
function backPanel(a)
super.backPanel(a)
a:_enterBarrageRoom()
a:_checkFormationStatus()
a._isHide=false
a._chapters=copyProxy:getChapterIds(a._copyType,false)
a:_refreshData(copyProxy.curCopyChapterId)
if a._road:checkHasMotionItem()then
local b,c=a:_getRoadJumpPercent()
a:_jumpToPercentBothDirection(b,c)
a._road:changeHasMotionShowItem()
end
end
function reOpen(a,b)
a._tb=a:_groupOpenInfoTb(b)
if a._tb and a._tb.copyChapterId then
a.copyProxy.curCopyChapterId=a._tb.copyChapterId
end
local function c()
a:_jump2DesCopy()
a._tb=nil
end
a.copyInfoDataController:checkChapterDataReady(a._tb.copyChapterId,c)
a:updateButtonNext()
a:updateButtonLast()
end
_B(_M,"resetVisibleStatus",1041,"_enterBarrageRoom",3561,"_leaveBarrageRoom",520)
function showFinished(a)
local function b()
a:_initLayout()
if a._openCopyId and a._openCopyId==a._tb.copyId and not copyProxy:isFirstFight(a._openCopyId)then
g.moduleManager.open(g.panelNameConst.copyInfo,{copyId=a._openCopyId})
end
g.guideManager:register(a)
a:_enterBarrageRoom()
end
copyProxy:setMotionContainerXFunc(function()return a:_getMotionContainerX()end)
copyProxy:checkDataAvialable(function(...)
a._tb=a:_groupOpenInfoTb(a._tb)
if a._tb and a._tb.copyChapterId then
copyProxy.curCopyChapterId=a._tb.copyChapterId
end
copyInfoDataController:checkChapterDataReady(a._tb.copyChapterId,b,a)
end)
end
function hidePanel(a)
a._motionContainer:stopAllActions()
a:_pauseEffect()
super.hidePanel(a)
a._isHide=true
end
function getGuideName(a)return"CopyPanel"end
function guideProcess(a,b)
a.guideDto=b
Logger.showInfo("self.guideDtobackguideProcess--%s--%s",b,a.guideDto)
local c=nil
if b.subFlag==1 then
c=a._backBtn
elseif b.subFlag==2 then
if copyProxy.curCopyChapterId==1001 then
g.guideManager:nextStep(b)
return
end
c=a._leftPageBtn
elseif b.subFlag==3 then
c=a._rightPageBtn
elseif b.subFlag==4 then
if copyProxy.curCopyChapterId==1001 then
g.guideManager:nextStep(b)
return
else
g.guideManager:jump(b)
return
end
elseif b.subFlag==5 then
a:playTheSameTime()
return
elseif b.subFlag==6 then
elseif b.subFlag==7 then
UIEffectUtil:delayDoCallback(a,1,function()
g.guideManager:nextStep(a.guideDto)
Logger.showInfo("guideDto.subFlag == 7--%s",a.guideDto)
end)
return
elseif b.subFlag==8 then
if a._copyChapterDto.firstDialogId then
g.guideManager:nextStep(a.guideDto)
else
g.guideManager:jump(b)
end
return
elseif b.subFlag==9 then
c=a.btn_formation
else
return
end
local d,e=c:getPosition()
local f=c:getSize()
local h=nil
if b.subFlag==1 then
h=c:getParent():convertToWorldSpace(ccp(d+f.width/2,e-f.height/2))
else
h=c:getParent():convertToWorldSpace(ccp(d,e))
end
h=g.util:adapterPosition(h,false)
if b.isLock then
g.guideUIManager:lockScreen(h,f.width/2,f.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(h,f.width/2,f.height/2)
end
end
g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)
end
function playTheSameTime(a)
local b=TouchGroup:create()
local c=a:createLayer1()
a.lay_bg=CCLayerColor:create(ccc4(0,0,0,1*255),g.config.designSize.width+500,g.config.designSize.height+1500)
a.lay_bg:setPosition(ccp(-100,-500))
a.lay_bg:setAnchorPoint(ccp(0,0))
a.lay_bg:setColor(ccc3(0,0,0))
c:addNode(a.lay_bg)
b:addWidget(c)
g.layerManager.guideLayer:addChild(b)
b:setTouchPriority(-9999)
local d=a:createLable()
d:setPosition(ccp(250,350))
d:setAnchorPoint(ccp(0,0))
c:addChild(d)
local function e()
end
a._lbl_dingwei_des=LabelTyperDecorate:new()
a._lbl_dingwei_des:regLabel(d,e,3)
a._lbl_dingwei_des:setText(lang("the_same_time"))
UIEffectUtil:delayDoCallback(c,20,function()
g.guideManager:nextStep(a.guideDto)
copyProxy:fightById(100101,nil,true,true)
end)
UIEffectUtil:delayDoCallback(c,80,function()
c:removeFromParentAndCleanup(true)
b:removeFromParentAndCleanup(true)
end)
end
_B(_M,"createLayer1",5378)
function createLable(a,b)
local c=Label:create()
c:setFontSize(40)
c:setColor(ccc3(0xff,0xff,0xff))
c:setAnchorPoint(CCPoint(0.5,.5))
c:setTextHorizontalAlignment(2)
c:setPosition(ccp(0,0))
return c
end
function guideClear(a)a.guideDto=nil end end)
_R("game/modules/copy/copyPanel/CopyPanelBtnAdapter",function(...) module(...,seeall("lib.Class"),_PS)
CopyConsts=_RM"copy.CopyConsts"
ActGrowUpCopyBtn=_RM"activity.actGrowUp.ActGrowUpCopyBtn"
SteryShopOpenBtn=_RM"shop.steryShop.steryOpen.SteryShopOpenBtn"
copyProxy=_RM("copy.CopyProxy"):ins()
POS_CONST={
x=1189,
y=51,
diff=110,
}
function regLayout(a,b)
a._panel=b
a._bossBgImg=a._panel:getUIByName("Image_bossBg")
a._panjunBgImg=a._panel:getUIByName("Image_panjunBg")
a._jiaofeiBgImg=a._panel:getUIByName("Image_jiaofeiBg")
a._jiaofeiImg=a._panel:getUIByName("Image_jiaofei")
a._panjunPnl=a._panel:getUIByName("Panel_panjun")
a._panjunLab=a._panel:getUIByName("Label_panjun")
a._jiaofeiLab=a._panel:getUIByName("Label_jiaofei")
a._topPan=a._panel:getUIByName("Panel_top")
g.util.addLabelStroke(a._panel:getUIByName("Label_boss"),ccc3(00,00,00))
g.util.addLabelStroke(a._panjunLab,ccc3(00,00,00))
g.util.addLabelStroke(a._jiaofeiLab,ccc3(00,00,00))
regNotification(g.noteConst.REBEL_MY_REBEL_CHG,a._refreshPanjunImg,a)
regNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,a._refreshBOSSImg,a)
g.mainData.userdata:bindSetter("energy",a._refreshJiaofeiImg,a)
a:_initActGrowUpBtn()
a:_initSteryShopBtn()
end
function _initSteryShopBtn(a)
a._steryShopBtn=SteryShopOpenBtn:new(function()a:_positionJumpIcon()end)
a._topPan:addChild(a._steryShopBtn)
end
function _initActGrowUpBtn(a)
a._growUpBtn=ActGrowUpCopyBtn:new(function()a:_positionJumpIcon()end)
a._topPan:addChild(a._growUpBtn)
end
function refreshBtnStaus(a,b)
a._copyChapterDto=b
a._lastBtnX=1080
a:_refreshPanjunImg()
a:_refreshJiaofeiImg()
a:_refreshBOSSImg({data={key=g.menuConst.CAMPAIGN_BOSS}})
a._steryShopBtn:open()
end
function _refreshBOSSImg(a,b)
local c=b.data
if c.key==g.menuConst.CAMPAIGN_BOSS and a._bossBgImg then
local d=g.mainData.userdata.level>=12 and g.mainData.userdata.fiend_close~=true and g.mainData.fiendData:checkRedPointShow()
d=false
a._bossBgImg:setVisible(d)
a._bossBgImg:setPositionX(a._lastBtnX)
if d then
a._lastBtnX=a._lastBtnX-110
end
a:_positionJumpIcon()
end
end
function _refreshJiaofeiImg(a)
if a._jiaofeiBgImg then
if g.mainData.userdata.energy>=10 and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_30)then
a._jiaofeiBgImg:setVisible(true)
a._jiaofeiBgImg:setPositionX(a._lastBtnX)
a._lastBtnX=a._lastBtnX-110
local b=g.mainData.discoverData:getFarestChapterInfo()
local c=g.databaseManager.discoverChooseReader:getChooseDisoverByID(b.id)
a._jiaofeiLab:setText(c.name)
a._jiaofeiImg:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,c.chapter_icon))
else
a._jiaofeiBgImg:setVisible(false)
end
a:_positionJumpIcon()
end
end
function _refreshPanjunImg(a)
local b=function(...)
local b=g.mainData.rebelData:getSelfRebelInfo()
if a._panjunBgImg then
if b.htid then
a._panjunBgImg:setVisible(true)
a._lastBtnX=a._lastBtnX-110
if a._panjunIcon then
a._panjunIcon:removeFromParentAndCleanup(true)
a._panjunIcon=nil
end
a._panjunIcon=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b.htid,1,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_NONE)
a._panjunIcon:setBgVisible(false)
a._panjunIcon:setAnchorPoint(ccp(0.5,0.5))
a._panjunPnl:addChild(a._panjunIcon)
a._panjunLab:setText(b.name)
a._panjunLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
else
a._panjunBgImg:setVisible(false)
end
end
a:_positionJumpIcon()
end
g.bindableDataChecker:checkDataAvialable(function()b()end,{g.mainData.rebelData})
end
_B(_M,"_positionJumpIcon",8309,"_flyToFixPos",5967,"dispose",5551) end)
_R("game/modules/copy/copyPanel/CopyPointBoxItem",function(...) module(...,_SU"BaseUI",_PS)
proxy=_RM("copy.CopyProxy"):ins()
CopyNote=_RC"CopyNote"
_B(_M,"ctor",6795,"_initBoxArmature",7361,"_createEvents",2602,"_createTabSound",1922)
function _boxHandler(a)
g.guideManager:nextStep(a._guideDto)
g.moduleManager.open(g.panelNameConst.copyPointBoxRewardPanel,{copyId=a._copyId,cb=function()a:_refreshLayout()end})
end
function _refreshLayout(a)
a._boxArmaturePanel:setVisible(false)
a._boxBtn:setVisible(true)
a._shadowImg:setVisible(true)
if proxy:getCopyPointBoxRewardIsGot(a._copyId)then
g.guideManager:register(a)
a._boxBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_open"))
a:_clearArmatureByIndex(1)
else
if proxy:getCopyStarNum(a._copyId)>0 then
a._boxArmaturePanel:setVisible(true)
a._boxBtn:setVisible(false)
a._shadowImg:setVisible(false)
g.guideManager:register(a)
else
a._boxBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_close"))
a:_clearArmatureByIndex(1)
end
end
end
_B(_M,"_clearArmatureByIndex",4800)
function setData(a,b)a._copyId=b a:_refreshLayout()end
_B(_M,"createInstance",239,"dispose",1412)
function getGuideName(a)return"CopyPointBoxItem_"..a._copyId end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
if proxy:getCopyPointBoxRewardIsGot(a._copyId)then
g.guideManager:jump(a._guideDto)
return
end
sendNotification(CopyNote.COPY_LOCK_ROAD_MOVE,{isPointBox=true,copyId=a._copyId})
g.guideUIManager:lockScreen(ccp(0,0),0,0)
g.guideUIManager:setBlack(ccp(0,0),0,0)
local c=CCDelayTime:create(1/60)
local d=CCCallFunc:create(function()
a:stopAction(a._guideAction)
local c=a._boxBtn
local d,e=c:getPosition()
local f=c:getContentSize()
local h=c:getParent():convertToWorldSpace(ccp(d,e+f.height/2))
h=g.util:adapterPosition(h,false)
if b.isLock then
g.guideUIManager:lockScreen(h,f.width/2,f.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(h,f.width/2,f.height/2)
else
g.guideUIManager:hideBlack()
end
else
g.guideUIManager:unlockScreen()
end
g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)
end)
a._guideAction=a:runAction(CCSequence:createWithTwoActions(c,d))
end
end
_B(_M,"guideClear",955) end)
_R("game/modules/copy/copyPanel/CopyPointBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DropItemCell=_RM"copy.common.DropItemCell"
proxy=_RM("copy.CopyProxy"):ins()
_B(_M,"ctor",5340,"showFinished",634,"_refreshLayout",8051,"_setItemContainerData",7517,"_initItemContainer",2289,"_initLayout",8205,"_createEvents",2611,"_createTabSound",1933)
function _getRewardHandler(a)
g.guideManager:nextStep(a._guideDto)
proxy:getCopyPointBoxReward(a._dto.id,function()
a:_refreshLayout()
if a._gotRewardCb then a._gotRewardCb()end
a:close()
end)
end
_B(_M,"addNoter",2,"removeNoter",2,"clear",635,"getName",389)
function getGuideName(a)return"CopyPointBoxRewardPanel"end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local c=a._getRewardBtn
local d,e=c:getPosition()
local f=c:getSize()
local h=c:getParent():convertToWorldSpace(ccp(d,e))
h=g.util:adapterPosition(h,false)
if b.isLock then
g.guideUIManager:lockScreen(h,f.width/2,f.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(h,f.width/2,f.height/2)
end
end
g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)
end
end
_B(_M,"guideClear",108) end)
_R("game/modules/copy/copyPanel/CopyPointBoxesSprite",function(...) module(...,_SU"BaseUI",_PS)
CopyPointBoxItem=_RM"copy.copyPanel.CopyPointBoxItem"
_proxy=_RM("copy.CopyProxy"):ins()
_boxContainer=nil
_B(_M,"ctor",1864,"setBgHeightGap",563)
function resetData(a,b)
a:_clearAllBox()
a._chapterId=b
a._boxes={}
local c=_proxy:getAllBoxByChapter(a._chapterId)
local d=#c
local e=0
local f=0
for h=1,d do
local i=CopyPointBoxItem:new()
i:setData(c[h])
a._boxContainer:addChild(i)
local j=g.databaseManager.copyReader:getCopyInfoById(c[h])
local k=j.boxPos
local l=k[2]+a._posYGap
if not k[1]then Logger.showFatal("没有设置宝箱的坐标，找@何歆。ID是："..c[h])end
if k[1]>e then e=k[1]end
if l>f then f=l end
i:setPosition(ccp(k[1],l))
table.insert(a._boxes,i)
end
a._maxSize={e,f}
end
_B(_M,"getMaxSize",61,"_clearAllBox",4980)
function dispose(a)a:_clearAllBox()end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copyPanel/CopyPointItem",function(...) module(...,_SU"BaseUI",_PS)
proxy=_RM("copy.CopyProxy"):ins()
CopyNote=_RC"CopyNote"
enDialogProxy=_RM("dialog.EnDialogProxy"):ins()
CopyProxy=_RM"copy.CopyProxy"
CopyDialog=_RM"copy.common.CopyDialog"
UIEffectUtil=_RU"UIEffectUtil"
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"
_jsonUI=nil
_nameLbl=nil
_copyId=nil
function addNoter(a)
regNotification(g.noteConst.NOTE_GUIDE_MAINGUIDE_BREAKOUT,a.updateGuide,a)
regNotification(g.noteConst.NOTE_GUIDE_ONCEGUIDE_BREAKOUT,a.updateGuide,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_GUIDE_MAINGUIDE_BREAKOUT,a)
removeNotification(g.noteConst.NOTE_GUIDE_ONCEGUIDE_BREAKOUT,a)
end
function ctor(a,...)
super.ctor(a,...)
a._jsonUI=nil
a._copyId=nil
a._proxy=a.CopyProxy:ins()
g.assetManager:loadRes("common/fubenrenchuxianTX")
a:_initLayout()
a:addNoter()
end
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
if a._dto.levelLimit>g.mainData.userdata.level then
g.alertSuspend:showAlert(string.format(lang("shen_60"),a._dto.levelLimit))
return
end
a:_runHeadNormalAction()
a:_backupFragmentPos()
if a._proxy:isFirstFight(a._copyId)and a._dto.dialogPrefight then
if not a._proxy:checkFightByIdCondition(a._copyId)then return end
local function d()
a._proxy:fightById(a._copyId,nil,true,true)
end
enDialogProxy:showDialog(a._dto.dialogPrefight,d)
else
g.moduleManager.open(g.panelNameConst.copyInfo,{copyId=a._copyId})
end
if a._guideDto then
g.guideManager:nextStep(a._guideDto)
end
elseif c==TOUCH_EVENT_CANCELED then
a:_runHeadNormalAction()
end
end)
end
function showLinkGuideHand(a)
local b=a._headImg:getSize()
local c=GuideFrameHandUI:new()
c:setPosition(ccp(-70,b.height/2))
c:setRadius(b.width,b.height)
local d=g.databaseManager.pictureOffsetReader:getPictureInfoById(a._dto.icon)
local e=d.scaleX
local f=d.scaleY
c:setScaleX(1/e)
c:setScaleY(1/f)
a._headImg:addChild(c)
a.linkGuideHand=c
end
_B(_M,"_runHeadClickAction",5921,"_runHeadNormalAction",5920,"_createSwordArmature",3994,"_refreshHead",7973)
function _headImageRunAction(a)
local b=a.proxy:getCopyStarNum(a._copyId)
if(b==0)then
local c,d=a._headImg:getPosition()
local e=function()
a:_runHeadNormalAction()
a:_addSwordArmature()
a:_showCopyDialog()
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
a:updateGuide()
else
a:_runHeadNormalAction()
a:_showNodes(true)
end
end
function updateGuide(a)
UIEffectUtil:delayDoCallback(a,0.3*60,function()
Logger.showInfo("updateGuide--%s,%s,%s",a._dto.chapterId,g.databaseManager.currentConfigReader:getCopyGuideLead(),g.guideManager:getMainGuideRunningState())
Logger.showInfo("self:inFadeGuide() --%s,%s",a:inFadeGuide(),g.guideUIManager:isHasHand())
if(a._dto.chapterId<=g.databaseManager.currentConfigReader:getCopyGuideLead()and
g.guideManager:getMainGuideRunningState()~=true and a._copyId~=100101
and a.proxy:getCopyStarNum(a._copyId)==0
and g.guideManager:getOnceGuideRunningState()~=true)or a:inFadeGuide()==false
then
local b=a._headImg:getContentSize()
a:showGuideFrame(a._headImg,b.width,b.height)
else
a:hideHand()
end
end)
end
function inFadeGuide(a)
if a.proxy:getCopyStarNum(a._copyId)==0 and g.guideManager:getCurStepName()~="DialogPanel"and
g.guideManager:getCurStepName()~="CopyChapterFirstInPanel"and
g.guideUIManager:isHasHand()==false then
if a._copyId==100202 then
return false
end
end
return true
end
_B(_M,"_addSwordArmature",3206)
function _showCopyDialog(a)
if a._dto.copyDialogStr then
if not a._copyDialog then
a._copyDialog=a.CopyDialog:new()
a._copyDialog:setDialogStr(a._dto.copyDialogStr)
a:addChild(a._copyDialog)
a._copyDialog:setPosition(ccp(50,120))
local b=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a._dto.chapterId)
if a._copyId==b.copyIds[#b.copyIds]then
a._copyDialog:setFlip()
a._copyDialog:setPosition(ccp(-275,120))
end
end
else
a:_clearCopyDialog()
end
end
_B(_M,"_showNodes",3226)
function setData(a,b)
a:_showNodes(false)
a._copyId=b
a._dto=g.databaseManager.copyReader:getCopyInfoById(b)
a:_initFragmantLayout()
a._nameLbl:setText(a._dto.name)
a._headHeight=0
a._headScale=1
if a._dto.icon and a._dto.icon~=""then a:_refreshHead()end
a:_refreshStarLbl()
g.guideManager:register(a)
if a._dto.stronghType==3 then
a._nameLbl:setColor(ccc3(0xD7,0x38,0xEE))
elseif a._dto.stronghType==2 then
a._nameLbl:setColor(ccc3(0x25,0xa5,0xEF))
else
a._nameLbl:setColor(ccc3(0xFF,0xFC,0xED))
end
local c=a._headHeight+a._headImg:getPositionY()+30
a._nameLbl:setPositionY(c)
a._starPanel:setPositionY(c+15)
a._swordPanel:setPositionY(a._nameLbl:getPositionY()+80)
a:_headImageRunAction()
end
function _headImgAddModel(a)
local b={}
b.type=g.modelConst.MT_USERSPRITE
if a._copyId==100101 then
b.motion_id="xuchu"
elseif a._copyId==100102 then
b.motion_id="luxun"
elseif a._copyId==100103 then
b.motion_id="diaochan"
elseif a._copyId==100104 then
b.motion_id="nvshanzei"
elseif a._copyId==100105 then
b.motion_id="caocao"
else
b.motion_id="xiaoqiao"
end
local c=g.actionDisplayManager:getActionSprite(b)
a._headImg:addNode(c)
end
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
local g=a.proxy:getCopyStarNum(a._copyId)
local h=1
while h<=g do
a["_star"..h]:setVisible(true)
h=h+1
end
if g==0 then
else
a:_clearSwordArmature()
a:_clearCopyDialog()
end
end
_B(_M,"_clearCopyDialog",3187,"_clearSwordArmature",3317,"createInstance",239)
function dispose(a)
a:_clearFragmentRes()
g.assetManager:removeRes("common/fubenrenchuxianTX")
g.guideManager:unregister(a)
a:_clearCopyDialog()
a:_clearSwordArmature()
a._headImg:stopAllActions()
a._jsonUI=nil
a:removeNoter()
super.dispose(a)
end
function showGuideFrame(a,b,c,d)
if a._guideFrameHandUI~=nil then
a._guideFrameHandUI:hideHand(true)
a._guideFrameHandUI:hideArmature(true)
return
end
local e=b:getSize()
a._guideFrameHandUI=GuideFrameHandUI:new()
a._guideFrameHandUI:setPosition(ccp(0,e.height/2))
a._guideFrameHandUI:setRadius(c,d)
local f=g.databaseManager.pictureOffsetReader:getPictureInfoById(a._dto.icon)
local h=f.scaleX
local i=f.scaleY
a._guideFrameHandUI:setScaleX(1/h)
a._guideFrameHandUI:setScaleY(1/i)
b:addChild(a._guideFrameHandUI)
end
_B(_M,"hideHand",2729)
function getGuideName(a)return"CopyPointItem_"..a._copyId end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
if not a._proxy:isFirstFight(a._copyId)then
g.guideManager:jump(a._guideDto)
return
end
local c=g.databaseManager.pictureOffsetReader:getPictureInfoById(a._dto.icon)
local d=c.scaleX
local e=c.scaleY
g.guideUIManager:lockScreen(ccp(0,0),0,0)
g.guideUIManager:setBlack(ccp(0,0),0,0)
local f=CCDelayTime:create(0.6)
local h=CCCallFunc:create(function()
a:stopAction(a._guideAction)
sendNotification(CopyNote.COPY_LOCK_ROAD_MOVE)
local c=a._headImg
local f,h=c:getPosition()
local i=c:getContentSize()
local j=c:getParent():convertToWorldSpace(ccp(f,h+50))
j=g.util:adapterPosition(j,false)
if b.isLock then
g.guideUIManager:lockScreen(j,i.width/2*d,i.height/2*e)
if b.isBlackBg then
g.guideUIManager:setBlack(j,i.width/2*d,i.height/2*e)
else
g.guideUIManager:hideBlack()
end
else
g.guideUIManager:unlockScreen()
end
g.guideUIManager:showGuideFrame(j,i.width/2*d,i.height/2*e)
end)
a._guideAction=a:runAction(CCSequence:createWithTwoActions(f,h))
elseif b.subFlag==3 then
if not a._proxy:isFirstFight(a._copyId)then
g.guideManager:jump(a._guideDto)
return
end
end
end
_B(_M,"guideClear",955)
function _initFragmantLayout(a)
a:_clearFragmentRes()
local b=a._dto.fightEndFragmentMotionInfo
if not b or#b<2 then return end
local c=a.proxy:getCopyStarNum(a._copyId)
if c>0 then return end
a._fragmentLayout=Layout:create()
a:addChild(a._fragmentLayout)
a._fragmentLayout:setPosition(ccp(115,95))
a._fragmentLayout:setScale(0.7)
local d=ImageView:create()
d:setAnchorPoint(ccp(0.5,0.5))
a._fragmentLayout:addChild(d)
d:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b[2]))
a._fragmentResMap={}
for e=3,#b do
local f=b[e]
local h=f[1]
local i=string.format("astrolabe/%s",h)
a._fragmentResMap[#a._fragmentResMap+1]=i
g.assetManager:loadRes(i)
local j=CCArmature:create(h)
local k=j:getAnimation()
k:play(h)
local l=f[2]
if l>1 then l=l+1 end
a._fragmentLayout:addNode(j,l)
end
end
function _backupFragmentPos(a)
if a._fragmentLayout then
a.proxy:backupFragmentPos(a._fragmentLayout:convertToWorldSpace(ccp(0,0)))
end
end
_B(_M,"_clearFragmentRes",5793) end)
_R("game/modules/copy/copyPanel/CopyRoadSprite",function(...) module(...,_SU"BaseUI",_PS)
CopyPointItem=_RM"copy.copyPanel.CopyPointItem"
CopyProxy=_RM"copy.CopyProxy"
_proxy=nil
_points=nil
_pointContainer=nil
_chapterId=nil
_maxSize=nil
COPY_SWORD_ARMATURE_URL="copy/fubenjian"
function ctor(a,...)
super.ctor(a,...)
a._proxy=a.CopyProxy:ins()
a._points=nil
a._chapterId=nil
a._maxSize={0,0}
a._sceneArmatureContainer=Layout:create()
a:addChild(a._sceneArmatureContainer)
a._pointContainer=Layout:create()
a:addChild(a._pointContainer)
g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)
end
function _clearSceneArmature(a)
if a._sceneArmatureContainer and a._sceneArmatureContainer:getParent()then
a._sceneArmatureContainer:removeAllNodes()
end
if a._armatureNames then
for b,c in pairs(a._armatureNames)do
g.assetManager:removeRes(string.format("sceneEffect/%s",b))
end
end
a._armatureNames={}
end
_B(_M,"_loadSceneArmature",6715,"showLinkGuideHand",5175)
function reloadSceneArmature(a)
local b=a._chapterId
local c=g.databaseManager.copyChapterReader:getCopyChapterInfoById(b)
local d=c.sceneEffect
if c.hasTransferEffect==1 and(not a._proxy:checkHasOpenedByChapterId(b))then
d=c.beforeTransferEffects
end
if#d%3~=0 then
Logger.showFatal(string.format("副本章节的effect或trans_backEffect填写不正确，数组长度应该是3的倍数，章节ID为:%d",a._chapterId))
return
end
if a._lastEffects~=d then
a._lastEffects=d
a:_clearSceneArmature()
local e=1
local f=#d
while f>e do
a:_loadSceneArmature(d[e],d[e+1],d[e+2])
e=e+3
end
end
end
_B(_M,"setBgHeightGap",563)
function refreshData(a,b)
a:_clearAllPoints()
a._chapterId=b
local c=g.databaseManager.copyChapterReader:getCopyChapterInfoById(b)
a:reloadSceneArmature()
a._points={}
local d=a._proxy:getCopyIDs(a._chapterId)
local e=#d
local f=0
local h=0
a._hasMotionShowItem=false
for i=1,e do
local j=a.CopyPointItem:new()
a._pointContainer:addChild(j)
local k=g.databaseManager.copyReader:getCopyInfoById(d[i])
local l=k.pos
local m=l[2]+a._posYGap
if l[1]>f then f=l[1]end
if m>h then h=m end
j:setPosition(ccp(l[1],m))
j:setData(d[i])
table.insert(a._points,j)
if a._proxy:checkIsNeedOpenMotionById(d[i])==true then
a._hasMotionShowItem=true
end
end
a._maxSize={f,h}
end
_B(_M,"getMaxSize",61,"changeHasMotionShowItem",109,"checkHasMotionItem",51)
function _motion2ShowItem(a,b)
local c=b:getPositionX()
local d=b:getPositionY()
b:setPosition(ccp(c,704))
local e=CCMoveTo:create(0.3,ccp(c,d))
local f=CCEaseIn:create(e,10)
local g=CCCallFunc:create(function()
a._proxy:clearNewCanFightCopyId()
a._hasMotionShowItem=false
end)
b:runAction(CCSequence:createWithTwoActions(f,g))
end
_B(_M,"_clearAllPoints",4982,"createInstance",239)
function dispose(a)
a:_clearSceneArmature()
g.assetManager:removeRes(COPY_SWORD_ARMATURE_URL)
a:_clearAllPoints()
a._chapterId=nil
a._pointContainer=nil
super.dispose(a)
end end)
_R("game/modules/copy/copyPanel/CopyStarInfo",function()return function(...) module(...,seeall("lib.Class"),_PS)
proxy=_RM("copy.CopyProxy"):ins()
CopyConsts=_RM"copy.CopyConsts"
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
UIEffectUtil=_RU"UIEffectUtil"
local _gotStarNumLbl=nil
local _totalStarNumLbl=nil
local _starNumLbl1=nil
local _starNumLbl2=nil
local _starNumLbl3=nil
local _boxBtn1=nil
local _boxBtn2=nil
local _boxBtn3=nil
local _panel1=nil
local _panel2=nil
local _panel3=nil
local _chapterDto=nil
local _scorePro=nil
_B(_M,"new",544)
function regInfo(a,b)
a._template=b
a._gotStarNumLbl=b:getUIByName("Label_starNow")
a._totalStarNumLbl=b:getUIByName("Label_starTotal")
a._gotStarImg=b:getUIByName("Image_starNow")
a._panel1=b:getUIByName("Panel_star1")
a._panel2=b:getUIByName("Panel_star2")
a._panel3=b:getUIByName("Panel_star3")
a._starNumLbl1=b:getUIByName("Label_star1")
a._starNumLbl2=b:getUIByName("Label_star2")
a._starNumLbl3=b:getUIByName("Label_star3")
a._boxBtn1=b:getUIByName("Button_box1")
a._boxBtn2=b:getUIByName("Button_box2")
a._boxBtn3=b:getUIByName("Button_box3")
a._star1=b:getUIByName("Image_star1")
a._star2=b:getUIByName("Image_star2")
a._star3=b:getUIByName("Image_star3")
a._scorePro=ProgressBarWithUI:new(b:getUIByName("ProgressBar_bar16"))
g.util.addLabelStroke(a._gotStarNumLbl)
g.util.addLabelStroke(a._totalStarNumLbl)
g.util.addLabelStroke(a._starNumLbl1)
g.util.addLabelStroke(a._starNumLbl2)
g.util.addLabelStroke(a._starNumLbl3)
local function c(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_DIANJIBAOXIANG)
end
if c~=TOUCH_EVENT_ENDED then return end
if b==a._boxBtn1 then
a:_getRewardHandler(1)
elseif b==a._boxBtn2 then
a:_getRewardHandler(2)
else
a:_getRewardHandler(3)
end
g.guideManager:nextStep(a._guideDto)
end
a._boxBtn1:addTouchEventListener(c)
a._boxBtn2:addTouchEventListener(c)
a._boxBtn3:addTouchEventListener(c)
regNotification(CopyConsts.COPY_GOT_BOX_REWARD,a.refreshDynamicData,a)
end
_B(_M,"resetData",8434,"_clearArmatureByIndex",6547,"refreshDynamicData",5748,"_getRewardHandler",4806)
function dispose(a)
removeNotification(CopyConsts.COPY_GOT_BOX_REWARD,a)
g.guideManager:unregister(a)
for b=1,3 do
a:_clearArmatureByIndex(b)
end
end
_B(_M,"checkIsGotBoxReward",2998,"regGuide",634)
function getGuideName(a)return"CopyStarInfo"end
function guideProcess(a,b)
a._guideDto=b
local c=a["_boxBtn"..a._guideDto.subFlag]
if a:checkIsGotBoxReward(a._guideDto.subFlag)then
c:stopAllActions()
g.guideManager:jump(a._guideDto)
return
end
g.guideUIManager:lockScreen(ccp(0,0),0,0)
g.guideUIManager:setBlack(ccp(0,0),0,0)
local d=CCDelayTime:create(1/60)
local e=CCCallFunc:create(function()
a:_guideLogic(c)
end)
c:runAction(CCSequence:createWithTwoActions(d,e))
end
function _guideLogic(a,b)
local c,d=b:getPosition()
local e=b:getSize()
local f=b:getParent():convertToWorldSpace(ccp(c,d))
f=g.util:adapterPosition(f,false)
if a._guideDto.isLock then
g.guideUIManager:lockScreen(f,e.width/2,e.height/2)
if a._guideDto.isBlackBg then
g.guideUIManager:setBlack(f,e.width/2,e.height/2)
else
g.guideUIManager:hideBlack()
end
else
g.guideUIManager:unlockScreen()
end
g.guideUIManager:showGuideFrame(f,e.width/2,e.height/2)
end
_B(_M,"guideClear",108) end end,true)
_R("game/modules/copy/copySelectPanel/CopySelectPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
CopyConsts=_RM"copy.CopyConsts"
NormalCopySelectSprite=_RM"copy.copySelectPanel.NormalCopySelectSprite"
DailyCopySelectSprite=_RM"copy.copySelectPanel.DailyCopySelectSprite"
CopyNote=_RC"CopyNote"
_copyProxy=_RM("copy.CopyProxy"):ins()
BarrageProxy=_RM"barrage.BarrageProxy"
_tabButtons=nil
_lastTab=nil
_btn1=nil
_btn2=nil
_btn3=nil
_selectSp=nil
_selectSpContainer=nil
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
function ctor(a,b,c)
g.assetManager:loadRes(LINE_ARMATURE_1)
g.assetManager:loadRes(LINE_ARMATURE_2)
g.assetManager:loadRes(LINE_ARMATURE_3)
g.assetManager:loadRes(LINE_ARMATURE_4)
g.assetManager:loadRes(LINE_ARMATURE_5)
g.assetManager:loadRes(CHAPTER_ARMATURE_1)
g.assetManager:loadRes(CHAPTER_ARMATURE_2)
g.assetManager:loadRes(CHAPTER_ARMATURE_3)
g.assetManager:loadRes(CHAPTER_ARMATURE_4)
g.assetManager:loadRes(CHAPTER_ARMATURE_5)
g.assetManager:loadRes(CHAPTER_ARMATURE_6)
g.assetManager:loadRes(CHAPTER_ARMATURE_7)
g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)
g.assetManager:loadRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_UP_TX))
g.assetManager:loadRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_DOWN_TX))
g.assetManager:loadRes(POINT_ARMATURE)
g.assetManager:addSpriteFrameByName("UI_cuplicate")
a._args=c
a._tabButtons=nil
a._lastTabIndex=nil
a._lastBtn=nil
a._selectSp=nil
a._selectSpContainer=nil
a._barrageProxy=BarrageProxy:ins()
super.ctor(a)
g.mainData.userdata:bindSetter("level",a._levelChange,a)
end
function upToTopLayer(a)
if a._selectSp and a._selectSp.upToTopLayer then
a._selectSp:upToTopLayer()
end
end
function _levelChange(a)
if a._selectSp then
a._selectSp:recheckData()
end
end
function showFinished(a)
_copyProxy:checkDataAvialable(function()
g.mainData.dailyCopyData:checkAllDailyCopyData(function()
a:_initLayout()
a:_jumpToShow()
g.guideManager:register(a)
a:_enterBarrageRoom()
end)
end)
end
function _jumpToShow(a)
a._openChapterInfo=nil
if a._args and a._args.openChapter then
a._openChapterInfo=a._args.openChapter
end
local b=nil
local c=nil
if a._args and a._args.copyKind then
b=a._args.copyKind
if b==a.CopyConsts.COPY_KIND_NORMAL then
c=a._btnNormal
elseif b==a.CopyConsts.COPY_KIND_ELITE then
c=a._btnElite
elseif b==a.CopyConsts.COPY_KIND_DAILY then
c=a._btnDaily
else
Logger.showTrace("CopySelectPanel._copyTabsHandler没有找到的类型"..b)
return
end
else
c=a._btnNormal
b=a.CopyConsts.COPY_KIND_NORMAL
end
a._tabButtons:setDefaultSelect(c)
a:_copyTabsHandler(b)
end
function reOpen(a,b)
a._args=b
g.loadingManager:showDataLoading()
a._copyProxy:checkDataAvialable(function()
g.loadingManager:hideDataLoading()
a:_jumpToShow()
end)
end
function _initLayout(a)
g.stat.sendStat(g.pointConst.POINT_COPYSELECT)
sendNotification(g.noteConst.MAIN_UI_VISIBLE,false)
a._panel=g.baseJsonUI:new("UI_cuplicate_choose")
a:addWidget(a._panel)
a._selectSpContainer=a._panel:getUIByName("Panel_bg")
a.pillCopyBtn=a._panel:getUIByName("Button_pillCopy")
a.pillCopyRedP=a._panel:getUIByName("Image_redPoint")
a.darkGoldCopyBtn=a._panel:getUIByName("Button_darkGoldCopy")
a.darkGoldCopyRedP=a._panel:getUIByName("Image_darkGoldCopyRedP")
a.jointSkillCopyBtn=a._panel:getUIByName("Button_jointSkillCopy")
a.jointSkillCopyRedP=a._panel:getUIByName("Image_jointSkillCopyRP")
a.Button_statueCopy=a._panel:getUIByName("Button_statueCopy")
a.Image_statueCopyRedP=a._panel:getUIByName("Image_statueCopyRedP")
a._btnElite=a._panel:getUIByName("Button_elite")
a._btnNormal=a._panel:getUIByName("Button_normal")
a._btnDaily=a._panel:getUIByName("Button_daily")
a._btnBack=a._panel:getUIByName("Button_back")
a._btnRelax=a._panel:getUIByName("Button_relax")
a._titleImg=a._panel:getUIByName("Image_titleWord")
a._fresherRewardBgImg=a._panel:getUIByName("Image_boxBg")
a._boxBtn=a._panel:getUIByName("Button_box")
a._jinduLab=a._panel:getUIByName("Label_jindu")
a._jinduProg=a._panel:getUIByName("ProgressBar_jindu")
local b=a._panel:getUIByName("Image_titleWord")
local c,d=b:getPosition()
b:setPosition(ccp(c+30,d))
a:addFresherRewardTX()
a._tabButtons=TabButtonList:new()
local e={}
e[a._btnElite]=function()a:_copyTabsHandler(CopyConsts.COPY_KIND_ELITE)end
e[a._btnNormal]=function()a:_copyTabsHandler(CopyConsts.COPY_KIND_NORMAL)end
e[a._btnDaily]=function()a:_copyTabsHandler(CopyConsts.COPY_KIND_DAILY)end
a._tabButtons:setButtons(e)
a._tabButtons:setAllDefaultSound(g.soundConst.SOUND_UI_NORMAL_CLICK)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createSoundTab())
if not hasNotification(CopyConsts.COPY_PROCESS_CHANGE,a)then
regNotification(CopyConsts.COPY_PROCESS_CHANGE,a.addData2RewardImg,a)
end
if not hasNotification(CopyConsts.COPY_GET_FRESHER_REWARD,a)then
regNotification(CopyConsts.COPY_GET_FRESHER_REWARD,a.addData2RewardImg,a)
end
if not hasNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,a)then
regNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,a._resetRedPointDaily,a)
end
a:addNoter()
a:_initRedPoint()
a:_resetRedPoint()
a:panelReady()
end
function _copyTabsHandler(a,b)
local c=true
if b~=a._lastTabIndex then
c=false
a:refreshPillCopyEntry(b)
a:refreshDarkGoldCopyEntry(b)
a:refreshJointSkillCopyEntry(b)
a:refreshStatueCopyEntry(b)
if b==CopyConsts.COPY_KIND_NORMAL then
a._lastBtn=a._btnNormal
a:_initNormalSelectSp({type=CopyConsts.COPY_TYPE_1})
a._titleImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_title_putongfuben"))
a._fresherRewardBgImg:setVisible(true)
a:addData2RewardImg()
elseif b==CopyConsts.COPY_KIND_ELITE then
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_21,true)then
if a._lastBtn==nil then
a._lastBtn=a._btnNormal
a:_copyTabsHandler(CopyConsts.COPY_KIND_NORMAL)
end
a._tabButtons:setDefaultSelect(a._lastBtn)
return
else
a:_initNormalSelectSp({type=CopyConsts.COPY_TYPE_2})
a._lastBtn=a._btnElite
a._titleImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_title_jingyingfuben"))
end
a._fresherRewardBgImg:setVisible(false)
elseif b==CopyConsts.COPY_KIND_DAILY then
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_27,true)then
if a._lastBtn==nil then
a._lastBtn=a._btnNormal
a:_copyTabsHandler(CopyConsts.COPY_KIND_NORMAL)
end
a._tabButtons:setDefaultSelect(a._lastBtn)
return
else
a:_initDailySelectSp()
a._lastBtn=a._btnDaily
a._titleImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_title_richangfuben"))
end
a._fresherRewardBgImg:setVisible(false)
else
Logger.showTrace("CopySelectPanel._copyTabsHandler没有找到的类型"..b)
return
end
a._lastTabIndex=b
end
local d=function()
sendNotification(g.noteConst.NOTE_ENTER_COPY_SELECT_ARM)
end
if a._openChapterInfo then
local e=a._openChapterInfo
a._openChapterInfo=nil
a._normalSp:runOpenChapterMotion(e,d)
else
if c then
d()
else
g.moduleManager.open(g.panelNameConst.copyEnterPanel,{kind=a._lastTabIndex,cb=d})
end
end
end
function refreshPillCopyEntry(a,b)
if b==CopyConsts.COPY_KIND_NORMAL or b==CopyConsts.COPY_KIND_ELITE then
local c=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_126).require_lv
if g.mainData.userdata.level>=c-5 then
a.pillCopyBtn:setVisible(true)
else
a.pillCopyBtn:setVisible(false)
end
elseif b==CopyConsts.COPY_KIND_DAILY then
a.pillCopyBtn:setVisible(false)
end
end
function refreshDarkGoldCopyEntry(a,b)
if b==CopyConsts.COPY_KIND_NORMAL or b==CopyConsts.COPY_KIND_ELITE then
local c=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_136).require_lv
if g.mainData.userdata.level>=c-5 then
a.darkGoldCopyBtn:setVisible(true)
else
a.darkGoldCopyBtn:setVisible(false)
end
elseif b==CopyConsts.COPY_KIND_DAILY then
a.darkGoldCopyBtn:setVisible(false)
end
end
function refreshStatueCopyEntry(a,b)
if b==CopyConsts.COPY_KIND_NORMAL or b==CopyConsts.COPY_KIND_ELITE then
local c=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_154).require_lv
if g.mainData.userdata.level>=c-5 then
a.Button_statueCopy:setVisible(true)
else
a.Button_statueCopy:setVisible(false)
end
elseif b==CopyConsts.COPY_KIND_DAILY then
a.Button_statueCopy:setVisible(false)
end
end
function refreshPillCopyRedP(a)
a.pillCopyRedP:setVisible(g.mainData.pillCopyData:getShowRed())
end
function refreshDarkGoldCopyRedP(a)
a.darkGoldCopyRedP:setVisible(g.mainData.darkGoldCopyData:getShowRed())
end
function refreshJointSkillCopyEntry(a,b)
if b==CopyConsts.COPY_KIND_NORMAL or b==CopyConsts.COPY_KIND_ELITE then
local c=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_130).require_lv
if g.mainData.userdata.level>=c-5 then
a.jointSkillCopyBtn:setVisible(true)
else
a.jointSkillCopyBtn:setVisible(false)
end
elseif b==CopyConsts.COPY_KIND_DAILY then
a.jointSkillCopyBtn:setVisible(false)
end
end
function refreshJointSkillCopyRedP(a)
a.jointSkillCopyRedP:setVisible(g.mainData.jointSkillCopyData:getShowRed())
end
function refreshStatueCopyRedP(a)
a.Image_statueCopyRedP:setVisible(g.mainData.statueCopyData:getShowRed())
end
function _initRedPoint(a)
a._redPointDaily=a:_creatRedPoint(a._btnDaily)
a._redPointNormal=a:_creatRedPoint(a._btnNormal)
a._redPointElite=a:_creatRedPoint(a._btnElite)
end
_B(_M,"_creatRedPoint",5973)
function _resetRedPoint(a)
a:_resetRedPointDaily()
a:_resetRedPointNormal()
a:_resetRedPointElite()
a:refreshPillCopyRedP()
a:refreshDarkGoldCopyRedP()
a:refreshJointSkillCopyRedP()
a:refreshStatueCopyRedP()
end
function _resetRedPointNormal(a)
a._redPointNormal:setVisible(_copyProxy:checkCopyHaveBox(CopyConsts.COPY_TYPE_1))
end
function _resetRedPointElite(a)
a._redPointElite:setVisible(_copyProxy:checkCopyHaveBox(CopyConsts.COPY_TYPE_2))
end
function _initNormalSelectSp(a,b)
if not a._normalSp then
a._normalSp=a.NormalCopySelectSprite:new()
a._selectSpContainer:addChild(a._normalSp)
end
a._normalSp:setData(b)
a:_changeSelectSp(a._normalSp)
end
function _resetRedPointDaily(a)
if a._redPointDaily then
a._redPointDaily:setVisible(g.mainData.dailyCopyData:hasDailyCopyRedPoint())
end
end
function _changeSelectSp(a,b)
if a._selectSp then
a._selectSp:setVisible(false)
a._selectSp:setPositionY(2000)
end
a._selectSp=b
a._selectSp:setVisible(true)
a._selectSp:setPositionY(0)
end
function _initDailySelectSp(a)
if not a._dailySp then
a._dailySp=a.DailyCopySelectSprite:new({priority=a:getTouchPriority()-1})
a._selectSpContainer:addChild(a._dailySp)
end
a._dailySp:setData()
a:_changeSelectSp(a._dailySp)
end
function _clearSp(a)
if a._normalSp then
a._normalSp:dispose()
if a._normalSp:getParent()then
a._normalSp:removeFromParentAndCleanup(true)
end
a._normalSp=nil
end
if a._dailySp then
a._dailySp:dispose()
if a._dailySp:getParent()then
a._dailySp:removeFromParentAndCleanup(true)
end
a._dailySp=nil
end
end
function _createSoundTab(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_relax"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_boxBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_danmu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_pillCopy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_darkGoldCopy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_jointSkillCopy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_statueCopy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_statueCopy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _createEventTab(a)
local b={}
b["Button_back"]=function()
if a._guideDto then
g.guideManager:nextStep(a._guideDto)
end
a:close()
end
b["Button_relax"]=function()
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_200,true)then
g.moduleManager.open(g.panelNameConst.enterViewMainPanel)
end
end
b["Image_boxBg"]=function(...)
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_62,true)then
g.moduleManager.open(g.panelNameConst.copyFresherRewardPanel)
end
end
b["Button_danmu"]=function()g.moduleManager.open(g.panelNameConst.barragePanel)end
b["Button_pillCopy"]=
function()
g.linkTargetManager:linkById(175)
end
b["Button_darkGoldCopy"]=
function()
g.linkTargetManager:linkById(188)
end
b["Button_jointSkillCopy"]=
function()
g.linkTargetManager:linkById(181)
end
b["Button_statueCopy"]=
function()
g.linkTargetManager:linkById(201)
end
return b
end
function getName(a)return g.panelNameConst.copySelectPanel end
function backPanel(a)
super.backPanel(a)
if a._selectSp then
a._selectSp:recheckData()
a:refreshPillCopyRedP()
a:refreshDarkGoldCopyRedP()
a:refreshJointSkillCopyRedP()
a:refreshStatueCopyRedP()
end
end
function hidePanel(a)
if a._lastTabIndex==CopyConsts.COPY_KIND_DAILY and a._selectSp then
a._selectSp:hide()
end
super.hidePanel(a)
end
function clear(a)
a:_leaveBarrageRoom()
g.mainData.userdata:unbindSetter("level",a)
sendNotification(g.noteConst.MAIN_UI_VISIBLE,true)
g.assetManager:removeRes(LINE_ARMATURE_1)
g.assetManager:removeRes(LINE_ARMATURE_2)
g.assetManager:removeRes(LINE_ARMATURE_3)
g.assetManager:removeRes(LINE_ARMATURE_4)
g.assetManager:removeRes(LINE_ARMATURE_5)
g.assetManager:removeRes(CHAPTER_ARMATURE_1)
g.assetManager:removeRes(CHAPTER_ARMATURE_2)
g.assetManager:removeRes(CHAPTER_ARMATURE_3)
g.assetManager:removeRes(CHAPTER_ARMATURE_4)
g.assetManager:removeRes(CHAPTER_ARMATURE_5)
g.assetManager:removeRes(CHAPTER_ARMATURE_6)
g.assetManager:removeRes(CHAPTER_ARMATURE_7)
g.assetManager:removeRes(COPY_SWORD_ARMATURE_URL)
g.assetManager:removeRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_UP_TX))
g.assetManager:removeRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_DOWN_TX))
g.assetManager:removeRes(POINT_ARMATURE)
g.assetManager:removeSpriteFrameByName("UI_cuplicate")
a:_clearSp()
if hasNotification(CopyConsts.COPY_PROCESS_CHANGE,a)then
removeNotification(CopyConsts.COPY_PROCESS_CHANGE,a)
end
if hasNotification(CopyConsts.COPY_GET_FRESHER_REWARD,a)then
removeNotification(CopyConsts.COPY_GET_FRESHER_REWARD,a)
end
if hasNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,a)then
removeNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,a)
end
a:removeNoter()
g.guideManager:unregister(a)
end
function addNoter(a)
if not hasNotification(g.noteConst.NOTE_COPY_SELECT_MOVE_ENABLE,a)then
regNotification(g.noteConst.NOTE_COPY_SELECT_MOVE_ENABLE,a.setListViewMoveEnable,a)
end
if not hasNotification(CopyNote.COPY_PANEL_CLOSE,a)then
local b=function()a:_resetRedPointNormal()a:_resetRedPointElite()end
regNotification(CopyNote.COPY_PANEL_CLOSE,b,a)
end
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_COPY_SELECT_MOVE_ENABLE,a)then
removeNotification(g.noteConst.NOTE_COPY_SELECT_MOVE_ENABLE,a)
end
if hasNotification(CopyNote.COPY_PANEL_CLOSE,a)then
removeNotification(CopyNote.COPY_PANEL_CLOSE,a)
end
end
function setListViewMoveEnable(a,b)a._selectSp:setMoveEnable(b.data.flag)end
function addData2RewardImg(a)
local b=g.mainData.copyData
local c=b:getPassCopyNum()
local d=b.fresherRewardIndex
local e=g.databaseManager.currentConfigReader:getRowById(1).copy_fresher_reward
if d>#e then
a._fresherRewardBgImg:setVisible(false)
else
nextRewardData=e[d]
local f=e[d]
a._boxBtn:loadTextureNormal(string.format("%sfresherReward/fresherReward_%d.png",g.resPathConst.GameImage,f[3]))
local h,i
i=f[1]
if c>i then
h=i
else
h=c
end
h=h-2
if h<0 then
h=0
end
i=i-2
if h==i then
a.fresherRewardUpArm:setVisible(true)
a.fresherRewardDownArm:setVisible(true)
else
a.fresherRewardUpArm:setVisible(false)
a.fresherRewardDownArm:setVisible(false)
end
a._jinduLab:setText(string.format("%d/%d",h,i))
a._jinduProg:setPercent(h/i*100)
end
end
function addFresherRewardTX(a)
a.fresherRewardUpArm=CCArmature:create(CHAPTER_FRESHER_REWARD_UP_TX)
local b=a.fresherRewardUpArm:getAnimation()
b:play(CHAPTER_FRESHER_REWARD_UP_TX)
a._boxBtn:addNode(a.fresherRewardUpArm)
a.fresherRewardUpArm:setPosition(ccp(70,-10))
a.fresherRewardDownArm=CCArmature:create(CHAPTER_FRESHER_REWARD_DOWN_TX)
local c=a.fresherRewardDownArm:getAnimation()
c:play(CHAPTER_FRESHER_REWARD_DOWN_TX)
a._fresherRewardBgImg:addNode(a.fresherRewardDownArm)
a.fresherRewardDownArm:setPosition(ccp(2,-15))
end
_B(_M,"resetVisibleStatus",1041,"_enterBarrageRoom",3561,"_leaveBarrageRoom",520)
function getGuideName(a)return"copySelectPanel"end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==1 then
local c=a._btnBack
local d,e=c:getPosition()
local f=c:getContentSize()
local h=c:getParent():convertToWorldSpace(ccp(d+f.width/2,e-f.height/2))
h=g.util:adapterPosition(h,false)
if b.isLock then
g.guideUIManager:lockScreen(h,f.width/2,f.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(h,f.width/2,f.height/2)
else
g.guideUIManager:hideBlack()
end
else
g.guideUIManager:unlockScreen()
end
g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)
elseif a._guideDto.subFlag==1001 or a._guideDto.subFlag==1002 then
local i=g.mainData.copyData:checkCopyChapterIsFinished(a._guideDto.subFlag)
if i then
a._normalSp:forceJumpIndex(a._guideDto.subFlag-1000)
end
g.guideManager:nextStep(a._guideDto)
end
end
_B(_M,"guideClear",108) end)
_R("game/modules/copy/copySelectPanel/DailyCopySelectSprite",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
ListItem=_RM"copy.dailyCopy.DailyCopySelectListItem"
BaseRotateList=_RU"rotateList.BaseRotateList"
DailyCopyListItem=_RM"copy.dailyCopy.DailyCopyListItem"
PageNavigator=_RU"PageNavigatorUI"
proxy=_RM("copy.dailyCopy.DailyCopyProxy"):ins()
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
CopyNote=_RC"CopyNote"
DAILY_COPY_OPEN_ARMATURE="copy/richangfuben"
function ctor(a,b)
super.ctor(a,b)
g.assetManager:loadRes(DAILY_COPY_OPEN_ARMATURE)
a._options=b
a.btnTouchTag=false
a._layout=g.baseJsonUI:new("UI_cuplicate_dailyMenu")
a._layout:addEvent(a:createTabEvent())
a:addChild(a._layout)
a:initButtonOneKeySweep()
g.mainData.dailyCopyData:checkAllDailyCopyData(function()
local b=a.proxy:getAllDailyCopyDto()
a.proxy:checkDataAvialable(function()
g.mainData.dailyCopyData:getDataFromServer(b[1].id,a.firstDataCb,a)
end)
end)
end
function createTabEvent(a)
local b={}
b["Button_yijiansaodang"]=function()a:onButtonOneKeySweep()end
return b
end
function initButtonOneKeySweep(a)
a.button_yijiansaodang=a._layout:getUIByName("Button_yijiansaodang")
local b=g.databaseManager.currentConfigReader:getConfig()["dailycopy_oneKeySweep_lv"]
local c,d=b[1],b[2]
if(g.mainData.userdata.level>=c-5)or(g.mainData.userdata.vip>=5)then
a.button_yijiansaodang:setVisible(true)
else
a.button_yijiansaodang:setVisible(false)
end
end
function onButtonOneKeySweep(a)
if a.proxy:checkCanOneKeySweep()then
if not a.btnTouchTag then
a.btnTouchTag=true
a.proxy:sendOneKeySweep(function()a:_resetData()end)
end
end
end
function firstDataCb(a)
a:_initLayout()
a._isDataReady=true
a:_resetData()
a:addNoter()
end
function addNoter(a)
if not hasNotification(a.CopyNote.DAILY_COPY_RED_POINT_CHANGE,a)then
regNotification(a.CopyNote.DAILY_COPY_RED_POINT_CHANGE,a._redPointChange,a)
end
if not hasNotification(a.CopyNote.DAILY_COPY_CHAPTER_SELECTED,a)then
regNotification(a.CopyNote.DAILY_COPY_CHAPTER_SELECTED,a._dailyChapterSelected,a)
end
end
function removeNoter(a)
if hasNotification(a.CopyNote.DAILY_COPY_RED_POINT_CHANGE,a)then
removeNotification(a.CopyNote.DAILY_COPY_RED_POINT_CHANGE,a)
end
if hasNotification(a.CopyNote.DAILY_COPY_CHAPTER_SELECTED,a)then
removeNotification(a.CopyNote.DAILY_COPY_CHAPTER_SELECTED,a)
end
if hasNotification(a.CopyNote.DAILY_COPY_POINT_PASS,a)then
removeNotification(a.CopyNote.DAILY_COPY_POINT_PASS,a)
end
end
function _redPointChange(a,b)
local c=nil
if b.data then
c=b.data.isSweep
end
a:_resetData(true,nil,c)
end
function _initLayout(a)
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a._layout:getUIByName("Button_left_menu"),a._layout:getUIByName("Button_right_menu"),nil,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)
a._chapterAdapter=ListViewWithPageNavigatorAdapter:new()
a._chapterAdapter:regInfo(a._layout:getUIByName("ListView_menu"),a._pageNavigator,5,a.ListItem,125,15)
a._listPanel=a._layout:getUIByName("Panel_list")
a._dailyCopyListItemAdapter=BaseRotateList:new(a._options.priority,{240,125,568,568})
a._listPanel:addChild(a._dailyCopyListItemAdapter)
a._dailyCopyListItemAdapter:regUI(a.DailyCopyListItem,70,400,130)
a._dailyCopyListItemAdapter:setScrollingScale(0.1,1)
a._dailyCopyListItemAdapter:setScrollingReSpeed(10)
a._dailyCopyListItemAdapter:setScrollingMoveMultipleAngle(true)
a._dailyCopyListItemAdapter:setVisibleAngle(65,65,70,70)
a._lb_cur_des=a._layout:getUIByName("Label_now")
a._lb_next_des=a._layout:getUIByName("Label_next")
a._lb_cur_percent=a._layout:getUIByName("Label_now_num")
a._lb_next_percent=a._layout:getUIByName("Label_next_num")
local b=g.mainData.userdata.vip
local c=g.databaseManager.vipReader:getDailyCopyAddPercent(b)
a._lb_cur_percent:setText(string.format("%s%%",c/100))
a._lb_cur_des:setText(string.format(lang("translate_1521"),b))
local d,e=g.databaseManager.vipReader:getNextDailyCopyAddPercent(b)
if d==0 then
a._lb_next_percent:setText("")
a._lb_next_des:setText("")
else
a._lb_next_percent:setText(string.format("%s%%",e/100))
a._lb_next_des:setText(string.format(lang("translate_1522"),d))
end
a._layout:getUIByName("Image_vip_bg"):setVisible(false)
g.util.addLabelStroke(a._lb_cur_percent)
g.util.addLabelStroke(a._lb_next_percent)
end
function hide(a)a._dailyCopyListItemAdapter:setTouchEnabled(false)end
function _dailyChapterSelected(a,b)
if a._lastSelectedIndex==b.data.index then return end
local c=b.data.dto
a._lastSelectedIndex=b.data.index
a._maxOpenNum=nil
a:_selectedData(c)
end
function _copyPointPassed(a,b,c)
a:_clearListItemEntrySoundId()
local d=0
local e=a._selectedDto
for f=1,#e.copyIds do
local g=e.copyIds[f]
if a.proxy:checkDailyCopyPointHasOpen(e.id,g)then
d=d+1
end
end
a._dailyCopyListItemAdapter:setCanScrollMaxIndex(d)
if a._maxOpenNum and a._maxOpenNum>d then
a._dailyCopyListItemAdapter:scorllToIndex(d)
else
if b then
a._dailyCopyListItemAdapter:jumpToIndex(d-1)
a._dailyCopyListItemAdapter:scorllToIndex(d)
if not c then
local h=a._dailyCopyListItemAdapter:getCellByIndex(d)
if h then
a._listItemEntryEffectSoundId=h:playEntryMotion()
end
end
else
a._dailyCopyListItemAdapter:jumpToIndex(d)
end
end
a._maxOpenNum=d
if c then
local i=a._dailyCopyListItemAdapter:getCellByIndex(d)
if i then
i:playOpenMotion()
end
end
end
function _clearListItemEntrySoundId(a)
if a._listItemEntryEffectSoundId then
AudioEngine.stopEffect(a._listItemEntryEffectSoundId)
a._listItemEntryEffectSoundId=nil
end
end
function _selectedData(a,b,c,d)
local e={}
a._selectedDto=b
for f=1,#b.copyIds do
e[f]={dto=b,index=f}
end
a._dailyCopyListItemAdapter:resetData(e)
local g=true
if c then
g=false
end
a:_copyPointPassed(g,d)
end
_B(_M,"_initResourcesUI",3151)
function _resetData(a,b,c,d)
if a._isDataReady and a._needResetData then
local e=a.proxy:getAllDailyCopyDto()
a._chapterAdapter:refreshData(e)
local f=a._lastSelectedIndex or 1
a._chapterAdapter:selectedIndex(f)
a._lastSelectedIndex=f
if not d then
a:_selectedData(e[f],b,c)
end
end
end
function backPanel(a,b)
a:_resetData(not b,b)
a._dailyCopyListItemAdapter:setTouchEnabled(true)
if a._resourcesUI then
a._resourcesUI:backShow()
end
end
function dispose(a)
a:_clearListItemEntrySoundId()
g.assetManager:removeRes(DAILY_COPY_OPEN_ARMATURE)
if a._dailyCopyListItemAdapter then
a._dailyCopyListItemAdapter:dispose()
a._dailyCopyListItemAdapter=nil
end
if a._resourcesUI then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
if a._chapterAdapter then
a._chapterAdapter:dispose()
a._chapterAdapter=nil
end
a:removeNoter()
end
function setData(a,b)a._needResetData=true a:_resetData()end
function recheckData(a)
a.proxy:checkHasNewPass(function(b)
a:backPanel(not b)
end)
end
_B(_M,"createInstance",239) end)
_R("game/modules/copy/copySelectPanel/NormalCopySelectListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
proxy=_RM("copy.CopyProxy"):ins()
CopyConsts=_RM"copy.CopyConsts"
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"
CCP_MAP={ccp(170,182+64),ccp(184,333+64),ccp(187,183+64),ccp(192,297+64),ccp(170,153+64)}
ARMATURE_MAP={}
function addNoter(a)
regNotification(g.noteConst.NOTE_ENTER_COPY_SELECT_ARM,a.registGuide,a)
regNotification(g.noteConst.NOTE_GUIDE_MAINGUIDE_BREAKOUT,a.updateGuide,a)
regNotification(g.noteConst.NOTE_GUIDE_ONCEGUIDE_BREAKOUT,a.updateGuide,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_ENTER_COPY_SELECT_ARM,a)
removeNotification(g.noteConst.NOTE_GUIDE_MAINGUIDE_BREAKOUT,a)
removeNotification(g.noteConst.NOTE_GUIDE_ONCEGUIDE_BREAKOUT,a)
end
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
a:addNoter()
a:_addEvents()
a:_runHasBoxImgMotion()
end
_B(_M,"_removeJiBanItems",3922)
function _updateJiBanLayer(a)
a:_removeJiBanItems()
a._jiban_items={}
local b=a._chapterDto.dropItems
local c=#b
local d=a._jibanItemContainer:getSize()
local e=CCSize(60,60)
local f=0
a._have_jiban=false
local h={}
for i,j in pairs(b)do
if a:_checkItemStatus(j)~=0 then
table.insert(h,j)
end
end
for k,l in pairs(h)do
local m={g.priceTypeConst.ITEM,l,0}
local n=g.priceIconFactory:createIconByTable(m,g.priceTypeConst.TYPE_2,
false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
n:setPosition(ccp(f,0))
a._jibanItemContainer:addChild(n)
local o=a:_checkItemStatus(l)
if o~=0 then
local p=ImageView:create()
p:loadTexture(string.format("gameImage/icon/shop/shop_tips%d.png",o))
p:setPosition(ccp(0,e.height))
n:addChild(p)
a._have_jiban=true
end
table.insert(a._jiban_items,n)
f=f+e.width+20
end
f=f-20
a._jibanItemContainer:setPositionX(-f/2)
a._jibanImg:setVisible(a._have_jiban)
end
_B(_M,"_checkItemStatus",5130,"_clearSwordArmature",3317)
function _addSwordArmature(a)
if not a._swordArmature then
a._swordArmature=a:_createSwordArmature()
a._nameBgImg:addNode(a._swordArmature)
a._swordArmature:setPositionY(210)
end
end
_B(_M,"_createSwordArmature",3994,"_runHasBoxImgMotion",6443)
function _addEvents(a)
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
if g.mainData.copyData:checkCopyChapterHasOpen(a._chapterId)then
local d=g.soundConst.SOUND_CLICK_BUILD
if d then
AudioEngine.playEffectByID(d)
end
a._buildingImg:setScale(1.1)
end
elseif c==TOUCH_EVENT_ENDED then
if a._guideDto then
g.guideManager:nextStep(a._guideDto)
local e={}
e["flag"]=true
sendNotification(g.noteConst.NOTE_COPY_SELECT_MOVE_ENABLE,e)
end
a:_openChapter()
if a._buildingImg then a._buildingImg:setScale(1)end
else
if a._buildingImg then a._buildingImg:setScale(1)end
end
end
a._buildingImg:setTouchEnabled(true)
a._buildingImg:addTouchEventListener(b)
end
function _openChapter(a)
if g.mainData.copyData:checkCopyChapterHasOpen(a._chapterId)then
a:cellSelectedBySelf()
g.moduleManager.open(g.panelNameConst.copyPanel,{copyChapterId=a._chapterId,backBtnCb=function()
if a._changeHandler then a:_changeHandler()end
end})
else
end
end
function forceCloseChapter(a)a:_changeHandler(true)end
function openChapterMotion(a,b)
a:_changeHandler()
AudioEngine.playEffectByID(g.soundConst.SOUND_COPY_NEW_CHAPTER)
g.uiEffectUtil:playArmatureOnce("fbchengzhentubiao_xing","fbchengzhentubiao_xing",ccp(5,40),1,a._container,nil,function()
if b then b()end
end)
end
function _showOpenFuncName(a)
if a._chapterDto.openFuncNamePic and a._chapterDto.openFuncNamePic~=""then
a._openFuncPanel:setVisible(true)
a._openFuncNameImg:loadTexture(string.format("%sfunctionName/%s.png",g.resPathConst.GameImage,a._chapterDto.openFuncNamePic))
else
a._openFuncPanel:setVisible(false)
end
end
function _changeHandler(a,b)
a._openFuncPanel:setVisible(false)
if not g.mainData.copyData:checkCopyChapterHasOpen(a._chapterId)then
a:_showOpenFuncName()
a._starBgImg:setVisible(false)
a._completeImg:setVisible(false)
g.util:shader(a._container,1,true)
a._conditionLbl:setText(a:groupNoOpenTips(a._chapterId))
a._conditionBgImg:setVisible(true)
if a._buildingArmature then a._buildingArmature:setVisible(false)end
a:_clearSwordArmature()
else
a._chapterBgImg:setVisible(true)
a._nameBgImg:setVisible(true)
a._conditionLbl:setText("")
a._conditionBgImg:setVisible(false)
a._starBgImg:setVisible(true)
if b then
g.util:shader(a._container,1,true)
if a._buildingArmature then a._buildingArmature:setVisible(false)end
else
g.util:shader(a._container,0,true)
if a._buildingArmature then a._buildingArmature:setVisible(true)end
end
if g.mainData.copyData:checkCopyChapterIsFinished(a._chapterDto.id)then
a:_clearSwordArmature()
else
a:_addSwordArmature()
a:_showOpenFuncName()
end
local c=a._chapterDto:getProgressMaxStarNum()or 0
local d=proxy:getChapterStarNum(a._chapterDto.id)
a._starLbl:setText(string.format("%d/%d",d,c))
a._completeImg:setVisible(c==d)
a:updateGuide()
end
a:_checkHasBox()
end
function updateGuide(a)
if(a._lastOpenChapterId==a._chapterId and a._lastOpenChapterId<=g.databaseManager.currentConfigReader:getCopyGuideLead()
and a:inFadeGuide()==false)then
local b=a._chapterLbl:getSize()
a:showGuideFrame(a._chapterLbl,b.width,b.height)
else
a:hideHand()
end
end
function inFadeGuide(a)
Logger.showInfo("g.guideManager:getCurStepName()--%s,%s",g.guideManager:getCurStepName(),a:getGuideName())
if g.guideManager:getCurStepName()~=a:getGuideName()and g.guideManager:getCurStepName()~="copySelectPanel"
and g.guideUIManager:isHasHand()==false then
return false
else
return true
end
end
function groupNoOpenTips(a,b)
local c=g.databaseManager.copyChapterReader:getCopyChapterInfoById(b)
if c.requireChapters and#c.requireChapters>0 then
for d,e in ipairs(c.requireChapters)do
if not g.mainData.copyData:checkCopyChapterIsFinished(e)then
local f=g.databaseManager.copyChapterReader:getCopyChapterInfoById(e)
return string.format(lang("shen_61"),f.name)
end
end
end
if(c.fc_require and c.fc_require>0)then
return string.format(lang("translate_1188"),c.level_limit,math.floor(c.fc_require/10000).."W")
else
return string.format(lang("shen_60"),c.level_limit)
end
end
function _checkHasBox(a)
local b=a._chapterId
local c=false
if g.mainData.copyData:checkCopyChapterHasOpen(b)then
if g.mainData.copyData:checkCopyChapterHasNotGetBoxReward(b)then
c=true
end
end
a._hasBoxImg:setVisible(c)
end
function setData(a,b,c)
super.setData(a,b,c)
local d=c%(#CCP_MAP)
if d==0 then d=5 end
a._container:setPosition(CCP_MAP[d])
local e=tonumber(b:getData().id)
a._chapterId=e
a._chapterDto=g.databaseManager.copyChapterReader:getCopyChapterInfoById(e)
if a._chapterDto.copyType==CopyConsts.COPY_TYPE_2 then
a._nameBgImg:loadTexture(string.format("%s%s.png",g.resPathConst.UI_COPY,"cuplicate_title_copyElite"))
else
a._nameBgImg:loadTexture(string.format("%sbg/%s.png",g.resPathConst.PublicSource,"public_bg_copyName"))
end
a._chapterLbl:setText(a._chapterDto.chapterName)
a._chapterBgImg:setSize(CCSize(a._chapterLbl:getSize().width+20,a._chapterBgImg:getSize().height))
a._nameImg:loadTexture(string.format("%scopy_word/%s.png",g.resPathConst.PublicSource,a._chapterDto.nameWordImage))
a._nameBgImg:setSize(CCSize(a._nameImg:getSize().width+76,a._nameBgImg:getSize().height))
local f=a._chapterDto.iconOffset
local h=ccp(f[1]or 0,f[2]or 0)
a._buildingImg:setPosition(h)
a._buildingImg:loadTexture(string.format("%scopyBuilding/%s.png",g.resPathConst.GameImage,a._chapterDto.icon))
a._isLast=b:getData().isLast
a._lastOpenChapterId=b:getData().lastOpenChapterId
a:_updateJiBanLayer()
if a._chapterDto.icon then
a:_initBuildingArmature(g.util:split(a._chapterDto.icon,"_")[2])
else
a:_clearBuildingArmature()
end
a:_changeHandler()
end
_B(_M,"_clearBuildingArmature",3314)
function _initBuildingArmature(a,b)
if not b then
a:_clearBuildingArmature()
a._lastArmatureName=b
return
end
if a._lastArmatureName==b then
return
end
a._lastArmatureName=b
a:_clearBuildingArmature()
local c=a._buildingImg:getSize()
local d=ccp(c.width*.5,c.height*.5)
b=string.format("fubenjianzhu_%s",b)
a._buildingArmature=CCArmature:create(b)
a._buildingImg:addNode(a._buildingArmature)
local e=a._buildingArmature:getAnimation()
e:play(b)
a._buildingArmature:setPosition(d)
end
function dispose(a)
a:_clearSwordArmature()
super.dispose(a)
a:removeNoter()
g.guideManager:unregister(a)
end
function registGuide(a)
Logger.showInfo("注册章节选择界面====")
g.guideManager:register(a)
a:updateGuide()
end
function showGuideFrame(a,b,c,d)
if a._guideFrameHandUI~=nil then
a._guideFrameHandUI:hideHand(true)
a._guideFrameHandUI:hideArmature(true)
return
end
local e=b:getSize()
a._guideFrameHandUI=GuideFrameHandUI:new()
a._guideFrameHandUI:setPosition(ccp(-70,e.height/2+40))
a._guideFrameHandUI:setRadius(c,d)
b:addChild(a._guideFrameHandUI)
end
_B(_M,"hideHand",2729)
function getGuideName(a)return"NormalCopySelectListItem_"..a._chapterId end
function guideProcess(a,b)
a:updateGuide()
local c={}
c["flag"]=false
sendNotification(g.noteConst.NOTE_COPY_SELECT_MOVE_ENABLE,c)
a._guideDto=b
if b.subFlag==2 then
if not g.mainData.copyData:checkCopyChapterHasOpen(a._chapterId)then
return
end
local d=a._buildingImg
local e,f=d:getPosition()
local h=d:getContentSize()
local i=d:getParent():convertToWorldSpace(ccp(e+h.width/2,f+h.height/2))
i=g.util:adapterPosition(i,false)
if b.isLock then
g.guideUIManager:lockScreen(i,h.width/2,h.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(i,h.width/2,h.height/2)
else
g.guideUIManager:hideBlack()
end
else
g.guideUIManager:unlockScreen()
end
g.guideUIManager:showGuideFrame(i,h.width/2,h.height/2)
end
end
_B(_M,"guideClear",108) end)
_R("game/modules/copy/copySelectPanel/NormalCopySelectListItem_bg",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a._roadBgImg=ImageView:create()a._roadBgImg:setAnchorPoint(ccp(0,.5))a._roadBgImg:setPositionY(384)a:addChild(a._roadBgImg)end
_B(_M,"setData",5947) end)
_R("game/modules/copy/copySelectPanel/NormalCopySelectListItem_line",function(...) module(...,_SU"BaseListViewCell",_PS)
CCP_MAP={ccp(170+75,182+20),ccp(184+70,333-30),ccp(187+75,183+51),ccp(192+75,297-70),ccp(170+55,153+10)}
_B(_M,"ctor",4254)
function setData(a,b,c)
super.setData(a,b,c)
a:_clearOpenMotion()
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
a._chapterDto=g.databaseManager.copyChapterReader:getCopyChapterInfoById(d)
local f=a._chapterDto.nextChapterId
if f then
if not g.mainData.copyData:checkCopyChapterHasOpen(f)then
g.util:shader(a._roadImg,1,true)
else
g.util:shader(a._roadImg,0,true)
end
end
end
end
function playOpenMotion(a,b)
a:_clearOpenMotion()
local c=a._roadImg:getSize()
local d=CCP_MAP[a._lineType]
local e=ccp(d.x+c.width/2,d.y+c.height/2)
local f=string.format("fbdituzoulu_%d",a._lineType)
g.util:shader(a._roadImg,1,true)
a._armature=g.uiEffectUtil:playArmature(f,f,e,1,a,nil,function()
if b then b()end
end)
end
_B(_M,"_clearOpenMotion",3984) end)
_R("game/modules/copy/copySelectPanel/NormalCopySelectSprite",function(...) module(...,_SU"BaseUI",_PS)
CopyConsts=_RM"copy.CopyConsts"
_copyProxy=_RM("copy.CopyProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
NormalCopySelectListItem=_RM"copy.copySelectPanel.NormalCopySelectListItem"
NormalCopySelectListItem_line=_RM"copy.copySelectPanel.NormalCopySelectListItem_line"
NormalCopySelectListItem_bg=_RM"copy.copySelectPanel.NormalCopySelectListItem_bg"
function ctor(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_chooseBg")
a:addChild(a._layout)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a._layout:getUIByName("ListView_cell"),NormalCopySelectListItem,341)
a._listView_bg=ListViewWithBaseCellAdapter:new()
a._listView_bg:regUI(a._layout:getUIByName("ListView_bg"),NormalCopySelectListItem_bg,341)
a._listView_line=ListViewWithBaseCellAdapter:new()
a._listView_line:regUI(a._layout:getUIByName("ListView_line"),NormalCopySelectListItem_line,341)
a._listView_bg:regCellCreater(a._cellBgCreator,a)
a._listView_line:regCellCreater(a._cellLineCreator,a)
a._listView:regScorllViewEventCb(a._scrollHandler,a)
end
function upToTopLayer(a)
if a._listView then
local b=a._listView:getSelectedIndex()
if not b then return end
a._listView:jumpToIndex(b)
a._listView_bg:jumpToIndex(b)
a._listView_line:jumpToIndex(b)
end
end
function _cellLineCreator(a,b,c)
local d="NormalCopySelectListItem_line"..(b%5)
local e=a._listView_line:getCellByCellTypeFromPool(d)
if e~=nil then
return e
end
e=NormalCopySelectListItem_line:new()
e:setCellType(d)
return e
end
function _cellBgCreator(a,b,c)
local d="NormalCopySelectListItem_bg"..(b%5)
local e=a._listView_bg:getCellByCellTypeFromPool(d)
if e~=nil then
return e
end
e=NormalCopySelectListItem_bg:new()
e:setCellType(d)
return e
end
_B(_M,"_scrollHandler",3212,"setMoveEnable",930)
function setData(a,b,c)
a._tb=b
local d,e=_copyProxy:getChapterIds(b.type,true)
local f=b.targetChapterId or e
local g=1
local h={}
local i=#d
for j,k in ipairs(d)do
if k==f then g=j end
local l=ListViewUnfixedWidthDto:new()
local m=j%5
l:setData({id=k,isLast=(j==i),lastOpenChapterId=e})
h[j]=l
end
a._listView:resetData(h)
a._listView_bg:resetData(h)
a._listView_line:resetData(h)
if c~=true then
a._listView:selectedIndex(g)
a._listView_bg:selectedIndex(g)
a._listView_line:selectedIndex(g)
end
end
_B(_M,"forceJumpIndex",3225)
function runOpenChapterMotion(a,b,c)
local d=_copyProxy:getChapterIds(a._tb.type,true)
local e=1
for f,g in ipairs(d)do
if g==b[1]then
e=f
break
end
end
local h=e+1
a._listView:selectedIndex(h)
a._listView_bg:selectedIndex(h)
a._listView_line:selectedIndex(h)
local i=a._listView_line:getCellByIndex(e)
local j=a._listView:getCellByIndex(e+1)
if j and i then
j:forceCloseChapter()
local function k()
j:openChapterMotion(c)
end
i:playOpenMotion(k)
else
if c then c()end
end
end
_B(_M,"recheckData",1774,"createInstance",239,"dispose",5736) end)
_R("game/modules/copy/copyStarReward/CopyStarRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1012)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_pop_starReward_cell")
a:addChild(a._layout)
a._rewardPanel=a._layout:getUIByName("Panel_icon_reward")
a._desLbl=a._layout:getUIByName("Label_condition")
end
function setData(a,b,c)
super.setData(a,b,c)
a._index=c
a._rewardPanel:removeAllChildrenWithCleanup(true)
a._rewardCell=g.priceIconFactory:createIconByTable(b.reward,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._rewardPanel:addChild(a._rewardCell)
a._desLbl:setText(g.databaseManager.copyStarConditionReader:getConditionDesById(b.starId))
end end)
_R("game/modules/copy/copyStarReward/CopyStarRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
CopyStarRewardCell=_RM"copy.copyStarReward.CopyStarRewardCell"
proxy=_RM("copy.CopyProxy"):ins()
COPY_SUCCESS_WIN_TITLE="copy/zhandoushengliTX_hengfu_guang"
function ctor(a,b,c)
g.assetManager:loadRes(COPY_SUCCESS_WIN_TITLE)
super.ctor(a)
a._copyId=c.id
a._backCb=c.backCb
a:setBlackBg()
a:_initLayout()
a:_resetData()
a:_winTitleMotion()
a:_startMotion()
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)
end
_B(_M,"_winTitleMotion",4395,"_startMotion",3925)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_pop_starReward")
a:addWidget(a._layout)
a._starRewardPanel=a._layout:getUIByName("Panel_starReward")
a._bgImg=a._layout:getUIByName("Image_bg")
a._titleMask=a._layout:getUIByName("Panel_star")
local b=a._layout:getUIByName("Button_sure")
b:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a._layout:addEvent(a:_createTabEvent())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
end
function _resetData(a,b)
local c=g.databaseManager.copyReader:getCopyInfoById(a._copyId)
local d=g.mainData.copyData:getCopyInfoDto(a._copyId)
a._starRewardPanel:removeAllChildrenWithCleanup(true)
local e=0
local f=30
local h=180
for i,j in ipairs(d.starIndexChangeArr)do
local k=CopyStarRewardCell:new()
a._starRewardPanel:addChild(k)
k:setPositionX(e)
k:setData(c.starConditionArr[j],i)
e=e+h+f
end
e=e-f
a._starRewardPanel:setPositionX(-e*.5)
end
_B(_M,"clear",625,"getName",390,"_backBtnHandler",2560)
function _createTabEvent(a)
local b={}
b["Button_sure"]=function(...)a:_backBtnHandler()end
return b
end
_B(_M,"_createTabSound",1974) end)
_R("game/modules/copy/copySweep/CopySweepItem",function(...) module(...,_SU"BaseListViewCell",_PS)proxy=_RM("copy.CopyProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_nameLbl=nil _timesLbl=nil _expNumLbl=nil _copperNumLbl=nil _listViewAdapter=nil _noDropLbl=nil
_B(_M,"ctor",7115)
function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)a._curIndex=c local d=g.databaseManager.copyReader:getCopyInfoById(proxy.curCopyId)local e=(d and d.exp_1_hero or 0)*(g.mainData.userdata.level or 1)a._expNumLbl:setText(tostring(e))a._timesLbl:setText(string.format(lang"shen_63",tostring(c)))local f,h=proxy:groupDrops(b)a._noDropLbl:setVisible(#f==0)a._listViewAdapter:resetData(f)a._copperNumLbl:setText(tostring(h or 0))local i=a._listViewAdapter:getShowAllCell()for j,k in ipairs(i or{})do local l=k and k:getItemContainer()if l then l:setVisible(true)l:stopAllActions()end end end
_B(_M,"showMotion",558,"dispose",224)
_patchedFastSweepItemV2=true pcall(function()if DropItemCell_sweep and not DropItemCell_sweep._patchedFastIconReuse then DropItemCell_sweep._patchedFastIconReuse=true function DropItemCell_sweep.initLayout(a)if a._itemContainer and not a._keepCachedIcon then a._itemContainer:removeAllChildrenWithCleanup(true)a._cachedIcon=nil a._cachedType=nil a._cachedId=nil end end function DropItemCell_sweep.setData(a,b,c)if type(b)=="table"and a._cachedIcon and not tolua.isnull(a._cachedIcon)and a._cachedType==b[1]and a._cachedId==b[2]then if a._cachedIcon.updateNums then a._cachedIcon:updateNums(b[3]or 1)end a._cachedIcon:setVisible(true)a.data=b a.index=c return end a._keepCachedIcon=false a:initLayout()local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a._itemContainer:addChild(d)d:setAnchorPoint(ccp(.5,.5))a._cachedIcon=d a._cachedType=type(b)=="table"and b[1]or nil a._cachedId=type(b)=="table"and b[2]or nil a._keepCachedIcon=true a.data=b a.index=c end end end)
_B(_M,"clearData",2342) end)
_R("game/modules/copy/copySweep/CopySweepItem_total",function(...) module(...,_SU"BaseListViewCell",_PS)proxy=_RM("copy.CopyProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_nameLbl=nil _timesLbl=nil _expNumLbl=nil _copperNumLbl=nil _listViewAdapter=nil _noDropLbl=nil
_B(_M,"ctor",7282,"showMotion",558,"dispose",224,"clearData",2337)
if not _patchedRecheck5CopySweepTotalV1 then _patchedRecheck5CopySweepTotalV1=true function setData(a,b,c)if a._lastDataRef==b and b~=nil then return end a._lastDataRef=b super.setData(a,b,c)local d=(type(b)=="table"and b.data)or b or{}local e=string.find(_NAME or"","game_TM",1,true)~=nil local f=e and(g.databaseManager_TM or g.databaseManager)or g.databaseManager local h=d.copyId or(proxy and proxy.curCopyId)local i=(h and f and f.copyReader and f.copyReader:getCopyInfoById(h))or nil local j=tonumber(i and i.exp_1_hero)or 0 local k=e and 1 or(tonumber(g.mainData and g.mainData.userdata and g.mainData.userdata.level)or 1)local l=j*k*(tonumber(d.totalNum)or 0)a._expNumLbl:setText(tostring(l))local m,n=proxy:groupDrops(d)m=type(m)=="table"and m or{}a._noDropLbl:setVisible(#m==0)a._listViewAdapter:resetData(m)a._copperNumLbl:setText(tostring(n or 0))if a._bgImg then a._bgImg:stopAllActions()a._bgImg:setOpacity(255)a._bgImg:setVisible(true)end local o=a._listViewAdapter:getShowAllCell()for p,q in ipairs(o or{})do local r=q and q:getItemContainer()if r then r:setVisible(true)r:stopAllActions()end end end end end)
_R("game/modules/copy/copySweep/CopySweepPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CopySweepItem=_RM"copy.copySweep.CopySweepItem"
CopySweepItem_total=_RM"copy.copySweep.CopySweepItem_total"
CopyProxy=_RM"copy.CopyProxy"
TX_URL1="copy/saodangtubiaoTX"
wupinhuode_huodejiangli_down1="gainItem/wupinhuode_huodejiangli_down1"
TemplateItem=_RS"item.TemplateItem"
_panel=nil
_data=nil
_listViewAdapter=nil
_needAddNum=nil
function ctor(a,b,c)
g.assetManager:loadRes(TX_URL1)
g.assetManager:loadRes(wupinhuode_huodejiangli_down1)
a._proxy=a.CopyProxy:ins()
super.ctor(a,b)
a._panel=nil
a._needAddNum=c.needAddNum
a._isSweepAll=c.isSweepAll
a._data=c.data
a._copyId=c.copyId
a:_initLayout()
a:setBlackBg()
g.mainData.userdata:bindSetter("level",a._levelChange,a)
a:addNoter()
end
function _levelChange(a)a._pauseSweep=true end
_B(_M,"_lvupPanelClose",786,"addNoter",1441,"removeNoter",846)
function _initLayout(a)
a._panel=g.baseJsonUI:new("UI_cuplicate_saoDang")
a:addWidget(a._panel)
a._panel:addEvent(a:_createTabEvent())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
a._completeBtn=a._panel:getUIByName("Button_done")
a._completeBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a._completeBtn:setTitleText(lang("shen_64"))
a._isComplete=false
a._titleLbl=a._panel:getUIByName("Label_title")
a._titleLbl:setText(lang("shen_65"))
g.util.addLabelStroke(a._titleLbl,ccc3(0x2d,0x1a,0x08))
a:_initDropItems()
a:_initListView()
a:_updateDropItems()
end
function _initDropItems(a)
local b=a._panel:getUIByName("Panel_location1")
local c=a._panel:getUIByName("Panel_location2")
a._dto=g.databaseManager.copyReader:getCopyInfoById(a._copyId)
local d=a._dto.heroOrEquipDrop
local e=#d
b:setVisible(e>0)
c:setVisible(e>1)
if e==1 then
b:setPositionY((b:getPositionY()+c:getPositionY())/2)
end
for f,h in ipairs(d)do
local i={g.priceTypeConst.ITEM,h,0}
local j=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_6,
false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local k=a._panel:getUIByName(string.format("Panel_item%d",f))
k:addChild(j)
end
end
function _updateDropItems(a)
local b=a._dto.heroOrEquipDrop
for c,d in ipairs(b)do
local e=a._panel:getUIByName(string.format("Label_item%d",c))
local f=g.mainData.bagData:getNumByTempId(d)or 0
local h=TemplateItem:new(d)
local i=0
if h.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
local j=g.databaseManager.heroReader:getRowById(h.dbItem.composit_hero_id)
i=j.frag_count
else
i=h.dbItem.frag_count or 0
end
e:setText(string.format("%d/%d",f,i))
if f>=i then
e:setColor(ccc3(0xFF,0xC8,0x5C))
else
e:setColor(ccc3(0xFF,0,0))
end
end
end
_B(_M,"showFinished",1029)
function _startSweepingLblAction(a)
local b=0
local c=lang("shen_66")
a._sweepingLbl:setText(c)
local d=CCDelayTime:create(0.6)
local e=CCCallFunc:create(function()
b=b+1
if b>=4 then b=0 end
local d=c
for e=1,b do
d=d.."."
end
a._sweepingLbl:setText(d)
end)
a._sweepingLbl:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(d,e)))
end
function _recircleTimer(a)
a:_clearTimer()
if a._pauseSweep then return end
local b=function()
if a._needAddNum==nil then a._needAddNum=0 end
if a._needAddNum>0 then
local b=0.1
if a._isSweepAll then
b=0.1
end
a:_reSweep()
else
if a._sweepEnd then a:_sweepEnd()end
end
if not(a and a.setVisible)then return end
a:setVisible(true)
end
a:setVisible(false)
a._proxy:checkRebel(b)
end
function _sweepEnd(a)
if a._isComplete then return end
a._isComplete=true
g.util:performWithDelay(a,function()
a._completeBtn:setTitleText(lang("shen_67"))
a:_addData({isTotal=true,data=a:_overlapTotalRewards()})
a:_updateDropItems()
end,0.1)
end
function _overlapTotalRewards(a,b)
local c=a._totalData
local d={}
local e=0
for f,g in ipairs(c)do
e=e+g.copper
g.item=g.item or{}
for h,i in pairs(g.item)do
local j=true
for k,l in pairs(d)do
if tonumber(h)==tonumber(k)then
j=false
d[h]=l+i
end
end
if j then
d[h]=i
end
end
end
local m={}
m.copper=e
m.totalNum=#c
m.item=d
return m
end
_B(_M,"_clearTimer",3074)
function _reSweep(a)
a:_clearTimer()
if a._proxy:getCopyLessTimes(a._copyId)<1 then Logger.showTrace("理论上是不会走到这里的，出错了");a:_sweepEnd();return end
local b=g.databaseManager.currentConfigReader:getSweepItemId()
if b then
local c=g.mainData.bagData:getNumByTempId(b)
if c<1 then g.alertSuspend:showAlert(lang("shen_113"));return end
end
local function d(b)
if not a._addHistoryData then return end
a:_addHistoryData(b)
a:_addData(b[1])
a._needAddNum=a._needAddNum-1
a:_recircleTimer()
end
if a._proxy:fightSweep(1,d,true)==false then
a:_sweepEnd()
end
a:_updateDropItems()
end
function _addData(a,b)
a._dataLen=a._dataLen+1
a._listViewAdapter:addData(b)
if a._dataLen>2 then
a._listViewAdapter:scrollToPercent(100,0.2)
end
end
function _initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._panel:getUIByName("ListView_saoDang"),a.CopySweepItem,150,3)
a._listViewAdapter:regCellCreater(a._createListViewCell,a)
a._listViewAdapter:setBoundariesGap(0,50)
a:_addHistoryData(a._data)
a._dataLen=#a._data
a._listViewAdapter:resetData(a._data)
end
function _addHistoryData(a,b)
a._totalData=a._totalData or{}
for c,d in ipairs(b)do
a._totalData[#a._totalData+1]=d
end
end
function _createListViewCell(a,b,c)
local d=1
local e=a.CopySweepItem
if c.isTotal then
e=a.CopySweepItem_total
d=2
end
local f=a._listViewAdapter:getCellByCellTypeFromPool("CopySweepCellType_"..d)
if f~=nil then
a:checkCellMotion(b,f)
return f
end
f=e:new()
f:setCellType("CopySweepCellType_"..d)
a:checkCellMotion(b,f)
return f
end
_B(_M,"checkCellMotion",1527)
function _createTabEvent(a)
local b={}
b["Button_done"]=function(...)a:_completeHandler()end
return b
end
_B(_M,"_completeHandler",2734,"_createTabSound",1937)
function clear(a)
g.assetManager:removeRes(TX_URL1)
g.assetManager:removeRes(wupinhuode_huodejiangli_down1)
g.mainData.userdata:unbindSetter("level",a)
a:removeNoter()
a._proxy:breakSweepCb()
a:_clearTimer()
if a._listViewAdapter then a._listViewAdapter:dispose()end
a._listViewAdapter=nil
a._panel=nil
super.clear(a)
end
function getName(a)return g.panelNameConst.copySweepPanel end end)
_R("game/modules/copy/dailyCopy/DailyCopyItemListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function setData(a,b)
a:initLayout()
local c=1
if b[1]==g.priceTypeConst.COPPER then
c=1+g.mainData.petBookData:getOutput(3)/10000
end
local d=0
local e=0
if g.mainData.activityBackData:isBackOpen()then
e=g.mainData.activityBackData:getBackPrivilegeById(g.activityBackConst.ACTIVITY_BACK_1)
end
local f=g.mainData.userdata.vip
local h=g.databaseManager.vipReader:getDailyCopyAddPercent(f)/10000
if e>0 then
d=e+h
else
d=h+1
end
local i=g.priceIconFactory:createIconById(b[1],b[2],math.floor(math.floor(b[3]*c)*d),g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a:addChild(i)
super.setData(a,b)
end
_B(_M,"initLayout",212) end)
_R("game/modules/copy/dailyCopy/DailyCopyListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
proxy=_RM("copy.dailyCopy.DailyCopyProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListItem=_RM"copy.dailyCopy.DailyCopyItemListItem"
CopyNote=_RC"CopyNote"
DIFFICULT_IMG_MAP={
"public_word_jiandan",
"public_word_putong",
"public_word_kunnan",
"public_word_dashi",
"public_word_zongshi",
"public_word_shishi",
"public_word_yingxiong",
"public_word_emeng",
"public_word_diyu1",
"public_word_diyu2",
"public_word_diyu3",
"public_word_lianyu1",
"public_word_lianyu2",
"public_word_lianyu3",
"public_word_chuanshuo1",
"public_word_chuanshuo2",
"public_word_chuanshuo3",
"public_word_chuanqi1",
"public_word_chuanqi2",
"public_word_chuanqi3"}
_B(_M,"ctor",1012)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_selectCell")
a:addChild(a._layout)
a._lvLimitLbl=a._layout:getUIByName("Label_tips2")
g.util.addLabelStroke(a._lvLimitLbl,ccc3(0x5c,0x33,020))
a._fightBtn=a._layout:getUIByName("Button_choose")
a._noOpenPanel=a._layout:getUIByName("Panel_lock")
a._bgImg=a._layout:getUIByName("Image_cellBg")
a._openPanel=a._layout:getUIByName("Panel_open")
a._rewardImg=a._layout:getUIByName("Image_19")
a._lessNumLbl=a._layout:getUIByName("Label_cishu")
a._lockTipsLbl=a._layout:getUIByName("Label_tips_lock")
a._difficultImg=a._layout:getUIByName("Image_level")
a._completeImg=a._layout:getUIByName("Image_completeBg")
a._treePanel=a._layout:getUIByName("Panel_Icon")
g.util.addLabelStroke(a._lvLimitLbl,nil,1)
g.util.addLabelStroke(a._lockTipsLbl,nil,1)
g.util.addLabelStroke(a._lessNumLbl,nil,1)
g.util.addLabelStroke(a._lvLimitLbl)
a._fightBtn:setTitleText(lang("challenge"))
a._fightBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local b=a._layout:getUIByName("Button_choose2")
b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
b=a._layout:getUIByName("Button_saodang")
b:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local c=a._layout:getUIByName("Label_des")
c:setText(lang("shen_68"))
a._listView=a._layout:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,ListItem,80)
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
a:addNoter()
a.panel_saodang=a._layout:getUIByName("Panel_saodang")
a.image_cellBg=a._layout:getUIByName("Image_cellBg")
a.panel_hero=a._layout:getUIByName("Panel_hero")
a._bgSpinePanel=a._layout:getUIByName("Panel_spine")
end
function addNoter(a)
if not hasNotification(CopyNote.DAILY_COPY_POINT_PASS,a)then
regNotification(CopyNote.DAILY_COPY_POINT_PASS,a._refreshLayout,a)
end
end
function removeNoter(a)
if hasNotification(CopyNote.DAILY_COPY_POINT_PASS,a)then
removeNotification(CopyNote.DAILY_COPY_POINT_PASS,a)
end
end
function setScale(a,b)a._layout:setScale(b)end
function _createTabSound(a)
local b={}
b["Button_choose"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
b["Button_choose2"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
b["Button_saodang"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _createEvents(a)
local b={}
b["Button_choose"]=function()a:_fight()end
b["Button_choose2"]=function()a:_fight()end
b["Button_saodang"]=function()a:onButtonSaodang()end
return b
end
function onButtonSaodang(a)
local b,c,d=proxy:checkSweepOpen()
if(proxy:getLastNumById(a._dto.id)<=0)then
g.alertSuspend:showAlert(lang("shen_69"))
elseif(proxy:checkSweepOpen()==false)then
g.alertSuspend:showAlert(string.format(lang("shen_70"),c,d))
elseif g.mainData.bagData:checkBagIsFull()then
g.alertSuspend:showAlert(lang("translate_1523"))
else
local e=function()
if a._lessNumLbl then
a._lessNumLbl:setText(string.format(lang("shen_71"),proxy:getLastNumById(a._dto.id),a._dto.maxNum))
end
end
proxy:sweep(a._dto.id,a._copyId,e)
end
end
function _fight(a)
if proxy:getLastNumById(a._dto.id)>0 then
if a._entryEffectId then
AudioEngine.stopEffect(a._entryEffectId)
end
proxy:fight(a._dto,a._copyIndex,a._copyId,a._refreshLayout,a)
else
g.alertSuspend:showAlert(lang("shen_69"))
end
end
function playEntryMotion(a)
local b=nil
if a._pointDto.effectSoundId then
b=AudioEngine.playEffectByID(a._pointDto.effectSoundId)
end
if a._bgSpine then
a._bgSpine:playAnimation(g.spineConst.ENTRY,false)
a._bgSpine:addEventListener(g.spineEventConst.COMPLETE_EVENT,function(b,c)
a._bgSpine:playAnimation(g.spineConst.NORMAL)
end)
end
a._entryEffectId=b
return b
end
function setData(a,b,c)
super.setData(a,b,c)
a._dto=b.dto
a._copyIndex=b.index
local d=a._dto:getCopyInfoByIndex(a._copyIndex)
a._copyId=d.copyId
a._pointDto=g.databaseManager.dailyCopyReader:getDailyCopyPointDto(a._copyId)
a._difficultImg:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,DIFFICULT_IMG_MAP[a._pointDto.difficult or 1]))
local e=a._pointDto.rewards
a._listViewAdapter:resetData(e)
a:_refreshHero()
a:_refreshLayout()
a:_refreshBg()
end
function playOpenMotion(a)
AudioEngine.playEffectByID(g.soundConst.SOUND_COPY_NEW_CHAPTER)
g.uiEffectUtil:playArmatureOnce("richangfuben","richangfuben",ccp(0,220),1,a)
end
function _clearBgSpine(a)
if a._bgSpine then
a._bgSpine:dispose()
if a._bgSpine:getParent()then
a._bgSpine:removeFromParentAndCleanup(true)
end
a._bgSpine=nil
end
end
function _refreshBg(a)
local b=a._pointDto.spineName
if b and b~=""then
if a._lastBgSpineName==b then
return
end
a:_clearBgSpine()
a.image_cellBg:setVisible(false)
a._bgSpinePanel:setVisible(true)
a._bgSpine=g.spineSpriteManager:getEffectSprite(b,b,1)
a._bgSpine:playAnimation(g.spineConst.NORMAL)
a._bgSpinePanel:addChild(a._bgSpine)
else
a:_clearBgSpine()
a.image_cellBg:setVisible(true)
a._bgSpinePanel:setVisible(false)
local c,d=a._pointDto["bg_pos"][1],a._pointDto["bg_pos"][2]
a.image_cellBg:setPosition(ccp(c,d))
a.image_cellBg:loadTexture(string.format("%sdailyCopy/%s.png",g.resPathConst.GameImage,a._pointDto["background_pic"]))
end
a._lastBgSpineName=b
end
function _refreshHero(a)
if(a.hero)then
a.hero:removeFromParentAndCleanup(true)
a.hero=nil
end
if(a.motion_id)then
g.assetManager:removeHeroRes(a.motion_id)
a.motion_id=nil
end
if(a.armature)then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
if(a._pointDto["hero_id"])then
local b=g.databaseManager.heroReader:getRowById(a._pointDto["hero_id"])
local c=b["lh_id"]
if c then
a.armature=g.spineSpriteManager:getLihuiSprite(c)
a.armature:setScale(0.7)
a.panel_hero:addChild(a.armature)
else
local d=b["motion_id"]
a.motion_id=d
g.assetManager:loadRoleRes(d)
local e={type=g.modelConst.MT_NPC,motion_id=d,npcData={},is_scale=b["is_scale"]}
a.hero=g.actionDisplayManager:creatActionSprite(e)
a.panel_hero:addNode(a.hero)
end
end
end
function _refreshLayout(a)
local b=g.mainData.userdata.level
if not proxy:checkDailyCopyPointHasOpen(a._dto.id,a._copyId)then
a._fightBtn:setVisible(false)
a._noOpenPanel:setVisible(true)
a._rewardImg:setVisible(false)
a._lessNumLbl:setText("")
if b<a._pointDto.openLevel then
a._lvLimitLbl:setText(string.format(lang("shen_60"),a._pointDto.openLevel))
else
a._lvLimitLbl:setText("")
end
a._lockTipsLbl:setText("")
if a._pointDto.foreId then
if not g.mainData.dailyCopyData:checkCopyPointHasPass(a._dto.id,a._pointDto.foreId)then
local c=g.databaseManager.dailyCopyReader:getDailyCopyPointDto(a._pointDto.foreId)
a._lockTipsLbl:setText(string.format(lang("shen_72"),c.difficultName))
end
end
g.util:shader(a._bgImg,1,true)
local d=a._treePanel
d:stopAllActions()
d:setScaleX(1)
d:setScaleY(1)
else
a._noOpenPanel:setVisible(false)
a._fightBtn:setVisible(true)
a._rewardImg:setVisible(true)
a._lvLimitLbl:setText("")
a._lessNumLbl:setText(string.format(lang("shen_71"),proxy:getLastNumById(a._dto.id),a._dto.maxNum))
g.util:shader(a._bgImg,0,true)
a._completeImg:setVisible(g.mainData.dailyCopyData:checkCopyPointHasPass(a._dto.id,a._copyId))
local e=a._treePanel
e:stopAllActions()
e:setScaleX(1)
e:setScaleY(1)
local f=CCScaleBy:create(1.5,1.03,1.03)
local h=f:reverse()
e:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(f,h)))
a:refreshButton(g.mainData.dailyCopyData:checkCopyPointHasPass(a._dto.id,a._copyId))
end
end
function refreshButton(a,b)a.panel_saodang:setVisible(b)a._fightBtn:setVisible(not b)end
function setSelected(a)
if a._isSelected then return end
super.setSelected(a)
a._isSelected=true
a._openPanel:setVisible(true)
a:_refreshLayout()
end
function cancelSelected(a)
a._isSelected=false
super.cancelSelected(a)
a._openPanel:setVisible(false)
end
function dispose(a)
a:_clearBgSpine()
if(a.motion_id)then
g.assetManager:removeHeroRes(a.motion_id)
end
if(a.armature)then
a.armature:dispose()
end
a:removeNoter()
super.dispose(a)
end end)
_R("game/modules/copy/dailyCopy/DailyCopyProxy",function(...) module(...,_SC"BaseProxy",_PS)
fightProxy=require("game.battle.fight.FightProxy"):ins()
BitArray=require("lib.BitArray")
CopyAccountDto=_RS"copy.CopyAccountDto"
function getAllDailyCopyDto(a)
local b=g.databaseManager.dailyCopyReader:getAllCopyIDs()
table.sort(b)
local c={}
local d={}
local e={}
for f=1,#b do
local h=g.databaseManager.dailyCopyReader:getDailyCopyDto(tonumber(b[f]))
if g.mainData.userdata.level>=h.openLevel and(not h.openSwitchNode or g.mainData.openSwitchData:isAlreadyOpen(h.openSwitchNode))then
if a:checkHasOnWeekDay(h.openDays)then
c[#c+1]=h
else
d[#d+1]=h
end
else
e[#e+1]=h
end
end
local function i(a,b)
return b.openLevel>a.openLevel
end
table.sort(e,i)
for j=1,#d do
c[#c+1]=d[j]
end
for k=1,#e do
c[#c+1]=e[k]
end
return c
end
_B(_M,"checkHasOnWeekDay",3396,"checkIsWeekDayByDay",4222)
function checkHasNewPass(a,b)
if a._lastCopyId then
if a._hasPass~=g.mainData.dailyCopyData:checkCopyPointHasPass(a._lastId,a._lastCopyId)then
g.moduleManager.open(g.panelNameConst.dailyCopyUnlockPanel,{id=a._lastId,copyId=a._lastCopyId,cb=b})
else
if b then b(true)end
end
else
if b then b(true)end
end
a._lastCopyId=nil
end
function checkSweepOpen(a)
local b=g.databaseManager.currentConfigReader:getConfig()["daily_copy_sweep"]
local c,d=b[1],b[2]
if(g.mainData.userdata.level>=c)then
return true
elseif(g.mainData.userdata.vip>=d)then
return true
end
return false,c,d
end
function sweep(a,b,c,d)
g.network:sendMsg(g.netConst.CS_DAILY_COPY_SWEEP,function(e)a:onSweep(e,b,c,d)end,{b,c})
end
function onSweep(a,b,c,d,e)
g.mainData.dailyCopyData:sweepReduceFightNum(c,1,true)
local f=g.databaseManager.dailyCopyReader.dailyCopyPointReader:getRowById(d)
local h=#f["reward_condition"]
local i={}
local j={}
local k=h
local l=f["reward"..k]
l=a:_dealPetBookCopperRate(l)
l=a:getRewardAddPercent(l)
g.rewardManager:addRewardsByFixTb(l,false)
for m=1,#l do
local n=l[m]
local o=false
for p,q in ipairs(j)do
if q[1]==n[1]and q[2]==n[2]then
q[3]=q[3]+n[3]
o=true
break
end
end
if not o then
table.insert(j,{n[1],n[2],n[3]})
end
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,j)
if(e)then
e()
end
end
function checkCanOneKeySweep(a,b)
local c=g.databaseManager.currentConfigReader:getConfig()["dailycopy_oneKeySweep_lv"]
local d,e=c[1],c[2]
if(g.mainData.userdata.level<d)and(g.mainData.userdata.vip<e)then
if not b then
g.alertSuspend:showAlert(string.format(lang("translate_1786"),d,e))
end
return
end
if g.mainData.bagData:checkBagIsFull()then
if not b then
g.alertSuspend:showAlert(lang("translate_1523"))
end
return
end
local f=0
local h=a:getAllDailyCopyDto()
for i,j in ipairs(h)do
if a:checkHasOnWeekDay(j.openDays)then
if g.mainData.dailyCopyData:checkCopyPointHasPass(j.id,j.copyIds[1])then
f=f+a:getLastNumById(j.id)
end
end
end
if(f==0)then
if not b then
g.alertSuspend:showAlert(lang("translate_1787"))
end
return
end
return true
end
function sendOneKeySweep(a,b)
g.network:sendMsg("copy_daily.oneKeySweep",function(c)a:onOneKeySweep(c,b)end,{})
end
function onOneKeySweep(a,b,c,d)
local e={}
for f,h in ipairs(b)do
local i,j=h[1],h[2]
local k=a:getLastNumById(i)
g.mainData.dailyCopyData:sweepReduceFightNum(i,k,true)
local l=g.databaseManager.dailyCopyReader.dailyCopyPointReader:getRowById(j)
local m=#l["reward_condition"]
local n=m
local o=l["reward"..n]
o=a:_dealPetBookCopperRate(o)
o=a:getRewardAddPercent(o)
for p=1,k do
g.rewardManager:addRewardsByFixTb(o,false)
end
for q=1,#o do
local r=o[q]
table.insert(e,{r[1],r[2],r[3]*k})
end
end
if not d then
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
end
if(c)then
c()
end
end
function fight(a,b,c,d,e,f)
local h=g.databaseManager.dailyCopyReader:getDailyCopyPointDto(d)
local i=h.rewards
a._lastId=b.id
a._lastCopyId=d
a._hasPass=g.mainData.dailyCopyData:checkCopyPointHasPass(a._lastId,a._lastCopyId)
for j,k in ipairs(i)do
if k[1]==g.priceTypeConst.ITEM then
if g.mainData.bagData:checkBagIsFullByTid(k[2])then
return
end
end
end
g.loadingManager:showDataLoading()
g.network:sendMsg(g.netConst.CS_DAILY_COPY_FIGHT,function(h)a:_fightCb(b,h,c,d,e,f,a._hasPass);g.loadingManager:hideDataLoading()end,{b.id,d})
end
function _fightCb(a,b,c,d,e,f,h,i)
fightProxy:clearData()
fightProxy:setFightData(c)
a:_reduceFightFailedSpend(b.id)
local function j(c,i,j)
g.network:sendMsg(g.netConst.CS_DAILY_COPY_PASS,function(g)a:_fightSuccess(g,b,d,c,e,f,h,j)end,{b.id,e,i})
end
local k=g.databaseManager.dailyCopyReader:getDailyCopyPointDto(e)
local l=g.databaseManager.copyReader:getCopyInfoById(k.copyId)
local m=l._fightInfo
local n=l.attackControls
fightProxy:setFightBaseData({bgPic=m.pic,bgSound=m.music,appearance_type=m.appearance_type,dialog=m.dialog,fightCondition=m.judge
,isJump=i,isShowBarrageBtn=true})
fightProxy:setFightOperateType(n)
g.battleManager:creatFight(g.fightConst.COPY_DAILY,{dto=b,index=d,copyId=k.copyId,successCb=j,isJump=i})
end
function _fightSuccess(a,b,c,d,e,f,h,i,j)
local k=BitArray:new()
k:setDecimal2BitArray(tonumber(b.reward))
local l=g.databaseManager.dailyCopyReader:getDailyCopyPointDto(f)
local m={}
local n=0
local o=k:getBitCount()
for p=1,o do
if k:getBitValueByIndex(p)==1 then
n=n+1
local q=l[string.format("reward%d",p)]
for r,s in ipairs(q)do
m[#m+1]=s
end
end
end
if tonumber(b.is_pass)==1 then
if not g.mainData.dailyCopyData:passCopyPoint(c.id,f)then
g.mainData.dailyCopyData:reduceFightNum(c.id,1)
end
else
if n>0 then
g.mainData.dailyCopyData:reduceFightNum(c.id,1)
end
end
m=a:_overlapRewards(m)
m=a:_dealPetBookCopperRate(m)
m=a:getRewardAddPercent(m)
local t=CopyAccountDto:new()
t.type=CopyAccountDto.TYPE_DAILY_COPY
if n>0 then
if c.resultType==1 then
t.drop=m
else
t.drop=m
end
if j.type==1 then
t.hp=j.value
elseif j.type==2 then
t.enemyHp=j.value
elseif j.type==3 then
t.round=j.value
elseif j.type==4 then
t.enemyDamage=j.value
end
g.rewardManager:addRewardsByFixTb(m,false)
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=t})
else
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=t})
end
a:_doBack(h,i)
end
function _dealPetBookCopperRate(a,b)
local c=1+g.mainData.petBookData:getOutput(3)/10000
local d={}
for e,f in ipairs(b)do
if f[1]==g.priceTypeConst.COPPER then
d[e]={f[1],f[2],f[3]*c}
else
d[e]={f[1],f[2],f[3]}
end
end
return d
end
function getRewardAddPercent(a,b)
local c=0
local d=0
if g.mainData.activityBackData:isBackOpen()then
d=g.mainData.activityBackData:getBackPrivilegeById(g.activityBackConst.ACTIVITY_BACK_1)
end
local e=g.databaseManager.vipReader:getDailyCopyAddPercent(g.mainData.userdata.vip)/10000
if d>0 then
c=d+e
else
c=e+1
end
local f={}
if c>0 then
for h,i in ipairs(b)do
f[h]={i[1],i[2],math.floor(i[3]*c)}
end
else
f=b
end
return f
end
function checkDailyCopyPointHasOpen(a,b,c)
local d=g.databaseManager.dailyCopyReader:getDailyCopyPointDto(c)
local e=g.mainData.userdata.level
if e<d.openLevel then
return false
end
if d.foreId then return g.mainData.dailyCopyData:checkCopyPointHasPass(b,d.foreId)end
return true
end
function _overlapRewards(a,b)
local c={}
for d,e in ipairs(b)do
local f=true
for g,h in ipairs(c)do
if h[1]==e[1]and h[2]==e[2]then
f=false
h[3]=h[3]+e[3]
break
end
end
if f then
c[#c+1]={e[1],e[2],e[3]}
end
end
return c
end
function _groupDrop(a,b)
local c={}
for d,e in pairs(b)do
c[#c+1]={e.type,e.id,e.count}
end
return c
end
_B(_M,"_reduceFightFailedSpend",36)
function getLastNumById(a,b)return g.mainData.dailyCopyData:getLastNumById(b)end
function getBuyNumById(a,b)return g.mainData.dailyCopyData:getBuyNumById(b)end
function getFc(a)return g.mainData.heroFormationData:getFc()end
_B(_M,"_doBack",1266)
function essentialData(a)return{g.mainData.heroFormationData,g.mainData.userdata}end
_ins=nil
_B(_M,"ins",951)
function checkIsSweep(a)
local b=0
local c=a:getAllDailyCopyDto()
for d,e in ipairs(c)do
if a:checkHasOnWeekDay(e.openDays)then
if g.mainData.dailyCopyData:checkCopyPointHasPass(e.id,e.copyIds[1])then
b=b+a:getLastNumById(e.id)
end
end
end
if(b==0)then
return false
else
return true
end
end end)
_R("game/modules/copy/dailyCopy/DailyCopySelectListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
CopyNote=_RC"CopyNote"
proxy=_RM("copy.dailyCopy.DailyCopyProxy"):ins()
function ctor(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_dailyCell")
a:addChild(a._layout)
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
a._nameLbl=a._layout:getUIByName("Label_title")
g.util.addLabelStroke(a._nameLbl,ccc3(0x5c,0x33,0x20),1)
a._noOpenLbl=a._layout:getUIByName("Label_close")
g.util.addLabelStroke(a._noOpenLbl,ccc3(0x5c,0x33,0x20))
a._openPanel=a._layout:getUIByName("Panel_open")
a._bgImg=a._layout:getUIByName("Image_cellBg")
a._iconImg=a._layout:getUIByName("Image_head")
a:_initRedPoint()
end
function _initRedPoint(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
local c=a._layout:getSize()
local d=ccp(c.width-12,c.height-20)
a._redPoint=ImageView:create()
a._redPoint:loadTexture(b)
a._redPoint:setPosition(d)
a._layout:addChild(a._redPoint)
end
function _resetRedPoint(a)
a._redPoint:setVisible(g.mainData.dailyCopyData:hasDailyCopyRedPointById(a._dto.id))
end
function _createTabSound(a)
local b={}
b["Panel_30"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function _createEvents(a)
local b={}
b["Panel_30"]=function()a:_clickHandler()end
return b
end
function _clickHandler(a)
if g.mainData.userdata.level>=a._dto.openLevel and(not a._dto.openSwitchNode or g.mainData.openSwitchData:isAlreadyOpen(a._dto.openSwitchNode))then
if proxy:checkHasOnWeekDay(a._dto.openDays)then
a:cellSelectedBySelf()
sendNotification(CopyNote.DAILY_COPY_CHAPTER_SELECTED,{dto=a._dto,index=a._index})
end
else
end
end
function setData(a,b,c)
super.setData(a,b,c)
a._index=c
a._dto=b
a:_refreshLayout()
a:_resetRedPoint()
end
function _refreshLayout(a)
a._nameLbl:setText(a._dto.name)
if a._dto.icon then
a._iconImg:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,a._dto.icon))
end
if g.mainData.userdata.level>=a._dto.openLevel and(not a._dto.openSwitchNod or g.mainData.openSwitchData:isAlreadyOpen(a._dto.openSwitchNode))then
if not proxy:checkHasOnWeekDay(a._dto.openDays)then
a._noOpenLbl:setText(string.format(lang("shen_74"),a:_groupDaysInfo(a._dto.openDays)))
a:_resetNoOpenLayout()
else
a._noOpenLbl:setText("")
a._openPanel:setVisible(true)
if a._isSelected then
a:setSelected()
else
a:cancelSelected()
end
end
else
if a._dto.openSwitchNode then
a._noOpenLbl:setText(g.databaseManager.openSwitchReader:preOpenDes(a._dto.openSwitchNode))
else
a._noOpenLbl:setText(string.format(lang("shen_60"),a._dto.openLevel))
end
a:_resetNoOpenLayout()
end
end
function _resetNoOpenLayout(a)
a._openPanel:setVisible(false)
a._bgImg:loadTexture(string.format("%s%s.png",g.resPathConst.UI_COPY,"cuplicate_dailyClose"))
end
function setSelected(a,b)
a._isSelected=true
a._nameLbl:setColor(ccc3(0xFF,0xF8,0xD0))
a._bgImg:loadTexture(string.format("%s%s.png",g.resPathConst.UI_COPY,"cuplicate_dailySelect"))
end
function cancelSelected(a)
a._isSelected=false
a._nameLbl:setColor(ccc3(0xFF,0xC8,0x5C))
a._bgImg:loadTexture(string.format("%s%s.png",g.resPathConst.UI_COPY,"cuplicate_dailyOpen"))
end
function _groupDaysInfo(a,b)
local c=nil
local d=nil
for e=1,#b do
local f=b[e]
if f==0 then
d=7
else
if c then
c=string.format("%s,%s",c,tostring(f))
else
c=tostring(f)
end
end
end
if d then
if c then
c=string.format("%s,%s",c,tostring(d))
else
c=d
end
end
return c
end
_B(_M,"dispose",224) end)
_R("game/modules/copy/dailyCopy/DailyCopyUnlockPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListItem=_RM"copy.dailyCopy.DailyCopyListItem"
proxy=_RM("copy.dailyCopy.DailyCopyProxy"):ins()
MOTION_URL="copy/xinnandujiesuo_TX"
function ctor(a,b,c)
g.assetManager:loadRes(MOTION_URL)
super.ctor(a,b)
a._cb=c.cb
a._dailyDto=g.databaseManager.dailyCopyReader:getDailyCopyDto(c.id)
a._dto=g.databaseManager.dailyCopyReader:getDailyCopyPointDto(c.copyId)
a._nextDto=nil
if a._dto.nextId then
a._nextDto=g.databaseManager.dailyCopyReader:getDailyCopyPointDto(a._dto.nextId)
end
end
function showFinished(a)
super.showFinished(a)
if a._nextDto then
if proxy:checkDailyCopyPointHasOpen(a._dailyDto.id,a._nextDto.id)then
a:_initLayout()
a:_starMotion()
else
a:_showTips()
end
else
a:_showTips()
end
end
function _showTips(a)
a:_initLayout()
local b=a._layout:getUIByName("Label_diaoluo")
b:setText(lang("shen_75"))
b=a._layout:getUIByName("Label_drop")
b:setColor(ccc3(0xff,0,0))
if a._nextDto then
local c=g.databaseManager.dailyCopyReader:getDailyCopyPointDto(a._nextDto.id)
b:setText(string.format(lang("shen_60"),c.openLevel))
else
b:setText(lang("shen_76"))
end
a._jiesuoLbl=a._layout:getUIByName("Label_jiesuo")
a._titleImg=a._layout:getUIByName("Image_word")
a._titleImg:loadTexture(string.format("%spublic_word_tongguanfuli.png",g.resPathConst.PublicWordSource))
a._jiesuoLbl:setText(lang("shen_77"))
a._nextDifficultLbl:setText("")
a:_starMotion()
end
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_lock")
a:addWidget(a._layout)
a._nextDifficultLbl=a._layout:getUIByName("Label_difficulty")
a._nextDropLbl=a._layout:getUIByName("Label_drop")
a._nextNewImg=a._layout:getUIByName("Image_new1")
a._iconPanel=a._layout:getUIByName("Panel_location1")
a._iconImg=ImageView:create()
a._iconPanel:addChild(a._iconImg)
a._iconImg:setAnchorPoint(ccp(0,0))
a._difficultLbl=a._layout:getUIByName("Label_difficulty2")
if a._nextDto then
a._nextDifficultLbl:setText(a._nextDto.difficultName..lang("shen_78"))
a._nextDropLbl:setText(a._nextDto.newDropWord)
else
a._nextNewImg:setVisible(false)
a._nextDifficultLbl:setText(lang("nothing"))
a._nextDropLbl:setText(lang("nothing"))
end
if a._dailyDto.icon then
a._iconImg:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,a._dailyDto.icon))
else
a._iconImg:setVisible(false)
end
a._difficultLbl:setText(a._dto.difficultName..lang("shen_78"))
a._movePanel1=a._layout:getUIByName("Panel_1")
a._movePanel2=a._layout:getUIByName("Panel_2")
a._newImg1=a._layout:getUIByName("Image_new1")
a._newImg2=a._layout:getUIByName("Image_new2")
a._armaturePanel=a._layout:getUIByName("Panel_cut")
a._bgImg=a._layout:getUIByName("Image_bg")
a:setBlackBg()
end
function _starMotion(a)
g.uiEffectUtil:playScaleToAndFadeIn(a._bgImg,1,7,0.8,1.2)
local function b()
AudioEngine.playEffectByID(g.soundConst.SOUND_BOSS_WORD_SHOW)
end
g.uiEffectUtil:playArmature("xinnandujiesuo_TX","xinnandujiesuo_TX",ccp(a._armaturePanel:getSize().width/2,0),14,a._armaturePanel,nil,nil,b)
a:_move1Motion()
a:_move2Motion()
a._newImg1:setOpacity(0.2)
g.uiEffectUtil:playScaleToAndFadeInThenScaleTo(a._newImg1,36,41,4.88,0.81,45,1)
a._newImg2:setOpacity(0.2)
g.uiEffectUtil:playScaleToAndFadeInThenScaleTo(a._newImg2,42,47,4.88,0.81,51,1)
local c=CCArray:create()
c:addObject(CCDelayTime:create(51/60))
c:addObject(CCCallFunc:create(function()a:setOutSideClose(true,true)end))
a:runAction(CCSequence:create(c))
end
function _move1Motion(a)
local b=a._movePanel1
b:setVisible(false)
local c=b:getPositionX()
local d=b:getPositionY()
b:setPositionX(c-(176+102+30+26+13+7-38))
local e=CCArray:create()
e:addObject(CCDelayTime:create(8/60))
e:addObject(CCCallFunc:create(function()b:setVisible(true)end))
e:addObject(CCMoveTo:create((6)/60,ccp(c-(102+30+26+13+7-38),d)))
e:addObject(CCMoveTo:create((4)/60,ccp(c-(30+26+13+7-38),d)))
e:addObject(CCMoveTo:create((2)/60,ccp(c-(26+13+7-38),d)))
e:addObject(CCMoveTo:create((2)/60,ccp(c-(13+7-38),d)))
e:addObject(CCMoveTo:create((2)/60,ccp(c-(7-38),d)))
e:addObject(CCMoveTo:create((9)/60,ccp(c,d)))
b:runAction(CCSequence:create(e))
end
function _move2Motion(a)
local b=a._movePanel2
local c=b:getPositionX()
local d=b:getPositionY()
b:setPositionX(c-(173+68+62+27+12+7-33))
local e=CCArray:create()
e:addObject(CCCallFunc:create(function()b:setVisible(true)end))
e:addObject(CCMoveTo:create((10)/60,ccp(c-(68+62+27+12+7-33),d)))
e:addObject(CCMoveTo:create((3)/60,ccp(c-(62+27+12+7-33),d)))
e:addObject(CCMoveTo:create((2)/60,ccp(c-(27+12+7-33),d)))
e:addObject(CCMoveTo:create((2)/60,ccp(c-(12+7-33),d)))
e:addObject(CCMoveTo:create((2)/60,ccp(c-(7-33),d)))
e:addObject(CCMoveTo:create((9)/60,ccp(c,d)))
b:runAction(CCSequence:create(e))
end
function clear(a)
g.assetManager:removeRes(MOTION_URL)
if a._cb then
a._cb()
end
super.clear(a)
end
function getName(a)return g.panelNameConst.dailyCopyUnlockPanel end end)
