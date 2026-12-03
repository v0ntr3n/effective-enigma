local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/unifyWorld/UnifyWorldMainScene",function(...) module(...,_SU"BaseScene",_PS)UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"UnifyWorldChatMainComponent=_RM"unifyWorld.chat.UnifyWorldChatMainComponent"UnifyWorldPowerTips=_RM"unifyWorld.ui.UnifyWorldPowerTips"
function ctor(a,b)super.ctor(a,b)a._timeLblAdapter=nil a.power_info=nil a.db_config=nil a.power_tip=nil a.proxy=UnifyWorldProxy:ins()end
_B(_M,"sceneReady",228)
function enterShow(a,b)super.enterShow(a)if b=="init"then a:dataReady()return end a.proxy:checkDataAvialable(function(...)a:dataReady()end)end
function dataReady(a)a.proxy:enterUnify()a:loadEffect()a:unifyWorldFirstOpen()a:initLayout()a:addNoter()a:sceneReady()a:refreshUI()a:initComponent()end
function unifyWorldFirstOpen(a)local b=g.mainData.configData:getConfig"unifyWorldLastCloseEndTime"local c=g.timeManager:getServerTime()if b<c then g.mainData.configData:setConfig("unifyWorldLastCloseEndTime",g.mainData.unifyWorldData:getCloseEndTime())g.moduleManager.open(g.panelNameConst.unifyWorldSelectCountryShowPanel,a.proxy:getMyCountryId())end end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_unifyworld_map"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._image_info_bg=a._panel:getUIByName"Image_bgSmall"a._btn_left=a._panel:getUIByName"Button_left"a._btn_right=a._panel:getUIByName"Button_right"a._btn_right:setVisible(false)a._lb_period_title=a._panel:getUIByName"Label_time"a._lb_period_time=a._panel:getUIByName"Label_Time_des"a._lb_dong_score=a._panel:getUIByName"Label_dong_score"a._lb_lian_score=a._panel:getUIByName"Label_lian_score"a._lb_our_num=a._panel:getUIByName"Label_our_num"a._btn_challenge=a._panel:getUIByName"Button_challenge"a._lb_challenge_time=a._panel:getUIByName"Label_challenge_time"a.label_progress_num=a._panel:getUIByName"Label_left"a.img_redpoint_bingli=a._panel:getUIByName"Image_redpoint_bingli"a.img_redpoint_bingli:setVisible(false)a.img_redpoint_talk=a._panel:getUIByName"Image_redpoint_talk"a.img_redpoint_talk:setVisible(a.proxy.chatRp)a._panel_bottom=a._panel:getUIByName"Panel_bottom"a._panel_city2=a._panel:getUIByName"Panel_dong_click"a._panel_city1=a._panel:getUIByName"Panel_lian_click"a._panel_effect_safe=a._panel:getUIByName"Panel_safe_effect"a._panel_effect_luoyang=a._panel:getUIByName"Panel_luoyang_effect"a._panel_huoyan=a._panel:getUIByName"Panel_huoyan"a._panel_challenge=a._panel:getUIByName"Panel_challenge"a._btn_shop=a._panel:getUIByName"Button_shop"a._lb_shop_timenum=a._panel:getUIByName"Label_shop_timenum"a._lb_shop_timenum_des=a._panel:getUIByName"Label_shop_timenum_0"a._lb_shop_timebg=a._panel:getUIByName"Image_shop_timebg"g.util.addLabelStroke(a._lb_shop_timenum,ccc3(0,0,0))g.util.addLabelStroke(a._lb_shop_timenum_des,ccc3(0,0,0))g.util.addLabelStroke(a._lb_our_num,ccc3(0x5c,0x33,0x20))g.util.addLabelStroke(a._panel:getUIByName"Label_single_name",ccc3(0x5c,0x33,0x20))a:initEffect()a:updateEffByState()end
function initEffect(a)a.effect_safe=g.uiEffectUtil:playArmature("unifyworld_safecityTX","unifyworld_safecityTX",ccp(0,0),1,a._panel_effect_safe)a.effect_luoyang=g.uiEffectUtil:playArmature("unifyworld_luoyangcityTX","unifyworld_luoyangcityTX",ccp(0,0),1,a._panel_effect_luoyang)a.effect_jizhanqi=g.uiEffectUtil:playArmature("bg_effect_unifyworld_jizhanqiTX","bg_effect_unifyworld_jizhanqiTX",ccp(0,0),1,a._panel_huoyan)a.effect_challenge=g.uiEffectUtil:playArmature("unifyworld_dantiaoTX","unifyworld_dantiaoTX",ccp(0,0),1,a._panel_challenge)a._panel_challenge:setVisible(false)end
function updateEffByState(a)local b=a.proxy:getPeriod()local c=false local d=false if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then c=true elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then d=true elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_CLOSE then else end a._panel_challenge:setVisible(c)a._panel_huoyan:setVisible(d)end
_B(_M,"onNoteReceived",1074,"initComponent",3881)
function refreshUI(a)a:initOurNum()a:initScore()a:initPeriodTimer()a:setPowerProgress()a:setSingleChallengeTime()a:setShopTime()a:addTimer()a:setPowerRP()end
_B(_M,"setPowerRP",2436)
function setSingleChallengeTime(a)a._lb_challenge_time:setText(a.proxy:getSingleChallengeTime())end
function initOurNum(a)a._lb_our_num:setText(string.format(lang"translate_3003",a.proxy:getOurNum()))end
_B(_M,"initScore",6280,"initPeriodTimer",8257,"_lessTimerChangeFuncPeriod",2314,"_lessTimerCompletePeriod",154,"removeTimePeriod",2122,"closeHandler",531)
function onClickLuoYang(a)g.moduleManager.open(g.sceneNameConst.unifyWorldMapScene,nil,true)end
function onClickSafe(a)g.moduleManager.open(g.sceneNameConst.unifyWorldMemberInfoScene,{_type="safe",list=a.proxy:getSafeList()},true)end
function onClickDong(a)a.proxy:getCountryHomeUser(2,function(b)g.moduleManager.open(g.sceneNameConst.unifyWorldMemberInfoScene,{_type="dong",list=a.proxy:mappingData(b,"dong")},true)end)end
function onClickLian(a)a.proxy:getCountryHomeUser(1,function(b)g.moduleManager.open(g.sceneNameConst.unifyWorldMemberInfoScene,{_type="lian",list=a.proxy:mappingData(b,"lian")},true)end)end
function record(a)g.moduleManager.open(g.panelNameConst.unifyWorldRecordPanel)end
_B(_M,"armAdd",528,"rankList",1187,"reward",1188,"allbrowsing",2907)
function getUpdateFightInfo(a)a.proxy:getUpdateFightInfo()end
_B(_M,"singleCombat",3991,"indroduction",1419)
function onClickMyPos(a)local b=a.proxy:getMyPos()if b=="city"then a:onClickLuoYang()elseif b=="safe"then a:onClickSafe()elseif b=="home"then local c=a.proxy:getInfo().country_id if c==1 then a:onClickLian()end if c==2 then a:onClickDong()end end end
function createTabEvent(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_left=function()a:infoLeft()end b.Button_right=function()a:infoRight()end b.Button_zhanji=function()a:record()end b.Button_arm_add=function()a:armAdd()end b.Button_ranklist=function()a:rankList()end b.Button_reward=function()a:reward()end b.Button_gengxin=function()a:getUpdateFightInfo()end b.Button_challenge=function()a:singleCombat()end b.Button_allbrowsing=function()a:allbrowsing()end b.Button_introduction=function()a:indroduction()end b.Panel_luoyang_click=function()a:onClickLuoYang()end b.Panel_dong_click=function()a:onClickDong()end b.Panel_lian_click=function()a:onClickLian()end b.Panel_safe_click=function()a:onClickSafe()end b.Button_myPosition=function()a:onClickMyPos()end b.Button_chat=function()a:onChat()end b.Button_shop=function()a:onShop()end b.Button_warzone=function()g.moduleManager.open(g.panelNameConst.crossServicedivPanel,2)end b.Button_arm=function()g.mainData.configData:setConfig("unifyWorldPowerOpen",true)a.img_redpoint_bingli:setVisible(false)a.power_tip=UnifyWorldPowerTips:new()a._panel:addChild(a.power_tip)a.power_tip:setData(g.mainData.unifyWorldData:getDbConfigData().arm_des)end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_left=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_right=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_zhanji=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_arm_add=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_ranklist=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_reward=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_gengxin=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_challenge=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_allbrowsing=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_introduction=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_luoyang_click=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_dong_click=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_lian_click=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_safe_click=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_myPosition=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_chat=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_warzone=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_arm=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function onShop(a)if not g.mainData.unifyWorldData:isShopFunctionOpen()then g.tipsManager:showTextTips(lang"translate_437")return end g.shopManager:openShopById(g.shopConst.SHOP_TYPE_UNIFYWORLD)end
_B(_M,"onChat",1186,"infoLeft",6851,"infoRight",6852)
function addTimer(a)a:removeTimer()a.timer=g.timerManager:addTimer(1,function()a:onTimer()a:translateScene()end,nil,0)end
function onTimer(a)a:updateEffByState()a:setShopTime()if not a.proxy:duringActive()then return end a:setPowerProgress()a:initScore()a:setSingleChallengeTime()end
function translateScene(a)local b=a.proxy:getPeriod()if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED or b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_LIKE then a:removeTimer()g.moduleManager.backScene()g.linkTargetManager:linkById(213)end end
function setShopTime(a)if not g.mainData.unifyWorldData:checkShopIsOpen()then a._lb_shop_timebg:setVisible(false)a._lb_shop_timenum_des:setText(lang"ui_662")a._lb_shop_timenum_des:setColor(ccc3(0xff,0x0c,0))return end a._lb_shop_timenum_des:setText(lang"ui_3723")a._lb_shop_timenum_des:setColor(ccc3(0x1f,0xff,0x0e))a._lb_shop_timebg:setVisible(true)a._lb_shop_timenum_des:setVisible(true)local b=g.mainData.unifyWorldData:shopEndTime()local c=g.timeManager:getServerTime()a._lb_shop_timenum:setText(g.timeUtil:getTimeString(b-c))end
_B(_M,"setPowerProgress",5444,"setPowerProgressColor",6521,"removeTimer",2579)
function backScene(a)a.chatComponent:regNote()super.backScene(a)a.proxy:checkDataAvialable(function(...)a:refreshUI()end)end
_B(_M,"hideScene",1273)
function addNoter(a)if not hasNotification(g.unifyWorldConst.UNIFY_WORLD_SCORE_CHANGE,a)then regNotification(g.unifyWorldConst.UNIFY_WORLD_SCORE_CHANGE,a.initScore,a)end if not hasNotification(g.unifyWorldConst.UNIFY_WORLD_POWER_CHANGE,a)then regNotification(g.unifyWorldConst.UNIFY_WORLD_POWER_CHANGE,a.addTimer,a)end if not hasNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE_RP,a)then regNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE_RP,a.onNoteReceived,a)end end
function removeNoter(a)if hasNotification(g.unifyWorldConst.UNIFY_WORLD_SCORE_CHANGE,a)then removeNotification(g.unifyWorldConst.UNIFY_WORLD_SCORE_CHANGE,a)end if hasNotification(g.unifyWorldConst.UNIFY_WORLD_POWER_CHANGE,a)then removeNotification(g.unifyWorldConst.UNIFY_WORLD_POWER_CHANGE,a)end if hasNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE_RP,a)then removeNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE_RP,a)end end
function loadEffect(a)g.assetManager:loadRes"main/chengchizhengduoTX_tupiao"g.assetManager:loadRes"common/unifyworld_safecityTX"g.assetManager:loadRes"common/unifyworld_luoyangcityTX"g.assetManager:loadRes"common/bg_effect_unifyworld_jizhanqiTX"g.assetManager:loadRes"common/unifyworld_dantiaoTX"end
function unloadEffect(a)g.assetManager:removeRes"main/chengchizhengduoTX_tupiao"g.assetManager:removeRes"common/unifyworld_safecityTX"g.assetManager:removeRes"common/unifyworld_luoyangcityTX"g.assetManager:removeRes"common/bg_effect_unifyworld_jizhanqiTX"g.assetManager:removeRes"common/unifyworld_dantiaoTX"end
function clear(a)a.proxy:leaveUnify()a:removeTimer()a:removeTimePeriod()a:unloadEffect()a:removeNoter()if a.chatComponent then a.chatComponent:dispose()end a.proxy=nil end end)
_R("game/modules/unifyWorld/UnifyWorldProxy",function(...) module(...,_SC"BaseProxy",_PS)ChatConst=g.chatConst FightProxy=require"game.battle.fight.FightProxy":ins()CopyAccountDto=_RS"copy.CopyAccountDto"BarrageProxy=_RM("barrage.BarrageProxy"):ins()_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.chatRp=false a.privateChatRp=false a.canSend=true a.worldData={}a.privateData={}a.channel=nil local b=function(b)a:onChatMessage(b)end g.network:regPushCallback("re.unify.chatMessage",b)end
function essentialData(a)return{g.mainData.unifyWorldData}end
_B(_M,"_moduleRequestMethodName",332)
function parseData(a,b)g.mainData.unifyWorldData:parseData(b)end
function getData(a)return g.mainData.unifyWorldData:getData()end
function unifyWorldIsOpen(a)return g.mainData.unifyWorldData:unifyWorldIsOpen()end
function checkUnifyWorldRP(a)return g.mainData.unifyWorldData:checkUnifyWorldRP()end
function getInfo(a)return g.mainData.unifyWorldData:getInfo()end
function setInfo(a,b)g.mainData.unifyWorldData:setInfo(b)end
function getCitysInfo(a)return g.mainData.unifyWorldData:getInfo().va_map end
function getSafeInfo(a)return g.mainData.unifyWorldData:getInfo().va_safe_map end
function getMyCountryId(a)return a:getInfo().country_id end
function getOurNum(a)local b=0 local c=a:getMyCountryId()local d=a:getInfo().va_map or{}for e,f in pairs(d)do if f.npc_id==0 and c==f.country_id then b=b+1 end end return b end
function duringUnifyWorldActive(a)return g.mainData.unifyWorldData:duringUnifyWorldActive()end
function getTimeByDbTime(a,b)return g.mainData.unifyWorldData:getTimeByDbTime(b)end
function getPeriod(a)return g.mainData.unifyWorldData:getPeriod()end
_B(_M,"addUnifyWorldScore",103)
function getTopInfo(a,b)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_GET_TOP_INFO,function(a,c)if b then b(a)end end,{})end
function getFightTimeEnd(a)return g.mainData.unifyWorldData:getFightTimeEnd()end
function getGrainData(a)return g.mainData.unifyWorldData:getGrainData()end
function refreshGrainData(a)return g.mainData.unifyWorldData:refreshGrainData()end
function getOrderData(a)return g.mainData.unifyWorldData:getOrderData()end
function refreshOrderData(a)return g.mainData.unifyWorldData:refreshOrderData()end
function getOrderFightCost(a)return g.mainData.unifyWorldData:getOrderFightCost()end
function getCityPowerInfoByData(a,b)local c=g.mainData.unifyWorldData:getDbConfigData()local d=c.arm_consume[1][1]local e={}for f,h in pairs(b)do e[f]=h end local i=e.occupy_time local j=g.timeManager:getServerTime()local k=a:getFightTimeEnd()j=math.min(k,j)local l=j-i local m=c.arm_consume[1][2]*math.floor(l/d)e.power=e.power-m if e.power<=c.arm_min then e.power=c.arm_min end if e.power>=c.primary_arm then e.power=c.primary_arm end b=e return{power=b.power,left_time=d-(l%d)}end
function getMyPowerInfo(a)local b=g.mainData.unifyWorldData:getDbConfigData()local c=b.arm_consume[1][1]local d=b.primary_arm if not a:isOccupying()then local e=a:getInfo().power+g.mainData.unifyWorldData.unify_power_add_num if e>=b.primary_arm then e=b.primary_arm end return{power=e,left_time=0}end local f local h=g.mainData.userdata.pid local i=g.mainData.userdata.server_id for j,k in pairs(a:getCitysInfo())do if k.pid==h and k.serverId==i then f=k break end end local l=a:getCityPowerInfoByData(f)l.power=l.power+g.mainData.unifyWorldData.unify_power_add_num if l.power<=b.arm_min then l.power=b.arm_min end if l.power>=b.primary_arm then l.power=b.primary_arm end return l end
function getMyScore(a)local b=g.mainData.unifyWorldData:getDbCityData()local c local d=g.mainData.userdata.pid local e=g.mainData.userdata.server_id local f=0 for h,i in pairs(a:getCitysInfo())do if i.pid==d and i.serverId==e then local j=b[tonumber(h)].city_score[1][1]local k=b[tonumber(h)].city_score[1][2]local l=g.timeManager:getServerTime()local m=a:getFightTimeEnd()l=math.min(m,l)local n=i.occupy_time local o=l-n f=math.floor(o/j)*k break end end local p=a:getInfo().battle_score local q=a:getInfo().occupy_score return p+q+f end
function isOccupying(a)return g.mainData.unifyWorldData:isOccupying()end
function getMotionId(a,b)local c=b.utid local d=g.databaseManager.heroReader:getInfoById(c)local e=d.sex if b.dress_id then local f=g.databaseManager.fashionReader:getRowById(b.dress_id)return f.model[e]else return d.motion_id end end
function fightEndProcess(a,b,c,d)local e=g.mainData.unifyWorldData:getDbConfigData()local f=CopyAccountDto:new()f.myInfo=c.myInfo f.friendInfo=c.oppoInfo f.type=CopyAccountDto.TYPE_UNIFY_WORLD f.fightReport=b.battleRecord if b.result==1 then f.score_add=a:getScoreAdd(f.friendInfo)f.score=e.victory_score*f.score_add f.drop=e.victory_reward a:addUnifyWorldScore(f.myInfo.country_id,f.score)g.rewardManager:addRewardsByFixTb(e.victory_reward,false)if f.friendInfo.npc==0 then end f.isHideReplay=true if d then f.isHideShowData=true end f.backCb=function()if not d then g.moduleManager.backScene()else g.moduleManager.close(g.panelNameConst.copySuccessPanel)end end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=f})else f.score_add=a:getScoreAdd(f.friendInfo)f.score=e.defeat_score*f.score_add f.drop=e.defeat_reward a:addUnifyWorldScore(f.myInfo.country_id,f.score)g.rewardManager:addRewardsByFixTb(e.defeat_reward,false)if f.friendInfo.npc==0 then end f.isHideReplay=true if d then f.isHideShowData=true end f.backCb=function()if not d then g.moduleManager.backScene()else g.moduleManager.close(g.panelNameConst.copyFailPanel)end end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=f})end end
function getScoreAdd(a,b)if b.npc~=0 then return 1 end local c=g.mainData.unifyWorldData:getDbConfigData()local d=a:getInfo().fight_force local e=b.fc local f=e-d local h=c.fighting_lvl local i=h[#h]if f>=i[2]then return(i[3]/10000)end for j,k in ipairs(c.fighting_lvl)do local l=k[1]local m=k[2]if l<=f and f<m then return(k[3]/10000)end end return 1 end
function getGrainBuyLeftTimes(a)local b=a:getInfo().buy_unify_food_accum local c=g.mainData.unifyWorldData:getDbConfigData()local d=a:getPeriod()local e=c.gold_num_price[1][1]if d.period~=g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then e=c.gold_num_price[1][2]-a:getInfo().buy_unify_food_accum b=a:getInfo().buy_unify_food_fast_accum end local f=e-b return f>=0 and f or 0 end
function getOrderBuyLeftTimes(a)local b=a:getInfo().buy_unify_decree_accum local c=g.mainData.unifyWorldData:getDbConfigData()local d=a:getPeriod()local e=c.gold_num_price[2][1]if d.period~=g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then e=c.gold_num_price[2][2]-a:getInfo().buy_unify_decree_accum b=a:getInfo().buy_unify_decree_fast_accum end local f=e-b return f>=0 and f or 0 end
function getMaxAddBingLiNum(a)local b=a:getMyPowerInfo()local c=g.mainData.unifyWorldData:getDbConfigData()local d=c.primary_arm-b.power return d end
function getBingLiAddNeedGrainNums(a,b)local c=a:getPeriod()local d=g.mainData.unifyWorldData:getDbConfigData()local e=0 if c.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then local f=d.switch_normal[1][2]e=math.ceil(b/f)end if c.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then local h=d.switch_fight[1][2]e=math.ceil(b/h)end return e end
function armAdd(a)local b=a:getPeriod()if b.period~=g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL and b.period~=g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then g.alertSuspend:showAlert(lang"translate_2947")return end a.power_info=a:getMyPowerInfo()a.db_config=g.mainData.unifyWorldData:getDbConfigData()if a.power_info.power>=a.db_config.primary_arm then g.alertSuspend:showAlert(lang"translate_2948")return end g.moduleManager.open(g.panelNameConst.unifyWorldUsePanel,{use_type=g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_add_bingli})end
function getSafeList(a)local b=a:getInfo().va_safe_map local c={}local d={}for e,f in pairs(b)do c[tonumber(e)]=f end local g=1 for h,i in ipairs(c)do if not d[g]then d[g]={}end table.insert(d[g],{member_type="safe",member_info=i,member_index=h})if#(d[g])>=7 then g=g+1 end end return d end
function mappingData(a,b,c)local d={}local e={}for f,h in pairs(b)do if not d[f]then d[f]={}end d[f]=g.mainData.unifyWorldData:mapping(h,true)end local i=1 for j,k in ipairs(d)do if not e[i]then e[i]={}end table.insert(e[i],{member_type=c,member_info=k,member_index=j})if#(e[i])>=7 then i=i+1 end end return e end
function getMyPos(a)local b=g.mainData.userdata.pid local c=g.mainData.userdata.server_id for d,e in pairs(a:getCitysInfo())do if e.pid==b and e.serverId==c then return"city"end end for f,h in pairs(a:getSafeInfo())do if h.pid==b and h.serverId==c then return"safe"end end return"home"end
function getSingleChallengeTime(a)local b=g.mainData.unifyWorldData:getDbConfigData()local c=a:getTimeByDbTime(string.format("%06d",b.first_challenge))local d=a:getTimeByDbTime(string.format("%06d",b.second_challenge))local e=g.timeManager:getServerTime()if not a:singleChallengeIsOpen()then return lang"ui_662"end if e<c then return g.timeUtil:getDayTimeStringBySecond(c-e,true)end if e<d then return g.timeUtil:getDayTimeStringBySecond(d-e,true)end return lang"finished"end
function singleChallengeIsOpen(a)return a:duringActive()end
_B(_M,"duringActive",4105,"getBuyNumTab",6369)
function onAttack(a,b,c,d)if b.ret=="ok"then if g.mainData.unifyWorldData.skip_fight_state then a:fightEndProcess(b,c,true)return end BarrageProxy:showBarrageLayer(false)FightProxy:decodeFightReport(b.battleRecord)FightProxy:setFightOperateType{1}FightProxy:setFightBaseData{bgPic=g.mainData.unifyWorldData:getDbCityData()[d].battle_pic,isJump=true}c.endCallBack=function(...)a:fightEndProcess(b,c)end g.battleManager:creatFight(g.fightConst.UNIFY_WORLD_FIGHT,c)else if b.ret=="lock"then g.tipsManager:showTextTips(lang"translate_2949")end end end
function unifyWorldAttack(a,b,c,d,e)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_ATTACK,function(c,d)local f=a:getCitysInfo()[tostring(b)]local h=g.mainData.unifyWorldData:getDbCityData()[b]local i if f.npc_id==0 then i={npc=f.npc_id,name=f.name,quality=f.quality or 0,fc=f.fight_force,motion_id=a:getMotionId(f),country_id=f.country_id}else local j=g.databaseManager.teamReader:getRowById(h.team)local k=g.databaseManager.monsterReader:getRowById(j.monsters[5][1])local l=g.databaseManager.monsterTmplReader:getRowById(k.prototype_id)i={npc=f.npc_id,name=h.team_name,quality=h.quality or 0,fc=h.fighting_num,motion_id=l.motion_id}end local m={myInfo={name=g.mainData.userdata.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc(),motion_id=g.mainData.herosData:getMajorHeroInfo():getMotionId(),country_id=a:getInfo().country_id},oppoInfo=i}if e then e()end a:handleAttack(c,m,b)a:onAttack(c,m,b)end,{b,c,d})end
function handleAttack(a,b,c,d)if b.ret=="low_power"then g.alertSuspend:showAlert(lang"translate_2950")return end if b.ret=="change"then g.alertSuspend:showAlert(lang"translate_2951")local e=a:getInfo()e.country_battle_occupy_score_arr=b.map.country_battle_occupy_score_arr e.country_total_score_arr=b.map.country_total_score_arr e.va_buff_score=b.map.va_buff_score e.va_buff_attack=b.map.va_buff_attack e.va_map=b.map.va_map e.va_safe_map=b.map.va_safe_map a:setInfo(e)g.mainData.unifyWorldData:handleData(e,nil,true)sendNotification(g.unifyWorldConst.UNIFY_WORLD_ATTACK_OTHER)end if b.ret=="ok"then local f=a:getOrderFightCost()a:refreshOrderData()a:getInfo().unify_decree=a:getInfo().unify_decree-f sendNotification(g.unifyWorldConst.UNIFY_WORLD_ORDER_CHANGE)local h local i local j=g.mainData.userdata.pid local k=g.mainData.userdata.server_id local l=a:getCitysInfo()for m,n in pairs(l)do if n.pid==j and n.serverId==k then i=m h=n break end end if b.result==1 then if not i then l[tostring(d)]={avatar_id=g.mainData.userdata.avatar_id,country_id=a:getMyCountryId(),dress_id=g.mainData.userdata.dress_id,fight_force=g.mainData.userdata.fc,level=g.mainData.userdata.level,name=g.mainData.userdata.uname,npc_id=0,occupy_time=b.time,pid=g.mainData.userdata.pid,power=b.power,serverId=g.mainData.userdata.server_id,utid=g.mainData.userdata.utid}a:getInfo().power=b.power else local o=g.mainData.unifyWorldData:getDbCityData()[d].quality or 0 local p=g.mainData.unifyWorldData:getDbCityData()[tonumber(i)].quality or 0 if p<o then local q={}for r,s in pairs(l[i])do q[r]=s end q.power=b.power a:getInfo().power=b.power q.occupy_time=b.time l[tostring(d)]=q l[i]={npc_id=1}else local t={}for u,v in pairs(l[i])do t[u]=v end t.power=b.power a:getInfo().power=b.power l[i]=t l[tostring(d)]={npc_id=1}end end end if b.result==0 then if not i then local w=a:getInfo()w.power=0 a:setInfo(w)g.mainData.unifyWorldData.unify_power_add_num=0 else local x=a:getInfo()local y={}for z,A in pairs(x.va_map[i])do y[z]=A end y.power=0 x.va_map[i]={npc_id=1}x.power=0 a:setInfo(x)g.mainData.unifyWorldData.unify_power_add_num=0 end end sendNotification(g.unifyWorldConst.UNIFY_WORLD_ATTACK_OTHER)end end
function doPraise(a,b,c,d)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_LIKE,function(a,b)if a.ret=="not_open"then g.alertSuspend:showAlert(lang"translate_2952")return end if a.ret=="out_time"then g.alertSuspend:showAlert(lang"translate_2953")return end if a.ret=="ok"then local c=g.mainData.unifyWorldData:getDbConfigData()g.rewardManager:addRewardsByFixTb(c.like_reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c.like_reward)local e=g.mainData.unifyWorldData:getInfo()e.like_use_num=e.like_use_num+1 e.flag_for_client=(not e.flag_for_client)and true or false g.mainData.unifyWorldData:setInfo(e)if d then d()end end end,{b,c})end
function getUserRecord(a,b)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_GET_USER_RECORD,function(a,c)if b then b(a)end end,{})end
function getCountryRecord(a,b)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_GET_COUNTRY_RECORD,function(a,c)if b then b(a)end end,{})end
function buyFood(a,b,c)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_BUY_FOOD,function(d,e)if d=="ok"then local f=g.mainData.unifyWorldData:getDbConfigData()local h=f.gold_num_price[1][3]local i=f.gold_num_price[1][4]local j=a:getPeriod()if j.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then local k=a:getInfo().buy_unify_food_accum k=k+b a:getInfo().buy_unify_food_accum=k else local l=a:getInfo().buy_unify_food_fast_accum l=l+b a:getInfo().buy_unify_food_fast_accum=l end a:refreshGrainData()a:getInfo().unify_food=a:getInfo().unify_food+b*i g.mainData.userdata.gold=g.mainData.userdata.gold-h*b sendNotification(g.unifyWorldConst.UNIFY_WORLD_GRAIN_CHANGE)if c then c()end end end,{b})end
function buyOrder(a,b,c)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_BUY_DECREE,function(d,e)if d=="ok"then local f=g.mainData.unifyWorldData:getDbConfigData()local h=f.gold_num_price[2][3]local i=f.gold_num_price[2][4]local j=a:getPeriod()if j.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then local k=a:getInfo().buy_unify_decree_accum k=k+b a:getInfo().buy_unify_decree_accum=k else local l=a:getInfo().buy_unify_decree_fast_accum l=l+b a:getInfo().buy_unify_decree_fast_accum=l end a:refreshOrderData()a:getInfo().unify_decree=a:getInfo().unify_decree+b*i g.mainData.userdata.gold=g.mainData.userdata.gold-h*b sendNotification(g.unifyWorldConst.UNIFY_WORLD_ORDER_CHANGE)if c then c()end end end,{b})end
function addPower(a,b,c)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_ADD_POWER,function(d,e)if d=="not_open"then g.alertSuspend:showAlert(lang"translate_2954")return end if d=="change"then g.alertSuspend:showAlert(lang"translate_2955")return end if d.ret=="ok"then local f=a:getBingLiAddNeedGrainNums(b)g.mainData.unifyWorldData.unify_power_add_num=g.mainData.unifyWorldData.unify_power_add_num+b sendNotification(g.unifyWorldConst.UNIFY_WORLD_POWER_CHANGE)a:refreshGrainData()a:getInfo().unify_food=a:getInfo().unify_food-f sendNotification(g.unifyWorldConst.UNIFY_WORLD_GRAIN_CHANGE)if c then c()end end end,{b})end
function setMyPower(a,b)local c=a:getMyPowerInfo().power local d=c+b a:getInfo().power=d end
function getMyRank(a,b)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_GET_RANK,function(a,c)if b then b(a)end end,{})end
function getBuffRecord(a,b)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_GET_BUFF_RECORD,function(c,d)local e={}e.my={}e.other={}local f=a:getMyCountryId()for h,i in pairs(c.va_buff_attack)do if next(i)~=nil then for j,k in pairs(i)do local l={}l._type="attack"l.country_id=h for m,n in pairs(k)do l[m]=n end if tonumber(h)==tonumber(f)then l.my=true table.insert(e.my,l)else l.my=false table.insert(e.other,l)end end end end for o,p in pairs(c.va_buff_attack_user)do if next(p)~=nil then for q,r in pairs(p)do local s={}s._type="attack_self"s.country_id=o for t,u in pairs(r)do s[t]=u end if tonumber(o)==tonumber(f)then s.my=true table.insert(e.my,s)else s.my=false table.insert(e.other,s)end end end end table.sort(e.my,function(a,b)if a.time and b.time then return a.time<b.time end end)table.sort(e.other,function(a,b)if a.time and b.time then return a.time<b.time end end)g.mainData.unifyWorldData.buy_buff_record=e if b then b(e)end end,{})end
function getBuffAddToPercent(a,b,c,d,e,f)local h=g.mainData.unifyWorldData:getDbConfigData().giftid1[1][1]/100 local i=g.mainData.unifyWorldData:getDbConfigData().giftid2[1][1]/100 local j if b==true then j=g.mainData.unifyWorldData.buy_buff_record.my else j=g.mainData.unifyWorldData.buy_buff_record.other end local k=0 if c=="attack"then for l,m in ipairs(j)do if m.time<=d and m._type==c then k=k+h end end end if c=="attack_self"then for n,o in ipairs(j)do if o.time<=d and o._type==c and e==o.pid and f==o.server_id then k=k+i end end end return math.min(k,100)end
function getFirstAllBuffAddToPercent(a)local b=g.mainData.unifyWorldData:getDbConfigData().giftid1[1][1]/100 local c=g.mainData.unifyWorldData.buy_buff_record.my local d=0 for e,f in ipairs(c)do if f._type=="attack"then d=d+b end end return math.min(d,100)end
function getSecondAllBuffAddToPercent(a)local b=g.mainData.unifyWorldData:getDbConfigData().giftid2[1][1]/100 local c=g.mainData.unifyWorldData.buy_buff_record.my local d=0 local e=g.mainData.userdata.pid local f=g.mainData.userdata.server_id for h,i in ipairs(c)do if i._type=="attack_self"and e==i.pid and f==i.server_id then d=d+b end end return math.min(d,100)end
function buyBuff(a,b,c)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_BUY_BUFF,function(d,e)if d.ret=="not_open"then g.alertSuspend:showAlert(lang"translate_3061")return end if d.ret=="limit"then g.alertSuspend:showAlert(lang"translate_3062")return end if d.ret=="ok"then g.alertSuspend:showAlert(lang"translate_3063")table.insert(g.mainData.unifyWorldData.buy_buff_record.my,{pid=g.mainData.userdata.pid,server_id=g.mainData.userdata.server_id,time=g.timeManager:getServerTime(),uname=g.mainData.userdata.uname,_type=b==1 and"attack"or"attack_self",country_id=a:getMyCountryId(),my=true})g.mainData.userdata.gold=g.mainData.userdata.gold-c local f=a:getInfo()local h=a:getBuyNumTab()local i={}for j,k in pairs(h)do local l=k if tonumber(j)==tonumber(b)then l=l+1 end i[j]=l end f.va_buy=i f.flag_for_client=(not f.flag_for_client)and true or false a:setInfo(f)sendNotification(g.unifyWorldConst.UNIFY_WORLD_REFRESH_BUY_TIMES)end end,{b})end
function getCityRank(a,b,c)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_GET_COUNTRY_RANK,function(a,d)local e=g.mainData.unifyWorldData:calculateScoreMap()if c=="end"then e=g.mainData.unifyWorldData.info.country_total_score_arr end local f={}if g.util:getTblLen(e)<=0 then if b then b(f)end return end local h=0 for i,j in pairs(e)do h=h+1 f[h]={}f[h].country_id=i f[h].score=j f[h].fight_force=a[i].fight_force end table.sort(f,function(a,b)return a.score>b.score end)if b then b(f)end end,{})end
function getUpdateFightInfo(a,b)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_UPDATE_FIGHT_INFO,function(a,b)if a.err=="ok"then g.alertSuspend:showAlert(lang"translate_2956")return end if a.err=="not_open"then g.alertSuspend:showAlert(lang"translate_2957")return end if a.err=="change"then g.alertSuspend:showAlert(lang"translate_2958")return end if a.err=="cd"then g.alertSuspend:showAlert(lang"translate_2959")return end end,{})end
function getSingleCombatList(a,b)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_GET_SOLO_INFO,function(a,c)if b then b(a)end end,{})end
function getSingleCombatApplyList(a,b,c,d)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_GET_SOLO_APPLY_LIST,function(a,b)if d then d(a)end end,{b,c})end
function singleCombatApply(a,b,c)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_SOLO_APPLY,function(a,d)if a.ret=="out_date"then g.alertSuspend:showAlert(lang"translate_2960")return end if a.ret=="ok"then g.alertSuspend:showAlert(lang"translate_2276")g.mainData.unifyWorldData.unify_my_round=b sendNotification(g.unifyWorldConst.UNIFY_WORLD_SINGLE_ROUND)if c then c(a)end end end,{b})end
function getCountryHomeUser(a,b,c)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_GET_COUNTRY_HOME_USER,function(a,b)if c then c(a)end end,{b})end
function enterUnify(a,b)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_ENTER_UNIFY,function(a,c)if b then b(a)end end,{})end
function leaveUnify(a,b)g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_LEAVE_UNIFY,function(a,c)if b then b(a)end end,{})end
function onChatMessage(a,b)local c=b.message.channel local d=a:t_manFullData(c)if a:getMyCountryId()~=b.user_info.country_id then return end if c==ChatConst.CHAT_TAB_WORLD then table.insert(a.worldData,b)sendNotification(g.unifyWorldConst.NOTE_CHAT_RECEIVE_MAIN_MSG,{data=b,delete=d})else table.insert(a.privateData,b)a.privateChatRp=true end sendNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE,{data=b,delete=d})if g.mainData.userdata.server_id==b.user_info.server_id and g.mainData.userdata.pid==b.user_info.pid then return end a.chatRp=true sendNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE_RP)end
function getWorldLastMsgs(a,b)local c=function(c,d)a.worldData=c b(c)end g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_GETWORLDLASTMSGS,c)end
function sendWorldMessage(a,b,c,d,e)if a.canSend~=true then g.alertSuspend:showAlert(lang"chat_30")return end local f=function(b,c)if b.error_code==10000 then a:restartTimer()if e then e(b)end elseif b.error_code==11111 then ptint(b.ban_end_time)end end g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_SENDWORLDMESSAGE,f,{b,c,d})end
function sendPersonMessage(a,b,c,d,e,f,h,i)if a.canSend~=true then g.alertSuspend:showAlert(lang"chat_30")return end local j=false local k=function(e,g)a:onSendPersonMessage(e,g,b,c,d,f,h)i(e)end g.network:sendMsg(g.netConst.CS_UNIFY_WORLD_SENDPERSONMESSAGE,k,{b,c,d,e,true})end
function onSendPersonMessage(a,b,c,d,e,f,h,i)if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then a:restartTimer()local j=""if d then j=string.format(".S%s",d%10000)end local k={}local l={}local m={}local n=g.mainData.userdata m.type=f m.message=b.message m.channel=ChatConst.CHAT_TAB_PRIVATE l.uid=n.uid l.uname=n.uname l.channel=ChatConst.CHAT_TAB_PRIVATE l.utid=n.utid l.time=g.timeManager:getServerTime()l.vip=n.vip l.toName=h..j l.quality=g.mainData.herosData:getMajorHeroInfo():getQuality()l.toQuality=i l.dress_id=n.dress_id l.avatar_id=n.avatar_id l.server_id=n.server_id l.pid=n.pid l.title_id=g.mainData.playerTitleData:getMyTitle()k.message=m k.user_info=l local o=a:t_manFullData(ChatConst.CHAT_TAB_PRIVATE)table.insert(a.privateData,k)sendNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE,{data=k,delete=o})elseif b.error_code==ChatConst.CHAT_ERRCODE_BAN then g.alertSuspend:showAlert(lang"chat_21")a:startBan(b.ban_end_time)elseif b.error_code==ChatConst.CHAT_ERRCODE_OFFLINE then g.alertSuspend:showAlert(lang"chat_22")elseif b.error_code==ChatConst.CHAT_ERRCODE_BLACKNAME then g.alertSuspend:showAlert(lang"chat_23")elseif b.error_code==ChatConst.CHAT_ERRCODE_ILLEGAL then g.alertSuspend:showAlert(lang"chat_24")elseif b.error_code==ChatConst.CHAT_ERRCODE_NONAME then g.alertSuspend:showAlert(lang"chat_25")end end
_B(_M,"chatMessage",3751,"restartTimer",4327,"getFormationInfo",4968,"onGetOtherPositionInfo",5139)
function userAttack(a,b,c,d,e)local f=function(a,b)local c={}c.fightReport=a local f=g.mainData.herosData:getMajorHeroInfo()c.myInfo={name=g.mainData.userdata.uname,fc=g.mainData.userdata.fc,htid=g.mainData.userdata.utid,quality=f:getQuality()}c.oppoInfo={name=d.uname,fc=d.fight_force,htid=d.utid,quality=d.quality}g.battleManager:creatFight(g.fightConst.COPY_FRIEND,c)e(a)end g.network:sendMsg("unify.userAttack",f,{b,c})end
_B(_M,"chatLimit",102,"t_manFullData",6080,"t_toMultiTxtTable",8279) end)
_R("game/modules/unifyWorld/battleEnd/UnifyWorldEndHeroItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"dispose",971,"ctor",1012)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Unifyworld_end_cell")
a:addChild(a.panel)
a.Label_name=a.panel:getUIByName("Label_name")
a.Panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.Panel_hero=a.panel:getUIByName("Panel_hero")
a.Label_empty=a.panel:getUIByName("Label_empty")
a.Image_channel=a.panel:getUIByName("Image_channel")
a.Label_power=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.Panel_zhanli:addChild(a.Label_power)
end
function setData(a,b)
a:_removeHeroSpine()
if not b or next(b)==nil then
a.Panel_hero:setVisible(false)
a.Label_empty:setVisible(true)
return
end
a.Panel_hero:setVisible(true)
a.Label_empty:setVisible(false)
a._heroDto=b
local c=g.databaseManager.heroReader:getInfoById(a._heroDto.utid)
local d=g.mainData.unifyWorldData:getDbConfigData()
local e=d.national_id
local f=e[a._heroDto.country_id][3]
a.Image_channel:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",f))
a.Label_name:setText(string.format("%s.s%s",a._heroDto.name,a._heroDto.server_id%10000))
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.init_quality)))
a.Label_power:setText(a._heroDto.fight_force)
local h=c
local i=g.databaseManager.fashionReader:getRowById(a._heroDto.dress_id)
local j=i["lihui_id"][h.sex]
a.spine=g.spineSpriteManager:getLihuiSprite(j)
a.Panel_hero:addChild(a.spine)
a.spine:setBgVisible(true)
a.spine:setScale(0.8)
a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
_B(_M,"_removeHeroSpine",4083,"createInstance",239) end)
_R("game/modules/unifyWorld/battleEnd/UnifyWorldEndPanel",function(...) module(...,_SU"BasePanel",_PS)
UnifyWorldEndHeroItem=_RM"unifyWorld.battleEnd.UnifyWorldEndHeroItem"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function getName(a)return g.panelNameConst.unifyWorldEndPanel end
function dispose(a)
a:removeTimePeriod()
a:_removeNote()
super.dispose(a)
end
_B(_M,"_addNote",2,"_removeNote",2)
function ctor(a)
super.ctor(a)
a._proxy=UnifyWorldProxy:ins()
a:_initLayout()
a:setShopTime()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_Unifyworld_end")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a._lb_period_title=a.panel:getUIByName("Label_time")
a._lb_period_time=a.panel:getUIByName("Label_Time_des")
a.Panel_champion=a.panel:getUIByName("Panel_champion")
a.Label_praise_number=a.panel:getUIByName("Label_praise_number")
a.Button_praise=a.panel:getUIByName("Button_praise")
a.Label_praise_des=a.panel:getUIByName("Label_praise_des")
a.profileImg=a.panel:getUIByName("Image_profile")
a.profileLab=a.panel:getUIByName("Label_title")
a.armaturePnl=a.panel:getUIByName("Panel_armature")
a.panel_return=a.panel:getUIByName("Panel_return")
a._lb_shop_timenum=a.panel:getUIByName("Label_shop_timenum")
a._lb_shop_timenum_des=a.panel:getUIByName("Label_shop_timenum_0")
a._lb_shop_timebg=a.panel:getUIByName("Image_shop_timebg")
g.util.addLabelStroke(a._lb_shop_timenum,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_shop_timenum_des,ccc3(0,0,0))
end
function setShopTime(a)
if not g.mainData.unifyWorldData:checkShopIsOpen()then
a._lb_shop_timebg:setVisible(false)
a._lb_shop_timenum_des:setText(lang("ui_662"))
a._lb_shop_timenum_des:setColor(ccc3(0xff,0x0c,0))
return
end
a._lb_shop_timenum_des:setText(lang("ui_3723"))
a._lb_shop_timenum_des:setColor(ccc3(0x1f,0xff,0x0e))
a._lb_shop_timebg:setVisible(true)
a._lb_shop_timenum_des:setVisible(true)
local b=g.mainData.unifyWorldData:shopEndTime()
local c=g.timeManager:getServerTime()
a._lb_shop_timenum:setText(g.timeUtil:getTimeString(b-c))
end
_B(_M,"setMenuOutSideClose",7588,"clearMenuRootLayout",2234)
function showFinished(a)
a._proxy:getTopInfo(function(b)
a:_addNote()
a.data=b
local c=a._proxy:getPeriod()
if c.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED then
a.data={}
end
a:_refreshPanel()
a:panelReady()
end)
end
function _refreshPanel(a)
a.Button_praise:setVisible(false)
a.Label_praise_des:setVisible(false)
a.profileImg:setVisible(false)
a.profileLab:setVisible(false)
a.armaturePnl:setVisible(false)
a:initPeriodTimer()
a:_setHeroShow()
if g.util:getTblLen(a.data)<=0 then
return
end
a:setPlayerTitle()
a:resetBtnPraisestate()
end
function setPlayerTitle(a,b)
local c=g.mainData.unifyWorldData:getDbConfigData().like_titleid
local d=g.databaseManager.playerTitleReader:getRowById(c)
if d.show_type==1 then
a.profileLab:setVisible(true)
a.profileImg:setVisible(false)
a.armaturePnl:setVisible(false)
a.profileLab:setText(d.name)
a.profileLab:setColor(g.util.getColorByString(d.colour))
elseif d.show_type==2 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(true)
a.armaturePnl:setVisible(false)
a.profileImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d.large_pic))
elseif d.show_type==3 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(false)
a.armaturePnl:setVisible(true)
local e={}
e.type=g.modelConst.MT_NORMALEFFECT
e.motion_id=d.arma_file
e.path="common/"
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
a.armature=g.actionDisplayManager:getActionSprite(e)
a.armature:setScale(d.scale or 1)
a.armaturePnl:addNode(a.armature)
a.armature:playArmature(d.large_pic)
end
end
function resetBtnPraisestate(a)
a.Button_praise:setVisible(true)
a.Label_praise_des:setVisible(true)
a.Label_praise_number:setVisible(true)
local b=g.mainData.unifyWorldData:getInfo().like_use_num or 0
local c=g.mainData.unifyWorldData:getDbConfigData().like_time or 0
if b>=c then
a.Button_praise:setTouchEnabled(false)
g.util:shader(a.Button_praise,1)
else
a.Button_praise:setTouchEnabled(true)
g.util:shader(a.Button_praise,0)
end
a.Label_praise_des:setText(string.format(lang("translate_2903"),c-b))
a.Label_praise_number:setText(string.format(lang("translate_2961"),a.data.like_num))
end
function _setHeroShow(a)
if not a._heroItem then
local b=UnifyWorldEndHeroItem:new()
a.Panel_champion:addChild(b)
a._heroItem=b
end
a._heroItem:setData(a.data)
end
function initPeriodTimer(a)
local b=a._proxy:getPeriod()
if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED then
a._lb_period_title:setText(lang("translate_2751"))
a.state_str=lang("translate_2756")
elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then
a._lb_period_title:setText(lang("ui_3651"))
a.state_str=lang("translate_2962")
elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then
a._lb_period_title:setText(lang("translate_2963"))
a.state_str=lang("translate_2964")
elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_CLOSE then
a._lb_period_title:setText(lang("mineCs_29"))
a.state_str=lang("translate_2759")
elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_LIKE then
a._lb_period_title:setText(lang("translate_2965"))
a.state_str=lang("translate_2966")
end
local c=b.left_time or 0
a._lb_period_time:setText(a.state_str..g.timeUtil:getDayTimeStringBySecond(c,true))
a:removeTimePeriod()
a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()
a._timeLblAdapterPeriod:regInfo(a._lb_period_time,a._lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)
a._timeLblAdapterPeriod:setLessTime(c)
end
function _lessTimerChangeFuncPeriod(a,b)
a:setShopTime()
return(a.state_str..g.timeUtil:getDayTimeStringBySecond(b,true))
end
_B(_M,"_lessTimerCompletePeriod",178,"removeTimePeriod",2122)
function timerComplete(a)
local b=a._proxy:getPeriod()
if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED or b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_LIKE then
a._proxy:getTopInfo(function(c)
a.data=c
if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED then
a.data={}
end
a:_refreshPanel()
end)
else
a:close()
g.moduleManager.open(g.sceneNameConst.unifyWorldMainScene,nil,true)
end
end
_B(_M,"indroduction",1419)
function _creatEventTb(a)
local b={}
b.Button_close=function()a:close()end
b.Button_praise=function()a:doPraise()end
b.Button_introduction=function()a:indroduction()end
b.Button_ranklist=function()a:rankList()end
b.Button_reward=function()a:reward()end
b.Button_shop=function()a:onShop()end
b.Button_warzone=function()g.moduleManager.open(g.panelNameConst.crossServicedivPanel,2)end
return b
end
function onShop(a)
if not g.mainData.unifyWorldData:isShopFunctionOpen()then
g.tipsManager:showTextTips(lang("translate_437"))
return
end
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_UNIFYWORLD)
end
function rankList(a)
local b=g.mainData.unifyWorldData:getPeriod()
if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED then
g.tipsManager:showTextTips(lang("translate_2967"))
return
end
g.moduleManager.open(g.panelNameConst.unifyWorldRankPanel,"end")
end
_B(_M,"reward",1188)
function doPraise(a)
a._proxy:doPraise(a.data.server_id,a.data.pid,function(...)
a.data.like_num=a.data.like_num+1
a:resetBtnPraisestate()
end)
end
function _creatEventSoundTb(a)
local b={}
b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_praise=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_introduction=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_ranklist=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_reward=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_warzone=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/unifyWorld/chat/UnifyWorldChatItem",function(...) module(...,_SM"chat.ChatItem",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a,b)super.ctor(a,b)a.proxy=UnifyWorldProxy:ins()end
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
g.moduleManager.open(g.panelNameConst.unifyWorldPlayerInfoPanel,{npcData={extra=b.user_info},heroInfo=b})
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
_R("game/modules/unifyWorld/chat/UnifyWorldChatMainComponent",function(...) module(...,_SU"BaseUI",_PS)
ChatProxy=_RM("chat.ChatProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ChatMainItem=_RM"chat.ChatMainItem"
FrameRate=60
_B(_M,"ctor",4971)
function initUI(a)a:initComp()a:regNote()end
_B(_M,"initComp",7522)
function onReceiveMainMSG(a,b)
local c=b.data.data
if g.mainData.userdata.server_id==c["user_info"].server_id and g.mainData.userdata.pid==c["user_info"].pid then return end
if b.data.delete==1 then
a.chatLVA:removeDataAt(1)
end
if c then
a.chatLVA:addData(c)
a.chatLVA:jumpToPercent(100)
end
local d=CCArray:create()
local e,f
f=CCScaleTo:create(8/FrameRate,1.2)
d:addObject(f)
f=CCScaleTo:create(4/FrameRate,1)
d:addObject(f)
f=CCDelayTime:create(180/FrameRate)
d:addObject(f)
f=CCScaleTo:create(12/FrameRate,0)
d:addObject(f)
a.chatBgImg:runAction(CCSequence:create(d))
end
_B(_M,"onOpenClosePanel",2,"createInstance",248,"dispose",993)
function regNote(a)
regNotification(g.unifyWorldConst.NOTE_CHAT_RECEIVE_MAIN_MSG,a.onReceiveMainMSG,a)
end
function removeNote(a)removeNotification(g.unifyWorldConst.NOTE_CHAT_RECEIVE_MAIN_MSG,a)end end)
_R("game/modules/unifyWorld/chat/UnifyWorldChatPanel",function(...) module(...,_SU"BasePanel",_PS)UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ChatItem=_RM"unifyWorld.chat.UnifyWorldChatItem"TabButtonList=require"ui.TabButtonList"RichTextConst=g.richTextConst ChatConst=g.chatConst CHAT_INPUT_LIMIT=ChatConst.CHAT_INPUT_LIMIT INPUTBGCONST1={x=10,y=5,w=300,h=48}INPUTBGCONST2={x=140,y=5,w=200,h=48}PERSONALNAMELABELCONST={x=269,y=55}INPUTBOXCONST1={x=5,y=4,w=INPUTBGCONST1 .w-10,h=40}INPUTBOXCONST2={x=5,y=4,w=INPUTBGCONST2 .w-10,h=40}
_B(_M,"dispose",993)
function ctor(a,b,c)super.ctor(a,b,c)g.recordUtil.initRecord()a.initData=c or{channel=ChatConst.CHAT_TAB_WORLD}a.proxy=UnifyWorldProxy:ins()a.proxy:getWorldLastMsgs(function()a:initPanel()a:initComp()a:addNote()a.proxy.chatRp=false sendNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE_RP)end)end
function addNote(a)regNotification(g.noteConst.CHAT_ADD_FACE,a.onAddFace,a)regNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE,a.onNoteReceived,a)end
function removeNote(a)removeNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE,a)removeNotification(g.noteConst.CHAT_ADD_FACE,a)end
_B(_M,"onNoteReceived",6604,"onAddFace",6167,"reOpen",4782,"initPanel",4744)
function initComp(a)a.worldBtn=a.panel:getUIByName"Button_world"a.privateBtn=a.panel:getUIByName"Button_private"a.worldRP=a.panel:getUIByName"Image_worldRP"a.privateRP=a.panel:getUIByName"Image_privateRP"a.worldRP:setVisible(false)a.privateRP:setVisible(true)a.voiceBtn=a.panel:getUIByName"Button_voice"a.expressionBtn=a.panel:getUIByName"Button_expression"a.sendBtn=a.panel:getUIByName"Button_send"a.voiceBtn:setVisible(false)a.titleLab=a.panel:getUIByName"Label_title"a.voicePnl=a.panel:getUIByName"Panel_voice"a.startSpeakBtn=a.panel:getUIByName"Button_startSpeak"a.inputPnl=a.panel:getUIByName"Panel_input"a.inputBgImg=a.panel:getUIByName"Image_inputBg"a.privateNameLab=a.panel:getUIByName"Label_privateName"g.util.addLabelStrokeHex(a.titleLab,"000000",1)a.expressionBtn:enableTitleStroke(ccc3(0,0,0),1,true)a.sendBtn:enableTitleStroke(ccc3(0,0,0),1,true)a.worldBtn:setTitleOffsetPosition(ccp(0,5))a.privateBtn:setTitleOffsetPosition(ccp(0,5))local b=a.panel:getUIByName"ListView_content"b:setDirection(1)b:setTouchEnabled(true)b:setBounceEnabled(true)b:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_MOVED then if b:getScrollToPercentVertical()<100 then a.autoMove=false else a.autoMove=true end end end)local c=g.config if g.layerManager.is_need_selfAdaptation_bg then local d=c.visibleSize.height local e=d*g.layerManager.selfAdaptation_scaleX b:setSize(CCSize(c.visibleSize.width,e-121))else b:setSize(CCSize(c.visibleSize.width,c.visibleSize.height-121))end a.chatContentLVA=ListViewWithBaseCellAdapter:new()a.chatContentLVA:regUI(b,ChatItem,80,5,1,g.config.fixSize.width,0)local f={}f.x,f.y=a.voicePnl:getPosition()a.voicePnl:setPosition(ccp(f.x-1136,f.y))a.channelIdToButton={}a.channelIdToButton[ChatConst.CHAT_TAB_WORLD]=a.worldBtn a.channelIdToButton[ChatConst.CHAT_TAB_PRIVATE]=a.privateBtn a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local h={}h[a.worldBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_WORLD)end h[a.privateBtn]=function()a:tabsBtnHandler(ChatConst.CHAT_TAB_PRIVATE)end a.tabButtons:setAllDefaultSound()a.tabButtons:setButtons(h)a.tabButtons:setDefaultSelect(a.channelIdToButton[a.initData.channel])a:tabsBtnHandler(a.initData.channel)a.voiceShader={}local function i(b,c)if c==TOUCH_EVENT_BEGAN then a.startSpeakBtn:setColor(ccc3(0x66,0x66,0x66))a.voiceShader.panel=g.baseJsonUI:new"UI_chat_voiceShader"a.panel:addChild(a.voiceShader.panel)a.voiceShader.recordPnl=a.voiceShader.panel:getUIByName"Panel_record"a.voiceShader.cancelPnl=a.voiceShader.panel:getUIByName"Panel_cancel"a.voiceShader.cancelPnl:setVisible(false)AudioEngine.pauseAllAudio()g.recordUtil.startRecord()a.voiceShader.volumeSprite=CCSprite:create(string.format("%schat/chat_volume.png",g.resPathConst.UiSource))a.voiceShader.volumeBar=a:createProgressBar(a.voiceShader.volumeSprite,0)a.voiceShader.volumeBar:setPosition(ccp(136,100))a.voiceShader.recordPnl:addNode(a.voiceShader.volumeBar)a.volumeTimer=g.timerManager:addTimer(.2,function(...)a:refreshVolume()end,nil,0,nil,nil,0)elseif c==TOUCH_EVENT_MOVED then local d=tolua.cast(b:getTouchMovePos(),"CCPoint")if a.startSpeakBtn:hitTest(d)and a.startSpeakBtn:clippingParentAreaContainPoint(d)then a.voiceShader.cancelPnl:setVisible(false)a.voiceShader.recordPnl:setVisible(true)else a.voiceShader.cancelPnl:setVisible(true)a.voiceShader.recordPnl:setVisible(false)end elseif c==TOUCH_EVENT_ENDED then a:recordEndHandler()local e,f=g.recordUtil.stopRecord(true,function(b,c,d)if tonumber(b)==0 and tonumber(c.ret)==0 then local e={time=d,id=c.id}if a.channel==ChatConst.CHAT_TAB_WORLD then a.proxy:sendWorldMessage(ChatConst.VOICE_MSG,e)elseif a.channel==ChatConst.CHAT_TAB_PRIVATE then if a.initData.toName then a.proxy:sendPersonMessage(ChatConst.VOICE_MSG,e,a.initData.toName,a.initData.quality,a.initData.server_id)else g.alertSuspend:showAlert(lang"chat_6")end end else g.alertSuspend:showAlert(lang"chat_7")return end end)AudioEngine.resumeAllAudio()elseif c==TOUCH_EVENT_CANCELED then a:recordEndHandler()g.recordUtil.stopRecord(false)AudioEngine.resumeAllAudio()end end a.startSpeakBtn:addTouchEventListener(i)end
function tabsBtnHandler(a,b)a.channel=b local c,d if b==ChatConst.CHAT_TAB_WORLD then c=a.proxy.worldData d=string.format(lang"ui_3934")elseif b==ChatConst.CHAT_TAB_PRIVATE then a.proxy.privateChatRp=false c=a.proxy.privateData d=lang"chat_11"end a.proxy.channel=b a.autoMove=true a.titleLab:setText(string.format(lang"chat_12",d))a.privateRP:setVisible(a.proxy.privateChatRp)a:refreshInputComp()a.chatContentLVA:setDataAndJumpToPercent(c,100)end
_B(_M,"refreshInputComp",8404,"createTabEvent",7631,"createTabSound",4874,"sendHandler",7840,"voiceBtnHandler",8253,"recordEndHandler",5365,"setTouchPriorityForSelf",3737,"createProgressBar",5292,"refreshVolume",2441)
function getName(a)return g.panelNameConst.unifyWorldChatPanel end end)
_R("game/modules/unifyWorld/chat/UnifyWorldPlayerInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
HeadIcon=_RU"headIcon.headIcon"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=UnifyWorldProxy:ins()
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
g.moduleManager.open(g.panelNameConst.unifyWorldChatPanel,{server_id=a.extra.server_id,channel=g.chatConst.CHAT_TAB_PRIVATE,toName=a.extra.uname,quality=a.extra.quality,uid=a.extra.uid,pid=a.extra.pid})a:close()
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
function getName(a)return g.panelNameConst.unifyWorldPlayerInfoPanel end
_B(_M,"dispose",965) end)
_R("game/modules/unifyWorld/fight/UnifyWorldFightStartUI",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=require"ui.UIEffectUtil"XIANSHOU_ARMA="arena/jingjichangzdks_xianshou"HUAGUANG_ARMA="arena/jingjichangzdks_huaguang"VS_ARMA="arena/jingjichangzdks_vs"
_B(_M,"ctor",3102)
function initComp(a)a.panel=g.baseJsonUI:new"UI_Unifyworld_fightstart"a:addChild(a.panel)a.bg1=a.panel:getUIByName"Image_bg1"a.hero1=a.panel:getUIByName"Panel_hero1"a.name1=a.panel:getUIByName"Label_name1"a.FCPnl1=a.panel:getUIByName"Panel_FC1"a.hightFC1=a.panel:getUIByName"Image_highFC1"a.firstAttack1=a.panel:getUIByName"Image_firstAttack1"a.bg2=a.panel:getUIByName"Image_bg2"a.hero2=a.panel:getUIByName"Panel_hero2"a.name2=a.panel:getUIByName"Label_name2"a.FCPnl2=a.panel:getUIByName"Panel_FC2"a.hightFC2=a.panel:getUIByName"Image_highFC2"a.firstAttack2=a.panel:getUIByName"Image_firstAttack2"a.image_left=a.panel:getUIByName"Image_left"a.image_right=a.panel:getUIByName"Image_right"a.hightFC1:setVisible(false)a.firstAttack1:setVisible(false)a.hightFC2:setVisible(false)a.firstAttack2:setVisible(false)local b=a.data.myInfo local c=a.data.oppoInfo a.name1:setText(b.name)a.name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))local d=g.mainData.unifyWorldData:getDbConfigData().national_id local e=d[b.country_id][3]a.image_left:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",e))a.FC1=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)a.FC1:setPosition(ccp(0,0))a.FCPnl1:addChild(a.FC1)a.FC1:setText(b.fc)a.name2:setText(c.name)a.name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))a.image_right:setVisible(false)if c.country_id then local f=g.mainData.unifyWorldData:getDbConfigData().national_id local h=f[c.country_id][3]a.image_right:setVisible(true)a.image_right:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",h))end a.FC2=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)a.FC2:setPosition(ccp(0,0))a.FCPnl2:addChild(a.FC2)a.FC2:setText(c.fc)if b.fc<c.fc then a.hightFC=a.hightFC2 a.firstAttack=a.firstAttack2 else a.hightFC=a.hightFC1 a.firstAttack=a.firstAttack1 end a:addHeroPicture(1,b.motion_id)a:addHeroPicture(2,c.motion_id)end
function startMotions(a)a:loadRes()UIEffectUtil:playArmature("jingjichangzdks_huaguang",nil,ccp(568,320),87,a.panel)UIEffectUtil:playArmature("jingjichangzdks_xianshou",nil,ccp(0,0),48,a.firstAttack)UIEffectUtil:playArmature("jingjichangzdks_vs",nil,ccp(582,339),17,a.panel)UIEffectUtil:delayPlaySound(a.panel,78,g.soundConst.SOUND_FIGHT_BLADE_LIGHT)UIEffectUtil:playFadeInAndMoveBy(a.bg1,2,8,426)UIEffectUtil:playFadeInAndMoveBy(a.bg2,2,8,-426)UIEffectUtil:playFadeOutAndMoveBy(a.bg1,88,112,62,40)UIEffectUtil:playFadeOutAndMoveBy(a.bg2,88,112,-62,-40)UIEffectUtil:playFadeIn(a.hightFC,28,37)UIEffectUtil:playFadeIn(a.firstAttack,45,49)AudioEngine.playEffectByID(g.soundConst.SOUND_FIGHT_START_UI)local b=function()AudioEngine.playEffectByID(g.soundConst.SOUND_FIGHT_SHAKE)end UIEffectUtil:delayDoCallback(a.panel,21,b)local c=CCArray:create()local d,e if a.data and a.data.cb then a.data.cb()end end
function addHeroPicture(a,b,c)if b==1 then local d={type=g.modelConst.MT_NPC,motion_id=c,npcData={}}a._hero_sprite1=g.actionDisplayManager:getActionSprite(d)a.hero1:addNode(a._hero_sprite1)a.hero1:setFlipX(false)else local e={type=g.modelConst.MT_NPC,motion_id=c,npcData={}}a._hero_sprite2=g.actionDisplayManager:getActionSprite(e)a.hero2:addNode(a._hero_sprite2)a.hero2:setFlipX(true)end end
function removeHeroSprite(a)if a._hero_sprite1 then a._hero_sprite1:dispose()a._hero_sprite1:removeFromParentAndCleanup(true)end a._hero_sprite1=nil if a._hero_sprite2 then a._hero_sprite2:dispose()a._hero_sprite2:removeFromParentAndCleanup(true)end a._hero_sprite2=nil end
function loadRes(a)g.assetManager:loadRes(XIANSHOU_ARMA)g.assetManager:loadRes(HUAGUANG_ARMA)g.assetManager:loadRes(VS_ARMA)end
function removeRes(a)g.assetManager:removeRes(XIANSHOU_ARMA)g.assetManager:removeRes(HUAGUANG_ARMA)g.assetManager:removeRes(VS_ARMA)end
_B(_M,"createInstance",239)
function dispose(a)a:removeHeroSprite()a:removeRes()super.dispose(a)end end)
_R("game/modules/unifyWorld/map/UnifyWorldMap",function(...) module(...,_SU"BaseUI",_PS)
mapPicUrl={"jsonUI/publicSource/big/public_big_unifyworldLeft.jpg","jsonUI/publicSource/big/public_big_unifyworldRight.jpg"}
UnifyWorldMapItem=_RM"unifyWorld.map.UnifyWorldMapItem"
SpecialLayer=_RU"SpecialLayer"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a,b,...)
super.ctor(a,b,...)
a.proxy=UnifyWorldProxy:ins()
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
local b=g.mainData.unifyWorldData:getDbCityData()
for c,d in pairs(b)do
local e=UnifyWorldMapItem:new({data=d})
local f=e:getContentSize()
e:setCellPosition(ccp(d.loaction[1]-f.width/2,d.loaction[2]-f.height/2))
a._townLayer:addChild(e,3000-e:getPositionY())
a._mapCells[d.id]=e
end
end
_B(_M,"createInstance",198,"removeNoter",2,"addNoter",2,"clearMapCells",3911,"dispose",2518) end)
_R("game/modules/unifyWorld/map/UnifyWorldMapItem",function(...) module(...,_SU"BaseUI",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
UnifyWorldMapOccupier=_RM"unifyWorld.map.UnifyWorldMapOccupier"
UnifyWorldMapScoreProgress=_RM"unifyWorld.map.UnifyWorldMapScoreProgress"
TouchSprite=_RU"touchSprite.TouchSprite"
UIEffectUtil=_RU"UIEffectUtil"
SMALL_CITY_DIS={0,30,10,0,-10,-20}
EFFECT_DIS={0,-20,-10,0,30,40}
SCORE_DIS={0,3,8,17,25,35}
SET_EFFECT={"","chengchiTX_lv","chengchiTX_lan","chengchiTX_zi","chengchiTX_cheng","chengchiTX_hong"}
MOVE_DIS=20
_show_legion=nil
city_width=nil
city_height=nil
function ctor(a,b,c)
super.ctor(a,b)
a.occupier=nil
a.score_progress=nil
a.last_city_info=nil
a._data=b.data
a._proxy=UnifyWorldProxy:ins()
a:addNoter()
a:initLayout()
a:addCity()
a:refreshUI()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_unifyworld_building")
a:addChild(a._panel)
a._image_cityname_bg=a._panel:getUIByName("Image_namebg")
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
function needRefresh(a)
local b=a._proxy:getCitysInfo()[tostring(a._data.id)]
if not a.last_city_info then
a.last_city_info=b
return true
end
for c,d in pairs(b)do
if a.last_city_info[c]~=d then
a.last_city_info=b
return true
end
end
return false
end
function refreshUI(a)
if a.needRefresh and a:needRefresh()then
a:addOccupier()
a:addScoreProgress()
a:setCityLabelColor()
end
end
function setCityLabelColor(a)
g.util.addLabelStroke(a._lb_city_name,ccc3(0,0,0))
local b=a._proxy:getCitysInfo()[tostring(a._data.id)]
a._lb_city_name:setColor(ccc3(0xff,0xff,0xff))
if tonumber(b.country_id)==1 then
a._lb_city_name:setColor(ccc3(0x25,0xa5,0xEF))
end
if tonumber(b.country_id)==2 then
a._lb_city_name:setColor(ccc3(0xdb,0x5f,0x00))
end
end
function addScoreProgress(a)
a:removeScoreProgress()
a.score_progress=UnifyWorldMapScoreProgress:new({data=a._data,city_width=a.city_width,city_height=a.city_height})
a.score_progress:setPositionX(a.city_width*.25)
a.score_progress:setPositionY(95+SCORE_DIS[a._data.quality])
a._panel_city:addNode(a.score_progress)
end
function addOccupier(a)
a:removeOccupier()
a.occupier=UnifyWorldMapOccupier:new({data=a._data,city_width=a.city_width,city_height=a.city_height})
a._panel_city:addNode(a.occupier)
end
function addCity(a)
a:setContentSize(a._panel:getSize())
a._lb_city_name:setText(a._data.city_name)
a._lb_city_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality)))
local b=string.format("gameImage/unifyworld_City/%s.png",a._data.pic_big)
local c=CCSprite:create(b)
a.scale=a._data.pic_size or 1
a.city_width=c:getContentSize().width*a.scale
a.city_height=c:getContentSize().height*a.scale
a._touch_city_sprite=TouchSprite:new({creater=function()
return c
end})
a._touch_city_sprite:setScale(a.scale)
a._panel_city:addNode(a._touch_city_sprite)
a._lb_city_name:setPositionY(a._city_pos.y-10)
a._image_cityname_bg:setPositionY(a._city_pos.y-10)
a._lb_city_name:setPositionX(a._city_pos.x+a.city_width*.25)
a._image_cityname_bg:setPositionX(a._city_pos.x+a.city_width*.25)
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
local b=a._data.id
local c=a._proxy:getCitysInfo()[tostring(b)]
local d=c.serverId or 0
local e=c.pid or 0
local f=UnifyWorldProxy:getPeriod()
if f.period~=g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL and
f.period~=g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then
g.alertSuspend:showAlert(lang("translate_2999"))
return
end
if g.mainData.userdata.pid==e and g.mainData.userdata.server_id==d then
g.alertSuspend:showAlert(lang("translate_3000"))
return
end
local h=a._proxy:getOrderData().order
local i=a._proxy:getOrderFightCost()
if h<i then
g.moduleManager.open(g.panelNameConst.unifyWorldUsePanel,{
use_type=g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_junling_use})
return
end
local j=a._proxy:getMyPowerInfo().power
if j<=0 then
g.alertManager:showAlert(lang("translate_3002"),function(...)
a._proxy:armAdd()
end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),false)
return
end
local k=nil
if c.npc_id==0 then
k=c.name
else
k=a._data.team_name
end
g.moduleManager.open(g.panelNameConst.unifyWorldFightConfirmPanel,{country_id=c.country_id,player_name=k,order=i,confirmCbFun=function(...)
a._proxy:unifyWorldAttack(b,d,e,function(...)
end)
end},true)
end
_B(_M,"closeAllController",2070)
function setCellPosition(a,b)a._cellPos=b a:setPosition(b)end
_B(_M,"_isMove",3282,"_dis",5718,"createInstance",198,"removeArmatures",2)
function addNoter(a)
if not hasNotification(g.unifyWorldConst.UNIFY_WORLD_ATTACK_OTHER,a)then
regNotification(g.unifyWorldConst.UNIFY_WORLD_ATTACK_OTHER,a.refreshUI,a)
end
end
function removeNoter(a)
if hasNotification(g.unifyWorldConst.UNIFY_WORLD_ATTACK_OTHER,a)then
removeNotification(g.unifyWorldConst.UNIFY_WORLD_ATTACK_OTHER,a)
end
end
function removeOccupier(a)
if a.occupier then
a.occupier:dispose()
a.occupier:removeFromParentAndCleanup(true)
a.occupier=nil
end
end
_B(_M,"removeScoreProgress",3202)
function dispose(a)
a:removeOccupier()
a:removeScoreProgress()
a:removeNoter()
a:removeArmatures()
a._proxy=nil
a._data=nil
a._panel=nil
a._isSending=false
a.last_city_info=nil
if a._touch_city_sprite then
a._touch_city_sprite:removeFromParentAndCleanup(true)
end
a._touch_city_sprite=nil
super.dispose(a)
end end)
_R("game/modules/unifyWorld/map/UnifyWorldMapOccupier",function(...) module(...,_SU"BaseUI",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
QUALITY_DIFF_X={
["house_1"]=10,
["house_2"]=60,
["house_3"]=40,
["house_4"]=70,
["house_5"]=90,
["house_6"]=140,
}
QUALITY_DIFF_Y={
["house_1"]=-30,
["house_2"]=-20,
["house_3"]=0,
["house_4"]=0,
["house_5"]=20,
["house_6"]=40,
}
function ctor(a,b)
super.ctor(a)
a.data=b.data
a.city_width=b.city_width
a.city_height=b.city_height
a.timer=nil
a.city_info=nil
a.db_config=nil
a.city_power_info=nil
a.proxy=UnifyWorldProxy:ins()
a:addNoter()
a:initLayout()
a:refreshUI()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_unifyworld_mainItem")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.init_panel_pos=ccp(a.panel:getPosition())
a.panel:setPositionX(a.init_panel_pos.x-a.city_width*0.5+QUALITY_DIFF_X[a.data.pic_big])
a.panel:setPositionY(a.init_panel_pos.y-a.city_height*0.5+QUALITY_DIFF_Y[a.data.pic_big])
a.panel_player=a.panel:getUIByName("Panel_player")
a.panel_npc=a.panel:getUIByName("Panel_npc")
a.panel_zhanli=a.panel:getUIByName("Panel_zhanli")
a.panel_zhanli_npc=a.panel:getUIByName("Panel_zhanli_npc")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.label_name=a.panel:getUIByName("Label_name")
a.label_name_npc=a.panel:getUIByName("Label_name_npc")
a.image_channel=a.panel:getUIByName("Image_channel")
a.label_progress_num=a.panel:getUIByName("Label_progress_num")
end
function refreshUI(a,b)
if not a.data then
return
end
a.panel_player:setVisible(false)
a.panel_npc:setVisible(false)
local c=nil
local d=nil
a.city_info=a.proxy:getCitysInfo()[tostring(a.data.id)]
a.db_config=g.mainData.unifyWorldData:getDbConfigData()
local e=a.db_config.national_id
if a.city_info.npc_id==0 then
a.panel_player:setVisible(true)
c=a.proxy:getMotionId(a.city_info)
a.label_name:setText(a.city_info.name)
local f=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.panel_zhanli:addChild(f)
f:setText(a.city_info.fight_force)
f:setAnchorPoint(ccp(0,0))
local h=e[a.city_info.country_id][3]
a.image_channel:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",h))
a:addTimer()
else
a.panel_npc:setVisible(true)
local i=g.databaseManager.teamReader:getRowById(a.data.team)
local j=g.databaseManager.monsterReader:getRowById(i.monsters[5][1])
local k=g.databaseManager.monsterTmplReader:getRowById(j.prototype_id)
c=k["motion_id"]
a.label_name_npc:setText(a.data.team_name)
local l=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.panel_zhanli_npc:addChild(l)
l:setText(a.data.fighting_num)
l:setAnchorPoint(ccp(0,0))
end
a:addHeroSprite(c)
end
function addHeroSprite(a,b)
a:removeHeroSprite()
if b then
local c={type=g.modelConst.MT_NPC,motion_id=b,npcData={}}
a._hero_sprite=g.actionDisplayManager:getActionSprite(c)
a._hero_sprite:setScale(0.75)
a.panel_hero:addNode(a._hero_sprite)
end
end
_B(_M,"removeHeroSprite",3190)
function addTimer(a)
a:removeTimer()
a.city_power_info=a.proxy:getCityPowerInfoByData(a.city_info)
a:setPowerProgress()
a.timer=g.timerManager:addTimer(a.city_power_info.left_time,function()
a:onTimer()
end,nil,0)
end
function onTimer(a)a:setPowerProgress()end
_B(_M,"removeTimer",2579)
function setPowerProgress(a)
a.city_power_info=a.proxy:getCityPowerInfoByData(a.city_info)
a.label_progress_num:setText(string.format("%s/%s",a.city_power_info.power,a.db_config.primary_arm))
a:setPowerProgressColor()
end
function setPowerProgressColor(a)
local b=a.city_power_info.power/a.db_config.primary_arm*100
for c,d in ipairs(a.db_config.arm_show)do
local e=a.panel:getUIByName("ProgressBar_advance_light"..d[3])
e:setPercent(b)
e:setVisible(false)
if d[2]<=b and b<=d[1]then
e:setVisible(true)
end
end
end
_B(_M,"addNoter",2,"removeNoter",2,"checkPlayer",2)
function createTabEvent(a)
local b={}
b["Button_check"]=function()a:checkPlayer()end
return b
end
_B(_M,"createTabSound",1927,"createInstance",198,"dispose",3164) end)
_R("game/modules/unifyWorld/map/UnifyWorldMapScene",function(...) module(...,_SU"BaseScene",_PS)UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"TouchSprite=require"ui.touchSprite.TouchSprite"UnifyWorldMap=_RM"unifyWorld.map.UnifyWorldMap"UnifyWorldResourcesCell=_RM"unifyWorld.ui.UnifyWorldResourcesCell"ScrollViewAdapter=require"ui.ScrollViewAdapter"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"MAP_SCALE_MAX=1 MAP_SCALE_MIN=.55 MAP_SCALE_NORMAL=.75 state_str=""UnifyWorldChatMainComponent=_RM"unifyWorld.chat.UnifyWorldChatMainComponent"HeadIcon=require"ui.headIcon.headIcon"UnifyWorldPowerTips=_RM"unifyWorld.ui.UnifyWorldPowerTips"
function ctor(a,b)super.ctor(a,b)a._timeLblAdapter=nil a._timeLblAdapterPeriod=nil a.unify_world_recource_cell=nil a.power_info=nil a.db_config=nil a.power_tip=nil a.proxy=UnifyWorldProxy:ins()end
_B(_M,"sceneReady",228,"enterShow",2989)
function dataReady(a)a:loadEffect()a:initLayer()a:initLayout()a:toMyPostionHandler(false)a:addNoter()a:sceneReady()a:addUnifyWorldResourcesCell()a:refreshUI()a:initIcon()a:initComponent()end
function initLayer(a)a:clearMainScene()a._main_layer=CCScrollView:create()a._main_layer:setBounceable(false)a:addChild(a._main_layer,1)local b=a:getTouchPriority()a._main_layer:setTouchPriority(b-1)g.util:adapterNodePosition(a._main_layer,false)a:initBlankLayer()a._touch_layer=CCLayer:create()a:addChild(a._touch_layer,3)SpriteTouchEvent.setTouchLayer(a._touch_layer,b-3)a._ui_layer=TouchGroup:create()a:addChild(a._ui_layer,4)a._ui_layer:setTouchPriority(b-4)a._mainScene=UnifyWorldMap:new()local c=g.config.designSize local d=c.width local e=0 if g.layerManager.is_need_selfAdaptation_bg then d=c.width*g.layerManager.selfAdaptation_scaleX e=(c.width-d)/2 end a._main_layer:setViewSize(CCSize(d,c.height))a._main_layer:setPositionX(e)a._main_layer:setContainer(a._mainScene)a._main_layer:setBounceable(false)a._main_layer:setMinAndMaxScale(MAP_SCALE_MIN,MAP_SCALE_MAX)a._main_layer:setZoomScale(MAP_SCALE_MIN)end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_unifyworld_ciytmap"a._panel:setTouchEnabled(false)a._ui_layer:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._lb_dong_score=a._panel:getUIByName"Label_dong_score"a._lb_lian_score=a._panel:getUIByName"Label_lian_score"a._lb_period_title=a._panel:getUIByName"Label_time"a._lb_period_time=a._panel:getUIByName"Label_Time_des"a._image_info_bg=a._panel:getUIByName"Image_bgSmall"a._btn_left=a._panel:getUIByName"Button_left"a._btn_right=a._panel:getUIByName"Button_right"a._btn_right:setVisible(false)a.label_progress_num=a._panel:getUIByName"Label_progress_num"a._panel_resource=a._panel:getUIByName"Panel_resource"a._container=Layout:create()a._panel_resource:addChild(a._container)a.img_redpoint_bingli=a._panel:getUIByName"Image_redpoint_bingli"a.img_redpoint_bingli:setVisible(false)a.img_redpoint_talk=a._panel:getUIByName"Image_redpoint_talk"a.img_redpoint_talk:setVisible(a.proxy.chatRp)a._panel_bottom=a._panel:getUIByName"Panel_bottom"a._panel_huoyan=a._panel:getUIByName"Panel_huoyan"a._image_head=a._panel:getUIByName"Image_frame_mine"a._lb_name_pos=a._panel:getUIByName"Label_name_pos"a:initEffect()a:updateEffByState()end
function initEffect(a)a.effect_jizhanqi=g.uiEffectUtil:playArmature("bg_effect_unifyworld_jizhanqiTX","bg_effect_unifyworld_jizhanqiTX",ccp(0,0),1,a._panel_huoyan)end
function updateEffByState(a)local b=a.proxy:getPeriod()local c=false if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then c=true elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_CLOSE then else end a._panel_huoyan:setVisible(c)end
function initIcon(a)a._lb_name_pos:setText""local b=a.proxy:getMyPos()if b=="city"then a._lb_name_pos:setText(lang"translate_2992")elseif b=="safe"then a._lb_name_pos:setText(lang"translate_2993")elseif b=="home"then a._lb_name_pos:setText(lang"translate_2994")end local c=HeadIcon:new()local d={utid=g.mainData.userdata.utid,size=60,quality=g.databaseManager.heroReader:getRowById(g.mainData.userdata.utid).init_quality,fashionId=g.mainData.userdata.dress_id}c:setData(d)a._image_head:addChild(c)c:setZOrder(-1)end
_B(_M,"initComponent",3881,"onNoteReceived",1074)
function refreshUI(a)a:initScore()a:initPeriodTimer()a:setPowerProgress()a:addTimer()a:setPowerRP()end
_B(_M,"setPowerRP",2436)
function addUnifyWorldResourcesCell(a)a.unify_world_recource_cell=UnifyWorldResourcesCell:new()a._container:addChild(a.unify_world_recource_cell)end
_B(_M,"initScore",6280,"initPeriodTimer",8257,"_lessTimerChangeFuncPeriod",2314,"_lessTimerCompletePeriod",154,"removeTimePeriod",2122)
function toMyPostionHandler(a,b,c)local d,e=a:getPosByCityId(1)a:setContentPos(d,e,b)end
_B(_M,"closeHandler",531,"allbrowsing",2907,"singleCombat",3991)
function createTabEvent(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_left=function()a:infoLeft()end b.Button_right=function()a:infoRight()end b.Button_arm_add=function()a:armAdd()end b.Button_chat=function()g.moduleManager.open(g.panelNameConst.unifyWorldChatPanel)end b.Button_gengxin=function()a:getUpdateFightInfo()end b.Button_ranklist=function()a:rankList()end b.Button_allbrowsing=function()a:allbrowsing()end b.Button_challenge=function()a:singleCombat()end b.Button_arm=function()g.mainData.configData:setConfig("unifyWorldPowerOpen",true)a.img_redpoint_bingli:setVisible(false)a.power_tip=UnifyWorldPowerTips:new()a._panel:addChild(a.power_tip)a.power_tip:setData(g.mainData.unifyWorldData:getDbConfigData().arm_des)end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_left=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_right=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_arm_add=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_chat=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_gengxin=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_ranklist=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_allbrowsing=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_challenge=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_arm=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"rankList",1187)
function getUpdateFightInfo(a)a.proxy:getUpdateFightInfo()end
_B(_M,"armAdd",528)
function btnMyPos(a)a:toMyPostionHandler(true,true)end
_B(_M,"infoLeft",6851,"infoRight",6852,"addTimer",3804)
function onTimer(a)a:updateEffByState()if not a.proxy:duringActive()then return end a:setPowerProgress()a:initScore()end
_B(_M,"setPowerProgress",5444,"setPowerProgressColor",6521,"removeTimer",2579)
function backScene(a)a.chatComponent:regNote()super.backScene(a)a:refreshUI()end
_B(_M,"hideScene",1273)
function initBlankLayer(a)a._clickEventControllerLayer=CCLayer:create()a:addChild(a._clickEventControllerLayer,2)a._clickEventControllerLayer:setTouchEnabled(true)a._clickEventControllerLayer:setContentSize(g.config.designSize)local b=a:getTouchPriority()-2 a._touchPointsMap={}local function c(b,c)local d=a._main_layer:getContainer()if b=="began"then a.map_is_move=false return true elseif b=="moved"then a.map_is_move=true for e=1,#c/3 do a._touchPointsMap[c[e*3]]={c[e*3-2],c[e*3-1]}end if a:getMapNum(a._touchPointsMap)==2 then a._main_layer:setTouchEnabled(false)a._touch_layer:setTouchEnabled(false)if not(a._touchPointsMap[0]and a._touchPointsMap[1])then return end local f,g,h,i=a._touchPointsMap[0][1],a._touchPointsMap[0][2],a._touchPointsMap[1][1],a._touchPointsMap[1][2]_global_layer_p1=d:convertToNodeSpace(ccp(f,g))_global_layer_p2=d:convertToNodeSpace(ccp(h,i))_global_mlayer_p1=a._main_layer:convertToNodeSpace(ccp(f,g))_global_mlayer_p2=a._main_layer:convertToNodeSpace(ccp(h,i))if not a.firsttouch then a.firsttouch=true a.distance=ccpDistance(_global_layer_p1,_global_layer_p2)end local j=ccpMidpoint(_global_mlayer_p1,_global_mlayer_p2)local k=ccpDistance(_global_layer_p1,_global_layer_p2)a:setZoomScale(d:getScale()*k/a.distance,j)elseif a:getMapNum(a._touchPointsMap)==1 then if a._touchPointsMap[0]then if not a._oneTouch then a._oneTouch=true a._oldp=ccp(a._touchPointsMap[0][1],a._touchPointsMap[0][2])end local l=ccp(a._touchPointsMap[0][1],a._touchPointsMap[0][2])if ccpDistance(l,a._oldp)>20 then a._touch_layer:setTouchEnabled(false)end else a._touch_layer:setTouchEnabled(false)end end elseif b=="ended"then for m=1,#c/3 do if a._touchPointsMap[c[m*3]]then if c[m*3]==0 or c[m*3]==1 then a.firsttouch=false a.distance=0 end a._touchPointsMap[c[m*3]]=nil end end if next(a._touchPointsMap)==nil then a._main_layer:setTouchEnabled(true)a._touch_layer:setTouchEnabled(true)a.firsttouch=false a.distance=0 a._oldp=nil a._oneTouch=false end if a.map_is_move then a.map_is_move=false end end end a._clickEventControllerLayer:registerScriptTouchHandler(c,true,b,false)a._clickEventControllerLayer:setTouchPriority(b)end
_B(_M,"getMapNum",3631,"setZoomScale",7460,"setContentPos",7590)
function getPosByCityId(a,b)local c=g.databaseManager.unifyWorlCityReader:getRowById(b)return c.loaction[1],c.loaction[2]end
function addNoter(a)if not hasNotification(g.unifyWorldConst.UNIFY_WORLD_SCORE_CHANGE,a)then regNotification(g.unifyWorldConst.UNIFY_WORLD_SCORE_CHANGE,a.initScore,a)end if not hasNotification(g.unifyWorldConst.UNIFY_WORLD_POWER_CHANGE,a)then regNotification(g.unifyWorldConst.UNIFY_WORLD_POWER_CHANGE,a.addTimer,a)end regNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE_RP,a.onNoteReceived,a)end
function removeNoter(a)if hasNotification(g.unifyWorldConst.UNIFY_WORLD_SCORE_CHANGE,a)then removeNotification(g.unifyWorldConst.UNIFY_WORLD_SCORE_CHANGE,a)end if hasNotification(g.unifyWorldConst.UNIFY_WORLD_POWER_CHANGE,a)then removeNotification(g.unifyWorldConst.UNIFY_WORLD_POWER_CHANGE,a)end removeNotification(g.unifyWorldConst.NOTE_UNIFY_WORLD_MSG_CHANGE_RP,a)end
function loadEffect(a)g.assetManager:loadRes"main/chengchizhengduoTX_tupiao"g.assetManager:loadRes"common/bg_effect_unifyworld_jizhanqiTX"end
function unloadEffect(a)g.assetManager:removeRes"main/chengchizhengduoTX_tupiao"g.assetManager:removeRes"common/bg_effect_unifyworld_jizhanqiTX"end
_B(_M,"clearMainScene",4260)
function removeUnifyWorldResourceCell(a)if a.unify_world_recource_cell then a.unify_world_recource_cell:dispose()end a.unify_world_recource_cell=nil end
function clear(a)if a._clickEventControllerLayer then a._clickEventControllerLayer:unregisterScriptTouchHandler()end a._clickEventControllerLayer=nil if a._mainScene then a._mainScene:dispose()end a._mainScene=nil a:removeUnifyWorldResourceCell()a:removeTimer()a:removeTimePeriod()a:unloadEffect()a:removeNoter()if a.chatComponent then a.chatComponent:dispose()end a.proxy=nil end end)
_R("game/modules/unifyWorld/map/UnifyWorldMapScoreProgress",function(...) module(...,_SU"BaseUI",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a,b)
super.ctor(a)
a.data=b.data
a.city_width=b.city_width
a.city_height=b.city_height
a.proxy=UnifyWorldProxy:ins()
a.progress_timer=nil
a:addNoter()
a:initLayout()
a:initProgressTimer()
a:refreshUI()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_unifyworld_citymap_cell")
a:addChild(a.panel)
a.init_panel_pos=ccp(a.panel:getPosition())
a._lb_score=a.panel:getUIByName("Label_score")
a._panel_progress=a.panel:getUIByName("Panel_progress")
a._image_progress=a.panel:getUIByName("Image_progress")
a._image_progress:loadTexture(string.format("%sunifyworld/unifyworld_dark%s.png",g.resPathConst.UiSource,a.data.quality-1))
end
function refreshUI(a,b)
if not a.data then
return
end
a.city_info=a.proxy:getCitysInfo()[tostring(a.data.id)]
a.db_config=g.mainData.unifyWorldData:getDbConfigData()
a:setScore()
if a.city_info.npc_id==0 then
a.progress_timer:setVisible(true)
else
a.progress_timer:setVisible(false)
end
a:addTimer()
end
function setScore(a)
local b=a.proxy:getPeriod()
a._lb_score:setText(a.data.city_score[1][2])
a:setScoreLabelColor()
if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then
a._lb_score:setText(a.data.city_score[1][2]*(1+a.db_config.score_fight/10000))
end
end
function setScoreLabelColor(a)
g.util.addLabelStroke(a._lb_score,ccc3(0,0,0))
a._lb_score:setColor(ccc3(0xff,0xff,0xff))
if tonumber(a.city_info.country_id)==1 then
a._lb_score:setColor(ccc3(0x25,0xa5,0xEF))
end
if tonumber(a.city_info.country_id)==2 then
a._lb_score:setColor(ccc3(0xdb,0x5f,0x00))
end
end
_B(_M,"addTimer",3804)
function onTimer(a)
a:setScore()
if a.city_info.npc_id~=0 then
return
end
if not a.proxy:duringActive()then
return
end
local b=g.timeManager:getServerTime()
local c=a.data.city_score[1][1]
local d=b-a.city_info.occupy_time
local e=d%c
local f=e/c*100
a.progress_timer:setPercentage(f)
if e==0 then
local h=a.city_info.country_id
local i=a.data.city_score[1][2]
a.proxy:addUnifyWorldScore(h,i)
end
end
_B(_M,"removeTimer",2579,"addNoter",2,"removeNoter",2,"createTabEvent",533,"createTabSound",533)
function initProgressTimer(a)
if a.progress_timer then
return
end
local b=string.format("%sunifyworld/unifyworld_light%s.png",g.resPathConst.UiSource,a.data.quality-1)
a.progress_timer=CCProgressTimer:create(CCSprite:create(b))
a.progress_timer:setType(kCCProgressTimerTypeRadial)
a.progress_timer:setMidpoint(ccp(0.5,0.5))
a.progress_timer:setBarChangeRate(ccp(1,0))
a.progress_timer:setPercentage(0)
a._panel_progress:addNode(a.progress_timer)
end
_B(_M,"createInstance",198)
function dispose(a)
a:removeTimer()
a:removeNoter()
a.proxy=nil
a.data=nil
super.dispose(a)
end end)
_R("game/modules/unifyWorld/member/UnifyWorldMemberInfo",function(...) module(...,_SU"BaseUI",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
TouchSprite=_RU"touchSprite.TouchSprite"
UnifyWorldMemberSafeScoreProgress=_RM"unifyWorld.member.UnifyWorldMemberSafeScoreProgress"
_B(_M,"loadRes",620,"removeRes",629)
function ctor(a,b)
super.ctor(a)
a.score_progress=nil
a.data=b
a.proxy=UnifyWorldProxy:ins()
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
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_unifyworld_arenaPlayer")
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
a.image_channel=a.panel:getUIByName("Image_channel")
end
function refreshUI(a)
a.panel_none_player:setVisible(true)
a.image_inforBg:setVisible(false)
a.image_nameBg:setVisible(false)
if a.data and a.data.member_type=="safe"and a.data.member_info.npc_id==1 then
return
end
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
a.db_config=g.mainData.unifyWorldData:getDbConfigData()
local d=a.db_config.national_id
local e=d[a.data.member_info.country_id][3]
a.image_channel:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",e))
local f=string.format("%s.s%s",a.data.member_info.name,a.data.member_info.serverId%10000)
a.label_playerName:setText(f)
a.label_member_index:setText(lang("ui_71")..a.data.member_index..lang("ui_1592"))
a.label_fight_force:setText(a.data.member_info.fight_force)
if a.data.member_type=="safe"then
a:addScoreProgress()
end
end
end
function addScoreProgress(a)
a:removeScoreProgress()
a.score_progress=UnifyWorldMemberSafeScoreProgress:new({data=a.data.member_info,city_width=a.city_width,city_height=a.city_height})
a.panel_location:addNode(a.score_progress)
end
_B(_M,"getMotionId",6030,"removeScoreProgress",3202,"memberClick",2,"noNemberClick",2,"addNoter",2,"removeNoter",2,"createTabEvent",4208,"createTabSound",3385,"removeHeroSprite",3190,"createInstance",198)
function dispose(a)
a:removeScoreProgress()
a:removeNoter()
a:removeHeroSprite()
a:removeRes()
a.proxy=nil
a.data=nil
a.panel=nil
super.dispose(a)
end end)
_R("game/modules/unifyWorld/member/UnifyWorldMemberInfoPageItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSizeMake(70,70))
a:setTouchEnabled(true)
a.panel=g.baseJsonUI:new("UI_national_war_arenaPageIcon")
a:addChild(a.panel)
a.img_bg=a.panel:getUIByName("Image_bg")
a.img_bg2=a.panel:getUIByName("Image_bg2")
a.lb_page=a.panel:getUIByName("Label_page")
a.panel:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
sendNotification(g.unifyWorldConst.UNIFY_WORLD_PAGE_CHOOSE,{index=a.index,data=a.data})
a:cellSelectedBySelf()
end
end)
end
_B(_M,"setData",4027,"setSelected",4342,"cancelSelected",4340) end)
_R("game/modules/unifyWorld/member/UnifyWorldMemberInfoScene",function(...) module(...,_SU"BaseScene",_PS)UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"ChatConst=_RC"ChatConst"PageNavigator=require"ui.PageNavigatorUI"ListViewWithPageNavigatorAdapter=require"ui.listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"UnifyWorldMemberInfoPageItem=_RM"unifyWorld.member.UnifyWorldMemberInfoPageItem"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"LessTimeLabelAdapter=require"ui.LessTimeLabelAdapter"UnifyWorldMemberInfo=_RM"unifyWorld.member.UnifyWorldMemberInfo"time_str=nil UnifyWorldChatMainComponent=_RM"unifyWorld.chat.UnifyWorldChatMainComponent"HeadIcon=require"ui.headIcon.headIcon"UnifyWorldPowerTips=_RM"unifyWorld.ui.UnifyWorldPowerTips"
function ctor(a,b)super.ctor(a,b)a.data=b a.time_str=nil a.index=nil a.list=nil a.proxy=UnifyWorldProxy:ins()end
_B(_M,"sceneReady",228,"enterShow",2989)
function dataReady(a)a:initLayout()a:addNoter()a:sceneReady()a:refreshUI()a:initTitle()a:initComponent()end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_unifyworld_arena"a.panel:setTouchEnabled(false)a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a._image_title=a.panel:getUIByName"Image_title"a._image_head=a.panel:getUIByName"Image_frame_mine"a._lb_name_pos=a.panel:getUIByName"Label_name_pos"a._image_info_bg=a.panel:getUIByName"Image_bgSmall"a._btn_left=a.panel:getUIByName"Button_left"a._btn_right=a.panel:getUIByName"Button_right"a._btn_right:setVisible(false)a._lb_period_title=a.panel:getUIByName"Label_time"a._lb_period_time=a.panel:getUIByName"Label_Time_des"a._lb_dong_score=a.panel:getUIByName"Label_dong_score"a._lb_lian_score=a.panel:getUIByName"Label_lian_score"a.label_progress_num=a.panel:getUIByName"Label_left"a.button_leftPage=a.panel:getUIByName"Button_leftPage"a.button_rightPage=a.panel:getUIByName"Button_rightPage"a._page_list=a.panel:getUIByName"ListView_page"for b=1,7 do a["nationalWarCityInfoMember"..b]=nil a["panel_position"..b]=a.panel:getUIByName("Panel_position"..b)end a.img_redpoint_bingli=a.panel:getUIByName"Image_redpoint_bingli"a.img_redpoint_bingli:setVisible(false)a.img_redpoint_talk=a.panel:getUIByName"Image_redpoint_talk"a.img_redpoint_talk:setVisible(a.proxy.chatRp)a._panel_bottom=a.panel:getUIByName"Panel_bottom"end
_B(_M,"onNoteReceived",1074,"initComponent",3881)
function refreshUI(a)a:initScore()a:initPeriodTimer()a:setPowerProgress()a:addTimer()a:initPageView()a:setPowerRP()end
_B(_M,"setPowerRP",2436,"initScore",6280)
function initTitle(a)local b=g.mainData.unifyWorldData:getInfo().country_id a._lb_name_pos:setText""local c=a.proxy:getMyPos()if c=="city"then a._lb_name_pos:setText(lang"translate_2992")elseif c=="safe"then a._lb_name_pos:setText(lang"translate_2993")elseif c=="home"then a._lb_name_pos:setText(lang"translate_2994")end local d=HeadIcon:new()local e={utid=g.mainData.userdata.utid,size=60,quality=g.databaseManager.heroReader:getRowById(g.mainData.userdata.utid).init_quality,fashionId=g.mainData.userdata.dress_id}d:setData(e)a._image_head:addChild(d)d:setZOrder(-1)local f={lian=1,dong=2}local h=a.data._type local i=""if h=="safe"then i="public_word_unifyworld_safe"elseif f[h]==b then i="public_word_unifyworld_myself"else i="public_word_unifyworld_enemy"end a._image_title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,i))end
function initPeriodTimer(a)local b=a.proxy:getPeriod()if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED then a._lb_period_title:setText(lang"translate_2751")a.state_str=lang"translate_2756"elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then a._lb_period_title:setText(lang"ui_3651")a._lb_period_title:setColor(ccc3(0x25,0xa5,0xef))g.util.addLabelStroke(a._lb_period_title,ccc3(0x08,0x04,0x5d))a.state_str=lang"translate_2962"elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then a._lb_period_title:setText(lang"translate_2963")a._lb_period_title:setColor(ccc3(0xff,0x0c,0x00))g.util.addLabelStroke(a._lb_period_title,ccc3(0x46,0x01,0x01))a.state_str=lang"translate_2964"elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_CLOSE then a._lb_period_title:setText(lang"mineCs_29")a._lb_period_title:setColor(ccc3(0x1f,0xff,0x0e))g.util.addLabelStroke(a._lb_period_title,ccc3(0x08,0x42,0x03))a.state_str=lang"translate_2759"elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_LIKE then a._lb_period_title:setText(lang"translate_2965")a.state_str=lang"translate_2966"end local c=b.left_time or 0 a._lb_period_time:setText(a.state_str..g.timeUtil:getDayTimeStringBySecond(c,true))a:removeTimePeriod()a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()a._timeLblAdapterPeriod:regInfo(a._lb_period_time,a._lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)a._timeLblAdapterPeriod:setLessTime(c)end
_B(_M,"_lessTimerChangeFuncPeriod",2314,"_lessTimerCompletePeriod",154,"removeTimePeriod",2122,"addTimer",3804)
function onTimer(a)if not a.proxy:duringActive()then return end a:setPowerProgress()a:initScore()end
_B(_M,"setPowerProgress",5444)
function setPowerProgressColor(a)local b=a.power_info.power/a.db_config.primary_arm*100 for c,d in ipairs(a.db_config.arm_show)do local e=a.panel:getUIByName("ProgressBar_advance_light"..d[3])e:setPercent(b)e:setVisible(false)if d[2]<=b and b<=d[1]then e:setVisible(true)end end end
_B(_M,"removeTimer",2579)
function initPageView(a)local b=a.data.list a.list=a.data.list a.button_leftPage:setVisible(false)a.button_rightPage:setVisible(false)a:setMember{}if#b<=0 then return end a.button_leftPage:setVisible(true)a.button_rightPage:setVisible(true)a.pageNavigator=PageNavigator:new()a.pageNavigator:regUI(a.panel:getUIByName"Button_leftPage",a.panel:getUIByName"Button_rightPage",nil,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)a.page_listAdapter=ListViewWithPageNavigatorAdapter:new()a.page_listAdapter:regInfo(a._page_list,a.pageNavigator,6,UnifyWorldMemberInfoPageItem,80,0)a.page_listAdapter:resetMoveTime(.05)a.page_listAdapter:setTouchEndSmoothMove(true)a.page_listAdapter:refreshData(b)a.index=1 a:setMember(b[a.index])g.util:performWithDelay(a,function(...)a.page_listAdapter:resetPage(1)a.page_listAdapter:selectedIndex(1,false)end,0)end
function setMember(a,b)for c=1,7 do if a["nationalWarCityInfoMember"..c]then a["nationalWarCityInfoMember"..c]:dispose()a["nationalWarCityInfoMember"..c]:removeFromParentAndCleanup(true)a["nationalWarCityInfoMember"..c]=nil end local d=b[c]a["nationalWarCityInfoMember"..c]=UnifyWorldMemberInfo:new(d)a["panel_position"..c]:addNode(a["nationalWarCityInfoMember"..c])end end
function removeMemberUI(a)for b=1,7 do if a["nationalWarCityInfoMember"..b]then a["nationalWarCityInfoMember"..b]:dispose()a["nationalWarCityInfoMember"..b]:removeFromParentAndCleanup(true)a["nationalWarCityInfoMember"..b]=nil end end end
_B(_M,"closeHandler",531,"armAdd",528,"onChat",1186)
function createTabEvent(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_left=function()a:infoLeft()end b.Button_right=function()a:infoRight()end b.Button_arm_add=function()a:armAdd()end b.Button_chat=function()a:onChat()end b.Button_arm=function()g.mainData.configData:setConfig("unifyWorldPowerOpen",true)a.img_redpoint_bingli:setVisible(false)a.power_tip=UnifyWorldPowerTips:new()a.panel:addChild(a.power_tip)a.power_tip:setData(g.mainData.unifyWorldData:getDbConfigData().arm_des)a.power_tip:setZOrder(100)end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_left=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_right=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_arm_add=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_chat=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_arm=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function addNoter(a)if not hasNotification(g.unifyWorldConst.UNIFY_WORLD_PAGE_CHOOSE,a)then regNotification(g.unifyWorldConst.UNIFY_WORLD_PAGE_CHOOSE,a.pageViewChoose,a)end end
function removeNoter(a)if hasNotification(g.unifyWorldConst.UNIFY_WORLD_PAGE_CHOOSE,a)then removeNotification(g.unifyWorldConst.UNIFY_WORLD_PAGE_CHOOSE,a)end end
_B(_M,"pageViewChoose",2667,"infoLeft",6851,"infoRight",6852,"backScene",220,"removePageViewList",2129)
function clear(a)a:removeTimer()a:removeMemberUI()a:removePageViewList()a:removeNoter()a:removeTimePeriod()if a.chatComponent then a.chatComponent:dispose()end a.proxy=nil end end)
_R("game/modules/unifyWorld/member/UnifyWorldMemberSafeScoreProgress",function(...) module(...,_SU"BaseUI",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a,b)
super.ctor(a)
a.data=b.data
a.db_config=nil
a.score_progress=nil
a.city_width=b.city_width
a.city_height=b.city_height
a.proxy=UnifyWorldProxy:ins()
a.progress_timer=nil
a:addNoter()
a:initLayout()
a:initProgressTimer()
a:refreshUI()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_unifyworld_citymap_cell")
a:addChild(a.panel)
a.init_panel_pos=ccp(a.panel:getPosition())
a.panel:setPositionY(a.init_panel_pos.y+150)
a._lb_score=a.panel:getUIByName("Label_score")
a._lb_score:setScale(0.7)
a._panel_progress=a.panel:getUIByName("Panel_progress")
a._image_progress=a.panel:getUIByName("Image_progress")
a._image_progress:setScale(0.7)
a._image_progress:loadTexture(string.format("%sunifyworld/unifyworld_dark%s.png",g.resPathConst.UiSource,1))
end
function refreshUI(a,b)
if not a.data then
return
end
a.db_config=g.mainData.unifyWorldData:getDbConfigData()
a._lb_score:setText(a.db_config.safe_score[1][2])
a:addTimer()
end
_B(_M,"addTimer",3804)
function onTimer(a)
local b=g.timeManager:getServerTime()
local c=a.db_config.safe_score[1][1]
local d=b-a.data.occupy_time
local e=d%c
local f=e/c*100
a.progress_timer:setPercentage(f)
end
_B(_M,"removeTimer",2579,"addNoter",2,"removeNoter",2,"createTabEvent",533,"createTabSound",533)
function initProgressTimer(a)
if a.progress_timer then
return
end
local b=string.format("%sunifyworld/unifyworld_light%s.png",g.resPathConst.UiSource,1)
a.progress_timer=CCProgressTimer:create(CCSprite:create(b))
a.progress_timer:setScale(0.7)
a.progress_timer:setType(kCCProgressTimerTypeRadial)
a.progress_timer:setMidpoint(ccp(0.5,0.5))
a.progress_timer:setBarChangeRate(ccp(1,0))
a.progress_timer:setPercentage(0)
a._panel_progress:addNode(a.progress_timer)
end
_B(_M,"createInstance",198,"dispose",3164) end)
_R("game/modules/unifyWorld/panel/UnifyWorldAllbrowsingBuyRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
ListItem=_RM"activity.actTreasureBowl.TreasureBowlRewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2416)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_Unifyworld_guwu_reportcell")
a:addChild(a._panel)
a._label_time=a._panel:getUIByName("Label_time")
a._label_des=a._panel:getUIByName("Label_des")
end
function setData(a,b,c)
if not b then
return
end
a.data=b
local d=g.timeUtil:getDateByTime(a.data.time)
a._label_time:setText(string.format("%04d-%02d-%02d %02d:%02d:%02d",d.year,d.month,d.day,d.hour,d.min,d.sec))
local e=g.mainData.unifyWorldData:getDbConfigData().national_id
local f="2021-11-18"
local h=string.format("%s.s%s",a.data.uname,a.data.server_id%10000)
local i=e[tonumber(a.data.country_id)][2]
if a.data._type=="attack"then
local j=a.proxy:getBuffAddToPercent(a.data.my,a.data._type,a.data.time).."%"
a._label_des:setText(string.format(lang("translate_3056"),h,i,j))
end
if a.data._type=="attack_self"then
local k=a.proxy:getBuffAddToPercent(a.data.my,a.data._type,a.data.time,a.data.pid,a.data.server_id).."%"
a._label_des:setText(string.format(lang("translate_3057"),h,h,k))
end
end
_B(_M,"dispose",2941) end)
_R("game/modules/unifyWorld/panel/UnifyWorldAllbrowsingBuyRecordPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
UnifyWorldAllbrowsingBuyRecordCell=_RM"unifyWorld.panel.UnifyWorldAllbrowsingBuyRecordCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a._list_adapter=nil
a.data=c
a.proxy=UnifyWorldProxy:ins()
a:loadEffect()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Unifyworld_guwu_report")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.panel:getUIByName("ListView_show")
a._btn_enery_report=a.panel:getUIByName("Button_enery_report")
a._btn_mypreport=a.panel:getUIByName("Button_mypreport")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_mypreport,a._btn_enery_report}
local c={}
c[a._btn_mypreport]=function()a:getMyPreport()end
c[a._btn_enery_report]=function()a:getEneryReport()end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a:getMyPreport()
end
function getMyPreport(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldAllbrowsingBuyRecordCell,120,5)
a._list_adapter:jumpToPercent(0)
local b={}
for c,d in ipairs(a.data.my)do
b[c]={}
for e,f in pairs(d)do
b[c][e]=f
end
end
table.sort(b,function(a,b)
return a.time>b.time
end)
a._list_adapter:resetData(b)
end
function getEneryReport(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldAllbrowsingBuyRecordCell,120,5)
a._list_adapter:jumpToPercent(0)
local b={}
for c,d in ipairs(a.data.other)do
b[c]={}
for e,f in pairs(d)do
b[c][e]=f
end
end
table.sort(b,function(a,b)
return a.time>b.time
end)
a._list_adapter:resetData(b)
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function getName(a)return g.panelNameConst.unifyWorldAllbrowsingBuyRecordPanel end
_B(_M,"loadEffect",2,"unloadEffect",2,"dispose",3588) end)
_R("game/modules/unifyWorld/panel/UnifyWorldAllbrowsingCell",function(...) module(...,_SU"BaseUI",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
_B(_M,"ctor",2201)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_unifyworld_guwu_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._Label_buffnum1=a._panel:getUIByName("Label_buffnum1")
a._Label_buffnum2=a._panel:getUIByName("Label_buffnum2")
a._Label_num=a._panel:getUIByName("Label_num")
a._Label_num_now=a._panel:getUIByName("Label_num_now")
a._Label_num_enemy=a._panel:getUIByName("Label_num_enemy")
a._Label_guwu_buy=a._panel:getUIByName("Label_guwuBuy")
a._Label_gold_num=a._panel:getUIByName("Label_gold_num")
a._Button_spirit=a._panel:getUIByName("Button_spirit")
local b=g.mainData.unifyWorldData:getDbConfigData()
a._Label_gold_num:setText(b.gift_value[1])
a:refreshUI()
end
_B(_M,"refreshUI",2732)
function setDes(a)
local b=g.mainData.unifyWorldData:getDbConfigData()
a._Label_num:setText(string.format(lang("translate_3058"),b.giftid1[1][1]/100 .."%"))
a._Label_num_now:setText(string.format(lang("translate_3058"),a.proxy:getFirstAllBuffAddToPercent().."%"))
a._Label_num_enemy:setText(string.format(lang("translate_3059"),b.giftid1[1][2]/100 .."%"))
end
function setBuyTimes(a)
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=a.proxy:getBuyNumTab()["1"]
local d=b.buy_giftid1_num
a._Label_guwu_buy:setText(string.format(lang("translate_2972"),c,d))
end
_B(_M,"addNoter",3484,"removeNoter",2836,"setData",1614)
function purchaseCallF(a)
if not a.proxy:duringActive()then
g.alertSuspend:showAlert(lang("translate_2973"))
return
end
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=a.proxy:getBuyNumTab()["1"]
local d=b.buy_giftid1_num
if c>=d then
g.alertSuspend:showAlert(lang("translate_2974"))
return
end
local e=b.gift_value[1]
local f={
sureCb=function()
a.proxy:buyBuff(1,e)
end,
tip1=string.format(lang("translate_3060"),e),
spendNum=e,
}
g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,f)
end
_B(_M,"createTabEvent",2642,"createTabSound",1973,"createInstance",239,"dispose",994) end)
_R("game/modules/unifyWorld/panel/UnifyWorldAllbrowsingCell2",function(...) module(...,_SU"BaseUI",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
_B(_M,"ctor",2201)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_unifyworld_score_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._Label_buffnum1=a._panel:getUIByName("Label_buffnum1")
a._Label_buffnum2=a._panel:getUIByName("Label_buffnum2")
a._Label_num=a._panel:getUIByName("Label_num")
a._Label_num_now=a._panel:getUIByName("Label_num_now")
a._Label_num_enemy=a._panel:getUIByName("Label_num_enemy")
a._Label_guwu_buy=a._panel:getUIByName("Label_guwuBuy")
a._Label_gold_num=a._panel:getUIByName("Label_gold_num")
a._Button_spirit=a._panel:getUIByName("Button_spirit")
local b=g.mainData.unifyWorldData:getDbConfigData()
a._Label_gold_num:setText(b.gift_value[2])
a:refreshUI()
end
_B(_M,"refreshUI",2732)
function setDes(a)
local b=g.mainData.unifyWorldData:getDbConfigData()
a._Label_num:setText(string.format(lang("translate_3058"),b.giftid2[1][1]/100 .."%"))
a._Label_num_now:setText(string.format(lang("translate_3058"),a.proxy:getSecondAllBuffAddToPercent().."%"))
a._Label_num_enemy:setText(string.format(lang("translate_3059"),b.giftid2[1][2]/100 .."%"))
end
function setBuyTimes(a)
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=a.proxy:getBuyNumTab()["2"]
local d=b.buy_giftid2_num
a._Label_guwu_buy:setText(string.format(lang("translate_2972"),c,d))
end
_B(_M,"addNoter",3484,"removeNoter",2836,"setData",1614)
function purchaseCallF(a)
if not a.proxy:duringActive()then
g.alertSuspend:showAlert(lang("translate_2973"))
return
end
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=a.proxy:getBuyNumTab()["2"]
local d=b.buy_giftid2_num
if c>=d then
g.alertSuspend:showAlert(lang("translate_2974"))
return
end
local e=b.gift_value[2]
local f={
sureCb=function()
a.proxy:buyBuff(2,e)
end,
tip1=string.format(lang("translate_3060"),e),
spendNum=e,
}
g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,f)
end
_B(_M,"createTabEvent",2642,"createTabSound",1973,"createInstance",239,"dispose",994) end)
_R("game/modules/unifyWorld/panel/UnifyWorldAllbrowsingPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
UnifyWorldAllbrowsingCell=_RM"unifyWorld.panel.UnifyWorldAllbrowsingCell"
UnifyWorldAllbrowsingCell2=_RM"unifyWorld.panel.UnifyWorldAllbrowsingCell2"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a)
super.ctor(a)
a._list_adapter=nil
a.proxy=UnifyWorldProxy:ins()
a:loadEffect()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_unifyworld_guwu")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._list_view=a.panel:getUIByName("ListView_guwu")
a._panel_guwu=a.panel:getUIByName("Panel_guwu_effect")
a.unifyWorldAllbrowsingCell2=UnifyWorldAllbrowsingCell2:new()
a._list_view:pushBackCustomItem(a.unifyWorldAllbrowsingCell2)
a.unifyWorldAllbrowsingCell=UnifyWorldAllbrowsingCell:new()
a._list_view:pushBackCustomItem(a.unifyWorldAllbrowsingCell)
a.effect_jizhanqi=g.uiEffectUtil:playArmature("unifyworld_guwubgTX","unifyworld_guwubgTX",ccp(0,0),1,a._panel_guwu)
end
function createTabEvent(a)
local b={}
b["Button_spirit"]=function()
a.proxy:getBuffRecord(function(a)
g.moduleManager.open(g.panelNameConst.unifyWorldAllbrowsingBuyRecordPanel,a)
end)
end
b["Button_back_0"]=function()
a:close()
end
return b
end
_B(_M,"createTabSound",3376)
function getName(a)return g.panelNameConst.unifyWorldAllbrowsingPanel end
_B(_M,"loadEffect",623,"unloadEffect",632,"dispose",2946) end)
_R("game/modules/unifyWorld/panel/UnifyWorldFailedPanel",function(...) module(...,_SU"BasePanel",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
HeroSpineSprite=require("game.sprite.spineSprite.HeroSpineSprite")
function ctor(a,b,c)
super.ctor(a,b,c)
a.data=c
a.proxy=UnifyWorldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
a:_initHeadSpine()
a:setData()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_unifyworld_luobai_tips")
a:addWidget(a.panel)
a._panel_hero_pos=a.panel:getUIByName("Panel_hero_pos")
a._label_defeat_des=a.panel:getUIByName("Label_defeat_des")
end
function _initHeadSpine(a)
a._spineSp=HeroSpineSprite:new(1000003)
a._panel_hero_pos:addChild(a._spineSp)
a._spineSp:playAnimation(g.spineConst.SAD,true)
end
function setData(a,b)
if not a.data then
return
end
local c=g.mainData.unifyWorldData:getMyCityId()or 1
local d=g.mainData.unifyWorldData:getDbCityData()
local e=d[tonumber(c)].city_name
a._label_defeat_des:setText(string.format(lang("translate_3098"),e,a.data.name))
end
function getName(a)return g.panelNameConst.unifyWorldFailedPanel end
_B(_M,"dispose",2949) end)
_R("game/modules/unifyWorld/panel/UnifyWorldFightConfirmPanel",function(...) module(...,_SU"BasePanel",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.data=c
a.confirmCallback=nil
a.proxy=UnifyWorldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Unifyworld_challange")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._Label_des=a.panel:getUIByName("Label_des")
a._Label_consume_num=a.panel:getUIByName("Label_consume_num")
a.checkBox_choose=a.panel:getUIByName("CheckBox_choose")
local function b(a,b)
if b==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
if b==CHECKBOX_STATE_EVENT_SELECTED then
g.mainData.unifyWorldData:setUnifyWorldSkipFightTime(true)
elseif b==CHECKBOX_STATE_EVENT_UNSELECTED then
g.mainData.unifyWorldData:setUnifyWorldSkipFightTime(false)
end
end
a.checkBox_choose:setSelectedState(g.mainData.unifyWorldData.skip_fight_state)
a.checkBox_choose:addEventListenerCheckBox(b)
a.confirmCallback=a.data.confirmCbFun
a._Label_des:setText("")
a._Label_consume_num:setText(a.data.order)
a._Label_des:setVisible(true)
local c=a.proxy:getMyCountryId()
local d=lang("translate_2968")
local e="00ff00"
if a.data.country_id~=c then
d=lang("translate_1892")
e="ff0000"
end
local f=g.richTextUtil:hypertextToTable(string.format(lang("translate_2969"),e,d,a.data.player_name))
local h={["fontSize"]=26,["color"]=ccc3(0xcb,0xcc,0xa5)}
a._label=g.richTextUtil:createRichTextFromTable(f,CCSize(450,100),h)
a._label:setAnchorPoint(CCPoint(0,0.5))
a._Label_des:addChild(a._label)
end
function createTabEvent(a)
local b={}
b["Button_cancel"]=function()
a:close()
end
b["Button_confirm"]=function()
if a.confirmCallback then
a.confirmCallback()
end
a:close()
end
return b
end
_B(_M,"createTabSound",3342)
function getName(a)return g.panelNameConst.unifyWorldFightConfirmPanel end
_B(_M,"dispose",224) end)
_R("game/modules/unifyWorld/panel/UnifyWorldRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
_B(_M,"ctor",2416)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_Unifyworld_ranklist_cell")
a:addChild(a._panel)
a._label_ranknum=a._panel:getUIByName("Label_ranknum")
a._label_player_name=a._panel:getUIByName("Label_player_name")
a._label_cityname=a._panel:getUIByName("Label_cityname")
a._label_skill=a._panel:getUIByName("Label_skill")
a._label_score=a._panel:getUIByName("Label_score")
end
function setData(a,b,c)
if not b then
return
end
a.data=b
local d=b.country_id or 1
local e=g.mainData.unifyWorldData:getDbConfigData()
local f=e.national_id
a._label_ranknum:setText(c)
a._label_player_name:setText(string.format("%s.s%s",b.uname,b.server_id%10000))
a._label_cityname:setText(f[d][2])
a._label_skill:setText(b.kill_num)
a._label_score:setText(b.total_score)
end
_B(_M,"dispose",224) end)
_R("game/modules/unifyWorld/panel/UnifyWorldRankCityCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a)
super.ctor(a)
a.proxy=UnifyWorldProxy:ins()
a.rankIconArray={"public_icon_rank1","public_icon_rank2","public_icon_rank3"}
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_Unifyworld_ranklist_citycell")
a:addChild(a._panel)
a._image_ranking=a._panel:getUIByName("Image_ranking")
a._label_ranknum=a._panel:getUIByName("Label_rank_number")
a._label_name=a._panel:getUIByName("Label_name")
a._label_jifen_num=a._panel:getUIByName("Label_jifen_num")
a._panel_fightnum=a._panel:getUIByName("Panel_fightnum")
a._pl_headicon=a._panel:getUIByName("Panel_headicon")
end
function setData(a,b,c)
if not b then
return
end
a.data=b
local d=tonumber(b.country_id)
local e=g.mainData.unifyWorldData:getDbConfigData()
local f=e.national_id
a._image_ranking:loadTexture(a:getRankIconPath(a.rankIconArray[c]))
a:closeIcon()
local h=string.format("%sunifyworld/unifyworld_%s.png",g.resPathConst.UiSource,f[d][3])
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(h)
a._pl_headicon:addChild(a.icon)
a._label_name:setText(f[d][2])
a._label_jifen_num:setText(b.score)
a.fc_text=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.fc_text:setText(tonumber(b.fight_force))
a._panel_fightnum:addChild(a.fc_text)
end
_B(_M,"getRankIconPath",2044,"closeIcon",2247)
function dispose(a)a:closeIcon()super.dispose(a)end end)
_R("game/modules/unifyWorld/panel/UnifyWorldRankPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
UnifyWorldRankCell=_RM"unifyWorld.panel.UnifyWorldRankCell"
UnifyWorldRankCityCell=_RM"unifyWorld.panel.UnifyWorldRankCityCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.args=c
a.proxy=UnifyWorldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Unifyworld_ranklist")
a:addWidget(a.panel)
a._list_view=a.panel:getUIByName("ListView_enemy")
a._btn_city=a.panel:getUIByName("Button_cityrank")
a._btn_my=a.panel:getUIByName("Button_myrank")
a._label_myrank_num=a.panel:getUIByName("Label_myrank_num")
a._label_scoreNum=a.panel:getUIByName("Label_scoreNum")
a._image_bg_person=a.panel:getUIByName("Image_bg_person")
a._image_bg_group=a.panel:getUIByName("Image_bg_group")
a._image_bg_person:setVisible(false)
a._image_bg_group:setVisible(false)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_city,a._btn_my}
local c={}
c[a._btn_city]=function()a:getCityRank()end
c[a._btn_my]=function()a:getMyRank()end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[2])
a.tabButtons:setAllDefaultSound()
a:getMyRank()
end
function getMyRank(a)
a._image_bg_person:setVisible(true)
a._image_bg_group:setVisible(false)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldRankCell,60,5)
a._list_adapter:jumpToPercent(0)
a.proxy:getMyRank(function(b)
a._list_adapter:resetData(b)
local c=b
local d=g.mainData.userdata.pid
local e=g.mainData.userdata.server_id
local f=nil
local h=nil
for i,j in ipairs(c)do
if j.pid==d and j.server_id==e then
f=i
h=j.total_score
break
end
end
a._label_myrank_num:setText(f and f or lang("armRecuit_9"))
a._label_scoreNum:setText(h and h or a.proxy:getMyScore())
end)
end
function getCityRank(a)
a._image_bg_person:setVisible(false)
a._image_bg_group:setVisible(true)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldRankCityCell,140,5)
a._list_adapter:jumpToPercent(0)
a.proxy:getCityRank(function(b)
a._list_adapter:resetData(b)
end,a.args)
end
function getName(a)return g.panelNameConst.unifyWorldRankPanel end
_B(_M,"dispose",2945) end)
_R("game/modules/unifyWorld/panel/UnifyWorldRecordCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
HeadIcon=_RU"headIcon.headIcon"
BaseMonsterIcon=_RS"monsterIcon.BaseMonsterIcon"
_B(_M,"ctor",2416)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_Unifyworld_scoreReport_item")
a:addChild(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._label_success_name=a._panel:getUIByName("Label_success_name")
a._image_channel_left=a._panel:getUIByName("Image_channel_left")
a._label_fail_name=a._panel:getUIByName("Label_fail_name")
a._image_channel_right=a._panel:getUIByName("Image_channel_right")
a._image_playerIcon_left=a._panel:getUIByName("Image_playerIcon_left")
a._image_playerIcon_right=a._panel:getUIByName("Image_playerIcon_right")
end
function setData(a,b,c)
if not b then
return
end
a.data=b
if a.data.result==1 then
a:setSuccessStation(a.data.atk)
a:setFailStation(a.data.def)
else
a:setSuccessStation(a.data.def)
a:setFailStation(a.data.atk)
end
end
function setSuccessStation(a,b)
a._image_channel_left:setVisible(false)
if(not b)or g.util:getTblLen(b)==0 then
local c=a.proxy:getInfo().country_id
local d=g.mainData.unifyWorldData:getDbConfigData()
local e=d.national_id
local f=e[c][3]
a._label_success_name:setText(string.format("%s.s%s",g.mainData.userdata.uname,g.mainData.userdata.server_id%10000))
a._image_channel_left:setVisible(true)
a._image_channel_left:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",f))
elseif b.npc_id==0 then
local h=g.mainData.unifyWorldData:getDbConfigData()
local i=h.national_id
local j=i[b.country_id][3]
a._label_success_name:setText(string.format("%s.s%s",b.name,b.server_id%10000))
a._image_channel_left:setVisible(true)
a._image_channel_left:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",j))
else
local k=g.mainData.unifyWorldData:getDbCityData()
local l=g.databaseManager.teamReader:getRowById(b.npc_id)
local m=""
for n,o in ipairs(k)do
if b.npc_id==o.team then
m=o.team_name
b.htid=l.monsters[5][1]
break
end
end
a._label_success_name:setText(m)
end
a:setIconData(b,a._image_playerIcon_left)
end
function setFailStation(a,b)
a._image_channel_right:setVisible(false)
if(not b)or g.util:getTblLen(b)==0 then
local c=a.proxy:getInfo().country_id
local d=g.mainData.unifyWorldData:getDbConfigData()
local e=d.national_id
local f=e[c][3]
a._label_fail_name:setText(string.format("%s.s%s",g.mainData.userdata.uname,g.mainData.userdata.server_id%10000))
a._image_channel_right:setVisible(true)
a._image_channel_right:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",f))
elseif b.npc_id==0 then
local h=g.mainData.unifyWorldData:getDbConfigData()
local i=h.national_id
local j=i[b.country_id][3]
a._label_fail_name:setText(string.format("%s.s%s",b.name,b.server_id%10000))
a._image_channel_right:setVisible(true)
a._image_channel_right:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",j))
else
local k=g.mainData.unifyWorldData:getDbCityData()
local l=g.databaseManager.teamReader:getRowById(b.npc_id)
local m=""
for n,o in ipairs(k)do
if b.npc_id==o.team then
m=o.team_name
b.htid=l.monsters[5][1]
break
end
end
a._label_fail_name:setText(m)
end
a:setIconData(b,a._image_playerIcon_right)
end
function setIconData(a,b,c)
if b and g.util:getTblLen(b)>0 and b.npc_id~=0 then
local d={
htid=b.htid,
size=80,
}
a:setMonsterImage(d,c)
return
end
local e={
utid=b.utid,
size=80,
quality=b.quality,
fashionId=b.dress_id,
frameId=b.avatar_id or 0,
}
if(not b)or g.util:getTblLen(b)==0 then
e={
utid=g.mainData.userdata.utid,
size=80,
quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),
fashionId=g.mainData.userdata.dress_id,
frameId=g.mainData.userdata.avatar_id or 0,
}
end
a:setHeroImage(e,c)
end
function record(a)g.battleManager:playFightReport({fightReportId=a.data.brid})end
function createTabEvent(a)
local b={}
b["Button_look_over"]=function()a:record()end
return b
end
_B(_M,"createTabSound",1955)
function setHeroImage(a,b,c)
a.heroImage=HeadIcon:new()
local d={
utid=b.utid,
size=b.size,
quality=b.quality,
fashionId=b.dress_id,
frameId=b.avatar_id,
}
a.heroImage:setData(d)
c:addChild(a.heroImage)
end
function setMonsterImage(a,b,c)
a:_removeMonsterImage()
a.monsterImage=BaseMonsterIcon:new()
a.monsterImage:setTid(b.htid,b.size)
a.monsterImage:ignoreContentAdaptWithSize(false)
a.monsterImage:setAnchorPoint(CCPoint(0.5,0.5))
c:addChild(a.monsterImage)
end
function _removeHeroImage(a)
if a.heroImage then
a.heroImage:removeFromParentAndCleanup(true)
a.heroImage=nil
end
end
function _removeMonsterImage(a)
if a.monsterImage then
a.monsterImage:removeFromParentAndCleanup(true)
a.monsterImage=nil
end
end
_B(_M,"createIcon",6302)
function dispose(a)
a:_removeHeroImage()
a:_removeMonsterImage()
super.dispose(a)
end end)
_R("game/modules/unifyWorld/panel/UnifyWorldRecordPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
UnifyWorldRecordCell=_RM"unifyWorld.panel.UnifyWorldRecordCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
_B(_M,"ctor",3181)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Unifyworld_scoreReport")
a:addWidget(a.panel)
a._list_view=a.panel:getUIByName("ListView_show")
a._btn_city=a.panel:getUIByName("Button_city")
a._btn_my=a.panel:getUIByName("Button_myself")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_city,a._btn_my}
local c={}
c[a._btn_city]=function()a:getCountryRecord()end
c[a._btn_my]=function()a:getUserRecord()end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a:getCountryRecord()
end
function getUserRecord(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldRecordCell,140,5)
a._list_adapter:jumpToPercent(0)
a.proxy:getUserRecord(function(b)
a._list_adapter:resetData(b)
end)
end
function getCountryRecord(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldRecordCell,140,5)
a._list_adapter:jumpToPercent(0)
a.proxy:getCountryRecord(function(b)
a._list_adapter:resetData(b)
end)
end
function getName(a)return g.panelNameConst.unifyWorldRecordPanel end
_B(_M,"dispose",2945) end)
_R("game/modules/unifyWorld/panel/UnifyWorldRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
ListItem=_RM"activity.actTreasureBowl.TreasureBowlRewardItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",2416)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_unifyworld_reward_preview_cell")
a:addChild(a._panel)
a._label_ranknum=a._panel:getUIByName("Label_rank")
a._listView_rewards=a._panel:getUIByName("ListView_rewards")
a:initListView()
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView_rewards,ListItem,100,5,1,100,0)
end
function setData(a,b,c)
if not b then
return
end
a.data=b
a._listViewAdapter:resetData(b.group_reward or b.per_score_reward)
if b.rank[1]==b.rank[2]then
a._label_ranknum:setText(string.format(lang("armRecuit_5"),b.rank[2]))
else
a._label_ranknum:setText(string.format(lang("armRecuit_6"),b.rank[1],b.rank[2]))
end
end
_B(_M,"dispose",2941) end)
_R("game/modules/unifyWorld/panel/UnifyWorldRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
UnifyWorldRewardCell=_RM"unifyWorld.panel.UnifyWorldRewardCell"
UnifyWorldRewardWinCell=_RM"unifyWorld.panel.UnifyWorldRewardWinCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a)
super.ctor(a)
a._list_adapter=nil
a.proxy=UnifyWorldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_unifyworld_reward_preview")
a:addWidget(a.panel)
a._list_view=a.panel:getUIByName("ListView_rewards")
a._button_group_reward=a.panel:getUIByName("Button_group_reward")
a._button_per_score=a.panel:getUIByName("Button_per_score")
a._button_per_win=a.panel:getUIByName("Button_per_win")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._button_group_reward,a._button_per_score,a._button_per_win}
local c={}
c[a._button_group_reward]=function()a:getGroupReward()end
c[a._button_per_score]=function()a:getPerReward()end
c[a._button_per_win]=function()a:getWinReward()end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a:getGroupReward()
end
function getPerReward(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldRewardCell,168,5)
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(g.mainData.unifyWorldData:getDbWorlPersonalRewardData())
end
function getGroupReward(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldRewardCell,168,5)
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(g.mainData.unifyWorldData:getDbWorlGroupData())
end
function getWinReward(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldRewardWinCell,111,5)
a._list_adapter:jumpToPercent(0)
a._list_adapter:resetData(g.mainData.unifyWorldData:getDbWorlPersonalRewardData()[1].per_win_reward)
end
function getName(a)return g.panelNameConst.unifyWorldRewardPanel end
_B(_M,"dispose",2945) end)
_R("game/modules/unifyWorld/panel/UnifyWorldRewardWinCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
_B(_M,"ctor",2416)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_unifyworld_reward_preview_fashion")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.profileImg=a.panel:getUIByName("Image_profile")
a.profileLab=a.panel:getUIByName("Label_specialProfile")
a.armaturePnl=a.panel:getUIByName("Panel_armature")
a.nameLab=a.panel:getUIByName("Label_name")
a.infiniteLab=a.panel:getUIByName("Label_isInfinite")
a.equipAttrLab=a.panel:getUIByName("Label_equipAttr")
a.openAttrLab=a.panel:getUIByName("Label_openAttr")
a.restLab=a.panel:getUIByName("Label_rest")
a.restTimeLab=a.panel:getUIByName("Label_restTime")
end
_B(_M,"setData",8360,"getStrByAttrList",6346,"createTabSound",1915,"createEventTable",5420,"dispose",224) end)
_R("game/modules/unifyWorld/panel/UnifyWorldSelectCountryShowPanel",function(...) module(...,_SU"BasePanel",_PS)HeroConst=_RC"HeroConst"UIEffectUtil=require"ui.UIEffectUtil"
function dispose(a)g.assetManager:removeRes"common/nationalwarTX"g.assetManager:removeRes"common/qizhiTX_lian"g.assetManager:removeRes"common/qizhiTX_jin"g.assetManager:removeRes"common/zhenyingzhuanhuanTX_xuanzhong"g.assetManager:removeRes"common/qizhiTX_weiguo_guang"g.assetManager:removeRes"common/qizhiTX_wuguo_guang"super.dispose(a)end
function ctor(a,b,c)super.ctor(a)a._data=c a.countryNameTab={lang"translate_2970",lang"translate_2971"}g.assetManager:loadRes"common/nationalwarTX"g.assetManager:loadRes"common/qizhiTX_lian"g.assetManager:loadRes"common/qizhiTX_jin"g.assetManager:loadRes"common/zhenyingzhuanhuanTX_xuanzhong"g.assetManager:loadRes"common/qizhiTX_weiguo_guang"g.assetManager:loadRes"common/qizhiTX_wuguo_guang"a:setBlackBg()a:initLayout()a:setData()end
_B(_M,"initLayout",6567,"setData",6905,"setPanel",7727)
function getBgNameByCountry(a,b)local c={}c[1]="public_bg_weiguo2.png"c[2]="public_bg_wuguo2.png"return string.format("%s%s%s",g.resPathConst.PublicSource,"bg/",c[b])end
function getEffectNameByCountry(a,b)local c={}c[1]="qizhiTX_lian"c[2]="qizhiTX_jin"return c[b]end
function getGuangNameByCountry(a,b)local c={}c[1]="qizhiTX_weiguo_guang"c[2]="qizhiTX_wuguo_guang"return c[b]end
_B(_M,"removeCountryEffect",2991)
function getName(a)return g.panelNameConst.unifyWorldSelectCountryShowPanel end end)
_R("game/modules/unifyWorld/panel/UnifyWorldSingleCombatCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
HeadIcon=_RU"headIcon.headIcon"
function ctor(a)
super.ctor(a)
a.lb_fight_force=nil
a.proxy=UnifyWorldProxy:ins()
a:addNoter()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_Unifyworld_single_combat_cell")
a:addChild(a._panel)
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._Label_Time_des=a._panel:getUIByName("Label_Time_des")
a._Label_game_num=a._panel:getUIByName("Label_game_num")
a._Label_success_name=a._panel:getUIByName("Label_success_name")
a._Label_fail_name=a._panel:getUIByName("Label_fail_name")
a._Button_look_over=a._panel:getUIByName("Button_look_over")
a._Button_signup_list=a._panel:getUIByName("Button_signup_list")
a._Button_signup=a._panel:getUIByName("Button_signup")
a._Panel_1_win=a._panel:getUIByName("Panel_1_win")
a._Panel_1_fail=a._panel:getUIByName("Panel_1_fail")
a._Panel_success=a._panel:getUIByName("Panel_success")
a._Panel_fail=a._panel:getUIByName("Panel_fail")
a._Image_win_noplayer=a._panel:getUIByName("Image_win_noplayer")
a._Image_fail_noplayer=a._panel:getUIByName("Image_fail_noplayer")
a._image_success=a._panel:getUIByName("Image_success")
a._image_fail_1=a._panel:getUIByName("Image_fail_1")
a._image_success_1=a._panel:getUIByName("Image_success_1")
a._image_fail=a._panel:getUIByName("Image_fail")
a._image_playerIcon_left=a._panel:getUIByName("Image_playerIcon_left")
a._image_playerIcon_right=a._panel:getUIByName("Image_playerIcon_right")
a._Panel_zhanli_left=a._panel:getUIByName("Panel_zhanli_left")
a._Panel_zhanli_right=a._panel:getUIByName("Panel_zhanli_right")
a._Image_channel_left=a._panel:getUIByName("Image_channel_left")
a._Image_channel_right=a._panel:getUIByName("Image_channel_right")
end
function setData(a,b,c)
if not b then
return
end
a.index=c
a.data=b
local d=g.mainData.unifyWorldData:getDbConfigData().national_id
a._Panel_success:setVisible(false)
a._Panel_fail:setVisible(false)
a._Image_win_noplayer:setVisible(false)
a._Image_fail_noplayer:setVisible(false)
a._Label_Time_des:setText(a:getTime())
a:addTimer()
a._Label_game_num:setText(c)
if not a.data.va_info_l or g.util:getTblLen(a.data.va_info_l)<=0 then
a._Image_win_noplayer:setVisible(true)
else
a._Panel_success:setVisible(true)
a:setHeroImage({
utid=b.va_info_l.utid,
size=80,
quality=b.va_info_l.quality,
fashionId=b.va_info_l.dress_id,
frameId=b.va_info_l.avatar_id,
},a._image_playerIcon_left,"left")
a._Label_success_name:setText(b.va_info_l.uname or"")
if a.lb_fight_force_l then
a.lb_fight_force_l:removeFromParentAndCleanup(true)
a.lb_fight_force_l=nil
end
a.lb_fight_force_l=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a._Panel_zhanli_left:addChild(a.lb_fight_force_l)
a.lb_fight_force_l:setText(b.fight_force_l)
a.lb_fight_force_l:setAnchorPoint(ccp(0,0))
local e=d[b.country_id_l][3]
a._Image_channel_left:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",e))
end
if not a.data.va_info_r or g.util:getTblLen(a.data.va_info_r)<=0 then
a._Image_fail_noplayer:setVisible(true)
else
a._Panel_fail:setVisible(true)
a:setHeroImage({
utid=b.va_info_r.utid,
size=80,
quality=b.va_info_r.quality,
fashionId=b.va_info_r.dress_id,
frameId=b.va_info_r.avatar_id,
},a._image_playerIcon_right,"right")
a._Label_fail_name:setText(b.va_info_r.uname or"")
if a.lb_fight_force_r then
a.lb_fight_force_r:removeFromParentAndCleanup(true)
a.lb_fight_force_r=nil
end
a.lb_fight_force_r=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a._Panel_zhanli_right:addChild(a.lb_fight_force_r)
a.lb_fight_force_r:setText(b.fight_force_r)
a.lb_fight_force_r:setAnchorPoint(ccp(0,0))
local f=d[b.country_id_r][3]
a._Image_channel_right:loadTexture(string.format(g.resPathConst.UiSource.."unifyworld/unifyworld_icon_%s_flag.png",f))
end
if a.data.result==1 then
a._image_success:setVisible(true)
a._image_fail_1:setVisible(false)
a._image_success_1:setVisible(false)
a._image_fail:setVisible(true)
else
a._image_success:setVisible(false)
a._image_fail_1:setVisible(true)
a._image_success_1:setVisible(true)
a._image_fail:setVisible(false)
end
a:setBtnState()
end
function setHeroImage(a,b,c,d)
if a["heroImage_"..d]then
a["heroImage_"..d]:removeFromParentAndCleanup(true)
a["heroImage_"..d]=nil
end
a["heroImage_"..d]=HeadIcon:new()
local e={
utid=b.utid,
size=b.size,
quality=b.quality,
fashionId=b.dress_id,
frameId=b.avatar_id,
}
a["heroImage_"..d]:setData(e)
c:addChild(a["heroImage_"..d])
end
function getTime(a)
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=a.proxy:getTimeByDbTime(string.format("%06d",b.first_challenge))
local d=a.proxy:getTimeByDbTime(string.format("%06d",b.second_challenge))
local e=g.timeManager:getServerTime()
if not a.proxy:singleChallengeIsOpen()then
return lang("ui_662")
end
if a.index==1 and e<c then
return g.timeUtil:getDayTimeStringBySecond(c-e,true)
end
if a.index==2 and e<d then
return g.timeUtil:getDayTimeStringBySecond(d-e,true)
end
return lang("finished")
end
_B(_M,"addTimer",3804)
function onTimer(a)a._Label_Time_des:setText(a:getTime())a:setBtnState()end
_B(_M,"removeTimer",2579)
function _removeHeroImage(a)
if a.heroImage_left then
a.heroImage_left:removeFromParentAndCleanup(true)
a.heroImage_left=nil
end
if a.heroImage_right then
a.heroImage_right:removeFromParentAndCleanup(true)
a.heroImage_right=nil
end
end
function lookOver(a)
if g.util:getTblLen(a.data)<=0 then
g.alertSuspend:showAlert(lang("translate_2975"))
return
end
if a.data.brid==""then
g.alertSuspend:showAlert(lang("translate_2975"))
return
end
g.battleManager:playFightReport({fightReportId=a.data.brid})
end
function signUp(a)
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=a.proxy:getTimeByDbTime(string.format("%06d",b.first_challenge))
local d=a.proxy:getTimeByDbTime(string.format("%06d",b.second_challenge))
local e=g.timeManager:getServerTime()
if not a.proxy:singleChallengeIsOpen()then
g.alertSuspend:showAlert(lang("translate_2976"))
return
end
if a.index==1 and e>=c then
g.alertSuspend:showAlert(lang("translate_2977"))
return
end
if a.index==2 and e>=d then
g.alertSuspend:showAlert(lang("translate_2977"))
return
end
a.proxy:singleCombatApply(a.index,function(...)
end)
end
function signUpList(a)
g.moduleManager.open(g.panelNameConst.unifyWorldSingleCombatMsgPanel,a.index,true)
end
function createTabEvent(a)
local b={}
b["Button_look_over"]=function()a:lookOver()end
b["Button_signup_list"]=function()a:signUpList()end
b["Button_signup"]=function()a:signUp()end
return b
end
function createTabSound(a)
local b={}
b["Button_look_over"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_look_over"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_look_over"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setBtnState(a)
if not a._Button_signup then
return
end
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=a.proxy:getTimeByDbTime(string.format("%06d",b.first_challenge))
local d=a.proxy:getTimeByDbTime(string.format("%06d",b.second_challenge))
local e=g.timeManager:getServerTime()
if not a.proxy:singleChallengeIsOpen()then
a._Button_signup:setTouchEnabled(false)
g.util:shader(a._Button_signup,1,true)
return
end
if a.index==1 and e>=c then
a._Button_signup:setTouchEnabled(false)
g.util:shader(a._Button_signup,1,true)
return
end
if a.index==2 and e>=d then
a._Button_signup:setTouchEnabled(false)
g.util:shader(a._Button_signup,1,true)
return
end
if a.index~=g.mainData.unifyWorldData.unify_my_round then
a._Button_signup:setTouchEnabled(true)
g.util:shader(a._Button_signup,0,true)
else
a._Button_signup:setTouchEnabled(false)
g.util:shader(a._Button_signup,1,true)
end
end
function addNoter(a)
if not hasNotification(g.unifyWorldConst.UNIFY_WORLD_SINGLE_ROUND,a)then
regNotification(g.unifyWorldConst.UNIFY_WORLD_SINGLE_ROUND,a.setBtnState,a)
end
end
function removeNoter(a)
if hasNotification(g.unifyWorldConst.UNIFY_WORLD_SINGLE_ROUND,a)then
removeNotification(g.unifyWorldConst.UNIFY_WORLD_SINGLE_ROUND,a)
end
end
function dispose(a)
a:removeNoter()
a:_removeHeroImage()
a:removeTimer()
super.dispose(a)
end end)
_R("game/modules/unifyWorld/panel/UnifyWorldSingleCombatMsgCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a)
super.ctor(a)
a.lb_fight_force=nil
a.proxy=UnifyWorldProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_Unifyworld_single_message_cell")
a:addChild(a._panel)
a._Label_game_num=a._panel:getUIByName("Label_game_num")
a._Label_player_name=a._panel:getUIByName("Label_player_name")
a._Label_zhanli=a._panel:getUIByName("Label_zhanli")
a._Label_group=a._panel:getUIByName("Label_group")
end
function setData(a,b,c)
if not b then
return
end
a.index=c
a.data=b
local d=g.mainData.unifyWorldData:getDbConfigData().national_id
local e=d[b.country_id][2]
a._Label_game_num:setText(c)
a._Label_player_name:setText(b.uname)
a._Label_zhanli:setText(b.fight_force)
a._Label_group:setText(e)
end
_B(_M,"dispose",224) end)
_R("game/modules/unifyWorld/panel/UnifyWorldSingleCombatMsgPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
UnifyWorldSingleCombatMsgCell=_RM"unifyWorld.panel.UnifyWorldSingleCombatMsgCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a,b,c)
super.ctor(a)
a.index=c
a.proxy=UnifyWorldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Unifyworld_single_message")
a:addWidget(a.panel)
a._list_view=a.panel:getUIByName("ListView_zhanji")
a._Button_ziji=a.panel:getUIByName("Button_ziji")
a._Button_diren=a.panel:getUIByName("Button_diren")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._Button_ziji,a._Button_diren}
local c={}
c[a._Button_ziji]=function()a:getMsgMy()end
c[a._Button_diren]=function()a:getMsgOther()end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[1])
a.tabButtons:setAllDefaultSound()
a:getMsgMy()
end
function getMsgMy(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldSingleCombatMsgCell,80,5)
a._list_adapter:jumpToPercent(0)
a.proxy:getSingleCombatApplyList(a.index,a.proxy:getMyCountryId(),function(b)
a._list_adapter:resetData(b)
end)
end
function getMsgOther(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldSingleCombatMsgCell,80,5)
a._list_adapter:jumpToPercent(0)
local b=1
if a.proxy:getMyCountryId()==1 then
b=2
end
a.proxy:getSingleCombatApplyList(a.index,b,function(b)
a._list_adapter:resetData(b)
end)
end
function getName(a)return g.panelNameConst.unifyWorldSingleCombatMsgPanel end
_B(_M,"dispose",2945) end)
_R("game/modules/unifyWorld/panel/UnifyWorldSingleCombatPanel",function(...) module(...,_SU"BasePanel",_PS)
TabButtonList=_RU"TabButtonList"
UnifyWorldSingleCombatCell=_RM"unifyWorld.panel.UnifyWorldSingleCombatCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
_B(_M,"ctor",3181)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Unifyworld_single_combat")
a:addWidget(a.panel)
a._list_view=a.panel:getUIByName("ListView_show")
a:getSingleCombatList()
end
function getSingleCombatList(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,UnifyWorldSingleCombatCell,190,5)
a._list_adapter:jumpToPercent(0)
a.proxy:getSingleCombatList(function(b)
g.mainData.unifyWorldData.unify_my_round=b.myRound
local c={
[1]=b.soloInfo["1"]or{},
[2]=b.soloInfo["2"]or{},
}
a._list_adapter:resetData(c)
end)
end
function getName(a)return g.panelNameConst.unifyWorldSingleCombatPanel end
_B(_M,"dispose",2945) end)
_R("game/modules/unifyWorld/panel/UnifyWorldUsePanel",function(...) module(...,_SU"BasePanel",_PS)
PageNavigator=_RU"PageNavigatorUI"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
function ctor(a,b,c)
super.ctor(a,b,c)
a.currentnum=nil
a.data=c
a.proxy=UnifyWorldProxy:ins()
a:initLayout()
a:setUseType()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Unifyworld_Itemuse")
a:addWidget(a.panel)
a.panel_liangcaobuchong=a.panel:getUIByName("Panel_liangcaobuchong")
a.panel_binglibuchong=a.panel:getUIByName("Panel_binglibuchong")
a.panel_liangcaobuchong:setVisible(false)
a.panel_binglibuchong:setVisible(false)
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_have=a.panel:getUIByName("Label_ownNum")
a.lb_coin_yuanbao_num=a.panel:getUIByName("Label_coin_yuanbao_num")
a.lb_coin_des=a.panel:getUIByName("Label_coin_des")
a.lb_nums=a.panel:getUIByName("Label_num")
a.lb_coin_cishu=a.panel:getUIByName("Label_coin_cishu")
a.lb_bingli_des=a.panel:getUIByName("Label_bingli_des")
a.lb_coin_liangcao_num=a.panel:getUIByName("Label_coin_liangcao_num")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setUseType(a)
if a.data.use_type==g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_liangcao_use then
a:setUseLiangcao()
elseif a.data.use_type==g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_junling_use then
a:setUseJunling()
elseif a.data.use_type==g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_add_bingli then
a:setAddBingli()
end
end
function setUseLiangcao(a)
a.panel_liangcaobuchong:setVisible(true)
a.img_icon:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"unifyworld/unifyworld_icon_liangcao"))
a.lb_name:setText(lang("translate_1239"))
a.lb_have:setText(a.proxy:getGrainData().grain)
a.lb_coin_des:setText(string.format(lang("translate_2978"),g.mainData.userdata.gold))
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=b.gold_num_price[1][4]
a.grain_buy_left_times=a.proxy:getGrainBuyLeftTimes()*c
a:removePageNavigator()
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),a.lb_nums,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
a._pageNavigator:regPageInfo(a.grain_buy_left_times,1*c)
local d=function(b)
a:setChallengeLiangCaoNum(b)
end
a._pageNavigator:addPageChangeCb(d)
a._pageNavigator:setCurrentPage(1*c,true)
end
function setUseJunling(a)
a.panel_liangcaobuchong:setVisible(true)
a.img_icon:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"unifyworld/unifyworld_icon_junling"))
a.lb_name:setText(lang("translate_2979"))
a.lb_have:setText(a.proxy:getOrderData().order)
a.lb_coin_des:setText(string.format(lang("translate_2978"),g.mainData.userdata.gold))
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=b.gold_num_price[2][4]
a.order_buy_left_times=a.proxy:getOrderBuyLeftTimes()*c
a:removePageNavigator()
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),a.lb_nums,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
a._pageNavigator:regPageInfo(a.order_buy_left_times,1*c)
local d=function(b)
a:setChallengeJunLingNum(b)
end
a._pageNavigator:addPageChangeCb(d)
a._pageNavigator:setCurrentPage(1*c,true)
end
function setAddBingli(a)
a.panel_binglibuchong:setVisible(true)
a.img_icon:loadTexture(string.format("%s%s.png",g.resPathConst.UiSource,"unifyworld/unifyworld_icon_bingli"))
a.lb_name:setText(lang("translate_2980"))
a.lb_have:setText(a.proxy:getMyPowerInfo().power)
a.lb_bingli_des:setText(string.format(lang("translate_2981"),a.proxy:getGrainData().grain))
a.max_bingli_num=a.proxy:getMaxAddBingLiNum()
a:removePageNavigator()
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),a.lb_nums,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
a._pageNavigator:regPageInfo(a.max_bingli_num,1)
local b=function(b)
a:setChallengeBingLiNum(b)
end
a._pageNavigator:addPageChangeCb(b)
a._pageNavigator:setCurrentPage(1,true)
end
function setChallengeLiangCaoNum(a,b)
local c=g.mainData.unifyWorldData:getDbConfigData()
local d=a.proxy:getPeriod()
local e=c.gold_num_price[1][1]
if d.period~=g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then
e=c.gold_num_price[1][2]-a.proxy:getInfo().buy_unify_food_accum
end
local f=c.gold_num_price[1][3]
local h=c.gold_num_price[1][4]
a.currentnum=b/h
a.lb_coin_yuanbao_num:setText(a.currentnum*f)
a.lb_coin_cishu:setText(a.currentnum*h)
end
function setChallengeJunLingNum(a,b)
local c=g.mainData.unifyWorldData:getDbConfigData()
local d=a.proxy:getPeriod()
local e=c.gold_num_price[2][1]
if d.period~=g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then
e=c.gold_num_price[2][2]-a.proxy:getInfo().buy_unify_decree_accum
end
local f=c.gold_num_price[2][3]
local h=c.gold_num_price[2][4]
a.currentnum=b/h
a.lb_coin_yuanbao_num:setText(a.currentnum*f)
a.lb_coin_cishu:setText(a.currentnum*h)
end
function setChallengeBingLiNum(a,b)
a.currentnum=b
a.lb_coin_liangcao_num:setText(a.proxy:getBingLiAddNeedGrainNums(a.currentnum))
end
function addBingLi(a)
local b=a.proxy:getGrainData().grain
local c=a.proxy:getBingLiAddNeedGrainNums(a.currentnum)
if b<c then
g.alertManager:showAlert(lang("translate_2982"),function(...)
a:close()
g.moduleManager.open(g.panelNameConst.unifyWorldUsePanel,{
use_type=g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_liangcao_use})
end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),false)
return
end
a:addBingLiByLiangCao()
end
function addBingLiByLiangCao(a)
if not a.proxy:duringActive()then
g.alertSuspend:showAlert(lang("translate_2973"))
return
end
a.proxy:addPower(a.currentnum,function(...)
g.alertSuspend:showAlert(lang("translate_2984"))
a:setUseType()
a:close()
end)
end
function useLiangcao(a)
if a.grain_buy_left_times<=0 then
g.alertSuspend:showAlert(lang("translate_2985"))
return
end
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=b.gold_num_price[1][3]
local d=b.gold_num_price[1][4]*a.currentnum
local e=a.currentnum*c
local f={
sureCb=function()
a:buyGrain()
end,
tip1=string.format(lang("translate_2986"),e,d),
spendNum=e,
}
g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,f)
end
function buyGrain(a)
if not a.proxy:duringActive()then
g.alertSuspend:showAlert(lang("translate_2973"))
return
end
a.proxy:buyFood(a.currentnum,function(...)
g.alertSuspend:showAlert(lang("translate_2987"))
a:setUseType()
a:close()
end)
end
function useJunling(a)
if a.order_buy_left_times<=0 then
g.alertSuspend:showAlert(lang("translate_2985"))
return
end
local b=g.mainData.unifyWorldData:getDbConfigData()
local c=b.gold_num_price[2][3]
local d=b.gold_num_price[2][4]*a.currentnum
local e=a.currentnum*c
local f={
sureCb=function()
a:buyOrder()
end,
tip1=string.format(lang("translate_2988"),e,d),
spendNum=e,
}
g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,f)
end
function buyOrder(a)
if not a.proxy:duringActive()then
g.alertSuspend:showAlert(lang("translate_2973"))
return
end
a.proxy:buyOrder(a.currentnum,function(...)
g.alertSuspend:showAlert(lang("translate_2989"))
a:setUseType()
a:close()
end)
end
function useRes(a)
if a.data.use_type==g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_liangcao_use then
a:useLiangcao()
elseif a.data.use_type==g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_junling_use then
a:useJunling()
end
end
function setMax(a)
if a.data.use_type==g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_liangcao_use then
a._pageNavigator:setCurrentPage(a.grain_buy_left_times,true)
elseif a.data.use_type==g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_junling_use then
a._pageNavigator:setCurrentPage(a.order_buy_left_times,true)
elseif a.data.use_type==g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_add_bingli then
a._pageNavigator:setCurrentPage(a.max_bingli_num,true)
end
end
function setMin(a)a._pageNavigator:setCurrentPage(1,true)end
function createTabEvent(a)
local b={}
b["Button_use_liangcao"]=function()a:useRes()end
b["Button_use_bingli"]=function()a:addBingLi()end
b["Button_add50"]=function(...)a:setMax()end
b["Button_reduce50"]=function(...)a:setMin()end
return b
end
function createTabSound(a)
local b={}
b["Button_use_liangcao"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_use_bingli"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add50"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_reduce50"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
return b
end
function setItemInfo(a,b)
a:addItemIcon(b)
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_have:setText(b.num)
a._pageNavigator:regPageInfo(b.num<=USEMAX and b.num or USEMAX,1)
end
function addItemIcon(a,b)
if a.itemIcon==nil then
a.itemIcon=BaseItemIcon:new()
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.img_icon:addChild(a.itemIcon)
else
a.img_icon:removeChild(a.itemIcon)
a.itemIcon=nil
a:addItemIcon(b)
end
end
_B(_M,"useItem",2)
function removePageNavigator(a)
if a._pageNavigator then
a._pageNavigator:dispose()
a._pageNavigator=nil
end
end
function dispose(a)
a.proxy=nil
a:removePageNavigator()
super.dispose(a)
end
function getName(a)return g.panelNameConst.unifyWorldUsePanel end end)
_R("game/modules/unifyWorld/ui/UnifyWorldPowerTips",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",1891)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Unifyworld_bingli_tips")
a:addChild(a.panel)
a.panel:setPosition(ccp(0,200))
a.label_bingli_name=a.panel:getUIByName("Label_bingli_name")
a.label_bingli_des=a.panel:getUIByName("Label_bingli_des")
g.util.addLabelStroke(a.label_bingli_name,ccc3(0x2b,0x18,0x10))
g.util.addLabelStroke(a.label_bingli_des,ccc3(0x2b,0x18,0x10))
end
function setData(a,b)
local c=""
for d,e in ipairs(b[1])do
if d<#(b[1])then
c=c..e.."\n"
else
c=c..e
end
end
a.label_bingli_des:setText(c)
end
_B(_M,"setPosition",937,"setMenuOutSideClose",7458,"clearMenuRootLayout",1580,"clickOutSideHandler",1580,"createInstance",199) end)
_R("game/modules/unifyWorld/ui/UnifyWorldResourcesCell",function(...) module(...,_SU"BaseUI",_PS)
UnifyWorldProxy=_RM"unifyWorld.UnifyWorldProxy"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
function ctor(a,b)
super.ctor(a)
a.proxy=UnifyWorldProxy:ins()
a.db_config=g.mainData.unifyWorldData:getDbConfigData()
a:_initLayout()
a:addGrainTimer()
a:addOrderTimer()
a:addNoter()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_unifyworld_res_cell")
a:addChild(a.panel)
a.Label_source1=a.panel:getUIByName("Label_source1")
a.Label_source2=a.panel:getUIByName("Label_source2")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setGrain(a)
local b=a.proxy:getGrainData().grain
local c=a.db_config.grain
a.Label_source1:setText(string.format("%s/%s",b,c))
end
function setOrder(a)
local b=a.proxy:getOrderData().order
local c=a.db_config.order
a.Label_source2:setText(string.format("%s/%s",b,c))
end
function addGrainTimer(a)
a:removeGrainTimer()
a.grain_info=a.proxy:getGrainData()
a:setGrain()
a.timer_grain=g.timerManager:addTimer(1,function()
if a.onGrainTimer then
a:onGrainTimer()
end
end,nil,0)
end
function onGrainTimer(a)a:setGrain()end
function removeGrainTimer(a)
if a.timer_grain then
g.timerManager:removeTimer(a.timer_grain)
a.timer_grain=nil
end
end
function addOrderTimer(a)
a:removeOrderTimer()
a.order_info=a.proxy:getOrderData()
a:setOrder()
a.timer_order=g.timerManager:addTimer(1,function()
if a.onOrderTimer then
a:onOrderTimer()
end
end,nil,0)
end
function onOrderTimer(a)a:setOrder()end
function removeOrderTimer(a)
if a.timer_order then
g.timerManager:removeTimer(a.timer_order)
a.timer_order=nil
end
end
function createTabSound(a)
local b={}
b["Button_add1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createTabEvent(a)
local b={}
b["Button_add1"]=function(...)
g.moduleManager.open(g.panelNameConst.unifyWorldUsePanel,{
use_type=g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_liangcao_use})
end
b["Button_add2"]=function(...)
g.moduleManager.open(g.panelNameConst.unifyWorldUsePanel,{
use_type=g.unifyWorldConst.UNIFY_WORLD_ITEM_USE.unify_world_junling_use})
end
return b
end
_B(_M,"createInstance",199)
function addNoter(a)
if not hasNotification(g.unifyWorldConst.UNIFY_WORLD_GRAIN_CHANGE,a)then
regNotification(g.unifyWorldConst.UNIFY_WORLD_GRAIN_CHANGE,a.setGrain,a)
end
if not hasNotification(g.unifyWorldConst.UNIFY_WORLD_ORDER_CHANGE,a)then
regNotification(g.unifyWorldConst.UNIFY_WORLD_ORDER_CHANGE,a.setOrder,a)
end
end
function removeNoter(a)
if hasNotification(g.unifyWorldConst.UNIFY_WORLD_GRAIN_CHANGE,a)then
removeNotification(g.unifyWorldConst.UNIFY_WORLD_GRAIN_CHANGE,a)
end
if hasNotification(g.unifyWorldConst.UNIFY_WORLD_ORDER_CHANGE,a)then
removeNotification(g.unifyWorldConst.UNIFY_WORLD_ORDER_CHANGE,a)
end
end
function dispose(a)
a:removeNoter()
a:removeGrainTimer()
a:removeOrderTimer()
a.proxy=nil
a.data=nil
a.panel=nil
super.dispose(a)
end end)
