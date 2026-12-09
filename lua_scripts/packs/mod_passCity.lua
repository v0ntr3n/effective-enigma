local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P
.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R(
"game/modules/passCity/EnPassCityProxy",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ins",951)function
enterPassCity(a)PassCityProxy=require("game.modules.passCity.PassCityProxy")if not g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_78,true)then return end PassCityProxy:ins():checkDataAvialable(function(...)PassCityProxy:ins():
enterPassCity()end)end end)_R("game/modules/passCity/PassCityBoxRewardPanel",function(...)module(...,_SU"BasePanel",_PS)
DropItemCell=_RM"passCity.PassCityDropItemCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"function ctor(a,b,
c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._data=c["data"]Logger.showInfo("self._data---%s",a._data)a:_initLayout()a:setOutSideClose(true)a:addNoter()
end _B(_M,"addNoter",2,"removeNoter",2)function _initLayout(a)a._panel=g.baseJsonUI:new("UI_UI_pass_city_rewardPre")a:
addWidget(a._panel)a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()a.lw=a._panel:getUIByName(
"ListView_reward")a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_reward"),DropItemCell,100,27,nil,200)
local b=a._data a:_initItemContainer(a._panel:getUIByName("Image_bg2"))if#b>4 then a.lw:setPositionY(a.lw:getPositionY()+50)a
._listViewWithBaseCellAdapter:resetData(b)else a:_setItemContainerData(b)a._listViewWithBaseCellAdapter:resetData({})end end
function _setItemContainerData(a,b)if not b then return end local c=100 local d=27 a._itemContainer:
removeAllChildrenWithCleanup(true)local e=0 for f,g in ipairs(b)do f=f-1 local h=DropItemCell:new()h:setData(g)a.
_itemContainer:addChild(h)local i=(c+d)*f local j=50 h:setPosition(ccp(i,j))if i>e then e=i end end e=e+c local k=a.
_itemContainer:getParent():getContentSize()Logger.showInfo("size.width--%s,%s",k.width,e)local l=(520-e)*0.5 a._itemContainer
:setPositionX(l)end _B(_M,"_initItemContainer",2289,"_createEventTab",533,"_createTabSound",533)function getName(a)return g.
panelNameConst.passCityBoxRewardPanel end _B(_M,"dispose",1025)end)_R("game/modules/passCity/PassCityDropItemCell",function(
...)module(...,_SU"BaseListViewCell",_PS)function setData(a,b,c)a:initLayout()local d=g.priceIconFactory:createIconByTable(b,
g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)d:setPosition(
ccp(0,5))a:addChild(d)super.setData(a,b,c)end _B(_M,"initLayout",212)end)_R("game/modules/passCity/PassCityFightSceneTips",
function(...)module(...,_SU"BaseUI",_PS)BaseMonsterSingleQualityIcon=_RS"monsterIcon.BaseMonsterSingleQualityIcon"_B(_M,
"ctor",130)function _initlayout(a)a._layout=g.baseJsonUI:new("UI_pass_city_fight")a:addChild(a._layout)a.tfd_fight_num=a.
_layout:getUIByName("Label_battleNum")a.tfd_name1=a._layout:getUIByName("Label_name_mine")a.tfd_name2=a._layout:getUIByName(
"Label_name_enemy")a.pro_1=a._layout:getUIByName("ProgressBar_mine")a.pro_2=a._layout:getUIByName("ProgressBar_enemy")a.
img_icon1=a._layout:getUIByName("Panel_icon_mine")a.img_icon2=a._layout:getUIByName("Panel_icon_enemy")end function setData(a
,b,c,d)local e=BaseMonsterSingleQualityIcon:new()e:setPath(b.head_picture,4,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80)a.
img_icon2:addChild(e)e:setPosition(ccp(0,0))local f=g.mainData.herosData:getMajorHeroInfo()local h=g.userHeadManager:
getUserHead(g.pid,nil,80,80,g.mainData.userdata.utid,nil,f:getQuality(),g.mainData.userdata.dress_id)a.img_icon1:addNode(h)h:
setAnchorPoint(CCPoint(0,0))a.tfd_name1:setText(g.mainData.userdata.uname)a.tfd_name2:setText(d.name)a._fightScene=c end _B(
_M,"showView",8052,"refreshLayout",133)function _refreshLbl(a)Logger.showInfo("refreshlbl--%s,%s",a:_getLessBleedPercent(),a:
_getEnemyLessBleedPercent())a.pro_1:setPercent(a:_getLessBleedPercent())a.pro_2:setPercent(a:_getEnemyLessBleedPercent())
local b=nil if a:_getMaxRound()then b=string.format("%d/%d",a:_getCurRound(),a:_getMaxRound())else b="/"end a.tfd_fight_num:
setText(b)end function _groupLine1Tips(a)local b=a._pointDto.fightTipsType local c=""if b==1 then c=string.format("%s%d%%",
lang("shen_18"),a:_getLessBleedPercent())elseif b==2 then c=string.format("%s%d%%",lang("shen_19"),a:
_getEnemyLessBleedPercent())elseif b==3 then if a:_getMaxRound()then c=string.format("%s%d/%d",lang("shen_20"),a:
_getCurRound(),a:_getMaxRound())else c=string.format(lang("shen_20"))end elseif b==4 then c=string.format("%s%d%%",lang(
"shen_21"),math.floor(100-a:_getEnemyLessBleedPercent(true)))else Logger.showFatal(
"没有识别的日常副本的奖励条件类型，pass_strongh表中的reward_type是:"..b.."，ID是:"..a._pointDto.id)end
a._lines=a._lines+1 return c or""end function _getDemagePercent(a)return a._fightScene:getDemagePercent_pass()end function
_getLessBleedPercent(a)return math.floor(a._fightScene:getLessBleedPercent_pass())end function _getEnemyLessBleedPercent(a,b)
if b then return a._fightScene:getEnemyLessBleedPercent_pass()end return math.floor(a._fightScene:
getEnemyLessBleedPercent_pass())end function _getCurRound(a)return a._fightScene:getCurRound_pass()end function _getMaxRound(
a)return a._fightScene:getMaxRound_pass()end _B(_M,"createInstance",239,"dispose",224)end)_R(
"game/modules/passCity/PassCityGameOverDropItem",function(...)module(...,_SU"BaseListViewCell",_PS)_B(_M,"setData",2505)
function _createIcon(a,b)if a._icon==nil then a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.
priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a:addChild(a._icon)else a._icon:
removeFromParentAndCleanup(true)a._icon=nil a:_createIcon(b)end end _B(_M,"dispose",224)end)_R(
"game/modules/passCity/PassCityGameOverPanel",function(...)module(...,_SU"BasePanel",_PS)PassCityProxy=_RM
"passCity.PassCityProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"PassCityReadyDropItem=_RM
"passCity.PassCityGameOverDropItem"function clear(a)a:_clearHeroArmature()super.clear(a)end function ctor(a,b,c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end 
a._lastUtid=nil a._reward=c.reward a._proxy=PassCityProxy:ins()a._proxy:checkDataAvialable(function(...)a:dataReady()end)end
_B(_M,"dataReady",152)function initLayout(a)a._panel=g.baseJsonUI:new"UI_pass_city_end"a:addWidget(a._panel)a._panel:
addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a._curPointLbl=a._panel:getUIByName
"Label_today_num"a._passPointLbl=a._panel:getUIByName"Label_pass_num"a._tomorrowStartPointLbl=a._panel:getUIByName
"Label_start_num"a._spinePanel=a._panel:getUIByName"Panel_image"a._dropListView=ListViewWithBaseCellAdapter:new()a.
_dropListView:regUI(a._panel:getUIByName"ListView_rewards",PassCityReadyDropItem,100,5,1,100,0)a.tfd_over_reward=a._panel:
getUIByName"Label_des"a._rewardListView=ListViewWithBaseCellAdapter:new()a._rewardListView:regUI(a._panel:getUIByName
"ListView_reward_end",PassCityReadyDropItem,100,5,1,100,0)g.util.addLabelStrokeHex(a._curPointLbl,"000000")g.util.
addLabelStrokeHex(a._passPointLbl,"000000")g.util.addLabelStrokeHex(a._tomorrowStartPointLbl,"000000")g.util.
addLabelStrokeHex(a._panel:getUIByName"Label_today_des","000000")g.util.addLabelStrokeHex(a._panel:getUIByName
"Label_pass_des","000000")g.util.addLabelStrokeHex(a._panel:getUIByName"Label_start","000000")g.util.addLabelStrokeHex(a.
_panel:getUIByName"Label_des","000000")a:_initLihui()a:updateLayout()a:_startMotion()end function _startMotion(a)a:
playBgMusic()if true then return end end function playBgMusic(a)local b=g.databaseManager.heroReader:getRowById(g.mainData.
userdata.utid)if b.sex==1 then AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_MAN_FIRST)else AudioEngine.playEffectByID(
g.soundConst.SOUND_ARENA_WOMAN_FIRST)end AudioEngine.playMusicByID(120007)end function updateLayout(a)local b=g.mainData.
passCityData:getCurPoint()a._curPointLbl:setText(string.format(lang"qw_11",g.mainData.passCityData:getCurPoint()))a.
_passPointLbl:setText(string.format(lang"qw_11",g.mainData.passCityData:getThisTimePassPointNum()))local c=g.mainData.
passCityData:getHighestPoint()if c==0 then c=1 end local d=g.mainData.passCityData:getCurStartPoint()a._tomorrowStartPointLbl
:setText(string.format(lang"qw_11",d))local e=b-1 local f if e>0 then f=g.mainData.passCityData:getInfoByPointId(e)local h=#(
f.final_reward)local i={}local j=g.mainData.passCityData:getActMultiple()for k=1,h do i[k]={}i[k][1]=f.final_reward[k][1]i[k]
[2]=f.final_reward[k][2]i[k][3]=g.util:safeFloor(f.final_reward[k][3]*j*g.mainData.passCityData:bookAdd(f.final_reward[k][1])
)end g.rewardManager:addRewardsByFixTb(i,false)a._dropListView:resetData(i)end a.tfd_over_reward:setText(string.format(lang(
lang"translate_1195"),e))if next(a._reward)==nil then a._panel:getUIByName"Image_zongji":setVisible(false)end a.
_rewardListView:resetData(a._reward)end function createEventTable(a)local b={}b.Button_back=function()a._proxy:gameOver()end
return b end _B(_M,"createTabSound",1817)function _initLihui(a)if g.mainData.userdata.utid==a._lastUtid then return end a.
_lastUtid=g.mainData.userdata.utid a:_clearHeroArmature()local b=g.mainData.herosData:getMajorHeroInfo()local c=b:getLihuiId(
)if c then a._heroArmature=g.spineSpriteManager:getLihuiSprite(c)a._spinePanel:addChild(a._heroArmature)else b=g.
databaseManager.heroReader:getRowById(g.mainData.userdata.utid)local d={type=g.modelConst.MT_NPC,motion_id=b.motion_id,
npcData={},is_scale=b.is_scale}a._heroArmature=g.actionDisplayManager:getActionSprite(d)a._spinePanel:addNode(a._heroArmature
)end end _B(_M,"_clearHeroArmature",3189)function getName(a)return g.panelNameConst.passCityGameOverPanel end end)_R(
"game/modules/passCity/PassCityHeroCell",function(...)module(...,_SU"BaseListViewCell",_PS)PassCityProxy=_RM
"passCity.PassCityProxy"BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"function dispose(a)a._template_id=nil super.dispose(a)end
function ctor(a)super.ctor(a)a._proxy=PassCityProxy:ins()a._panel=g.baseJsonUI:new("UI_pass_city_prepareItem")a:setSize(a.
_panel:getSize())a:addChild(a._panel)a._panel:setPosition(ccp(10,0))a.img_zhu=a._panel:getUIByName("Image_16")a.img_head=a.
_panel:getUIByName("Image_item")a.pro_hp=a._panel:getUIByName("ProgressBar_hp")a.pro_rage=a._panel:getUIByName(
"ProgressBar_anger")a.image_choose=a._panel:getUIByName("Image_gou")a.image_black=a._panel:getUIByName("Image_black")a.
image_die=a._panel:getUIByName("Image_death")a.image_black:setVisible(false)a.image_die:setVisible(false)a.img_zhu:setZOrder(
20)a.image_choose:setVisible(a.selected)end function setData(a,b,c)super.setData(a,b,c)a.index=c a.hero_info=b local d={g.
priceTypeConst.HERO,a.hero_info.htid,0}a._head=BaseHeroIcon:new()a._head:setHeroInfo(a.hero_info.heroInfo,100)a.img_head:
addChild(a._head)a._head:setAnchorPoint(ccp(0,0))a.img_zhu:setVisible(a.hero_info.isProtagonist or false)a.pro_hp:setPercent(
a.hero_info.curHp/a.hero_info.maxHp*100)a.pro_rage:setPercent(a.hero_info.curRage/100*100)a.selected=a.hero_info.is_choosed a
.image_choose:setVisible(a.selected)if a.hero_info.is_dead==true then a.image_black:setVisible(true)a.image_die:setVisible(
true)else a.image_die:setVisible(false)a.image_black:setVisible(false)end a:regNode(a.img_head,b)end function regNode(a,b,c)
local d=function(b,c)if c==TOUCH_EVENT_BEGAN then elseif c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.
SOUND_SELECTED)a.selected=not a.selected local d=a._proxy:changeChooseHero(a.index,a.selected)if d==true then a.image_choose:
setVisible(a.selected)end end end b:setTouchEnabled(not a.hero_info.is_dead)b:addTouchEventListener(d)end _B(_M,"updateCell",
7326,"clearArmature",4622)end)_R("game/modules/passCity/PassCityProxy",function(...)module(...,_SC"BaseProxy",_PS)
PassCityConst=_RC"PassCityConst"fightProxy=require("game.battle.fight.FightProxy"):ins()_B(_M,"ins",951)function ctor(a)super
.ctor(a)a.isSpendTips=true a._autoPassCity=false a._targetDiff=3 a._skipBattleScene=false end function isAutoPassCity(a)return a._autoPassCity==true end function setAutoPassCity(a,b)a._autoPassCity=(b==true)end function getTargetDifficulty(a)return a._targetDiff or 3 end function cycleTargetDifficulty(a)local b=a:getTargetDifficulty()a._targetDiff=(b%3)+1 return a._targetDiff end function isSkipBattleScene(a)return a._skipBattleScene==true end function setSkipBattleScene(a,b)a._skipBattleScene=(b==true)end function _setBusyState(a,b)local c=(b==true)a._autoBusy=c a._autoFightBusy=c a._autoBusySince=c and os.clock()or nil end function autoSelectHeroesForBattle(a)local b=g.mainData.passCityData if not b then return end local c=b:getCurPointInfo()local d=(c and tonumber(c.battle_num))or 1 local e=b:getTeamInfo()or{}local f=0 for _,h in ipairs(e)do if not h.is_dead and f<d then h.is_choosed=true f=f+1 else h.is_choosed=false end end sendNotification(g.noteConst.PASS_CHANGE_CHOOSE_HERO)end _B(_M,"_moduleRequestMethodName",3,"_moduleRequestArgs",37)function essentialData(a)return{g.
mainData.bagData,g.mainData.passCityData}end _B(_M,"parseData",36)function changeChooseHero(a,b,c)local d=g.mainData.
passCityData:getCurPointInfo()local e=g.mainData.passCityData:getTeamInfo()local f=d.battle_num local h=0 for i,j in pairs(e)
do if j.is_choosed==true then h=h+1 end end if h>=f and c==true then g.alertSuspend:showAlert(lang("qw_13"))return false else
g.mainData.passCityData:setChooseFlag(b,c)sendNotification(g.noteConst.PASS_CHANGE_CHOOSE_HERO)return true end end _B(_M,
"resetChooseHero",2)function checkAllDead(a)local b=g.mainData.passCityData:getTeamInfo()for c,d in pairs(b)do if d.is_dead==
false then return false end end return true end function getChallengeNum(a)return g.mainData.passCityData:getChallengeNum()
end function enterPassCity(a)if a:getState()==PassCityConst.STATE_PREPARE then g.moduleManager.open(g.panelNameConst.
passCityReadyPanel)else g.moduleManager.open(g.sceneNameConst.passCityScene,nil,true)end end function getState(a)Logger.
showInfo("g.mainData.passCityData:getState()--%s",g.mainData.passCityData:getState())return g.mainData.passCityData:getState(
)end function fight(a,b,c)if g.mainData.passCityData:getIsGoThrough()==true then g.alertSuspend:showAlert(lang(
"translate_1038"))return false end local d=g.mainData.passCityData:getCurPointInfo()if g.mainData.userdata.level<d.lv_require then
g.alertSuspend:showAlert(lang("qw_15"))return false end local e=g.mainData.passCityData:getTeamInfo()local f={}local h=1 for i,j in
pairs(e)do if j.is_choosed==true then f[h]=j.hid h=h+1 end end if next(f)==nil then g.alertSuspend:showAlert(lang("qw_16"))
return false end a:_setBusyState(true)g.network:sendMsg(g.netConst.CS_PASSCITY_ATTACK,function(b)a:_fightCb(posMap,b,d,c);g.loadingManager:
hideDataLoading()end,{f})return true end function _fightCb(a,b,c,d,e)if a:isSkipBattleScene()or a._quickOneStage then a:fightResultCb(function(r)a:_setBusyState(false)local ok=type(r)=="table"and r.battle_Result==1 if ok then local rw=d and d.reward or{}local mult=g.mainData.passCityData:getActMultiple()local res={}for i=1,#rw do res[i]={rw[i][1],rw[i][2],g.util:safeFloor(rw[i][3]*mult*g.mainData.passCityData:bookAdd(rw[i][1]))}end g.rewardManager:addRewardsByFixTb(res,false)if r.drop then local _,fx=g.util:parseDrops(r.drop)if fx then g.rewardManager:addRewardsByFixTb(fx,false)end end a:updateHpAndRage(r.state or{})a:passCitySuc()g.mainData.passCityData:resetOnteamHeroAfterBattle()else if type(r)=="table"and r.state then a:updateHpAndRage(r.state)g.mainData.passCityData:resetOnteamHeroAfterBattle()end end if a._scenePostFightCb then a._scenePostFightCb(ok)end end,"")return end fightProxy:clearData()fightProxy:setFightData(c)local f=g.
databaseManager.copyReader:getCopyInfoById(d.strongh_id)local h=f._fightInfo local i=f.attackControls local j=false if g.
databaseManager.vipReader:getPassCityCanPass(g.mainData.userdata.vip)==1 or g.mainData.passCityData:getHighestPoint()>=g.
mainData.passCityData:getCurPoint()then j=true end fightProxy:setFightBaseData({bgPic=h.pic,bgSound=h.music,appearance_type=h
.appearance_type,dialog=h.dialog,fightCondition=h.judge,isJump=j,isShowBarrageBtn=true})g.battleManager:creatFight(g.
fightConst.PASS_CITY_FIGHT,{posMap=b,pointInfo=d,enemyInfo=e})end function fightResultCb(a,b,c)g.network:sendMsg(g.netConst.
CS_PASSCITY_PASS,function(c,d)a:_fightSuccess(c,d,b)end,{c})end _B(_M,"_fightSuccess",1530)function updateHpAndRage(a,b)g.
mainData.passCityData:setHeroHpAndRage(b)end function passCitySuc(a)g.mainData.passCityData.first_run_flag=false if g.
mainData.passCityData:getCurPointInfo().is_reset==1 then g.mainData.passCityData:recoverHp()end if g.mainData.passCityData:
getCurPointInfo().is_box==0 then g.mainData.passCityData:resetPointInfo(g.mainData.passCityData:getCurPoint()+1)if g.mainData
.passCityData:getIsGoThrough()==true then g.alertSuspend:showAlert(lang("translate_1038"))a:endBattle()end else g.mainData.
passCityData:setState(PassCityConst.STATE_BOX)end end function receiveBoxSuc(a)g.mainData.passCityData:setChooseFirst()g.
mainData.passCityData:resetPointInfo(g.mainData.passCityData:getCurPoint()+1)if g.mainData.passCityData:getIsGoThrough()==
true then g.alertSuspend:showAlert(lang("translate_1038"))a:endBattle()end g.mainData.passCityData:setState(PassCityConst.
STATE_ON_BATTLE)end function sweepCitySuc(a)g.mainData.passCityData.first_run_flag=false if g.mainData.passCityData:
getCurPointInfo().is_reset==1 then g.mainData.passCityData:recoverHp()end g.mainData.passCityData:resetPointInfo(g.mainData.
passCityData:getCurPoint()+1)if g.mainData.passCityData:getIsGoThrough()==true then g.alertSuspend:showAlert(lang(
"translate_1038"))a:endBattle()end end function endBattle(a,b)g.network:sendMsg(g.netConst.CS_PASSCITY_END_BATTLE,function(c)
a:_endBattleCb(c,b)end)end function _endBattleCb(a,b,c)Logger.showInfo("r_endBattleCb--%s",b)local d=a:concatReward(b)g.
mainData.passCityData:endBattle()if c then c()end g.moduleManager.open(g.panelNameConst.passCityGameOverPanel,{reward=d})end
function concatReward(a,b)local c=b.end_reward local d=b["attack_drop"]local e=b["box_drop"]local f=b.attack_reward local h={
}local i=1 if c~=nil then for j,k in pairs(c)do for l,m in pairs(k)do h[i]=m i=i+1 end end end if d~=nil then for n,o in
pairs(d)do local p=g.util:parseDropsToTable(o)for q,r in ipairs(p)do h[i]=r i=i+1 end end end if e~=nil then for s,t in
pairs(e)do local u=g.util:parseDropsToTable(t)for v,w in ipairs(u)do h[i]=w i=i+1 end end end if f~=nil then for x,y in
pairs(f)do for z,A in pairs(y)do h[i]=A i=i+1 end end end local B={}local C=nil C=function(a)for b,c in ipairs(B)do if c[1]==
a[1]and c[2]==a[2]then c[3]=c[3]+a[3]return end end table.insert(B,a)end for D,E in ipairs(h)do C(E)end return B end function
gameOver(a)g.moduleManager.backScene()a:enterPassCity()end function recover(a,b,c)if not a:checkGoldNumFull(b)then g.
moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("qw_1"),tip2=lang("qw_2")})return end g.network:sendMsg(g.
netConst.CS_PASSCITY_RECOVER,function(d)a:_recoverCb(d,c,b)end)end function _recoverCb(a,b,c,d)if b=="ok"then AudioEngine.
playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)g.alertSuspend:showAlert(lang("qw_17"))g.mainData.passCityData:recoverHpByGold(
)g.mainData.passCityData:delRecoverNum()if c then c()end g.mainData.userdata:delGoldRecharge(d)sendNotification(g.noteConst.
PASS_RECOVER_HP)end end function recoverFree(a,b)g.network:sendMsg(g.netConst.CS_PASSCITY_RECOVER,function(c)a:
_recoverCbFree(c,b)end)end function _recoverCbFree(a,b,c,d)if b=="ok"then AudioEngine.playEffectByID(g.soundConst.
SOUND_BUY_SUCCESS)g.alertSuspend:showAlert(lang("qw_32"))g.mainData.passCityData:recoverHpByGold()g.mainData.passCityData:
delRecoverNumFree()if c then c()end sendNotification(g.noteConst.PASS_RECOVER_HP)end end function buyChallenge(a,b,c)g.
network:sendMsg(g.netConst.CS_PASSCITY_BUY_ATTACK,function(d)a:_challengeCb(d,c,b)end)end function _challengeCb(a,b,c,d)if b
=="ok"then g.alertSuspend:showAlert(lang("qw_33"))g.mainData.passCityData:addCurBuyChallengeNum()g.mainData.userdata:
delGoldRecharge(d)sendNotification(g.noteConst.PASS_BUY_CHALLENGE)end end _B(_M,"checkGoldNumFull",1263)function
getEliteDbData(a)return g.mainData.passCityData:getEliteDbData()end function getHeroNameByHeroId(a,b)return g.databaseManager
.heroReader:getRowById(b).name end function getConditionStrByDbData(a,b)local c=b.fight_tips_type if c==1 then return b.
reward_word elseif c==2 then local d=math.floor(b.data_1/10000*100)return string.format(b.reward_word,string.format("%d%%",d)
)elseif c==3 or c==4 then local e=b.data_2 return string.format(b.reward_word,tostring(e))end return string.format(lang(
"translate_1821"),c)end function eliteAttack(a,b)a.index=b g.network:sendMsg(g.netConst.CS_PASSCITY_ATTACK_ELITE_NPC,function
(b,c)if b=="not_open"then g.alertSuspend:showAlert(lang("translate_3049"))return end a:onEliteAttack(b,c)end,{a.index})end
function onEliteAttack(a,b,c)local d=g.databaseManager.copyReader:getCopyInfoById(a:getEliteDbData()[a.index].strongh_id)
fightProxy:clearData()local e=a:getEliteDbData()[a.index].id<a:getEliteMaxLayer()fightProxy:setFightBaseData({bgPic=d.pic,
isShowBarrage=true,isJump=e})b["isJump"]=e g.battleManager:creatFight(g.fightConst.PASS_CITY_ELITE_FIGHT,b)end function
eliteAttackSuccess(a,b,c)g.network:sendMsg(g.netConst.CS_PASSCITY_PASS_ELITE_NPC,function(c,d)a:onEliteAttackSuccess(c,d,b)
end,{a.index,c})end function onEliteAttackSuccess(a,b,c,d)if b then d(b)else Logger.showFatal(
"斩将试炼发送请求没通过")end end function getRewardData(a)local b=a:getEliteDbData()[a.index]local c=b.reward
return c end function updateStatus(a)local b=a:getEliteDbData()[a.index]local c=b.reward g.rewardManager:addRewardsByFixTb(c,
false)if g.mainData.passCityData:getPassByEliteId(b.pre_elite_id)==false then g.mainData.passCityData:setPass(a.index)end g.
mainData.passCityData:addEliteAttackNum()g.mainData.passCityData:setEliteLayer(a.index)end _B(_M,"getAddBackReward",6431)
function getEliteMaxLayer(a)return g.mainData.passCityData.elite_max_layer+1 end function getEliteAttackTimes(a)return g.
mainData.passCityData:getEliteAttackTimes()end function getPassCityEliteBuyTimes(a)return g.mainData.passCityData:
getPassCityEliteBuyTimes()end function getPassCityEliteCurrentBuyPrice(a,b)return a:getPassCityElitePriceByTimes(g.mainData.
passCityData.elite_buy_attack_num,b)end function getPassCityElitePriceByTimes(a,b,c)local d=g.databaseManager.
passCityConfigReader:getRowById(1).elite_times_price local e=a:getPassCityEliteCurrentTowerGold(b,d,c)return e end _B(_M,
"getPassCityEliteCurrentTowerGold",5783)function buyAndSweepPassCityElite(a,b,c,d,e)a.tmpData={passCityEliteData=b}if d==0
then a:initPassCityEliteSweep(c)else g.network:sendMsg(g.netConst.CS_PASSCITY_BUY_ELITE_ATTACK_NUM,function(b,f)a:
onSweepBuyPassCityEliteTimes(b,c,d,e)end,{d})end end function onSweepBuyPassCityEliteTimes(a,b,c,d,e)if b=="ok"then g.
spendManager:spendByInfo(g.priceTypeConst.GOLD,e)g.mainData.passCityData:addPassCityEliteAttackBuyTimes(d)sendNotification(g.
noteConst.NOTE_PASS_CITY_ELITE_ATTACK_TIMES_CHG)a:initPassCityEliteSweep(c)else g.tipsManager:showTextTips(lang(
"translate_893"))end end function initPassCityEliteSweep(a,b)g.moduleManager.close(g.panelNameConst.
passCityEliteSweepChooseNumPanel)g.moduleManager.open(g.panelNameConst.passCityEliteSweepPanel)a.tmpData.allNum=b a.tmpData.
index=1 a.tmpData.canPassCityEliteSweep=true a:passCityEliteSweep(a)end function passCityEliteSweep(a)g.network:sendMsg(g.
netConst.CS_PASSCITY_SWEEP_ELITE_NPC,function(b,c)a:onpassCityEliteSweep(b)end,{a.tmpData.passCityEliteData.id,1})end
function onpassCityEliteSweep(a)local b=a.tmpData local c={}local d=a.tmpData.passCityEliteData local e=d.reward g.
rewardManager:addRewardsByFixTb(e,false)g.mainData.passCityData:addEliteAttackNum()g.mainData.passCityData:setEliteLayer(d.id
)c.id=b.index c.type=1 c.reward=e sendNotification(g.noteConst.NOTE_PASS_CITY_ELITE_SWEEP_STATE,c)sendNotification(g.
noteConst.NOTE_PASS_CITY_ELITE_ATTACK_TIMES_CHG)b.index=b.index+1 if not b.canPassCityEliteSweep then sendNotification(g.
noteConst.NOTE_PASS_CITY_ELITE_SWEEP_STATE,{type=3})elseif b.index>b.allNum then sendNotification(g.noteConst.
NOTE_PASS_CITY_ELITE_SWEEP_STATE,{type=3})else a:passCityEliteSweep(a)end end function getPassCityEliteCanBuyTimes(a)return g
.mainData.passCityData:getPassCityEliteCanBuyTimes()end function buyPassCityEliteTimes(a,b,c,d)g.network:sendMsg(g.netConst.
CS_PASSCITY_BUY_ELITE_ATTACK_NUM,function(d,e)a:onBuyPassCityEliteTimes(d,b,c)end,{b})end function onBuyPassCityEliteTimes(a,
b,c,d)if b=="ok"then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)g.mainData.passCityData:
addPassCityEliteAttackBuyTimes(c)sendNotification(g.noteConst.NOTE_PASS_CITY_ELITE_ATTACK_TIMES_CHG)g.moduleManager.close(g.
panelNameConst.passCityEliteQuickBuyPanel)g.tipsManager:showTextTips(lang("arenaCs_41"))AudioEngine.playEffectByID(428)else g
.tipsManager:showTextTips(lang("translate_893"))end end end)_R("game/modules/passCity/PassCityReadyDropItem",function(...
)module(...,_SU"BaseListViewCell",_PS)_B(_M,"setData",2505)function _createIcon(a,b)if a._icon==nil then a._icon=g.
priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_2,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.
soundConst.SOUND_CHAT_SEND_BTN)a:addChild(a._icon)else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:_createIcon(b)
end end _B(_M,"dispose",224)end)_R("game/modules/passCity/PassCityReadyPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"PassCityReadyDropItem=_RM"passCity.PassCityReadyDropItem"
PassCityProxy=_RM"passCity.PassCityProxy"function ctor(a,b,c)super.ctor(a)g.assetManager:loadRes(
"common/changjingTX_guoguanzhanjiang")a._proxy=PassCityProxy:ins()a._proxy:checkDataAvialable(function(...)a:dataReady()end);
end _B(_M,"dataReady",152)function removeNoter(a)removeNotification(g.noteConst.PASS_BUY_CHALLENGE,a)removeNotification(g.
menuConst.NOTE_CAMPAIGN_CLEAR_STATE,a)end function addNoter(a)regNotification(g.noteConst.PASS_BUY_CHALLENGE,a.
_challengeNumChange,a)regNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,a.checkEliteRedPoint,a)end function initLayout(a)
a._panel=g.baseJsonUI:new("UI_pass_city_main")a:addWidget(a._panel)a:addNoter()a._panel:addEvent(a:createEventTable())a.
_panel:addTouchBeginSoundMap(a:createTabSound())a.tfd_num=a._panel:getUIByName("Label_fight_num")a.tfd_highest=a._panel:
getUIByName("Label_max")a.tfd_today_start=a._panel:getUIByName("Label_start")a.tfd_max_point=a._panel:getUIByName(
"Label_limit")g.util.addLabelStrokeHex(a.tfd_highest,"000000")g.util.addLabelStrokeHex(a.tfd_today_start,"000000")a.
_dropListView=ListViewWithBaseCellAdapter:new()a._dropListView:regUI(a._panel:getUIByName("ListView_reward"),
PassCityReadyDropItem,60,20,3,60,20)a:updateLayout()a._effectId=AudioEngine.playEffectByID(g.soundConst.PASS_CITY_READY)g.
uiEffectUtil:playArmature("changjingTX_guoguanzhanjiang","changjingTX_guoguanzhanjiang",ccp(0,0),1,a._panel:getUIByName(
"Panel_effect"))a:initEliteRedPoint()end function initEliteRedPoint(a)local b=g.resPathConst.PublicSource..
"icon/public_icon_redPoint.png"a.rp_elite=ImageView:create()a.rp_elite:setAnchorPoint(CCPoint(0,0));a.rp_elite:loadTexture(b)
local c=a._panel:getUIByName("Button_elite"):getSize()local d=ccp(c.width-20,c.height-20)a.rp_elite:setPosition(d)a._panel:
getUIByName("Button_elite"):addChild(a.rp_elite)a.rp_elite:setVisible(false)a:checkEliteRedPoint()end function
checkEliteRedPoint(a)local b=a._proxy:getEliteDbData()[1]a.rp_elite:setVisible(g.mainData.passCityData:isEliteOpen()and g.
mainData.passCityData:isPassPoint(b.pre_id)and g.mainData.passCityData:getPassByPreEliteId(b.pre_elite_id)and g.mainData.
passCityData:getEliteAttackTimes()>0)end _B(_M,"_updataRp",2)function updateLayout(a)local b=g.databaseManager.
passCityConfigReader:getRowById(1)local c=b.city_num_limit a.tfd_highest:setText(string.format(lang("qw_11"),g.mainData.
passCityData:getHighestPoint()))a.tfd_today_start:setText(string.format(lang("qw_11"),g.mainData.passCityData:
getTodayStartPoint()))a.tfd_max_point:setText(string.format(lang("qw_11"),g.mainData.passCityData:getTodayMaxPoint()))a:
_challengeNumChange()a:_updataRp()local d=g.databaseManager.passCityConfigReader:getRowById(1)a._dropListView:resetData(d[
"drop_show"])end function _challengeNumChange(a)a.tfd_num:setText(a._proxy:getChallengeNum())end function createEventTable(a)
local b={}b["Button_go"]=function()a:_goHandler()end b["Button_shop"]=function()g.shopManager:openShopById(g.shopConst.
SHOP_TYPE_PET)end b["Button_rank"]=function()g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.NORMAL,g.
ranklistConst.PASS_CITY})end b["Button_introduction"]=function()g.moduleManager.open(g.panelNameConst.imageIntroductionPanel,
5)end b["Button_back"]=function()a:close()end b["Button_add"]=function()a:add()end b["Button_elite"]=function()a:openElite()
end b["Button_formation"]=function()a:formation()end return b end _B(_M,"formation",1144)function _goHandler(a)if g.mainData.
passCityData:getIsGoThrough()==true then g.alertSuspend:showAlert(lang("qw_14"))return end if a._proxy:getChallengeNum()>0
then if a._effectId then AudioEngine.stopEffect(a._effectId)a._effectId=nil end g.moduleManager.open(g.panelNameConst.
passCityFormationReadyPanel)else g.alertSuspend:showAlert(lang("shen_69"))end end function add(a)local b=g.mainData.
passCityData:getMaxBuyChallengeNum()-g.mainData.passCityData:getCurBuyChallengeNum()local c=g.mainData.passCityData:
getChallengePrice()if b>0 then local d=function()a._proxy:buyChallenge(c)end local e={sureCb=d,tip1=string.format(lang(
"arena_21"),c),tip2=string.format(lang("arena_22"),b),spendNum=c}g.moduleManager.open(g.panelNameConst.spendGoldPanel,e)else
g.alertSuspend:showAlert(lang("qw_18"))end end function createTabSound(a)local b={}b["Button_go"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_shop"]=g.soundConst.SOUND_SHOP b["Button_rank"]=g.soundConst.SOUND_UI_PAIHANGBANG b[
"Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_add"]=
g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_elite"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_formation"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end function backPanel(a)a:updateLayout()super.backPanel(a)end function clear(a)a:removeNoter(
)if a._effectId then AudioEngine.stopEffect(a._effectId)a._effectId=nil end removeNotification(g.shopConst.
NOTE_SHOP_REFRESH_RED_POINT,a)g.assetManager:removeRes("common/changjingTX_guoguanzhanjiang")super.clear(a)end function
getName(a)return g.panelNameConst.passCityReadyPanel end function openElite(a)if g.mainData.passCityData:isEliteOpen()then g.
moduleManager.open(g.panelNameConst.passCityElitePanel,nil,true)else local b=g.databaseManager.passCityConfigReader:
getRowById(1).elite_open_lv g.alertSuspend:showAlert(string.format(lang("translate_357"),b))end end end)_R(
"game/modules/passCity/PassCityScene",function()return function(...)module(...,_SU"BaseScene",_PS)PassCityProxy=_RM
"passCity.PassCityProxy"BarrageProxy=_RM"barrage.BarrageProxy"PassCityHeroCell=_RM"passCity.PassCityHeroCell"
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"enDialogProxy=_RM("dialog.EnDialogProxy"):ins()
PassCityConst=_RC"PassCityConst"PassCitySweepProxy=_RM"passCity.sweep.PassCitySweepProxy"function removeNoter(a
)removeNotification(g.noteConst.PASS_FIGHT_FAILED,a)removeNotification(g.noteConst.PASS_SWEEP_OVER,a)removeNotification(g.
noteConst.PASS_FIGHT_SUCESSED,a)removeNotification(g.noteConst.PASS_CHANGE_CHOOSE_HERO,a)removeNotification(g.noteConst.
PASS_RECOVER_HP,a)end function addNoter(a)regNotification(g.noteConst.PASS_FIGHT_FAILED,a.updateLayer,a)regNotification(g.
noteConst.PASS_SWEEP_OVER,a.backSweep,a)regNotification(g.noteConst.PASS_FIGHT_SUCESSED,a.updateLayer,a)regNotification(g.
noteConst.PASS_CHANGE_CHOOSE_HERO,a.updateChuZhanHero,a)regNotification(g.noteConst.PASS_RECOVER_HP,a.recoverUpdate,a)end
function ctor(a,b)super.ctor(a,b)a._proxy=PassCityProxy:ins()a._proxy_sweep=PassCitySweepProxy:ins()a._barrageProxy=
BarrageProxy:ins()end function dispose(a)a:_stopAutoPassCityTimer()if a._proxy then a._proxy._autoPassCity=false a._proxy.
_quickOneStage=false a._proxy:_setBusyState(false)a._proxy._scenePostFightCb=nil end a:removeRes()a:removeNoter()a:
_leaveBarrageRoom()if a._numberImg~=nil then a._numberImg:dispose()end a._numberImg=nil if a.sp_single_hero~=nil then a.
sp_single_hero:dispose()a.sp_single_hero:removeFromParentAndCleanup(true)a.sp_single_hero=nil end for b,c in pairs(a.
tb_heros_arm or{})do if c~=nil then c:dispose()c:removeFromParentAndCleanup(true)c=nil end end if a._showInfoMotionEffectId
then AudioEngine.stopEffect(a._showInfoMotionEffectId)a._showInfoMotionEffectId=nil end if a._descLbl~=nil then a._descLbl:
removeFromParentAndCleanup(true)a._descLbl=nil end super.dispose(a)end _B(_M,"enterShow",2988)function loadRes(a)g.
assetManager:loadRes"common/chongwubaoxiangTX_dakai"g.assetManager:loadRes"common/chongwubaoxiangTX_diaoluo"g.assetManager:
loadRes"common/changjingTX_GGZJ_zhandouzhanli"g.assetManager:loadRes"common/changjingTX_GGZJ_zhandouguankaguang"g.
assetManager:loadRes"common/changjingTX_GGZJ_zhandou"g.assetManager:loadRes"MagicEffect/changjingTX_GGZJ_zhandou2"end
function removeRes(a)g.assetManager:removeRes"common/chongwubaoxiangTX_dakai"g.assetManager:removeRes
"common/chongwubaoxiangTX_diaoluo"g.assetManager:removeRes"common/changjingTX_GGZJ_zhandouzhanli"g.assetManager:removeRes
"common/changjingTX_GGZJ_zhandouguankaguang"g.assetManager:removeRes"common/changjingTX_GGZJ_zhandou"g.assetManager:removeRes
"MagicEffect/changjingTX_GGZJ_zhandou2"end function dataReady(a)a:loadRes()a:_initUI()a:addNoter()a:sceneReady()a:
_enterBarrageRoom()end function resetData(a)a.cur_point=g.mainData.passCityData:getCurPoint()a.start_point=g.mainData.
passCityData:getThisGuanStartPoint()a.cur_point_info=g.mainData.passCityData:getCurPointInfo()end function _initUI(a)a._panel
=g.baseJsonUI:new"UI_pass_city_prepare"a:addWidget(a._panel)a.tfd_point_num=a._panel:getUIByName"Label_totalNum"a.
tfd_hero_num=a._panel:getUIByName"Label_battleNum2"a.pl_box=a._panel:getUIByName"Panel_box"a.pl_battle=a._panel:getUIByName
"Panel_battleLocation"a.img_fc_title=a._panel:getUIByName"Image_tuijianzhanli"a.img_fc_title_bg=a._panel:getUIByName
"Image_zhanlidi"a.img_jindu=a._panel:getUIByName"Image_jinduBg"a.bg_root=a._panel:getUIByName"Image_bg"a.pl_fc=a._panel:
getUIByName"Panel_battleNumber"a.pl_left=a._panel:getUIByName"Image_left_bg"a.pl_bottom=a._panel:getUIByName"Panel_bottom"a.
pr_city=a._panel:getUIByName"ProgressBar_4"a.btn_buzhen=a._panel:getUIByName"Button_buzhen"a.btn_battle=a._panel:getUIByName
"Button_battle"a.pl_enemy=a._panel:getUIByName"Panel_enemy"a.tfd_enemy_name=a._panel:getUIByName"Label_name"a.btn_supply_free
=a._panel:getUIByName"Button_free_supply"a.btn_supply=a._panel:getUIByName"Button_supply"a.btn_supply:setVisible(false)a.
tfd_recoverCost=a._panel:getUIByName"Label_cost"a.tfd_leftnum_free=a._panel:getUIByName"Label_des_free"a.pl_recoverLeftNum=a.
_panel:getUIByName"Panel_supply_num"a.img_point=a._panel:getUIByName"Image_point"a.img_jiantou=a._panel:getUIByName
"Image_jiantou"g.util.addLabelStrokeHex(a.tfd_recoverCost,"4f2000")g.util.addLabelStrokeHex(a._panel:getUIByName"Label_des",
"4f2000")a.btn_supply_free:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)g.util.addLabelStrokeHex(a.tfd_leftnum_free,"4f2000"
)a.tb_tfd_city={}a.tb_img_city={}for b=1,6 do a.tb_img_city[b]=a._panel:getUIByName("Image_city"..b)a.tb_tfd_city[b]=a._panel
:getUIByName("Label_city"..b)end a.tb_heros={}a.tb_heros_arm={}for c=1,6 do a.tb_heros[c]=a._panel:getUIByName("Panel_frame"
..c)end a.ListView_HeroList=a._panel:getUIByName"ListView_4"a._listViewAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewAdapter:regUI(a.ListView_HeroList,PassCityHeroCell,130,5,1,130,50)a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createTabEvent())g.uiEffectUtil:playFloat(a.img_point,ccp(0,20),ccp(0,-20),1)a.jindu_arm=g.uiEffectUtil:
playArmature("changjingTX_GGZJ_zhandouguankaguang",nil,ccp(0,0),1,a.img_jindu,1,nil)a.jindu_arm:setPosition(a.tb_img_city[1]:
getPosition())local d=a._panel:getUIByName"Panel_battleNumber"d:setPosition(ccp(d:getPositionX()+5,d:getPositionY()-2))local
e=a._panel:getUIByName"Image_title_word"e:setPositionX(e:getPositionX()+40)a:updateLayer()a:refreshList()a:addBg()a:
updateChuZhanHero()if g.mainData.passCityData:isFirstGotoBattle()==true then a:playActions()else a:setBgPos(2)if g.mainData.
passCityData:getState()==PassCityConst.STATE_ON_BATTLE then a:playEnemy()elseif g.mainData.passCityData:getState()==
PassCityConst.STATE_BOX then a:playActions()end end a:initBlack()a:_initAutoSkipMenu()end function regNodeBox(a)if a.
box_close_arm~=nil then if not tolua.isnull(a.box_close_arm)then a.box_close_arm:removeFromParentAndCleanup(true)end a.
box_close_arm=nil end if a.box_open_arm~=nil then if not tolua.isnull(a.box_open_arm)then a.box_open_arm:
removeFromParentAndCleanup(true)end a.box_open_arm=nil end a.pl_box:setVisible(true)AudioEngine.playEffectByID(g.soundConst.
SOUND_PASSCITY_BOX)a.box_close_arm=CCArmature:create"chongwubaoxiangTX_diaoluo"local b=a.box_close_arm:getAnimation()b:play
"chongwubaoxiangTX_diaoluo"b:setMovementEventCallFunc(function(a,c)if tonumber(c)==1 then b:play"chongwubaoxiangTX_changtai"
end end)a.box_close_arm:setZOrder(10)a.pl_box:addNode(a.box_close_arm)a.box_close_arm:setPosition(ccp(100,100))a.pl_box:
setTouchEnabled(a.cur_point_info and a.cur_point_info.is_box==1)a.pl_box:addTouchEventListener(function(b,c)if c==
TOUCH_EVENT_BEGAN then a:openStageBox(false)end end)if a._proxy and(a._proxy:isAutoPassCity()or a._proxy._quickOneStage)then
a:_ensureAutoPassCityTimer()end end function updateLayer(a)a:resetData()for b=1,6 do local c=a.start_point+b-1 a.tb_tfd_city[
b]:setText(math.ceil(a.start_point/6).."-"..(c-a.start_point+1))a.tb_tfd_city[b]:setVisible(true)if b==6 then a.tb_tfd_city[b
]:setVisible(true)end end if g.mainData.passCityData:getIsGoThrough()==true or g.databaseManager.passCityReader:
getTotalPointsNum()<a.cur_point then a.img_jiantou:setVisible(false)a.btn_battle:setVisible(false)a.btn_supply:setVisible(
false)a.pl_enemy:setVisible(false)else a.img_jiantou:setPositionX(a.tb_img_city[a.cur_point-a.start_point+1]:getPositionX())
local d=g.mainData.passCityData:getInfoByPointId(a.cur_point)a.tfd_point_num:setText(string.format(lang"qw_19",a.cur_point))a
.jindu_arm:setPosition(a.tb_img_city[a.cur_point-a.start_point+1]:getPosition())local e=g.databaseManager.copyReader:
getCopyInfoById(a.cur_point_info.strongh_id)a:_resetRecommendFcLayout(e.recommendFc)a.pr_city:setPercent((a.cur_point-a.
start_point)/5*100)a.tfd_recoverCost:setText(g.mainData.passCityData:getRecoverPrice())a.tfd_leftnum_free:setText(string.
format(lang"qw_20",g.mainData.passCityData:getCurRecoverNumFree()))end if a._descLbl~=nil then a._descLbl:
removeFromParentAndCleanup(true)a._descLbl=nil end local f={{type=2,text=lang"qw_21",color=ccc3(0xff,0xc8,0x5c)},{type=2,text
=g.mainData.passCityData:getCurRecoverNum(),color=ccc3(0xff,0xf8,0xd0)},{type=2,text=lang"qw_22",color=ccc3(0xff,0xc8,0x5c)}}
local h={fontSize=24,isStroke=true,StrokeColor=ccc3(0x4c,0x02,0x02),StrokeSize=1}a._descLbl=g.richTextUtil:
createRichTextFromTable(f,nil,h)a._descLbl:setAnchorPoint(ccp(.5,.5))a._descLbl:setPosition(ccp(0,0))a.pl_recoverLeftNum:
addChild(a._descLbl)end function _resetRecommendFcLayout(a,b)if not a._numberImg then a._numberImg=g.baseNumberImage:new(g.
numberImageConst.BATTLE_TYPE,-3)a._numberImg:setPosition(ccp(0,0))a.pl_fc:addChild(a._numberImg)a._numberImg:setAnchorPoint(
ccp(0,0))end a._numberImg:setText(b)end function updateChuZhanHero(a)local b=g.mainData.passCityData:getTeamInfo()for c=1,6
do if a.tb_heros_arm[c]==nil then else a.tb_heros_arm[c]:dispose()a.tb_heros_arm[c]:removeFromParentAndCleanup(true)a.
tb_heros_arm[c]=nil end end local d=1 for e,f in pairs(b)do if f.is_choosed==true then local h=g.databaseManager.heroReader:
getInfoById(f.htid)local i=f.heroInfo:getMotionId()local j={type=g.modelConst.MT_NPC,motion_id=i,npcData={},is_scale=h.
is_scale}local k=g.actionDisplayManager:getActionSprite(j)a.tb_heros_arm[d]=k k:setPosition(ccp(0,.5))a.tb_heros[d]:addNode(k
)d=d+1 end end a.tfd_hero_num:setText(g.mainData.passCityData:getCurChooseHeroNum().."/"..a.cur_point_info.battle_num)end
function playEnemy(a)if g.mainData.passCityData:getIsGoThrough()==true then return end if a.sp_single_hero~=nil then a.
sp_single_hero:dispose()a.sp_single_hero:removeFromParentAndCleanup(true)a.sp_single_hero=nil end local b=g.databaseManager.
heroReader:getInfoById(a.cur_point_info.model_id)local c=b.motion_id local d={type=g.modelConst.MT_NPC,motion_id=c,npcData={}
,is_scale=b.is_scale}a.sp_single_hero=g.actionDisplayManager:getActionSprite(d)local e,f=980,360 if a.cur_point_info.
pass_city_hero_offset and#a.cur_point_info.pass_city_hero_offset>0 then e=e+a.cur_point_info.pass_city_hero_offset[1]f=f+a.
cur_point_info.pass_city_hero_offset[2]end a.sp_single_hero:setPosition(ccp(e,f))a.sp_single_hero:setAnchorPoint(ccp(0,.5))a.
sp_single_hero:setScaleX(-1.3)a.sp_single_hero:setScaleY(1.3)a.sp_single_hero:setZOrder(50)a.sp_bg2_1:addChild(a.
sp_single_hero)a.tfd_enemy_name:setText(b.name)a.tfd_enemy_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.
init_quality)))end function refreshList(a)a.team_info=g.mainData.passCityData:getTeamInfo()local b={}local c=1 for d,e in
pairs(a.team_info)do b[c]=e c=c+1 end a._listViewAdapter:resetData(b)end function createTabEvent(a)local b={}b.Button_battle=
function()a:fightHanlder()end b.Button_back=function()g.moduleManager.backScene()end b.Button_danmu=function()g.moduleManager
.open(g.panelNameConst.barragePanel)end b.Button_rank=function()g.moduleManager.open(g.panelNameConst.ranklistPanel,{g.
ranklistConst.NORMAL,g.ranklistConst.PASS_CITY})end b.Button_box=function()a:openBox()end b.Button_saodang=function()a:
sweepHanlder()end b.Button_buzhen=function()g.moduleManager.open(g.panelNameConst.passCityFormationPanel)end b.Button_exit=
function()a:_endBattle()end b.Button_supply=function()a:recoverHanlder()end b.Button_free_supply=function()a:
recoverHanlderFree()end b.Panel_touch=function()g.moduleManager.open(g.panelNameConst.passCityFormationPanelEnemy)end return
b end function sweepHanlder(a)local b=require"game.modules.bag.BagConst.BagConsts"if g.mainData.bagData:bagIsFullByBagType(b.
BAG_TREASURE)or g.mainData.bagData:bagIsFullByBagType(b.BAG_AWAKE)or g.mainData.bagData:bagIsFullByBagType(b.BAG_ARM)then g.
alertSuspend:showAlert(lang"qw_34")return end local c=g.mainData.passCityData:isSweepOpen()if not c or g.mainData.
passCityData:isCanSweep()==false then a._proxy:setSkipBattleScene(true)a._proxy:setAutoPassCity(true)a:_setSceneBusy(false)a:
_updateAutoSkipMenuUI()a:_ensureAutoPassCityTimer()a:_stepAutoPassCity()return end a._proxy_sweep:sweep()end function
fightHanlder(a)local b=g.mainData.passCityData:getTodayPassPointNum()local c=g.databaseManager.passCityConfigReader:
getRowById(1)local d=c.city_num_limit if b>=d then a._proxy:setAutoPassCity(false)a._proxy._quickOneStage=false a:
_setSceneBusy(false)a:_updateAutoSkipMenuUI()a._proxy:endBattle()g.alertSuspend:showAlert(lang"qw_23")return end if a.
_showInfoMotionEffectId then AudioEngine.stopEffect(a._showInfoMotionEffectId)a._showInfoMotionEffectId=nil end a._proxy:
autoSelectHeroesForBattle()a:refreshList()a:updateChuZhanHero()a._proxy:fight(a.cur_point_info,g.databaseManager.heroReader:
getInfoById(a.cur_point_info.model_id),a._proxy:getTargetDifficulty())end function createTabSound(a)local b={}b.Button_battle
=g.soundConst.SOUND_TX_UI_FUBEN b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_danmu=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_rank=g.soundConst.SOUND_UI_PAIHANGBANG b.Button_box=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_buzhen=g.soundConst.SOUND_TX_UI_BUZHEN b.Button_exit=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_supply=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_free_supply=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_touch=g.soundConst.SOUND_CHAT_SEND_BTN
b.Button_saodang=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function _endBattle(a)local function b()if a.
_showInfoMotionEffectId then AudioEngine.stopEffect(a._showInfoMotionEffectId)a._showInfoMotionEffectId=nil end a._proxy:
endBattle()end g.alertManager:showAlert(lang"qw_25",b,lang"bag_confirm",nil,lang"bag_cancel",lang"bag_tip")end function
openBox(a)local b=g.mainData.passCityData:getInfoByPointId(a.start_point+6-1)local c=function()end g.moduleManager.open(g.
panelNameConst.passCityBoxRewardPanel,{data=b.box_reward_pre,cb=c})end function getName(a)return g.sceneNameConst.
passCityScene end _B(_M,"_enterBarrageRoom",1581,"_leaveBarrageRoom",520)function backScene(a)super.backScene(a)a:
_setSceneBusy(false)if a._proxy:checkAllDead()==true then a._proxy:setAutoPassCity(false)a._proxy._quickOneStage=false a:
_updateAutoSkipMenuUI()a._proxy:endBattle()return end a:actionUpdate()a:_updateAutoSkipMenuUI()if a._proxy:isAutoPassCity()or
a._proxy._quickOneStage then a:_ensureAutoPassCityTimer()end end function actionUpdate(a)local b=g.mainData.passCityData:
getCurPoint()if g.mainData.passCityData:getState()==PassCityConst.STATE_BOX or b~=a.cur_point then a:updateLayer()a:
refreshList()a:updateChuZhanHero()a:playActions()else a:updateLayer()a:refreshList()a:updateChuZhanHero()end end function
backSweep(a)if a.box_close_arm~=nil then a.box_close_arm:removeFromParentAndCleanup(true)a.box_close_arm=nil end if a.
box_open_arm~=nil then a.box_open_arm:removeFromParentAndCleanup(true)a.box_open_arm=nil end if g.mainData.passCityData:
isMaxLayerToday()==false then a._proxy:endBattle()g.alertSuspend:showAlert(lang"qw_23")return end g.mainData.passCityData:
resetOnteamHeroAfterBattle()a.pl_box:setVisible(false)a:actionUpdate()end function setEnemyVisible(a,b)if a.sp_single_hero~=
nil then a.sp_single_hero:setVisible(b)end a.img_point:setVisible(b)end function recoverHanlder(a)if g.mainData.passCityData:
getIsAllMaxHp()==true then g.alertSuspend:showAlert(lang"qw_26")return end if g.mainData.passCityData:getCurRecoverNum()<=0
then g.alertSuspend:showAlert(lang"shop_buy_tip1")return end local b=g.mainData.passCityData:getCurRecoverNum()local c=g.
mainData.passCityData:getRecoverPrice()local d=function()a._proxy:recover(c)end if a._proxy.isSpendTips then g.moduleManager.
open(g.panelNameConst.passSpendTipsPanel,{gold=c,fun=d})else d()end end function recoverHanlderFree(a)if g.mainData.
passCityData:getIsAllMaxHp()==true then g.alertSuspend:showAlert(lang"qw_26")return end if g.mainData.passCityData:
getCurRecoverNumFree()<=0 then g.alertSuspend:showAlert(lang"shop_buy_tip1")return end a._proxy:recoverFree()end function
recoverUpdate(a)a:refreshList()a:updateLayer()end function playActions(a)local b=g.mainData.passCityData:getState()if b==
PassCityConst.STATE_ON_BATTLE then a:setBgPos(2)for c,d in pairs(a.tb_heros_arm)do if d and not tolua.isnull(d)then d:
setPositionX(0)d:playArmature(g.fightConst.STAND_)end end a:playEnemy()local e=(g.mainData.passCityData:getIsGoThrough()==
true)or(g.databaseManager.passCityReader:getTotalPointsNum()<a.cur_point)a:setEnemyVisible(not e)a:setOtherBtnVisible(not e)a
:playLeft()a:playDialog()elseif b==PassCityConst.STATE_BOX then a:setOtherBtnVisible(false)a:setBgPos(2)a:setEnemyVisible(
false)a:regNodeBox()else a:setOtherBtnVisible(false)end end function playLeft(a)if a.pl_left then a.pl_left:stopAllActions()
end end function setOtherBtnVisible(a,b)a.pl_left:setVisible(b)a.pl_fc:setVisible(b)a.img_fc_title:setVisible(b)a.pl_enemy:
setVisible(b)a.img_point:setVisible(b)a.btn_buzhen:setVisible(b)a.btn_battle:setVisible(b)a.btn_supply_free:setVisible(b)end
function playDialog(a)if a._proxy and(a._proxy:isSkipBattleScene()or a._proxy:isAutoPassCity()or a._proxy._quickOneStage)then
return end local b=a.cur_point_info and a.cur_point_info.dialog_id if b then enDialogProxy:showDialog(b)end end function
addBg(a)a.bg_path1=g.resPathConst.PublicSource.."big/public_big_passcity_bg1.png"a.bg_path2=g.resPathConst.PublicSource..
"big/public_big_passcity_bg1.png"a.bg_path3=g.resPathConst.PublicSource.."big/public_big_passcity_bg3.jpg"a.bg_path4=g.
resPathConst.PublicSource.."big/public_big_passcity_bg3.jpg"a.bg_path2_1=g.resPathConst.PublicSource..
"big/public_big_passcity_bg2.png"a.sp_bg1=CCSprite:create(a.bg_path1)a.sp_bg2=CCSprite:create(a.bg_path2)a.sp_bg3=CCSprite:
create(a.bg_path3)a.sp_bg4=CCSprite:create(a.bg_path4)a.sp_bg2_1=CCSprite:create(a.bg_path2_1)a.bg_root:addNode(a.sp_bg1)a.
bg_root:addNode(a.sp_bg2)a.bg_root:addNode(a.sp_bg3)a.bg_root:addNode(a.sp_bg4)a.bg_root:addNode(a.sp_bg2_1)a.sp_bg1:
setZOrder(33)a.sp_bg2:setZOrder(33)a.sp_bg3:setZOrder(20)a.sp_bg4:setZOrder(20)a.sp_bg2_1:setZOrder(33)a.sp_bg1:
setAnchorPoint(ccp(0,.5))a.sp_bg2:setAnchorPoint(ccp(0,.5))a.sp_bg3:setAnchorPoint(ccp(0,0))a.sp_bg4:setAnchorPoint(ccp(0,0))
a.sp_bg2_1:setAnchorPoint(ccp(0,.5))a.sp_bg1:setPosition(ccp(0,0))a.sp_bg3:setPosition(ccp(0,0))a.sp_bg2:setPosition(ccp(g.
config.fixSize.width,0))a.sp_bg4:setPosition(ccp(g.config.fixSize.width,0))a.sp_bg2_1:setPosition(ccp(g.config.fixSize.width,
0))local b=g.config.fixSize.width if g.layerManager.is_need_selfAdaptation_bg then local c=g.config.designSize b=c.width*g.
layerManager.selfAdaptation_scaleX end a.sp_bg1:setTextureRect(CCRect(0,a.sp_bg1:getContentSize().height-768,b,768))a.sp_bg2:
setTextureRect(CCRect(0,a.sp_bg2:getContentSize().height-768,b,768))a.sp_bg3:setTextureRect(CCRect(0,a.sp_bg3:getContentSize(
).height-768,b,768))a.sp_bg4:setTextureRect(CCRect(0,a.sp_bg4:getContentSize().height-768,b,768))a.sp_bg2_1:setTextureRect(
CCRect(a.sp_bg2_1:getContentSize().width-b,0,b,768))a.fire_arm2=CCNode:create()a.fire_arm2:setPosition(ccp(g.config.fixSize.
width/2*3,0))a.bg_root:addNode(a.fire_arm2,60)a.fire_arm1=CCNode:create()a.fire_arm1:setPosition(ccp(g.config.fixSize.width/2
,0))a.bg_root:addNode(a.fire_arm1,60)end local_tb={427,306,313,195,194,193}function playBgRun(a,b)a:setBgPos(2)for c,d in
pairs(a.tb_heros_arm)do if d and not tolua.isnull(d)then d:setPositionX(0)d:playArmature(g.fightConst.STAND_)end end if b
then b()end end function playRunPassCity(a,b)a:setBgPos(2)a:playEnemy()a:setEnemyVisible(true)for c,d in pairs(a.tb_heros_arm
)do if d and not tolua.isnull(d)then d:setPositionX(0)d:playArmature(g.fightConst.STAND_)end end if b then b()end end
function setBgPos(a,b)if b==1 then a.sp_bg1:setPosition(ccp(0,0))a.fire_arm1:setPosition(ccp(g.config.fixSize.width/2,0))a.
sp_bg2:setPosition(ccp(g.config.fixSize.width,0))a.sp_bg2_1:setPosition(ccp(g.config.fixSize.width,0))a.fire_arm2:
setPosition(ccp(g.config.fixSize.width/2*3,0))a.sp_bg3:setPosition(ccp(0,0))a.sp_bg4:setPosition(ccp(g.config.fixSize.width,0
))else a.sp_bg1:setPosition(ccp(-g.config.fixSize.width,0))a.fire_arm1:setPosition(ccp(-g.config.fixSize.width/2,0))a.sp_bg2:
setPosition(ccp(0,0))a.sp_bg2_1:setPosition(ccp(0,0))a.fire_arm2:setPosition(ccp(g.config.fixSize.width/2,0))a.sp_bg3:
setPosition(ccp(-g.config.fixSize.width,0))a.sp_bg4:setPosition(ccp(0,0))end end function initBlack(a)local b=g.config.
designSize.height local c=g.config.designSize.width local d=0 if g.layerManager.is_need_selfAdaptation_bg then local e=g.
config.designSize c=e.width*g.layerManager.selfAdaptation_scaleX d=(e.width-c)/2 end a.lay_bg_up=CCLayerColor:create(ccc4(0,0
,0,255),c,b)a.lay_bg_up:setPosition(ccp(d,320+b/2))a.lay_bg_up:setAnchorPoint(ccp(0,0))a.lay_bg_up:
ignoreAnchorPointForPosition(false)a.lay_bg_down=CCLayerColor:create(ccc4(0,0,0,255),c,b)a.lay_bg_down:setPosition(ccp(d,320-
b/2))a.lay_bg_down:setAnchorPoint(ccp(0,1))a.lay_bg_down:ignoreAnchorPointForPosition(false)a._panel:addNode(a.lay_bg_up)a.
_panel:addNode(a.lay_bg_down)a.lay_bg_up:setZOrder(200)a.lay_bg_down:setZOrder(200)a.lay_bg_up:setVisible(false)a.lay_bg_down
:setVisible(false)end function playBlack(a,b)if a.lay_bg_up then a.lay_bg_up:setVisible(false)end if a.lay_bg_down then a.
lay_bg_down:setVisible(false)end a:setBgPos(2)a:playEnemy()a:setEnemyVisible(true)if b~=nil then b()end end function
_initAutoSkipMenu(a)if not a._panel or tolua.isnull(a._panel)then return end if a._autoMenuBar and not tolua.isnull(a.
_autoMenuBar)then a:_updateAutoSkipMenuUI()a:_ensureAutoPassCityTimer()return end a._autoBusy=false a._autoBusyTicks=0 a.
_autoBusySince=nil a._proxy._scenePostFightCb=function(b)if not tolua.isnull(a)then a:_onScenePostFight(b)end end local b=
Layout:create()b:setSize(CCSize(920,42))b:setAnchorPoint(ccp(0,0))b:setPosition(ccp(155,502))b:setZOrder(999)b:
setTouchEnabled(false)a._panel:addChild(b)a._autoMenuBar=b local function c(a,c,d,e,f)local h=Layout:create()h:setSize(
CCSize(c,38))h:setBackGroundColorType(LAYOUT_COLOR_SOLID)h:setBackGroundColor(d)h:setBackGroundColorOpacity(230)h:
setPosition(ccp(a,2))h:setZOrder(10)h:setTouchEnabled(true)local i=CCLayerColor:create(ccc4(e.r,e.g,e.b,240),c+4,42)i:
setPosition(ccp(-2,-2))i:setZOrder(-2)h:addNode(i,-2)local j=CCLayerColor:create(ccc4(d.r,d.g,d.b,230),c,38)j:setPosition(
ccp(0,0))j:setZOrder(-1)h:addNode(j,-1)local k=Label:create()k:setFontName("UTM-Cafeta.ttf")k:setFontSize(18)k:setAnchorPoint(ccp(.5,.5))k:setPosition(ccp(c
*.5,19))k:setZOrder(5)pcall(function()g.util.addLabelStroke(k,ccc3(0,0,0))end)h:addChild(k)h:addTouchEventListener(function(a
,b)if b==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)f()end end)b:addChild(h)return{
btn=h,lbl=k,bg=j,border=i}end a._uiBtnAuto=c(0,225,ccc3(22,28,42),ccc3(235,190,60),function()a:_onToggleAutoPassCity()end)a.
_uiBtnDiff=c(235,220,ccc3(28,24,44),ccc3(180,150,240),function()a._proxy:cycleTargetDifficulty()a:_updateAutoSkipMenuUI()end)
a._uiBtnSkip=c(465,235,ccc3(15,65,65),ccc3(80,255,200),function()a._proxy:setSkipBattleScene(not a._proxy:isSkipBattleScene()
)a:_updateAutoSkipMenuUI()end)a._uiBtnQuick=c(710,195,ccc3(95,35,20),ccc3(255,200,60),function()a:_onQuickOneStage()end)a:
_updateAutoSkipMenuUI()a:_ensureAutoPassCityTimer()end function _updateAutoSkipMenuUI(a)if not a._autoMenuBar or tolua.
isnull(a._autoMenuBar)then return end if a._uiBtnAuto and a._uiBtnAuto.lbl and not tolua.isnull(a._uiBtnAuto.lbl)then if a.
_proxy:isAutoPassCity()then a._uiBtnAuto.lbl:setText"[Auto Vượt Ải: BẬT]"a._uiBtnAuto.lbl:setColor(ccc3(80,255,80))a.
_uiBtnAuto.bg:setColor(ccc3(15,75,25))a._uiBtnAuto.border:setColor(ccc3(80,255,80))else a._uiBtnAuto.lbl:setText
"[Auto Vượt Ải: TẮT]"a._uiBtnAuto.lbl:setColor(ccc3(255,225,60))a._uiBtnAuto.bg:setColor(ccc3(22,28,42))a._uiBtnAuto.
border:setColor(ccc3(235,190,60))end end if a._uiBtnDiff and a._uiBtnDiff.lbl and not tolua.isnull(a._uiBtnDiff.lbl)then
local b=a._proxy:getTargetDifficulty()if b==3 then a._uiBtnDiff.lbl:setText"[Độ Khó: Khó 3★]"a._uiBtnDiff.lbl:
setColor(ccc3(255,175,60))elseif b==2 then a._uiBtnDiff.lbl:setText"[Độ Khó: Thường 2★]"a._uiBtnDiff.lbl:setColor(
ccc3(100,215,255))else a._uiBtnDiff.lbl:setText"[Độ Khó: Dễ 1★]"a._uiBtnDiff.lbl:setColor(ccc3(140,255,140))end end
if a._uiBtnSkip and a._uiBtnSkip.lbl and not tolua.isnull(a._uiBtnSkip.lbl)then if a._proxy:isSkipBattleScene()then a.
_uiBtnSkip.lbl:setText"[Skip Cảnh Đánh: BẬT]"a._uiBtnSkip.lbl:setColor(ccc3(80,255,200))a._uiBtnSkip.bg:setColor(ccc3(
15,65,65))a._uiBtnSkip.border:setColor(ccc3(80,255,200))else a._uiBtnSkip.lbl:setText"[Skip Cảnh Đánh: TẮT]"a.
_uiBtnSkip.lbl:setColor(ccc3(210,210,210))a._uiBtnSkip.bg:setColor(ccc3(22,28,42))a._uiBtnSkip.border:setColor(ccc3(140,140,
155))end end if a._uiBtnQuick and a._uiBtnQuick.lbl and not tolua.isnull(a._uiBtnQuick.lbl)then a._uiBtnQuick.lbl:setText
"[Qua Nhanh 1 Ải]"a._uiBtnQuick.lbl:setColor(ccc3(255,235,90))end end function _setSceneBusy(a,b)local c=(b==true)a.
_autoBusy=c if c then a._autoBusyTicks=0 a._autoBusySince=os.clock()else a._autoBusyTicks=0 a._autoBusySince=nil a.
_openingBoxBusy=false if a._proxy then a._proxy:_setBusyState(false)end end end function _isAnyAutoBusy(a)return(a._autoBusy
==true)or(a._openingBoxBusy==true)or(a._proxy~=nil and(a._proxy._autoFightBusy==true or a._proxy._autoBusy==true))end
function _stopAutoPassCityTimer(a)if a._autoPassTimerId then g.timerManager:removeTimer(a._autoPassTimerId)a._autoPassTimerId
=nil end end function _ensureAutoPassCityTimer(a)if a._autoPassTimerId then return end local b=function()if tolua.isnull(a)
then a:_stopAutoPassCityTimer()return end if not(a._proxy and(a._proxy:isAutoPassCity()or a._proxy._quickOneStage))then a.
_autoBusyTicks=0 a._autoBusySince=nil return end if a:_isAnyAutoBusy()then a._autoBusyTicks=(a._autoBusyTicks or 0)+1 local b
=a._autoBusySince or(a._proxy and a._proxy._autoBusySince)local c=b and(os.clock()-b)or 0 if a._autoBusyTicks>8 or c>1.0 then
a:_setSceneBusy(false)else return end end a:_stepAutoPassCity()end a._autoPassTimerId=g.timerManager:addTimer(.12,b,nil,0,a,
nil)end function _scheduleAutoPassStep(a,b)a:_ensureAutoPassCityTimer()end function _onToggleAutoPassCity(a)local b=not a.
_proxy:isAutoPassCity()a._proxy:setAutoPassCity(b)a._proxy._quickOneStage=false a:_setSceneBusy(false)a:
_updateAutoSkipMenuUI()if b then a:_ensureAutoPassCityTimer()a:_stepAutoPassCity()end end function _onQuickOneStage(a)if a:
_isAnyAutoBusy()then return end a._proxy._quickOneStage=true a._proxy:setSkipBattleScene(true)a:_updateAutoSkipMenuUI()a:
_ensureAutoPassCityTimer()a:_stepAutoPassCity()end function _onScenePostFight(a,b)a:_setSceneBusy(false)a:
_updateAutoSkipMenuUI()a:actionUpdate()if not b then a._proxy:setAutoPassCity(false)a._proxy._quickOneStage=false a:
_updateAutoSkipMenuUI()return end local c=g.mainData.passCityData:getState()if a._proxy._quickOneStage then if c==
PassCityConst.STATE_BOX or(a.cur_point_info and a.cur_point_info.is_box==1 and c~=PassCityConst.STATE_ON_BATTLE)then a:
_ensureAutoPassCityTimer()else a._proxy._quickOneStage=false a:_updateAutoSkipMenuUI()end return end if a._proxy:
isAutoPassCity()then a:_ensureAutoPassCityTimer()end end function openStageBox(a,b)if a._openingBoxBusy then return end a.
_openingBoxBusy=true a:_setSceneBusy(true)a._openingBoxBusy=true if a.pl_box and not tolua.isnull(a.pl_box)then a.pl_box:
setTouchEnabled(false)end local c=g.netConst.CS_PASSCITY_OPEN_BOX or g.netConst.CS_PASSCITY_BOX or"passcity.openBox"local d=(
b or a._proxy:isAutoPassCity()or a._proxy._quickOneStage or a._proxy:isSkipBattleScene())and true or false g.network:sendMsg(
c,function(c)g.loadingManager:hideDataLoading()a:_setSceneBusy(false)if tolua.isnull(a)then return end if a.box_close_arm~=
nil then if not tolua.isnull(a.box_close_arm)then a.box_close_arm:removeFromParentAndCleanup(true)end a.box_close_arm=nil end
if a.box_open_arm~=nil then if not tolua.isnull(a.box_open_arm)then a.box_open_arm:removeFromParentAndCleanup(true)end a.
box_open_arm=nil end AudioEngine.playEffectByID(g.soundConst.SOUND_PASSCITY_OPEN_BOX)local d={}if type(c)=="table"and c.drop
then local e,f,h,i=g.util:parseDrops(c.drop)if f then g.rewardManager:addRewardsByFixTb(f,false)end d=g.util:
parseDropsToTable(c.drop)or{}end local j=function()if tolua.isnull(a)then return end a._proxy:receiveBoxSuc()if a.pl_box and
not tolua.isnull(a.pl_box)then a.pl_box:setVisible(false)end if g.mainData.passCityData:getIsGoThrough()~=true then a:
updateLayer()a:refreshList()a:updateChuZhanHero()a:playActions()end if a._proxy._quickOneStage then a._proxy._quickOneStage=
false a:_updateAutoSkipMenuUI()elseif a._proxy:isAutoPassCity()then a:_ensureAutoPassCityTimer()end end if b or a._proxy:
isAutoPassCity()or a._proxy._quickOneStage or a._proxy:isSkipBattleScene()then if#d>0 and g.rewardListInfoManager then pcall(
function()g.rewardListInfoManager:showInfo(d)end)end j()else g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{
items=d,closeCb=j})end end,{},d)end function _stepAutoPassCity(a)if tolua.isnull(a)then return end if not(a._proxy:
isAutoPassCity()or a._proxy._quickOneStage)then a:_updateAutoSkipMenuUI()return end if a:_isAnyAutoBusy()then return end a:
resetData()local b=g.mainData.passCityData local c=g.databaseManager.passCityReader:getTotalPointsNum()if b:getIsGoThrough()
==true or c<(a.cur_point or 1)then a._proxy:setAutoPassCity(false)a._proxy._quickOneStage=false a:_setSceneBusy(false)a:
_updateAutoSkipMenuUI()a._proxy:endBattle()return end if b:isMaxLayerToday()==false then a._proxy:setAutoPassCity(false)a.
_proxy._quickOneStage=false a:_setSceneBusy(false)a:_updateAutoSkipMenuUI()a._proxy:endBattle()g.alertSuspend:showAlert(lang
"qw_23")return end if a._proxy:checkAllDead()==true or b:getCurLeaveHeroNum()<=0 then a._proxy:setAutoPassCity(false)a._proxy
._quickOneStage=false a:_setSceneBusy(false)a:_updateAutoSkipMenuUI()a._proxy:endBattle()return end local d=b:getState()if d
==PassCityConst.STATE_PREPARE and a._proxy:getChallengeNum()<=0 then a._proxy:setAutoPassCity(false)a._proxy._quickOneStage=
false a:_setSceneBusy(false)a:_updateAutoSkipMenuUI()return end if d==PassCityConst.STATE_BOX or(d==2 and a.cur_point_info
and a.cur_point_info.is_box==1)then a:openStageBox(true)return end a:resetData()a._proxy:autoSelectHeroesForBattle()a:
refreshList()a:updateChuZhanHero()local e=b.getAliveChosenHeroIds and b:getAliveChosenHeroIds()or b:getChooseHeroIds()if not
e or#e<1 then a._proxy:setAutoPassCity(false)a._proxy._quickOneStage=false a:_setSceneBusy(false)a:_updateAutoSkipMenuUI()
return end a:_setSceneBusy(true)local f=a.cur_point_info and a.cur_point_info.model_id and g.databaseManager.heroReader:
getInfoById(a.cur_point_info.model_id)local h=a._proxy:fight(a.cur_point_info,f,a._proxy:getTargetDifficulty())if not h then
a:_setSceneBusy(false)a._proxy:setAutoPassCity(false)a._proxy._quickOneStage=false a:_updateAutoSkipMenuUI()end end if not
_patchedRecheck4PassCityBgV1 then _patchedRecheck4PassCityBgV1=true local b=addBg function addBg(a)if b then b(a)end if a.
bg_root and not tolua.isnull(a.bg_root)then if not a.fire_arm2 or tolua.isnull(a.fire_arm2)then a.fire_arm2=g.uiEffectUtil:
playArmature("changjingTX_GGZJ_zhandou",nil,ccp(g.config.fixSize.width/2*3,0),10,a.bg_root,60)end if not a.fire_arm1 or tolua
.isnull(a.fire_arm1)then a.fire_arm1=g.uiEffectUtil:playArmature("changjingTX_GGZJ_zhandou2",nil,ccp(g.config.fixSize.width/2
,0),10,a.bg_root,60)end end end end end end,true)_R("game/modules/passCity/elite/PassCityEliteHeroCell",function(...)module(
...,_SU"BaseListViewCell",_PS)_B(_M,"ctor",7615,"createTabEvent",2663,"createTabSound",1996,"setData",3635)function
setStatus(a)if not a._data then return end local b=g.databaseManager.heroReader:getRowById(a._data.hero_id).name a.lb_name:
setText(b)a.lb_name:setColor(ccc3(0xfe,0xe5,0xb7))a:addItemIcon(a._data.hero_id)g.util:shader(a.img_icon,0,true)a.img_lock:
setVisible(false)if not g.mainData.passCityData:isPassPoint(a._data.pre_id)then a.img_lock:setVisible(true)a.lb_lock:setText(
string.format(lang("translate_2532"),a._data.pre_id))a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))g.util:shader(a.img_icon,1,true)
return end if not g.mainData.passCityData:getPassByPreEliteId(a._data.pre_elite_id)then local c=g.mainData.passCityData:
getPreHeroIdById(a._data.id)if c then local d=g.databaseManager.heroReader:getRowById(c).name a.img_lock:setVisible(true)a.
lb_lock:setText(string.format(lang("dota_tip_1"),d))a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))g.util:shader(a.img_icon,1,true)
return end end end _B(_M,"addItemIcon",6025)function setSelected(a)a.img_choose:setVisible(true)sendNotification(g.noteConst.
NOTE_PASS_CITY_ELITE_SELECTED,a._data)end _B(_M,"cancelSelected",611,"dispose",224)end)_R(
"game/modules/passCity/elite/PassCityElitePanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=
require"ui.ListViewWithBaseCellAdapter"PassCityEliteHeroCell=_RM"passCity.elite.PassCityEliteHeroCell"PassCityEliteRewardCell
=_RM"passCity.elite.PassCityEliteRewardCell"PassCityProxy=_RM"passCity.PassCityProxy"function ctor(a,b,c)super.ctor(a,b,c)a.
proxy=PassCityProxy:ins()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end _B(_M,"dataReady",2353)function
addNoter(a)if not hasNotification(g.noteConst.NOTE_PASS_CITY_ELITE_SELECTED,a)then regNotification(g.noteConst.
NOTE_PASS_CITY_ELITE_SELECTED,a.onSelected,a)end if not hasNotification(g.noteConst.NOTE_PASS_CITY_ELITE_ATTACK_TIMES_CHG,a)
then regNotification(g.noteConst.NOTE_PASS_CITY_ELITE_ATTACK_TIMES_CHG,a.setAttackTimes,a)end end function removeNoter(a)if
hasNotification(g.noteConst.NOTE_PASS_CITY_ELITE_SELECTED,a)then removeNotification(g.noteConst.NOTE_PASS_CITY_ELITE_SELECTED
,a)end if hasNotification(g.noteConst.NOTE_PASS_CITY_ELITE_ATTACK_TIMES_CHG,a)then removeNotification(g.noteConst.
NOTE_PASS_CITY_ELITE_ATTACK_TIMES_CHG,a)end end function _initLayout(a)a.panel=g.baseJsonUI:new"UI_pass_city_elite"a.lb_title
=a.panel:getUIByName"Label_title"a.lb_name=a.panel:getUIByName"Label_name"a.lb_word1=a.panel:getUIByName"Label_word1"a.
lb_word2=a.panel:getUIByName"Label_word2"a.lb_word3=a.panel:getUIByName"Label_word3"a.lb_condition=a.panel:getUIByName
"Label_reward1"a.lb_times=a.panel:getUIByName"Label_leftTimes"a.bt_addition=a.panel:getUIByName"Button_plus"a.listview_reward
=a.panel:getUIByName"ListView_reward2"a.bt_battle=a.panel:getUIByName"Button_battle"a.pn_sweep=a.panel:getUIByName
"Panel_sweep"a.bt_battle2=a.panel:getUIByName"Button_battle2"a.bt_sweep=a.panel:getUIByName"Button_sweep"a.listview=a.panel:
getUIByName"ListView_3"a.img_down=a.panel:getUIByName"Image_down"a.img_up=a.panel:getUIByName"Image_up"a.panel_locatin=a.
panel:getUIByName"Panel_locatin"a.bt_battle:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.bt_battle2:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a.bt_sweep:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(a.lb_title,ccc3(
0x2d,0x1a,0x08))g.util.addLabelStroke(a.lb_word1,ccc3(0x2d,0x1a,0x08))g.util.addLabelStroke(a.lb_word2,ccc3(0x2d,0x1a,0x08))g
.util.addLabelStroke(a.lb_word3,ccc3(0x2d,0x1a,0x08))g.util.addLabelStroke(a.lb_condition,ccc3(0x2d,0x1a,0x08))g.util.
addLabelStroke(a.lb_times,ccc3(0x2d,0x1a,0x08))a:addWidget(a.panel)a:setOutSideClose(true)a.panel:addEvent(a:createTabEvent()
)a.panel:addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local b={}b.Button_plus=function()a:buyTimes(
)end b.Button_battle=function()a:battle()end b.Button_battle2=function()a:battle()end b.Button_sweep=function()if a.proxy:
getEliteAttackTimes()+a.proxy:getPassCityEliteCanBuyTimes()>0 then g.moduleManager.open(g.panelNameConst.
passCityEliteSweepChooseNumPanel,a.proxy:getEliteDbData()[a.selected_id])else g.alertSuspend:showAlert(lang"translate_1189")
end end return b end function createTabSound(a)local b={}b.Button_battle=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN b.
Button_battle2=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN b.Button_sweep=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_plus=g.
soundConst.SOUND_BAG_OPEN_GRID_BTN return b end function _init(a)a._listViewHeroAdapter=ListViewWithBaseCellAdapter:new()a.
_listViewHeroAdapter:regUI(a.listview,PassCityEliteHeroCell,150,0,0,135,0)a._listViewHeroAdapter:regScorllViewEventCb(a.
heroCellArrow,a)a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()a._listViewRewardAdapter:regUI(a.listview_reward,
PassCityEliteRewardCell,70,0,0,70,0)end function _update(a)a:setAttackTimes()a._listViewHeroAdapter:resetData(a.proxy:
getEliteDbData())a:selectedCurrent()end _B(_M,"fixedTimeRefreshView",177)function selectedCurrent(a)a._listViewHeroAdapter:
selectedIndex(g.mainData.passCityData:getCurrentLayer())end function onSelected(a,b)local c=b.data a:battleButtonStatus(c)if
a.selected_id and a.selected_id==c.id then return end a.selected_id=c.id a.lb_name:setText(a.proxy:getHeroNameByHeroId(c.
hero_id))a:setHeroBg(c.hero_id,c.spine_offset_id)a:removeHeroSound()a:playHeroSound(c.hero_id)a._listViewRewardAdapter:
resetData(c.reward)a.lb_condition:setText(a.proxy:getConditionStrByDbData(c))end function getDefaultSound(a,b)local c=g.
databaseManager.heroReader:getRowById(b)local d=c.default_sound local e=#d if e>0 then local f=math.random(1,e)return d[f]end
return nil end function playHeroSound(a,b)local c=a:getDefaultSound(b)if c then a.soundId=AudioEngine.playEffectByID(c)end
end _B(_M,"removeHeroSound",2256)function setHeroBg(a,b,c)if a._curHeroBgId==b and a.heroArmature and not tolua.isnull(a.
heroArmature)then return end a._curHeroBgId=b if a.heroArmature==nil then local d=g.databaseManager.heroReader:getRowById(b)
if c then a.heroArmature=g.spineSpriteManager:getLihuiOffsetSprite(c)a.panel_locatin:addChild(a.heroArmature)else local e={
type=g.modelConst.MT_NPC,motion_id=d.motion_id,npcData={},is_scale=d.is_scale}a.heroArmature=g.actionDisplayManager:
getActionSprite(e)a.panel_locatin:addNode(a.heroArmature)a.heroArmature:setScale(1.5)end else a.heroArmature:dispose()a.
heroArmature:removeFromParentAndCleanup(true)a.heroArmature=nil a:setHeroBg(b,c)end end function setAttackTimes(a)a.lb_times:
setText(g.mainData.passCityData:getEliteAttackTimes())g.mainData.passCityData:resetRedPoint()end function battleButtonStatus(
a,b)if(not g.mainData.passCityData:isPassPoint(b.pre_id))or(not g.mainData.passCityData:getPassByPreEliteId(b.pre_elite_id))
then a.pn_sweep:setVisible(false)a.bt_battle:setVisible(true)a.bt_battle:setTouchEnabled(false)g.util:shader(a.bt_battle,1,
false)return end if g.mainData.passCityData:getPassByEliteId(b.pre_elite_id)then a.pn_sweep:setVisible(true)a.bt_battle:
setVisible(false)else a.pn_sweep:setVisible(false)a.bt_battle:setVisible(true)a.bt_battle:setTouchEnabled(true)g.util:shader(
a.bt_battle,0,false)end end _B(_M,"heroCellArrow",5556)function battle(a)if g.mainData.passCityData:getEliteAttackTimes()>0
then a:removeHeroSound()a.proxy:eliteAttack(a.selected_id)else g.alertSuspend:showAlert(lang
"dota_strongh_cell_no_attack_times")end end function buyTimes(a)local b=a.proxy:getPassCityEliteCanBuyTimes()if b>0 then g.
moduleManager.open(g.panelNameConst.passCityEliteQuickBuyPanel,b)else if g.mainData.userdata.vip==g.databaseManager.vipReader
:getMaxVipLevel()then g.alertSuspend:showAlert(lang"dota_tip_4")return end local c=function()g.moduleManager.open(g.
panelNameConst.vipPanel)end local d={cancelCb=nil,sureCb=c,tip1=lang"dota_buy_attack_tip4",tip2=string.format(lang
"dota_buy_vip"),cancelBtnText=lang"dota_buy_vip_think",sureBtnText=lang"dota_buy_vip_recharge"}g.moduleManager.open(g.
panelNameConst.vipNotEnoughPanel,d)end end _B(_M,"backPanel",1006)function dispose(a)super.dispose(a)a:removeNoter()a:
removeHeroSound()a.panel=nil a._listViewHeroAdapter:dispose()a._listViewRewardAdapter:dispose()a.proxy=nil if a.heroArmature
then a.heroArmature:dispose()a.heroArmature:removeFromParentAndCleanup(true)a.heroArmature=nil end end function getName(a)
return g.panelNameConst.passCityElitePanel end end)_R("game/modules/passCity/elite/PassCityEliteQuickBuyPanel",function(...
)module(...,_SU"BasePanel",_PS)PageNavigator=_RU"PageNavigatorUI"PassCityProxy=_RM("passCity.PassCityProxy"):ins()_B(_M,
"ctor",3263,"init",4330,"initPanel",8159,"initPanelData",2467)function setBuyNum(a,b)a.numLab:setText(b)a.tmpData.addNum=b a.
tmpData.cost=PassCityProxy:getPassCityEliteCurrentBuyPrice(b)a.costLab:setText(a.tmpData.cost)if a.tmpData.cost>g.mainData.
userdata.gold then a.costLab:setColor(ccc3(0xfe,0x1a,0x0e))else a.costLab:setColor(ccc3(0xff,0xff,0xff))end end function
createTabEvent(a)local b={}b["Button_buy"]=function()if a.tmpData.cost>g.mainData.userdata.gold then local b={cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,tip1=lang("world_team_23"),tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),sureBtnText=lang("ui_1880")}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)else
PassCityProxy:buyPassCityEliteTimes(a.tmpData.addNum,a.tmpData.cost)end end b["Button_cancel"]=function()a:close()end b[
"Button_add10"]=function()a:addTen()end b["Button_reduce10"]=function()a:reduceTen()end return b end _B(_M,"createTabSound",
5112,"addTen",3436,"reduceTen",3437)function getName(a)return g.panelNameConst.passCityEliteQuickBuyPanel end _B(_M,"clear",
221)end)_A("game/modules/passCity/elite/PassCityEliteRewardCell","game/modules/discover/elite/DiscoverEliteRewardCell")_R(
"game/modules/passCity/elite/PassCityEliteSweepChooseNumPanel",function(...)module(...,_SU"baseSweep.BaseSweepChooseNumPanel"
,_PS)PageNavigator=_RU"PageNavigatorUI"PassCityProxy=_RM("passCity.PassCityProxy"):ins()function initData(a,b)a.initData=b a.
tmpData={}a.isIgnoreGold=g.mainData.configData:getConfig("passCityEliteSweepGoldIgnore")a.restNum=PassCityProxy:
getEliteAttackTimes()end _B(_M,"addNoter",2,"removeNoter",2,"getJsonName",29,"initExtendUI",5023,"initPanel",3185)function
initPanelData(a)local b=PassCityProxy:getPassCityEliteCanBuyTimes()+a.restNum a.pageNavigator:regPageInfo(b,1)a:setChooseNum(
1)end function setChooseNum(a,b)a.numLab:setText(b)a.allNum=b local c=0 if b>a.restNum then c=b-a.restNum end a.tmpData.cost=
PassCityProxy:getPassCityEliteCurrentBuyPrice(c)a.costLab:setText(a.tmpData.cost)if c>0 then a.numLab:setColor(ccc3(0xfe,0x1a
,0x0e))else a.numLab:setColor(ccc3(0xff,0xff,0xff))end end _B(_M,"createTabEvent",3089,"createTabSound",1910,"checkHandler",
2075)function confirmHandler(a)if a.tmpData.cost>g.mainData.userdata.gold then local b={cancelCb=nil,sureCb=function()g.
moduleManager.open(g.panelNameConst.vipPanel)end,tip1=lang("world_team_23"),tip2=lang("translate_930"),cancelBtnText=lang(
"ui_560"),sureBtnText=lang("ui_1880")}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)else local c=0 if a.allNum>a.
restNum then c=a.allNum-a.restNum end if not a.isIgnoreGold and c>0 then local d=function()PassCityProxy:
buyAndSweepPassCityElite(a.initData,a.allNum,c,a.tmpData.cost)end local e={sureCb=d,tip1=string.format(lang("translate_1193")
,a.tmpData.cost),spendNum=a.tmpData.cost}g.moduleManager.open(g.panelNameConst.spendGoldPanel,e)else PassCityProxy:
buyAndSweepPassCityElite(a.initData,a.allNum,c,a.tmpData.cost)end end end function getName(a)return g.panelNameConst.
passCityEliteSweepChooseNumPanel end function clear(a)g.mainData.configData:setConfig("passCityEliteSweepGoldIgnore",a.
isIgnoreGold)a:removeNoter()super.clear(a)end end)_R("game/modules/passCity/elite/PassCityEliteSweepPanel",function(...
)module(...,_SU"baseSweep.BaseSweepPanel",_PS)PassCityProxy=_RM("passCity.PassCityProxy"):ins()function initData(a)a.proxy=
PassCityProxy:ins()a.mainData={}a.dataLen=0 a._isComplete=false end _B(_M,"initConst",3937)function addNoter(a
)regNotification(g.noteConst.NOTE_PASS_CITY_ELITE_SWEEP_STATE,a.onSweepStateChg,a)end function removeNoter(a
)removeNotification(g.noteConst.NOTE_PASS_CITY_ELITE_SWEEP_STATE,a)end _B(_M,"initExtendUI",2,"getJsonName",28,
"onSweepStateChg",7559,"clear",4054)function getName(a)return g.panelNameConst.passCityEliteSweepPanel end end)_R(
"game/modules/passCity/passCityFormation/PassCityFormationPanel",function(...)module(...,_SU"BasePanel",_PS)
PassCityFormationProxy=_RM"passCity.passCityFormation.PassCityFormationProxy"PassCityFormationWorktop=_RM
"passCity.passCityFormation.worktop.PassCityFormationWorktop"function ctor(a,b,c)super.ctor(a,b)a._proxy=
PassCityFormationProxy:ins()a._proxy:checkDataAvialable(function()a:_initLayout()a:_resetData()a:setOutSideClose(true)a.
_layout:getUIByName("Panel_1"):setTouchEnabled(false)end)end function _resetData(a)a._formationWorktop:refreshLayout(a._proxy
:getOnBattleHeroList())end function _initLayout(a)a._layout=g.baseJsonUI:new("UI_pass_city_lineUp2")a:addWidget(a._layout)a.
_maxHeroNumLbl=a._layout:getUIByName("Label_battleNum")local b=g.mainData.passCityData:getCurPointInfo()a._maxHeroNumLbl:
setText(string.format(lang("qw_10"),b.battle_num))a._formationWorktop=PassCityFormationWorktop:new()a._formationWorktop:
regUIAndInterface(a._layout,function(b,c)a._proxy:updatePosList(b,c)a._formationWorktop:updateAttackSep(a._proxy:
getOnBattleHeroList())end,function(a)return g.mainData.passCityData:getHeroInfoByHid(a)end)end _B(_M,"clear",2112)function
close(a)a._proxy:changeFormation(function()super.close(a)end)end function getName(a)return g.panelNameConst.
passCityFormationPanel end end)_R("game/modules/passCity/passCityFormation/PassCityFormationProxy",function(...)module(...,
_SC"BaseProxy",_PS)PassCityConst=_RC"PassCityConst"_B(_M,"ins",951,"ctor",223)function initReadyData(a)a._readyList={}for b,c
in pairs(g.mainData.formationData.list)do a._readyList[b]=c end end function checkFormationData(a,b)g.network:sendMsg(g.
netConst.CS_FORMATION_GET,function(c,d)a:_formationDataCb(c,b)end,{})end function _formationDataCb(a,b,c)g.mainData.
formationData:parseData(b)if c then c()end end function getOnBattleHeroList(a)local b=g.mainData.passCityData:
getChooseHeroIds()local c={}for d,e in ipairs(b)do for f,h in pairs(a:getFormationList())do if h==e then c[f]=h break end end
end return c end function getReadyHeroHeadList(a)local b={}for c,d in ipairs(a:getReadyHeroSortList())do b[c]=g.mainData.
herosData:getHeroInfo(d)end return b end function getReadyHeroSortList(a)local b={}for c,d in pairs(g.mainData.
heroFormationData.position)do b[#b+1]=d end return b end function getFormationList(a)if g.mainData.passCityData.state~=
PassCityConst.STATE_PREPARE then return g.mainData.passCityData:getFormationPosMap()else return a._readyList end return a.
_readyList end function updatePosList(a,b,c)local d=a:getFormationList()if d[b]==c then return end print(b,c)local e=nil for
f,g in pairs(d)do if g==c then e=f break end end if e~=nil then d[e]=d[b]d[b]=c end end function _getNewFormation(a)local b={
3,6,9,2,5,8}local c={}local d=a:getFormationList()for e,f in ipairs(b)do local g=d[f]if g then c[f]=g end end local h={}for i
,j in pairs(c)do h[j]=i end return h end function changeFormation(a,b)local c=a:_getNewFormation()if g.mainData.passCityData.
state~=PassCityConst.STATE_ON_BATTLE then return end g.network:sendMsg(g.netConst.CS_PASSCITY_CHANGE_POSITION,function(c)a:
_changeFormationCb(c,b)end,{c})end function _changeFormationCb(a,b,c)if b=="ok"and c then c()end end function gotoBattle(a)
local b=a:_getNewFormation()local c=a:getReadyHeroSortList()if g.mainData.passCityData.state==PassCityConst.STATE_ON_BATTLE
then return end g.network:sendMsg(g.netConst.CS_PASSCITY_GOTO_BATTLE,function(d)a:_gotoBattleCb(d,b,c)end,{b,c})end function
_gotoBattleCb(a,b,c,d)g.mainData.passCityData:gotoBattle(b,c,d)g.moduleManager.open(g.sceneNameConst.passCityScene,nil,true)g
.moduleManager.close(g.panelNameConst.passCityReadyPanel)g.moduleManager.close(g.panelNameConst.passCityFormationReadyPanel)
end function essentialData(a)return{g.mainData.formationData,g.mainData.herosData,g.mainData.passCityData}end end)_R(
"game/modules/passCity/passCityFormation/PassCityFormationReadyHeroHeadItem",function(...)module(...,_SU"BaseListViewCell",
_PS)BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"_B(_M,"ctor",2331)function setData(a,b,c)super.setData(a,b,c)a.hero_info=b a:
_createIcon({g.priceTypeConst.HERO,b.htid,0})local d=b:getQuality()a._nameLbl:setText(b:getNameWitheEvolveLevel())a._nameLbl:
setColor(ccc3(g.qualityColourConst.getColourByQualityId(d)))end function _createIcon(a,b)Logger.showInfo(
"_createIcon--data---%s",b)if a._icon==nil then if g.mainData.userdata.utid==b[2]then a._icon=g.userHeadManager:getUserHead(g
.pid,nil,100,100,g.mainData.userdata.utid,nil,a.hero_info:getQuality(),g.mainData.userdata.dress_id)a._icon:setAnchorPoint(
ccp(0,0))a._iconPanel:addNode(a._icon)else a._icon=BaseHeroIcon:new()a._icon:setHeroInfo(a.hero_info,100)a._iconPanel:
addChild(a._icon)end else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:_createIcon(b)end end function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_pass_city_lineUp_item")a._nameLbl=a._layout:getUIByName("Label_name")a._iconPanel=a._layout:
getUIByName("Panel_icon")a:addChild(a._layout)end _B(_M,"dispose",224)end)_R(
"game/modules/passCity/passCityFormation/PassCityFormationReadyPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"PassCityFormationReadyHeroHeadItem=_RM
"passCity.passCityFormation.PassCityFormationReadyHeroHeadItem"PassCityFormationProxy=_RM
"passCity.passCityFormation.PassCityFormationProxy"PassCityFormationWorktop=_RM
"passCity.passCityFormation.worktop.PassCityFormationWorktop"chongwupaibingTX_chuzheng="common/chongwupaibingTX_chuzheng"
function ctor(a,b,c)super.ctor(a,b)a._proxy=PassCityFormationProxy:ins()g.assetManager:loadRes(chongwupaibingTX_chuzheng)a.
_proxy:checkDataAvialable(function()a._proxy:checkFormationData(function()a._proxy:initReadyData()a:_initLayout()a:
_resetData()a:setBlackBg()end)end)end function _resetData(a)a._heroHeadListView:resetData(a._proxy:getReadyHeroHeadList())a.
_formationWorktop:refreshLayout(a._proxy:getFormationList())end function _initLayout(a)a._layout=g.baseJsonUI:new(
"UI_pass_city_lineUp")a:addWidget(a._layout)a._layout:addEvent(a:_createEvents())a._layout:addTouchBeginSoundMap(a:
createTabSound())a._heroHeadListView=ListViewWithBaseCellAdapter:new()a._heroHeadListView:regUI(a._layout:getUIByName(
"ListView_icon"),PassCityFormationReadyHeroHeadItem,125,5)a._formationWorktop=PassCityFormationWorktop:new()a.
_formationWorktop:regUIAndInterface(a._layout,function(b,c)a._proxy:updatePosList(b,c)a._formationWorktop:updateAttackSep(a.
_proxy:getFormationList())end,function(a)return g.mainData.herosData:getHeroInfo(a)end)local b=a._layout:getUIByName(
"Button_go")local c="chongwupaibingTX_chuzheng"g.uiEffectUtil:playArmature(c,c,ccp(b:getPosition()),1,b:getParent())b:
setOpacity(0)end function _createEvents(a)local b={}b["Button_back"]=function()a:close()end b["Button_go"]=function()a:
_gotoBattle()end return b end function createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b[
"Button_go"]=g.soundConst.SOUND_TX_UI_FUBEN return b end function _gotoBattle(a)a._proxy:gotoBattle()end function clear(a)if
a._heroHeadListView then a._heroHeadListView:dispose()a._heroHeadListView=nil end if a._formationWorktop then a.
_formationWorktop:dispose()a._formationWorktop=nil end g.assetManager:removeRes(chongwupaibingTX_chuzheng)end function
getName(a)return g.panelNameConst.passCityFormationReadyPanel end end)_R(
"game/modules/passCity/passCityFormation/enemy/PassCityFormationPanelEnemy",function(...)module(...,_SU"BasePanel",_PS)
PassCityFormationWorktop=_RM"passCity.passCityFormation.enemy.worktop.PassCityFormationWorktopEnemy"function ctor(a,b,c)super
.ctor(a,b)a.team_id=g.mainData.passCityData:getCurPointStrongInfo().team_id[1][2]a:_initLayout()a:_resetData()a:
setOutSideClose(true)a._layout:getUIByName("Panel_1"):setTouchEnabled(false)end function _resetData(a)a._formationWorktop:
refreshLayout(g.mainData.passCityData:getCurPointStrongInfo())end function _initLayout(a)a._layout=g.baseJsonUI:new(
"UI_pass_city_lineUp_enemy")a:addWidget(a._layout)a._layout:getUIByName("Label_battleNum"):setVisible(false)a.
_formationWorktop=PassCityFormationWorktop:new()a._formationWorktop:regUIAndInterface(a._layout,a.team_id)end _B(_M,"clear",
2112)function getName(a)return g.panelNameConst.passCityFormationPanelEnemy end end)_R(
"game/modules/passCity/passCityFormation/enemy/worktop/DragFormationItemEnemy",function(...)module(...,_SM
"passCity.passCityFormation.enemy.worktop.FormationItemEnemy",_PS)DragManager=require("game.manager.DragManager")
FormationItem=_RM"passCity.passCityFormation.enemy.worktop.FormationItemEnemy"_B(_M,"ctor",944,"setSourceUI",567,"hide",745)
end)_R("game/modules/passCity/passCityFormation/enemy/worktop/FormationItemEnemy",function(...)module(...,_SU
"BaseListViewCell",_PS)BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"_B(_M,"ctor",4012,"setStatus",586,"setData",705,"setHeroInfo",
1240)function addArmature(a)local b=a.heroInfo.name Logger.showInfo("self.heroInfo--%s",a.heroInfo)local c={type=g.modelConst
.MT_NPC,motion_id=a.heroInfo.motion_id,npcData={}}a.armature=g.actionDisplayManager:getActionSprite(c)a.armature:setPosition(
ccp(0,0))a.armature:setPosition(ccp(50,20))a.armature:setScaleX(-0.9)a.armature:setScaleY(0.9)a:addNode(a.armature)end _B(_M,
"createInstance",239)function dispose(a)a.armature:dispose()a.heroInfo=nil end end)_R(
"game/modules/passCity/passCityFormation/enemy/worktop/FormationSlotEnemy",function(...)module(...,_SU"DragSlot",_PS)
DragFormationItem=_RM"passCity.passCityFormation.enemy.worktop.DragFormationItemEnemy"DragManager=require(
"game.manager.DragManager")index=nil heroInfo=nil _B(_M,"setIndex",578,"regUpdateDataInterface",571,"onTouchOver",36,
"onTouchOverEnd",103,"addItem",5001,"removeItem",3155,"_creatItem",2995)end)_R(
"game/modules/passCity/passCityFormation/enemy/worktop/PassCityFormationWorktopEnemy",function(...)module(...,seeall(
"lib.Class"),_PS)FormationSlot=_RM"passCity.passCityFormation.enemy.worktop.FormationSlotEnemy"pos_list={3,6,9,2,5,8}function
regUIAndInterface(a,b,c)a._layout=b a.team_id=c a:_initFormationSlot()end function _initFormationSlot(a)for b,c in ipairs(
pos_list)do local d="solt"..c local e="Panel_frame"..c a[d]=a:_creatFormationSlot(a._layout:getUIByName(e),c)end end function
_creatFormationSlot(a,b,c)local d=FormationSlot:new()d:regUI(b)d:setIndex(c)d.image_frame=a._layout:getUIByName("Image_frame"
..c)d.image_frame:setVisible(false)return d end function refreshLayout(a,b)a:_refreshFormation()end attack_sep_list={3,6,9,2,
5,8}attack_sep_str={lang("qw_4"),lang("qw_5"),lang("qw_6"),lang("qw_7"),lang("qw_8"),lang("qw_9")}function _refreshFormation(
a)local b=0 for c,d in ipairs(pos_list)do local e="solt"..d local f=a[e]local h=g.mainData.passCityData:getEnemyTidByPos(a.
team_id,d)local i=a._layout:getUIByName("Label_shunxu"..d)Logger.showInfo("self.team_id --%s",d)Logger.showInfo(
"self.team_id --%s",h)if h~=nil then local j=g.databaseManager.monsterReader:getRowById(h)f:addItem(j)b=b+1 i:setText(
attack_sep_str[b])else i:setText(" ")end end end _B(_M,"dispose",2)end)_R(
"game/modules/passCity/passCityFormation/worktop/DragFormationItem",function(...)module(...,_SM
"passCity.passCityFormation.worktop.FormationItem",_PS)DragManager=require("game.manager.DragManager")FormationItem=_RM
"passCity.passCityFormation.worktop.FormationItem"function ctor(a,b)super.ctor(a,b)a:regDrag()end _B(_M,"setSourceUI",567,
"regDrag",8141,"hide",745,"creatDragTemp",2841)end)_R("game/modules/passCity/passCityFormation/worktop/FormationItem",
function(...)module(...,_SU"BaseListViewCell",_PS)BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"_B(_M,"ctor",4012,"setStatus",586,
"setData",705,"setHeroInfo",1240,"addArmature",7083,"showTempEffect",2068,"createInstance",239)function dispose(a)a.heroInfo=
nil end end)_R("game/modules/passCity/passCityFormation/worktop/FormationSlot",function(...)module(...,_SU"DragSlot",_PS)
DragFormationItem=_RM"passCity.passCityFormation.worktop.DragFormationItem"index=nil heroInfo=nil _B(_M,"setIndex",578,
"regUpdateDataInterface",571)function onTouchOver(a,b)a.image_frame:setVisible(b)end function onTouchOverEnd(a,b,c)a.
image_frame:setVisible(false)local d=b["heroInfo"]if(c)then if(a.item)then if(d==a.item["heroInfo"])then return end local e=a
.item c:addItem(a.item["heroInfo"])a._updateDataFunc(c.index,a.item["heroInfo"]["hid"])a:addItem(d)a._updateDataFunc(a.index,
d["hid"])else a:addItem(d)a._updateDataFunc(a.index,d["hid"])c:removeItem()a._updateDataFunc(c.index,nil)end else if(a.
heroInfo and a.heroInfo["isProtagonist"])then return end a:addItem(d)a._updateDataFunc(a.index,d["hid"])end end _B(_M,
"addItem",5001,"removeItem",3155,"_creatItem",2995)end)_R(
"game/modules/passCity/passCityFormation/worktop/PassCityFormationWorktop",function(...)module(...,seeall("lib.Class"),_PS)
PassCityFormationProxy=_RM"passCity.passCityFormation.PassCityFormationProxy"DragManager=require("game.manager.DragManager")
FormationSlot=_RM"passCity.passCityFormation.worktop.FormationSlot"pos_list={2,3,5,6,8,9}_B(_M,"regUIAndInterface",3284,
"_initFormationSlot",5349,"_creatFormationSlot",5584,"refreshLayout",1501,"_refreshFormation",5942)attack_sep_list={3,6,9,2,5
,8}attack_sep_str={lang("qw_4"),lang("qw_5"),lang("qw_6"),lang("qw_7"),lang("qw_8"),lang("qw_9")}_B(_M,"updateAttackSep",5943
,"dispose",2)end)_R("game/modules/passCity/sweep/PassCitySweepDto",function(...)module(...,seeall("lib.Class"),_PS)function
ctor(a)a.layer_drop={}a.box_drop={}a.pass_reward={}a.point=0 a.copper=0 a.soul=0 a.hasbox=false local b=getmetatable(a)or{}b.
__add=union setmetatable(a,b)end function parseData(a,b,c)a.point=b.point if g.mainData.passCityData:getInfoByPointId(b.point
).is_box~=0 then a.hasbox=true end local d=b.layer_drop local e=b.box_drop if d~=nil then a.layer_drop=g.util:
parseDropsToTable(d)end if e~=nil then a.box_drop=g.util:parseDropsToTable(e)end a.pass_reward=g.mainData.passCityData:
getInfoByPointId(a.point).reward for f,h in pairs(a.pass_reward)do local i=g.mainData.passCityData:getActMultiple()if h[1]==g
.priceTypeConst.PET_COIN then a.soul=h[3]a.soul=g.util:safeFloor(a.soul*i*g.mainData.passCityData:bookAdd(h[1]))end if h[1]==
g.priceTypeConst.COPPER then a.copper=h[3]a.copper=g.util:safeFloor(a.copper*i)end end end _B(_M,"groupDrops",6073)function
union(a,b)a.copper=a.copper+b.copper a.soul=a.soul+b.soul local c=a.layer_drop for d,e in ipairs(b.layer_drop)do c[#c+1]=e
end a.layer_drop=mergeRewards(c)local f=a.box_drop for g,h in ipairs(b.box_drop)do f[#f+1]=h end a.box_drop=mergeRewards(f)
local i={}for j,k in ipairs(a.box_drop)do i[#i+1]=k end for l,m in ipairs(a.layer_drop)do i[#i+1]=m end a.total_drop=
mergeRewards(i)return a end _B(_M,"mergeRewards",7072)end)_R("game/modules/passCity/sweep/PassCitySweepItem",function(...
)module(...,_SU"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=
_RM"copy.common.DropItemCell_sweep"DiscoverSweepProxy=_RM"discover.sweep.DiscoverSweepProxy"function ctor(a)super.ctor(a)a.
_proxy=DiscoverSweepProxy:ins()a._item=g.baseJsonUI:new"UI_pass_city_saoDangItem"a:addChild(a._item)a._timesLbl=a._item:
getUIByName"Label_saoDangItemCiShu"a.tfd_coppor=a._item:getUIByName"Label_saoDangItemGold"a.tfd_soul=a._item:getUIByName
"Label_saoDangItemExpValue"a.img_coppor=a._item:getUIByName"Image_saoDangItemGold"a.img_soul=a._item:getUIByName"Image_exp"a.
_noDropLbl=a._item:getUIByName"Label_noItem"a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.
_item:getUIByName"ListView_saoDangItemItem",DropItemCell_sweep,80,20)a.img_coppor:loadTexture(g.priceIconFactory:
getPriceIconPath(g.priceTypeConst.COPPER,g.priceTypeConst.TYPE_1))a.img_soul:loadTexture(g.priceIconFactory:getPriceIconPath(
g.priceTypeConst.PET_COIN,g.priceTypeConst.TYPE_1))a.img_coppor:setScale(.4)a.img_soul:setScale(.4)a.img_coppor:setPositionX(
a.img_coppor:getPositionX()-5)a.img_soul:setPositionX(a.img_soul:getPositionX()-5)a._noDropLbl:setText(lang"shen_62")end
function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c
super.setData(a,b,c)local d=b._data.data a._curIndex=c a._timesLbl:setText(string.format(lang"qw_38",d.point))a.tfd_soul:
setText(d.soul)a.tfd_coppor:setText(d.copper)local e=d.layer_drop or{}if#e==0 then a._noDropLbl:setVisible(true)else a.
_noDropLbl:setVisible(false)end a._listViewAdapter:resetData(e)local f=a._listViewAdapter:getShowAllCell()local h={}for i,j
in ipairs(f)do local k=j:getItemContainer()k:setVisible(true)k:stopAllActions()h[i]=k end local l=false if a._isShowMotion
and l then a._isShowMotion=false if a._curIndex<4 then g.motionManager:showAndScaleToItemsByStep(h,nil,5/60)else for m,n in
pairs(h)do n:setVisible(false)end g.util:performWithDelay(a,function()g.motionManager:showAndScaleToItemsByStep(h,nil,5/60)
end,.15)end end end _B(_M,"showMotion",558,"clearData",2337)end)_R("game/modules/passCity/sweep/PassCitySweepItem_box",
function(...)module(...,_SU"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"
DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"DiscoverSweepProxy=_RM"discover.sweep.DiscoverSweepProxy"function ctor(
a)super.ctor(a)a._proxy=DiscoverSweepProxy:ins()a._item=g.baseJsonUI:new"UI_pass_city_saoDangItem2"a:addChild(a._item)a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._item:getUIByName"ListView_saoDangItemItem",
DropItemCell_sweep,80,20)end function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a.
_lastDataRef=b a._lastIndex=c super.setData(a,b,c)local d=b._data.data a._curIndex=c local e=d.box_drop or{}a.
_listViewAdapter:resetData(e)local f=a._listViewAdapter:getShowAllCell()local h={}for i,j in ipairs(f)do local k=j:
getItemContainer()k:setVisible(true)k:stopAllActions()h[i]=k end local l=false if a._isShowMotion and l then a._isShowMotion=
false if a._curIndex<4 then g.motionManager:showAndScaleToItemsByStep(h,nil,5/60)else for m,n in pairs(h)do n:setVisible(
false)end g.util:performWithDelay(a,function()g.motionManager:showAndScaleToItemsByStep(h,nil,5/60)end,.15)end end end _B(_M,
"showMotion",558,"clearData",2337)end)_R("game/modules/passCity/sweep/PassCitySweepItem_total",function(...)module(...,_SU
"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM
"copy.common.DropItemCell_sweep"DiscoverSweepProxy=_RM"discover.sweep.DiscoverSweepProxy"function ctor(a)super.ctor(a)a.
_proxy=DiscoverSweepProxy:ins()a._item=g.baseJsonUI:new"UI_pass_city_saoDangTotal"a:addChild(a._item)a.tfd_coppor=a._item:
getUIByName"Label_copper"a.tfd_soul=a._item:getUIByName"Label_exp"a.img_coppor=a._item:getUIByName"Image_copperIcon"a.
img_soul=a._item:getUIByName"Image_expIcon"a._noDropLbl=a._item:getUIByName"Label_noItem"a._bgImg=a._item:getUIByName
"Image_bg"a.img_coppor:setScale(.4)a.img_soul:setScale(.4)a.img_coppor:setPositionX(a.img_coppor:getPositionX()-5)a.img_soul:
setPositionX(a.img_soul:getPositionX()-5)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._item
:getUIByName"ListView_21",DropItemCell_sweep,80,20)a.img_coppor:loadTexture(g.priceIconFactory:getPriceIconPath(g.
priceTypeConst.COPPER,g.priceTypeConst.TYPE_1))a.img_soul:loadTexture(g.priceIconFactory:getPriceIconPath(g.priceTypeConst.
PET_COIN,g.priceTypeConst.TYPE_1))a._noDropLbl:setText(lang"shen_62")end function setData(a,b,c)if a._lastDataRef==b and a.
_lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)local d=b._data a.tfd_soul:
setText(d.data.soul)a.tfd_coppor:setText(d.data.copper)local e=d.data.total_drop or{}if#e==0 then a._noDropLbl:setVisible(
true)else a._noDropLbl:setVisible(false)end a._listViewAdapter:resetData(e)if a._isMotionPlayed then return end AudioEngine.
playEffectByID(426)a._isMotionPlayed=true local f=a._titleMotionContainer or a._titleImg local h=ccp(0,-10)local i=
"saodangtubiaoTX"if f then g.uiEffectUtil:playArmature(i,i,h,1,f)end local j=a._listViewAdapter:getShowAllCell()local k={}for
l,m in ipairs(j)do k[l]=m:getItemContainer()end for n,o in pairs(k)do o:setVisible(true)end end _B(_M,"showMotion",558,
"clearData",2337)end)_R("game/modules/passCity/sweep/PassCitySweepPanel",function()return function(...)module(...,_SU
"BasePanel",_PS)ListViewUnfixedHeightAdapter=require
"ui.listViewAdapter.listViewUnfixedHeightAdapter.ListViewUnfixedHeightAdapter"PassCitySweepItem=_RM
"passCity.sweep.PassCitySweepItem"PassCitySweepItem_total=_RM"passCity.sweep.PassCitySweepItem_total"PassCitySweepProxy=_RM
"passCity.sweep.PassCitySweepProxy"PassCitySweepItem_box=_RM"passCity.sweep.PassCitySweepItem_box"TX_URL1=
"copy/saodangtubiaoTX"wupinhuode_huodejiangli_down1="gainItem/wupinhuode_huodejiangli_down1"TemplateItem=_RS
"item.TemplateItem"DiscoverSweepDto=_RM"passCity.sweep.PassCitySweepDto"DTO=_RS"ListViewUnfixedHeightDto"PassCityConst=_RC
"PassCityConst"function ctor(a,b,c)g.assetManager:loadRes(TX_URL1)g.assetManager:loadRes(wupinhuode_huodejiangli_down1)a.
_proxy=PassCitySweepProxy:ins()super.ctor(a,b)a._panel=nil a.is_box=0 a._data=c.data a._totalData={}a:_initLayout()a:
setBlackBg()g.mainData.userdata:bindSetter("level",a._levelChange,a)a:addNoter()end _B(_M,"_levelChange",110,
"_lvupPanelClose",786,"addNoter",1441,"removeNoter",846)function _initLayout(a)a._panel=g.baseJsonUI:new
"UI_pass_city_saoDang"a:addWidget(a._panel)a._panel:addEvent(a:_createTabEvent())a._panel:addTouchBeginSoundMap(a:
_createTabSound())a._completeBtn=a._panel:getUIByName"Button_done"a._completeBtn:enableTitleStroke(ccc3(0,0,0),1,true)a.
_isComplete=false a:_initListView()end _B(_M,"showFinished",1029)function _recircleTimer(a)a:_clearTimer()if a._pauseSweep
then return end if a._proxy:checkCanSweep(false)or a.is_box~=0 then a:_reSweep()else a:_sweepEnd()end end function _sweepEnd(
a)a:_clearTimer()if a._isComplete then return end a._isComplete=true if a._completeBtn then a._completeBtn:setTouchEnabled(
true)a._completeBtn:setTitleText(lang"dota_sweep_panel_end_complete_tip")end a:_addData{isTotal=true,data=a:
_overlapTotalRewards()}a:setOutSideClose(true,true)end _B(_M,"_overlapTotalRewards",4133,"_clearTimer",5851)function
_reSweep(a)a:_clearTimer()if a._pauseSweep or a._isComplete then return end if a.is_box~=3 and a.is_box~=0 then if a.is_box==
1 then a:_addData{isBox=false,data=a.temp_data}elseif a.is_box==2 then a:_addData{isBox=true,data=a.temp_data}end a.is_box=0
a:_recircleTimer()return end local b=false if g and g.timerManager then a._sweepWatchdogTimerId=g.timerManager:addTimer(3.0,
function()if b then return end b=true a:_clearTimer()if not a._isComplete and a._sweepEnd then a:_sweepEnd()end end,nil,1)end
local function c(c)if b then return end b=true a:_clearTimer()if not c then a._completeBtn:setTouchEnabled(true)a:_sweepEnd()
return end if not a._addHistoryData then return end a._completeBtn:setTouchEnabled(true)a:_addHistoryData(c)a:checkbox(c)end
a._completeBtn:setTouchEnabled(false)if a._proxy:nextSweep(c,true)==false then b=true a:_clearTimer()a._completeBtn:
setTouchEnabled(true)a:_sweepEnd()end end function checkbox(a,b)if next(b.box_drop)~=nil then if next(b.layer_drop)~=nil then
if g.mainData.passCityData:getState()==PassCityConst.STATE_BOX then g.mainData.passCityData:setState(PassCityConst.
STATE_ON_BATTLE)a.is_box=1 a.temp_data=b a:_addData{isBox=true,data=b}a:_recircleTimer()else a.is_box=2 a.temp_data=b a:
_addData{isBox=false,data=b}a:_recircleTimer()end else a.is_box=3 a:_addData{isBox=true,data=b}a:_recircleTimer()end else a:
_addData{isBox=false,data=b}a:_recircleTimer()end end function _addData(a,b)if not a._listViewAdapter then return end a.
_dataLen=(a._dataLen or 0)+1 local c=DTO:new()c:setData(b)local d=150 if b.isTotal then d=210 end if b.isBox then d=183 end c
:setCellHeight(d)if a._dataLen>2 then a._listViewAdapter:addData(c,false)a._listViewAdapter:jumpToPercent(100)else a.
_listViewAdapter:addData(c)end end function _initListView(a)a._listViewAdapter=ListViewUnfixedHeightAdapter:new()a.
_listViewAdapter:regUI(a._panel:getUIByName"ListView_saoDang",nil,5,1)a._listViewAdapter:regCellCreater(a._createListViewCell
,a)a:_addHistoryData(a._data)a._dataLen=0 a:checkbox(a._data)end function _createListViewCell(a,b,c)local d=1 local e=
PassCitySweepItem if c._data.isTotal then e=PassCitySweepItem_total d=2 end if c._data.isBox then e=PassCitySweepItem_box d=3
end local f=a._listViewAdapter:getCellByCellTypeFromPool("PassCitySweepCellType_"..d)if f~=nil then a:checkCellMotion(b,f)
return f end f=e:new()f:setCellType("PassCitySweepCellType_"..d)a:checkCellMotion(b,f)return f end _B(_M,"checkCellMotion",
948,"_createTabEvent",2591,"_completeHandler",2734,"_createTabSound",1821)function clear(a)sendNotification(g.noteConst.
PASS_SWEEP_OVER)g.assetManager:removeRes(TX_URL1)g.assetManager:removeRes(wupinhuode_huodejiangli_down1)g.mainData.userdata:
unbindSetter("level",a)a:removeNoter()a._proxy:breakSweepCb()a:_clearTimer()if a._listViewAdapter then a._listViewAdapter:
dispose()end a._listViewAdapter=nil a._panel=nil super.clear(a)end function getName(a)return g.panelNameConst.
passCitySweepPanel end if not _patchedRecheck5PassCitySweepV1 then _patchedRecheck5PassCitySweepV1=true local c=ctor function
ctor(a,b,d)d=type(d)=="table"and d or{}return c(a,b,d)end function _addHistoryData(a,b)a._totalData=a._totalData or{}if type(
b)=="table"then a._totalData[#a._totalData+1]=b end end local d=checkbox function checkbox(a,b)if type(b)~="table"then if a.
_completeBtn then a._completeBtn:setTouchEnabled(true)end return end b.box_drop=type(b.box_drop)=="table"and b.box_drop or{}b
.layer_drop=type(b.layer_drop)=="table"and b.layer_drop or{}return d(a,b)end end end end,true)_R(
"game/modules/passCity/sweep/PassCitySweepProxy",function(...)module(...,_SC"BaseProxy",_PS)PassCitySweepDto=_RM
"passCity.sweep.PassCitySweepDto"BagConsts=_RM"bag.BagConst.BagConsts"PassCityProxy=_RM"passCity.PassCityProxy"PassCityConst=
_RC"PassCityConst"_B(_M,"ins",951)function checkCanSweep(a,b)local c=g.mainData.bagData:bagIsFullByBagType(BagConsts.
BAG_TREASURE)if c then return false end local d=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)if d then return
false end local e=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_ARM)if e then return false end if g.mainData.
passCityData:isCanSweep()==false then return false end return true end function _checkIsBoss(a)local b=g.databaseManager.
PassCityEnemyReader:getPassCityEnemyById(a._enemyId)local c=b.type if c and c==2 then return true end return false end
function sweep(a,b,c)a._cityId=g.mainData.passCityData:getCurPoint()a:nextSweep(function(a)if a then g.moduleManager.open(g.
panelNameConst.passCitySweepPanel,{data=a})end end,true)end function nextSweep(a,b,c)if c==nil then c=true end a._isSweeping=
true a._breakSweepCb=false g.network:sendMsg(g.netConst.CS_PASSCITY_SWEEP,function(c)a:_sweepCb(c,b)end,{},c)return true end
function _sweepCb(a,b,c)if type(b)~="table"or(b.ret and b.ret~="ok")then a._isSweeping=false a:_sendNoter()if c then c(nil)
end return end if g.mainData.passCityData:getState()==PassCityConst.STATE_BOX then g.mainData.passCityData:resetPointInfo(g.
mainData.passCityData:getCurPoint()+1)end local d=PassCitySweepDto:new()b.point=g.mainData.passCityData:getCurPoint()d:
parseData(b)a._isSweeping=false g.rewardManager:addRewardsByFixTb(d.layer_drop,false)g.rewardManager:addRewardsByFixTb(d.
box_drop,false)if next(d.layer_drop)~=nil then PassCityProxy:ins():sweepCitySuc()local e={}local f=#(d.pass_reward)local h=g.
mainData.passCityData:getActMultiple()for i=1,f do e[i]={}e[i][1]=d.pass_reward[i][1]e[i][2]=d.pass_reward[i][2]e[i][3]=g.
util:safeFloor(d.pass_reward[i][3]*h*g.mainData.passCityData:bookAdd(d.pass_reward[i][1]))end g.rewardManager:
addRewardsByFixTb(e,false)end if not a._breakSweepCb then if c then c(d)end if a:checkCanSweep()then end else a:_sendNoter()
end end function _sendNoter(a)sendNotification(g.noteConst.NOTE_PassCity_STOP_SWEEP)end _B(_M,"breakSweepCb",1865)end)_R(
"game/modules/passCity/tips/PassSpendTipsPanel",function(...)module(...,_SM"boss.tips.BossSpendTipsPanel",_PS)PassCityProxy=
_RM"passCity.PassCityProxy"function ctor(a,b,c,d)super.ctor(a,b,c,d)a.proxy=PassCityProxy:ins()end function initlayout(a)
super.initlayout(a)a.label_des2:setText(lang("qw_28"))a.img_bg2=a.panel:getUIByName("Image_bg2")a.img_bg2:setPositionX(a.
img_bg2:getPositionX()-50)end function getName(a)return g.panelNameConst.passSpendTipsPanel end end)
