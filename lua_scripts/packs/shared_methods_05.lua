local S=require("packs.init").S
S[3001]=function(a,b,c)a:clearData()a._index=c a._item=b a:updateCell()end
S[3002]=function(a,b,c)c=c or false local d="_ui_point"..b a[d]:setVisible(c)end
S[3003]=function(a,b,c)g.moduleManager.open(g.sceneNameConst.arenaScene,nil,true,nil,c)end
S[3004]=function(a,b,c)
sendNotification(g.noteConst.REFINERY_SHOW,{type=DecomposeConst.BUTTON_COMPOSE_TREASURE,tid=b})
end
S[3005]=function(a,b,c)super.ctor(a)a.proxy=FirstRideProxy:ins()a:dataReady()end
S[3006]=function(a,b,c)super.ctor(a)a.proxy=TmArenaProxy:ins()a:dataReady()end
S[3007]=function(a,b,c)super.setData(a,b,c)a._data=b a:updateCell()end
S[3008]=function(a,b,c)super.setData(a,b,c)a._data=b a:updateLayout()end
S[3009]=function(a,b,c)local d=BaseCountryIcon:new()b:addChild(d)d:setIdOf3Icon(c)end
S[3010]=function(a,b,c)
local d=a:getChapterInfoById(b)
if d then
return d:checkCanGetStronghBox(c)
end
end
S[3011]=function(a,b,c)
local d=a:getChapterInfoById(b)
if d then
return d:checkStronghIsFinished(c)
end
end
S[3012]=function(a,b,c)
local d=a:getChapterInfoById(b)
if d then
return d:getStronghBoxIsGot(c)
end
end
S[3013]=function(a,b,c)
local d=a:getChapterInfoById(b)
if d then
return d:getStronghStarNumById(c)
end
end
S[3014]=function(a,b,c,d)a.mapCoorDto=b a.objectIds=c or{}a.citybuildID=d end
S[3015]=function(a,b,c,d,e)a:onGetPageInfo(b)a:moveToPage(c,d,e)end
S[3016]=function(a,b,c,d,e,f)a:_onChangeTierRoute(b,c,d,e,f)end
S[3017]=function(a,b,...)super.ctor(a,b)a._linkId=b.data a:_initLayout()end
S[3018]=function(a,b,...)super.ctor(a,b)a.data=b.data a:_initLayout()end
S[3019]=function(a,b,...)super.ctor(a,b,...)a._dataIsChange=false a._stopNoter=false end
S[3020]=function(a,b,...)super.ctor(a,b,...)a.cell_num=b a:createAttrsUI()end
S[3021]=function(a)
SLOT_NUM=g.mainData.userdata.currentConfig["yanwu_num"]
a:regNote()
g.assetManager:loadRes("common/zhanhunxiangqianTX")
end
S[3022]=function(a)
a._cur_round_num=0
a:updateUserHeadAndNum()
a:updateTeamInfo()
a:updateHeroSprite()
a:updateStreakLayer()
end
S[3023]=function(a)a._listView1:dispose()a._listView2:dispose()a:removeNoter()super.dispose(a)end
S[3024]=function(a)a._proxy=SoulStoneProxy:ins()a:addNoter()a:_initLayout()super.ctor(a)end
S[3025]=function(a)a._proxy=YanWuProxy:ins()a:addNoter()a:_initLayout()super.ctor(a)end
S[3026]=function(a)a.bts=nil a.panel=nil a.proxy=nil a._isSelect=false a._data=nil end
S[3027]=function(a)a.panel=nil a:removeNote()a.proxy=nil a._isSelect=false a._data=nil end
S[3028]=function(a)a.proxy=DotaProxy:ins()a.mainData={}a.dataLen=0 a._isComplete=false end
S[3029]=function(a)a.proxy=a:getProxy()a:initLayout()a:addNoter()super.ctor(a)end
S[3030]=function(a)
a.rankListItem=WorldChampionRankListItem:new()
a.panel_seat:addChild(a.rankListItem)
a:moveRankListItem(false)
end
S[3031]=function(a)
a.reinforce_exp=0
a.reinforce_level=1
a.progress_level=0
a:_calculateAttr()
a:_setCalculateFlag()
end
S[3032]=function(a)a.rewards={}a.proxy=CampaignProxy:ins()a:initlayout()a:initRedPoint()end
S[3033]=function(a)a.star1:dispose()a.star2:dispose()a:removeNote()super.clear(a)end
S[3034]=function(a)
a:_ensureTargetBuilder()
a:_initMarchPathData()
a:_initMarchTimingData()
a:_rebuildPath()
a:_addRoute()
end
S[3035]=function(a)
a:_removeTimer()
DragManager:ins():removeItem()
a:hide(false)
a._isLongTag=false
end
S[3036]=function(a)a:addNoter()a:initLayout()a:setItem()a:setPage()a:panelReady()end
S[3037]=function(a)a:clearPanel()a:updateShowLayer()a:updateAddLayer()a:updateSelectLayer()a:updateInfo()end
S[3038]=function(a)
a:initCptData()
a:addNoter()
a:addResCache()
a:createSpriteBatchNode()
a:initColorMGraph()
end
S[3039]=function(a)a:initLayout()a:initResouceUI()a:loadRes()a:addNoter()a:panelReady()end
S[3040]=function(a)
a:initUserView()
a:initAccountView()
a:initRewardView()
a:initTabBtns()
a:initRewardTab()
end
S[3041]=function(a)a:initlayout()a:setListView()a:initTimer()a:addNoter()a:refreshUI()end
S[3042]=function(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
super:dispose()
end
S[3043]=function(a)
a:updateGuildName()
a:updateGuildLevel()
a:updateGuildPost()
a:updateGuildQQ()
a:updateGuildIcon()
end
S[3044]=function(a)a:update_name()a:_addGreatSealBg()a:updateRedPoint()a:updateCompose()a:updateQuick()end
S[3045]=function(a)
g.mainData.configData:setConfig("dotaEliteSweepGoldIgnore",a.isIgnoreGold)
a:removeNoter()
super.clear(a)
end
S[3046]=function(a)
g.mainData.configData:setConfig("dotaPurgatorySweepGoldIgnore",a.isIgnoreGold)
a:removeNoter()
super.clear(a)
end
S[3047]=function(a)super.ctor(a)a._proxy=AwakeCopyTeamProxy:ins()a:initLayout()a:addNoter()end
S[3048]=function(a)super.ctor(a)a._proxy=ChessBagEquipProxy:ins()a:_initLayout()a:addNote()end
S[3049]=function(a)super.ctor(a)a._proxy=ContestProxy:ins()a:_initLayout()a:_addNote()end
S[3050]=function(a)super.ctor(a)a._proxy=LegionCrossServerProxy:ins()a:initLayout()a:addNoter()end
S[3051]=function(a)super.ctor(a)a._proxy=LegionProxy:ins()a:initLayout()a:addNoter()end
S[3052]=function(a)super.ctor(a)a._proxy=RanklistProxy:ins()a:initLayout()a:addNoter()end
S[3053]=function(a)super.ctor(a)a._proxy=WorldChampionProxy:ins()a:_initLayout()a:_addNote()end
S[3054]=function(a)
super.ctor(a)
a.isBind=false
regNotification(g.noteConst.NOTE_ACTIVITY_CSV_NEED_UPDATE,a.onFestivalUpData,a)
end
S[3055]=function(a)super.ctor(a)a.proxy=ActKingContendProxy:ins()a:addNoter()a:initLayout()end
S[3056]=function(a)super.ctor(a)a.proxy=ActivityBackProxy:ins()a:initlayout()a:initList()end
S[3057]=function(a)super.ctor(a)a.proxy=SuperMapProxy:ins()a:initLayout()a:addNoter()end
S[3058]=function(a)super.ctor(a)a.proxy=SuperMapProxy:ins()a:initLayout()a:initList()end
S[3059]=function(a)super.ctor(a)a.proxy=SuperMapProxy:ins()a:initlayout()a:initList()end
S[3060]=function(a)super.ctor(a)a.proxy=a:getProxy()a:initLayout()a:addNoter()end
S[3061]=function(a)super.ctor(a)a:addResCache()a.proxy=a:getProxy()a:initLayout()end
S[3062]=function(a)
super.dispose(a)
a._listView_reward:dispose()
a._listViewAdapter:dispose()
a:removeNoter()
end
S[3063]=function(a)
super.initLayout(a)
a.label_des_1:setText(lang("armRed_14"))
a.image_title:loadTexture("jsonUI/publicSource/word/public_word_title_zhenbao.png")
end
S[3064]=function(a)for b,c in ipairs(a.buddy)do if(c==0)then return false end end return true end
S[3065]=function(a)for b,c in pairs(a.entities)do a:returnEntityToPool(c)end a.entities={}end
S[3066]=function(a)for b=1,SLOT_NUM do a:slotRemoveArm(b)a:getSlot(b):showUiPoint(false)end end
S[3067]=function(a)for b=1,SLOT_NUM do a:slotRemoveItem(b)a:getSlot(b):showUiPoint(false)end end
S[3068]=function(a)if a._curState==1 then a:btnDown()elseif a._curState==2 then a:btnUp()end end
S[3069]=function(a)
if a._frontBgSp then
a._frontBgSp:removeAllChildrenWithCleanup(true)
a._frontBgSp=nil
end
super.dispose(a)
end
S[3070]=function(a)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
super.dispose(a)
end
S[3071]=function(a)if a._is_send then return end local b=a.callback a:close()if b then b()end end
S[3072]=function(a)
if a._proxy.isAutoBattle then
a.Image_open:setVisible(true)
else
a.Image_open:setVisible(false)
end
end
S[3073]=function(a)if a._refineRedPoint then a._refineRedPoint:setVisible(a.proxy:checkWashSoulStone(a.item,false))end end
S[3074]=function(a)if a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)a._timerId=-1 end end
S[3075]=function(a)if a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)end a._timerId=-1 end
S[3076]=function(a)
if a._timerId2~=-1 then
g.timerManager:removeTimer(a._timerId2)
a._timerId2=-1
end
end
S[3077]=function(a)
if a.godArmArmatrueView then
a.godArmArmatrueView:removePetView()
a.godArmArmatrueView:dispose()
a.godArmArmatrueView=nil
end
end
S[3078]=function(a)
if a.headImg then
a.headImg:removeFromParentAndCleanup(true)
a.headImg=nil
end
super.dispose(a)
end
S[3079]=function(a)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
super.clearData(a)
end
S[3080]=function(a)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
super.dispose(a)
end
S[3081]=function(a)
if a.panel then
a.panel:removeFromParentAndCleanup(true)
a.panel=nil
end
super.dispose(a)
end
S[3082]=function(a)
if not tolua.isnull(a.iconArmature)then
a.iconArmature:removeFromParentAndCleanup(true)
end
a.iconArmature=nil
end
S[3083]=function(a)local b=CCFadeIn:create(.2)local c=CCArray:create()c:addObject(b)return c end
S[3084]=function(a)
local b=a.Image_chose:isVisible()
if b then
a:cancelSelected()
else
a:setSelected()
end
end
S[3085]=function(a)local b=a.arm:getArmInfo()if(b)then return b:getMasterLevel(5)end return 0 end
S[3086]=function(a)local b=g.mainData.userdata.copper a.label_silver:setText(g.util.convertNumToShortStr(b))end
S[3087]=function(a)
local b=super.createEventTable(a)
b["Button_auto"]=function()a:onButtonColorGoldQuick()end
return b
end
S[3088]=function(a)
local b=super.createEventTable(a)
b["Button_auto"]=function()a:onButtonPurpleGoldQuick()end
return b
end
S[3089]=function(a)
local b=super.createTabEvent(a)
b["Button_check"]=
function()
a:checkHandler()
end
return b
end
S[3090]=function(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_add=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[3091]=function(a)
local b={}
b.Button_check=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Panel_click=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3092]=function(a)local b={}b.Button_refine_one=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_refine_five=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[3093]=function(a)
local b={}
b["Button_union"]=2
b["Button_encourage"]=2
b["Button_down"]=2
return b
end
S[3094]=function(a,b)a.ProgressBar_other:setPercent(b/a.totalTime*100)return g.timeUtil:getTimeString(b)end
S[3095]=function(a,b)
a._isSelect=b
a._btn_click:setBright(not b)
a._btn_click:setTouchEnabled(not b)
end
S[3096]=function(a,b)a._proxy=SuperMapMapProxy:ins()a.mapScene=b.mapScene a._priority=b.priority end
S[3097]=function(a,b)
a.before_item=b.before_item
a.after_item=b.after_item
a._proxy=SoulStoneProxy:ins()
end
S[3098]=function(a,b)a.currentSelectedButton=b a.slot:init_index(b)a:initBg()a:updateRedPoint()end
S[3099]=function(a,b)a.page=b a:setButtonColor(b)a:showUIAdapter(b)a:addResourceUI(b)end
S[3100]=function(a,b)a:createArmature("zhuangbeijinglian_1",a._layer_icon,ccp(0,40),2,b,2)end
S[3101]=function(a,b)super.ctor(a,b)a._callBack=b.callBack a:init(b.index)end
S[3102]=function(a,b)super.ctor(a,b)a.data=b a:initComp()a:startMotions()end
S[3103]=function(a,b)for c,d in ipairs(a.DoBattleQueue)do if b==d.BeginTime then return c end end end
S[3104]=function(a,b)for c,d in ipairs(a.gate_data)do if d.gate_id==b then return d end end end
S[3105]=function(a,b)
for c,d in ipairs(a.growUpData)do
if d==b then
return true
end
end
return false
end
S[3106]=function(a,b)for c,d in pairs(a._itemsData)do if d.BuildId==b then return d end end end
S[3107]=function(a,b)
if a._selectIdex and a._selectIdex==b then return end
a._selectIdex=b
a:freshHeroItem()
end
S[3108]=function(a,b)if a.skinMapNew[tonumber(b)]then a.skinMapNew[tonumber(b)]=nil end end
S[3109]=function(a,b)
if b==MONSTER_1 then
return a:createMonster1()
elseif b==MONSTER_2 then
return a:createMonster2()
end
end
S[3110]=function(a,b)
if b==1 then
return a:getIdsByConditionStr('copy_type = "1" and is_show = "1"')
else
return a._eliteDbReader:getIdsByConditionStr('copy_type = "2" and is_show = "1"')
end
end
S[3111]=function(a,b)
if b==1 then
return g.resPathConst.UiSource.."clanContend/clanContend_shengli.png"
else
return g.resPathConst.UiSource.."clanContend/clanContend_bai.png"
end
end
S[3112]=function(a,b)if type(b)~="table"then return end a.count=tonumber(b["count"])or 0 end
S[3113]=function(a,b)if not a.rpNodes[b]then return false end return a.rpNodes[b]:getState()end
S[3114]=function(a,b)
if not b then
return
end
return a.battleReporteData:getAttackInfoByFightNum(a._city_id,a._round,b)
end
S[3115]=function(a,b)
if not b then
return
end
return a.battleReporteData:getKillDataByUid(a._city_id,a._round,b)
end
S[3116]=function(a,b)if(b)then a._icon:setOpacity(150)else a._icon:setOpacity(255)end end
S[3117]=function(a,b)
local c=a.dbShopItemReader and a.dbShopItemReader[b]
if c==nil and g and g.databaseManager then
c=g.databaseManager.goldShopReader or g.databaseManager.arenaShopReader
end
return c
end
S[3118]=function(a,b)local c=a.rank local d=b.rank if c<d then return true else return false end end
S[3119]=function(a,b)local c=a:getRowById(b)if c then return tonumber(c["choose_city"]or 0)end end
S[3120]=function(a,b)local c=a:getRowById(b)if c then return tonumber(c["clan_battle_convoke"]or 0)end end
S[3121]=function(a,b)local c=b.data a.teamMembers[c.pos].item:playDialog(c.msg)end
S[3122]=function(a,b)local c=b.data.pos a["cell_"..c]:setData(a.heroInfo,c)end
S[3123]=function(a,b)local c=b.data[1]a.mapView:jumpToPercentHorizontal(0)a:initOtherCarts(c)end
S[3124]=function(a,b)
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["exp_id"],b)
return c
end
S[3125]=function(a,b)
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["greatSeal_levelUp_id"],b)
return c
end
S[3126]=function(a,b)local c=g.timeUtil:getTimeString(b)return string.format(lang("translate_4155"),c)end
S[3127]=function(a,b,c)a._ui=b a._ui_point=c a:showUiPoint(false)a._image_des=nil end
S[3128]=function(a,b,c)a.sellMap[b.id]=b a.currentSelectedNum=a.currentSelectedNum+b.num end
S[3129]=function(a,b,c)a.sellMap[b.id]=nil a.currentSelectedNum=a.currentSelectedNum-b.num end
S[3130]=function(a,b,c)a:addRewardByInfo(b[1],b[2],b[3],c)end
S[3131]=function(a,b,c)a["image_fc"..c]:setText(b*g.mainData.heroFormationData:getHeroNum())end
S[3132]=function(a,b,c)super.ctor(a)a:initLayout()a:init()a:regNote()end
S[3133]=function(a,b,c)super.setData(a,b,c)a._data=b a:setCellInfo(b)end
S[3134]=function(a,b,c)super.setData(a,b,c)a._data=b a:updateCell(b)end
S[3135]=function(a,b,c)for d,e in pairs(b)do if e==c then return 1 end end return 0 end
S[3136]=function(a,b,c)if b.ret=="ok"then g.alertSuspend:showAlert(lang"friend_40",0,2)end end
S[3137]=function(a,b,c)if b==1 then return a.equipTitle[c]else return a.equipAttrTitle[c]end end
S[3138]=function(a,b,c)if not a.box_reward_tag then a.box_reward_tag={}end a.box_reward_tag[b]=c end
S[3139]=function(a,b,c)if not a.protection then a.protection={}end a.protection[b]=c end
S[3140]=function(a,b,c)local d=b:getColorGoldAllAttr()local e=(d[c]or 0)return e end
S[3141]=function(a,b,c)local d=b:getTrayGoldAllAttr()local e=(d[c]or 0)return e end
S[3142]=function(a,b,c,d,e,f,g)if f then f()end if true then return nil end end
S[3143]=function(a,b,...)super.ctor(a,b,...)a:_initLayout()a.lihuiTb={}end
S[3144]=function(a,...)super.ctor(a,...)a.day=nil a.cbFun=nil a:initLayout()end
S[3145]=function(a,...)super.ctor(a,...)a:initData()a.touchObj=nil a.tip=nil end
S[3146]=function(a)
a._data=nil
a._is_animation=nil
a:removeNoter()
a:stopAddAttAnction()
super.dispose(a)
end
S[3147]=function(a)a._isSelect=false a._data=nil a.itemIcon=nil a.proxy=nil super.dispose(a)end
S[3148]=function(a)a._lessSec=a._lessSec-1 a._tfd_timer:setText(g.timeUtil:getTimeString(a._lessSec))end
S[3149]=function(a)
a._lst_is_send=nil
a._show_praise=nil
a:clearData()
a:removeNoter()
super.dispose(a)
end
S[3150]=function(a)a._panel=nil a._data=nil a._proxy=nil a:clearData()super.dispose(a)end
S[3151]=function(a)
a._resourcesUI=a.ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo()
end
S[3152]=function(a)a._size=nil a._data=nil a._label=nil a._index=nil super.dispose(a)end
S[3153]=function(a)a._type=nil a._data=nil a._proxy=nil a:removeNoter()super.dispose(a)end
S[3154]=function(a)
a.conuntTime=a.conuntTime-1
a.restTimeLab:setText(g.timeUtil:getTimeStringLongTime(a.conuntTime))
end
S[3155]=function(a)
a.heroInfo=nil
if(a.item)then
a.item:removeFromParentAndCleanup(true)
a.item=nil
end
end
S[3156]=function(a)a.item=a.queue.currentItem.value a:setItem()a.uiAdapter:update(a.item)end
S[3157]=function(a)
a.tabButton:setDefaultSelect(a._switchWidgetTab[1].btn)
a:switchWidgetCallback(1)
a:refreshUI()
end
S[3158]=function(a)a.town=MainTown:new({touchPriority=a:getTouchPriority()})a:addWidget(a.town)end
S[3159]=function(a)
a:_initlayout()
a:_initNavigator()
a:_initListView()
a:_setTagButtons()
a:onBtnCallback(1)
end
S[3160]=function(a)
a:removeEffect()
a:removeNoter()
a:removeRes()
a:removePageView()
super.dispose(a)
end
S[3161]=function(a)
a:removeRes()
a.callback=nil
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
super.clear(a)
end
S[3162]=function(a)
a:removeTime()
a:removeNoter()
a:removeListView()
a:removeRes()
super.dispose(a)
end
S[3163]=function(a)
a:removeTime()
a:removeNoter()
a:removeRes()
a:removeListView()
super.dispose(a)
end
S[3164]=function(a)a:removeTimer()a.proxy=nil a.data=nil a:removeNoter()super.dispose(a)end
S[3165]=function(a)
g.moduleManager.open(g.panelNameConst.armInfoPopPanel,{tid=a.arm["dbItem"]["red_arm_id"]})
end
S[3166]=function(a)
g.moduleManager.open(g.panelNameConst.armInfoPopPanel,{tid=a.arm["dbItem"]["upgrade_arm_id"]})
end
S[3167]=function(a)g.moduleManager.open(g.panelNameConst.awakePopPanel,{tid=a.arm["dbItem"]["red_arm_id"]})end
S[3168]=function(a)
removeNotification(g.noteConst.USER_HEAD_CHANGE,a)
removeNotification(g.noteConst.USER_HEADFRAME_CHANGE,a)
removeNotification(NOTE_USERHEAD,a)
end
S[3169]=function(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_GOLD_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_GOLD_REFRESH,a)
end
S[3170]=function(a)
super._removeNoter(a)
removeNotification(g.shopConst.NOTE_SHOP_TOWER_BUY,a)
removeNotification(g.shopConst.NOTE_SHOP_TOWER_REFRESH,a)
end
S[3171]=function(a)
super.ctor(a)
a._proxy=ActivityHunshixilianActProxy:ins()
a._iconTable={}
a:initCellUI()
end
S[3172]=function(a)
super.ctor(a)
a._proxy=LegionCrossServerProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[3173]=function(a)super.ctor(a)a._proxy=LegionProxy:ins()a:initLayout()a:setOutSideClose(true)end
S[3174]=function(a)super.ctor(a)a._proxy=SuperMapProxy:ins()a.routeDict={}a:_addNoter()end
S[3175]=function(a)
super.ctor(a)
a._proxy=WorldChampionProxy:ins()
a:_initLayout()
a:setOutSideClose(true)
end
S[3176]=function(a)super.ctor(a)a.items={}a.proxy=ActSevenDayProxy:ins()a:initlayout()end
S[3177]=function(a)super.ctor(a)a.items={}a.proxy=ActivityLoginRewardProxy:ins()a.login_num=nil end
S[3178]=function(a)super.ctor(a)a.proxy=ActSevenDayProxy:ins()a.items={}a:initlayout()end
S[3179]=function(a)
super.ctor(a)
a.proxy=NationalWarProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[3180]=function(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[3181]=function(a)
super.ctor(a)
a.proxy=UnifyWorldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[3182]=function(a)super.dispose(a)a.panel=nil a._isSelect1=nil a._isSelect2=nil a._isSelect3=nil end
S[3183]=function(a)
super.initLayout(a)
a._btn_auto=a._panel:getUIByName("Button_auto")
a._btn_auto:setVisible(true)
end
S[3184]=function(a)
super.initLayout(a)
a.buttonAuto=a._panel:getUIByName("Button_auto")
a.buttonAuto:setVisible(true)
end
S[3185]=function(a)super.initPanel(a)a.pageNavigator:regUI(a.reduceBtn,a.addBtn,nil,true,64)end
S[3186]=function(a)for b=1,6 do a[string.format("slot_%s",b)]=a:_creatSlot(b)end end
S[3187]=function(a)
if a._copyDialog then
a._copyDialog:dispose()
a._copyDialog:removeFromParentAndCleanup(true)
a._copyDialog=nil
end
end
S[3188]=function(a)
if a._effect_sprite then
a._effect_sprite:dispose()
a._effect_sprite:removeFromParentAndCleanup(true)
end
a._effect_sprite=nil
end
S[3189]=function(a)if a._heroArmature and a._heroArmature.class_name=="LihuiSprite"then a._heroArmature:dispose()a._heroArmature=nil end end
S[3190]=function(a)
if a._hero_sprite then
a._hero_sprite:dispose()
a._hero_sprite:removeFromParentAndCleanup(true)
end
a._hero_sprite=nil
end
S[3191]=function(a)
if a._lihui_sprite then
a._lihui_sprite:dispose()
a._lihui_sprite:removeFromParentAndCleanup(true)
end
a._lihui_sprite=nil
end
S[3192]=function(a)
if a._signal_hero then
a._signal_hero:dispose()
a._signal_hero:removeFromParentAndCleanup(true)
end
a._signal_hero=nil
end
S[3193]=function(a)
if a._time_compnent then
a._time_compnent:dispose()
a._time_compnent:removeFromParentAndCleanup(true)
a._time_compnent=nil
end
end
S[3194]=function(a)if a._timer then g.timerManager:removeMsTimer(a._timer)a._timer=nil end a._time_last=0 end
S[3195]=function(a)
if a._typerEndTimer==-1 then return end
g.timerManager:removeTimer(a._typerEndTimer)
a._typerEndTimer=-1
end
S[3196]=function(a)
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
end
S[3197]=function(a)if a.effectSprite then a.effectSprite:dispose()a.effectSprite:removeFromParentAndCleanup(true)a.effectSprite=nil end end
S[3198]=function(a)
if a.fightCallback~=nil then a.fightCallback(a.fightCallbackArgs)end
a.fightCallback=nil
a.fightCallbackArgs=nil
end
S[3199]=function(a)
if a.heroArmature then
a.heroArmature:dispose()
a.heroArmature:removeFromParentAndCleanup(true)
a.heroArmature=nil
end
end
S[3200]=function(a)
if a.isAddNoter then return end
a.isAddNoter=true
regNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,a._onClearState,a)
end
S[3201]=function(a)
if a.playerLihui then
a.playerLihui:dispose()
a.playerLihui:removeFromParentAndCleanup(true)
a.playerLihui=nil
end
end
S[3202]=function(a)
if a.score_progress then
a.score_progress:dispose()
a.score_progress:removeFromParentAndCleanup(true)
a.score_progress=nil
end
end
S[3203]=function(a)
if a.timeLabA~=nil then
a.timeLabA:dispose()
a.timeLabA=nil
end
a:removeFromParentAndCleanup(true)
end
S[3204]=function(a)
if a:isUpgradeMaxLv()then return 0 end
return a.dbData.skill_lvUpExp[tonumber(a.curLevel)+1]
end
S[3205]=function(a)
if not a._heroDto or a._heroDto.isEmpty then
return
end
a.Label_power:setText(a._heroDto.power)
end
S[3206]=function(a)
if not a._swordArmature then
a._swordArmature=a:_createSwordArmature()
a._swordPanel:addNode(a._swordArmature)
end
end
S[3207]=function(a)
if not a._time_compnent then
a._time_compnent=FirstRidePeriodTimeCompnent:new()
a._panel_time:addChild(a._time_compnent)
end
end
S[3208]=function(a)
if(a._attrPanel)then
a._attrPanel:removeFromParentAndCleanup(true)
a._attrPanel=nil
end
a:createAttribute()
end
S[3209]=function(a)if(a._spine)then a._spine:dispose()a._spine=nil end super.dispose(a)end
S[3210]=function(a)
if(a.calculateFlag==true)then
a.attrMap={}
a:_calculateBaseAttr()
a.calculateFlag=false
end
end
S[3211]=function(a)
local b=a._dataClass._rankListPreviewData[a._curPage]
a._listView:resetData(b)
a:refreshScore()
end
S[3212]=function(a)
local b=a._listView:getCurrentScrollPercent()
a._listView_bg:jumpToPercent(b)
a._listView_line:jumpToPercent(b)
end
S[3213]=function(a)
local b=a.heroInfo:getDefaultSound()
if(b)then
a.soundId=AudioEngine.playEffectByID(b)
end
end
S[3214]=function(a)
local b=a:_creatIconPlus()
a._ui:addChild(b)
UIEffectUtil:playFadeOutAndFadeIn(b,1.5,1.5)
end
S[3215]=function(a)
local b=a:getMyTeamData()
if not b then
return 0
end
return g.mainData.awakeCopyTeamData:getRewardAddPercent(b)
end
S[3216]=function(a)
local b=g.mainData.userdata.gold
a["Label_ziyuan2"]:setText(g.util.convertNumToShortStr(b))
end
S[3217]=function(a)
local b=g.timeManager:getServerTime()
local c=a.MarchNeedSec-(b-a.MarchStartTime)
return c
end
S[3218]=function(a)
local b=require("game.modules.twinsBattle.TwinsBattleProxy"):ins()
b:checkDataAvialable(
function(...)
b:enterModule()
end
)
end
S[3219]=function(a)
local b=function()
a:setItemsStateByPhase()
end
a.timerId=g.timerManager:addTimer(1,b)
end
S[3220]=function(a)local b=1 for c,d in pairs(a:getGotRewards())do b=b+1 end return b end
S[3221]=function(a)local b={}b.Button_progress=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_frame1=58 b.Image_frame2=58 return b end
S[3222]=function(a)
local b={}
b["Image_iconBg"]=function()
a.proxy:openMapLegionInfo(a.data)
end
return b
end
S[3223]=function(a)
local b={"juntuanzhandouTX_3","juntuanzhandouTX_2","juntuanzhandouTX_1",
"juntuanzhanTX_headfire","zhanhunjiesuoTX"}
a._effect_util:initEffectCache(a._panel,b)
end
S[3224]=function(a)
return{
currentIndex=a.curIndex or 0,
totalSteps=a._pathSize or 0,
isRunning=a._running or false
}
end
S[3225]=function(a,b)
a._listView:selectedIndex(b)
a._listView_bg:selectedIndex(b)
a._listView_line:selectedIndex(b)
end
S[3226]=function(a,b)
a._nameLbl:setVisible(b)
a._starPanel:setVisible(b)
a._image_shadow:setVisible(b)
end
S[3227]=function(a,b)
a.heroInfo=b["heroInfo"]
a.attr_before=b["attr_before"]
a.attr_after=b["attr_after"]
end
S[3228]=function(a,b)a:setZOrder(g.fightConst.MAXZORDER-a:getPositionY()*2000+(b or 0))end
S[3229]=function(a,b)g.network:sendMsg(g.netConst.CS_AWAKECOPY_LEAVE,function(a,b)end,{b})end
S[3230]=function(a,b)super.ctor(a,b)a:initLayout()a:initData(b)a:_addNoter()end
S[3231]=function(a,b)super.ctor(a,b)a:setSize(CCSize(468,140))a:init()end
S[3232]=function(a,b)super.ctor(a,b)a:setSize(CCSize(468,140))a:initLayout()end
S[3233]=function(a,b)for c,d in ipairs(b)do if a:bagIsFullByBagID(d)then return true end end return false end
S[3234]=function(a,b)
if b==nil then return end
for c,d in ipairs(b)do
a:spendByFixSingleData(d)
end
end
S[3235]=function(a,b)
if(a.attr_ArmColorGold_addall==nil)then
a:calculateArmColorGoldAttrAddAll()
end
return a.attr_ArmColorGold_addall[b]or 0
end
S[3236]=function(a,b)
if(a.attr_ArmDarkGold_addall==nil)then
a:calculateArmDarkGoldAttrAddAll()
end
return a.attr_ArmDarkGold_addall[b]or 0
end
S[3237]=function(a,b)
if(a.attr_ArmGold_addall==nil)then
a:calculateArmGoldAttrAddAll()
end
return a.attr_ArmGold_addall[b]or 0
end
S[3238]=function(a,b)
if(a.attr_ArmPurpleGoldSuit_addall==nil)then
a:calculateArmPurpleGoldSuitAttrAddAll()
end
return a.attr_ArmPurpleGoldSuit_addall[b]or 0
end
S[3239]=function(a,b)
if(a.attr_ArmPurpleGold_addall==nil)then
a:calculateArmPurpleGoldAttrAddAll()
end
return a.attr_ArmPurpleGold_addall[b]or 0
end
S[3240]=function(a,b)
if(a.attr_ArmTrayGold_addall==nil)then
a:calculateArmTrayGoldAttrAddAll()
end
return a.attr_ArmTrayGold_addall[b]or 0
end
S[3241]=function(a,b)
if(a.attr_BingShuProgress_addall==nil)then
a:calculateBingShuProgressAttrAddAll()
end
return a.attr_BingShuProgress_addall[b]or 0
end
S[3242]=function(a,b)
if(a.attr_Furnace_addall==nil)then
a:calculateFurnaceAttrAddAll()
end
return a.attr_Furnace_addall[b]or 0
end
S[3243]=function(a,b)
if(a.attr_heroAura_addall==nil)then
a:calculateHeroAuraAttrAddAll()
end
return a.attr_heroAura_addall[b]or 0
end
S[3244]=function(a,b)
if(a.attr_heroColorGold_addall==nil)then
a:calculateHeroColorGoldAttrAddAll()
end
return a.attr_heroColorGold_addall[b]or 0
end
S[3245]=function(a,b)
if(a.attr_heroDarkGold_addall==nil)then
a:calculateHeroDarkGoldAttrAddAll()
end
return a.attr_heroDarkGold_addall[b]or 0
end
S[3246]=function(a,b)
if(a.attr_heroGildGold_addall==nil)then
a:calculateHeroGildGoldAttrAddAll()
end
return a.attr_heroGildGold_addall[b]or 0
end
S[3247]=function(a,b)
if(a.attr_heroGold_addall==nil)then
a:calculateHeroGoldAttrAddAll()
end
return a.attr_heroGold_addall[b]or 0
end
S[3248]=function(a,b)
if(a.attr_heroPurpleGold_addall==nil)then
a:calculateHeroPurpleGoldAttrAddAll()
end
return a.attr_heroPurpleGold_addall[b]or 0
end
S[3249]=function(a,b)
if(a.attr_heroTrayGold_addall==nil)then
a:calculateHeroTrayGoldAttrAddAll()
end
return a.attr_heroTrayGold_addall[b]or 0
end
S[3250]=function(a,b)
if(a.attr_petGiftAddAll==nil)then
a:calculateAttrPetGiftAddAll()
end
return a.attr_petGiftAddAll[b]or 0
end
S[3251]=function(a,b)
if(a.attr_protection_addall==nil)then
a:calculateAttrProtectionAddall()
end
return a.attr_protection_addall[b]or 0
end
S[3252]=function(a,b)
if(a.attr_soulJade_addall==nil)then
a:calculateSoulJadeAttrAddAll()
end
return a.attr_soulJade_addall[b]or 0
end
S[3253]=function(a,b)
if(a.attr_soulStone_addall==nil)then
a:calculateSoulStoneAttrAddAll()
end
return a.attr_soulStone_addall[b]or 0
end
S[3254]=function(a,b)
local c=a.strongh_info[b]
if c then
if c["box_reward_tag"]==1 then
return true
end
end
end
S[3255]=function(a,b)local c=a:getAttrs()return(type(c)=="table"and c[b])or 0 end
S[3256]=function(a,b)local c=b.data local d=arm2Slot[c]a:slotRemoveArm(d)a:updateCallback()end
S[3257]=function(a,b)
local c=b.data.redChannel
if c==ChatConst.CHAT_TAB_GUILD then
a._img_chat_red:setVisible(true)
end
end
S[3258]=function(a,b)
local c=g.databaseManager.raffleHotReader:getHotIdByID(b)
return g.databaseManager.raffleHotHeroReader:getObserverIDByID(c)
end
S[3259]=function(a,b)local c=0 for d,e in ipairs(b)do c=c+e.num end return c end
S[3260]=function(a,b)local c={}for d,e in ipairs(b)do c[d]=e end return c end
S[3261]=function(a,b)local c={}for d,e in pairs(b)do c[d]=e end return c end
S[3262]=function(a,b,c)super.ctor(a)a._data=c a:_initLayout()a:setOutSideClose(true)end
S[3263]=function(a,b,c)super.ctor(a)a.canBuyTimes=c a.tmpData={}a:init()end
S[3264]=function(a,b,c)super.ctor(a)a.cbFun=c a:initLayout()a:setOutSideClose(true)end
S[3265]=function(a,b,c)super.ctor(a)a.data=c a:setOutSideClose(true)a:initLayout()end
S[3266]=function(a,b,c)super.ctor(a)a.heroInfo=c a:initLayout()a:setOutSideClose(true)end
S[3267]=function(a,b,c)super.ctor(a)a.ret=c a:initLayout()a:setOutSideClose(true)end
S[3268]=function(a,b,c)super.ctor(a)a:initLayout()a:setOutSideClose(true)a:addDataToUI()end
S[3269]=function(a,b,c)super.ctor(a)a:initLayout()a:setOutSideClose(true)a:init()end
S[3270]=function(a,b,c)super.ctor(a,b)a.rebelProxy=RebelProxy:ins()a:initPanel()end
S[3271]=function(a,b,c)super.ctor(a,b)a.robGrainProxy=RobGrainProxy:ins()a:initPanel()end
S[3272]=function(a,b,c)super.ctor(a,b,c)a._id=c.id a:_initProxy()end
S[3273]=function(a,b,c)
if b=="ok"then
sendNotification(g.noteConst.REFINERY_SHOW,{type=DecomposeConst.BUTTON_REFINERY_ARM})
end
end
S[3274]=function(a,b,c)
if b=="ok"then
sendNotification(g.noteConst.REFINERY_SHOW,{type=DecomposeConst.BUTTON_REFINERY_AWAKE})
end
end
S[3275]=function(a,b,c)
if b=="ok"then
sendNotification(g.noteConst.REFINERY_SHOW,{type=DecomposeConst.BUTTON_REFINERY_BROCHURE})
end
end
S[3276]=function(a,b,c)
if b=="ok"then
sendNotification(g.noteConst.REFINERY_SHOW,{type=DecomposeConst.BUTTON_REFINERY_GOD})
end
end
S[3277]=function(a,b,c)
if b=="ok"then
sendNotification(g.noteConst.REFINERY_SHOW,{type=DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL})
end
end
S[3278]=function(a,b,c)
if b=="ok"then
sendNotification(g.noteConst.REFINERY_SHOW,{type=DecomposeConst.BUTTON_REFINERY_PET})
end
end
S[3279]=function(a,b,c)
if b=="ok"then
sendNotification(g.noteConst.REFINERY_SHOW,{type=DecomposeConst.BUTTON_REFINERY_SPIRIT})
end
end
S[3280]=function(a,b,c)
if c==TOUCH_EVENT_ENDED then
g.moduleManager.open(g.panelNameConst.rebornSelectPanel,a.currentSelectedButton)
end
end
S[3281]=function(a,b,c)local d=FormationSlot:new()d:regUI(b)d:setIndex(c)return d end
S[3282]=function(a,b,c)local d=a:_dis(b,c)if d>MOVE_DIS then return true else return false end end
S[3283]=function(a,b,c,d)a._data=b a.index=c a._is_add_all=d a:updateLayout()end
S[3284]=function(a,b,c,d)
a._layout=b
a._updateDataFunc=c
a._getHeroInfoFunc=d
a:_initFormationSlot()
end
S[3285]=function(a,b,c,d)g.mainData.friendData:removeFriend(d)sendNotification(g.noteConst.FRIEND_DEL_FRIEND,d)end
S[3286]=function(a,b,c,d)if(b["ret"]=="ok")then if(d)then d()end end end
S[3287]=function(a,b,...)super.ctor(a,b)a.proxy=DotaProxy:ins()a:_initLayout()end
S[3288]=function(a)
a.Button_huigu:setVisible(g.mainData.worldChampionData:getCruStateDto().state<WorldChampionConst.CONTEST_TIME_STATE_GET4)
a:freshHeroItem()
end
S[3289]=function(a)a._dataClass=g.mainData.legionCrossFreightData a._dataClass.otherMultiCartNum=0 a._showBuyTip=true super.ctor(a)end
S[3290]=function(a)a._lb_server:setText(a._data)a._lb_index:setText(string.format("%s.",a._index))end
S[3291]=function(a)a._left_reco_time=a._left_reco_time-1 local b=g.timeUtil:getTimeString(a._left_reco_time)a:updateCostState()end
S[3292]=function(a)
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_1))
a:_startMotion(a._listViewAdapter)
end
S[3293]=function(a)a.map={}for b,c in pairs(a.list)do a.map[c]=true end end
S[3294]=function(a)
a.proxy:onTestAllPlatformPk(a.friendData.server_id,a.friendData.pid,a.friendData,function()
end)
end
S[3295]=function(a)a:loadRes()a:createMapComp()a:initComp()a.counter:getReady()a:regGuide()end
S[3296]=function(a)
a:removeNoter()
a._scoreWidgetTab=nil
a._myRankWidgetTab=nil
a._listView:dispose()
super:dispose()
end
S[3297]=function(a)a:removeTimer()a._timer=g.timerManager:addTimer(6,function()a:onTimer()end)end
S[3298]=function(a)g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a._data[2]})end
S[3299]=function(a)
g.network:sendMsg("exchange.oneKeycomposeTreasure",function(b,c)a:onComposeQuickTreasureInterFace(b,c)end,{})
end
S[3300]=function(a)
g.numberUtil:killAllMotions()
a:playFcTip()
a._dialogLbl:dispose()
g.guideManager:unregister(a)
end
S[3301]=function(a)
super.ctor(a)
a.proxy=a["FestivalActivityProxy"..a.festivalActivityIndex]:ins()
a:initIcon()
end
S[3302]=function(a)super.ctor(a)a:initlayout()g.mainData.userdata:bindSetter("execution",a.updateLayout,a)end
S[3303]=function(a)
super.initLayout(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_dengjitisheng"))
end
S[3304]=function(a)
for b,c in ipairsByKey(a.giftMap_darkGold)do
if(b>a.darkGold_rank)then
return c,b
end
end
end
S[3305]=function(a)
for b,c in ipairsByKey(a.giftMap_gold)do
if(b>a.gold_rank)then
return c,b
end
end
end
S[3306]=function(a)
for b,c in ipairsByKey(a.giftMap_purpleGold)do
if(b>a.purpleGold_rank)then
return c,b
end
end
end
S[3307]=function(a)for b,c in ipairsByKey(a.giftMap_red)do if(b>a.red_rank)then return c,b end end end
S[3308]=function(a)
for b,c in ipairsByKey(a.giftMap_strength)do
if(b>a.reinforce_level)then
return c,b
end
end
end
S[3309]=function(a)for b,c in pairs(a.bagSoulMap)do if c.num>=c.frag_count then return true end end return false end
S[3310]=function(a)for b=1,SLOT_NUM do local c=string.format("armSlot%s",b)a[c]:update()end end
S[3311]=function(a)for b=1,SLOT_NUM do local c=string.format("spiritSlot%s",b)a[c]:update()end end
S[3312]=function(a)for b=1,SLOT_NUM do local c=string.format("yanWuSlot%s",b)a[c]:update()end end
S[3313]=function(a)for b=1,4 do local c=a.item:getLastRealWashId(b)if c then return b end end return 1 end
S[3314]=function(a)
if a._buildingArmature and a._buildingArmature:getParent()then
a._buildingArmature:removeFromParentAndCleanup(true)
end
a._buildingArmature=nil
end
S[3315]=function(a)
if a._csMethodLiteral~=nil then
return a._csMethodLiteral
end
return a._csMethodConst and g.netConst[a._csMethodConst]or""
end
S[3316]=function(a)if a._guideDto and a._guideDto.subFlag==2 then a.listview:setTouchMovedEnabled(true)end a._guideDto=nil end
S[3317]=function(a)
if a._swordArmature and a._swordArmature:getParent()then
a._swordArmature:removeFromParentAndCleanup(true)
end
a._swordArmature=nil
end
S[3318]=function(a)
if a.armature==nil then
a.armature=a:createArmature()
a.bt_show:addNode(a.armature)
end
end
S[3319]=function(a)
if a.conuntTimer~=nil then
a.conuntTimer=g.timerManager:removeTimer(a.conuntTimer)
a.conuntTimer=nil
end
end
S[3320]=function(a)if a.panel and not a.panel:isVisible()then return end if a.setCost then a:setCost()end end
S[3321]=function(a)
if a.reportText~=nil then
a.reportText:removeFromParentAndCleanup(true)
a.reportText=nil
end
super.clearData(a)
end
S[3322]=function(a)
if a.reportText~=nil then
a.reportText:removeFromParentAndCleanup(true)
a.reportText=nil
end
super.dispose(a)
end
S[3323]=function(a)
if a.rewardIcon~=nil then
a.rewardIcon:removeFromParentAndCleanup(true)
a.rewardIcon=nil
end
super.clearData(a)
end
S[3324]=function(a)if a.sprite then a.sprite:dispose()a.sprite:removeFromParentAndCleanup(true)end a:removeAllChildrenWithCleanup(true)end
S[3325]=function(a)
if a.tip==nil then return end
a.tip:removeFromParentAndCleanup(true)
a.tip=nil
a.touchObj=nil
end
S[3326]=function(a)local b=CCScaleTo:create(.2,1)local c=CCArray:create()c:addObject(b)return c end
S[3327]=function(a)local b=a._money-1 if b<0 then b=0 end a._money=b a:setCostNum()end
S[3328]=function(a)
local b=a:getSelfBuildInfo()
local c=a.userData.userSelfInfo.BaseUserInfo.Uid
return b:checkUserIsFight(c)
end
S[3329]=function(a)
local b=g.databaseManager.smallGameConfigReader:getAllDbData()
local c=b[1].time_sound
AudioEngine.playEffectByID(c)
end
S[3330]=function(a)
local b=g.mainData.worldChampionData.myPos
if b>0 then
return math.ceil(b/8)
end
return 1
end
S[3331]=function(a)
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getToday0AmTimeStamp(b)
return c+86400-b
end
S[3332]=function(a)local b={}b.Button_reduce500=64 b.Button_add500=64 b.Button_reduce=64 b.Button_add=64 return b end
S[3333]=function(a)
local b={}
b["Button_-_0"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_+_0"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3334]=function(a)
local b={}
b["Button_100"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_click"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3335]=function(a)
local b={}
b["Button_accept"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_refuse"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3336]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3337]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3338]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_goback"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
S[3339]=function(a)
local b={}
b["Button_buy"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_duihuan"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
S[3340]=function(a)
local b={}
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
S[3341]=function(a)
local b={}
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3342]=function(a)
local b={}
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3343]=function(a)
local b={}
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sure"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3344]=function(a)
local b={}
b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_delete"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3345]=function(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_filtrate"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3346]=function(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_search"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3347]=function(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_use"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3348]=function(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
S[3349]=function(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3350]=function(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_buyMore"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
S[3351]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_details"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
return b
end
S[3352]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
S[3353]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refinery"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3354]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3355]=function(a)
local b={}
b["Button_genghuan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_xiexia"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3356]=function(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_go"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
S[3357]=function(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_close"]=g.soundConst.SOUND_ACT_HOLIDAY_CLOSE
return b
end
S[3358]=function(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_go"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3359]=function(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_goto"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
S[3360]=function(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_goto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3361]=function(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_recharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3362]=function(a)
local b={}
b["Button_goldrecharge1"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_goldrecharge2"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
S[3363]=function(a)
local b={}
b["Button_goto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3364]=function(a)
local b={}
b["Button_have"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_go"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3365]=function(a)
local b={}
b["Button_have"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_recharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3366]=function(a)
local b={}
b["Button_left"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
b["Button_right"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
return b
end
S[3367]=function(a)
local b={}
b["Button_link"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3368]=function(a)
local b={}
b["Button_one_times"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_multile_times"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3369]=function(a)
local b={}
b["Button_paihang"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
S[3370]=function(a)
local b={}
b["Button_recharge"]=g.soundConst.SOUND_CHICKKEN_BTN
b["Button_reward"]=g.soundConst.SOUND_CHICKKEN_BTN
return b
end
S[3371]=function(a)
local b={}
b["Button_recharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3372]=function(a)
local b={}
b["Button_revenge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_playback"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3373]=function(a)
local b={}
b["Button_search"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_found"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
S[3374]=function(a)
local b={}
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3375]=function(a)
local b={}
b["Button_sort"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3376]=function(a)
local b={}
b["Button_spirit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back_0"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
S[3377]=function(a)
local b={}
b["Button_toRed"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3378]=function(a)
local b={}
b["Button_yijian"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reset"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3379]=function(a)
local b={}
b["Image_iconBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_battle"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3380]=function(a)
local b={}
b["Image_iconBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_praise"]=g.soundConst.SOUND_RANKLIST_PRAISE
return b
end
S[3381]=function(a)
local b={}
b["Image_icon_left"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_icon_right"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3382]=function(a)
local b={}
b["Image_inlay"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_gem"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3383]=function(a)
local b={}
b["Image_slot_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_swap"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3384]=function(a)
local b={}
b["Panel_6"]=function()g.alertSuspend:showAlert(lang("translate_3401"))end
return b
end
S[3385]=function(a)
local b={}
b["Panel_click"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_none_player"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
S[3386]=function(a)
local b={}
b["Panel_get1"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Panel_get2"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
S[3387]=function(a)
local b="https://sg2.zuiyouxi.com/web/activity/index.html"
local c=a:makeActUrl(b)
print("url------:",c)
g.SDKUtil.openUrl(c)
end
S[3388]=function(a,b)
a._container:setPositionY(b)
a._oriY=b
g.util:adapterNodePosition(a._container,true)
end
S[3389]=function(a,b)a._notReady=a._notReady-1 if a._notReady==0 then a:addData()b()end end
S[3390]=function(a,b)a:stopAutoWash()a._item=b a:_refreshLayout()a:_initRedPoint()a:setCost()end
S[3391]=function(a,b)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst[a._mainMenuRedKey],
isShow=b
})
end
S[3392]=function(a,b)
super.ctor(a)
b=b or{}
a._movingEntities={}
a._entityBatchManager=b.entityBatchManager
end
S[3393]=function(a,b)
super.ctor(a)
regNotification(g.fightNote.FN_JUMPFIGHT,a.onJumpFight,a)
a.data=b
end
S[3394]=function(a,b)for c,d in ipairs(a.energyListData)do if d.uid==b then return d,c end end end
S[3395]=function(a,b)
for c,d in pairs(a:getMaked())do
if b==d then
return true
end
end
return false
end
S[3396]=function(a,b)
for c=1,#b do
if a:checkIsWeekDayByDay(b[c])then
return true
end
end
return false
end
S[3397]=function(a,b)
if a and not tolua.isnull(a)then
a._is_play_effect=b
a._panel_cover_tab:setVisible(b)
end
end
S[3398]=function(a,b)
if a.BaseMarch then
a.BaseMarch:updateData(b)
else
a.BaseMarch=BaseMarchDto:new(b)
end
end
S[3399]=function(a,b)if a._items then for c,d in pairs(a._items)do d:setVisible(b)end end end
S[3400]=function(a,b)
if b and a.strongh_info and a.strongh_info[b]then
return a.strongh_info[b]["is_pass"]
end
end
S[3401]=function(a,b)
if b and not tolua.isnull(b)then
b:dispose()
b:removeFromParentAndCleanup(true)
end
return nil
end
S[3402]=function(a,b)
if b then
return a._fightScene:getEnemyLessBleedPercent_daily()
end
return math.floor(a._fightScene:getEnemyLessBleedPercent_daily())
end
S[3403]=function(a,b)
if b==1 then
g.mainData.herosData:clearNewHeroInfoMap()
end
g.mainData.bagData:clearIsNew(b)
end
S[3404]=function(a,b)local c=CCArmature:create(b)local d=c:getAnimation()d:play(b)return c end
S[3405]=function(a,b)
local c=a.proxy.heroFormationInfo["partner"][b]
return a.proxy.heroFormationInfo:getHeroInfo(c)
end
S[3406]=function(a,b)
local c=a.proxy.heroFormationInfo["position"][b]
return a.proxy.heroFormationInfo:getHeroInfo(c)
end
S[3407]=function(a,b)
local c=a:getDefaultSound(b)
if(c)then
a.soundId=AudioEngine.playEffectByID(c)
end
end
S[3408]=function(a,b)local c=a:getRowById(b)local d=DailyCopyDto:new()d:praseDbData(c)return d end
S[3409]=function(a,b)local c=a:spendMoney(b)a.buyNum=a.buyNum+b a:updateVipPrice()return c end
S[3410]=function(a,b)
local c=dailyCopyPointReader:getRowById(b)
local d=DailyCopyPointDto:new()
d:praseDbData(c)
return d
end
S[3411]=function(a,b)local c=string.format("%s%s.png",g.resPathConst.Icon,b)a.Image_title:loadTexture(c)end
S[3412]=function(a,b)local c=nil if a.residue[b]then c=a.residue[b]()end return c end
S[3413]=function(a,b)local c={}for d=1,#b do c[b[d]]=true end return c end
S[3414]=function(a,b,c)a._imageLight[c]:setVisible(not b)a._imageDark[c]:setVisible(b)end
S[3415]=function(a,b,c)b:setAnchorPoint(ccp(0.5,0))b:setPosition(c)a:addWidget(b)end
S[3416]=function(a,b,c)super.ctor(a)a:initLayout()a:setOutSideClose(true)a:init(c)end
S[3417]=function(a,b,c)super.ctor(a,b)a.initData=c a:loadRes()a:initPanel()end
S[3418]=function(a,b,c)super.ctor(a,b)a.isZhuWeiShow=false a:loadRes()a:initPanel()end
S[3419]=function(a,b,c)super.setData(a,b)a._data=b a:setCellInfo()a:_addNoter()end
S[3420]=function(a,b,c)
local d=a:getChapterInfoById(b)
if d then
return d:getStronghStarNumById(c)
else
return 0
end
end
S[3421]=function(a,b,c,d)a._ui=b a._ui_point=c a.bg=d a:showUiPoint(false)end
S[3422]=function(a,b,c,d)g.mainData.formationData:setList(a.listTemp)if(d)then d()end end
S[3423]=function(a,b,c,d)if b=="ok"then sendNotification(g.noteConst.GODARM_GEM_COMPOSE)if d then d()end end end
S[3424]=function(a,b,c,d)
local e=a.mapObjectsDto:getTileObjectDtoByMapCoorDto(d)
if e then
a:_addConfigItem(e)
end
end
S[3425]=function(a,b,...)
local c=b._tileObjectDto
if(c)then
return a:createItem(c,...)
end
return nil
end
S[3426]=function(a,...)super.ctor(a,...)a.attrMap={}a.attr_show_map={}a.progress_level=0 end
S[3427]=function(a,...)super.ctor(a,...)a.isActivate=false a.attrMap={}a.attrAllMap={}end
S[3428]=function(a)UIEffectUtil:playArmatureOnce(FRAME_FLASH_ARM,nil,ccp(0,0),10,a.leftImg,0)a:setDataToUI()end
S[3429]=function(a)
a.Label_skill_lv:setText(string.format("%s/%s",a.techDto.curLevel,a.techDto.dbData["skill_lvSkill"]))
end
S[3430]=function(a)
a._listViewAdapter:dispose()
a._listViewAdapter=nil
a.proxy=nil
a:unregNoter()
super.dispose(a)
end
S[3431]=function(a)a._listViewQuickAdapter:resetData(a.proxy:getGreatSealIconData())a._listViewQuickAdapter:selectedIndex(a.item.dbItem.id)end
S[3432]=function(a)a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()+10)a:setPriceStatus(a._pageNavigator:getCurrentPage())end
S[3433]=function(a)a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()-10)a:setPriceStatus(a._pageNavigator:getCurrentPage())end
S[3434]=function(a)
a._selectIdex=a._proxy:get32Pos()or 1
a.tabButtons:setDefaultSelect(a["Button_group"..a._selectIdex])
end
S[3435]=function(a)
a.counsellorInfo=g.mainData.heroFormationData.counsellor[a.index]
return a.counsellorInfo and a.counsellorInfo:getCounsellorItem()
end
S[3436]=function(a)
a.pageNavigator:setCurrentPage(a.pageNavigator:getCurrentPage()+10)
a:setBuyNum(a.pageNavigator:getCurrentPage())
end
S[3437]=function(a)
a.pageNavigator:setCurrentPage(a.pageNavigator:getCurrentPage()-10)
a:setBuyNum(a.pageNavigator:getCurrentPage())
end
S[3438]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_qiangdi")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
end
S[3439]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_reward_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
end
S[3440]=function(a)
a.proxy.is_close_heroWashAutoAlert=not(a.proxy.is_close_heroWashAutoAlert or false)
a.image_choose:setVisible(a.proxy.is_close_heroWashAutoAlert)
end
S[3441]=function(a)
a:_addTitleCell("_damagePanel",7,400,370,function()
a:_damageNumMotion()
end,{cbBeforeSettle=true})
end
S[3442]=function(a)a:_removeNoter()a.panel:dispose()a.panel=nil a.proxy=nil super.dispose(a)end
S[3443]=function(a)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_6]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_6)
end
S[3444]=function(a)
g.moduleManager.open(g.panelNameConst.chatPanel,{channel=ChatConst.CHAT_TAB_GUILD})
a._img_chat_red:setVisible(false)
end
S[3445]=function(a)
regNotification(g.netConst.CS_LEGION_CROSS_SERVER_SEARCHGUILD,a.resetSearchList,a)
regNotification(g.netConst.CS_LEGION_CROSS_SERVER_GETGUILDLIST,a.resetList,a)
end
S[3446]=function(a)
regNotification(g.netConst.CS_LEGION_CROSS_SERVER_TRANSPRESIDENT,a.updateLeader,a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_CLOSE_SETTING,a.updateInputBox,a)
end
S[3447]=function(a)
regNotification(g.noteConst.ARM_ADD_ATT_VISIBLE,a.receiveVisibleNoter,a)
regNotification(g.noteConst.ARM_ADD_ATT_PLAY_ACTION,a.receivePlayNoter,a)
end
S[3448]=function(a)regNotification(g.noteConst.ARM_ADVANCE_OK,a.onAdvanceOk,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
S[3449]=function(a)regNotification(g.noteConst.ARM_REINFORCE_OK,a.onReinforceOk,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
S[3450]=function(a)
regNotification(g.noteConst.ARM_REINFORCE_OK,a.update,a)
regNotification(g.noteConst.ARM_ADVANCE_OK,a.update,a)
end
S[3451]=function(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a._updateCell,a)
regNotification(g.noteConst.HERO_NEW,a._updateHeroCell,a)
end
S[3452]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.AWAKE_ARM_ADVANCE_OK,a.onAdvanceOK,a)end
S[3453]=function(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)
regNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,a.updateValue,a)
end
S[3454]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.GODARM_REALWASH_SWAP_OK,a.onRealWashSwapOk,a)end
S[3455]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.HERO_LV_UP_OK,a.onLvUp,a)end
S[3456]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.HERO_WASH_TRANSFER_OK,a.onWashTransferOk,a)end
S[3457]=function(a)
regNotification(g.noteConst.BAG_OPENSLOTCALL,a.onBagOpemSlotCall,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a._update,a)
end
S[3458]=function(a)
regNotification(g.noteConst.GODARMBOOK_STARUP,a.onStarUp,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.refreshCostItem,a)
end
S[3459]=function(a)
regNotification(g.noteConst.HUNSHI_TECH_REFRESH,a.regRedFunc,a)
regNotification(g.noteConst.HUNSHI_TECH_GO,a.onButtonGo,a)
end
S[3460]=function(a)
regNotification(g.noteConst.NOTE_BABEL_TOWER_FIGHT_CLOSE,a._note_close,a)
regNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_BUFF,a._note_update_buff,a)
end
S[3461]=function(a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_NEW_FIGHT,a.receiveNewFightNoter,a)
regNotification(g.noteConst.NOTE_LEGION_BATTLE_FIGHT_END,a.receiveFightEnd,a)
end
S[3462]=function(a)
regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,a.refreshUI,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a._numChange,a)
end
S[3463]=function(a)
regNotification(g.noteConst.NOTE_PLOY_UPDATE,a.update,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.update,a)
end
S[3464]=function(a)
regNotification(g.noteConst.NOTE_REMOVE_PLOY_OK,a.close,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
end
S[3465]=function(a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,a.updateCityInfo,a)
regNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a.updateCityInfo,a)
end
S[3466]=function(a)
regNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,a.updateCityInfo,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a.updateCityInfo,a)
end
S[3467]=function(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
a._listView:dispose()
a._listView=nil
super.dispose(a)
end
S[3468]=function(a)
super.ctor(a)
a:setTouchEnabled(true)
a:setSize(CCSizeMake(100,130))
a:initlayout()
end
S[3469]=function(a)
super.dispose(a)
a.panel=nil
a.proxy.currentItem=nil
a.proxy=nil
a.currentItem=nil
end
S[3470]=function(a)super.dispose(a)a.proxy.currentItem=nil a.panel=nil a.currentItem=nil a._isBuy=nil end
S[3471]=function(a)for b,c in pairs(a.iconsTb)do a[b]:removeChild(c)end a.iconsTb={}end
S[3472]=function(a)for b=1,6 do local c=a[string.format("select_%s",b)]c:setVisible(false)end end
S[3473]=function(a)
if a._copyDialog then
a._copyDialog:setVisible(true)
a._copyDialog:setDialogStr(a._copyDto.copyDialogStr,true)
end
end
S[3474]=function(a)
if a.callback then
a.callback(a._buyNum,a._choose)
a._choose=false
end
a:close()
end
S[3475]=function(a)
if a.dbConfigData then return a.dbConfigData end
a.dbConfigData=g.databaseManager.unifyWorldConfigReader:getRowById(1)
return a.dbConfigData
end
S[3476]=function(a)
if a.profile~=nil then
a.profile:dispose()
a.profile:removeFromParentAndCleanup(true)
a.profile=nil
end
end
S[3477]=function(a)
if a.proxy.bindableData.open==false then
g.tipsManager:showTextTips(lang("zyl_shop_1"))
a:_closePanel()
end
end
S[3478]=function(a)
if g.mainData.fashionBrightBookData.slotChange then
for b,c in ipairs(a.item_list)do
c:setBrightActivate()
end
end
end
S[3479]=function(a)
if not hasNotification(g.firstRideConst.FIRST_RIDE_REFRESH_BUY_TIMES,a)then
regNotification(g.firstRideConst.FIRST_RIDE_REFRESH_BUY_TIMES,a.refreshUI,a)
end
end
S[3480]=function(a)
if not hasNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,a)then
regNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,a._refreshRedPoint,a)
end
end
S[3481]=function(a)
if not hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then
regNotification(g.noteConst.BAG_DATA_CHANGE,a._updateHasNum,a)
end
end
S[3482]=function(a)
if not hasNotification(g.noteConst.BAG_GUIDE_CLOSE,a)then
regNotification(g.noteConst.BAG_GUIDE_CLOSE,a.close,a)
end
end
S[3483]=function(a)
if not hasNotification(g.noteConst.BAG_GUIDE_CLOSE,a)then
regNotification(g.noteConst.BAG_GUIDE_CLOSE,a.closePanel,a)
end
end
S[3484]=function(a)
if not hasNotification(g.unifyWorldConst.UNIFY_WORLD_REFRESH_BUY_TIMES,a)then
regNotification(g.unifyWorldConst.UNIFY_WORLD_REFRESH_BUY_TIMES,a.refreshUI,a)
end
end
S[3485]=function(a)
local b=DotaProxy:getCanBuyTimes()+a.restNum
a.pageNavigator:regPageInfo(b,1)
a:setChooseNum(1)
end
S[3486]=function(a)
local b=DotaProxy:getPurgatoryCanBuyTimes()+a.restNum
a.pageNavigator:regPageInfo(b,1)
a:setChooseNum(1)
end
S[3487]=function(a)
local b=a.cur_hero_reader["draw_sound"]
a:stopAudio()
if b then
a._drawSoundId=AudioEngine.playEffectByID(b)
end
end
S[3488]=function(a)
local b=a:getSuperMapTaskRpState()
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_BUILD_RED,{
key=LegionCrossServerConst.LEGION_CROSS_SERVER_BATTLE_ID,
isShow=b
})
end
S[3489]=function(a)
local b=a:getTechRedPoint()
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_BUILD_RED,{key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_JITAN_ID,
isShow=b})
end
S[3490]=function(a)
local b=g.mainData.legionCrossServerData:getInfoData()
if b then
return tonumber(b["member_limit"]or 0)
end
return 0
end
S[3491]=function(a)local b=function()a:close()end a._proxy:addPill(a.heroInfo,a.pillSlotItem,b)end
S[3492]=function(a)local b=function()a:close()end a._proxy:sendAttack(a._chapter_id,a._copyId,b)end
S[3493]=function(a)local b=0 for c,d in pairs(a.listTemp)do b=b+1 end return b>=a.max end
S[3494]=function(a)
local b={}
b["Button_encourage"]=function()g.moduleManager.open(g.panelNameConst.heroUnionOtherEncouragePanel)end
return b
end
S[3495]=function(a)
local b={}
b["Button_reward"]=function()
g.moduleManager.open(g.panelNameConst.cleanBattleBossRankRewardPanel)
end
return b
end
S[3496]=function(a)
local b={}
b["Image_bgSelect"]=function()a.onButtonCallback(a._index,a._data)end
return b
end
S[3497]=function(a)
local b={}
b["Image_iconBg"]=function()
a.proxy:openMapLegionInfo(a.data,true)
end
return b
end
S[3498]=function(a)
local b={}
b["Image_kuang"]=function()
a.onButtonCallback(a._index,a._data)
end
return b
end
S[3499]=function(a)local b={}for c,d in pairs(a.bagItems)do table.insert(b,d)end return b end
S[3500]=function(a)
local b={}
for c,d in pairs(a.selectedItemsMap)do
table.insert(b,d)
end
return b
end
S[3501]=function(a,b)a.data=b.data a.cb=b.cb a.bookCells={}a.effectSprites={}end
S[3502]=function(a,b)
a.switchArray=g.util:mergeTable(a.switchArray,b.data)
sendNotification(g.menuConst.NOTE_MAIN_MENU_OPEN)
end
S[3503]=function(a,b)
b:setHeroInfo(a.heroInfo)
a.listView:pushBackCustomItem(b)
table.insert(a.item_list,b)
end
S[3504]=function(a,b)
g.moduleManager.open(g.panelNameConst.worldChampionHuiGuPanel,{index=2,maxIndex=2,minIndex=2})
end
S[3505]=function(a,b)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_COLLECTION,isShow=a:checkCollectionAllRP()})
end
S[3506]=function(a,b)super.ctor(a)a._danChangeInfo=b a:_initLayout()a:_initPanel()a:showPlay()end
S[3507]=function(a,b)super.ctor(a)a._proxy=SuperMapMapProxy:ins()a:_initData(b)a:_addNoter()end
S[3508]=function(a,b)
for c,d in ipairs(b)do
if a:getCurHpById(d)>0 then
return false
end
end
return true
end
S[3509]=function(a,b)
for c,d in ipairs(b["gift_ids"])do
if(d~=0)then
return true
end
end
return false
end
S[3510]=function(a,b)
for c,d in pairs(a.armUnionMap)do
if(d[b])then
return true
end
end
return false
end
S[3511]=function(a,b)
for c=1,#a.reg_nodes do
if a.reg_nodes[c]==b then
return true
end
end
return false
end
S[3512]=function(a,b)
if a._tempWidgetTable==nil then
a._tempWidgetTable={}
end
a._tempWidgetTable[tostring(b)]={}
end
S[3513]=function(a,b)
if a._widgetTable==nil then
a._widgetTable={}
end
a._widgetTable[tostring(b)]={}
end
S[3514]=function(a,b)if b.data then g.moduleManager.open(g.panelNameConst.legionCrossFreightSuccessPanel,{reward=b.data})end end
S[3515]=function(a,b)local c,d=a:getNumByTempId()a["Label_ziyuan3"]:setText(g.util.convertNumToShortStr(c))end
S[3516]=function(a,b)local c=HeroIcon:new()c:setHtid(b,80)a.icon_list[b]=c return c end
S[3517]=function(a,b)
local c=a.dbItem.bingshu_data_id[b]
if c then
return g.databaseManager.greatSealDataReader:getRowById(c)
end
end
S[3518]=function(a,b)
local c=a.equipAttrTitle[b]
if c then
return a.titleData[c].attrMap
else
return{}
end
end
S[3519]=function(a,b)
local c=a:getAllOpenedCopyChapter()or{}
for d,e in ipairs(c)do
return true
end
return false
end
S[3520]=function(a,b)
local c=a:getClassMap()[b]
if not c then
Logger.showFatal("smallgame type:%s does not exit",b)
end
return c
end
S[3521]=function(a,b)
local c=b.data
if c.key==g.menuConst.MAIN_MENU_ZHENRONG then
a:_checkFormationStatus(c.isShow)
end
end
S[3522]=function(a,b)
local c=b["data"]
if not c then
return
end
local d=c["copy_id"]
a:updateChapterItem(d)
end
S[3523]=function(a,b)local c=0 if b then for d,e in pairs(b)do c=c+1 end end return c end
S[3524]=function(a,b)local c={}for d,e in pairs(b)do table.insert(c,e)end return c end
S[3525]=function(a,b,c)
a.progress_level=c or 0
a.progress_rank=b or 0
a:_calculateAttr()
a:_setCalculateFlag()
end
S[3526]=function(a,b,c)
a.reinforce_level=b or 0
a.reinforce_exp=c or 0
a:_calculateAttr()
a:_setCalculateFlag()
end
S[3527]=function(a,b,c)super.ctor(a,b)a._item=c a:initLayout()a:setOutSideClose(true)end
S[3528]=function(a,b,c)super.ctor(a,b)a.info=c a:initLayout()a:setOutSideClose(true)end
S[3529]=function(a,b,c)super.ctor(a,b)a:initLayout()a:setOutSideClose(true)a:initData()end
S[3530]=function(a,b,c)super.ctor(a,b,c)a._proxy=LegionCrossServerProxy:ins()a:initLayout()end
S[3531]=function(a,b,c)super.ctor(a,b,c)a._proxy=StarSoulProxy:ins()a:dataReady()end
S[3532]=function(a,b,c)local d=a["soulJadeQi"]-b+c a["soulJadeQi"]=math.max(d,0)end
S[3533]=function(a,b,c)local d=a["soulPower"]-b+c a["soulPower"]=math.max(d,0)end
S[3534]=function(a,b,c,d)
local e=a:getChapterInfoById(b)
if e then
return e:checkStronghStarIsReach(c,d)
end
end
S[3535]=function(a,b,c,d,e)a.datas[tostring(d)].discount=1 if e then e()end end
S[3536]=function(a,b,c,d,e,f)if d then d(e)end a:_checkRedPoint()if true then return end end
S[3537]=function(a,b,...)super.ctor(a,b,...)a.proxy=BrochureProxy:ins()a:_initLayout()end
S[3538]=function(a,b,...)super.ctor(a,b,...)a.proxy=GodAnimalProxy:ins()a:_initLayout()end
S[3539]=function()
if not rawget(_M,"_ins")then
rawset(_M,"_ins",_M:new())
end
return rawget(_M,"_ins")
end
S[3540]=function(a)
UIEffectUtil:playArmatureOnce("kuafuzuduizhanTX_zhunbei",nil,ccp(100,35),0,a.ui,1)
AudioEngine.playEffectByID(1000026)
end
S[3541]=function(a)
a.Button_attack:setVisible(true)
g.util:shader(a.Button_attack,1,true)
a._proxy:autoAttackHandler()
end
S[3542]=function(a)
a._jump_btn:setVisible(false)
a:stopActions()
if a._is_national_war then
a:stopAllActions()
end
a:showFightEndPanel()
end
S[3543]=function(a)a._pageNavigator=PageNavigator:new()a._pageNavigator:regUI(nil,nil,nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)end
S[3544]=function(a)
a._proxy=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
S[3545]=function(a)
a._tempCartRemainTime=a._tempCartRemainTime-1
if a._tempCartRemainTime<10 then
Logger.showTrace("\t"..a._tempCartRemainTime.." 秒后关闭劫镖相关界面")
end
end
S[3546]=function(a)
a._type=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
S[3547]=function(a)
a.activityMenu=ActivityMenu:new()
a:addWidget(a.activityMenu)
g.util:adapterNodePosition(a.activityMenu,true)
end
S[3548]=function(a)
a.day=a.proxy:getActOpenDay()
a:updateLayer(a.day)
a._btnListViewAdapter:selectedIndex(a.day)
end
S[3549]=function(a)
a.funcMenu=FuncMenu:new()
a:addWidget(a.funcMenu)
g.util:adapterNodePosition(a.funcMenu,true)
end
S[3550]=function(a)
a.menu=MainMenu:new()
a:addWidget(a.menu)
g.util:adapterNodePosition(a.menu,false)
end
S[3551]=function(a)if a.panel_grow then a.panel_grow:setVisible(false)end if a.panel_attr then a.panel_attr:setVisible(true)end a.selected=false if a.img_arrow then a.img_arrow:setRotation(0)end end
S[3552]=function(a)
a.proxy=nil
a:_lessTimerComplete()
if a._listViewAdapter then
a._listViewAdapter:dispose()
end
super.dispose(a)
end
S[3553]=function(a)
a.proxy=nil
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end
S[3554]=function(a)
a.proxy=nil
if a._listViewAdapter then
a._listViewAdapter:dispose()
end
a._listViewAdapter=nil
super.dispose(a)
end
S[3555]=function(a)
a.proxy=nil
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
super.dispose(a)
end
S[3556]=function(a)
a.userinfo=MainUserInfo:new()
a:addWidget(a.userinfo)
g.util:adapterNodePosition(a.userinfo,true)
end
S[3557]=function(a)
a:_clearTyperEndTimer()
if a._lbl then a._lbl:dispose()end
a._lbl=nil
super.dispose(a)
end
S[3558]=function(a)
a:_removeNote()
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
S[3559]=function(a)
a:removeNoter()
if a.richText then
a.richText:removeFromParentAndCleanup(true)
a.richText=nil
end
super:dispose()
end
S[3560]=function(a)
a:removeRes()
a:removeNote()
if a.mainLVA then
a.mainLVA:dispose()
end
super.clear(a)
end
S[3561]=function(a)
g.loadingManager:showDataLoading()
a._barrageProxy:enterRoom(1,function()g.loadingManager:hideDataLoading()end,true)
end
S[3562]=function(a)
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{a.heroInfo["hid"],0,["is_show_only_page_info"]=true})
end
S[3563]=function(a)
g.moduleManager.open(g.panelNameConst.ployDetailPanel,{item=g.mainData.ployData.ployItemMap[a.id]})
end
S[3564]=function(a)g.network:sendMsg(a:methodName(),function(b,c)a:parseData(b)end,{})end
S[3565]=function(a)
super.backScene(a)
if a._normalSp then
a._normalSp:recheckData()
end
a._bgSound=AudioEngine.playEffectByID(100)
end
S[3566]=function(a)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a:initCellUI()
end
S[3567]=function(a)
super.ctor(a)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a:initCellUI()
end
S[3568]=function(a)super.ctor(a)a.attrMap={}a.equipAttrMap={}a.titleData={}a:initRedPData()end
S[3569]=function(a)super.ctor(a,options,args)a._lst_send_success=true a._proxy=SwapProxy:ins()a:dataReady()end
S[3570]=function(a)
super.removeNote(a)
if hasNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE,a)then removeNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE,a)end
end
S[3571]=function(a)super.upToTopLayer(a)a._stopHeroNoter=false if a._heroIsChange==true then a:update_Items()a._heroIsChange=false end end
S[3572]=function(a)super.upToTopLayer(a)a._stopNoter=false if a._dataIsChange==true then a:_update()a._dataIsChange=false end end
S[3573]=function(a)for b,c in ipairs(a.starTab)do if c then c:removeFromParentAndCleanup(true)end end a.starTab={}end
S[3574]=function(a)for b,c in pairs(a.bagAwakeFragmentMap)do if c.num>=c.dbItem.frag_count then return true end end return false end
S[3575]=function(a)for b,c in pairs(a.bagCounsellorArmFragmentMap)do if c.num>=c.dbItem.frag_count then return true end end return false end
S[3576]=function(a)for b,c in pairs(a.bagFragmentMap)do if c.num>=c.dbItem.frag_count then return true end end return false end
S[3577]=function(a)for b,c in pairs(a.bagGodFragmentMap)do if c.num>=c.dbItem.frag_count then return true end end return false end
S[3578]=function(a)for b,c in pairs(a.bagHeroLegendFragmentMap)do if c.num>=c.dbItem.frag_count then return true end end return false end
S[3579]=function(a)for b,c in pairs(a.bagPetFragmentMap)do if c.num>=c.dbItem.frag_count then return true end end return false end
S[3580]=function(a)for b,c in pairs(a.bagTreasureFragmentMap)do if c.num>=c.dbItem.frag_count then return true end end return false end
S[3581]=function(a)for b,c in pairs(a.bagYanWuFragmentMap)do if c.num>=c.dbItem.frag_count then return true end end return false end
S[3582]=function(a)for b,c in pairs(a.datas)do if type(c)=="table"then a:setAchievementList(c.active_one)a:setAchievementList(c.active_three)end end end
S[3583]=function(a)
if a._box_items then
for b,c in pairs(a._box_items)do
c:update()
end
end
a:updatePercent()
end
S[3584]=function(a)
if a._icon then
if a._icon:getParent()then
a._icon:removeFromParentAndCleanup(true)
end
a._icon=nil
end
end
S[3585]=function(a)if a._item then a._item:stopAllActions()a._item:setOpacity(255)a._item:setVisible(true)end end
S[3586]=function(a)if a._lightenArmature then if a._lightenArmature:getParent()then a._lightenArmature:removeFromParentAndCleanup(true)end a._lightenArmature=nil end end
S[3587]=function(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:removeNoter()
super.dispose(a)
end
S[3588]=function(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:unloadEffect()
super.dispose(a)
end
S[3589]=function(a)
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
a.lb_time:setText(lang("activity_discount_over"))
end
S[3590]=function(a)if a._timerId and a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)a._timerId=-1 end end
S[3591]=function(a)
if a._titleImgContainer then
if a._titleImgContainer:getParent()then
a._titleImgContainer:removeFromParentAndCleanup(true)
end
a._titleImgContainer=nil
end
end
S[3592]=function(a)
if a._type=="score"then
return
end
g.moduleManager.open(g.panelNameConst.firstRideTaskTipsPopPanel,{data=a._info_data})
end
S[3593]=function(a)
if a._typerLbl then
a._typerLbl:dispose()
end
a:clearTimer()
a:clearTimer_lblHide()
super.dispose(a)
end
S[3594]=function(a)
if a.timeId~=-1 then
a.timeId=g.timerManager:removeTimer(a.timeId)
a.timeId=-1
end
end
S[3595]=function(a)
if a.unionLVA then
a.unionLVA:dispose()
end
a:removeNote()
a:removeRes()
super.clear(a)
end
S[3596]=function(a)
if hasNotification(g.shopConst.NOTE_UNIFYWORLD_CLOSE,a)then
removeNotification(g.shopConst.NOTE_UNIFYWORLD_CLOSE,a)
end
super._removeNoter(a)
end
S[3597]=function(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_46,true)then return end a:_sweepByNum(10,true)end
S[3598]=function(a)
if(a._icon)then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a.bg:setVisible(true)
end
S[3599]=function(a)
local b=a.args.monster_id
local c=a.args.map_num
local d=a:createMonsterDto(b,c)
return d
end
S[3600]=function(a)local b=a.item.dbItem.sound local c=math.random(#b)AudioEngine.playEffectByID(b[c])end
S[3601]=function(a)local b=g.databaseManager.levelLimitReader:getConfig()local c=b.jewel_progress_lv_factor[3]return a.arm.progress_level>=c end
S[3602]=function(a)local b=g.mainData.heroFormationData:getSpiritInfo(a.currentPosition)for c=1,SLOT_NUM do a:checkSlot(c)end end
S[3603]=function(a)
local b=g.mainData.heroFormationData:getYanWuInfo(a.currentPosition)
for c=1,SLOT_NUM do
a:checkSlot(c)
end
end
S[3604]=function(a)
local b=function()a:_timerCallBack()end
b()
a._timerId=g.timerManager:addTimer(1,b)
end
S[3605]=function(a)
local b=5
if g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getRefieryLimitLv()then
b=10
end
return b
end
S[3606]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_fight"]=50
b["Button_item"]=2
return b
end
S[3607]=function(a)
local b={}
b["Button_progress"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_frame1"]=58
b["Image_frame2"]=58
return b
end
S[3608]=function(a)
local b={}
b["Button_reduce500"]=64
b["Button_add500"]=64
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3609]=function(a)
local b={}
b["Image_zhankuang"]=70
b["Image_map"]=70
b["Button_world"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[3610]=function(a)
local b={}
for c=1,13 do
b["Image_skill"..c.."icon"]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
S[3611]=function(a)
local b={}
for c=1,17 do
b["Image_skill"..c.."icon"]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
S[3612]=function(a,b)
a._container:setPosition(b)
a._oriY=b.y
g.util:adapterNodePosition(a._container,true)
end
S[3613]=function(a,b)a._proxy:funcTip("更新回合数："..b)a._lb_cur_round:setText(string.format("%s/%s",b,3))end
S[3614]=function(a,b)a.data={}a._callBack=nil a._isSelect=false a:initData(b)a:initLayout()end
S[3615]=function(a,b)a.isBtnAvailable=true a.item=b a.progressBarAdapter:removeTimer()a:setHistoryExpInfo()a:updateValue()end
S[3616]=function(a,b)
a.sweepTimes=a.sweepTimes-b
if a.sweepTimes<0 then a.sweepTimes=0 end
a:refreshUI()
end
S[3617]=function(a,b)
b:setCallBack(function()
b:playArmature("STAND")
b:setCallBack(nil)
end)
b:playArmature("VICTORY")
end
S[3618]=function(a,b)super.ctor(a,b)a.proxy=DecomposeProxy:ins()a:regNote()a:init()end
S[3619]=function(a,b)for c,d in ipairs(a:getAllGiftData())do if(d.level>b)then return d end end end
S[3620]=function(a,b)for c,d in ipairs(a:getFriendData())do if d.uid==b then return d end end return nil end
S[3621]=function(a,b)
if a.dto["btnName"]==b.data["btnName"]then
a:_refreshTimeChange(b.data["num"])
end
end
S[3622]=function(a,b)
if a.dto["btnName"]==b.data["btnName"]then
a:showRedPoint(b.data["state"])
end
end
S[3623]=function(a,b)
if a.guildInfoDtos[b]then
a.guildInfoDtos[b]:dispose()
a.guildInfoDtos[b]=nil
end
end
S[3624]=function(a,b)
if b then
local c=a:getInfoData()
if c then
return c["va_info"][tonumber(b)]
end
end
end
S[3625]=function(a,b)if not b then return end for c,d in pairs(b)do a.achievementList[d.achieveId]=d end end
S[3626]=function(a,b)if not b then return end if a._can_swap_data and a._can_swap_data[b]then a._can_swap_data[b]=nil end end
S[3627]=function(a,b)
if(a._attrPanel)then
a._attrPanel:removeFromParentAndCleanup(true)
a._attrPanel=nil
end
a:createAttribute(b)
end
S[3628]=function(a,b)
local c=GreatSealDragSlotItem:new()
c:setData(b)
c:setAnchorPoint(CCPoint(0,0))
return c
end
S[3629]=function(a,b)local c=TreasureMaterialSlot:new()local d=a.panel:getUIByName(b)c:regUi(d)return c end
S[3630]=function(a,b)
local c=a["dbItem"]["en_id"]
local d=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(c,b)
return d
end
S[3631]=function(a,b)local c={}for d,e in pairs(b)do table.insert(c,e)end return#c end
S[3632]=function(a,b,c)super.ctor(a)a._data=c.data a._cb=c.cb a:initlayout()end
S[3633]=function(a,b,c)super.ctor(a)a._proxy=HunshiTechProxy:ins()a.techDto=c a:dataReady()end
S[3634]=function(a,b,c)super.ctor(a)a._tipType=c.tipType a._cb=c.cb a:initlayout()end
S[3635]=function(a,b,c)super.setData(a,b,c)a._data=b a._index=c a:setStatus()end
S[3636]=function(a,b,c)super.setData(a,b,c)a._data=b a._index=c a:updateCell()end
S[3637]=function(a,b,c)super.setData(a,b,c)a._data=b a._index=c a:updateLayout()end
S[3638]=function(a,b,c)super.setData(a,b,c)a._data=b a:updateCell()a:setUserHead()end
S[3639]=function(a,b,c)super.setData(a,b,c)a._index=c a._data=b a:updateCell()end
S[3640]=function(a,b,c)super.setData(a,b,c)a.data=b a.index=c a:updateCell()end
S[3641]=function(a,b,c)for d,e in ipairs(b)do if c<e[1]then return e[2]end end end
S[3642]=function(a,b,c)for d,e in ipairs(b)do if c<=e[1]then return e[2]end end end
S[3643]=function(a,b,c)for d,e in ipairs(c)do if b<e[1]then return e[2]end end end
S[3644]=function(a,b,c)for d,e in pairs(a.effectNodes)do if e then e:onMapScaling(b,c)end end end
S[3645]=function(a,b,c)if a.slot_id==99999 then a:DragToBag(b,c)else a:DragToSlot(b,c)end end
S[3646]=function(a,b,c)
if a:checkIsHaveData(a._streak_data,b,c)then
return a._streak_data[b][c]
end
end
S[3647]=function(a,b,c)
if b then
a._basePanelLayoutBg:setBackGroundColorOpacity(c or 0)
else
a._basePanelLayoutBg:setBackGroundColorOpacity(c or 180)
end
end
S[3648]=function(a,b,c)if(b)then a.queue=CircularQueue:new()a.queue:init(b,c)end end
S[3649]=function(a,b,c,d)
if b==SuperMapConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a:isShow(false)
else
a:isShow(true)
end
end
S[3650]=function(a,b,...)super.ctor(a,b)a._data=b and b.data or{}a:_initLayout()end
S[3651]=function(a)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_BUILD_LIST_CHANGE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_DOBATTLE_BEGIN)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_DOBATTLE_END)
end
S[3652]=function(a)
a._build_id=nil
a._proxy=nil
a._con_size=nil
a._is_valied=nil
a._red_pos=nil
super.dispose()
end
S[3653]=function(a)
a._curGrade=nil
a._cruPage=nil
a:initLayout()
a:_addTimer()
a:_addNote()
a:panelReady()
end
S[3654]=function(a)
a._is_awake_copy=nil
a._is_national_war=nil
a._is_world_team=nil
a._is_report=nil
a._is_legion_cross=nil
a._is_team_battle_cs=nil
end
S[3655]=function(a)
a._jump_btn:setVisible(false)
a:stopActions()
if a._is_national_war then
a:stopAllActions()
end
a:showFightEndPanel(true)
end
S[3656]=function(a)
a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()+500)
a.lb_cost:setText(a._pageNavigator:getCurrentPage())
end
S[3657]=function(a)a._pageNavigator=nil if a.itemIcon then a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil end super.dispose(a)end
S[3658]=function(a)a.bts=nil a.panel=nil a:removeNote()a.proxy=nil a._isSelect=false a._data=nil end
S[3659]=function(a)a.image_autowash_bg=a.panel:getUIByName"Image_autorewash_bg"a.image_autowash_on=a.panel:getUIByName"Image_autorewash_on"a.label_autowash_des=a.panel:getUIByName"Label_autorewash"end
S[3660]=function(a)
a.panel=g.baseJsonUI:new("UI_login_agreement")
a:addWidget(a.panel)
a:initComp()
a:setBlackBg()
end
S[3661]=function(a)a.proxy:activate(a.item,function()a._effect_util:playSucessEffect("hecheng",0)a:touchChangeGreatSeal()end)end
S[3662]=function(a)
a.tileColorPath=string.format("%s%s",g.resPathConst.superMapColorPath,"tileColor")
a.color_graphs_nodes={}
a.colorHash={}
end
S[3663]=function(a)a:_createArrow(1,a.pl_progress1)a:_createArrow(2,a.pl_progress2)a:_createArrow(3,a.pl_progress3)end
S[3664]=function(a)a:addNoter()a:loadRes()a:initLayout()a:setItem()a:setPage()a:panelReady()end
S[3665]=function(a)
a:loadRes()
a:initlayout()
a:addNoter()
a:initTimer()
a:refreshUI()
a:refreshRedpoint()
end
S[3666]=function(a)
a:loadRes()
a:initlayout()
a:addNoter()
a:refreshUI()
a:refreshRedpoint()
a:panelReady()
end
S[3667]=function(a)
a:loadRes()
a:initlayout()
a:addNoter()
a:refreshUI()
a:updateCurIndex()
a:panelReady()
end
S[3668]=function(a)a:removeNote()a.proxy:clearMap()a.slot:dispose()a:removeFromParentAndCleanup(true)a.proxy=nil end
S[3669]=function(a)
a:removeNoter()
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
super.dispose(a)
end
S[3670]=function(a)g.assetManager:loadRes(string.format("heroProgress/%s",TITLE_FLASH_1))g.assetManager:loadRes(string.format("heroProgress/%s",TITLE_FLASH_2))end
S[3671]=function(a)g.assetManager:loadRes"common/UI_renwushengjinTX_baoshi1"g.assetManager:loadRes"common/UI_chongwushengjinTX_1"g.assetManager:loadRes"common/UI_renwushengjinTX_changjing"g.assetManager:loadRes"common/UI_renwushengjinTX_xingxing"g.assetManager:loadRes"heroStar/tishidianliang"end
S[3672]=function(a)g.assetManager:loadRes"common/wujiangshengji_shengji_down"g.assetManager:loadRes"common/wujiangshengji_shengji_up"g.assetManager:loadRes"common/wjlihuisjTX_renwu"g.assetManager:loadRes"godArm/shenbingtongyongTX_h"g.assetManager:loadRes"godArm/shenbingtongyongTX_j"end
S[3673]=function(a)g.assetManager:removeRes(string.format("heroProgress/%s",TITLE_FLASH_1))g.assetManager:removeRes(string.format("heroProgress/%s",TITLE_FLASH_2))end
S[3674]=function(a)g.assetManager:removeRes"common/UI_renwushengjinTX_baoshi1"g.assetManager:removeRes"common/UI_chongwushengjinTX_1"g.assetManager:removeRes"common/UI_renwushengjinTX_changjing"g.assetManager:removeRes"common/UI_renwushengjinTX_xingxing"g.assetManager:removeRes"heroStar/tishidianliang"end
S[3675]=function(a)g.assetManager:removeRes"common/wujiangshengji_shengji_down"g.assetManager:removeRes"common/wujiangshengji_shengji_up"g.assetManager:removeRes"common/wjlihuisjTX_renwu"g.assetManager:removeRes"godArm/shenbingtongyongTX_h"g.assetManager:removeRes"godArm/shenbingtongyongTX_j"end
S[3676]=function(a)removeNotification(g.noteConst.HEROLEGEND_ON_OPEN_BOOK,a)removeNotification(g.noteConst.HEROLEGEND_CLOSE_BOOK_PANEL,a)removeNotification(g.noteConst.NOTE_BAG_SHOW_RED_POINT,a)end
S[3677]=function(a)
removeNotification(g.noteConst.NOTE_HEROLEGEND_COPY_RED,a)
removeNotification(g.noteConst.NOTE_HEROLEGEND_BOOK_RED_POINT,a)
removeNotification(g.noteConst.NOTE_HEROLEGEND_RAFFLE_RED_POINT,a)
end
S[3678]=function(a)removeNotification(g.noteConst.NOTE_SWAP_SUCCESS,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_NEW,a)end
S[3679]=function(a)
removeNotification(g.noteConst.NOTE_TKCEREMONY_MAIN_PANEL_REFRESH,a)
removeNotification(g.noteConst.NOTE_TKCEREMONY_EXP_CHG,a)
removeNotification(g.noteConst.NOTE_TKCEREMONY_REFRESH_REDP,a)
end
S[3680]=function(a)
removeNotification(g.noteConst.RANKLIST_SELECT_TAB,a)
removeNotification(g.noteConst.RANKLIST_SELECTED_USER,a)
removeNotification(g.noteConst.NOTE_RANKLIST_SELECTED,a)
end
S[3681]=function(a)
super.ctor(a)
a._proxy=ClassicsWarProxy:ins()
a:_initLayout()
a:_initPanel()
a:_addNote()
end
S[3682]=function(a)
super.ctor(a)
a._size=CCSize(110,110)
a:setTouchEnabled(true)
a:setSize(a._size)
end
S[3683]=function(a)super.ctor(a)a.attrMap={}a.titleData={}a.equipTitle={}a.equipAttrTitle={}end
S[3684]=function(a)
super.ctor(a)
a.timer=nil
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:initLayout()
end
S[3685]=function(a)
super.dispose(a)
if not tolua.isnull(a._star)then
a._star:dispose()
a._star=nil
end
end
S[3686]=function(a)
super.initLayout(a)
a.button_union:setVisible(false)
a.encourageRedP:setVisible(false)
a._btn_auto_down:setVisible(false)
end
S[3687]=function(a)
super.initLayout(a)
a.changeBtn:setVisible(false)
a.takeOffBtn:setVisible(false)
a.protecionBtn:setVisible(false)
end
S[3688]=function(a)
super.loadRes(a)
g.assetManager:loadRes(chongwushengxingTX_juanzhou)
g.assetManager:loadRes(hongzhuangTX_xishou)
g.assetManager:loadRes(hongzhuangTX_fire)
end
S[3689]=function(a)
super.removeRes(a)
g.assetManager:removeRes(chongwushengxingTX_juanzhou)
g.assetManager:removeRes(hongzhuangTX_xishou)
g.assetManager:removeRes(hongzhuangTX_fire)
end
S[3690]=function(a)super.unBind(a)g.mainData.herosData:unbindSetter("dataChangeFlag",a)g.mainData.herosData:unbindSetter("num",a)end
S[3691]=function(a)
if a._attrPanel==nil then
a:createAttribute(a._data["attrMap"])
else
a:clearAttrPanel()
a:addAttrPanel()
end
end
S[3692]=function(a)
if a._bg_heros then
for b,c in pairs(a._bg_heros)do
a:removeHeroSprite(c)
end
end
a._bg_heros=nil
end
S[3693]=function(a)
if a._effect_cache then
for b,c in pairs(a._effect_cache)do
c:removeFromParentAndCleanup(true)
end
end
a._effect_cache=nil
end
S[3694]=function(a)if a._info then a._name:setText(a._info.name)a._value:setText(a._info.value)end end
S[3695]=function(a)
if a._timerId~=-1 then
Logger.showInfo("clearTimer---")
g.timerManager:removeTimer(a._timerId)
end
a._timerId=nil
end
S[3696]=function(a)
if a.red_rank>0 or a.red_level>0 or a.gold_rank>0 or a.gold_level>0 then
return true
end
return false
end
S[3697]=function(a)
if a.serverId==g.mainData.userdata.server_id and a.pid==g.mainData.userdata.pid then
return true
end
return false
end
S[3698]=function(a)
if a.timeId==-1 then return end
a.timeId=g.timerManager:removeTimer(a.timeId)
a.timeId=-1
end
S[3699]=function(a)if a.uiAdapter and a.uiAdapter.upToTopLayer then a.uiAdapter:upToTopLayer()end a:_checkRedPoint()super.upToTopLayer(a)end
S[3700]=function(a)
if a:hasIncreaseGold()then
a.price1=a:getCurrentIncreaseGold(a.dbShopItem.increase_array,a.buyNum)+a.basePrice
end
end
S[3701]=function(a)
if a:isUpgradeMaxLv()then return 0 end
return a.dbData.skill_lvUpExp[tonumber(a.curLevel)+1]-a.curExp
end
S[3702]=function(a)if#a.cell_tb>0 then for b,c in ipairs(a.cell_tb)do c:dispose()c=nil end end end
S[3703]=function(a)
local b=a._dataClass._bossChallengeNumInfo
a.lb_remainChallengeNum:setText(b.all-b.used)
a._proxy:funcTip("刷新挑战次数")
end
S[3704]=function(a)
local b=a._spine or a
local c=a:_getDb().scale
if b and c then
b:setScale(c)
end
end
S[3705]=function(a)
local b=a.proxy:getOnHookSortData(a.data.build_info)
a._listViewAdapter:resetData(b)
a._listViewAdapter:centeringContents()
end
S[3706]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_ARM))
a:sortArmItemLower(b)
return b
end
S[3707]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT))
a:sortArmFragment(b)
return b
end
S[3708]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT))
a:sortBrochureFragment(b)
return b
end
S[3709]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_FRAGMENT))
a:sortArmFragment(b)
return b
end
S[3710]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GOD_ANIMAL))
a:sortGodAnimalItemLower(b)
return b
end
S[3711]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT))
a:sortGodAnimalFragment(b)
return b
end
S[3712]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GOD_FRAGMENT))
a:sortGodFragment(b)
return b
end
S[3713]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_HEROFRAGMENT))
a:sortHeroFragment(b)
return b
end
S[3714]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_HERO_LEGEND))
a:sortHeroLegendItem(b)
return b
end
S[3715]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT))
a:sortHeroLegendFragment(b)
return b
end
S[3716]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_PET_FRAGMENT))
a:sortPetFragment(b)
return b
end
S[3717]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT))
a:sortTreasureFragment(b)
return b
end
S[3718]=function(a)local b=g.databaseManager.currentConfigReader:getGemOpenLevel()if g.mainData.userdata.level>=b then return true end return false,b end
S[3719]=function(a)
local b=g.mainData.userdata.vip
if a.vip_level>b then
g.moduleManager.open(g.panelNameConst.vipPanel)
end
end
S[3720]=function(a)
local b=0
for c,d in ipairs(a._signRewardRecord)do
if d.sign then
b=b+1
end
end
return b
end
S[3721]=function(a)
local b=0
local c=a.arm:getArmInfo()
if(c)then
b=c:getMasterLevel(6)
end
return b
end
S[3722]=function(a)local b={}b.beauty_id=a.item.dbItem.id g.moduleManager.open(g.panelNameConst.beautyTokenListPanel,b)end
S[3723]=function(a)
local b={}
b={lang("ui_3936"),lang("translate_1815"),lang("translate_1816"),lang("translate_1817")}
return b
end
S[3724]=function(a)
local b={}
b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,25)end
return b
end
S[3725]=function(a,b)
a._proxy=SuperMapMapProxy:ins()
a.mapScene=b.mapScene
a._priority=b.priority
a:initCpt()
end
S[3726]=function(a,b)
a.gift_data=b:getAllGiftData()
a.progress_level=b.progress_level
a.isActivate=b.isActivate
a:_initGift()
end
S[3727]=function(a,b)
a.gift_data=b:getGiftData()
a.progress_level=b.progress_level
a.isActivate=b.isActivate
a:_initGift()
end
S[3728]=function(a,b)a.item=b.item a.itemData=a.item:getItemData()a:createSpine()a:updateCell()end
S[3729]=function(a,b)
a.list_view_hero_story:setVisible(false)
a.label_hero_story:setText(b.heroInfo[string.format("story%d",1)])
end
S[3730]=function(a,b)
a.proxy.rankTabIndex=b.data
a._lb_des:setVisible(a.proxy.rankTabIndex==3)
a:updateContent()
end
S[3731]=function(a,b)
a.smokeScale=b
if a.bottleState==1 then
a:updateSmoke()
a.effect:playAnimation("daiji",true)
end
end
S[3732]=function(a,b)
g.network:sendMsg("crossGuildWar.getPersonalRankList",function(c)a:upDataSuccessed(c,b)end,{0,50})
end
S[3733]=function(a,b)
g.network:sendMsg("tmCrossGuildWar.getPersonalRankList",function(c)a:upDataSuccessed(c,b)end,{0,50})
end
S[3734]=function(a,b)
super.setTouchPriorityForSelf(a,b)
if a.inputBox then
a.inputBox:setTouchPriority(a:getTouchPriority()-1)
end
end
S[3735]=function(a,b)
super.setTouchPriorityForSelf(a,b)
if a.inputField then
a.inputField:setTouchPriority(a:getTouchPriority()-1)
end
end
S[3736]=function(a,b)
super.setTouchPriorityForSelf(a,b)
if a.inputPage then
a.inputPage:setTouchPriority(a:getTouchPriority()-1)
end
end
S[3737]=function(a,b)
super.setTouchPriorityForSelf(a,b)
if a.mainInputField then
a.mainInputField:setTouchPriority(a:getTouchPriority()-1)
end
end
S[3738]=function(a,b)
if a._member_info and b then
local c=a._member_info["va_reward_type"]
if c and c[b]then
return true
end
end
end
S[3739]=function(a,b)if b then local c={}for d,e in pairs(b)do c[e]=true end return c end end
S[3740]=function(a,b)
if b==BagConsts.BAG_SOUL then
return g.mainData.herosData.heroInfoMap
else
return g.mainData.bagData.bagItemsData[b]
end
end
S[3741]=function(a,b)
if b==nil then return end
a.isCanOperate=b
a.button_back:setTouchEnabled(b)
a.panel_bottle:setTouchEnabled(b)
end
S[3742]=function(a,b)
if b["text"]["expire_time"]then
return b["text"]["expire_time"]<g.timeManager:getServerTime()
end
return false
end
S[3743]=function(a,b)
if not b then
return
end
a._info_data["curr_exp"]=math.max(a._info_data["curr_exp"]-b,0)
end
S[3744]=function(a,b)
local c=a.battleReporteData:getStreakDataByUid(a._city_id,a._round,b)
if c then
return c["streak"]
end
end
S[3745]=function(a,b)local c=a.smTiledMapIns:getMap()return c:convertCoorGToP(b.coor,ccp(0,0),true)end
S[3746]=function(a,b)local c=b.data local d=c.index if c.id==a.id then a:onGet(d)end end
S[3747]=function(a,b)
local c=b["data"]["send_data"]
local d=g.itemConsts.ITEM_TYPE_SPIRIT
a.updateCallback()
a:checkSlots()
end
S[3748]=function(a,b)
local c=g.databaseManager.copyChapterReader:getCopyChapterInfoById(b)
local d,e=next(c.copyIds);
return e;
end
S[3749]=function(a,b)
local c=g.mainData.heroDressData.dressMap
if not c then
return false
end
if c[b]then
return true
end
return false
end
S[3750]=function(a,b)
local c=g.resPathConst.Icon..string.format("%s.png",b["image_bg"])
a.image_page_bg:loadTexture(c)
end
