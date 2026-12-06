local S=require("packs.init").S
S[1501]=function(a,b)a:_refreshFormation(b)a:updateAttackSep(b)end
S[1502]=function(a,b)a:setItemInfo(b)a:addItemIcon(b)end
S[1503]=function(a,b)a:showUIAdapter(b)a:addResourceUI(b)end
S[1504]=function(a,b)g.battleManager:playFightReport({fightReportId=b})end
S[1505]=function(a,b)g.moduleManager.open(g.panelNameConst.actRemoveRechargePanel)end
S[1506]=function(a,b)g.moduleManager.open(g.panelNameConst.buyCoinPanel)end
S[1507]=function(a,b)g.moduleManager.open(g.panelNameConst.legionCrossFreightMyCartPanel)end
S[1508]=function(a,b)g.moduleManager.open(g.panelNameConst.raffleVipPanel)end
S[1509]=function(a,b)g.moduleManager.open(g.panelNameConst.strengthenPowerPanel)end
S[1510]=function(a,b)super.ctor(a)a:initData(b)end
S[1511]=function(a,b)super.ctor(a)a:parseData(b)end
S[1512]=function(a,b)if a.refreshPanel then a.refreshPanel(b)end end
S[1513]=function(a,b)if b then AudioEngine.playMusicByID(b,true)end end
S[1514]=function(a,b)if b then b()end if true then return end end
S[1515]=function(a,b)local c=b.data a:appoint(c)end
S[1516]=function(a,b)local c=b.data a:pushMainPopData(c)end
S[1517]=function(a,b)local c=b.data a:selectedTabIndex(1)end
S[1518]=function(a,b)return a:getGotRewards()[tostring(b)]end
S[1519]=function(a,b)return a[string.format("armSlot%s",b)]end
S[1520]=function(a,b)return a[string.format("slot%s",b)]end
S[1521]=function(a,b)return a[string.format("spiritSlot%s",b)]end
S[1522]=function(a,b)return a[string.format("yanWuSlot%s",b)]end
S[1523]=function(a,b)return b+(a.isProWash and 2 or 0)end
S[1524]=function(a,b,c)a._fightCb=b a._sweepCb=c end
S[1525]=function(a,b,c)a.autoAttackItemData=b a.autoAttackAttQuene=c end
S[1526]=function(a,b,c)a.menuTab=b a.panel_buttonBg=c end
S[1527]=function(a,b,c)c:showMotion(b==a._dataLen)end
S[1528]=function(a,b,c)super.ctor(a,b,c)end
S[1529]=function(a,b,c)if b>=c then return 1 end return 0 end
S[1530]=function(a,b,c,d)if b then d(b)end end
S[1531]=function(a,b,c,d)if d then d(b)end end
S[1532]=function(a,b,...)super.ctor(a,b,...)end
S[1533]=function(a)AudioEngine.playEffectByID(g.soundConst.SOUND_SIDE_CLOSE_PANEL)a:close()end
S[1534]=function(a)
EnFestivalProxy=require("game.modules.activity.EnFestivalProxy")
EnFestivalProxy:ins():openActPowerWheel()
end
S[1535]=function(a)
EnFestivalProxy=require("game.modules.activity.EnFestivalProxy")
EnFestivalProxy:ins():openArmRecuitFestivalPanel()
end
S[1536]=function(a)
EnFestivalProxy=require("game.modules.activity.EnFestivalProxy")
EnFestivalProxy:ins():openHappyLotteryPanel()
end
S[1537]=function(a)
EnFestivalProxy=require("game.modules.activity.EnFestivalProxy")
EnFestivalProxy:ins():openKingRoadSelectPanel()
end
S[1538]=function(a)
EnFestivalProxy=require("game.modules.activity.EnFestivalProxy")
EnFestivalProxy:ins():openSignInFestivalPanel()
end
S[1539]=function(a)
EnPassCityProxy=require("game.modules.passCity.EnPassCityProxy")
EnPassCityProxy:ins():enterPassCity()
end
S[1540]=function(a)FormationTipUtil:showFcTip()a:updateAttrItem()a.is_ban_button=nil end
S[1541]=function(a)a._data=nil a._isSelect=false a:removeNote()end
S[1542]=function(a)a._lst_attack_is_end=false a._cur_round_num=1 a:playRoundEffect()end
S[1543]=function(a)a._mapData=nil a._guild_leader_data=nil a._cross_guild_lead_data=nil end
S[1544]=function(a)a._proxy=SwapRedProxy:ins()super.dataReady(a)end
S[1545]=function(a)a._redPointFormation=a:creatRedPoint(a._panel:getUIByName"Button_formation")end
S[1546]=function(a)a.arm=nil a.formationPos=nil a.callback_close=nil end
S[1547]=function(a)a.item=nil a.formationPos=nil a.callback_close=nil end
S[1548]=function(a)a.panel_attr:removeChild(a._attrPanel)a._attrPanel=nil end
S[1549]=function(a)a.proxy:attack(a.npc_data)a:close()end
S[1550]=function(a)a:_addNoter()a:initLayout()a:initPanelData()end
S[1551]=function(a)a:_addNoter()a:initlayout()a:initPanelData()end
S[1552]=function(a)a:_addPloyBg()a:update()a:updateRedPoint()end
S[1553]=function(a)a:_initLayout()a:_setData()a:panelReady()end
S[1554]=function(a)a:_removeNoter()print("_removeNoter -----")super.dispose(a)end
S[1555]=function(a)a:addNoter()a:_initLayout()a:panelReady()end
S[1556]=function(a)a:addNoter()a:initLayout()a:addBindable()end
S[1557]=function(a)a:addNoter()a:setPanelData()a:panelReady()end
S[1558]=function(a)a:checkHeroRedPoint()a:checkPartnerRedPoint()a:checkBuddyRedPoint()end
S[1559]=function(a)a:initLayout()a:playNormalEffect()a:addNoter()end
S[1560]=function(a)a:initPanel()a:initStartMotion()a:runStartMotion()end
S[1561]=function(a)a:initSmallMap()a:addTiledMapCamera()a:initInfoItem()end
S[1562]=function(a)a:refreshRedPoint()a:showTabRankView(a.tabEnum.OP_RANK_RESULT)end
S[1563]=function(a)a:removeNoter()a:removeIcon()super:dispose()end
S[1564]=function(a)a:removeNoter()a:removeListView()super:dispose()end
S[1565]=function(a)a:setItem()a.uiAdapter:update(a.item)end
S[1566]=function(a)a:updateCallback()a:updateSlot()a:checkSlots()end
S[1567]=function(a)g.bagManager:openBagById(a._id)a:close()end
S[1568]=function(a)g.moduleManager.backScene()sendNotification(g.noteConst.DOTA_SWEEP_UPDATE)end
S[1569]=function(a)super.ctor(a)a._proxy=ChessFormationProxy:ins()end
S[1570]=function(a)super.ctor(a)a._proxy=ChessProxy:ins()end
S[1571]=function(a)super.ctor(a)a.proxy=ActThirtyDayProxy:ins()end
S[1572]=function(a)super.ctor(a)a.proxy=ActivityVipBenefitProxy:ins()end
S[1573]=function(a)if _ins==nil then _ins=a:new()end return _ins end
S[1574]=function(a)if a._data.getRewardBtnHandler then a._data.getRewardBtnHandler()end end
S[1575]=function(a)if a._dirty then a:refreshData()end return a.giftAttrMap end
S[1576]=function(a)if a._dirty then a:refreshData()end return a.giftTb end
S[1577]=function(a)if a._dirty then a:refreshData()end return a.purpleGoldGiftTb end
S[1578]=function(a)if a._info_data then return a._info_data["impeach_num"]end return 0 end
S[1579]=function(a)if a._member_info then return a._member_info["guild_progress"]or 0 end end
S[1580]=function(a)if a._rootLayout then a:removeFromParentAndCleanup(true)a=nil end end
S[1581]=function(a)if g and g.loadingManager then g.loadingManager:hideDataLoading()end end
S[1582]=function(a)if not a._copyChapterDto then return nil end return a._copyChapterDto.background_music end
S[1583]=function(a)if(a.detailView)then a.detailView:updateValue()end end
S[1584]=function(a)if(a.godArmMainPanel)then a.godArmMainPanel:sendChangeArm()end end
S[1585]=function(a)local b=a:randomFun(a:getItemsData())return b end
S[1586]=function(a)local b=g.databaseManager.babelTowerConfigReader:getAllIds()return#b end
S[1587]=function(a)return a._csMethodConst and g.netConst[a._csMethodConst]or""end
S[1588]=function(a)return a._dto.drop and#a._dto.drop>0 end
S[1589]=function(a)return a.battleReporteData:getStreakDataByCityAndRound(a._city_id,a._round)end
S[1590]=function(a)return a:getCurrentDiscount(a.dbShopItem.sale_array,a.buyNum)end
S[1591]=function(a,b)a._boxInfo[b]=true a:_checkRedPoint()end
S[1592]=function(a,b)a._guideDto=b g.guideManager:nextStep(b)end
S[1593]=function(a,b)a._listViewAdapter:resetData(a:checkStronghLink(b))end
S[1594]=function(a,b)a._washData=b a._attListView:resetData(b)end
S[1595]=function(a,b)a.isMaskShow=b a.Panel_mengban:setVisible(b)end
S[1596]=function(a,b)a.isPointVisible=b a._ui_point:setVisible(b)end
S[1597]=function(a,b)a.tabButtons:setDefaultSelect(a.btnList[b])end
S[1598]=function(a,b)a:_initGift(b.record,b["evolve_level"])end
S[1599]=function(a,b)super.ctor(a,b)a:initLayout()end
S[1600]=function(a,b)if a.fiendMaxDamage<b then a.fiendMaxDamage=b end end
S[1601]=function(a,b)if b then b:removeFromParentAndCleanup(true)b=nil end end
S[1602]=function(a,b)if b.time~=0 then return true else return false end end
S[1603]=function(a,b)if not b then return end return a._streak_name_talbe[b]end
S[1604]=function(a,b)local c=a:getDataByDay(b).active_two_data return c end
S[1605]=function(a,b)local c=a:getGradeReaderData()return c[b]end
S[1606]=function(a,b)local c=a:getRowById(b)return c.des end
S[1607]=function(a,b)local c=a:getRowById(b)return c.point end
S[1608]=function(a,b)local c=b.data a.isStaySocket=c.isStaySocket end
S[1609]=function(a,b)local c=b["data"]a:setAddAttVisible(c)end
S[1610]=function(a,b)local c=g.timeUtil:getDayTimeStringBySecond(b)return c end
S[1611]=function(a,b)return a._proxy:getBrochureItemMaterialNum(b,a.arm)end
S[1612]=function(a,b)return(g.timeUtil:getDayTimeStringBySecond(b,true))end
S[1613]=function(a,b,c)super.ctor(a)a:dataReady()end
S[1614]=function(a,b,c)if not b then return end a.data=b end
S[1615]=function(a,b,c)return g.mainData.bagData:getNumByTempId(b)end
S[1616]=function(a,b,c,d)if b=="ok"then d()end end
S[1617]=function(a,...)super.ctor(a,...)a._tDBData=nil end
S[1618]=function(a,...)super.ctor(a,...)a:initLayout()end
S[1619]=function(a,...)super.ctor(a,...)a:regPush()end
S[1620]=function(a)AudioEngine.playEffectByID(g.soundConst.SOUND_SIDE_CLOSE_PANEL)super.clickOutSideHandler(a)end
S[1621]=function(a)a.Button_day:setBright(false)a.Button_day:setTouchEnabled(false)end
S[1622]=function(a)a.Button_day:setBright(true)a.Button_day:setTouchEnabled(true)end
S[1623]=function(a)a.Image_red:setVisible(g.mainData.superMapBrawlTaskData:getSuperMapTaskRpState())end
S[1624]=function(a)a.Image_red:setVisible(g.mainData.superMapData:isCheckClanCoinRedPoint())end
S[1625]=function(a)a.Image_red:setVisible(g.mainData.superMapFodderTaskData:getSuperMapTaskRpState())end
S[1626]=function(a)a.Image_red:setVisible(g.mainData.superMapScuffleTaskData:getSuperMapTaskRpState())end
S[1627]=function(a)a.Image_red:setVisible(g.mainData.superMapTaskData:getSuperMapTaskRpState())end
S[1628]=function(a)a.Image_select:setVisible(false)a.Image_bgSelect:setTouchEnabled(true)end
S[1629]=function(a)a.Image_select:setVisible(true)a.Image_bgSelect:setTouchEnabled(false)end
S[1630]=function(a)a.Panel_open:setVisible(false)a.Panel_exp:setVisible(true)end
S[1631]=function(a)a.Panel_open:setVisible(true)a.Panel_exp:setVisible(false)end
S[1632]=function(a)a._all_apply_num=0 a._apply_list={}a:updateRedState()end
S[1633]=function(a)a._data=nil a._label=nil super.dispose(a)end
S[1634]=function(a)a._data=nil a._proxy=nil super.dispose(a)end
S[1635]=function(a)a._data=nil a._type=nil super.dispose(a)end
S[1636]=function(a)a._data=nil a.panel=nil super.dispose(a)end
S[1637]=function(a)a._data=nil a:clearData()super.dispose(a)end
S[1638]=function(a)a._id=nil a:removeIcon()super.dispose(a)end
S[1639]=function(a)a._image_red:setVisible(g.mainData.firstRideData:checkNewGroupInvite())end
S[1640]=function(a)a._img_choose:setVisible(false)a._img_bg:setTouchEnabled(true)end
S[1641]=function(a)a._img_choose:setVisible(true)a._img_bg:setTouchEnabled(false)end
S[1642]=function(a)a._info=nil a:removeRes()super.clear(a)end
S[1643]=function(a)a._item=nil a._size=nil super.dispose(a)end
S[1644]=function(a)a._marterial_nums={}a:refreshMaterial()a._bag_is_update=true end
S[1645]=function(a)a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()+10)end
S[1646]=function(a)a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()-10)end
S[1647]=function(a)a._panel=nil a._data=nil super.dispose(a)end
S[1648]=function(a)a._proxy:checkDataAvialable(function()a:updateGuildLevel()end)end
S[1649]=function(a)a._proxy:csExit(function()a:close()end)end
S[1650]=function(a)a._proxy=nil a._type=nil super.dispose(a)end
S[1651]=function(a)a._proxy=nil a:removeBindable()super.dispose(a)end
S[1652]=function(a)a._proxy=nil a:removeNoter()super.dispose(a)end
S[1653]=function(a)a.armature:setOpacity(170)a.armature:setScale(0.9)end
S[1654]=function(a)a.explore_rp:setVisible(g.mainData.godAnimalExploreData:checkGodAnimalExploreRP())end
S[1655]=function(a)a.icon=nil a:_removeNoter()super.dispose(a)end
S[1656]=function(a)a.img_red:setVisible(g.mainData.babelTowerData:checkScoreRedPoint())end
S[1657]=function(a)a.img_zhoukaRed:setVisible(g.mainData.legionCrossFreightData:checkWeekCardRed())end
S[1658]=function(a)a.label_leftTimes:setText(a.proxy.worldTeamInfo:getCurrentRewardNum())end
S[1659]=function(a)a.panel=nil a:closeItems()super.dispose(a)end
S[1660]=function(a)a.proxy:csReciveLikeReward(a._curIndex,function(...)end)end
S[1661]=function(a)a.proxy:sendGetRankList(function()a:onGetRankListOk()end)end
S[1662]=function(a)a.proxy=nil a.panel=nil super.dispose(a)end
S[1663]=function(a)a.proxy=nil a:closeItems()super.dispose(a)end
S[1664]=function(a)a.proxy=nil a:removeNoter()super.dispose(a)end
S[1665]=function(a)a.sellMap={}a.currentSelectedNum=0 a.currentPrice=0 end
S[1666]=function(a)a:_initPanel()a:setOutSideClose(true)a:panelReady()end
S[1667]=function(a)a:_removeHeroView()a:_clearHeroRes()super.dispose(a)end
S[1668]=function(a)a:clearSwordArmature()a:clearBuildingArmature()super.dispose(a)end
S[1669]=function(a)a:clear_npc()a._motion_id=nil super.dispose(a)end
S[1670]=function(a)a:closeItems()a.panel=nil super.dispose(a)end
S[1671]=function(a)a:closeItems()a.proxy=nil super.dispose(a)end
S[1672]=function(a)a:initConfig()a.dress_info=g.mainData.userdata.dress_info end
S[1673]=function(a)a:initLayout()a:initData()AudioEngine.playEffectByID(201)end
S[1674]=function(a)a:initLayout()a:setOutSideClose(true)a:updateList()end
S[1675]=function(a)a:initLayout()a:updateLayout()a:setOutSideClose(true)end
S[1676]=function(a)a:initLayout()a:updateList()a:setOutSideClose(true)end
S[1677]=function(a)a:removeListView()a.panel=nil super.dispose(a)end
S[1678]=function(a)a:removeNote()a.proxy=nil super.dispose(a)end
S[1679]=function(a)a:removeNote()a:removeRes()super.clear(a)end
S[1680]=function(a)a:removeNoter()a._data=nil super.dispose(a)end
S[1681]=function(a)a:removeNoter()a.data=nil super.dispose(a)end
S[1682]=function(a)a:removeNoter()a:removeItem()super.dispose(a)end
S[1683]=function(a)a:removeNoter()a:removeListView()super.dispose(a)end
S[1684]=function(a)a:removeNoter()a:removeRes()super.dispose(a)end
S[1685]=function(a)a:removeNoter()a:removeTime()super.dispose(a)end
S[1686]=function(a)a:removeNoter()a:unbindSetter()super.dispose(a)end
S[1687]=function(a)a:removeRes()a:removeNote()super.clear(a)end
S[1688]=function(a)a:removeRes()a:removeNote()super.dispose(a)end
S[1689]=function(a)a:removeRes()a:removeNoter()super.dispose(a)end
S[1690]=function(a)a:removeTime()a:removeNoter()super.dispose(a)end
S[1691]=function(a)a:stopAllActions()a:setVisible(false)a._isDeleted=true end
S[1692]=function(a)a:tabsHandler(3)a.tabButtons:setDefaultSelect(a.Button_battle)end
S[1693]=function(a)a:unregGuide()super.dispose(a)a.proxy=nil end
S[1694]=function(a)a:unregNoter()a:clearCellAttrs()super.dispose(a)end
S[1695]=function(a)g.assetManager:loadRes(ARROWEFFECT)g.assetManager:loadRes(BAOEFFECT)end
S[1696]=function(a)g.assetManager:loadRes(NEWEFFECT)g.assetManager:loadRes(COMPOSEBUTTON)end
S[1697]=function(a)
g.assetManager:loadRes("MagicEffect/collection_normal")
g.assetManager:loadRes("MagicEffect/collection_unlockeffect")
end
S[1698]=function(a)
g.assetManager:loadRes("common/qianghuajinglianTX")
g.assetManager:loadRes("common/chenghaojihuoTX")
end
S[1699]=function(a)
g.assetManager:loadRes("common/quangoulibaoTX_baoxiang_he")
g.assetManager:loadRes("common/baoxiangTX_A_1")
end
S[1700]=function(a)
g.assetManager:loadRes("common/qunxiongzhengbaTX_guanjun_1")
g.assetManager:loadRes("common/qunxiongzhengbaTX_guanjun_2")
end
S[1701]=function(a)
g.assetManager:loadRes("common/shenghongTX_bg_down")
g.assetManager:loadRes("common/shenghongTX_bg_up")
end
S[1702]=function(a)g.assetManager:removeRes(ARROWEFFECT)g.assetManager:removeRes(BAOEFFECT)end
S[1703]=function(a)g.assetManager:removeRes(NEWEFFECT)g.assetManager:removeRes(COMPOSEBUTTON)end
S[1704]=function(a)
g.assetManager:removeRes("MagicEffect/collection_normal")
g.assetManager:removeRes("MagicEffect/collection_unlockeffect")
end
S[1705]=function(a)
g.assetManager:removeRes("common/qianghuajinglianTX")
g.assetManager:removeRes("common/chenghaojihuoTX")
end
S[1706]=function(a)
g.assetManager:removeRes("common/quangoulibaoTX_baoxiang_he")
g.assetManager:removeRes("common/baoxiangTX_A_1")
end
S[1707]=function(a)
g.assetManager:removeRes("common/qunxiongzhengbaTX_guanjun_1")
g.assetManager:removeRes("common/qunxiongzhengbaTX_guanjun_2")
end
S[1708]=function(a)
g.assetManager:removeRes("common/shenghongTX_bg_down")
g.assetManager:removeRes("common/shenghongTX_bg_up")
end
S[1709]=function(a)g.mainData.activityData:bindSetter("singleRechargeChange",a.singleRechargeChange,a)end
S[1710]=function(a)g.mainData.bagData:bindSetter("bagChange",a.resetCost,a)end
S[1711]=function(a)g.mainData.bagData:bindSetter("bagChange",a.updateRedState,a)end
S[1712]=function(a)g.mainData.contestData:bindSetter("power",a._freshPowerHandler,a)end
S[1713]=function(a)g.mainData.legionCrossFreightData:bindSetter("_cardEndTime",a.initData,a)end
S[1714]=function(a)g.mainData.legionCrossServerData:bindSetter("_guild_post_change",a.updateGuildPost,a)end
S[1715]=function(a)g.mainData.statueCopyData:bindSetter("left_num",a.updateNum,a)end
S[1716]=function(a)g.mainData.userdata:bindSetter("arena_coin",a._prestigeChange,a)end
S[1717]=function(a)g.mainData.userdata:bindSetter("level",a._levelChange,a)end
S[1718]=function(a)g.mainData.worldChampionData:bindSetter("power",a._freshPowerHandler,a)end
S[1719]=function(a)g.moduleManager.open(g.panelNameConst.awakeCopyRewardScanPanel,a._copy_id)end
S[1720]=function(a)g.moduleManager.open(g.panelNameConst.legionCopyRewardPanel,a._chapter_id)end
S[1721]=function(a)g.moduleManager.open(g.panelNameConst.ployProgressPanel,a.item)end
S[1722]=function(a)g.moduleManager.open(g.panelNameConst.raffleReviewPanel,a._raffle_id)end
S[1723]=function(a)g.moduleManager.open(g.sceneNameConst.bingFuMainScene,nil,true)end
S[1724]=function(a)g.moduleManager.open(g.sceneNameConst.brochureUpgradeScene,nil,true)end
S[1725]=function(a)g.moduleManager.open(g.sceneNameConst.celebrityScene,nil,true)end
S[1726]=function(a)g.moduleManager.open(g.sceneNameConst.chessScene,nil,true)end
S[1727]=function(a)g.moduleManager.open(g.sceneNameConst.devilCopyScene,nil,true)end
S[1728]=function(a)g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)end
S[1729]=function(a)g.moduleManager.open(g.sceneNameConst.godArmEnterScene,nil,true)end
S[1730]=function(a)g.moduleManager.open(g.sceneNameConst.halidomMainScene,nil,true)end
S[1731]=function(a)g.moduleManager.open(g.sceneNameConst.heroLegendCopyScene,nil,true)end
S[1732]=function(a)g.moduleManager.open(g.sceneNameConst.jointSkillScene,nil,true)end
S[1733]=function(a)g.moduleManager.open(g.sceneNameConst.legionBattleMapScene,nil,true)end
S[1734]=function(a)g.moduleManager.open(g.sceneNameConst.legionCrossServerBattleMapScene,nil,true)end
S[1735]=function(a)g.moduleManager.open(g.sceneNameConst.mineCsScene,nil,true)end
S[1736]=function(a)g.moduleManager.open(g.sceneNameConst.mineScene,nil,true)end
S[1737]=function(a)g.moduleManager.open(g.sceneNameConst.rebelScene,nil,true)end
S[1738]=function(a)if package.preload["game/modules/robTreasure/RobTreasureScene"]then g.moduleManager.open(g.sceneNameConst.robTreasureScene,nil,true)elseif g.panelNameConst and g.panelNameConst.bagTreasurePanel then g.moduleManager.open(g.panelNameConst.bagTreasurePanel)end end
S[1739]=function(a)g.moduleManager.open(g.sceneNameConst.royalCityMainScene,nil,true)end
S[1740]=function(a)g.moduleManager.open(g.sceneNameConst.starSoulScene,nil,true)end
S[1741]=function(a)g.moduleManager.open(g.sceneNameConst.topKingScene,nil,true)end
S[1742]=function(a)g.moduleManager.open(g.sceneNameConst.tradeScene,nil,true)end
S[1743]=function(a)g.moduleManager.open(g.sceneNameConst.worldSoloScene,nil,true)end
S[1744]=function(a)g.timerManager:removeTimer(a._timerId)a._timerId=-1 end
S[1745]=function(a)removeNotification(g.fightNote.FN_JUMPFIGHT,a)super.dispose(a)end
S[1746]=function(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)super.dispose(a)end
S[1747]=function(a)removeNotification(g.noteConst.CHAT_GUILD_CROSS_SERVER_MSG,a)super.dispose(a)end
S[1748]=function(a)removeNotification(g.noteConst.NOTE_ITEM_GROUP_CHOOSE_SELECT,a)super.dispose(a)end
S[1749]=function(a)super._removeNoter(a)removeNotification(g.shopConst.NOTE_SHOP_GOLD_BUY,a)end
S[1750]=function(a)super.backPanel(a)a:resetData()a:panelReady()end
S[1751]=function(a)super.backScene(a)a:_update()a:updateRedStatus()end
S[1752]=function(a)super.backScene(a)a:checkFormationStatus()a:normalBtnHandler()end
S[1753]=function(a)super.ctor(a)a._noteHeight=0 a:init()end
S[1754]=function(a)super.ctor(a)a.isShowItem=true a:initLayout()end
S[1755]=function(a)super.ctor(a)a.points=0 a.draw_num=0 end
S[1756]=function(a)super.ctor(a)a:_initLayout()a:_addNote()end
S[1757]=function(a)super.ctor(a)a:_initProxy()a:_initLayout()end
S[1758]=function(a)super.ctor(a)a:addNoter()a:initLayout()end
S[1759]=function(a)super.ctor(a)a:initConfig()a.heroAttrUI_effect_count=0 end
S[1760]=function(a)super.ctor(a)a:initConfig()a:initData()end
S[1761]=function(a)super.ctor(a)a:initLayout()a:_initNavigator()end
S[1762]=function(a)super.ctor(a)a:initLayout()a:setBlackBg()end
S[1763]=function(a)super.ctor(a)a:initlayout()a:addNoter()end
S[1764]=function(a)super.dispose(a)a.panel=nil a._isSelect=nil end
S[1765]=function(a)super.dispose(a)a:clearCells()a._panel=nil end
S[1766]=function(a)super.dispose(a)a:removeNoter()a:removeRes()end
S[1767]=function(a)super.removeNote(a)removeNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE,a)end
S[1768]=function(a)super.removeNote(a)removeNotification(g.noteConst.BAG_CHOOSECELLCALL,a)end
S[1769]=function(a)if a._cancleCb then a._cancleCb()end a:close()end
S[1770]=function(a)if a._changeHandler then a._changeHandler(a,nil,true)end end
S[1771]=function(a)if a._guideNextStepCb then a._guideNextStepCb()a._guideNextStepCb=nil end end
S[1772]=function(a)if a._nextGuideCb then a._nextGuideCb()a._nextGuideCb=nil end end
S[1773]=function(a)if a._nextStepGuideCb then a._nextStepGuideCb()a._nextStepGuideCb=nil end end
S[1774]=function(a)if a._tb then a:setData(a._tb,true)end end
S[1775]=function(a)if a.callback then a.callback()end a:close()end
S[1776]=function(a)if a.cb then a.cb()end a:close()end
S[1777]=function(a)if a.closeCallback then a.closeCallback()end a:dispose()end
S[1778]=function(a)if a.confirmCallback then a.confirmCallback()end a:dispose()end
S[1779]=function(a)if a.icon then a.img_add:removeChild(a.icon)end end
S[1780]=function(a)if a.panel_brochure then a.panel_brochure.panel:setVisible(false)end end
S[1781]=function(a)if a.panel_guide then a.panel_guide.panel:setVisible(false)end end
S[1782]=function(a)if a.rpNode_root then return a.rpNode_root:getState()end return false end
S[1783]=function(a)if a.techDto:isUpgradeMaxLv()then return end a:updateItem()end
S[1784]=function(a)if a.tiledCamera then return end a.tiledCamera=TiledMapCamera:new()end
S[1785]=function(a)if not a._tDBData then a:initAllDbData()end return a._tDBData end
S[1786]=function(a)if not a:unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")return end end
S[1787]=function(a)if#a.dbShopItem.increase_array>0 then return true else return false end end
S[1788]=function(a)if#a.dbShopItem.item_price>1 then return true else return false end end
S[1789]=function(a)if(a.item)then a:addItem(a.item)end end
S[1790]=function(a)local b=ChangeAttrCell:new()b:setCellType("ChangeAttrCell")return b end
S[1791]=function(a)local b=MateriaCell:new()b:setCellType("MateriaCell")return b end
S[1792]=function(a)local b=MateriaCell:new()b:setCellType("MaterialCell")return b end
S[1793]=function(a)local b=RankAccountCell:new()b:setCellType("RankAccountCell")return b end
S[1794]=function(a)local b=RankRewardCell:new()b:setCellType("RankRewardCell")return b end
S[1795]=function(a)local b=RankUserCell:new()b:setCellType("RankUserCell")return b end
S[1796]=function(a)local b=SuperMapOnHookCell:new()b:setCellType("SuperMapOnHookCell")return b end
S[1797]=function(a)
local b=SuperMapOnHookRewardCell:new()
b:setCellType("SuperMapOnHookRewardCell")
return b
end
S[1798]=function(a)local b=a._data.uid a._proxy:addFriend(b)end
S[1799]=function(a)local b=a._data["call_back"]if b then b()end end
S[1800]=function(a)local b=a._proxy.NoBattleUserList a._listViewAdapter:resetData(b)end
S[1801]=function(a)local b=a._rankDataMap[a.rankTabIndex]["self_data"]return b end
S[1802]=function(a)local b=a.itemMax1+a.itemMax2 a:onButtonChg(b)end
S[1803]=function(a)local b=a.rotateList:getSelectedIndex()a:update(b)end
S[1804]=function(a)local b=a:getListData()a._listViewAdapter:resetData(b)end
S[1805]=function(a)local b=a:getListData()a._list_reward_adapter:resetData(b)end
S[1806]=function(a)local b=a:getListData()a.listViewAdapter:resetData(b)end
S[1807]=function(a)local b=require("game.modules.activityReturn.EnActReturnProxy")b:ins():enter()end
S[1808]=function(a)local b=require("game.modules.activityValentine.EnActValentineProxy")b:ins():enter()end
S[1809]=function(a)local b=require("game.modules.awakeCopy.EnAwakeCopyProxy"):ins()b:enterAwakeCopy()end
S[1810]=function(a)local b=require("game.modules.crossBattle.EnCrossBattleProxy")b:ins():enterCrossBattle()end
S[1811]=function(a)local b=require("game.modules.huntDeer.EnHuntDeerProxy"):new()b:enterHuntDeer()end
S[1812]=function(a)local b=require("game.modules.legion.EnLegionProxy")b:ins():enterLegion()end
S[1813]=function(a)local b=require("game.modules.legionCross.EnLegionCrossProxy"):new()b:enterLegionCross()end
S[1814]=function(a)
local b=require("game.modules.main.activityMenu.EnActivityMenuProxy")
b:ins():openActivitySurvey()
end
S[1815]=function(a)
local b=require("game.modules.main.activityMenu.EnActivityMenuProxy")
b:ins():openSenvenDay2Panel()
end
S[1816]=function(a)local b={}b.Button_advance=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1817]=function(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1818]=function(a)local b={}b.Button_check=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1819]=function(a)local b={}b.Button_confirm=g.soundConst.SOUND_TX_UI_BUZHEN return b end
S[1820]=function(a)local b={}b.Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1821]=function(a)local b={}b.Button_done=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1822]=function(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1823]=function(a)local b={}b.Button_look_over=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1824]=function(a)local b={}b.Button_zhuwei=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1825]=function(a)local b={}b.Image_monster=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1826]=function(a)local b={}b.Panel_touch=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[1827]=function(a)local b={}b.Panel_touch=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1828]=function(a)return a.token_Db.up_limit[tonumber(a.star)+1]end
S[1829]=function(a,b)Logger.showTrace("=====战斗失败 = %s",node)a._endCallBack(0)end
S[1830]=function(a,b)Logger.showTrace("=====战斗胜利 = %s",node)a._endCallBack(1)end
S[1831]=function(a,b)a._data=b._data.info a:updateCell()end
S[1832]=function(a,b)a._mapIns=b a._curMapData=g.mainData.superMapMapData end
S[1833]=function(a,b)a.guildsData=SuperMapGuildsData:new({joinGuildInfo=b})end
S[1834]=function(a,b)a.heroInfo=b a:_initSkill(b["record"])end
S[1835]=function(a,b)a.proxy.rankTabIndex=b.data a:updateContent()end
S[1836]=function(a,b)a.proxy:fightFailed(b.fightReport,a._copyId)end
S[1837]=function(a,b)a.proxy:fightSuccess(b.fightReport,a._copyId)end
S[1838]=function(a,b)a:_calculateAttr()return a.attrMap[b]or 0 end
S[1839]=function(a,b)a:_resetVisibleStatus(true)super.setSelected(a,b)end
S[1840]=function(a,b)g.moduleManager.open(g.panelNameConst.copyPanel,b)end
S[1841]=function(a,b)g.moduleManager.open(g.panelNameConst.festivalActivityPanel,1)end
S[1842]=function(a,b)g.moduleManager.open(g.panelNameConst.festivalActivityPanel,2)end
S[1843]=function(a,b)g.moduleManager.open(g.panelNameConst.festivalActivityPanel,3)end
S[1844]=function(a,b)g.moduleManager.open(g.panelNameConst.generalBookPanel,b)end
S[1845]=function(a,b)g.moduleManager.open(g.panelNameConst.swapPanel,b)end
S[1846]=function(a,b)if a._itemDataTable.GuildId==b then return true end return false end
S[1847]=function(a,b)if a._lb_add_att then a._lb_add_att:setVisible(b)end end
S[1848]=function(a,b)if a._successCb then a._successCb(b.fightReport)end end
S[1849]=function(a,b)if b then a._data=b a:updateCell()end end
S[1850]=function(a,b)if b.cb then b.cb(b.cbInstance)end end
S[1851]=function(a,b)if(a.chooseCallBack)then a.chooseCallBack(b)end end
S[1852]=function(a,b)local c=a:getSlot(b)c:removeArm()end
S[1853]=function(a,b)local c=a:getSlot(b)c:removeItem()end
S[1854]=function(a,b)local c=a:getSlot(1)c:removeItem()end
S[1855]=function(a,b)local c=b.data a:refreshProEffect(c.nowPhase)end
S[1856]=function(a,b)local c=b.data a:removeCart(false,c)end
S[1857]=function(a,b)return b and b:new()or Layout:create()end
S[1858]=function(a,b)return string.format(g.timeUtil:getDayTimeStringBySecond(b))end
S[1859]=function(a,b,c)if b then b()end if true then return end end
S[1860]=function(a,b,c)if c then c()end if true then return end end
S[1861]=function(a,b,c,d)a:sendPass(b,c,d)end
S[1862]=function(a,b,c,d)sendNotification(g.noteConst.FRIEND_REFUSE_FRIEND,d)end
S[1863]=function(a,...)super.ctor(a,...)a.gate_data={}end
S[1864]=function(a)a._boxContainer=Layout:create()a:addChild(a._boxContainer)end
S[1865]=function(a)a._breakSweepCb=true if not a._isSweeping then a:_sendNoter()end end
S[1866]=function(a)a._cellContainer=Layout:create()a:addChild(a._cellContainer)end
S[1867]=function(a)a._ins=a._ins or a:new()return a._ins end
S[1868]=function(a)a._listViewAdapter:resetData(a:getRealData(a._data.rewardInfo))end
S[1869]=function(a)a._listViewAdapter:resetData(a:updateData())a:_startMotion()end
S[1870]=function(a)a._proxy:soulStoneStar(a._item,nil)if true then return end end
S[1871]=function(a)a._proxy=nil a.reward={}super.dispose(a)end
S[1872]=function(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)end
S[1873]=function(a)a.attrDto=HunshiTechAttrDto:new()a.attrDto:initData(a)end
S[1874]=function(a)a.bag_listViewAdapter:resetData(a.proxy:bagListByTabId(a.tabId))end
S[1875]=function(a)a.conuntTimer=nil a:setData(a.data,a.index)end
S[1876]=function(a)a.listview:setDirection(1)a._listViewAdapter=ListViewWithBaseCellAdapter:new()end
S[1877]=function(a)a.masterInfo=MasterInfo:new()a.masterInfo:init(a)end
S[1878]=function(a)a.panel=nil a._listViewAdapter:dispose()a._listViewAdapter=nil end
S[1879]=function(a)a:close()g.moduleManager.open(g.sceneNameConst.chessScene)end
S[1880]=function(a)a:removeNoter()a._listView:dispose()super:dispose()end
S[1881]=function(a)g.assetManager:loadRes(string.format("%s%s",ARM_PATH,ENVELOPE_OPEN_ARM))end
S[1882]=function(a)g.assetManager:loadRes(string.format("%s%s",ARM_PATH,FRAME_FLASH_ARM))end
S[1883]=function(a)g.assetManager:removeRes(string.format("%s%s",ARM_PATH,ENVELOPE_OPEN_ARM))end
S[1884]=function(a)g.assetManager:removeRes(string.format("%s%s",ARM_PATH,FRAME_FLASH_ARM))end
S[1885]=function(a)g.battleManager:playFightReport({fightReportId=a._data["battle_id"]})end
S[1886]=function(a)g.moduleManager.open(g.panelNameConst.worldChampionGet32Panel)a:close()end
S[1887]=function(a)super.close(a)if a.cb then a.cb()end end
S[1888]=function(a)super.closeHandler(a)a:removeFightBeginUI()a:endCallback(0)end
S[1889]=function(a)super.ctor(a)a._chessFightDataIns=g.mainData.chessData.chessFightData end
S[1890]=function(a)super.ctor(a)a._noteHeight=-30 a:init()end
S[1891]=function(a)super.ctor(a)a:initLayout()a:setMenuOutSideClose(true)end
S[1892]=function(a)super.ctor(a)a:setSize(CCSize(142,142))end
S[1893]=function(a)if a._cb then a._cb()end super.close(a)end
S[1894]=function(a)if a._is_show_change then a:closeHandler()else a:updateBaseInfo()end end
S[1895]=function(a)if a._skipBattleScene==nil then a._skipBattleScene=true end return a._skipBattleScene end
S[1896]=function(a)if a.armature==nil then a.armature=a:createArmature()end end
S[1897]=function(a)if a.play_master_fun then a.play_master_fun()end super.clear(a)end
S[1898]=function(a)if not a.btn then return false end return a.btn:isVisible()end
S[1899]=function(a)local b,c=a:getRewardByTb(a.dbShopItem.ware_limit)return c end
S[1900]=function(a)
local b=HeroBrochureSlotGroup:new()
b.ban_touch_brochure=a.ban_touch_brochure
return b
end
S[1901]=function(a)local b=a._listData or{}a._listView:resetData(b)end
S[1902]=function(a)local b=a.itemMax1+a.itemMax2 a:onButtonChg(-b)end
S[1903]=function(a)local b=a.master_id a:onButtonHandler(b)a:updateRp()end
S[1904]=function(a)local b=a:getTotalByTabtype(a.tabType)return a.tabIndex-b end
S[1905]=function(a)local b=g.mainData.activityData:getRechargeData()return b["got_rewards"]end
S[1906]=function(a)local b=require("game.modules.arenaCs.EnArenaCsProxy"):ins()b:enterArenaCs(true)end
S[1907]=function(a)
local b=require("game.modules.bag.BagConst.BagConsts")
g.bagManager:openBagById(b.DB_BAG_AWAKE)
end
S[1908]=function(a)
local b=require("game.modules.bag.BagConst.BagConsts")
g.bagManager:openBagById(b.DB_BAG_PET)
end
S[1909]=function(a)
local b=require("game.modules.bag.BagConst.BagConsts")
g.bagManager:openBagById(b.DB_BAG_TREASURE)
end
S[1910]=function(a)local b=super.createTabSound(a)b["Button_check"]=65 return b end
S[1911]=function(a)local b={}b["Button1"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end
S[1912]=function(a)local b={}b["Button_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1913]=function(a)local b={}b["Button_5"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1914]=function(a)local b={}b["Button_accept"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1915]=function(a)local b={}b["Button_activate"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1916]=function(a)local b={}b["Button_activity"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end
S[1917]=function(a)local b={}b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1918]=function(a)local b={}b["Button_advance"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1919]=function(a)local b={}b["Button_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1920]=function(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1921]=function(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLOSE return b end
S[1922]=function(a)local b={}b["Button_box"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG return b end
S[1923]=function(a)local b={}b["Button_buy"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[1924]=function(a)local b={}b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1925]=function(a)local b={}b["Button_chakan"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1926]=function(a)
local b={}
b["Button_challenge"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
return b
end
S[1927]=function(a)local b={}b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1928]=function(a)local b={}b["Button_choose"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1929]=function(a)local b={}b["Button_click"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1930]=function(a)local b={}b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1931]=function(a)local b={}b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1932]=function(a)local b={}b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLOSE return b end
S[1933]=function(a)local b={}b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1934]=function(a)local b={}b["Button_cost"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1935]=function(a)
local b={}
b["Button_dailyRankReward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[1936]=function(a)local b={}b["Button_day"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end
S[1937]=function(a)local b={}b["Button_done"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1938]=function(a)local b={}b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1939]=function(a)local b={}b["Button_expend"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1940]=function(a)local b={}b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1941]=function(a)local b={}b["Button_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1942]=function(a)local b={}b["Button_found"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[1943]=function(a)local b={}b["Button_gain"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1944]=function(a)local b={}b["Button_get"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[1945]=function(a)local b={}b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1946]=function(a)local b={}b["Button_getAll"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1947]=function(a)local b={}b["Button_get_all"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1948]=function(a)local b={}b["Button_gift"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1949]=function(a)local b={}b["Button_go"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[1950]=function(a)local b={}b["Button_go"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1951]=function(a)local b={}b["Button_have"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1952]=function(a)local b={}b["Button_invite"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1953]=function(a)local b={}b["Button_item"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1954]=function(a)local b={}b["Button_joinIn"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1955]=function(a)local b={}b["Button_look_over"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1956]=function(a)local b={}b["Button_look_zhanbao"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1957]=function(a)local b={}b["Button_lueduo"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1958]=function(a)local b={}b["Button_meau"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end
S[1959]=function(a)local b={}b["Button_other"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1960]=function(a)local b={}b["Button_position"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1961]=function(a)local b={}b["Button_preview"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1962]=function(a)local b={}b["Button_receive"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1963]=function(a)local b={}b["Button_recharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1964]=function(a)local b={}b["Button_refuse"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1965]=function(a)local b={}b["Button_rename"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1966]=function(a)local b={}b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1967]=function(a)local b={}b["Button_reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1968]=function(a)local b={}b["Button_select"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1969]=function(a)local b={}b["Button_send"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1970]=function(a)local b={}b["Button_server"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1971]=function(a)local b={}b["Button_show"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1972]=function(a)local b={}b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1973]=function(a)local b={}b["Button_spirit"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1974]=function(a)local b={}b["Button_sure"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1975]=function(a)local b={}b["Button_sure"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1976]=function(a)local b={}b["Button_tabs"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end
S[1977]=function(a)local b={}b["Button_tishi"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1978]=function(a)local b={}b["Button_type"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1979]=function(a)local b={}b["Button_upgrade"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1980]=function(a)local b={}b["Button_use"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1981]=function(a)local b={}b["Button_xiangqing"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1982]=function(a)local b={}b["Image_ball"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1983]=function(a)local b={}b["Image_bg"]=g.soundConst.SOUND_SELECTED return b end
S[1984]=function(a)local b={}b["Image_bg"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1985]=function(a)local b={}b["Image_bg_choose"]=g.soundConst.SOUND_SELECTED return b end
S[1986]=function(a)local b={}b["Image_icon"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[1987]=function(a)local b={}b["Image_iconBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1988]=function(a)local b={}b["Image_itembg"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1989]=function(a)local b={}b["Image_liaotian_bg"]=g.soundConst.SOUND_CHAT return b end
S[1990]=function(a)local b={}b["Image_slot"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[1991]=function(a)local b={}b["Panel_1"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[1992]=function(a)local b={}b["Panel_36"]=g.soundConst.SOUND_SELECTED return b end
S[1993]=function(a)local b={}b["Panel_4"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[1994]=function(a)local b={}b["Panel_4"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1995]=function(a)local b={}b["Panel_50"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1996]=function(a)local b={}b["Panel_6"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[1997]=function(a)local b={}b["Panel_8"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1998]=function(a)local b={}b["Panel_checkIn"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[1999]=function(a)local b={}b["Panel_click"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[2000]=function(a)local b={}b["Panel_display"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[2001]=function(a)local b={}b["Panel_head"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[2002]=function(a)local b={}b["Panel_hit"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[2003]=function(a)local b={}b["Panel_hit"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[2004]=function(a)local b={}b["Panel_item"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[2005]=function(a)local b={}b["Panel_role"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[2006]=function(a)local b={}b["Panel_touch"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[2007]=function(a)local b={}b["Panel_touch"]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON return b end
S[2008]=function(a)return g.mainData.bagData:getNumByTempId(a.currentItem.itemData.templateId)end
S[2009]=function(a)return{g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_7)}end
S[2010]=function(a,b)Logger.showTrace("当前新镖车类型："..b)return a._tempNewCartInfo[b]end
S[2011]=function(a,b)a.Label_time:setText(g.timeUtil:getTimeString(0))end
S[2012]=function(a,b)a._all_apply_num=tonumber(b or 0)a:updateRedState()end
S[2013]=function(a,b)a._dto=b a:_rewardTitleCellMotion()a:_rewardMotion()end
S[2014]=function(a,b)a._isSelect=b a._btn_select:setSelectedState(a._isSelect)end
S[2015]=function(a,b)a._isSelect=b a._img_select:setVisible(a._isSelect)end
S[2016]=function(a,b)a._isSelect=b a._select_armature:setVisible(a._isSelect)end
S[2017]=function(a,b)a._listViewAdapter:resetData(a._proxy:getDataByTag(b))end
S[2018]=function(a,b)a.curGrade=b g.mainData.worldChampionData:setCurGrade(b)end
S[2019]=function(a,b)a.data.isRedShow=b a.image_red:setVisible(b)end
S[2020]=function(a,b)a.data=b a:initCell()a:setReNodeState()end
S[2021]=function(a,b)a.data=b a:updateCell()a:setReNodeState()end
S[2022]=function(a,b)a.iconsTb["img_add"..b]=nil a:setComposeBtStatus()end
S[2023]=function(a,b)a.index=b a.label_num:setText(a.index)end
S[2024]=function(a,b)a.item=b a:addSkillItem(b:getSkillData())end
S[2025]=function(a,b)a.list=b a:_updateMap()a:_updateHidIndexMap()end
S[2026]=function(a,b)a.listData=b a:initUI()a:refreshListView()end
S[2027]=function(a,b)a:refreshSlot()a:resetBagList()a.slotChange=true end
S[2028]=function(a,b)a["soulJadeQiGift"][#a["soulJadeQiGift"]+1]=b end
S[2029]=function(a,b)a["soulPowerGift"][#a["soulPowerGift"]+1]=b end
S[2030]=function(a,b)b=tonumber(b)return super.new(a,b)end
S[2031]=function(a,b)if b then a.id=b else a.id=nil end end
S[2032]=function(a,b)if b then b:dispose()b:removeFromParentAndCleanup(true)end end
S[2033]=function(a,b)if b then return g.mainData.legionCrossServerData:getBuildInfoData(b)end end
S[2034]=function(a,b)if b==nil then return end a.lb_desc:setText(b)end
S[2035]=function(a,b)local c=HeroLegendStronghProxy:ins()return c:groupDrops(b)end
S[2036]=function(a,b)local c=a:getDbReader()return c:getRowById(b)end
S[2037]=function(a,b)local c=a:getSlot(b)c:showUiPoint(false)end
S[2038]=function(a,b)local c=a:getTotalByTabtype(a.tabType)return b+c end
S[2039]=function(a,b)return a._cartDbReader:getRowById(tonumber(b))or{}end
S[2040]=function(a,b)return a._proxy:checkCanGetBoxByIndex(a._chapterDto.id,b)end
S[2041]=function(a,b)return a.bagItemsData[a:getBagTypeByGid(tonumber(b))]end
S[2042]=function(a,b)return a:groupNumByType(b[1],b[3])end
S[2043]=function(a,b)
return g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a._levelUpExpConfigId,b)
end
S[2044]=function(a,b)return string.format("%s%s.png",g.resPathConst.PublicSourceIcon,b)end
S[2045]=function(a,b)return string.format("%sbg/%s.png",g.resPathConst.PublicSource,b)end
S[2046]=function(a,b,c)a._motionContainer:jumpToPercentBothDirection(ccp(b,c))end
S[2047]=function(a,b,c)a.buddyLevelInfo[b]=c a:setAttrBuddyAddAllCalculateFlag()end
S[2048]=function(a,b,c)super.ctor(a,b)a:_init()end
S[2049]=function(a,b,c)super.ctor(a,b)a:initPanel()end
S[2050]=function(a,b,c)if b then b(c)end if true then return end end
S[2051]=function(a,b,c)local d=b.dbData["skill_attributes"..c]return d end
S[2052]=function(a,b,c)return a:getSwapToData(a.GODARM,b,c)end
S[2053]=function(a,b,c)return g.mainData.heroLegendCopyData:checkCanGetBoxByIndex(b,c)end
S[2054]=function(a,b,c)return g.mainData.statueCopyData:checkCanGetBoxByIndex(b,c)end
S[2055]=function(a,b,...)super.ctor(a,b)a:_initLayout()end
S[2056]=function(a,...)if _ins~=nil then end return super.new(a,...)end
S[2057]=function(a)
Logger.showTrace("商店关闭")
a._timeCloseLblAdapter:dispose()
a._timeCloseLblAdapter=nil
end
S[2058]=function(a)a.Image_chose:setVisible(false)a.touchHandler("unselect",a.bagItemData)end
S[2059]=function(a)a.Image_chose:setVisible(true)a.touchHandler("select",a.bagItemData)end
S[2060]=function(a)a._chapterIdMap={}a._recordMap={}super.ctor(a)end
S[2061]=function(a)a._is_play_start=false a._panel_battle:setVisible(true)a:startNewFight()end
S[2062]=function(a)a._listViewAdapter:dispose()a._listViewAdapter=nil super.dispose(a)end
S[2063]=function(a)a._listViewAdapter:dispose()a.panel=nil super.dispose(a)end
S[2064]=function(a)a._listViewAdapter:dispose()a.proxy=nil super.dispose(a)end
S[2065]=function(a)a._listViewTaskAdapter:resetData(a.listData)a._listViewTaskAdapter:jumpToIndex(1)end
S[2066]=function(a)a._proxy:sendLeaveMap(
function()g.moduleManager.backScene()end)end
S[2067]=function(a)a._running=false if a.playerSp then a.playerSp:stopAllActions()end end
S[2068]=function(a)a.armature:setOpacity(170)a.armature:setScale(1.15*1.1)end
S[2069]=function(a)a.contentList:setTouchMovedEnabled(true)a.tabList:selectedIndex(a._selected_index)end
S[2070]=function(a)a.controller:setVisible(false)a.controller.touchBgSmall:setScale(0)end
S[2071]=function(a)a.datalist=nil a.bookLVA:dispose()super.dispose(a)end
S[2072]=function(a)a.formationScene=nil a:removeNote()a.ui:removeFromParentAndCleanup(true)end
S[2073]=function(a)
a.functionNodeConfig=g.databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.NODE_231)
end
S[2074]=function(a)a.heroIcon=nil if a.progress_bar then a.progress_bar:dispose()end end
S[2075]=function(a)a.isIgnoreGold=not a.isIgnoreGold a.checkImg:setVisible(a.isIgnoreGold)end
S[2076]=function(a)a.panel:dispose()a.panel=nil super.dispose(a)end
S[2077]=function(a)a.panel=nil a._listViewAdapter:dispose()super.dispose(a)end
S[2078]=function(a)a.proxy=nil a._listViewAdapter:dispose()super.dispose(a)end
S[2079]=function(a)a:_onClearState({data={key=g.menuConst.MAIN_TIPS_MENU_JUNTUANZHAN}})end
S[2080]=function(a)a:panelReady()super.backPanel(a)a._resourcesUI:backShow()end
S[2081]=function(a)a:removeNote()a:removeEffect()a.ui:removeFromParentAndCleanup(true)end
S[2082]=function(a)a:removeUI()g.moduleManager.backScene()super.closeHandler(a)end
S[2083]=function(a)a:setWidth(50,g.priceTypeConst.TYPE_1)super.ctor(a)end
S[2084]=function(a)a:stopAction(a._guideAction)g.guideManager:nextStep(a._guideDto)end
S[2085]=function(a)a:updateStar()if a._info_sprite then a._info_sprite:updateLayout()end end
S[2086]=function(a)g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_10)end
S[2087]=function(a)g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_29)end
S[2088]=function(a)g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_3)end
S[2089]=function(a)g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_40)end
S[2090]=function(a)g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_45)end
S[2091]=function(a)g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_54)end
S[2092]=function(a)g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_6)end
S[2093]=function(a)g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_70)end
S[2094]=function(a)g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_9)end
S[2095]=function(a)g.moduleManager.open(g.panelNameConst.copyPanel,{firstNotFullStarCopy=true})end
S[2096]=function(a)g.moduleManager.open(g.panelNameConst.mainHandBookPanel,g.mainHandBookConst.HANDBOOK_1)end
S[2097]=function(a)g.moduleManager.open(g.panelNameConst.mainHandBookPanel,g.mainHandBookConst.HANDBOOK_10)end
S[2098]=function(a)g.moduleManager.open(g.panelNameConst.mainHandBookPanel,g.mainHandBookConst.HANDBOOK_2)end
S[2099]=function(a)g.moduleManager.open(g.panelNameConst.mainHandBookPanel,g.mainHandBookConst.HANDBOOK_3)end
S[2100]=function(a)g.moduleManager.open(g.panelNameConst.mainHandBookPanel,g.mainHandBookConst.HANDBOOK_4)end
S[2101]=function(a)g.moduleManager.open(g.panelNameConst.mainHandBookPanel,g.mainHandBookConst.HANDBOOK_6)end
S[2102]=function(a)
g.moduleManager.open(g.panelNameConst.strengthenPowerPanel,g.strengthenPowerConst.POWER_ITEM_2)
end
S[2103]=function(a)g.moduleManager.open(g.panelNameConst.taskPanel,{page=1})end
S[2104]=function(a)g.moduleManager.open(g.panelNameConst.taskPanel,{page=2})end
S[2105]=function(a)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_BOSS})end
S[2106]=function(a)sendNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE)a:removeRes()a:removeNote()end
S[2107]=function(a)for b,c in ipairs(a._cellArr)do c:backShow()end end
S[2108]=function(a)for b,c in pairs(a._itemsData)do c:resetData()end end
S[2109]=function(a)for b=1,4 do a.Panel=a.panel:getUIByName"Label_type"end end
S[2110]=function(a)for b=1,6 do a.slotTab[b]:setData()end end
S[2111]=function(a)if a._effect_util then a._effect_util:dispose()end a._effect_util=nil end
S[2112]=function(a)
if a._formationWorktop then
a._formationWorktop:dispose()
a._formationWorktop=nil
end
end
S[2113]=function(a)if a._infoSp then a._infoSp:dispose()a._infoSp=nil end end
S[2114]=function(a)
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
end
S[2115]=function(a)
if a._listViewRewardAdapter then
a._listViewRewardAdapter:dispose()
a._listViewRewardAdapter=nil
end
end
S[2116]=function(a)
if a._listViewTaskAdapter then
a._listViewTaskAdapter:dispose()
a._listViewTaskAdapter=nil
end
end
S[2117]=function(a)if a._nextStepGuideCb~=nil then a._nextStepGuideCb()a._nextStepGuideCb=nil end end
S[2118]=function(a)if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end end
S[2119]=function(a)if a._show_praise then g.util:shader(a._btn_praise,0)end end
S[2120]=function(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end end
S[2121]=function(a)
if a._timeLblAdapter1 then
a._timeLblAdapter1:dispose()
a._timeLblAdapter1=nil
end
end
S[2122]=function(a)
if a._timeLblAdapterPeriod then
a._timeLblAdapterPeriod:dispose()
a._timeLblAdapterPeriod=nil
end
end
S[2123]=function(a)
if a._timeRandomLblAdapter then
a._timeRandomLblAdapter:dispose()
a._timeRandomLblAdapter=nil
end
end
S[2124]=function(a)if a.id then return a:getItem().attrAllMap else return{}end end
S[2125]=function(a)if a.id then return a:getItem().attrMap else return{}end end
S[2126]=function(a)
if a.label_add_att then
UIEffectUtil:playFadeOutAndFadeIn(a.label_add_att,1,1)
end
end
S[2127]=function(a)if a.listViewAdapter then a.listViewAdapter:dispose()a.listViewAdapter=nil end end
S[2128]=function(a)
if a.listViewNationalAdapter then
a.listViewNationalAdapter:dispose()
a.listViewNationalAdapter=nil
end
end
S[2129]=function(a)if a.page_listAdapter then a.page_listAdapter:dispose()a.page_listAdapter=nil end end
S[2130]=function(a)if a.rpNode_root then a.rpNode_root:clearState()a:getState()end end
S[2131]=function(a)if a.time_LblAdapter then a.time_LblAdapter:dispose()a.time_LblAdapter=nil end end
S[2132]=function(a)if a.type==TYPE_FORMATION then a.formationProxy:sendRemoveArmingRequest(a.item)end end
S[2133]=function(a)if(a.arm:isStarMax())then return end a:updateMaterial()end
S[2134]=function(a)local b _,b=a:getRewardByTb(a.dbShopItem.ware_limit)return b end
S[2135]=function(a)local b=BaseItemBigIcon:new()b:setTemplateId(a.id_before)return b end
S[2136]=function(a)local b=a._proxy:getAllList()a._list_adapter:resetData(b)end
S[2137]=function(a)local b=a._proxy:getInfoData()a._list_adapter:resetData(b)end
S[2138]=function(a)local b=a._proxy:getSearchList()a._list_adapter:resetData(b)end
S[2139]=function(a)local b=a.proxy:getListData()a._listViewAdapter:resetData(b)end
S[2140]=function(a)return a._isTM and(g.databaseManager_TM or g.databaseManager)or g.databaseManager end
S[2141]=function(a)return a._isTM and(g.mainData_TM or g.mainData)or g.mainData end
S[2142]=function(a)return a._isTM and(g.netConst_TM or g.netConst)or g.netConst end
S[2143]=function(a)return a._isTM and(g.noteConst_TM or g.noteConst)or g.noteConst end
S[2144]=function(a)return a._openSwitchNode and{g.openSwitchConst[a._openSwitchNode]}or{}end
S[2145]=function(a)return a.purpleGold_level>0 or a.purpleGold_rank>0 or a.route>0 end
S[2146]=function(a)return a.status==2 or a.status==3 or a.status==4 end
S[2147]=function(a)return ccc3(g.qualityColourConst.getColourByQualityId(a.itemInfo.dbItem.quality))end
S[2148]=function(a)
return g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getRefieryLimitLv()
end
S[2149]=function(a)return{g.mainData.userdata.server_id,g.mainData.userdata.pid}end
S[2150]=function(a,b)a._astrolabeListItemAdapter:setTouchEnabled(b)a.button_awake:setTouchEnabled(b)end
S[2151]=function(a,b)a._confirmBtn:setTouchEnabled(b)a.btn_open10:setTouchEnabled(b)end
S[2152]=function(a,b)a.btn_change:setVisible(b)a.btn_xiexia:setVisible(b)end
S[2153]=function(a,b)a.data=b.data a._proxy=BeautyTokenProxy:ins()end
S[2154]=function(a,b)a.iconQuality:setOpacity(b)a.icon:setOpacity(b)end
S[2155]=function(a,b)a.image_red:setVisible(g.mainData.shopArenaData:checkReward())end
S[2156]=function(a,b)a.isBtnAvailable=true a.heroInfo=b a.updateValue(a)end
S[2157]=function(a,b)a.item=b["item"]a.attr_before=b["attr_before"]end
S[2158]=function(a,b)a.label_level:setText(b["progress_level"]..lang("arm_26"))end
S[2159]=function(a,b)a.label_lock6:setVisible(b)a.image_lock6:setVisible(b)end
S[2160]=function(a,b)a.lbName:setPositionY(a.lbName:getPositionY()+b)end
S[2161]=function(a,b)a.proxy:checkDataAvialable(function()a:dataReady()end)end
S[2162]=function(a,b)a.tfd_copper:setVisible(b)a.img_title:setVisible(b)end
S[2163]=function(a,b)a.view:setVisible(b)a.titleView:setVisible(b)end
S[2164]=function(a,b)a:initData()a:updateLayer(true)a:refreshTimer()end
S[2165]=function(a,b)a:updateData(b)a:chooseCell(1,a._attrLock)end
S[2166]=function(a,b)g.moduleManager.open(g.panelNameConst.limitLvGiftPanel,b or 1)end
S[2167]=function(a,b)g.moduleManager.open(g.sceneNameConst.classicsWarScene,b,true)end
S[2168]=function(a,b)super.ctor(a)a:initData()a:regPush()end
S[2169]=function(a,b)super.setCanOperate(a,b)a.buttonAuto:setTouchEnabled(b)end
S[2170]=function(a,b)if a._info_data and b then a._info_data["impeach_num"]=b end end
S[2171]=function(a,b)if not a:unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")return end end
S[2172]=function(a,b)if not b then return end a._effectSoundId=AudioEngine.playEffectByID(b)end
S[2173]=function(a,b)if(a._image_des)then a._image_des:setVisible(b)end end
S[2174]=function(a,b)if(not b)then return end g.assetManager:removeEffectResFromList(b)end
S[2175]=function(a,b)if"not_In_Guild"==b then g.mainData.legionData:quitLegion()else end end
S[2176]=function(a,b)local c=GreatSealDragSlotItem:new()c:setData(b)return c end
S[2177]=function(a,b)local c=require("game.modules.legion.EnLegionProxy")c:ins():enterLegionCopy()end
S[2178]=function(a,b)local c=string.format("mSlot%s",b)return a[c]end
S[2179]=function(a,b)return a._hero_list[b],a._hero_list[b+1]end
S[2180]=function(a,b)return a.panel:getUIByName(string.format("Image_slot%s",b))end
S[2181]=function(a,b)return a:isBrochureCanToRedGold(b,a:getStateRankData(b),false)end
S[2182]=function(a,b)return string.format("%s",g.timeUtil:getDayTimeStringBySecond(b))end
S[2183]=function(a,b)return string.format("%s",g.timeUtil:getTimeString(b))end
S[2184]=function(a,b,c)a.motionArmature:getAnimation():setMovementLoopByName(b,c)end
S[2185]=function(a,b,c)b:setPositionY(c)a._container:addChild(b)end
S[2186]=function(a,b,c)super.ctor(a,b)a:initLayout(c)end
S[2187]=function(a,b,c)if b=="ok"then sendNotification(g.noteConst.REBORN_SHOW)end end
S[2188]=function(a,b,c,d)super.initData(a,b,c,d)end
S[2189]=function(a,b,c,d)if b then if d then d(b)end end end
S[2190]=function(a)
Logger.showTrace("=====战斗 closeHandler")
super.closeHandler(a)
g.moduleManager.backScene()
end
S[2191]=function(a)a._endTime=a._endTime or a:getDbReader().endTime return a._endTime end
S[2192]=function(a)a._proxy=beautyTokenProxy:ins()a:addNoter()a:initLayout()end
S[2193]=function(a)a._proxy=nil a.panel:removeFromParentAndCleanup(true)super.dispose(a)end
S[2194]=function(a)a._startTime=a._startTime or a:getDbReader().startTime return a._startTime end
S[2195]=function(a)
a.heroUnionEncourageInfo:refreshUnionData()
a.unionLVA:resetData(a.heroUnionEncourageInfo.unionDatas)
end
S[2196]=function(a)a.proxy:clearTmpItemMap()a.proxy=nil a._listViewAdapter:dispose()end
S[2197]=function(a)a.proxy=FirstRideProxy:ins()a:addNoter()a:initLayout()end
S[2198]=function(a)a.proxy=GodArmProxy:ins()a:initLayout()a:regNote()end
S[2199]=function(a)a.proxy=GreatSealProxy:ins()a:initLayout()a:regNote()end
S[2200]=function(a)a.proxy=HeroProxy:ins()a:initLayout()a:regNote()end
S[2201]=function(a)a.proxy=UnifyWorldProxy:ins()a:addNoter()a:initLayout()end
S[2202]=function(a)a.proxy=a:getProxy()a:initLayout()a:createMail()end
S[2203]=function(a)a.slot:addIcon(a.proxy:getSelectedItemsTb())a:refreshBtnState()end
S[2204]=function(a)a.v1,a.v2,a.v3=a.item:getReinforceExp()end
S[2205]=function(a)
a:_removeArmatureRes()
if a:getParent()then
a:removeFromParentAndCleanup(true)
end
end
S[2206]=function(a)a:removeArmatureRes()if a:getParent()then a:removeFromParentAndCleanup(true)end end
S[2207]=function(a)a:removeItem()if a._item==nil then return end a:updateView()end
S[2208]=function(a)a:removeItem()if a.item==nil then return end a:updateView()end
S[2209]=function(a)a:removeNoter()a.panel:removeFromParentAndCleanup(true)super.dispose(a)end
S[2210]=function(a)g.moduleManager.open(g.panelNameConst.bagPanel,{flag=-1})end
S[2211]=function(a)g.moduleManager.open(g.panelNameConst.collectionFashionExPanel,a.data["4"])end
S[2212]=function(a)g.moduleManager.open(g.panelNameConst.collectionFashionPanel,a.data["1"])end
S[2213]=function(a)g.moduleManager.open(g.panelNameConst.collectionGodAnimalPanel,a.data["2"])end
S[2214]=function(a)g.moduleManager.open(g.panelNameConst.collectionGodArmPanel,a.data["3"])end
S[2215]=function(a)g.moduleManager.open(g.panelNameConst.collectionHalidomPanel,a.data["5"])end
S[2216]=function(a)g.moduleManager.open(g.panelNameConst.collectionPierrePanel,a.data["6"])end
S[2217]=function(a)g.moduleManager.open(g.panelNameConst.collectionPloyPanel,a.data["7"])end
S[2218]=function(a)g.moduleManager.open(g.panelNameConst.refineryPanel,{flag=-1})end
S[2219]=function(a)super.backPanel(a)if a._resourcesUI then a._resourcesUI:backShow()end end
S[2220]=function(a)super.ctor(a)a._config=g.databaseManager.crossClanBattleConfigReader:getConfig()end
S[2221]=function(a)super.dispose(a)if a._expProCell then a._expProCell:dispose()end end
S[2222]=function(a)for b,c in ipairs(a["spirit"])do c:setCalculateFlag()end end
S[2223]=function(a)for b=1,1 do a:clearArmatureByIndex(b)end a._proxy=nil end
S[2224]=function(a)
if _ins~=nil then Logger.showFatal("RewardListInfoManager 是一个单例，只能初始化一次")end
return super.new(a)
end
S[2225]=function(a)
if a._effectSoundId then
AudioEngine.stopEffect(a._effectSoundId)
a._effectSoundId=nil
end
end
S[2226]=function(a)if a._guideDto then a._guideDto=nil g.guideManager:unregister(a)end end
S[2227]=function(a)if a._guild_id and tonumber(a._guild_id)>0 then return a._guild_id end end
S[2228]=function(a)
if a._head_icon then
a._head_icon:removeFromParentAndCleanup(true)
a._head_icon=nil
end
end
S[2229]=function(a)if a._heroDto.isNpc then return end a._proxy:openBattleFormation(a._heroDto)end
S[2230]=function(a)
if a._img_head then
a._img_head:removeFromParentAndCleanup(true)
a._img_head=nil
end
end
S[2231]=function(a)
if a._img_icon then
a._img_icon:removeFromParentAndCleanup(true)
a._img_icon=nil
end
end
S[2232]=function(a)if a._listViewAdapter then a._listViewAdapter:dispose()end super.dispose(a)end
S[2233]=function(a)
if a._removeBindable then
a._removeBindable()
end
a._iconContainer:removeAllChildrenWithCleanup(true)
end
S[2234]=function(a)
if a._rootLayout then
a._rootLayout:removeFromParentAndCleanup(true)
a._rootLayout=nil
end
end
S[2235]=function(a)
if a.armature then
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
end
S[2236]=function(a)
if a.armature_tubiao then
a.armature_tubiao:removeFromParentAndCleanup(true)
a.armature_tubiao=nil
end
end
S[2237]=function(a)if a.btnState==1 then a:buyCallback()else a:getReward()end end
S[2238]=function(a)
if a.btnsLayer then
a.btnsLayer:removeFromParentAndCleanup(true)
a.btnsLayer=nil
end
end
S[2239]=function(a)if a.curType==g.superMapConst.MAP_ACT_INFO.MARCH_TYPE then a:resetUItype4()end end
S[2240]=function(a)if a.godAnimalLVA then a.godAnimalLVA:dispose()end super.clear(a)end
S[2241]=function(a)if a.head then a.head:removeFromParentAndCleanup(true)a.head=nil end end
S[2242]=function(a)
if a.headIcon then
a.headIcon:removeFromParentAndCleanup(true)
a.headIcon=nil
end
end
S[2243]=function(a)
if a.headImage then
a.headImage:removeFromParentAndCleanup(true)
a.headImage=nil
end
end
S[2244]=function(a)
if a.headImage2 then
a.headImage2:removeFromParentAndCleanup(true)
a.headImage2=nil
end
end
S[2245]=function(a)
if a.homeEffect then
a.homeEffect:removeFromParentAndCleanup(true)
a.homeEffect=nil
end
end
S[2246]=function(a)if a.icon then a.icon:removeFromParentAndCleanup(true)a.icon=nil end end
S[2247]=function(a)if a.icon then a.icon:removeFromParentAndCleanup(true)end a.icon=nil end
S[2248]=function(a)if a.isok then return a.redPoint.allRedP:getState()else return false end end
S[2249]=function(a)if a.itemLVA then a.itemLVA:dispose()end super.dispose(a)end
S[2250]=function(a)
if a.item_icon then
a.item_icon:removeFromParentAndCleanup(true)
a.item_icon=nil
end
end
