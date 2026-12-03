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
_R("game/modules/arena/ArenaPlayerItem",function()return function(...)
module(...,seeall("ui.BaseListViewCell"),package.seeall)ActivityArenaRankProxy=require("game.modules.activity.actArenaRank.ActivityArenaRankProxy")
ArenaProxy=require("game.modules.arena.ArenaProxy"):ins()ArenaData=g.mainData.arenaData UIEffectUtil=require("ui.UIEffectUtil")
FRAME_RATE=UIEffectUtil.FrameRate TX_SCALE=0.4 WOMAN_ENTRY_UP_ARM="nvzhuchuchangTX_up"
WOMAN_ENTRY_DOWN_ARM="nvzhuchuchangTX_down"MAN_ENTRY_UP_ARM="nanzhuchuchangTX_up"MAN_ENTRY_DOWN_ARM="nanzhuchuchangTX_down"
POSCONST={nameLab={{x=-68,y=14},{x=-34,y=14}},ZDLLab={{x=-18,y=-14},{x=16,y=-14}},playerComp={{x=543,y=13},
{x=918,y=13}},dialogLab={{x=110,y=40},{x=-110,y=40}},dialogImg={{x=-110,y=-40},{x=110,y=-40}},dialogPnl={
{x=297,y=183},{x=-110,y=183}}}CONFIG={dialogTime=2}
function ctor(self,options)super.ctor(self,options)g.assetManager:loadRes("common/xingyun_xingTX")g.assetManager:loadRes("common/xingyun_xingTX")
local scalex=1 if(g.layerManager.is_need_selfAdaptation_bg)then local size=g.config.designSize local width=size.width*g.layerManager.selfAdaptation_scaleX
self:setSize(CCSize(width,138))scalex=g.layerManager.selfAdaptation_scaleX else self:setSize(CCSize(g.config.fixSize.width,138))
end self.actProxy=ActivityArenaRankProxy:ins()self.playerPanel=g.baseJsonUI:new("UI_arena_playerItem")
self.playerPanel:setScaleX(scalex)self:addChild(self.playerPanel)self.name=self.playerPanel:getUIByName("Label_name")
self.rank=self.playerPanel:getUIByName("Label_rank")self.rank2=self.playerPanel:getUIByName("Label_rank2")
self.ZDL=self.playerPanel:getUIByName("Label_ZDL")self.flag=self.playerPanel:getUIByName("Image_flag")
self.myselfBgImg=self.playerPanel:getUIByName("Image_myselfBg")self.rank2Image=self.playerPanel:getUIByName("Image_rank2")
self.bg1=self.playerPanel:getUIByName("Image_bg1")self.bg2=self.playerPanel:getUIByName("Image_bg2")self.playerComp=self.playerPanel:getUIByName("Panel_playerComp")
self.playerArmaComp=self.playerPanel:getUIByName("Panel_playerArma")self.challenge5Btn=self.playerPanel:getUIByName("Button_challenge5")
self.qChallengeBtn=self.playerPanel:getUIByName("Button_quickChallenge")self.dialogLab=self.playerPanel:getUIByName("Label_dialog")
self.dialogImg=self.playerPanel:getUIByName("Image_dialogBg")self.dialogPnl=self.playerPanel:getUIByName("Panel_dialog")
self.dialogPnl:setVisible(false)self.actSpecialTag=self.playerPanel:getUIByName("Image_mark")self.actSpecialTag:setVisible(false)
self.tx=g.uiEffectUtil:playArmature("xingyun_xingTX","xingyun_xingTX",ccp(-2,0),1,self.actSpecialTag)g.util.addLabelStrokeHex(self.rank,"611b02",1)
g.util.addLabelStrokeHex(self.ZDL,"611b02",1)g.util.addLabelStrokeHex(self.name,"611b02",1)self.challenge5Btn:addTouchEventListener(
function(sender,eventType)if eventType==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_TX_UI_FUBEN)
elseif eventType==TOUCH_EVENT_ENDED then ArenaProxy:startQuickChallenge(self.index,5,false)end end)self.qChallengeBtn:addTouchEventListener(
function(sender,eventType)if eventType==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_TX_UI_FUBEN)
elseif eventType==TOUCH_EVENT_ENDED then g.moduleManager.open(g.panelNameConst.arenaQuickChallengePanel,self.index)
end end)end function setData(self,data,index)super.setData(self,data,index)self.index=index self.isShow=true
local userData=g.mainData.userdata if self.armature then self.armature:dispose()if self.armature:getParent()then
self.armature:removeFromParentAndCleanup(true)end self.armature=nil end self:setZOrder(index)local pos=POSCONST.playerComp[index%2+1]
self.playerComp:setPosition(ccp(pos.x,pos.y))local position=data.position if position<=10 then if position<=3 then
self.rank2:setVisible(false)else self.rank2:setVisible(true)self.rank2:setText(position)end self.rank:setVisible(false)
self.rank2Image:setVisible(true)if position==1 then self.rank2Image:loadTexture(string.format("%sicon/public_icon_rank1.png",g.resPathConst.PublicSource))
elseif position==2 then self.rank2Image:loadTexture(string.format("%sicon/public_icon_rank2.png",g.resPathConst.PublicSource))
elseif position==3 then self.rank2Image:loadTexture(string.format("%sicon/public_icon_rank3.png",g.resPathConst.PublicSource))
else self.rank2Image:loadTexture(string.format("%sicon/public_icon_rank_common.png",g.resPathConst.PublicSource))
end if data.uid==userData.uid then self.flag:loadTexture(string.format("%sarena/arena_myTopFlag.png",g.resPathConst.UiSource))
else self.flag:loadTexture(string.format("%sarena/arena_topFlag.png",g.resPathConst.UiSource))end local flagSz=self.flag:getContentSize()
local fx,fy=flagSz.width*0.5,flagSz.height*0.5 self.name:setPosition(ccp(fx+POSCONST.nameLab[1].x,fy+POSCONST.nameLab[1].y))
self.ZDL:setPosition(ccp(fx+POSCONST.ZDLLab[1].x,fy+POSCONST.ZDLLab[1].y))else self.rank:setVisible(true)
self.rank2Image:setVisible(false)self.rank:setText(position)if data.uid==userData.uid then self.flag:loadTexture(string.format("%sarena/arena_myFlag.png",g.resPathConst.UiSource))
else self.flag:loadTexture(string.format("%sarena/arena_normalFlag.png",g.resPathConst.UiSource))end
local flagSz=self.flag:getContentSize()local fx,fy=flagSz.width*0.5,flagSz.height*0.5 self.name:setPosition(ccp(fx+POSCONST.nameLab[2].x,fy+POSCONST.nameLab[2].y))
self.ZDL:setPosition(ccp(fx+POSCONST.ZDLLab[2].x,fy+POSCONST.ZDLLab[2].y))end if data.uid==userData.uid then
self.myselfBgImg:setVisible(true)else self.myselfBgImg:setVisible(false)end if index<5 then self.bg2:setVisible(false)
self.bg1:loadTexture(string.format("%sarena/arena_mountainBg%d.jpg",g.resPathConst.UiSource,index))else
self.bg2:setVisible(true)if index<9 then self.bg2:loadTexture(string.format("%sarena/arena_wallBg%d.png",g.resPathConst.UiSource,index))
else self.bg2:loadTexture(string.format("%sarena/arena_wallBg%d.png",g.resPathConst.UiSource,(index+1)%2+9))
end self.bg1:loadTexture(string.format("%sarena/arena_mountainBg%d.jpg",g.resPathConst.UiSource,(index+3)%4+5))
end self.name:setText(data.uname)self.ZDL:setText(g.util.dealNumToWanStr(tonumber(data.fight_force)))
local t_data=g.databaseManager.heroReader:getInfoById(data.utid)local dress_id=data.dress_id local record=(tonumber(data.dress_id)and tonumber(data.dress_id)>0)and g.databaseManager.fashionReader:getRowById(data.dress_id)or nil
local motion_id=(record and record["model"]and t_data and record["model"][t_data.sex])or(t_data and(t_data.motion_id or t_data.model))or"nanzhujue"
self:addArmature(motion_id,t_data)self.playerComp:addTouchEventListener(
function(sender,eventType)if eventType==TOUCH_EVENT_BEGAN then self.playerArmaComp:setScale(1.1)
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)elseif eventType==TOUCH_EVENT_ENDED then self.playerArmaComp:setScale(1)
self:_nextGuide()ArenaProxy:challenge(index)elseif eventType==TOUCH_EVENT_CANCELED then self.playerArmaComp:setScale(1)
end end)if position>ArenaData.position then if userData.level>=g.databaseManager.arenaConfigReader:getRowById(1).arena_quickChallenge_open then
self.challenge5Btn:setVisible(false)self.qChallengeBtn:setVisible(true)else self.challenge5Btn:setVisible(true)
self.qChallengeBtn:setVisible(false)end else self.challenge5Btn:setVisible(false)self.qChallengeBtn:setVisible(false)
end g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_ARENA_RANK,function()self:setActSpecialTag(position)
end)end function setActSpecialTag(self,position)local actDb=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ARENA_RANK)
local pos=position or 999999999 local ids=actDb:getAllIds()local lv=#ids local isShow=false local curDay=string.format("rank%s",self.actProxy:getCurDay()or 1)
for i=#ids,1,-1 do local data=actDb:getRowById(i)[curDay]if pos<=data[2]and pos>=data[1]then lv=i if actDb:getRowById(lv).is_specify~=1 then
isShow=false else isShow=true end break end end self.actSpecialTag:setVisible(isShow)end
function playDialog(self,text)data=self.data index=self.index local LabPos=POSCONST.dialogLab[index%2+1]
local ImgPos=POSCONST.dialogImg[index%2+1]local pnlPos=POSCONST.dialogPnl[index%2+1]self.dialogLab:setPosition(ccp(LabPos.x,LabPos.y))
self.dialogImg:setPosition(ccp(ImgPos.x,ImgPos.y))self.dialogPnl:setPosition(ccp(pnlPos.x,pnlPos.y))if index%2==0 then
self.dialogImg:setFlipX(false)self.dialogImg:setAnchorPoint(ccp(0,0))else self.dialogImg:setFlipX(true)
self.dialogImg:setAnchorPoint(ccp(1,0))end self.dialogLab:setText(text)self.dialogPnl:setVisible(true)
self.dialogPnl:setScale(0.7)local arr=CCArray:create()local MotionFunc,t_motion t_motion=CCScaleTo:create(12/FRAME_RATE,1.1)
arr:addObject(t_motion)t_motion=CCScaleTo:create(8/FRAME_RATE,1)arr:addObject(t_motion)t_motion=CCDelayTime:create(CONFIG.dialogTime)
arr:addObject(t_motion)MotionFunc=function()self.dialogPnl:setVisible(false)end t_motion=CCCallFunc:create(MotionFunc)
arr:addObject(t_motion)self.dialogPnl:runAction(CCSequence:create(arr))end
function stopDialog(self)if self.dialogPnl then self.dialogPnl:setScale(1)self.dialogPnl:setVisible(false)
self.dialogPnl:stopAllActions()end end
function addArmature(self,motion_id,heroData)local data={type=g.modelConst.MT_NPC,motion_id=motion_id,npcData={},is_scale=heroData and heroData.is_scale or nil}
self.armature=g.actionDisplayManager:getActionSprite(data)self.playerArmaComp:addNode(self.armature,1)end
function playPlayerChangeTX(self,oldHeroUtid)self.armature:setVisible(false)local t_data=g.databaseManager.heroReader:getInfoById(self.data.utid)
t_oldData=g.databaseManager.heroReader:getInfoById(oldHeroUtid)self.oldArmature=g.spineSpriteManager:getHeroSprite(t_oldData.spine_id)
self.oldArmature:setScale(0.9)self.playerArmaComp:addChild(self.oldArmature)local defeatedImg=ImageView:create()
defeatedImg:loadTexture(string.format("%sicon/public_icon_defeated.png",g.resPathConst.PublicSource))
defeatedImg:setPosition(ccp(0,50))self.oldArmature:addChild(defeatedImg)defeatedImg:setScale(4)
defeatedImg:runAction(CCScaleTo:create(6/FRAME_RATE,1))AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_DEFEATED)
local showSound=1 if t_data.spine_id==1 then showSound=g.soundConst.SOUND_ARENA_MAN_POSUP UIEffectUtil:playArmatureOnce(MAN_ENTRY_UP_ARM,nil,ccp(0,0),25,self.playerArmaComp,2,nil,nil,TX_SCALE)
UIEffectUtil:playArmatureOnce(MAN_ENTRY_DOWN_ARM,nil,ccp(0,0),25,self.playerArmaComp,0,nil,nil,TX_SCALE)
else showSound=g.soundConst.SOUND_ARENA_WOMAN_POSUP UIEffectUtil:playArmatureOnce(WOMAN_ENTRY_UP_ARM,nil,ccp(0,0),25,self.playerArmaComp,2,nil,nil,TX_SCALE)
UIEffectUtil:playArmatureOnce(WOMAN_ENTRY_DOWN_ARM,nil,ccp(0,0),25,self.playerArmaComp,0,nil,nil,TX_SCALE)
end local callback callback=function()AudioEngine.playEffectByID(showSound)end UIEffectUtil:delayDoCallback(self.playerPanel,25,callback)
callback=function()self.oldArmature:setGray()self.oldArmature:stop()end UIEffectUtil:delayDoCallback(self.playerPanel,8,callback)
callback=function()local bezier=ccBezierConfig()bezier.controlPoint_1=ccp(-250,500)bezier.controlPoint_2=ccp(-750,500)
bezier.endPosition=ccp(-1000,0)local action1=CCBezierBy:create(28/FRAME_RATE,bezier)local action2=CCRotateBy:create(28/FRAME_RATE,-360)
self.oldArmature:runAction(CCSpawn:createWithTwoActions(action1,action2))end UIEffectUtil:delayDoCallback(self.playerPanel,29,callback)
callback=function()if self.oldArmature then self.oldArmature:dispose()if self.oldArmature:getParent()then self.oldArmature:removeFromParentAndCleanup(true)end
self.oldArmature=nil end end UIEffectUtil:delayDoCallback(self.playerPanel,58,callback)callback=function()
self.armature:setVisible(true)self.armature:setCallBack(
function()self.armature:setCallBack()self.armature:playArmature(g.fightConst.STAND_)end)self.armature:playArmature(g.fightConst.ENTRY_)
end UIEffectUtil:delayDoCallback(self.playerPanel,25,callback)end
function clearData(self)self.isShow=false self:stopDialog()super.clearData(self)end
function dispose(self)if self.oldArmature then self.oldArmature:dispose()self.oldArmature=nil end if self.armature then
self.armature:dispose()self.armature=nil end g.assetManager:removeRes("common/xingyun_xingTX")g.assetManager:removeRes("common/xingyun_xingTX")
super.dispose(self)end function getGuideBtn(self)return self.playerComp end
function _nextGuide(self)if self._nextGuideCb then local cb=self._nextGuideCb self._nextGuideCb=nil cb()
end end function regNextGuideCb(self,nextGuideCb)self._nextGuideCb=nextGuideCb end
end end,true)
_R("game/modules/arena/ArenaProxy",function()return function(...)
module(...,seeall("core.BaseProxy"),package.seeall)FightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=require("game.struct.copy.CopyAccountDto")BarrageProxy=require("game.modules.barrage.BarrageProxy"):ins()
ArenaData=g.mainData.arenaData CONFIG={talkInter=10}_ins=nil;
function ins(self)_ins=_ins or self:new()return _ins;end
function ctor(self)super.ctor(self)g.databaseManager.arenaNPCReader:readAndCache()g.databaseManager.arenaDialogReader:readAndCache()
end function essentialData(self)return{g.mainData.userdata,g.mainData.arenaData,g.mainData.heroFormationData,g.mainData.openSwitchData,g.mainData.configData,g.mainData.shopArenaData}
end function initData(self,callback)end
function _isModuleRequestRepeat(self)return true end
function _moduleRequestMethodName(self)return g.netConst.CS_ARENA_ENTARN_ARENA end
function parseData(self,ret)if ret==nil then return end if ret.ret=="ok"then self._mainData=ret.res self._tmpData={}
ArenaData.position=self._mainData.position local rewardIds=g.databaseManager.arenaRewardReader:getAllIds()
for k,v in ipairs(rewardIds)do if ArenaData.position<=g.databaseManager.arenaRewardReader:getValueByIdAndKey(v,"rank")[2]then
self._mainData.positionRewardId=v break end end self:refreshPlayerListView(self._mainData.top10,self._mainData.opponents)
self._dialogTimer=g.timerManager:addTimer(CONFIG.talkInter,self.playerTalk,nil,0,self,nil)if not g.network.mContext[g.netConst.SC_ARENA_DATA_REFRESH]then
g.network:regPushCallback(g.netConst.SC_ARENA_DATA_REFRESH,function(ret)self:onReceiveDataRefresh(ret)end)
end else g.tipsManager:showTextTips(lang("arena_9"))end end
function challenge(self,order)local data=self._mainData.playerData[order]local teamId if data.uid<=20000 then
teamId=data.teamId else teamId=0 end if g.mainData.bagData:bagIsFullByBagTb(ArenaData._configData.use_bag_ids)then
g.alertSuspend:showAlert(lang("arena_10"))elseif ArenaData:getTimesLeft()<1 then g.alertSuspend:showAlert(lang("arena_11"))
self:openBuyTimesPanel()elseif data.position<11 and ArenaData.position>20 then g.alertSuspend:showAlert(lang("arena_12"))
elseif data.position==ArenaData.position then g.alertSuspend:showAlert(lang("arena_13"))else g.network:sendMsg(g.netConst.CS_ARENA_CHALLENGE,function(ret,args)self:onChallenge(ret,order)end,{ArenaData.position,data.position,teamId,data.uname})
end end function startQuickChallenge(self,order,challengeNum,bPass)local configData=g.databaseManager.arenaConfigReader:getRowById(1)
if g.mainData.bagData:bagIsFullByBagTb(ArenaData._configData.use_bag_ids)then g.alertSuspend:showAlert(lang("arena_10"))
elseif g.mainData.userdata.level<g.databaseManager.currentConfigReader:getRowById(1).arena_battle_five_level and(not self:checkChallenge5VIP())then
g.alertSuspend:showAlert(string.format(lang("arena_14"),configData.mChallenge_open_lv,configData.mChallenge_open_vip))
elseif ArenaData:getTimesLeft()<1 then g.alertSuspend:showAlert(lang("arena_11"))self:openBuyTimesPanel()
else self._tmpData.order=order self._tmpData.chaNum=challengeNum self._tmpData.quickChallengeNum=0 self._tmpData.canQuickChallenge=true
self._tmpData.bPassFight=bPass self._tmpData.quickReport={}g.moduleManager.open(g.panelNameConst.arenaMChallengePanel)
self:quickChallenge()end end function quickChallenge(self)self:_clearQuickCTimer()local order=self._tmpData.order
local data=self._mainData.playerData[order]local bShowLoading=(self._tmpData.quickChallengeNum~=0)g.network:sendMsg(g.netConst.CS_ARENA_QUICK_CHALLENGE,function(ret,args)self:onQuickChallenge(ret,order)end,{ArenaData.position,data.position,data.uid,self._tmpData.bPassFight},bShowLoading)
end function onQuickChallenge(self,ret,order)if ret.ret=="ok"then local arenaConfig=ArenaData._configData
local tmpRes=ret.res local level=g.mainData.userdata.level if tmpRes.result==1 then ArenaData.win_num=ArenaData.win_num+1
end tmpRes.rewards={}if level>=arenaConfig.win_reward_condition_lv or tmpRes.result==1 then tmpRes.rewards.exp=arenaConfig.base_exp+arenaConfig.lv_exp*level
tmpRes.rewards.copper=arenaConfig.copper_reward*level tmpRes.rewards.arenaToken=arenaConfig.win_reward[1][3]
tmpRes.rewards.JXSNum=arenaConfig.win_reward[2][3]else tmpRes.rewards.exp=0 tmpRes.rewards.copper=0
tmpRes.rewards.arenaToken=arenaConfig.lose_reward[1][3]tmpRes.rewards.JXSNum=arenaConfig.lose_reward[2][3]
end g.mainData.userdata:addArenaCoin(tmpRes.rewards.arenaToken)g.mainData.userdata:addCopper(tmpRes.rewards.copper)
g.mainData.heroFormationData:addExp2MajorHero(tmpRes.rewards.exp)ArenaData.attack_num=ArenaData.attack_num+1
ArenaData._redPoint.numReward:clearState()ArenaData._redPoint.timesLeft:clearState()sendNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED)
local drop={}local t_tb if tmpRes.draw then t_tb=g.util:parseDropsToTable(tmpRes.draw.real)g.rewardManager:addRewardsByFixTb(t_tb,false)
drop=g.util:mergeTable(drop,t_tb)end if tmpRes.festivalDrop then t_tb=g.util:parseDropsToTable(tmpRes.festivalDrop)
drop=g.util:mergeTable(drop,t_tb)end if tmpRes.eggDrop then t_tb=g.util:parseDropsToTable(tmpRes.eggDrop)
drop=g.util:mergeTable(drop,t_tb)end tmpRes.drop=drop table.insert(self._tmpData.quickReport,tmpRes)
sendNotification(g.noteConst.ARENA_ADD_QUICK_REPORT,{report=tmpRes})self._tmpData.quickChallengeNum=self._tmpData.quickChallengeNum+1
if self._tmpData.quickChallengeNum==self._tmpData.chaNum or not self._tmpData.canQuickChallenge then self:stopQuickChallenge()
elseif g.mainData.bagData:bagIsFullByBagTb(arenaConfig.use_bag_ids)then g.alertSuspend:showAlert(lang("arena_10"))
self:stopQuickChallenge()elseif ArenaData:getTimesLeft()<1 then self:stopQuickChallenge()else self:quickChallenge()
end elseif ret.ret=="lock"then g.tipsManager:showTextTips(lang("arena_19"))elseif ret.ret=="position_err"then
elseif ret.ret=="opponents_err"then end end
function stopQuickChallenge(self)self:_clearQuickCTimer()self._tmpData.canQuickChallenge=false
sendNotification(g.noteConst.ARENA_STOP_QUICK_CHALLENGE)end
function buyChallengeTimes(self,NumOfBought,callback)g.network:sendMsg(g.netConst.CS_ARENA_BUY_CHALLENGE_TIMES,function(ret,args)self:onBuyChallengeTimes(ret,NumOfBought,callback)end,{NumOfBought})
end function fetchNumReward(self,numRewardId,order)tData=ArenaData._configData if not ArenaData:canGetNumReward(numRewardId)then
g.alertSuspend:showAlert(lang("arena_15"))elseif g.util:checkBagsFullByRewards({tData.challenge_reward[numRewardId]})then
return else g.network:sendMsg(g.netConst.CS_ARENA_FETCH_NUM_REWARD,function(ret,args)self:onFetchNumReward(ret,numRewardId,order)end,{numRewardId})
end end function fetchReward(self)local lastTimeTb=g.timeUtil:getDateByTime(self._mainData.reward_time)
local nowTimeTb=g.timeUtil:getDateByTime(g.timeManager:getServerTime())local next if lastTimeTb.hour>21 then
next=(45-lastTimeTb.hour)*3600-lastTimeTb.min*60-lastTimeTb.sec else next=(21-lastTimeTb.hour)*3600-lastTimeTb.min*60-lastTimeTb.sec
end local diff=g.timeManager:getServerTime()-self._mainData.reward_time if next>diff then g.tipsManager:showTextTips(lang("arena_16"))
else g.network:sendMsg(g.netConst.CS_ARENA_FETCH_REWARD,function(ret)self:onFetchReward(ret)end,nil)end
end function refreshPlayerList(self)local cost=self:getPlayerRefreshPrice()if cost==0 then g.network:sendMsg(g.netConst.CS_ARENA_REFRESH_PLAYER_LIST,function(ret)self:onRefreshPlayerList(ret,cost)end,nil)
elseif not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,cost,true)then g.alertSuspend:showAlert(lang("arena_17"))
else g.alertManager:showAlert(g.alertConst.ALERT_TYPE_QUERY,cost,g.priceTypeConst.GOLD,lang("arena_18"),
function(clickYes)if clickYes then g.network:sendMsg(g.netConst.CS_ARENA_REFRESH_PLAYER_LIST,function(ret)self:onRefreshPlayerList(ret,cost)end,nil)
end end)end end function replay(self,brid)g.network:sendMsg(g.netConst.CS_BATTLE_GETRECORD,function(ret)self:onReplay(ret,brid)end,{brid})
end function getTopReports(self,cb)g.network:sendMsg(g.netConst.CS_ARENA_GET_TOP_REPORTS,function(ret)self:onGetTopReports(ret,cb)end,{})
end function leaveArena(self)g.network:sendMsg(g.netConst.CS_ARENA_LEAVE_ARENA,function(ret)self:onLeaveArena(ret)end,{})
end function onReceiveDataRefresh(self,ret)ArenaData.position=ret.position self:refreshPlayerListView(ret.top10,ret.opponents)
sendNotification(g.noteConst.ARENA_POSITION_CHANGED)sendNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED)
end function onChallenge(self,ret,order)if ret.ret=="ok"then local oppoData=self._mainData.playerData[order]
local myData=g.mainData.userdata local oppoFC=ret.oppo_fight_force oppoData.fight_force=oppoFC
BarrageProxy:showBarrageLayer(false)FightProxy:decodeFightReport(ret.battleRecord)FightProxy:setFightOperateType({1})
FightProxy:setFightBaseData({bgPic=ArenaData._configData.arena_pic,isJump=true})local myFightData={myInfo={
name=myData.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc(),
htid=myData.utid},oppoInfo={name=oppoData.uname,quality=oppoData.quality,fc=oppoData.fight_force,htid=oppoData.utid
},}self._mainData.battleCB=function()self:fightEndProcess(ret,order,myFightData)end g.battleManager:creatFight(g.fightConst.COPY_ARENA,myFightData)
else if ret.ret=="lock"then g.tipsManager:showTextTips(lang("arena_19"))elseif ret.ret=="position_err"then
g.alertSuspend:showAlert(lang("arena_20"))ArenaData.position=ret.position self:refreshPlayerListView(ret.top10,ret.opponents)
sendNotification(g.noteConst.ARENA_POSITION_CHANGED)sendNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED)
end end end function fightEndProcess(self,ret,order,fightData)self._isGuideNextStep2=(tonumber(ret.result)~=1)
local arenaConfig=ArenaData._configData local oppoData=self._mainData.playerData[order]local myData=g.mainData.userdata
g.guideManager:register(self)local dto=CopyAccountDto:new()local oppoName=oppoData.uname local oppoUtid=oppoData.utid
dto.myInfo=fightData.myInfo dto.friendInfo=fightData.oppoInfo dto.fightReportId=ret.brid local isShowBreak=false
dto.beChallengePlayerName=oppoName dto.oldRank=ArenaData.position dto.newRank=oppoData.position local rewardInitData
if ret.result==1 and ArenaData.position>oppoData.position then ArenaData.position=oppoData.position local rewardIds=g.databaseManager.arenaRewardReader:getAllIds()
for k,v in ipairs(rewardIds)do if ArenaData.position<=g.databaseManager.arenaRewardReader:getValueByIdAndKey(v,"rank")[2]then
self._mainData.positionRewardId=v break end end self:refreshPlayerListView(ret.top10,ret.opponents)
sendNotification(g.noteConst.ARENA_POSITION_CHANGED)sendNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED)
if ArenaData.position<ArenaData.history_min_position then local oldPositionRewardId for k,v in ipairs(rewardIds)do
if ArenaData.history_min_position<=g.databaseManager.arenaRewardReader:getValueByIdAndKey(v,"rank")[2]then
oldPositionRewardId=v break end end local oldHistoryPos=ArenaData.history_min_position local newHistoryPos=ArenaData.position
local oldData=g.databaseManager.arenaRewardReader:getRowById(oldPositionRewardId)local newData=g.databaseManager.arenaRewardReader:getRowById(self._mainData.positionRewardId)
local tmpReward=oldData.rank_total_gold-newData.rank_total_gold+((oldHistoryPos-oldData.rank[1])*oldData.rank_disposable_countreward-(newHistoryPos-newData.rank[1])*newData.rank_disposable_countreward)/10000
tmpReward=math.floor(tmpReward)rewardInitData={oldHistoryPos=ArenaData.history_min_position,newHistoryPos=ArenaData.position,reward=tmpReward}
g.mainData.userdata:addGoldRecharge(tmpReward)isShowBreak=true ArenaData.history_min_position=ArenaData.position
end end if ret.result==1 then ArenaData.win_num=ArenaData.win_num+1 if not ArenaData.is_have_challeged then
ArenaData.is_have_challeged=true end end local level=myData.level local t_token,t_copper,t_exp,t_item if myData.level>=arenaConfig.win_reward_condition_lv or ret.result==1 then
t_token=arenaConfig.win_reward[1][3]t_item=arenaConfig.win_reward[2]t_copper=arenaConfig.copper_reward*level
t_exp=arenaConfig.base_exp+arenaConfig.lv_exp*level else t_token=arenaConfig.lose_reward[1][3]t_item=arenaConfig.lose_reward[2]
t_copper=0 t_exp=0 end g.mainData.userdata:addArenaCoin(t_token)g.mainData.userdata:addCopper(t_copper)g.mainData.heroFormationData:addExp2MajorHero(t_exp)
ArenaData.attack_num=ArenaData.attack_num+1 ArenaData._redPoint.timesLeft:clearState()ArenaData._redPoint.numReward:clearState()
sendNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED)local t_drop if ret.festivalDrop then t_drop=g.util:parseDropsToTable(ret.festivalDrop)
else t_drop={}end table.insert(t_drop,t_item)if ret.eggDrop then local egg_drop=g.util:parseDropsToTable(ret.eggDrop)
table.insert(t_drop,egg_drop[1])end dto.drop=t_drop if ret.draw then local t_tb=ret.draw.real g.rewardManager:addRewardsByFixTb(g.util:parseDropsToTable(t_tb),false)
end dto.type=CopyAccountDto.TYPE_ARENA dto.copper=t_copper dto.exp=t_exp dto.arena_coin=t_token dto.htid=myData.utid
dto.fightReport=ret.battleRecord dto.battle_bg=arenaConfig.arena_pic dto.backCbInstance=self if ret.result==1 then
if isShowBreak==true then dto.backCb=
function()g.moduleManager.open(g.panelNameConst.turnCardPanel,{draw=ret.draw,cb=
function()local cb=function()g.moduleManager.open(g.panelNameConst.arenaHighPositionPanel,rewardInitData,true)
end g.moduleManager.backScene()sendNotification(g.noteConst.ARENA_EXCHANGE_PLAYER_MOTION,{utid=oppoUtid,cb=cb})
end})end else dto.backCb=function()g.moduleManager.open(g.panelNameConst.turnCardPanel,{draw=ret.draw,cb=
function()g.moduleManager.backScene()end})end end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=dto})
else dto.backCb=function()g.moduleManager.backScene()end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=dto})
end end function onClearFightCd(self,ret,cost)if ret.ret=="ok"then self._mainData.my_fightCD=0 g.timerManager:removeTimer(self.FCDtimer)
sendNotification(g.noteConst.ARENA_FCDTIMER_CHANGED)sendNotification(g.noteConst.ARENA_REFRESHBTN_STATE_CHANGED)
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,cost)self._mainData.reset_cdnum=self._mainData.reset_cdnum+1
end end function onBuyChallengeTimes(self,ret,NumOfBought,callback)if ret.ret=="ok"then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,ArenaData:getCostByNum(NumOfBought))
ArenaData.buy_num=ArenaData.buy_num+NumOfBought ArenaData._redPoint.timesLeft:clearState()
sendNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED)if callback then callback()end end end
function onFetchNumReward(self,ret,numRewardId,order)tData=ArenaData._configData g.rewardListInfoManager:showInfo({tData.challenge_reward[numRewardId]})
g.rewardManager:addRewardsByFixTb({tData.challenge_reward[numRewardId]},false)ArenaData.numRewardData[order][2]=1
ArenaData:rewardDataSort()ArenaData._redPoint.numReward:clearState()sendNotification(g.noteConst.ARENA_FETCH_NUM_REWARD,numRewardId)
sendNotification(g.noteConst.ARENA_NUM_REWARD_RP)end
function onFetchReward(self,ret)if ret.ret=="ok"then self._mainData.rewardData=ret.rewards g.moduleManager.open(g.panelNameConst.arenaRewardPanel)
else g.tipsManager:showTextTips(lang("arena_16"))end end
function onRefreshPlayerList(self,ret,cost)if ret.ret=="ok"then for k,v in ipairs(ret.opponents)do self._mainData.playerData[k]=v
end sendNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED)g.spendManager:spendByInfo(g.priceTypeConst.GOLD,cost)
self._mainData.refresh_num=self._mainData.refresh_num+1 end end
function onReplay(self,ret,brid)FightProxy:decodeFightReport(ret)FightProxy:setFightBaseData({bgPic=ArenaData._configData.arena_pic})
g.battleManager:creatFight(g.fightConst.COPY_ARENA)end
function onGetTopReports(self,ret,cb)self._mainData.topReports=ret cb()end
function onLeaveArena(self,ret)g.network:removePushCallback(g.netConst.SC_ARENA_DATA_REFRESH)g.timerManager:removeTimer(self._dialogTimer)
self._dialogTimer=nil g.moduleManager.backScene()end
function buyAndChallenge(self,order,num,buyNum)if buyNum>0 then local callback=function(...)self:startQuickChallenge(order,num,true)
end self:buyChallengeTimes(buyNum,callback)else self:startQuickChallenge(order,num,true)end end
function checkChallenge5VIP(self)local myData=g.mainData.userdata local configData=g.databaseManager.arenaConfigReader:getRowById(1)
if myData.level>=configData.mChallenge_open_lv or myData.vip>=configData.mChallenge_open_vip then return true
else return false end end function refreshPlayerListView(self,top10,opponents)local tmpTbPos local myPos=ArenaData.position
local userdata=g.mainData.userdata if top10 then self._mainData.top10=top10 else top10=self._mainData.top10 or{}
end top10=top10 or{}opponents=opponents or{}self._mainData.playerData={}for _,v in ipairs(top10)do table.insert(self._mainData.playerData,v)
end if myPos>3 then local tmpPlayer={utid=userdata.utid,uid=userdata.uid,dress_id=userdata.dress_id,
quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),position=myPos,uname=userdata.uname,level=userdata.level,
fight_force=g.mainData.heroFormationData:getFc(),}for i=1,#opponents do if myPos<opponents[i].position then
table.insert(opponents,i,tmpPlayer)tmpTbPos=#top10+i break end end if not tmpTbPos then table.insert(opponents,tmpPlayer)
tmpTbPos=#top10+#opponents end for _,v in ipairs(opponents)do table.insert(self._mainData.playerData,v)
end else tmpTbPos=myPos for _,v in ipairs(opponents)do table.insert(self._mainData.playerData,v)end end
if#self._mainData.playerData>0 then tmpTbPos=math.max(1,math.min(tmpTbPos or 1,#self._mainData.playerData))
else tmpTbPos=1 end self._mainData.myTablePos=tmpTbPos end
function getGuideName(self)return"ArenaProxy"end
function guideProcess(self,guideDto)self._guideDto=guideDto g.guideManager:nextStep(guideDto,self._isGuideNextStep2)
end function guideClear(self)if self._guideDto then self._guideDto=nil self._isGuideNextStep2=false g.guideManager:unregister(self)
end end function openBuyTimesPanel(self)local buyNum=ArenaData.buy_num local vip=g.mainData.userdata.vip
local buyTimes=g.databaseManager.vipReader:getValueByVipAndKey(vip,"buy_arena_times")-buyNum local buyCost=g.util.getCostByTimes(ArenaData._configData.buy_price,buyNum)
if buyTimes>0 then local sureCb=
function()self:buyChallengeTimes(1)end local data={sureCb=sureCb,tip1=string.format(lang("arena_21"),buyCost),tip2=string.format(lang("arena_22"),buyTimes),spendNum=buyCost}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,data)elseif vip<g.databaseManager.vipReader:getMaxVipLevel()then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("arena_23"),tip2=string.format(lang("arena_24"),vip+1,g.databaseManager.vipReader:getValueByVipAndKey(vip+1,"buy_arena_times"))})
else g.alertSuspend:showAlert(lang("arena_25"))end end
function playerTalk(self)sendNotification(g.noteConst.ARENA_PLAYER_TALK)end
function _clearQuickCTimer(self)if self._quickCTimer then g.timerManager:removeTimer(self._quickCTimer)
self._quickCTimer=nil end end
end end,true)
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
_R("game/modules/arena/ArenaScene",function()return function(...)
module(...,seeall("ui.BaseScene"),package.seeall)ArenaData=g.mainData.arenaData ArenaProxy=require("game.modules.arena.ArenaProxy"):ins()
BarrageProxy=require("game.modules.barrage.BarrageProxy"):ins()ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")
ArenaPlayerItem=require("game.modules.arena.ArenaPlayerItem")ResourcesFreeCombineUI=require("game.modules.uiModule.ResourcesFreeCombineUI")
TemplateItem=require("game.struct.item.TemplateItem")Counter=require("game.struct.counter.Counter")
UIEffectUtil=require("ui.UIEffectUtil")ARM_PATH="MagicEffect/"WOMAN_ENTRY_UP_ARM="nvzhuchuchangTX_up"
WOMAN_ENTRY_DOWN_ARM="nvzhuchuchangTX_down"MAN_ENTRY_UP_ARM="nanzhuchuchangTX_up"MAN_ENTRY_DOWN_ARM="nanzhuchuchangTX_down"
c_HERORES={}CONFIG={cellNum=4}
function initc_HERORES()local idTb={1,2}local t_data for _,v in ipairs(idTb)do t_data=g.databaseManager.heroReader:getInfoById(v)
table.insert(c_HERORES,t_data.motion_id)end end initc_HERORES()
function ctor(self)super.ctor(self,options)self.soundId=g.soundConst.SOUND_ARENA_MAN_FIRST self.counter=Counter:new()
self.counter:init(2,function()self:setDataToUI()end)ArenaProxy:checkDataAvialable(function(...)self.counter:getReady()end)
self:initUI()end function initUI(self)g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/arena")self:loadRes()
self.panel=g.baseJsonUI:new("UI_arena_main")self:addWidget(self.panel)self:initComp()self.counter:getReady()
end function initComp(self)self._resourcesUI=ResourcesFreeCombineUI:new()self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
self:addChild(self._resourcesUI)self.rank=self.panel:getUIByName("Label_rank")self.myArenaTokenLab=self.panel:getUIByName("Label_myArenaToken")
self.copper=self.panel:getUIByName("Label_copper")self.arenaToken=self.panel:getUIByName("Label_arenaToken")
self.leftTimesLab=self.panel:getUIByName("Label_leftTimes")self.targetRank=self.panel:getUIByName("Label_targetRank")
self.targetCopper=self.panel:getUIByName("Label_targetCopper")self.targetArenaToken=self.panel:getUIByName("Label_targetArenaToken")
self.motionTouchPanel1=self.panel:getUIByName("Panel_motionTouch1")self.motionTouchPanel2=self.panel:getUIByName("Panel_motionTouch2")
self.shopBtn=self.panel:getUIByName("Button_shop")self.barrageBtn=self.panel:getUIByName("Button_barrage")
self.barrageBtn:setTouchEnabled(false)self.numRewardRP=self.panel:getUIByName("Image_numRewardRedP")self.shopRP=self.panel:getUIByName("Image_shopRedP")
self.playerLV=self.panel:getUIByName("ListView_bg")local vSize=g.config.visibleSize if(g.layerManager.is_need_selfAdaptation_bg)then
local width=g.config.fixSize.width local width_new=width*g.layerManager.selfAdaptation_scaleX self.playerLV:setSize(CCSize(width_new,g.config.fixSize.height))
self.playerLV:setPositionX((width-width_new)*0.5)else self.playerLV:setSize(CCSize(g.config.fixSize.width,vSize.height))
end g.util.addLabelStrokeHex(self.myArenaTokenLab,"261717",1)self.playerLV:setDirection(SCROLLVIEW_DIR_VERTICAL)
self.playerLV:setTouchEnabled(true)self.playerLV:setBounceEnabled(false)self.label_benifit1=self.panel:getUIByName("Label_benifit1")
self.label_benifit2=self.panel:getUIByName("Label_benifit2")self.button_gotoAct=self.panel:getUIByName("Button_activity")
self.label_benifit1:setVisible(false)self.label_benifit2:setVisible(false)self.button_gotoAct:setVisible(false)
g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_ARENA_RANK,function()self:checkActAvabile()
end)self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())end
function setDataToUI(self)local callback=function()if not tolua.isnull(self.barrageBtn)then self.barrageBtn:setTouchEnabled(true)
end end BarrageProxy:enterRoom(1,callback)local width=g.config.fixSize.width if(g.layerManager.is_need_selfAdaptation_bg)then
width=g.config.fixSize.width*g.layerManager.selfAdaptation_scaleX end self.playerLVA=ListViewWithBaseCellAdapter:new()
self.playerLVA:regUI(self.playerLV,ArenaPlayerItem,138,0,1,width,0)self.playerLVA:setCellExtraRect(200)
self.playerLVA:setBoundariesGap(172,0)self:onArenaCoinChange()self:onChallengeNumChg()self:onNumRewardRp()
self:onShopRedPointChg()self:onPositionChg()self.counter=nil local playerData=ArenaProxy._mainData.playerData
local LVSize=self.playerLV:getSize()local scrollHeight=#playerData*138+172-LVSize.height local SVEnentCB=function(sender,eventType)
if eventType==SCROLLVIEW_EVENT_SCROLL_TO_TOP then self:playFirstVoice()end end local cb=function(...)self.playerLVA:regScorllViewEventCb(SVEnentCB)
self:regNote()self:sceneReady()self:regGuide()end self.playerLVA:setDataAndJumpToPercent(playerData,(ArenaProxy._mainData.myTablePos*138-400)/scrollHeight*100,cb)
end function checkActAvabile(self)self.label_benifit1:setVisible(true)self.label_benifit2:setVisible(true)
self.button_gotoAct:setVisible(true)self.button_gotoAct:setTouchEnabled(true)local times=tonumber(g.mainData.userdata.currentConfig.arena_reward_factor)/10000 or 0
self.label_benifit1:setText(lang("translate_1313")..times..")")self.label_benifit2:setText(lang("translate_1313")..times..")")
end function createTabEvent(self)local tab={}tab["Button_close"]=
function()g.network:sendMsg(g.netConst.CS_ARENA_LEAVE_ARENA,function(ret,args)ArenaProxy:leaveArena()end,nil)
end tab["Button_duel"]=function()g.moduleManager.open(g.panelNameConst.arenaDuelPanel)end tab["Button_numReward"]=
function()g.moduleManager.open(g.panelNameConst.arenaNumRewardPanel)end tab["Button_barrage"]=
function()g.moduleManager.open(g.panelNameConst.barragePanel)end tab["Button_rankList"]=
function()g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.NORMAL,g.ranklistConst.ARENA})
end tab["Button_formation"]=function()g.moduleManager.open(g.panelNameConst.formationPanel)end tab["Button_shop"]=
function()self:nextGuide()AudioEngine.stopEffectByID(self.soundId)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_ARENA)
end tab["Button_plus"]=function()ArenaProxy:openBuyTimesPanel()end tab["Button_activity"]=
function()g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_52)end return tab
end function createTabSound(self)local tab={}tab["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK tab["Button_duel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_numReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_barrage"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_rankList"]=g.soundConst.SOUND_UI_PAIHANGBANG tab["Button_formation"]=g.soundConst.SOUND_TX_UI_BUZHEN
tab["Button_shop"]=g.soundConst.SOUND_SHOP tab["Button_plus"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN tab["Button_activity"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return tab end function addArmature(self,name)local data={type=g.modelConst.MT_NPC,motion_id=name,npcData={}}
self.armature=g.actionDisplayManager:creatActionSprite(data)self.armature:setPosition(ccp(0,-53))self:addNode(self.armature)
end function getName(self)return g.sceneNameConst.arenaScene end
function clear(self)self:unregGuide()BarrageProxy:leaveRoom()self:removeNote()self._resourcesUI:dispose()
if self.playerLVA then self.playerLVA:dispose()end self:removeRes()g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/arena")
super.clear(self)end function onChallengedPlayerChg(self)self.motionTouchPanel1:setTouchEnabled(true)self.motionTouchPanel2:setTouchEnabled(true)
AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_REFRESH_PLAYER)local arr=CCArray:create()t_motion=CCDelayTime:create(90/60)
arr:addObject(t_motion)t_motion=CCCallFunc:create(
function()self.motionTouchPanel1:setTouchEnabled(false)self.motionTouchPanel2:setTouchEnabled(false)end)
arr:addObject(t_motion)self:runAction(CCSequence:create(arr))local playerData=ArenaProxy._mainData.playerData
local LVSize=self.playerLV:getSize()local scrollHeight=#playerData*138+172-LVSize.height self.playerLVA:setDataAndJumpToPercent(playerData,(ArenaProxy._mainData.myTablePos*138-400)/scrollHeight*100)
end function onPositionChg(self)local positionRewardId=ArenaProxy._mainData.positionRewardId if not positionRewardId then
return end if positionRewardId==1 then targetRewardId=1 else targetRewardId=positionRewardId-1 end local rewardData=g.databaseManager.arenaRewardReader:getRowById(positionRewardId)
self.rank:setText(ArenaData.position)if rewardData and rewardData.rank_daily_reward then self.copper:setText(g.rewardManager:getNumByTable(rewardData.rank_daily_reward[1]))
self.arenaToken:setText(g.rewardManager:getNumByTable(rewardData.rank_daily_reward[2]))end local tRewardData=g.databaseManager.arenaRewardReader:getRowById(targetRewardId)
if tRewardData and tRewardData.rank and tRewardData.rank_daily_reward then self.targetRank:setText(tRewardData.rank[2])
self.targetCopper:setText(g.rewardManager:getNumByTable(tRewardData.rank_daily_reward[1]))self.targetArenaToken:setText(g.rewardManager:getNumByTable(tRewardData.rank_daily_reward[2]))
end end function onChallengeNumChg(self)local times=ArenaData:getTimesLeft()self.leftTimesLab:setText(string.format("%d",times))
self:onNumRewardRp()end function playerTalk(self)local percent=self.playerLV:getScrollToPercentVertical()
local extendNum=#ArenaProxy._mainData.playerData-CONFIG.cellNum local step=100/(extendNum+1)local talkIndex=math.floor(percent/step)+math.random(4)
local dbReader=g.databaseManager.arenaDialogReader local startID,id if talkIndex==1 then startID=1 id=math.random(startID,startID+dbReader.RANGE_CONST[1]-1)
else startID=101 id=math.random(startID,startID+dbReader.RANGE_CONST[2]-1)end local text=dbReader:getDialog(id)
local cell=self.playerLVA:getCellByIndex(talkIndex)if cell then cell:playDialog(text)end end
function onNumRewardRp(self)local b=ArenaData._redPoint.numReward:getState()self.numRewardRP:setVisible(b)
end function onShopRedPointChg(self)local b=ArenaData._redPoint.shop:getState()self.shopRP:setVisible(b)
end function playExchangePlayerMotion(self,note)self.motionTouchPanel1:setTouchEnabled(true)self.motionTouchPanel2:setTouchEnabled(true)
oldUtid=note.data.utid self.playerLVA:getCellByIndex(ArenaProxy._mainData.myTablePos):playPlayerChangeTX(oldUtid)
UIEffectUtil:delayDoCallback(self.panel,120,
function()note.data.cb()self.motionTouchPanel1:setTouchEnabled(false)self.motionTouchPanel2:setTouchEnabled(false)
end)end function _onFormationChange(self)self.ZDLNum:setText("666")end
function onArenaCoinChange(self)local arenaCoin=g.mainData.userdata.arena_coin self.myArenaTokenLab:setText(g.util.dealNumToWanStr(arenaCoin))
end function playFirstVoice(self)local data=ArenaProxy._mainData.playerData and ArenaProxy._mainData.playerData[1]
if not data or not data.utid then return end local majorHeroData=g.databaseManager.heroReader:getRowById(data.utid)
if not majorHeroData then return end if majorHeroData.sex==1 then self.soundId=g.soundConst.SOUND_ARENA_MAN_FIRST
else self.soundId=g.soundConst.SOUND_ARENA_WOMAN_FIRST end AudioEngine.playEffectByID(self.soundId)end
function getForePlayerIndex(self)return(ArenaProxy._mainData.myTablePos-1)end
function isHaveChalleged(self)return(ArenaData.is_have_challeged)end
function getGuideName(self)return"ArenaScene"end
function unregGuide(self)g.guideManager:unregister(self)end
function nextGuide(self)if self._guideAction then self:stopAction(self._guideAction)end g.guideManager:nextStep(self._guideDto)
end function regGuide(self)g.guideManager:register(self)end
function guideProcess(self,guideDto)self._guideDto=guideDto if guideDto.subFlag==2 then local function touchCb()
self:nextGuide()end g.guideUIManager:lockScreen(ccp(0,0),0,0,touchCb)return elseif guideDto.subFlag==3 then
print(self:isHaveChalleged(),"=-------self:isHaveChalleged()")if self:isHaveChalleged()then g.guideManager:jump(self._guideDto)
return end g.guideUIManager:lockScreen(ccp(0,0),0,0)local delay=CCDelayTime:create(1/60)local cb=CCCallFunc:create(function()
self.playerLVA:setTouchMovedEnabled(false)g.guideUIManager:hideBlack()g.guideUIManager:unlockScreen()
local cell=self.playerLVA:getCellByIndex(self:getForePlayerIndex())cell:regNextGuideCb(function()self:nextGuide()end)
self:_guideLogic(cell:getGuideBtn(),true)end)self:runAction(CCSequence:createWithTwoActions(delay,cb))
elseif guideDto.subFlag==4 then local btn=self.shopBtn self:_guideLogic(btn,true)elseif guideDto.subFlag==5 then
self:nextGuide()elseif guideDto.subFlag==6 then g.guideUIManager:lockScreen(ccp(0,0),0,0)UIEffectUtil:delayDoCallback(self,10,function()
g.guideUIManager:unlockScreen()self:nextGuide()end)end end
function _guideLogic(self,btn,isCenter)local _x,_y=btn:getPosition()local _size=btn:getSize()local pos=btn:getParent():convertToWorldSpace(ccp(_x,_y))
if isCenter then pos=btn:getParent():convertToWorldSpace(ccp(_x+_size.width/2,_y+_size.height/2))end pos=g.util:adapterPosition(pos,false)
if self._guideDto.isLock then g.guideUIManager:lockScreen(pos,_size.width/2,_size.height/2)if self._guideDto.isBlackBg then
g.guideUIManager:setBlack(pos,_size.width/2,_size.height/2)end end g.guideUIManager:showGuideFrame(pos,_size.width/2,_size.height/2)
end function addGuideTimer(self)local time=3 local function delayTimeCb()self:nextGuide()end local guideAction=CCSequence:createWithTwoActions(
CCDelayTime:create(time),CCCallFunc:create(delayTimeCb))self._guideAction=self:runAction(guideAction)end
function guideClear(self)if self._guideDto and self._guideDto.subFlag==3 then self.playerLVA:setTouchMovedEnabled(true)
end self._guideDto=nil end function backScene(self)super.backScene(self)BarrageProxy:showBarrageLayer(true)
end function loadRes(self)g.assetManager:loadRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_UP_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_DOWN_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_UP_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_DOWN_ARM))
self:loadHeroRes()end function removeRes(self)g.assetManager:removeRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_UP_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,WOMAN_ENTRY_DOWN_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_UP_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,MAN_ENTRY_DOWN_ARM))self:removeHeroRes()end
function loadHeroRes(self)for k,v in ipairs(c_HERORES)do g.assetManager:loadRoleRes(v)end end
function removeHeroRes(self)for k,v in ipairs(c_HERORES)do g.assetManager:removeHeroRes(v)end end
function regNote(self)regNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED,self.onChallengedPlayerChg,self)
regNotification(g.noteConst.ARENA_POSITION_CHANGED,self.onPositionChg,self)regNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED,self.onChallengeNumChg,self)
regNotification(g.noteConst.ARENA_PLAYER_TALK,self.playerTalk,self)regNotification(g.noteConst.ARENA_NUM_REWARD_RP,self.onNumRewardRp,self)
regNotification(g.noteConst.ARENA_SHOP_RED_POINT,self.onShopRedPointChg,self)regNotification(g.noteConst.ARENA_EXCHANGE_PLAYER_MOTION,self.playExchangePlayerMotion,self)
g.mainData.userdata:bindSetter("arena_coin",self.onArenaCoinChange,self)end
function removeNote(self)removeNotification(g.noteConst.ARENA_CHALLENGEDPLAYER_CHANGED,self)
removeNotification(g.noteConst.ARENA_POSITION_CHANGED,self)removeNotification(g.noteConst.ARENA_CHALLENGENUM_CHANGED,self)
removeNotification(g.noteConst.ARENA_PLAYER_TALK,self)removeNotification(g.noteConst.ARENA_NUM_REWARD_RP,self)
removeNotification(g.noteConst.ARENA_SHOP_RED_POINT,self)removeNotification(g.noteConst.ARENA_EXCHANGE_PLAYER_MOTION,self)
g.mainData.userdata:unbindSetter("arena_coin",self)end
end end,true)
