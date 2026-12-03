local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/arena/ArenaDuelItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ArenaProxy=_RM("arena.ArenaProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TemplateItem=_RS"item.TemplateItem"
HeadIcon=_RU"headIcon.headIcon"
RANK_COLOR_CONST={
"930000",
"043cc9",
"2b6528"
}
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_arena_duelItem")
a:addChild(a.panel)
a.bgImg=a.panel:getUIByName("Image_bg")
a.rankBg1Img=a.panel:getUIByName("Image_rank_bg1")
a.rankBg2Img=a.panel:getUIByName("Image_rank_bg2")
a.rank1Lab=a.panel:getUIByName("Label_rank1")
a.ming1Lab=a.panel:getUIByName("Label_lMing1")
a.rank2Lab=a.panel:getUIByName("Label_rank2")
a.ming2Lab=a.panel:getUIByName("Label_lMing2")
a.head1Pnl=a.panel:getUIByName("Panel_head1")
a.head2Pnl=a.panel:getUIByName("Panel_head2")
a.vipBg1Pnl=a.panel:getUIByName("Panel_vipBg1")
a.vipBg2Pnl=a.panel:getUIByName("Panel_vipBg2")
a.name1Lab=a.panel:getUIByName("Label_name1")
a.name2Lab=a.panel:getUIByName("Label_name2")
a.FC1Lab=a.panel:getUIByName("Label_fightNum1")
a.FC2Lab=a.panel:getUIByName("Label_fightNum2")
a.reportBtn=a.panel:getUIByName("Button_report")
a.vip1Lab=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-2)
a.vipBg1Pnl:addChild(a.vip1Lab)
a.vip1Lab:setPosition(ccp(-5,-3))
a.vip2Lab=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-2)
a.vipBg2Pnl:addChild(a.vip2Lab)
a.vip2Lab:setPosition(ccp(-5,-3))
end
function setData(a,b,c)
super.setData(a,b,c)
if a.head1Img then
a.head1Img:dispose()
a.head2Img:dispose()
a.head1Img:removeFromParentAndCleanup(true)
a.head2Img:removeFromParentAndCleanup(true)
a.head1Img=nil
a.head2Img=nil
end
if a.reportText then
a.reportText:removeFromParentAndCleanup(true)
a.reportText=nil
end
a.name1Lab:setText(b.attack_name)
a.name2Lab:setText(b.defend_name)
a.name1Lab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.attack_quality)))
a.name2Lab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.defend_quality)))
a:createReportText(b)
local d,e
if b.defend_position<3 then
d=b.defend_position
else
d=3
end
if b.attack_position<3 then
e=b.attack_position
else
e=3
end
a.rankBg1Img:loadTexture(string.format("%sbg/public_bg_rank%d.png",g.resPathConst.PublicSource,d))
a.rankBg2Img:loadTexture(string.format("%sbg/public_bg_rank%d.png",g.resPathConst.PublicSource,e))
a.rank1Lab:setText(b.defend_position)
a.rank2Lab:setText(b.attack_position)
g.util.addLabelStrokeHex(a.rank1Lab,RANK_COLOR_CONST[d],2)
g.util.addLabelStrokeHex(a.ming1Lab,RANK_COLOR_CONST[d],2)
g.util.addLabelStrokeHex(a.rank2Lab,RANK_COLOR_CONST[e],2)
g.util.addLabelStrokeHex(a.ming2Lab,RANK_COLOR_CONST[e],2)
a.vip1Lab:setText(b.attack_vip)
a.vip2Lab:setText(b.defend_vip)
a.FC1Lab:setText(b.attack_fight_force)
a.FC2Lab:setText(b.defend_fight_force)
local f=HeadIcon:new()
local h={
utid=b.attack_utid,
size=80,
quality=b.attack_quality,
fashionId=b.attack_dress_id,
frameId=b.attack_avatar_id,
}
f:setData(h)
a.head1Pnl:addChild(f)
a.head1Img=f
local i=HeadIcon:new()
local j={
utid=b.defend_utid,
size=80,
quality=b.defend_quality,
fashionId=b.defend_dress_id,
frameId=b.defend_avatar_id,
}
i:setData(j)
a.head2Pnl:addChild(i)
a.head2Img=i
local k=function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
elseif c==TOUCH_EVENT_ENDED then
g.battleManager:playFightReport({fightReportId=a.data.attack_replay})
end
end
a.reportBtn:addTouchEventListener(k)
end
function dispose(a)
if a.head1Img then
a.head1Img:dispose()
a.head2Img:dispose()
a.head1Img:removeFromParentAndCleanup(true)
a.head2Img:removeFromParentAndCleanup(true)
a.head1Img=nil
a.head2Img=nil
end
if a.reportText then
a.reportText:removeFromParentAndCleanup(true)
a.reportText=nil
end
super.dispose(a)
end
function createReportText(a,b)
local c=g.richTextConst
local d={}
local e
local f=string.format(lang("arena_1"),
g.qualityColourConst.getColorStrByQid(b.attack_quality),b.attack_name,
g.qualityColourConst.getColorStrByQid(b.defend_quality),b.defend_name
)
local h=g.richTextUtil:hypertextToTable(f)
e={}
local i=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-2)
i:setText(b.defend_position)
i:setPosition(ccp(0,2))
i:setScale(1.3)
local j=Layout:create()
j:setSize(CCSizeMake(20,26))
j:addChild(i)
e={
type=c.TYPE_CUSTOM,
node=j
}
table.insert(h,e)
e={}
e.text=lang("arena_2")
table.insert(h,e)
local k={fontSize=22,color=ccc3(0xff,0xc8,0x5c)}
a.reportText=g.richTextUtil:createRichTextFromTable(h,nil,k)
a.panel:addChild(a.reportText)
a.reportText:setAnchorPoint(ccp(0,0.5))
a.reportText:setPosition(ccp(35,27))
end end)
_R("game/modules/arena/ArenaDuelPanel",function(...) module(...,_SU"BasePanel",_PS)
ArenaProxy=_RM("arena.ArenaProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArenaDuelItem=_RM"arena.ArenaDuelItem"
function ctor(a,b,c)
super.ctor(a,b)
a.initData=c
function cb()
a:initPanel()
end
ArenaProxy:getTopReports(cb)
end
function initPanel(a)
a:setBlackBg()
a.panel=g.baseJsonUI:new("UI_arena_duel")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
local b=a.panel:getUIByName("Image_empty")
local c=a.panel:getUIByName("Panel_empty")
local d=a.panel:getUIByName("ListView_report")
d:setDirection(1)
d:setTouchEnabled(true)
d:setBounceEnabled(true)
a.reportLVA=ListViewWithBaseCellAdapter:new()
a.reportLVA:regUI(d,ArenaDuelItem,160,10,1,915,0)
if next(ArenaProxy._mainData.topReports)then
c:setVisible(false)
a.reportLVA:resetData(ArenaProxy._mainData.topReports)
else
local e=g.databaseManager.pictureOffsetReader:getPictureInfoById(70000)
b:loadTexture(e.url)
b:setScaleX(e.scaleX)
b:setScaleY(e.scaleY)
b:setPosition(ccp(e.x,e.y))
end
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabEvent",2609,"createTabSound",1930)
function getName(a)return g.panelNameConst.arenaDuelPanel end
function clear(a)
ArenaProxy._mainData.topReports=nil
if a.reportLVA then
a.reportLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/arena/ArenaHighPositionPanel",function(...) module(...,_SU"BasePanel",_PS)
ArenaProxy=_RM("arena.ArenaProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UIEffectUtil=_RU"UIEffectUtil"
FrameRate=UIEffectUtil.FrameRate
ARM_PATH="arena/"
PAIMING_UP_ARM="paimingtupoTX_up"
PAIMING_DOWN_ARM="paimingtupoTX_guang"
POSCONST={circleLight={0,153}}
function ctor(a,b,c)super.ctor(a,b)a.initData=c end
function showFinished(a)a:initPanel()a:regGuide()end
function initPanel(a)
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,PAIMING_UP_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,PAIMING_DOWN_ARM))
a.panel=g.baseJsonUI:new("UI_arena_highPosition")
a:addWidget(a.panel)
a:initComp()
a:initMotions()
AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_BREAKOUT)
a:startMotions()
end
function initComp(a)
a.breakToLab=a.panel:getUIByName("Label_breakTo")
a.upLab=a.panel:getUIByName("Label_up")
a.reward=a.panel:getUIByName("Label_reward")
a.bgImage=a.panel:getUIByName("Image_bg")
a.breakToLab:setText(a.initData.newHistoryPos)
a.upLab:setText(a.initData.oldHistoryPos-a.initData.newHistoryPos)
a.reward:setText(a.initData.reward)
end
function initMotions(a)
a.upUIPnl=a.panel:getUIByName("Panel_upUI")
a.titleBgPnl=a.panel:getUIByName("Panel_titleBg")
a.lBreakToImg=a.panel:getUIByName("Image_lBreakTo")
a.lUpLab=a.panel:getUIByName("Label_lUp")
a.upImg=a.panel:getUIByName("Image_up")
a.lRewardLab=a.panel:getUIByName("Label_lReward")
a.bgImage:setVisible(false)
a.titleBgPnl:setVisible(false)
a.lBreakToImg:setVisible(false)
a.lUpLab:setVisible(false)
a.lRewardLab:setVisible(false)
a.breakToLab:setVisible(false)
a.upLab:setVisible(false)
a.reward:setVisible(false)
end
function startMotions(a)
UIEffectUtil:playFadeIn(a.bgImage,1,9)
UIEffectUtil:playFadeIn(a.titleBgPnl,1,9)
UIEffectUtil:playFadeInAndMoveBy(a.lBreakToImg,25,35,200)
UIEffectUtil:playFadeInAndMoveBy(a.lUpLab,40,49,200)
UIEffectUtil:playFadeInAndMoveBy(a.lRewardLab,50,60,200)
UIEffectUtil:playScaleBy2(a.breakToLab,2,0.5,38,40,44)
UIEffectUtil:playMoveBy2(a.upImg,{x=0,y=7},{x=0,y=-7},51,86,119)
local b
b=function()
a:startArmUp()
end
UIEffectUtil:delayDoCallback(a.panel,10,b)
b=function()
a:startArmDown()
end
UIEffectUtil:delayDoCallback(a.panel,14,b)
b=function()
a.breakToLab:setVisible(true)
end
UIEffectUtil:delayDoCallback(a.panel,38,b)
b=function()
a.upLab:setVisible(true)
end
UIEffectUtil:delayDoCallback(a.panel,48,b)
b=function()
a.reward:setVisible(true)
end
UIEffectUtil:delayDoCallback(a.panel,59,b)
UIEffectUtil:delayDoCallback(a.panel,130,function()a:close()end)
end
function startArmUp(a)
a.armatureUp=CCArmature:create(PAIMING_UP_ARM)
local b=a.armatureUp:getAnimation()
b:play(PAIMING_UP_ARM)
a.titleBgPnl:addNode(a.armatureUp)
a.armatureUp:setPosition(ccp(0,18))
end
function startArmDown(a)
a.armatureDown=CCArmature:create(PAIMING_DOWN_ARM)
a.armatureDown:setScaleY(0.8)
local b=a.armatureDown:getAnimation()
b:play(PAIMING_DOWN_ARM)
local c=CCDrawNode:create()
c:setPosition(ccp(0,0))
local d={ccp(-200,0),ccp(200,0),ccp(200,200),ccp(-200,200)}
c:drawPolygon(d,4,ccc4f(1,0,0,0.5),1,ccc4f(0,0,1,1))
a.shineArma=CCClippingNode:create()
a.shineArma:setStencil(c)
a.shineArma:addChild(a.armatureDown,2)
a.bgImage:addNode(a.shineArma)
a.shineArma:setPosition(ccp(POSCONST.circleLight[1],POSCONST.circleLight[2]))
end
function getName(a)return g.panelNameConst.arenaHighPositionPanel end
function clear(a)
a:nextGuide()
a:unregGuide()
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,PAIMING_UP_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,PAIMING_DOWN_ARM))
super.clear(a)
end
function getGuideName(a)return"ArenaHighPositionPanel"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
return
end
end
_B(_M,"_guideLogic",7722,"guideClear",108) end)
_R("game/modules/arena/ArenaMChallengeItem",function(...) module(...,_SU"BaseListViewCell",_PS)ArenaProxy=_RM("arena.ArenaProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"UIEffectUtil=require"ui.UIEffectUtil"TemplateItem=_RS"item.TemplateItem"
function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new"UI_arena_fiveBattleItem"a:addChild(a.panel)a.orderLab=a.panel:getUIByName"Label_order"a.bgImg=a.panel:getUIByName"Image_bg"a.failImg=a.panel:getUIByName"Image_fail"a.copper=a.panel:getUIByName"Label_copper"a.arenaToken=a.panel:getUIByName"Label_arenaToken"a.JXS=a.panel:getUIByName"Label_jiangXingShi"a.copperPnl=a.panel:getUIByName"Panel_copper"a.arenaTokenPnl=a.panel:getUIByName"Panel_arenaToken"a.JXSPnl=a.panel:getUIByName"Panel_jiangXingShi"a.itemPnl=a.panel:getUIByName"Panel_item"g.util.addLabelStrokeHex(a.orderLab,"7a0700",1)a.itemIcons={}end
function setData(a,b,c)for d,e in ipairs(a.itemIcons or{})do if not tolua.isnull(e)then e:removeFromParentAndCleanup(true)end end a.itemIcons={}local f=(b and b.rewards)or{copper=0,arenaToken=0,JXSNum=0}a.copper:setText(f.copper or 0)a.arenaToken:setText(f.arenaToken or 0)a.JXS:setText(f.JXSNum or 0)if b and(b.draw or(b.drop and#b.drop>0))then a.failImg:setVisible(false)if b.drop and#b.drop>0 then a:addItem(b.drop)end else a.failImg:setVisible(true)end a.orderLab:setText(string.format(lang"arena_5",c))if a._isShowMotion then a._isShowMotion=false end end
function addItem(a,b)local c local d=#b for e,f in ipairs(b)do c=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)a.itemIcons[e]=c c:setPosition(ccp(55*(d-1)-110*(e-1),0))a.itemPnl:addChild(c)end end
function playShowUpMotion(a)a.copperPnl:stopAllActions()a.arenaTokenPnl:stopAllActions()a.JXSPnl:stopAllActions()a.itemPnl:stopAllActions()a.copperPnl:setOpacity(255)a.arenaTokenPnl:setOpacity(255)a.JXSPnl:setOpacity(255)a.itemPnl:setOpacity(255)a.copperPnl:setVisible(true)a.arenaTokenPnl:setVisible(true)a.JXSPnl:setVisible(true)a.itemPnl:setVisible(true)end
function clearData(a)a.copperPnl:stopAllActions()a.arenaTokenPnl:stopAllActions()a.JXSPnl:stopAllActions()a.itemPnl:stopAllActions()a.copperPnl:setVisible(true)a.arenaTokenPnl:setVisible(true)a.JXSPnl:setVisible(true)a.itemPnl:setVisible(true)a.itemPnl:setOpacity(255)for b,c in ipairs(a.itemIcons)do c:removeFromParentAndCleanup(true)end a.itemIcons={}super.clearData(a)end
function dispose(a)for b,c in ipairs(a.itemIcons)do c:removeFromParentAndCleanup(true)end a.itemIcons={}super.dispose(a)end
_B(_M,"showMotion",558) end)
_R("game/modules/arena/ArenaMChallengePanel",function(...) module(...,_SU"BasePanel",_PS)ArenaProxy=_RM("arena.ArenaProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ArenaMChallengeItem=_RM"arena.ArenaMChallengeItem"
function ctor(a,b,c)super.ctor(a,b)a.initData=c a:initPanel()a:regNote()end
function regNote(a)regNotification(g.noteConst.ARENA_STOP_QUICK_CHALLENGE,a.onStopQuickChallenge,a)regNotification(g.noteConst.ARENA_ADD_QUICK_REPORT,a.onAddQuickReport,a)end
function removeNote(a)removeNotification(g.noteConst.ARENA_STOP_QUICK_CHALLENGE,a)removeNotification(g.noteConst.ARENA_ADD_QUICK_REPORT,a)end
function addNoter(a)a:regNote()end
_B(_M,"removeNoter",166)
function initPanel(a)a:setBlackBg()a.panel=g.baseJsonUI:new"UI_arena_fiveBattle"a:addWidget(a.panel)a:initComp()end
function _bindStopBtn(a)if not a.confirmBtn or tolua.isnull(a.confirmBtn)then return end a.confirmBtn:setTitleText(lang"translate_843")a.confirmBtn:addTouchEventListener(function(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)elseif b==TOUCH_EVENT_ENDED then ArenaProxy:stopQuickChallenge()end end)end
function _bindConfirmCloseBtn(a)a:setOutSideClose(true,true)if not a.confirmBtn or tolua.isnull(a.confirmBtn)then return end a.confirmBtn:setTitleText(lang"arena_6")a.confirmBtn:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)elseif c==TOUCH_EVENT_ENDED then a:close()end end)end
function initComp(a)a.confirmBtn=a.panel:getUIByName"Button_confirm"local b=a.panel:getUIByName"ListView_main"a.confirmBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)b:setDirection(1)b:setTouchEnabled(true)b:setBounceEnabled(true)a.reportLVA=ListViewWithBaseCellAdapter:new()a.reportLVA:regUI(b,ArenaMChallengeItem,180,10,1,522,0)a.reportLVA:regCellCreater(a._createListViewCell,a)a.reportLVA:resetData{}a.dataLen=0 a._stopped=false a:_bindStopBtn()end
function reOpen(a,b)a.initData=b a:clearRootLayout()a._stopped=false a.dataLen=0 if a.reportLVA then a.reportLVA:resetData{}end a:_bindStopBtn()a:regNote()end
function onAddQuickReport(a,b)local c=b and b.data and b.data.report if not c or not a.reportLVA then return end a.dataLen=(a.dataLen or 0)+1 if a.dataLen>2 then a.reportLVA:addData(c,false)a.reportLVA:jumpToPercent(100)else a.reportLVA:addData(c)end if ArenaProxy and ArenaProxy._tmpData and not ArenaProxy._tmpData.canQuickChallenge then a:onStopQuickChallenge()end end
function onStopQuickChallenge(a,b)a._stopped=true a:_bindConfirmCloseBtn()end
function getName(a)return g.panelNameConst.arenaMChallengePanel end
function clear(a)a:removeNote()if a.reportLVA then a.reportLVA:dispose()end if ArenaProxy and ArenaProxy._tmpData and ArenaProxy._tmpData.canQuickChallenge then ArenaProxy:stopQuickChallenge()end super.clear(a)end
function _createListViewCell(a,b,c)local d=ArenaMChallengeItem local e=a.reportLVA:getCellByCellTypeFromPool"ArenaMChallengeItem"if e~=nil then a:checkCellMotion(b,e)return e end e=d:new()e:setCellType"ArenaMChallengeItem"a:checkCellMotion(b,e)return e end
_B(_M,"checkCellMotion",948) end)
_R("game/modules/arena/ArenaNumRewardItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ArenaData=g.mainData.arenaData
NUM_REWARD_DIFF=ArenaData.NUM_REWARD_DIFF
ArenaProxy=_RM("arena.ArenaProxy"):ins()
POS_CONST={60,66}
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_rebel_reward_item")
a:addChild(a.panel)
a.bgImg=a.panel:getUIByName("Image_bg")
a.nameLab=a.panel:getUIByName("Label_name")
a.explainLab=a.panel:getUIByName("Label_explain")
a.getBtn=a.panel:getUIByName("Button_get")
a.gottenImg=a.panel:getUIByName("Image_gotten")
a.getBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
end
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
local d=g.databaseManager.arenaConfigReader:getRowById(1)
local e=b[1]
local f=d.challenge_reward[e]
a.rewardIcon=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
local h=g.priceIconFactory:getNameByTable(f)
local i=g.priceIconFactory:getPriceQualityByTypeAndID(f[1],f[2])
a.rewardIcon:setAnchorPoint(ccp(0.5,0.5))
a.rewardIcon:setPosition(ccp(POS_CONST[1],POS_CONST[2]))
a.bgImg:addChild(a.rewardIcon)
a.nameLab:setText(h)
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(i)))
if b[2]==1 then
a.gottenImg:setVisible(true)
a.getBtn:setVisible(false)
else
a.gottenImg:setVisible(false)
a.getBtn:setVisible(true)
if ArenaData:canGetNumReward(e)then
g.util:shader(a.getBtn,0,true)
a.getBtn:setTouchEnabled(true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
else
g.util:shader(a.getBtn,1,true)
a.getBtn:setTouchEnabled(false)
end
end
local j
if e>NUM_REWARD_DIFF then
j=lang("arena_7")
else
j=lang("arena_8")
end
a.explainLab:setText(string.format(j,d.challenge_reward_num[e]))
end
function createTabEvent(a)
local b={}
b["Button_get"]=
function()
ArenaProxy:fetchNumReward(a.data[1],a.index)
end
return b
end
_B(_M,"createTabSound",1945,"clearData",3323) end)
_R("game/modules/arena/ArenaNumRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ArenaProxy=_RM("arena.ArenaProxy"):ins()
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArenaNumRewardItem=_RM"arena.ArenaNumRewardItem"
ArenaData=g.mainData.arenaData
_B(_M,"ctor",2049)
function initPanel(a)
a.panel=g.baseJsonUI:new("UI_arena_challengeNumReward")
a:addWidget(a.panel)
regNotification(g.noteConst.ARENA_FETCH_NUM_REWARD,a.onGetDamageReward,a)
regNotification(g.noteConst.ARENA_REFRESH_REWARD_PANEL,a.onRefreshRewardPanel,a)
a:initComp()
a:setOutSideClose(true)
end
function initComp(a)
a.rewardProcess=ProgressBarWithUI:new(a.panel:getUIByName("ProgressBar_reward"))
a.numLab=a.panel:getUIByName("Label_num")
a.rewardProLab=a.panel:getUIByName("Label_progress")
local b=a.panel:getUIByName("ListView_reward")
b:setDirection(SCROLLVIEW_DIR_VERTICAL)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.rewardLVA=ListViewWithBaseCellAdapter:new()
a.rewardLVA:regUI(b,ArenaNumRewardItem,134,10,1,760,0)
a:onRefreshRewardPanel()
end
function onRefreshRewardPanel(a)
a:onGetDamageReward()
a.numLab:setText(g.util.dealNumToWanStr(ArenaData.attack_num))
end
function onGetDamageReward(a,b)
local c=ArenaData.numRewardData
local d=#c
local e=0
for f=1,d do
if c[f][2]==1 then
e=e+1
end
end
a.rewardProcess:setPercent(e/d*100)
a.rewardProLab:setText(string.format("%d/%d",e,d))
a.rewardLVA:resetData(ArenaData.numRewardData)
end
function getName(a)return g.panelNameConst.arenaNumRewardPanel end
function clear(a)
removeNotification(g.noteConst.ARENA_FETCH_NUM_REWARD,a)
removeNotification(g.noteConst.ARENA_REFRESH_REWARD_PANEL,a)
if a.rewardLVA then
a.rewardLVA:dispose()
end
super.clear(a)
end end)
_R("game/modules/arena/ArenaPlayerItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ActivityArenaRankProxy=_RM"activity.actArenaRank.ActivityArenaRankProxy"
ArenaProxy=_RM("arena.ArenaProxy"):ins()
ArenaData=g.mainData.arenaData
UIEffectUtil=_RU"UIEffectUtil"
FRAME_RATE=UIEffectUtil.FrameRate
TX_SCALE=0.4
WOMAN_ENTRY_UP_ARM="nvzhuchuchangTX_up"
WOMAN_ENTRY_DOWN_ARM="nvzhuchuchangTX_down"
MAN_ENTRY_UP_ARM="nanzhuchuchangTX_up"
MAN_ENTRY_DOWN_ARM="nanzhuchuchangTX_down"
POSCONST={
nameLab={
{x=-68,y=14},
{x=-34,y=14}
},
ZDLLab={
{x=-18,y=-14},
{x=16,y=-14}
},
playerComp={
{x=543,y=13},
{x=918,y=13}
},
dialogLab={
{x=110,y=40},
{x=-110,y=40}
},
dialogImg={
{x=-110,y=-40},
{x=110,y=-40}
},
dialogPnl={
{x=297,y=183},
{x=-110,y=183}
}
}
CONFIG={dialogTime=2}
function ctor(a,b)
super.ctor(a,b)
g.assetManager:loadRes("common/xingyun_xingTX")
g.assetManager:loadRes("common/xingyun_xingTX")
local c=1
if(g.layerManager.is_need_selfAdaptation_bg)then
local d=g.config.designSize
local e=d.width*g.layerManager.selfAdaptation_scaleX
a:setSize(CCSize(e,138))
c=g.layerManager.selfAdaptation_scaleX
else
a:setSize(CCSize(g.config.fixSize.width,138))
end
a.actProxy=ActivityArenaRankProxy:ins()
a.playerPanel=g.baseJsonUI:new("UI_arena_playerItem")
a.playerPanel:setScaleX(c)
a:addChild(a.playerPanel)
a.name=a.playerPanel:getUIByName("Label_name")
a.rank=a.playerPanel:getUIByName("Label_rank")
a.rank2=a.playerPanel:getUIByName("Label_rank2")
a.ZDL=a.playerPanel:getUIByName("Label_ZDL")
a.flag=a.playerPanel:getUIByName("Image_flag")
a.myselfBgImg=a.playerPanel:getUIByName("Image_myselfBg")
a.rank2Image=a.playerPanel:getUIByName("Image_rank2")
a.bg1=a.playerPanel:getUIByName("Image_bg1")
a.bg2=a.playerPanel:getUIByName("Image_bg2")
a.playerComp=a.playerPanel:getUIByName("Panel_playerComp")
a.playerArmaComp=a.playerPanel:getUIByName("Panel_playerArma")
a.challenge5Btn=a.playerPanel:getUIByName("Button_challenge5")
a.qChallengeBtn=a.playerPanel:getUIByName("Button_quickChallenge")
a.dialogLab=a.playerPanel:getUIByName("Label_dialog")
a.dialogImg=a.playerPanel:getUIByName("Image_dialogBg")
a.dialogPnl=a.playerPanel:getUIByName("Panel_dialog")
a.dialogPnl:setVisible(false)
a.actSpecialTag=a.playerPanel:getUIByName("Image_mark")
a.actSpecialTag:setVisible(false)
a.tx=g.uiEffectUtil:playArmature("xingyun_xingTX","xingyun_xingTX",ccp(-2,0),1,a.actSpecialTag)
g.util.addLabelStrokeHex(a.rank,"611b02",1)
g.util.addLabelStrokeHex(a.ZDL,"611b02",1)
g.util.addLabelStrokeHex(a.name,"611b02",1)
a.challenge5Btn:addTouchEventListener(
function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_UI_FUBEN)
elseif c==TOUCH_EVENT_ENDED then
ArenaProxy:startQuickChallenge(a.index,5,false)
end
end
)
a.qChallengeBtn:addTouchEventListener(
function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_UI_FUBEN)
elseif c==TOUCH_EVENT_ENDED then
g.moduleManager.open(g.panelNameConst.arenaQuickChallengePanel,a.index)
end
end
)
end
function setData(a,b,c)
super.setData(a,b,c)
a.index=c
a.isShow=true
local d=g.mainData.userdata
if a.armature then
a.armature:dispose()
if a.armature:getParent()then
a.armature:removeFromParentAndCleanup(true)
end
a.armature=nil
end
a:setZOrder(c)
local e=POSCONST.playerComp[c%2+1]
a.playerComp:setPosition(ccp(e.x,e.y))
local f=b.position
if f<=10 then
a.name:setPosition(ccp(POSCONST.nameLab[1].x,POSCONST.nameLab[1].y))
a.ZDL:setPosition(ccp(POSCONST.ZDLLab[1].x,POSCONST.ZDLLab[1].y))
if f<=3 then
a.rank2:setVisible(false)
else
a.rank2:setVisible(true)
a.rank2:setText(f)
end
a.rank:setVisible(false)
a.rank2Image:setVisible(true)
if f==1 then
a.rank2Image:loadTexture(string.format("%sicon/public_icon_rank1.png",g.resPathConst.PublicSource))
elseif f==2 then
a.rank2Image:loadTexture(string.format("%sicon/public_icon_rank2.png",g.resPathConst.PublicSource))
elseif f==3 then
a.rank2Image:loadTexture(string.format("%sicon/public_icon_rank3.png",g.resPathConst.PublicSource))
else
a.rank2Image:loadTexture(string.format("%sicon/public_icon_rank_common.png",g.resPathConst.PublicSource))
end
if b.uid==d.uid then
a.flag:loadTexture(string.format("%sarena/arena_myTopFlag.png",g.resPathConst.UiSource))
else
a.flag:loadTexture(string.format("%sarena/arena_topFlag.png",g.resPathConst.UiSource))
end
else
a.name:setPosition(ccp(POSCONST.nameLab[2].x,POSCONST.nameLab[2].y))
a.ZDL:setPosition(ccp(POSCONST.ZDLLab[2].x,POSCONST.ZDLLab[2].y))
a.rank:setVisible(true)
a.rank2Image:setVisible(false)
a.rank:setText(f)
if b.uid==d.uid then
a.flag:loadTexture(string.format("%sarena/arena_myFlag.png",g.resPathConst.UiSource))
else
a.flag:loadTexture(string.format("%sarena/arena_normalFlag.png",g.resPathConst.UiSource))
end
end
if b.uid==d.uid then
a.myselfBgImg:setVisible(true)
else
a.myselfBgImg:setVisible(false)
end
if c<5 then
a.bg2:setVisible(false)
a.bg1:loadTexture(string.format("%sarena/arena_mountainBg%d.jpg",g.resPathConst.UiSource,c))
else
a.bg2:setVisible(true)
if c<9 then
a.bg2:loadTexture(string.format("%sarena/arena_wallBg%d.png",g.resPathConst.UiSource,c))
else
a.bg2:loadTexture(string.format("%sarena/arena_wallBg%d.png",g.resPathConst.UiSource,(c+1)%2+9))
end
a.bg1:loadTexture(string.format("%sarena/arena_mountainBg%d.jpg",g.resPathConst.UiSource,(c+3)%4+5))
end
a.name:setText(b.uname)
a.ZDL:setText(g.util.dealNumToWanStr(tonumber(b.fight_force)))
local h=g.databaseManager.heroReader:getInfoById(b.utid)
local i=b.dress_id
local j=(tonumber(b.dress_id)and tonumber(b.dress_id)>0)and g.databaseManager.fashionReader:getRowById(b.dress_id)or nil
local k=(j and j["model"]and h and j["model"][h.sex])or(h and h.model)or 10001
a:addArmature(k,h)
a.playerComp:addTouchEventListener(
function(b,d)
if d==TOUCH_EVENT_BEGAN then
a.playerArmaComp:setScale(1.1)
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
elseif d==TOUCH_EVENT_ENDED then
a.playerArmaComp:setScale(1)
a:_nextGuide()
ArenaProxy:challenge(c)
elseif d==TOUCH_EVENT_CANCELED then
a.playerArmaComp:setScale(1)
end
end
)
if f>ArenaData.position then
if d.level>=g.databaseManager.arenaConfigReader:getRowById(1).arena_quickChallenge_open then
a.challenge5Btn:setVisible(false)
a.qChallengeBtn:setVisible(true)
else
a.challenge5Btn:setVisible(true)
a.qChallengeBtn:setVisible(false)
end
else
a.challenge5Btn:setVisible(false)
a.qChallengeBtn:setVisible(false)
end
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_ARENA_RANK,function()
a:setActSpecialTag(f)
end)
end
function setActSpecialTag(a,b)
local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ARENA_RANK)
local d=b or 999999999
local e=c:getAllIds()
local f=#e
local h=false
local i=string.format("rank%s",a.actProxy:getCurDay()or 1)
for j=#e,1,-1 do
local k=c:getRowById(j)[i]
if d<=k[2]and d>=k[1]then
f=j
if c:getRowById(f).is_specify~=1 then
h=false
else
h=true
end
break
end
end
a.actSpecialTag:setVisible(h)
end
function playDialog(a,b)
data=a.data
index=a.index
local c=POSCONST.dialogLab[index%2+1]
local d=POSCONST.dialogImg[index%2+1]
local e=POSCONST.dialogPnl[index%2+1]
a.dialogLab:setPosition(ccp(c.x,c.y))
a.dialogImg:setPosition(ccp(d.x,d.y))
a.dialogPnl:setPosition(ccp(e.x,e.y))
if index%2==0 then
a.dialogImg:setFlipX(false)
a.dialogImg:setAnchorPoint(ccp(0,0))
else
a.dialogImg:setFlipX(true)
a.dialogImg:setAnchorPoint(ccp(1,0))
end
a.dialogLab:setText(b)
a.dialogPnl:setVisible(true)
a.dialogPnl:setScale(0.7)
local f=CCArray:create()
local g,h
h=CCScaleTo:create(12/FRAME_RATE,1.1)
f:addObject(h)
h=CCScaleTo:create(8/FRAME_RATE,1)
f:addObject(h)
h=CCDelayTime:create(CONFIG.dialogTime)
f:addObject(h)
g=function()
a.dialogPnl:setVisible(false)
end
h=CCCallFunc:create(g)
f:addObject(h)
a.dialogPnl:runAction(CCSequence:create(f))
end
function stopDialog(a)
if a.dialogPnl then
a.dialogPnl:setScale(1)
a.dialogPnl:setVisible(false)
a.dialogPnl:stopAllActions()
end
end
function addArmature(a,b,c)
local d={type=g.modelConst.MT_NPC,motion_id=b,npcData={},is_scale=c.is_scale}
a.armature=g.actionDisplayManager:getActionSprite(d)
a.playerArmaComp:addNode(a.armature,1)
end
function playPlayerChangeTX(a,b)
a.armature:setVisible(false)
local c=g.databaseManager.heroReader:getInfoById(a.data.utid)
t_oldData=g.databaseManager.heroReader:getInfoById(b)
a.oldArmature=g.spineSpriteManager:getHeroSprite(t_oldData.spine_id)
a.oldArmature:setScale(0.9)
a.playerArmaComp:addChild(a.oldArmature)
local d=ImageView:create()
d:loadTexture(string.format("%sicon/public_icon_defeated.png",g.resPathConst.PublicSource))
d:setPosition(ccp(0,50))
a.oldArmature:addChild(d)
d:setScale(4)
d:runAction(CCScaleTo:create(6/FRAME_RATE,1))
AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_DEFEATED)
local e=1
if c.spine_id==1 then
e=g.soundConst.SOUND_ARENA_MAN_POSUP
UIEffectUtil:playArmatureOnce(MAN_ENTRY_UP_ARM,nil,ccp(0,0),25,a.playerArmaComp,2,nil,nil,TX_SCALE)
UIEffectUtil:playArmatureOnce(MAN_ENTRY_DOWN_ARM,nil,ccp(0,0),25,a.playerArmaComp,0,nil,nil,TX_SCALE)
else
e=g.soundConst.SOUND_ARENA_WOMAN_POSUP
UIEffectUtil:playArmatureOnce(WOMAN_ENTRY_UP_ARM,nil,ccp(0,0),25,a.playerArmaComp,2,nil,nil,TX_SCALE)
UIEffectUtil:playArmatureOnce(WOMAN_ENTRY_DOWN_ARM,nil,ccp(0,0),25,a.playerArmaComp,0,nil,nil,TX_SCALE)
end
local f
f=function()
AudioEngine.playEffectByID(e)
end
UIEffectUtil:delayDoCallback(a.playerPanel,25,f)
f=function()
a.oldArmature:setGray()
a.oldArmature:stop()
end
UIEffectUtil:delayDoCallback(a.playerPanel,8,f)
f=function()
local b=ccBezierConfig()
b.controlPoint_1=ccp(-250,500)
b.controlPoint_2=ccp(-750,500)
b.endPosition=ccp(-1000,0)
local c=CCBezierBy:create(28/FRAME_RATE,b)
local d=CCRotateBy:create(28/FRAME_RATE,-360)
a.oldArmature:runAction(CCSpawn:createWithTwoActions(c,d))
end
UIEffectUtil:delayDoCallback(a.playerPanel,29,f)
f=function()
if a.oldArmature then
a.oldArmature:dispose()
if a.oldArmature:getParent()then a.oldArmature:removeFromParentAndCleanup(true)end
a.oldArmature=nil
end
end
UIEffectUtil:delayDoCallback(a.playerPanel,58,f)
f=function()
a.armature:setVisible(true)
a.armature:setCallBack(
function()
a.armature:setCallBack()
a.armature:playArmature(g.fightConst.STAND_)
end
)
a.armature:playArmature(g.fightConst.ENTRY_)
end
UIEffectUtil:delayDoCallback(a.playerPanel,25,f)
end
function clearData(a)
a.isShow=false
a:stopDialog()
super.clearData(a)
end
function dispose(a)
if a.oldArmature then
a.oldArmature:dispose()
a.oldArmature=nil
end
if a.armature then
a.armature:dispose()
a.armature=nil
end
g.assetManager:removeRes("common/xingyun_xingTX")
g.assetManager:removeRes("common/xingyun_xingTX")
super.dispose(a)
end
function getGuideBtn(a)return a.playerComp end
_B(_M,"_nextGuide",2426,"regNextGuideCb",561) end)
_R("game/modules/arena/ArenaProxy",function(...) module(...,_SC"BaseProxy",_PS)
FightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
ArenaData=g.mainData.arenaData
CONFIG={talkInter=10}
_ins=nil;
_B(_M,"ins",1057)
function ctor(a)
super.ctor(a)
g.databaseManager.arenaNPCReader:readAndCache()
g.databaseManager.arenaDialogReader:readAndCache()
end
function essentialData(a)
return{g.mainData.userdata,g.mainData.arenaData,g.mainData.heroFormationData,g.mainData.openSwitchData,g.mainData.configData,g.mainData.shopArenaData}
end
_B(_M,"initData",36,"_isModuleRequestRepeat",8)
function _moduleRequestMethodName(a)return g.netConst.CS_ARENA_ENTARN_ARENA end
function parseData(a,b)
if b==nil then
return
end
if b.ret=="ok"then
a._mainData=b.res
a._tmpData={}
ArenaData.position=a._mainData.position
local c=g.databaseManager.arenaRewardReader:getAllIds()
for d,e in ipairs(c)do
if ArenaData.position<=g.databaseManager.arenaRewardReader:getValueByIdAndKey(e,"rank")[2]then
a._mainData.positionRewardId=e
break
end
end
a:refreshPlayerListView(a._mainData.top10,a._mainData.opponents)
a._dialogTimer=g.timerManager:addTimer(CONFIG.talkInter,a.playerTalk,nil,0,a,nil)
if not g.network.mContext[g.netConst.SC_ARENA_DATA_REFRESH]then
g.network:regPushCallback(g.netConst.SC_ARENA_DATA_REFRESH,function(b)a:onReceiveDataRefresh(b)end)
end
else
g.tipsManager:showTextTips(lang("arena_9"))
end
end
function challenge(a,b)
local c=a._mainData.playerData[b]
local d
if c.uid<=20000 then
d=c.teamId
else
d=0
end
if g.mainData.bagData:bagIsFullByBagTb(ArenaData._configData.use_bag_ids)then
g.alertSuspend:showAlert(lang("arena_10"))
elseif ArenaData:getTimesLeft()<1 then
g.alertSuspend:showAlert(lang("arena_11"))
a:openBuyTimesPanel()
elseif c.position<11 and ArenaData.position>20 then
g.alertSuspend:showAlert(lang("arena_12"))
elseif c.position==ArenaData.position then
g.alertSuspend:showAlert(lang("arena_13"))
else
g.network:sendMsg(g.netConst.CS_ARENA_CHALLENGE,function(c,d)a:onChallenge(c,b)end,{ArenaData.position,c.position,d,c.uname})
end
end
function startQuickChallenge(a,b,c,d)
local e=g.databaseManager.arenaConfigReader:getRowById(1)
if g.mainData.bagData:bagIsFullByBagTb(ArenaData._configData.use_bag_ids)then
g.alertSuspend:showAlert(lang("arena_10"))
elseif g.mainData.userdata.level<g.databaseManager.currentConfigReader:getRowById(1).arena_battle_five_level and(not a:checkChallenge5VIP())then
g.alertSuspend:showAlert(string.format(lang("arena_14"),e.mChallenge_open_lv,e.mChallenge_open_vip))
elseif ArenaData:getTimesLeft()<1 then
g.alertSuspend:showAlert(lang("arena_11"))
a:openBuyTimesPanel()
else
a._tmpData.order=b
a._tmpData.chaNum=c
a._tmpData.quickChallengeNum=0
a._tmpData.canQuickChallenge=true
a._tmpData.bPassFight=d
a._tmpData.quickReport={}
g.moduleManager.open(g.panelNameConst.arenaMChallengePanel)
a:quickChallenge()
end
end
function quickChallenge(a)
a:_clearQuickCTimer()
local b=a._tmpData.order
local c=a._mainData.playerData[b]
local d=(a._tmpData.quickChallengeNum~=0)
g.network:sendMsg(g.netConst.CS_ARENA_QUICK_CHALLENGE,function(c,d)a:onQuickChallenge(c,b)end,{ArenaData.position,c.position,c.uid,a._tmpData.bPassFight},d)
end
function onQuickChallenge(a,b,c)
if b.ret=="ok"then
local d=ArenaData._configData
local e=b.res
local f=g.mainData.userdata.level
if e.result==1 then
ArenaData.win_num=ArenaData.win_num+1
end
e.rewards={}
if f>=d.win_reward_condition_lv or e.result==1 then
e.rewards.exp=d.base_exp+d.lv_exp*f
e.rewards.copper=d.copper_reward*f
e.rewards.arenaToken=d.win_reward[1][3]
e.rewards.JXSNum=d.win_reward[2][3]
else
e.rewards.exp=0
e.rewards.copper=0
e.rewards.arenaToken=d.lose_reward[1][3]
e.rewards.JXSNum=d.lose_reward[2][3]
end
g.mainData.userdata:addArenaCoin(e.rewards.arenaToken)
g.mainData.userdata:addCopper(e.rewards.copper)
g.mainData.heroFormationData:addExp2MajorHero(e.rewards.exp)
ArenaData.attack_num=ArenaData.attack_num+1
ArenaData._redPoint.numReward:clearState()
ArenaData._redPoint.timesLeft:clearState()
sendNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED)
local h={}
local i
if e.draw then
i=g.util:parseDropsToTable(e.draw.real)
g.rewardManager:addRewardsByFixTb(i,false)
h=g.util:mergeTable(h,i)
end
if e.festivalDrop then
i=g.util:parseDropsToTable(e.festivalDrop)
h=g.util:mergeTable(h,i)
end
if e.eggDrop then
i=g.util:parseDropsToTable(e.eggDrop)
h=g.util:mergeTable(h,i)
end
e.drop=h
table.insert(a._tmpData.quickReport,e)
sendNotification(g.noteConst.ARENA_ADD_QUICK_REPORT,{report=e})
a._tmpData.quickChallengeNum=a._tmpData.quickChallengeNum+1
if a._tmpData.quickChallengeNum==a._tmpData.chaNum or not a._tmpData.canQuickChallenge then
a:stopQuickChallenge()
elseif g.mainData.bagData:bagIsFullByBagTb(d.use_bag_ids)then
g.alertSuspend:showAlert(lang("arena_10"))
a:stopQuickChallenge()
elseif ArenaData:getTimesLeft()<1 then
a:stopQuickChallenge()
else
a:quickChallenge()
end
elseif b.ret=="lock"then
g.tipsManager:showTextTips(lang("arena_19"))
elseif b.ret=="position_err"then
elseif b.ret=="opponents_err"then
end
end
function stopQuickChallenge(a)
a:_clearQuickCTimer()
a._tmpData.canQuickChallenge=false
sendNotification(g.noteConst.ARENA_STOP_QUICK_CHALLENGE)
end
function buyChallengeTimes(a,b,c)
g.network:sendMsg(g.netConst.CS_ARENA_BUY_CHALLENGE_TIMES,function(d,e)a:onBuyChallengeTimes(d,b,c)end,{b})
end
function fetchNumReward(a,b,c)
tData=ArenaData._configData
if not ArenaData:canGetNumReward(b)then
g.alertSuspend:showAlert(lang("arena_15"))
elseif g.util:checkBagsFullByRewards({tData.challenge_reward[b]})then
return
else
g.network:sendMsg(g.netConst.CS_ARENA_FETCH_NUM_REWARD,function(d,e)a:onFetchNumReward(d,b,c)end,{b})
end
end
function fetchReward(a)
local b=g.timeUtil:getDateByTime(a._mainData.reward_time)
local c=g.timeUtil:getDateByTime(g.timeManager:getServerTime())
local d
if b.hour>21 then
d=(45-b.hour)*3600-b.min*60-b.sec
else
d=(21-b.hour)*3600-b.min*60-b.sec
end
local e=g.timeManager:getServerTime()-a._mainData.reward_time
if d>e then
g.tipsManager:showTextTips(lang("arena_16"))
else
g.network:sendMsg(g.netConst.CS_ARENA_FETCH_REWARD,function(b)a:onFetchReward(b)end,nil)
end
end
function refreshPlayerList(a)
local b=a:getPlayerRefreshPrice()
if b==0 then
g.network:sendMsg(g.netConst.CS_ARENA_REFRESH_PLAYER_LIST,function(c)a:onRefreshPlayerList(c,b)end,nil)
elseif not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,b,true)then
g.alertSuspend:showAlert(lang("arena_17"))
else
g.alertManager:showAlert(g.alertConst.ALERT_TYPE_QUERY,b,g.priceTypeConst.GOLD,lang("arena_18"),
function(c)
if c then
g.network:sendMsg(g.netConst.CS_ARENA_REFRESH_PLAYER_LIST,function(c)a:onRefreshPlayerList(c,b)end,nil)
end
end
)
end
end
function replay(a,b)
g.network:sendMsg(g.netConst.CS_BATTLE_GETRECORD,function(c)a:onReplay(c,b)end,{b})
end
function getTopReports(a,b)
g.network:sendMsg(g.netConst.CS_ARENA_GET_TOP_REPORTS,function(c)a:onGetTopReports(c,b)end,{})
end
function leaveArena(a)
g.network:sendMsg(g.netConst.CS_ARENA_LEAVE_ARENA,function(b)a:onLeaveArena(b)end,{})
end
function onReceiveDataRefresh(a,b)
ArenaData.position=b.position
a:refreshPlayerListView(b.top10,b.opponents)
sendNotification(g.noteConst.ARENA_POSITION_CHANGED)
sendNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED)
end
function onChallenge(a,b,c)
if b.ret=="ok"then
local d=a._mainData.playerData[c]
local e=g.mainData.userdata
local f=b.oppo_fight_force
d.fight_force=f
BarrageProxy:showBarrageLayer(false)
FightProxy:decodeFightReport(b.battleRecord)
FightProxy:setFightOperateType({1})
FightProxy:setFightBaseData({bgPic=ArenaData._configData.arena_pic,isJump=true})
local h={
myInfo={
name=e.uname,
quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),
fc=g.mainData.heroFormationData:getFc(),
htid=e.utid
},
oppoInfo={
name=d.uname,
quality=d.quality,
fc=d.fight_force,
htid=d.utid
},
}
a._mainData.battleCB=
function()
a:fightEndProcess(b,c,h)
end
g.battleManager:creatFight(g.fightConst.COPY_ARENA,h)
else
if b.ret=="lock"then
g.tipsManager:showTextTips(lang("arena_19"))
elseif b.ret=="position_err"then
g.alertSuspend:showAlert(lang("arena_20"))
ArenaData.position=b.position
a:refreshPlayerListView(b.top10,b.opponents)
sendNotification(g.noteConst.ARENA_POSITION_CHANGED)
sendNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED)
end
end
end
function fightEndProcess(a,b,c,d)
a._isGuideNextStep2=(tonumber(b.result)~=1)
local e=ArenaData._configData
local f=a._mainData.playerData[c]
local h=g.mainData.userdata
g.guideManager:register(a)
local i=CopyAccountDto:new()
local j=f.uname
local k=f.utid
i.myInfo=d.myInfo
i.friendInfo=d.oppoInfo
i.fightReportId=b.brid
local l=false
i.beChallengePlayerName=j
i.oldRank=ArenaData.position
i.newRank=f.position
local m
if b.result==1 and ArenaData.position>f.position then
ArenaData.position=f.position
local n=g.databaseManager.arenaRewardReader:getAllIds()
for o,p in ipairs(n)do
if ArenaData.position<=g.databaseManager.arenaRewardReader:getValueByIdAndKey(p,"rank")[2]then
a._mainData.positionRewardId=p
break
end
end
a:refreshPlayerListView(b.top10,b.opponents)
sendNotification(g.noteConst.ARENA_POSITION_CHANGED)
sendNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED)
if ArenaData.position<ArenaData.history_min_position then
local q
for r,s in ipairs(n)do
if ArenaData.history_min_position<=g.databaseManager.arenaRewardReader:getValueByIdAndKey(s,"rank")[2]then
q=s
break
end
end
local t=ArenaData.history_min_position
local u=ArenaData.position
local v=g.databaseManager.arenaRewardReader:getRowById(q)
local w=g.databaseManager.arenaRewardReader:getRowById(a._mainData.positionRewardId)
local x=v.rank_total_gold-w.rank_total_gold+((t-v.rank[1])*v.rank_disposable_countreward-(u-w.rank[1])*w.rank_disposable_countreward)/10000
x=math.floor(x)
m={oldHistoryPos=ArenaData.history_min_position,newHistoryPos=ArenaData.position,reward=x}
g.mainData.userdata:addGoldRecharge(x)
l=true
ArenaData.history_min_position=ArenaData.position
end
end
if b.result==1 then
ArenaData.win_num=ArenaData.win_num+1
if not ArenaData.is_have_challeged then
ArenaData.is_have_challeged=true
end
end
local y=h.level
local z,A,B,C
if h.level>=e.win_reward_condition_lv or b.result==1 then
z=e.win_reward[1][3]
C=e.win_reward[2]
A=e.copper_reward*y
B=e.base_exp+e.lv_exp*y
else
z=e.lose_reward[1][3]
C=e.lose_reward[2]
A=0
B=0
end
g.mainData.userdata:addArenaCoin(z)
g.mainData.userdata:addCopper(A)
g.mainData.heroFormationData:addExp2MajorHero(B)
ArenaData.attack_num=ArenaData.attack_num+1
ArenaData._redPoint.timesLeft:clearState()
ArenaData._redPoint.numReward:clearState()
sendNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED)
local D
if b.festivalDrop then
D=g.util:parseDropsToTable(b.festivalDrop)
else
D={}
end
table.insert(D,C)
if b.eggDrop then
local E=g.util:parseDropsToTable(b.eggDrop)
table.insert(D,E[1])
end
i.drop=D
if b.draw then
local F=b.draw.real
g.rewardManager:addRewardsByFixTb(g.util:parseDropsToTable(F),false)
end
i.type=CopyAccountDto.TYPE_ARENA
i.copper=A
i.exp=B
i.arena_coin=z
i.htid=h.utid
i.fightReport=b.battleRecord
i.battle_bg=e.arena_pic
i.backCbInstance=a
if b.result==1 then
if l==true then
i.backCb=
function()
g.moduleManager.open(
g.panelNameConst.turnCardPanel,
{
draw=b.draw,
cb=
function()
local a=function()
g.moduleManager.open(g.panelNameConst.arenaHighPositionPanel,m,true)
end
g.moduleManager.backScene()
sendNotification(g.noteConst.ARENA_EXCHANGE_PLAYER_MOTION,{utid=k,cb=a})
end
}
)
end
else
i.backCb=
function()
g.moduleManager.open(
g.panelNameConst.turnCardPanel,
{
draw=b.draw,
cb=
function()
g.moduleManager.backScene()
end
}
)
end
end
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=i})
else
i.backCb=function()
g.moduleManager.backScene()
end
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=i})
end
end
function onClearFightCd(a,b,c)
if b.ret=="ok"then
a._mainData.my_fightCD=0
g.timerManager:removeTimer(a.FCDtimer)
sendNotification(g.noteConst.ARENA_FCDTIMER_CHANGED)
sendNotification(g.noteConst.ARENA_REFRESHBTN_STATE_CHANGED)
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,c)
a._mainData.reset_cdnum=a._mainData.reset_cdnum+1
end
end
function onBuyChallengeTimes(a,b,c,d)
if b.ret=="ok"then
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,ArenaData:getCostByNum(c))
ArenaData.buy_num=ArenaData.buy_num+c
ArenaData._redPoint.timesLeft:clearState()
sendNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED)
if d then
d()
end
end
end
function onFetchNumReward(a,b,c,d)
tData=ArenaData._configData
g.rewardListInfoManager:showInfo({tData.challenge_reward[c]})
g.rewardManager:addRewardsByFixTb({tData.challenge_reward[c]},false)
ArenaData.numRewardData[d][2]=1
ArenaData:rewardDataSort()
ArenaData._redPoint.numReward:clearState()
sendNotification(g.noteConst.ARENA_FETCH_NUM_REWARD,c)
sendNotification(g.noteConst.ARENA_NUM_REWARD_RP)
end
function onFetchReward(a,b)
if b.ret=="ok"then
a._mainData.rewardData=b.rewards
g.moduleManager.open(g.panelNameConst.arenaRewardPanel)
else
g.tipsManager:showTextTips(lang("arena_16"))
end
end
function onRefreshPlayerList(a,b,c)
if b.ret=="ok"then
for d,e in ipairs(b.opponents)do
a._mainData.playerData[d]=e
end
sendNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED)
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,c)
a._mainData.refresh_num=a._mainData.refresh_num+1
end
end
function onReplay(a,b,c)
FightProxy:decodeFightReport(b)
FightProxy:setFightBaseData({bgPic=ArenaData._configData.arena_pic})
g.battleManager:creatFight(g.fightConst.COPY_ARENA)
end
function onGetTopReports(a,b,c)a._mainData.topReports=b c()end
function onLeaveArena(a,b)
g.network:removePushCallback(g.netConst.SC_ARENA_DATA_REFRESH)
g.timerManager:removeTimer(a._dialogTimer)
a._dialogTimer=nil
g.moduleManager.backScene()
end
function buyAndChallenge(a,b,c,d)
if d>0 then
local e=function(...)
a:startQuickChallenge(b,c,true)
end
a:buyChallengeTimes(d,e)
else
a:startQuickChallenge(b,c,true)
end
end
function checkChallenge5VIP(a)
local b=g.mainData.userdata
local c=g.databaseManager.arenaConfigReader:getRowById(1)
if b.level>=c.mChallenge_open_lv or b.vip>=c.mChallenge_open_vip then
return true
else
return false
end
end
function refreshPlayerListView(a,b,c)
local d
local e=ArenaData.position
local f=g.mainData.userdata
if b then
a._mainData.top10=b
else
b=a._mainData.top10
end
a._mainData.playerData={}
for h,i in ipairs(b)do
table.insert(a._mainData.playerData,i)
end
if e>3 then
local j={
utid=f.utid,
uid=f.uid,
dress_id=f.dress_id,
quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),
position=e,
uname=f.uname,
level=f.level,
fight_force=g.mainData.heroFormationData:getFc(),
}
for k=1,#c do
if e<c[k].position then
table.insert(c,k,j)
d=3+k
break
end
end
if not d then
table.insert(c,j)
d=3+#c+1
end
for l,m in ipairs(c)do
table.insert(a._mainData.playerData,m)
end
else
d=e
for n,o in ipairs(c)do
table.insert(a._mainData.playerData,o)
end
end
a._mainData.myTablePos=d
end
function getGuideName(a)return"ArenaProxy"end
function guideProcess(a,b)a._guideDto=b g.guideManager:nextStep(b,a._isGuideNextStep2)end
function guideClear(a)
if a._guideDto then
a._guideDto=nil
a._isGuideNextStep2=false
g.guideManager:unregister(a)
end
end
function openBuyTimesPanel(a)
local b=ArenaData.buy_num
local c=g.mainData.userdata.vip
local d=g.databaseManager.vipReader:getValueByVipAndKey(c,"buy_arena_times")-b
local e=g.util.getCostByTimes(ArenaData._configData.buy_price,b)
if d>0 then
local f=
function()
a:buyChallengeTimes(1)
end
local h={sureCb=f,tip1=string.format(lang("arena_21"),e),tip2=string.format(lang("arena_22"),d),spendNum=e}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,h)
elseif c<g.databaseManager.vipReader:getMaxVipLevel()then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("arena_23"),tip2=string.format(lang("arena_24"),c+1,g.databaseManager.vipReader:getValueByVipAndKey(c+1,"buy_arena_times"))})
else
g.alertSuspend:showAlert(lang("arena_25"))
end
end
function playerTalk(a)sendNotification(g.noteConst.ARENA_PLAYER_TALK)end
function _clearQuickCTimer(a)
if a._quickCTimer then
g.timerManager:removeTimer(a._quickCTimer)
a._quickCTimer=nil
end
end end)
_R("game/modules/arena/ArenaQuickChallengePanel",function(...) module(...,_SU"BasePanel",_PS)
ArenaData=g.mainData.arenaData
ArenaProxy=_RM("arena.ArenaProxy"):ins()
PageNavigator=_RU"PageNavigatorUI"
function ctor(a,b,c)
super.ctor(a)
a.initData=c
a.tmpData={}
local d=g.localDataManager:getNumber(g.localDataConst.arenaQuickAutoBuy)
if d==1 then
a.bAutoBuy=true
else
a.bAutoBuy=false
end
a:init()
end
function init(a)
a.panel=g.baseJsonUI:new("UI_arena_quick_challenge")
a:addWidget(a.panel)
a:initPanel()
a:initPanelData(1)
a:setOutSideClose(true)
a:regNote()
end
function initPanel(a)
a.titleLab=a.panel:getUIByName("Label_title")
a.numLab=a.panel:getUIByName("Label_num")
a.reduceBtn=a.panel:getUIByName("Button_reduce")
a.reduceBtn10=a.panel:getUIByName("Button_reduce10")
a.addBtn=a.panel:getUIByName("Button_add")
a.addBtn10=a.panel:getUIByName("Button_add10")
a.costLab=a.panel:getUIByName("Label_cost")
a.checkBtn=a.panel:getUIByName("Button_check")
a.checkImg=a.panel:getUIByName("Image_check")
a.challengeBtn=a.panel:getUIByName("Button_challenge")
a.cancelBtn=a.panel:getUIByName("Button_cancel")
g.util.addLabelStroke(a.titleLab,ccc3(0x12,0x0b,0x06))
a.cancelBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.challengeBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.checkImg:setVisible(a.bAutoBuy)
a.pageNavigator=PageNavigator:new()
a.pageNavigator:regUI(a.reduceBtn,a.addBtn,nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=function(b)
a:setChallengeNum(b)
end
a.pageNavigator:addPageChangeCb(b)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function initPanelData(a,b)
local c=ArenaData:getBuyableNum()+ArenaData:getTimesLeft()
a.pageNavigator:regPageInfo(c,1)
a:setChallengeNum(b)
end
function setChallengeNum(a,b)
a.numLab:setText(b)
local c
if b-ArenaData:getTimesLeft()>0 then
c=math.ceil((b-ArenaData:getTimesLeft())/ArenaData._configData.buy_times)
else
c=0
end
a.tmpData.addNum=c
a.tmpData.cost=ArenaData:getCostByNum(c)
a.costLab:setText(a.tmpData.cost)
if c>0 then
a.numLab:setColor(ccc3(0xfe,0x1a,0x0e))
else
a.numLab:setColor(ccc3(0xff,0xff,0xff))
end
end
function createTabEvent(a)
local b={}
b["Button_check"]=
function()
a.bAutoBuy=not a.bAutoBuy
a.checkImg:setVisible(a.bAutoBuy)
end
b["Button_challenge"]=
function()
local b=a.tmpData
if(ArenaData:getBuyableNum()+ArenaData:getTimesLeft())==0 then
g.alertSuspend:showAlert(lang("translate_842"))
elseif g.mainData.userdata:getAllGold()<b.cost then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("world_team_23"),tip2=lang("shen_4")})
else
if a.bAutoBuy or b.addNum==0 then
ArenaProxy:buyAndChallenge(a.initData,a.pageNavigator:getCurrentPage(),b.addNum)
a:close()
else
local c=
function()
ArenaProxy:buyChallengeTimes(b.addNum)
end
local d={sureCb=c,tip1=string.format(lang("arena_21"),b.cost),spendNum=b.cost}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,d)
end
end
end
b["Button_cancel"]=
function()
a:close()
end
b["Button_add10"]=
function()
a:addTen()
end
b["Button_reduce10"]=
function()
a:reduceTen()
end
return b
end
function createTabSound(a)
local b={}
b["Button_reduce10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_check"]=65
b["Button_challenge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=2
return b
end
function regNote(a)
regNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED,a.onChallengeNumChg,a)
end
function removeNote(a)removeNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED,a)end
function addTen(a)
a.pageNavigator:setCurrentPage(a.pageNavigator:getCurrentPage()+10)
a:setChallengeNum(a.pageNavigator:getCurrentPage())
end
function reduceTen(a)
a.pageNavigator:setCurrentPage(a.pageNavigator:getCurrentPage()-10)
a:setChallengeNum(a.pageNavigator:getCurrentPage())
end
function onChallengeNumChg(a)a:initPanelData(a.pageNavigator:getCurrentPage())end
function getName(a)return g.panelNameConst.arenaQuickChallengePanel end
function clear(a)
if a.bAutoBuy then
g.localDataManager:setNumber(g.localDataConst.arenaQuickAutoBuy,1)
else
g.localDataManager:setNumber(g.localDataConst.arenaQuickAutoBuy,0)
end
a:removeNote()
super.clear(a)
end end)
_R("game/modules/arena/ArenaScene",function(...) module(...,_SU"BaseScene",_PS)
ArenaData=g.mainData.arenaData
ArenaProxy=_RM("arena.ArenaProxy"):ins()
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArenaPlayerItem=_RM"arena.ArenaPlayerItem"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
TemplateItem=_RS"item.TemplateItem"
Counter=_RS"counter.Counter"
UIEffectUtil=_RU"UIEffectUtil"
ARM_PATH="MagicEffect/"
WOMAN_ENTRY_UP_ARM="nvzhuchuchangTX_up"
WOMAN_ENTRY_DOWN_ARM="nvzhuchuchangTX_down"
MAN_ENTRY_UP_ARM="nanzhuchuchangTX_up"
MAN_ENTRY_DOWN_ARM="nanzhuchuchangTX_down"
c_HERORES={
}
CONFIG={cellNum=4}
function initc_HERORES()
local a={1,2}
local b
for c,d in ipairs(a)do
b=g.databaseManager.heroReader:getInfoById(d)
table.insert(c_HERORES,b.motion_id)
end
end
initc_HERORES()
function ctor(a)
super.ctor(a,options)
a.soundId=g.soundConst.SOUND_ARENA_MAN_FIRST
a.counter=Counter:new()
a.counter:init(2,function()a:setDataToUI()end)
ArenaProxy:checkDataAvialable(function(...)a.counter:getReady()end)
a:initUI()
end
function initUI(a)
g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/arena")
a:loadRes()
a.panel=g.baseJsonUI:new("UI_arena_main")
a:addWidget(a.panel)
a:initComp()
a.counter:getReady()
end
function initComp(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
a:addChild(a._resourcesUI)
a.rank=a.panel:getUIByName("Label_rank")
a.myArenaTokenLab=a.panel:getUIByName("Label_myArenaToken")
a.copper=a.panel:getUIByName("Label_copper")
a.arenaToken=a.panel:getUIByName("Label_arenaToken")
a.leftTimesLab=a.panel:getUIByName("Label_leftTimes")
a.targetRank=a.panel:getUIByName("Label_targetRank")
a.targetCopper=a.panel:getUIByName("Label_targetCopper")
a.targetArenaToken=a.panel:getUIByName("Label_targetArenaToken")
a.motionTouchPanel1=a.panel:getUIByName("Panel_motionTouch1")
a.motionTouchPanel2=a.panel:getUIByName("Panel_motionTouch2")
a.shopBtn=a.panel:getUIByName("Button_shop")
a.barrageBtn=a.panel:getUIByName("Button_barrage")
a.barrageBtn:setTouchEnabled(false)
a.numRewardRP=a.panel:getUIByName("Image_numRewardRedP")
a.shopRP=a.panel:getUIByName("Image_shopRedP")
a.playerLV=a.panel:getUIByName("ListView_bg")
local b=g.config.visibleSize
if(g.layerManager.is_need_selfAdaptation_bg)then
local c=g.config.fixSize.width
local d=c*g.layerManager.selfAdaptation_scaleX
a.playerLV:setSize(CCSize(d,g.config.fixSize.height))
a.playerLV:setPositionX((c-d)*0.5)
else
a.playerLV:setSize(CCSize(g.config.fixSize.width,b.height))
end
g.util.addLabelStrokeHex(a.myArenaTokenLab,"261717",1)
a.playerLV:setDirection(SCROLLVIEW_DIR_VERTICAL)
a.playerLV:setTouchEnabled(true)
a.playerLV:setBounceEnabled(false)
a.label_benifit1=a.panel:getUIByName("Label_benifit1")
a.label_benifit2=a.panel:getUIByName("Label_benifit2")
a.button_gotoAct=a.panel:getUIByName("Button_activity")
a.label_benifit1:setVisible(false)
a.label_benifit2:setVisible(false)
a.button_gotoAct:setVisible(false)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_ARENA_RANK,function()
a:checkActAvabile()
end)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setDataToUI(a)
local b=function()
if not tolua.isnull(a.barrageBtn)then
a.barrageBtn:setTouchEnabled(true)
end
end
BarrageProxy:enterRoom(1,b)
local c=g.config.fixSize.width
if(g.layerManager.is_need_selfAdaptation_bg)then
c=g.config.fixSize.width*g.layerManager.selfAdaptation_scaleX
end
a.playerLVA=ListViewWithBaseCellAdapter:new()
a.playerLVA:regUI(a.playerLV,ArenaPlayerItem,138,0,1,c,0)
a.playerLVA:setCellExtraRect(200)
a.playerLVA:setBoundariesGap(172,0)
a:onArenaCoinChange()
a:onChallengeNumChg()
a:onNumRewardRp()
a:onShopRedPointChg()
a:onPositionChg()
a.counter=nil
local d=ArenaProxy._mainData.playerData
local e=a.playerLV:getSize()
local f=#d*138+172-e.height
local h=function(b,c)
if c==SCROLLVIEW_EVENT_SCROLL_TO_TOP then
a:playFirstVoice()
end
end
local i=function(...)
a.playerLVA:regScorllViewEventCb(h)
a:regNote()
a:sceneReady()
a:regGuide()
end
a.playerLVA:setDataAndJumpToPercent(d,(ArenaProxy._mainData.myTablePos*138-400)/f*100,i)
end
function checkActAvabile(a)
a.label_benifit1:setVisible(true)
a.label_benifit2:setVisible(true)
a.button_gotoAct:setVisible(true)
a.button_gotoAct:setTouchEnabled(true)
local b=tonumber(g.mainData.userdata.currentConfig.arena_reward_factor)/10000 or 0
a.label_benifit1:setText(lang("translate_1313")..b..")")
a.label_benifit2:setText(lang("translate_1313")..b..")")
end
function createTabEvent(a)
local b={}
b["Button_close"]=
function()
g.network:sendMsg(g.netConst.CS_ARENA_LEAVE_ARENA,function(a,b)ArenaProxy:leaveArena()end,nil)
end
b["Button_duel"]=
function()
g.moduleManager.open(g.panelNameConst.arenaDuelPanel)
end
b["Button_numReward"]=
function()
g.moduleManager.open(g.panelNameConst.arenaNumRewardPanel)
end
b["Button_barrage"]=
function()
g.moduleManager.open(g.panelNameConst.barragePanel)
end
b["Button_rankList"]=
function()
g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.NORMAL,g.ranklistConst.ARENA})
end
b["Button_formation"]=
function()
g.moduleManager.open(g.panelNameConst.formationPanel)
end
b["Button_shop"]=
function()
a:nextGuide()
AudioEngine.stopEffectByID(a.soundId)
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_ARENA)
end
b["Button_plus"]=
function()
ArenaProxy:openBuyTimesPanel()
end
b["Button_activity"]=
function()
g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_52)
end
return b
end
function createTabSound(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_duel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_numReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_barrage"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rankList"]=g.soundConst.SOUND_UI_PAIHANGBANG
b["Button_formation"]=g.soundConst.SOUND_TX_UI_BUZHEN
b["Button_shop"]=g.soundConst.SOUND_SHOP
b["Button_plus"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_activity"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function addArmature(a,b)
local c={type=g.modelConst.MT_NPC,motion_id=b,npcData={}}
a.armature=g.actionDisplayManager:creatActionSprite(c)
a.armature:setPosition(ccp(0,-53))
a:addNode(a.armature)
end
function getName(a)return g.sceneNameConst.arenaScene end
function clear(a)
a:unregGuide()
BarrageProxy:leaveRoom()
a:removeNote()
a._resourcesUI:dispose()
if a.playerLVA then
a.playerLVA:dispose()
end
a:removeRes()
g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/arena")
super.clear(a)
end
function onChallengedPlayerChg(a)
a.motionTouchPanel1:setTouchEnabled(true)
a.motionTouchPanel2:setTouchEnabled(true)
AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_REFRESH_PLAYER)
local b=CCArray:create()
t_motion=CCDelayTime:create(90/60)
b:addObject(t_motion)
t_motion=CCCallFunc:create(
function()
a.motionTouchPanel1:setTouchEnabled(false)
a.motionTouchPanel2:setTouchEnabled(false)
end
)
b:addObject(t_motion)
a:runAction(CCSequence:create(b))
local c=ArenaProxy._mainData.playerData
local d=a.playerLV:getSize()
local e=#c*138+172-d.height
a.playerLVA:setDataAndJumpToPercent(c,(ArenaProxy._mainData.myTablePos*138-400)/e*100)
end
function onPositionChg(a)
local b=ArenaProxy._mainData.positionRewardId
if b==1 then
targetRewardId=1
else
targetRewardId=b-1
end
local c=g.databaseManager.arenaRewardReader:getRowById(b)
a.rank:setText(ArenaData.position)
a.copper:setText(g.rewardManager:getNumByTable(c.rank_daily_reward[1]))
a.arenaToken:setText(g.rewardManager:getNumByTable(c.rank_daily_reward[2]))
local d=g.databaseManager.arenaRewardReader:getRowById(targetRewardId)
a.targetRank:setText(d.rank[2])
a.targetCopper:setText(g.rewardManager:getNumByTable(d.rank_daily_reward[1]))
a.targetArenaToken:setText(g.rewardManager:getNumByTable(d.rank_daily_reward[2]))
end
function onChallengeNumChg(a)
local b=ArenaData:getTimesLeft()
a.leftTimesLab:setText(string.format("%d",b))
a:onNumRewardRp()
end
function playerTalk(a)
local b=a.playerLV:getScrollToPercentVertical()
local c=#ArenaProxy._mainData.playerData-CONFIG.cellNum
local d=100/(c+1)
local e=math.floor(b/d)+math.random(4)
local f=g.databaseManager.arenaDialogReader
local h,i
if e==1 then
h=1
i=math.random(h,h+f.RANGE_CONST[1]-1)
else
h=101
i=math.random(h,h+f.RANGE_CONST[2]-1)
end
local j=f:getDialog(i)
local k=a.playerLVA:getCellByIndex(e)
if k then
k:playDialog(j)
end
end
function onNumRewardRp(a)
local b=ArenaData._redPoint.numReward:getState()
a.numRewardRP:setVisible(b)
end
function onShopRedPointChg(a)
local b=ArenaData._redPoint.shop:getState()
a.shopRP:setVisible(b)
end
function playExchangePlayerMotion(a,b)
a.motionTouchPanel1:setTouchEnabled(true)
a.motionTouchPanel2:setTouchEnabled(true)
oldUtid=b.data.utid
a.playerLVA:getCellByIndex(ArenaProxy._mainData.myTablePos):playPlayerChangeTX(oldUtid)
UIEffectUtil:delayDoCallback(a.panel,120,
function()
b.data.cb()
a.motionTouchPanel1:setTouchEnabled(false)
a.motionTouchPanel2:setTouchEnabled(false)
end
)
end
function _onFormationChange(a)a.ZDLNum:setText("666")end
function onArenaCoinChange(a)
local b=g.mainData.userdata.arena_coin
a.myArenaTokenLab:setText(g.util.dealNumToWanStr(b))
end
function playFirstVoice(a)
local b=ArenaProxy._mainData.playerData[1]
local c=g.databaseManager.heroReader:getRowById(b.utid)
if c.sex==1 then
a.soundId=g.soundConst.SOUND_ARENA_MAN_FIRST
else
a.soundId=g.soundConst.SOUND_ARENA_WOMAN_FIRST
end
AudioEngine.playEffectByID(a.soundId)
end
function getForePlayerIndex(a)return(ArenaProxy._mainData.myTablePos-1)end
function isHaveChalleged(a)return(ArenaData.is_have_challeged)end
function getGuideName(a)return"ArenaScene"end
_B(_M,"unregGuide",635)
function nextGuide(a)
if a._guideAction then
a:stopAction(a._guideAction)
end
g.guideManager:nextStep(a._guideDto)
end
_B(_M,"regGuide",634)
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local function c()
a:nextGuide()
end
g.guideUIManager:lockScreen(ccp(0,0),0,0,c)
return
elseif b.subFlag==3 then
print(a:isHaveChalleged(),"=-------self:isHaveChalleged()")
if a:isHaveChalleged()then
g.guideManager:jump(a._guideDto)
return
end
g.guideUIManager:lockScreen(ccp(0,0),0,0)
local d=CCDelayTime:create(1/60)
local e=CCCallFunc:create(function()
a.playerLVA:setTouchMovedEnabled(false)
g.guideUIManager:hideBlack()
g.guideUIManager:unlockScreen()
local b=a.playerLVA:getCellByIndex(a:getForePlayerIndex())
b:regNextGuideCb(function()a:nextGuide()end)
a:_guideLogic(b:getGuideBtn(),true)
end)
a:runAction(CCSequence:createWithTwoActions(d,e))
elseif b.subFlag==4 then
local f=a.shopBtn
a:_guideLogic(f,true)
elseif b.subFlag==5 then
a:nextGuide()
elseif b.subFlag==6 then
g.guideUIManager:lockScreen(ccp(0,0),0,0)
UIEffectUtil:delayDoCallback(a,10,function()
g.guideUIManager:unlockScreen()
a:nextGuide()
end)
end
end
function _guideLogic(a,b,c)
local d,e=b:getPosition()
local f=b:getSize()
local h=b:getParent():convertToWorldSpace(ccp(d,e))
if c then
h=b:getParent():convertToWorldSpace(ccp(d+f.width/2,e+f.height/2))
end
h=g.util:adapterPosition(h,false)
if a._guideDto.isLock then
g.guideUIManager:lockScreen(h,f.width/2,f.height/2)
if a._guideDto.isBlackBg then
g.guideUIManager:setBlack(h,f.width/2,f.height/2)
end
end
g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)
end
function addGuideTimer(a)
local b=3
local function c()
a:nextGuide()
end
local d=CCSequence:createWithTwoActions(
CCDelayTime:create(b),
CCCallFunc:create(c)
)
a._guideAction=a:runAction(d)
end
function guideClear(a)
if a._guideDto and a._guideDto.subFlag==3 then
a.playerLVA:setTouchMovedEnabled(true)
end
a._guideDto=nil
end
_B(_M,"backScene",1203)
function loadRes(a)
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_UP_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_DOWN_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_UP_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_DOWN_ARM))
a:loadHeroRes()
end
function removeRes(a)
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_UP_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_DOWN_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_UP_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_DOWN_ARM))
a:removeHeroRes()
end
function loadHeroRes(a)
for b,c in ipairs(c_HERORES)do
g.assetManager:loadRoleRes(c)
end
end
function removeHeroRes(a)
for b,c in ipairs(c_HERORES)do
g.assetManager:removeHeroRes(c)
end
end
function regNote(a)
regNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED,a.onChallengedPlayerChg,a)
regNotification(g.noteConst.ARENA_POSITION_CHANGED,a.onPositionChg,a)
regNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED,a.onChallengeNumChg,a)
regNotification(g.noteConst.ARENA_PLAYER_TALK,a.playerTalk,a)
regNotification(g.noteConst.ARENA_NUM_REWARD_RP,a.onNumRewardRp,a)
regNotification(g.noteConst.ARENA_SHOP_RED_POINT,a.onShopRedPointChg,a)
regNotification(g.noteConst.ARENA_EXCHANGE_PLAYER_MOTION,a.playExchangePlayerMotion,a)
g.mainData.userdata:bindSetter("arena_coin",a.onArenaCoinChange,a)
end
function removeNote(a)
removeNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED,a)
removeNotification(g.noteConst.ARENA_POSITION_CHANGED,a)
removeNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED,a)
removeNotification(g.noteConst.ARENA_PLAYER_TALK,a)
removeNotification(g.noteConst.ARENA_NUM_REWARD_RP,a)
removeNotification(g.noteConst.ARENA_SHOP_RED_POINT,a)
removeNotification(g.noteConst.ARENA_EXCHANGE_PLAYER_MOTION,a)
g.mainData.userdata:unbindSetter("arena_coin",a)
end end)
