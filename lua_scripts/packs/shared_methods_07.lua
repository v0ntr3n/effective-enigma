local S=require("packs.init").S
S[4501]=function(a)
local b={}
b["Image_liaotian_bg"]=function()g.moduleManager.open(g.panelNameConst.chatPanel,{channel=g.chatConst.CHAT_TAB_GUILD_CROSS_SERVER})end
return b
end
S[4502]=function(a)
local b={}
for c,d in pairs(a.bagItems)do
table.insert(b,d)
end
table.sort(b,SpiritUtil.sortItem)
return b
end
S[4503]=function(a,b)
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)
a.rewards={}
a.items={}
a.items=b.data.reward
a:resetLayer()
end
S[4504]=function(a,b)
a.fightType=b.type
a.data=b.startData
a._proxy=CleanBattleBossProxy:ins()
super.ctor(a,true)
a:sceneReady()
end
S[4505]=function(a,b)a.isBtnAvailable=true a.item=b a:setHistoryExpInfo()a.itemList=a.item.dbItem.goup_item a:initItem()a:updateValue()end
S[4506]=function(a,b)
a.lastReward=nil
a:initLayout()
a:selectedTabIndex(b)
a:resetBagList()
a:addNoter()
a:addBindable()
a:panelReady()
end
S[4507]=function(a,b)
g.network:sendMsg(g.netConst.CS_RANKLST_PRAISE_INFO,
function(a,c)
g.mainData.praiseData:setPraiseInfoByType(b,a)
end,
{b})
end
S[4508]=function(a,b)
super.ctor(a,b)
a.heroRoles=b.heroRoles
a.gateDto=b.gateDto
a.monsterDto=b.monsterDto
a.monsterSp=b.monsterSp
end
S[4509]=function(a,b)
for c,d in ipairs(b)do
local e=SpiritInfo:new()
e:init(d,c)
a["spirit"][c]=e
end
end
S[4510]=function(a,b)
for c,d in ipairs(b)do
local e=YanWuInfo:new()
e:init(d,c)
a["yanWu"][c]=e
end
end
S[4511]=function(a,b)if a._resourcesUI==nil then a._resourcesUI=ResourcesUI:new()a:addChild(a._resourcesUI)end a._resourcesUI:regInfo(resourcesUIMap[b])end
S[4512]=function(a,b)
if b==nil then return end
a.isCanOperate=b
a.button_back:setTouchEnabled(b)
a.panel_bottle:setTouchEnabled(b)
a.buttonAuto:setTouchEnabled(b)
end
S[4513]=function(a,b)
if not g.festivalManager:isOpen(a:getActivityName())then
if not b then
g.alertSuspend:showAlert(lang("translate_2934"))
end
return false
end
return true
end
S[4514]=function(a,b)
if(a.effect_name_map[b]==nil)then
g.assetManager:loadRes(string.format("common/%s",b))
a.effect_name_map[b]=true
end
end
S[4515]=function(a,b)
if(b)then
return"52f91e",ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))
else
return"ecd7b7",ccc3(0xec,0xd7,0xb7)
end
end
S[4516]=function(a,b)local c=CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()b()end),CCDelayTime:create(1/60)))return c end
S[4517]=function(a,b)
local c=lang("ui_1730")
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HEROESTREASURE)then
return c
end
return(g.timeUtil:getDayTimeStringBySecond(b))
end
S[4518]=function(a,b,c)
super.ctor(a,b)
a._index=c.index
a._maxIndex=c.maxIndex or#HUIGULINKMAP
a._minIndex=c.minIndex or 1
end
S[4519]=function(a,b,c)
super.ctor(a,b)
a._reportList=c.reports
a._atk=c._atk
a._def=c._def
a:_initLayout()
end
S[4520]=function(a,b,c)
super.ctor(a,b)
a:loadRes()
a:initPanel()
a:setDataToUI()
a:regNote()
a:setOutSideClose(true)
end
S[4521]=function(a,b,c)
super.setData(a,b,c)
a.data=b
a.index=c
a.callBack=a.data.callBack
a:updateCell()
end
S[4522]=function(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.armExtMain,{a._data})
end
end
S[4523]=function(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.godArmMainPanel,{a._data})
end
end
S[4524]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getAllGold()a:_showNumberAction(a._numLbl,d,"",c)end
S[4525]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getStarSoulCoin()a:_showNumberAction(a._numLbl,d,"",c)end
S[4526]=function(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("DisCountItemCell")
if d~=nil then
return d
end
d=DisCountItemCell:new()
d:setCellType("DisCountItemCell")
return d
end
S[4527]=function(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("HeroUnionItem")
if d~=nil then
return d
end
d=a:_creatHeroUnionItem()
d:setCellType("HeroUnionItem")
return d
end
S[4528]=function(a,b,c)
local d=a.listViewAdapter:getCellByCellTypeFromPool("LittleAssistantSweepCellItem")
if d~=nil then
return d
end
d=LittleAssistantSweepCellItem:new()
d:setCellType("LittleAssistantSweepCellItem")
return d
end
S[4529]=function(a,b,c)local d={}if b and c then for e=b,c do d[e]=a._arm:getLevelTotalProgressExp(e)end end return d end
S[4530]=function(a,b,c)local d={}if b and c then for e=b,c do d[e]=a._arm:getLevelTotalReinforceExp(e)end end return d end
S[4531]=function(a)
a.Image_personRed:setVisible(g.mainData.superMapTaskData:getSuperMapTaskRpStateByType(1))
a.Image_teamRed:setVisible(g.mainData.superMapTaskData:getSuperMapTaskRpStateByType(2))
a:setAllBtnState()
end
S[4532]=function(a)a._is_send=false a:unregGuide()a:removeNote()a.proxy:clearMap()a.iconsTb={}a:removeFromParentAndCleanup(true)a.proxy=nil end
S[4533]=function(a)
a._lb_level:setText(" ")
a._lb_next_level:setText(" ")
a._lb_cost:setText(" ")
if a._list_adapter then
a._list_adapter:resetData({})
end
end
S[4534]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,nil,160,20,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
end
S[4535]=function(a)
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.ListView_reward,nil,80,16,1)
a._listViewRewardAdapter:regCellCreater(a.cellCreaterRewardFunc,a)
end
S[4536]=function(a)
a._listViewUserAdapter=ListViewWithBaseCellAdapter:new()
a._listViewUserAdapter:regUI(a.ListView_reward,nil,80,5,1)
a._listViewUserAdapter:regCellCreater(a.cellCreater,a)
end
S[4537]=function(a)
a._panel=nil
a._data=nil
a._proxy=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
S[4538]=function(a)
a._proxy:sendGetBoxReward(a._chapterDto.id,a._box_index,function()
local b=a._call_back
a:close()
if b then
b()
end
end)
end
S[4539]=function(a)
a.image_xuanzhong:setVisible(true)
if a.callBack and type(a.callBack)=="function"then
a.callBack(a.data.curQuality,a.data.hasNum)
end
end
S[4540]=function(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
a._listView:dispose()
a._tabButtonList:dispose()
super:dispose()
end
S[4541]=function(a)
a:removeTime()
a.timeId=g.timerManager:addTimer(1,function()a:onTimer()end,function()a:onTimerComplete()end,0)
end
S[4542]=function(a)
for b,c in ipairs(g.mainData.heroFormationData["arming"])do
local d=c:getArm(7)
if(d==nil)then
return false
end
end
return true
end
S[4543]=function(a)if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a.proxy=nil a.currentData=nil a:unregNoter()super.dispose(a)end
S[4544]=function(a)
if a.data.bSelect then
a.data.bSelect=false
a.selectImg:setVisible(false)
else
a.data.bSelect=true
a.selectImg:setVisible(true)
end
end
S[4545]=function(a)if a.item.dbItem.lh_id then a.godArmArmatrueView:addLihui(a.item.dbItem.lh_id)else a.godArmArmatrueView:addArmature(a.item.dbItem.motion_id)end end
S[4546]=function(a)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_3K_CELEBRATION_CONFIG)then
g.moduleManager.open(g.panelNameConst.activity3KCelebrationPanel)
else
g.alertSuspend:showAlert(lang("ui_1343"))
end
end
S[4547]=function(a)
if(a._item)then
a._item:dispose()
a._item:removeFromParentAndCleanup(true)
a._item=nil
a._itemW,a._itemH=0,0
end
end
S[4548]=function(a)local b=a._arm:getProgressAttrMapTemp(a._cur_level)local c=a:getNeedAttData(b)or{}if a._list_att_adapter then a._list_att_adapter:resetData(c)end end
S[4549]=function(a)
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=b["free_life_item"][1][2]
return g.mainData.bagData:getNumByTempId(c),c
end
S[4550]=function(a)
local b=g.databaseManager.currentConfigReader:getRebirthItemLimit()
for c,d in ipairs(b)do
if a._data.dbItem.id==d then
return true
end
end
return false
end
S[4551]=function(a)
local b=function()a:_timerCallBack()end
b()
a._trrigeTimer=g.timerManager:addTimer(1,b,finishTime,0,nil,nil,0)
end
S[4552]=function(a)
local b=0
for c in pairs(a.entities)do
b=b+1
end
return{
poolSize=#a.entityPool,
activeSize=b,
maxPoolSize=a.poolSize
}
end
S[4553]=function(a)
local b={}
b["Image_iconBg2"]=function()
end
b["Panel_dianji"]=function()
a:playFightReport({fightReportId=a.data.ReportId})
end
return b
end
S[4554]=function(a)local b={}for c,d in pairs(a.bagHeroLegendMap)do if b[d.templateId]==nil then b[d.templateId]=true end end return b end
S[4555]=function(a,b)
g.rewardManager:addRewardsByFixTb(b.data._rewardData,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.data._rewardData)
a:updateLayer()
end
S[4556]=function(a,b)pcall(function()if a.arm and a.arm:getHeroInfo()and FormationTipUtil and FormationTipUtil.showFcTip then FormationTipUtil:showFcTip()end end)a.isBtnClickValid=true end
S[4557]=function(a,b)for c,d in ipairs(a:getAllGodAnimalsData())do if d.dbItem.id==b or d.dbItem.prototype==b then return true end end return false end
S[4558]=function(a,b)
for c=1,3 do
if c==b then
a.funcBtn[c]:setVisible(true)
else
a.funcBtn[c]:setVisible(false)
end
end
end
S[4559]=function(a,b)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_68)==false)then
return false
end
return a:_getPositionHaveSpiritToFit(b)or a:_getPositionHaveSpiritToProgress(b)
end
S[4560]=function(a,b)local c,d local e=b-a.itemMax1 if e<0 then c=b d=0 else c=a.itemMax1 d=e end return c,d end
S[4561]=function(a,b)
local c,d=b["data"][1],b["data"][2]
if(d)then
a:checkSlots()
else
a:slotClear()
end
end
S[4562]=function(a,b)
local c=a.userSelfInfo.BaseUserInfo.Uid
local d=b.data.dto
if d.AtkUid==c or d.DefUid==c then
a:refreshItem()
end
end
S[4563]=function(a,b)local c=g.databaseManager.affixReader:getRowById(b[1]).display_name local d=b[2]return string.format(lang"shen_10",d,c)end
S[4564]=function(a,b)local c=g.databaseManager.affixReader:getRowById(b[1]).display_name local d=b[2]return string.format(lang"shen_9",d,c)end
S[4565]=function(a,b)
local c=g.databaseManager.copyReader:getRowById(b)
local d=c["star_number"]
local e=a:getStronghStarNumById(b)
if e>=d then
return true
end
end
S[4566]=function(a,b)local c={}for d,e in ipairs(b)do c[d]={reward=e,type=1,max=#b}end return c end
S[4567]=function(a,b)
local c={}
for d,e in pairs(a:getBagMapByBagType(b))do
table.insert(c,e)
end
a:sortBingFuFragmentBagData(c)
return c
end
S[4568]=function(a,b,c)
a.id=b.id
a.curLevel=c.level or 0
a.curExp=c.curExp or 0
a.dbData=b
a:initAttrDto()
end
S[4569]=function(a,b,c)
c=tonumber(c)
local d=c
local e="exp_"..d
local f=tonumber(a:_getConfigById(b)[e])
return f or 0
end
S[4570]=function(a,b,c)
super.ctor(a)
a.id=c["id"]
a.level=c["level"]or 0
a:initLayout()
a:setOutSideClose(true)
end
S[4571]=function(a,b,c)
super.ctor(a,b)
a._proxy=WorldChampionProxy:ins()
a._state=c.state
a:_initLayout()
a:setOutSideClose(true)
end
S[4572]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c
a.proxy=ArmColorGoldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[4573]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c
a.proxy=ArmTrayGoldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[4574]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c
a.proxy=AwakeGildGoldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[4575]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c
a.proxy=BrochureProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[4576]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c
a.proxy=GodAnimalProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[4577]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c
a.proxy=GodArmProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[4578]=function(a,b,c)
super.ctor(a,b,c)
a.proxy=BrochureUpgradeProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
S[4579]=function(a,b,c)super.ctor(a,b,c)a.proxy=GreatSealProxy:ins()a.proxy:checkDataAvialable(function()a:dataReady()end)end
S[4580]=function(a,b,c)
super.setData(a,b,c)
a.dto=b
a.index=c
a:initCell()
a:updateCell()
a:setReNodeState()
end
S[4581]=function(a,b,c)
super.setData(a,b,c)
a:clearData()
a._data=b
a._index=c
a._icon_type=nil
a:updateCell()
end
S[4582]=function(a,b,c)for d,e in ipairs(b)do local f,g=e[1],e[2]a:_addAttr(f,g,c)end end
S[4583]=function(a,b,c)for d,e in ipairs(b)do local f,g=e[1],e[2]a:_addOutput(f,g,c)end end
S[4584]=function(a,b,c)
if a.strongh_info then
local d=a.strongh_info[b]
if d then
if d["get_reward"]:getBitValueByIndex(c)==1 then
return true
end
end
end
end
S[4585]=function(a,b,c)
if b==0 then return 0 end
local d="local data;%s;return data"
d=string.format(d,b)
local e=loadstring(d)()or 0
return e
end
S[4586]=function(a,b,c)
if not b then
return
end
if c then
a._img_enemy_info:setVisible(false)
else
a._img_my_info:setVisible(false)
end
a:updateDeathHead(b,c)
end
S[4587]=function(a,b,c)local d=HeroFormationInfo:new()d:init(b)FormationProxy.heroFormationInfo=d g.moduleManager.open(g.sceneNameConst.formationSceneOther,nil,true)end
S[4588]=function(a,b,c,d)g.alertSuspend:showAlert(lang"friend_39",0,2)g.mainData.friendData:removeBlackPlayer(d)sendNotification(g.noteConst.FRIEND_DEL_BLACK_FRIEND,d)end
S[4589]=function(a,b,...)
super.ctor(a,b,...)
a._proxy=LegionBattleProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
S[4590]=function(a)
a.Panel_highest:setVisible(true)
a.Panel_exp:setVisible(false)
a.Panel_open:setVisible(false)
a.ProgressBar_38:setVisible(false)
a.Image_schedule_bg:setVisible(false)
end
S[4591]=function(a)
a._bgSprite:dispose()
a._bgSprite:removeFromParentAndCleanup(true)
a._road:dispose()
a._road:removeFromParentAndCleanup(true)
a:addSubComp()
a:normalBtnHandler()
end
S[4592]=function(a)
a.elite_max_layer=a.elite_max_layer+1
local b=a:createNewEliteData(#a.eliteData+1)
if b then
a.eliteData[#a.eliteData+1]=b
end
end
S[4593]=function(a)a.mSlot1=a:creatMaterialSlot"Image_cost1"a.mSlot2=a:creatMaterialSlot"Image_cost2"a.mSlot3=a:creatMaterialSlot"Image_cost3"a.mSlot4=a:creatMaterialSlot"Image_cost4"a.mSlot5=a:creatMaterialSlot"Image_cost5"end
S[4594]=function(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_information3")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[4595]=function(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_informationcell_suit")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[4596]=function(a)
a.typeFun={}
a.typeFun[1]=function(b)a:chllagePve()end
a.typeFun[2]=function(b)a:chllagePvP()end
end
S[4597]=function(a)a:addArmRedIcon()a:addGodRedIcon()a:addHeroRedIcon()a:addAwakeRedIcon()a:addPetRedIcon()a:addBrochureRedIcon()a:addComposeRedIcon()a:addGodAnimalRedIcon()end
S[4598]=function(a)
a:loadRes()
a.Panel_effectbg=a.panel:getUIByName("Panel_effectbg")
g.uiEffectUtil:playArmature("firstrideTX_readyBg",nil,ccp(0,0),0,a.Panel_effectbg)
end
S[4599]=function(a)a:refreshData(a._tb.copyChapterId)local b,c=a:getRoadJumpPercent()a:jumpToPercentBothDirection(b,c)a:updateJumpButton()a._tb.copyId=nil end
S[4600]=function(a)
a:refreshData(a._tb.copyChapterId)
local b,c=a:getRoadJumpPercent()
a:jumpToPercentBothDirection(b,c)
a:updateNextButton()
a._tb.copyId=nil
end
S[4601]=function(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._normalRewardIcon)
a._normalRewardIcon=nil
a._proxy:clearWidgetTable(a._advancedRewardIcon)
a._advancedRewardIcon=nil
super:dispose()
end
S[4602]=function(a)
a:setBlackBg()
a.panel=g.baseJsonUI:new("UI_heroEncourage_panel")
a:addWidget(a.panel)
a:initComp()
a:regNote()
a:loadRes()
end
S[4603]=function(a)
g.assetManager:loadRes(xingongnengkaiqi_zi)
g.assetManager:loadRes(xingongnengkaiqi_guangzhuan)
g.assetManager:loadRes(xingongnengkaiqi_guangzhuan1)
g.assetManager:loadRes(xingongnengkaiqi_baoguang)
g.assetManager:loadRes(xingongnengkaiqi_huxi)
end
S[4604]=function(a)
g.assetManager:loadRes(xingxing)
g.assetManager:loadRes(caidaiguang)
g.assetManager:loadRes(guang)
g.assetManager:loadRes(jiantou)
g.assetManager:loadRes(bao)
end
S[4605]=function(a)
g.assetManager:loadRes("decompose/baowuhecheng_fazhen_1")
g.assetManager:loadRes("decompose/baowuhecheng_languang_1")
g.assetManager:loadRes("common/baowuzhihuanTX_A")
g.assetManager:loadRes("common/baowuzhihuanTX_B")
g.assetManager:loadRes("common/zhihuanjiantou")
end
S[4606]=function(a)
g.assetManager:removeRes(xingongnengkaiqi_zi)
g.assetManager:removeRes(xingongnengkaiqi_guangzhuan)
g.assetManager:removeRes(xingongnengkaiqi_guangzhuan1)
g.assetManager:removeRes(xingongnengkaiqi_baoguang)
g.assetManager:removeRes(xingongnengkaiqi_huxi)
end
S[4607]=function(a)
g.assetManager:removeRes(xingxing)
g.assetManager:removeRes(caidaiguang)
g.assetManager:removeRes(guang)
g.assetManager:removeRes(jiantou)
g.assetManager:removeRes(bao)
end
S[4608]=function(a)
g.assetManager:removeRes("decompose/baowuhecheng_fazhen_1")
g.assetManager:removeRes("decompose/baowuhecheng_languang_1")
g.assetManager:removeRes("common/baowuzhihuanTX_A")
g.assetManager:removeRes("common/baowuzhihuanTX_B")
g.assetManager:removeRes("common/zhihuanjiantou")
end
S[4609]=function(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_NEW,a)removeNotification(g.noteConst.HERO_DEL,a)removeNotification(g.noteConst.NOTE_REFINERY_COLLECT,a)end
S[4610]=function(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.NOTE_GREATSEAL_ICON_SELECTED,a)removeNotification(g.noteConst.NOTE_ADD_GREATSEAL_OK,a)removeNotification(g.noteConst.NOTE_REMOVE_GREATSEAL_OK,a)end
S[4611]=function(a)
removeNotification(g.noteConst.NOTE_CROSSGUILDWAR_RNTER_REFRESH,a)
removeNotification(g.superMapConst.CC_NOTI_GAME_OVER,a)
removeNotification(g.superMapConst.CC_NOTE_MAP_TASK_RP,a)
removeNotification(g.superMapConst.CC_NOTE_REFRESH_ONHOOK_RED,a)
end
S[4612]=function(a)
removeNotification(g.noteConst.PLAYER_TITLE_EQUIP_CHG,a)
removeNotification(g.noteConst.PLAYER_TITLE_TITLE_DATA_CHG,a)
removeNotification(g.noteConst.PLAYER_TITLE_ACTIVATE_ATTR_CHG,a)
removeNotification(g.noteConst.PLAYER_TITLE_REDP_CHG,a)
end
S[4613]=function(a)
removeNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a)
removeNotification(g.superMapConst.CC_PUSH_MARCH_CHANGE,a)
removeNotification(g.superMapConst.CC_NOTE_NETWORKCLOSED,a)
removeNotification(g.noteConst.NETWORK_CLOSE,a)
end
S[4614]=function(a)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._rank=-1
a._listView=nil
a:initCellUI()
end
S[4615]=function(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a.tabName={lang("ui_2645"),lang("ui_2643"),lang("translate_3771")}
a:init()
end
S[4616]=function(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a.tabName={lang("ui_2645"),lang("ui_2643"),lang("ui_2958")}
a:init()
end
S[4617]=function(a)
super.ctor(a)
g.mainData.superMapData:resetState()
a.proxy=a:getProxy()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
S[4618]=function(a)
table.sort(a.legionInfo or{},function(a,b)
return tonumber(a.fight_force)>tonumber(b.fight_force)
end)
return a.legionInfo or{}
end
S[4619]=function(a)
for b,c in ipairs(a.stronghTb)do
if c:getParent()then
c:dispose()
c:removeFromParentAndCleanup(true)
a.stronghTb[b]=nil
end
end
end
S[4620]=function(a)if a._autoBusy then local b=a:_getNowSec()if(b-(a._autoBusySince or 0))>=1.0 then a._autoBusy=false a._autoBusySince=0 end end end
S[4621]=function(a)
if a._enterState==a._dataClass.STATE_NORMAL then
a._proxy:funcTip("阶段1结束")
else
a._proxy:funcTip("活动结束")
g.alertSuspend:showAlert(lang("translate_3861"))
end
end
S[4622]=function(a)
if a._hero_armature then
a._hero_armature:removeFromParentAndCleanup(true)
a._hero_armature=nil
end
if a._hero_motion_id then
g.assetManager:removeHeroRes(a._hero_motion_id)
end
a._hero_motion_id=nil
end
S[4623]=function(a)if a.red_gold_effect_bg then a.red_gold_effect_bg:removeFromParentAndCleanup(true)a.red_gold_effect_bg=nil end a.armBg=nil a:removeRes()a:removeNote()super.dispose(a)end
S[4624]=function(a)if g.mainData.userdata.level>=8 and g.mainData.userdata.level<=9 then if g.mainData.bagData:checkSoulPoint()==true then return true end end return false end
S[4625]=function(a)if not a._numLbl then return end local b=g.mainData.actEightYearsData.luckEggData:getTicket()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4626]=function(a)if not a._numLbl then return end local b=g.mainData.actEightYearsData.turnTableData:getWheelTicket()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4627]=function(a)
if not(a.item and a.item.formationBind)then
return 0
elseif a.item:isUpDarkGold()then
return a.item.darkGoldGiftAttrMap[146]or 0
else
return 0
end
end
S[4628]=function(a)
if(HeroProxy:ins():isCanEnterHeroUpgrade(a.heroInfo,true))then
g.moduleManager.open(g.panelNameConst.heroUpgradePanel,a.heroInfo)
a:close()
end
end
S[4629]=function(a)
local b=SuperMapRanklistSelfNormalItem
local c=ccp(0,0)
a._panel_myrank_item=b:new()
a._panel_myrank_item:setPosition(c)
a._panel_myrank:addChild(a._panel_myrank_item)
end
S[4630]=function(a)
local b=a._proxy:getRemoveIndex()
a._apply_list=a._proxy:getApplyList()
if a._list_adapter then
a._list_adapter:removeDataAt(b)
end
a:updateTypeLayer()
end
S[4631]=function(a)
local b=a._proxy:getRemoveIndex()
a._member_list=a._proxy:getMemberList()
if a._list_adapter then
a._list_adapter:removeDataAt(b)
end
a:updateTypeLayer()
end
S[4632]=function(a)
local b=a.arm.route
local c=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,a.ArmPurpleGoldConst["IMG_ROUTE_"..b])
a.imgType:loadTexture(c)
end
S[4633]=function(a)local b=a.proxy:getItemTbByBagType(BagConsts.BAG[a.tabButtons.currentBtn:getTag()])a:emptyStatus(#b>0)a:updateGridStatus()return b end
S[4634]=function(a)
local b=a.titleType
for c,d in ipairs(a.tabBtns)do
if b==c then
d:setZOrder(70)
else
d:setZOrder(70-c)
end
end
end
S[4635]=function(a)
local b=g.mainData.collectionData:refreshDressRp()
if not a._leftRed then
a._leftRed=b
end
a._image_dressRed:setVisible(g.mainData.collectionData:refreshDressRp())
end
S[4636]=function(a)
local b=g.mainData.collectionData:refreshPierreRp()
if not a._rightRed then
a._rightRed=b
end
a._image_pierreRed:setVisible(g.mainData.collectionData:refreshPierreRp())
end
S[4637]=function(a)
local b=g.mainData.collectionData:refreshPloyRp()
if not a._rightRed then
a._rightRed=b
end
a._image_ployRed:setVisible(g.mainData.collectionData:refreshPloyRp())
end
S[4638]=function(a)
local b=g.mainData.userdata.hero_partner_num_max
for c=1,b do
local d=string.format("slot_%s",c)
a[d]=a:_creatSlot(c)
end
end
S[4639]=function(a)
local b={}
b["Button_cancel"]=function()a:close()end
b["Button_confirm"]=function()a._callBack()a:close()end
return b
end
S[4640]=function(a)
local b={}
for c,d in ipairsByKey(a.skillMap)do
if a.progress_level<c then
table.insert(b,{c,d})
end
end
return b
end
S[4641]=function(a)
local b={}
for c,d in pairs(a.giftMap_progress2)do
table.insert(b,{type=1,gift_id=d,level=c})
end
return b
end
S[4642]=function(a)
local b={}
for c=1,HeroConst.FORMATION_HERO_MAX do
local d=a:getHeroInfo(c)
if(d)then
table.insert(b,d)
end
end
return b
end
S[4643]=function(a,b)
a.cur_index=b
a._listViewAdapter:jumpToIndex(1)
local c=a.proxy:getTaskListByTargetType(b)
a:sortByPriority(c)
a._listViewAdapter:resetData(c)
end
S[4644]=function(a,b)
a.heroInfo=b
a.item_list={}
a.listView:removeAllItems()
a:setHeroInfo(b)
a.listView:refreshView()
a.listView:jumpToTop()
end
S[4645]=function(a,b)super.ctor(a,b)a.iconsTb={}a.proxy=DecomposeProxy:ins()a:regNote()a:init()a:initSlot()end
S[4646]=function(a,b)
if a.routeDict[b]then
a.routeDict[b]:dispose()
a.routeDict[b]:removeFromParentAndCleanup(true)
a.routeDict[b]=nil
end
end
S[4647]=function(a,b)if not a._numLbl then return end local c=g.mainData.userdata:getCrossGuildCoin()c=g.util.dealNumToWanStr(c)a._numLbl:setText(c)end
S[4648]=function(a,b)if not a._numLbl then return end local c=g.mainData.userdata:getDevilCoin()c=g.util.dealNumToWanStr(c)a._numLbl:setText(c)end
S[4649]=function(a,b)if not a._numLbl then return end local c=g.mainData.userdata:getSoaringCoin()c=g.util.dealNumToWanStr(c)a._numLbl:setText(c)end
S[4650]=function(a,b)
if(a._resourcesUI==nil)then
a._resourcesUI=ResourcesUI:new()
a:addChild(a._resourcesUI)
end
a._resourcesUI:regInfo(resourcesUIMap[b])
end
S[4651]=function(a,b)
if(a.armUnionMap==nil)then
a.armUnionMap={}
end
local c=a["arming"][b]
a.armUnionMap[b]=c:getTidArmMap()
end
S[4652]=function(a,b)
local c=a.sx
if b then
c=a.sx-400
end
g.uiEffectUtil:playMoveTo(a,1,10,ccp(c,a.sy))
end
S[4653]=function(a,b)
local c=a:getAllOpenedChapters()or{}
for d,e in ipairs(c)do
if tonumber(e)==tonumber(b)then
return true
end
end
return false
end
S[4654]=function(a,b)
local c=b.data
local d=c.id
local e=c.num
if c.flag=="ActivityDiscountCell"then
a.proxy:shopBuy(d,0,e)
end
end
S[4655]=function(a,b)
local c=g.databaseManager.superMapBuilderReader:getRowById(b).build_type
if(not c)then
Logger.showFatal(string.format("id为 %s 的cell没有找到对应的 cell_type",b))
return
end
return c
end
S[4656]=function(a,b)
local c=g.localDataManager:getNumber(string.format("%s%s","activity",b))
if not c then
c=0
end
return c<g.timeManager:getServerTime()
end
S[4657]=function(a,b)
local c={}
for d,e in pairs(a._itemsData)do
if e.GuildId==b then
table.insert(c,e.BuildId)
end
end
return c
end
S[4658]=function(a,b,c)
a.moreDto={}
a.moreDto["left"]=a:setMoreDataDto(b)
if c then
a.moreDto["right"]=a:setMoreDataDto(c)
end
end
S[4659]=function(a,b,c)
super.ctor(a)
a._proxy=ActEightYearsProxy:ins()
a._dataClass=g.mainData.actEightYearsData.baseData
a._listView=nil
a:dataReady()
end
S[4660]=function(a,b,c)
super.ctor(a)
a._proxy=ActEightYearsProxy:ins()
a._dataClass=g.mainData.actEightYearsData.shopData
a._listView=nil
a:dataReady()
end
S[4661]=function(a,b,c)
super.ctor(a)
a.proxy=NationalWarProxy:ins()
a.data=c
a:setOutSideClose(true)
a:initLayout()
a:refreshUI()
end
S[4662]=function(a,b,c)super.ctor(a)a:loadRes()a._info=c a:initLayout()a:updateValue()a:playPanelEffect()a:playLabelEffect()end
S[4663]=function(a,b,c)
super.ctor(a,b,c)
a._data=c.data
a._cb=c.cb
a._chapter_id=c.chapter_id
a:init()
end
S[4664]=function(a,b,c)
super.ctor(a,b,c)
a.proxy=ManPVPProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[4665]=function(a,b,c)
super.ctor(a,b,c)
a:setSize(CCSize(90,90))
a.armature=nil
a.data=nil
a:initLayout()
end
S[4666]=function(a,b,c)
super.setData(a,b,c)
a:regNote()
a._data=b
a:setCellInfo(b)
a:initSelected()
a:selectedStatus()
end
S[4667]=function(a,b,c)if b and c then local d=g.databaseManager.heroDestintyReader:getHeroDestinyUpCostId(b)local e=g.databaseManager.levelUpCostReader:getDataByIdAndLevel(d,c)return e end end
S[4668]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getAwakeArmCoin()a:_showNumberAction(a._numLbl,d,"",c,true)end
S[4669]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getCopper()a:_showNumberAction(a._numLbl,d,"",c,true)end
S[4670]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getCrossBattleCoin()a:_showNumberAction(a._numLbl,d,"",c,true)end
S[4671]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getGodAnimalCoin()a:_showNumberAction(a._numLbl,d,"",c,true)end
S[4672]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getGodAnimalExploreCoin()a:_showNumberAction(a._numLbl,d,"",c,true)end
S[4673]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getGodArmCoin()a:_showNumberAction(a._numLbl,d,"",c,true)end
S[4674]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getLordwarCoin()a:_showNumberAction(a._numLbl,d,"",c,true)end
S[4675]=function(a,b,c)
local d=a._itemTypes[b]
if(not d)then
Logger.showFatal("没有找到这种类型的放置物item 类型为 "..b)
return
end
local e=d:new(c)
return e
end
S[4676]=function(a,b,c)
local d=a.dbShopItemReader and a.dbShopItemReader[b]
if d==nil then
local dbm=(TMContext and TMContext.isActive and TMContext.isActive()and g.databaseManager_TM)or g.databaseManager
d=dbm and(dbm.normalGoodsReader or dbm.goodsReader)
end
return d and d:getRowById(c)or nil
end
S[4677]=function(a,b,c)
local d=false
if b and next(b)then
for e,f in pairs(b)do
if c==e then
d=true
break
end
end
end
return d
end
S[4678]=function(a,b,c)
local d=function(b,d)a:onSendCommand(b,d,c)end
network:ins():sendMsg("console.execute",d,{b})
end
S[4679]=function(a,b,c,d)if b~=nil and a.relationTipsTab[b.rs]~=nil then a.relationTipsTab[b.rs]()end if d then d()end end
S[4680]=function(a,b,c,d,e)if b=="ok"then g.mainData.friendData:addTodayPresentUids(e)if d then d()end else a:_seqPresentEnergyForList(e,d)end end
S[4681]=function(a)
a._proxy:getPromotionInfo(function()
a:_initLayout()
a:setDefaultSelect()
a:_freshPanel()
a:_addNote()
a:addTimer()
a:panelReady()
end)
end
S[4682]=function(a)
a._proxy:getPromotionInfo(function()
a:_initLayout()
a:setDefaultSelect()
a:_initPanel()
a:_addNote()
a:freshHeroItem()
a:panelReady()
end)
end
S[4683]=function(a)a._resourcesUI=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo{g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}a:addChild(a._resourcesUI)end
S[4684]=function(a)
a.image_xuanzhong:setVisible(true)
if a.callBack and type(a.callBack)=="function"then
a.callBack(a.data.dbData.id,a.data.dbData)
end
end
S[4685]=function(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_list")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:setOutSideClose(true)
a:regNote()
end
S[4686]=function(a)a:clearCellAttrs()a.panel:removeFromParentAndCleanup(true)a.proxy=nil a:removeRes()a:removeNote()a.progressBarAdapter:removeTimer()super.dispose(a)end
S[4687]=function(a)g.assetManager:removeSpriteFrameByName"UI_cuplicate"a:removeBindable()if a._effectSoundId then AudioEngine.stopEffect(a._effectSoundId)a._effectSoundId=nil end a:removeRes()super.dispose(a)end
S[4688]=function(a)
if a._guideDto and a._guideDto.subFlag==4 then
a:setMovedEnabledOfGuide(true)
a._listViewAdapterReward:setTouchMovedEnabled(true)
a._listViewAdapter:setTouchMovedEnabled(true)
end
a._guideDto=nil
end
S[4689]=function(a)
if a._items and next(a._items)then
for b,c in ipairs(a._items)do
if c then c:removeFromParentAndCleanup(true)end
end
end
a._items=nil
end
S[4690]=function(a)if a.panel and not a.panel:isVisible()then return end a:updateGift()local b=a:checkIsMax()a:setCost(b)a:updateLevelView(b)end
S[4691]=function(a)
if a.sprite then
a.sprite:dispose()
a.sprite=nil
end
a.panel=nil
a.proxy=nil
a.effectBtn:dispose()
super.dispose(a)
end
S[4692]=function(a)
if g.mainData.legionCrossServerData:getGuildID()then
g.moduleManager.open(g.sceneNameConst.legionCrossServerScene,nil,true)
else
g.moduleManager.open(g.panelNameConst.legionCrossServerJoinPanel)
end
end
S[4693]=function(a)
if g.mainData.legionData:getGuildID()then
g.moduleManager.open(g.sceneNameConst.legionScene,nil,true)
else
g.moduleManager.open(g.panelNameConst.legionJoinPanel)
end
end
S[4694]=function(a)
if not g.mainData.soaringCopyData:checkIsOpen()then
g.alertSuspend:showAlert(lang("translate_3334"))
return
end
g.moduleManager.open(g.sceneNameConst.soaringCopyScene,nil,true)
end
S[4695]=function(a)
if(a.formationPos)then
local b=g.mainData.heroFormationData:getArmInfo(a.formationPos)
return b:getSuitArm(a["dbItem"]["suit_id"])
end
return{},0
end
S[4696]=function(a)
if(a:isProgressLimit()or a["dbItem"]["is_able_progress"]~=1)then
return 0
end
local b=a["dbItem"]["progress_copper_cost"][a.progress_level+1]
return b
end
S[4697]=function(a)
local b=ImageView:create()
local c=string.format("%sicon/%s.png",g.resPathConst.GameImage,a.after_item.dbItem.large_pic or"yanwu/yanwu_gongji")
b:loadTexture(c)
return b
end
S[4698]=function(a)
local b=ImageView:create()
local c=string.format("%sicon/%s.png",g.resPathConst.GameImage,a.item.dbItem.large_pic or"yanwu/yanwu_gongji")
b:loadTexture(c)
return b
end
S[4699]=function(a)
local b=a.dbItem.star_grow_type
local c=g.databaseManager.ployStarReader:getRowById(a.progress_level)
local d=c["star_"..b]
return g.attrUtil:getAttrMap(d)
end
S[4700]=function(a)local b=a.item:getLastRealWashId(a.attr_index)if b then a.proxy:sendGodArmRealWashSave(a.item,a.attr_index,function()a:onWashSaveFinish()end)end end
S[4701]=function(a)local b=a.select_oneKeyIndex_map[a.attr_index]if b then a.select_oneKeyIndex_map[a.attr_index]=nil else a.select_oneKeyIndex_map[a.attr_index]=true end a:updateOneKeyIndex()end
S[4702]=function(a)local b=g.databaseManager.copyReader:getRowById(a._copyId)local c=b.show_loops or{}local d=a:groupDropTb(c)a._drop_adapter:resetData(d)end
S[4703]=function(a)
local b=require(g.panelNameConst.reconnectPanel):new()
b:setTouchPriority(-99999)
g.layerManager.loadingLayer:addChild(b)
a._proxy.network:close()
end
S[4704]=function(a)
local b=require(g.panelNameConst.reconnectPanel):new()
b:setTouchPriority(-99999)
g.layerManager.loadingLayer:addChild(b)
a.proxy.network:close()
end
S[4705]=function(a)
local b={}
b["Button_click"]=function(...)
if g.mainData.actBattlePassData.passId==0 then
g.moduleManager.open(g.panelNameConst.actBattlePassChoosePanel)
end
end
return b
end
S[4706]=function(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_hunshi_slot%s",c)b[d]=function()a:onTouchSlot(c)end end return b end
S[4707]=function(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_hunyu_slot%s",c)b[d]=function()a:onTouchSlot(c)end end return b end
S[4708]=function(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_slot%s",c)b[d]=function()a:onTouchSlot(c)end end return b end
S[4709]=function(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_spirit%s",c)b[d]=function()a:onTouchSlot(c)end end return b end
S[4710]=function(a,b)
a._loadMotionMap=a._loadMotionMap or{}
if(a._loadMotionMap[b]==nil)then
g.assetManager:loadRoleRes(b)
a._loadMotionMap[b]=true
end
end
S[4711]=function(a,b)
a.dto.fightReport=b["fightReport"]
a.dto.type=CopyAccountDto.TYPE_FRIEND
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=a.dto})
end
S[4712]=function(a,b)a.index=b g.network:sendMsg(a:eliteAttackMethodName(),function(b,c)a:onEliteAttack(b,c)end,{a.index})end
S[4713]=function(a,b)
a.path=b or{}
a._centerPath,a._worldPath=a._targetBuilder:build(a.path)
a._pathSize=#a._worldPath
a._curIndex=1
end
S[4714]=function(a,b)a:updateCallback()local c=b.data local d=arm2Slot[c.type]local e=string.format("armSlot%s",d)a[e]:updateToRed()end
S[4715]=function(a,b)
b=b.data
if b.isEnemy then
a._enemyBleedPercent_daily=b.percent
else
a._selfBleedPercent_daily=b.percent
end
if a._tips_daily then a._tips_daily:refreshLayout()end
end
S[4716]=function(a,b)
for c,d in pairs(b)do
local e=CounsellorInfo:new()
e:init(d,tonumber(c))
a["counsellor"][c]=e
end
end
S[4717]=function(a,b)
if a._index==a.maxIndex then
return
end
a._index=a._index+1
a:freshHeroItem()
a.Button_huigu:setVisible(a._index<a._maxIndex)
end
S[4718]=function(a,b)if a.isBtnAvailable==true then if a:checkHeroLevelUpRequest(a.heroInfo)==false then return end a.proxy:sendHeroLevelUpRequest(a.heroInfo,b)a.isBtnAvailable=false end end
S[4719]=function(a,b)
if b and b["data"]then
local c=b["data"]
local d=c["rank"]
if d and a.contentList then
a.contentList:selectedIndex(d)
end
end
end
S[4720]=function(a,b)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
else
a._member_info=nil
g.mainData.legionCrossServerData:setInfoData(b)
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_INFO_UPDATE)
end
end
S[4721]=function(a,b)
local c=a.strongh_info[b]
if c then
local d=c["is_pass"]
if d then
local e=c["box_reward_tag"]
if e~=1 then
return true
end
end
end
end
S[4722]=function(a,b)local c=b.data for d,e in ipairs(c)do local f=arm2Slot[e.type]a:slotAddArm(f,e)end a:updateCallback()end
S[4723]=function(a,b)local c=b.data for d,e in pairs(c)do a:slotAddItem(d,e)local f=a:getSlot(d)end a:updateCallback()end
S[4724]=function(a,b)local c=b.data if c.spiritPos then local d=a:getSlot(c.spiritPos)d:addItem(c)end a.updateCallback()a:checkSlots()end
S[4725]=function(a,b)
local c=0
for d,e in pairs(b)do
if#e.washCost>0 then
c=c+e.washCost[1][3]
end
end
return c
end
S[4726]=function(a,b,c)
a.ban_touch_arm=c["ban_touch_arm"]
a.ban_touch_spirit=c["ban_touch_spirit"]
a.ban_touch_brochure=c["ban_touch_brochure"]
super.ctor(a,b)
a:showFc()
end
S[4727]=function(a,b,c)
super.ctor(a)
a._shopType=c.type
a._proxy=c.proxy
a._consumeList=c.consume
a._isSelect1=true
a:_init()
end
S[4728]=function(a,b,c)
super.ctor(a)
a.callback_close=c["callback_close"]
a.heroInfo=c["heroInfo"]
a:initLayout()
a:setOutSideClose(true,true,true)
end
S[4729]=function(a,b,c)
super.ctor(a,b,c)
a.item=c.itemData
a.pos=c.pos
print("yxw print ---- self.pos",a.pos)
a:_initLayout()
end
S[4730]=function(a,b,c)
super.ctor(a,b,c)
a.proxy=LegionCrossServerProxy:ins()
a._data=g.databaseManager.clanIconReader:getAllIds()
a:init()
end
S[4731]=function(a,b,c)
for d,e in ipairs(c)do
if b==e["id"]then
return d,e["id"]
end
end
return 1,c[1]["id"]
end
S[4732]=function(a,b,c)
local d=g.mainData.heroFormationData.formationBookInfo:isIdOpen(b)
if(c and not d)then
g.alertSuspend:showAlert(lang("translate_2057"))
end
return d
end
S[4733]=function(a,b,c)
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path=c
local e=g.actionDisplayManager:getActionSprite(d)
return e
end
S[4734]=function(a,b,c,d)
if b=="ok"then
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{g.priceTypeConst.ITEM,d,c[2]}})
end
end
S[4735]=function(a,b,c,d)
local e=HeroFormationInfo:new()
e:init(b)
a.heroFormationInfo=e
g.moduleManager.open(g.sceneNameConst.formationSceneOther,nil,true)
end
S[4736]=function(a,b,c,d)local e=a.listData[b][c].active_ids for f,g in ipairs(e)do if d==g then return f end end return 0 end
S[4737]=function(a,...)
local b={...}
local c=b[1]
for d=2,#b do
if b[d]>c then
c=b[d]
end
end
return c
end
S[4738]=function(a)
ActivityMergeProxy=require("game.modules.activityMergeServer.ActivityMergeProxy")
if ActivityMergeProxy:ins():isActMergeShow()then
g.moduleManager.open(g.panelNameConst.activityMergePanel)
else
g.alertSuspend:showAlert(lang("translate_1330"))
end
end
S[4739]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,ActivityRechargeGiftItemCell,100,10,1,100,0)
a.listX=a.ListView_reward:getPositionX()
end
S[4740]=function(a)
a._proxy:sendGetStronghBox(a._chapter_id,a._dto.id,function()
a:refreshLayout()
if a._gotRewardCb then a._gotRewardCb()end
a:close()
end)
end
S[4741]=function(a)
a._proxy=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:removeNoter()
a._panel:removeFromParentAndCleanup(true)
super.dispose(a)
end
S[4742]=function(a)
a.guild_buildIds={}
local b=a.guildsData:getAllGuildInfoDtos()
for c,d in pairs(b)do
a.guild_buildIds[c]=a.builderData:getCityBuildIDsByGuildId(c)
end
end
S[4743]=function(a)
a.lock=FormationSlotLock:new()
a.lock:setOpenLevel(a.openLevel)
a.lock:setPosition(ccp(55,0))
a.ui:addChild(a.lock)
end
S[4744]=function(a)a.panel=g.baseJsonUI:new"UI_national_war_chat_main"a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end
S[4745]=function(a)
a.proxy:clearIsNew(13)
a.armFlag=nil
a.armFragmentFlag=nil
if a._listViewAdapter2 then
a._listViewAdapter2:dispose()
a._listViewAdapter2=nil
end
super.dispose(a)
end
S[4746]=function(a)
a.proxy:clearIsNew(2)
a.armFlag=nil
a.armFragmentFlag=nil
if a._listViewAdapter2 then
a._listViewAdapter2:dispose()
a._listViewAdapter2=nil
end
super.dispose(a)
end
S[4747]=function(a)
a.proxy:clearIsNew(2)
a.treasureFlag=nil
a.treasureFragmentFlag=nil
if a._listViewAdapter2 then
a._listViewAdapter2:dispose()
a._listViewAdapter2=nil
end
super.dispose(a)
end
S[4748]=function(a)
a:dataTip("进入功能场景，调整游戏速度")
a._isInScene=true
a._gameSpeedOutSide=CCDirector:sharedDirector():getScheduler():getTimeScale()
CCDirector:sharedDirector():getScheduler():setTimeScale(1)
end
S[4749]=function(a)a:initLayout()a:loadEffect()a:regNote()a:updateRedPoint()a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a:updateStatus()end
S[4750]=function(a)
a:removeNoter()
if a._allSkillItem and#a._allSkillItem>0 then
for b,c in pairs(a._allSkillItem)do
c:dispose()
end
end
super.dispose(a)
end
S[4751]=function(a)regNotification(g.noteConst.HEROLEGEND_ON_OPEN_BOOK,a.setDataToUI,a)regNotification(g.noteConst.HEROLEGEND_CLOSE_BOOK_PANEL,a.setDataToUI,a)regNotification(g.noteConst.NOTE_BAG_SHOW_RED_POINT,a.onBagRedChg,a)end
S[4752]=function(a)regNotification(g.noteConst.NOTE_SWAP_SUCCESS,a.onSwapSuccess,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)regNotification(g.noteConst.HERO_NEW,a.heroUpdate,a)end
S[4753]=function(a)
regNotification(g.noteConst.NOTE_TKCEREMONY_MAIN_PANEL_REFRESH,a.setDataToUI,a)
regNotification(g.noteConst.NOTE_TKCEREMONY_EXP_CHG,a.setDataToUI,a)
regNotification(g.noteConst.NOTE_TKCEREMONY_REFRESH_REDP,a.refreshRedP,a)
end
S[4754]=function(a)
regNotification(g.noteConst.RANKLIST_SELECT_TAB,a._onSelectTab,a)
regNotification(g.noteConst.RANKLIST_SELECTED_USER,a.updateHeroInfo,a)
regNotification(g.noteConst.NOTE_RANKLIST_SELECTED,a.updateSelectIndex,a)
end
S[4755]=function(a)
super.ctor(a)
a.attrMap={}
a.outputMap={}
a.dressStoryMap={}
a.dressStoryMapRecord={}
a.giftMap={}
a.attrList_giftAddAll={}
end
S[4756]=function(a)
super.ctor(a)
a.proxy=Act4YearMissionProxy:ins()
a:initLayout()
a:addNoter()
a.proxy:checkDataAvialable(function(...)
a:dataReady()
end)
end
S[4757]=function(a)
for b,c in pairs(a.item_list)do
c:dispose()
end
a.item_list=nil
a._proxy=nil
a.panel:removeFromParentAndCleanup(true)
super.dispose(a)
end
S[4758]=function(a)
for b=1,g.mainData.collectionData.box_diff do
if a["box"..b]then
a["box"..b]:removeFromParentAndCleanup(true)
a["box"..b]=nil
end
end
end
S[4759]=function(a)
if a.BaseUserWarInfo then
a.BaseUserWarInfo:dispose()
a.BaseUserWarInfo=nil
end
if a.BaseUserInfo then
a.BaseUserInfo:dispose()
a.BaseUserInfo=nil
end
super.dispose(a)
end
S[4760]=function(a)
if a._attrLock~=-1 then
a:chooseCell(1,a._attrLock)
end
if a._qualityLock~=-1 then
a:chooseCell(2,a._qualityLock,a._curQualityHasNum)
end
end
S[4761]=function(a)
if a._isAotoWash then
g.alertSuspend:showAlert(lang("translate_3907"))
return
end
a._image_red:setVisible(false)
g.moduleManager.open(g.panelNameConst.soulJadeWashDirectPanel,a._item)
end
S[4762]=function(a)
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a.armBg then
a.armBg:dispose()
a.armBg=nil
end
super.dispose(a)
end
S[4763]=function(a)
if a.items and next(a.items)then
for b,c in ipairs(a.items)do
if c then c:removeFromParentAndCleanup(true)end
end
end
a.items={}
end
S[4764]=function(a)
if a.selected_1 then
a.selected_1=false
else
a.selected_1=true
a.selected_2=false
end
a.image_attr_dian1:setVisible(a.selected_1)
a.image_attr_dian2:setVisible(a.selected_2)
end
S[4765]=function(a)
if a.selected_2 then
a.selected_2=false
else
a.selected_1=false
a.selected_2=true
end
a.image_attr_dian1:setVisible(a.selected_1)
a.image_attr_dian2:setVisible(a.selected_2)
end
S[4766]=function(a)
if(g.mainData.configData:getConfig("hero_show_lihui"))then
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
a.hero_isLihui=true
else
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_lihui.png")
a.hero_isLihui=false
end
end
S[4767]=function(a)local b=CCArmature:create"fubenjian"local c=b:getAnimation()c:play("fubenjian",-1,-1,1)b:setAnchorPoint(ccp(.5,.5))return b end
S[4768]=function(a)
local b=a:checkIsAttack(a.autoAttackItemData,a.autoAttackAttQuene)
if a.isAutoBattle and not b then
a:setAutoCombat(false)
end
if not b then return end
a:sendChallenge(0)
end
S[4769]=function(a)
local b=g.timeManager:getServerTime()
local c,d=a:getSignBeginAndEndTime()
if b>=c and b<d then
return true,d-b
end
return false,c-b
end
S[4770]=function(a)
local b=function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a._data.rewards)
a:close()
end
a._proxy:sendReceiveNewHero(a._data,b)
end
S[4771]=function(a)
local b=nil
local c=nil
if ArmConst.isArm(a.arm_type)then
c=g.openSwitchConst.NODE_80
end
b=g.mainData.openSwitchData:isAlreadyOpen(c)
return b,c
end
S[4772]=function(a)
local b=not a.checkBox:getSelectedState()
if(b)then
a.listView:resetData(a:getBagArms())
else
a.listView:resetData(a:getArms())
end
end
S[4773]=function(a)
local b=not a.checkBox:getSelectedState()
if(b)then
a.listView:resetData(a:getBagItems())
else
a.listView:resetData(a:getItems())
end
end
S[4774]=function(a)
local b={}
b["Button_cancel"]=function()a:close()end
b["Button_confirm"]=function()
godArmBookData:sendResetStar(a.initData,a.resList)
end
return b
end
S[4775]=function(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_details"]=function()g.moduleManager.open(g.panelNameConst.actSevenDayDetailsPanel)end
return b
end
S[4776]=function(a)
local b={}
b["Button_get"]=function()a:onGet()end
b["Button_recharge"]=function()g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)end
return b
end
S[4777]=function(a)
local b={}
for c,d in ipairs(a["brochure"])do
for e,f in pairs(d.brochureDetail)do
table.insert(b,f)
end
end
return b
end
S[4778]=function(a)
local b={}
for c,d in ipairs(a["soulSkill"])do
for e,f in pairs(d.soulSkillDetail)do
table.insert(b,f)
end
end
return b
end
S[4779]=function(a)
local b=" "
if(a.progress_level>0)then
b=string.format("+%s",a.progress_level)
end
return string.format("%s%s",a.dbItem["name"],b)
end
S[4780]=function(a)
local b="baowuhecheng_languang_1"
local c="baowuhecheng_fazhen_1"
local d=a:newArmature(b)
local e=a:newArmature(c)
a.panel_armMove:addNode(e)
a.panel_armMove:addNode(d)
end
S[4781]=function(a,b)
a.CurrentBuildId=b.CurrentBuildId
a.TargetBuildId=b.TargetBuildId
a.MarchStartTime=b.MarchStartTime
a.MarchEndTime=b.MarchEndTime
a.MarchTime=0
a.MarchNeedSec=b.MarchNeedSec
end
S[4782]=function(a,b)
a.initData=b or{channel=ChatConst.CHAT_TAB_WORLD}
a.tabButtons:setDefaultSelect(a.channelIdToButton[a.initData.channel])
a:tabsBtnHandler(a.initData.channel)
end
S[4783]=function(a,b)
a:removeItem()
a.item=b
a._icon=a:_createIcon(b)
a._ui:addChild(a._icon,2)
a.bg:setVisible(false)
end
S[4784]=function(a,b)
g.moduleManager.open(g.panelNameConst.legionCrossFreightLegionCartPanel,{
["type"]=a._dataClass.CART_LEGION,
["id"]=b.id,
["cart_tid"]=b.cart_tid
})
end
S[4785]=function(a,b)
g.moduleManager.open(g.panelNameConst.legionCrossFreightLegionCartPanel,{
["type"]=a._dataClass.CART_SPECIAL,
["id"]=b.id,
["cart_tid"]=b.cart_tid
})
end
S[4786]=function(a,b)
keyTable={}
for c,d in pairs(b)do
a[c]=d
table.insert(a.keyTable,c)
end
a.isSameLegion=b.is_same_legion or false
end
S[4787]=function(a,b)
if g.classicsWarConst.ERROR_CODE[b]then
g.alertSuspend:showAlert(g.classicsWarConst.ERROR_CODE[b])
else
g.alertSuspend:showAlert(lang("translate_2566")..b)
end
end
S[4788]=function(a,b)
if not a._entityBatchManager then
return
end
for c,d in pairs(a._entityBatchManager.entities or{})do
if d and d.update then
d:update(b)
end
end
end
S[4789]=function(a,b)
if#b<=0 then return end
g.network:sendMsg(a:composeTreasureMethodName(),function(b,c)a:onComposeTreasureInterFace(b,c)end,{b})
end
S[4790]=function(a,b)
if#b<=0 then return end
g.network:sendMsg(a:refineryArmFragmentMethodName(),function(b,c)a:onRefineryArmFragmentInterFace(b,c)end,{b})
end
S[4791]=function(a,b)
if#b<=0 then return end
g.network:sendMsg(a:refineryArmMethodName(),function(b,c)a:onRefineryArmInterFace(b,c)end,{b})
end
S[4792]=function(a,b)
if#b<=0 then return end
g.network:sendMsg(a:refineryAwakeMethodName(),function(b,c)a:onRefineryAwakeInterFace(b,c)end,{b})
end
S[4793]=function(a,b)
if#b<=0 then return end
g.network:sendMsg(a:refineryGodAnimalMethodName(),function(b,c)a:onRefineryGodAnimalInterFace(b,c)end,{b})
end
S[4794]=function(a,b)
if#b<=0 then return end
g.network:sendMsg(a:refineryHeroFragmentMethodName(),function(b,c)a:onRefineryHeroFragmentInterFace(b,c)end,{b})
end
S[4795]=function(a,b)
if#b<=0 then return end
g.network:sendMsg(a:refineryPetMethodName(),function(b,c)a:onRefineryPetInterFace(b,c)end,{b})
end
S[4796]=function(a,b)
if#b<=0 then return end
g.network:sendMsg(a:refinerySpiritMethodName(),function(b,c)a:onRefinerySpiritInterFace(b,c)end,{b})
end
S[4797]=function(a,b)
if#b<=0 then return end
g.network:sendMsg(a:refineryYanWuMethodName(),function(b,c)a:onRefineryYanWuInterFace(b,c)end,{b})
end
S[4798]=function(a,b)local c=BagConsts.BAG[b]local d=a:getGridMaxNum(c)-a:getItemNumByBagType(c)if d>0 then return false,d else return true,d end end
S[4799]=function(a,b)local c=a:_creatHeroSlot()local d=a.panel:getUIByName(string.format("Image_slot%s",b))c:regUi(d)c:setIndex(b)return c end
S[4800]=function(a,b)
local c=a[string.format("_armature%d",b)]
if c then
c:removeFromParentAndCleanup(true)
c=nil
a[string.format("_armature%d",b)]=nil
end
end
S[4801]=function(a,b)
local c=b.data
local d=c.id
local e=c.num
local f=c.index
a.proxy:useGoods(d,e,{f-1})
end
S[4802]=function(a,b)local c=function(c,d)a:onAddBlack(c,d,b)end g.network:sendMsg(g.netConst.CS_FRIEND_ADDBLACK,c,{b.uid})end
S[4803]=function(a,b)local c=function(c,d)a:onDelBlack(c,d,b)end g.network:sendMsg(g.netConst.CS_FRIEND_DELBLACK,c,{b.uid})end
S[4804]=function(a,b)local c=function(c,d)a:onDelFriend(c,d,b)end g.network:sendMsg(g.netConst.CS_FRIEND_DELFRIEND,c,{b.uid})end
S[4805]=function(a,b)local c=function(c,d)a:onRefuseFriend(c,d,b)end g.network:sendMsg(g.netConst.CS_FRIEND_REFUSEFRIEND,c,{b.uid})end
S[4806]=function(a,b)
local c=function()a:refreshDynamicData()end
g.moduleManager.open(g.panelNameConst.copyBoxRewardPanel,{chapterDto=a._chapterDto,boxIndex=b,cb=c})
end
S[4807]=function(a,b)
local c={}
b=b or{}
for d,e in ipairs(b)do
c[d]={g.priceTypeConst.ITEM,e,1}
end
return c
end
S[4808]=function(a,b)
local c={}
for d,e in ipairs(a:getItemsData())do
if e.dbShopItem.ware_tabs==b then
table.insert(c,e)
end
end
return c
end
S[4809]=function(a,b,c)
a._fight_is_success=false
local d=CopyAccountDto:new()
d.type=CopyAccountDto.TYPE_KING_ROAD
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=d})
end
S[4810]=function(a,b,c)g.network:sendMsg(a:eliteAttackResultMethodName(),function(c,d)a:onEliteAttackSuccess(c,d,b)end,{a.index,c})end
S[4811]=function(a,b,c)
super.ctor(a)
a.canBuyTimes=c.maxTimes
a.getCostHandler=c.getCostHandler
a.confirmHandler=c.confirmHandler
a.tmpData={}
a:init()
end
S[4812]=function(a,b,c)
super.ctor(a,b)
a.data=c
a.proxy=a:getProxy()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
S[4813]=function(a,b,c)
super.ctor(a,b,c)
a.proxy=a.DotaProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[4814]=function(a,b,c)for d,e in pairs(b)do if c[d]then c[d]=c[d]+e else c[d]=e end end return c end
S[4815]=function(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.petMainPanel,{["item"]=a._data})
end
end
S[4816]=function(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.spiritMainPanel,{["item"]=a._data})
end
end
S[4817]=function(a,b,c)local d=function(b,c)a:onSendMsg(b,c)end g.network:sendMsg(g.netConst.CS_FRIEND_SENDMSG,d,{b,c})end
S[4818]=function(a,b,c)local d=function(b,d)a:onRequestFriendByName(b,d,c)end g.network:sendMsg(g.netConst.CS_FRIEND_REQUEST_FRIEND_BY_UNAME,d,{b})end
S[4819]=function(a,b,c)local d=function(b,d)a:oneKeyReceiveAndPresentHandler(b,d,c)end g.network:sendMsg(g.netConst.CS_FRIEND_ONE_KEY_RECEIVE_AND_PRESENT,d,{b})end
S[4820]=function(a,b,c,d)
g.network:sendMsg(a:composeArmMethodName(),function(b,c)
a:onComposeArm(b,c,d)
end,{b,c})
end
S[4821]=function(a,b,c,d)
g.network:sendMsg(a:composeGodMethodName(),function(b,c)a:onComposeGod(b,c,d)end,{b,c})
end
S[4822]=function(a,b,c,d)
g.network:sendMsg(a:composeHeroMethodName(),function(b,c)a:onComposeHero(b,c,d)end,{b,c})
end
S[4823]=function(a,b,c,d)
g.network:sendMsg(a:composeItemMethodName(),function(b,c)a:onComposeItem(b,c,d)end,{b,c})
end
S[4824]=function(a,b,c,d)
g.network:sendMsg(a:composePetMethodName(),function(b,c)a:onComposePet(b,c,d)end,{b,c})
end
S[4825]=function(a,b,c,d)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.bagTowerItemTip,{tid=d.templateId})
end
end
S[4826]=function(a,b,c,d)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
end
g.mainData.legionCrossServerData:onBuild(b,c)
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_HALL_BUILD)
end
S[4827]=function(a,b,c,d,e)if b then if b.stopAllActions then b:stopAllActions()end if b.setVisible then b:setVisible(true)end end if c then c()end end
S[4828]=function(a,b,c,d,e)
if(b=="ok")then
g.mainData.heroFormationData.formationBookInfo:setCurUseId(d)
if(e)then
e()
end
FormationTipUtil:showFcTip()
end
end
S[4829]=function(a,b,c,d,e,f)
d.colorGoldRoute=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
if f then
f()
end
end
S[4830]=function(a,b,c,d,e,f)
d.gildGoldRoute=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
if f then
f()
end
end
S[4831]=function(a,b,c,d,e,f)
d.ironGoldRoute=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
if f then
f()
end
end
S[4832]=function(a,b,c,d,e,f)
d.trayGoldRoute=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
if f then
f()
end
end
S[4833]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_duilie,nil,113,5,1,697,0)
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
end
S[4834]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_geren_zhanbao,nil,110,5,1,697,0)
a._listViewAdapter:regCellCreater(a.cellBenefitCreater,a)
end
S[4835]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_juntuan_zhanbao,nil,110,5,1,697,0)
a._listViewAdapter:regCellCreater(a.cellBenefitCreater,a)
end
S[4836]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_qiangdi,nil,100,5,1,550,0)
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
end
S[4837]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rank,nil,130,5,1,697,0)
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
end
S[4838]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_reward,nil,80,5,1,80,0)
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
end
S[4839]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,nil,130,5,1,697,0)
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
end
S[4840]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_list,nil,100,5,1,100,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
S[4841]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,121,2,2,472,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
S[4842]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,121,5,2,472,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
S[4843]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,122,5,2,466,10)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
S[4844]=function(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
S[4845]=function(a)
a._tDBData={}
local b=a:getAllIds()
for c,d in ipairs(b)do
a._tDBData[#a._tDBData+1]=a:getRowById(d)
end
end
S[4846]=function(a)
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.label_time_num,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(a:getActOverTime())
end
S[4847]=function(a)
a.attack_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.attack_listViewAdapter:regUI(a.ListView_attack,nil,124,5,1,366,0)
a.attack_listViewAdapter:regCellCreater(a.attackListCellBenefitCreater,a)
end
S[4848]=function(a)
a.attack_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.attack_listViewAdapter:regUI(a.ListView_attack,nil,84,5,4,84,0)
a.attack_listViewAdapter:regCellCreater(a.attackListCellBenefitCreater,a)
end
S[4849]=function(a)
a.batchNode=CCSpriteBatchNode:create(string.format("%s.pvr.ccz",a.tileColorPath))
local b=a:getContentSize()
a.batchNode:setContentSize(b)
a:addChild(a.batchNode)
end
S[4850]=function(a)
a.defense_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.defense_listViewAdapter:regUI(a.ListView_defense,nil,124,5,1,366,0)
a.defense_listViewAdapter:regCellCreater(a.defenseListCellBenefitCreater,a)
end
S[4851]=function(a)
a.defense_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.defense_listViewAdapter:regUI(a.ListView_defense,nil,84,5,4,84,0)
a.defense_listViewAdapter:regCellCreater(a.defenseListCellBenefitCreater,a)
end
S[4852]=function(a)
a.fight_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.fight_listViewAdapter:regUI(a.ListView_fight,nil,124,5,1,366,0)
a.fight_listViewAdapter:regCellCreater(a.fightListCellBenefitCreater,a)
end
S[4853]=function(a)
a.fight_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.fight_listViewAdapter:regUI(a.ListView_fight,nil,84,0,1,84,0)
a.fight_listViewAdapter:regCellCreater(a.fightListCellBenefitCreater,a)
end
S[4854]=function(a)a.label_level:setText(a.arm.progress_level)if a.arm:isProgressLimit()then a:updateMax()else a:updateNormal()end a:updateCost()a:updateAttr()end
S[4855]=function(a)a.panel=g.baseJsonUI:new"UI_heroLegend_main"a:addWidget(a.panel)a.expandFlag=false a:loadRes()a:initComp()a:regNote()a:setDataToUI()end
S[4856]=function(a)super.ctor(a)a:initLayout()a:setPosition(ccp(400,400))a.isPaly=false a.palyTab={}a:addNoter()a:loadRes()end
S[4857]=function(a)for b,c in pairs(a.bagSoulJadeFragmentMap)do if c.dbItem.frag_count and c.num>=c.dbItem.frag_count and not a:checkHasSoulJade(c)then return true end end return false end
S[4858]=function(a)for b,c in pairs(a.bagSoulStoneFragmentMap)do if c.dbItem.frag_count and c.num>=c.dbItem.frag_count and not a:checkHasSoulStone(c)then return true end end return false end
S[4859]=function(a)for b=1,a._max_matrial_num do local c=a:getMaterialSlot(b)c:removeContent()a:setMaterialCloseVisible(b,false)end a:calculateMaterilCost()a._matrial_temp={}end
S[4860]=function(a)
if a._cellArr then
for b,c in ipairs(a._cellArr)do
c:dispose()
if c:getParent()then
c:removeFromParentAndCleanup(true)
end
end
a._cellArr=nil
end
end
S[4861]=function(a)
if a._img_red and a._red_pos then
a._img_red:stopAllActions()
a._img_red:setPosition(a._red_pos)
local b=a:getRedMoveAction()
a._img_red:runAction(b)
end
end
S[4862]=function(a)
if a._img_red2 and a._red_pos then
a._img_red2:stopAllActions()
a._img_red2:setPosition(a._red_pos)
local b=a:getRedMoveAction()
a._img_red2:runAction(b)
end
end
S[4863]=function(a)if tolua.isnull(a)or not a.proxy then return end a:_refreshFastMenuBar()if a.proxy.getAutoClimb and a.proxy:getAutoClimb()and a.proxy._onAutoClimbTick then a.proxy:_onAutoClimbTick()end end
S[4864]=function(a)
local b,c=g.mainData.contestData:getTimerDesc()
a.Label_timeDes:setText(c.desc..":")
a.Label_time:setText(g.timeUtil:getTimeStringLongTime(b,true))
end
S[4865]=function(a)
local b,c=g.mainData.worldChampionData:getTimerDesc()
a.Label_timeDes:setText(c.desc..":")
a.Label_time:setText(g.timeUtil:getTimeStringLongTime(b,true))
end
S[4866]=function(a)
local b=a.dbItem.orange_arm_id
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
a:resetDataByTid(b)
a.to_red_tid=nil
a:_calculateAttr()
end
S[4867]=function(a)
local b=a.item:_getDb()
a.Label_cityInfo:setText(b.build_name)
a.Label_cityInfo:setColor(ccc3(255,255,255))
a.Label_cityInfo:setVisible(true)
end
S[4868]=function(a)
local b=a.pillItem.dbItem.id
local c=a.pillItem.dbItem
a:checkCopyHeroPillData(
c,function()
if a.panel then a:setItemInfo(a.pillItem)end
end
)
end
S[4869]=function(a)
local b=clone(playerTitleData.attrMap,true)
g.attrUtil:combineAttrs(b,heroTitleData.attrMap)
a.openAttrLab:setText(a:getStrByAttrList(g.attrUtil:getAttrList(b)))
end
S[4870]=function(a)
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=a.MarchNeedSec-(c-a.MarchStartTime)
return d<=b.minTime_walk
end
S[4871]=function(a)
local b=g.mainData.userdata.execution
local c=g.mainData.userdata:excuLimit()
local d=string.format("%s/%s",b,c)
a.label_execution:setText(d)
end
S[4872]=function(a)
local b=lang("translate_3162")
a.labelDes:setText(b)
local c=g.mainData.userdata.currentConfig.colorgold_reset
a.labelGold:setText(c)
a.panelCost:setVisible(true)
end
S[4873]=function(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_explain=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shop=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_addtimes=g.soundConst.SOUND_BAG_OPEN_GRID_BTN return b end
S[4874]=function(a)local b={}b.Button_close=g.soundConst.SOUND_UI_NORMAL_CLOSE b.Button_voice=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_expression=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_send=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[4875]=function(a)
local b={}
b["Button_confirm"]=2
b["Button_cancel"]=2
b["Button_reduce"]=64
b["Button_add"]=64
b["Button_reduce10"]=64
b["Button_add10"]=64
return b
end
S[4876]=function(a)
local b={}
b["Button_confirm"]=2
b["Button_cancel"]=2
b["Button_reduce"]=64
b["Button_reduce10"]=64
b["Button_add"]=64
b["Button_add10"]=64
return b
end
S[4877]=function(a)
local b={}
b["Button_toRed"]=2
b["Button_exit"]=2
b["Panel_touch"]=58
b["Panel_icon1"]=58
b["Panel_icon2"]=58
b["Panel_icon3"]=58
return b
end
S[4878]=function(a)
local b={}
b["Image_slot1"]=55
b["Image_slot2"]=55
b["Image_slot3"]=55
b["Image_slot4"]=55
b["Image_slot5"]=55
b["Image_slot6"]=55
return b
end
S[4879]=function(a,b)
a.cost=0
for c=a.buyNum,a.buyNum+b-1 do
a.cost=a.cost+a.proxy:getfightNumPriceByConst(c)
end
return a.cost
end
S[4880]=function(a,b)
for c,d in pairs(a._itemsData)do
if d.InitGuildId==b and d.InitGuildId~=0 and d.GuildId==b and d:isHomeBuild()then
return d
end
end
end
S[4881]=function(a,b)
if not b then return false end
if(b["isProtagonist"]==true)then
return false
end
if(HeroProxy:ins():isHeroCanLevelUp(b)==false)then
return false
end
return true
end
S[4882]=function(a,b)
if not g.mainData.superMapData:canJoin()then
return g.alertSuspend:showAlert(lang("translate_3616"))
end
g.moduleManager.open(g.sceneNameConst.superMapScene,nil,true)
end
S[4883]=function(a,b)
if not next(b)then return end
g.network:sendMsg(a:refineryGodMethodName(),function(b,c)a:onRefineryGodInterFace(b,c)end,{b})
end
S[4884]=function(a,b)
local c=a:getPartnerHeroInfo(b)
local d=a[string.format("slot_%s",b)]
if(c)then
d:addHero(c)
else
d:removeHero()
end
end
S[4885]=function(a,b)
local c=a:getRoundSession()
if b<c then
return SuperMapConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE
end
if b==c then
return a:getCurPhase()[3]
end
return SuperMapConst.COMPETITION_PHASE.NONE_PHASE
end
S[4886]=function(a,b)
local c=a:getRowById(b)
return{id=c.id,type=c.type,data1=c.data_1,data2=c.data_2,rewardTips=c.reward_word}
end
S[4887]=function(a,b)
local c=function(b)
a:handlerFightResult(b)
end
local d=b.fightReport
local e=a._data["aventure"]
a._proxy:aventureFightEnd(e,d,c)
end
S[4888]=function(a,b)
local c=function(b)
if b=="ok"then
a:win()
elseif b=="fail"then
a:fail()
end
end
a.proxy:eliteAttackSuccess(c,b.fightReport)
end
S[4889]=function(a,b)local c=function(b)if b=="ok"then a:win()elseif b=="fail"then a:fail()end end a.proxy:purgatoryAttackSuccess(c,b.fightReport)end
S[4890]=function(a,b,c)
super.ctor(a)
a._item_money=c.item_money
a._item_name=c.item_name
a._item_num=c.item_num
a._cb=c.cb
a:initlayout()
end
S[4891]=function(a,b,c)
super.ctor(a)
a.id=c
a.item=g.mainData.generalBookData:getItemById(c)
a.proxy=GeneralBookProxy:ins()
a:dataReady()
end
S[4892]=function(a,b,c)
if b and c then
for d,e in pairs(b)do
if e["guild_id"]and tonumber(e["guild_id"])==tonumber(c)then
return d
end
end
end
end
S[4893]=function(a,b,c)
local d,e
d=a:taskListState(b)
e=a:taskListState(c)
if d==e then
return b.id<c.id
else
return d<e
end
end
S[4894]=function(a,b,c)
local d=Label:create()
d:setColor(b)
d:setFontSize(22)
d:setAnchorPoint(ccp(0,1))
d:setText(c)
return d
end
S[4895]=function(a,b,c)local d=UIEffectUtil:playArmature("effect_deviCopy_bg_01_0"..b,nil,ccp(0,0),1,c,nil)d:setAnchorPoint(ccp(.5,.5))return d end
S[4896]=function(a,b,c)
local d=a:getRowById(b)
if d then
local e=d["building_up_score"]
for f,g in pairs(e)do
if c==f then
return g
end
end
end
end
S[4897]=function(a,b,c)local d=function(c,d)a:onGetRequestFriendList(c,d,b)end g.network:sendMsg(g.netConst.CS_FRIEND_GETREQUESTFRIENDLIST,d,{},c)end
S[4898]=function(a,b,c,d)
a:setShowTitle(c)
a:refreshEquipTimer()
if d then
d()
end
g.alertSuspend:showAlert(lang("translate_1215"))
sendNotification(g.noteConst.PLAYER_TITLE_EQUIP_CHG)
end
S[4899]=function(a,b,c,d,e)
local f=a:_getFuncTb()
if e==nil then e=true end
if f[b]then
f[b](d,e,c)
end
end
S[4900]=function(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_ALLDATA,function(b)a:onPushAllData(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CROSSGUILDWAR_BUYUGUILDGIFT,function(b)a:onPushBuyGuildGift(b)end)
end
S[4901]=function(a)
a._cur_build_id=nil
a._cur_page=nil
a._btn_list=nil
if a._cur_adapter then
a._cur_adapter:dispose()
a._cur_adapter=nil
end
a._proxy=nil
super.dispose(a)
end
S[4902]=function(a)
a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()+500)
a.lb_cost:setText(a._pageNavigator:getCurrentPage())
a._proxy:setNormalAutoBuyGoldLimit(a._pageNavigator:getCurrentPage())
end
S[4903]=function(a)
a._proxy=nil
a._post_type=nil
a._slogan_type=nil
a._cur_type=nil
a:removeNoter()
a:removeBindable()
a._panel:removeFromParentAndCleanup(true)
super.dispose(a)
end
S[4904]=function(a)
a.lb_note:setText(lang("ui_2330"))
local b=g.priceIconFactory:createIconByTable(a._data,g.priceTypeConst.TYPE_5,true,false,true)
a.panel_icon:addChild(b)
end
S[4905]=function(a)
a.lb_note:setText(lang("zyl_dota_2"))
local b=g.priceIconFactory:createIconByTable(a._data,g.priceTypeConst.TYPE_5,true,false,true)
a.panel_icon:addChild(b)
end
S[4906]=function(a)
a.panel=g.baseJsonUI:new("UI_brochure_colorGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.list=a.panel:getUIByName("ListView_attr2")
end
S[4907]=function(a)
a.panel=g.baseJsonUI:new("UI_brochure_strategyBaseCell")
a.panel_title=a.panel:getUIByName("Panel_title")
a.img_title=a.panel:getUIByName("Image_title")
a:addChild(a.panel)
end
S[4908]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_world_map")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[4909]=function(a)
a.panel=g.baseJsonUI:new("UI_godarm_handbook_starUp_panel")
a:addWidget(a.panel)
a:initPanel()
a:setData(a.initData)
a:setOutSideClose(true)
a:regNote()
end
S[4910]=function(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_show_gift_cell")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
S[4911]=function(a)
a.panel=g.baseJsonUI:new("UI_halidom_show_system_cell")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_title")
a._container=a.panel:getUIByName("Panel_con")
end
S[4912]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_darkGold_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
S[4913]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_gold_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
S[4914]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
S[4915]=function(a)
a.panel=g.baseJsonUI:new("UI_petDetail_gift_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titleLab=a.panel:getUIByName("Label_title")
end
S[4916]=function(a)
a.panel=g.baseJsonUI:new("UI_yanwu_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
S[4917]=function(a)
a.panel=nil
a._items=nil
a._index=nil
a:_clear()
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite=nil
end
super.dispose(a)
end
S[4918]=function(a)
a.rpNode_root=RpNode:new()
a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)
a.rpNode_root:setLeafCheckCallback(function()return a:isCheckClanCoinRedPoint()end)
end
S[4919]=function(a)
a.tabButtons:resetBtnVisible()
local b={}
b[2]=true
b[3]=true
b[4]=true
b[5]=true
a.tabButtons:setBtnVisible(b)
end
S[4920]=function(a)
a:_clearIcons()
g.assetManager:removeRes(TRANSFER_EFFECT)
g.assetManager:removeRes(COMPOSE_LANGUANG)
g.assetManager:removeRes(COMPOSE_FAZHEN)
g.mainData.userSexTransferData:resetState()
super.dispose(a)
end
S[4921]=function(a)a:removeItem()if not a._isMax and a._nextGiftData then local b=SoulStoneNurseCell:new()b:_initSoulPowGift(a._nextGiftData,a.curSoulPow)a.listViewGift:pushBackCustomItem(b)end end
S[4922]=function(a)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._headIcon=nil
a._legionIcon=nil
a._legionIndex=2
a:initCellUI()
end
S[4923]=function(a)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a.id=0
a._curNum=0
a._useNum=0
a:initCellUI()
end
S[4924]=function(a)
super.run(a)
local b=string.format(".s%s",a.friendData.server_id%10000)
a.Label_name:setText(string.format("%s%s",a.friendData.uname,b))
end
S[4925]=function(a)if a._effect_path then local b="MagicEffect/"for c,d in pairs(a._effect_path)do local e=string.format("%s%s",b,d)g.assetManager:loadRes(e)end end end
S[4926]=function(a)if a._effect_path then local b="MagicEffect/"for c,d in pairs(a._effect_path)do local e=string.format("%s%s",b,d)g.assetManager:removeRes(e)end end end
S[4927]=function(a)
if a._index==a._minIndex then
a:close()
else
a._index=a._index-1
a:freshHeroItem()
a.Button_huigu:setVisible(a._index<a._maxIndex)
end
end
S[4928]=function(a)if a._is_play_effect then return end if a._lst_send_success and a._bag_is_update then local b=a._proxy:sendTreasureReinforceRequest(a._arm)if b then a._lst_send_success=nil a._bag_is_update=nil end end end
S[4929]=function(a)
if a.isBind==true then return end
a.isBind=true
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)
g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._rechargeChange,a)
end
S[4930]=function(a)if g.mainData.userdata.pet_close==true then a.jsonUI:getUIByName"Panel_image_slot8":setVisible(false)end if g.mainData.userdata.godArm_close then a.jsonUI:getUIByName"Image_slot9":setVisible(false)end end
S[4931]=function(a)
if not a.routeDict then return end
for b,c in pairs(a.routeDict)do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
c=nil
end
end
a.routeDict=nil
end
S[4932]=function(a)
local b=CCArmature:create("fubenjian")
local c=b:getAnimation()
c:play("fubenjian",-1,-1,1)
b:setAnchorPoint(ccp(0.5,0.5))
return b
end
S[4933]=function(a)
local b=CCArmature:create("hechenganniuTX")
local c=b:getAnimation()
c:play("hechenganniuTX",-1,-1,1)
b:setAnchorPoint(ccp(0.5,0.5))
return b
end
S[4934]=function(a)local b=a.proxy.dress_info[a.current_id]local c for d,e in ipairs(a.record.strength_gift)do if b==e[1]then return e[2]end end end
S[4935]=function(a)
local b=g.databaseManager.currentConfigReader:getConfig()
a.redArm_lv_limit=b["redArm_lv_limit"]
a.redTreasure_lv_limit=b["redTreasure_lv_limit"]
a.redJewel_lv_limit=b["redJewel_lv_limit"]
a.redJewel_progress_lv_init=b["redJewel_progress_lv_init"]
end
S[4936]=function(a)
local b=g.mainData.userdata.destiny
if not b or b==-1 then
b=1001
else
local c=g.databaseManager.astrolabeReader:getAstrolabeDto(b)
b=c.backId
end
return b
end
S[4937]=function(a)
local b=(type(a)=="table"and a)or _M
if not rawget(b,"_ins")then
rawset(b,"_ins",b:new())
end
return rawget(b,"_ins")
end
S[4938]=function(a)
local b={}
b["Button_go"]=function(...)
g.linkTargetManager:linkById(102,nil,function()
g.moduleManager.close(g.panelNameConst.activityPanel)
end)
end
return b
end
S[4939]=function(a)
local b={}
for c,d in ipairs(a:getGodAnimal())do
if d:isReinforced()then
table.insert(b,d)
end
end
a:sortGodAnimalItemHeighten(b)
return b
end
S[4940]=function(a,b)a.arm=b.arm a.id_before=b.id_before a.callback=b.callback a.attr_before=b.attr_before a.attr_after=b.attr_after a.skill_id=b.skill_id end
S[4941]=function(a,b)
a.network:sendMsg(
g.netConst.CS_CC_REBORN,
function(c,d)
if c.err==0 and b then
b()
else
a:dealRespErrCode(c.err)
end
end
)
end
S[4942]=function(a,b)
super.ctor(a)
a.data=b
a.proxy=a.CollectionProxy:ins()
a:loadRes()
a:initlayout()
a:addNoter()
a:refreshUI()
end
S[4943]=function(a,b)
super.ctor(a,b)
a:setSize(CCSize(468,140))
a.proxy=FormationProxy:ins()
a.formationPos=a.proxy.armSelectPanel_formationPos
a:initLayout()
end
S[4944]=function(a,b)
for c,d in ipairs(b)do
if d[1]==g.priceTypeConst.GOLD then
return true,d[1],d[2]
end
end
return false,nil,nil
end
S[4945]=function(a,b)
for c,d in ipairs(b)do
local e=ArmInfo:new()
e:init(d,c)
a["arming"][c]=e
a:updateArmUnionMap(c)
end
end
S[4946]=function(a,b)
if b then
for c,d in pairs(b)do
if d and not tolua.isnull(d)then
d:clear()
d:removeFromParentAndCleanup(true)
end
end
end
b=nil
return
end
S[4947]=function(a,b)
if#b.reward>0 then
a.showLVA:resetData(b.reward)
else
a.showLV:setVisible(false)
a.panel_no:setVisible(true)
end
AudioEngine.playEffectByID(426)
end
S[4948]=function(a,b)
if#b<=0 then return end
g.network:sendMsg(a:refineryHeroMethodName(),function(c,d)a:onRefineryHeroInterFace(c,d,b)end,{b})
end
S[4949]=function(a,b)
local c=a._listViewRewardTab[b]:getCellByCellTypeFromPool("RewardCell_"..b)
if c~=nil then
return c
end
c=RewardCell:new(CELL_SIZE_REWARD)
c:setCellType("RewardCell_"..b)
return c
end
S[4950]=function(a,b)
local c=a.productData[b]
local d=0
if c then
for e,f in pairs(c)do
if not f.can_recv then
d=d+1
end
end
end
return d
end
S[4951]=function(a,b)
local c=a:getSubMapCoorDto()
if not c then return nil end
for d,e in ipairs(c)do
if b.coorId==e.coorId then
return b.coorId
end
end
return nil
end
S[4952]=function(a,b)
local c=b.data
if c.DefUid==a.selfInfo.BaseUserInfo.Uid or c.AtkUid==a.selfInfo.BaseUserInfo.Uid then
a:updateTime()
end
a:refreshAllQuene()
end
S[4953]=function(a,b)
local c={}
c[HeroConst.country_wei]="qizhiTX_weiguo"
c[HeroConst.country_shu]="qizhiTX_shuguo"
c[HeroConst.country_wu]="qizhiTX_wuguo"
c[HeroConst.country_qun]="qizhiTX_qun"
return c[b]
end
S[4954]=function(a,b)
local c={}
c[HeroConst.country_wei]="qizhiTX_weiguo_guang"
c[HeroConst.country_shu]="qizhiTX_shuguo_guang"
c[HeroConst.country_wu]="qizhiTX_wuguo_guang"
c[HeroConst.country_qun]="qizhiTX_qun_guang"
return c[b]
end
S[4955]=function(a,b,c)
super.ctor(a)
a._proxy=ActivitySecretPassProxy:ins()
a._dataClass=g.mainData.activitySecretPassData
a._tempWidgetTable={}
a._listView=nil
a:dataReady()
end
S[4956]=function(a,b,c)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._tempWidgetTable={}
a._listView=nil
a:dataReady()
end
S[4957]=function(a,b,c)
super.ctor(a)
a:initLayout()
a:initList()
a.data=c or{}
a._listViewAdapter:resetData(a.data)
a:setOutSideClose(true)
end
S[4958]=function(a,b,c)
super.ctor(a)
g.mainData.actDoubleGiftData:resetState()
a.proxy=ActDoubleGiftProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
S[4959]=function(a,b,c)
super.ctor(a,b)
a.heroInfo=c
a.armInfo=a.heroInfo:getArmInfo()
a:initLayout()
a:setOutSideClose(true)
a:regNote()
end
S[4960]=function(a,b,c)
super.ctor(a,b,c)
a._dataClass=g.mainData.cleanBattleBossData
a._data=c
a.itemIcon=nil
a:initlayout()
a:setData(c)
end
S[4961]=function(a,b,c)
if a.mContext[b]~=nil then
Logger.showFatal(string.format("callback:%s already exits",b))
return
end
a.mContext[b]={c,{},true}
end
S[4962]=function(a,b,c)
if c then
a._lastRobTime=g.timeManager:getServerTime()
end
local d=a._remainNum.rob
a._remainNum.rob=d+b
sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
end
S[4963]=function(a,b,c)
local d=a._cartFilter[b]
a._cartFilter[b]=c
Logger.showTrace(string.format("\t是否隐藏 %d 类镖车：%s -> %s",b,tostring(d),tostring(c)))
end
S[4964]=function(a,b,c)
local d=g.baseJsonUI:new("UI_godarm_handbook_imageCell")
d:getUIByName("Label_name"):setText(c["name"])
a:addEffect(b,c["effect_name"],d)
return d
end
S[4965]=function(a,b,c)
local d=g.timeUtil:getSecondByStr(b[1])
local e=g.timeUtil:getSecondByStr(b[2])
return d+c*SECONEDS_DAY,e+c*SECONEDS_DAY
end
S[4966]=function(a,b,c)local d=function(d,e)a:onPresentEnergy(d,e,c,b)end g.network:sendMsg(g.netConst.CS_FRIEND_PRESENT_ENERGY,d,{b})end
S[4967]=function(a,b,c,d)
g.network:sendMsg(a:openGridmethodName(),function(c,e)a:onOpenGrid(c,e,b,d)end,{c,b})
end
S[4968]=function(a,b,c,d)
local e=function(b,c)
a:onGetOtherPositionInfo(b,c)
d(b)end
g.network:sendMsg("unify.getFormationInfo",e,{b,c})
end
S[4969]=function(a,b,c,d,e)
if b then
b={
exp=0,
level=1,
pos=0,
star=0
}
e:setData(b)
if d then d()end
end
end
S[4970]=function(a,b,...)
super.ctor(a)
local c={...}
a._data=c[1]
a._proxy=LegionCrossServerMemberProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[4971]=function(a,b,...)
super.ctor(a,b,...)
a.panel=g.baseJsonUI:new("UI_chat_mainItem")
a:addChild(a.panel)
a.visible=true
a:initUI()
end
S[4972]=function(a)
a._bgSprite=CopyBgSprite:new()
a._bgPanel:addChild(a._bgSprite)
a._bgSprite:resetData(a._copyDto.chapterId)
a._bgSprite:setPositionX(a._proxy:getMotionContainerX())
end
S[4973]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.list_paly,OpenFuncCell,120,10,1,710,0)
a._listViewAdapter:setBoundariesGap(20,20,20,20)
end
S[4974]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,145,5,BagConsts.ROW_HAS_NUM,459,8)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
S[4975]=function(a)
a.giftMap_progress2={}
for b,c in ipairs(a["dbItem"]["greatSeal_gift_des"])do
local d,e=c[1],c[2]
a.giftMap_progress2[d]=e
end
end
S[4976]=function(a)
a.panel=nil
if a.itemIcon then
if a.itemIcon["dispose"]then a.itemIcon:dispose()end
a.Image_item:removeAllChildren()
a.itemIcon=nil
end
super.dispose(a)
end
S[4977]=function(a)a.proxy=HeroProxy:ins()a.select_oneKeyIndex_map={}a:initLayout()a:loadRes()a:regNote()a.is_ban_button=nil a.select_attr_index=nil a._select_cost_type=nil end
S[4978]=function(a)
g.assetManager:addSpriteFrame(string.format("%s%s",g.resPathConst.superMapBuildPath,"tileBuild"))
g.assetManager:loadRes("clanContend/clanContend_warn_shanping")
g.assetManager:loadRes("clanContend/clanContend_warn_gongjiwenzi")
g.assetManager:loadRes("clanContend/clanContend_warn_fangkuanghuiju")
end
S[4979]=function(a)
g.assetManager:removeSpriteFrame(string.format("%s%s",g.resPathConst.superMapBuildPath,"tileBuild"))
g.assetManager:removeRes("clanContend/clanContend_warn_shanping")
g.assetManager:removeRes("clanContend/clanContend_warn_gongjiwenzi")
g.assetManager:removeRes("clanContend/clanContend_warn_fangkuanghuiju")
end
S[4980]=function(a)
if a._boxes~=nil then
for b,c in ipairs(a._boxes)do
c:dispose()
end
a._boxes=nil
end
if a._boxContainer then
a._boxContainer:removeAllChildrenWithCleanup(true)
end
end
S[4981]=function(a)
if a._img_icon then
a._img_icon:removeFromParentAndCleanup(true)
a._img_icon=nil
end
if a._head_frame then
a._head_frame:dispose()
a._head_frame:removeFromParentAndCleanup(true)
end
a._head_frame=nil
end
S[4982]=function(a)
if a._points~=nil then
for b,c in ipairs(a._points)do
c:dispose()
end
a._points=nil
end
if a._pointContainer then
a._pointContainer:removeAllChildrenWithCleanup(true)
end
end
S[4983]=function(a)
if a._timerId then
g.timerManager:removeTimer(a._timerId)
a._timerId=nil
end
a:_removeNote()
if a.rankListItem then a.rankListItem:dispose()end
super.dispose(a)
end
S[4984]=function(a)
if a.headImage then
a.headImage:removeFromParentAndCleanup(true)
a.headImage=nil
end
if a._head_frame then
a._head_frame:dispose()
a._head_frame:removeFromParentAndCleanup(true)
end
a._head_frame=nil
end
S[4985]=function(a)
if a.heroInfo.is_goldMax then
return a.heroInfo.record["lh_id"]
elseif(a.heroInfo.is_awakeChange)then
return a.heroInfo.record["awake_lh_id"]
else
return a.heroInfo.record["lh_id"]
end
end
S[4986]=function(a)
if a.heroInfo.is_goldMax then
return a.heroInfo.record["motion_id"]
elseif(a.heroInfo.is_awakeChange)then
return a.heroInfo.record["awake_motion_id"]
else
return a.heroInfo.record["motion_id"]
end
end
S[4987]=function(a)if a.userHead then a.userHead:removeFromParentAndCleanup(true)a.userHead=nil a.headPnl:stopAllActions()a.headPnl:setPosition(ccp(HEAD_POS[1],HEAD_POS[2]))end end
S[4988]=function(a)
if not a._build_items then
return
end
local b=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_CANBAOGE_ID
local c=a._build_items[b]
if c then
local d=g.mainData.robGrainData:checkQuickEntry()
c:setRedState(d)
end
end
S[4989]=function(a)
if not a._build_items then
return
end
local b=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_TOWER_ID
local c=a._build_items[b]
if c then
local d=g.mainData.awakeCopyData:checkOnlyHaveAttackTimes()
c:setRedState(d)
end
end
S[4990]=function(a)
if not a.playerSp or a._pathSize==0 then
return
end
a._running=true
local b=a._worldPath[1]
if b then
a.playerSp:setPosition(b)
end
a:_runNext()
end
S[4991]=function(a)
if(a.progress_record)then
local b=a.progress_record["progress_item_cost"][1][1]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=b})
end
end
S[4992]=function(a)
local b=a.dbItem.fragment_id[1][1]
local c=a.dbItem.fragment_id[1][2]
local d=g.mainData.bagData:getNumByTempId(b)
return d>=c
end
S[4993]=function(a)
local b=g.mainData.configData:getConfig("legionCrossFreightFilter_new")
local c=not b[a.data.cart_tid]
local d=(not c)and not a._isDeleted
a:setVisible(d)
return d
end
S[4994]=function(a)
local b=function()
AudioEngine.playEffectByID(785)
a.Button_attack:setVisible(true)
g.util:shader(a.Button_attack,1,true)
end
a._proxy:sendChallenge(0,b)
end
S[4995]=function(a)local b={}b.Button_levelUpFive=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_levelUp=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_exp1=58 b.Image_exp2=58 b.Image_exp3=58 b.Image_exp4=58 return b end
S[4996]=function(a)
local b={}
for c,d in pairs(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_PET))do
table.insert(b,d)
end
a:sortPetItemLower(b)
return b
end
S[4997]=function(a,b)
a._panelTouch:setVisible(false)
a._panelList[b]:setVisible(false)
a["_btnPull"..b]:setVisible(true)
a["_btnPull"..b.."_1"]:setVisible(false)
end
S[4998]=function(a,b)
a.network:sendMsg(
g.netConst.CS_CC_REVIVE,
function(c,d)
if c.err==0 and b then
b(c)
else
a:dealRespErrCode(c.err)
end
end
)
end
S[4999]=function(a,b)
a:removeItem()
a._item=b
local c=b:getSize()
a._itemW,a._itemH=c.width,c.height
g.layerManager.dragLayer:addChild(b)
end
S[5000]=function(a,b)
a:removeItem()
a.data=b
a.item=a:_creatItem(b)
a.item:setAnchorPoint(CCPoint(0.5,0.5))
a.panel_icon:addChild(a.item)
end
S[5001]=function(a,b)
a:removeItem()
a.heroInfo=b
a.item=a:_creatItem(b)
a.item:setPosition(ccp(60,35))
a.ui:addChild(a.item)
end
S[5002]=function(a,b)
super.ctor(a,b)
a._data=b.data
a._type=b.type
a._clearCall=b.clearCall
a.proxy=DecomposeProxy:ins()
a:init()
end
S[5003]=function(a,b)
super.ctor(a,b)
a.proxy=FormationProxy:ins()
a:initLayout()
a:regNote()
a.proxy:sendGetRequset(function()a:dataReady()end)
end
S[5004]=function(a,b)
super.setData(a,b)
a.data=b
a.cur_stage_index=a.proxy:getCurStageIndex()
a.cur_stage_score=a.proxy:getCurScoreByStageId(a.cur_stage_index)
a:initCell()
end
S[5005]=function(a,b)
if a._id==b.id then return end
a:_clearIcon()
a._dto=b
local c=a[string.format("_initRewardType%d",a._dto.rewardType)]
c(a)
end
S[5006]=function(a,b)
if b==BagConsts.BAG_SOUL then
return g.mainData.herosData.heroInfoMap
elseif b==BagConsts.BAG_JOB_SKILL_FRAGMENT then
return g.mainData.jobData.jobSkillMap
else
return g.mainData.bagData.bagItemsData[b]
end
end
S[5007]=function(a,b)
if not a or tolua.isnull(a)or not a._panel_cover or tolua.isnull(a._panel_cover)then
return
end
a._panel_cover:setVisible(b)
a._panel_cover:setTouchEnabled(b)
end
S[5008]=function(a,b)
local c,d=b["data"][1],b["data"][2]
a:addHero(c)
a:updateUnion()
a.formationScene:partnerShowUiPoint()
a:refreshEncourageRedP()
end
S[5009]=function(a,b)
local c=a["enter_time"]
local d=b["enter_time"]
if c==d then
local e=a["uid"]
local f=b["uid"]
return e<f
else
return c<d
end
end
S[5010]=function(a,b)local c=adapterMap[b]if a.uiAdapter then a.uiAdapter.panel:setVisible(false)end a.currentAdapterClass=c a.currentAdapterPage=b a.uiAdapter=a:getUIAdapter(b)end
S[5011]=function(a,b)
local c=g.mainData.legionCrossServerData:getGuildID()
for d,e in ipairs(a.rank_list[b])do
if c==e.cross_guild_id then
e.rank=d
return e
end
end
end
S[5012]=function(a,b)local c=function(b)if b=="fail"then a:fail()elseif b=="ok"then a:win()end end a.proxy:normalAttackResult(c,b.fightReport,true)end
S[5013]=function(a,b)
local c={b,a.arm.giftMap_darkGold[b]}
g.moduleManager.open(g.panelNameConst.armDarkGoldAttrPanel,{rank=b,arm=a.arm,darkGold_gift=c})
end
S[5014]=function(a,b,c)
super.ctor(a)
a._chapterDto=c["chapterDto"]
a._box_index=c["boxIndex"]
a._call_back=c["cb"]
a:initLayout()
a:setOutSideClose(true)
end
S[5015]=function(a,b,c)
super.ctor(a)
a.htid=nil
a.book_id=nil
a:addNote()
a:initLayout()
a:initButtonQiehuan()
a:initListView()
a:refreshUI()
end
S[5016]=function(a,b,c)
super.ctor(a)
a.proxy=CollectionProxy:ins()
a:loadRes()
a:initlayout()
a:addNoter()
a:refreshUI("init")
a:panelReady()
end
S[5017]=function(a,b,c)
super.setData(a,b)
a.tabIndex=c
local d=a.proxy.tabNameArray[a.proxy.tabType]
a.cellBtn:setTitleText(d[a.tabIndex])
end
S[5018]=function(a,b,c)
super.setData(a,b,c)
a.data=b.data
a.index=c
a.callBack=b.callBack
a._curpos=b.pos
a:updateCell()
end
S[5019]=function(a,b,c)
if b and c then
local d=a:getRowById(b)
local e=d["progress_copper_cost"]
c=c+1
if e and e[c]then
return e[c]
end
end
end
S[5020]=function(a,b,c)
if not c then
g.alertManager:showConfirmAlert(nil,g.util:tableToString(a:getEquipAttrTb(b)),"ok_string")
end
return a:getEquipAttrTb(b)[c]or 0
end
S[5021]=function(a,b,...)
super.ctor(a,b,...)
a.proxy=BagItemProxy:ins()
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[5022]=function(a)
a.buddyRecordList={}
local b=g.databaseManager.buddyReader:getAllIds()
for c,d in ipairs(b)do
a.buddyRecordList[c]=g.databaseManager.buddyReader:getRowById(d)
end
end
S[5023]=function(a)
a.costLab=a.panel:getUIByName("Label_cost")
a.checkBtn=a.panel:getUIByName("Button_check")
a.checkImg=a.panel:getUIByName("Image_check")
a.checkImg:setVisible(a.isIgnoreGold)
end
S[5024]=function(a)
a.isAttrMode=not a.isAttrMode
if(a.isAttrMode==true)then
a.button_union:setTitleText(lang("heroUnion_4"))
else
a.button_union:setTitleText(lang("heroUnion_5"))
end
a:updateListView()
end
S[5025]=function(a)a.quickUIIsShow=true a.quickUI:setVisible(a.quickUIIsShow)a._listViewQuickAdapter=ListViewWithBaseCellAdapter:new()a._listViewQuickAdapter:regUI(a.listViewShow,GreatSealLeftCell,100,50,1,100,0)end
S[5026]=function(a)
a:initListView()
a:refreshListView()
a:initReward()
local b=SuperMapTimeUtil:getOnhookPageData()
a.Label_season:setText(string.format(lang("translate_3761"),b))
a:updateTimer()
end
S[5027]=function(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
a._listView:dispose()
a._tabButtonList:dispose()
a._timeAdapter:dispose()
super:dispose()
end
S[5028]=function(a)g.assetManager:loadRes(baoxiangTX_A)g.assetManager:loadRes(baoxiangTX)g.assetManager:loadRes(baoxiangTX_A_1)g.assetManager:loadRes(baoxiangTX_A_2)g.assetManager:loadRes(baoxiangTX_A_2)g.assetManager:loadRes"common/BG_lianyufubenTX_2"end
S[5029]=function(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)
if a._giftChangeNoteKey and g.noteConst[a._giftChangeNoteKey]then
regNotification(g.noteConst[a._giftChangeNoteKey],a.updateValue,a)
end
end
S[5030]=function(a)
super.setStatus(a)
if not a._data.isPass then
g.util:shader(a.img_icon,1,true)
a.panel:setTouchEnabled(true)
else
a.panel:setTouchEnabled(false)
end
end
S[5031]=function(a)
if LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID==a._cur_build_id then
local b=a._btn_list[1]
b:setTitleText(lang("legion_info"))
local c=a._btn_list[2]
c:setTitleText(lang("legion_trends"))
end
end
S[5032]=function(a)if a._bar_effect==nil then a._bar_effect=CCArmature:create"chengbaofaguangTX"a._bar_effect:getAnimation():play("chengbaofaguangTX",-1,-1,1)a.panel_bottom:addNode(a._bar_effect)end end
S[5033]=function(a)
if a._canBuyNum==-1 then
a.label_today:setVisible(false)
else
a.label_today:setVisible(true)
a.label_today:setText(string.format(lang("can_buy_times"),a._canBuyNum))
end
end
S[5034]=function(a)
if a._listView then
local b=a._listView_bg:getSelectedIndex()
if not b then return end
a._listView:jumpToIndex(b)
a._listView_bg:jumpToIndex(b)
a._listView_line:jumpToIndex(b)
end
end
S[5035]=function(a)if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a:removeRes()a:removeNoter()end
S[5036]=function(a)
if hasNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,a)then
removeNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,a)
end
if hasNotification(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE,a)then
removeNotification(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE,a)
end
end
S[5037]=function(a)
if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
if hasNotification(g.noteConst.HERO_NEW,a)then
removeNotification(g.noteConst.HERO_NEW,a)
end
end
S[5038]=function(a)
if hasNotification(g.noteConst.BAG_OPENSLOTCALL,a)then removeNotification(g.noteConst.BAG_OPENSLOTCALL,a)end
if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
end
S[5039]=function(a)
if hasNotification(g.noteConst.NOTE_BABEL_TOWER_FIGHT_CLOSE,a)then
removeNotification(g.noteConst.NOTE_BABEL_TOWER_FIGHT_CLOSE,a)
end
if hasNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_BUFF,a)then
removeNotification(g.noteConst.NOTE_BABEL_TOWER_UPDATE_BUFF,a)
end
end
S[5040]=function(a)
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
if hasNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapBrawlConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
end
S[5041]=function(a)
if hasNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
end
S[5042]=function(a)
if not a._openTimeTicker then
a._openTimeTicker=g.timerManager:addTimer(1,function()
if a._tickTimeText then
a:_tickTimeText()
else
Logger.showFatal("TimingComponent openTimer self._tickTimeText==nil")
end
end,nil,0)
end
end
S[5043]=function(a)
if not a.dragSlot then a.dragSlot={}end
for b,c in pairs(a.dragSlot)do
c:dispose()
end
a.dragSlot={}
DragManager:ins():clearSlotList()
end
S[5044]=function(a)
if not a.isStart then
local b=function()super.close(a)end
a._proxy:clearTreasureCartInfo(a.ready_treasure_cart.cart_id,b)
a.isStart=nil
else
super.close(a)
end
end
S[5045]=function(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_COUPLETS)then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_58)
end
S[5046]=function(a)
local b=a.monsterSp:getParent():convertToWorldSpace(ccp(a.monsterSp:getPosition()))
local c=a.monsterSp:getMonsterSize()
return b.y+c.height/2<0
end
S[5047]=function(a)
local b=a.proxy.listData[a.day]
a.button_select_two:setTitleText(b[2]["des"])
a.button_select_three:setTitleText(b[3]["des"])
a:setListData()
end
S[5048]=function(a)
local b=a.tabButtons.currentBtn:getTag()
local c={}
if b==g.shopConst.BT_SHOP then
a._listViewAdapter:resetData(a.proxy:getShopItemsByType(g.shopConst.BT_SHOP))
end
end
S[5049]=function(a)
local b=a.techDto.curExp
local c=a.techDto:getUpgradeTotalExp()
a.Label_exp:setText(b)
a.Label_needExp:setText(c)
a.ProgressBar_38:setPercent(b/c*100)
end
S[5050]=function(a)local b=a:getCollectioPloyStaticData()for c,d in ipairs(b)do if a:hasPloyById(d.ploy_id)and(not a:unlockPloyById(d.id))then return true end end return false end
S[5051]=function(a)local b=a:getCollectionFashionExStaticData()for c,d in ipairs(b)do if a:hasGodFashionExById(d.dress_id)and(not a:unlockFashionExById(d.id))then return true end end return false end
S[5052]=function(a)local b=a:getCollectionFashionStaticData()for c,d in ipairs(b)do if a:hasFashionById(d.fashion_id)and(not a:unlockFashionById(d.id))then return true end end return false end
S[5053]=function(a)local b=a:getCollectionGodArmStaticData()for c,d in ipairs(b)do if a:hasGodArmById(d.halidom_id)and(not a:unlockGodArmById(d.id))then return true end end return false end
S[5054]=function(a)local b=a:getCollectionHalidomStaticData()for c,d in ipairs(b)do if a:hasHalidomById(d.halidom_id)and(not a:unlockHalidomById(d.id))then return true end end return false end
S[5055]=function(a)
local b=g.mainData.collectionData:getLikeNum()
a._label_likestimes:setText(string.format(lang("translate_2897"),b))
a._button_like_reward:setVisible(false)
a._rp_like_reward:setVisible(false)
end
S[5056]=function(a)local b=g.mainData.gameAssistantData:getCheckAutoInfo(a.__data.id)local c=function()a:updateCheckButton()end a._proxy:sendSetAuto(a.__data.id,not b,c)end
S[5057]=function(a)
local b=function(b)
a:update(b)
g.moduleManager.open(g.panelNameConst.godArmUpgradeOkPanel,{["arm"]=b})
end
a.proxy:upgradeGodArm(a.item,b)
end
S[5058]=function(a)local b=true for c,d in pairs(a.costItem)do local e=g.mainData.bagData:getNumByTempId(d.id)if e<d.num then b=false break end end return b end
S[5059]=function(a)local b={}b.Button_back=function()a:close()end b.Button_change1=function()a:leftHandler()end b.Button_change2=function()a:rightHandler()end return b end
S[5060]=function(a)local b={}b.Button_exit=function()a:close()end b.Button_strength=function()a:onButtonStrength()end b.Button_strength_auto=function()a:onButtonStrengthAuto()end return b end
S[5061]=function(a)local b={}b.Button_progress=function()a:onButtonProgress()end b.Image_frame1=function()a:onTouchSlot1()end b.Image_frame2=function()a:onTouchSlot2()end return b end
S[5062]=function(a)
local b={}
b["Button_show"]=function()a:btCallBack()end
b["Image_item"]=function()g.moduleManager.open(g.panelNameConst.counsellorArmFragmentPanel,a._data)end
return b
end
S[5063]=function(a)
local b={}
for c,d in ipairs(a:getGodAnimal())do
if not d:isRedOrGold()and not d:isUpDarkGold()then
table.insert(b,d)
end
end
return b
end
S[5064]=function(a)
local b={}
for c,d in ipairs(a:getSpirit())do
if d.dbItem.if_refinery==1 then
table.insert(b,d)
end
end
a:sortSpiritItemLower(b)
return b
end
S[5065]=function(a,b)
a.currentSelect=b
a.proxy.currentItem=a.currentSelect
a.buyPanel=g.shopManager.shopBuyPanel[a.proxy.shopType]
g.moduleManager.open(a.buyPanel,a.currentSelect)
end
S[5066]=function(a,b)
a.heroInfo=b["heroInfo"]
a.quality=b["quality"]or 5
a.level=b["level"]or 1
a.attr_before=b["attr_before"]
a.attr_after=b["attr_after"]
end
S[5067]=function(a,b)
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
S[5068]=function(a,b)if a._guideNextCb then a._guideNextCb()a._guideNextCb=nil end local c=a[string.format("slot_%s",b)]if c:isOpen()then a.onTouchPosition(b)end end
S[5069]=function(a,b)
if a._list_Offset<a._all_list_num then
g.network:sendMsg("top.getWorldFightForceRank",function(c,d)
a:listServeParse(c,b)
end,{a._list_Offset,a._add_one_limit})
end
end
S[5070]=function(a,b)
if a.bEquipAttrAll==1 then
local c=(a.attrMap[b]or 0)+(a.equipAttrMap[b]or 0)
return c
else
return a.attrMap[b]or 0
end
end
S[5071]=function(a,b)
if(not b)then
g.util:shader(a.panel,1,true)
else
g.util:shader(a.panel,0,true)
a.label_des:setVisible(true)
end
end
S[5072]=function(a,b)
local c=CCArmature:create(b)
local d=c:getAnimation()
d:play(b,-1,-1,1)
c:setAnchorPoint(ccp(0.5,0.5))
return c
end
S[5073]=function(a,b)local c=b.data for d,e in pairs(c)do a:slotAddItem(d,e)local f=a:getSlot(d)end a:updateCallback()a:onBagChange()end
S[5074]=function(a,b)
local c=b["data"]
if(c["yanWuPos"])then
local d=a:getSlot(c["yanWuPos"])
d:addItem(c)
end
a.updateCallback()
a:checkSlots()
end
S[5075]=function(a,b)
local c=g.databaseManager.monsterReader:getRowById(b)
local d=g.databaseManager.monsterTmplReader:getRowById(c["prototype_id"])
a:_initSkill(d)
a:addArmature(c["prototype_id"])
end
S[5076]=function(a,b)
local c=g.mainData.bagData:getGodArms()
if not c then
return false
end
for d,e in ipairs(c)do
if e.dbItem.id==b then
return true
end
end
return false
end
S[5077]=function(a,b)
local c={}
for d=1,4 do
local e=math.random(#b)
table.insert(c,b[e])
table.remove(b,e)
end
return c
end
S[5078]=function(a,b,c)
super.ctor(a)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a._tempWidgetTable={}
a._reward=c.reward
a:dataReady()
end
S[5079]=function(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.godAnimalMainPanel,{item=a.data,["is_other_view"]=true})
end
end
S[5080]=function(a,b,c)
if#b<=0 then return end
g.network:sendMsg(a:refineryAwakeMethodName(),function(b,d)a:onRefineryAwakeOneBtn(b,c,d)end,{b})
end
S[5081]=function(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("ArmFragmentGuideCell")
if d~=nil then
return d
end
d=ArmFragmentGuideCell:new()
d:setCellType("ArmFragmentGuideCell")
d:setTouch(a._isNotOpenOtherModule)
return d
end
S[5082]=function(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("HeroGuideCell")
if d~=nil then
return d
end
d=HeroFragmentGuideCell:new()
d:setCellType("HeroGuideCell")
d:setTouch(a._isNotOpenOtherModule)
return d
end
S[5083]=function(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("ShopQuickChooseCell")
if d~=nil then
return d
end
d=ShopQuickChooseCell:new()
d:setCellType("ShopQuickChooseCell")
d:setProxy(a._proxy)
return d
end
S[5084]=function(a,b,c)
local d=c.dbItem["attrBaseMap"][b]or 0
local e=c.dbItem["attrGrowMap"][b]or 0
local f=(d+c.reinforce_level*e)
return f
end
S[5085]=function(a,b,c)local d=function(d,e)a:onReceiveEnergy(d,e,c,b)end g.network:sendMsg(g.netConst.CS_FRIEND_RECEIVE_ENERGY,d,{b.uid})end
S[5086]=function(a,b,c,d)
if a.userData then
a.userData:dispose()
a.userData=nil
end
a.userData=SuperMapUsersData:new({selfInfo=b,otherInfo=c,selfInfoUid=d})
end
S[5087]=function(a,b,c,d,e,f)
if(b=="ok")then
g.mainData.heroFormationData.formationBookInfo:setLevelup(d,e)
if(f)then
f()
end
FormationTipUtil:showFcTip()
end
end
S[5088]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rewardList,ActivityRewardCell,166,5,1,166,0)
local b=a:getListData()
a._listViewAdapter:resetData(b)
end
S[5089]=function(a)
a:_removeNoter()
if a._spine then
a._spine:dispose()
a._spine=nil
end
if a._listRewardViewAdapter then
a._listRewardViewAdapter:dispose()
a._listRewardViewAdapter=nil
end
super.dispose(a)
end
S[5090]=function(a)
g.bindableDataChecker:checkDataAvialable(
function()g.moduleManager.open(g.sceneNameConst.heroLegendScene,nil,true)end,
{g.mainData.heroLegendRaffleData,g.mainData.heroLegendBookData,g.mainData.heroLegendCopyData}
)
end
S[5091]=function(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a:setPosition(ccp(-60,190))
a:initLayout()
a.isShowItem=true
a:setTaskRpState()
a:_addNoter()
end
S[5092]=function(a)
super.ctor(a)
a:setPosition(ccp(600,590))
a.isShowItem=true
a:initLayout()
a:addBindSetter()
a:_energyChange()
a:_goldChange()
a:_itemChange()
end
S[5093]=function(a)
super.dispose(a)
a.proxy=nil
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._timeCloseLblAdapter then
a._timeCloseLblAdapter:dispose()
a._timeCloseLblAdapter=nil
end
end
S[5094]=function(a)
for b,c in ipairs(g.mainData.heroFormationData["arming"])do
for d=1,4 do
local e=c:getArm(d)
if(e==nil)then
return false
end
end
end
return true
end
S[5095]=function(a)
for b,c in ipairs(g.mainData.heroFormationData["arming"])do
for d=5,6 do
local e=c:getArm(d)
if(e==nil)then
return false
end
end
end
return true
end
S[5096]=function(a)
if(g.mainData.userdata.level<g.mainData.userdata.currentConfig["open_soul_generals"])then
g.alertSuspend:showAlert(lang("pet_10"))
return
end
g.moduleManager.open(g.panelNameConst.soulGeneralPanel)
end
S[5097]=function(a)
local b=a._proxy:getInfoData()
local c=b["qq"]
if a._lb_qq then
if c then
a._lb_qq:setText(c)
else
a._lb_qq:setText(lang("legion_not_set"))
end
end
end
S[5098]=function(a)
local b=a.db:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=a.db:getRowById(e)
table.insert(c,f)
end
return c
end
S[5099]=function(a)local b=function()a:updateLockButton()end if a.item:getIsLock()then a.proxy:sendGodArmUnLock(a.item,b)else a.proxy:sendGodArmLock(a.item,b)end end
S[5100]=function(a)local b=0 for c,d in pairs(a._proxy.baoWuMatrialMap)do b=b+d end local e=b>0 a.btn_strength:setVisible(e)a.btn_autoAdd:setVisible(not e)end
S[5101]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shortcutBuy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[5102]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_thumbsup"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_pageRight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_pageLeft"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[5103]=function(a)
local b={}
b["Button_battle"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
b["Button_battle2"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
b["Button_sweep"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_plus"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
return b
end
S[5104]=function(a)
local b={}
b["Button_buy1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buy2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buyAll"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLOSE
return b
end
S[5105]=function(a)
local b={}
b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_impeachment"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_remove"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[5106]=function(a)
local b={}
b["Button_chuji"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhongji"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gaoji"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_preview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[5107]=function(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLOSE
b["Button_voice"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_expression"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_send"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
S[5108]=function(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_reduce10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
return b
end
S[5109]=function(a)
local b={}
b["Button_enter"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_attr_down1"]=g.soundConst.SOUND_SELECTED
b["Image_attr_down2"]=g.soundConst.SOUND_SELECTED
return b
end
S[5110]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refinery"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_addLimit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sell"]=g.soundConst.SOUND_REFINERY_BTN
return b
end
S[5111]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refinery"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_addLimit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sell"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[5112]=function(a)
local b={}
b["Button_reduce10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add10"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[5113]=function(a)
local b={}
b["Button_rename"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_clanIcon"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_password"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_clanqq"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[5114]=function(a)
local b={}
b["Button_sweep"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sweep1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buyNum"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fight"]=g.soundConst.SOUND_TX_UI_FUBEN
return b
end
S[5115]=function(a)
local b={}
for c,d in ipairs(a._dbReader["privilege1"])do
table.insert(b,{item=d,isGetState=a.btnState})
end
a._listView_dailyGet:resetData(b)
end
S[5116]=function(a,b)
a.panel_attr:setVisible(b)
a.label_des:setVisible(not b)
if(a.icon_list)then
for c,d in pairs(a.icon_list)do
d:setVisible(not b)
end
end
end
S[5117]=function(a,b)
super.ctor(a)
a._icon=nil
a._sizeType=tonumber(b)or g.priceTypeConst.TYPE_3
local c=SIZE[a._sizeType]
a:setSize(CCSize(c,c))
end
S[5118]=function(a,b)
super.ctor(a)
a._icon=nil
a._sizeType=tonumber(b)or g.priceTypeConst.TYPE_5
local c=SIZE[a._sizeType]
a:setSize(CCSize(c,c))
end
S[5119]=function(a,b)
if a.RivalUserList[tostring(b)]then
return a.RivalUserList[tostring(b)]
end
for c,d in ipairs(a.GuildUserList)do
if d.Uid==b then
return d
end
end
end
S[5120]=function(a,b)
if a.counsellor and next(a.counsellor)then
local c=0
for d,e in pairs(a.counsellor)do
c=c+e:getAttr(b)
end
return c
else
return 0
end
end
S[5121]=function(a,b)
if g.mainData.userdata.gold>=b then
return true
else
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_4"),tip2=lang("buyCoin_5")})
return false
end
end
S[5122]=function(a,b)
if(a._item)then
local c=b.x*g.layerManager.selfAdaptation_scaleX
local d=b.y*g.layerManager.selfAdaptation_scaleX
a._item:setPosition(ccp(c,d))
end
end
S[5123]=function(a,b)
local c=CCNode:create()
local d=CCSprite:create(b)
c:addChild(d)
local e=CCClippingNode:create()
e:setAlphaThreshold(0.05)
e:setStencil(c)
return e
end
S[5124]=function(a,b)local c=a.select_oneKeyIndex_map[a.select_attr_index]if c and c==b then a.select_oneKeyIndex_map[a.select_attr_index]=nil else a.select_oneKeyIndex_map[a.select_attr_index]=b end a:updateOneKeyIndex()end
S[5125]=function(a,b)
local c=a:getItem()
if(a.id)then
c:unbindFormationPos()
a.id=nil
end
a:setCalculateFlag()
a:_calculateAttr()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
S[5126]=function(a,b)
local c=adapterMap[b]
if(a.uiAdapter)then
a.uiAdapter.panel:setVisible(false)
end
a.currentAdapterClass=c
a.currentAdapterPage=b
a.uiAdapter=a:getUIAdapter(b)
end
S[5127]=function(a,b)local c=b.armInfo.armingDetail for d=1,SLOT_NUM do local e=slot2Arm[d]local f=c[tostring(e)]if f then a:slotAddArm(d,f)end end end
S[5128]=function(a,b)local c=b.armInfo.armingDetail for d=1,SLOT_NUM do local e=slot2Arm[d]local f=c[tostring(e)]if f then a:slotAddItem(d,f)end end end
S[5129]=function(a,b)
local c=b.data["hero"]
local d=b.data["pos"]
a.defenderItem[d]:setData({head=c,index=d,cart_id=a.ready_treasure_cart.cart_id})
end
S[5130]=function(a,b)
local c=g.itemFactory:getRecord(b).composit_hero_id
if g.mainData.heroFormationData:isHaveHero(c)then return 3 end
if g.mainData.heroFormationData:isUnionNeedHero(c)then return 5 end
return 0
end
S[5131]=function(a,b)
local c=function(...)
a:removeFightBeginUI()
b()
end
local d=a.data
d.cb=c
a.ui=PVPFightStartUI:new(d)
a:addWidget(a.ui)
end
S[5132]=function(a,b)
local c=1
local d=a._configDbReader:getRowById(1).passenger_limitNum
if d[tonumber(b)]then
c=d[tonumber(b)][2]
else
c=1
end
return c
end
S[5133]=function(a,b,c)
a.listTemp[b]=c
a.mapTemp={}
for d,e in pairs(a.listTemp)do
a.mapTemp[e]=true
end
sendNotification(g.noteConst.FORMATION_SET_ATTACK_SEQ)
end
S[5134]=function(a,b,c)
super.ctor(a,b)
a.item=c
a.proxy=PloyProxy:ins()
a:_initLayout()
a:setOutSideClose(true)
a:update()
a:regNoter()
end
S[5135]=function(a,b,c)
super.ctor(a,b,c)
a._type=c.type
a._data=c.data
a._fixNum=c.fixNum or 0
a:regNote()
a:_initLayout()
end
S[5136]=function(a,b,c)
super.setData(a,b,c)
a.id=b
a.item=g.mainData.ployData.ployItemMap[b]
a.level=a.item.progress_level
a:setStatus()
end
S[5137]=function(a,b,c)
if not c then return b end
local d={}
for e,f in ipairs(b)do
if f.dbItem.position~=c then
table.insert(d,f)
end
end
return d
end
S[5138]=function(a,b,c)
if not c then return b end
local d={}
for e,f in ipairs(b)do
if f.dbItem.prototype~=c then
table.insert(d,f)
end
end
return d
end
S[5139]=function(a,b,c)local d=HeroFormationInfo:new()d:init(b)FormationProxy:ins().heroFormationInfo=d g.moduleManager.open(g.sceneNameConst.formationSceneOther,{ban_touch_all=true},true)end
S[5140]=function(a,b,c,d,e,f)
if a._effect_util then
local g=function()
if d then
d(e)
end
end
a._effect_util:playSucessEffect("jinglian",b,c,g,f)
end
end
S[5141]=function(a)a._in_advance_req=nil a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true a:removeArm()if not a._arm then return end a:updateBaseInfoLayer()a:initCostItems()a:setAttr()end
S[5142]=function(a)a._layout=g.baseJsonUI:new"UI_destiny_star"a:addChild(a._layout)a._nameLbl=a._layout:getUIByName"Label_name"g.util.addLabelStroke(a._nameLbl)a._starContainer=a._layout:getUIByName"Panel_star"end
S[5143]=function(a)
a.record=a.item.dbItem
a.isProgressMax=a.item.progress_level>=a.item:getProgressMax()
if a.isProgressMax then
a:updateValue_max()
else
a:updateValue_normal()
end
a:updateGift()
end
S[5144]=function(a)
a.record=a.item.dbItem
a.isStarMax=a.item.star_level>=a.item:getStarMax()
if a.isStarMax then
a:updateValue_max()
else
a:updateValue_normal()
end
a:updateGift()
end
S[5145]=function(a)a.sprite=g.spineSpriteManager:getEffectSprite("molongld","molongld")a.panel_pos:addChild(a.sprite)a.sprite:setPosition(ccp(45,-200))a.sprite:playAnimation("STAND",true)end
S[5146]=function(a)
a:loadRes()
a:initRichTextTable()
a:initLayout()
a:initButtons()
a:initPanelData()
a:showSubPanel(a._type)
a:panelReady()
a:initResouceUI()
a:updateResourceUI()
end
S[5147]=function(a)
a:updateItemNum()
local b={a.item[1],a.item[2],a.item_num}
if a._icon then
a._icon.lblIconNum:setText(tostring(a.item_num))
end
end
S[5148]=function(a)
g.mainData.bagData:bindSetter("bagItemTbRemove",a.bindBagDataRemove,a)
g.mainData.bagData:bindSetter("bagItemTbAdd",a.bindBagDataAdd,a)
g.mainData.bagData:bindSetter("bagItemNumChange",a.bindNumChange,a)
end
S[5149]=function(a)
g.mainData.legionCrossServerData:unbindSetter("_guild_build_change",a)
g.mainData.legionCrossServerData:unbindSetter("_guild_name",a)
g.mainData.legionCrossServerData:unbindSetter("_guild_qq_change",a)
g.mainData.legionCrossServerData:unbindSetter("_guild_icon_change",a)
end
S[5150]=function(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.regBagDataChange,a)
regNotification(g.noteConst.HUNSHI_TECH_REFRESH,a.refreshPanel,a)
regNotification(g.noteConst.HUNSHI_TECH_GO,function()a:close()end,a)
end
S[5151]=function(a)
for b,c in ipairs(a._slotList)do
if(a._item)then
if(a:isPointOutRect(c.rect)==false)then
c:onTouchOverEnd(a._item,a._sourceUI)
end
end
end
end
S[5152]=function(a)
if a._items then
for b,c in pairs(a._items)do
if c and not tolua.isnull(c)then
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
end
a._items={}
end
S[5153]=function(a)
if a.armature_tubiao then return end
local b=142
local c=ccp(b/2-8,b/2+10)
a.armature_tubiao=UIEffectUtil:playArmature("halidom_idle_slot_effect",nil,c,0,a.panel_effect)
end
S[5154]=function(a)if a.is_ban_button then return end local b=a.item:getLastRealWashId(a.attr_index)if b then a.proxy:sendGodArmRealWashCancel(a.item,a.attr_index,function()a:onWashFinish()end)end end
S[5155]=function(a)if a.sprite then if a.sprite.dispose then a.sprite:dispose()end if a.sprite.removeFromParentAndCleanup then a.sprite:removeFromParentAndCleanup(true)end a.sprite=nil end a:removeAllChildrenWithCleanup(true)end
S[5156]=function(a)
if(a.armature)then
if a.armature.class_name=="LihuiSprite"then
a.armature:dispose()
end
if a.armature:getParent()then
a.armature:removeFromParentAndCleanup(true)
end
a.armature=nil
end
end
S[5157]=function(a)local b=ImageView:create()b:setAnchorPoint(ccp(0,0))b:loadTexture(string.format("%s%s",g.resPathConst.GameImage,a.itemIcon))a.Panel_item:addChild(b)end
S[5158]=function(a)
local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))
b:setPosition(ccp(25,25))
b:loadTexture("jsonUI/publicSource/icon/public_icon_plus.png")
UIEffectUtil:playFadeOutAndFadeIn(b,1.5,1.5)
return b
end
S[5159]=function(a)
local b=a._dataClass._giftExchangeChoiceInfo[a._type]
a.tfd_exchangeNum:setText(b)
a.lb_challengeNum:setVisible(b>0)
a.lb_challengeNum:setText("+"..a.data[2]*b)
end
S[5160]=function(a)local b=a._listViewQuickAdapter:getSelectedIndex()if a.queue.currentItem and a.queue.currentItem~=a.queue[b]then a.queue.currentItem=a.queue[b]a:touchChangeGreatSeal()end end
S[5161]=function(a)
local b=a._panel_data[a._type]["class_name"]
local c=a._sub_panel_data[b]
if c then
c:checkAddInfo()
a._proxy:resetCanSwapDataByType(a._type)
end
super.backPanel(a)
end
S[5162]=function(a)
local b=a:getArm()
local c={}
for d,e in ipairs(b)do
if e.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE then
table.insert(c,e)
end
end
return c
end
S[5163]=function(a)
local b=a:getRefineryPet()
local c={}
for d,e in ipairs(b)do
if e.dbItem.quality<=g.itemQualityConst.ITEN_QUALITY_PURPLE then
table.insert(c,e)
end
end
return c
end
S[5164]=function(a)
local b=g.databaseManager.heroReader:getRowById(a._data["htid"])
local c=g.databaseManager.fashionReader:getRowById(a._data["dress_id"])
return c["head_pic"][a.record.sex]
end
S[5165]=function(a)
local b=g.priceIconFactory:createIconByTable(a._dto.rewards[1],a._iconType,false,g.priceTypeConst.TIPS_TYPE_NONE)
b:setAnchorPoint(CCPoint(0.5,0.5));
a:addChild(b)
end
S[5166]=function(a)local b=function()a:updateLockButton()end if not a.heroInfo:getIsLock()then a.proxy:sendLock(a.heroInfo,b)else a.proxy:sendUnLock(a.heroInfo,b)end end
S[5167]=function(a)
local b={}
b["Button_confirm"]=function(...)if a.fun then a.fun()end a:close()end
b["Button_cancel"]=function(...)a:close()end
return b
end
S[5168]=function(a)
local b={}
b["Button_pk"]=function()
if a._fightCb then a._fightCb()end
end
b["Button_army"]=function()
g.moduleManager.open(g.panelNameConst.formationPanel)
end
return b
end
S[5169]=function(a)
local b={}
for c,d in pairs(a["partner"])do
local e=g.mainData.herosData:getHeroInfo(d)
if(e)then
table.insert(b,e)
end
end
return b
end
S[5170]=function(a)
local b={}
for c,d in pairs(g.mainData.herosData.heroInfoMap)do
if d:isOnFormation()==false then
table.insert(b,d)
end
end
a:sortHeroLower(b)
return b
end
S[5171]=function(a,b)
a.label_name:setText(b[1])
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(tonumber(b[2]))))
a.label_attack:setText(b[3])
end
S[5172]=function(a,b)
super.ctor(a,b)
a.proxy=UserInfoProxy:ins()
g.assetManager:loadRes(TRANSFER_EFFECT)
g.assetManager:loadRes(COMPOSE_LANGUANG)
g.assetManager:loadRes(COMPOSE_FAZHEN)
a:initLayout()
end
S[5173]=function(a,b)
if a.curSpeedX and a.curSpeedY then
local c=a:getPositionX()+a.curSpeedX*b
local d=a:getPositionY()+a.curSpeedY*b
a:setPosition(c,d)
end
end
S[5174]=function(a,b)
if not b then
return
end
if b==1 then
return"juntuanzhandouTX_3",g.soundConst.SOUND_LEGION_BATTLE_FIGHT_3
elseif b==2 then
return"juntuanzhandouTX_2",g.soundConst.SOUND_LEGION_BATTLE_FIGHT_2
elseif b>=3 then
return"juntuanzhandou_nv",g.soundConst.SOUND_LEGION_BATTLE_FIGHT_1
end
end
S[5175]=function(a,b)
if(b==nil)then return end
if(a._points)then
for c,d in ipairs(a._points)do
if(d._copyId==b)then
d:showLinkGuideHand()
return
end
end
end
end
S[5176]=function(a,b)
local c=b.data
local d=a:selectActivityItem(c["key"],a.openBtns)
local e=a._listViewAdapter:getCellByIndex(d)
if e then
e:setRedPointVisible(c["isShow"])
end
end
S[5177]=function(a,b)
local c=b.data
local d=c.id
local e=c.index
local f=c.num
if c.flag=="ActivityDiscountCell"then
a.proxy:shopBuy(d,e-1,f)
end
end
S[5178]=function(a,b)
local c=b:getBuildFightQuene()
local d={}
for e,f in ipairs(c)do
local g={buildInfo=b,doBattleBeginArmyDto=f}
table.insert(d,g)
end
return d
end
S[5179]=function(a,b)
local c=b["id"]
a.heroInfo=b["heroInfo"]
a:clearIcon()
a.icon_list={}
a:setId(c)
a:setAttrs()
a:showPanelAttr(b["isAttrMode"])
end
S[5180]=function(a,b)
local c=g.tiledUtil:simplreCoorToKey(b)
if a._itemsData[c]then
a._itemsData[c]:dispose()
a._itemsData[c]=nil
end
a.mapObjectsDto:removeTileObjectByCoorId(c)
end
S[5181]=function(a,b,c)
a:addDataToList(a._search_list,b.data)
a._all_search_num=tonumber(b.count)
a._search_Offset=tonumber(b.offset)+LegionCrossServerConst.PGGE_REQUEST_NUM
sendNotification(g.netConst.CS_LEGION_CROSS_SERVER_SEARCHGUILD)
end
S[5182]=function(a,b,c)
super.ctor(a,b)
a._choose1=false
a._choose2=false
a._proxy=ActHeroesTreasureProxy:ins()
a:initLayout()
a:_initData(c)
a:setOutSideClose(true)
end
S[5183]=function(a,b,c)
super.ctor(a,b,c)
a.data=c
a._proxy=SuperMapMapProxy:ins()
a:initLayput()
a:setData()
AudioEngine.playEffectByID(g.soundConst.SOUND_TX_SL_SHENGLIMIANBAN)
end
S[5184]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a._index=c
a.img_sign:setVisible(a.proxy.itemChoose.index==a._index)
a:addItemIcon(b)
end
S[5185]=function(a,b,c)
local d=FormationSlot:new()
d:regUI(b)
d:setIndex(c)
d.image_frame=a.panel:getUIByName("Image_frame"..c)
d.image_frame:setVisible(false)
return d
end
S[5186]=function(a,b,c)
local d=a.dbItem["attrBaseMap"][b]or 0
local e=a.dbItem["attrGrowMap"][b]or 0
local f=(d+(c-1)*e)
return f
end
S[5187]=function(a,b,c,d)
if not b then return end
local e=a._linkMap[b]
if e then
e(a,c,d)
if b~=LinkTargetTypeConst.TARGET_TYPE_ARENA then
if d then d()end
end
end
end
S[5188]=function(a,b,c,d)
local e=a.jsonUI:getUIByName(b)
local f=a.jsonUI:getUIByName(c)
local g=d:new()
g:regUi(e,f,false)
return g
end
S[5189]=function(a,b,c,d)local e=a.jsonUI:getUIByName(b)local f=a.jsonUI:getUIByName(c)local g=d:new()g:regUi(e,f,true)return g end
S[5190]=function(a,b,c,d)
local e=b["exp"]
local f=b["newlv"]
b["addExp"]=e-d.progress_exp
d:setProgressLevel(f,e)
sendNotification(g.noteConst.GODANIMAL_PROGRESS_OK,b)
end
S[5191]=function(a,b,...)
super.ctor(a,b,...)
local c={...}
a.proxy=DecomposeProxy:ins()
a:initLayout()
a:initListView()
a:updateData(c[1])
end
S[5192]=function(a)a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true a:removeArm()if a._arm==nil then return end a._time_last=0 a:updateBaseInfoLayer()a:setAttr()a:refreshMaterial()end
S[5193]=function(a)a.flashArm=CCArmature:create(ENVELOPE_FLASH_ARM)local b=a.flashArm:getAnimation()b:play(ENVELOPE_FLASH_ARM)a.envelopeImg:addNode(a.flashArm)a.flashArm:setPosition(ccp(0,0))end
S[5194]=function(a)a.is_ban_button=nil if g.openTest==false then g.alertSuspend:showAlert(string.format(lang"shen_63",a.heroInfo:getWashCount(a.select_attr_index)))end a:updateAttrItem()AudioEngine.playEffectByID(496)end
S[5195]=function(a)a.is_ban_button=nil if g.openTest==false then g.alertSuspend:showAlert(string.format(lang"shen_63",a.item:getRealWashCount(a.attr_index)))end a:updateAttrItem()AudioEngine.playEffectByID(496)end
S[5196]=function(a)a.loopArm=CCArmature:create(ENVELOPE_LOOP_ARM)local b=a.loopArm:getAnimation()b:play(ENVELOPE_LOOP_ARM)a.envelopeBackPnl:addNode(a.loopArm)a.loopArm:setPosition(ccp(0,0))end
S[5197]=function(a)
a.openArm=CCArmature:create(ENVELOPE_OPEN_ARM)
local b=a.openArm:getAnimation()
b:play(ENVELOPE_OPEN_ARM)
a.envelopeBackPnl:addNode(a.openArm)
a.openArm:setPosition(ccp(0,100))
end
S[5198]=function(a)
a.panel=g.baseJsonUI:new("UI_arm_colorGold_giftintro")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI()
end
S[5199]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_trayGold_giftintro")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI()
end
S[5200]=function(a)a.starArm=CCArmature:create(ENVELOPE_STAR_ARM)local b=a.starArm:getAnimation()b:play(ENVELOPE_STAR_ARM)a.envelopeBackPnl:addNode(a.starArm)a.starArm:setPosition(ccp(0,0))end
S[5201]=function(a)
g.assetManager:removeRes("common/fubenrenchuxianTX")
a:_clearSwordArmature()
a._headImg:stopAllActions()
if a._linkGuideHand then
a._linkGuideHand:dispose()
end
a._linkGuideHand=nil
a._jsonUI=nil
super.dispose(a)
end
S[5202]=function(a)for b,c in pairs(a.itemIcon)do local d=g.mainData.bagData:getNumByTempId(b)c:updateNums(d)local e=a.itemPlus[b]e:setVisible(d<=0)end end
S[5203]=function(a)if a._cost_icons then for b,c in pairs(a._cost_icons)do if c and not tolua.isnull(c)then c:removeFromParentAndCleanup(true)end end end a._cost_icons={}a._cost_icon_labels={}end
S[5204]=function(a)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end local b=a._proxy:sendArmUpgradeLevelRequest(a._arm,1)if b then a._lst_send_success=nil a._bag_is_update=nil end end
S[5205]=function(a)
if not a._cd_timer then
a._cd_timer=g.timerManager:addTimer(1,function()a:cdTimeUpdate()end,
function()a:cdTimerClose()end,a.sec,nil,nil,0)
end
end
S[5206]=function(a)
if(a.heroInfo:isProgressMax())then
a.panel_attr_after:setVisible(false)
a:updateValue_max()
a:updateGift()
else
a.panel_attr_after:setVisible(true)
a:updateValue_normal()
a:updateGift()
end
end
S[5207]=function(a)
local b=a.dbItem.before_gold or a.dbItem.id
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
a:resetDataByTid(b)
a.gold_rank=0
a:_calculateAttr()
end
S[5208]=function(a)
local b=a.itemData.BuildHP
local c=a.itemData:getDb().build_blood
a.Label_xue:setText(string.format("%s/%s",b,c))
a.ProgressBar_xue:setPercent(b/c*100)
end
S[5209]=function(a)
local b=g.mainData.configData:getConfig("legionCrossFreightFilter_new")
local c={}
for d,e in ipairs(a._cartFilter)do
c[d]=e
end
g.mainData.configData:setConfig("legionCrossFreightFilter_new",c)
end
S[5210]=function(a)
local b=g.mainData.contestData:getPromotionHeroData()
local c={}
for d,e in pairs(b)do
if e:isWinerByState(ContestConst.CONTEST_TIME_STATE_GET4)then
table.insert(c,e)
end
end
return c
end
S[5211]=function(a)local b=g.mainData.heroFormationData.list local c={}for d,e in pairs(b)do local f=g.mainData.herosData:getHeroInfo(e)table.insert(c,f)end return c end
S[5212]=function(a)
local b=g.mainData.herosData:getMajorHeroInfo()
local c={}
for d,e in pairs(a.position)do
if e and e~=b["hid"]then
c[d]=e
end
end
return c
end
S[5213]=function(a)local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"local c=ImageView:create()c:setAnchorPoint(CCPoint(0,0))c:loadTexture(b)c:setPosition(ccp(10,-5))return c end
S[5214]=function(a)
local b={}
b["Button_advance"]=function()a:_lvUpHandler()end
b["Button_directive"]=function()a:_directWash()end
b["Button_auto"]=function()a:_autoWash()end
return b
end
S[5215]=function(a)
local b={}
b["Button_exit"]=function()a:closeHandler()end
b["Button_formation"]=function()a:formationHandler()end
b["Button_explain"]=function()a:explainHandler()end
return b
end
S[5216]=function(a)local b={}b["Button_get"]=function()a.proxy:sendRecReward(a.dto)end b["Button_goto"]=function()g.linkTargetManager:linkById(a.dto.dbData.link_target_id)end return b end
S[5217]=function(a)
local b={}
b["Button_goto"]=function()
g.linkTargetManager:linkById(a.data.jumpID)
end
b["Button_get"]=function()
a._proxy:getTaskRewardRequest(a.data.id)
end
return b
end
S[5218]=function(a)
local b={}
b["Button_progress"]=function()a:onButtonProgress()end
b["Image_frame1"]=function()a:onTouchSlot1()end
b["Image_frame2"]=function()a:onTouchSlot2()end
return b
end
S[5219]=function(a)
local b={}
b["Button_reduce500"]=function()a:reduce500()end
b["Button_add500"]=function()a:add500()end
b["Button_buy"]=function()a:quickBuy()end
return b
end
S[5220]=function(a)
local b={}
b["Button_sure_post"]=function()a:announceHandler()end
b["Button_sure_slogan"]=function()a:declarationHandler()end
b["Button_set"]=function()a:settingHandler()end
return b
end
S[5221]=function(a)
local b={}
b["Button_toRed"]=2
b["Button_exit"]=2
b["Panel_touch"]=58
b["Panel_icon1"]=58
b["Panel_icon2"]=58
b["Panel_icon3"]=58
b["Panel_icon4"]=58
return b
end
S[5222]=function(a)
local b={}
b["Button_use"]=function()a:onButtonUse()end
b["Button_back"]=function()a:close()end
b["Image_bg_choose"]=function()a:onImageBgChoose()end
return b
end
S[5223]=function(a)
local b={}
b["Button_use"]=function()a:setRefreshTipStatus()end
b["Button_back"]=function()a:close()end
b["Image_bg_choose"]=function()a:selected()end
return b
end
S[5224]=function(a)
local b={}
b["Button_use"]=function()a:setTipStatus()end
b["Button_back"]=function()a:close()end
b["Image_bg_choose"]=function()a:selected()end
return b
end
S[5225]=function(a)
local b={}
b["Image_iconBg"]=function()a:headHanlder()end
b["Button_praise"]=function()a:praiseHandler()end
b["Image_bg"]=function()a:bgHandler()end
return b
end
S[5226]=function(a)
local b={}
b["Panel_buyMore"]=function()a:buyHandler()end
b["Button_open10"]=function()a:buyHandler()end
b["Button_confirm"]=function()a:backHandler()end
return b
end
S[5227]=function(a)
local b={}
for c,d in ipairs(a._data.item_id_num)do
b[c]={reward=d,type=a._data.ware_buy_type,max=#a._data.item_id_num}
end
return b
end
S[5228]=function(a)
local b={}
for c,d in pairs(a.BattleUserList)do
table.insert(b,d)
end
for e,f in pairs(a.NoBattleUserList)do
table.insert(b,f)
end
return b
end
S[5229]=function(a,b)a._resMap=a._resMap or{}if not a._resMap[b]then local c=string.format("common/%s",b)g.assetManager:loadRes(c)a._resMap[b]=c end end
S[5230]=function(a,b)
a.configData=type(b)=="table"and b or{}
for c,d in pairs(a.initConfigData)do
if a.configData[c]==nil then
a.configData[c]=d
end
end
end
S[5231]=function(a,b)
a.num=a.num-b
if a.num<0 then a.num=0 end
a.lb_num:setText(a.num)
a.lb_cost:setText(a:getPriceByNum(a.num))
end
S[5232]=function(a,b)
table.sort(b,function(a,b)
if a.isRecive and not b.isRecive then
return false
elseif not a.isRecive and b.isRecive then
return true
end
return a.id<b.id
end)
end
S[5233]=function(a,b)
if a._img_red then
a._img_red:setVisible(b)
if b then
a:playRedEffect()
else
a._img_red:stopAllActions()
if a._red_pos then
a._img_red:setPosition(a._red_pos)
end
end
end
end
S[5234]=function(a,b)
if a._img_red2 then
a._img_red2:setVisible(b)
if b then
a:playAnotherRedEffect()
else
a._img_red2:stopAllActions()
if a._red_pos then
a._img_red2:setPosition(a._red_pos)
end
end
end
end
S[5235]=function(a,b)
local c,d=true,false
for e,f in pairs(b or{})do
if(f~=a.hero)then
if(f:canInterface())then
d=true
end
end
end
return d
end
S[5236]=function(a,b)
local c=HeroDressData.attrMap
if b=="is_story"then
c=HeroDressData.dressStoryMap
end
for d,e in pairs(c)do
local f=a:createItem(d,e)
a.listView:pushBackCustomItem(f)
end
end
S[5237]=function(a,b)
local c=a._cartDbReader:getIdsByConditionStr(string.format('cartType = "%d"',b))
local d={}
for e,f in ipairs(c)do
d[e]=a:getCartConfigDataById(f)
end
return d
end
S[5238]=function(a,b)
local c=a._cartDbReader:getIdsByConditionStr(string.format('type = "%d"',b))
local d={}
for e,f in ipairs(c)do
d[e]=a:getCartConfigDataById(f)
end
return d
end
S[5239]=function(a,b)
local c=g.mainData.userdata.currentConfig.rune_arm_limit
local d={}
for e,f in ipairs(c)do
d[f[1]]=f[2]
end
return d[b]or 0
end
S[5240]=function(a,b)
local c={}
for d,e in ipairs(b)do
table.insert(c,e)
if b[d+1]then
table.insert(c,ListViewTitleDto:new())
end
end
return c
end
S[5241]=function(a,b)
local c={}
for d=1,b do
if a:checkHasId(d)then
local e=a:getRowById(d)
c[d]=e
else
c[d]=-1
end
end
return c
end
S[5242]=function(a,b)local c={}local d=a:getItemsByType(g.itemConsts.ITEM_TYPE_NORMAL)for e,f in ipairs(d)do if b==f.type then table.insert(c,f)end end return c end
S[5243]=function(a,b,c)
img=ImageView:create()
img:loadTexture(b)
a._container:addChild(img)
img:setAnchorPoint(ccp(0.5,0.5))
img:setPosition(ccp(75,c))
return img
end
S[5244]=function(a,b,c)
super.ctor(a)
a._proxy=ActivitySecretPassProxy:ins()
a._dataClass=g.mainData.activitySecretPassData
a._tempWidgetTable={}
a._timeAdapter=nil
a._listView=nil
a:dataReady()
end
S[5245]=function(a,b,c)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._tempWidgetTable={}
a._listView=nil
a._timeAdapter=nil
a:dataReady()
end
S[5246]=function(a,b,c)
super.ctor(a,b,c)
a.item=c["item"]or c[1]
a.attr_add=c["attr_add"]
a.proxy=GodArmProxy:ins()
a:dataReady()
end
S[5247]=function(a,b,c)
local d=HeroFormationInfo:new()
d:init(b)
FormationProxy:ins().heroFormationInfo=d
g.moduleManager.open(g.sceneNameConst.formationSceneOther,{["ban_touch_all"]=true},true)
end
S[5248]=function(a,b,c)local d={x=b._x-c._x,y=b._y-c._y}return math.sqrt(d.x*d.x+d.y*d.y)end
S[5249]=function(a,b,c)
local d={}
for e,f in ipairs(b)do
table.insert(d,f)
end
for g,h in ipairs(c)do
table.insert(d,h)
end
return d
end
S[5250]=function(a,b,c,d)
a:setShowTitle(c)
if d then
d()
end
local e=heroTitleData.titleData[c].titleSData
g.alertSuspend:showAlert(lang("translate_1215"))
sendNotification(g.noteConst.PLAYER_TITLE_EQUIP_CHG)
end
