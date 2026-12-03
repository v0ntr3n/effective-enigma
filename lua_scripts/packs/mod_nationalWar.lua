local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/nationalWar/NationalWarMapScene",function(...) module(...,_SU"BaseScene",_PS)NationalWarProxy=_RM"nationalWar.NationalWarProxy"TouchSprite=require"ui.touchSprite.TouchSprite"NationalWarMap=_RM"nationalWar.map.NationalWarMap"ScrollViewAdapter=require"ui.ScrollViewAdapter"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"ChatConst=_RC"ChatConst"NationalWarChatMainComponent=_RM"nationalWar.chat.NationalWarChatMainComponent"NationalWarCityInfoTip=_RM"nationalWar.cityInfo.NationalWarCityInfoTip"MAP_SCALE_MAX=1 MAP_SCALE_MIN=.55 MAP_SCALE_NORMAL=.75 state_str=""
function ctor(a,b)super.ctor(a,b)a._timeLblAdapter=nil a._timeLblAdapterPeriod=nil a.delay_timer=nil a.state_str=""a.time_change=false a.proxy=NationalWarProxy:ins()end
_B(_M,"sceneReady",228,"enterShow",2989)
function dataReady(a)a.proxy:csEnterCountryWar()a:loadEffect()a:nationalWarFirstOpen()a:initLayer()a:initLayout()a:toMyPostionHandler(false)a:addNoter()a:sceneReady()a:refreshUI()a:initChat()a:refreshTaskRp()end
function nationalWarFirstOpen(a)local b=g.mainData.configData:getConfig"nationalOpenTimeCycle"local c=g.mainData.nationalWarData:getNationalWarOpenCycle()if b<c then g.mainData.configData:setConfig("nationalOpenTimeCycle",c)g.moduleManager.open(g.panelNameConst.nationalSelectCountryShowPanel,a.proxy:getInfo().user.country_id)end end
function initLayer(a)a:clearMainScene()a._main_layer=CCScrollView:create()a._main_layer:setBounceable(false)a:addChild(a._main_layer,1)local b=a:getTouchPriority()a._main_layer:setTouchPriority(b-1)g.util:adapterNodePosition(a._main_layer,false)a:initBlankLayer()a._touch_layer=CCLayer:create()a:addChild(a._touch_layer,3)SpriteTouchEvent.setTouchLayer(a._touch_layer,b-3)a._ui_layer=TouchGroup:create()a:addChild(a._ui_layer,4)a._ui_layer:setTouchPriority(b-4)a._mainScene=NationalWarMap:new()local c=g.config.designSize local d=c.width local e=0 if g.layerManager.is_need_selfAdaptation_bg then d=c.width*g.layerManager.selfAdaptation_scaleX e=(c.width-d)/2 end a._main_layer:setViewSize(CCSize(d,c.height))a._main_layer:setPositionX(e)a._main_layer:setContainer(a._mainScene)a._main_layer:setBounceable(false)a._main_layer:setMinAndMaxScale(MAP_SCALE_MIN,MAP_SCALE_MAX)a._main_layer:setZoomScale(MAP_SCALE_MIN)end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_national_war_map"a._panel:setTouchEnabled(false)a._ui_layer:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._image_national_name=a._panel:getUIByName"Image_groupname"a._lb_national_name=a._panel:getUIByName"Label_groupname"a._lb_city_num=a._panel:getUIByName"Label_cityNum"a._lb_power_num=a._panel:getUIByName"Label_powernum"a._lb_end_time=a._panel:getUIByName"Label_endTime"a._lb_reward_item=a._panel:getUIByName"Label_rewardItem"a._lb_reward_jifen=a._panel:getUIByName"Label_jifenNum"a._lb_period_title=a._panel:getUIByName"Label_stop"a._lb_period_time=a._panel:getUIByName"Label_stopTime1"a._image_info_bg=a._panel:getUIByName"Image_bgSmall2"a._image_task_rp=a._panel:getUIByName"Image_redpoint"a._btn_alliance=a._panel:getUIByName"Button_alliance"a._btn_left=a._panel:getUIByName"Button_left"a._btn_right=a._panel:getUIByName"Button_right"a._btn_right:setVisible(false)a._btn_task=a._panel:getUIByName"Button_task"a._btn_task:setVisible(g.mainData.nationalWarTaskData:checkIsOpen())a._panel_bottom=a._panel:getUIByName"Panel_bottom"end
function refreshUI(a)local b=a.proxy:getInfo().user.country_id local c=a.proxy:getNationalDbDataByNationalId(b)[4]if c then a._image_national_name:loadTexture(string.format(g.resPathConst.PublicSourceIcon.."%s.png",c))end a._lb_national_name:setText(a.proxy:getMyNationalName())a:setCityNnum()a._lb_power_num:setText(a.proxy:getInfo().user.score_rank or 0)a:initTimer()a:initPeriodTimer()a:setReward()a:refreshLeaderBtn()end
function refreshLeaderBtn(a)a._btn_alliance:setVisible(a.proxy:isLeader())end
function refreshCityNumAndPower(a)a:setCityNnum()a:setReward()end
function setCityNnum(a)a._lb_city_num:setText(a.proxy:getMyNationalNum())end
function setReward(a)local b=a.proxy:getMyNationalMinuteReward()local c=b[1]local d=b[2]a._lb_reward_jifen:setText(c.num.."/"..c.time..lang"hour")a._lb_reward_item:setText(d.num.."/"..d.time..lang"hour")end
function initPeriodTimer(a)local b=a.proxy:getPeriod()if b.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_STOPPED then a._lb_period_title:setText(lang"translate_2751")a.state_str=lang"translate_2752"elseif b.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_DECLARE then a._lb_period_title:setText(lang"translate_2753")a.state_str=lang"translate_2754"local c=b.left_time or 0 local d=g.mainData.nationalWarData:getDbConfigData().fightbefore_time if c<=d then a._lb_period_title:setText(lang"translate_2755")a.state_str=lang"translate_2756"end elseif b.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_FIGHT then a._lb_period_title:setText(lang"translate_2757")a.state_str=lang"translate_2758"elseif b.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_CLOSE then a._lb_period_title:setText(lang"translate_2751")a.state_str=lang"translate_2759"end local e=b.left_time or 0 a._lb_period_time:setText(a.state_str..g.timeUtil:getDayTimeStringBySecond(e,true))a:removeTimePeriod()a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()a._timeLblAdapterPeriod:regInfo(a._lb_period_time,a._lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)a._timeLblAdapterPeriod:setLessTime(e)end
function initTimer(a)local b=g.mainData.nationalWarData:getNationalWarLeftTime()a._lb_end_time:setText(g.timeUtil:getTimeString(b))a:removeTime()a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a._lb_end_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(b)end
function _lessTimerChangeFunc(a,b)local c=""return(c..g.timeUtil:getTimeStringLongTime(b,true))end
function _lessTimerComplete(a)a:initTimer()end
_B(_M,"removeTime",2120)
function _lessTimerChangeFuncPeriod(a,b)local c=a.proxy:getPeriod()if c.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_DECLARE then local d=c.left_time or 0 local e=g.mainData.nationalWarData:getDbConfigData().fightbefore_time if d<=e then a._lb_period_title:setText(lang"translate_2755")a.state_str=lang"translate_2756"if not a.time_change then a.time_change=true sendNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE)end else b=b-e end end if c.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_CLOSE then a._lb_period_title:setText(lang"translate_2751")a.state_str=lang"translate_2759"end return(a.state_str..g.timeUtil:getDayTimeStringBySecond(b,true))end
function _lessTimerCompletePeriod(a)a.time_change=false a:initPeriodTimer()a:removeTimer()a.delay_timer=g.timerManager:addTimer(.5,nil,function(...)a:removeTimer()a.proxy:csGetAllInfo()end,1)end
function removeTimer(a)if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)a.delay_timer=nil end end
_B(_M,"removeTimePeriod",2122)
function toMyPostionHandler(a,b,c)local d=a.proxy:getMyCityInfo().city_id if d and d>0 then local e,f=a:getPosByCityId(d)a:setContentPos(e,f,b)else if c then g.alertSuspend:showAlert(lang"translate_1657")end end end
function closeHandler(a)a.proxy:csLeaveCountryWar()g.moduleManager.backScene()end
function createTabEvent(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_left=function()a:infoLeft()end b.Button_right=function()a:infoRight()end b.Button_zhanji=function()a:btnRecord()end b.Button_myPosition=function()a:btnMyPos()end b.Button_ranklist=function()a:btnRankList()end b.Button_shop=function()a:btnShop()end b.Button_allbrowsing=function()a:mapInfo()end b.Button_reward=function()a:btnRewardPreview()end b.Button_warzone=function()g.moduleManager.open(g.panelNameConst.crossServicedivPanel)end b.Button_intro=function()g.moduleManager.open(g.panelNameConst.introductionPanel,77)end b.Button_chat=function()g.moduleManager.open(g.panelNameConst.nationalWarChatPanel)end b.Button_task=function()g.moduleManager.open(g.panelNameConst.nationalWarTaskPanel)end b.Button_alliance=function()a.leader_tip=NationalWarCityInfoTip:new()a._panel:addChild(a.leader_tip)local b={}b.name=string.format("%s.s%s",a.proxy:getInfo().user.leader_name,a.proxy:getInfo().user.leader_server_id%10000)a.leader_tip:setData(b)end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_left=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_right=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_zhanji=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_myPosition=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_ranklist=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_allbrowsing=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_reward=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_warzone=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_intro=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_chat=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_task=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_alliance=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function mapInfo(a)a.proxy:csGetCountryInfo(function(a)g.moduleManager.open(g.panelNameConst.nationalWarMapInfoPanel,a)end)end
function btnRecord(a)g.moduleManager.open(g.panelNameConst.nationalWarMapRecordPanel,{})end
function btnMyPos(a)a:toMyPostionHandler(true,true)end
function btnRankList(a)g.moduleManager.open(g.panelNameConst.nationalWarRankListPanel)end
function btnShop(a)g.moduleManager.open(g.panelNameConst.nationalWarShopPanel,nil,true)end
function btnRewardPreview(a)g.moduleManager.open(g.panelNameConst.nationalWarRewardPreviewPanel)end
_B(_M,"infoLeft",6851,"infoRight",6852)
function backScene(a)super.backScene(a)a.proxy:csEnterCountryWar()end
function hideScene(a)super.hideScene(a)end
function initBlankLayer(a)a._clickEventControllerLayer=CCLayer:create()a:addChild(a._clickEventControllerLayer,2)a._clickEventControllerLayer:setTouchEnabled(true)a._clickEventControllerLayer:setContentSize(g.config.designSize)local b=a:getTouchPriority()-2 a._touchPointsMap={}local function c(b,c)local d=a._main_layer:getContainer()if b=="began"then a.map_is_move=false sendNotification(g.nationalWarConst.NATIONAL_WAR_NOTE_CLOSE_CONTROLLER)return true elseif b=="moved"then a.map_is_move=true for e=1,#c/3 do a._touchPointsMap[c[e*3]]={c[e*3-2],c[e*3-1]}end if a:getMapNum(a._touchPointsMap)==2 then a._main_layer:setTouchEnabled(false)a._touch_layer:setTouchEnabled(false)if not(a._touchPointsMap[0]and a._touchPointsMap[1])then return end local f,h,i,j=a._touchPointsMap[0][1],a._touchPointsMap[0][2],a._touchPointsMap[1][1],a._touchPointsMap[1][2]_global_layer_p1=d:convertToNodeSpace(ccp(f,h))_global_layer_p2=d:convertToNodeSpace(ccp(i,j))_global_mlayer_p1=a._main_layer:convertToNodeSpace(ccp(f,h))_global_mlayer_p2=a._main_layer:convertToNodeSpace(ccp(i,j))if not a.firsttouch then a.firsttouch=true a.distance=ccpDistance(_global_layer_p1,_global_layer_p2)end local k=ccpMidpoint(_global_mlayer_p1,_global_mlayer_p2)local l=ccpDistance(_global_layer_p1,_global_layer_p2)a:setZoomScale(d:getScale()*l/a.distance,k)elseif a:getMapNum(a._touchPointsMap)==1 then if a._touchPointsMap[0]then if not a._oneTouch then a._oneTouch=true a._oldp=ccp(a._touchPointsMap[0][1],a._touchPointsMap[0][2])end local m=ccp(a._touchPointsMap[0][1],a._touchPointsMap[0][2])if ccpDistance(m,a._oldp)>20 then a._touch_layer:setTouchEnabled(false)end else a._touch_layer:setTouchEnabled(false)end end elseif b=="ended"then for n=1,#c/3 do if a._touchPointsMap[c[n*3]]then if c[n*3]==0 or c[n*3]==1 then a.firsttouch=false a.distance=0 end a._touchPointsMap[c[n*3]]=nil end end if next(a._touchPointsMap)==nil then a._main_layer:setTouchEnabled(true)a._touch_layer:setTouchEnabled(true)a.firsttouch=false a.distance=0 a._oldp=nil a._oneTouch=false end if a.map_is_move then a.map_is_move=false end end end a._clickEventControllerLayer:registerScriptTouchHandler(c,true,b,false)a._clickEventControllerLayer:setTouchPriority(b)end
_B(_M,"getMapNum",3631,"setZoomScale",7460,"setContentPos",7590)
function getPosByCityId(a,b)local c=g.databaseManager.nationalWarCityReader:getRowById(b)return c.loaction[1],c.loaction[2]end
function refreshTaskRp(a)a._image_task_rp:setVisible(g.mainData.nationalWarTaskData:checkNationalWarRP())end
function addNoter(a)if not hasNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,a)then regNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,a.refreshCityNumAndPower,a)end if not hasNotification(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE,a)then regNotification(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE,a.refreshCityNumAndPower,a)end if not hasNotification(g.nationalWarConst.NATIONAL_WAR_TASK_STATE_CHANGE,a)then regNotification(g.nationalWarConst.NATIONAL_WAR_TASK_STATE_CHANGE,a.refreshTaskRp,a)end end
function removeNoter(a)if hasNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,a)then removeNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,a)end if hasNotification(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE,a)then removeNotification(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE,a)end if hasNotification(g.nationalWarConst.NATIONAL_WAR_TASK_STATE_CHANGE,a)then removeNotification(g.nationalWarConst.NATIONAL_WAR_TASK_STATE_CHANGE,a)end end
function loadEffect(a)g.assetManager:loadRes"main/chengchizhengduoTX_tupiao"end
function unloadEffect(a)g.assetManager:removeRes"main/chengchizhengduoTX_tupiao"end
_B(_M,"clearMainScene",4260)
function initChat(a)a.chat=NationalWarChatMainComponent:new()a._panel_bottom:addChild(a.chat)a.chat:setPosition(ccp(845,290))end
function clear(a)if a._clickEventControllerLayer then a._clickEventControllerLayer:unregisterScriptTouchHandler()end a._clickEventControllerLayer=nil if a._mainScene then a._mainScene:dispose()end if a.chat then a.chat:dispose()end a._mainScene=nil a:removeTimer()a:removeTime()a:removeTimePeriod()a:unloadEffect()a:removeNoter()a.proxy=nil end end)
_R("game/modules/nationalWar/NationalWarProxy",function(...) module(...,_SC"BaseProxy",_PS)ChatConst=g.chatConst RoyalCityConst=_RM"royalCity.RoyalCityConst"HeroFormationInfo=_RS"heroOther.HeroFormationInfo"FormationProxy=_RM"formation.FormationProxy"_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.privateChatRp=false a.canSend=true a.worldData={}a.privateData={}a.channel=nil a:regPushCallback()end
function essentialData(a)return{g.mainData.nationalWarData}end
_B(_M,"_moduleRequestMethodName",319)
function parseData(a,b)g.mainData.nationalWarData:parseData(b)end
function getData(a)return g.mainData.nationalWarData:getData()end
function nationalWarIsOpen(a)return g.mainData.nationalWarData:nationalWarIsOpen()end
function checkNationalWarRP(a)return g.mainData.nationalWarData:checkNationalWarRP()end
function getInfo(a)return g.mainData.nationalWarData:getInfo()end
function setInfo(a,b)g.mainData.nationalWarData:setInfo(b)end
function getMyCityInfo(a)return a:getInfo().user end
function getNationalDbDataByNationalId(a,b)local c=g.mainData.nationalWarData:getDbConfigData().national_id for d,e in pairs(c)do local f=e[1]if b==f then return e end end end
function getMyNationalName(a)local b=a:getInfo().user.country_id return a:getNationalDbDataByNationalId(b)[2]end
function getNationalNameByNationalId(a,b)return a:getNationalDbDataByNationalId(b)[2]end
function getMyNationalNum(a)local b=0 local c=a:getInfo().user.country_id local d=a:getInfo().allCity for e,f in ipairs(d)do if f.country_id==c then b=b+1 end end return b end
function getMyNationalPowerNum(a)local b=0 local c=a:getInfo().user.country_id local d=a:getInfo().allCity local e=g.mainData.nationalWarData:getDbCityData()for f,h in ipairs(d)do if h.country_id==c then b=b+e[f].power_value end end return b end
function getMyNationalCity(a)local b={}local c=a:getInfo().user.country_id local d=a:getInfo().allCity for e,f in ipairs(d)do if f.country_id==c then table.insert(b,f)end end return b end
function getMyNationalMinuteReward(a)local b={}local c=g.mainData.nationalWarData:getDbCityData()local d=a:getMyNationalCity()for e=1,2 do local f=c[1]["minute_reward"..e]local h=c[1]["time_num"..e]/3600*6 local i if e==1 then i=lang"ui_556"else i=g.priceIconFactory:getPriceNameByTypeAndID(f[1][1],f[1][2])end table.insert(b,{name=i,num=0,time=h})end local j=0 local k=0 for l,m in ipairs(d)do local n=m.city_id local o=g.mainData.nationalWarData:getDbCityData()[n].is_start>0 and true or false if not o then for p=1,2 do local q=c[n]["minute_reward"..p]local r if p==1 then r=q*6 else r=q[1][3]*6 end b[p].num=b[p].num+r end end end return b end
function getNationalCityByNationalId(a,b)local c={}local d=a:getInfo().allCity for e,f in ipairs(d)do if f.country_id==b then table.insert(c,f)end end return c end
function getMenberNumsByNationalId(a,b)local c=0 local d=a:getInfo().allCity local e=g.mainData.nationalWarData:getDbCityData()for f,h in ipairs(d)do if b==h.country_id then c=c+h.declare_member_num+h.defend_member_num end end return c end
function getCityNumsByNationalId(a,b)local c=0 local d=a:getInfo().allCity local e=g.mainData.nationalWarData:getDbCityData()for f,h in ipairs(d)do if b==h.country_id then c=c+1 end end return c end
function getScoreByNationalId(a,b)local c=0 local d=g.mainData.nationalWarData:getDbCityData()local e=a:getNationalCityByNationalId(b)for f,h in ipairs(e)do local i=h.city_id local j=d[i].minute_reward1 c=c+j[1]end return c end
function getPeriod(a)local b=g.mainData.nationalWarData:getNationalWarOpenTime()local c=g.timeManager:getServerTime()local d=g.mainData.nationalWarData:getDbConfigData()local e=d.declare_time local f=d.fight_time local h=d.close_time local i={}local j={}for k,l in ipairs(e)do local m=a:getTimeByDbTime(string.format("%06d",l[1]))local n=a:getTimeByDbTime(string.format("%06d",l[2]))table.insert(i,{start_time=m,end_time=n})if c>=(m-1)and c<n then j.period=g.nationalWarConst.NATIONAL_WAR_PERIOD_DECLARE j.left_time=n-c end end local o=a:getTimeByDbTime(string.format("%06d",e[1][1]),true)+24*3600 table.insert(i,{start_time=o,end_time=0})if g.util:getTblLen(j)<=0 then for p,q in ipairs(i)do if c<q.start_time then j.period=g.nationalWarConst.NATIONAL_WAR_PERIOD_STOPPED j.left_time=q.start_time-c j.left_time=math.min(j.left_time,g.mainData.nationalWarData:getNationalWarEndTime()-c)break end end end for r,s in ipairs(f)do local t=a:getTimeByDbTime(string.format("%06d",s[1]))local u=a:getTimeByDbTime(string.format("%06d",s[2]))if c>=(t-1)and c<u then j.period=g.nationalWarConst.NATIONAL_WAR_PERIOD_FIGHT j.left_time=u-c end end local v=math.ceil((c-b)/24/3600)local w=d.last_time/24/3600 if(v%w)==0 then local x=a:getTimeByDbTime(string.format("%06d",h))local y=x+d.close_duringtime if c>=(x-1)and c<y then j.period=g.nationalWarConst.NATIONAL_WAR_PERIOD_CLOSE j.left_time=y-c j.left_time=math.min(j.left_time,g.mainData.nationalWarData:getNationalWarEndTime()-c)end end return j end
function getCityStateByCityId(a,b)local c=a:getCityInfoByCityId(b)if c.can_declare==1 then return g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DECLARE elseif c.declaring==1 then return g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING elseif c.can_defend==1 then return g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DEFEND elseif c.defending==1 then return g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING elseif c.battling==1 then return g.nationalWarConst.NATIONAL_WAR_CITY_STATE_FIGHTING else return nil end end
function getCityIsEnemyByCityId(a,b)local c=a:getCityInfoByCityId(b)if c.enemy==1 then return true end return false end
function getCityNationalIdByCityId(a,b)local c=a:getCityInfoByCityId(b)return c.country_id end
function getCityInfoByCityId(a,b)local c=a:getInfo().allCity return c[b]end
function getNowNumDeclareByCityId(a,b)local c=a:getCityInfoByCityId(b)return c.declare_member_num or 0 end
function getNowNumDefendByCityId(a,b)local c=a:getCityInfoByCityId(b)return c.defend_member_num or 0 end
function getNowNumByCityId(a,b)local c=a:getCityStateByCityId(b)if c==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DECLARE or c==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING then return a:getNowNumDeclareByCityId(b)elseif c==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DEFEND or c==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING then return a:getNowNumDefendByCityId(b)else return a:getNowNumDefendByCityId(b)end return 0 end
function getCityInfoMemberListByCityId(a,b,c,d)local e=a:getCityStateByCityId(b)local f={}local h={}if e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DECLARE or e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING then f=c.user_atk or{}elseif e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DEFEND or e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING then f=c.user_def or{}else f=c.user_def or{}end local i=g.mainData.nationalWarData:getDbCityData()[b].is_start>0 and true or false if i then f=c.user_def or{}end local j=1 for k,l in ipairs(f)do if not h[j]then h[j]={}end table.insert(h[j],{member_info=l,city_id=b,member_index=k})if#(h[j])>=(d or 7)then j=j+1 end end return h end
function getCityPopInfoMemberListByCityId(a,b,c)local d=a:getCityStateByCityId(b)local e={}local f={}if d==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DECLARE or d==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING then e=c.user_atk or{}elseif d==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DEFEND or d==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING then e=c.user_def or{}else e=c.user_def or{}end local h=g.mainData.nationalWarData:getDbCityData()[b].is_start>0 and true or false if h then e=c.user_def or{}end for i,j in ipairs(e)do table.insert(f,{member_info=j,city_id=b,member_index=i})end return f end
function getIsNearMyNationalByCityId(a,b)local c=g.mainData.nationalWarData:getDbCityData()[b].link_city_id local d=a:getInfo().user.country_id for e,f in ipairs(c)do local h=a:getCityNationalIdByCityId(f)if d==h then return true end end return false end
function getTimeByDbTime(a,b)local c=g.timeManager:getServerTime()local d=g.timeUtil:getDateByTime(c)local e=tonumber(string.sub(b,1,2))local f=tonumber(string.sub(b,3,4))local h=tonumber(string.sub(b,5,6))return g.timeUtil:getTimeByDate{year=d.year,month=d.month,day=d.day,hour=e,min=f,sec=h}end
function getKillRankWinNationalByData(a,b)for c,d in ipairs(b)do if d.is_win then return d end end end
function getKillRankLoseNationalByData(a,b)for c,d in ipairs(b)do if not d.is_win then return d end end end
function getKillRankWinJoinedBattleNums(a,b)local c=a:getKillRankWinNationalByData(b).rank local d=0 for e,f in ipairs(c)do if f.joined_battle then d=d+1 end end return d end
function getKillRankLoseJoinedBattleNums(a,b)local c=a:getKillRankLoseNationalByData(b).rank local d=0 for e,f in ipairs(c)do if f.joined_battle then d=d+1 end end return d end
function getKillRankWinLeftNums(a,b)local c=a:getKillRankWinNationalByData(b).rank local d=0 for e,f in ipairs(c)do if not f.is_dead then d=d+1 end end return d end
function getKillRankLoseLeftNums(a,b)local c=a:getKillRankLoseNationalByData(b).rank local d=0 for e,f in pairs(c)do if not f.is_dead then d=d+1 end end return d end
function getKillRankListViewTab(a,b)local c=a:getKillRankWinNationalByData(b).rank local d=a:getKillRankLoseNationalByData(b).rank local e=math.max(g.util:getTblLen(c),g.util:getTblLen(d))local f={}for h=1,e do if not f[h]then f[h]={}end if c[h]then table.insert(f[h],c[h])else table.insert(f[h],{})end if d[h]then table.insert(f[h],d[h])else table.insert(f[h],{})end end return f end
function isLeader(a)local b=g.mainData.userdata.pid local c=g.mainData.userdata.server_id local d=a:getInfo().user if d.leader_pid==b and d.leader_server_id==c then return true end return false end
function goCityInfo(a,b)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_GET_CITY_INFO,function(a,c)g.moduleManager.open(g.panelNameConst.nationalWarCityInfoPopPanel,{static_data=b,city_info=a})end,{b.id})end
function csDeclare(a,b)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_ATTACK,function(c,d)if c=="time error"then g.alertSuspend:showAlert(lang"translate_2787")return end if c=="max"then g.alertSuspend:showAlert(lang"translate_2788")return end if c=="same"then g.alertSuspend:showAlert(lang"translate_2789")return end g.alertSuspend:showAlert(lang"translate_2790")local e=a:getInfo()local f=a:getMyCityInfo().city_id local h=g.mainData.nationalWarData:getDbCityData()[f].is_start>0 and true or false if(not h)and f~=tonumber(b.id)then if e.allCity[tonumber(f)].declaring==1 then e.allCity[tonumber(f)].battling=0 e.allCity[tonumber(f)].can_declare=1 e.allCity[tonumber(f)].can_defend=0 e.allCity[tonumber(f)].city_id=f e.allCity[tonumber(f)].declaring=0 e.allCity[tonumber(f)].defending=0 e.allCity[tonumber(f)].enemy=1 e.allCity[tonumber(f)].declare_member_num=e.allCity[tonumber(f)].declare_member_num-1 end if e.allCity[tonumber(f)].defending==1 then e.allCity[tonumber(f)].battling=0 e.allCity[tonumber(f)].can_declare=0 e.allCity[tonumber(f)].can_defend=1 e.allCity[tonumber(f)].city_id=f e.allCity[tonumber(f)].declaring=0 e.allCity[tonumber(f)].defending=0 e.allCity[tonumber(f)].enemy=1 e.allCity[tonumber(f)].defend_member_num=e.allCity[tonumber(f)].defend_member_num-1 end end e.allCity[tonumber(b.id)].battling=0 e.allCity[tonumber(b.id)].can_declare=0 e.allCity[tonumber(b.id)].can_defend=0 e.allCity[tonumber(b.id)].city_id=b.id e.allCity[tonumber(b.id)].declaring=1 e.allCity[tonumber(b.id)].defending=0 e.allCity[tonumber(b.id)].enemy=0 e.allCity[tonumber(b.id)].declare_member_num=e.allCity[tonumber(b.id)].declare_member_num+1 e.user.city_id=b.id a:setInfo(e)sendNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,{city_id=b.id})end,{b.id})end
function csDefend(a,b)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_DEFEND,function(c,d)if c=="time error"then g.alertSuspend:showAlert(lang"translate_2791")return end if c=="max"then g.alertSuspend:showAlert(lang"translate_2792")return end if c=="same"then g.alertSuspend:showAlert(lang"translate_2793")return end g.alertSuspend:showAlert(lang"translate_2794")local e=a:getInfo()local f=a:getMyCityInfo().city_id local h=g.mainData.nationalWarData:getDbCityData()[f].is_start>0 and true or false if(not h)and f~=tonumber(b.id)then if e.allCity[tonumber(f)].declaring==1 then e.allCity[tonumber(f)].battling=0 e.allCity[tonumber(f)].can_declare=1 e.allCity[tonumber(f)].can_defend=0 e.allCity[tonumber(f)].city_id=f e.allCity[tonumber(f)].declaring=0 e.allCity[tonumber(f)].defending=0 e.allCity[tonumber(f)].enemy=1 e.allCity[tonumber(f)].declare_member_num=e.allCity[tonumber(f)].declare_member_num-1 end if e.allCity[tonumber(f)].defending==1 then e.allCity[tonumber(f)].battling=0 e.allCity[tonumber(f)].can_declare=0 e.allCity[tonumber(f)].can_defend=1 e.allCity[tonumber(f)].city_id=f e.allCity[tonumber(f)].declaring=0 e.allCity[tonumber(f)].defending=0 e.allCity[tonumber(f)].enemy=1 e.allCity[tonumber(f)].defend_member_num=e.allCity[tonumber(f)].defend_member_num-1 end end e.allCity[tonumber(b.id)].battling=0 e.allCity[tonumber(b.id)].can_declare=0 e.allCity[tonumber(b.id)].can_defend=0 e.allCity[tonumber(b.id)].city_id=b.id e.allCity[tonumber(b.id)].declaring=0 e.allCity[tonumber(b.id)].defending=1 e.allCity[tonumber(b.id)].enemy=0 e.allCity[tonumber(b.id)].defend_member_num=e.allCity[tonumber(b.id)].defend_member_num+1 e.user.city_id=b.id a:setInfo(e)sendNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,{city_id=b.id})end,{b.id})end
function csGetWorldLog(a,b)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_GET_WORLD_LOG,function(a,c)b(a)end,{})end
function csPersonalLog(a,b)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_GET_PERSONAL_LOG,function(a,c)b(a)end,{})end
function csEnterCountryWar(a)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_ENTER_COUNTRY_WAR,function(a,b)end,{})end
function csLeaveCountryWar(a)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_LEAVE_COUNTRY_WAR,function(a,b)end,{})end
function csGetBattleRecord(a,b,c)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_GET_BATTLE_RECORD,function(a,c)if a=="empty"then g.alertSuspend:showAlert(lang"translate_2795")return end if a=="time error"then g.alertSuspend:showAlert(lang"translate_2796")return end b(a)end,{c})end
function csGetBattleRecordInCity(a,b,c)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_GET_BATTLE_RECORD_IN_CITY,function(a,c)if a=="time error"then g.alertSuspend:showAlert(lang"translate_2796")return end if a=="empty"then g.alertSuspend:showAlert(lang"translate_2795")return end b(a)end,{c})end
function csGetKillRankByRecordId(a,b,c)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_GET_KILL_RANK_BY_RECORD_ID,function(a,c)b(a)end,{c})end
function csGetDamageRankByRecordId(a,b,c)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_GET_DAMAGE_RANK_BY_RECORD_ID,function(a,c)b(a)end,{c})end
function csGetCountryInfo(a,b)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_GET_COUNTRY_INFO,function(a,c)b(a)end,{})end
function csGetAllInfo(a)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_GETINFO,function(b,c)a:parseData(b)sendNotification(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE)end,{})end
function getCountryRank(a,b)local c=function(a,c)b(a)end g.network:sendMsg("countryWar.getCountryRank",c)end
function getDefendRank(a,b)local c=function(a,c)b(a)end g.network:sendMsg("countryWar.getDefendRank",c)end
function getDamageRank(a,b)local c=function(a,c)b(a)end g.network:sendMsg("countryWar.getDamageRank",c)end
function getKillRank(a,b)local c=function(a,c)b(a)end g.network:sendMsg("countryWar.getKillRank",c)end
function getRankListByType(a,b,c)if not a._rank_info then a._rank_info={}end if a._rank_info[b]then c(a._rank_info[b])return end local d=function(d)a._rank_info[b]=d or{{country_id=1,score=2211},{country_id=2,score=2212},{country_id=3,score=2213},{country_id=4,score=2214}}c(a._rank_info[b])end if b==1 then a:getCountryRank(d)elseif b==2 then a:getDamageRank(d)elseif b==3 then a:getKillRank(d)elseif b==4 then a:getDefendRank(d)end end
_B(_M,"clearRankInfo",111)
function getRewardPreviewByType(a,b)local c local d local e=""if b==1 then d=g.databaseManager.nationalWarGrouprewardReader e="group_reward"elseif b==2 then d=g.databaseManager.nationalWarPersonalrewardReader e="per_kill_reward"elseif b==3 then d=g.databaseManager.nationalWarPersonalrewardReader e="per_hurt_reward"elseif b==4 then d=g.databaseManager.nationalWarPersonalrewardReader e="per_defend_reward"end local f={}local h=d:getAllIds()for i,j in ipairs(h)do local k=d:getRowById(j)local l={}l.rank=k.rank l.reward=k[e]table.insert(f,l)end return f end
function regPushCallback(a)local b=function(b)a:onChatMessage(b)end g.network:regPushCallback("re.countrywar.chatMessage",b)end
function onChatMessage(a,b,...)local c=b.message.channel local d=a:t_manFullData(c)local e=a:getInfo().user.country_id if e~=b.user_info.country_id then return end if c==ChatConst.CHAT_TAB_WORLD then table.insert(a.worldData,b)sendNotification(g.nationalWarConst.NOTE_CHAT_RECEIVE_MAIN_MSG,{data=b,delete=d})else table.insert(a.privateData,b)a.privateChatRp=true end sendNotification(g.nationalWarConst.NOTE_NATIONALWARCHAT_MSG_CHANGE,{data=b,delete=d})end
function getWorldLastMsgs(a,b)local c=function(c,d)a.worldData=c b(c)end g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_GETWORLDLASTMSGS,c)end
function sendWorldMessage(a,b,c,d,e)if a.canSend~=true then g.alertSuspend:showAlert(lang"chat_30")return end local f=function(b,c)if b.error_code==10000 then a:restartTimer()if e then e(b)end elseif b.error_code==11111 then ptint(b.ban_end_time)end end g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_SENDWORLDMESSAGE,f,{b,c,d})end
function sendPersonMessage(a,b,c,d,e,f,h,i)if a.canSend~=true then g.alertSuspend:showAlert(lang"chat_30")return end local j=false local k=function(e,g)a:onSendPersonMessage(e,g,b,c,d,f,h)i(e)end g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_SENDPERSONMESSAGE,k,{b,c,d,e,true})end
function onSendPersonMessage(a,b,c,d,e,f,h,i)if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then a:restartTimer()local j=""if d then j=string.format(".S%s",d%10000)end local k={}local l={}local m={}local n=g.mainData.userdata m.type=f m.message=b.message m.channel=ChatConst.CHAT_TAB_PRIVATE l.uid=n.uid l.uname=n.uname l.channel=ChatConst.CHAT_TAB_PRIVATE l.utid=n.utid l.time=g.timeManager:getServerTime()l.vip=n.vip l.toName=h..j l.quality=g.mainData.herosData:getMajorHeroInfo():getQuality()l.toQuality=i l.dress_id=n.dress_id l.avatar_id=n.avatar_id l.server_id=n.server_id l.pid=n.pid l.title_id=g.mainData.playerTitleData:getMyTitle()k.message=m k.user_info=l local o=a:t_manFullData(ChatConst.CHAT_TAB_PRIVATE)table.insert(a.privateData,k)sendNotification(g.nationalWarConst.NOTE_NATIONALWARCHAT_MSG_CHANGE,{data=k,delete=o})elseif b.error_code==ChatConst.CHAT_ERRCODE_BAN then g.alertSuspend:showAlert(lang"chat_21")a:startBan(b.ban_end_time)elseif b.error_code==ChatConst.CHAT_ERRCODE_OFFLINE then g.alertSuspend:showAlert(lang"chat_22")elseif b.error_code==ChatConst.CHAT_ERRCODE_BLACKNAME then g.alertSuspend:showAlert(lang"chat_23")elseif b.error_code==ChatConst.CHAT_ERRCODE_ILLEGAL then g.alertSuspend:showAlert(lang"chat_24")elseif b.error_code==ChatConst.CHAT_ERRCODE_NONAME then g.alertSuspend:showAlert(lang"chat_25")end end
function chatMessage(a,b)local c=function(a,c)b(a)end g.network:sendMsg(g.netConst.SC_NATIONAL_WAR_CHATMESSAGE,c)end
_B(_M,"restartTimer",4327,"chatLimit",102,"t_manFullData",6080,"t_toMultiTxtTable",8279)
function getFormationInfo(a,b,c,d)local e=function(b,c)a:onGetOtherPositionInfo(b,c)d(b)end g.network:sendMsg("countryWar.getFormationInfo",e,{b,c})end
_B(_M,"onGetOtherPositionInfo",5139)
function userAttack(a,b,c,d,e)local f=function(a,b)local c={}c.fightReport=a local f=g.mainData.herosData:getMajorHeroInfo()c.myInfo={name=g.mainData.userdata.uname,fc=g.mainData.userdata.fc,htid=g.mainData.userdata.utid,quality=f:getQuality()}c.oppoInfo={name=d.uname,fc=d.fight_force,htid=d.utid,quality=d.quality}g.battleManager:creatFight(g.fightConst.COPY_FRIEND,c)e(a)end g.network:sendMsg("countryWar.userAttack",f,{b,c})end
function csAdjustPosition(a,b,c,d,e,f,h,i,j)g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_ADJUSTPOSITION,function(a,b)if a=="pos error"then g.alertSuspend:showAlert(lang"translate_2913")return end if a=="not leader"then g.alertSuspend:showAlert(lang"translate_2914")return end if a=="start city"then g.alertSuspend:showAlert(lang"translate_2908")return end if a=="ok"then j(a)end end,{b,c-1,d,e,f-1,h,i})end end)
_R("game/modules/nationalWar/chat/NationalWarChatItem",function(...) module(...,_SM"chat.ChatItem",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
function ctor(a,b)super.ctor(a,b)a.proxy=NationalWarProxy:ins()end
function setData(a,b)
local c=b.user_info
local d=b.message
local e=HeadIcon:new()
local f={
utid=c.utid,
size=70,
quality=c.quality,
fashionId=c.dress_id,
frameId=c.avatar_id,
title_id=c.title_id,
}
e:setData(f)
a:addUserHead(e)
if c.uid==g.mainData.userdata.uid then
a.profilePnl:setTouchEnabled(false)
else
a.profilePnl:setTouchEnabled(true)
a.profilePnl:addTouchEventListener(
function(a,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.nationalWarPlayerInfoPanel,{npcData={extra=b.user_info},heroInfo=b})
end
end
)
end
local h={}
local i={}
local j=""
if c["server_id"]then
j=string.format(".S%s",c["server_id"]%10000)
end
i.type=RichTextConst.TYPE_NORMAL_TEXT
if c.uid==g.mainData.userdata.uid then
if a.proxy.channel==CHATCONST.CHAT_TAB_PRIVATE then
i.text=string.format(lang("chat_1"),c.toName)
i.color=ccc3(g.qualityColourConst.getColourByQualityId(c.toQuality))
else
i.text=c.uname..j
i.color=ccc3(g.qualityColourConst.getColourByQualityId(c.quality))
end
else
i.text=c.uname..j
i.color=ccc3(g.qualityColourConst.getColourByQualityId(c.quality))
end
if a.proxy:getInfo().user.leader_pid==c.pid and a.proxy:getInfo().user.leader_server_id==c.server_id then
i.text=i.text..lang("translate_2906")
end
table.insert(h,i)
if c.vip~=0 then
local k={}
local l=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-2)
l:setText(c.vip)
l:setPosition(ccp(56-l:getWidth()/2,2))
a.VIPComp=a:createVIPComp()
a.VIPComp:addChild(l)
k={
type=RichTextConst.TYPE_CUSTOM,
node=a.VIPComp
}
table.insert(h,k)
end
local m={type=RichTextConst.TYPE_NORMAL_TEXT,text=":"}
table.insert(h,m)
local n,o
if d.type==CHATCONST.NORMAL_MSG then
n=ChatProxy:t_toMultiTxtTable(d.message)
for p,q in ipairs(n)do
if q.type==1 then
local r={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=q.cont
}
table.insert(h,r)
elseif q.type==2 then
local s={
type=RichTextConst.TYPE_CUSTOM,
node=g.richTextUtil:createExpressionById(q.cont,30)
}
table.insert(h,s)
end
end
else
n=d.message
if d.type==CHATCONST.VOICE_MSG then
local t={
type=g.modelConst.MT_NORMALEFFECT,
motion_id="yuyin",
path="chat/"
}
o=g.baseJsonUI:new("UI_chat_voiceComp")
a.bubleImg=o:getUIByName("Image_buble")
a.voiceTimeLab=o:getUIByName("Label_time")
a.voiceTimeLab:setText(string.format(lang("chat_2"),math.floor(n.time/1000)))
a.yuyinArma=g.actionDisplayManager:getActionSprite(t)
a.bubleImg:addNode(a.yuyinArma)
a.yuyinArma:setPosition(ccp(POSCONST.YUYINFRAME.x,POSCONST.YUYINFRAME.y))
a.yuyinArma:setAnchorPoint(0,0)
a.yuyinArma:playArmature("stop")
local function u(b,c)
if c==TOUCH_EVENT_ENDED then
a:voiceBubleHandler(1,n.id)
end
end
a.bubleImg:addTouchEventListener(u)
local v={
type=RichTextConst.TYPE_CUSTOM,
node=o
}
table.insert(h,v)
elseif d.type==CHATCONST.BATTLE_MSG then
local w=string.format("[%s VS %s]",n.myInfo.name,n.friendInfo.name)
local x={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=w
}
table.insert(h,x)
local y=ImageView:create()
y:loadTexture(string.format("%sbutton/public_button_chakanzhanbao.png",g.resPathConst.PublicSource))
y:setAnchorPoint(ccp(0,0))
y:setTouchEnabled(true)
local z=function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
y:setScale(1.1)
elseif c==TOUCH_EVENT_ENDED then
y:setScale(1)
a.proxy.network:sendMsg(g.netConst.CS_BATTLE_GETRECORD,function(a)g.battleManager:playRoyalCityFightReport(a,n)end,{n.fightReportId})
elseif c==TOUCH_EVENT_CANCELED then
y:setScale(1)
end
end
y:addTouchEventListener(z)
local A={
type=RichTextConst.TYPE_CUSTOM,
node=y
}
table.insert(h,A)
elseif d.type==CHATCONST.ENVELOPE_MSG then
local B
o=g.baseJsonUI:new("UI_chat_envelopeComp")
local C=o:getUIByName("Image_buble")
local D={}
B={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=n.message
}
table.insert(D,B)
local E=Button:create()
E:loadTextureNormal(string.format("%sbutton/public_button_qianghongbao.png",g.resPathConst.PublicSource))
local function F(b,c)
if c==TOUCH_EVENT_ENDED then
EnEnvelopeProxy:openEnvelope(n.eid,a.proxy.channel)
end
end
E:addTouchEventListener(F)
B={
type=RichTextConst.TYPE_CUSTOM,
node=E
}
table.insert(D,B)
local G={fontSize=22}
a.envelopeText=g.richTextUtil:createRichTextFromTable(D,nil,G)
local H=a.envelopeText:getContentSize()
local I={}
if H.width<=300 then
I={width=H.width,height=H.height}
else
I={width=300,height=56}
a.envelopeText:setSize(CCSizeMake(I.width,I.height))
a.envelopeText:ignoreContentAdaptWithSize(false)
end
a.envelopeText:setAnchorPoint(ccp(0,0.5))
a.envelopeText:setPosition(ccp(78,0))
C:addChild(a.envelopeText)
C:setSize(CCSizeMake(90+I.width,70))
local J={
type=RichTextConst.TYPE_CUSTOM,
node=o
}
table.insert(h,J)
end
end
local K={fontSize=22}
a.text=g.richTextUtil:createRichTextFromTable(h,nil,K)
a.panel:addChild(a.text)
a.text:setAnchorPoint(ccp(0,0.5))
a.text:setPosition(ccp(POSCONST.MSG.x,POSCONST.MSG.y))
end end)
_R("game/modules/nationalWar/chat/NationalWarChatMainComponent",function(...) module(...,_SU"BaseUI",_PS)
ChatProxy=_RM("chat.ChatProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChatMainItem=_RM"chat.ChatMainItem"
FrameRate=60
_B(_M,"ctor",4971,"initUI",819,"initComp",7522,"onReceiveMainMSG",7558,"onOpenClosePanel",2,"createInstance",248,"dispose",993)
function regNote(a)
regNotification(g.nationalWarConst.NOTE_CHAT_RECEIVE_MAIN_MSG,a.onReceiveMainMSG,a)
end
function removeNote(a)removeNotification(g.nationalWarConst.NOTE_CHAT_RECEIVE_MAIN_MSG,a)end end)
_R("game/modules/nationalWar/chat/NationalWarChatPanel",function(...) module(...,_SU"BasePanel",_PS)NationalWarProxy=_RM"nationalWar.NationalWarProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ChatItem=_RM"nationalWar.chat.NationalWarChatItem"TabButtonList=require"ui.TabButtonList"RichTextConst=g.richTextConst ChatConst=g.chatConst CHAT_INPUT_LIMIT=ChatConst.CHAT_INPUT_LIMIT INPUTBGCONST1={x=10,y=5,w=300,h=48}INPUTBGCONST2={x=140,y=5,w=200,h=48}PERSONALNAMELABELCONST={x=269,y=55}INPUTBOXCONST1={x=5,y=4,w=INPUTBGCONST1 .w-10,h=40}INPUTBOXCONST2={x=5,y=4,w=INPUTBGCONST2 .w-10,h=40}
_B(_M,"dispose",993)
function ctor(a,b,c)super.ctor(a,b,c)a.initData=c or{channel=ChatConst.CHAT_TAB_WORLD}a.proxy=NationalWarProxy:ins()a.proxy:getWorldLastMsgs(function()a:initPanel()a:initComp()a:addNote()end)end
function addNote(a)regNotification(g.noteConst.CHAT_ADD_FACE,a.onAddFace,a)regNotification(g.nationalWarConst.NOTE_NATIONALWARCHAT_MSG_CHANGE,a.onNoteReceived,a)end
function removeNote(a)removeNotification(g.nationalWarConst.NOTE_NATIONALWARCHAT_MSG_CHANGE,a)removeNotification(g.noteConst.CHAT_ADD_FACE,a)end
_B(_M,"onNoteReceived",6604,"onAddFace",6167,"reOpen",4782,"initPanel",4744)
function initComp(a)a.worldBtn=a.panel:getUIByName"Button_world"a.privateBtn=a.panel:getUIByName"Button_private"a.worldRP=a.panel:getUIByName"Image_worldRP"a.privateRP=a.panel:getUIByName"Image_privateRP"a.worldRP:setVisible(false)a.privateRP:setVisible(true)a.voiceBtn=a.panel:getUIByName"Button_voice"a.voiceBtn:setVisible(false)a.expressionBtn=a.panel:getUIByName"Button_expression"a.sendBtn=a.panel:getUIByName"Button_send"a.titleLab=a.panel:getUIByName"Label_title"a.voicePnl=a.panel:getUIByName"Panel_voice"a.startSpeakBtn=a.panel:getUIByName"Button_startSpeak"a.inputPnl=a.panel:getUIByName"Panel_input"a.inputBgImg=a.panel:getUIByName"Image_inputBg"a.privateNameLab=a.panel:getUIByName"Label_privateName"g.util.addLabelStrokeHex(a.titleLab,"000000",1)a.expressionBtn:enableTitleStroke(ccc3(0,0,0),1,true)a.sendBtn:enableTitleStroke(ccc3(0,0,0),1,true)a.worldBtn:setTitleOffsetPosition(ccp(0,5))a.privateBtn:setTitleOffsetPosition(ccp(0,5))local b=a.panel:getUIByName"ListView_content"b:setDirection(1)b:setTouchEnabled(true)b:setBounceEnabled(true)b:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_MOVED then if b:getScrollToPercentVertical()<100 then a.autoMove=false else a.autoMove=true end end end)local c=g.config if g.layerManager.is_need_selfAdaptation_bg then local d=c.visibleSize.height local e=d*g.layerManager.selfAdaptation_scaleX b:setSize(CCSize(c.visibleSize.width,e-121))else b:setSize(CCSize(c.visibleSize.width,c.visibleSize.height-121))end a.chatContentLVA=ListViewWithBaseCellAdapter:new()a.chatContentLVA:regUI(b,ChatItem,80,5,1,g.config.fixSize.width,0)local f={}f.x,f.y=a.voicePnl:getPosition()a.voicePnl:setPosition(ccp(f.x-1136,f.y))a.channelIdToButton={}a.channelIdToButton[ChatConst.CHAT_TAB_WORLD]=a.worldBtn a.channelIdToButton[ChatConst.CHAT_TAB_PRIVATE]=a.privateBtn a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local h={}h[a.worldBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_WORLD)end h[a.privateBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_PRIVATE)end a.tabButtons:setAllDefaultSound()a.tabButtons:setButtons(h)a.tabButtons:setDefaultSelect(a.channelIdToButton[a.initData.channel])a:tabsBtnHandler(a.initData.channel)a.voiceShader={}local function i(b,c)if c==TOUCH_EVENT_BEGAN then a.startSpeakBtn:setColor(ccc3(0x66,0x66,0x66))a.voiceShader.panel=g.baseJsonUI:new"UI_chat_voiceShader"a.panel:addChild(a.voiceShader.panel)a.voiceShader.recordPnl=a.voiceShader.panel:getUIByName"Panel_record"a.voiceShader.cancelPnl=a.voiceShader.panel:getUIByName"Panel_cancel"a.voiceShader.cancelPnl:setVisible(false)AudioEngine.pauseAllAudio()g.recordUtil.startRecord()a.voiceShader.volumeSprite=CCSprite:create(string.format("%schat/chat_volume.png",g.resPathConst.UiSource))a.voiceShader.volumeBar=a:createProgressBar(a.voiceShader.volumeSprite,0)a.voiceShader.volumeBar:setPosition(ccp(136,100))a.voiceShader.recordPnl:addNode(a.voiceShader.volumeBar)a.volumeTimer=g.timerManager:addTimer(.2,function(...)a:refreshVolume()end,nil,0,nil,nil,0)elseif c==TOUCH_EVENT_MOVED then local d=tolua.cast(b:getTouchMovePos(),"CCPoint")if a.startSpeakBtn:hitTest(d)and a.startSpeakBtn:clippingParentAreaContainPoint(d)then a.voiceShader.cancelPnl:setVisible(false)a.voiceShader.recordPnl:setVisible(true)else a.voiceShader.cancelPnl:setVisible(true)a.voiceShader.recordPnl:setVisible(false)end elseif c==TOUCH_EVENT_ENDED then a:recordEndHandler()local e,f=g.recordUtil.stopRecord(true,function(b,c,d)if tonumber(b)==0 and tonumber(c.ret)==0 then local e={time=d,id=c.id}if a.channel==ChatConst.CHAT_TAB_WORLD then a.proxy:sendWorldMessage(ChatConst.VOICE_MSG,e)elseif a.channel==ChatConst.CHAT_TAB_PRIVATE then if a.initData.toName then a.proxy:sendPersonMessage(ChatConst.VOICE_MSG,e,a.initData.toName,a.initData.quality,a.initData.server_id)else g.alertSuspend:showAlert(lang"chat_6")end end else g.alertSuspend:showAlert(lang"chat_7")return end end)AudioEngine.resumeAllAudio()elseif c==TOUCH_EVENT_CANCELED then a:recordEndHandler()g.recordUtil.stopRecord(false)AudioEngine.resumeAllAudio()end end a.startSpeakBtn:addTouchEventListener(i)end
function tabsBtnHandler(a,b)a.channel=b local c,d if b==ChatConst.CHAT_TAB_WORLD then c=a.proxy.worldData d=string.format(lang"translate_2819",a.proxy:getMyNationalName())elseif b==ChatConst.CHAT_TAB_PRIVATE then a.proxy.privateChatRp=false c=a.proxy.privateData d=lang"chat_11"end a.proxy.channel=b a.autoMove=true a.titleLab:setText(string.format(lang"chat_12",d))a.privateRP:setVisible(a.proxy.privateChatRp)a:refreshInputComp()a.chatContentLVA:setDataAndJumpToPercent(c,100)end
_B(_M,"refreshInputComp",8404,"createTabEvent",7631,"createTabSound",4874,"sendHandler",7840,"voiceBtnHandler",8253,"recordEndHandler",5365,"setTouchPriorityForSelf",3737,"createProgressBar",5292,"refreshVolume",2441)
function getName(a)return g.panelNameConst.nationalWarChatPanel end end)
_R("game/modules/nationalWar/chat/NationalWarPlayerInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
HeadIcon=_RU"headIcon.headIcon"
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=NationalWarProxy:ins()
a.data=c
a.npcData=a.data.npcData
a.heroInfo=a.data.heroInfo
a.extra=a.data.npcData["extra"]
a.uid=a.extra["uid"]
a:initPanel()
a:setData(c)
a:setOutSideClose(true)
end
_B(_M,"initPanel",8207,"setData",7687,"setUserHead",6659)
function createTabEvent(a)
local b={}
b["Button_chat"]=function()
g.moduleManager.open(g.panelNameConst.nationalWarChatPanel,{server_id=a.extra.server_id,channel=g.chatConst.CHAT_TAB_PRIVATE,toName=a.extra.uname,quality=a.extra.quality,uid=a.extra.uid,pid=a.extra.pid})a:close()
end
b["Button_arrangement"]=function()
local b=function()a:close()end
a.proxy:getFormationInfo(a.extra.server_id,a.extra.pid,b)end
b["Button_invite"]=function()
local b=function()a:close()end
a.proxy:userAttack(a.extra.server_id,a.extra.pid,a.extra,b)
end
return b
end
_B(_M,"createTabSound",4374)
function getName(a)return g.panelNameConst.nationalWarPlayerInfoPanel end
_B(_M,"dispose",965) end)
_R("game/modules/nationalWar/cityInfo/NationalWarCityInfoListNationItem",function(...) module(...,_SU"BaseListViewCell",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
_B(_M,"ctor",980)
function setData(a,b)
super.setData(a,b)
a.proxy=NationalWarProxy:ins()
a.data=b
local c=a.proxy:getNationalDbDataByNationalId(a.data.id)[4]
if c then
a.image_national_name:loadTexture(string.format(g.resPathConst.PublicSourceIcon.."%s.png",c))
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_declaregroup")
a:addChild(a.panel)
a.image_national_name=a.panel:getUIByName("Image_national_name")
end
_B(_M,"dispose",224) end)
_R("game/modules/nationalWar/cityInfo/NationalWarCityInfoMember",function(...) module(...,_SU"BaseUI",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
TouchSprite=_RU"touchSprite.TouchSprite"
_B(_M,"loadRes",620,"removeRes",629)
function ctor(a,b)
super.ctor(a)
a.data=b
a.proxy=NationalWarProxy:ins()
a.touchBgSmall=TouchSprite:new({creater=function()
return CCLayerColor:create(ccc4(255,0,0,0),200,200)
end})
a.touchBgSmall:ignoreAnchorPointForPosition(false)
a.touchBgSmall:setAnchorPoint(ccp(0,0))
a.touchBgSmall:setTouchSpritePriority(-3)
a:addChild(a.touchBgSmall)
a.touchBgSmall:setPosition(ccp(0,0))
a._ui_layer=TouchGroup:create()
a:addChild(a._ui_layer,4)
a._ui_layer:setTouchPriority(-9)
a:loadRes()
a:addNoter()
a:initLayout()
a:refreshUI()
a:setExchange("init")
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_arenaPlayer")
a.panel:setTouchEnabled(true)
a._ui_layer:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_inforBg=a.panel:getUIByName("Image_inforBg")
a.image_nameBg=a.panel:getUIByName("Image_nameBg")
a.panel_location=a.panel:getUIByName("Panel_location")
a.panel_texiao=a.panel:getUIByName("Panel_texiao")
a.panel_click=a.panel:getUIByName("Panel_click")
a.panel_none_player=a.panel:getUIByName("Panel_none_player")
a.label_playerName=a.panel:getUIByName("Label_playerName")
a.image_none_addbg=a.panel:getUIByName("Image_none_addbg")
a.image_non_add=a.panel:getUIByName("Image_non_add")
g.util:shader(a.image_none_addbg,1,true)
g.util:shader(a.image_non_add,1,true)
a.label_member_index=a.panel:getUIByName("Label_positionNum")
a.label_fight_force=a.panel:getUIByName("Label_fight_num")
a.button_adjust=a.panel:getUIByName("Button_adjust")
a.image_adjust=a.panel:getUIByName("Image_adjustBg")
a.image_adjust:setPosition(ccp(a.image_adjust:getPositionX()-60,a.image_adjust:getPositionY()-60))
a.image_xuanzhong=a.panel:getUIByName("Image_xuanzhong")
g.uiEffectUtil:playFloat(a.image_xuanzhong,ccp(0,-20),ccp(0,20),1)
a.image_xuanzhong:setPosition(ccp(a.image_xuanzhong:getPositionX()-15,a.image_xuanzhong:getPositionY()))
a.panel_effect=a.panel:getUIByName("Panel_effect")
g.uiEffectUtil:playArmature("nationalwar_TX_xuanzhong","nationalwar_TX_xuanzhong",ccp(0,0),1,a.panel_effect)
a.panel_effect:setPosition(ccp(a.panel_effect:getPositionX()-20,a.panel_effect:getPositionY()+70))
a.button_adjust:setVisible(false)
a.image_adjust:setVisible(false)
a.image_xuanzhong:setVisible(false)
a.panel_effect:setVisible(false)
end
function refreshUI(a)
a.panel_none_player:setVisible(true)
a.image_inforBg:setVisible(false)
a.image_nameBg:setVisible(false)
if a.data then
a.image_inforBg:setVisible(true)
a.image_nameBg:setVisible(true)
a.panel_none_player:setVisible(false)
a:removeHeroSprite()
local b=a:getMotionId(a.data.member_info)
if b then
local c={type=g.modelConst.MT_NPC,motion_id=b,npcData={}}
a._hero_sprite=g.actionDisplayManager:getActionSprite(c)
a._hero_sprite:setScale(0.75*0.85)
a.panel_location:addNode(a._hero_sprite)
end
local d=""
if a.proxy:getInfo().user.leader_pid==a.data.member_info.pid and a.proxy:getInfo().user.leader_server_id==a.data.member_info.server_id then
d=lang("translate_2906")
end
local e=string.format("%s.s%s",a.data.member_info.uname,a.data.member_info.server_id%10000)
a.label_playerName:setText(e..d)
a.label_member_index:setText(lang("ui_71")..a.data.member_index..lang("ui_1592"))
a.label_fight_force:setText(a.data.member_info.fight_force)
end
end
_B(_M,"getMotionId",6030)
function memberClick(a)
if not a.proxy:isLeader()then
g.alertSuspend:showAlert(lang("translate_2907"))
return
end
if g.mainData.nationalWarData:getNationalWarCityId()>=22 then
g.alertSuspend:showAlert(lang("translate_2908"))
return
end
local b=g.mainData.nationalWarData:getExchangeFirstInfo()
if not b then
g.mainData.nationalWarData:setExchangeFirstInfo(a.data)
else
g.mainData.nationalWarData:setExchangeSecInfo(a.data)
end
sendNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_LIST_FIRST,a.data)
end
function onLeaderResortList(a,b)
if not a.data then
return
end
local c=b.data
a:setExchangeUI(c)
end
function setExchangeUI(a,b,c)
if not a.data then
return
end
local d=g.mainData.nationalWarData:getExchangeFirstInfo()
if a.data.member_info.server_id==d.member_info.server_id and a.data.member_info.pid==d.member_info.pid then
a.image_adjust:setVisible(false)
a.image_xuanzhong:setVisible(true)
a.panel_effect:setVisible(true)
a.panel_click:setTouchEnabled(false)
else
a.image_adjust:setVisible(true)
a.image_xuanzhong:setVisible(false)
a.panel_effect:setVisible(false)
a.panel_click:setTouchEnabled(true)
end
local e=g.mainData.nationalWarData:getExchangeSecInfo()
if e and c~="init"and e.member_index==a.data.member_index then
local f=string.format("%s.s%s",d.member_info.uname,d.member_info.server_id%10000)
local h=d.member_index
local i=d.member_info.server_id
local j=d.member_info.pid
local k=string.format("%s.s%s",e.member_info.uname,e.member_info.server_id%10000)
local l=e.member_index
local m=e.member_info.server_id
local n=e.member_info.pid
local o=string.format(lang("translate_2909"),f,h,k,l)
g.alertManager:showAlerTips("functionKey_national_war_exchange",o,function()
a.proxy:csAdjustPosition(a.data.city_id,h,i,j,l,m,n,function(b)
a:onAdjustPositionSuccess(h,l)
end)
end,function()end,lang("friend_20"),false)
end
end
function onAdjustPositionSuccess(a,b,c)
sendNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESET_LIST,{pos1=b,pos2=c})
end
function setExchange(a,b)
local c=g.mainData.nationalWarData:getExchangeFirstInfo()
if not c then
return
end
a:setExchangeUI(c,b)
end
function noNemberClick(a)g.alertSuspend:showAlert(lang("translate_2761"))end
function onClearResortList(a)
if not a.data then
return
end
a.image_xuanzhong:setVisible(false)
a.panel_effect:setVisible(false)
a.image_adjust:setVisible(false)
a.panel_click:setTouchEnabled(true)
end
function addNoter(a)
if not hasNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_LIST_FIRST,a)then
regNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_LIST_FIRST,a.onLeaderResortList,a)
end
if not hasNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_CLEAR,a)then
regNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_CLEAR,a.onClearResortList,a)
end
end
function removeNoter(a)
if hasNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_LIST_FIRST,a)then
removeNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_LIST_FIRST,a)
end
if hasNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_CLEAR,a)then
removeNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_CLEAR,a)
end
end
_B(_M,"createTabEvent",4208,"createTabSound",3385,"removeHeroSprite",3190,"createInstance",198)
function dispose(a)
a.proxy=nil
a.data=nil
a.panel=nil
a:removeNoter()
a:removeHeroSprite()
a:removeRes()
super.dispose(a)
end end)
_R("game/modules/nationalWar/cityInfo/NationalWarCityInfoMemberListCell",function(...) module(...,_SU"BaseListViewCell",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
function ctor(a)
a:initLayout()
a.proxy=NationalWarProxy:ins()
super.ctor(a)
end
function setData(a,b,c)
super.setData(a,b,c)
if not b then
return
end
a.data=b
if c%2==0 then
a.bg:setVisible(false)
else
a.bg:setVisible(true)
end
a["label_memberNumsel_".. 1]:setVisible(false)
a["label_memberNumsel_".. 1]:setVisible(true)
local d=a.data.member_index
local e=a.data.member_info.uname
local f=a.data.member_info.server_id%10000
local g=a.data.member_info.fight_force
local h=""
if a.proxy:getInfo().user.leader_pid==a.data.member_info.pid and a.proxy:getInfo().user.leader_server_id==a.data.member_info.server_id then
h=lang("translate_2906")
end
a["label_memberNumsel_".. 1]:setText(string.format("%s.(s%s)%s",d,f,e..h))
a["Label_fighting".. 1]:setText(string.format(lang("translate_2762"),g))
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_cityMaim_del")
a:addChild(a.panel)
a.bg=a.panel:getUIByName("Image_bg")
a["label_memberNumsel_".. 1]=a.panel:getUIByName("Label_memberNumsel_".. 1)
a["Label_fighting".. 1]=a.panel:getUIByName("Label_fighting".. 1)
end
_B(_M,"dispose",224) end)
_R("game/modules/nationalWar/cityInfo/NationalWarCityInfoPageItem",function(...) module(...,_SU"BaseListViewCell",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSizeMake(70,70))
a:setTouchEnabled(true)
a.proxy=NationalWarProxy:ins()
a.panel=g.baseJsonUI:new("UI_national_war_arenaPageIcon")
a:addChild(a.panel)
a.img_bg=a.panel:getUIByName("Image_bg")
a.img_bg2=a.panel:getUIByName("Image_bg2")
a.lb_page=a.panel:getUIByName("Label_page")
a.panel:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
sendNotification(g.nationalWarConst.NATIONAL_WAR_CITY_PAGE_CHOOSE,{index=a.index,data=a.data})
a:cellSelectedBySelf()
end
end)
end
_B(_M,"setData",4027,"setSelected",4342,"cancelSelected",4340) end)
_R("game/modules/nationalWar/cityInfo/NationalWarCityInfoPopPanel",function(...) module(...,_SU"BasePanel",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
NationalWarCityInfoListNationItem=_RM"nationalWar.cityInfo.NationalWarCityInfoListNationItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
NationalWarCityInfoMemberListCell=_RM"nationalWar.cityInfo.NationalWarCityInfoMemberListCell"
function ctor(a,b,c)
super.ctor(a)
a.proxy=NationalWarProxy:ins()
a.data=c
a:setOutSideClose(true)
a:initLayout()
a:setData()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_cityMain")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_city_type=a.panel:getUIByName("Label_city_type")
a.label_citynum=a.panel:getUIByName("Label_citynum")
a.image_city=a.panel:getUIByName("Image_city")
a.label_title=a.panel:getUIByName("Label_title")
a.label_belongcity_name=a.panel:getUIByName("Label_belongcity_name")
a.label_citystate_name=a.panel:getUIByName("Label_citystate_name")
a.label_cityhold_num=a.panel:getUIByName("Label_cityhold_num")
a.label_declaration=a.panel:getUIByName("Label_declaration")
a.label_rewardItem=a.panel:getUIByName("Label_rewardItem")
a.label_jifenNum=a.panel:getUIByName("Label_jifenNum")
a.button_list_del=a.panel:getUIByName("Button_list_del")
a.label_memberNum_noplayer=a.panel:getUIByName("Label_memberNum_noplayer")
a.label_memberNum_enemy=a.panel:getUIByName("Label_memberNum_enemy")
a.list_group_flag=a.panel:getUIByName("ListView_group_flag")
a.panel_list=a.panel:getUIByName("Panel_list")
a.list_listplayer=a.panel:getUIByName("ListView_listplayer")
end
function setData(a)
local b=a.data.static_data
local c=a.data.city_info
a.label_title:setText(b.city_name)
a.label_city_type:setText(b.quality_name)
a.label_citynum:setText(b.power_value..lang("translate_2766"))
a.image_city:loadTexture(string.format("gameImage/nation_warCity/%s.png",b.pic_big))
a.label_rewardItem:setText(g.util:getTblLen(b.minute_reward2)>0 and((b.minute_reward2[1][3]*6).."/"..(b.time_num2/3600*6)..lang("hour"))or("0/"..(b.time_num2/3600*6)..lang("hour")))
a.label_jifenNum:setText((b.minute_reward1*6).."/"..(b.time_num1/3600*6)..lang("hour"))
a.label_belongcity_name:setText(a.proxy:getNationalDbDataByNationalId(c.country_id)[2])
local d=a.proxy:getCityStateByCityId(b.id)
if d==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DECLARE then
a.label_citystate_name:setText(lang("ui_3475"))
elseif d==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING then
a.label_citystate_name:setText(lang("translate_2768"))
elseif d==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DEFEND then
a.label_citystate_name:setText(lang("ui_3480"))
elseif d==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING then
a.label_citystate_name:setText(lang("ui_3478"))
elseif d==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_FIGHTING then
a.label_citystate_name:setText(lang("translate_2771"))
else
a.label_citystate_name:setText(lang("translate_2772"))
end
local e=a.proxy:getNowNumByCityId(b.id)
local f=b.total_num
a.label_cityhold_num:setText(e.."/"..f)
local h=g.mainData.nationalWarData:getDbCityData()[b.id].is_start>0 and true or false
if h then
a.label_cityhold_num:setText(lang("ui_3468"))
end
a:setDeclareNational()
a:setMemberList()
end
function setMemberList(a)
local b=a.data.static_data.id
local c=a.proxy:getInfo().user.country_id
local d=a.data.city_info
a.label_memberNum_noplayer:setVisible(false)
a.label_memberNum_enemy:setVisible(true)
a.panel_list:setVisible(false)
a.button_list_del:setVisible(false)
a.label_memberNum_enemy:setVisible(false)
a.panel_list:setVisible(true)
a:initMemberListView()
local e={}
local f=a.proxy:getCityStateByCityId(b)
if f==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DECLARE or f==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING then
e=d.user_atk or{}
elseif f==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DEFEND or f==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING then
e=d.user_def or{}
else
e=d.user_def or{}
end
local h=g.mainData.nationalWarData:getDbCityData()[b].is_start>0 and true or false
if h then
e=d.user_def or{}
end
if#e<=0 then
a.label_memberNum_noplayer:setVisible(true)
return
end
a.button_list_del:setVisible(true)
local i=a.proxy:getCityPopInfoMemberListByCityId(b,d)
a.listViewMemberAdapter:resetData(i)
end
function setDeclareNational(a)
a:initNationalListView()
local b=a.data.static_data.id
local c=a.data.city_info
local d=c.declare_nation
local e={}
for f,g in pairs(d)do
table.insert(e,{id=g})
end
if#e<=0 then
a.label_declaration:setVisible(true)
return
end
a.label_declaration:setVisible(false)
a.listViewNationalAdapter:resetData(e)
end
function initNationalListView(a)
a.listViewNationalAdapter=ListViewWithBaseCellAdapter:new()
a.listViewNationalAdapter:regUI(a.list_group_flag,NationalWarCityInfoListNationItem,40,5,1,40,0)
end
function initMemberListView(a)
a.listViewMemberAdapter=ListViewWithBaseCellAdapter:new()
a.listViewMemberAdapter:regUI(a.list_listplayer,NationalWarCityInfoMemberListCell,24,5,1,24,0)
end
function getName(a)return g.panelNameConst.nationalWarCityInfoPopPanel end
function infoClick(a)
local b=a.data
g.moduleManager.open(g.sceneNameConst.nationalWarCityInfoScene,b,true)
a:close()
end
function createTabEvent(a)
local b={}
b["Button_list_del"]=function()a:infoClick()end
return b
end
function createTabSound(a)
local b={}
b["Button_list_del"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function removeMemberViewList(a)
if a.listViewMemberAdapter then
a.listViewMemberAdapter:dispose()
a.listViewMemberAdapter=nil
end
end
_B(_M,"removeNationViewList",2128)
function dispose(a)
a:removeMemberViewList()
a:removeNationViewList()
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/nationalWar/cityInfo/NationalWarCityInfoScene",function(...) module(...,_SU"BaseScene",_PS)NationalWarProxy=_RM"nationalWar.NationalWarProxy"ChatConst=_RC"ChatConst"PageNavigator=require"ui.PageNavigatorUI"ListViewWithPageNavigatorAdapter=require"ui.listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"NationalWarCityInfoPageItem=_RM"nationalWar.cityInfo.NationalWarCityInfoPageItem"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"NationalWarCityInfoListNationItem=_RM"nationalWar.cityInfo.NationalWarCityInfoListNationItem"NationalWarCityInfoMember=_RM"nationalWar.cityInfo.NationalWarCityInfoMember"time_str=nil
function ctor(a,b)super.ctor(a,b)a.time_str=nil a.static_city_data=b.static_data a.city_info=b.city_info g.mainData.nationalWarData:setNationalWarCityId(a.city_info.city_id)a.index=nil a.list=nil a.proxy=NationalWarProxy:ins()end
_B(_M,"sceneReady",228,"enterShow",2989)
function dataReady(a)a:initLayout()a:addNoter()a:sceneReady()a:refreshUI()end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_national_war_arena"a.panel:setTouchEnabled(false)a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a._panel_zhezhao=a.panel:getUIByName"Panel_zhezhao"a._image_info_bg=a.panel:getUIByName"Image_bgSmall2"a._btn_left=a.panel:getUIByName"Button_left"a._btn_right=a.panel:getUIByName"Button_right"a._btn_exit=a.panel:getUIByName"Button_exit"a._btn_exit:setVisible(false)a._btn_back=a.panel:getUIByName"Button_back"a._btn_right:setVisible(false)a._lb_city_name=a.panel:getUIByName"Label_bigCityName"a._lb_city_national_name=a.panel:getUIByName"Label_cityName"a._lb_my_national_name=a.panel:getUIByName"Label_groupName"a._lb_member=a.panel:getUIByName"Label_jifenNum2"a._lb_city_power=a.panel:getUIByName"Label_cityScore"a._lb_reward_item=a.panel:getUIByName"Label_rewardItem1"a._lb_score=a.panel:getUIByName"Label_jifenNum1"a._image_alliance_bg=a.panel:getUIByName"Image_allianceBg"a._label_alliance_tips=a.panel:getUIByName"Label_alliance_tips"g.util.addLabelStroke(a._label_alliance_tips,ccc3("0x6f","0x0","0x0"))a._image_xuanzhongbg=a.panel:getUIByName"Image_xuanzhongbg"a._label_xuanzhong_des=a.panel:getUIByName"Label_xuanzhong_des"g.util.addLabelStroke(a._label_xuanzhong_des,ccc3("0x0","0x0","0x0"))a._image_alliance_bg:setVisible(a.proxy:isLeader()and(a.city_info.city_id<22))a._image_xuanzhongbg:setVisible(false)g.util.addLabelStroke(a.panel:getUIByName"Label_exit_des",ccc3("0x0","0x0","0x0"))a.button_leftPage=a.panel:getUIByName"Button_leftPage"a.button_rightPage=a.panel:getUIByName"Button_rightPage"a._lb_period_time_title=a.panel:getUIByName"Label_failTime"a._lb_period_time=a.panel:getUIByName"Label_failTimeNum"a._page_list=a.panel:getUIByName"ListView_page"a._national_list=a.panel:getUIByName"ListView_group"for b=1,7 do a["nationalWarCityInfoMember"..b]=nil a["panel_position"..b]=a.panel:getUIByName("Panel_position"..b)end a.lay_bg_black=CCLayerColor:create(ccc4(0,0,0,128),g.config.designSize.width+500,g.config.designSize.height+1500)a.lay_bg_black:setPosition(ccp(-100,-500))a.lay_bg_black:setAnchorPoint(ccp(0,0))a._panel_zhezhao:addNode(a.lay_bg_black)a.lay_bg_black:setVisible(false)end
function initNationalListView(a)a.listViewNationalAdapter=ListViewWithBaseCellAdapter:new()a.listViewNationalAdapter:regUI(a._national_list,NationalWarCityInfoListNationItem,40,5,1,40,0)end
function initPageView(a)local b=a.static_city_data.id local c=a.proxy:getCityInfoMemberListByCityId(b,a.city_info)a.list=c a.button_leftPage:setVisible(false)a.button_rightPage:setVisible(false)if#c<=0 then return end a.button_leftPage:setVisible(true)a.button_rightPage:setVisible(true)a.pageNavigator=PageNavigator:new()a.pageNavigator:regUI(a.panel:getUIByName"Button_leftPage",a.panel:getUIByName"Button_rightPage",nil,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)a.page_listAdapter=ListViewWithPageNavigatorAdapter:new()a.page_listAdapter:regInfo(a._page_list,a.pageNavigator,7,NationalWarCityInfoPageItem,80,0)a.page_listAdapter:resetMoveTime(.05)a.page_listAdapter:setTouchEndSmoothMove(true)a.page_listAdapter:refreshData(c)a.index=1 a:setMember(c[a.index])g.util:performWithDelay(a,function(...)a.page_listAdapter:resetPage(1)a.page_listAdapter:selectedIndex(1,false)end,0)end
_B(_M,"pageViewChoose",2667)
function setMember(a,b)for c=1,7 do if a["nationalWarCityInfoMember"..c]then a["nationalWarCityInfoMember"..c]:removeFromParentAndCleanup(true)a["nationalWarCityInfoMember"..c]=nil end local d=b[c]a["nationalWarCityInfoMember"..c]=NationalWarCityInfoMember:new(d)a["panel_position"..c]:addNode(a["nationalWarCityInfoMember"..c])end end
function refreshUI(a)local b=a.static_city_data.id local c=a.proxy:getCityNationalIdByCityId(b)a._lb_city_name:setText(a.static_city_data.city_name)a._lb_city_national_name:setText(a.proxy:getNationalDbDataByNationalId(c)[2])a._lb_my_national_name:setText(a.proxy:getMyNationalName())a._lb_member:setText(string.format("%s/%s",a.proxy:getNowNumByCityId(b),a.static_city_data.total_num))local d=g.mainData.nationalWarData:getDbCityData()[b].is_start>0 and true or false if d then a._lb_member:setText(lang"ui_3468")end a._lb_city_power:setText(a.static_city_data.power_value)a._lb_reward_item:setText(g.util:getTblLen(a.static_city_data.minute_reward2)>0 and((a.static_city_data.minute_reward2[1][3]*6).."/"..(a.static_city_data.time_num2/3600*6)..lang"hour")or("0/"..(a.static_city_data.time_num2/3600*6)..lang"hour"))a._lb_score:setText((a.static_city_data.minute_reward1*6).."/"..(a.static_city_data.time_num1/3600*6)..lang"hour")a:setDeclareNational()a:initPeriodTimer()a:initPageView()end
function onLeaderResortListFirst(a,b)a.lay_bg_black:setVisible(true)a._btn_exit:setVisible(true)a._image_xuanzhongbg:setVisible(true)a._label_xuanzhong_des:setText(string.format(lang"translate_2910",b.data.member_index))a._btn_left:setTouchEnabled(false)a._btn_right:setTouchEnabled(false)a._btn_back:setTouchEnabled(false)end
function onLeaderResetList(a,b)local c=b.data local d=c.pos1 local e=c.pos2 local f=g.mainData.nationalWarData:getExchangeFirstInfo()local h=g.mainData.nationalWarData:getExchangeSecInfo()local i=math.ceil(d/7)local j=a.list[i]local k=d%7 j[k==0 and 7 or k]=h j[k==0 and 7 or k].member_index=d local l=math.ceil(e/7)local m=a.list[l]local n=e%7 m[n==0 and 7 or n]=f m[n==0 and 7 or n].member_index=e a.page_listAdapter:refreshData(a.list)a:setMember(a.list[a.index])g.util:performWithDelay(a,function(...)a.page_listAdapter:resetPage(a.index)a.page_listAdapter:selectedIndex(a.index,false)end,0)a:closeExchange()g.alertSuspend:showAlert(lang"translate_2911")end
function closeExchange(a)a.lay_bg_black:setVisible(false)a._btn_exit:setVisible(false)a._image_xuanzhongbg:setVisible(false)a._btn_left:setTouchEnabled(true)a._btn_right:setTouchEnabled(true)a._btn_back:setTouchEnabled(true)sendNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_CLEAR)g.mainData.nationalWarData:setExchangeFirstInfo(nil)g.mainData.nationalWarData:setExchangeSecInfo(nil)end
function setDeclareNational(a)a:initNationalListView()local b=a.static_city_data.id local c=a.city_info local d=c.declare_nation local e={}for f,g in pairs(d)do table.insert(e,{id=g})end if#e<=0 then return end a.listViewNationalAdapter:resetData(e)end
function initPeriodTimer(a)local b=a.proxy:getPeriod()if b.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_STOPPED then a.time_str=lang"translate_2752"elseif b.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_DECLARE then a.time_str=lang"translate_2756"elseif b.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_FIGHT then a.time_str=lang"translate_2764"elseif b.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_CLOSE then a.time_str=lang"translate_2765"end local c=b.left_time a._lb_period_time:setText(a.time_str..g.timeUtil:getDayTimeStringBySecond(c,true))a:removeTimePeriod()a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()a._timeLblAdapterPeriod:regInfo(a._lb_period_time,a._lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)a._timeLblAdapterPeriod:setLessTime(c)end
function _lessTimerChangeFuncPeriod(a,b)local c=""return(a.time_str..g.timeUtil:getDayTimeStringBySecond(b,true))end
function _lessTimerCompletePeriod(a)a:removeTimePeriod()end
_B(_M,"removeTimePeriod",2122,"closeHandler",531)
function createTabEvent(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_left=function()a:infoLeft()end b.Button_right=function()a:infoRight()end b.Button_exit=function()a:closeExchange()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_left=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_right=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_exit=g.soundConst.SOUND_UI_NORMAL_CLOSE return b end
function addNoter(a)if not hasNotification(g.nationalWarConst.NATIONAL_WAR_CITY_PAGE_CHOOSE,a)then regNotification(g.nationalWarConst.NATIONAL_WAR_CITY_PAGE_CHOOSE,a.pageViewChoose,a)end if not hasNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_LIST_FIRST,a)then regNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_LIST_FIRST,a.onLeaderResortListFirst,a)end if not hasNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESET_LIST,a)then regNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESET_LIST,a.onLeaderResetList,a)end end
function removeNoter(a)if hasNotification(g.nationalWarConst.NATIONAL_WAR_CITY_PAGE_CHOOSE,a)then removeNotification(g.nationalWarConst.NATIONAL_WAR_CITY_PAGE_CHOOSE,a)end if hasNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_LIST_FIRST,a)then removeNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESORT_LIST_FIRST,a)end if hasNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESET_LIST,a)then removeNotification(g.nationalWarConst.NATIONAL_WAR_LEADER_RESET_LIST,a)end end
_B(_M,"infoLeft",6851,"infoRight",6852,"backScene",220,"removePageViewList",2129,"removeNationViewList",2128)
function clear(a)a:removePageViewList()a:removeNationViewList()a:removeNoter()a:removeTimePeriod()a.proxy=nil end end)
_R("game/modules/nationalWar/cityInfo/NationalWarCityInfoTip",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",1891)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_alliance_cell")
a:addChild(a.panel)
a.panel:setPosition(ccp(300,420))
a.label_alliance_name=a.panel:getUIByName("Label_alliance_name")
a.label_alliance_des=a.panel:getUIByName("Label_alliance_des")
g.util.addLabelStroke(a.label_alliance_name,ccc3(0x2b,0x18,0x10))
g.util.addLabelStroke(a.label_alliance_des,ccc3(0x2b,0x18,0x10))
end
function setData(a,b)
a.label_alliance_name:setText(string.format(lang("translate_2912"),b["name"]))
end
_B(_M,"setPosition",937,"setMenuOutSideClose",7458,"clearMenuRootLayout",1580,"clickOutSideHandler",1580,"createInstance",199) end)
_R("game/modules/nationalWar/fight/NationalWarBattleHurtRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
_B(_M,"ctor",980)
function setData(a,b)
super.setData(a,b)
if not b then
return
end
a.data=b
a.proxy=NationalWarProxy:ins()
local c=g.databaseManager.heroReader:getRowById(a.data.utid)
a.head_icon=g.userHeadManager:getUserHead(nil,nil,80,80,a.data.utid,nil,c["init_quality"],a.data.dress_id)
a.head_icon:setAnchorPoint(CCPoint(0.5,0.5))
a.panel_head:addNode(a.head_icon)
a.label_name:setText(a.data.uname)
a.label_battle:setText(a.data.damage_num)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_hurtrank_cell")
a:addChild(a.panel)
a.panel_head=a.panel:getUIByName("Panel_head")
a.label_name=a.panel:getUIByName("Label_name")
a.label_battle=a.panel:getUIByName("Label_battle")
end
_B(_M,"dispose",224) end)
_R("game/modules/nationalWar/fight/NationalWarBattleHurtRankPanel",function(...) module(...,_SU"BasePanel",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
NationalWarBattleHurtRankCell=_RM"nationalWar.fight.NationalWarBattleHurtRankCell"
_B(_M,"ctor",4661)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_hurtrank")
a:addWidget(a.panel)
a.panel_attackNum=a.panel:getUIByName("Panel_attackNum")
a.label_name=a.panel:getUIByName("Label_name")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.listView_player=a.panel:getUIByName("ListView_player")
end
function initListView(a)
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView_player,NationalWarBattleHurtRankCell,80,5,1,80,0)
end
function refreshUI(a)
local b=a.data.mvp
local c=g.databaseManager.heroReader:getRowById(b.utid)
local d=b["dress_id"]
local e=b["utid"]
local f=g.databaseManager.heroReader:getInfoById(e)
local h=nil
local i=f["sex"]
if d then
local j=g.databaseManager.fashionReader:getRowById(d)
h=j["lihui_id"][i]
else
h=f["lh_id"]
end
if h then
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(h)
a._lihui_sprite:setTouchEnabled(false)
a.panel_hero:addChild(a._lihui_sprite)
else
local k={type=g.modelConst.MT_NPC,motion_id=c.motion_id,npcData={},is_scale=c.is_scale}
a._heroArmature=g.actionDisplayManager:getActionSprite(k)
a.panel_hero:addNode(a._heroArmature)
end
a.label_name:setText(b.uname)
local l=g.baseNumberImage:new(g.numberImageConst.STRENGTH_LEVEL,0)
l:setText(math.floor(b.damage_num/10000)..lang("ui_3210"))
l:setGap(-10)
a.panel_attackNum:addChild(l)
local m={}
m[1]=b
for n,o in ipairs(a.data.rank)do
m[n+1]=o
end
a:initListView()
a.listViewAdapter:resetData(m)
end
_B(_M,"removeListView",2127)
function getName(a)return g.panelNameConst.nationalWarBattleHurtRankPanel end
_B(_M,"dispose",1677) end)
_R("game/modules/nationalWar/fight/NationalWarBattleKillRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
function ctor(a)
a:initLayout()
a.left_lb_number=nil
a.right_lb_number=nil
super.ctor(a)
end
function setData(a,b,c)
super.setData(a,b,c)
if not b then
return
end
a.index=c
a.data=b
a.proxy=NationalWarProxy:ins()
a.panel_left:setVisible(false)
a.panel_right:setVisible(false)
if g.util:getTblLen(a.data[1])>0 then
a.panel_left:setVisible(true)
local d=a.data[1]
a.label_rankleft:setText(a.index)
local e=string.format("%s.s%s",d.uname,d.server_id%10000)
if d.server_id==0 then
e=d.uname
end
a.label_name_left:setText(e)
if a.left_lb_number then
a.left_lb_number:removeFromParentAndCleanup(true)
a.left_lb_number=nil
end
a.left_lb_number=g.baseNumberImage:new(g.numberImageConst.NORMAL_TYPE,0)
a.left_lb_number:setAnchorPoint(ccp(0,0))
a.left_lb_number:setText(d.fight_force)
a.panel_number_left:addChild(a.left_lb_number)
a.label_hurtleft_num:setText(d.kill_num)
end
if g.util:getTblLen(a.data[2])>0 then
a.panel_right:setVisible(true)
local f=a.data[2]
a.label_rankright:setText(a.index)
local h=string.format("%s.s%s",f.uname,f.server_id%10000)
if f.server_id==0 then
h=f.uname
end
a.label_name_right:setText(h)
if a.right_lb_number then
a.right_lb_number:removeFromParentAndCleanup(true)
a.right_lb_number=nil
end
a.right_lb_number=g.baseNumberImage:new(g.numberImageConst.NORMAL_TYPE,0)
a.right_lb_number:setAnchorPoint(ccp(0,0))
a.right_lb_number:setText(f.fight_force)
a.panel_number_right:addChild(a.right_lb_number)
a.label_hurtright_num:setText(f.kill_num)
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_jiesuancell")
a:addChild(a.panel)
a.panel_left=a.panel:getUIByName("Panel_left")
a.panel_right=a.panel:getUIByName("Panel_right")
a.panel_left:setVisible(false)
a.panel_right:setVisible(false)
a.label_rankleft=a.panel:getUIByName("Label_rankleft")
a.label_name_left=a.panel:getUIByName("Label_name_left")
a.panel_number_left=a.panel:getUIByName("Panel_number_left")
a.label_hurtleft_num=a.panel:getUIByName("Label_hurtleft_num")
a.label_rankright=a.panel:getUIByName("Label_rankright")
a.label_name_right=a.panel:getUIByName("Label_name_right")
a.panel_number_right=a.panel:getUIByName("Panel_number_right")
a.label_hurtright_num=a.panel:getUIByName("Label_hurtright_num")
end
_B(_M,"dispose",224) end)
_R("game/modules/nationalWar/fight/NationalWarBattleKillRankPanel",function(...) module(...,_SU"BasePanel",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
NationalWarBattleKillRankCell=_RM"nationalWar.fight.NationalWarBattleKillRankCell"
_B(_M,"ctor",4661)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_jiesuan")
a:addWidget(a.panel)
a.label_name_left=a.panel:getUIByName("Label_name_left")
a.label_server_left_num=a.panel:getUIByName("Label_server_left_num")
a.label_people_left=a.panel:getUIByName("Label_remain_people_left")
a.label_name_right=a.panel:getUIByName("Label_name_right")
a.label_server_right_num=a.panel:getUIByName("Label_server_right_num")
a.label_people_right=a.panel:getUIByName("Label_remain_people_right")
a.listView_player=a.panel:getUIByName("ListView_check")
end
function initListView(a)
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView_player,NationalWarBattleKillRankCell,80,5,1,80,0)
end
function refreshUI(a)
local b=a.proxy:getKillRankWinNationalByData(a.data).national_id
local c=a.proxy:getKillRankLoseNationalByData(a.data).national_id
a.label_name_left:setText(a.proxy:getNationalNameByNationalId(b))
a.label_name_right:setText(a.proxy:getNationalNameByNationalId(c))
a.label_server_left_num:setText(a.proxy:getKillRankWinJoinedBattleNums(a.data))
a.label_server_right_num:setText(a.proxy:getKillRankLoseJoinedBattleNums(a.data))
a.label_people_left:setText(a.proxy:getKillRankWinLeftNums(a.data))
a.label_people_right:setText(a.proxy:getKillRankLoseLeftNums(a.data))
a:initListView()
a.listViewAdapter:resetData(a.proxy:getKillRankListViewTab(a.data))
end
_B(_M,"removeListView",2127)
function getName(a)return g.panelNameConst.nationalWarBattleKillRankPanel end
_B(_M,"dispose",1677) end)
_R("game/modules/nationalWar/fight/NationalWarBattleListCell",function(...) module(...,_SU"BaseListViewCell",_PS)
WIN_LOSE_IMG={"jsonUI/publicSource/word/public_word_sheng.png","jsonUI/publicSource/word/public_word_bai.png"}
nationalIconPath={
"jsonUI/uiSource/nation_warCity/national_wei.png",
"jsonUI/uiSource/nation_warCity/national_shu.png",
"jsonUI/uiSource/nation_warCity/national_wu.png",
"jsonUI/uiSource/nation_warCity/national_qun.png"
}
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
NationalWarBattleReportProxy=_RM"nationalWar.fight.NationalWarBattleReportProxy"
_B(_M,"ctor",980)
function setData(a,b,c)
super.setData(a,b,c)
if not b then
return
end
a.index=c
a.data=b
a.proxy=NationalWarProxy:ins()
if a.data.atk_result==1 then
a.img_left:loadTexture(WIN_LOSE_IMG[1])
a.img_right:loadTexture(WIN_LOSE_IMG[2])
else
a.img_left:loadTexture(WIN_LOSE_IMG[2])
a.img_right:loadTexture(WIN_LOSE_IMG[1])
end
a.img_national_left=ImageView:create()
if nationalIconPath[a.data.atk_country_id]then
a.img_national_left:loadTexture(nationalIconPath[a.data.atk_country_id])
else
a.img_national_left:loadTexture("jsonUI/uiSource/nation_warCity/national_zhong.png")
end
a.img_national_left:setScale(0.8)
a.img_national_left:setAnchorPoint(ccp(0.5,0.5))
a.img_national_left:setPosition(ccp(a.img_frame1:getPosition()))
a.panel:addChild(a.img_national_left)
a.img_frame1:setVisible(false)
a.img_national_right=ImageView:create()
if nationalIconPath[a.data.def_country_id]then
a.img_national_right:loadTexture(nationalIconPath[a.data.def_country_id])
else
a.img_national_right:loadTexture("jsonUI/uiSource/nation_warCity/national_zhong.png")
end
a.img_national_right:setScale(0.8)
a.img_national_right:setAnchorPoint(ccp(0.5,0.5))
a.img_national_right:setPosition(ccp(a.img_frame2:getPosition()))
a.panel:addChild(a.img_national_right)
a.img_frame2:setVisible(false)
a.img_left_name:setText(a.proxy:getNationalNameByNationalId(a.data.atk_country_id))
a.img_right_name:setText(a.proxy:getNationalNameByNationalId(a.data.def_country_id))
a.label_times:setText(string.format(lang("translate_1464"),a.data.round))
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_zhanbao_cell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.img_left=a.panel:getUIByName("Image_tag1")
a.img_right=a.panel:getUIByName("Image_tag2")
a.img_frame1=a.panel:getUIByName("Image_frame1")
a.img_frame2=a.panel:getUIByName("Image_frame2")
a.img_left_name=a.panel:getUIByName("Label_player1")
a.img_right_name=a.panel:getUIByName("Label_player2")
a.label_times=a.panel:getUIByName("Label_times")
g.util.addLabelStroke(a.img_left_name,ccc3(0,0,0))
g.util.addLabelStroke(a.img_right_name,ccc3(0,0,0))
end
function createTabEvent(a)
local b={}
b["Button_look_zhanbao"]=function()
a.proxy:csGetBattleRecord(function(a)
NationalWarBattleReportProxy:ins():parseData(a)
g.moduleManager.open(g.sceneNameConst.nationalWarBattleReportScene,nil,true)
end,a.data.record_id)
end
return b
end
_B(_M,"createTabSound",1956,"dispose",224) end)
_R("game/modules/nationalWar/fight/NationalWarBattleListPanel",function(...) module(...,_SU"BasePanel",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
NationalWarBattleListCell=_RM"nationalWar.fight.NationalWarBattleListCell"
_B(_M,"ctor",4661)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_zhanbao")
a:addWidget(a.panel)
a.label_win_national=a.panel:getUIByName("Label_player1")
a.listView_record=a.panel:getUIByName("ListView_show")
end
function initListView(a)
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView_record,NationalWarBattleListCell,177,5,1,177,0)
end
function refreshUI(a)
a.label_win_national:setText(string.format(lang("translate_2733"),a.proxy:getNationalNameByNationalId(a.data.final_win_country_id)))
a:initListView()
a.listViewAdapter:resetData(a.data.record)
end
_B(_M,"removeListView",2127)
function getName(a)return g.panelNameConst.nationalWarBattleListPanel end
_B(_M,"dispose",1677) end)
_R("game/modules/nationalWar/fight/NationalWarBattleReportData",function(...) module(...,seeall("game.gamedata.LegionBattleReportData"),_PS)
function getNeedTeamInfoByData(a,b)
local c={}
local d={}
for e,f in ipairs(b["members"])do
local g=tonumber(e)
local h={}
local i=f["uuid"]
h["uid"]=i
h["uname"]=f["extra"]["uname"]
h["utid"]=f["extra"]["utid"]
h["pid"]=f["extra"]["pid"]
h["quality"]=f["extra"]["quality"]or 1
h["dress_id"]=f["extra"]["dress_id"]
h["guild_id"]=f["extra"]["guild_id"]
h["fight_force"]=f["fight_force"]
h["vip"]=f["extra"]["vip"]or 1
h["enter_time"]=f["enter_time"]
h["level"]=f["level"]
h["rank"]=1
c[i]=h
local j={}
j["uid"]=i
j["enter_time"]=f["enter_time"]
d[g]=j
end
return c,d
end end)
_R("game/modules/nationalWar/fight/NationalWarBattleReportProxy",function(...) module(...,_SC"BaseProxy",_PS)
NationalWarBattleReportData=_RM"nationalWar.fight.NationalWarBattleReportData"
CITY_ID=1
ROUND=1
_B(_M,"ins",951)
function parseData(a,b)
local c=b["atkRet"]
a.data=b["atkRet"]
a._city_id=CITY_ID
a._round=ROUND
a.battleReporteData=NationalWarBattleReportData:new()
a.battleReporteData:initTeamInfo(a._city_id,a._round,c["attack_team"])
a.battleReporteData:initTeamInfo(a._city_id,a._round,c["defend_team"],true)
a.battleReporteData:setAttackInfo(a._city_id,a._round,c["atkRet"])
a.isWin=b.isWin
a.mvp=b.mvp
a.htid=b.htid
a.record_id=b.record_id
a.win_country_id=b.win_country_id
a.lose_country_id=b.lose_country_id
a:setFightEndData(c)
end
function getAttackTeamInfo(a)return a.data.attack_team end
function getDefendTeamInfo(a)return a.data.defend_team end
function getHtid(a)return a.htid end
function getAttackNationalId(a)return a.data.attack_team.team_id end
function getDefendNationalId(a)return a.data.defend_team.team_id end
function getWinNationalId(a)return a.win_country_id end
function geLoseNationalId(a)return a.lose_country_id end
function getRecordId(a)return a.record_id end
function getMvp(a)return a.mvp end
function getFightIsWin(a)return a.isWin end
_B(_M,"setFightEndData",7504,"getCityId",45,"getRound",68,"getMaxFightNum",2970,"getFightEndData",81,"getUserInfoByUid",2885,"getUserInfoByIndex",2884,"getTeamNumber",2313,"getTeamKey",2784,"getStreakNumberByUid",3744,"getStreakData",1589,"getShowStreakRankData",8111,"getAttackInfoByFightNum",3114,"getKillDataByUid",3115) end)
_R("game/modules/nationalWar/fight/NationalWarBattleReportScene",function(...) module(...,_SM"legionBattle.fight.report.LegionBattleReportScene",_PS)
NationalWarBattleReportProxy=_RM"nationalWar.fight.NationalWarBattleReportProxy"
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
_B(_M,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)
a:clearAllState()
a._is_national_war=true
a._proxy=NationalWarBattleReportProxy:ins()
a:dataReady()
end
function initLayout(a)
super.initLayout(a)
a._img_big_rank:setVisible(false)
a._img_small_rank:setVisible(false)
a._lb_my_vip:setVisible(false)
a._lb_enemy_vip:setVisible(false)
a._panel:getUIByName("Image_v1"):setVisible(false)
a._panel:getUIByName("Image_v2"):setVisible(false)
a._panel:getUIByName("Image_juntuandi1"):setVisible(true)
a._panel:getUIByName("Image_juntuandi2"):setVisible(true)
a._panel:getUIByName("Image_juntuandi1"):setPositionY(a._panel:getUIByName("Image_juntuandi1"):getPositionY()+30)
a._panel:getUIByName("Image_juntuandi2"):setPositionY(a._panel:getUIByName("Image_juntuandi2"):getPositionY()+30)
a._panel:getUIByName("Button_back"):setVisible(false)
a._panel:getUIByName("Button_danmu"):setVisible(false)
a._panel:getUIByName("ListView_my"):setPosition(ccp(6,40))
a._panel:getUIByName("ListView_enemy"):setPosition(ccp(807,40))
a.image_tubiao1=a._panel:getUIByName("Image_tubiao1")
a.image_tubiao2=a._panel:getUIByName("Image_tubiao2")
a.image_tubiao1:setVisible(false)
a.image_tubiao2:setVisible(false)
a.label_clanName1=a._panel:getUIByName("Label_clanName1")
a.label_clanName2=a._panel:getUIByName("Label_clanName2")
local b=NationalWarProxy:ins()
a.label_clanName1:setText(b:getNationalNameByNationalId((a._proxy:getAttackNationalId())))
a.label_clanName2:setText(b:getNationalNameByNationalId((a._proxy:getDefendNationalId())))
local c=b:getNationalDbDataByNationalId(a._proxy:getAttackNationalId())[4]
if c then
a.image_tubiao1:setVisible(true)
a.image_tubiao1:loadTexture(string.format(g.resPathConst.PublicSourceIcon.."%s.png",c))
end
local d=b:getNationalDbDataByNationalId(a._proxy:getDefendNationalId())[4]
if d then
a.image_tubiao2:setVisible(true)
a.image_tubiao2:loadTexture(string.format(g.resPathConst.PublicSourceIcon.."%s.png",d))
end
end
function initData(a)
super.initData(a)
a._max_enter_number=g.mainData.nationalWarData:getDbCityData()[1].total_num
a._fight_type=2
end
_B(_M,"updateStreakLayer",2)
function showFightEndPanel(a)
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
AudioEngine.pauseMusic()
a:showRewardPanel()
end
function showRewardPanel(a)
local b=a._proxy:getFightEndData()
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_NATIOINAL_WAR
c.htid=a._proxy:getHtid()
c.myInfo={name=a._proxy:getMvp()or""}
c.backCb=function(...)
a:closeHandler()
end
c.auto_close=false
c.rewardInfoArr={}
local d=a._proxy:getFightIsWin()
local e=a._proxy:getWinNationalId()
local f=a._proxy:geLoseNationalId()
local h=g.mainData.nationalWarData:getInfo().user.country_id
local i=g.mainData.nationalWarData:getDbConfigData()
local j={title=lang("ui_556"),rewardNum=d and i.victory_score or i.defeat_score}
local k=d and i.victory_reward or i.defeat_reward
local l={title=lang("translate_2734"),rewardType=g.priceTypeConst.NATIONALWAR_COIN,rewardId=k[1][1],rewardNum=k[1][3]}
table.insert(c.rewardInfoArr,l)
table.insert(c.rewardInfoArr,j)
if e and h and e==h then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})
return
end
if f and h and f==h then
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})
return
end
if(d)then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})
else
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=c})
end
end
function getName(a)return g.sceneNameConst.nationalWarBattleReportScene end end)
_R("game/modules/nationalWar/map/NationalWarMap",function(...) module(...,_SU"BaseUI",_PS)
mapPicUrl={"jsonUI/publicSource/big/public_big_nationalwarLeft.jpg","jsonUI/publicSource/big/public_big_nationalwarRight.jpg"}
NationalWarMapItem=_RM"nationalWar.map.NationalWarMapItem"
SpecialLayer=_RU"SpecialLayer"
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=NationalWarProxy:ins()
a._bgLayer=CCLayer:create()
a._townLayer=CCLayer:create()
a:addChild(a._bgLayer,1)
a:addChild(a._townLayer,2)
local c=a:getTouchPriority()
a._bgLayer:setTouchPriority(c-1)
a._townLayer:setTouchPriority(c-2)
a:createMapBg()
a:createMapCell()
a:addNoter()
end
_B(_M,"createMapBg",6999)
function createMapCell(a)
a._mapCells={}
local b=g.mainData.nationalWarData:getDbCityData()
for c,d in pairs(b)do
local e=NationalWarMapItem:new({data=d})
local f=e:getContentSize()
e:setCellPosition(ccp(d.loaction[1]-f.width/2,d.loaction[2]-f.height/2))
a._townLayer:addChild(e,3000-e:getPositionY())
a._mapCells[d.id]=e
end
end
_B(_M,"createInstance",198,"removeNoter",2,"addNoter",2,"clearMapCells",3911,"dispose",2518) end)
_R("game/modules/nationalWar/map/NationalWarMapCityController",function(...) module(...,_SU"BaseUI",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
TouchSprite=_RU"touchSprite.TouchSprite"
function ctor(a,b)
super.ctor(a)
a.data=b
a.proxy=NationalWarProxy:ins()
a.alert_str=nil
a.touchBgSmall=TouchSprite:new({creater=function()
return CCLayerColor:create(ccc4(255,0,0,128),300,200)
end})
a.touchBgSmall:ignoreAnchorPointForPosition(false)
a.touchBgSmall:setAnchorPoint(ccp(0.5,0))
a.touchBgSmall:setTouchSpritePriority(-2)
a:addChild(a.touchBgSmall)
a.touchBgSmall:setPosition(ccp(0,0))
a.touchBgSmall:setVisible(false)
a.touchBgSmall:setScale(0)
a._ui_layer=TouchGroup:create()
a:addChild(a._ui_layer,4)
a._ui_layer:setTouchPriority(-6)
a:initLayout()
a:addNoter()
a:refreshUI()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_detail")
a.panel:setTouchEnabled(true)
a._ui_layer:addWidget(a.panel)
a.panel:setScale(1.6)
a.button_state_declare=a.panel:getUIByName("Button_state_declare")
a.button_state_defend=a.panel:getUIByName("Button_state_defend")
a.button_detail=a.panel:getUIByName("Button_detail")
a.button_close=a.panel:getUIByName("Button_close")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function refreshUI(a)
if not a.button_state_declare then
return
end
a.proxy=NationalWarProxy:ins()
local b=a.proxy:getPeriod()
a.button_state_declare:setVisible(false)
a.button_state_defend:setVisible(false)
g.util:shader(a.button_state_declare,1,true)
g.util:shader(a.button_state_defend,1,true)
local c=a.data.id
local d=a.proxy:getCityIsEnemyByCityId(c)
local e=a.proxy:getCityStateByCityId(c)
a.alert_str=nil
if b.period==g.nationalWarConst.NATIONAL_WAR_PERIOD_DECLARE then
if d then
if e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DEFEND then
a.button_state_defend:setVisible(true)
g.util:shader(a.button_state_defend,0)
elseif e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING then
a.button_state_defend:setVisible(true)
g.util:shader(a.button_state_defend,1,true)
a.alert_str=lang("translate_2773")
elseif e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DECLARE then
a.button_state_declare:setVisible(true)
g.util:shader(a.button_state_declare,0)
elseif e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING then
a.button_state_declare:setVisible(true)
g.util:shader(a.button_state_declare,1,true)
a.alert_str=lang("translate_2774")
else
if not a.proxy:getIsNearMyNationalByCityId(c)then
a.button_state_declare:setVisible(true)
g.util:shader(a.button_state_declare,1,true)
a.alert_str=lang("translate_2775")
end
if a.proxy:getNowNumDeclareByCityId(c)>=a.data.total_num then
a.button_state_declare:setVisible(true)
g.util:shader(a.button_state_declare,1,true)
a.alert_str=lang("translate_2776")
end
end
else
if e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DEFEND then
a.button_state_defend:setVisible(true)
g.util:shader(a.button_state_defend,0)
elseif e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING then
a.button_state_defend:setVisible(true)
g.util:shader(a.button_state_defend,1,true)
a.alert_str=lang("translate_2773")
elseif e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DECLARE then
a.button_state_declare:setVisible(true)
g.util:shader(a.button_state_declare,0)
elseif e==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING then
a.button_state_declare:setVisible(true)
g.util:shader(a.button_state_declare,1,true)
a.alert_str=lang("translate_2774")
else
if a.proxy:getNowNumDeclareByCityId(c)>=a.data.total_num then
a.button_state_declare:setVisible(true)
g.util:shader(a.button_state_declare,1,true)
a.alert_str=lang("translate_2776")
end
end
end
local f=a.proxy:getPeriod()
local h=f.left_time or 0
local i=g.mainData.nationalWarData:getDbConfigData().fightbefore_time
if h<=i then
a.alert_str=lang("translate_2777")
end
else
if d then
a.button_state_declare:setVisible(true)
g.util:shader(a.button_state_declare,1,true)
a.alert_str=lang("translate_2778")
else
a.button_state_defend:setVisible(true)
g.util:shader(a.button_state_defend,1,true)
a.alert_str=lang("translate_2779")
end
end
end
function declare(a)
local b=a.data
local c=a
local d=a.proxy
local e=b.id
local f=d:getMyCityInfo().city_id
if a.alert_str then
g.alertSuspend:showAlert(a.alert_str)
return
end
local function h(a)
c:setVisible(false)
c.touchBgSmall:setScale(0)
d:csDeclare(b)
end
local i=g.mainData.nationalWarData:getDbCityData()[f]
local j=g.mainData.nationalWarData:getDbCityData()[e]
local k=i.is_start>0 and true or false
local l=d:getCityStateByCityId(f)
local m=""
if l==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING then
m=lang("ui_3502")
elseif l==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING then
m=lang("ui_3503")
end
if(not k)and e~=f then
g.alertManager:showAlert(string.format(lang("translate_2782"),i.city_name,m,j.city_name),h,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),false)
return
end
h()
end
function defend(a)
local b=a.data
local c=a
local d=a.proxy
local e=b.id
local f=d:getMyCityInfo().city_id
if a.alert_str then
g.alertSuspend:showAlert(a.alert_str)
return
end
local function h(a)
c:setVisible(false)
c.touchBgSmall:setScale(0)
d:csDefend(b)
end
local i=g.mainData.nationalWarData:getDbCityData()[f]
local j=g.mainData.nationalWarData:getDbCityData()[e]
local k=i.is_start>0 and true or false
local l=d:getCityStateByCityId(f)
local m=""
if l==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING then
m=lang("ui_3502")
elseif l==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING then
m=lang("ui_3503")
end
if(not k)and e~=f then
g.alertManager:showAlert(string.format(lang("translate_2783"),i.city_name,m,j.city_name),h,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),false)
return
end
h()
end
function detail(a)a.proxy:goCityInfo(a.data)end
_B(_M,"addNoter",5553,"removeNoter",5036)
function createTabEvent(a)
local b={}
b["Button_state_declare"]=function()a:declare()end
b["Button_state_defend"]=function()a:defend()end
b["Button_detail"]=function()a:detail()end
b["Button_close"]=function()
a:setVisible(false)
a.touchBgSmall:setContentSize(CCSize(0,0))
end
return b
end
function createTabSound(a)
local b={}
b["Button_state_declare"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_state_defend"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_detail"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLOSE
return b
end
_B(_M,"createInstance",198)
function dispose(a)
a:removeNoter()
a.proxy=nil
a.data=nil
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/nationalWar/map/NationalWarMapCityState",function(...) module(...,_SU"BaseUI",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
function ctor(a,b)
super.ctor(a)
a.head_icon=nil
a.battle_effect=nil
a.data=b.data
a.city_width=b.city_width
a.city_height=b.city_height
a.proxy=NationalWarProxy:ins()
a:addNoter()
a:initLayout()
a:refreshUI()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_City")
a:addChild(a.panel)
a.image_flag=a.panel:getUIByName("Image_flag")
a.panel_battle_wait=a.panel:getUIByName("Panel_battle_wait")
a.panel_battleing=a.panel:getUIByName("Panel_battleing")
a.panel_defending_headicon=a.panel:getUIByName("Panel_defending_headicon")
a.panel_defending_wait=a.panel:getUIByName("Panel_defend_wait")
a.panel_battleing_headicon=a.panel:getUIByName("Panel_battleing_headicon")
a.panel_headicon=a.panel:getUIByName("Panel_headicon")
a.label_member_num_declare=a.panel:getUIByName("Label_signup")
a.label_member_num_declaring=a.panel:getUIByName("Label_defending_num")
a.label_member_num_can_defend=a.panel:getUIByName("Label_collecting")
a.label_member_num_defending=a.panel:getUIByName("Label_defending")
a.panel_battle_effect=a.panel:getUIByName("Panel_battle_effect")
a.panel_point=a.panel:getUIByName("Panel_seat")
a.point_pos=ccp(a.panel_point:getPosition())
end
function refreshUI(a,b)
if not a.data then
return
end
a:nationalFlag()
a:setHeadIcon()
a:cityState()
end
function cityState(a)
a:allStateClose()
a:removeBattleEffect()
local b=a.data.id
local c=a.proxy:getCityStateByCityId(b)
if c==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DECLARE then
a:setStateCanDeclare()
elseif c==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DECLARING then
a:setStateCanDeclaring()
elseif c==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CAN_DEFEND then
a:setStateCanDefend()
elseif c==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_DEFENDING then
a:setStateDefending()
elseif c==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_FIGHTING then
a:setStateFighting()
end
end
function setHeadIcon(a)
a:removeHeadIcon()
local b=a.proxy:getMyCityInfo().city_id
local c=a.data.id
if b==c then
a.panel_headicon:setVisible(true)
local d=g.mainData.herosData:getMajorHeroInfo()
local e=d:getQuality()
a.head_icon=g.userHeadManager:getUserHead(g.pid,nil,100,100,g.mainData.userdata.utid,NOTE_USERHEAD,d:getQuality(),g.mainData.userdata.dress_id)
a.head_icon:setAnchorPoint(CCPoint(0.5,0))
a.panel_headicon:setPositionY(a.point_pos.y+a.city_height*0.5+20)
a.panel_headicon:addNode(a.head_icon)
end
end
function setStateCanDeclare(a)
a.panel_battle_wait:setVisible(true)
local b=a.data.id
local c=a.proxy:getNowNumDeclareByCityId(b)
local d=a.data.total_num
a.label_member_num_declare:setText(string.format(lang("translate_2784"),c,d))
a.panel:getUIByName("Image_battle_explain"):setPositionY(0+a.city_height*0.5)
a.panel:getUIByName("Image_explain_signup_bg"):setPositionY(0-a.city_height*0.5-40)
local e=a.proxy:getPeriod()
local f=e.left_time or 0
local h=g.mainData.nationalWarData:getDbConfigData().fightbefore_time
if f<=h then
a.panel:getUIByName("Image_battle_explain"):setVisible(false)
else
a.panel:getUIByName("Image_battle_explain"):setVisible(true)
end
end
function setStateCanDeclaring(a)
a.panel_battleing_headicon:setVisible(true)
local b=a.data.id
local c=a.proxy:getNowNumDeclareByCityId(b)
local d=a.data.total_num
a.label_member_num_declaring:setText(string.format(lang("translate_2784"),c,d))
a.panel:getUIByName("Image_battleing_bg"):setPositionY(0+a.city_height*0.5)
a.panel:getUIByName("Image_battleingexplain_bg"):setPositionY(0-a.city_height*0.5-40)
end
function setStateCanDefend(a)
a.panel_defending_wait:setVisible(true)
local b=a.data.id
local c=a.proxy:getNowNumDefendByCityId(b)
local d=a.data.total_num
a.label_member_num_can_defend:setText(string.format(lang("translate_2785"),c,d))
a.panel:getUIByName("Image_battle_explain_3"):setPositionY(0+a.city_height*0.5)
a.panel:getUIByName("Image_explain_bg3"):setPositionY(0-a.city_height*0.5-40)
local e=a.proxy:getPeriod()
local f=e.left_time or 0
local h=g.mainData.nationalWarData:getDbConfigData().fightbefore_time
if f<=h then
a.panel:getUIByName("Image_battle_explain_3"):setVisible(false)
else
a.panel:getUIByName("Image_battle_explain_3"):setVisible(true)
end
end
function setStateDefending(a)
a.panel_defending_headicon:setVisible(true)
local b=a.data.id
local c=a.proxy:getNowNumDefendByCityId(b)
local d=a.data.total_num
a.label_member_num_defending:setText(string.format(lang("translate_2785"),c,d))
a.panel:getUIByName("Image_explain_bg1"):setPositionY(0+a.city_height*0.5)
a.panel:getUIByName("Image_explain_bg2"):setPositionY(0-a.city_height*0.5-40)
end
function setStateFighting(a)
a.panel_battleing:setVisible(true)
a.battle_effect=g.uiEffectUtil:playArmature("chengchizhengduoTX_tupiao","chengchizhengduoTX_jiaozhan",ccp(0,0),0,a.panel_battle_effect,0)
a.battle_effect:setAnchorPoint(ccp(0.5,0.5))
a.panel_battle_effect:setPosition(ccp(0,a.city_height*0.5-10))
a.panel:getUIByName("Image_explain_bg"):setPositionY(0+a.city_height*0.5)
end
function nationalFlag(a)
local b=a.data.id
local c=a.proxy:getMyCityInfo().city_id
local d=a.proxy:getCityNationalIdByCityId(b)
a.image_flag:setVisible(false)
a.image_flag:setPositionX(a.point_pos.x-a.city_width*0.5*0.9)
a.image_flag:setPositionY(a.point_pos.y-a.city_height*0.5*0.1)
if d and d~=0 then
local e=a.proxy:getNationalDbDataByNationalId(d)[3]
a.image_flag:setVisible(true)
a.image_flag:loadTexture(string.format("%s%s",g.resPathConst.UiSource,"nation_warCity/"..e..".png"))
end
end
function allStateClose(a)
a.panel_battle_wait:setVisible(false)
a.panel_battleing:setVisible(false)
a.panel_defending_headicon:setVisible(false)
a.panel_defending_wait:setVisible(false)
a.panel_battleing_headicon:setVisible(false)
end
function removeHeadIcon(a)
if a.head_icon then
a.head_icon:removeFromParentAndCleanup(true)
a.head_icon=nil
end
end
function removeBattleEffect(a)
if a.battle_effect then
a.battle_effect:removeFromParentAndCleanup(true)
a.battle_effect=nil
end
end
_B(_M,"addNoter",5553,"removeNoter",5036,"createInstance",198)
function dispose(a)
a.proxy=nil
a.data=nil
a.panel=nil
a:removeNoter()
a:removeHeadIcon()
a:removeExploreEffectBefore()
super.dispose(a)
end end)
_R("game/modules/nationalWar/map/NationalWarMapInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
nationalIconPath={
"jsonUI/uiSource/nation_warCity/national_wei.png",
"jsonUI/uiSource/nation_warCity/national_shu.png",
"jsonUI/uiSource/nation_warCity/national_wu.png",
"jsonUI/uiSource/nation_warCity/national_qun.png"
}
_B(_M,"ctor",980)
function setData(a,b,c)
super.setData(a,b,c)
if not b then
return
end
a.proxy=NationalWarProxy:ins()
a.national_id=c
local d=ImageView:create()
d:loadTexture(nationalIconPath[a.national_id])
d:setScale(0.4)
a.panel_group:addChild(d)
a.label_people_num:setText(b.user_num)
a.label_city_num:setText(b.city_num)
a.label_score:setText(b.score)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_cityMap_cell")
a:addChild(a.panel)
a.panel_group=a.panel:getUIByName("Panel_group")
a.label_people_num=a.panel:getUIByName("Label_people_num")
a.label_city_num=a.panel:getUIByName("Label_city_num")
a.label_score=a.panel:getUIByName("Label_score")
end
_B(_M,"dispose",224) end)
_R("game/modules/nationalWar/map/NationalWarMapInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
NationalWarCityInfoListNationItem=_RM"nationalWar.cityInfo.NationalWarCityInfoListNationItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
NationalWarMapInfoCell=_RM"nationalWar.map.NationalWarMapInfoCell"
mapPicUrl={"jsonUI/publicSource/big/public_big_nationalwarLeft.jpg","jsonUI/publicSource/big/public_big_nationalwarRight.jpg"}
mapPointPath={
"jsonUI/uiSource/nation_warCity/national_weipoint.png",
"jsonUI/uiSource/nation_warCity/national_shupoint.png",
"jsonUI/uiSource/nation_warCity/national_wupoint.png",
"jsonUI/uiSource/nation_warCity/national_qunpoint.png"
}
function ctor(a,b,c)
super.ctor(a)
a.proxy=NationalWarProxy:ins()
a.data=c
a:setOutSideClose(true)
a:initLayout()
a:initMap()
a:mapInfo()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_cityMap")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_map=a.panel:getUIByName("Panel_map")
a.listView_national_list=a.panel:getUIByName("ListView_citylist")
end
function initMap(a)
local b=0.17
for c,d in ipairs(mapPicUrl)do
local e=ImageView:create()
e:setAnchorPoint(ccp(0,0))
e:loadTexture(d)
a.panel_map:addChild(e)
e:setPositionX((c-1)*e:getSize().width*b)
e:setScale(b)
end
local f=g.mainData.nationalWarData:getDbCityData()
local h=ccp(a.panel_map:getPosition())
for i,j in pairs(f)do
local k=a.proxy:getCityInfoByCityId(j.id)
local l=ImageView:create()
if mapPointPath[k.country_id]then
l:loadTexture(mapPointPath[k.country_id])
else
l:loadTexture("jsonUI/uiSource/nation_warCity/national_neutralpoint.png")
end
l:setAnchorPoint(ccp(0.5,0.5))
a.panel_map:addChild(l)
l:setPosition(ccp(j.loaction[1]*b,j.loaction[2]*b))
end
end
function initNationalListView(a)
a.listViewNationalAdapter=ListViewWithBaseCellAdapter:new()
a.listViewNationalAdapter:regUI(a.listView_national_list,NationalWarMapInfoCell,60,5,1,60,0)
end
function mapInfo(a)
a:initNationalListView()
table.sort(a.data,function(a,b)
return a.country_id<b.country_id
end)
a.listViewNationalAdapter:resetData(a.data)
end
function getName(a)return g.panelNameConst.nationalWarMapInfoPanel end
_B(_M,"createTabEvent",533,"createTabSound",533,"dispose",964) end)
_R("game/modules/nationalWar/map/NationalWarMapItem",function(...) module(...,_SU"BaseUI",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
NationalWarMapCityState=_RM"nationalWar.map.NationalWarMapCityState"
NationalWarMapCityController=_RM"nationalWar.map.NationalWarMapCityController"
TouchSprite=_RU"touchSprite.TouchSprite"
UIEffectUtil=_RU"UIEffectUtil"
NationalWarBattleReportProxy=_RM"nationalWar.fight.NationalWarBattleReportProxy"
SMALL_CITY_DIS={0,30,10,0,-10,-20}
EFFECT_DIS={0,-20,-10,0,30,40}
SET_EFFECT={"","chengchiTX_lv","chengchiTX_lan","chengchiTX_zi","chengchiTX_cheng","chengchiTX_hong"}
MOVE_DIS=20
_show_legion=nil
city_width=nil
city_height=nil
function ctor(a,b,c)
super.ctor(a,b)
a._data=b.data
a._proxy=NationalWarProxy:ins()
a:addNoter()
a:initLayout()
a:addCity()
a:addCityState()
a:addController()
a:refreshUI()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_national_war_building")
a:addChild(a._panel)
a._image_cityname_bg=a._panel:getUIByName("Image_cityname_bg")
a._lb_city_name=a._panel:getUIByName("Label_cityName")
a._panel_city_name=a._panel:getUIByName("Panel_cityName")
a._panel_shadow=a._panel:getUIByName("Panel_shadow")
a._panel_city=a._panel:getUIByName("Panel_location")
a._panel_city_detail=a._panel:getUIByName("Panel_city_detail")
a._image_cityname_bg:setScale(1.6)
a._lb_city_name:setScale(1.6)
g.util.addLabelStroke(a._lb_city_name,ccc3(0,0,0))
a._name_pos=ccp(a._lb_city_name:getPosition())
a._city_pos=ccp(a._panel_city:getPosition())
end
_B(_M,"refreshUI",2)
function addController(a)
a.controller=NationalWarMapCityController:new(a._data)
a._panel_city_detail:addNode(a.controller)
a.controller:setVisible(false)
a._panel_city_detail:setPositionY(a._city_pos.y+a.city_height*0.5)
end
function addCityState(a)
a.map_state=NationalWarMapCityState:new({data=a._data,city_width=a.city_width,city_height=a.city_height})
a._panel_city:addNode(a.map_state)
end
function addCity(a)
a:setContentSize(a._panel:getSize())
a._lb_city_name:setText(a._data.city_name)
a._lb_city_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality)))
local b=string.format("gameImage/nation_warCity/%s.png",a._data.pic_big)
local c=CCSprite:create(b)
a.city_width=c:getContentSize().width
a.city_height=c:getContentSize().height
a._touch_city_sprite=TouchSprite:new({creater=function()
return c
end})
a._panel_city:addNode(a._touch_city_sprite)
a._lb_city_name:setPositionY(a._city_pos.y-a.city_height*0.5-10)
a._image_cityname_bg:setPositionY(a._city_pos.y-a.city_height*0.5-10)
a._isSending=false
a._touch_city_sprite:registerTouchEvent(function(b,c,d)
if b==1 then
print("_touch_city_sprite")
a.oldp=ccp(c,d)
a.ismove=false
a._touch_city_sprite:setScale(0.9)
g.util:shader(a._touch_city_sprite,1,true,true)
AudioEngine.playEffectByID(g.soundConst.SOUND_CLICK_BUILD)
else
if b==2 then
if a.ismove==false then
local e=ccp(c,d)
a.ismove=a:_isMove(a.oldp,e)
end
elseif b==3 then
if a.ismove==false then
if a._isSending==false then
a._isSending=true
a:onClickCity()
end
local f=function()
a._isSending=false
end
g.uiEffectUtil:delayDoCallback(a,0,f)
end
a.oldp=nil
a.ismove=false
else
a.oldp=nil
a.ismove=false
end
if not a.ismove then
a._touch_city_sprite:setScale(1)
g.util:shader(a._touch_city_sprite,0,true)
end
end
end)
end
function onClickCity(a)
print("建筑点击")
if a._proxy:getCityStateByCityId(a._data.id)==g.nationalWarConst.NATIONAL_WAR_CITY_STATE_FIGHTING then
a._proxy:csGetBattleRecordInCity(function(a)
g.moduleManager.open(g.panelNameConst.nationalWarBattleListPanel,a)
end,a._data.id)
return
end
local b=g.mainData.nationalWarData:getDbCityData()[a._data.id].is_start>0 and true or false
if b then
a._proxy:goCityInfo(g.mainData.nationalWarData:getDbCityData()[a._data.id])
return
end
a.controller:setVisible(not a.controller:isVisible())
a.controller.touchBgSmall:setScale(0)
if a.controller:isVisible()then
a.controller.touchBgSmall:setScale(1)
end
end
_B(_M,"closeAllController",2070)
function setCellPosition(a,b)a._cellPos=b a:setPosition(b)end
_B(_M,"_isMove",3282,"_dis",5718,"createInstance",198,"removeArmatures",2)
function addNoter(a)
if not hasNotification(g.nationalWarConst.NATIONAL_WAR_NOTE_CLOSE_CONTROLLER,a)then
regNotification(g.nationalWarConst.NATIONAL_WAR_NOTE_CLOSE_CONTROLLER,a.closeAllController,a)
end
end
function removeNoter(a)
if hasNotification(g.nationalWarConst.NATIONAL_WAR_NOTE_CLOSE_CONTROLLER,a)then
removeNotification(g.nationalWarConst.NATIONAL_WAR_NOTE_CLOSE_CONTROLLER,a)
end
end
function dispose(a)
a:removeNoter()
a:removeArmatures()
a._proxy=nil
a._data=nil
a._panel=nil
a._isSending=false
if a._touch_city_sprite then
a._touch_city_sprite:removeFromParentAndCleanup(true)
end
a._touch_city_sprite=nil
super.dispose(a)
end end)
_R("game/modules/nationalWar/panel/NationalWarRankListCell",function(...) module(...,_SU"BaseListViewCell",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
HeadIcon=_RU"headIcon.headIcon"
function ctor(a)
super.ctor(a)
a.proxy=NationalWarProxy:ins()
a.countryTab={"national_wei","national_shu","national_wu","national_qun"}
a.countryNameTab={lang("ui_682"),lang("ui_683"),lang("ui_684"),lang("ui_685")}
a.rankBgArray={"public_bg_l2_di","public_bg_l2_di","public_bg_l2_di","public_bg_l2_di"}
a.rankIconArray={"public_icon_rank1","public_icon_rank2","public_icon_rank3"}
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_national_war_rankListPersonalCell")
a:addChild(a._panel)
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_jifen_des=a._panel:getUIByName("Label_jifen_des")
a._lb_jifen_num=a._panel:getUIByName("Label_jifen_num")
a._lb_fight=a._panel:getUIByName("Label_fight")
a._pl_headicon=a._panel:getUIByName("Panel_headicon")
a._pl_fightnum=a._panel:getUIByName("Panel_fightnum")
a._label_alliance=a._panel:getUIByName("Label_alliance")
a.rankIcon=a._panel:getUIByName("Image_ranking")
a._lb_rank=a._panel:getUIByName("Label_rank_number")
a._lb_rank:setVisible(false)
a.rankBgIcon=a._panel:getUIByName("Image_lvBg")
a.rankLabel=a._panel:getUIByName("Label_ranking")
a.ZDLLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a._pl_fightnum:addChild(a.ZDLLab)
end
function setData(a,b,c)
a.index=c
a.data=b
if b["country_id"]then
a.type=1
a.jifen_des=lang("ui_1316")
a.jifen=b["score"]
a.alliance_des=string.format(lang("translate_2905"),b.leader_name,b.leader_server_id%10000)
elseif b["damage_num"]then
a.type=2
a.jifen_des=lang("ui_3521")
a.jifen=b["damage_num"]
a.alliance_des=a.proxy:getNationalNameByNationalId(b.belong_country_id)
elseif b["kill_num"]then
a.type=3
a.jifen_des=lang("translate_2748")
a.jifen=b["kill_num"]
a.alliance_des=a.proxy:getNationalNameByNationalId(b.belong_country_id)
elseif b["defend_num"]then
a.type=4
a.jifen_des=lang("translate_2749")
a.jifen=b["defend_num"]
end
a:setHeroInfo()
a:setHeroIcon()
a.rankIndex=c
a:_refreshContent()
end
function setHeroIcon(a)
if a.type==1 then
a:createIcon()
else
a:setHeadImage()
end
end
function setHeadImage(a)
a:_removeHeadImage()
local b=a.data.quality
local c=a.data.dress_id
local d=a.data.avatar_id or 0
local e=a.data.title_id
a.headImage=HeadIcon:new()
local f={
utid=a.data.utid,
size=100,
quality=b,
fashionId=c,
frameId=d,
title_id=e,
}
a.headImage:setData(f)
a._pl_headicon:addChild(a.headImage)
end
_B(_M,"_removeHeadImage",2243,"createIcon",6302,"closeIcon",2247)
function setHeroInfo(a)
if a.type==1 then
a._lb_name:setText(a.countryNameTab[a.data["country_id"]])
else
a._lb_name:setText(string.format("%s.s%s",a.data["uname"],a.data["server_id"]%10000))
end
a._lb_jifen_des:setText(a.jifen_des)
a._lb_jifen_num:setText(a.jifen)
a._label_alliance:setText(a.alliance_des)
a.ZDLLab:setText(a.data["fight_force"])
end
function setRanking(a)
if a.index==1 then
a._lb_rank_number:setText("")
a._lb_ranking:setText("")
a._img_lvBg:setVisible(false)
a._img_ranking:setVisible(true)
elseif a.index<11 then
a._lb_rank_number:setText("")
a._lb_ranking:setText(a.index)
a._img_lvBg:setVisible(true)
a._img_ranking:setVisible(false)
else
a._lb_rank_number:setText(a.index)
a._lb_ranking:setText("")
a._img_lvBg:setVisible(false)
a._img_ranking:setVisible(false)
end
end
function _refreshContent(a)
local b=nil
local c=nil
if a.rankIndex>3 then
a.rankIcon:setVisible(false)
if a.rankIndex>10 then
a.rankBgIcon:setVisible(false)
else
a.rankBgIcon:setVisible(true)
end
b=a:getTexturePath(a.rankBgArray[4])
a.rankLabel:setText(a.rankIndex)
else
b=a:getTexturePath(a.rankBgArray[a.rankIndex])
c=a:getRankIconPath(a.rankIconArray[a.rankIndex])
a.rankIcon:setVisible(true)
a.rankBgIcon:setVisible(false)
a.rankIcon:loadTexture(c)
a.rankLabel:setText(" ")
end
end
_B(_M,"getTexturePath",2045,"getRankIconPath",2044)
function dispose(a)
a:closeIcon()
a:_removeHeadImage()
super.dispose(a)
end end)
_R("game/modules/nationalWar/panel/NationalWarRankListPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
NationalWarRankListCell=_RM"nationalWar.panel.NationalWarRankListCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
_B(_M,"ctor",3179)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_rankList")
a:addWidget(a.panel)
a._list_view=a.panel:getUIByName("ListView_show")
a._btn_group_reward=a.panel:getUIByName("Button_groupreward")
a._btn_per_kill=a.panel:getUIByName("Button_personal_kill")
a._btn_per_hurt=a.panel:getUIByName("Button_personal_hurt")
a._btn_per_defend=a.panel:getUIByName("Button_personal_defend")
a.lb_jifen=a.panel:getUIByName("Label_jifen")
a.lb_jifenNum=a.panel:getUIByName("Label_jifenNum")
a.lb_myRank=a.panel:getUIByName("Label_myRank")
a.lb_rankNum=a.panel:getUIByName("Label_rankNum")
a.lb_targetRank=a.panel:getUIByName("Label_targetRank")
a.lb_rankNum_target=a.panel:getUIByName("Label_rankNum_target")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_group_reward,a._btn_per_kill,a._btn_per_hurt,a._btn_per_defend}
local c={}
c[a._btn_group_reward]=function()a:updateList(1)end
c[a._btn_per_hurt]=function()a:updateList(2)end
c[a._btn_per_kill]=function()a:updateList(3)end
c[a._btn_per_defend]=function()a:updateList(4)end
a.tabButtons:setBtnList(b)
local d={}
d[4]=true
a.tabButtons:setBtnVisible(d)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a:updateList(1)
a.lb_jifenNum:setText(a.proxy:getMyNationalName())
end
function updateList(a,b)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,NationalWarRankListCell,140,5)
local c=function(c)
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(c.rankInfo)
a:setMyselfRankByType(b,c.myRank)
end
a.proxy:getRankListByType(b,c)
end
function setMyselfRankByType(a,b,c)
local d=""
local e=0
if b==1 then
d=lang("ui_3520")
e=c["score"]
elseif b==2 then
d=lang("ui_3521")
e=c["damage_num"]
elseif b==3 then
d=lang("translate_2748")
e=c["kill_num"]
elseif b==4 then
d=lang("translate_2749")
e=c["defend_num"]
end
if tonumber(e)==0 then
a.lb_rankNum:setText(lang("armRecuit_9"))
else
a.lb_rankNum:setText(c["rank"])
end
a.lb_targetRank:setText(d)
a.lb_rankNum_target:setText(e)
end
function getName(a)return g.panelNameConst.nationalWarRankListPanel end
function dispose(a)a.proxy:clearRankInfo()super.dispose(a)end end)
_R("game/modules/nationalWar/panel/NationalWarRewardPreviewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_topKing_reward_preview_cell")
a:addChild(a._panel)
a._lb_rank=a._panel:getUIByName("Label_rank")
g.util.addLabelStroke(a._lb_rank)
a._list_view=a._panel:getUIByName("ListView_rewards")
end
function setData(a,b,c)a._data=b a:updateLayout()end
_B(_M,"updateLayout",7795) end)
_R("game/modules/nationalWar/panel/NationalWarRewardPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
NationalWarRewardPreviewCell=_RM"nationalWar.panel.NationalWarRewardPreviewCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
_B(_M,"ctor",3179)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_reward_preview")
a:addWidget(a.panel)
a._list_view=a.panel:getUIByName("ListView_rewards")
a._btn_group_reward=a.panel:getUIByName("Button_group_reward")
a._btn_per_kill=a.panel:getUIByName("Button_per_kill")
a._btn_per_hurt=a.panel:getUIByName("Button_per_hurt")
a._btn_per_defend=a.panel:getUIByName("Button_per_defend")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_group_reward,a._btn_per_kill,a._btn_per_hurt,a._btn_per_defend}
local c={}
c[a._btn_group_reward]=function()a:updateList(1)end
c[a._btn_per_kill]=function()a:updateList(2)end
c[a._btn_per_hurt]=function()a:updateList(3)end
c[a._btn_per_defend]=function()a:updateList(4)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
local d={}
d[4]=true
a.tabButtons:setBtnVisible(d)
a:updateList(1)
end
function updateList(a,b)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,NationalWarRewardPreviewCell,168,2)
local c=a.proxy:getRewardPreviewByType(b)
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(c)
end
function getName(a)return g.panelNameConst.nationalWarRewardPreviewPanel end
function dispose(a)
super.dispose(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
end end)
_R("game/modules/nationalWar/record/NationalWarMapRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
_B(_M,"ctor",980)
function setData(a,b)
super.setData(a,b)
if not b then
return
end
a.data=b
a.proxy=NationalWarProxy:ins()
a.button_record:setVisible(false)
if a.data.record_id and a.data.record_id~=0 then
a.button_record:setVisible(true)
end
a:setTime()
if a.data.is_world then
a:setWorldReport()
end
if a.data.is_personal then
a:setPersoalReport()
end
end
function setTime(a)
local b=g.timeUtil:getDateByTime(a.data.time)
a.label_time:setText(string.format("%04d-%02d-%02d %02d:%02d:%02d",b.year,b.month,b.day,b.hour,b.min,b.sec))
end
function setWorldReport(a)
local b=a.proxy:getNationalNameByNationalId(a.data.atk_country_id)
local c=a.proxy:getNationalNameByNationalId(a.data.def_country_id)
local d=g.mainData.nationalWarData:getDbCityData()[a.data.city_id].city_name
if a.data.type==1 then
a.label_content:setText(string.format(lang("translate_2735"),b,c,d))
end
if a.data.type==3 then
if a.data.win==1 then
if a.data.final then
a.label_content:setText(string.format(lang("translate_2736"),c,d,b))
else
a.label_content:setText(string.format(lang("translate_2737"),d,b,c))
end
end
if a.data.win==0 then
if a.data.final then
a.label_content:setText(string.format(lang("translate_2738"),c,b,d))
else
a.label_content:setText(string.format(lang("translate_2737"),d,c,b))
end
end
end
end
function setPersoalReport(a)
local b=a.proxy:getInfo().user.country_id
local c=g.mainData.nationalWarData:getDbCityData()[a.data.city_id].city_name
if a.data.type==1 then
local d=a.proxy:getNationalNameByNationalId(a.data.country_id)
local e=g.mainData.nationalWarData:getDbCityData()[a.data.last_city_id].city_name
local f=g.mainData.nationalWarData:getDbCityData()[a.data.last_city_id].is_start>0 and true or false
if f then
a.label_content:setText(string.format(lang("translate_2739"),d,c))
else
a.label_content:setText(string.format(lang("translate_2740"),e,c))
end
end
if a.data.type==2 then
local h=a.proxy:getNationalNameByNationalId(a.data.country_id)
local i=g.mainData.nationalWarData:getDbCityData()[a.data.last_city_id].city_name
local j=g.mainData.nationalWarData:getDbCityData()[a.data.last_city_id].is_start>0 and true or false
if j then
a.label_content:setText(string.format(lang("translate_2741"),c))
else
a.label_content:setText(string.format(lang("translate_2742"),i,c))
end
end
if a.data.type==3 then
local k=a.proxy:getNationalNameByNationalId(a.data.atk_country_id)
local l=a.proxy:getNationalNameByNationalId(a.data.def_country_id)
local m=string.format("s%s %s",a.data.server_id%10000,a.data.uname)
if a.data.def_country_id then
m=a.data.uname
end
if a.data.win==1 and b==a.data.atk_country_id then
a.label_content:setText(string.format(lang("translate_2743"),c,l,m))
end
if a.data.win==0 and b==a.data.atk_country_id then
a.label_content:setText(string.format(lang("translate_2744"),c,l,m))
end
if a.data.win==1 and b~=a.data.atk_country_id then
a.label_content:setText(string.format(lang("translate_2745"),c,k,m))
end
if a.data.win==0 and b~=a.data.atk_country_id then
a.label_content:setText(string.format(lang("translate_2746"),c,k,m))
end
end
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_reportmain_Cell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_time=a.panel:getUIByName("Label_time")
a.label_content=a.panel:getUIByName("Label_des")
a.button_record=a.panel:getUIByName("Button_replay")
a.button_record:setVisible(false)
g.util.addLabelStroke(a.label_time,ccc3(0,0,0))
g.util.addLabelStroke(a.label_content,ccc3(0,0,0))
end
function record(a,b)
a.proxy:csGetBattleRecord(function(a)
NationalWarBattleReportProxy=require("game.modules.nationalWar.fight.NationalWarBattleReportProxy")
NationalWarBattleReportProxy:ins():parseData(a)
g.moduleManager.open(g.sceneNameConst.nationalWarBattleReportScene,nil,true)
end,b)
end
function createTabEvent(a)
local b={}
b["Button_replay"]=function()a:record(a.data.record_id)end
return b
end
function createTabSound(a)
local b={}
b["Button_replay"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"dispose",224) end)
_R("game/modules/nationalWar/record/NationalWarMapRecordPanel",function(...) module(...,_SU"BasePanel",_PS)
NationalWarProxy=_RM"nationalWar.NationalWarProxy"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
NationalWarMapRecordCell=_RM"nationalWar.record.NationalWarMapRecordCell"
function ctor(a,b,c)
super.ctor(a)
a.proxy=NationalWarProxy:ins()
a.data=c
a:setOutSideClose(true)
a:addNoter()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_reportmain")
a:addWidget(a.panel)
a.btn_group_report=a.panel:getUIByName("Button_groupreport")
a.btn_personal_report=a.panel:getUIByName("Button_personal_report")
a.listView_show=a.panel:getUIByName("ListView_show")
a.tabButtons=TabButtonList:new()
local b={a.btn_group_report,a.btn_personal_report}
local c={}
c[a.btn_group_report]=function()a:switchGroupHanlder()end
c[a.btn_personal_report]=function()a:switchPersonalHanlder()end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setDefaultSelect(a.btn_group_report)
a:switchGroupHanlder()
end
function initListView(a)
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView_show,NationalWarMapRecordCell,120,5,1,120,0)
end
_B(_M,"removeListView",2127)
function switchGroupHanlder(a)
a:removeListView()
a:initListView()
a.proxy:csGetWorldLog(function(b)
a:updateList(b.log)
end)
end
function switchPersonalHanlder(a)
a:removeListView()
a:initListView()
a.proxy:csPersonalLog(function(b)
a:updateList(b.log)
end)
end
function updateList(a,b)
table.sort(b,function(a,b)
return a.time>b.time
end)
a.listViewAdapter:resetData(b)
a.listViewAdapter:jumpToPercent(0)
end
function setBlack(a)a:setBlackBg(false)end
function addNoter(a)
if not hasNotification(g.nationalWarConst.NATIONAL_WAR_RECORD_OPEN,a)then
regNotification(g.nationalWarConst.NATIONAL_WAR_RECORD_OPEN,a.setBlack,a)
end
end
function removeNoter(a)
if hasNotification(g.nationalWarConst.NATIONAL_WAR_RECORD_OPEN,a)then
removeNotification(g.nationalWarConst.NATIONAL_WAR_RECORD_OPEN,a)
end
end
function getName(a)return g.panelNameConst.nationalWarMapRecordPanel end
_B(_M,"createTabEvent",533,"createTabSound",533)
function dispose(a)
a:removeNoter()
a:removeListView()
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/nationalWar/selectCountry/NationalSelectCountryCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeroConst=_RC"HeroConst"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",1015,"dispose",224)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_national_selectCountry_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_country=a._panel:getUIByName("Image_country")
a._img_bottom=a._panel:getUIByName("Image_di")
local b=a._panel:getSize()
local c=ccp(b.width*0.5,b.height*0.5)
a._select_armature=UIEffectUtil:playArmature("zhenyingzhuanhuanTX_xuanzhong","zhenyingzhuanhuanTX_xuanzhong_changtai",c,0,a._panel,2)
end
_B(_M,"setData",3636)
function updateCell(a)
a._country_armature=a:removeCountryEffect(a._country_armature)
local b=a:getEffectNameByCountry(a._data)
local c=ccp(a._img_country:getPosition())
local d=ccp(c.x,60)
a._country_armature=UIEffectUtil:playArmature(b,nil,d,1,a._panel,1)
a._country_armature:setScale(0.85)
a._country_armature:setAnchorPoint(CCPoint(0.5,0))
a._country_armature:setPosition(d)
local e=a._panel:getUIByName("Panel_3")
a._guang_armature=a:removeCountryEffect(a._guang_armature)
local f=a:getGuangNameByCountry(a._data)
local g=ccp(d.x,40)
a._guang_armature=UIEffectUtil:playArmature(f,nil,g,0,e,0)
a._guang_armature:setScale(0.8)
local h=a:getBgNameByCountry(a._data)
a._img_country:loadTexture(h)
a._select_armature:setVisible(false)
end
_B(_M,"getBgNameByCountry",5714,"getEffectNameByCountry",4953,"getGuangNameByCountry",4954,"removeCountryEffect",2991,"updateSelect",2016) end)
_R("game/modules/nationalWar/selectCountry/NationalSelectCountryPanel",function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"NationalSelectCountryCell=_RM"nationalWar.selectCountry.NationalSelectCountryCell"HeroConst=_RC"HeroConst"
function dispose(a)g.assetManager:removeRes"common/qizhiTX_qun"g.assetManager:removeRes"common/qizhiTX_wuguo"g.assetManager:removeRes"common/qizhiTX_shuguo"g.assetManager:removeRes"common/qizhiTX_weiguo"g.assetManager:removeRes"common/zhenyingzhuanhuanTX_xuanzhong"g.assetManager:removeRes"common/qizhiTX_qun_guang"g.assetManager:removeRes"common/qizhiTX_shuguo_guang"g.assetManager:removeRes"common/qizhiTX_weiguo_guang"g.assetManager:removeRes"common/qizhiTX_wuguo_guang"super.dispose(a)end
function ctor(a,b,c)super.ctor(a)g.assetManager:loadRes"common/qizhiTX_qun"g.assetManager:loadRes"common/qizhiTX_wuguo"g.assetManager:loadRes"common/qizhiTX_shuguo"g.assetManager:loadRes"common/qizhiTX_weiguo"g.assetManager:loadRes"common/zhenyingzhuanhuanTX_xuanzhong"g.assetManager:loadRes"common/qizhiTX_qun_guang"g.assetManager:loadRes"common/qizhiTX_shuguo_guang"g.assetManager:loadRes"common/qizhiTX_weiguo_guang"g.assetManager:loadRes"common/qizhiTX_wuguo_guang"a._data=c a.isBtnLock=false a._lst_select_index=0 a.maxNum=40 a.speedUpNum=15 a:initLayout()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_national_selectCountry"a:addWidget(a._panel)a._panel:addTouchBeginSoundMap(a:createTabSound())a._panel:addEvent(a:createEventTable())local b=a._panel:getUIByName"ListView_show"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(b,NationalSelectCountryCell,205,40)a._list_adapter:setBoundariesGap(0,0,10,0)local c=a._panel:getUIByName"Label_title"g.util.addLabelStroke(c)local d=a._panel:getUIByName"Button_confirm"d:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)a:refreshItems()end
function refreshItems(a)local b={}b[1]=HeroConst.country_wei b[2]=HeroConst.country_shu b[3]=HeroConst.country_wu b[4]=HeroConst.country_qun a._list_adapter:resetData(b)end
function updateSelect(a)if a.lst_cell then a.lst_cell:updateSelect(false)end AudioEngine.playEffectByID(533)local b=a._list_adapter:getCellByIndex(a._lst_select_index)b:updateSelect(true)a.lst_cell=b end
function createEventTable(a)local b={}b.Button_confirm=function()a:closeHandler()end return b end
_B(_M,"createTabSound",1820)
function closeHandler(a)if a.isBtnLock then return end a.isBtnLock=true local b=a._data or math.random(1,4)a._lst_select_index=b a:updateSelect()g.util:performWithDelay(a,function()g.moduleManager.open(g.panelNameConst.nationalSelectCountryShowPanel,b)a:close()end,.05)end
function getName(a)return g.panelNameConst.nationalSelectCountryPanel end end)
_R("game/modules/nationalWar/selectCountry/NationalSelectCountryShowPanel",function(...) module(...,_SU"BasePanel",_PS)HeroConst=_RC"HeroConst"UIEffectUtil=require"ui.UIEffectUtil"
function dispose(a)g.assetManager:removeRes"common/nationalwarTX"g.assetManager:removeRes"common/qizhiTX_qun"g.assetManager:removeRes"common/qizhiTX_wuguo"g.assetManager:removeRes"common/qizhiTX_shuguo"g.assetManager:removeRes"common/qizhiTX_weiguo"g.assetManager:removeRes"common/zhenyingzhuanhuanTX_xuanzhong"g.assetManager:removeRes"common/qizhiTX_qun_guang"g.assetManager:removeRes"common/qizhiTX_shuguo_guang"g.assetManager:removeRes"common/qizhiTX_weiguo_guang"g.assetManager:removeRes"common/qizhiTX_wuguo_guang"super.dispose(a)end
function ctor(a,b,c)super.ctor(a)a._data=c a.countryNameTab={lang"ui_3936",lang"translate_1815",lang"translate_1816",lang"translate_1817"}g.assetManager:loadRes"common/nationalwarTX"g.assetManager:loadRes"common/qizhiTX_qun"g.assetManager:loadRes"common/qizhiTX_wuguo"g.assetManager:loadRes"common/qizhiTX_shuguo"g.assetManager:loadRes"common/qizhiTX_weiguo"g.assetManager:loadRes"common/zhenyingzhuanhuanTX_xuanzhong"g.assetManager:loadRes"common/qizhiTX_qun_guang"g.assetManager:loadRes"common/qizhiTX_shuguo_guang"g.assetManager:loadRes"common/qizhiTX_weiguo_guang"g.assetManager:loadRes"common/qizhiTX_wuguo_guang"a:setBlackBg()a:initLayout()a:setData()end
_B(_M,"initLayout",6567,"setData",6905,"setPanel",7727,"getBgNameByCountry",5714,"getEffectNameByCountry",4953,"getGuangNameByCountry",4954,"removeCountryEffect",2991)
function getName(a)return g.panelNameConst.nationalSelectCountryShowPanel end end)
_R("game/modules/nationalWar/shop/NationalWarShopBuyPanel",function(...) module(...,_SM"shop.components.shopBuy.ShopBuyPanel",_PS)
NationalWarShopProxy=_RM"nationalWar.shop.NationalWarShopProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=NationalWarShopProxy:ins()
a:initLayout()
local c={...}
a.iteminfo=c[1]
a:setBuyInfo(a.iteminfo)
end
_B(_M,"dispose",1024,"showFinished",229)
function getName(a)return g.panelNameConst.nationalWarShopBuyPanel end end)
_R("game/modules/nationalWar/shop/NationalWarShopPanel",function(...) module(...,_SM"shop.BaseShopPanel",_PS)
NationalWarShopView=_RM"nationalWar.shop.NationalWarShopView"
function ctor(a,b)
super.ctor(a,b)
a.panel=NationalWarShopView:new({closeCb=function()a:close()end,flag=true})
a:addWidget(a.panel)
a:setBlackBg()
a:playShopSound()
a:panelReady()
end
_B(_M,"showFinished",2,"dispose",2076)
function getName(a)return g.panelNameConst.nationalWarShopPanel end end)
_R("game/modules/nationalWar/shop/NationalWarShopProxy",function(...) module(...,_SM"shop.BaseShopProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.shopType=g.shopConst.SHOP_TYPE_NATIONALWAR
a.bindableData=g.mainData.shopNationalWarData
a:readCommonQuickBuyData()
end end)
_R("game/modules/nationalWar/shop/NationalWarShopView",function(...) module(...,_SM"shop.BaseShopView",_PS)
NationalWarShopProxy=_RM"nationalWar.shop.NationalWarShopProxy"
function ctor(a,b)
super.ctor(a,b)
a.proxy=NationalWarShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.proxy:checkDataAvialable(function(...)a:init();end)
end
function _addNoter(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_NATIONALWAR_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_NATIONALWAR_REFRESH,a._refresh,a)
end
function _removeNoter(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_NATIONALWAR_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_NATIONALWAR_REFRESH,a)
end end)
_R("game/modules/nationalWar/task/NationalWarTaskCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
NationalWarTaskProxy=_RM"nationalWar.task.NationalWarTaskProxy"
function ctor(a)
a.proxy=NationalWarTaskProxy:ins()
a:initLayout()
super.ctor(a)
end
function setData(a,b)
super.setData(a,b)
a.data=b
if not a.data then
return
end
a.db_data=g.databaseManager.nationalWarTaskReader:getRowById(a.data.task_id)
a.label_name:setText(a.db_data.name)
a.label_progress:setText(string.format(lang("translate_2872"),g.util.dealNumToQianStr(a.data.num),g.util.dealNumToQianStr(a.db_data.num)))
if a.data.state==0 then
a.image_gotten:setVisible(true)
a.btn_get:setVisible(false)
elseif a.data.state==1 then
a.btn_get:setVisible(true)
a.image_gotten:setVisible(false)
g.util:shader(a.btn_get,1)
a.btn_get:setTouchEnabled(false)
elseif a.data.state==2 then
a.btn_get:setVisible(true)
a.image_gotten:setVisible(false)
g.util:shader(a.btn_get,0)
a.btn_get:setTouchEnabled(true)
end
if a.db_data.icon and#a.db_data.icon>0 then
a:createIcon(a.db_data.icon[1])
end
a:dealRewards()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_task_cell")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.btn_get=a.panel:getUIByName("Button_get")
a.image_gotten=a.panel:getUIByName("Image_gotten")
a.label_progress_num_des=a.panel:getUIByName("Label_progress_num_des")
a.label_progress_num_des:setVisible(false)
a.label_progress_num=a.panel:getUIByName("Label_progress_num")
a.label_progress_num:setVisible(false)
a.label_progress=a.panel:getUIByName("Label_progress")
a.panel_pos=a.panel:getUIByName("Panel_position")
g.util.addLabelStroke(a.label_name)
g.util.addLabelStroke(a.label_progress_num)
g.util.addLabelStroke(a.label_progress)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createIcon(a,b)
if a._icon and not tolua.isnull(a._icon)then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
if type(b)=="table"then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
else
a._icon=TopKingIcon:new()
a._icon:setId(b)
end
a._icon:setAnchorPoint(CCPoint(0,0))
a.panel_pos:addChild(a._icon)
end
function dealRewards(a)
a:removeItems()
a._items={}
local b=0
local c=1
for d,e in ipairs(a.db_data.task_reward)do
local f=a:getRewardIcon(e)
a:addChild(f)
local g=160+c*125
f:setPosition(ccp(g,20))
c=c+1
table.insert(a._items,f)
end
end
_B(_M,"getRewardIcon",7789,"createTabSound",1945,"createEventTable",2624)
function getReward(a)a.proxy:csGetReward(a.data.task_id)end
_B(_M,"removeItems",4689)
function dispose(a)super.dispose(a)a:removeItems()end end)
_R("game/modules/nationalWar/task/NationalWarTaskPanel",function(...) module(...,_SU"BasePanel",_PS)
NationalWarTaskProxy=_RM"nationalWar.task.NationalWarTaskProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
NationalWarTaskCell=_RM"nationalWar.task.NationalWarTaskCell"
function ctor(a,b,c)
super.ctor(a)
a.data=c
a.listViewNationalAdapter=nil
a:setOutSideClose(true)
a.proxy=NationalWarTaskProxy:ins()
a.proxy:checkDataAvialable(function()
a:initLayout()
a:addNoter()
a:initNationalListView()
end)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_national_war_task")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView_national_list=a.panel:getUIByName("ListView_reward")
a.btn_get_all=a.panel:getUIByName("Button_get_all")
end
function initNationalListView(a)
a:btnState()
a:removeNationalListView()
a.listViewNationalAdapter=ListViewWithBaseCellAdapter:new()
a.listViewNationalAdapter:regUI(a.listView_national_list,NationalWarTaskCell,134,5,1,134,0)
local b=a.proxy:getInfoList()
a.listViewNationalAdapter:resetData(b)
end
_B(_M,"removeNationalListView",2128)
function btnState(a)
local b=g.mainData.nationalWarTaskData:canGetReward()
if b then
a.btn_get_all:setTouchEnabled(true)
g.util:shader(a.btn_get_all,0)
else
a.btn_get_all:setTouchEnabled(false)
g.util:shader(a.btn_get_all,1,true)
end
end
function getName(a)return g.panelNameConst.nationalWarTaskPanel end
function createTabEvent(a)
local b={}
b["Button_get_all"]=function()a:getAllReward()end
return b
end
_B(_M,"createTabSound",1947)
function getAllReward(a)a.proxy:csGetAllReward()end
function addNoter(a)
g.mainData.nationalWarTaskData:bindSetter("flag_for_client",a.initNationalListView,a)
end
function removeNoter(a)g.mainData.nationalWarTaskData:unbindSetter("flag_for_client",a)end
function dispose(a)
a.panel=nil
super.dispose(a)
a:removeNoter()
a:removeNationalListView()
end end)
_R("game/modules/nationalWar/task/NationalWarTaskProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.nationalWarTaskData}end
_B(_M,"_moduleRequestMethodName",320)
function parseData(a,b)g.mainData.nationalWarTaskData:parseData(b)end
function getInfo(a)return g.mainData.nationalWarTaskData:getInfo()end
function setInfo(a,b)g.mainData.nationalWarTaskData:setInfo(b)end
function getInfoList(a)
local b=a:getInfo()
table.sort(b,function(a,b)
if a.state==b.state then
local c=g.databaseManager.nationalWarTaskReader:getRowById(a.task_id)
local d=g.databaseManager.nationalWarTaskReader:getRowById(b.task_id)
if c.type==d.type then
return c.num<d.num
else
return c.type<d.type
end
else
return a.state>b.state
end
end)
return b
end
function csGetReward(a,b)
g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_TASK_GET_REWARD,function(c,d)
if c=="end"then
g.alertSuspend:showAlert(lang("translate_2870"))
return
end
if c=="unfinished"then
g.alertSuspend:showAlert(lang("translate_2871"))
return
end
if c=="received"then
g.alertSuspend:showAlert(lang("translate_2648"))
return
end
if c=="ok"then
local e=g.databaseManager.nationalWarTaskReader:getRowById(b)
g.rewardManager:addRewardsByFixTb(e.task_reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e.task_reward)
local f=a:getInfo()
for h,i in pairs(f)do
if i.task_id==b then
i.state=0
break
end
end
g.mainData.nationalWarTaskData.flag_for_client=(not g.mainData.nationalWarTaskData.flag_for_client)and true or false
a:setInfo(f)
end
end,{b})
end
function csGetAllReward(a)
g.network:sendMsg(g.netConst.CS_NATIONAL_WAR_TASK_GET_ALL_REWARD,function(b,c)
if b=="end"then
g.alertSuspend:showAlert(lang("translate_2870"))
return
end
if b=="unfinished"then
g.alertSuspend:showAlert(lang("translate_2871"))
return
end
if b=="received"then
g.alertSuspend:showAlert(lang("translate_2648"))
return
end
if b=="ok"then
local d=a:getInfo()
g.util.dump(d,"NationalWarTaskProxyNationalWarTaskProxyNationalWarTaskProxy")
local e={}
for f,h in pairs(d)do
if h.state==2 then
local i=g.databaseManager.nationalWarTaskReader:getRowById(h.task_id)
for j,k in ipairs(i.task_reward)do
table.insert(e,k)
end
h.state=0
end
end
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
g.mainData.nationalWarTaskData.flag_for_client=(not g.mainData.nationalWarTaskData.flag_for_client)and true or false
a:setInfo(d)
end
end,{})
end end)
