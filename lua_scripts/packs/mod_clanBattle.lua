local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/clanBattle/CleanBattleAllRankPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleAllRankCell=_RM"clanBattle.cell.CleanBattleAllRankCell"
function ctor(a,b,c)
super.ctor(a)
a.data=c
a:initlayout()
a:refreshUI()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_all_rank")
a:addWidget(a.layout)
a:setOutSideClose(true)
a.label_RankOther=a.layout:getUIByName("Label_RankOther")
a.image_place=a.layout:getUIByName("Image_Rank")
a.label_score=a.layout:getUIByName("Label_score")
a.panel_zhanli=a.layout:getUIByName("Panel_zhanli")
a.label_name=a.layout:getUIByName("Label_name")
a.image_clan_icon=a.layout:getUIByName("Image_clan_icon")
a.listView_rankReward=a.layout:getUIByName("ListView_rank")
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.listView_rankReward,CleanBattleAllRankCell,134,5,1,825,5)
end
function refreshUI(a)
local b=0
local c=a.data.selfGuildInfo
for d,e in ipairs(a.data.rankInfo)do
if c.crossGuildId==e.crossGuildId then
b=d
end
end
local f=b>0 and b or lang("armRecuit_9")
a.label_RankOther:setText(f)
a.label_RankOther:setVisible(b>3 or b==0)
a.image_place:setVisible(b<4 and b>0)
local h=b
if h>4 then
h=4
end
local i={"public_icon_rank1","public_icon_rank2","public_icon_rank3","public_icon_rank_common"}
local j=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,i[h])
a.image_place:loadTexture(j)
a.label_name:setText(c.guildName)
a.label_score:setText(c.score)
local k=c.fightForce
a.panel_zhanli:removeAllChildren()
a.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.zhandouliNumber:setPosition(ccp(1,0))
a.panel_zhanli:addChild(a.zhandouliNumber)
a.zhandouliNumber:setText(g.util.convertNumToShortStr(tonumber(k)))
local l=tonumber(c.icon or 0)
local m=g.databaseManager.clanIconReader:getIconPathById(l)
a.image_clan_icon:loadTexture(m)
a._listViewTaskAdapter:resetData(a.data.rankInfo)
end
function getName(a)return g.panelNameConst.cleanBattleAllRankPanel end
_B(_M,"removeListView",1065,"dispose",989) end)
_R("game/modules/clanBattle/CleanBattleBoxPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ItemChooseCell=_RU"itemsTipsUI.item.ItemChooseCell"
function ctor(a,b,c)super.ctor(a,b,c)a:_initLayout(c)end
function _initLayout(a,b)
a.panel=g.baseJsonUI:new("UI_Bag_ItemChoosePreview")
a.lb_info=a.panel:getUIByName("Label_info")
a.lb_title=a.panel:getUIByName("Label_title")
a.listview=a.panel:getUIByName("ListView_show")
a.lb_title:setText(lang("ui_9"))
a.lb_info:setText(string.format(lang("translate_4101"),b.gold))
a.lb_info:setAnchorPoint(ccp(0.5,0.5))
a.lb_info:setPositionX(a.lb_title:getPositionX())
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,ItemChooseCell,170,0,4,105,30)
a._listViewAdapter:resetData(b.reward)
end
_B(_M,"dispose",2062)
function getName(a)return g.panelNameConst.cleanBattleBoxPreviewPanel end end)
_R("game/modules/clanBattle/CleanBattleDailyGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleDailyGiftCell=_RM"clanBattle.cell.CleanBattleDailyGiftCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b,c)
super.ctor(a)
a.day=c.day
a.countTime=c.countTime
a:initlayout()
a:initTimer()
a:addNoter()
a:refresh()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_dailyGift")
a:addWidget(a.layout)
a.Label_time=a.layout:getUIByName("Label_time")
a.ListView_shop=a.layout:getUIByName("ListView_activityShop")
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.ListView_shop,CleanBattleDailyGiftCell,124,5,1,780,5)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refresh(a)
local b=g.mainData.cleanBattleData:getGiftData(a.day)
a._listViewRewardAdapter:resetData(b)
end
_B(_M,"createTabSound",1931,"createEventTable",2609)
function addNoter(a)regNotification(g.noteConst.NOTE_CLEANBATTLE_CHARGE_CHANGE,a.refresh,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_CLEANBATTLE_CHARGE_CHANGE,a)end
_B(_M,"removeListView",1064)
function initTimer(a)
local b=g.timeManager:getServerTime()
local c=a.countTime-b
a.Label_time:setText(c)
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(c)
end
_B(_M,"_lessTimerChangeFunc",1049,"_lessTimerComplete",168,"removeTime",2120)
function getName(a)return g.panelNameConst.cleanBattleDailyGiftPanel end
_B(_M,"dispose",2530) end)
_R("game/modules/clanBattle/CleanBattleDailyPanel",function(...) module(...,_SU"BaseUI",_PS)
CleanBattleProxy=_RM"clanBattle.CleanBattleProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleDailyCell=_RM"clanBattle.cell.CleanBattleDailyCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
SuperMapTimeUtil=_RM"superMapEmper.enterView.SuperMapTimeUtil"
function ctor(a,b)
super.ctor(a)
a:initData(b)
a:initlayout()
a:addNoter()
a:initTimer()
a:refresh()
end
function initData(a,b)
a.proxy=CleanBattleProxy:ins()
a.day=b.day or 1
a.countTime=b.countTime or 0
a.page=1
a.maxPage=math.floor((g.mainData.cleanBattleData:getMatchConfigDB().stepBoxCount-1)/3)+1
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_dailyDetail")
a:addChild(a.layout)
a.Label_totalScore=a.layout:getUIByName("Label_totalScore")
a.Label_score_num=a.layout:getUIByName("Label_score_num")
a.ProgressBar_score=a.layout:getUIByName("ProgressBar_score")
a.Image_bar_guang=a.layout:getUIByName("Image_bar_guang")
a.boxBtnList={}
a.boxPriceList={}
a.boxScoreList={}
for b=1,3 do
a.boxBtnList[b]=a.layout:getUIByName(string.format("Button_box%d",b))
a.boxPriceList[b]=a.layout:getUIByName(string.format("Label_price%d",b))
a.boxScoreList[b]=a.layout:getUIByName(string.format("Label_score%d",b))
end
a.imageDotList={}
for c=1,a.maxPage do
a.imageDotList[c]=a.layout:getUIByName(string.format("Image_dot_%d",c))
end
a.Label_time=a.layout:getUIByName("Label_time")
a.Label_totalScore=a.layout:getUIByName("Label_totalScore")
a.Label_dailyName=a.layout:getUIByName("Label_dailyName")
g.util.addLabelStrokeHex(a.Label_dailyName,"72360b")
a.ListView_achievement=a.layout:getUIByName("ListView_achievement")
a._listViewAchievementAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAchievementAdapter:regUI(a.ListView_achievement,CleanBattleDailyCell,35,5,1,868,5)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refresh(a,b)
if b and b.data then
a.day=b.data.day
a.countTime=b.data.countTime
a:initTimer()
end
a.themeData=g.mainData.cleanBattleData:getThemeData()[a.day]
a.Label_dailyName:setText(a.themeData.db.themeName)
local c=g.mainData.cleanBattleData:getCleanScore()
a.Label_totalScore:setText(c)
a.Label_score_num:setText(c)
local d=a.themeData.stepRewardLimit[a.page][3]
local e=a.themeData.stepRewardLimit[a.page]
local f=g.mainData.cleanBattleData:getMatchConfigDB().stepBoxPos
local h=1
for i=3,1,-1 do
if c<=e[i]then
h=i
end
end
local j=0
local k=0
local l=h-1
if f[l]then
j=f[l]
k=e[l]
end
if a.page>1 then
k=a.themeData.stepRewardLimit[a.page-1][3]
end
local m=100
if c<=d then
m=j+(c-k)/(e[h]-k)*(f[h]-j)
end
a.ProgressBar_score:setPercent(m>0 and m or 0)
a.Image_bar_guang:setPositionX(m/100*817-817/2)
a.Image_bar_guang:setVisible(m>=1 and m<100)
local n={2,1,3}
for o=1,3 do
a.boxPriceList[o]:setText(a.themeData.stepRewardValue[a.page][o])
a.boxScoreList[o]:setText(string.format(lang("translate_4118"),a.themeData.stepRewardLimit[a.page][o]))
local p=a.themeData.stepReward[a.page][o][2]
local q=g.mainData.cleanBattleData:getBoxState(a.day,a.page,o,p)
local r=(a.page-1)*3+o
local s=string.format("%sbox/public_clanBattle_box%d_%d.png",g.resPathConst.PublicSource,r,n[q])
a.boxBtnList[o]:loadTextures(s,s,s)
end
for t=1,a.maxPage do
a.imageDotList[t]:setVisible(a.page==t)
end
a._listViewAchievementAdapter:resetData(a.themeData.db.openAch)
a._listViewAchievementAdapter:centeringContents()
end
function initTimer(a)
local b=g.timeManager:getServerTime()
if a.day>=#g.databaseManager.clanBattleThemeReader:getAllIds()then
a.countTime=SuperMapTimeUtil:getLastDaycountDown()
end
local c=a.countTime-b
a.Label_time:setText(c)
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(c)
end
_B(_M,"_lessTimerChangeFunc",1049,"_lessTimerComplete",168,"removeTime",2120)
function createTabSound(a)
local b={}
b["Button_left"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_right"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,3 do
b[string.format("Button_box%d",c)]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function chagePage(a,b)
a.page=a.page+b
if a.page>a.maxPage then
a.page=a.maxPage
end
if a.page<1 then
a.page=1
end
a:refresh()
end
function createEventTable(a)
local b={}
b["Button_left"]=function()
a:chagePage(-1)
end
b["Button_right"]=function()
a:chagePage(1)
end
for c=1,3 do
b[string.format("Button_box%d",c)]=function()
local b=g.mainData.cleanBattleData:getBoxState(a.day,a.page,c,a.themeData.stepReward[a.page][c][2])
if b==2 or b==3 then
g.moduleManager.open(g.panelNameConst.cleanBattleBoxPreviewPanel,{reward=a.themeData.stepReward[a.page][c][1],gold=a.themeData.stepRewardValue[a.page][c]})
else
a.proxy:sendGetReward(a.themeData.stepReward[a.page][c],a.day)
end
end
end
return b
end
function addNoter(a)
regNotification(g.noteConst.NOTE_CLEANBATTLE_PHASE_CHANGE,a.refresh,a)
regNotification(g.noteConst.NOTE_CLEANBATTLE_SCORE_CHANGE,a.refresh,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_CLEANBATTLE_PHASE_CHANGE,a)
removeNotification(g.noteConst.NOTE_CLEANBATTLE_SCORE_CHANGE,a)
end
_B(_M,"createInstance",239,"removeListView",1061)
function dispose(a)
a:removeNoter()
a:removeTime()
a:removeListView()
super.dispose(a)
end end)
_R("game/modules/clanBattle/CleanBattleDetailPanel",function(...) module(...,_SU"BaseUI",_PS)
SuperMapEmperConst=_RC"SuperMapEmperConst"
CleanBattleProxy=_RM"clanBattle.CleanBattleProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleDetailCell=_RM"clanBattle.cell.CleanBattleDetailCell"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
HeadIcon=_RU"headIcon.headIcon"
function ctor(a,b)
super.ctor(a)
a.proxy=CleanBattleProxy:ins()
a:initlayout()
a:addNoter()
a:initTimer(b)
a:refresh({data=b})
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_battleDetail")
a:addChild(a.layout)
a.label_time=a.layout:getUIByName("Label_time")
a.label_timeTitle=a.layout:getUIByName("Label_timeTitle")
a.label_server={}
a.label_clanName={}
a.label_score={}
a.image_clanIcon={}
a.label_mvpName={}
a.panel_mvpHead={}
a.label_percent={}
a.image_result={}
local b=g.mainData.cleanBattleData:getCleanInfo()
local c=g.mainData.cleanBattleData:getMvpInfo()
local d=g.mainData.cleanBattleData:isMatch()
local e={string.format("s%d.%s",g.mainData.userdata.server_id%10000,b.guildName),""}
local f={b.guildFightForce,""}
local h={b.guildIcon,""}
local i={b.guildScoreTheme,""}
local j=b.guildScoreTheme
local k={c.guildTodayMvp,""}
local l=0
if d then
e[2]=string.format("s%d.%s",b.matchServerId%10000,b.matchName)
f[2]=b.matchFightForce
h[2]=b.matchIcon
i[2]=b.matchScoreTheme
k[2]=c.matchTodayMvp
j=j+b.matchScoreTheme
l=b.matchScoreVictory
end
local m=math.ceil(b.guildScoreTheme/j*100)
if j==0 then
m=50
end
a.progressBar_score=a.layout:getUIByName("ProgressBar_score")
a.progressBar_score:setPercent(m)
a.Image_bar_guang=a.layout:getUIByName("Image_bar_guang")
a.Image_bar_guang:setPositionX(m/100*760-760/2)
a.Image_bar_guang:setVisible(m>=1)
local n=math.floor(m)
local o={string.format("%d%%",m),string.format("%d%%",100-m)}
for p=1,2 do
a.label_server[p]=a.layout:getUIByName(string.format("Label_server%d",p))
a.label_server[p]:setText(e[p])
a.label_score[p]=a.layout:getUIByName(string.format("Label_score%d",p))
a.label_score[p]:setText(i[p])
a.label_percent[p]=a.layout:getUIByName(string.format("Label_percent%d",p))
a.label_percent[p]:setText(o[p])
a.label_mvpName[p]=a.layout:getUIByName(string.format("Label_mvpName%d",p))
if k[p]~=""then
a.label_mvpName[p]:setText(k[p].userInfo.uname)
a.label_mvpName[p]:setColor(ccc3(g.qualityColourConst.getColourByQualityId(k[p].userInfo.quality)))
else
a.label_mvpName[p]:setVisible(false)
end
a.panel_mvpHead[p]=a.layout:getUIByName(string.format("Panel_mvpHead%d",p))
if k[p]~=""then
a:setHeadImage(a.panel_mvpHead[p],k[p].userInfo)
else
a.panel_mvpHead[p]:setVisible(false)
end
a.image_clanIcon[p]=a.layout:getUIByName(string.format("Image_clanIcon%d",p))
if h[p]~=""then
local q=tonumber(h[p]or 0)
local r=g.databaseManager.clanIconReader:getIconPathById(q)
a.image_clanIcon[p]:loadTexture(r)
else
a.image_clanIcon[p]:setVisible(false)
end
a.image_result[p]=a.layout:getUIByName(string.format("Image_result%d",p))
a.image_result[p]:setVisible(false)
end
a.label_result=a.layout:getUIByName("Label_result")
a.label_result1=a.layout:getUIByName("Label_result_1")
a.label_result:setText(b.guildSocreVicroty)
a.label_result1:setText(l)
local s={
{a.label_server[1],"601303"},
{a.label_server[2],"25262b"},
{a.label_mvpName[1],"000000"},
{a.label_mvpName[2],"000000"},
}
for t,u in ipairs(s)do
g.util.addLabelStrokeHex(u[1],u[2])
end
a.listView_achievement=a.layout:getUIByName("ListView_achievement")
a._listViewAchievementAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAchievementAdapter:regUI(a.listView_achievement,CleanBattleDetailCell,53,0,1,800,5)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function setHeadImage(a,b,c)
b:removeAllChildren()
local d=c.quality
local e=c.dress_id
local f=c.avatar_id or 0
local g=c.title_id or 0
a.headImage=HeadIcon:new()
local h={
utid=c.utid,
size=100,
quality=d,
fashionId=e,
frameId=f,
title_id=g,
}
a.headImage:setData(h)
b:addChild(a.headImage)
end
function refresh(a,b)
local c=lang("ui_3066")
if b and b.data then
local d=g.mainData.cleanBattleData:getCleanInfo()
local e={"public_word_clanBattle_win","public_word_clanBattle_bai"}
for f=1,2 do
a.image_result[f]:setVisible(b.data.phase==SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_DISPLAY_PHASE)
if d.guildSocreVicroty<d.matchScoreVictory then
e={"public_word_clanBattle_bai","public_word_clanBattle_win"}
end
local h=string.format("%sword/%s.png",g.resPathConst.PublicSource,e[f])
a.image_result[f]:loadTexture(h)
end
if b.data.phase==SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_DISPLAY_PHASE then
c=lang("translate_4115")
elseif b.data.phase==SuperMapEmperConst.CLANBATTLE_PHASE.MATCHING_PHASE then
c=lang("translate_4116")
end
a:initTimer({endTime=b.data.countTime})
end
a.label_timeTitle:setText(c)
a._listViewAchievementAdapter:resetData(g.databaseManager.clanBattleThemeReader:getAllIds())
end
function initTimer(a,b)
local c=g.timeManager:getServerTime()
local d=b.endTime-c
a.label_time:setText(d)
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(d)
end
_B(_M,"_lessTimerChangeFunc",1049,"_lessTimerComplete",168,"removeTime",2120)
function createTabSound(a)
local b={}
b["Button_look"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_mvpHead2_touch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_look"]=function()
a.proxy:getMemberInfo()
end
b["Panel_mvpHead2_touch"]=function()
local a=g.mainData.cleanBattleData:getMvpInfo()
local b=g.mainData.cleanBattleData:getCleanInfo()
a.matchTodayMvp.userInfo.guild_name=b.matchName
g.moduleManager.open(g.panelNameConst.ranklistFiendInfoPanel,a.matchTodayMvp.userInfo)
end
return b
end
_B(_M,"addNoter",1450,"removeNoter",854,"removeListView",1061,"createInstance",239,"dispose",2530) end)
_R("game/modules/clanBattle/CleanBattleGuildMvpPanel",function(...) module(...,_SU"BaseUI",_PS)
SuperMapEmperConst=_RC"SuperMapEmperConst"
CleanBattleProxy=_RM"clanBattle.CleanBattleProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListItem=_RM"clanBattle.cell.CleanBattleDailyGiftItemCell"
function ctor(a)
super.ctor(a)
a.proxy=CleanBattleProxy:ins()
a:initlayout()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_clan_rank")
a:addChild(a.layout)
a._listViewRankAdapter={}
a.label_clan_name={}
a.label_player_name={}
a.label_clan_server={}
a.listView_rank_reward={}
a.image_clan_icon={}
a.panel_title={}
a.panel_hero_lh={}
a.image_mvp={}
a.label_no_rank={}
a.Panel_rank={}
a._lihui_sprite={}
a.armature={}
for b=1,3 do
a.label_clan_name[b]=a.layout:getUIByName(string.format("Label_clan_name%d",b))
a.image_clan_icon[b]=a.layout:getUIByName(string.format("Image_clan_icon%d",b))
a.label_clan_server[b]=a.layout:getUIByName(string.format("Label_clan_server%d",b))
a.label_player_name[b]=a.layout:getUIByName(string.format("Label_player_name%d",b))
a.listView_rank_reward[b]=a.layout:getUIByName(string.format("ListView_rank_reward%d",b))
a._listViewRankAdapter[b]=ListViewWithBaseCellAdapter:new()
a._listViewRankAdapter[b]:regUI(a.listView_rank_reward[b],ListItem,60,5,1,60,0)
a.panel_title[b]=a.layout:getUIByName(string.format("Panel_title%d",b))
a.panel_hero_lh[b]=a.layout:getUIByName(string.format("Panel_hero_lh%d",b))
a.label_no_rank[b]=a.layout:getUIByName(string.format("Label_no_rank%d",b))
a.label_no_rank[b]:setVisible(true)
a.Panel_rank[b]=a.layout:getUIByName(string.format("Panel_rank%d",b))
a.Panel_rank[b]:setVisible(false)
end
local c={
a.label_clan_name[1],a.label_clan_name[2],a.label_clan_name[3],
a.label_player_name[1],a.label_player_name[2],a.label_player_name[3],
a.label_clan_server[1],a.label_clan_server[2],a.label_clan_server[3]}
for d,e in ipairs(c)do
g.util.addLabelStrokeHex(e,"060606")
end
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_rank_bt"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_rank_bt"]=function()
a.proxy:getAllRankInfo()
end
return b
end
function refresh(a,b)
if not b then
return
end
local c=g.mainData.cleanBattleData:getRankReward(3)
local d=g.mainData.cleanBattleData:getMatchConfigDB().large_pic
for e=1,3 do
local f=b[e]
a.Panel_rank[e]:setVisible(not g.util:tableIsNil(f))
a.label_no_rank[e]:setVisible(g.util:tableIsNil(f))
if not g.util:tableIsNil(f)then
a.label_clan_name[e]:setText(string.format("%s",f.guild_name))
local h=tonumber(f.guild_icon or 0)
local i=g.databaseManager.clanIconReader:getIconPathById(h)
a.image_clan_icon[e]:loadTexture(i)
a.label_clan_server[e]:setText(string.format("s%d",f.server_id%10000))
a.label_player_name[e]:setText(f.uname)
local j=f.quality or 1
local k=ccc3(g.qualityColourConst.getColourByQualityId(j))
a.label_player_name[e]:setColor(k)
a._listViewRankAdapter[e]:resetData(c[e].reward)
a._listViewRankAdapter[e]:centeringContents()
a.panel_title[e]:removeAllChildren()
local l=g.databaseManager.playerTitleReader:getRowById(d[e])
local m={}
m.type=g.modelConst.MT_NORMALEFFECT
m.motion_id=l.arma_file
m.path="common/"
a.armature[e]=g.actionDisplayManager:getActionSprite(m)
a.armature[e]:setScale(1)
a.panel_title[e]:addNode(a.armature[e])
a.armature[e]:playArmature(l.large_pic)
if f.utid then
local n=f.dress_id
local o=f.utid
local p=g.databaseManager.heroReader:getInfoById(o)
local q=nil
local r=p.sex
if n then
local s=g.databaseManager.fashionReader:getRowById(n)
q=s.lihui_id[r]
else
q=p.lh_id
end
if q then
a._lihui_sprite[e]=g.spineSpriteManager:getLihuiSprite(q)
a._lihui_sprite[e]:setAnchorPoint(ccp(0.5,0))
a.panel_hero_lh[e]:addChild(a._lihui_sprite[e])
end
end
end
end
end
function removeLihui(a)
for b=1,3 do
if a._lihui_sprite[b]then
a._lihui_sprite[b]:dispose()
a._lihui_sprite[b]:removeFromParentAndCleanup(true)
end
a._lihui_sprite[b]=nil
end
end
function removeArmature(a)
for b=1,3 do
if a.armature[b]then
a.armature[b]:dispose()
a.armature[b]:removeFromParentAndCleanup(true)
end
a.armature[b]=nil
end
end
function removeList(a)
for b=1,3 do
if a._listViewRankAdapter[b]then
a._listViewRankAdapter[b]:dispose()
a._listViewRankAdapter[b]=nil
end
end
end
_B(_M,"createInstance",239)
function dispose(a)
a:removeLihui()
a:removeList()
a:removeArmature()
super.dispose(a)
end end)
_R("game/modules/clanBattle/CleanBattleLegionInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleLegionInfoCell=_RM"clanBattle.cell.CleanBattleLegionInfoCell"
function ctor(a,b,c)
super.ctor(a,b)
a.data=c
a:initlayout()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_clanInfo")
a:addWidget(a.layout)
a:setOutSideClose(true,false)
local b=g.mainData.cleanBattleData:getCleanInfo()
if a.data.info then
b=a.data.info or{}
end
local c=b.guild_name or b.matchName
local d=b.guild_server_id or b.matchServerId
local e=a.layout:getUIByName("Label_clanName")
e:setText(string.format("%s[s%d]",c,d%10000))
local f=b.guild_fight_force or b.matchFightForce
local h=a.layout:getUIByName("Panel_zhanli")
local i=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,gap)
h:addChild(i)
i:setText(g.util.dealNumToWanStr(tonumber(f)))
local j=b.guild_level or b.matchGuildLevel
local k=a.layout:getUIByName("Label_clan_level")
k:setText(string.format("LV.%d",j))
local l=a.layout:getUIByName("Label_server")
l:setText("")
local m=a.layout:getUIByName("Image_juntuan_tx")
local n=b.guild_icon or b.matchIcon
local o=g.databaseManager.clanIconReader:getIconPathById(n)
m:loadTexture(o)
local p=b.leader_uname or b.matchLeaderName
local q=b.leader_quality or b.matchLeaderQuality
local r=a.layout:getUIByName("Label_tuanzhang_name")
r:setText(p)
r:setColor(ccc3(g.qualityColourConst.getColourByQualityId(q)))
g.util.addLabelStrokeHex(r,"000000")
local s=b.guild_member_num or b.matchMemberNum
local t=b.guild_member_max_num or b.matchMemberNumMax
local u=a.layout:getUIByName("Label_clan_chengyuan")
u:setText(string.format("%d/%d",s,t))
a.ListView_player=a.layout:getUIByName("ListView_show")
a._listViewPlayerAdapter=ListViewWithBaseCellAdapter:new()
a._listViewPlayerAdapter:regUI(a.ListView_player,CleanBattleLegionInfoCell,92,0,3,262,0)
a._listViewPlayerAdapter:resetData(a.data.member)
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.cleanBattleLegionInfoPanel end end)
_R("game/modules/clanBattle/CleanBattlePanel",function(...) module(...,_SU"BasePanel",_PS)
SuperMapEmperConst=_RC"SuperMapEmperConst"
SuperMapTimeUtil=_RM"superMapEmper.enterView.SuperMapTimeUtil"
CleanBattleProxy=_RM"clanBattle.CleanBattleProxy"
CleanBattleDailyPanel=_RM"clanBattle.CleanBattleDailyPanel"
CleanBattleDetailPanel=_RM"clanBattle.CleanBattleDetailPanel"
CleanBattleRushPanel=_RM"clanBattle.CleanBattleRushPanel"
CleanBattleGuildMvpPanel=_RM"clanBattle.CleanBattleGuildMvpPanel"
CleanBattlePageCell=_RM"clanBattle.cell.CleanBattlePageCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossProxy=_RM("clanBattle.clanBattleBoss.CleanBattleBossProxy"):ins()
function ctor(a)
super.ctor(a)
g.mainData.cleanBattleData:resetState()
a.proxy=CleanBattleProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a.item={}
a.curPage=g.mainData.cleanBattleData:getCurPageID()
a.phase=nil
a:initlayout()
a:addNoter()
a:initTimer()
a.timeId=g.timerManager:addTimer(1,function()
a:initTimer()
end)
a:refreshUI()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_main")
a:addWidget(a.layout)
a.panel_show=a.layout:getUIByName("Panel_show")
a.panel_activityPreview=a.layout:getUIByName("Panel_activityPreview")
a.Label_previewTime=a.layout:getUIByName("Label_previewTime")
a.image_red_detail=a.layout:getUIByName("Image_red_dailyDetail")
a.image_red_clanRush=a.layout:getUIByName("Image_red_clanRush")
a.Button_dailyGift=a.layout:getUIByName("Button_dailyGift")
a.ListView_page=a.layout:getUIByName("ListView_tab_show")
a._listViewPageAdapter=ListViewWithBaseCellAdapter:new()
a._listViewPageAdapter:regUI(a.ListView_page,CleanBattlePageCell,150,5,1,65,0)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refreshUI(a,b)
if b and b.data and b.data.curPage~=SuperMapEmperConst.PAGEID.BOSS then
a.curPage=b.data.curPage
elseif b and b.data and b.data.curPage==SuperMapEmperConst.PAGEID.BOSS then
if not g.mainData.cleanBattleBossData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_3373"))
else
CleanBattleBossProxy:getInfo(function(a)
if a then g.moduleManager.open(g.panelNameConst.cleanBattleBossPanel)end
end)
end
return
end
local c=false
if a.curPage==SuperMapEmperConst.PAGEID.BOSS then
c=true
a.curPage=SuperMapEmperConst.PAGEID.DAILY
end
local d={CleanBattleDailyPanel,CleanBattleDetailPanel,CleanBattleGuildMvpPanel,nil,CleanBattleRushPanel}
if not a.item[a.curPage]and d[a.curPage]then
a.item[a.curPage]=d[a.curPage]:new({phase=a.phase,countTime=a.countTime,
day=a.day,endTime=SuperMapTimeUtil:getThemeEndTime()})
a.panel_show:addChild(a.item[a.curPage])
end
for e,f in pairs(d)do
if e==SuperMapEmperConst.PAGEID.RANK and a.curPage==SuperMapEmperConst.PAGEID.RANK then
a.proxy:getTopMvpInfo(function(b)
if a.item[e]then
a.item[e]:setVisible(e==a.curPage)
a.item[e]:refresh(b)
end
end)
else
if a.item[e]then
a.item[e]:setVisible(e==a.curPage)
end
end
end
a.panel_activityPreview:setVisible(a.phase==SuperMapEmperConst.CLANBATTLE_PHASE.PREPARATION_PHASE)
local h=a.phase>SuperMapEmperConst.CLANBATTLE_PHASE.MATCHING_PHASE and
a.phase<SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_DISPLAY_PHASE
a.Button_dailyGift:setVisible(h)
a._listViewPageAdapter:resetData(g.mainData.cleanBattleData:getPageArray())
if c then
if not g.mainData.cleanBattleBossData:isFunctionOpen()then
g.alertSuspend:showAlert(lang("translate_3373"))
else
CleanBattleBossProxy:getInfo(function(a)
if a then g.moduleManager.open(g.panelNameConst.cleanBattleBossPanel)end
end)
end
end
end
function addNoter(a)
regNotification(g.noteConst.NOTE_CLEANBATTLE_PAGE_CHANGE,a.refreshUI,a)
regNotification(g.noteConst.NOTE_CLEANBATTLE_SCORE_CHANGE,a.refreshUI,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_CLEANBATTLE_PAGE_CHANGE,a)
removeNotification(g.noteConst.NOTE_CLEANBATTLE_SCORE_CHANGE,a)
end
function initTimer(a)
local b,c,d,e=SuperMapTimeUtil:getcountDown()
if a.phase~=b then
sendNotification(g.noteConst.NOTE_CLEANBATTLE_PHASE_CHANGE,{phase=b,startTime=c,countTime=d,day=e})
a.phase=b
a.countTime=d
a.day=e
if a.phase==SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_DISPLAY_PHASE then
g.mainData.cleanBattleData:setCurPageID(SuperMapEmperConst.PAGEID.DETAIL)
a.curPage=SuperMapEmperConst.PAGEID.DETAIL
end
a:refreshUI()
end
local f=g.timeManager:getServerTime()
local h=a.countTime-f
a.Label_previewTime:setText(g.timeUtil:getTimeString(h))
if a.phase==SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_CLOSE_PHASE then
a:close()
end
end
function createTabSound(a)
local b={}
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_dailyGift"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_soreRank"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_Reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_exit"]=function()
a:close()
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,120)
end
b["Button_dailyGift"]=function()
g.moduleManager.open(g.panelNameConst.cleanBattleDailyGiftPanel,{day=a.day,countTime=a.countTime})
end
b["Button_soreRank"]=function()
if not g.mainData.cleanBattleData:isMatch()then
return g.alertSuspend:showAlert(lang("translate_4102"))
end
a.proxy:updateRankInfo(function()
g.moduleManager.open(g.panelNameConst.cleanBattleRankPanel)
end)
end
b["Button_Reward"]=function()
g.moduleManager.open(g.panelNameConst.cleanBattleRewardPanel)
end
return b
end
function dispose(a)
if a.timeId then
g.timerManager:removeTimer(a.timeId)
a.timeId=nil
end
a:removeNoter()
a._listViewPageAdapter:dispose()
a._listViewPageAdapter=nil
for b=1,5 do
if a.item[b]then
a.item[b]:dispose()
a.item[b]:removeFromParentAndCleanup(true)
a.item[b]=nil
end
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.cleanBattlePanel end end)
_R("game/modules/clanBattle/CleanBattlePopupPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleDailyGiftItemCell=_RM"clanBattle.cell.CleanBattleDailyGiftItemCell"
CleanBattlePopCell=_RM"clanBattle.cell.CleanBattlePopCell"
SuperMapTimeUtil=_RM"superMapEmper.enterView.SuperMapTimeUtil"
_B(_M,"ctor",1019)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_popup")
a:addWidget(a.layout)
a:setOutSideClose(true)
local b=g.mainData.cleanBattleData:getCleanInfo()
local c=g.mainData.cleanBattleData:getMvpInfo()
local d={g.mainData.userdata.server_id%10000,b.matchServerId%10000}
local e={tonumber(b.guildFightForce),tonumber(b.matchFightForce)}
local f={b.guildIcon,b.matchIcon}
local h={b.guildName,b.matchName}
label_result=a.layout:getUIByName("Label_78")
label_result:setText(string.format("%d:%d",b.guildSocreVicroty,b.matchScoreVictory))
local i={}
local j={}
local k={}
local l={}
for m=1,2 do
i[m]=a.layout:getUIByName(string.format("Panel_zhanli%d",m))
local n=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
i[m]:addChild(n)
n:setText(g.util.convertNumToShortStr(e[m]))
j[m]=a.layout:getUIByName(string.format("Image_clanIcon%d",m))
local o=tonumber(f[m]or 0)
local p=g.databaseManager.clanIconReader:getIconPathById(o)
j[m]:loadTexture(p)
k[m]=a.layout:getUIByName(string.format("Label_server%d",m))
k[m]:setText(string.format("s%d.%s",d[m]%10000,h[m]))
end
local q={
{label_result,"321a11"},
{k[1],"601303"},
{k[2],"25262b"}
}
for r,s in ipairs(q)do
g.util.addLabelStrokeHex(s[1],s[2])
end
local t,u,v,w=SuperMapTimeUtil:getcountDown()
a.listView_achTypeIcon=a.layout:getUIByName("ListView_achTypeIcon")
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.listView_achTypeIcon,CleanBattlePopCell,52,0,1,48,5)
a._listViewTaskAdapter:resetData(g.mainData.cleanBattleData:getTaskIcon(w))
a.listView_reward=a.layout:getUIByName("ListView_reward")
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.listView_reward,CleanBattleDailyGiftItemCell,100,5,1,100,5)
a._listViewRewardAdapter:resetData(g.mainData.cleanBattleData:getThemeGift(w))
end
function removeListView(a)
a._listViewTaskAdapter:dispose()
a._listViewTaskAdapter=nil
a._listViewRewardAdapter:dispose()
a._listViewRewardAdapter=nil
end
function getName(a)return g.panelNameConst.cleanBattlePopupPanel end
_B(_M,"dispose",989) end)
_R("game/modules/clanBattle/CleanBattleProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.cleanBattleData}end
function _moduleRequestMethodName(a)return g.netConst.CS_CLEANBATTLE_GETINFO end
function parseData(a,b)g.mainData.cleanBattleData:setMvpInfo(b)end
function sendGetReward(a,b,c)
if not g.mainData.cleanBattleData:isOpen()then
return
end
local d=b[1]
if g.util:checkBagsFullByRewards(d)then
return
end
g.network:sendMsg(g.netConst.CS_CLEANBATTLE_RECEIVEREWARD,function(a,e)
if a=="not enough score"then
return g.alertSuspend:showAlert(lang("translate_4103"))
end
if a=="not theme time"or a=="close"then
return g.alertSuspend:showAlert(lang("translate_4104"))
end
g.mainData.cleanBattleData:setGetBoxId(c,b[2])
g.rewardManager:addRewardsByFixTb(d,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
sendNotification(g.noteConst.NOTE_CLEANBATTLE_SCORE_CHANGE)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_CLANBATTLE,isShow=g.mainData.cleanBattleData:updateRedPoint(),isAct=true})
end,{b[2]})
end
function updateRankInfo(a,b)
g.network:sendMsg(g.netConst.CS_CLEANBATTLE_GETRANK,function(a,c)
if#a.daily==0 and#a.weekly==0 then
return g.alertSuspend:showAlert(lang("translate_4105"))
end
g.mainData.cleanBattleData:setRankInfo(a)
if b then
b()
end
end,{})
end
function useVoucher(a,b)
if not g.mainData.cleanBattleData:isOpen()then
return
end
g.network:sendMsg(g.netConst.CS_CLEANBATTLE_USEVOUCHER,function(a,b)
end,{b})
end
function sendMatch(a)
g.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_GET_BASEINFO,function(a,b)
g.mainData.superMapData:parseData(a)
if not g.mainData.superMapData:canJoin()then
return g.alertSuspend:showAlert(lang("translate_3616"))
end
g.moduleManager.open(g.sceneNameConst.superMapScene,nil,true)
end,{})
end
function getMemberInfo(a)
g.network:sendMsg(g.netConst.CS_CLEANBATTLE_GETMEMBERINFO,function(a,b)
if not g.mainData.cleanBattleData:isMatch()then
return g.alertSuspend:showAlert(lang("translate_4117"))
end
g.moduleManager.open(g.panelNameConst.cleanBattleLegionInfoPanel,a)
end,{})
end
function getAllRankInfo(a)
g.network:sendMsg(g.netConst.CS_CLEANBATTLE_GETALLRANK,function(a,b)
g.moduleManager.open(g.panelNameConst.cleanBattleAllRankPanel,a)
end,{})
end
function getTopMvpInfo(a,b)
g.network:sendMsg(g.netConst.CS_CLEANBATTLE_GETTOPMVP,function(a,c)
if b then
b(a)
end
end,{})
end
function getGuildInfo(a,b)
g.network:sendMsg(g.netConst.CS_CLEANBATTLE_GETGUILDINFO,function(a,b)
g.moduleManager.open(g.panelNameConst.cleanBattleLegionInfoPanel,a)
end,{b})
end end)
_R("game/modules/clanBattle/CleanBattleRankPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleRankCell=_RM"clanBattle.cell.CleanBattleRankCell"
SuperMapTimeUtil=_RM"superMapEmper.enterView.SuperMapTimeUtil"
HeadIcon=_RU"headIcon.headIcon"
function ctor(a)
super.ctor(a)
a.curPage=1
a.isSelf=false
a:initlayout()
a:refreshUI()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_rank")
a:addWidget(a.layout)
a:setOutSideClose(true)
a.label_RankOther=a.layout:getUIByName("Label_RankOther")
a.image_place=a.layout:getUIByName("Image_408")
a.label_score=a.layout:getUIByName("Label_score")
a.label_name=a.layout:getUIByName("Label_name")
a.label_player_name=a.layout:getUIByName("Label_player_name")
a.panel_head=a.layout:getUIByName("Panel_head")
a.button_dailyRank=a.layout:getUIByName("Button_dailyRank")
a.label_dailyRankName=a.layout:getUIByName("Label_dailyRankName")
a.label_dailyRankName_select=a.layout:getUIByName("Label_dailyRankName_select")
a.button_weeklyRank=a.layout:getUIByName("Button_weeklyRank")
a.label_weeklyRankName=a.layout:getUIByName("Label_weeklyRankName")
a.label_weeklyRankName_select=a.layout:getUIByName("Label_weeklyRankName_select")
local b={
{a.label_dailyRankName,"261717"},
{a.label_dailyRankName_select,"5c3320"},
{a.label_dailyRankName,"261717"},
{a.label_dailyRankName_select,"5c3320"},
{a.label_player_name,"000000"},
}
for c,d in ipairs(b)do
g.util.addLabelStrokeHex(d[1],d[2])
end
a.checkBox_me=a.layout:getUIByName("CheckBox_39")
local function e(b,c)
if c==CHECKBOX_STATE_EVENT_SELECTED then
a.isSelf=true
elseif c==CHECKBOX_STATE_EVENT_UNSELECTED then
a.isSelf=false
end
a.checkBox_me:setSelectedState(a.isSelf)
a:refreshUI()
end
a.checkBox_me:setSelectedState(a.isSelf)
a.checkBox_me:addEventListenerCheckBox(e)
a.listView_rankReward=a.layout:getUIByName("ListView_rank")
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.listView_rankReward,CleanBattleRankCell,107,5,1,564,5)
a:setHeadImage(a.panel_head)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function setHeadImage(a,b)
local c=g.mainData.herosData:getMajorHeroInfo():getQuality()
local d=g.mainData.userdata.dress_id
local e=g.mainData.userdata.avatar_id or 0
local f=g.mainData.playerTitleData:getMyTitle()or 0
a.headImage=HeadIcon:new()
local h={
utid=g.mainData.userdata.utid,
size=100,
quality=c,
fashionId=d,
frameId=e,
title_id=f,
}
a.headImage:setData(h)
b:addChild(a.headImage)
end
function refreshUI(a)
a.label_dailyRankName:setVisible(a.curPage==2)
a.label_dailyRankName_select:setVisible(a.curPage==1)
a.label_weeklyRankName:setVisible(a.curPage==1)
a.label_weeklyRankName_select:setVisible(a.curPage==2)
local b=g.mainData.cleanBattleData:getRankList(a.curPage==1,a.isSelf)
a._listViewTaskAdapter:resetData(b)
local c=g.mainData.cleanBattleData:getRank()
local d=c or 1
if d>4 then
d=4
end
local e={"public_icon_rank1","public_icon_rank2","public_icon_rank3","public_icon_rank_common"}
local f=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,e[d])
if c then
a.label_RankOther:setText(c)
else
a.label_RankOther:setText(lang("armRecuit_9"))
end
a.image_place:setVisible(c and c<4)
a.image_place:loadTexture(f)
local h=g.mainData.cleanBattleData:getCleanInfo()
local i=g.mainData.cleanBattleData:getRankScore()
a.label_score:setText(i)
a.label_name:setText(string.format("[s%d]%s",g.mainData.userdata.server_id%10000,h.guildName))
a.label_player_name:setText(g.mainData.userdata.uname)
local j=g.databaseManager.heroReader:getRowById(g.mainData.userdata.utid).init_quality
a.label_player_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(j)))
a.button_dailyRank:setTouchEnabled(a.curPage~=1)
a.button_dailyRank:setBright(a.curPage~=1)
a.button_weeklyRank:setTouchEnabled(a.curPage~=2)
a.button_weeklyRank:setBright(a.curPage~=2)
end
function getName(a)return g.panelNameConst.cleanBattleRankPanel end
function createTabSound(a)
local b={}
b["Button_dailyRank"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_weeklyRank"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_dailyRank"]=function()
a.curPage=1
a:refreshUI()
end
b["Button_weeklyRank"]=function()
a.curPage=2
a:refreshUI()
end
return b
end
_B(_M,"removeListView",1065,"removeHeadImage",2243)
function dispose(a)
a:removeListView()
a:removeHeadImage()
super.dispose(a)
end end)
_R("game/modules/clanBattle/CleanBattleRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleRewardCell=_RM"clanBattle.cell.CleanBattleRewardCell"
CleanBattleDailyGiftItemCell=_RM"clanBattle.cell.CleanBattleDailyGiftItemCell"
SuperMapTimeUtil=_RM"superMapEmper.enterView.SuperMapTimeUtil"
function ctor(a)
super.ctor(a)
a.curPage=1
a.db=g.databaseManager.clanBattleRewardReader:getRowById(1)
a:initlayout()
a:refreshUI()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_reward")
a:addWidget(a.layout)
a:setOutSideClose(true)
a.button_dailyRankReward=a.layout:getUIByName("Button_dailyRankReward")
a.label_dailyRankRewardName=a.layout:getUIByName("Label_dailyRankRewardName")
a.label_dailyRankRewardName_select=a.layout:getUIByName("Label_dailyRankRewardName_select")
a.button_weeklyRankReward=a.layout:getUIByName("Button_weeklyRankReward")
a.label_weeklyRankRewardName=a.layout:getUIByName("Label_weeklyRankRewardName")
a.label_weeklyRankRewardName_select=a.layout:getUIByName("Label_weeklyRankRewardName_select")
a.button_finalReward=a.layout:getUIByName("Button_finalReward")
a.label_finalRewardName=a.layout:getUIByName("Label_finalRewardName")
a.label_finalRewardName_select=a.layout:getUIByName("Label_finalRewardName_select")
a.listView_rankReward=a.layout:getUIByName("ListView_rankReward")
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.listView_rankReward,CleanBattleRewardCell,133,5,1,505,5)
a.listView_dailyWinReward=a.layout:getUIByName("ListView_dailyWinReward")
a._listViewDailyWinAdapter=ListViewWithBaseCellAdapter:new()
a._listViewDailyWinAdapter:regUI(a.listView_dailyWinReward,CleanBattleDailyGiftItemCell,100,5,1,780,5)
a.listView_clanWinReward=a.layout:getUIByName("ListView_clanWinReward")
a._listViewClanWinAdapter=ListViewWithBaseCellAdapter:new()
a._listViewClanWinAdapter:regUI(a.listView_clanWinReward,CleanBattleDailyGiftItemCell,100,5,1,780,5)
a.listView_clanLoseReward=a.layout:getUIByName("ListView_clanLoseReward")
a._listViewClanLoseAdapter=ListViewWithBaseCellAdapter:new()
a._listViewClanLoseAdapter:regUI(a.listView_clanLoseReward,CleanBattleDailyGiftItemCell,100,5,1,780,5)
a._listViewDailyWinAdapter:resetData(a.db.dailyWinReward)
a._listViewClanWinAdapter:resetData(a.db.winReward)
a._listViewClanLoseAdapter:resetData(a.db.loseReward)
a.panel_finalReward=a.layout:getUIByName("Panel_finalReward")
local b={
{a.label_dailyRankRewardName,"261717"},
{a.label_dailyRankRewardName_select,"5c3320"},
{a.label_weeklyRankRewardName,"261717"},
{a.label_weeklyRankRewardName_select,"5c3320"},
{a.label_finalRewardName,"261717"},
{a.label_finalRewardName_select,"5c3320"},
}
for c,d in ipairs(b)do
g.util.addLabelStrokeHex(d[1],d[2])
end
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function refreshUI(a)
if a.curPage<3 then
local b=g.mainData.cleanBattleData:getRankReward(a.curPage)
a._listViewTaskAdapter:resetData(b)
end
a.button_dailyRankReward:setTouchEnabled(a.curPage~=1)
a.button_dailyRankReward:setBright(a.curPage~=1)
a.label_dailyRankRewardName:setVisible(a.curPage~=1)
a.label_dailyRankRewardName_select:setVisible(a.curPage==1)
a.button_weeklyRankReward:setTouchEnabled(a.curPage~=2)
a.button_weeklyRankReward:setBright(a.curPage~=2)
a.label_weeklyRankRewardName:setVisible(a.curPage~=2)
a.label_weeklyRankRewardName_select:setVisible(a.curPage==2)
a.button_finalReward:setTouchEnabled(a.curPage~=3)
a.button_finalReward:setBright(a.curPage~=3)
a.label_finalRewardName:setVisible(a.curPage~=3)
a.label_finalRewardName_select:setVisible(a.curPage==3)
a.listView_rankReward:setVisible(a.curPage~=3)
a.panel_finalReward:setVisible(a.curPage==3)
end
function getName(a)return g.panelNameConst.cleanBattleRewardPanel end
function createTabSound(a)
local b={}
b["Button_dailyRankReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_weeklyRankReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_finalReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_dailyWinReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_clanWinReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_clanLoseReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_dailyRankReward"]=function()
a.curPage=1
a:refreshUI()
end
b["Button_weeklyRankReward"]=function()
a.curPage=2
a:refreshUI()
end
b["Button_finalReward"]=function()
a.curPage=3
a:refreshUI()
end
b["Button_dailyWinReward"]=function()
g.alertSuspend:showAlert(string.format(lang("translate_4113"),a.db.dailyWinRewardLimit))
return
end
b["Button_clanWinReward"]=function()
g.alertSuspend:showAlert(string.format(lang("translate_4114"),a.db.winRewardLimit))
return
end
b["Button_clanLoseReward"]=function()
g.alertSuspend:showAlert(string.format(lang("translate_4114"),a.db.loseRewardLimit))
return
end
return b
end
function removeListView(a)
a._listViewTaskAdapter:dispose()
a._listViewTaskAdapter=nil
a._listViewDailyWinAdapter:dispose()
a._listViewDailyWinAdapter=nil
a._listViewClanWinAdapter:dispose()
a._listViewClanWinAdapter=nil
a._listViewClanLoseAdapter:dispose()
a._listViewClanLoseAdapter=nil
end
_B(_M,"dispose",989) end)
_R("game/modules/clanBattle/CleanBattleRushPanel",function(...) module(...,_SU"BaseUI",_PS)
SuperMapEmperConst=_RC"SuperMapEmperConst"
CleanBattleProxy=_RM"clanBattle.CleanBattleProxy"
SuperMapTimeUtil=_RM"superMapEmper.enterView.SuperMapTimeUtil"
function ctor(a,b)
super.ctor(a)
a.proxy=CleanBattleProxy:ins()
a.phase=b.phase
a:initlayout()
a:addNoter()
a:refresh()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_clanRush")
a:addChild(a.layout)
local b,c=SuperMapTimeUtil:getBattleTime()
a.label_time=a.layout:getUIByName("Label_time")
a.label_time:setText(string.format("%s-%s",b,c))
a.label_server={}
a.label_clanName={}
a.image_clanIcon={}
a.image_result={}
local d=g.mainData.cleanBattleData:getCleanInfo()
local e=g.mainData.cleanBattleData:isMatch()
local f=g.mainData.cleanBattleData:getBattleResult()
local h={string.format("s%d.%s",g.mainData.userdata.server_id%10000,d.guildName),""}
local i={d.guildIcon,""}
if e then
h[2]=string.format("s%d.%s",d.matchServerId%10000,d.matchName)
i[2]=d.matchIcon
end
local j={"public_word_clanBattle_win","public_word_clanBattle_bai"}
if f>1 then
j={"public_word_clanBattle_bai","public_word_clanBattle_win"}
end
for k=1,2 do
a.label_server[k]=a.layout:getUIByName(string.format("Label_server%d",k))
a.label_server[k]:setText(h[k])
a.image_clanIcon[k]=a.layout:getUIByName(string.format("Image_clanIcon%d",k))
if i[k]~=""then
local l=tonumber(i[k]or 0)
local m=g.databaseManager.clanIconReader:getIconPathById(l)
a.image_clanIcon[k]:loadTexture(m)
else
a.image_clanIcon[k]:setVisible(false)
end
local n=string.format("%sword/%s.png",g.resPathConst.PublicSource,j[k])
a.image_result[k]=a.layout:getUIByName(string.format("Image_lose%d",k))
a.image_result[k]:loadTexture(n)
a.image_result[k]:setVisible(f>0)
end
a.Button_goto=a.layout:getUIByName("Button_goto")
local o={
{a.label_server[1],"601303"},
{a.label_server[2],"25262b"}
}
for p,q in ipairs(o)do
g.util.addLabelStrokeHex(q[1],q[2])
end
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_goto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,2 do
b[string.format("Image_clanIcon%d",c)]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function createEventTable(a)
local b={}
b["Button_goto"]=function()
a.proxy:sendMatch()
end
return b
end
function refresh(a,b)
if b then
a.phase=b.data.phase
end
local c=1
if a.phase>SuperMapEmperConst.CLANBATTLE_PHASE.ACTIVITY6_PHASE and
a.phase<SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_BRAWL_DISPLAY_PHASE then
c=0
end
g.util:shader(a.Button_goto,c)
a.Button_goto:setTouchEnabled(c==0)
end
_B(_M,"addNoter",1450,"removeNoter",854,"createInstance",239,"dispose",994) end)
_R("game/modules/clanBattle/CleanBattleTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleTaskCell=_RM"clanBattle.cell.CleanBattleTaskCell"
function ctor(a,b,c)
super.ctor(a)
a.day=c.day
a.curDay=c.curDay
a.openAch=c.openAch
a:initlayout()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_activity_clanBattle_themeAch")
a:addWidget(a.layout)
a:setOutSideClose(true)
a.label_day=a.layout:getUIByName("Label_day")
a.label_day:setText(string.format(lang("ui_4345"),a.day))
a.image_daiding=a.layout:getUIByName("Image_daiding")
a.image_daiding:setVisible(a.day>a.curDay)
a.image_lunkong=a.layout:getUIByName("Image_lunkong")
a.image_lunkong:setVisible(false)
local b={}
local c={}
local d={}
local e=g.mainData.cleanBattleData:getThemeScore(a.day)
local f=g.mainData.cleanBattleData:isMatch()
local h=g.mainData.cleanBattleData:getCleanInfo()
local i={h.guildIcon,""}
local j={"",""}
local k={"",""}
local l={"public_word_clanBattle_win","public_word_clanBattle_bai"}
if f then
i[2]=h.matchIcon
end
if e and e.self<e.match then
l={"public_word_clanBattle_bai","public_word_clanBattle_win"}
end
if a.day<a.curDay then
j={h.guildName,h.matchName}
k={e.self,e.match}
end
for m=1,2 do
b[m]=a.layout:getUIByName(string.format("Image_clan_icon%d",m))
if i[m]~=""then
local n=tonumber(i[m]or 0)
local o=g.databaseManager.clanIconReader:getIconPathById(n)
b[m]:loadTexture(o)
else
b[m]:setVisible(false)
a.image_lunkong:setVisible(true)
end
c[m]=a.layout:getUIByName(string.format("Image_result%d",m))
local p=string.format("%sword/%s.png",g.resPathConst.PublicSource,l[m])
c[m]:loadTexture(p)
c[m]:setVisible(a.day<a.curDay)
d[m]=a.layout:getUIByName(string.format("Label_name%d",m))
d[m]:setText(string.format("%s:%s",j[m],k[m]))
d[m]:setVisible(a.day<a.curDay)
end
local q={
{d[1],"601303"},
{d[2],"25262b"},
}
for r,s in ipairs(q)do
g.util.addLabelStrokeHex(s[1],s[2])
end
a.listView_rankReward=a.layout:getUIByName("ListView_rankReward")
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.listView_rankReward,CleanBattleTaskCell,48,5,1,396,5)
a._listViewTaskAdapter:resetData(a.openAch)
end
function getName(a)return g.panelNameConst.cleanBattleTaskPanel end
_B(_M,"removeListView",1065,"dispose",989) end)
_R("game/modules/clanBattle/cell/CleanBattleAllRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListItem=_RM"clanBattle.cell.CleanBattleDailyGiftItemCell"
CleanBattleProxy=_RM"clanBattle.CleanBattleProxy"
_B(_M,"ctor",2350)
function setData(a,b,c)
super.setData(a,b)
a.index=c
a.data=b
a.label_RankOther:setText(string.format(lang("translate_2113"),c))
a.image_place:setVisible(c<4)
local d=c
if d>4 then
d=4
end
local e={"public_icon_rank1","public_icon_rank2","public_icon_rank3","public_icon_rank_common"}
local f=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,e[d])
a.image_place:loadTexture(f)
a.label_name:setText(b.guildName)
a.label_server:setText(string.format("[s.%d]",b.serverId%10000))
a.label_score:setText(b.score)
local h=tonumber(b.icon or 0)
local i=g.databaseManager.clanIconReader:getIconPathById(h)
a.image_clan_icon:loadTexture(i)
a.panel_zhanli:removeAllChildren()
local j=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.panel_zhanli:addChild(j)
j:setText(g.util.convertNumToShortStr(tonumber(b.fightForce)))
a.listView_show:setVisible(c<4)
if c<4 then
local k=g.mainData.cleanBattleData:getRankReward(3)[c]
a.listViewReward:resetData(k.reward)
a.listViewReward:centeringContents()
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_clanBattle_all_rankCell")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.label_score=a.panel:getUIByName("Label_score")
a.label_server=a.panel:getUIByName("Label_server")
a.image_clan_icon=a.panel:getUIByName("Image_clan_icon")
a.panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.label_RankOther=a.panel:getUIByName("Label_RankOther")
a.image_place=a.panel:getUIByName("Image_Rank")
a.listView_show=a.panel:getUIByName("ListView_show")
a.listViewReward=ListViewWithBaseCellAdapter:new()
a.listViewReward:regUI(a.listView_show,ListItem,60,5,1,60,0)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Image_clan_icon"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Image_clan_icon"]=function()
a.proxy:getGuildInfo(a.data.crossGuildId)
end
return b
end
function dispose(a)
if a.listViewReward then
a.listViewReward:dispose()
a.listViewReward=nil
end
super.dispose(a)
end end)
_R("game/modules/clanBattle/cell/CleanBattleDailyCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",980)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
local d=g.databaseManager.clanBattleAchievementReader:getRowById(a.data)
a.label_ach1:setText(string.format("%s+%d",d.achDesc,d.reward[1][3]))
a:createTitle(a.panel_jifen)
end
_B(_M,"createTitle",7013)
function getTitleStr(a)
local b=g.databaseManager.clanBattleAchievementReader:getRowById(a.data)
local c=g.mainData.cleanBattleData:getAchProgress(b.id)
if b.reward_limit==-1 then
return string.format(lang("translate_4106"),c)
end
local d="00ff00"
if c>=b.reward_limit then
c=b.reward_limit
d="ffffff"
end
return string.format(lang("translate_4107"),d,c,b.reward_limit)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_clanBattle_dailyDetailCell")
a:addChild(a.panel)
a.label_ach1=a.panel:getUIByName("Label_ach1")
a.panel_jifen=a.panel:getUIByName("Panel_jifen")
end
_B(_M,"dispose",224) end)
_R("game/modules/clanBattle/cell/CleanBattleDailyGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleProxy=_RM"clanBattle.CleanBattleProxy"
SuperMapEmperConst=_RC"SuperMapEmperConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleDailyGiftItemCell=_RM"clanBattle.cell.CleanBattleDailyGiftItemCell"
SuperMapTimeUtil=_RM"superMapEmper.enterView.SuperMapTimeUtil"
_B(_M,"ctor",2350)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
a.Label_desc:setText(b.charge_reward_des)
a.Label_cost:setText(string.format(lang("translate_3118"),b.price))
local d=0
local e=g.mainData.cleanBattleData:getBuyNumById(b.id)
if b.charge_buy_times>e then
d=b.charge_buy_times-e
end
a.Label_num:setText(string.format(lang("translate_4108"),d))
local f=e<b.charge_buy_times
a.Button_buy:setTouchEnabled(f)
local h=1
if f then
h=0
end
g.util:shader(a.Button_buy,h)
a._listViewRewardAdapter:resetData(b.charge_reward_content)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_clanBattle_dailyGiftCell")
a:addChild(a.panel)
a.Label_desc=a.panel:getUIByName("Label_desc")
a.Label_num=a.panel:getUIByName("Label_num")
a.Button_buy=a.panel:getUIByName("Button_buy")
a.Label_cost=a.panel:getUIByName("Label_cost")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.ListView_reward,CleanBattleDailyGiftItemCell,100,5,1,100,5)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",1924,"createEventTable",2605)
function purchaseCallF(a)
local b=g.mainData.cleanBattleData:getCurPhase()
local c=b>SuperMapEmperConst.CLANBATTLE_PHASE.MATCHING_PHASE and
b<SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_DISPLAY_PHASE
if not SuperMapTimeUtil:cleanBattleIsOpen()or not c then
return g.alertSuspend:showAlert(lang("translate_4109"))
end
if false then
ConsoleProxy=require("game.modules.console.ConsoleProxy")
local d=string.format("cgClanBattleBuy %s",a.data.id)
ConsoleProxy:ins():sendCommand(d)
else
local e="04"
local f=a.data[g.SDKUtil.getPL()]
local h=17
local i=g.databaseManager.payReader:getRowById(f)
if g.mainData.bagData:getNumByTempId(i.moneytransferticket)>0 then
return a.proxy:useVoucher(a.data.id)
end
g.SDKUtil.pay(tostring(i.id),tostring(i.consume_money),e,i.title,i.currency_name,i.des,{h,a.data.id,f})
end
end
_B(_M,"removeListView",1064,"dispose",989) end)
_R("game/modules/clanBattle/cell/CleanBattleDailyGiftItemCell",function(...) module(...,_SM"activity.actVip.ActivityVipItem",_PS)
_B(_M,"ctor",223)
function createIcon(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
a._icon:setPosition(ccp(10,0))
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end end)
_R("game/modules/clanBattle/cell/CleanBattleDetailCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapTimeUtil=_RM"superMapEmper.enterView.SuperMapTimeUtil"
SuperMapEmperConst=_RC"SuperMapEmperConst"
_B(_M,"ctor",980)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
a.db=g.databaseManager.clanBattleThemeReader:getRowById(a.data)
a.label_day:setText(string.format(lang("ui_4345"),a.index))
a.label_theme:setText(a.db.themeName)
a.label_winScore:setText(a.db.winScore)
local d=g.mainData.cleanBattleData:getMvpInfoById(a.db.id)or{}
local e=""
if d.mvpGuildName then
e=d.mvpUname
a.label_MVP:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.mvpQuality)))
end
a.label_MVP:setText(e)
a.label_winClan:setText(d.mvpGuildName or"")
local f,h,i,j=SuperMapTimeUtil:getcountDown()
a.image_before:setVisible(a.index~=j)
a.image_today:setVisible(a.index==j)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_clanBattle_battleDetailCell")
a:addChild(a.panel)
a.label_day=a.panel:getUIByName("Label_day")
a.label_theme=a.panel:getUIByName("Label_theme")
a.label_winScore=a.panel:getUIByName("Label_winScore")
a.label_MVP=a.panel:getUIByName("Label_MVP")
g.util.addLabelStrokeHex(a.label_MVP,"000000")
a.label_winClan=a.panel:getUIByName("Label_winClan")
a.image_before=a.panel:getUIByName("Image_before")
a.image_today=a.panel:getUIByName("Image_today")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_info"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_info"]=function()
local b,c,d,e=SuperMapTimeUtil:getcountDown()
if e==a.index then
if b>SuperMapEmperConst.CLANBATTLE_PHASE.MATCHING_PHASE
and b<SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_DISPLAY_PHASE then
g.mainData.cleanBattleData:setCurPageID(SuperMapEmperConst.PAGEID.DAILY)
sendNotification(g.noteConst.NOTE_CLEANBATTLE_PAGE_CHANGE,{curPage=SuperMapEmperConst.PAGEID.DAILY})
return
end
end
g.moduleManager.open(g.panelNameConst.cleanBattleTaskPanel,{curDay=e,day=a.index,openAch=a.db.openAch})
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/clanBattle/cell/CleanBattleLegionInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",980)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.lable_fight:setText(g.util.dealNumToWanStr(tonumber(a.data.fight_force)))
a.lable_name:setText(a.data.uname)
a.lable_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.data.quality)))
a.lable_sever:setText(string.format("[s.%d]",a.data.server_id%10000))
a:setHeadImage(a.image_Icon,a.data)
end
_B(_M,"setHeadImage",7011)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_clanBattle_clanInfo_cell")
a:addChild(a.panel)
a.lable_fight=a.panel:getUIByName("Label_zhanli")
a.lable_name=a.panel:getUIByName("Label_name")
a.lable_sever=a.panel:getUIByName("Label_sever")
a.image_Icon=a.panel:getUIByName("Image_hero")
g.util.addLabelStrokeHex(a.lable_name,"000000")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Image_hero"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Image_hero"]=function()
if g.mainData.userdata.server_id==a.data.server_id and g.mainData.userdata.pid==a.data.pid then
return
end
local b=g.mainData.cleanBattleData:getCleanInfo()
a.data.guild_name=b.matchName
g.moduleManager.open(g.panelNameConst.ranklistFiendInfoPanel,a.data)
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/clanBattle/cell/CleanBattlePageCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SuperMapEmperConst=_RC"SuperMapEmperConst"
_B(_M,"ctor",980)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
local d=g.mainData.cleanBattleData:isBattle()
local e=g.mainData.cleanBattleData:isBoxRed()
local f={e,false,d}
a.panel_item:setVisible(f[a.data.tab_id])
local h=g.mainData.cleanBattleData:getCurPageID()
a.button_benefit:setTouchEnabled(a.data.tab_id~=h)
a.button_benefit:setBright(a.data.tab_id~=h)
a.label_dailyDetailName:setText(a.data.tab_name)
a.label_dailyDetailName_select:setText(a.data.tab_name)
a.label_dailyDetailName:setVisible(a.data.tab_id~=h)
a.label_dailyDetailName_select:setVisible(a.data.tab_id==h)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_clanBattle_tab_cell")
a:addChild(a.panel)
a.button_benefit=a.panel:getUIByName("Button_dailyDetail")
a.panel_item=a.panel:getUIByName("Image_red_dailyDetail")
a.label_dailyDetailName=a.panel:getUIByName("Label_dailyDetailName")
a.label_dailyDetailName_select=a.panel:getUIByName("Label_dailyDetailName_select")
local b={
{a.label_dailyDetailName,"261717"},
{a.label_dailyDetailName_select,"5c3320"},
}
for c,d in ipairs(b)do
g.util.addLabelStrokeHex(d[1],d[2])
end
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabSound(a)
local b={}
b["Button_dailyDetail"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_dailyDetail"]=function()
local b=g.mainData.cleanBattleData:getCurPhase()
if not g.mainData.cleanBattleData:isMatch()and b>SuperMapEmperConst.CLANBATTLE_PHASE.MATCHING_PHASE
and b<SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_DISPLAY_PHASE and a.data.tab_id~=SuperMapEmperConst.PAGEID.DAILY
and a.data.tab_id~=SuperMapEmperConst.PAGEID.BOSS then
return g.alertSuspend:showAlert(lang("translate_4102"))
end
if b<SuperMapEmperConst.CLANBATTLE_PHASE.ACTIVITY1_PHASE and a.data.tab_id~=SuperMapEmperConst.PAGEID.DETAIL then
return g.alertSuspend:showAlert(lang("translate_4111"))
end
if b==SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_DISPLAY_PHASE and a.data.tab_id~=SuperMapEmperConst.PAGEID.DETAIL then
return g.alertSuspend:showAlert(lang("translate_4112"))
end
g.mainData.cleanBattleData:setCurPageID(a.data.tab_id)
sendNotification(g.noteConst.NOTE_CLEANBATTLE_PAGE_CHANGE,{curPage=a.data.tab_id})
end
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/clanBattle/cell/CleanBattlePopCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",980)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
local d=string.format("%s/%s.png",g.resPathConst.PublicSourceIcon,b)
a.image_icon:loadTexture(d)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_clanBattle_popup_cell")
a:addChild(a.panel)
a.image_icon=a.panel:getUIByName("Image_icon")
end
_B(_M,"dispose",224) end)
_R("game/modules/clanBattle/cell/CleanBattleRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",980)
function setData(a,b,c)
super.setData(a,b)
a.data=b.userInfo
a.index=c
a.label_RankOther:setText(c)
a.label_RankOther:setVisible(c>3)
a.image_place:setVisible(c<4)
local d=c
if d>4 then
d=4
end
local e={"public_icon_rank1","public_icon_rank2","public_icon_rank3","public_icon_rank_common"}
local f=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,e[d])
a.image_place:loadTexture(f)
a.label_name:setText(string.format("[s%d]%s",a.data.server_id%10000,b.guildName))
a.label_player_name:setText(a.data.uname)
a.label_player_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.data.quality)))
g.util.addLabelStrokeHex(a.label_player_name,"000000")
a.label_score:setText(b.score)
a:setHeadImage(a.panel_head,a.data)
end
_B(_M,"setHeadImage",7011)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_clanBattle_rankCell")
a:addChild(a.panel)
a.label_RankOther=a.panel:getUIByName("Label_RankOther")
a.image_place=a.panel:getUIByName("Image_Rank")
a.label_name=a.panel:getUIByName("Label_name")
a.label_player_name=a.panel:getUIByName("Label_player_name")
a.label_score=a.panel:getUIByName("Label_score")
a.panel_head=a.panel:getUIByName("Panel_head")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"createTabSound",2001)
function createEventTable(a)
local b={}
b["Panel_head"]=function()
local b=g.mainData.userdata
if not(a.data.pid==b.pid and a.data.server_id==b.server_id)then
g.moduleManager.open(g.panelNameConst.ranklistFiendInfoPanel,a.data)
end
end
return b
end
_B(_M,"removeHeadImage",2243,"dispose",986) end)
_R("game/modules/clanBattle/cell/CleanBattleRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleDailyGiftItemCell=_RM"clanBattle.cell.CleanBattleDailyGiftItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",980)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
local d=string.format(lang("translate_2113"),a.data.rank[1])
if#a.data.rank>1 then
d=string.format(lang("translate_4110"),a.data.rank[1],a.data.rank[2])
end
a.label_RankOther:setText(d)
a._listViewTaskAdapter:resetData(a.data.reward)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_clanBattle_rewardCell")
a:addChild(a.panel)
a.label_RankOther=a.panel:getUIByName("Label_RankOther")
a.listView_rankReward=a.panel:getUIByName("ListView_reward")
a._listViewTaskAdapter=ListViewWithBaseCellAdapter:new()
a._listViewTaskAdapter:regUI(a.listView_rankReward,CleanBattleDailyGiftItemCell,100,5,1,500,5)
end
_B(_M,"dispose",224) end)
_R("game/modules/clanBattle/cell/CleanBattleTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",980)
function setData(a,b,c)
super.setData(a,b)
a.data=b
a.index=c
local d=g.databaseManager.clanBattleAchievementReader:getRowById(a.data)
a.label_ach:setText(d.achDesc)
a.label_score:setText(string.format("%d",d.reward[1][3]))
a.image_bg:setVisible(a.index%2~=0)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_activity_clanBattle_themeAchCell")
a:addChild(a.panel)
a.label_ach=a.panel:getUIByName("Label_ach")
a.label_score=a.panel:getUIByName("Label_score")
a.image_bg=a.panel:getUIByName("Image_bg")
end
_B(_M,"dispose",224) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossBagPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossBagCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossBagCell"
_B(_M,"ctor",4956,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_mybag")
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_mybag"),CleanBattleBossBagCell,150,5,1,750)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"addNoter",1446,"removeNoter",850,"getName",372,"dispose",3902,"xxxCallback",2,"refreshUI",2433,"createWidgetTable",3512) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossBuyTipPanel",function(...) module(...,_SM"uiModule.spendGold.SpendGoldPanel",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
_B(_M,"ctor",3756)
function _initLayout(a)
super._initLayout(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._layout:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.GOLD},nil,true)
end
function _sureBtnHandler(a)
if g.mainData.userdata:getAllGold()>=a._spendNum then
local b=a._dataClass:getRemainBuyNumByType(a._type)
if b<1 then
g.alertSuspend:showAlert(lang("translate_4129"))
a:close()
return
end
if a._sureCb then
a._sureCb(function()
local b=a._dataClass:getRemainBuyNumByType(a._type)
a._tips2:setText(string.format(lang("can_buy_times"),b))
end)
end
return
end
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("world_team_23"),tip2=lang("shen_4")})
a:close()
end
_B(_M,"getName",373,"dispose",2947) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossGiftInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
GIFT_IMG={
g.resPathConst.UiSource.."activity_legion_BOSS/CStiaozhan.png",
g.resPathConst.UiSource.."activity_legion_BOSS/gerenbuff.png",
g.resPathConst.UiSource.."activity_legion_BOSS/TDBUFF.png"
}
_B(_M,"ctor",4960,"initlayout",7280,"setData",1502,"setItemInfo",5864,"addItemIcon",7557,"getName",374,"dispose",2) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossPVPResultPanel",function(...) module(...,_SU"BasePanel",_PS)CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
_B(_M,"ctor",6086,"dataReady",814)
function initUI(a)a.panel=g.baseJsonUI:new"UI_activity_legion_win"a:addWidget(a.panel)a:setOutSideClose(true)a.panel_bg=a.panel:getUIByName"Panel_38"a.img_win=a.panel:getUIByName"Image_titleBG_win"a.img_lose=a.panel:getUIByName"Image_titleBG_lose"a.panel_myHero=a.panel:getUIByName"Panel_lefthero"a.panel_enemyHero=a.panel:getUIByName"Panel_righthero"a.lb_myLegionName=a.panel:getUIByName"Label_GHnameL"a.lb_myName=a.panel:getUIByName"Label_nameL"a.lb_enemyLegionName=a.panel:getUIByName"Label_GHnameR"a.lb_enemyName=a.panel:getUIByName"Label_nameR"a.img_vs=a.panel:getUIByName"Image_vs"a.img_buff1=a.panel:getUIByName"Image_GR"a.img_buff2=a.panel:getUIByName"Image_JT"a.lb_myScore=a.panel:getUIByName"Label_jifenL"a.lb_myScoreChange=a.panel:getUIByName"Label_fenL"a.lb_enemyScore=a.panel:getUIByName"Label_jifenR"a.lb_enemyScoreChange=a.panel:getUIByName"Label_fenR"a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:createTabSound())a:loadRes()a:refreshUI()end
function _creatEventTb(a)local b={}b.Panel_38=function()a:close()end return b end
_B(_M,"createTabSound",533,"addNoter",2,"removeNoter",2)
function close(a)if a._isClosing then return end a._isClosing=true local b=a._cbFunc a._cbFunc=nil super.close(a)if not a._isTest then if b then b()else g.moduleManager.backScene()end end end
_B(_M,"getName",375)
function dispose(a)a:removeNoter()a._proxy:clearWidgetTable(a._tempWidgetTable)a._tempWidgetTable=nil a:removeRes()super.dispose(a)end
_B(_M,"xxxCallback",2,"refreshUI",8129)
function _heroIconMotion(a,b,c,d,e)b:setVisible(true)local f local h local i local j if e then f=CCArmature:create"zhandoushengliTX"h="zhandoushengliTX_dongtai"i=f:getAnimation()j=false i:setMovementEventCallFunc(function(a,b)if tonumber(b)==1 and(not j)then i:play("zhandoushengliTX_changtai",-1,-1,1)j=true end end)i:play(h,-1,-1,0)f:setPosition(ccp(100,120))b:addNode(f)g.uiEffectUtil:playArmature("zhandoushengliTX_fazhen","zhandoushengliTX_fazhen",ccp(100,120),35,b,-2)g.uiEffectUtil:playArmatureOnce("zhandoushengliTX_hengfu_star","zhandoushengliTX_hengfu_star",ccp(100,120),46,b)else f=CCArmature:create"zhandoushibaiTX"h="zhandoushibaiTX_dongtai"i=f:getAnimation()j=false i:setMovementEventCallFunc(function(a,b)if tonumber(b)==1 and(not j)then i:play("zhandoushibaiTX_changtai",-1,-1,1)j=true end end)i:play(h,-1,-1,0)f:setPosition(ccp(100,95))b:addNode(f)g.uiEffectUtil:playArmature("zhandoushibaiTX_fazhen","zhandoushibaiTX_fazhen",ccp(100,120),35,b,-2)end AudioEngine.playEffectByID(87)a:createHero(b,c,d,e)end
_B(_M,"_playerInfoMotion",2,"_scoreInfoMotion",2,"createWidgetTable",3512)
function loadRes(a)g.assetManager:loadRes"copy/zhandoushengliTX"g.assetManager:loadRes"copy/zhandoushengliTX_fazhen"g.assetManager:loadRes"copy/zhandoushengliTX_hengfu_star"g.assetManager:loadRes"copy/zhandoushibaiTX"g.assetManager:loadRes"copy/zhandoushibaiTX_fazhen"end
function removeRes(a)g.assetManager:removeRes"copy/zhandoushengliTX"g.assetManager:removeRes"copy/zhandoushengliTX_fazhen"g.assetManager:removeRes"copy/zhandoushengliTX_hengfu_star"g.assetManager:removeRes"copy/zhandoushibaiTX"g.assetManager:removeRes"copy/zhandoushibaiTX_fazhen"end
function createHero(a,b,c,d,e)local function f(a,b)local c if b then local d=g.databaseManager.fashionReader:getRowById(b)local f=g.databaseManager.heroReader:getRowById(a)c=d.model[f.sex]else local h=g.databaseManager.heroReader:getRowById(a)if h.motion_id==nil then end c=h.motion_id end local i={type=g.modelConst.MT_USERSPRITE,motion_id=c}i.name=""local j=g.actionDisplayManager:getActionSprite(i)j:setPositionX(100)j:setPositionY(5)j:setScale(1.15)if e then j:setCallBack(function()j:playArmature"STAND"j:setCallBack(nil)end)j:playArmature"VICTORY"else j:playArmature"STAND"end return j end local h=f(c,d)table.insert(a._tempWidgetTable,h)b:addNode(h,-1)end end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
CleanBattleBossRankPreCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossRankPreCell"
_B(_M,"ctor",6766,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_main")
a:addWidget(a.panel)
a.panel_bossPos=a.panel:getUIByName("Panel_image")
a.lb_bossName=a.panel:getUIByName("Label_name")
a:addBossSprite()
for b=1,4 do
a._rewardPosPanelTab[b]=a.panel:getUIByName("Panel_item"..b)
end
a.img_light=a.panel:getUIByName("Image_bar_guang")
a.progressBar_score=a.panel:getUIByName("ProgressBar_score")
a.lb_percentMy=a.panel:getUIByName("Label_percent1")
a.lb_percentEnemy=a.panel:getUIByName("Label_percent2")
a.lb_legionScoreMy=a.panel:getUIByName("Label_score1")
a.lb_legionScoreEnemy=a.panel:getUIByName("Label_score2")
a.lb_legionNameMy=a.panel:getUIByName("Label_clanName1")
a.lb_legionNameEnemy=a.panel:getUIByName("Label_clanName2")
a.img_legionIconMy=a.panel:getUIByName("Image_clanIcon1")
a.img_legionIconEnemy=a.panel:getUIByName("Image_clanIcon2")
a.lb_myScore=a.panel:getUIByName("Label_g2")
a.lb_myRankTitle=a.panel:getUIByName("Label_g3")
a.lb_myRank=a.panel:getUIByName("Label_g4")
a.lb_myLegionRankTitle=a.panel:getUIByName("Label_g3_1")
a.lb_myLegionRank=a.panel:getUIByName("Label_g4_1")
a.panel_myRank=a.panel:getUIByName("Panel_score2")
a.panel_personalBuff=a.panel:getUIByName("Panel_buffG")
a.lb_personalBuff=a.panel:getUIByName("Label_buffGtime")
a.panel_legionBuff=a.panel:getUIByName("Panel_buffJ")
a.lb_legionBuff=a.panel:getUIByName("Label_buffJtime")
a.btn_personal=a.panel:getUIByName("Button_g")
a.btn_legionVs=a.panel:getUIByName("Button_gh")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_rank"),CleanBattleBossRankPreCell,46,5,1,280)
a.lb_remainChallengeNum=a.panel:getUIByName("Label_tj1")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initTabButtons()
a:initLabelOutline()
a._tabButtonList:setDefaultSelect(a.btn_personal)
a:changePageCallback(a._dataClass.PERSONAL)
a:refreshUI()
end
function addBossSprite(a)
local b=a._dataClass:getBossInfo()
Logger.showTrace("\tboss htid = "..b)
local c=g.databaseManager.heroReader:getRowById(b)
if c.lh_id then
a._bossArmature=g.spineSpriteManager:getLihuiSprite(c.lh_id)
a._bossArmature:setScale(0.85)
a.panel_bossPos:addChild(a._bossArmature)
else
local d={type=g.modelConst.MT_NPC,motion_id=c.motion_id,npcData={},is_scale=c.is_scale}
a._bossArmature=g.actionDisplayManager:getActionSprite(d)
a._bossArmature:setPosition(ccp(a._bossArmature:getPositionX()+15,a._bossArmature:getPositionY()+40))
a._bossArmature:setScale(1.15)
a.panel_bossPos:addNode(a._bossArmature)
end
end
_B(_M,"initTabButtons",6232,"initLabelOutline",6494,"addRedPoint",6530)
function _creatEventTb(a)
local b={}
b["Button_exit"]=function()
a:close()
end
b["Button_introduction"]=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,125)
end
b["Button_bag"]=function()
g.moduleManager.open(g.panelNameConst.cleanBattleBossBagPanel)
end
b["Button_Reward"]=function()
g.moduleManager.open(g.panelNameConst.cleanBattleBossRankRewardPanel)
end
b["Button_soreRank"]=function()
g.moduleManager.open(g.panelNameConst.cleanBattleBossRankListPanel)
end
b["Button_dailyGift"]=function()
g.moduleManager.open(g.panelNameConst.cleanBattleBossRechargePanel)
end
b["Button_T"]=function()
local b=a._dataClass._bossChallengeNumInfo
if b.all<=b.used then
g.alertSuspend:showAlert(lang("dota_strongh_cell_no_attack_times"))
return
end
a._proxy:challengeRequest()
end
b["Button_+"]=function()
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("ui_2681"))
return
end
local b=a._dataClass._challengeDbReader:getRowById(1)
local c=b.purchase_price[1][2]
local d=g.mainData.userdata.vip
for e,f in ipairs(b.purchase_price)do
if f[1]>d then
break
end
c=f[2]
end
local h=a._dataClass:getRemainBuyNumByType(1)
if h<=0 then
g.alertSuspend:showAlert(lang("translate_4129"))
return
end
local i=function(b)
local c=a._dataClass:getRemainBuyNumByType(1)
if c<1 then return end
a._proxy:buyNumRequest(1,1,function()
a:refreshChallengeNum()
if b then b()end
end)
end
local j={
cancelCb=nil,
sureCb=i,
tip1=string.format(lang("translate_4130"),c),
tip2=string.format(lang("can_buy_times"),h),
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok"),
typeId=1
}
g.moduleManager.open(g.panelNameConst.cleanBattleBossBuyTipPanel,j)
end
b["Button_L"]=function()
a._proxy:getPVPListRequest(1,10,false,function()
g.moduleManager.open(g.panelNameConst.cleanBattleBossRobListPanel)
end)
end
return b
end
_B(_M,"createTabSound",6927)
function addNoter(a)
regNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_RANK_PRE,a.refreshRankList,a)
regNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_CHALLENGE_NUM,a.refreshChallengeNum,a)
regNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_BUFF,a.refreshBuffInfo,a)
regNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_CHALLENGE,a.changePageCallback,a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_RANK_PRE,a)
removeNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_CHALLENGE_NUM,a)
removeNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_BUFF,a)
removeNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_CHALLENGE,a)
end
_B(_M,"getName",376)
function dispose(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
a._proxy:clearWidgetTable(a._timeAdapterTab)
a._timeAdapterTab=nil
a._listView:dispose()
a._tabButtonList:dispose()
super:dispose()
end
_B(_M,"changePageCallback",3957,"timeChangeCallback",1049,"buffTimeChangeCallback",1051)
function timeEndCallback(a,b)
a._dataClass:dataTip("倒计时结束 "..b)
if key=="personalBuff"then
a.panel_personalBuff:setVisible(false)
elseif key=="legionBuff"then
a.panel_legionBuff:setVisible(false)
elseif key=="activity"then
g.alertSuspend:showAlert(lang("translate_4131"))
a:close()
else
end
end
_B(_M,"refreshUI",8277,"refreshRankList",3211,"refreshScore",8338,"refreshChallengeNum",3703,"refreshBuffInfo",7168,"createWidgetTable",3512,"createRewardIcon",6228) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)FightProxy=require"game.battle.fight.FightProxy":ins()CopyAccountDto=_RS"copy.CopyAccountDto"_ins=nil
_B(_M,"ins",951,"ctor",2336,"essentialData",679,"_moduleRequestMethodName",293,"getInfo",5814)
function getRankListRequest(a,b,c,d)local e local f=c or 5 local h if b==a._dataClass.LEGION_VS then e={f}h=g.netConst.CS_CLEANBATTLE_BOSS_GETRANKLIST_LEGION else e={b,f}h=g.netConst.CS_CLEANBATTLE_BOSS_GETRANKLIST_PERSONAL end local i=function(e)if type(e)=="table"then a._dataClass:setRankListData(b,c,e)if c<10 then sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_RANK_PRE)else sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_RANK)end if d then d(e)end elseif type(e)=="string"and e=="close"then g.alertSuspend:showAlert(lang"ui_2681")end end g.network:sendMsg(h,i,e)end
function buyNumRequest(a,b,c,d)local e={b,c}local f=function(e,f)if e=="ok"then a._dataClass:buyNum(b,c,true)g.alertSuspend:showAlert(lang"qw_33")if d then d()end elseif type(e)=="string"and e=="close"then g.alertSuspend:showAlert(lang"ui_2681")elseif e~=nil then g.alertSuspend:showAlert(lang"translate_4132"..b.." "..e)end end g.network:sendMsg(g.netConst.CS_CLEANBATTLE_BOSS_BUY_NUM,f,e)end
function useVoucherRequest(a,b)if not a._dataClass:isFunctionOpen()then g.alertSuspend:showAlert(lang"ui_2681")return end local c={b}local d=function(a,b)if a=="ok"then elseif type(a)=="string"and a=="close"then g.alertSuspend:showAlert(lang"ui_2681")elseif a~=nil then g.alertSuspend:showAlert(lang"translate_4030"..a)end end g.network:sendMsg(g.netConst.CS_CLEANBATTLE_BOSS_USEVOUCHER,d,c)end
function useGiftRequest(a,b,c)local d={}for e,f in pairs(c)do d[tostring(e)]=f end local h={b,d}local i=function(d)if d=="ok"then a._dataClass:useGift(b,c)local e=a._dataClass._rechargeDbReader:getRowById(b)if e.pack_type==1 then g.alertSuspend:showAlert(lang"translate_4133")sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_CHALLENGE_NUM)elseif e.pack_type==2 then g.alertSuspend:showAlert(lang"translate_4134")sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_BUFF)end sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_BAG)elseif type(d)=="string"and d=="close"then g.alertSuspend:showAlert(lang"ui_2681")end end g.network:sendMsg(g.netConst.CS_CLEANBATTLE_BOSS_USEGIFT,i,h)end
function challengeRequest(a,b)local c={}local d=function(b)if type(b)=="string"and b=="close"then g.alertSuspend:showAlert(lang"ui_2681")return end a:funcTip("战斗双方信息",b.userInfo)a._dataClass:updateChallengeData(b.addIntegral or 0)FightProxy:clearData()FightProxy:decodeFightReport(b.fightReport)a._bossBattleInfo=b.battleInfo local c=a._dataClass._challengeDbReader:getRowById(1).Rounds or 20 local d={bgPic={a._dataClass:getFightBg(1)},isJump=true,fightCondition={{1,c}}}FightProxy:setFightBaseData(d)a.damageBoss=b.damage a.scoreBoss=b.addIntegral g.battleManager:creatFight(g.fightConst.CLEANBATTLE_BOSS_CHALLENGE,{type=1,ret=b})end g.network:sendMsg(g.netConst.CS_CLEANBATTLE_BOSS_QUICKATTACK,d,c)end
function getPVPListRequest(a,b,c,d,e)local f={b+1,c,d}local h=function(f)if type(f)=="table"then a._dataClass:setPVPListData(b,c,f.data)if d then local h=f.lastRefreshTime if h==0 then h=g.timeManager:getServerTime()end if b==a._dataClass.ROB then a._dataClass._lastRefreshRobListTime=h else a._dataClass._lastRefreshRevengeListTime=h end end if e then e(f)end elseif type(f)=="string"and f=="close"then g.alertSuspend:showAlert(lang"ui_2681")end end g.network:sendMsg(g.netConst.CS_CLEANBATTLE_BOSS_GETPVP_LIST,h,f)end
function getPVPRecordRequest(a,b,c,d)local e={b+1,c}local f=function(e)if type(e)=="table"then a._dataClass:setPVPRecordData(b,c,e)if d then d(e)end elseif type(e)=="string"and e=="close"then g.alertSuspend:showAlert(lang"ui_2681")elseif type(e)=="string"then g.alertSuspend:showAlert(e)end end g.network:sendMsg(g.netConst.CS_CLEANBATTLE_BOSS_GETPVP_RECORD,f,e)end
function attackRequest(a,b,c,d,e)local f=d.server_id local h=d.pid local i=0 if b==3 then i=d.rid end local j={b,f,h,i}a:funcTip("挑战玩家",j)local k=function(f)if type(f)=="string"and f=="close"then g.alertSuspend:showAlert(lang"ui_2681")return end a._dataClass:updatePVPData(b,c,f.addIntegral,tonumber(f.integral_2),f.subIntegral)local h={}h.myInfo={name=g.mainData.userdata.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc(),htid=g.mainData.userdata.utid}h.oppoInfo={name=d.user_info.uname,quality=5,fc=d.user_info.fight_force,htid=d.user_info.utid}a:funcTip("pvp双方信息",h)a.tBattleCB=function(c)a:pvpFightEndCallback(b,d,f,e)end FightProxy:decodeFightReport(f.battle)FightProxy._fightBaseData.bgPic={a._dataClass:getFightBg(b)}FightProxy._fightBaseData.isJump=true g.battleManager:creatFight(g.fightConst.CLEANBATTLE_BOSS_CHALLENGE,{type=b,ret=f,startData=h})end g.network:sendMsg(g.netConst.CS_CLEANBATTLE_BOSS_ATTACK,k,j)end
function challengeFightEndCallback(a,b,c)a:funcTip("boss挑战战斗结束 ",{b,"-"..c.."-"})local d={c}local e=function(b)a:funcTip("战斗结算后端返回数据",b)local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_CLAN_BATTLE_BOSS c.damage=a.damageBoss c.score=a.scoreBoss c.resource=a._dataClass:getBossReward()c.backCb=function(...)g.moduleManager.close(g.panelNameConst.copySuccessPanel)g.moduleManager.backScene()sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_CHALLENGE)sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_CHALLENGE_NUM)end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})end e()end
function pvpFightEndCallback(a,b,c,d,e)local f=tonumber(d.addIntegral)local h={}h.htid=g.mainData.userdata.utid h.dressId=g.mainData.userdata.dress_id h.legionName=a._dataClass._legionName[1]h.serverId=g.mainData.userdata.server_id h.playerName=g.mainData.userdata.uname h.score=a._dataClass._myScore-f h.scoreChange=f h.isWinner=true local i={}i.htid=c.user_info.utid i.dressId=c.user_info.dress_id i.legionName=c.cross_guild_name i.serverId=c.server_id i.playerName=c.user_info.uname i.score=tonumber(d.integral_2 or c.personal_integral)i.scoreChange=d.subIntegral i.isWinner=false if f>0 then h.isWinner=true i.isWinner=false else h.isWinner=false i.isWinner=true end local j=function()g.moduleManager.backScene()sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_CHALLENGE)sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_PVP_LIST)end g.moduleManager.open(g.panelNameConst.cleanBattleBossPVPResultPanel,{myInfo=h,enemyInfo=i,cbFunc=j})end
_B(_M,"testChallengeEndPanel",6193)
function testPVPEndPanel(a)local b={legionName=lang"ui_4561",playerName=lang"translate_4135",score=123,scoreChange="+321",htid=1}local c={legionName=lang"translate_4136",playerName=lang"ui_2753",score=456,scoreChange="-456",htid=2,dressId=3}g.moduleManager.open(g.panelNameConst.cleanBattleBossPVPResultPanel,{myInfo=b,enemyInfo=c,isTest=true})end
function funcTip(a,b,c)if g.openTest then return end local d="\t========================== 跨服军团竞赛boss：replace ==========================\n"local e="\n\t"..string.trim(string.split(debug.traceback("",2),"\n")[3]).."\n"d=e..d:gsub("replace",tostring(b))if c~=nil then if c and type(c)=="table"then elseif c and type(c)=="function"then else end end end
_B(_M,"clearWidgetTable",7268)
if not _patchedV1192_6_CleanBattleBossProxyMain then _patchedV1192_6_CleanBattleBossProxyMain=true local a,b,c,d,e,f,h=_G.type,_G.tonumber,_G.tostring,_G.pairs,_G.ipairs,_G.next,_G.pcall function refreshMainSceneUI(a)if g.noteConst then if g.noteConst.NOTE_CLEANBATTLE_BOSS_CHALLENGE then sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_CHALLENGE)end if g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_CHALLENGE_NUM then sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_CHALLENGE_NUM)end if g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_PVP_LIST then sendNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_PVP_LIST)end end end end end end,true)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossRankListPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRankCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossRankCell"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",5625,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_rank")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_listName=a.panel:getUIByName("Label_titlename")
g.util.addLabelStrokeHex(a.lb_listName,"000000",2)
a.panel_myRank=a.panel:getUIByName("Panel_myRank")
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
a["img_rank"..b]:setVisible(false)
end
a.lb_myRank=a.panel:getUIByName("Label_RankOther")
a.panel_headIcon=a.panel:getUIByName("Panel_head")
a.lb_legionName=a.panel:getUIByName("Label_name")
a.lb_myName=a.panel:getUIByName("Label_player_name")
a.lb_myScore=a.panel:getUIByName("Label_jifennum")
a:initMyInfo()
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_rank"),CleanBattleBossRankCell,116,5,1,764)
a.btn_listPersonal=a.panel:getUIByName("Button_Personal_Ranking")
a.btn_listLegionVs=a.panel:getUIByName("Button_Guild_Ranking")
a:initTabButtons()
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._tabButtonList:setDefaultSelect(a.btn_listPersonal)
a:changePageCallback(a._dataClass.PERSONAL)
end
_B(_M,"initTabButtons",6231,"initMyInfo",7585,"addRedPoint",6530,"_creatEventTb",3495,"createTabSound",1967,"addNoter",1448,"removeNoter",852,"getName",377,"dispose",4540,"changePageCallback",2759,"refreshUI",7945,"createWidgetTable",3512,"createHeadIcon",5725) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossRankRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRankRewardCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossRankRewardCell"
_B(_M,"ctor",5625,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_reward")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.btn_listPersonal=a.panel:getUIByName("Button_dailyRankReward")
a.btn_listLegionVs=a.panel:getUIByName("Button_finalReward")
a:initTabButtons()
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_rankReward"),nil,133,5,1,565)
a._listView:regCellCreater(function()
local b=tostring(a._curPage)
local c=a._listView:getCellByCellTypeFromPool(b)
if c~=nil then
return c
end
c=CleanBattleBossRankRewardCell:new()
c:setCellType(b)
return c
end,a)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._tabButtonList:setDefaultSelect(a.btn_listPersonal)
a:changePageCallback(a._dataClass.PERSONAL)
end
_B(_M,"initTabButtons",6741,"_creatEventTb",533,"createTabSound",533,"addNoter",2,"removeNoter",2,"getName",378,"dispose",4540,"changePageCallback",1229,"refreshUI",5922,"createWidgetTable",3512) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossRechargePanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleRechargeCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossRechargeCell"
_B(_M,"ctor",5245,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_dailyGift")
a:addWidget(a.panel)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_activityShop"),CleanBattleRechargeCell,112,10,1,581)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",2609,"createTabSound",1931,"addNoter",1449,"removeNoter",853,"getName",379,"dispose",3042,"timeChangeCallback",1379,"timeEndCallback",2,"refreshUI",3880,"createWidgetTable",3512) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossRobListPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
TabButtonList=_RU"TabButtonList"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRobCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossRobCell"
_B(_M,"ctor",6085,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_plunder")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_title=a.panel:getUIByName("Label_name")
a.lb_score=a.panel:getUIByName("Label_num")
a.lb_remainNumName=a.panel:getUIByName("Label_plundernum")
a.lb_remainNum=a.panel:getUIByName("Label_1")
a.lb_descRob=a.panel:getUIByName("Label_describe")
a.lb_descRevenge=a.panel:getUIByName("Label_describe_1")
a.btn_rob=a.panel:getUIByName("Button_tap1")
a.btn_revenge=a.panel:getUIByName("Button_tap2")
a.lb_refreshCd=a.panel:getUIByName("Label_time")
a._timeAdapter=LessTimeLabelAdapter:new()
a._timeAdapter:regInfo(a.lb_refreshCd,a.timeChangeCallback,a,a.timeEndCallback,a)
a.btn_refresh=a.panel:getUIByName("Button_Refresh")
a.btn_robRecord=a.panel:getUIByName("Button_record")
a.btn_revengeRecord=a.panel:getUIByName("Button_fuchou")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_mybag"),nil,130,5,1,718)
a._listView:regCellCreater(function()
local b=""
if a._curPage==a._dataClass.ROB then
b="Rob"
else
b="Revenge"
end
local c=a._listView:getCellByCellTypeFromPool(b)
if c~=nil then
return c
end
c=CleanBattleBossRobCell:new(a._curPage)
c:setCellType(b)
return c
end,a)
a:initTabButtons()
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._tabButtonList:setDefaultSelect(a.btn_rob)
a:changePageCallback(a._dataClass.ROB)
end
_B(_M,"initTabButtons",7227,"addRedPoint",6530)
function _creatEventTb(a)
local b={}
b["Button_record"]=function()
a._proxy:getPVPRecordRequest(a._curPage,10,function()
g.moduleManager.open(g.panelNameConst.cleanBattleBossRobRecordPanel,a._curPage)
end)
end
b["Button_fuchou"]=function()
a._proxy:getPVPRecordRequest(a._curPage,10,function()
g.moduleManager.open(g.panelNameConst.cleanBattleBossRobRecordPanel,a._curPage)
end)
end
b["Button_Refresh"]=function()
if a._isInCd then
g.alertSuspend:showAlert(lang("translate_4146"))
return
end
Logger.showTrace("刷新掠夺/复仇列表")
a._proxy:getPVPListRequest(a._curPage,10,true,function()
a:refreshUI()
end)
end
b["Button_24"]=function()
if not a._dataClass:isFunctionOpen()then
g.alertSuspend:showAlert(lang("ui_2681"))
return
end
local b=a._dataClass._challengeDbReader:getRowById(a._curPage+1)
local c=b.purchase_price[1][2]
local d=g.mainData.userdata.vip
for e,f in ipairs(b.purchase_price)do
if f[1]>d then
break
end
c=f[2]
end
local h=a._dataClass:getRemainBuyNumByType(a._curPage+1)
if h<=0 then
g.alertSuspend:showAlert(lang("translate_4129"))
return
end
local i=function(b)
local c=a._dataClass:getRemainBuyNumByType(a._curPage+1)
if c<1 then return end
a._proxy:buyNumRequest(a._curPage+1,1,function()
a:refreshUI()
if b then b()end
end)
end
local j={lang("ui_4666"),lang("ui_4627")}
local k={
cancelCb=nil,
sureCb=i,
tip1=string.format(lang("translate_4147"),c,j[a._curPage]),
tip2=string.format(lang("can_buy_times"),h),
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok"),
typeId=a._curPage+1
}
g.moduleManager.open(g.panelNameConst.cleanBattleBossBuyTipPanel,k)
end
return b
end
_B(_M,"createTabSound",4385,"addNoter",1447,"removeNoter",851,"getName",380,"dispose",5027,"changePageCallback",1229,"timeChangeCallback",1051,"timeEndCallback",1281,"refreshUI",8258,"createWidgetTable",3512) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossRobRecordPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRobRecordCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossRobRecordCell"
_B(_M,"ctor",5402,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_PlunderingRecords")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_title=a.panel:getUIByName("Label_title")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_4"),CleanBattleBossRobRecordCell,120,5,1,554)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"addNoter",2,"removeNoter",2,"getName",381,"dispose",3902,"xxxCallback",2,"refreshUI",6575,"createWidgetTable",3512) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleBossUseGiftPanel",function(...) module(...,_SU"BasePanel",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossUseGiftCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossUseGiftCell"
_B(_M,"ctor",5476,"dataReady",814)
function initUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_ordernumber")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.lb_giftNum=a.panel:getUIByName("Label_num")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_mybag"),CleanBattleBossUseGiftCell,107,5,1,600)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:refreshUI()
end
_B(_M,"_creatEventTb",6837,"createTabSound",1975,"addNoter",2,"removeNoter",2,"getName",382,"dispose",3902,"refreshUI",6300,"createWidgetTable",3512) end)
_R("game/modules/clanBattle/clanBattleBoss/CleanBattleGainGiftRewardPanel",function(...) module(...,_SM"uiModule.GainItemListInfoPanel",_PS)
GainItemCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossGainItemCell"
function ctor(a,b,c,d)
super.ctor(a,b,c,d)
a:setBlackBg(false,180)
a:loadRes()
a.bgLayer=a:createLayer()
a.mainLayer=a:createLayer()
a.topLayer=a:createLayer()
a:addWidget(a.bgLayer)
a:addWidget(a.mainLayer)
a:addWidget(a.topLayer)
a.auto_close=c.auto_close
a.close_time=c.close_time
a.cell=a.GainItemCell
a:_initLayout()
a:setBlackBg()
for e,f in ipairs(a.items)do
if f[1]==4 then
LuaAssert(f[2],"*****获得的物品没id******"..f[1])
end
end
end
function mergeRewards(a,b,c)return b end
function getName(a)return g.panelNameConst.cleanBattleGainGiftRewardPanel end
function showItemsByStep(a,b,c,d)
local e=function()
if#a.items>10 then
a._listViewAdapter:scrollToPercent(100,1)
else
a.listView_reward:setTouchEnabled(false)
end
if c then c()end
end
local f=#b
if b and#b>0 then
d=d or 0.03
local h=function(a)
a:setVisible(true)
AudioEngine.playEffectByID(400)
if a.iconItem.itemInfo and a.iconItem.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then
return
end
local b=function()
local b=UIEffectUtil:playArmatureOnce("dangewupinhuode",nil,ccp(90,90),1,a)
b:setScale(1.2)
end
UIEffectUtil:playFadeIn(a,1,15,b)
end
for i=1,f-1 do
local j=b[i]
j:setVisible(false)
g.util:performWithDelay(j,function()
h(j)
end,d*i)
end
local k=b[f]
k:setVisible(false)
g.util:performWithDelay(k,function()
h(k);
e()end,d*f)
else
e()
end
end end)
_R("game/modules/clanBattle/clanBattleBoss/cell/CleanBattleBossBagCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
_B(_M,"ctor",4923)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_mabagCell")
a:addChild(a.panel)
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_num=a.panel:getUIByName("Label_num")
a.lb_desc=a.panel:getUIByName("Label_describe")
a.panel_icon=a.panel:getUIByName("Panel_icon")
a.img_icon1=a.panel:getUIByName("Image_CS")
a.img_icon2=a.panel:getUIByName("Image_GR")
a.img_icon3=a.panel:getUIByName("Image_JT")
a.panel_numChoose=a.panel:getUIByName("Panel_button_0")
a.btn_add=a.panel:getUIByName("Button_+")
a.btn_reduce=a.panel:getUIByName("Button_-")
a.tfd_useNum=a.panel:getUIByName("TextField_23")
a.btn_use=a.panel:getUIByName("Button_use")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",7659,"createTabSound",4366,"setData",7913,"refreshUseBtn",6853,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513) end)
_R("game/modules/clanBattle/clanBattleBoss/cell/CleanBattleBossGainItemCell",function(...) module(...,_SM"uiModule.GainItemCell",_PS)GIFT_IMG={g.resPathConst.UiSource.."activity_legion_BOSS/CStiaozhan.png",g.resPathConst.UiSource.."activity_legion_BOSS/gerenbuff.png",g.resPathConst.UiSource.."activity_legion_BOSS/TDBUFF.png"}
function initItem(a,b)if b[1]==0 and b[2]then a:initSpecialItem(b[2])return end local c=g.priceTypeConst.TYPE_5 if b[1]==g.priceTypeConst.ITEM and(b[2]==0 or not a.fragmentTyps[g.itemFactory:getItemTypeByTid(b[2])])then if g.itemFactory:getItemTypeByTid(b[2])==g.itemConsts.ITEM_TYPE_SPIRIT then c=g.priceTypeConst.TYPE_8 else local d=g.priceIconFactory:getPriceQualityByTypeAndID(b[1],b[2])end end a.iconItem=g.priceIconFactory:createIconById(b[1],b[2],b[3],c,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a:addChild(a.iconItem)a.iconItem:setPosition(ccp(40,20))if b[1]==g.priceTypeConst.HERO then if b.is_awake_hero then local e=g.databaseManager.heroReader:getRowById(b[2])a.iconItem:setLabelName(e.awake_name)a.iconItem:setIconHeadPic(e.awake_head_pic)end end end
function initSpecialItem(a,b)local c local d a.iconItem=ImageView:create()a.iconItem:loadTexture(g.resPathConst.PublicSourceIcon.."public_icon_frame5.png")c=a.iconItem:getContentSize()d=100/c.width a.iconItem:setScale(d)a.iconItem:setAnchorPoint(ccp(0,0))a:addChild(a.iconItem)a.iconItem:setPosition(ccp(40,40))local e=ImageView:create()e:loadTexture(GIFT_IMG[b])c=e:getContentSize()d=88/c.width e:setScale(d)e:setAnchorPoint(ccp(.5,.5))a.iconItem:addChild(e)e:setPosition(ccp(50,50))local f=Label:create()f:setText(g.mainData.cleanBattleBossData._rechargeDbReader:getRowById(b).name)f:setColor(ccc3(255,200,92))f:setAnchorPoint(ccp(.5,0))f:setFontSize(20)local h=f:getSize().height f:setPosition(ccp(90,17))a:addChild(f)g.util.addLabelStrokeHex(f,"000000")g.fullScreenTipsManager:regNode(a.iconItem,g.fullScreenTipsManager.NORMAL_TYPE,{},g.soundConst.SOUND_CHAT_SEND_BTN,function()local a=g.mainData.cleanBattleBossData._rechargeDbReader:getRowById(b)g.moduleManager.open(g.panelNameConst.cleanBattleBossGiftInfoPanel,a)end)end
_B(_M,"showData",2261) end)
_R("game/modules/clanBattle/clanBattleBoss/cell/CleanBattleBossRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",4922)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_rankCell")
a:addChild(a.panel)
a.lb_rank=a.panel:getUIByName("Label_RankOther")
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
a["img_rank"..b]:setVisible(false)
end
a.panel_headIcon=a.panel:getUIByName("Panel_head")
a.lb_legionName=a.panel:getUIByName("Label_name")
a.lb_playerName=a.panel:getUIByName("Label_player_name")
a.lb_score=a.panel:getUIByName("Label_score")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"setData",8365,"addNoter",1,"removeNoter",2,"dispose",4336,"createWidgetTable",3513,"createHeadIcon",5983) end)
_R("game/modules/clanBattle/clanBattleBoss/cell/CleanBattleBossRankPreCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
_B(_M,"ctor",3566)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_mainCell")
a:addChild(a.panel)
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
end
a.lb_rank=a.panel:getUIByName("Label_RankOther")
a.lb_name=a.panel:getUIByName("Label_name")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initLabelOutline()
end
_B(_M,"initLabelOutline",1421,"_creatEventTb",533,"createTabSound",533,"setData",7786,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513) end)
_R("game/modules/clanBattle/clanBattleBoss/cell/CleanBattleBossRankRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRewardCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossRewardCell"
_B(_M,"ctor",4614)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_rewardCell")
a:addChild(a.panel)
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
a["img_rank"..b]:setVisible(false)
end
a.lb_rank=a.panel:getUIByName("Label_RankOther")
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),nil,70,10,1,70)
a._listView:regCellCreater(function()
local b=a._listView:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=CleanBattleBossRewardCell:new(3)
b:setCellType("RewardCell")
return b
end,a)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"setData",7875,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513) end)
_R("game/modules/clanBattle/clanBattleBoss/cell/CleanBattleBossRechargeCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CleanBattleBossRewardCell=_RM"clanBattle.clanBattleBoss.cell.CleanBattleBossRewardCell"
function ctor(a)
super.ctor(a)
a._proxy=a.CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._id=-1
a._listView=nil
a.data={}
a:initCellUI()
end
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_dailyGiftCell")
a:addChild(a.panel)
a.img_icon1=a.panel:getUIByName("Image_CS")
a.img_icon2=a.panel:getUIByName("Image_GR")
a.img_icon3=a.panel:getUIByName("Image_JT")
a.lb_name=a.panel:getUIByName("Label_desc")
a.lb_remainNum=a.panel:getUIByName("Label_num")
a.lb_price=a.panel:getUIByName("Label_cost")
a.lb_soldOut=a.panel:getUIByName("Label_noTimes")
a.btn_buy=a.panel:getUIByName("Button_buy")
a.panel:getUIByName("Label_num1"):setVisible(false)
a.img_gift=a.panel:getUIByName("Image_libaoKUANG")
a.img_gift:setTouchEnabled(true)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_reward"),nil,80,5,1,80)
a._listView:regCellCreater(function()
local b=a._listView:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=a.CleanBattleBossRewardCell:new(4)
b:setCellType("RewardCell")
return b
end,a)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _creatEventTb(a)
local b={}
b["Image_libaoKUANG"]=function()
if a.data.name then
g.moduleManager.open(g.panelNameConst.cleanBattleBossGiftInfoPanel,a.data)
end
end
b["Button_buy"]=function()
local b=a._dataClass._rechargeTime[a.data.id]
local c=a.data.limitisnum
if c<=b then
g.alertSuspend:showAlert(lang("translate_4140"))
return
end
a.btn_buy:setTouchEnabled(false)
local d=CCArray:create()
d:addObject(CCDelayTime:create(1.5))
d:addObject(CCCallFunc:create(function()
a.btn_buy:setTouchEnabled(true)
end))
local e=CCRepeatForever:create(CCSequence:create(d))
a.btn_buy:runAction(e)
a:buyCallback()
end
return b
end
_B(_M,"createTabSound",1924)
function setData(a,b,c)
super.setData(a,b,c)
for d=1,3 do
a["img_icon"..d]:setVisible(a.data.id==d)
end
a.lb_name:setText(a.data.name)
a.lb_price:setText(string.format(lang("translate_3118"),a.data.displayprice))
a._listView:resetData(a.data.reward_item)
local e=a._dataClass._rechargeTime[a.data.id]
local f=math.max(0,a.data.limitisnum-e)
a.lb_remainNum:setText(f)
if e==a.data.limitisnum then
a.lb_soldOut:setVisible(true)
a.lb_price:setVisible(false)
g.util:shader(a.btn_buy,1)
else
a.lb_soldOut:setVisible(false)
a.lb_remainNum:setVisible(true)
g.util:shader(a.btn_buy,0)
end
end
_B(_M,"addNoter",1,"removeNoter",2)
function dispose(a)
a:removeNoter()
if a._listView then
a._listView:dispose()
end
super:dispose()
end
_B(_M,"createWidgetTable",3513)
function buyCallback(a)
local b=a.data
local c="04"
local d=19
local e=b[g.SDKUtil.getPL()]
local f=g.databaseManager.payReader:getRowById(e)
local h=g.mainData.bagData:getNumByTempId(f.moneytransferticket)
a._proxy:funcTip(string.format("id=%d 的代金券数量：%d",e,h))
if h>0 then
return a._proxy:useVoucherRequest(b.id)
end
a._proxy:funcTip("直购参数",{d,b.id,e})
g.SDKUtil.pay(tostring(f.id),tostring(f.consume_money),
c,f.title,f.currency_name,f.des,
{d,b.id,e}
)
end end)
_R("game/modules/clanBattle/clanBattleBoss/cell/CleanBattleBossRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)SIZE={50,60,70,80,100,35,90}
_B(_M,"ctor",5118,"setData",6176,"dispose",2938) end)
_R("game/modules/clanBattle/clanBattleBoss/cell/CleanBattleBossRobCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",4158)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_plunderCell")
a:addChild(a.panel)
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
a["img_rank"..b]:setVisible(false)
end
a.lb_rank=a.panel:getUIByName("Label_RankOther")
a.panel_headIcon=a.panel:getUIByName("Panel_head")
a.lb_legionName=a.panel:getUIByName("Label_name_1")
a.lb_playerName=a.panel:getUIByName("Label_name_2")
a.lb_score=a.panel:getUIByName("Label_num")
a.lb_fc=a.panel:getUIByName("Label_zlnum")
a.btn_attack=a.panel:getUIByName("Button_lueduo")
a.lb_attack=a.panel:getUIByName("Label_lueduo")
a.img_cantAttack=a.panel:getUIByName("Image_yilueduo")
a.img_cantRevenge=a.panel:getUIByName("Image_yifuchou")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",7471,"createTabSound",1957,"setData",8174,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513,"createHeadIcon",5983) end)
_R("game/modules/clanBattle/clanBattleBoss/cell/CleanBattleBossRobRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
HeadIcon=_RU"headIcon.headIcon"
_B(_M,"ctor",4060)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_PlunderingRecordsCell")
a:addChild(a.panel)
for b=1,3 do
a["img_rank"..b]=a.panel:getUIByName("Image_Rank"..b)
end
a.lb_rank=a.panel:getUIByName("Label_RankOther")
a.panel_headIcon=a.panel:getUIByName("Panel_head")
a.lb_legionName=a.panel:getUIByName("Label_name_1")
a.lb_playerName=a.panel:getUIByName("Label_name_2")
a.lb_score=a.panel:getUIByName("Label_num")
a.lb_fc=a.panel:getUIByName("Label_zlnum")
a.lb_success=a.panel:getUIByName("Image_win")
a.lb_fail=a.panel:getUIByName("Image_lose")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",533,"createTabSound",533,"setData",7982,"addNoter",1,"removeNoter",2,"dispose",2811,"createWidgetTable",3513,"createHeadIcon",5983) end)
_R("game/modules/clanBattle/clanBattleBoss/cell/CleanBattleBossUseGiftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CleanBattleBossProxy=_RM"clanBattle.clanBattleBoss.CleanBattleBossProxy"
_B(_M,"ctor",4061)
function initCellUI(a)
a.panel=g.baseJsonUI:new("UI_activity_legion_ordernumberCell")
a:addChild(a.panel)
a.img_kuang1=a.panel:getUIByName("Image_BGKUANG")
a.img_kuang2=a.panel:getUIByName("Image_BGKUANG_1")
a.img_kuang3=a.panel:getUIByName("Image_BGKUANG_2")
a.img_icon1=a.panel:getUIByName("Image_13")
a.img_icon2=a.panel:getUIByName("Image_LD")
a.img_icon3=a.panel:getUIByName("Image_FC")
a.lb_desc=a.panel:getUIByName("Label_describe")
a.tfd_exchangeNum=a.panel:getUIByName("TextField_23")
a.lb_challengeNum=a.panel:getUIByName("Label_num3")
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"_creatEventTb",5751,"createTabSound",3333,"setData",6876,"addNoter",1,"removeNoter",2,"dispose",822,"createWidgetTable",3513,"refreshExchangeNum",5159) end)
